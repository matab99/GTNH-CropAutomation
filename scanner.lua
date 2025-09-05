local sides = require('sides')
local component = require('component')
local geolyzer = component.geolyzer

local Seed = require('seed')
local Crop = require('crop')
local Navigator = require('navigator')
local Inventory = require('inventory')
local Scanner = {}

Scanner.tile = {
    air = {},
    crop = {},
    unknown = {},
}

Scanner.item = {
    none = {},
    seed = {},
    unknown = {},
}

function Scanner.geolyze(position)
    Navigator.setPosition(position)
    local result = geolyzer.analyze(sides.down)

    if result.name == 'minecraft:air' or result.name == 'GalacticraftCore:tile.brightAir' then
        return { type = Scanner.tile.air, data = nil }
    elseif result.name == 'IC2:blockCrop' then
        if result['crop:name'] == nil then
            return { type = Scanner.tile.crop, data = nil }
        else
            local crop = Crop.new()
            crop.seed.name = result['crop:name']
            crop.seed.tier = result['crop:tier']
            crop.seed.gr = result['crop:growth']
            crop.seed.ga = result['crop:gain']
            crop.seed.re = result['crop:resistance']
            crop.stage = result['crop:size']
            crop.phases = result['crop:maxSize']
            return { type = Scanner.tile.crop, data = crop }
        end
    else
        return { type = Scanner.tile.unknown, data = nil }
    end
end

function Scanner.analyze(slot)
    local item = Inventory.analyze(slot);

    if item == nil then
        return { type = Scanner.item.none, data = nil }
    elseif item.name ~= 'IC2:itemCropSeed' then
        return { type = Scanner.item.stack, data = nil }
    end

    local seed = Seed.new()
    seed.name = item['crop']['name']
    seed.tier = item['crop']['tier']
    seed.gr = item['crop']['growth']
    seed.ga = item['crop']['gain']
    seed.re = item['crop']['resistance']
    return { type = Scanner.item.seed, data = seed }
end

return Scanner
