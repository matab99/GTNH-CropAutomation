local Point = {}
local meta = { __index = Point }

meta.table = {}
meta.table.__index = function(t, i)
    local p = Point.from(i)
    return t[p.x .. "|" .. p.y]
end

meta.table.__newindex = function(t, i, v)
    local p = Point.from(i)
    t[p.x .. "|" .. p.y] = v
end

function Point.new(x, y)
    x, y = tonumber(x), tonumber(y)
    if x == nil or y == nil then
        error('Invalid point cooridnates')
    end
    return setmetatable({ x = x, y = y }, meta)
end

function Point.from(o)
    local x = o and (o[1] or o.x)
    local y = o and (o[2] or o.y)
    return Point.new(x, y)
end

function Point.distance(u, v)
    u, v = Point.from(u), Point.from(v)
    return math.abs(u.x - v.x) + math.abs(u.y - u.y)
end

function Point.table()
    return setmetatable({}, meta.table)
end

return Point
