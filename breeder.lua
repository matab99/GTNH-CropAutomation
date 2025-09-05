local Commands = require('commands')
local Navigator = require('navigator')
local Gardner = require('gardner')
local Scanner = require('scanner')
local Config = require('config')
local Field = require('field')
local Point = require('point')
local Breeder = {}

function Breeder.initialize()
    Breeder.farm = {}
    Breeder.farm.slots = Point.table()
    Breeder.farm.field = Field.new(Config.interfaces.cropFarm)
    Breeder.farm.field:visit(function(point)
        Navigator.setPosition(point)

        local slot = { accessible = false }
        local scan = Scanner.geolyze()
        if scan.type ~= Scanner.tile.unknown then
            local seed = scan.data.seed
            local breed = (point.x + point.y) % 2 == 0
            local empty = scan.type == Scanner.tile.air
            local clear = empty or not seed or seed:isWeed()
            if not clear then Gardner.destroyCrop() end
            slot = {
                accessible = true,
                breed = breed,
                seed = seed
            }
        end

        Breeder.farm.slots[point] = slot
    end)
end
