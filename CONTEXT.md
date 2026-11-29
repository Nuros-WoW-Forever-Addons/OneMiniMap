# AI Context & Living Specification — OneMiniMap

> **Living Document**: This file serves as the primary context, architectural specification, and state-handoff document for AI-assisted development across sessions. Update this file on every development cycle ("spin").

---

## 🎯 Overview & Scope

- **Addon Name**: OneMiniMap
- **Current Version**: 0.5.8
- **Suite**: Part of the **OneSuite** family
- **GitHub Repository**:
  - Exists: TRUE
  - URL: https://github.com/Nuros-WoW-Forever-Addons/OneMiniMap
  *(For any new addon, initialize with Exists: FALSE until first commit/push)*
- **Branching Policy**: All new features must be developed on a branch != `main` (e.g. `feature/<name>`)
- **Live Sync Path**: `/Applications/World of Warcraft/_forever_/Interface/AddOns/OneMiniMap/`
- **Rollback Target**: Last working `main` branch commit
- **Release Package**: `.github/workflows/package.yml` generates `OneMiniMap-latest.zip` on push to `main`
- **Target WoW Runtimes**: WoW Forever Beta (v1.60.1 / Interface 16001)
- **Primary Goal**: Deliver a modern square minimap with signature OneSuite silver metal dialog aesthetics, clean independent title/clock/coordinate modules, button consolidation, and zero circular chrome remnants.

---

## 🏗️ Architecture & Component Map

### File Structure
- `OneMiniMap.toc`: Addon manifest, load order, SavedVariables declaration (`OneMiniMapDB`), optional dependencies (`OnePanelUtils`, `OneSwatter`).
- `Core.lua`: Square mask application, chrome hiding routines, title bar frame, draggable clock frame, throttled coordinates poller, zoom scroll handlers, position persistence, and slash commands (`/omm`, `/oneminimap`).
- `ButtonCollector.lua`: Scanning and reparenting engine for third-party and native minimap buttons into an organized floating drawer tray.
- `OptionsUI.lua`: Graphical configuration settings panel with position reset and display toggles.

### Global State & Database Schema (`OneMiniMapDB`)
```lua
OneMiniMapDB = {
    locked = false,                    -- Global drag lock
    showTitle = true,                  -- Show zone title frame
    showClock = true,                  -- Show independent clock frame
    useServerTime = false,             -- 24h / Local vs Server time
    showCoords = true,                 -- Show player coordinates frame
    buttonCols = 1,                    -- Number of button collector columns
    growLeft = true,                   -- Second column growth direction (true = left, false = right)
    routeToOneAddonTab = true,         -- Route output to dedicated 'OneAddon' chat tab (false = General chat)
    scale = 1.0,                       -- Minimap scale (0.5 to 2.0)
    mapPosition = nil,                 -- Saved Minimap anchor table
    titlePosition = nil,               -- Saved Title bar anchor table
    clockPosition = nil,               -- Saved Clock frame anchor table
    coordPosition = nil,               -- Saved Coordinates frame anchor table
    buttonCollectorPosition = nil,     -- Saved Button tray anchor table
}
```

---

## 🔄 AI Development Cycle & Handoff Protocol

When picking up development on this addon:

1. **Orientation**: Read `CONTEXT.md` (this file) to verify current state, known issues, and active backlog items.
2. **Implementation**: Execute changes. For code refactoring or boilerplate, delegate to `qwen2.5-coder:32b` via the local `gx10_ollama` MCP server as mandated by user rules.
3. **Verification**: Verify in-game syntax and test using `/omm` commands.
4. **Handoff Update**:
   - Move completed tasks from **Upcoming Backlog** to **Recent Completed Work**.
   - If user-facing features or commands changed, update `README.md` and append a new section in `CHANGELOG.md`.
   - Document newly discovered backlog items or edge cases in **Upcoming Backlog**.

---

## ✅ Recent Completed Work (Latest Spins)

### Spin 0.5.8
- **Smart Corner/Center Grid Snapping, Red Snap-Line Highlights & `TOPLEFT` Persistence**:
  - Updated `SnapFrameToGrid(frame)` to snap whichever of the 4 corners or Center is nearest to a grid line, and always store `point = "TOPLEFT"`, `relPoint = "TOPLEFT"` with 2-decimal precision across all frames and `ButtonCollector`.
  - Added `StartSnapDragTracking(frame)` / `StopSnapDragTracking()` (`OneMiniMapSnapHighlightFrame`) to highlight the target vertical and horizontal grid lines in bright red during active drags.

### Spin 0.5.7
- **Fixed Grid Staying Visible When Options Closed**: `OneMiniMapBlizzardOptions` was created parented to `UIParent` without calling `:Hide()`, leaving it permanently `IsVisible() == true`. Added `panel:Hide()` on creation and scoped `IsGridContextActive()` strictly to `OneMiniMapOptionsFrame:IsVisible()`.

### Spin 0.5.6
- **Grid Visibility Scoped to Options Window**: Updated `IsGridContextActive()` so the alignment grid only displays when the Options window (`OneMiniMapOptionsFrame` or `OneMiniMapBlizzardOptions`) is open and hides automatically when closed, while keeping **Snap to Grid** active at all times during dragging (matching `MovableFrames`).

### Spin 0.5.5
- **Group Map Elements (`OneMiniMapDB.groupElements`)**: Added option in `/omm` Options UI (and `/omm group`) to bind the Title bar, Clock, Coordinates, and Button Collector to the Minimap frame so clicking/dragging any element moves the entire cluster as 1 unit. Preserves relative offsets when toggling grouping on or off.
- **Blizzard Center-Aligned Grid & Snap (`showGrid`, `snapToGrid`)**: Added "Show Alignment Grid (Blizzard Center)" and "Snap Frames to Grid" options (plus `/omm grid` and `/omm snap`). Reads `EditModeManagerFrame.Grid:GetGridSpacing()` when available and draws grid lines radiating outward from `UIParent` `CENTER` `(0, 0)` so screen center and grid intersections match Blizzard's Edit Mode grid without tainting `EditModeManagerFrame`.

### Spin 0.5.4
- **Fix Anonymous Button Nil Name Concatenation**: Resolved `ButtonCollector.lua:813: attempt to concatenate a nil value` by nil-guarding `(btn.GetName and btn:GetName())` before attempting global icon lookup `_G[btnName .. "Icon"]`. Safely handles anonymous buttons (like test mode buttons and third-party unnamed frames).

### Spin 0.5.3
- **Mail Icon Sizing & Skinning Alignment**: Implemented dedicated `SkinMail` helper for `MiniMapMailFrame` / `MinimapCluster.IndicatorFrame.MailFrame`:
  - Strips Blizzard circular border and glow/shine artifacts.
  - Recursively centers and resizes `MiniMapMailIcon` (and any related regions) to 20x20 at `CENTER, 0, 0` with `(0.08, 0.92, 0.08, 0.92)` texture coordinates.
  - Eliminates right-side overhang, ensuring consistent 3px padding on all sides matching tracking, calendar, and addon buttons.
- **Mail OnShow Re-skin Hook**: Added safe `OnShow` hook to re-apply `SkinMail` whenever the mail button appears or changes state.
- **Universal Icon Normalization**: Extended icon detection in `ButtonCollector` to recognize `btn.icon`, `btn.Icon`, and `_G[btn:GetName() .. "Icon"]`.

### Spin 0.5.2
- **Chat Tab Lifecycle & Docking Fix**: Deferred `"OneAddon"` chat tab creation to `PLAYER_ENTERING_WORLD` with a 0.3s timer, ensuring Blizzard's `FCF_UpdateChatWindows()` has completed loading chat caches from disk.
- **Dock Calculation & Refresh**: Accurately queries `#GENERAL_CHAT_DOCK.DOCKED_CHAT_FRAMES + 1` for dock position, followed by `FCF_DockUpdate()` and `PanelTemplates_TabResize()`, so the tab displays visibly in the dock upon UI reload.

### Spin 0.5.1
- **Dedicated "OneAddon" Chat Tab**: Implemented automatic chat tab creation and message routing (`OneMiniMapDB.routeToOneAddonTab`, default `true`).
  - Scans `1` to `NUM_CHAT_WINDOWS` on load for a tab named `"OneAddon"`.
  - Automatically creates and docks it via `FCF_OpenNewWindow` and `FCF_DockFrame` if not present.
  - Clears standard public channels (`ChatFrame_RemoveAllMessageGroups`, `ChatFrame_RemoveAllChannels`) to maintain a clean console.
  - Replaces all direct `DEFAULT_CHAT_FRAME:AddMessage` calls with `OneMiniMap:Print(...)`, routing startup notices, settings changes, and command feedback to the dedicated tab.
  - Added Options UI toggle and `/omm chat` slash command with automatic fallback to General Chat if disabled or if the tab is closed.

### Spin 0.5.0
- **Permanent Top-Anchored Button Collector**: 3-dot grip header (`•••`) is permanently fixed at the top of the collector panel, buttons always order from top to bottom (button 1 below header), and the panel strictly grows downward.
- **Horizontal Column Growth Option**: Added `OneMiniMapDB.growLeft` (default `true`) allowing the second column (buttons > 8) to grow to the Left or Right:
  - **Grow Left**: Column 1 stays fixed at right edge; column 2 expands to the left (ideal when docked to the left of the minimap).
  - **Grow Right**: Column 1 stays fixed at left edge; column 2 expands to the right.
- **Fixed Drag Preview & Sizing Jump Bug**: Fixed drag anchor calculation by immediately saving `TOPRIGHT` or `TOPLEFT` coordinates before hiding preview / resizing, preventing Blizzard's `BOTTOMLEFT` drag coordinates from causing the top of the panel to jump or drop.
- **Options UI & Slash Commands**: Added "Grow Columns to the Left (Unchecked: Grow Right)" toggle in Options UI and `/omm growleft` (or `/omm columngrow`, `/omm grow`).

### Spin 0.4.0
- Added Button Collector Growth Direction option (`OneMiniMapDB.buttonGrowUp`):
  - **Grow Downward**: Header grip at top, buttons stack downward, frame anchored by TOP edge.
  - **Grow Upward**: Header grip at bottom, buttons stack upward, frame anchored by BOTTOM edge.
- Added "Grow Buttons Upward (Unchecked: Grow Downward)" checkbox to `/omm` Options UI.
- Added `/omm grow` slash command to quickly toggle growth direction.
- Dynamic anchor translation ensures the Button Collector bar does not jump across screen upon toggling.
- Full 16-slot drag preview and button repositioning accurately previews upward/downward footprint.

### Spin 0.3.9
- Hardened Blizzard `Layout` and `MarkDirty` safety mocks across `hiddenFrame`, `MinimapCluster`, and mail button parents to eliminate `UPDATE_PENDING_MAIL` nil crashes.

### Spin 0.3.8
- Initial square mask texture implementation with automatic `GetMinimapShape` override.
- Decoupled frameless title bar, clock, and coordinate readouts into independently draggable modules.
- Added mouse wheel zoom and button collector tray.

---

## 📋 Living Roadmap & Upcoming Backlog (Next Spins)

### Priority 1: High Priority (Immediate Next Spin)
- [ ] **OneSwatter Logging Integration**: Route debug events through `_G.OneSwatter:LogDebug("OneMiniMap", ...)` when OneSwatter is present.
- [ ] **Dungeon / Subzone Difficulty Badge**: Render heroic/mythic dungeon skull badge cleanly in the square frame corner.

### Priority 2: Medium Priority (Enhancements)
- [ ] **Button Collector Auto-Collapse**: Option to automatically collapse the button tray when mouse leaves the minimap area.
- [ ] **Custom Border Color Tinting**: Allow optional accent tinting for the metal dialog border.

### Priority 3: Low Priority / Exploration
- [ ] **Ping Indicator Animation**: Add high-contrast glowing beacon animation when party/raid members ping the minimap.

---

## 🧪 Testing & Verification Guide

- **Verify Drag**: Type `/omm unlock`. Drag the Minimap, Clock, Title bar, and Coordinates to new positions. Reload (`/reload`) and confirm all 4 frames remember their spots.
- **Button Tray**: Type `/omm test` to inject test buttons into the collector. Verify row/column wrapping.
- **Zone Change**: Teleport or cross zone boundaries. Confirm title bar text and PvP color update instantly without lag.

---

## ⚠️ Technical Constraints & Engine Gotchas

- **Third-Party Blip Math**: Addons like Questie and Gatherer query `GetMinimapShape()`. Never return `"ROUND"`; always return `"SQUARE"` so icons don't bunch into a circle along the edges of the square frame.
- **Minimap Cluster Taint**: In Modern WoW, touching `MinimapCluster` can taint the ObjectiveTracker. Re-parent elements cleanly to custom standalone frames.
