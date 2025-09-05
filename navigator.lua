local robot = require('robot')
local Enum = require('enum')
local Point = require('point')
local Navigator = {}

Navigator.direction = {
    north = { 0 },
    east = { 1 },
    south = { 2 },
    west = { 3 },
}

local direction = Navigator.direction.north
local position = Point.new(0, 0)

local function calculateTurns(from, to)
    local delta = (to[1] - from[1]) % 4
    if delta > 2 then delta = delta - 4 end
    return delta
end

function Navigator.getDirection()
    return direction
end

function Navigator.setDirection(target)
    if target == direction then return end
    if not Enum.contains(Navigator.direction, target) then
        error('Invalid direction value')
    end

    local turns = calculateTurns(direction, target)
    direction = target
    if turns > 0 then
        for _ = 1, turns do robot.turnRight() end
    else
        for _ = 1, -turns do robot.turnLeft() end
    end
end

function Navigator.getPosition()
    return position
end

function Navigator.setPosition(target)
    local destination = Point.from(target)
    local dx = destination.x - position.x
    local dy = destination.y - position.y
    if dx == 0 and dy == 0 then return end

    local path = {}
    if dx > 0 then path[#path + 1] = { Navigator.direction.east, dx } end
    if dx < 0 then path[#path + 1] = { Navigator.direction.west, -dx } end
    if dy > 0 then path[#path + 1] = { Navigator.direction.north, dy } end
    if dy < 0 then path[#path + 1] = { Navigator.direction.south, -dy } end

    if dx ~= 0 and dy ~= 0 then
        local dir = Navigator.getDirection()
        local tx = calculateTurns(dir, path[1][1])
        local ty = calculateTurns(dir, path[2][1])
        if math.abs(tx) > math.abs(ty) then
            path[1], path[2] = path[2], path[1]
        end
    end

    for i = 1, #path do
        Navigator.setDirection(path[i][1])
        for _ = 1, path[i][2] do
            repeat until robot.forward()
        end
    end

    position = destination
end

return Navigator
