local Players = game:GetService("Players")

local Local = {
	Started = false,
}

local Listeners = {}

function Listeners.Start(onPlayerAdded: (Player) -> (), onPlayerRemoving: (Player) -> ())
	if Local.Started then
		return
	end

	Local.Started = true
	Players.PlayerAdded:Connect(onPlayerAdded)
	Players.PlayerRemoving:Connect(onPlayerRemoving)

	for _, player in Players:GetPlayers() do
		task.spawn(onPlayerAdded, player)
	end
end

return Listeners
