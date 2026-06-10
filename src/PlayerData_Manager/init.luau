local Core = require(script.Layers.Core)
local AdjustInt = require(script.Handlers.AdjustInt)
local GetValue = require(script.Handlers.GetValue)
local SetValue = require(script.Handlers.SetValue)

local PlayerData_Manager = {
    Core = Core,
    AdjustInt = AdjustInt,
    GetValue = GetValue,
    SetValue = SetValue,
}

return PlayerData_Manager