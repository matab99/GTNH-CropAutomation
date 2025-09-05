local Point = require('point')
local Field = {}
local meta = { __index = Field }

function Field.new(o)
    local this = setmetatable({}, meta)
    this.width = tonumber(o and o.width) or 1
    this.height = tonumber(o and o.height) or 1
    this.origin = Point.from(o and o.origin or { 0, 0 })
    return this
end

function Field:contains(point)
    point = Point.from(point)
    point.x = point.x - self.origin.x
    point.y = point.y - self.origin.y
    return (1 <= point.x and point.x <= self.width)
        and (1 <= point.y and point.y <= self.height)
end

function Field:visit(callback)
    local rowDelta = { x = 1, y = 0, n = self.width }
    local colDelta = { x = 0, y = 1, n = self.height }
    if self.width < self.height then
        rowDelta, colDelta = colDelta, rowDelta
    end

    local x = self.origin.x
    local y = self.origin.y
    for _ = 1, colDelta.n, 1 do
        for _ = 1, rowDelta.n, 1 do
            callback(Point.new(x, y))
            x = x + rowDelta.x
            y = y + rowDelta.y
        end
        x = x + colDelta.x
        y = y + colDelta.y
        rowDelta.x = -rowDelta.x
        rowDelta.y = -rowDelta.y
    end
end

return Field
