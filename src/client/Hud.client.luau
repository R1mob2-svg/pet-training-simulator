--!strict
-- Pet Training Simulator — client HUD
-- Renders lift / egg / multiplier gate interactions.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer
local PetTS = ReplicatedStorage:WaitForChild("PetTS")
local Config = require(PetTS:WaitForChild("Config"))

-- Simple HUD frame.
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "PetTSHud"
ScreenGui.Parent = player:WaitForChild("PlayerGui")

local statsLabel = Instance.new("TextLabel")
statsLabel.Size = UDim2.new(0, 400, 0, 40)
statsLabel.Position = UDim2.new(0, 12, 0, 12)
statsLabel.Text = "Strength: 0   |   Coins: 0   |   x1"
statsLabel.BackgroundTransparency = 0.6
statsLabel.Parent = ScreenGui

local function refreshStats()
	local leaderstats = player:WaitForChild("leaderstats")
	local strength = leaderstats:WaitForChild("Strength")
	local coins = leaderstats:WaitForChild("Coins")
	local mult = leaderstats:WaitForChild("ActiveMultiplier")
	statsLabel.Text = string.format(
		"Strength: %d   |   Coins: %d   |   x%d",
		strength.Value, coins.Value, mult.Value
	)
end

leaderstats changed via signals
local leaderstats = player:WaitForChild("leaderstats", 5)
if leaderstats then
	for _, child in leaderstats:GetChildren() do
		if child:IsA("IntValue") then
			child.Changed:Connect(refreshStats)
		end
	end
	refreshStats()
end

-- Keybindings:
--   F  -> lift the currently selected weight rack
--   G  -> hatch the currently selected egg (only if you can afford it)
--   Clicking a highlighted gate triggers EnterGate with that gate id.
local liftRemote = PetTS:WaitForChild("LiftWeight")
local hatchRemote = PetTS:WaitForChild("HatchEgg")
local gateRemote = PetTS:WaitForChild("EnterGate")

local selectedRack = 1
local selectedEgg = 1

UserInputService.InputBegan:Connect(function(input, processed)
	if processed then return end
	local key = input.KeyCode
	if key == Enum.KeyCode.F then
		liftRemote:InvokeServer(selectedRack)
	elseif key == Enum.KeyCode.G then
		local result = hatchRemote:InvokeServer(selectedEgg)
		if result and result.name then
			statsLabel.Text = statsLabel.Text .. "\nHatched: " .. result.name .. " (" .. result.rarity .. ")"
		end
	end
end)

-- Cycle selection with 1/2/3 for weight racks and 4/5/6 for eggs.
UserInputService.InputBegan:Connect(function(input)
	local key = input.KeyCode
	if key == Enum.KeyCode.One then selectedRack = 1
	elseif key == Enum.KeyCode.Two then selectedRack = 2
	elseif key == Enum.KeyCode.Three then selectedRack = 3
	elseif key == Enum.KeyCode.Four then selectedEgg = 1
	elseif key == Enum.KeyCode.Five then selectedEgg = 2
	elseif key == Enum.KeyCode.Six then selectedEgg = 3
	end
end)

print("[PetTS][client] HUD online — F = lift, G = hatch, 1-3 racks, 4-6 eggs.")
