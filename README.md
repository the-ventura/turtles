# Mining Turtle Swarm System for ComputerCraft Tweaked

A sophisticated mining turtle swarm coordination system for Minecraft ATM10 servers. This system allows you to request specific amounts of minerals, and it will automatically allocate multiple mining turtles to efficiently gather resources while avoiding path collisions.

## Features

- **Automatic Turtle Allocation**: System automatically determines how many turtles to use based on request size
- **Mineral-Aware Mining**: Each turtle knows the ideal height for different minerals
- **Path Collision Avoidance**: Turtles coordinate to avoid overlapping mining paths
- **Resource Tracking**: System tracks collected resources and completes requests when targets are met
- **Network Communication**: Uses rednet for inter-computer communication
- **Monitor Dashboard**: Real-time visualization of requests and turtle positions on a map
- **Progress Tracking**: Visual progress bars showing request fulfillment status

## Requirements

- ComputerCraft Tweaked (CC:Tweaked) mod
- All turtles and the coordinator computer need **wireless modems** for communication
- Mining turtles with appropriate tools (pickaxes, etc.)
- **For Monitor Dashboard**: A computer with a wireless modem and a monitor peripheral

## Installation

### Quick Install (Recommended)

The easiest way to install is using the installer script after downloading files:

1. **Download all files** to the same directory (using wget, pastebin, or manual copy):
   
   **Using pastebin (if files are uploaded):**
   ```lua
   pastebin get <installer_id> installer.lua
   pastebin get <coordinator_id> coordinator.lua
   pastebin get <turtle_id> turtle_miner.lua
   -- ... etc for all files
   ```
   
   **Using wget (if hosted on a web server):**
   ```lua
   wget <url>/installer.lua installer.lua
   wget <url>/coordinator.lua coordinator.lua
   wget <url>/turtle_miner.lua turtle_miner.lua
   -- ... etc for all files
   ```
   
   **Note:** Make sure to download all files including the `lib/` folder contents.
   
   **See INSTALL.md for detailed download instructions.**

2. **Run the installer** for the component you need:
   ```lua
   -- For coordinator computer
   installer.lua coordinator
   -- or
   setup.lua coordinator
   
   -- For mining turtles
   installer.lua turtle
   -- or
   setup.lua turtle
   
   -- For monitor dashboard
   installer.lua monitor
   -- or
   setup.lua monitor
   
   -- For complete system (all components)
   installer.lua all
   -- or
   setup.lua all
   ```

### Manual Installation

If you prefer manual installation:

1. Copy all files to your Minecraft server or single-player world
2. Place the files in the appropriate locations:
   - `coordinator.lua` - On a computer (not a turtle)
   - `turtle_miner.lua` - On each mining turtle
   - `monitor_dashboard.lua` - On a computer with a monitor
   - `request_client.lua` - On any computer for making requests
   - `lib/` folder - Must be accessible to all programs (same directory or in a shared location)

## Quick Start Guide

### Step 1: Download Bootstrap and Installer

```lua
-- Download installer script
wget <url>/installer.lua installer.lua
-- Or: pastebin get <id> installer.lua

-- Run installer to get installer
installer.lua
```

### Step 2: Install Components

```lua
-- On coordinator computer
setup.lua coordinator

-- On each mining turtle
setup.lua turtle

-- On monitor computer (optional)
setup.lua monitor
```

The installer will automatically:
- Download all required files from the repository
- Create the `lib/` directory structure
- Install files to the correct locations
- Track installation in `install_manifest.json`

### Step 2: Verify Setup (Recommended)

Before starting, run the setup check script on each device:

```bash
check_setup.lua
```

This will verify that:
- Modems are properly installed
- All required libraries are present
- Turtles have fuel and tools (if applicable)

### 1. Coordinator Setup

1. Place a computer with a wireless modem
2. Copy `coordinator.lua` and the `lib/` folder to the computer
3. Run: `coordinator.lua`
4. Note the computer ID (displayed on startup)

The coordinator will now listen for mining requests.

### 2. Turtle Setup

1. Place mining turtles with wireless modems
2. Equip turtles with appropriate tools (pickaxes)
3. Copy `turtle_miner.lua` and the `lib/` folder to each turtle
4. Run: `turtle_miner.lua` on each turtle

Turtles will wait for assignments from the coordinator.

### 3. Monitor Dashboard Setup (Optional but Recommended)

1. Place a computer with a wireless modem
2. Attach a monitor to the computer (any side)
3. Copy `monitor_dashboard.lua` and the `lib/` folder to the computer
4. Run: `monitor_dashboard.lua`

The dashboard will automatically register with the coordinator and display:
- Active mining requests with progress bars
- Real-time turtle positions on a map
- Request fulfillment status
- Active turtle count

**Note**: The monitor will automatically connect to any coordinator on the network. Multiple monitors can be used simultaneously.

### 4. Making Mining Requests

#### Using the Request Client

```bash
request_client.lua <mineral> <amount> [coordinatorID]
```

Examples:
```bash
request_client.lua iron 64
request_client.lua diamond 32
request_client.lua coal 128
```

#### Direct Coordinator Commands

You can also interact directly with the coordinator:

```bash
coordinator.lua mine iron 64
coordinator.lua status
```

## Available Minerals

- `iron` - Ideal height: Y=64
- `coal` - Ideal height: Y=96
- `gold` - Ideal height: Y=32
- `diamond` - Ideal height: Y=12
- `redstone` - Ideal height: Y=16
- `lapis` - Ideal height: Y=16
- `emerald` - Ideal height: Y=32
- `copper` - Ideal height: Y=48

## How It Works

1. **Request Submission**: A request is made for X amount of a mineral
2. **Turtle Allocation**: Coordinator calculates how many turtles are needed (roughly 1 turtle per 32 items)
3. **Path Planning**: Each turtle is assigned a starting position with spacing to avoid collisions
4. **Mining**: Turtles navigate to their assigned height and mine tunnels until they find the target mineral
5. **Collection**: Turtles mine out veins and return to origin
6. **Delivery**: Turtles report collected resources to the coordinator
7. **Completion**: Request is marked complete when target amount is reached

## Monitor Dashboard

The monitor dashboard provides real-time visualization of your mining operations:

### Request Status Panel
- Lists all active mining requests
- Shows progress bars with percentage completion
- Displays turtle count per request
- Color-coded status (Active = Yellow, Complete = Green)

### Turtle Map
- Real-time visualization of turtle positions
- Origin marker (+) shows the base location
- Turtle symbols indicate status:
  - **A** (Blue) = Assigned/Navigating
  - **M** (Orange) = Mining
  - **R** (Green) = Returning
- Map updates every 2 seconds with latest positions
- Shows active turtle count

### Features
- Automatic registration with coordinator
- Multiple monitors can be used simultaneously
- Auto-cleanup of old/completed requests after 5 minutes
- Real-time updates via rednet communication

## Configuration

You can modify these values in `coordinator.lua`:

- `TURTLE_SPACING` (default: 5) - Blocks between turtle starting positions
- `MAX_TURTLES_PER_REQUEST` (default: 10) - Maximum turtles per request

You can modify these values in `turtle_miner.lua`:

- `maxDistance` (default: 100) - Maximum tunnel length before giving up
- `maxVeinSize` (default: 50) - Maximum blocks to mine in a vein

## Troubleshooting

### Turtles Not Responding
- Ensure all turtles have wireless modems
- Check that turtles are running `turtle_miner.lua`
- Verify rednet is working: `rednet.open("right")` (or appropriate side)

### Coordinator Not Receiving Requests
- Ensure coordinator has a wireless modem
- Check that coordinator is running `coordinator.lua`
- Verify computer IDs match if using specific coordinator ID

### Turtles Overlapping
- Increase `TURTLE_SPACING` in `coordinator.lua`
- The system tries to space turtles, but in dense areas some overlap may occur

### Turtles Not Finding Minerals
- Verify the mineral height is correct for your world
- Check that turtles have appropriate tools
- Increase `maxDistance` in `turtle_miner.lua` for longer searches

## File Structure

```
turtles/
├── bootstrap.lua            # Bootstrap script (download installer)
├── installer.lua           # Remote installation script
├── setup.lua                # Quick setup wrapper
├── install_manifest.json    # Installation manifest
├── coordinator.lua          # Main coordinator program
├── turtle_miner.lua         # Individual turtle program
├── monitor_dashboard.lua    # Monitor dashboard for visualization
├── request_client.lua       # Client for making requests
├── check_setup.lua          # Setup verification script
├── README.md                # This file
└── lib/
    ├── minerals.lua         # Mineral data and utilities
    ├── coords.lua           # Coordinate utilities
    ├── comm.lua             # Communication protocol
    ├── pathfinding.lua      # Pathfinding and collision avoidance
    └── monitor_utils.lua    # Monitor display utilities
```

## Advanced Usage

### Multiple Coordinators

You can run multiple coordinators for different areas or resource types. Use the coordinator ID in `request_client.lua` to target specific coordinators.

### Custom Minerals

Edit `lib/minerals.lua` to add custom minerals:

```lua
minerals.data["custom_ore"] = {
    idealHeight = 50,
    blockName = "mod:custom_ore",
    oreName = "mod:custom_item"
}
```

## Notes

- Turtles start from position (0, 0, 0) - adjust `origin` in `coordinator.lua` if your setup is different
- The system uses Manhattan distance for pathfinding (simpler for turtles)
- Turtles will attempt to return to origin after mining
- Make sure turtles have fuel and inventory space

## License

This code is provided as-is for use in ComputerCraft Tweaked environments.

