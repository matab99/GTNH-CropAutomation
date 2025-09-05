return {
    target = {
        seed = nil, -- target seed species name
        value = 52, -- min seed value (gr + ga - re)
        gr = 23,    -- max seed growth stat
        ga = 31,    -- max seed gain stat
        re = 2,     -- max seed resistance stat
    },

    interfaces = {
        dislocator = { 0, 0 },
        relay = { 0, 0 },
        farm = {
            width = 6,
            height = 6,
            origin = { 0, 0 },
        }
    },

    resources = {
        energy = { 0, 0 },
        sticks = { 0, 0 },
    },

    storages = {
        target = { 0, 0 },
        mutation = { 0, 0 },
        generic = { 0, 0 },
    },
}
