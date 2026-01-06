-- Communication protocol for turtle swarm coordination
-- Uses rednet for inter-computer communication

local comm = {}

-- Protocol message types
comm.MSG_TYPES = {
    REQUEST_MINING = "REQUEST_MINING",
    ASSIGN_TURTLE = "ASSIGN_TURTLE",
    TURTLE_STATUS = "TURTLE_STATUS",
    PATH_UPDATE = "PATH_UPDATE",
    MINING_COMPLETE = "MINING_COMPLETE",
    RESOURCE_DELIVERY = "RESOURCE_DELIVERY",
    HEARTBEAT = "HEARTBEAT",
    MONITOR_UPDATE = "MONITOR_UPDATE",
    MONITOR_REGISTER = "MONITOR_REGISTER"
}

-- Initialize rednet (must be called before using communication)
function comm.init()
    -- Try to find modem on any side
    local sides = {"left", "right", "top", "bottom", "front", "back"}
    for _, side in ipairs(sides) do
        if peripheral.getType(side) == "modem" then
            rednet.open(side)
            return true
        end
    end
    
    -- Fallback: try peripheral.find for wrapped modems
    local modem = peripheral.find("modem")
    if modem then
        -- If we have a wrapped peripheral, we need to find its side
        -- This is a fallback - ideally modems should be on a known side
        for _, side in ipairs(sides) do
            if peripheral.getType(side) == "modem" then
                rednet.open(side)
                return true
            end
        end
    end
    
    error("No modem found! Turtles need modems for swarm coordination.")
end

-- Send a message to a specific computer ID
function comm.send(targetID, messageType, data)
    local message = {
        type = messageType,
        data = data,
        sender = os.getComputerID(),
        timestamp = os.clock()
    }
    rednet.send(targetID, message)
end

-- Broadcast a message to all computers on the network
function comm.broadcast(messageType, data)
    local message = {
        type = messageType,
        data = data,
        sender = os.getComputerID(),
        timestamp = os.clock()
    }
    rednet.broadcast(message)
end

-- Receive a message with optional timeout
function comm.receive(timeout)
    local id, message = rednet.receive(timeout)
    return id, message
end

-- Close rednet connection
function comm.close()
    rednet.close()
end

return comm

