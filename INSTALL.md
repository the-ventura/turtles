# Installation Guide

## Remote Installation (Recommended)

The installer can download files directly from a repository:

### Step 1: Get the Installer

**Option A: Using Bootstrap (Easiest)**
```lua
-- Download bootstrap
wget https://raw.githubusercontent.com/YOUR_USERNAME/turtles/main/bootstrap.lua bootstrap.lua
-- Or: pastebin get <id> bootstrap.lua

-- Run bootstrap
bootstrap.lua
```

**Option B: Direct Download**
```lua
-- Download installer directly
wget https://raw.githubusercontent.com/YOUR_USERNAME/turtles/main/installer.lua installer.lua
-- Or: pastebin get <id> installer.lua
```

### Step 2: Install Components

```lua
-- Install coordinator
setup.lua coordinator
-- or
installer.lua install coordinator

-- Install turtle miner
setup.lua turtle
-- or
installer.lua install turtle

-- Install monitor dashboard
setup.lua monitor
-- or
installer.lua install monitor

-- Install everything
setup.lua all
-- or
installer.lua install all
```

### Step 3: Update Components

```lua
-- Check for updates
installer.lua check

-- Update a component
installer.lua update coordinator

-- Update installer itself
installer.lua update installer
```

## Manual Installation

If you prefer to download files manually:

### For Coordinator Computer

```lua
setup.lua coordinator
```

This installs:
- `coordinator.lua` → root directory
- All library files → `lib/` directory

### For Mining Turtles

```lua
setup.lua turtle
```

This installs:
- `turtle_miner.lua` → root directory
- All library files → `lib/` directory

### For Monitor Dashboard

```lua
setup.lua monitor
```

This installs:
- `monitor_dashboard.lua` → root directory
- All library files → `lib/` directory

### Install Everything

```lua
setup.lua all
```

This installs all components on one computer (useful for testing or if you want all files in one place).

## Download Methods

### Method 1: Pastebin

If you've uploaded files to pastebin:

```lua
-- Download installer first
pastebin get <installer_id> installer.lua

-- Then download all other files
pastebin get <coordinator_id> coordinator.lua
pastebin get <turtle_id> turtle_miner.lua
pastebin get <monitor_id> monitor_dashboard.lua
pastebin get <request_id> request_client.lua
pastebin get <check_id> check_setup.lua

-- Download libraries
pastebin get <minerals_id> lib/minerals.lua
pastebin get <coords_id> lib/coords.lua
pastebin get <comm_id> lib/comm.lua
pastebin get <pathfinding_id> lib/pathfinding.lua
pastebin get <monitor_utils_id> lib/monitor_utils.lua
```

### Method 2: Wget (Web Server)

If files are hosted on a web server:

```lua
-- Download installer
wget https://yourserver.com/turtles/installer.lua installer.lua

-- Download all files
wget https://yourserver.com/turtles/coordinator.lua coordinator.lua
wget https://yourserver.com/turtles/turtle_miner.lua turtle_miner.lua
wget https://yourserver.com/turtles/monitor_dashboard.lua monitor_dashboard.lua
wget https://yourserver.com/turtles/request_client.lua request_client.lua
wget https://yourserver.com/turtles/check_setup.lua check_setup.lua

-- Download libraries
wget https://yourserver.com/turtles/lib/minerals.lua lib/minerals.lua
wget https://yourserver.com/turtles/lib/coords.lua lib/coords.lua
wget https://yourserver.com/turtles/lib/comm.lua lib/comm.lua
wget https://yourserver.com/turtles/lib/pathfinding.lua lib/pathfinding.lua
wget https://yourserver.com/turtles/lib/monitor_utils.lua lib/monitor_utils.lua
```

### Method 3: Manual Copy

Copy files directly from your computer to the Minecraft world save directory.

## Installation Steps

1. **Download all files** to a single directory
2. **Run the installer**:
   ```lua
   setup.lua <component>
   ```
3. **Verify installation** (optional):
   ```lua
   check_setup.lua
   ```
4. **Start the component**:
   ```lua
   -- Coordinator
   coordinator.lua
   
   -- Turtle
   turtle_miner.lua
   
   -- Monitor
   monitor_dashboard.lua
   ```

## Troubleshooting

### "Source file not found" Error

- Make sure all files are in the same directory as `installer.lua`
- Check that file names match exactly (case-sensitive)
- Verify files were downloaded completely

### "Cannot write destination file" Error

- Check disk space
- Verify you have write permissions
- Make sure the destination directory exists or can be created

### Libraries Not Found After Installation

- Run `check_setup.lua` to verify library installation
- Make sure `lib/` directory was created
- Verify all library files are present in `lib/` directory

## File Structure After Installation

After running `setup.lua coordinator`:
```
/
├── coordinator.lua
└── lib/
    ├── minerals.lua
    ├── coords.lua
    ├── comm.lua
    ├── pathfinding.lua
    └── monitor_utils.lua
```

After running `setup.lua turtle`:
```
/
├── turtle_miner.lua
└── lib/
    ├── minerals.lua
    ├── coords.lua
    ├── comm.lua
    ├── pathfinding.lua
    └── monitor_utils.lua
```

After running `setup.lua all`:
```
/
├── coordinator.lua
├── turtle_miner.lua
├── monitor_dashboard.lua
├── request_client.lua
├── check_setup.lua
└── lib/
    ├── minerals.lua
    ├── coords.lua
    ├── comm.lua
    ├── pathfinding.lua
    └── monitor_utils.lua
```

