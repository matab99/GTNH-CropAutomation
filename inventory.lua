local sides = require('sides')
local robot = require('robot')
local component = require('component')
local controller = component.inventory_controller

local Inventory = {}
Inventory.tool = {
    stick = { name = 'IC2:blockCrop' },
    spade = { name = 'berriespp:itemSpade' },
    binder = { name = 'ThaumicTinkerer:connector' },
}

local Detail = {}
Detail.tool = {}
Detail.tool.current = nil
Detail.tool.size = 0
Detail.tool.slots = {
    [Inventory.tool.stick] = 1,
    [Inventory.tool.spade] = 2,
    [Inventory.tool.binder] = 3,
}

function Detail.restock(tool, count, slot)
    local size = Inventory.size()
    local stock = 0
    for i = 1, size do
        if stock >= count then return stock end
        local source = (slot + i - 2) % size + 1
        local item = Inventory.analyze(source)
        if item and item.name == tool.name then
            if source ~= slot then
                robot.select(source)
                robot.transferTo(slot)
            end
            stock = stock + item.size
            stock = math.min(item.maxSize, stock)
            count = math.min(item.maxSize, count)
        end
    end
    return stock
end

function Detail.equip(tool, count)
    count = math.tointeger(count) or 1
    local equipped = Detail.tool.current == tool
    local sufficient = Detail.tool.size >= count
    if equipped and sufficient then return true end

    local current = Detail.tool.current
    local source = Detail.tool.slots[tool]
    local target = Detail.tool.slots[current]
    if target == nil then target = source end

    local save = robot.select()
    local stock = Detail.restock(tool, count, source)
    local extra = equipped and Detail.tool.size or 0
    if stock < count and stock + extra >= count then
        local offset = source == 1 and 1 or -1
        robot.select(source + offset)
        controller.equip()
        robot.transferTo(source)
        controller.equip()
        stock = robot.count(source)
    end

    local result = false
    if stock >= count then
        result = true
        robot.select(source)
        robot.transferTo(target)
        robot.select(target)
        controller.equip()
        Detail.tool.current = tool
        Detail.tool.size = stock
    end

    robot.select(save)
    return result
end

function Inventory.initialize()
    Detail.tool.current = nil
    Detail.tool.size = 0
    robot.select(1)
    controller.equip()
    local item = Inventory.analyze(1)
    for tool, _ in pairs(Detail.tool.slots) do
        if item and item.name == tool.name then
            Detail.tool.current = tool
            Detail.tool.size = item.size
            break
        end
    end
    controller.equip()
end

function Inventory.size()
    return robot.inventorySize()
end

function Inventory.full()
    return Inventory.capacity() == 0
end

function Inventory.capacity()
    local result = 0
    for i = 1, Inventory.size() do
        if robot.count(i) == 0 then
            result = result + 1
        end
    end
    return result
end

function Inventory.analyze(slot)
    return controller.getStackInInternalSlot(slot)
end

function Inventory.tool.current()
    return Detail.tool.current
end

function Inventory.tool.use(sneak)
    return robot.useDown(sides.down, sneak)
end

function Inventory.tool.swing(sneak)
    return robot.swingDown(sides.down, sneak)
end

function Inventory.tool.place(sneak)
    return robot.placeDown(sides.down, sneak)
end

function Inventory.tool.stick.equip(count)
    count = math.tointeger(count) or 1
    count = math.min(math.max(count, 1), 64)
    return Detail.equip(Inventory.tool.stick, count)
end

function Inventory.tool.spade.equip()
    return Detail.equip(Inventory.tool.spade)
end

function Inventory.tool.binder.equip()
    return Detail.equip(Inventory.tool.binder)
end

return Inventory
