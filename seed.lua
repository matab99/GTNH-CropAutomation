local Seed = {}
local meta = { __index = Seed }

function Seed.new(s)
    local this = setmetatable({}, meta)
    this.name = tostring(s and s.name) or 'unknown'
    this.tier = tonumber(s and s.tier) or 0
    this.gr = tonumber(s and s.gr) or 0
    this.ga = tonumber(s and s.ga) or 0
    this.re = tonumber(s and s.re) or 0
    return this
end

function Seed:value()
    return self.gr + self.ga - self.re
end

function Seed:isWeed()
    return self.name == 'weed' or self.name == 'Grass'
end

function Seed:isHostile()
    local isOvergrown = self.gr > 23
    local isVenomilia = self.name == 'venomilia' and self.gr > 7
    return self:isWeed() or isOvergrown or isVenomilia
end

function Seed:isRefined(limits)
    return self:value() >= limits.value
        or self.gr <= limits.gr
        or self.ga <= limits.ga
        or self.re <= limits.re
end

return Seed
