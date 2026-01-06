-- Mineral data and utilities
-- Contains ideal mining heights and block names for various minerals

local minerals = {}

-- Mineral data: {idealHeight, blockName, oreName}
minerals.data = {
    iron = {
        idealHeight = 64,  -- Y level 64 is good for iron in most biomes
        blockName = "minecraft:iron_ore",
        oreName = "minecraft:raw_iron"
    },
    coal = {
        idealHeight = 96,
        blockName = "minecraft:coal_ore",
        oreName = "minecraft:coal"
    },
    gold = {
        idealHeight = 32,
        blockName = "minecraft:gold_ore",
        oreName = "minecraft:raw_gold"
    },
    diamond = {
        idealHeight = 12,
        blockName = "minecraft:diamond_ore",
        oreName = "minecraft:diamond"
    },
    redstone = {
        idealHeight = 16,
        blockName = "minecraft:redstone_ore",
        oreName = "minecraft:redstone"
    },
    lapis = {
        idealHeight = 16,
        blockName = "minecraft:lapis_ore",
        oreName = "minecraft:lapis_lazuli"
    },
    emerald = {
        idealHeight = 32,
        blockName = "minecraft:emerald_ore",
        oreName = "minecraft:emerald"
    },
    copper = {
        idealHeight = 48,
        blockName = "minecraft:copper_ore",
        oreName = "minecraft:raw_copper"
    }
}

function minerals.getMineralData(mineralName)
    local name = string.lower(mineralName)
    return minerals.data[name]
end

function minerals.isValidMineral(mineralName)
    return minerals.getMineralData(mineralName) ~= nil
end

return minerals

