local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ProfileStore = require(ReplicatedStorage.Packages.ProfileStore)
local Replica = require(ReplicatedStorage.Packages.Replica.ReplicaServer)

local Logger = require(ReplicatedStorage.Packages.Logger)
local Migrate = require(ReplicatedStorage.Packages.PlayerData.Migrate)
local PlayerData_Default = require(ReplicatedStorage.Packages.PlayerData.PlayerData_Default)
local PlayerData_Manager = require(ReplicatedStorage.Packages.PlayerData.PlayerData_Manager)

local SERVICE_NAME = "PlayerData_Service/PlayerSessions"
local KICK_MESSAGE = "Data issue, try again shortly. If issue persists please contact us."
local PLAYER_DATA_TOKEN = Replica.Token("PlayerData")

local Local = {
	LoadingPlayers = {} :: { [Player]: boolean },
	Logger = Logger.new(SERVICE_NAME),
	PlayerStore = nil :: any,
	ReadyConnections = {} :: { [Player]: any },
	StoreName = nil :: string?,
}

local PlayerSessions = {}

local function isPlayerPresent(player: Player): boolean
	return player:IsDescendantOf(Players)
end

local function kickIfPresent(player: Player)
	if isPlayerPresent(player) then
		player:Kick(KICK_MESSAGE)
	end
end

local function disconnectReadyConnection(player: Player)
	local connection = Local.ReadyConnections[player]
	if not connection then
		return
	end

	Local.ReadyConnections[player] = nil
	connection:Disconnect()
end

local function destroyReplica(player: Player)
	disconnectReadyConnection(player)

	local replica = PlayerData_Manager.Core.GetReplica(player)
	if not replica then
		return
	end

	PlayerData_Manager.Core.SetReplica(player, nil)
	replica:Destroy()
end

local function clearPlayerRuntime(player: Player, profile)
	if PlayerData_Manager.Core.GetProfile(player) ~= profile then
		return
	end

	destroyReplica(player)
	PlayerData_Manager.Core.SetProfile(player, nil)
end

local function subscribePlayer(player: Player, replica)
	if replica:IsActive() and isPlayerPresent(player) then
		replica:Subscribe(player)
	end
end

local function createPlayerReplica(player: Player, profile)
	local replica = Replica.New({
		Token = PLAYER_DATA_TOKEN,
		Tags = {
			UserId = player.UserId,
		},
		Data = profile.Data,
	})

	PlayerData_Manager.Core.SetReplica(player, replica)

	if Replica.ReadyPlayers[player] then
		subscribePlayer(player, replica)
		return
	end

	local connection
	connection = Replica.NewReadyPlayer:Connect(function(readyPlayer)
		if readyPlayer ~= player then
			return
		end

		disconnectReadyConnection(player)

		if PlayerData_Manager.Core.GetReplica(player) == replica then
			subscribePlayer(player, replica)
		end
	end)
	Local.ReadyConnections[player] = connection
end

local function prepareProfile(player: Player, profile): boolean
	local success, message = xpcall(function()
		profile:AddUserId(player.UserId)
		Migrate.Up(profile)
		profile:Reconcile()
	end, debug.traceback)

	if not success then
		Local.Logger:Warn(`Failed to prepare data for {player.Name} ({player.UserId}): {message}`)
	end

	return success
end

local function activateProfile(player: Player, profile): boolean
	local success, message = xpcall(function()
		profile.OnSessionEnd:Connect(function()
			clearPlayerRuntime(player, profile)
			kickIfPresent(player)
		end)

		PlayerData_Manager.Core.SetProfile(player, profile)
		createPlayerReplica(player, profile)
	end, debug.traceback)

	if not success then
		Local.Logger:Warn(`Failed to activate data for {player.Name} ({player.UserId}): {message}`)
		clearPlayerRuntime(player, profile)
	end

	return success
end

function PlayerSessions.Configure(storeName: string)
	if Local.StoreName ~= nil then
		assert(Local.StoreName == storeName, "PlayerSessions has already been configured with a different store")
		return
	end

	local playerStore = ProfileStore.New(storeName, PlayerData_Default)

	Local.PlayerStore = playerStore
	Local.StoreName = storeName
end

function PlayerSessions.Load(player: Player)
	local playerStore = Local.PlayerStore
	assert(playerStore ~= nil, "PlayerSessions must be configured before loading players")

	if Local.LoadingPlayers[player] or PlayerData_Manager.Core.GetProfile(player) then
		return
	end

	Local.LoadingPlayers[player] = true

	local success, profile = xpcall(function()
		return playerStore:StartSessionAsync(`Player_{player.UserId}`, {
			Cancel = function()
				return not isPlayerPresent(player)
			end,
		})
	end, debug.traceback)

	Local.LoadingPlayers[player] = nil

	if not success then
		Local.Logger:Warn(`Failed to load data for {player.Name} ({player.UserId}): {profile}`)
		kickIfPresent(player)
		return
	end

	if not profile then
		kickIfPresent(player)
		return
	end

	if not prepareProfile(player, profile) or not profile:IsActive() or not isPlayerPresent(player) then
		profile:EndSession()
		kickIfPresent(player)
		return
	end

	if not activateProfile(player, profile) then
		profile:EndSession()
		kickIfPresent(player)
	end
end

function PlayerSessions.End(player: Player)
	Local.LoadingPlayers[player] = nil
	destroyReplica(player)

	local profile = PlayerData_Manager.Core.GetProfile(player)
	if not profile then
		return
	end

	PlayerData_Manager.Core.SetProfile(player, nil)
	profile:EndSession()
end

return PlayerSessions
