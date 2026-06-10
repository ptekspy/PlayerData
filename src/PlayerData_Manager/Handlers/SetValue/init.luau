local ReplicatedStorage = game:GetService("ReplicatedStorage")

local PathUtils = require(ReplicatedStorage.Packages.Utils.Path)
local Core = require(script.Parent.Parent.Layers.Core)
local GetValue = require(script.Parent.GetValue)

local function SetValue(player: Player, path: string, value: any)
    local profile = Core.GetProfile(player)
    if not profile then return end

    local replica = Core.GetReplica(player)
    local splitPath = PathUtils.SplitPath(path)

    if replica and replica:IsActive() then
        replica:Set(splitPath, value)
    else
        -- profile.Data.Currency[key] = value
        PathUtils.SetValue(profile.Data, path, value)
    end


    local leaderstats = player:FindFirstChild("leaderstats")
    local key = splitPath[#splitPath]
    local stat = leaderstats and leaderstats:FindFirstChild(key)

    if stat and stat:IsA("ValueBase") then
        stat.Value = GetValue(player, path)
    end
end

return SetValue