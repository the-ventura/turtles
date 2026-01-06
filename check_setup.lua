-- Setup verification script
-- Checks if all required components are available

print("=== Mining Turtle Swarm Setup Check ===")
print("")

-- Check if we're on a turtle or computer
local isTurtle = turtle ~= nil
local deviceType = isTurtle and "Turtle" or "Computer"
print("Device Type: " .. deviceType)
print("Computer ID: " .. os.getComputerID())
print("")

-- Check for modem
print("Checking for modem...")
local modemFound = false
local modemSide = nil
local sides = {"left", "right", "top", "bottom", "front", "back"}

for _, side in ipairs(sides) do
    if peripheral.getType(side) == "modem" then
        modemFound = true
        modemSide = side
        print("  ✓ Modem found on side: " .. side)
        break
    end
end

if not modemFound then
    print("  ✗ No modem found! You need a wireless modem.")
    print("    Place a wireless modem on any side of this device.")
else
    -- Test rednet
    print("")
    print("Testing rednet communication...")
    rednet.open(modemSide)
    print("  ✓ Rednet opened successfully")
    rednet.close()
end

-- Check for required libraries
print("")
print("Checking for required libraries...")
local libs = {"lib/minerals", "lib/coords", "lib/comm", "lib/pathfinding"}
local allLibsFound = true

for _, lib in ipairs(libs) do
    local success, result = pcall(require, lib)
    if success then
        print("  ✓ " .. lib .. ".lua found")
    else
        print("  ✗ " .. lib .. ".lua NOT found: " .. tostring(result))
        allLibsFound = false
    end
end

-- Check turtle-specific requirements
if isTurtle then
    print("")
    print("Checking turtle-specific requirements...")
    
    -- Check for fuel
    local fuelLevel = turtle.getFuelLevel()
    if fuelLevel == "unlimited" then
        print("  ✓ Fuel: Unlimited")
    elseif fuelLevel > 100 then
        print("  ✓ Fuel: " .. fuelLevel .. " (sufficient)")
    else
        print("  ⚠ Fuel: " .. fuelLevel .. " (low - consider refueling)")
    end
    
    -- Check inventory
    local freeSlots = 0
    for i = 1, 16 do
        if turtle.getItemCount(i) == 0 then
            freeSlots = freeSlots + 1
        end
    end
    print("  ✓ Free inventory slots: " .. freeSlots .. "/16")
    
    -- Check for tools
    local hasTool = false
    for i = 1, 16 do
        local item = turtle.getItemDetail(i)
        if item then
            local name = item.name:lower()
            if name:find("pickaxe") or name:find("shovel") then
                hasTool = true
                break
            end
        end
    end
    
    if turtle.getItemDetail(1) then
        local mainTool = turtle.getItemDetail(1).name:lower()
        if mainTool:find("pickaxe") or mainTool:find("shovel") then
            hasTool = true
        end
    end
    
    if hasTool then
        print("  ✓ Mining tool detected")
    else
        print("  ⚠ No mining tool detected - turtles need pickaxes!")
    end
end

-- Summary
print("")
print("=== Summary ===")
if modemFound and allLibsFound then
    print("✓ Setup looks good! You should be able to run the system.")
    if isTurtle then
        print("  Run: turtle_miner.lua")
    else
        print("  Run: coordinator.lua (for coordinator)")
        print("  Run: request_client.lua <mineral> <amount> (for requests)")
    end
else
    print("✗ Setup incomplete. Please fix the issues above.")
end

