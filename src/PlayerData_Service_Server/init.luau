local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Listeners = require(script.Listeners)
local PlayerSessions = require(script.PlayerSessions)

local Logger = require(ReplicatedStorage.Packages.Logger)
local PlayerData_Manager = require(ReplicatedStorage.Packages.PlayerData.PlayerData_Manager)

local SERVICE_NAME = "PlayerData_Service"

local Local = {
	DataStoreKey = nil :: string?,
	DataStoreVersion = nil :: number?,
	Logger = Logger.new(SERVICE_NAME),
	Started = false,
}

local PlayerData_Service = {}

local function getDataStoreName(dataStoreKey: string, dataStoreVersion: number): string
	local environment = if RunService:IsStudio() then "Test" else "Prod"

	return `{environment}_{dataStoreKey}_{dataStoreVersion}`
end

function PlayerData_Service.GetData(player: Player)
	local profile = PlayerData_Manager.Core.GetProfile(player)
	if not profile then
		return nil
	end

	return profile.Data
end

function PlayerData_Service.GetValue(player: Player, path: string)
	return PlayerData_Manager.GetValue(player, path)
end

function PlayerData_Service.SetValue(player: Player, path: string, value: any)
	return PlayerData_Manager.SetValue(player, path, value)
end

function PlayerData_Service.AdjustInt(player: Player, path: string, amount: number)
	return PlayerData_Manager.AdjustInt(player, path, amount)
end

function PlayerData_Service.Init(dataStoreKey: string, dataStoreVersion: number)
	assert(not Local.Started, "PlayerData_Service cannot be initialized after it has started")
	assert(type(dataStoreKey) == "string" and dataStoreKey ~= "", "dataStoreKey must be a non-empty string")
	assert(
		type(dataStoreVersion) == "number"
			and dataStoreVersion == dataStoreVersion
			and dataStoreVersion > -math.huge
			and dataStoreVersion < math.huge,
		"dataStoreVersion must be a finite number"
	)

	if Local.DataStoreKey ~= nil then
		assert(
			Local.DataStoreKey == dataStoreKey and Local.DataStoreVersion == dataStoreVersion,
			"PlayerData_Service has already been initialized with different settings"
		)
		return
	end

	local dataStoreName = getDataStoreName(dataStoreKey, dataStoreVersion)
	PlayerSessions.Configure(dataStoreName)

	Local.DataStoreKey = dataStoreKey
	Local.DataStoreVersion = dataStoreVersion
	Local.Logger:Log(`Initialized with data store {dataStoreName}`)
end

function PlayerData_Service.Start()
	assert(Local.DataStoreKey ~= nil, "PlayerData_Service.Init must be called before Start")

	if Local.Started then
		return
	end

	Local.Started = true
	Listeners.Start(PlayerSessions.Load, PlayerSessions.End)
	Local.Logger:Log("Started!")
end

return PlayerData_Service
