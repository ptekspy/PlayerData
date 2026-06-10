local ReplicatedStorage = game:GetService("ReplicatedStorage")
local PlayerData_Types = require(ReplicatedStorage.Types.PlayerData_Types)


local Local = {}
local Shared = {}

Local.Profiles = {} :: {[Player]: PlayerData_Types.IPlayerProfile}
Local.Replicas = {} :: {[Player]: PlayerData_Types.IPlayerDataReplica}

function Shared.GetProfile(player: Player): PlayerData_Types.IPlayerProfile
    return Local.Profiles[player]
end

function Shared.SetProfile(player: Player, profile)
    Local.Profiles[player] = profile
end

function Shared.GetReplica(player: Player)
    return Local.Replicas[player]
end

function Shared.SetReplica(player: Player, replica)
    Local.Replicas[player] = replica
end

function Shared.SetPath(player: Player, path: { string }, value: any)
    local profile = Shared.GetProfile(player)
    if not profile then return end

    local replica = Shared.GetReplica(player)

    if replica and replica:IsActive() then
        replica:Set(path, value)
        return
    end

    local pointer = profile.Data
    for index = 1, #path - 1 do
        pointer = pointer[path[index]]
    end

    pointer[path[#path]] = value
end

return Shared