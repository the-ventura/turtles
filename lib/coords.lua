-- Coordinate utilities for turtle navigation

local coords = {}

-- Coordinate structure: {x, y, z}
function coords.new(x, y, z)
    return {x = x or 0, y = y or 0, z = z or 0}
end

function coords.copy(coord)
    return {x = coord.x, y = coord.y, z = coord.z}
end

function coords.equals(a, b)
    return a.x == b.x and a.y == b.y and a.z == b.z
end

function coords.distance(a, b)
    return math.abs(a.x - b.x) + math.abs(a.y - b.y) + math.abs(a.z - b.z)
end

function coords.toString(coord)
    return string.format("(%d, %d, %d)", coord.x, coord.y, coord.z)
end

-- Get direction vector for moving from a to b
function coords.direction(from, to)
    local dx = to.x - from.x
    local dy = to.y - from.y
    local dz = to.z - from.z
    
    -- Normalize to -1, 0, or 1
    if dx ~= 0 then dx = dx > 0 and 1 or -1 end
    if dy ~= 0 then dy = dy > 0 and 1 or -1 end
    if dz ~= 0 then dz = dz > 0 and 1 or -1 end
    
    return {x = dx, y = dy, z = dz}
end

return coords

