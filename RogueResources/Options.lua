-- Options.lua
-- Copyright (c) 2026 Konchius. All rights reserved. See LICENSE.
-- The options window, the Settings page and the minimap button.
local addonName, RR = ...   -- private namespace shared across the addon's files

-- From the files loaded before this one.
local ApplyPoisonPosition, L, LayoutIcons = RR.ApplyPoisonPosition, RR.L, RR.LayoutIcons
local PoisonsAvailable, SND_FALLBACK_ICON, SpellName = RR.PoisonsAvailable, RR.SND_FALLBACK_ICON, RR.SpellName
local SpellTex = RR.SpellTex

-- Defined further down; declared here so the code above them can call them.
local RefreshOptions

-- ---------------------------------------------------------------------------
-- Options: a canvas panel registered under Options -> AddOns (the built-in
-- Settings UI). Holds a UI-scale slider and the drag-to-reorder / show-hide
-- ability list. Built once at login so it always appears in the AddOns list.
-- ---------------------------------------------------------------------------
local COL_W, COL_GAP = 270, 30        -- two columns of settings
local OPT_W = COL_W * 2 + COL_GAP
local SCALE_MIN, SCALE_MAX, SCALE_STEP = 0.5, 2.0, 0.05

-- The stacked bars (health is optional and off by default). BarOrder returns the saved
-- top-to-bottom order, repaired so every bar appears exactly once.
local BAR_LABEL = { cp = L.barCP, energy = L.barEnergy, health = L.barHealth }
local function BarOrder()
    local order, seen = {}, {}
    for _, k in ipairs(RR.db.barOrder or {}) do
        if BAR_LABEL[k] and not seen[k] then seen[k] = true; order[#order + 1] = k end
    end
    for _, k in ipairs(RR.defaults.barOrder) do
        if not seen[k] then seen[k] = true; order[#order + 1] = k end
    end
    RR.db.barOrder = order
    return order
end

local function BarShown(k)
    if k == "health" then return RR.db.healthShown and true or false end
    if k == "energy" then return not RR.db.energyHidden end
    return not RR.db.cpHidden
end

-- Move bar `key` to position `to` in the order (the others shift to make room).
local function MoveBarTo(f, key, to)
    local order = BarOrder()
    for i, k in ipairs(order) do
        if k == key then
            if i == to then return end
            table.remove(order, i)
            break
        end
    end
    table.insert(order, to, key)
    RR.ApplyBarVisibility(f)
    RefreshOptions(f)
end

-- Apply the saved UI scale to the bars and the (separate) poison frame together.
local function ApplyScale(f)
    local s = RR.db.scale or 1.0
    f:SetScale(s)
    if f.ripFrame then f.ripFrame:SetScale(s) end
    if f.drFrame then f.drFrame:SetScale(s) end
    -- The weapon frame can't be scaled mid-fight: it catches up when the fight ends.
    if f.poisonFrame then
        RR.AfterCombat("poisonScale", function() f.poisonFrame:SetScale(RR.db.scale or 1.0) end)
    end
end

-- Reset the bars and poison frame to their default positions (fresh copies so the saved
-- tables never alias RR.defaults), then re-anchor both. The Riposte proc spot goes back
-- above the bars and the Well Fed warning to the top of the screen.
local function ResetPositions(f)
    local dp, dpp = RR.defaults.position, RR.defaults.poisonPos
    RR.db.position  = { point = dp.point,  relativePoint = dp.relativePoint,  x = dp.x,  y = dp.y }
    RR.db.poisonPos = { point = dpp.point, relativePoint = dpp.relativePoint, x = dpp.x, y = dpp.y }
    RR.db.ripPos = nil
    RR.db.wellFedPos = nil
    RR.db.drPos = nil
    RR.ApplyPosition(f)
    ApplyPoisonPosition(f)
    RR.PlaceRiposte(f)
    RR.PlaceWellFed(f)
    RR.PlaceDR(f)
    print("|cff00ff88RogueResources:|r positions reset to default.")
end

-- Show/hide poison icons from the options checkbox. Toggling visibility of a frame that
-- parents secure buttons is blocked in combat, so guard and revert the check if locked.
local function TogglePoisonFromOptions(f, check)
    if InCombatLockdown and InCombatLockdown() then
        print("|cff00ff88RogueResources:|r can't toggle poison icons in combat.")
        check:SetChecked(not RR.db.poisonHidden)   -- revert to the real state
        return
    end
    RR.db.poisonHidden = not check:GetChecked()
    if f.poisonFrame then f.poisonFrame:SetShown(PoisonsAvailable() and not RR.db.poisonHidden) end
end

-- Build the shared options body into `body`: two columns of grouped settings, with the
-- lock / reset buttons underneath. Registers a "view" so RefreshOptions can keep every open
-- copy (the floating window AND the Settings page) in sync. Returns the body height.
local function PopulateOptions(f, body)
    local view = {}
    local x, y = 0, -4   -- cursor: the column's left edge, and how far down it has got

    -- A section heading with a thin rule under it.
    local function Header(text)
        local h = body:CreateFontString(nil, "ARTWORK", "GameFontNormal")
        h:SetPoint("TOPLEFT", x, y); h:SetText(text)
        local rule = body:CreateTexture(nil, "ARTWORK")
        rule:SetColorTexture(1, 0.82, 0, 0.3)
        rule:SetSize(COL_W, 1)
        rule:SetPoint("TOPLEFT", x, y - 16)
        y = y - 24
        return h, rule
    end

    -- A labelled checkbox at the cursor; `onClick` runs on toggle, then every options view
    -- is re-synced (the floating window and the Settings page share these settings).
    local function AddCheck(text, onClick)
        local c = CreateFrame("CheckButton", nil, body, "UICheckButtonTemplate")
        c:SetPoint("TOPLEFT", x - 2, y); c:SetSize(26, 26)
        local t = c:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
        t:SetPoint("LEFT", c, "RIGHT", 2, 0); t:SetText(text)
        c:SetScript("OnClick", function(self) onClick(self); RefreshOptions(f) end)
        y = y - 28
        return c
    end

    -- A percentage slider with its label above it and its value to its right. `onChange`
    -- gets the value snapped to `step`.
    local function AddSlider(text, lo, hi, step, onChange)
        local label = body:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
        label:SetPoint("TOPLEFT", x, y - 4); label:SetText(text)
        y = y - 24
        local s = CreateFrame("Slider", nil, body, "OptionsSliderTemplate")
        s:SetPoint("TOPLEFT", x + 6, y)
        s:SetWidth(190)
        s:SetMinMaxValues(lo, hi)
        s:SetValueStep(step)
        s:SetObeyStepOnDrag(true)
        if s.Low  then s.Low:SetText(math.floor(lo * 100) .. "%") end
        if s.High then s.High:SetText(math.floor(hi * 100) .. "%") end
        if s.Text then s.Text:SetText("") end
        local value = body:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
        value:SetPoint("LEFT", s, "RIGHT", 12, 0)
        s:SetScript("OnValueChanged", function(_, v)
            if f._syncing then return end               -- ignore programmatic sync SetValue
            onChange(math.floor(v / step + 0.5) * step)
            RefreshOptions(f)                           -- update value text + the other view
        end)
        y = y - 38
        return s, value, label
    end

    -- ===== Left column: General, Bars =====
    Header(L.secGeneral)
    view.slider, view.scaleVal = AddSlider(L.scale, SCALE_MIN, SCALE_MAX, SCALE_STEP, function(v)
        RR.db.scale = v
        ApplyScale(f)
    end)
    -- Show the bars + icons only while in combat (poison icons unaffected).
    view.combatCheck = AddCheck(L.combatOnly, function(self)
        RR.db.combatOnly = self:GetChecked() and true or false
        RR.UpdateCombatVisibility(f)
    end)
    -- Warn when the Well Fed food buff is missing.
    view.wellFedCheck = AddCheck(L.warnWellFed, function(self)
        RR.db.wellFedWarn = self:GetChecked() and true or false
        RR.UpdateWellFed(f)
    end)
    y = y - 8

    Header(L.secBars)
    view.energyCheck = AddCheck(L.showEnergy, function(self)
        RR.db.energyHidden = not self:GetChecked()
        RR.ApplyBarVisibility(f)
    end)
    view.cpCheck = AddCheck(L.showCP, function(self)
        RR.db.cpHidden = not self:GetChecked()
        RR.ApplyBarVisibility(f)
    end)
    view.healthCheck = AddCheck(L.showHealth, function(self)
        RR.db.healthShown = self:GetChecked() and true or false
        RR.ApplyBarVisibility(f)
        RR.UpdateHealth(f)
    end)
    view.percentCheck = AddCheck(L.textPercent, function(self)
        RR.db.textPercent = self:GetChecked() and true or false
        RR.UpdateHealth(f)
    end)

    -- Bar order: press a row and move the mouse up or down; the bar swaps places with
    -- each row it passes over (the list and the bars on screen update as you go).
    -- Labels are filled in RefreshOptions.
    local orderLabel = body:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
    orderLabel:SetPoint("TOPLEFT", x, y - 4); orderLabel:SetText(L.barOrder)
    local orderHint = body:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall")
    orderHint:SetPoint("LEFT", orderLabel, "RIGHT", 8, 0); orderHint:SetText(L.barOrderHint)
    y = y - 24
    view.orderRows = {}
    local rows = view.orderRows

    -- Which row the cursor is over (clamped to the first/last row).
    local function RowUnderCursor()
        local cy = select(2, GetCursorPosition()) / body:GetEffectiveScale()
        for i, r in ipairs(rows) do
            if cy >= (r:GetBottom() or 0) then return i end
        end
        return #rows
    end

    local dragKey
    local function EndDrag()
        body:SetScript("OnUpdate", nil)
        dragKey = nil
    end

    for i = 1, #RR.defaults.barOrder do
        local row = CreateFrame("Button", nil, body)
        row:SetPoint("TOPLEFT", x + 4, y); row:SetSize(220, 22)
        local bg = row:CreateTexture(nil, "BACKGROUND")
        bg:SetAllPoints()
        bg:SetColorTexture(1, 1, 1, 0.05)
        row:SetHighlightTexture("Interface\\Buttons\\UI-Listbox-Highlight2", "ADD")
        row:GetHighlightTexture():SetAlpha(0.35)
        for g = 0, 2 do   -- three short lines on the left, the usual "drag me" handle
            local line = row:CreateTexture(nil, "ARTWORK")
            line:SetColorTexture(0.8, 0.8, 0.8, 0.6)
            line:SetSize(10, 1)
            line:SetPoint("LEFT", 6, 3 - g * 3)
        end
        row.label = row:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
        row.label:SetPoint("LEFT", 24, 0)
        -- Track from the press itself (no drag threshold), so rows swap the moment the
        -- cursor crosses into the next one.
        row:SetScript("OnMouseDown", function()
            dragKey = BarOrder()[i]
            body:SetScript("OnUpdate", function()
                if not IsMouseButtonDown("LeftButton") then EndDrag() return end
                MoveBarTo(f, dragKey, RowUnderCursor())
            end)
        end)
        row:SetScript("OnMouseUp", EndDrag)
        rows[i] = row
        y = y - 24
    end
    local leftBottom = y

    -- ===== Right column: Cooldowns, Poisons, Diminishing returns, Riposte =====
    x, y = COL_W + COL_GAP, -4
    Header(L.secCooldowns)
    view.cooldownsCheck = AddCheck(L.showCooldowns, function(self)
        RR.db.cooldownsHidden = not self:GetChecked()
        LayoutIcons(f)
    end)
    -- Open the cooldown layout editor.
    local arrangeBtn = CreateFrame("Button", nil, body, "UIPanelButtonTemplate")
    arrangeBtn:SetPoint("TOPLEFT", x + 2, y - 2); arrangeBtn:SetSize(248, 22)
    arrangeBtn:SetText(L.arrangeBtn)
    arrangeBtn:SetScript("OnClick", function() RR.ToggleLayoutEditor(f) end)
    y = y - 38

    Header(L.secPoisons)
    view.poisonCheck = AddCheck(L.showPoison, function(self) TogglePoisonFromOptions(f, self) end)
    y = y - 8

    -- Diminishing returns on enemy players (DR.lua).
    Header(L.secDR)
    view.drCheck = AddCheck(L.showDR, function(self)
        RR.db.drShown = self:GetChecked() and true or false
        RR.UpdateDR(f)
    end)
    y = y - 8

    -- Riposte: its settings only show once you have the talent (see RefreshOptions). Last
    -- in the column, so nothing else moves when they're hidden.
    local ripName = SpellName(14251) or "Riposte"
    local ripHead, ripRule = Header(ripName)
    view.ripCheck = AddCheck(L.showRip:format(ripName), function(self)
        RR.db.ripHidden = not self:GetChecked()   -- the 0.1s Riposte update picks it up
    end)
    local ripLabel
    view.ripSlider, view.ripVal, ripLabel = AddSlider(L.ripSize:format(ripName), 1.0, 3.0, 0.1, function(v)
        RR.db.ripSize = v
        RR.SizeRiposte(f)
        RR.ripPreviewUntil = GetTime() + 3   -- show the icon while you're sizing it, even when locked
    end)
    view.ripParts = { ripHead, ripRule, view.ripCheck, ripLabel, view.ripSlider, view.ripVal }

    -- ===== Underneath both: lock / reset positions =====
    x, y = 0, math.min(leftBottom, y) - 12
    local lockBtn = CreateFrame("Button", nil, body, "UIPanelButtonTemplate")
    lockBtn:SetPoint("TOPLEFT", 2, y); lockBtn:SetSize(110, 22)
    lockBtn:SetScript("OnClick", function()
        RR.SetLocked(f, not RR.db.locked)
        RefreshOptions(f)
    end)
    view.lockBtn = lockBtn
    local resetBtn = CreateFrame("Button", nil, body, "UIPanelButtonTemplate")
    resetBtn:SetPoint("LEFT", lockBtn, "RIGHT", 8, 0); resetBtn:SetSize(130, 22)
    resetBtn:SetText(L.resetPositions)
    resetBtn:SetScript("OnClick", function() ResetPositions(f) end)
    y = y - 26

    f.optionViews = f.optionViews or {}
    f.optionViews[#f.optionViews + 1] = view

    local bodyH = -y + 8
    body:SetSize(OPT_W, bodyH)
    return bodyH, view
end

-- The embedded copy under Options -> AddOns (built at login so it always appears).
local function BuildSettingsPanel(f)
    if f.settingsPanel then return f.settingsPanel end
    local panel = CreateFrame("Frame", nil, UIParent)
    panel.name = "Rogue Resources"

    local title = panel:CreateFontString(nil, "ARTWORK", "GameFontNormalLarge")
    title:SetPoint("TOPLEFT", 16, -16)
    title:SetText("Rogue Resources")

    local sub = panel:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
    sub:SetPoint("TOPLEFT", title, "BOTTOMLEFT", 0, -6)
    sub:SetPoint("RIGHT", panel, "RIGHT", -24, 0)
    sub:SetJustifyH("LEFT")
    sub:SetText(L.panelDesc)

    local body = CreateFrame("Frame", nil, panel)
    body:SetPoint("TOPLEFT", sub, "BOTTOMLEFT", 0, -22)
    PopulateOptions(f, body)

    -- Refresh the rows/slider each time the page is shown (Blizzard opens it, not us).
    panel:SetScript("OnShow", function() RefreshOptions(f) end)

    -- Register under Options -> AddOns. Prefer the modern Settings API; fall back to the
    -- legacy InterfaceOptions registration on older API surfaces.
    if Settings and Settings.RegisterCanvasLayoutCategory and Settings.RegisterAddOnCategory then
        local category = Settings.RegisterCanvasLayoutCategory(panel, "Rogue Resources")
        Settings.RegisterAddOnCategory(category)
        RR.settingsCategory = category
    elseif InterfaceOptions_AddCategory then
        InterfaceOptions_AddCategory(panel)
    end

    f.settingsPanel = panel
    RefreshOptions(f)   -- populate the just-built rows
    return panel
end

-- A movable Blizzard-style window: title bar, close button, framed edges and a darker
-- inset for the content. If this client lacks the template, fall back to the classic
-- dialog-box border. Named so ESC closes it. Returns the window, the content's top
-- offset, and the extra height the frame adds around its content.
local function CreateWindow(name, titleText)
    local ok, win = pcall(CreateFrame, "Frame", name, UIParent, "BasicFrameTemplateWithInset")
    -- Some clients create the frame without the template instead of erroring, so check
    -- that the template's pieces actually exist.
    local templated = ok and win and (win.TitleBg or win.CloseButton) and true or false
    if not templated then
        if ok and win then win:Hide() end   -- discard the bare frame
        win = CreateFrame("Frame", name, UIParent, BackdropTemplateMixin and "BackdropTemplate" or nil)
        if win.SetBackdrop then
            win:SetBackdrop({
                bgFile = "Interface\\DialogFrame\\UI-DialogBox-Background",
                edgeFile = "Interface\\DialogFrame\\UI-DialogBox-Border",
                tile = true, tileSize = 32, edgeSize = 32,
                insets = { left = 11, right = 12, top = 12, bottom = 11 },
            })
        end
        local close = CreateFrame("Button", nil, win, "UIPanelCloseButton")
        close:SetPoint("TOPRIGHT", -4, -4)
    end
    win:SetFrameStrata("DIALOG")
    win:SetMovable(true); win:EnableMouse(true)
    win:SetClampedToScreen(true)
    -- Moved only by its title bar, so dragging things inside the window (or just missing
    -- them) never drags the whole window.
    local handle = CreateFrame("Frame", nil, win)
    handle:SetPoint("TOPLEFT", 0, 0)
    handle:SetPoint("TOPRIGHT", -28, 0)   -- leave the close button clickable
    handle:SetHeight(templated and 24 or 32)
    handle:EnableMouse(true)
    handle:RegisterForDrag("LeftButton")
    -- win.OnMoved (optional): called every frame while the window is dragged, so windows
    -- docked to it can follow / switch sides live.
    handle:SetScript("OnDragStart", function()
        win:StartMoving()
        if win.OnMoved then handle:SetScript("OnUpdate", function() win.OnMoved() end) end
    end)
    -- Remember where the window was left (per window, in the saved settings), and open it
    -- there next time; centered until it's first moved.
    function win.SavePos()
        local p, _, rp, x, y = win:GetPoint()
        if not p then return end
        RR.db.windowPos = RR.db.windowPos or {}
        RR.db.windowPos[name] = { point = p, relativePoint = rp or p, x = x or 0, y = y or 0 }
    end
    handle:SetScript("OnDragStop", function()
        win:StopMovingOrSizing()
        handle:SetScript("OnUpdate", nil)
        if win.OnMoved then win.OnMoved() end
        -- We save the position ourselves; stop the client also caching it for this named
        -- frame, which could fight ours on login.
        if win.SetUserPlaced then win:SetUserPlaced(false) end
        win.SavePos()
    end)
    local saved = RR.db.windowPos and RR.db.windowPos[name]
    if saved then
        win:SetPoint(saved.point, UIParent, saved.relativePoint, saved.x, saved.y)
    else
        win:SetPoint("CENTER")
    end
    -- ESC closes it. Handled here rather than via UISpecialFrames: opening some game panels
    -- (the spellbook, for one) closes every window on that list, and the layout editor has
    -- to stay open while spells are dragged out of the spellbook. Keys always pass through
    -- to the game except the ESC that closes us. Keyboard pass-through can't be changed in
    -- combat, so there it's left on (ESC then also opens the game menu, as it normally would).
    local function SetupKeys()
        win:EnableKeyboard(true)
        win:SetPropagateKeyboardInput(true)
        win:SetScript("OnKeyDown", function(self, key)
            if InCombatLockdown() then
                -- Pass-through can't be changed in combat: close anyway, and the ESC also
                -- reaches the game (opening its menu, as ESC normally would).
                if key == "ESCAPE" then self:Hide() end
                return
            end
            if key == "ESCAPE" then
                self:SetPropagateKeyboardInput(false)   -- swallow this ESC
                self:Hide()
                C_Timer.After(0, function()
                    if not InCombatLockdown() then self:SetPropagateKeyboardInput(true) end
                end)
            end
        end)
    end
    -- Never take the keyboard without pass-through: if built mid-combat, wait for it to end.
    if InCombatLockdown() then
        local waiter = CreateFrame("Frame")
        waiter:RegisterEvent("PLAYER_REGEN_ENABLED")
        waiter:SetScript("OnEvent", function(self)
            self:UnregisterAllEvents()
            SetupKeys()
        end)
    else
        SetupKeys()
    end

    -- Title: the template's own title bar text when present, else our own heading.
    if templated and win.TitleText then
        win.TitleText:SetText(titleText)
    else
        local title = win:CreateFontString(nil, "OVERLAY", "GameFontNormal")
        title:SetPoint("TOP", 0, templated and -5 or -16)
        title:SetText(titleText)
    end
    win:Hide()   -- new frames start shown; callers open it themselves
    return win, (templated and -36 or -42), (templated and 50 or 58)
end

-- The standalone, draggable options window that /rr options opens. Shows the same
-- controls as the Settings -> AddOns page (both are kept in sync via RefreshOptions).
local function BuildOptions(f)
    if f.optWindow then return f.optWindow end
    local opt, top, extraH = CreateWindow("RogueResourcesOptionsFrame", "Rogue Resources")
    local body = CreateFrame("Frame", nil, opt)
    body:SetPoint("TOPLEFT", 18, top)
    local bodyH = PopulateOptions(f, body)
    opt:SetSize(OPT_W + 36, bodyH + extraH)

    opt:SetScript("OnShow", function() RefreshOptions(f) end)
    opt:Hide()   -- new frames start shown; hide so the first /rr options opens it
    f.optWindow = opt
    return opt
end

-- Refresh EVERY built options view (floating window + Settings page) from saved state:
-- the scale slider/value, buttons and checkboxes. `f._syncing` guards the slider so the
-- programmatic SetValue below doesn't re-fire OnValueChanged.
function RefreshOptions(f)
    if not f.optionViews then return end
    local s = RR.db.scale or 1.0
    f._syncing = true
    for _, view in ipairs(f.optionViews) do
        -- Only push a value that actually differs, so we don't fight the thumb of the
        -- slider currently being dragged (its value already equals s after snapping).
        if view.slider and math.abs((view.slider:GetValue() or 0) - s) > 1e-4 then
            view.slider:SetValue(s)
        end
        if view.scaleVal then view.scaleVal:SetText(math.floor(s * 100 + 0.5) .. "%") end
        local rs = RR.db.ripSize or 1
        if view.ripSlider and math.abs((view.ripSlider:GetValue() or 0) - rs) > 1e-4 then
            view.ripSlider:SetValue(rs)
        end
        if view.ripVal then view.ripVal:SetText(math.floor(rs * 100 + 0.5) .. "%") end
        if view.drCheck then view.drCheck:SetChecked(RR.db.drShown and true or false) end
        if view.ripParts then   -- the Riposte settings: only with the talent
            local known = RR.RiposteKnown and RR.RiposteKnown() or false
            for _, part in ipairs(view.ripParts) do part:SetShown(known) end
        end
        if view.lockBtn then view.lockBtn:SetText(RR.db.locked and L.unlock or L.lock) end
        if view.poisonCheck then view.poisonCheck:SetChecked(not RR.db.poisonHidden) end
        if view.ripCheck then view.ripCheck:SetChecked(not RR.db.ripHidden) end
        if view.energyCheck then view.energyCheck:SetChecked(not RR.db.energyHidden) end
        if view.cpCheck then view.cpCheck:SetChecked(not RR.db.cpHidden) end
        if view.healthCheck then view.healthCheck:SetChecked(RR.db.healthShown and true or false) end
        if view.cooldownsCheck then view.cooldownsCheck:SetChecked(not RR.db.cooldownsHidden) end
        if view.percentCheck then view.percentCheck:SetChecked(RR.db.textPercent and true or false) end
        if view.orderRows then
            local order = BarOrder()
            for i, row in ipairs(view.orderRows) do
                local k = order[i]
                row.label:SetText(i .. ".  " .. BAR_LABEL[k])
                row.label:SetAlpha(BarShown(k) and 1 or 0.45)   -- dim bars that are turned off
            end
        end
        if view.combatCheck then view.combatCheck:SetChecked(RR.db.combatOnly and true or false) end
        if view.wellFedCheck then view.wellFedCheck:SetChecked(RR.db.wellFedWarn and true or false) end
    end
    f._syncing = false
end

-- /rr options: toggle the standalone floating window.
local function ToggleOptions(f)
    local opt = BuildOptions(f)
    if opt:IsShown() then opt:Hide() else RefreshOptions(f); opt:Show() end
end

-- A draggable minimap button (parented to the Minimap, positioned by angle on the ring)
-- that opens the options window. Uses the Slice and Dice icon. Position is saved.
local function BuildMinimapButton(f)
    if f.minimapButton or not Minimap then return f and f.minimapButton end
    local b = CreateFrame("Button", "RogueResourcesMinimapButton", Minimap)
    b:SetSize(31, 31); b:SetFrameStrata("MEDIUM"); b:SetFrameLevel(8)
    b:RegisterForClicks("AnyUp")
    b:RegisterForDrag("LeftButton")

    -- Standard LibDBIcon-style layout: a small icon inset inside the tracking-border ring,
    -- so the button reads as a round minimap button rather than a bare square.
    local bg = b:CreateTexture(nil, "BACKGROUND")
    bg:SetSize(20, 20); bg:SetPoint("TOPLEFT", 7, -5)
    bg:SetTexture("Interface\\Minimap\\UI-Minimap-Background")
    local icon = b:CreateTexture(nil, "ARTWORK")
    icon:SetSize(17, 17); icon:SetPoint("TOPLEFT", 7, -6)
    icon:SetTexture(SpellTex(5171) or SND_FALLBACK_ICON)
    icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    local border = b:CreateTexture(nil, "OVERLAY")
    border:SetSize(53, 53); border:SetPoint("TOPLEFT")
    border:SetTexture("Interface\\Minimap\\MiniMap-TrackingBorder")

    -- Sit on the minimap ring: radius from the minimap's own size (works whatever its
    -- scale/shape), not a hardcoded value that overlaps a larger minimap.
    local function place()
        local a = math.rad(RR.db.minimapAngle or 200)
        local r = (Minimap:GetWidth() / 2) + 5
        b:SetPoint("CENTER", Minimap, "CENTER", math.cos(a) * r, math.sin(a) * r)
    end
    place()

    b:SetScript("OnDragStart", function(self)
        self:SetScript("OnUpdate", function()
            local mx, my = Minimap:GetCenter()
            local cx, cy = GetCursorPosition()
            local sc = Minimap:GetEffectiveScale()
            RR.db.minimapAngle = math.deg(math.atan2(cy / sc - my, cx / sc - mx))
            place()
        end)
    end)
    b:SetScript("OnDragStop", function(self) self:SetScript("OnUpdate", nil) end)
    b:SetScript("OnClick", function() ToggleOptions(f) end)
    b:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_LEFT")
        GameTooltip:AddLine("Rogue Resources")
        GameTooltip:AddLine(L.clickToOpen, 1, 1, 1)
        GameTooltip:Show()
    end)
    b:SetScript("OnLeave", function() GameTooltip:Hide() end)

    f.minimapButton = b
    return b
end

-- Register with the Addon Compartment (the button list on the minimap) if the client
-- supports it. Clicking the entry opens the options window. Registered once.
local function RegisterAddonCompartment(f)
    if RR.compartmentRegistered then return end
    if not (AddonCompartmentFrame and AddonCompartmentFrame.RegisterAddon) then return end
    AddonCompartmentFrame:RegisterAddon({
        text = "Rogue Resources",
        icon = SpellTex(5171) or SND_FALLBACK_ICON,
        notCheckable = true,
        registerForAnyClick = true,
        func = function() ToggleOptions(f) end,
    })
    RR.compartmentRegistered = true
end

-- For the files loaded after this one.
RR.ApplyScale, RR.BarOrder, RR.BarShown = ApplyScale, BarOrder, BarShown
RR.BuildMinimapButton, RR.BuildSettingsPanel = BuildMinimapButton, BuildSettingsPanel
RR.CreateWindow, RR.RefreshOptions = CreateWindow, RefreshOptions
RR.RegisterAddonCompartment, RR.SCALE_MAX, RR.SCALE_MIN = RegisterAddonCompartment, SCALE_MAX, SCALE_MIN
RR.ToggleOptions = ToggleOptions
