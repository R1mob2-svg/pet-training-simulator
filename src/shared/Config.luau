--!strict
-- Pet Training Simulator — shared configuration
-- Lifting weights, pet eggs, and multiplier gates.

export type PetColor = "Common" | "Uncommon" | "Rare" | "Epic" | "Legendary"

export type EggDef = {
	tier: string,
	price: number,
	colors: { PetColor },
}

export type MultiplierGate = {
	id: string,
	position: Vector3,
	multiplier: number,
	gymName: string,
}

local Config = {
	-- Lifting weights: raw POWER -> TRAINING_CURRENCY economy.
	-- Each rep converts raw strength to currency. Heavier rack = better ratio.
	Weights = {
		{ rackName = "Warmup Rack",   weight = 10,  ratio = 1.0 },
		{ rackName = "Iron Rack",     weight = 50,  ratio = 2.5 },
		{ rackName = "Champion Rack", weight = 120, ratio = 6.0 },
	},

	-- Pet eggs: buy/earn an egg, hatch it for a rarity roll, gain a companion.
	Eggs = {
		{
			tier = "Basic Egg",
			price = 100,
			colors = { "Common", "Uncommon", "Rare" },
		},
		{
			tier = "Rare Egg",
			price = 750,
			colors = { "Uncommon", "Rare", "Epic" },
		},
		{
			tier = "Mythic Egg",
			price = 2000,
			colors = { "Rare", "Epic", "Legendary" },
		},
	} :: { EggDef },

	RarityChances = {
		Common = 0.50,
		Uncommon = 0.28,
		Rare = 0.14,
		Epic = 0.06,
		Legendary = 0.02,
	} :: { [PetColor]: number },

	-- Multiplier gates: pass through a gate to multiply all gains.
	MultiplierGates = {
		{ id = "gate_1x",  position = Vector3.new(0, 3, 20),   multiplier = 1.5, gymName = "Courtyard" },
		{ id = "gate_2x",  position = Vector3.new(0, 3, 60),   multiplier = 2.0, gymName = "Iron Den" },
		{ id = "gate_4x",  position = Vector3.new(0, 3, 120),  multiplier = 4.0, gymName = "Champion Hall" },
	} :: { MultiplierGate },

	-- Pet companions granted on hatch (visual tag; meshes are Studio assets).
	PetCompanions = {
		Common = { name = "Midnight Pup", scale = 1 },
		Uncommon = { name = "Storm Cub", scale = 1.1 },
		Rare = { name = "Ember Fox", scale = 1.15 },
		Epic = { name = "Crystal Bear", scale = 1.3 },
		Legendary = { name = "Sovereign Dragon", scale = 1.5 },
	} :: { [PetColor]: { name: string, scale: number } },

	StartingBalance = 0,
}}

return Config
