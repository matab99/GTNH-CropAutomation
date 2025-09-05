local component = require('component')
local robot = require('robot')
local sides = require('sides')
local computer = require('computer')
local os = require('os')
local Navigator = require('navigator')
local Config = require('config')
local Scanner = require('scanner')
local inventory = component.inventory_controller
local redstone = component.redstone
local Actions = { _ = {} }

function Actions.initialize()

end

function Actions.dumpInventory()
    local selectedSlot = robot.select()
    local storages = {}
    for i = 1, robot.inventorySize(), 1 do
        local reserved = false
        for _, slot in pairs(Config.breeder.toolSlots) do
            if slot == i then
                reserved = true
                break
            end
        end

        if not reserved then
            local item = Scanner.inspect(i)
            local storage = Storage.find(item)
            local slots = storages[storage] or {}
            slots[#slots + 1] = i
            storages[storage] = slots
        end
    end

    for position, slots in pairs(storages) do
        Navigator.setPosition(position)
        for _, i in ipairs(slots) do
            os.sleep(0)
            robot.select(i)
            for e = 1, inventory.getInventorySize(sides.down) do
                if inventory.getStackInSlot(sides.down, e) == nil then
                    inventory.dropIntoSlot(sides.down, e)
                    break
                end
            end
        end
    end

    robot.select(selectedSlot)
end

function Actions.restockSticks()
    local selectedSlot = robot.select()
    Navigator.setPosition(Config.resources.sticks)
    robot.select(Config.breeder.toolSlots.sticks)

    for i = 1, inventory.getInventorySize(sides.down) do
        os.sleep(0)
        inventory.suckFromSlot(sides.down, i, 64 - robot.count())
        if robot.count() == 64 then
            break
        end
    end

    if robot.count() == 0 then
        print("No IC2 crop sticks present! Shutting down...")
        os.exit()
    end

    robot.select(selectedSlot)
end

function Actions.placeCrop()
    local selectedSlot = robot.select()

    if robot.count(Config.breeder.toolSlots.sticks) <= 2 then
        Navigator.savePosition()
        Actions.restockSticks()
        Navigator.loadPosition()
    end

    robot.select(Config.breeder.toolSlots.sticks)
    inventory.equip()

    robot.useDown()
    robot.useDown()

    inventory.equip()
    robot.select(selectedSlot)
end

function Actions.removeCrop()
    local selectedSlot = robot.select()

    if Actions.fullInventory() then
        Navigator.save()
        Actions.dumpInventory()
        Navigator.load()
    end

    robot.select(Config.slots.spade)
    inventory.equip()
    robot.useDown()
    robot.suckDown()

    inventory.equip()
    robot.select(selectedSlot)
end

function Actions.destroyCrop()
    
end

function Actions.moveCrop(from, to)
    local selectedSlot = robot.select()
    Navigator.save()
    robot.select(Config.breeder.toolSlots.binder)
    inventory.equip()

    -- Transfer to relay location
    Navigator.setPosition(from)
    robot.useDown(sides.down, true)
    Navigator.setPosition(Config.interfaces.dislocator)
    Actions.pulseDown()

    -- Transfer crop to destination
    robot.useDown(sides.down, true)
    Navigator.setPosition(to)

    local tile = Scanner.scan()
    if tile.type == Scanner.tile.air then
        Actions.placeCrop()
    elseif tile.type ~= Scanner.tile.crop then
        print('Unexpected error!')
        os.exit(1)
    end

    robot.useDown(sides.down, true)
    Navigator.setPosition(Config.interfaces.dislocator)
    Actions.pulseDown()

    -- Reprime binder
    robot.useDown(sides.down, true)

    -- Destroy original crop
    inventory.equip()
    Navigator.setPosition(Config.interfaces.cropRelay)
    robot.swingDown()
    robot.suckDown()

    Navigator.load()
    robot.select(selectedSlot)
end

local function pulseSignal(side)
    side = side or sides.down
    redstone.setOutput(side, 15)
    os.sleep(0.1)
    redstone.setOutput(side, 0)
end

local function primeBinder()
    local selectedSlot = robot.select()
    robot.select(Config.breeder.toolSlots.binder)
    inventory.equip()

    -- Use binder at start to reset it, if already primed
    robot.useDown(sides.down, true)

    Navigator.setPosition(Config.interfaces.dislocator)
    robot.useDown(sides.down)

    inventory.equip()
    robot.select(selectedSlot)
end

local function recharge()
    local capacity = computer.maxEnergy()
    local charge = { low = 0.2 * capacity, high = 0.99 * capacity }
    if computer.energy() < charge.low then
        Navigator.setPosition(Config.resources.charger)
        Navigator.setDirection(Navigator.direction.north)
        while computer.energy() < charge.high do
            os.sleep(0.5)
        end
    end
end

function Actions.run()
    Actions.initialize()
    local farm = Farm.new(Config.breeder.farm)
end

return Actions
