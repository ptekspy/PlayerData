# PlayerData

A Roblox PlayerData package for managing player profiles, migrations, and runtime data access.

## Getting Started

To build the package use:

```bash
argon build
```

## Install

Add the package to your project as a Git submodule:

```bash
git submodule add https://github.com/ptekspy/PlayerData.git path/to/PlayerData
git submodule update --init --recursive
```

Consumer repositories pin the submodule commit, so update it to a release tag
when adopting a new version.

## Requirements

This package expects the following objects to exist in `ReplicatedStorage`:

- `ReplicatedStorage.Types.PlayerData_Types`
- `ReplicatedStorage.PlayerData.Migrations`
- `ReplicatedStorage.Packages.PlayerData.PlayerData_Default`

The module `PlayerData_Types` is required by the package to type-check player profile structures.
The `Migrations` folder is scanned at runtime and each child `ModuleScript` is loaded as a migration.
The `PlayerData_Default` module provides default values that example migrations can use when populating or normalizing profile data.

A migration example is included at `src/Migrate/Migrate.Example.md`. It demonstrates how to load `PlayerData_Types`, use `PlayerData_Default`, and migrate profile data as the package evolves.

## Usage

Require the package module from the exposed package path and use it in your Luau code.
Adjust the require path to match your project layout.

```lua
local PlayerData = require(path.to.PlayerData.PlayerData_Manager)

PlayerData.AdjustInt(player, "Currency.Gold", 5)
PlayerData.AdjustInt(player, "Currency.Gold", -5)
```

> Note: the example above assumes the package is mounted under `ReplicatedStorage.Packages.PlayerData` and the main manager is `PlayerData_Manager.init`. If your package root uses a different folder structure, update the require statement accordingly.

## Package Structure

- `src/PlayerData_Manager/` contains the main manager, handlers, and core storage layer.
- `src/Migrate/init.luau` loads and sorts migrations from `ReplicatedStorage.PlayerData.Migrations`.
- `src/Migrate/Migrate.Example.md` contains a migration example showing how to use `PlayerData_Types` and `PlayerData_Default`.
- `ReplicatedStorage.Types.PlayerData_Types` must define the expected profile interfaces used by the package.
