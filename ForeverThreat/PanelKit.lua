-- The workspace's panel kit: the small settings window a gear opens beside
-- the thing it changes (AGENTS.md "Gears and quick settings"; the user's
-- choices of 13 October 2026, Square Forever Minimap's panel the model).
-- The master is tools/panel-kit/PanelKit.lua. Each addon whose gear opens a
-- panel keeps an identical copy at its root, listed in its TOC before the
-- files that use ns.PanelKit. Change only the master, test it with
--   lua5.1 tools/panel-kit/tests/run.lua
-- and copy it out with tools/panel-kit/Sync-PanelKit.ps1. An addon must
-- still work if the file is missing (ns.PanelKit nil): its gear then opens
-- the settings page instead.
--
-- The kit draws the window only: a title bar (drag to move it, an x to close
-- it), a content area the addon builds its own rows into with its own page
-- toolkit (the same code as its settings page, so the two never differ),
-- and an All options... button at the foot. Escape closes it out of combat
-- (SetPropagateKeyboardInput is restricted in combat); the x closes it
-- always. It opens on the bags' layer (MEDIUM) in front of the other windows,
-- or on an open Options window's layer, and a click brings it forward.
--
-- Calls:
--   ns.PanelKit.New(options) -> panel. options:
--       title        the title bar's text
--       width        the content's width (400)
--       allOptions   function: All options... calls it (no button without it)
--       allTip       All options...'s tooltip ("Open every setting ...")
--       place        { get = function() -> { x, y } or nil, set = function(place) }:
--                    where the panel was left (its top left, in UI units from
--                    the bottom left of the screen); without it the panel
--                    opens beside its owner every time
--       onShow, onHide   functions
--   panel.frame      the window
--   panel.content    rows go here; its top left is the content's top left
--   panel.Fit(height)   the content's height: the window grows to fit, and
--                    scrolls past maxHeight (70% of the screen)
--   panel.Open(owner)   shows it, beside owner (right of it when there is
--                    room, else left) unless place has a saved spot, held
--                    by the point owner is anchored by so that owner
--                    resizing leaves it where it is (kit 3); when
--                    owner hides (a bar locked, its strip gone) the panel
--                    closes too (kit 2). owner must be the addon's own
--                    frame: the kit hooks its OnHide.
--   panel.Toggle(owner), panel.Close(), panel.IsOpen()
--   panel.SetTitle(text)

local _, ns = ...

local Kit = {}
ns.PanelKit = Kit
Kit.VERSION = 3

local WHITE = "Interface\\Buttons\\WHITE8X8"
local BACKDROP = { bgFile = WHITE, edgeFile = WHITE, edgeSize = 1 }
local EDGE = { edgeFile = WHITE, edgeSize = 1 }
local GOLD = { 0.95, 0.76, 0.35 }
local TITLE_H, FOOT_H, PAD = 22, 28, 1
local DEFAULT_WIDTH, MAX_SHARE = 400, 0.7
local GAP = 8
Kit.ALL_TIP = "Open every setting of this addon on its settings page."

-- The layer a panel opens on: an open Options window's, so a panel opened
-- beside it shows in front of it, else MEDIUM, the bags' layer
-- (ContainerFrame.xml frameStrata="MEDIUM" toplevel="true"). Forever Skin's
-- rebuilt Options window (DIALOG) is asked first, because Skin keeps
-- Blizzard's SettingsPanel (HIGH, Blizzard_SettingsPanel.xml) shown behind
-- it. Written, never read: GetFrameStrata can return a secret.
local OPTIONS_WINDOWS = { { "ForeverSkinOptionsFrame", "DIALOG" }, { "SettingsPanel", "HIGH" } }
local function OpeningLayer()
    for _, entry in ipairs(OPTIONS_WINDOWS) do
        local window = _G[entry[1]]
        if type(window) == "table" and type(window.IsShown) == "function" and window:IsShown() == true then return entry[2] end
    end
    return "MEDIUM"
end
Kit.OpeningLayer = OpeningLayer

-- A plain number from a read that can come back secret, else nil.
local function Plain(value)
    if issecretvalue and issecretvalue(value) then return nil end
    if type(value) ~= "number" then return nil end
    return value
end

-- The workspace's flat button: a black edge, and on hover a gold line
-- inside it.
local function FlatButton(parent, text, width, height, tip, tipTitle)
    local button = CreateFrame("Button", nil, parent, "BackdropTemplate")
    button:SetSize(width, height)
    button:SetBackdrop(BACKDROP)
    button:SetBackdropColor(0.14, 0.145, 0.16, 1)
    button:SetBackdropBorderColor(0, 0, 0, 1)
    local gold = CreateFrame("Frame", nil, button, "BackdropTemplate")
    gold:SetPoint("TOPLEFT", 1, -1)
    gold:SetPoint("BOTTOMRIGHT", -1, 1)
    gold:SetBackdrop(EDGE)
    gold:SetBackdropBorderColor(0.8, 0.62, 0.25, 1)
    gold:Hide()
    button.gold = gold
    local label = button:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    label:SetPoint("CENTER", 0, 0)
    label:SetText(text)
    button.label = label
    button:SetScript("OnEnter", function(self)
        self:SetBackdropColor(0.24, 0.20, 0.12, 1)
        gold:Show()
        if tip then
            GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
            GameTooltip:SetText(tipTitle or text)
            GameTooltip:AddLine(tip, 0.85, 0.85, 0.85, true)
            GameTooltip:Show()
        end
    end)
    button:SetScript("OnLeave", function(self)
        self:SetBackdropColor(0.14, 0.145, 0.16, 1)
        gold:Hide()
        if tip then GameTooltip:Hide() end
    end)
    return button
end

function Kit.New(options)
    options = options or {}
    local width = options.width or DEFAULT_WIDTH
    local panel = { width = width }

    local frame = CreateFrame("Frame", nil, UIParent, "BackdropTemplate")
    frame:Hide()
    frame:SetFrameStrata("MEDIUM")
    frame:SetToplevel(true)
    frame:SetClampedToScreen(true)
    frame:SetMovable(true)
    frame:EnableMouse(true)
    frame:SetBackdrop(BACKDROP)
    frame:SetBackdropColor(0.075, 0.08, 0.09, 0.98)
    frame:SetBackdropBorderColor(0, 0, 0, 1)
    frame:SetSize(width + 2 * PAD, TITLE_H + FOOT_H + 40)
    panel.frame = frame

    -- The title bar: drag it to move the panel.
    local bar = CreateFrame("Frame", nil, frame, "BackdropTemplate")
    bar:SetPoint("TOPLEFT", PAD, -PAD)
    bar:SetPoint("TOPRIGHT", -PAD, -PAD)
    bar:SetHeight(TITLE_H - PAD)
    bar:SetBackdrop(BACKDROP)
    bar:SetBackdropColor(0.09, 0.094, 0.106, 1)
    bar:SetBackdropBorderColor(0, 0, 0, 1)
    bar:EnableMouse(true)
    bar:RegisterForDrag("LeftButton")
    panel.bar = bar
    local title = bar:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    title:SetPoint("LEFT", 8, 0)
    title:SetPoint("RIGHT", -28, 0)
    title:SetJustifyH("LEFT")
    title:SetTextColor(GOLD[1], GOLD[2], GOLD[3])
    title:SetText(options.title or "")
    panel.title = title
    local close = FlatButton(bar, "x", 18, 16, "Close this panel. Escape closes it too, out of combat.", "Close")
    close:SetPoint("RIGHT", -2, 0)
    close.label:SetTextColor(0.85, 0.4, 0.4)
    close:SetScript("OnClick", function() frame:Hide() end)
    panel.close = close

    -- The content scrolls only when it is taller than the panel may grow.
    local scroll = CreateFrame("ScrollFrame", nil, frame)
    scroll:SetPoint("TOPLEFT", PAD, -TITLE_H)
    scroll:SetPoint("BOTTOMRIGHT", -PAD, FOOT_H)
    scroll:EnableMouseWheel(true)
    local content = CreateFrame("Frame", nil, scroll)
    content:SetSize(width, 40)
    scroll:SetScrollChild(content)
    panel.scroll, panel.content = scroll, content
    scroll:SetScript("OnMouseWheel", function(self, delta)
        local range = Plain(self:GetVerticalScrollRange()) or 0
        local now = Plain(self:GetVerticalScroll()) or 0
        self:SetVerticalScroll(math.max(0, math.min(range, now - delta * 40)))
    end)

    -- All options... at the foot.
    if options.allOptions then
        local all = FlatButton(frame, "All options...", 110, 18, options.allTip or Kit.ALL_TIP)
        all:SetPoint("BOTTOMRIGHT", -8, 5)
        all.label:SetTextColor(0.85, 0.85, 0.85)
        all:SetScript("OnClick", function() options.allOptions() end)
        panel.all = all
    end

    function panel.SetTitle(text) title:SetText(text or "") end

    local contentHeight = 40
    function panel.Fit(height)
        contentHeight = math.max(1, math.ceil(height or contentHeight))
        content:SetHeight(contentHeight)
        local screen = Plain(UIParent:GetHeight()) or 768
        local room = math.floor(screen * MAX_SHARE)
        local inner = math.min(contentHeight, room - TITLE_H - FOOT_H)
        frame:SetHeight(TITLE_H + inner + FOOT_H)
        local range = math.max(0, contentHeight - inner)
        if (Plain(scroll:GetVerticalScroll()) or 0) > range then scroll:SetVerticalScroll(range) end
        return frame:GetHeight()
    end

    -- Where it was left, else beside the owner.
    local function SavePlace()
        if not options.place then return end
        local left, top = Plain(frame:GetLeft()), Plain(frame:GetTop())
        if left and top then options.place.set({ x = math.floor(left + 0.5), y = math.floor(top + 0.5) }) end
    end
    -- How many of the panel's units one of owner's is.
    local function Ratio(owner)
        local mine = Plain(type(frame.GetEffectiveScale) == "function" and frame:GetEffectiveScale() or nil)
        local theirs = Plain(type(owner.GetEffectiveScale) == "function" and owner:GetEffectiveScale() or nil)
        if not mine or not theirs or mine <= 0 or theirs <= 0 then return 1 end
        return theirs / mine
    end
    -- Beside the owner, held by the point the owner itself is anchored by
    -- (kit 3): that point stays put while the owner grows or shrinks, so a
    -- size slider in the panel no longer slides the panel (and the slider)
    -- along with the owner's edge, while moving the owner still takes the
    -- panel with it. False when the owner has no single plain anchor.
    local function PinBeside(owner, toRight)
        if type(owner.GetNumPoints) ~= "function" or owner:GetNumPoints() ~= 1 then return false end
        local point = owner:GetPoint(1)
        if type(point) ~= "string" or (issecretvalue and issecretvalue(point)) then return false end
        local left, right = Plain(owner:GetLeft()), Plain(owner:GetRight())
        local top, bottom = Plain(owner:GetTop()), Plain(owner:GetBottom())
        if not (left and right and top and bottom) then return false end
        local across = point:find("LEFT") and 0 or point:find("RIGHT") and 1 or 0.5
        local up = point:find("TOP") and 1 or point:find("BOTTOM") and 0 or 0.5
        local ratio = Ratio(owner)
        local pointX, pointY = (left + (right - left) * across) * ratio, (bottom + (top - bottom) * up) * ratio
        local x = toRight and right * ratio + GAP or left * ratio - GAP
        frame:SetPoint(toRight and "TOPLEFT" or "TOPRIGHT", owner, point, x - pointX, top * ratio - pointY)
        return true
    end
    bar:SetScript("OnDragStart", function() frame:StartMoving() end)
    bar:SetScript("OnDragStop", function()
        frame:StopMovingOrSizing()
        SavePlace()
    end)
    local function Place(owner)
        frame:ClearAllPoints()
        local saved = options.place and options.place.get()
        if type(saved) == "table" and Plain(saved.x) and Plain(saved.y) then
            frame:SetPoint("TOPLEFT", UIParent, "BOTTOMLEFT", saved.x, saved.y)
            return
        end
        local right, left = owner and Plain(owner:GetRight()), owner and Plain(owner:GetLeft())
        local top = owner and Plain(owner:GetTop())
        local screen = Plain(UIParent:GetWidth())
        local toRight = right and top and screen and right * Ratio(owner) + GAP + frame:GetWidth() <= screen
        if not (toRight or (left and top)) then
            frame:SetPoint("CENTER")
        elseif not PinBeside(owner, toRight) then
            if toRight then
                frame:SetPoint("TOPLEFT", owner, "TOPRIGHT", GAP, 0)
            else
                frame:SetPoint("TOPRIGHT", owner, "TOPLEFT", -GAP, 0)
            end
        end
    end

    -- Escape closes it, out of combat only; every other key passes on to
    -- the game.
    local function ListenForKeys()
        if not frame:IsShown() or InCombatLockdown() then return end
        frame:EnableKeyboard(true)
        frame:SetPropagateKeyboardInput(true)
    end
    frame:SetScript("OnKeyDown", function(self, key)
        if InCombatLockdown() then return end
        if key == "ESCAPE" then
            self:SetPropagateKeyboardInput(false)
            self:Hide()
        else
            self:SetPropagateKeyboardInput(true)
        end
    end)
    frame:SetScript("OnEvent", function(_, event)
        if event == "PLAYER_REGEN_DISABLED" then
            frame:EnableKeyboard(false)
        else
            ListenForKeys()
        end
    end)

    -- Frame:Raise and SetFrameStrata are restricted on a protected frame in
    -- combat; the panel holds no secure buttons, but the guard keeps it safe.
    local function Free() return not (InCombatLockdown() and frame:IsProtected()) end
    frame:SetScript("OnShow", function()
        if Free() then
            frame:SetFrameStrata(OpeningLayer())
            frame:Raise()
        end
        frame:RegisterEvent("PLAYER_REGEN_DISABLED")
        frame:RegisterEvent("PLAYER_REGEN_ENABLED")
        ListenForKeys()
        if options.onShow then options.onShow(panel) end
    end)
    frame:SetScript("OnHide", function()
        frame:StopMovingOrSizing()
        frame:UnregisterEvent("PLAYER_REGEN_DISABLED")
        frame:UnregisterEvent("PLAYER_REGEN_ENABLED")
        frame:EnableKeyboard(false)
        if Free() then frame:SetFrameStrata("MEDIUM") end
        if options.onHide then options.onHide(panel) end
    end)

    -- The panel goes with the thing it opened beside (kit 2): a bar that
    -- locks and hides takes its panel with it. Each owner is hooked once;
    -- the hook acts only while that owner is the panel's.
    local hooked = {}
    local function Follow(owner)
        panel.owner = owner
        if type(owner) ~= "table" or hooked[owner] or type(owner.HookScript) ~= "function" then return end
        hooked[owner] = true
        owner:HookScript("OnHide", function()
            if panel.owner == owner and frame:IsShown() then frame:Hide() end
        end)
    end
    function panel.Open(owner)
        Place(owner)
        Follow(owner)
        frame:Show()
        if Free() then frame:Raise() end
    end
    function panel.Close() frame:Hide() end
    function panel.IsOpen() return frame:IsShown() == true end
    function panel.Toggle(owner)
        if frame:IsShown() then frame:Hide() else panel.Open(owner) end
    end
    panel.Fit(contentHeight)
    return panel
end
