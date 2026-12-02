local addonName, ns = ...
local events = CreateFrame("Frame")
-- Schema 2 (0.9.2): x and y are the meter's top left corner; schema 1 held
-- its centre.
local SCHEMA = 2
-- BASE_ROW is the row height the row text's font size is drawn for.
local BASE_ROW, HEADER = 14, 16

-- The top left corner, as an offset from UIParent's centre in UIParent's
-- units, of a meter whose centre sat at x, y with rows rows of rowHeight px,
-- width px wide, at scale: how a schema 1 save's place is moved over.
local function CornerOf(x, y, width, rows, rowHeight, scale)
    return x - width * scale / 2, y + (HEADER + rows * rowHeight + 1) * scale / 2
end

-- rowHeight (0.5.1): how tall each row is, in pixels; 14 before 0.5.1, which
-- is what a save without it takes.
-- x and y (0.9.2): the meter's top left corner from UIParent's centre, in
-- UIParent's units, so it grows down from where the player put it and its
-- top row stays put as rows appear. The default is the corner of the meter
-- at its old default centre (320, -140) with its five default sample rows.
local OLD_CENTRE = { x = 320, y = -140 }
-- classIcons (0.13.0): a class icon at the left of each player's bar; a save
-- without it takes the default, on.
-- minimapButton (0.15.0): the minimap button, off by default; a save without
-- it takes the default. Its spot on the minimap's edge is minimapAngle, kept
-- outside the settings checked here (ValidAngle, at load).
-- battlegrounds (0.17.0, the user, 24 November 2026: "want option in forever
-- threat to turn off in BG's"): false hides the locked meter inside a
-- battleground, Always show's blank rows too; on by default, as before, and a
-- save without it takes the default.
local defaults = { schema = SCHEMA, locked = false, always = false, solo = false, rows = 5, width = 170,
    rowHeight = 14, scale = 1, opacity = 80, classIcons = true, minimapButton = false, battlegrounds = true }
defaults.x, defaults.y = CornerOf(OLD_CENTRE.x, OLD_CENTRE.y, defaults.width, defaults.rows, defaults.rowHeight,
    defaults.scale)
local limits = { rows = { 1, 10 }, width = { 120, 300 }, rowHeight = { 10, 40 }, scale = { 0.75, 2 },
    opacity = { 0, 100 } }
ns.Limits = limits
ns.Version = C_AddOns.GetAddOnMetadata(addonName, "Version") or "?"
local db ---@type table<string, any>
local frame ---@type Frame|table
local started, worldActive, queued = false, true, false
local units, rows = {}, {}
local PET_COLOR, SAMPLE_COLOR = { 0.45, 0.75, 0.4 }, { 0.4, 0.42, 0.45 }

local function Valid(key, value)
    if type(value) ~= type(defaults[key]) then return false end
    if key == "schema" then return value == SCHEMA end
    if type(value) ~= "number" then return true end
    if value ~= value or value == math.huge or value == -math.huge then return false end
    if limits[key] then return value >= limits[key][1] and value <= limits[key][2] end
    return true
end

local function Finite(value)
    return type(value) == "number" and value == value and value ~= math.huge and value ~= -math.huge
end

-- Validate everything before changing anything, so a rejected save is left
-- exactly as it was. Newer schemas are never touched; a missing key gets its
-- default. A schema 1 save (before 0.9.2) holds the meter's centre: it is
-- moved over once to the top left corner of the meter as it stood while
-- unlocked (its sample rows, Rows of them, which is when players drag it), so
-- the meter does not jump; a missing x or y was the old default centre.
local function Migrate(saved)
    if type(saved) ~= "table" or (saved.schema ~= 1 and saved.schema ~= SCHEMA) then return false end
    for key in pairs(defaults) do
        if key ~= "schema" and saved[key] ~= nil and not Valid(key, saved[key]) then return false end
    end
    if saved.schema == 1 then
        local function Old(key)
            if saved[key] ~= nil then return saved[key] end
            return OLD_CENTRE[key] or defaults[key]
        end
        local x, y = CornerOf(Old("x"), Old("y"), Old("width"), Old("rows"), Old("rowHeight"), Old("scale"))
        if not (Finite(x) and Finite(y)) then return false end
        saved.x, saved.y, saved.schema = x, y, SCHEMA
    end
    for key, value in pairs(defaults) do
        if saved[key] == nil then saved[key] = value end
    end
    return true
end

-- The live settings, or nil when Migrate refuses them; nil is a first install.
local function LoadSettings(saved)
    if saved == nil then
        saved = {}
        for key, value in pairs(defaults) do saved[key] = value end
    end
    if not Migrate(saved) then return nil, "unsupported or invalid settings" end
    return saved
end

-- openGroups is a derived UI cache: string keys, boolean values, at most 200.
local MAX_OPEN_GROUPS = 200
local function ValidOpenGroups(groups)
    if type(groups) ~= "table" then return false end
    local count = 0
    for key, open in pairs(groups) do
        count = count + 1
        if type(key) ~= "string" or type(open) ~= "boolean" or count > MAX_OPEN_GROUPS then return false end
    end
    return true
end

-- The minimap button's spot (0.15.0): a whole degree from 0 to 359. Anything
-- else is dropped at load and the button starts at the kit's spot; older
-- versions ignore the key.
local function ValidAngle(value)
    return Finite(value) and value >= 0 and value < 360 and value == math.floor(value)
end

-- Placed by its top left corner (0.9.2; before, its centre), so rows appear
-- below the top row and it never moves. db.x and db.y are in UIParent's
-- units; the offsets are in the meter's own, hence the scale.
local function Position()
    frame:ClearAllPoints()
    frame:SetPoint("TOPLEFT", UIParent, "CENTER", db.x / db.scale, db.y / db.scale)
end

local TopLeft

local function StopMoving()
    if not frame or not frame.dragging then return end
    frame:StopMovingOrSizing()
    frame.dragging = false
    local corner = TopLeft()
    local px, py = UIParent:GetCenter()
    if corner and px and py then db.x, db.y = corner.left * db.scale - px, corner.top * db.scale - py end
    Position()
end

local classColors = {}
local function ClassColor(class)
    if not ns.Public(class) or type(class) ~= "string" then return SAMPLE_COLOR end
    if not classColors[class] then
        local color = C_ClassColor.GetClassColor(class)
        classColors[class] = color and { color:GetRGB() } or SAMPLE_COLOR
    end
    return classColors[class]
end

-- A player's class token, possibly secret; nil for a pet, whose bar is drawn
-- in the pet colour and gets no class icon.
local function UnitClassToken(unit)
    if ns.IsPet(unit) then return nil end
    local _, class = UnitClass(unit)
    return class
end

local function Color(unit)
    if ns.IsPet(unit) then return PET_COLOR end
    return ClassColor(UnitClassToken(unit))
end

-- Class icons (0.13.0, the user's choices of 25 October 2026) ---------------
-- A square of Blizzard's class art left of each player's bar, as tall as the
-- bar, in a 1 px black edge, the bar starting 1 px right of it. With the
-- setting on every bar leaves the icon's room, so a pet's bar, the sample
-- rows and the blank rows line up with the players' and their slot stays
-- empty. The art is the atlas "classicon-<class>", the name Blizzard's
-- GetClassAtlas makes (Blizzard_SharedXML/SharedConstants.lua) and the
-- character creation screen draws, zoomed in by ICON_ZOOM of its size on
-- every side so its rounded rim is cut off. C_Texture.GetAtlasInfo may
-- return nothing (TextureUtilsDocumentation.lua, MayReturnNothing): that
-- class then shows no icon. Each class is looked up once. A secret or
-- unknown class shows no icon; it is never formatted, compared or used as a
-- key.
local ICON_ZOOM = 0.08 -- how far in: in-client check class-icon-zoom
local classArt = {}

-- An atlas's file and its corners zoomed in, or false when it cannot be read.
local function ZoomedArt(info)
    if type(info) ~= "table" then return false end
    local file = info.file or info.filename
    local l, r, t, b = info.leftTexCoord, info.rightTexCoord, info.topTexCoord, info.bottomTexCoord
    if not file or type(l) ~= "number" or type(r) ~= "number" or type(t) ~= "number" or type(b) ~= "number" then
        return false
    end
    local dx, dy = (r - l) * ICON_ZOOM, (b - t) * ICON_ZOOM
    return { file = file, l + dx, r - dx, t + dy, b - dy }
end

local function ClassArt(class)
    if not ns.Public(class) or type(class) ~= "string" or class == "" then return nil end
    if classArt[class] == nil then
        classArt[class] = ZoomedArt(C_Texture.GetAtlasInfo("classicon-" .. class:lower()))
    end
    return classArt[class] or nil
end

-- The icon's look on a bar: a black square holding the art 1 px in, hung
-- left of the bar so it hides with it.
local function NewClassIcon(bar)
    local icon = CreateFrame("Frame", nil, bar)
    icon.edge = icon:CreateTexture(nil, "BACKGROUND")
    icon.edge:SetAllPoints()
    icon.edge:SetColorTexture(0, 0, 0, 1)
    icon.art = icon:CreateTexture(nil, "ARTWORK")
    icon.art:SetPoint("TOPLEFT", 1, -1)
    icon.art:SetPoint("BOTTOMRIGHT", -1, 1)
    icon:Hide()
    return icon
end

-- Shows class's icon on bar while the setting is on, or none.
local function PaintClassIcon(bar, settings, class)
    local art = settings.classIcons and ClassArt(class) or nil
    if art then
        bar.icon.art:SetTexture(art.file)
        bar.icon.art:SetTexCoord(art[1], art[2], art[3], art[4])
    end
    bar.icon:SetShown(art ~= nil)
end

-- Korean and Chinese names (0.5.2). Blizzard's font objects are families
-- (Blizzard_Fonts_Shared/Shared/Fonts.xml): a roman font beside Korean,
-- Chinese and Cyrillic ones, the game picking one per line. SetFont with one
-- file keeps only the roman font, so from 0.5.1 a Korean or Chinese name drew
-- as boxes (1.60.1.70338, 10 October 2026). A row's text now gets a family of
-- the meter's own at its size (CreateFontFamily, FontDocumentation.lua), every
-- alphabet scaled alike from the label's font object, as Forever Chat's
-- windows do; at 14 px rows the label keeps that object.
local ALPHABETS = { "roman", "korean", "simplifiedchinese", "traditionalchinese", "russian" }
local membersOf, families, familyCount = {}, {}, 0

-- Each alphabet's font in a font object, or nil when it cannot be read.
local function Members(base)
    local cached = membersOf[base]
    if cached ~= nil then return cached or nil end
    membersOf[base] = false
    if type(CreateFontFamily) ~= "function" or type(base.GetFontObjectForAlphabet) ~= "function" then return nil end
    local members = {}
    for _, alphabet in ipairs(ALPHABETS) do
        local font = base:GetFontObjectForAlphabet(alphabet)
        local file, height, flags
        if font then file, height, flags = font:GetFont() end
        if type(file) ~= "string" or type(height) ~= "number" or height <= 0 then return nil end
        local x, y = font:GetShadowOffset()
        members[alphabet] = { file = file, height = height, flags = flags or "", spacing = font:GetSpacing() or 0,
            shadowX = x or 0, shadowY = y or 0, shadowColor = { font:GetShadowColor() } }
    end
    membersOf[base] = members
    return members
end

-- One family per font object and size, kept for the session: sizes are whole
-- pixels from 10 to 40 px rows, so a few dozen at most.
local function Family(base, members, size)
    families[base] = families[base] or {}
    local family = families[base][size]
    if family then return family end
    local scale = size / members.roman.height
    local info = {}
    for _, alphabet in ipairs(ALPHABETS) do
        local member = members[alphabet]
        info[#info + 1] = { alphabet = alphabet, file = member.file, flags = member.flags,
            height = alphabet == "roman" and size or math.max(1, math.floor(member.height * scale + 0.5)) }
    end
    familyCount = familyCount + 1
    family = CreateFontFamily("ForeverThreatFont" .. familyCount, info)
    family:SetTextColor(base:GetTextColor())
    for _, alphabet in ipairs(ALPHABETS) do
        local member, font = members[alphabet], family:GetFontObjectForAlphabet(alphabet)
        if font then
            font:SetSpacing(member.spacing * scale)
            font:SetShadowOffset(member.shadowX, member.shadowY)
            font:SetShadowColor(unpack(member.shadowColor))
        end
    end
    families[base][size] = family
    return family
end

-- A label's font at the saved row height: the size its font object gives it
-- at 14 px rows, scaled with the row (0.5.1). A font object change can reset
-- the label's colour and justification, so both are put back. Without font
-- families the label takes the roman font alone, as 0.5.1 did. GetFont's file
-- is Nilable (SimpleFontStringAPIDocumentation); the label then keeps its
-- font object.
local function ScaleFont(label, factor)
    if label.baseObject == nil then label.baseObject = label:GetFontObject() or false end
    local base = label.baseObject
    local members = base and Members(base)
    local file, size, flags
    if members then file, size, flags = members.roman.file, members.roman.height, members.roman.flags
    else
        if not label.baseFont then label.baseFont = { label:GetFont() } end
        file, size, flags = label.baseFont[1], label.baseFont[2], label.baseFont[3]
    end
    if type(file) ~= "string" or type(size) ~= "number" or size <= 0 then return end
    local scaled = math.max(1, math.floor(size * factor + 0.5))
    if not members then
        label:SetFont(file, scaled, flags)
        return
    end
    local font = scaled == size and base or Family(base, members, scaled)
    if label:GetFontObject() == font then return end
    local r, g, b, a = label:GetTextColor()
    local justifyH, justifyV = label:GetJustifyH(), label:GetJustifyV()
    label:SetFontObject(font)
    if r then label:SetTextColor(r, g, b, a) end
    if justifyH then label:SetJustifyH(justifyH) end
    if justifyV then label:SetJustifyV(justifyV) end
end

-- The meter's look (0.7.0): a box's background, title and note, its rows and
-- their layout, drawn by the same code for the live meter and for the
-- settings page's samples (AGENTS.md "Previews in settings"), so a sample
-- cannot drift from the meter. box.bars holds a box's rows; settings is the
-- saved settings (db). The box's scale is its caller's.
local function Face(box)
    box.bars = {}
    box.background = box:CreateTexture(nil, "BACKGROUND")
    box.background:SetAllPoints()
    box.background:SetColorTexture(0.025, 0.035, 0.05, 1)
    box.note = box:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
    box.note:SetPoint("TOPRIGHT", -4, -3)
    box.title = box:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    box.title:SetPoint("TOPLEFT", 4, -3)
    box.title:SetPoint("RIGHT", box.note, "LEFT", -4, 0)
    box.title:SetJustifyH("LEFT")
    box.title:SetWordWrap(false)
end

-- Places row index at the settings' row height, its text scaled to it; with
-- Class icons on (0.13.0) the bar starts right of its icon's square.
local function Layout(bar, index, settings)
    local height = settings.rowHeight
    local factor = height / BASE_ROW
    local left = 2
    if settings.classIcons then left = 2 + (height - 1) + 1 end
    bar:ClearAllPoints()
    bar:SetPoint("TOPLEFT", left, -(HEADER + (index - 1) * height))
    bar:SetPoint("TOPRIGHT", -2, -(HEADER + (index - 1) * height))
    bar:SetHeight(height - 1)
    bar.icon:ClearAllPoints()
    bar.icon:SetPoint("TOPRIGHT", bar, "TOPLEFT", -1, 0)
    bar.icon:SetSize(height - 1, height - 1)
    ScaleFont(bar.percent, factor)
    ScaleFont(bar.name, factor)
    bar.name:ClearAllPoints()
    bar.name:SetPoint("LEFT", 3, 0)
    bar.name:SetPoint("RIGHT", -math.floor(36 * factor + 0.5), 0)
end

local function NewBar(box, index, settings)
    local bar = CreateFrame("StatusBar", nil, box)
    bar:SetStatusBarTexture("Interface\\Buttons\\WHITE8X8")
    bar:SetMinMaxValues(0, 100)
    local track = bar:CreateTexture(nil, "BACKGROUND")
    track:SetAllPoints()
    track:SetColorTexture(1, 1, 1, 0.06)
    bar.percent = bar:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    bar.percent:SetPoint("RIGHT", -3, 0)
    bar.percent:SetJustifyH("RIGHT")
    bar.name = bar:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    bar.name:SetJustifyH("LEFT")
    bar.name:SetWordWrap(false)
    bar.icon = NewClassIcon(bar)
    Layout(bar, index, settings)
    return bar
end

-- scaled may be secret: SetValue and SetFormattedText take secret arguments
-- (SimpleStatusBarAPIDocumentation, SimpleFontStringAPIDocumentation:
-- AllowedWhenTainted), and nothing here reads either back. class: the row's
-- class token for its icon (0.13.0), or nil for none (a pet, a sample).
local function Draw(box, settings, index, name, scaled, color, class)
    local bar = box.bars[index] or NewBar(box, index, settings)
    box.bars[index] = bar
    bar:SetStatusBarColor(color[1], color[2], color[3], 0.8)
    bar:SetValue(scaled)
    bar.percent:SetFormattedText("%.0f%%", scaled)
    bar.name:SetText(name)
    PaintClassIcon(bar, settings, class)
    bar:Show()
end

-- A blank row: the track alone, no name and no percentage.
local function DrawEmpty(box, settings, index)
    Draw(box, settings, index, "", 0, SAMPLE_COLOR)
    box.bars[index].percent:SetText("")
end

-- Hides the rows past shown, writes the corner note and sizes the box to its
-- rows; a box with no rows hides.
local function Fill(box, settings, shown, secret)
    for i = shown + 1, #box.bars do box.bars[i]:Hide() end
    box.note:SetText(secret and "unsorted" or (not settings.locked and "unlocked") or "")
    box:SetHeight(HEADER + shown * settings.rowHeight + 1)
    box:SetShown(shown > 0)
end

-- With no one on the threat list (between fights): unlocked, sample rows
-- mark the size for placing; locked with Always show, blank rows keep the
-- box in place. Returns how many rows it drew.
local function DrawIdle(box, settings)
    if not settings.locked then
        for i = 1, settings.rows do Draw(box, settings, i, "Sample " .. i, 100 - (i - 1) * 12, SAMPLE_COLOR) end
    elseif settings.always then
        for i = 1, settings.rows do DrawEmpty(box, settings, i) end
    else
        return 0
    end
    box.title:SetText("Forever Threat")
    return settings.rows
end

-- The box's width, background and rows at the settings' size; the resize
-- grip (0.5.0) shows only while unlocked.
local function Shape(box, settings)
    box:SetWidth(settings.width)
    box.background:SetAlpha(settings.opacity / 100)
    for i, bar in ipairs(box.bars) do Layout(bar, i, settings) end
    if box.grip then box.grip:SetShown(not settings.locked) end
end

-- How many rows the box draws now; the resize grip divides its height by it.
local drawn = 0

local UpdateWatcher

-- Hides the rows past shown and sizes the box to them; a box with no rows hides.
local function Finish(shown, secret)
    drawn = shown
    Fill(frame, db, shown, secret)
    UpdateWatcher()
end

-- A group, or you and your pet, is worth a meter; just you only with Show
-- when alone.
local function Wanted()
    if db.solo or IsInGroup() then return true end
    local pet = UnitExists("pet")
    return ns.Public(pet) and pet == true
end

-- Show in battlegrounds off (0.17.0) and inside one: the locked meter stays
-- hidden. IsInInstance has no restriction (InstanceDocumentation.lua); a
-- battleground's kind is "pvp", as Battleground Timers and Battle Map read it.
-- Asked at each redraw, which every loading screen's PLAYER_ENTERING_WORLD
-- brings. Unlocked, the sample rows still show, so it can be moved there.
local function OffHere()
    if db.battlegrounds ~= false or not db.locked then return false end
    local _, kind = IsInInstance()
    return ns.Public(kind) and kind == "pvp"
end

-- The settings page's Show on screen (0.7.0): a token while its own few
-- seconds of samples are on the meter, nil otherwise.
local screenShow ---@type table|nil
local SCREEN_SECONDS = 6

local function Refresh()
    -- While Show on screen runs, live updates leave the sample alone. Threat
    -- is read fresh on every redraw, so the show's end shows the live state
    -- at once.
    if not started or screenShow then return end
    if OffHere() then
        Finish(0, false)
        return
    end
    local mob = worldActive and ns.WatchedUnit()
    local count, secret = 0, false
    if mob and Wanted() then
        count, secret = ns.ReadThreat(mob, ns.GroupUnits(units), rows)
    end
    local shown = math.min(count, db.rows)
    for i = 1, shown do
        local row = rows[i]
        -- 0.14.3: the member's whole name (first and second), not the first
        -- alone; a hidden name still goes to the text to be drawn as it is.
        local first, second = UnitName(row.unit)
        Draw(frame, db, i, ns.WholeName(first, second) or first, row.scaled, Color(row.unit), UnitClassToken(row.unit))
    end
    if shown > 0 then
        -- name check: the watched unit is the creature whose threat list this
        -- is; a creature's name has one part.
        frame.title:SetText((UnitName(mob)))
    else
        -- Unlocked, sample rows to place it; locked with Always show, blank rows.
        shown = DrawIdle(frame, db)
    end
    Finish(shown, secret)
end

-- Show on screen samples ----------------------------------------------------
-- Made-up people, already in threat order as ns.ReadThreat sorts them: a
-- party (tank on aggro, a rogue about to pull it, you as a hunter, a mage,
-- your pet, the healer) with raid members below for Rows above 6, all with
-- the longest names the game allows.
local SAMPLE = { mob = "Defias Blackpowder Pyromancer",
    { "Shieldmaiden", "WARRIOR", 100 }, { "Quickshadows", "ROGUE", 96 }, { "Longbowheart", "HUNTER", 83 },
    { "Frostweaving", "MAGE", 71 }, { "Bristlemaned", false, 52 }, { "Lightmending", "PRIEST", 38 },
    { "Moonglowfern", "DRUID", 31 }, { "Gloomhollows", "WARLOCK", 24 }, { "Dawnhammered", "PALADIN", 17 },
    { "Emberkindled", "MAGE", 9 } }

-- A still picture drawn by the live row code; a false class is a pet.
local function ShowSamples()
    local shown = math.min(#SAMPLE, db.rows)
    for i = 1, shown do
        local name, class, scaled = SAMPLE[i][1], SAMPLE[i][2], SAMPLE[i][3]
        Draw(frame, db, i, name, scaled, class and ClassColor(class) or PET_COLOR, class or nil)
    end
    frame.title:SetText(SAMPLE.mob)
    Finish(shown, false)
end

-- After a settings change: the sample during Show on screen, live rows otherwise.
local function Redraw()
    if screenShow then ShowSamples() else Refresh() end
end

-- Show on screen (0.7.0, the settings preview's button): a full party, Rows
-- rows, on the real meter where it sits, for SCREEN_SECONDS, then the live
-- meter again. A plain frame, so in combat too. A second press starts the
-- seconds again. False before the addon has started.
function ns.ShowOnScreen()
    if not started then return false end
    local token = {}
    screenShow = token
    ShowSamples()
    C_Timer.After(SCREEN_SECONDS, function()
        if screenShow ~= token then return end
        screenShow = nil
        Refresh()
    end)
    return true
end


-- Threat events arrive for every enemy in the fight; one redraw per 0.2 s.
local function Queue()
    if queued then return end
    queued = true
    C_Timer.After(0.2, function() queued = false; Refresh() end)
end

-- Locked, the meter is click-through except while Ctrl is held, so a
-- Ctrl+click can unlock it (0.5.0). A plain frame, not protected: EnableMouse
-- is allowed in combat. takesMouse is what was last applied, kept here rather
-- than read back from the frame.
local takesMouse = true
local function ApplyMouse()
    takesMouse = not db.locked or IsControlKeyDown()
    frame:EnableMouse(takesMouse)
    UpdateWatcher()
end

local function Style()
    frame:SetScale(db.scale)
    Shape(frame, db)
    ApplyMouse()
end

-- The meter's tooltip names only the mouse controls that work in its current
-- state (0.5.0); what the display means is under Reading the meter in the
-- options and in the README.
-- 0.6.0: the gear works in every state, so its line is always there, and
-- the Ctrl+click line always ends the tooltip.
local function ShowTooltip(self)
    GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
    GameTooltip:SetText("Forever Threat")
    if not db.locked then
        GameTooltip:AddLine("Drag: move", 0.85, 0.85, 0.85)
        GameTooltip:AddLine("Drag the corner: resize", 0.85, 0.85, 0.85)
    end
    GameTooltip:AddLine("Gear: settings", 0.85, 0.85, 0.85)
    GameTooltip:AddLine(db.locked and "Ctrl+click: unlock" or "Ctrl+click: lock", 0.85, 0.85, 0.85)
    GameTooltip:Show()
end

-- Hover while locked (0.6.0, asked for: "when you can ctrl click to
-- lock/unlock, that should always appear as a tooltip when you hover over
-- it"). The locked meter is click-through without Ctrl, so it gets no OnEnter
-- and the player never saw that Ctrl+click unlocks it. A watcher of the
-- meter's own, drawing nothing, runs an OnUpdate only while the meter is
-- shown, locked and not taking the mouse, looking every 0.1 s whether the
-- pointer is over it. It only reads: it never changes the meter's mouse
-- state, so clicks still go through to the world. IsMouseOver is
-- SecretWhenAnchoringSecret (SimpleScriptRegionAPIDocumentation.lua); a
-- secret answer counts as not over. The meter's tooltip is shown when the
-- pointer is over it, unless another tooltip is up (the gear's, or anything
-- else's) or a world unit is under the pointer (UnitExists("mouseover"),
-- whose own tooltip stays; a secret answer counts as a unit there). It is
-- hidden when the pointer leaves or the meter hides, only while the meter
-- owns it.
local HOVER_TICK = 0.1
local watcher ---@type Frame|table
local watchElapsed = 0

local function Over()
    local over = frame:IsMouseOver()
    if issecretvalue and issecretvalue(over) then return false end
    return over == true
end

local function OwnsTooltip()
    return GameTooltip:IsOwned(frame) and GameTooltip:IsShown()
end

local function HoverTick()
    if not Over() then
        if OwnsTooltip() then GameTooltip:Hide() end
        return
    end
    if GameTooltip:IsShown() then return end
    local unit = UnitExists("mouseover")
    if not ns.Public(unit) or unit then return end
    ShowTooltip(frame)
end

-- Starts or stops the watcher for the meter's state now: from ApplyMouse
-- (every lock, Style and Ctrl change) and from every show or hide.
function UpdateWatcher()
    if not watcher then return end
    local watch = frame:IsShown() and db.locked and not takesMouse
    if watch then
        if not watcher:IsShown() then
            watchElapsed = HOVER_TICK
            watcher:Show()
        end
        return
    end
    if watcher:IsShown() then watcher:Hide() end
    -- Unlocked or with Ctrl held the meter takes the mouse and its own
    -- OnLeave hides the tooltip; hidden, nothing else will.
    if not frame:IsShown() and OwnsTooltip() then GameTooltip:Hide() end
end

local function NewWatcher()
    watcher = CreateFrame("Frame", nil, frame)
    watcher:Hide()
    watcher:SetScript("OnUpdate", function(_, elapsed)
        watchElapsed = watchElapsed + (tonumber(elapsed) or 0)
        if watchElapsed < HOVER_TICK then return end
        watchElapsed = 0
        HoverTick()
    end)
    return watcher
end

-- After a lock change with the tooltip open: redraw it, or drop it when the
-- meter hid.
local function RefreshTooltip()
    if not frame or not GameTooltip:IsOwned(frame) then return end
    if frame:IsShown() then ShowTooltip(frame) else GameTooltip:Hide() end
end

function ns.Get(key) return db and db[key] end
-- A setting's default, for the settings page's reset arrows.
function ns.Default(key)
    if key == "schema" then return nil end
    return defaults[key]
end
function ns.Set(key, value)
    if not db or key == "schema" or defaults[key] == nil or not Valid(key, value) then return end
    StopMoving()
    db[key] = value
    if key == "minimapButton" and ns.UpdateMinimapButton then ns.UpdateMinimapButton() end
    Style()
    Position()
    Redraw()
    RefreshTooltip()
    -- An open settings page shows a change made elsewhere (the gear's menu,
    -- Ctrl+click, the resize grip) at once (0.6.0).
    if ns.RefreshSettings then ns.RefreshSettings() end
end
-- A settings heading's saved state: true, false, or nil when never clicked.
-- openGroups maps heading titles to true (open) or false (closed).
function ns.GroupOpen(title)
    local groups = db and db.openGroups
    if type(groups) ~= "table" then return nil end
    return groups[title]
end
function ns.SetGroupOpen(title, open)
    local groups = db and db.openGroups
    if type(groups) ~= "table" or type(title) ~= "string" then return end
    if groups[title] == nil then
        local count = 0
        for _ in pairs(groups) do count = count + 1 end
        if count >= MAX_OPEN_GROUPS then return end
    end
    groups[title] = open == true
end
function ns.ResetPosition()
    if not db then return end
    StopMoving()
    db.x, db.y, db.locked = defaults.x, defaults.y, false
    Style()
    Position()
    Redraw()
    RefreshTooltip()
    if ns.RefreshSettings then ns.RefreshSettings() end
end

-- Resize grip (0.5.0, asked for) ---------------------------------------------
-- Six grey dots in the unlocked meter's bottom right corner, gold on hover.
-- Dragging them changes Width (step 5, 120 to 300 px) and Row height (10 to
-- 40 px) through ns.Set, live, as the sliders do, while the meter's top left
-- corner stays where it is; the position is saved in the usual db.x/db.y form
-- when the button is let go. Since 0.5.1 the height drag makes the rows
-- taller, their text with them, and never changes how many there are (Rows
-- stays the slider's, at the user's request): the new height is shared out
-- over the rows drawn when the drag began. A double-click puts Width and Row
-- height back to their defaults. The cursor's travel is in screen pixels and
-- is divided by the meter's effective scale. The meter is a plain frame, not
-- protected, so this works in combat too.
-- 0.5.1: a drag also ends on the first OnUpdate that finds the left button up
-- (IsMouseButtonDown, InputDocumentation.lua; Blizzard's FloatingChatFrame.lua
-- checks the same), saving as a release does: in client a missed mouse-up
-- left Forever Targets' identical grip following the cursor.
local GRIP_DOTS = { { 0, 0 }, { 4, 0 }, { 8, 0 }, { 0, 4 }, { 4, 4 }, { 0, 8 } }
-- Grey and gold as the options page draws them (Settings.lua GREY, GOLD).
local GRIP_GREY, GRIP_GOLD = { 0.55, 0.55, 0.58 }, { 0.95, 0.76, 0.35 }
local GRIP_HINT = "Drag to resize. Double-click to reset to the default size."

local function Snap(value, step, range)
    local snapped = math.floor(value / step + 0.5) * step
    return math.max(range[1], math.min(range[2], snapped))
end

-- The top left corner in the meter's own units, from where it is drawn now.
function TopLeft()
    local x, y = frame:GetCenter()
    local width, height = frame:GetWidth(), frame:GetHeight()
    if type(x) ~= "number" or type(y) ~= "number" or type(width) ~= "number" or type(height) ~= "number" then
        return nil
    end
    return { left = x - width / 2, top = y + height / 2 }
end

-- Puts the meter's top left corner back at corner after a size change and
-- returns it in the saved form (as StopMoving saves it).
local function KeepCorner(corner)
    local px, py = UIParent:GetCenter()
    if not (px and py) then return nil end
    local x, y = corner.left * db.scale - px, corner.top * db.scale - py
    frame:ClearAllPoints()
    frame:SetPoint("TOPLEFT", UIParent, "CENTER", x / db.scale, y / db.scale)
    return x, y
end

-- Row height and width through the setter, then the corner back in place.
local function Resize(drag, rowHeightValue, widthValue)
    if rowHeightValue == db.rowHeight and widthValue == db.width then return end
    if widthValue ~= db.width then ns.Set("width", widthValue) end
    if rowHeightValue ~= db.rowHeight then ns.Set("rowHeight", rowHeightValue) end
    drag.x, drag.y = KeepCorner(drag.corner)
    drag.changed = true
end

-- Saves where the corner left the meter.
local function SaveResized(drag)
    if not (drag and drag.changed and drag.x and drag.y) then return end
    db.x, db.y = drag.x, drag.y
    Position()
end

local function PaintGrip(grip, color)
    for _, dot in ipairs(grip.dots) do dot:SetVertexColor(color[1], color[2], color[3], 1) end
end

-- The grip's look, grey, in box's bottom right corner: the live meter's and
-- (0.7.0) the settings page's samples'.
local function GripFace(box)
    local grip = CreateFrame("Button", nil, box)
    grip:SetSize(16, 16)
    grip:SetPoint("BOTTOMRIGHT", box, "BOTTOMRIGHT", -2, 2)
    grip:SetFrameLevel(box:GetFrameLevel() + 10)
    grip.dots = {}
    for _, at in ipairs(GRIP_DOTS) do
        local dot = grip:CreateTexture(nil, "OVERLAY")
        dot:SetTexture("Interface\\Buttons\\WHITE8X8")
        dot:SetSize(2, 2)
        dot:SetPoint("BOTTOMRIGHT", grip, "BOTTOMRIGHT", -3 - at[1], 3 + at[2])
        grip.dots[#grip.dots + 1] = dot
    end
    PaintGrip(grip, GRIP_GREY)
    return grip
end

local function AddGrip()
    local grip = GripFace(frame)
    local function Paint(color) PaintGrip(grip, color) end
    local function Stop(self)
        local drag = self.drag
        self.drag = nil
        self:SetScript("OnUpdate", nil)
        SaveResized(drag)
    end
    -- The release: from OnMouseUp, or from OnUpdate once the button is up.
    local function Release(self)
        Stop(self)
        if not (type(self.IsMouseOver) == "function" and self:IsMouseOver()) then Paint(GRIP_GREY) end
    end
    grip:SetScript("OnEnter", function(self)
        Paint(GRIP_GOLD)
        if self.drag then return end
        GameTooltip:SetOwner(self, "ANCHOR_TOP")
        GameTooltip:SetText(GRIP_HINT)
        GameTooltip:Show()
    end)
    grip:SetScript("OnLeave", function(self)
        if not self.drag then Paint(GRIP_GREY) end
        GameTooltip:Hide()
    end)
    -- The grip takes the mouse, so the meter's own drag never starts from it.
    grip:SetScript("OnDragStart", function() end)
    grip:RegisterForClicks("LeftButtonUp")
    grip:SetScript("OnMouseDown", function(self, button)
        if button ~= "LeftButton" or not db or db.locked then return end
        local corner, scale = TopLeft(), frame:GetEffectiveScale()
        local cx, cy = GetCursorPosition()
        if not corner or type(scale) ~= "number" or scale <= 0 then return end
        GameTooltip:Hide()
        local count = math.max(1, drawn)
        self.drag = { cx = cx, cy = cy, scale = scale, corner = corner, count = count,
            width = db.width, height = HEADER + count * db.rowHeight + 1 }
        self:SetScript("OnUpdate", function()
            local drag = self.drag
            if not drag or db.locked then Stop(self); return end
            if not IsMouseButtonDown("LeftButton") then Release(self); return end
            local x, y = GetCursorPosition()
            local width = drag.width + (x - drag.cx) / drag.scale
            local height = drag.height + (drag.cy - y) / drag.scale
            Resize(drag, Snap((height - HEADER - 1) / drag.count, 1, limits.rowHeight), Snap(width, 5, limits.width))
        end)
    end)
    grip:SetScript("OnMouseUp", Release)
    grip:SetScript("OnHide", function(self)
        Stop(self)
        Paint(GRIP_GREY)
    end)
    grip:SetScript("OnDoubleClick", function()
        if not db or db.locked then return end
        local corner = TopLeft()
        if not corner then return end
        local drag = { corner = corner }
        Resize(drag, defaults.rowHeight, defaults.width)
        SaveResized(drag)
    end)
    return grip
end

-- The gear (0.6.0; AGENTS.md, "Gears and quick settings", as Forever Targets
-- 0.6.0's) ---------------------------------------------------------------------
-- A small flat button at the right end of the meter's title row: Blizzard's
-- menu gear (MenuVariants.GearButtonTexture, Blizzard_Menu/MenuVariants.lua)
-- at full brightness, in a black edge with a gold line inside on hover, its
-- tooltip "Settings". It takes its own clicks while the locked meter is
-- click-through; the meter is a plain frame, so nothing here is protected and
-- the gear works in combat. 0.6.0 to 0.8.0: a click opened the workspace's
-- flat menu of seven of the page's settings. 0.9.0 (AGENTS.md "What a gear
-- opens", the user's choice): a click opens, or closes, a panel beside the
-- meter holding the whole settings page (ns.ToggleGearPanel, Settings.lua,
-- on PanelKit.lua), so the player watches the meter change while adjusting
-- it; without PanelKit.lua (a missing file) the gear opens the settings page.
local GEAR_ART = "Interface\\WorldMap\\GEAR_64GREY"
local GEAR = 14
local WHITE = "Interface\\Buttons\\WHITE8X8"
local GEAR_BACKDROP = { bgFile = WHITE, edgeFile = WHITE, edgeSize = 1, insets = { left = 1, right = 1, top = 1, bottom = 1 } }
local GEAR_EDGE = { edgeFile = WHITE, edgeSize = 1 }

local function OpenGear()
    GameTooltip:Hide()
    if ns.ToggleGearPanel then
        ns.ToggleGearPanel(frame)
    elseif ns.OpenSettings then
        ns.OpenSettings()
    end
end

-- The gear's look at the right end of box's title row, the title's note
-- ("unlocked", "unsorted") ending left of it: the live meter's and (0.7.0)
-- the settings page's samples'.
local function GearFace(box)
    local gear = CreateFrame("Button", nil, box, "BackdropTemplate")
    gear:SetSize(GEAR, GEAR)
    gear:SetPoint("TOPRIGHT", box, "TOPRIGHT", -1, -1)
    gear:SetFrameLevel(box:GetFrameLevel() + 10)
    gear:SetBackdrop(GEAR_BACKDROP)
    gear:SetBackdropColor(0.14, 0.145, 0.16, 1)
    gear:SetBackdropBorderColor(0, 0, 0, 1)
    gear.line = CreateFrame("Frame", nil, gear, "BackdropTemplate")
    gear.line:SetPoint("TOPLEFT", 1, -1)
    gear.line:SetPoint("BOTTOMRIGHT", -1, 1)
    gear.line:SetBackdrop(GEAR_EDGE)
    gear.line:SetBackdropBorderColor(0.8, 0.62, 0.25, 1)
    gear.line:Hide()
    gear.art = gear:CreateTexture(nil, "ARTWORK")
    gear.art:SetTexture(GEAR_ART)
    gear.art:SetSize(GEAR - 2, GEAR - 2)
    gear.art:SetPoint("CENTER")
    box.note:ClearAllPoints()
    box.note:SetPoint("TOPRIGHT", gear, "TOPLEFT", -3, -2)
    return gear
end

local function AddGear()
    local gear = GearFace(frame)
    -- Its own square takes clicks whatever the meter's mouse state.
    gear:EnableMouse(true)
    gear:RegisterForClicks("LeftButtonUp")
    gear:SetScript("OnEnter", function(self)
        self.line:Show()
        GameTooltip:SetOwner(self, "ANCHOR_TOP")
        GameTooltip:SetText("Settings")
        GameTooltip:Show()
    end)
    gear:SetScript("OnLeave", function(self)
        self.line:Hide()
        if GameTooltip:IsOwned(self) then GameTooltip:Hide() end
    end)
    gear:SetScript("OnClick", OpenGear)
    return gear
end

-- The minimap button (0.15.0) -------------------------------------------------
-- The user's picks of 16 November 2026 (after a player asked Forever Market
-- for one): Forever Threat's logo in a gold outline on the minimap's edge,
-- drawn by the workspace's minimap button kit (MinimapButtonKit.lua). Off by
-- default (Minimap button, under Meter; /fthreat minimap). The meter has no
-- window to open, so a click or a right-click opens the settings page, as
-- /fthreat options does; a drag moves it round the edge (its spot is
-- db.minimapAngle). Blizzard's add-on list by the minimap's clock lists
-- Forever Threat either way, with the same clicks (the TOC's
-- AddonCompartmentFunc lines). Without the file there is no button and
-- nothing else changes.
function ns.UpdateMinimapButton()
    if not (ns.MinimapButtonKit and db) then return end
    if not ns.minimapButton then
        ns.minimapButton = ns.MinimapButtonKit.New({
            title = "Forever Threat",
            icon = "Interface\\AddOns\\ForeverThreat\\Media\\Logo",
            shown = function() return db ~= nil and db.minimapButton == true end,
            angle = function() return db and db.minimapAngle end,
            setAngle = function(value) if db then db.minimapAngle = value end end,
            click = function()
                if db and ns.OpenSettings then ns.OpenSettings() end
            end,
            lines = { "Click or right-click: options" },
        })
    end
    ns.minimapButton:Update()
end

-- The settings page's samples (0.7.0; AGENTS.md "Previews in settings") ------
-- A meter drawn as the real one, on a plain frame of the page's: the same
-- face, rows, gear and grip, from the same saved settings. Its gear and grip
-- take no clicks. Samples are plain values; a false class is a pet.
function ns.NewSampleMeter(parent)
    local box = CreateFrame("Frame", nil, parent)
    Face(box)
    box.gear = GearFace(box)
    box.gear:EnableMouse(false)
    box.grip = GripFace(box)
    box.grip:EnableMouse(false)
    return box
end

-- A sample row's colour: its class's, the pet colour for false, grey for nil.
function ns.SampleColor(class)
    if class == false then return PET_COLOR end
    return ClassColor(class)
end

-- Draws a sample on box as the meter would: rows (each { name, scaled,
-- color, class }, in threat order; class for the icon, nil for none) under title, cut to Rows; nil rows draws what the
-- meter shows between fights (sample rows unlocked, blank rows with Always
-- show, or nothing: the box hides). Returns how many rows show.
function ns.DrawSampleMeter(box, title, rows)
    if not db then return 0 end
    Shape(box, db)
    local shown
    if rows then
        shown = math.min(#rows, db.rows)
        for i = 1, shown do Draw(box, db, i, rows[i].name, rows[i].scaled, rows[i].color, rows[i].class) end
        box.title:SetText(title)
    else
        shown = DrawIdle(box, db)
    end
    Fill(box, db, shown, false)
    return shown
end

-- The height of a meter showing count rows at the saved Row height, in its
-- own units (before its scale).
function ns.MeterHeight(count) return HEADER + count * (db and db.rowHeight or defaults.rowHeight) + 1 end

local function CreateMeter()
    frame = CreateFrame("Frame", nil, UIParent)
    frame:SetClampedToScreen(true)
    frame:SetFrameStrata("MEDIUM")
    frame:SetMovable(true)
    frame:RegisterForDrag("LeftButton")
    Face(frame)
    -- A Ctrl+left click that did not start a drag toggles the lock through
    -- ns.Set, as the settings toggle and /fthreat lock do. Ctrl+drag still moves.
    frame:SetScript("OnMouseDown", function(self) self.dragged = false end)
    frame:SetScript("OnDragStart", function(self)
        self.dragged = true
        if not db.locked then self.dragging = true; self:StartMoving() end
    end)
    frame:SetScript("OnMouseUp", function(self, button)
        if button == "LeftButton" and IsControlKeyDown() and not self.dragged then
            ns.Set("locked", not db.locked)
        end
    end)
    frame:SetScript("OnDragStop", function()
        StopMoving()
    end)
    -- 0.5.1: a meter hidden mid-drag stops moving and keeps where it got to,
    -- as OnDragStop would (StopMoving does nothing when no drag is on).
    -- 0.6.0: a show or hide also starts or stops the hover watcher, and a
    -- hide drops the meter's tooltip.
    frame:SetScript("OnHide", function()
        StopMoving()
        UpdateWatcher()
    end)
    frame:SetScript("OnShow", function() UpdateWatcher() end)
    frame:SetScript("OnEnter", ShowTooltip)
    frame:SetScript("OnLeave", function(self)
        -- Ctrl let go over the locked meter: it stops taking the mouse with
        -- the pointer still on it, and the watcher keeps its tooltip.
        if db.locked and not takesMouse and Over() then return end
        if GameTooltip:IsOwned(self) then GameTooltip:Hide() end
    end)
    frame.grip = AddGrip()
    frame.gear = AddGear()
    frame.watcher = NewWatcher()
    frame:Hide()
end

-- Every command, for /fthreat and /fthreat help.
local function PrintHelp()
    print("Forever Threat commands:")
    print("/fthreat - open settings and list these commands")
    print("/fthreat lock - lock the meter and make it click-through")
    print("/fthreat unlock - unlock the meter so you can drag it")
    print("/fthreat reset - put the meter back in its default place, unlocked")
    print("/fthreat minimap - show or hide the minimap button")
end

local function Start()
    if started or not db then return end
    started = true
    CreateMeter()
    Style()
    Position()
    ns.CreateSettings()
    ns.UpdateMinimapButton()
    SLASH_FOREVERTHREAT1 = "/fthreat"
    SlashCmdList.FOREVERTHREAT = function(message)
        local command = message:lower():match("^%s*(%a*)%s*$")
        if command == "lock" or command == "unlock" then
            ns.Set("locked", command == "lock")
            print("Forever Threat: " .. command .. "ed.")
        elseif command == "reset" then
            ns.ResetPosition()
            print("Forever Threat: position reset and unlocked.")
        elseif command == "minimap" then
            -- 0.15.0: the Minimap button setting from chat; a typed reply.
            local on = db.minimapButton ~= true
            ns.Set("minimapButton", on)
            print(on and "Forever Threat: minimap button on." or "Forever Threat: minimap button off. /fthreat minimap brings it back.")
        elseif command == "" then
            ns.OpenSettings()
            PrintHelp()
        elseif command == "options" then
            ns.OpenSettings()
        else
            PrintHelp()
        end
    end
    for _, event in ipairs({ "PLAYER_TARGET_CHANGED", "UNIT_THREAT_LIST_UPDATE", "UNIT_THREAT_SITUATION_UPDATE",
        "GROUP_ROSTER_UPDATE", "UNIT_PET", "PLAYER_REGEN_ENABLED", "PLAYER_REGEN_DISABLED",
        "PLAYER_ENTERING_WORLD", "PLAYER_LEAVING_WORLD", "MODIFIER_STATE_CHANGED" }) do
        events:RegisterEvent(event)
    end
    -- The target's target changes without PLAYER_TARGET_CHANGED.
    events:RegisterUnitEvent("UNIT_TARGET", "target")
    Refresh()
end

events:RegisterEvent("ADDON_LOADED")
events:RegisterEvent("PLAYER_LOGIN")
events:SetScript("OnEvent", function(self, event, arg1)
    if event == "ADDON_LOADED" then
        if arg1 ~= addonName then return end
        self:UnregisterEvent("ADDON_LOADED")
        -- An empty table ({}, a file cut short) is a first install (the user,
        -- 31 October 2026). A save left by another addon with our folder and
        -- save name (five ForeverThreats on CurseForge) is kept aside and we
        -- start fresh (SaveGuard.lua); without the kit file, as before.
        local saved, foreign = ForeverThreatDB, nil
        local _
        if ns.SaveGuard then
            saved, _, foreign = ns.SaveGuard.Load(saved, { schema = SCHEMA, load = LoadSettings })
        else
            if type(saved) == "table" and next(saved) == nil then saved = nil end
            saved = LoadSettings(saved)
        end
        if foreign then ns.SaveGuard.Notice("Forever Threat", "Options > AddOns > Forever Threat") end
        if not saved then
            print("Forever Threat: unsupported or invalid settings; original preserved. Paused.")
            return
        end
        ForeverThreatDB = saved
        -- Settings headings opened or closed by a click (0.4.3): UI state,
        -- not a setting, so a damaged table is replaced, never a pause.
        if not ValidOpenGroups(ForeverThreatDB.openGroups) then ForeverThreatDB.openGroups = {} end
        -- The minimap button's spot (0.15.0): optional; anything but a whole
        -- degree starts it at the kit's spot, never a pause.
        if ForeverThreatDB.minimapAngle ~= nil and not ValidAngle(ForeverThreatDB.minimapAngle) then
            ForeverThreatDB.minimapAngle = nil
        end
        db = ForeverThreatDB
    elseif event == "PLAYER_LOGIN" then
        self:UnregisterEvent("PLAYER_LOGIN")
        -- Our own PCs only: with Forever Diagnostics loaded, the namespace
        -- goes in a dev table our own test tools read. Players never have it.
        local _, dev = C_AddOns.IsAddOnLoaded("ForeverDiagnostics")
        if dev then ForeverDev = ForeverDev or {}; ForeverDev[addonName] = ns end
        Start()
    elseif not started then
        return
    elseif event == "MODIFIER_STATE_CHANGED" then
        -- Payload key, down (KeyBindingsDocumentation.lua); only Ctrl matters.
        if arg1 == "LCTRL" or arg1 == "RCTRL" then ApplyMouse() end
    elseif event == "PLAYER_LEAVING_WORLD" then
        worldActive = false
        StopMoving()
        Refresh()
    elseif event == "PLAYER_ENTERING_WORLD" then
        worldActive = true
        Refresh()
    elseif event == "UNIT_THREAT_LIST_UPDATE" or event == "UNIT_THREAT_SITUATION_UPDATE"
        or event == "GROUP_ROSTER_UPDATE" or event == "UNIT_PET" then
        Queue()
    else
        Refresh()
    end
end)
