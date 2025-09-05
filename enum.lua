local Enum = {}

function Enum.contains(o, value)
    for _, v in pairs(o) do
        if v == value then
            return true
        end
    end
    return false
end

function Enum.key(o, value)
    for k, v in pairs(o) do
        if v == value then
            return k
        end
    end
    return nil
end

return Enum
