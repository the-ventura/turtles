-- Individual mining turtle program
-- Handles navigation, mining, and resource collection

local minerals = require("lib/minerals")
local comm = require("lib/comm")
local coords = require("lib/coords")
local pathfinding = require("lib/pathfinding")

-- Turtle state
local turtleID = os.getComputerID()
local currentAssignment = nil
local currentPosition = {x = 0, y = 0, z = 0}
local facing = 0  -- 0=north, 1=east, 2=south, 3=west
local inventory = {}
local occupiedPaths = {}  -- Paths from other turtles

-- Initialize turtle
function init()
    print("Initializing Mining Turtle " .. turtleID .. "...")
    
    if not comm.init() then
        error("No modem found! Turtles need modems for coordination.")
    end
    
    -- Get starting position (assume starting at origin)
    currentPosition = {x = 0, y = 0, z = 0}
    
    print("Turtle ready! Waiting for assignments...")
end

-- Send position update to coordinator
function sendPositionUpdate()
    if currentAssignment then
        comm.broadcast(comm.MSG_TYPES.PATH_UPDATE, {
            turtleID = turtleID,
            position = {x = currentPosition.x, y = currentPosition.y, z = currentPosition.z},
            path = {{x = currentPosition.x, y = currentPosition.y, z = currentPosition.z}},
            requestID = currentAssignment.requestID
        })
    end
end

-- Movement functions with position tracking
function moveForward()
    if turtle.forward() then
        if facing == 0 then currentPosition.z = currentPosition.z - 1
        elseif facing == 1 then currentPosition.x = currentPosition.x + 1
        elseif facing == 2 then currentPosition.z = currentPosition.z + 1
        elseif facing == 3 then currentPosition.x = currentPosition.x - 1
        end
        sendPositionUpdate()
        return true
    end
    return false
end

function moveBack()
    if turtle.back() then
        if facing == 0 then currentPosition.z = currentPosition.z + 1
        elseif facing == 1 then currentPosition.x = currentPosition.x - 1
        elseif facing == 2 then currentPosition.z = currentPosition.z - 1
        elseif facing == 3 then currentPosition.x = currentPosition.x + 1
        end
        sendPositionUpdate()
        return true
    end
    return false
end

function moveUp()
    if turtle.up() then
        currentPosition.y = currentPosition.y + 1
        sendPositionUpdate()
        return true
    end
    return false
end

function moveDown()
    if turtle.down() then
        currentPosition.y = currentPosition.y - 1
        sendPositionUpdate()
        return true
    end
    return false
end

function turnLeft()
    turtle.turnLeft()
    facing = (facing - 1) % 4
end

function turnRight()
    turtle.turnRight()
    facing = (facing + 1) % 4
end

-- Check if turtle has enough fuel
function checkFuel()
    local fuel = turtle.getFuelLevel()
    if fuel == "unlimited" then
        return true
    end
    if fuel < 10 then
        print("Warning: Low fuel (" .. fuel .. "). Consider refueling.")
        return false
    end
    return true
end

-- Navigate to a target position
function navigateTo(target)
    local attempts = 0
    local maxAttempts = 1000
    
    while not coords.equals(currentPosition, target) and attempts < maxAttempts do
        attempts = attempts + 1
        
        -- Check fuel periodically
        if attempts % 10 == 0 and not checkFuel() then
            print("Warning: Low fuel during navigation!")
        end
        
        -- Move vertically first
        if currentPosition.y < target.y then
            if not moveUp() then
                -- Try to dig up
                turtle.digUp()
                sleep(0.1)
                moveUp()
            end
        elseif currentPosition.y > target.y then
            if not moveDown() then
                -- Try to dig down
                turtle.digDown()
                sleep(0.1)
                moveDown()
            end
        -- Move horizontally
        elseif currentPosition.x < target.x then
            -- Face east
            while facing ~= 1 do
                turnRight()
            end
            if not moveForward() then
                turtle.dig()
                sleep(0.1)
                moveForward()
            end
        elseif currentPosition.x > target.x then
            -- Face west
            while facing ~= 3 do
                turnRight()
            end
            if not moveForward() then
                turtle.dig()
                sleep(0.1)
                moveForward()
            end
        elseif currentPosition.z < target.z then
            -- Face south
            while facing ~= 2 do
                turnRight()
            end
            if not moveForward() then
                turtle.dig()
                sleep(0.1)
                moveForward()
            end
        elseif currentPosition.z > target.z then
            -- Face north
            while facing ~= 0 do
                turnRight()
            end
            if not moveForward() then
                turtle.dig()
                sleep(0.1)
                moveForward()
            end
        end
        
        sleep(0.1)
    end
    
    return attempts < maxAttempts
end

-- Check if block in front is the target mineral
function isTargetMineral()
    local success, data = turtle.inspect()
    if success and data then
        local mineralData = minerals.getMineralData(currentAssignment.mineral)
        return data.name == mineralData.blockName
    end
    return false
end

-- Mine a tunnel until finding the target mineral
function mineTunnel(targetHeight)
    local mineralData = minerals.getMineralData(currentAssignment.mineral)
    local targetBlock = mineralData.blockName
    local found = false
    local mined = 0
    local maxDistance = 100  -- Maximum tunnel length
    
    print(string.format("Starting tunnel at height %d, looking for %s", 
          targetHeight, currentAssignment.mineral))
    
    -- Navigate to target height if not already there
    if currentPosition.y ~= targetHeight then
        local target = coords.copy(currentPosition)
        target.y = targetHeight
        navigateTo(target)
    end
    
    -- Start mining forward
    local distance = 0
    while not found and distance < maxDistance do
        -- Check if we found the target mineral
        if isTargetMineral() then
            found = true
            print("Found " .. currentAssignment.mineral .. "!")
            break
        end
        
        -- Dig forward
        if turtle.dig() then
            mined = mined + 1
        end
        
        -- Move forward
        if moveForward() then
            distance = distance + 1
        else
            -- Can't move, might be blocked
            break
        end
        
        -- Check sides for ore
        turtle.turnLeft()
        if isTargetMineral() then
            found = true
            turtle.dig()
            print("Found " .. currentAssignment.mineral .. " to the side!")
        end
        turtle.turnRight()
        
        turtle.turnRight()
        if isTargetMineral() then
            found = true
            turtle.dig()
            print("Found " .. currentAssignment.mineral .. " to the side!")
        end
        turtle.turnLeft()
        
        -- Update coordinator with path (position update is sent by moveForward)
        -- Additional update every few blocks for better tracking
        if distance % 5 == 0 then
            sendPositionUpdate()
        end
        
        sleep(0.1)
    end
    
    return found, distance
end

-- Mine out a vein of the target mineral
function mineVein()
    local mineralData = minerals.getMineralData(currentAssignment.mineral)
    local targetBlock = mineralData.blockName
    local collected = 0
    local maxVeinSize = 50  -- Prevent infinite loops
    
    local function mineBlock()
        if turtle.dig() then
            collected = collected + 1
            sleep(0.2)
        end
    end
    
    -- Mine current position
    if turtle.digDown() then
        collected = collected + 1
    end
    
    -- Mine in all directions (simple vein mining)
    local directions = {"forward", "up", "down"}
    for _, dir in ipairs(directions) do
        local success, data = turtle.inspect(dir == "forward" and nil or dir)
        if success and data and data.name == targetBlock then
            if dir == "forward" then
                mineBlock()
            elseif dir == "up" then
                if turtle.digUp() then
                    collected = collected + 1
                end
            elseif dir == "down" then
                if turtle.digDown() then
                    collected = collected + 1
                end
            end
        end
    end
    
    return collected
end

-- Collect resources from inventory
function countResources()
    local mineralData = minerals.getMineralData(currentAssignment.mineral)
    local oreName = mineralData.oreName
    local count = 0
    
    for i = 1, 16 do
        local item = turtle.getItemDetail(i)
        if item then
            -- Count items that match the ore name
            if string.find(item.name, oreName) or 
               string.find(item.name, currentAssignment.mineral) then
                count = count + item.count
            end
        end
    end
    
    return count
end

-- Return to origin
function returnToOrigin()
    print("Returning to origin...")
    local origin = {x = 0, y = 0, z = 0}
    navigateTo(origin)
    
    -- Face north (default orientation)
    while facing ~= 0 do
        turnRight()
    end
end

-- Handle mining assignment
function handleAssignment(assignment)
    currentAssignment = assignment
    print(string.format("Received assignment: Mine %d %s at height %d", 
          assignment.amount, assignment.mineral, assignment.targetHeight))
    
    -- Update status
    comm.broadcast(comm.MSG_TYPES.TURTLE_STATUS, {
        status = "assigned",
        assignment = assignment
    })
    
        -- Navigate to start position
        print("Navigating to start position...")
        if navigateTo(assignment.startPos) then
            comm.broadcast(comm.MSG_TYPES.TURTLE_STATUS, {
                status = "mining",
                position = {x = currentPosition.x, y = currentPosition.y, z = currentPosition.z},
                requestID = assignment.requestID
            })
            sendPositionUpdate()
        
        -- Mine tunnel until finding mineral
        local found, distance = mineTunnel(assignment.targetHeight)
        
        if found then
            -- Mine the vein
            print("Mining vein...")
            local collected = mineVein()
            local totalCollected = countResources()
            
            print(string.format("Collected %d items (total in inventory: %d)", 
                  collected, totalCollected))
            
            -- Return to origin
            returnToOrigin()
            
            -- Deliver resources
            comm.broadcast(comm.MSG_TYPES.RESOURCE_DELIVERY, {
                requestID = assignment.requestID,
                items = totalCollected,
                turtleID = turtleID
            })
            
            comm.broadcast(comm.MSG_TYPES.TURTLE_STATUS, {
                status = "idle",
                collected = totalCollected,
                position = {x = currentPosition.x, y = currentPosition.y, z = currentPosition.z}
            })
            sendPositionUpdate()
            
            currentAssignment = nil
        else
            print("Did not find " .. assignment.mineral .. " within search distance")
            returnToOrigin()
            comm.broadcast(comm.MSG_TYPES.TURTLE_STATUS, {
                status = "idle",
                found = false
            })
            currentAssignment = nil
        end
    else
        print("Failed to navigate to start position!")
        comm.broadcast(comm.MSG_TYPES.TURTLE_STATUS, {
            status = "error",
            error = "Navigation failed"
        })
        currentAssignment = nil
    end
end

-- Main event loop
function main()
    init()
    
    while true do
        local senderID, message = comm.receive(1)  -- 1 second timeout
        
        if message then
            if message.type == comm.MSG_TYPES.ASSIGN_TURTLE then
                if not currentAssignment then
                    handleAssignment(message.data)
                else
                    print("Already assigned, ignoring new assignment")
                end
                
            elseif message.type == comm.MSG_TYPES.PATH_UPDATE then
                -- Update occupied paths from other turtles
                if message.data.turtleID ~= turtleID and message.data.path then
                    table.insert(occupiedPaths, message.data.path)
                end
            end
        end
        
        -- Periodic heartbeat and position update
        if os.clock() % 2 < 0.1 then  -- Every ~2 seconds
            if currentAssignment then
                comm.broadcast(comm.MSG_TYPES.HEARTBEAT, {
                    status = "working",
                    position = {x = currentPosition.x, y = currentPosition.y, z = currentPosition.z},
                    requestID = currentAssignment.requestID
                })
                sendPositionUpdate()
            end
        end
    end
end

-- Run main loop
main()

