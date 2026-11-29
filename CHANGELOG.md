# Changelog — OneMiniMap

All notable changes to **OneMiniMap** are documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

---

## [0.5.8] - 2026-11-28
### Added
- **Smart Corner & Center Grid Snapping, Red Snap-Line Highlights & `TOPLEFT` Persistence (`Core.lua`, `ButtonCollector.lua`)**:
  - Updated `OneMiniMap:SnapFrameToGrid(frame)` to evaluate all 4 corners and the Center of the dragged frame against Blizzard's center-anchored grid, snapping whichever edge/center is nearest.
  - Always converts and saves frame locations as `TOPLEFT` coordinates (`point = "TOPLEFT"`, `relPoint = "TOPLEFT"`) with 2-decimal precision across `mapFrame`, `titleFrame`, `clockFrame`, `coordFrame`, `ButtonCollector`, and group ungrouping (`ReleaseToUIParent`).
  - Added `OneMiniMap:StartSnapDragTracking(frame)` and `OneMiniMap:StopSnapDragTracking()` (`OneMiniMapSnapHighlightFrame`) to highlight the target vertical and horizontal grid lines in bright red while dragging.

## [0.5.7] - 2026-11-28
### Fixed
- **Grid Remaining Visible After Closing Options**: Fixed `OneMiniMapBlizzardOptions` being created on `UIParent` without `:Hide()`, which caused `IsGridContextActive()` to stay true after closing `OneMiniMapOptionsFrame`.

## [0.5.6] - 2026-11-28
### Changed
- **Grid Visibility Scoped to Options Window**: `Show Alignment Grid` now appears only while the Options window is open and disappears when closed, while `Snap Frames to Grid` remains active at all times when dragging elements (matching `MovableFrames`).

## [0.5.5] - 2026-11-28
### Added
- **Group Map Elements (`Group Map Elements (Move as 1 Unit)`)**: Added an option in `/omm` Options UI and `/omm group` to link the Map Frame, Title Bar, Clock, Coordinates, and Button Collector together. Dragging any element moves the entire minimap unit together while preserving relative layout offsets.
- **Blizzard Center-Aligned Grid & Snap (`Show Alignment Grid`, `Snap Frames to Grid`)**: Added grid overlay and snap-to-grid options in `/omm` Options UI (plus `/omm grid` and `/omm snap`). Uses Blizzard's Edit Mode grid spacing (`EditModeManagerFrame.Grid:GetGridSpacing()`, defaulting to 20px) and radiates lines outward from `UIParent` `CENTER` `(0, 0)` so screen center and grid alignment match Blizzard's default grid without tainting `EditModeManagerFrame`.

## [0.5.4] - 2026-11-17
### Fixed
- **Anonymous Button Icon Nil Name Concatenation**: Fixed `attempt to concatenate a nil value` error on line 813 during `Update()` by validating that `btn:GetName()` is a non-empty string before querying `_G[btnName .. "Icon"]`, preventing errors when anonymous buttons (such as test buttons or unnamed third-party buttons) are laid out.

## [0.5.3] - 2026-11-17
### Fixed
- **Mail Icon Sizing & Padding Alignment**: Fixed an issue where the pending mail icon (`MiniMapMailFrame`) was slightly too large and overhung the right edge of its button frame. Added dedicated `SkinMail` processor that strips circular borders, centers `MiniMapMailIcon` at `CENTER, 0, 0`, constrains its size to `20x20` inside the `26x26` button frame, and crops edge bleed with `(0.08, 0.92, 0.08, 0.92)` coordinates, matching the exact 3px uniform padding of tracking, calendar, and addon buttons.
- **Mail OnShow Re-skinning Hook**: Added a safe `OnShow` script hook on the mail frame to ensure skinning and centering are re-applied if Blizzard refreshes the mail indicator.
- **Universal Icon Normalization**: Generalized icon detection in the Button Collector layout loop to normalize icons accessed via `btn.icon`, `btn.Icon`, or `_G[btn:GetName() .. "Icon"]`.

## [0.5.2] - 2026-11-06
### Fixed
- **Chat Tab Initialization Timing**: Fixed an issue where `"OneAddon"` chat tab creation ran during `ADDON_LOADED` before `GENERAL_CHAT_DOCK` and chat cache were ready, causing Blizzard's chat loader to wipe it. Tab creation now defers to `PLAYER_ENTERING_WORLD` (with a 0.3s settling timer).
- **Dock Index Calculation**: Fixed `FCF_DockFrame` call to calculate index via `GENERAL_CHAT_DOCK.DOCKED_CHAT_FRAMES` instead of an undefined function, preventing collisions with the Combat Log.
- **Dock Refresh & Tab Sizing**: Added explicit calls to `FCF_DockUpdate()` and `PanelTemplates_TabResize()` ensuring the newly docked tab immediately appears on the chat dock.

## [0.5.1] - 2026-11-06
### Added
- **Dedicated "OneAddon" Chat Tab**: Added automatic chat tab creation and message routing (`OneMiniMapDB.routeToOneAddonTab`, defaults to `true`).
  - At load, checks all chat windows for a tab named `"OneAddon"`. If missing, creates and docks one to the main chat frame and clears noisy game channels (General, Trade, monster spam).
  - Routes all initialization, configuration feedback, and slash command output to this clean tab so General Chat is never spammed.
  - Gracefully falls back to General Chat (`DEFAULT_CHAT_FRAME`) if the tab is closed or if the user disables routing.
- **Options UI Checkbox**: Added "Route Addon Messages to 'OneAddon' Chat Tab" setting in the `/omm` options window.
- **Slash Commands**: Added `/omm chat` (or `/omm tab`) to quickly toggle message routing between the `"OneAddon"` tab and General Chat.

## [0.5.0] - 2026-11-06
### Added
- **Horizontal Column Growth Option**: Added "Grow Columns to the Left (Unchecked: Grow Right)" setting (`OneMiniMapDB.growLeft`, defaults to `true`).
  - **Grow Left** (default): Primary column 1 (buttons 1–8) stays on the right edge, while column 2 (buttons 9–16) expands to the left. Ideal when docked to the left of the minimap.
  - **Grow Right**: Primary column 1 (buttons 1–8) stays on the left edge, while column 2 (buttons 9–16) expands to the right.
- **Slash Commands**: Added `/omm growleft` (aliases `/omm grow`, `/omm columngrow`) to toggle horizontal column growth.

### Changed & Fixed
- **Permanent Top-Anchoring**: The 3-dot grip header (`•••`) is now fixed permanently at the top of the button collector panel. Buttons always stack from top to bottom (button 1 below the header, then button 2, etc.), and the panel always grows downward.
- **Fixed Drag Repositioning & Size Jump Bug**: Fixed an issue where releasing the drag handle or clicking to move caused the top of the panel to jump or drop due to Blizzard's internal `BOTTOMLEFT` drag coordinates. The frame now captures `GetTop()` and its horizontal anchor immediately before closing the drag preview and explicitly anchors to `TOPRIGHT` or `TOPLEFT`, ensuring the 3-dot bar stays exactly where placed and preview expansion only extends downward.
- **Cleaned Up Deprecated Settings**: Replaced `buttonGrowUp` with `growLeft` and automatically purged legacy bottom-anchored coordinates so the collector defaults flush to the top edge of the minimap.

## [0.4.0] - 2026-11-06
### Added
- **Button Collector Growth Direction**: Added option to configure the Button Collector to grow Down vs Up (`OneMiniMapDB.buttonGrowUp`).
  - **Grow Downward** (default): Header grip is at the top, buttons stack downward, and the frame anchors from the top edge.
  - **Grow Upward**: Header grip is at the bottom, buttons stack upward, and the frame anchors from the bottom edge.
- **Options UI Checkbox**: Added "Grow Buttons Upward (Unchecked: Grow Downward)" setting in the `/omm` configuration window.
- **Slash Command**: Added `/omm grow` (aliases `/omm growth`, `/omm growdir`) to quickly toggle between Downward and Upward growth.
- **Dynamic Anchor Conversion**: Smooth coordinate translation when toggling growth directions so the bar remains anchored stably without jumping.

## [0.3.9] - 2026-10-11
### Fixed
- **Blizzard Layout Compatibility**: Added safe `.Layout` and `.MarkDirty` mock implementations to `hiddenFrame`, `MinimapCluster`, and `mailBtn:GetParent()`, preventing `attempt to call a nil value` exceptions from Blizzard's `MiniMapMailFrameMixin:OnEvent` during `UPDATE_PENDING_MAIL` events.

## [0.3.8] - 2026-10-10
### Added
- **Square MiniMap Engine**: Converted circular minimap to high-performance square geometry using `WHITE8X8` mask texture rendering.
- **`GetMinimapShape` Override**: Automatic override ensuring third-party addon blips (Questie, Gatherer, TomTom, Cartographer) track along square perimeters.
- **Separate Frameless Title Bar**: Zone/subzone name display with dynamic PvP territory coloring (Sanctuary, Contested, Friendly, Hostile, Arena), World Map click trigger, and detailed zone tooltip.
- **Draggable Clock Frame**: Independently positionable clock with 12/24 hour toggle and Local vs. Server time support (`/omm time`).
- **Draggable Coordinates Frame**: Real-time player coordinate readout with throttled (0.15s) cross-client position polling.
- **Button Collector Drawer**: Integrated docking system collecting addon minimap icons into a tidy expandable tray.
- **Mouse Wheel Zooming**: Direct mouse wheel scroll zoom-in / zoom-out on the minimap frame.
- **Authentic OneSuite Metal Borders**: Wrapped in signature `UI-DialogBox-Border` silver metal bevels with dark slate backdrops.
