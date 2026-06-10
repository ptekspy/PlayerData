local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Core = require(script.Parent.Parent.Layers.Core)
local PathUtils = require(ReplicatedStorage.Packages.Utils.Path)

local function GetValue(player: Player, path: string)
    local profile = Core.GetProfile(player)
    if not profile then return end

    return PathUtils.GetValue(profile.Data, path)
end

return GetValue