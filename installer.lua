--[[
Mining Turtle Swarm System Installer
A remote installation utility for CC:Tweaked

Usage:
  installer.lua <mode> <component> [branch]
  
Modes:
  install   - Fresh installation
  update    - Update existing installation
  check     - Check for updates
  uninstall - Remove component
  
Components:
  coordinator - Coordinator program
  turtle      - Turtle miner program
  monitor     - Monitor dashboard
  all         - All components
  installer   - Update installer itself (update only)
  
Branches:
  main (default) - Stable releases
  devel          - Development versions
]]--

local INSTALLER_VERSION = "1.0.0"

-- Configuration - Update these URLs to point to your repository
-- Option 1: GitHub raw content (recommended)
local REPO_BASE = "https://raw.githubusercontent.com/the-ventura/turtles/main/"
local MANIFEST_URL = REPO_BASE .. "install_manifest.json"

-- Option 2: Pastebin (alternative method)
local USE_PASTEBIN = false
local PASTEBIN_BASE = "https://pastebin.com/raw/"
local PASTEBIN_MANIFEST_ID = "YOUR_MANIFEST_ID"  -- Pastebin ID for manifest

-- Option 3: Custom web server
-- local REPO_BASE = "https://yourserver.com/turtles/"
-- local MANIFEST_URL = REPO_BASE .. "install_manifest.json"

local install_cache = "/.install-cache"

local opts = { ... }
local mode, component, branch

-- Color functions
local function red() term.setTextColor(colors.red) end
local function orange() term.setTextColor(colors.orange) end
local function yellow() term.setTextColor(colors.yellow) end
local function green() term.setTextColor(colors.green) end
local function cyan() term.setTextColor(colors.cyan) end
local function blue() term.setTextColor(colors.blue) end
local function white() term.setTextColor(colors.white) end
local function lgray() term.setTextColor(colors.lightGray) end

local function println(msg) print(tostring(msg)) end

-- Wait for any key
local function any_key()
    os.pullEvent("key_up")
end

-- Ask yes/no question
local function ask_y_n(question, default)
    print(question)
    if default == true then
        print(" (Y/n)? ")
    else
        print(" (y/N)? ")
    end
    local response = read()
    any_key()
    if response == "" then
        return default
    elseif response == "Y" or response == "y" then
        return true
    elseif response == "N" or response == "n" then
        return false
    else
        return nil
    end
end

-- Get option from list
local function get_opt(opt, options)
    for _, v in pairs(options) do
        if opt == v then return v end
    end
    return nil
end

-- Read local manifest
local function read_local_manifest()
    local local_ok = false
    local local_manifest = {}
    local imfile = fs.open("install_manifest.json", "r")
    if imfile ~= nil then
        local_ok, local_manifest = pcall(function()
            return textutils.unserializeJSON(imfile.readAll())
        end)
        imfile.close()
    end
    return local_ok, local_manifest
end

-- Get remote manifest
local function get_remote_manifest()
    local response, error_msg
    
    if USE_PASTEBIN then
        -- Pastebin method (if you prefer)
        response = http.get(PASTEBIN_BASE .. PASTEBIN_MANIFEST_ID)
    else
        response = http.get(MANIFEST_URL)
    end
    
    if response == nil then
        orange()
        println("Failed to get installation manifest from repository.")
        red()
        println("HTTP error: " .. (error_msg or "unknown"))
        white()
        return false, {}
    end
    
    local ok, manifest = pcall(function()
        return textutils.unserializeJSON(response.readAll())
    end)
    
    if not ok then
        red()
        println("Error parsing remote installation manifest")
        white()
    end
    
    return ok, manifest
end

-- Write install manifest
local function write_install_manifest(manifest, component)
    local versions = {
        version = manifest.version,
        component = component,
        installed = os.date("%Y-%m-%d %H:%M:%S")
    }
    
    local imfile = fs.open("install_manifest.json", "w")
    imfile.write(textutils.serializeJSON(versions))
    imfile.close()
end

-- Download file with retry
local function http_get_file(file, w_path, repo_url)
    local dl, err
    local max_retries = 3
    
    for i = 1, max_retries do
        local url = repo_url .. file
        dl, err = http.get(url)
        
        if dl then
            if i > 1 then
                green()
                println("success!")
                lgray()
            end
            
            -- Create directory if needed
            local dest_path = w_path .. file
            local dest_dir = fs.getDir(dest_path)
            if dest_dir ~= "" then
                fs.makeDir(dest_dir)
            end
            
            local f = fs.open(dest_path, "w")
            if not f then
                return 2  -- File open fail
            end
            
            local ok, msg = pcall(function()
                f.write(dl.readAll())
            end)
            f.close()
            
            if not ok then
                if string.find(msg or "", "Out of space") ~= nil then
                    red()
                    println("[out of space]")
                    lgray()
                    return 3  -- Out of space
                else
                    return 2  -- Write fail
                end
            end
            
            return 0  -- Success
        else
            red()
            println("HTTP Error: " .. (err or "unknown"))
            
            if i < max_retries then
                lgray()
                print("> retrying...")
                os.sleep(i / 3.0)
            else
                return 1  -- Download fail
            end
        end
    end
    
    return 1
end

-- Parse command line arguments
if #opts == 0 or opts[1] == "help" then
    println("-- Mining Turtle Swarm System Installer " .. INSTALLER_VERSION .. " --")
    println("")
    println("Usage: installer.lua <mode> <component> [branch]")
    println("")
    white()
    println("<mode>")
    lgray()
    println("  install   - Fresh installation")
    println("  update    - Update existing files")
    println("  check     - Check for updates")
    println("  uninstall - Remove component")
    white()
    println("<component>")
    lgray()
    println("  coordinator - Coordinator program")
    println("  turtle      - Turtle miner program")
    println("  monitor     - Monitor dashboard")
    println("  all         - All components")
    println("  installer   - Update installer (update only)")
    white()
    println("<branch>")
    lgray()
    println("  main (default) | devel")
    white()
    return
end

mode = get_opt(opts[1], { "install", "update", "check", "uninstall" })
if mode == nil then
    red()
    println("Unrecognized mode.")
    white()
    return
end

component = get_opt(opts[2], { "coordinator", "turtle", "monitor", "all", "installer" })
if component == nil and mode ~= "check" then
    red()
    println("Unrecognized component.")
    white()
    return
end

if component == "installer" and mode ~= "update" then
    red()
    println("Installer component only supports 'update' option.")
    white()
    return
end

branch = opts[3] or "main"
if branch ~= "main" and branch ~= "devel" then
    yellow()
    println("Unknown branch, defaulting to 'main'")
    white()
    branch = "main"
end

-- Set repository path based on branch
local repo_url = REPO_BASE
if branch == "devel" then
    repo_url = string.gsub(REPO_BASE, "/main/", "/devel/")
end

-- Run selected mode
if mode == "check" then
    local ok, manifest = get_remote_manifest()
    if not ok then return end
    
    local local_ok, local_manifest = read_local_manifest()
    
    cyan()
    println("Remote version: " .. manifest.version)
    if local_ok then
        println("Local version: " .. (local_manifest.version or "unknown"))
        if manifest.version == local_manifest.version then
            green()
            println("System is up to date!")
        else
            yellow()
            println("Update available!")
        end
    else
        yellow()
        println("No local installation found.")
    end
    white()
    
elseif mode == "install" or mode == "update" then
    local ok, r_manifest
    
    -- Update installer itself
    if component == "installer" then
        ok, r_manifest = get_remote_manifest()
        if not ok then return end
        
        if r_manifest.version == INSTALLER_VERSION then
            green()
            println("Installer already up-to-date.")
            white()
            return
        end
        
        yellow()
        println("Updating installer...")
        lgray()
        println("GET installer.lua")
        
        local dl, err = http.get(repo_url .. "installer.lua")
        if dl == nil then
            red()
            println("HTTP Error: " .. (err or "unknown"))
            println("Installer download failed.")
            white()
        else
            -- Update this installer file
            local installer_path = shell.getRunningProgram()
            local handle = fs.open(installer_path, "w")
            if handle then
                handle.write(dl.readAll())
                handle.close()
                green()
                println("Installer updated successfully.")
                white()
            else
                red()
                println("Cannot write installer file.")
                white()
            end
        end
        return
    end
    
    ok, r_manifest = get_remote_manifest()
    if not ok then return end
    
    if mode == "update" then
        local local_ok, local_manifest = read_local_manifest()
        if not local_ok then
            red()
            println("Failed to load local installation information, cannot update.")
            white()
            return
        end
    end
    
    green()
    if mode == "install" then
        print("Installing ")
    else
        print("Updating ")
    end
    println(component .. " files...")
    white()
    
    -- Get file list
    local file_list = r_manifest.files[component]
    if not file_list then
        red()
        println("Component '" .. component .. "' not found in manifest.")
        white()
        return
    end
    
    -- Check space
    local space_avail = fs.getFreeSpace("/")
    local space_req = 0
    for _, file in pairs(file_list) do
        space_req = space_req + 1000  -- Rough estimate
    end
    
    if space_avail < space_req then
        yellow()
        println("Warning: Low disk space. Installation may fail.")
        white()
    end
    
    -- Ask for confirmation
    if not ask_y_n("Continue", false) then return end
    
    local single_file_mode = space_avail < space_req * 2
    
    -- Installation function
    local function do_install(attempt)
        if attempt > 1 then
            os.sleep(2.0)
        end
        
        local success = true
        
        if single_file_mode then
            -- Single file mode: download and install one at a time
            lgray()
            for _, file in pairs(file_list) do
                println("GET " .. file)
                
                -- Delete existing file if updating
                if mode == "update" and fs.exists(file) then
                    fs.delete(file)
                end
                
                local dl_stat = http_get_file(file, "/", repo_url)
                if dl_stat ~= 0 then
                    success = false
                    red()
                    if dl_stat == 1 then
                        println("Failed to download " .. file)
                    elseif dl_stat == 2 then
                        println("Filesystem error with " .. file)
                    elseif dl_stat == 3 then
                        println("Out of space for " .. file)
                    end
                    white()
                    break
                end
            end
        else
            -- Two-phase mode: download to cache, then move
            if fs.exists(install_cache) then
                fs.delete(install_cache)
            end
            fs.makeDir(install_cache)
            
            lgray()
            -- Download phase
            for _, file in pairs(file_list) do
                println("GET " .. file)
                local dl_stat = http_get_file(file, install_cache .. "/", repo_url)
                if dl_stat ~= 0 then
                    success = false
                    red()
                    if dl_stat == 1 then
                        println("Failed to download " .. file)
                    elseif dl_stat == 2 then
                        println("Filesystem error with " .. file)
                    elseif dl_stat == 3 then
                        println("Out of space for " .. file)
                    end
                    white()
                    break
                end
            end
            
            -- Install phase
            if success then
                for _, file in pairs(file_list) do
                    local temp_file = install_cache .. "/" .. file
                    if fs.exists(file) then
                        fs.delete(file)
                    end
                    fs.move(temp_file, file)
                end
            end
            
            fs.delete(install_cache)
        end
        
        return success
    end
    
    local success = do_install(1)
    
    if success then
        write_install_manifest(r_manifest, component)
        green()
        if mode == "install" then
            println("Installation completed successfully.")
        else
            println("Update completed successfully.")
        end
        white()
    else
        red()
        if mode == "install" then
            println("Installation failed.")
        else
            println("Update failed.")
        end
        white()
    end
    
elseif mode == "uninstall" then
    local ok, manifest = read_local_manifest()
    if not ok then
        red()
        println("Error parsing local installation manifest.")
        white()
        return
    end
    
    if component == "all" then
        orange()
        println("Uninstalling all components...")
    else
        orange()
        println("Uninstalling " .. component .. "...")
    end
    
    if not ask_y_n("Continue", false) then return end
    
    local ok, r_manifest = get_remote_manifest()
    if not ok then
        red()
        println("Cannot get file list from remote. Uninstall may be incomplete.")
        white()
        return
    end
    
    local file_list = {}
    if component == "all" then
        for comp, files in pairs(r_manifest.files) do
            if comp ~= "all" then
                for _, file in pairs(files) do
                    table.insert(file_list, file)
                end
            end
        end
    else
        file_list = r_manifest.files[component] or {}
    end
    
    lgray()
    for _, file in pairs(file_list) do
        if fs.exists(file) then
            fs.delete(file)
            println("deleted " .. file)
        end
    end
    
    -- Clean up empty directories
    if fs.exists("lib") and #fs.list("lib") == 0 then
        fs.delete("lib")
        println("deleted lib/")
    end
    
    -- Delete manifest if uninstalling all
    if component == "all" and fs.exists("install_manifest.json") then
        fs.delete("install_manifest.json")
        println("deleted install_manifest.json")
    end
    
    green()
    println("Done!")
    white()
end

white()
