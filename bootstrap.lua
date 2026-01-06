--[[
Bootstrap script for Mining Turtle Swarm System
Download this first, then run it to download and install the installer

Usage:
  wget <url>/bootstrap.lua bootstrap.lua
  bootstrap.lua

Or using pastebin:
  pastebin get <id> bootstrap.lua
  bootstrap.lua
]]--

-- Configuration - Update these URLs to point to your repository
local USE_PASTEBIN = false  -- Set to true to use pastebin
local INSTALLER_URL = "https://raw.githubusercontent.com/YOUR_USERNAME/turtles/main/installer.lua"
local INSTALLER_PASTEBIN_ID = "YOUR_PASTEBIN_ID"  -- Only used if USE_PASTEBIN is true

print("=== Mining Turtle Swarm System Bootstrap ===")
print("")

-- Check for HTTP API
if not http then
    print("Error: HTTP API not available.")
    print("Make sure this computer has internet access enabled.")
    return
end

print("Downloading installer...")

local response, err
if USE_PASTEBIN then
    response, err = http.get("https://pastebin.com/raw/" .. INSTALLER_PASTEBIN_ID)
else
    response, err = http.get(INSTALLER_URL)
end

if not response then
    print("Error: Failed to download installer.")
    print("HTTP error: " .. (err or "unknown"))
    return
end

local installer_file = fs.open("installer.lua", "w")
if not installer_file then
    print("Error: Cannot write installer.lua")
    return
end

installer_file.write(response.readAll())
installer_file.close()

print("Installer downloaded successfully!")
print("")
print("Run: installer.lua help")
print("Or: setup.lua <component>")
print("")
print("Components: coordinator, turtle, monitor, all")

