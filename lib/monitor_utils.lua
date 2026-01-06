-- Monitor display utilities
-- Helper functions for drawing on monitors

local monitor_utils = {}

-- Get monitor peripheral
function monitor_utils.getMonitor()
    local monitor = peripheral.find("monitor")
    if not monitor then
        error("No monitor found! Attach a monitor to this computer.")
    end
    return monitor
end

-- Initialize monitor
function monitor_utils.init()
    local monitor = monitor_utils.getMonitor()
    monitor.setTextScale(0.5)  -- Small text for more information
    monitor.clear()
    monitor.setCursorPos(1, 1)
    return monitor
end

-- Draw a progress bar
function monitor_utils.drawProgressBar(monitor, x, y, width, current, max, label)
    local percentage = math.min(1.0, current / max)
    local filled = math.floor(width * percentage)
    
    monitor.setCursorPos(x, y)
    monitor.write(label .. ": ")
    
    -- Draw bar background
    monitor.setBackgroundColor(colors.gray)
    for i = 1, width do
        monitor.setCursorPos(x + string.len(label) + 2 + i, y)
        monitor.write(" ")
    end
    
    -- Draw filled portion
    if filled > 0 then
        local color = colors.green
        if percentage < 0.5 then
            color = colors.yellow
        end
        if percentage < 0.25 then
            color = colors.red
        end
        
        monitor.setBackgroundColor(color)
        for i = 1, filled do
            monitor.setCursorPos(x + string.len(label) + 2 + i, y)
            monitor.write(" ")
        end
    end
    
    -- Draw text overlay
    monitor.setBackgroundColor(colors.black)
    monitor.setTextColor(colors.white)
    local text = string.format("%d/%d (%.0f%%)", current, max, percentage * 100)
    monitor.setCursorPos(x + string.len(label) + 2 + math.floor(width / 2) - math.floor(string.len(text) / 2), y)
    monitor.write(text)
end

-- Draw a box/border
function monitor_utils.drawBox(monitor, x, y, width, height, color)
    color = color or colors.blue
    monitor.setBackgroundColor(color)
    
    -- Top and bottom
    for i = 0, width - 1 do
        monitor.setCursorPos(x + i, y)
        monitor.write(" ")
        monitor.setCursorPos(x + i, y + height - 1)
        monitor.write(" ")
    end
    
    -- Left and right
    for i = 0, height - 1 do
        monitor.setCursorPos(x, y + i)
        monitor.write(" ")
        monitor.setCursorPos(x + width - 1, y + i)
        monitor.write(" ")
    end
end

-- Clear a rectangular area
function monitor_utils.clearArea(monitor, x, y, width, height)
    monitor.setBackgroundColor(colors.black)
    for i = 0, height - 1 do
        for j = 0, width - 1 do
            monitor.setCursorPos(x + j, y + i)
            monitor.write(" ")
        end
    end
end

-- Draw text with word wrapping
function monitor_utils.drawText(monitor, x, y, text, maxWidth)
    maxWidth = maxWidth or 1000
    local words = {}
    for word in text:gmatch("%S+") do
        table.insert(words, word)
    end
    
    local line = ""
    local currentY = y
    for _, word in ipairs(words) do
        if string.len(line) + string.len(word) + 1 <= maxWidth then
            if line ~= "" then
                line = line .. " " .. word
            else
                line = word
            end
        else
            if line ~= "" then
                monitor.setCursorPos(x, currentY)
                monitor.write(line)
                currentY = currentY + 1
            end
            line = word
        end
    end
    if line ~= "" then
        monitor.setCursorPos(x, currentY)
        monitor.write(line)
    end
end

return monitor_utils

