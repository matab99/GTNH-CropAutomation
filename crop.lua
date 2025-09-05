local Seed = require('seed')
local Crop = {}
local meta = { __index = Crop }

function Crop.new(c)
    local this = setmetatable({}, meta)
    this.seed = Seed.new(c and c.seed)
    this.stage = (c and c.stage) or 0
    this.phases = (c and c.phases) or 0
    return this
end

return Crop
