-- Client program for submitting mining requests to the coordinator
-- Usage: request_client.lua <mineral> <amount> [coordinatorID]

local comm = require("lib/comm")

-- Initialize communication
if not comm.init() then
    error("No modem found! Need a modem to communicate with coordinator.")
end

-- Get command line arguments
local mineral = arg[1]
local amount = tonumber(arg[2])
local coordinatorID = tonumber(arg[3])  -- Optional: specific coordinator ID

if not mineral or not amount then
    print("Usage: request_client.lua <mineral> <amount> [coordinatorID]")
    print("Example: request_client.lua iron 64")
    print("Available minerals: iron, coal, gold, diamond, redstone, lapis, emerald, copper")
    os.exit(1)
end

print(string.format("Requesting %d %s...", amount, mineral))

-- Send request
if coordinatorID then
    -- Send to specific coordinator
    comm.send(coordinatorID, comm.MSG_TYPES.REQUEST_MINING, {
        mineral = mineral,
        amount = amount
    })
    print("Request sent to coordinator " .. coordinatorID)
else
    -- Broadcast request (any coordinator will pick it up)
    comm.broadcast(comm.MSG_TYPES.REQUEST_MINING, {
        mineral = mineral,
        amount = amount
    })
    print("Request broadcasted to network")
end

-- Wait for response
print("Waiting for response...")
local timeout = 10  -- 10 seconds
local startTime = os.clock()

while os.clock() - startTime < timeout do
    local senderID, message = comm.receive(1)
    
    if message then
        if message.type == "REQUEST_ACCEPTED" then
            print(string.format("Request ACCEPTED! Request ID: %s", 
                  message.data.requestID))
            comm.close()
            os.exit(0)
        elseif message.type == "REQUEST_REJECTED" then
            print(string.format("Request REJECTED: %s", message.data.reason))
            comm.close()
            os.exit(1)
        end
    end
end

print("No response received within timeout period.")
comm.close()
os.exit(1)

