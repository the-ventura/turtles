-- Quick setup wrapper for installer
-- Usage: setup.lua <component> [branch]
-- This is a convenience wrapper around installer.lua

local component = arg[1] or "help"
local branch = arg[2] or "main"

if component == "help" or component == "-h" or component == "--help" then
    print("Usage: setup.lua <component> [branch]")
    print("")
    print("Components: coordinator, turtle, monitor, all")
    print("Branches: main (default), devel")
    print("")
    print("Examples:")
    print("  setup.lua coordinator")
    print("  setup.lua turtle main")
    print("  setup.lua all devel")
    return
end

-- Run installer in install mode
shell.run("installer.lua", "install", component, branch)
