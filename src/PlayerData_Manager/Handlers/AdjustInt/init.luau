local Core = require(script.Parent.Parent.Layers.Core)
local GetValue = require(script.Parent.GetValue)
local SetValue = require(script.Parent.SetValue)

local function AdjustInt(player: Player, path: string, value: number)

    local profile = Core.GetProfile(player)
    if not profile then return end

    local current = GetValue(player, path)
    if current == nil then return end

    return SetValue(player, path, current + value)
end

return AdjustInt