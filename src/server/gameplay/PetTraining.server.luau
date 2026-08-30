--!strict
-- Pet Training Simulator — server authority
-- Lifting weights / pet eggs / multiplier gates.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage:WaitForChild("PetTS"):WaitForChild("Config"))

-- Leaderstats: the player's economy + pet collection visibility.
local function buildStats(player: Player)
	local stats = Instance.new("Folder")
	stats.Name = "leaderstats"

	local strength = Instance.new("IntValue")
	strength.Name = "Strength"
	strength.Value = 0

	local coins = Instance.new("IntValue")
	coins.Name = "Coins"
	coins.Value = Config.StartingBalance

	local multiplier = Instance.new("IntValue")
	multiplier.Name = "ActiveMultiplier"
	multiplier.Value = 1

	local owned = Instance.new("Folder")
	owned.Name = "Pets"

	stats.Parent = player
	strength.Parent = stats
	coins.Parent = stats
	multiplier.Parent = stats
	owned.Parent = stats					-- pets surface on leaderboard tiers
	return { stats = stats, strength = strength, coins = coins, multiplier = multiplier, owned = owned }
end

-- Repositories: playerId -> { state }
local session = {} :: { [number]: any }

Players.PlayerAdded:Connect(function(player)
	local entry = buildStats(player)
	entry.petCount = 0
	session[player.UserId] = entry

	-- Notify the client which multiplier gates exist so it can render them.
	for _, gate in Config.MultiplierGates do
		local gateEvent = Instance.new("RemoteEvent")
		gateEvent.Name = "Gate_" .. gate.id
		gateEvent.Parent = ReplicatedStorage
		local cf = CFrame.new(gate.position)
		local part = Instance.new("Part")
		part.Name = "MultiplierGate_" .. gate.id
		part.Size = Vector3.new(8, 12, 1)
		part.CFrame = cf
		part.Anchored = true
		part.Transparency = 0.35
		part.Parent = workspace
	end
end)

-- LIFT WEIGHTS:
-- Server listens for a rep request. Stronger rack = better coin output.
local function handleLift(player: Player, rackIndex: number)
	local entry = session[player.UserId]
	if not entry then return end
	local rack = Config.Weights[rackIndex]
	if not rack then return end

	local gain = math.floor(rack.weight * rack.ratio * entry.multiplier.Value)
	entry.strength.Value += rack.weight
	entry.coins.Value += gain
	return gain
end

-- HATCH EGG:
-- Server performs the rarity roll (weighted), grants a cosmetic pet tag,
-- and deducts the egg price.
local function handleHatch(player: Player, eggIndex: number)
	local entry = session[player.UserId]
	if not entry then return nil end
	local egg = Config.Eggs[eggIndex]
	if not egg then return nil end
	if entry.coins.Value < egg.price then return nil end

	entry.coins.Value -= egg.price

	-- Weighted rarity roll based on allowed colors for this egg.
	local total = 0
	for _, color in egg.colors do total += Config.RarityChances[color] end
	local roll = math.random() * total
	local chosen: string = egg.colors[1]
	local acc = 0
	for _, color in egg.colors do
		acc += Config.RarityChances[color]
		if roll <= acc then chosen = color; break end
	end

	local petDef = Config.PetCompanions[chosen]
	entry.petCount += 1
	local tag = Instance.new("StringValue")
	tag.Name = "Pet_" .. entry.petCount
	tag.Value = petDef.name .. " (" .. chosen .. ")"
	tag.Parent = entry.owned
	return { name = petDef.name, rarity = chosen }
end

-- MULTIPLIER GATES:
-- Client reports the highest gate it passed; server raises the active multiplier.
local function handleGate(player: Player, gateId: string)
	local entry = session[player.UserId]
	if not entry then return end
	for _, gate in Config.MultiplierGates do
		if gate.id == gateId then
			local newMult = math.max(1, math.floor(gate.multiplier))
			entry.multiplier.Value = math.max(entry.multiplier.Value, newMult)
			break
		end
	end
end

-- Remote bindings (client -> server authority).
local remotes = {
	{ name = "LiftWeight", fn = handleLift },
	{ name = "HatchEgg", fn = handleHatch },
	{ name = "EnterGate", fn = handleGate },
}

Players.PlayerAdded:Connect(function(player)
	for _, spec in remotes do
		local remote = Instance.new("RemoteFunction")
		remote.Name = spec.name
		remote.Parent = ReplicatedStorage:WaitForChild("PetTS")
		local fn = spec.fn
		remote.OnServerInvoke = function(from: Player, a: any, b: any)
			if from ~= player then return nil end
			return fn(from, a, b)
		end
	end
end)

Players.PlayerRemoving:Connect(function(player)
	session[player.UserId] = nil
end)

print("[PetTS] server ready: weights / eggs / multiplier gates active.")
