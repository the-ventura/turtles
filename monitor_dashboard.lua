-- Monitor Dashboard for Mining Turtle Swarm
-- Displays request fulfillment status and turtle positions on a map

local comm = require("lib/comm")
local monitor_utils = require("lib/monitor_utils")
local coords = require("lib/coords")

-- Dashboard state
local requests = {}  -- {requestID = {mineral, amount, collected, turtles, status}}
local turtles = {}    -- {turtleID = {position, status, requestID, lastUpdate}}
local coordinatorID = nil
local monitor = nil
local width, height = 0, 0

-- Map configuration
local MAP_SIZE = 50  -- 50x50 block area to display
local MAP_ORIGIN = {x = 0, y = 0, z = 0}  -- Center of map
local MAP_SCALE = 1  -- Blocks per character (1 = 1:1, 2 = 2 blocks per char)

-- Initialize dashboard
function init()
    print("Initializing Monitor Dashboard...")
    
    if not comm.init() then
        error("Failed to initialize communication!")
    end
    
    monitor = monitor_utils.init()
    width, height = monitor.getSize()
    
    print("Monitor Dashboard ready! Computer ID: " .. os.getComputerID())
    print("Monitor size: " .. width .. "x" .. height)
    
    -- Register with coordinator
    comm.broadcast(comm.MSG_TYPES.MONITOR_REGISTER, {
        monitorID = os.getComputerID()
    })
    
    -- Initial display
    drawDashboard()
end

-- Update request data
function updateRequest(requestID, data)
    if not requests[requestID] then
        requests[requestID] = {
            id = requestID,
            mineral = data.mineral or "unknown",
            amount = data.amount or 0,
            collected = data.collected or 0,
            turtles = data.turtles or {},
            status = data.status or "active",
            timestamp = os.clock()
        }
    else
        if data.mineral then requests[requestID].mineral = data.mineral end
        if data.amount then requests[requestID].amount = data.amount end
        if data.collected then requests[requestID].collected = data.collected end
        if data.turtles then requests[requestID].turtles = data.turtles end
        if data.status then requests[requestID].status = data.status end
        requests[requestID].lastUpdate = os.clock()
    end
end

-- Update turtle data
function updateTurtle(turtleID, data)
    if not turtles[turtleID] then
        turtles[turtleID] = {
            id = turtleID,
            position = data.position or {x = 0, y = 0, z = 0},
            status = data.status or "idle",
            requestID = data.requestID,
            lastUpdate = os.clock()
        }
    else
        if data.position then turtles[turtleID].position = data.position end
        if data.status then turtles[turtleID].status = data.status end
        if data.requestID then turtles[turtleID].requestID = data.requestID end
        turtles[turtleID].lastUpdate = os.clock()
    end
end

-- Draw the main dashboard
function drawDashboard()
    monitor.clear()
    monitor.setBackgroundColor(colors.black)
    monitor.setTextColor(colors.white)
    
    -- Header
    monitor.setCursorPos(1, 1)
    monitor.setTextColor(colors.cyan)
    monitor.write("=== Mining Turtle Swarm Dashboard ===")
    
    local timeStr = string.format("Time: %.1fs", os.clock())
    monitor.setCursorPos(width - string.len(timeStr), 1)
    monitor.write(timeStr)
    
    -- Draw sections
    local requestY = 3
    local mapY = 3
    local mapX = math.floor(width * 0.6)  -- Map takes 60% of width
    local requestWidth = mapX - 2
    
    -- Request status section
    drawRequestSection(1, requestY, requestWidth, height - requestY - 1)
    
    -- Map section
    drawMapSection(mapX, mapY, width - mapX, height - mapY - 1)
    
    monitor.setCursorPos(1, height)
    monitor.setTextColor(colors.gray)
    monitor.write("Press Ctrl+T to terminate")
end

-- Draw request status section
function drawRequestSection(x, y, w, h)
    monitor.setBackgroundColor(colors.black)
    monitor.setTextColor(colors.yellow)
    monitor.setCursorPos(x, y)
    monitor.write("Active Requests:")
    
    local requestList = {}
    for id, req in pairs(requests) do
        table.insert(requestList, req)
    end
    
    -- Sort by timestamp (newest first)
    table.sort(requestList, function(a, b)
        return (a.timestamp or 0) > (b.timestamp or 0)
    end)
    
    local currentY = y + 2
    local maxRequests = math.min(#requestList, math.floor((h - 2) / 4))
    
    for i = 1, maxRequests do
        local req = requestList[i]
        local lineY = currentY + (i - 1) * 4
        
        -- Request header
        monitor.setBackgroundColor(colors.black)
        monitor.setTextColor(colors.white)
        monitor.setCursorPos(x + 1, lineY)
        local statusColor = colors.green
        if req.status == "active" then
            statusColor = colors.yellow
        elseif req.status == "complete" then
            statusColor = colors.green
        end
        
        monitor.setTextColor(statusColor)
        local header = string.format("[%s] %s - %d", 
            req.status:sub(1, 1):upper(), req.mineral, req.amount)
        monitor.write(header:sub(1, w - 2))
        
        -- Progress bar
        if req.amount > 0 then
            monitor_utils.drawProgressBar(monitor, x + 1, lineY + 1, w - 2, 
                req.collected, req.amount, "")
        end
        
        -- Turtle count
        monitor.setBackgroundColor(colors.black)
        monitor.setTextColor(colors.gray)
        monitor.setCursorPos(x + 1, lineY + 2)
        local turtleCount = 0
        for tid, t in pairs(turtles) do
            if t.requestID == req.id then
                turtleCount = turtleCount + 1
            end
        end
        monitor.write(string.format("Turtles: %d", turtleCount))
    end
    
    -- Summary
    if #requestList > maxRequests then
        monitor.setCursorPos(x + 1, y + h - 1)
        monitor.setTextColor(colors.gray)
        monitor.write(string.format("... and %d more requests", #requestList - maxRequests))
    end
end

-- Draw map section
function drawMapSection(x, y, w, h)
    monitor.setBackgroundColor(colors.black)
    monitor.setTextColor(colors.yellow)
    monitor.setCursorPos(x, y)
    monitor.write("Turtle Map:")
    
    -- Clear map area
    monitor_utils.clearArea(monitor, x, y + 1, w, h - 1)
    
    -- Draw map grid (simplified - just show turtle positions)
    local mapStartX = x + 1
    local mapStartY = y + 2
    local mapWidth = w - 2
    local mapHeight = h - 3
    
    -- Draw origin marker
    monitor.setBackgroundColor(colors.black)
    monitor.setTextColor(colors.white)
    local originX = mapStartX + math.floor(mapWidth / 2)
    local originY = mapStartY + math.floor(mapHeight / 2)
    monitor.setCursorPos(originX, originY)
    monitor.write("+")
    
    -- Draw turtles
    local activeTurtleCount = 0
    for turtleID, turtle in pairs(turtles) do
        if turtle.status ~= "idle" and turtle.position then
            activeTurtleCount = activeTurtleCount + 1
            
            -- Calculate position on map
            local relX = turtle.position.x - MAP_ORIGIN.x
            local relZ = turtle.position.z - MAP_ORIGIN.z
            
            -- Scale to map size
            local mapX = originX + math.floor(relX / MAP_SCALE)
            local mapZ = originY + math.floor(relZ / MAP_SCALE)
            
            -- Check if within map bounds
            if mapX >= mapStartX and mapX < mapStartX + mapWidth and
               mapZ >= mapStartY and mapZ < mapStartY + mapHeight then
                
                -- Choose color based on status
                local color = colors.white
                if turtle.status == "mining" then
                    color = colors.orange
                elseif turtle.status == "returning" then
                    color = colors.green
                elseif turtle.status == "assigned" then
                    color = colors.blue
                end
                
                monitor.setBackgroundColor(colors.black)
                monitor.setTextColor(color)
                monitor.setCursorPos(mapX, mapZ)
                
                -- Use different symbols for different statuses
                local symbol = "T"
                if turtle.status == "mining" then
                    symbol = "M"
                elseif turtle.status == "returning" then
                    symbol = "R"
                end
                
                monitor.write(symbol)
            end
        end
    end
    
    -- Draw legend
    local legendY = y + h - 6
    monitor.setBackgroundColor(colors.black)
    monitor.setTextColor(colors.gray)
    monitor.setCursorPos(x + 1, legendY)
    monitor.write("Legend:")
    monitor.setCursorPos(x + 1, legendY + 1)
    monitor.setTextColor(colors.blue)
    monitor.write("A")
    monitor.setTextColor(colors.white)
    monitor.write("=Assigned ")
    monitor.setTextColor(colors.orange)
    monitor.write("M")
    monitor.setTextColor(colors.white)
    monitor.write("=Mining")
    monitor.setCursorPos(x + 1, legendY + 2)
    monitor.setTextColor(colors.green)
    monitor.write("R")
    monitor.setTextColor(colors.white)
    monitor.write("=Returning +")
    monitor.setTextColor(colors.white)
    monitor.write("=Origin")
    
    -- Active turtle count
    monitor.setCursorPos(x + 1, legendY + 4)
    monitor.setTextColor(colors.cyan)
    monitor.write(string.format("Active Turtles: %d", activeTurtleCount))
end

-- Handle incoming messages
function handleMessage(senderID, message)
    if message.type == comm.MSG_TYPES.MONITOR_UPDATE then
        -- Coordinator is sending us an update
        local data = message.data
        
        if data.requests then
            for id, reqData in pairs(data.requests) do
                updateRequest(id, reqData)
            end
        end
        
        if data.turtles then
            for id, turtleData in pairs(data.turtles) do
                updateTurtle(id, turtleData)
            end
        end
        
        coordinatorID = senderID
        drawDashboard()
        
    elseif message.type == comm.MSG_TYPES.TURTLE_STATUS then
        -- Direct turtle status update
        updateTurtle(senderID, message.data)
        drawDashboard()
        
    elseif message.type == comm.MSG_TYPES.RESOURCE_DELIVERY then
        -- Resource delivery update
        if message.data.requestID then
            local req = requests[message.data.requestID]
            if req then
                req.collected = (req.collected or 0) + (message.data.items or 0)
                drawDashboard()
            end
        end
    end
end

-- Clean up old data
function cleanupOldData()
    local currentTime = os.clock()
    local maxAge = 300  -- 5 minutes
    
    -- Remove old requests
    for id, req in pairs(requests) do
        if req.status == "complete" and 
           (currentTime - (req.lastUpdate or req.timestamp or 0)) > maxAge then
            requests[id] = nil
        end
    end
    
    -- Remove old/inactive turtles
    for id, turtle in pairs(turtles) do
        if (currentTime - (turtle.lastUpdate or 0)) > maxAge then
            turtles[id] = nil
        end
    end
end

-- Main event loop
function main()
    init()
    
    local lastCleanup = os.clock()
    local lastUpdate = os.clock()
    
    while true do
        local senderID, message = comm.receive(0.5)  -- 0.5 second timeout
        
        if message then
            handleMessage(senderID, message)
        end
        
        -- Periodic cleanup
        if os.clock() - lastCleanup > 30 then  -- Every 30 seconds
            cleanupOldData()
            lastCleanup = os.clock()
        end
        
        -- Periodic redraw (in case of missed updates)
        if os.clock() - lastUpdate > 2 then  -- Every 2 seconds
            drawDashboard()
            lastUpdate = os.clock()
        end
    end
end

-- Run main loop
main()

