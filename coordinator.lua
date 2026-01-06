-- Main coordinator for mining turtle swarm
-- Handles requests, allocates turtles, and tracks resources

local minerals = require("lib/minerals")
local comm = require("lib/comm")
local pathfinding = require("lib/pathfinding")

-- Configuration
local TURTLE_SPACING = 5  -- Blocks between turtle starting positions
local MAX_TURTLES_PER_REQUEST = 10

-- State
local activeRequests = {}  -- {requestID = {mineral, amount, turtles, collected}}
local activeTurtles = {}   -- {turtleID = {requestID, path, status, position}}
local turtlePaths = {}     -- List of all active paths for collision avoidance
local origin = {x = 0, y = 0, z = 0}  -- Base position (where coordinator is)
local registeredMonitors = {}  -- {monitorID = true}

-- Initialize the coordinator
function init()
    print("Initializing Mining Turtle Coordinator...")
    
    if not comm.init() then
        error("Failed to initialize communication!")
    end
    
    print("Coordinator ready! Computer ID: " .. os.getComputerID())
    print("Waiting for mining requests...")
end

-- Generate a unique request ID
function generateRequestID()
    return os.getComputerID() .. "_" .. os.clock()
end

-- Calculate how many turtles to allocate for a request
function calculateTurtleCount(amount, mineral)
    -- Rough estimate: 1 turtle per 32 items (adjust based on experience)
    local turtles = math.ceil(amount / 32)
    return math.min(turtles, MAX_TURTLES_PER_REQUEST)
end

-- Process a new mining request
function processRequest(mineral, amount)
    if not minerals.isValidMineral(mineral) then
        return false, "Invalid mineral: " .. tostring(mineral)
    end
    
    local requestID = generateRequestID()
    local turtleCount = calculateTurtleCount(amount, mineral)
    
    local request = {
        id = requestID,
        mineral = mineral,
        amount = amount,
        turtles = {},
        collected = 0,
        status = "active"
    }
    
    activeRequests[requestID] = request
    
    print(string.format("New request: %d %s (allocating %d turtles)", 
          amount, mineral, turtleCount))
    
    -- Allocate turtles
    for i = 1, turtleCount do
        allocateTurtle(requestID, mineral, i)
    end
    
    -- Send update to monitors
    sendMonitorUpdate()
    
    return true, requestID
end

-- Allocate a turtle for a mining task
function allocateTurtle(requestID, mineral, turtleIndex)
    local mineralData = minerals.getMineralData(mineral)
    local targetHeight = mineralData.idealHeight
    
    -- Find a safe starting position
    local startOffset = pathfinding.findSafeStart(turtlePaths, TURTLE_SPACING)
    local startPos = {
        x = origin.x + startOffset.x,
        y = targetHeight,
        z = origin.z + startOffset.z
    }
    
    -- Calculate path to mining area (simplified: just go to start position)
    local path = {startPos}
    
    -- Register turtle path
    table.insert(turtlePaths, path)
    
    local turtleInfo = {
        requestID = requestID,
        path = path,
        status = "assigned",
        startPos = startPos,
        mineral = mineral
    }
    
    -- Broadcast assignment (turtles will pick it up)
    comm.broadcast(comm.MSG_TYPES.ASSIGN_TURTLE, {
        requestID = requestID,
        turtleIndex = turtleIndex,
        mineral = mineral,
        targetHeight = targetHeight,
        startPos = startPos,
        amount = activeRequests[requestID].amount
    })
    
    print(string.format("Assigned turtle %d for request %s at %s", 
          turtleIndex, requestID, 
          string.format("(%d, %d, %d)", startPos.x, startPos.y, startPos.z)))
end

-- Handle turtle status updates
function handleTurtleStatus(turtleID, status, data)
    if not activeTurtles[turtleID] then
        activeTurtles[turtleID] = {}
    end
    
    activeTurtles[turtleID].status = status
    activeTurtles[turtleID].lastUpdate = os.clock()
    
    if data then
        if data.position then
            activeTurtles[turtleID].position = data.position
        end
        if data.requestID then
            activeTurtles[turtleID].requestID = data.requestID
        end
        if data.path then
            activeTurtles[turtleID].path = data.path
        end
    end
    
    if status == "mining" and data and data.path then
        -- Update global path list
        table.insert(turtlePaths, data.path)
    end
    
    if status == "returning" then
        print(string.format("Turtle %d is returning with resources", turtleID))
    end
    
    -- Send update to monitors
    sendMonitorUpdate()
end

-- Handle resource delivery
function handleResourceDelivery(turtleID, requestID, items)
    if not activeRequests[requestID] then
        print("Warning: Received delivery for unknown request " .. requestID)
        return
    end
    
    local request = activeRequests[requestID]
    request.collected = request.collected + items
    
    print(string.format("Received %d items for request %s (Total: %d/%d)", 
          items, requestID, request.collected, request.amount))
    
    -- Check if request is complete
    if request.collected >= request.amount then
        request.status = "complete"
        print(string.format("Request %s COMPLETE! Collected %d/%d %s", 
              requestID, request.collected, request.amount, request.mineral))
        
        -- Clean up turtle paths
        cleanupRequest(requestID)
    end
    
    -- Send update to monitors
    sendMonitorUpdate()
end

-- Clean up completed request
function cleanupRequest(requestID)
    -- Remove turtle paths associated with this request
    for i = #turtlePaths, 1, -1 do
        -- Simple cleanup: remove old paths (in real implementation, track which paths belong to which request)
        if os.clock() - (turtlePaths[i].timestamp or 0) > 300 then  -- 5 minutes old
            table.remove(turtlePaths, i)
        end
    end
end

-- Send status update to all registered monitors
function sendMonitorUpdate()
    if next(registeredMonitors) == nil then
        return  -- No monitors registered
    end
    
    -- Prepare request data
    local requestData = {}
    for id, req in pairs(activeRequests) do
        requestData[id] = {
            mineral = req.mineral,
            amount = req.amount,
            collected = req.collected,
            status = req.status,
            turtles = {}
        }
    end
    
    -- Prepare turtle data
    local turtleData = {}
    for id, turtle in pairs(activeTurtles) do
        turtleData[id] = {
            position = turtle.position or {x = 0, y = 0, z = 0},
            status = turtle.status or "idle",
            requestID = turtle.requestID
        }
    end
    
    -- Send to all registered monitors
    for monitorID, _ in pairs(registeredMonitors) do
        comm.send(monitorID, comm.MSG_TYPES.MONITOR_UPDATE, {
            requests = requestData,
            turtles = turtleData
        })
    end
end

-- Main event loop
function main()
    init()
    
    while true do
        local senderID, message = comm.receive(1)  -- 1 second timeout
        
        if message then
            if message.type == comm.MSG_TYPES.REQUEST_MINING then
                local success, result = processRequest(
                    message.data.mineral, 
                    message.data.amount
                )
                if success then
                    comm.send(senderID, "REQUEST_ACCEPTED", {requestID = result})
                else
                    comm.send(senderID, "REQUEST_REJECTED", {reason = result})
                end
                
            elseif message.type == comm.MSG_TYPES.TURTLE_STATUS then
                handleTurtleStatus(senderID, message.data.status, message.data)
                
            elseif message.type == comm.MSG_TYPES.RESOURCE_DELIVERY then
                handleResourceDelivery(
                    senderID, 
                    message.data.requestID, 
                    message.data.items
                )
                
            elseif message.type == comm.MSG_TYPES.PATH_UPDATE then
                -- Update turtle path information
                if activeTurtles[senderID] then
                    activeTurtles[senderID].path = message.data.path
                    if message.data.position then
                        activeTurtles[senderID].position = message.data.position
                    end
                end
                sendMonitorUpdate()
                
            elseif message.type == comm.MSG_TYPES.MONITOR_REGISTER then
                -- A monitor is registering
                registeredMonitors[senderID] = true
                print("Monitor registered: " .. senderID)
                -- Send initial update
                sendMonitorUpdate()
            end
        end
        
        -- Periodic status updates
        if os.clock() % 10 < 0.1 then  -- Every ~10 seconds
            printStatus()
            sendMonitorUpdate()  -- Update monitors periodically
        end
    end
end

-- Print current status
function printStatus()
    local activeCount = 0
    for _, req in pairs(activeRequests) do
        if req.status == "active" then
            activeCount = activeCount + 1
        end
    end
    
    if activeCount > 0 then
        print(string.format("Status: %d active requests, %d active turtles", 
              activeCount, #activeTurtles))
    end
end

-- Command interface for manual requests
function handleCommand(command, ...)
    local args = {...}
    
    if command == "mine" and #args >= 2 then
        local mineral = args[1]
        local amount = tonumber(args[2])
        if amount then
            processRequest(mineral, amount)
        else
            print("Invalid amount: " .. tostring(args[2]))
        end
    elseif command == "status" then
        printStatus()
        for id, req in pairs(activeRequests) do
            print(string.format("  Request %s: %d/%d %s (%s)", 
                  id, req.collected, req.amount, req.mineral, req.status))
        end
    else
        print("Commands: mine <mineral> <amount>, status")
    end
end

-- Run main loop or handle command
if arg and #arg > 0 then
    handleCommand(arg[1], table.unpack(arg, 2))
else
    main()
end

