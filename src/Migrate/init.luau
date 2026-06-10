local ReplicatedStorage = game:GetService("ReplicatedStorage")

local MigrationsFolder = ReplicatedStorage.PlayerData.Migrations
local PlayerData_Types = require(ReplicatedStorage.Types.PlayerData_Types)


export type MigrationsLocal = {
	Migrations: {
		{
			Version: number,
			Up: (PlayerData_Types.IPlayerProfile) -> boolean,
			Down: (PlayerData_Types.IPlayerProfile) -> boolean,
		}
	},
}

local Local: MigrationsLocal = {
	Migrations = {}
}
local Migrate = {}

for _, module in MigrationsFolder:GetChildren() do
	if module:IsA("ModuleScript") then
		table.insert(Local.Migrations, require(module))
	end
end

table.sort(Local.Migrations, function(a, b)
	return a.Version < b.Version
end)

local function getDataVersion(profile: PlayerData_Types.IPlayerProfile): number
	local data = profile.Data :: any

	return data.DataVersion or 0
end

local function setDataVersion(profile: PlayerData_Types.IPlayerProfile, version: number)
	local data = profile.Data :: any

	data.DataVersion = version
end

function Migrate.Up(profile: PlayerData_Types.IPlayerProfile): boolean
	local fromVersion = getDataVersion(profile)
	local changed = false

	for _, migration in Local.Migrations do
		if migration.Version > fromVersion then
			if migration.Up(profile) then
				changed = true
			end

			setDataVersion(profile, migration.Version)
			changed = true
		end
	end

	return changed
end

function Migrate.Down(profile: PlayerData_Types.IPlayerProfile, targetVersion: number?): boolean
	local fromVersion = getDataVersion(profile)
	local target = targetVersion or 0
	local changed = false

	for index = #Local.Migrations, 1, -1 do
		local migration = Local.Migrations[index]

		if migration.Version <= fromVersion and migration.Version > target then
			if migration.Down(profile) then
				changed = true
			end

			local previousMigration = Local.Migrations[index - 1]
			local previousVersion = if previousMigration then previousMigration.Version else 0

			setDataVersion(profile, math.max(previousVersion, target))
			changed = true
		end
	end

	return changed
end


return Migrate
