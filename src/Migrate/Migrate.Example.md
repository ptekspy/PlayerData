```luau

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local PlayerData_Types = require(ReplicatedStorage.Types.PlayerData_Types)
local PlayerData_Default = require(ReplicatedStorage.Packages.PlayerData.PlayerData_Default)

return {
	Version = 1,

	Up = function(profile: PlayerData_Types.IPlayerProfile): boolean
		local data = profile.Data :: any
		local needsMigrating = false

		if data.DataVersion == nil or data.DataVersion == 0 then
			data.DataVersion = 1
			needsMigrating = true
		end

		if data.Currency == nil then
			data.Currency = {
				Gold = PlayerData_Default.Currency.Gold,
			}
			needsMigrating = true
		end

		if data.Currency.Gold == nil then
			data.Currency.Gold = PlayerData_Default.Currency.Gold
			needsMigrating = true
		end

		return needsMigrating
	end,

	Down = function(profile: PlayerData_Types.IPlayerProfile): boolean
		local data = profile.Data :: any
        local needsMigrating = false

		if data.DataVersion ~= nil then
            data.DataVersion = nil
			needMigrating = true
		end

        if data.Currency ~= nil then
            data.Currency = nil
			needMigrating = true
		end

		return needsMigrating
	end,
}

```