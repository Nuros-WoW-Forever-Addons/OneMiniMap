--[[
    OneMiniMap - OptionsUI.lua
    Graphical Configuration Panel for OneMiniMap.
    Supports both standalone window and Blizzard Interface Options.
    Compatibility: Vanilla 1.12, Turtle WoW 1.16, WotLK 3.3.5, and Modern WoW.
--]]

local addonName, addonTable = ...
local OneMiniMap = _G.OneMiniMap or addonTable

OneMiniMap.OptionsUI = {}
local OptionsUI = OneMiniMap.OptionsUI

local standaloneWindow = nil
local blizzardOptionsPanel = nil

-- Safe Backdrop Application
local backdropTemplate = BackdropTemplateMixin and "BackdropTemplate" or nil
local function ApplyBackdrop(frame, backdropInfo)
    if not frame then return end
    if BackdropTemplateMixin and not frame.SetBackdrop then
        Mixin(frame, BackdropTemplateMixin)
    end
    if frame.SetBackdrop then
        frame:SetBackdrop(backdropInfo)
    end
end

-------------------------------------------------------------------------------
-- UI Widget Helpers
-------------------------------------------------------------------------------
local function CreateCheckbox(parent, label, getVal, setVal)
    local cb = CreateFrame("CheckButton", nil, parent, "UICheckButtonTemplate")
    cb:SetSize(24, 24)
    if not cb.text then
        cb.text = cb:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
        cb.text:SetPoint("LEFT", cb, "RIGHT", 6, 0)
    end
    cb.text:SetText(label)

    cb:SetScript("OnShow", function(self)
        self:SetChecked(getVal())
    end)
    cb:SetScript("OnClick", function(self)
        local checked = self:GetChecked()
        setVal(checked)
    end)
    return cb
end

local function CreateButton(parent, label, width, height, onClick)
    local btn = CreateFrame("Button", nil, parent, "UIPanelButtonTemplate")
    btn:SetSize(width or 140, height or 24)
    btn:SetText(label)
    if onClick then
        btn:SetScript("OnClick", onClick)
    end
    return btn
end

local function CreateSlider(parent, label, minVal, maxVal, step, getVal, setVal)
    local slider = CreateFrame("Slider", nil, parent, "OptionsSliderTemplate")
    slider:SetWidth(180)
    slider:SetHeight(16)
    slider:SetMinMaxValues(minVal, maxVal)
    slider:SetValueStep(step)
    if slider.SetObeyStepOnDrag then
        slider:SetObeyStepOnDrag(true)
    end

    local title = slider:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    title:SetPoint("BOTTOMLEFT", slider, "TOPLEFT", 0, 4)
    title:SetText(label)
    slider.title = title

    local valText = slider:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    valText:SetPoint("LEFT", slider, "RIGHT", 14, 0)
    slider.valText = valText

    local function UpdateDisplay(val)
        valText:SetText(string.format("%.0f%%", val * 100))
    end

    slider:SetScript("OnShow", function(self)
        local val = getVal() or 1.0
        self:SetValue(val)
        UpdateDisplay(val)
    end)

    slider:SetScript("OnValueChanged", function(self, value)
        local rounded = math.floor((value / step) + 0.5) * step
        UpdateDisplay(rounded)
        setVal(rounded)
    end)

    return slider
end

-------------------------------------------------------------------------------
-- Standalone Options Window
-------------------------------------------------------------------------------
function OptionsUI:CreateStandaloneWindow()
    if standaloneWindow then return standaloneWindow end

    local frame = CreateFrame("Frame", "OneMiniMapOptionsFrame", UIParent, backdropTemplate)
    frame:SetSize(360, 636)
    frame:SetFrameStrata("DIALOG")
    frame:SetToplevel(true)
    frame:SetClampedToScreen(true)
    frame:SetMovable(true)
    frame:EnableMouse(true)
    frame:RegisterForDrag("LeftButton")
    frame:SetScript("OnDragStart", function(self)
        self:StartMoving()
    end)
    frame:SetScript("OnDragStop", function(self)
        self:StopMovingOrSizing()
        local point, _, relPoint, xOfs, yOfs = self:GetPoint()
        OneMiniMapDB = OneMiniMapDB or {}
        OneMiniMapDB.optionsPosition = {
            point = point or "TOPLEFT",
            relPoint = relPoint or "TOPLEFT",
            x = math.floor((xOfs or 0) + 0.5),
            y = math.floor((yOfs or 0) + 0.5),
        }
    end)
    frame:Hide()

    -- Metal Frame Styling (OneSuite signature)
    ApplyBackdrop(frame, {
        bgFile = "Interface\\FrameGeneral\\UI-Background-Marble",
        edgeFile = "Interface\\DialogFrame\\UI-DialogBox-Border",
        tile = true,
        tileSize = 32,
        edgeSize = 16,
        insets = { left = 4, right = 4, top = 4, bottom = 4 },
    })
    if frame.SetBackdropColor then
        frame:SetBackdropColor(0.2, 0.2, 0.2, 0.98)
    end
    if frame.SetBackdropBorderColor then
        frame:SetBackdropBorderColor(0.75, 0.75, 0.75, 1.0)
    end

    -- Header Icon & Title
    local icon = frame:CreateTexture(nil, "ARTWORK")
    icon:SetSize(22, 22)
    icon:SetPoint("TOPLEFT", frame, "TOPLEFT", 14, -14)
    icon:SetTexture("Interface\\Icons\\inv_misc_map02")

    local title = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    title:SetPoint("LEFT", icon, "RIGHT", 8, 0)
    title:SetText("|cff00ccffOneMiniMap|r Options")

    -- Close Button
    local closeBtn = CreateFrame("Button", nil, frame, "UIPanelCloseButton")
    closeBtn:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -4, -4)
    closeBtn:SetScript("OnClick", function() frame:Hide() end)

    -- Divider Line
    local divider = frame:CreateTexture(nil, "ARTWORK")
    divider:SetPoint("TOPLEFT", frame, "TOPLEFT", 12, -40)
    divider:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -12, -40)
    divider:SetHeight(1)
    if divider.SetColorTexture then
        divider:SetColorTexture(0.5, 0.5, 0.5, 0.6)
    else
        divider:SetTexture("Interface\\Buttons\\WHITE8X8")
        divider:SetVertexColor(0.5, 0.5, 0.5, 0.6)
    end

    -- Checkboxes Stack
    local yOfs = -54
    local spacing = 28

    -- 1. Lock Frames
    local cbLock = CreateCheckbox(frame, "Lock All Frames (Disable Dragging)", 
        function() return OneMiniMapDB and OneMiniMapDB.locked end,
        function(val)
            OneMiniMapDB.locked = val
            local state = val and "|cffff2020LOCKED|r" or "|cff20ff20UNLOCKED|r"
            OneMiniMap:Print("|cff00ccffOneMiniMap|r: Frames are now " .. state .. ".")
        end)
    cbLock:SetPoint("TOPLEFT", frame, "TOPLEFT", 18, yOfs)
    yOfs = yOfs - spacing

    -- 2. Show Zone Title Bar
    local cbTitle = CreateCheckbox(frame, "Show Zone Title Bar", 
        function() return OneMiniMapDB and OneMiniMapDB.showTitle end,
        function(val)
            OneMiniMapDB.showTitle = val
            if OneMiniMap.titleFrame then OneMiniMap.titleFrame:SetShown(val) end
        end)
    cbTitle:SetPoint("TOPLEFT", frame, "TOPLEFT", 18, yOfs)
    yOfs = yOfs - spacing

    -- 3. Show Clock
    local cbClock = CreateCheckbox(frame, "Show Clock Frame", 
        function() return OneMiniMapDB and OneMiniMapDB.showClock end,
        function(val)
            OneMiniMapDB.showClock = val
            if OneMiniMap.clockFrame then OneMiniMap.clockFrame:SetShown(val) end
        end)
    cbClock:SetPoint("TOPLEFT", frame, "TOPLEFT", 18, yOfs)
    yOfs = yOfs - spacing

    -- 4. Show Coordinates
    local cbCoords = CreateCheckbox(frame, "Show Coordinates Frame", 
        function() return OneMiniMapDB and OneMiniMapDB.showCoords end,
        function(val)
            OneMiniMapDB.showCoords = val
            if OneMiniMap.coordFrame then OneMiniMap.coordFrame:SetShown(val) end
        end)
    cbCoords:SetPoint("TOPLEFT", frame, "TOPLEFT", 18, yOfs)
    yOfs = yOfs - spacing

    -- 5. 24-Hour Time
    local cb24h = CreateCheckbox(frame, "Use 24-Hour Clock Format", 
        function() return OneMiniMapDB and OneMiniMapDB.use24h end,
        function(val)
            if OneMiniMap.Set24Hour then
                OneMiniMap:Set24Hour(val)
            else
                OneMiniMapDB.use24h = val
                if OneMiniMap.UpdateClock then OneMiniMap:UpdateClock() end
            end
        end)
    cb24h:SetPoint("TOPLEFT", frame, "TOPLEFT", 18, yOfs)
    yOfs = yOfs - spacing

    -- 6. Local vs Server Time
    local cbServerTime = CreateCheckbox(frame, "Show Server Time (Unchecked: Local Time)", 
        function() return OneMiniMapDB and OneMiniMapDB.useServerTime end,
        function(val)
            if OneMiniMap.SetServerTime then
                OneMiniMap:SetServerTime(val)
            else
                OneMiniMapDB.useServerTime = val
                if OneMiniMap.UpdateClock then OneMiniMap:UpdateClock() end
            end
            local mode = val and "Server Time" or "Local Time"
            OneMiniMap:Print("|cff00ccffOneMiniMap|r: Clock set to " .. mode .. ".")
        end)
    cbServerTime:SetPoint("TOPLEFT", frame, "TOPLEFT", 18, yOfs)
    yOfs = yOfs - spacing

    -- 7. Show Button Collector Bar
    local cbButtons = CreateCheckbox(frame, "Show Minimap Button Collector Bar", 
        function() return OneMiniMapDB and OneMiniMapDB.showButtons end,
        function(val)
            OneMiniMapDB.showButtons = val
            if OneMiniMap.ButtonCollector and OneMiniMap.ButtonCollector.frame then
                OneMiniMap.ButtonCollector.frame:SetShown(val)
            end
        end)
    cbButtons:SetPoint("TOPLEFT", frame, "TOPLEFT", 18, yOfs)
    yOfs = yOfs - spacing

    -- 8. 2 Columns for Button Collector
    local cbCols = CreateCheckbox(frame, "Force 2 Columns (Auto-wraps at > 8 buttons)", 
        function() return OneMiniMapDB and (OneMiniMapDB.buttonCols == 2) end,
        function(val)
            OneMiniMapDB.buttonCols = val and 2 or 1
            if OneMiniMap.ButtonCollector and OneMiniMap.ButtonCollector.Update then
                OneMiniMap.ButtonCollector:Update()
            end
        end)
    cbCols:SetPoint("TOPLEFT", frame, "TOPLEFT", 18, yOfs)
    yOfs = yOfs - spacing

    -- 9. Button Collector Column Growth Direction (Left vs Right)
    local cbGrow = CreateCheckbox(frame, "Grow Columns to the Left (Unchecked: Grow Right)", 
        function() return OneMiniMapDB and (OneMiniMapDB.growLeft ~= false) end,
        function(val)
            if OneMiniMap.SetGrowLeft then
                OneMiniMap:SetGrowLeft(val)
            elseif OneMiniMap.ButtonCollector and OneMiniMap.ButtonCollector.SetGrowLeft then
                OneMiniMap.ButtonCollector:SetGrowLeft(val)
            else
                OneMiniMapDB.growLeft = val
                if OneMiniMap.ButtonCollector and OneMiniMap.ButtonCollector.Update then
                    OneMiniMap.ButtonCollector:Update()
                end
            end
            local dirStr = val and "Grow to the Left" or "Grow to the Right"
            OneMiniMap:Print("|cff00ccffOneMiniMap|r: Button Collector column growth set to " .. dirStr .. ".")
        end)
    cbGrow:SetPoint("TOPLEFT", frame, "TOPLEFT", 18, yOfs)
    yOfs = yOfs - spacing

    -- 10. Route Messages to 'OneAddon' Chat Tab
    local cbChatTab = CreateCheckbox(frame, "Route Addon Messages to 'OneAddon' Chat Tab", 
        function() return OneMiniMapDB and (OneMiniMapDB.routeToOneAddonTab ~= false) end,
        function(val)
            OneMiniMapDB.routeToOneAddonTab = val
            local dest = val and "'OneAddon' tab" or "General chat"
            OneMiniMap:Print("|cff00ccffOneMiniMap|r: Addon messages routed to " .. dest .. ".")
        end)
    cbChatTab:SetPoint("TOPLEFT", frame, "TOPLEFT", 18, yOfs)
    yOfs = yOfs - spacing

    -- 11. Group Map Elements
    local cbGroup = CreateCheckbox(frame, "Group Map Elements (Move as 1 Unit)", 
        function() return OneMiniMapDB and OneMiniMapDB.groupElements end,
        function(val)
            if OneMiniMap.SetGroupElements then
                OneMiniMap:SetGroupElements(val)
            else
                OneMiniMapDB.groupElements = val
            end
            local st = val and "|cff20ff20GROUPED|r" or "|cffffaa00UNGROUPED|r"
            OneMiniMap:Print("|cff00ccffOneMiniMap|r: Map elements " .. st .. ".")
        end)
    cbGroup:SetPoint("TOPLEFT", frame, "TOPLEFT", 18, yOfs)
    yOfs = yOfs - spacing

    -- 12. Show Alignment Grid (Blizzard Center Grid)
    local cbShowGrid = CreateCheckbox(frame, "Show Alignment Grid (Blizzard Center)", 
        function() return OneMiniMapDB and OneMiniMapDB.showGrid end,
        function(val)
            OneMiniMapDB.showGrid = val
            if OneMiniMap.UpdateGridOverlay then
                OneMiniMap:UpdateGridOverlay()
            end
        end)
    cbShowGrid:SetPoint("TOPLEFT", frame, "TOPLEFT", 18, yOfs)
    yOfs = yOfs - spacing

    -- 13. Snap Frames to Grid
    local cbSnapGrid = CreateCheckbox(frame, "Snap Frames to Grid", 
        function() return OneMiniMapDB and OneMiniMapDB.snapToGrid end,
        function(val)
            OneMiniMapDB.snapToGrid = val
            local st = val and "|cff20ff20ON|r" or "|cffff2020OFF|r"
            OneMiniMap:Print("|cff00ccffOneMiniMap|r: Snap to grid " .. st .. ".")
        end)
    cbSnapGrid:SetPoint("TOPLEFT", frame, "TOPLEFT", 18, yOfs)
    yOfs = yOfs - 38

    -- Minimap Scale Slider
    local sliderScale = CreateSlider(frame, "Minimap Scale", 0.6, 1.8, 0.05,
        function() return OneMiniMapDB and OneMiniMapDB.scale or 1.0 end,
        function(val)
            if OneMiniMap.SetScale then
                OneMiniMap:SetScale(val)
            end
        end)
    sliderScale:SetPoint("TOPLEFT", frame, "TOPLEFT", 24, yOfs)
    yOfs = yOfs - 36

    -- Action Buttons
    local btnReset = CreateButton(frame, "Reset Positions", 150, 24, function()
        OneMiniMapDB.mapPosition = nil
        OneMiniMapDB.titlePosition = nil
        OneMiniMapDB.clockPosition = nil
        OneMiniMapDB.coordPosition = nil
        OneMiniMapDB.buttonCollectorPosition = nil
        OneMiniMapDB.titleGroupOffset = nil
        OneMiniMapDB.clockGroupOffset = nil
        OneMiniMapDB.coordGroupOffset = nil
        OneMiniMapDB.collectorGroupOffset = nil
        OneMiniMapDB.optionsPosition = nil
        OneMiniMap:RestorePositions()
        if OneMiniMap.ButtonCollector and OneMiniMap.ButtonCollector.Update then
            OneMiniMap.ButtonCollector:Update()
        end
        OptionsUI:RestorePosition()
        OneMiniMap:Print("|cff00ccffOneMiniMap|r: All frame positions reset to defaults.")
    end)
    btnReset:SetPoint("TOPLEFT", frame, "TOPLEFT", 18, yOfs)

    local btnBar = CreateButton(frame, "Reset Action Bar", 150, 24, function()
        if ChangeActionBarPage then
            ChangeActionBarPage(1)
        end
        OneMiniMap:Print("|cff00ccffOneMiniMap|r: Action bar reset to Page 1.")
    end)
    btnBar:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -18, yOfs)
    yOfs = yOfs - 30

    local btnTest = CreateButton(frame, "Toggle Test Mode (12 Buttons)", 324, 24, function()
        OneMiniMapDB.testMode = not OneMiniMapDB.testMode
        if OneMiniMap.ButtonCollector and OneMiniMap.ButtonCollector.Update then
            OneMiniMap.ButtonCollector:Update()
        end
        local st = OneMiniMapDB.testMode and "|cff20ff20ON (12 buttons, 2 columns)|r" or "|cffff2020OFF|r"
        OneMiniMap:Print("|cff00ccffOneMiniMap|r: Test mode " .. st .. ".")
    end)
    btnTest:SetPoint("TOPLEFT", frame, "TOPLEFT", 18, yOfs)

    -- Esc key closing
    if table and table.insert and UISpecialFrames then
        table.insert(UISpecialFrames, "OneMiniMapOptionsFrame")
    end

    frame:HookScript("OnShow", function()
        if OneMiniMap.UpdateGridOverlay then
            OneMiniMap:UpdateGridOverlay()
        end
    end)
    frame:HookScript("OnHide", function()
        if OneMiniMap.UpdateGridOverlay then
            OneMiniMap:UpdateGridOverlay()
        end
    end)

    standaloneWindow = frame
    self:RestorePosition()
    return frame
end

-------------------------------------------------------------------------------
-- Blizzard Interface Options Category Panel
-------------------------------------------------------------------------------
function OptionsUI:RegisterBlizzardPanel()
    if blizzardOptionsPanel then return end

    local panel = CreateFrame("Frame", "OneMiniMapBlizzardOptions", UIParent)
    panel.name = "OneMiniMap"
    panel:Hide()

    local icon = panel:CreateTexture(nil, "ARTWORK")
    icon:SetSize(28, 28)
    icon:SetPoint("TOPLEFT", panel, "TOPLEFT", 16, -16)
    icon:SetTexture("Interface\\Icons\\inv_misc_map02")

    local title = panel:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    title:SetPoint("LEFT", icon, "RIGHT", 10, 0)
    title:SetText("OneMiniMap")

    local subText = panel:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    subText:SetPoint("TOPLEFT", icon, "BOTTOMLEFT", 0, -8)
    subText:SetText("Modular Square MiniMap with metal frame styling, top coordinates, and button collector.")

    local openBtn = CreateButton(panel, "Open OneMiniMap Settings", 180, 26, function()
        if InterfaceOptionsFrame_Show then
            InterfaceOptionsFrame:Hide()
        end
        OptionsUI:Show()
    end)
    openBtn:SetPoint("TOPLEFT", subText, "BOTTOMLEFT", 0, -16)

    if InterfaceOptions_AddCategory then
        InterfaceOptions_AddCategory(panel)
    elseif Settings and Settings.RegisterCanvasLayoutCategory then
        local cat = Settings.RegisterCanvasLayoutCategory(panel, "OneMiniMap")
        if cat and cat.SetIcon then
            pcall(function() cat:SetIcon("Interface\\Icons\\inv_misc_map02") end)
        end
        Settings.RegisterAddOnCategory(cat)
    end

    panel:HookScript("OnShow", function()
        if OneMiniMap.UpdateGridOverlay then
            OneMiniMap:UpdateGridOverlay()
        end
    end)
    panel:HookScript("OnHide", function()
        if OneMiniMap.UpdateGridOverlay then
            OneMiniMap:UpdateGridOverlay()
        end
    end)

    blizzardOptionsPanel = panel
end

-------------------------------------------------------------------------------
-- Position Restore
-------------------------------------------------------------------------------
function OptionsUI:RestorePosition()
    if not standaloneWindow then return end

    standaloneWindow:ClearAllPoints()
    if OneMiniMapDB and OneMiniMapDB.optionsPosition then
        local pos = OneMiniMapDB.optionsPosition
        standaloneWindow:SetPoint(pos.point or "TOPRIGHT", UIParent, pos.relPoint or "TOPRIGHT", pos.x or -25, pos.y or -20)
    else
        -- Default: opens directly above the default position of Clock and Coords
        local anchorFrame = (OneMiniMap and OneMiniMap.coordFrame) or (OneMiniMap and OneMiniMap.titleFrame) or (OneMiniMap and OneMiniMap.mapFrame)
        if anchorFrame then
            standaloneWindow:SetPoint("BOTTOMRIGHT", anchorFrame, "TOPRIGHT", 0, 8)
        else
            standaloneWindow:SetPoint("TOPRIGHT", UIParent, "TOPRIGHT", -25, -20)
        end
    end
end

-------------------------------------------------------------------------------
-- Public API
-------------------------------------------------------------------------------
function OptionsUI:Show()
    local win = self:CreateStandaloneWindow()
    self:RestorePosition()
    win:Show()
end

function OptionsUI:Hide()
    if standaloneWindow then
        standaloneWindow:Hide()
    end
end

function OptionsUI:Toggle()
    local win = self:CreateStandaloneWindow()
    if win:IsShown() then
        win:Hide()
    else
        self:RestorePosition()
        win:Show()
    end
end

function OneMiniMap:ToggleOptions()
    OptionsUI:Toggle()
end

-------------------------------------------------------------------------------
-- Initialize
-------------------------------------------------------------------------------
function OptionsUI:Initialize()
    self:RegisterBlizzardPanel()
end
