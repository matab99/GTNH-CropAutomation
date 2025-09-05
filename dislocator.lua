local os = require('os')
local sides = require('sides')
local component = require('component')
local redstone = component.redstone

local Point = require('point')
local Config = require('config')
local Inventory = require('inventory')
local Navigator = require('navigator')
local Dislocator = {}

function Dislocator.initialize()
    local dislocator = Point.from(Config.interfaces.dislocator)
    local cropRelay = Point.from(Config.interfaces.relay)
    if Point.distance(dislocator, cropRelay) ~= 1 then
        error('Invalid dislocator and relay space relative positions')
    end

    local position = Navigator.getPosition()
    if Point.distance(position, dislocator) == 0 then
        Navigator.setPosition(Config.interfaces.relay)
    end

    -- Reset binder in case it is already bound
    Inventory.tool.binder.use(true)
end

function Dislocator.relay(target)
    target = Point.from(target)

    Navigator.setPosition(target)
    Inventory.tool.binder.use(true)

    Navigator.setPosition(Config.interfaces.dislocator)
    redstone.setOutput(sides.down, 15)
    os.sleep(0.1) ---@diagnostic disable-line: undefined-field
    redstone.setOutput(sides.down, 0)
    Inventory.tools.binder.use()
end

return Dislocator
