local robot = require('robot')

local Point = require('point')
local Config = require('config')
local Scanner = require('scanner')
local Navigator = require('navigator')
local Inventory = require('inventory')
local Collector = {}
local Detail = {}

function Collector.initialize()
    if not Config.storages then error('Missing "storages" config section') end
    if not Config.storages.target then error('Missing "storages.target" property') end
    if not Config.storages.mutation then error('Missing "storages.mutation" property') end
    if not Config.storages.generic then error('Missing "storages.generic" property') end

    Detail.storages = {
        target = Point.from(Config.storages.target),
        mutation = Point.from(Config.storages.target),
        generic = Point.from(Config.storages.target),
    }
end

function Collector.deposit()

end

function Collector.collect(position)
    Navigator.setPosition(position)
    local scan = Scanner.geolyze()
    if scan.type ~= Scanner.tile.crop then
        return
    end

    local crop = scan.data
    local deposit = false
    local capacity = Inventory.capacity()
    if crop == nil then deposit = capacity < 1 end
    if crop ~= nil then deposit = capacity < 3 end
    if deposit then Collector.deposit() end

    Inventory.tool.spade.equip()
    Navigator.setPosition(position)

    local weed = crop and crop.seed:isWeed()
    local mature = crop and crop.stage == crop.phases
    if weed or not mature then robot.useDown() end
    robot.swingDown()
    robot.suckDown()
end

return Collector
