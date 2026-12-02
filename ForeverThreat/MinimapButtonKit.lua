local addonName, ns = ...
-- The minimap button kit (master: tools/minimap-button/MinimapButtonKit.lua;
-- every add-on keeps an identical copy, Sync-MinimapButtonKit.ps1 copies it out).
--
-- The user, 16 November 2026: "optional but default hidden minimap buttons for
-- all addons", picked on the minimap buttons page the same day: the add-on's
-- logo inside a 1 px gold outline ("the icons should have some kind of
-- border, like a gold 1px outline"); click opens the add-on's window (its
-- options where it has none), right-click its options; the switch first on
-- its options page, off by default; every add-on starts in one spot and the
-- player drags each where they like; and Blizzard's add-on list lists it
-- always, as most add-ons do ("follow convention").
--
-- A small square on the minimap's edge in the look of Forever Settings' and
-- Forever Layers' buttons. Nothing is made until the add-on's switch is on;
-- turning it off hides it. A drag slides it round the edge, round or square
-- (minimap add-ons say which through the global GetMinimapShape), and the
-- angle is saved by the add-on. Nothing on Minimap is hooked: a frame of our
-- own covering it hears each resize.
--
-- Blizzard's add-on list (the button by the minimap's clock) lists add-ons
-- whose TOC names a global click function in ## AddonCompartmentFunc, with
-- the picture in ## IconTexture (AddonCompartmentMixin:RegisterAddons,
-- Blizzard_Minimap/Mainline/AddonCompartment.lua). This file defines those
-- globals, named after the add-on's folder:
--   ## AddonCompartmentFunc: <Folder>_OnAddonCompartmentClick
--   ## AddonCompartmentFuncOnEnter: <Folder>_OnAddonCompartmentEnter
--   ## AddonCompartmentFuncOnLeave: <Folder>_OnAddonCompartmentLeave
-- A click there does what the same click on the minimap button does.
--
-- Calls (ns.MinimapButtonKit):
--   Kit.New(spec) -> handle, once, after the add-on's save has loaded.
--     spec.title     the add-on's name, the tooltip's first line
--     spec.icon      texture path of its logo (Media\Logo.tga), or nil
--     spec.letters   short gold letters drawn when there is no icon
--     spec.shown()   true while the add-on's switch is on
--     spec.angle()   the saved angle in degrees, or nil for the start spot
--     spec.setAngle(degrees or nil)
--     spec.click(mouseButton)   "LeftButton" or "RightButton"
--     spec.lines     list of "Action: effect" tooltip lines, or a function
--                    returning one (the drag line is added here)
--   handle:Update()  shows, places or hides it by spec.shown()
--   handle:Reset()   back to the start spot
--   handle:Click(mouseButton), handle:Tooltip(owner)
--   handle.button    the button once made (nil before)
local Kit = {}
ns.MinimapButtonKit = Kit
Kit.VERSION = 1
Kit.SIZE, Kit.GAP = 24, 3
-- One start spot for every add-on (the user's pick, 16 November 2026), lower
-- left: clear of the clock and Blizzard's buttons at the top, the zoom buttons
-- at the lower right, and Forever Settings' (150) and Forever Layers' (210).
Kit.ANGLE = 225
Kit.EDGE = { 0.8, 0.62, 0.25 }
Kit.EDGE_HOVER = { 1, 0.86, 0.45 }
Kit.FILL = { 0.075, 0.08, 0.09, 0.95 }
local GREY = { 0.6, 0.6, 0.6 }
local backdrop = { bgFile = "Interface\\Buttons\\WHITE8X8", edgeFile = "Interface\\Buttons\\WHITE8X8",
    edgeSize = 1, insets = { left = 1, right = 1, top = 1, bottom = 1 } }

local function Finite(value) return type(value) == "number" and value == value and value ~= math.huge and value ~= -math.huge end
Kit.Finite = Finite

-- A saved angle as the kit keeps it: a whole degree from 0 to 359, or nil.
function Kit.CleanAngle(value)
    if not Finite(value) then return nil end
    return math.floor(value % 360 + 0.5) % 360
end

local function Shape()
    local shape = rawget(_G, "GetMinimapShape")
    if type(shape) == "function" then return shape() end
    return "ROUND"
end

-- The point just outside the minimap's edge at an angle (0 = right,
-- counter-clockwise); on a square minimap it follows the sides and corners.
function Kit.Offset(angle, width, height, shape)
    local radians = math.rad(angle)
    local x, y = math.cos(radians), math.sin(radians)
    local halfWidth, halfHeight = width / 2 + Kit.SIZE / 2 + Kit.GAP, height / 2 + Kit.SIZE / 2 + Kit.GAP
    if shape == "SQUARE" then
        local edge = math.max(math.abs(x), math.abs(y))
        return x / edge * halfWidth, y / edge * halfHeight
    end
    return x * halfWidth, y * halfHeight
end

local current -- the add-on's one handle, for Blizzard's add-on list

function Kit.New(spec)
    local handle = { spec = spec }
    current = handle

    local function Angle()
        local angle = Kit.CleanAngle(spec.angle and spec.angle())
        return angle or Kit.ANGLE
    end

    local function Place()
        local button = handle.button
        local width, height = Minimap:GetWidth(), Minimap:GetHeight()
        if not (button and Finite(width) and Finite(height)) then return end
        local x, y = Kit.Offset(Angle(), width, height, Shape())
        button:ClearAllPoints()
        button:SetPoint("CENTER", Minimap, "CENTER", x, y)
    end

    local function Edge(color)
        handle.button:SetBackdropBorderColor(color[1], color[2], color[3], 1)
    end

    local function Build()
        local edge = CreateFrame("Frame", nil, Minimap)
        edge:SetAllPoints(Minimap)
        edge:SetScript("OnSizeChanged", function() if handle.button:IsShown() then Place() end end)
        local button = CreateFrame("Button", nil, Minimap, "BackdropTemplate")
        handle.button = button
        button:SetSize(Kit.SIZE, Kit.SIZE)
        button:SetFrameStrata("MEDIUM")
        button:SetFrameLevel(8)
        button:SetBackdrop(backdrop)
        button:SetBackdropColor(Kit.FILL[1], Kit.FILL[2], Kit.FILL[3], Kit.FILL[4])
        Edge(Kit.EDGE)
        button:RegisterForClicks("LeftButtonUp", "RightButtonUp")
        button:RegisterForDrag("LeftButton")
        if spec.icon then
            -- The logo fills the square inside the gold outline.
            button.icon = button:CreateTexture(nil, "ARTWORK")
            button.icon:SetPoint("TOPLEFT", 1, -1)
            button.icon:SetPoint("BOTTOMRIGHT", -1, 1)
            button.icon:SetTexture(spec.icon)
        else
            button.text = button:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
            button.text:SetPoint("CENTER", 0, 0)
            button.text:SetText(spec.letters or "?")
        end
        button:SetScript("OnClick", function(_, mouse) handle:Click(mouse) end)
        button:SetScript("OnDragStart", function(self)
            GameTooltip:Hide()
            self:SetScript("OnUpdate", function()
                -- A missed mouse-up ends the drag rather than leaving it stuck.
                if not IsMouseButtonDown("LeftButton") then self:SetScript("OnUpdate", nil); return end
                local mx, my = Minimap:GetCenter()
                local scale = Minimap:GetEffectiveScale()
                local cx, cy = GetCursorPosition()
                if not (Finite(mx) and Finite(my) and Finite(scale) and scale > 0 and Finite(cx) and Finite(cy)) then return end
                spec.setAngle(Kit.CleanAngle(math.deg(math.atan2(cy / scale - my, cx / scale - mx))))
                Place()
            end)
        end)
        button:SetScript("OnDragStop", function(self) self:SetScript("OnUpdate", nil) end)
        button:SetScript("OnEnter", function(self)
            Edge(Kit.EDGE_HOVER)
            handle:Tooltip(self, true)
        end)
        button:SetScript("OnLeave", function()
            Edge(Kit.EDGE)
            GameTooltip:Hide()
        end)
    end

    -- The add-on's name, its own lines in grey, and the drag line on the
    -- minimap button (Blizzard's list has no drag).
    function handle:Tooltip(owner, onMinimap)
        GameTooltip:SetOwner(owner, "ANCHOR_LEFT")
        GameTooltip:SetText(spec.title)
        local lines = spec.lines
        if type(lines) == "function" then lines = lines() end
        for _, line in ipairs(lines or {}) do GameTooltip:AddLine(line, GREY[1], GREY[2], GREY[3]) end
        if onMinimap then GameTooltip:AddLine("Drag: move along the minimap", GREY[1], GREY[2], GREY[3]) end
        GameTooltip:Show()
    end

    function handle:Click(mouse)
        GameTooltip:Hide()
        spec.click(mouse == "RightButton" and "RightButton" or "LeftButton")
    end

    function handle:Update()
        if not Minimap then return end
        local button = self.button
        if not spec.shown() then
            if button then
                button:SetScript("OnUpdate", nil)
                button:Hide()
            end
            return
        end
        if not button then
            Build()
            Place()
            return
        end
        if not button:IsShown() then
            Place()
            button:Show()
        end
    end

    function handle:Reset()
        spec.setAngle(nil)
        if self.button and self.button:IsShown() then Place() end
    end

    return handle
end

-- Blizzard's add-on list calls these by name from the TOC (its click passes
-- the mouse button, its hover the list's row).
_G[addonName .. "_OnAddonCompartmentClick"] = function(_, mouse)
    if current then current:Click(mouse) end
end
_G[addonName .. "_OnAddonCompartmentEnter"] = function(_, row)
    if current and row then current:Tooltip(row, false) end
end
_G[addonName .. "_OnAddonCompartmentLeave"] = function()
    GameTooltip:Hide()
end
