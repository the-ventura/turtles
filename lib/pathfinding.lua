-- Pathfinding utilities for turtle navigation
-- Helps turtles avoid overlapping paths

local pathfinding = {}

-- Check if a coordinate is in a list of occupied paths
function pathfinding.isOccupied(coord, occupiedPaths)
    for _, path in ipairs(occupiedPaths) do
        for _, pathCoord in ipairs(path) do
            if pathCoord.x == coord.x and pathCoord.y == coord.y and pathCoord.z == coord.z then
                return true
            end
        end
    end
    return false
end

-- Find a safe starting position that doesn't overlap with other turtles
-- Returns a coordinate offset from origin
function pathfinding.findSafeStart(occupiedPaths, spacing)
    spacing = spacing or 5  -- Default 5 block spacing between turtles
    
    local attempts = 0
    local maxAttempts = 100
    
    while attempts < maxAttempts do
        -- Try positions in a spiral pattern
        local radius = math.floor(attempts / 4) + 1
        local angle = (attempts % 4) * math.pi / 2
        
        local x = math.floor(math.cos(angle) * radius * spacing)
        local z = math.floor(math.sin(angle) * radius * spacing)
        local coord = {x = x, y = 0, z = z}
        
        if not pathfinding.isOccupied(coord, occupiedPaths) then
            return coord
        end
        
        attempts = attempts + 1
    end
    
    -- Fallback: return a random position far enough away
    return {x = spacing * 10, y = 0, z = spacing * 10}
end

-- Calculate path from start to target, avoiding occupied areas
function pathfinding.calculatePath(start, target, occupiedPaths)
    local path = {}
    local current = {x = start.x, y = start.y, z = start.z}
    
    -- Simple A* pathfinding (simplified for turtle movement)
    while not (current.x == target.x and current.y == target.y and current.z == target.z) do
        table.insert(path, {x = current.x, y = current.y, z = current.z})
        
        -- Move towards target, avoiding occupied spaces
        local bestMove = nil
        local bestDistance = math.huge
        
        -- Try all 6 directions (up, down, north, south, east, west)
        local directions = {
            {x = 0, y = 1, z = 0},   -- up
            {x = 0, y = -1, z = 0},  -- down
            {x = 0, y = 0, z = -1},  -- north
            {x = 0, y = 0, z = 1},   -- south
            {x = 1, y = 0, z = 0},   -- east
            {x = -1, y = 0, z = 0}   -- west
        }
        
        for _, dir in ipairs(directions) do
            local nextPos = {
                x = current.x + dir.x,
                y = current.y + dir.y,
                z = current.z + dir.z
            }
            
            if not pathfinding.isOccupied(nextPos, occupiedPaths) then
                local distance = math.abs(nextPos.x - target.x) + 
                                math.abs(nextPos.y - target.y) + 
                                math.abs(nextPos.z - target.z)
                
                if distance < bestDistance then
                    bestDistance = distance
                    bestMove = nextPos
                end
            end
        end
        
        if bestMove then
            current = bestMove
        else
            -- If no safe move found, try anyway (might overlap)
            -- Prioritize Y movement to reach target height
            if current.y < target.y then
                current.y = current.y + 1
            elseif current.y > target.y then
                current.y = current.y - 1
            elseif current.x < target.x then
                current.x = current.x + 1
            elseif current.x > target.x then
                current.x = current.x - 1
            elseif current.z < target.z then
                current.z = current.z + 1
            elseif current.z > target.z then
                current.z = current.z - 1
            end
        end
    end
    
    table.insert(path, {x = target.x, y = target.y, z = target.z})
    return path
end

return pathfinding

