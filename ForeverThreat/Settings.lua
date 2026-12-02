local _, ns = ...
-- Options -> AddOns -> Forever Threat: one page in the workspace's row style
-- (Forever Skin 0.8.0, Forever Visibility 0.4.0). Every setting is one row:
-- its name on the left and its control beside it (On/Off or a slider with
-- its value after it); details live in the tooltips. Since 0.4.1 every row
-- sits under a heading drawn like the quest log's zone headers (Forever Skin
-- 0.8.5) that opens and closes, with its state beside it: Meter and Size
-- start open. Before 0.4.0 the same settings sat in two columns of tick
-- boxes and labelled sliders; every one is still here.
-- 0.4.4: the page answers Forever Settings' search (panel.ForeverSettingsSearch).
-- 0.8.0: how to read the meter, the mouse and the commands are plain text
-- lines under How to use, the last heading, always open (page.Help).
-- 0.9.0 (AGENTS.md "Shorter pages", Forever Cast 0.13.0's toolkit): How to
-- use has its own tab; a click on a part of the preview finds its row; and the
-- meter's gear opens the whole page in a panel beside the meter (PanelKit.lua).
-- 0.12.0: the page is built by the workspace's page kit (PageKit.lua, master
-- in tools/page-kit), the toolkit this file carried until then. Without the
-- file there is no settings page: a line in chat says so, the meter works,
-- and its gear says so too.

if not ns.PageKit then
    local MISSING = "Forever Threat: PageKit.lua is missing, so there is no settings page; reinstall Forever Threat."
    function ns.CreateSettings() print(MISSING) end
    function ns.OpenSettings() print(MISSING) end
    return
end

-- What is this addon's own: its settings, their defaults and limits, and
-- where a heading's open state is saved (openGroups[<title>], the gear's
-- panel apart as "panel/<title>", as before the kit).
local Kit = ns.PageKit.New({
    get = function(key) return ns.Get(key) end,
    set = function(key, value) ns.Set(key, value) end,
    default = function(key) return ns.Default(key) end,
    limits = function(key) return ns.Limits[key] end,
    groupOpen = function(key) return ns.GroupOpen(key) end,
    setGroupOpen = function(key, open) ns.SetGroupOpen(key, open) end,
    groupKey = function(title, page) return (page.host and "panel/" or "") .. title end,
})
-- Every page by name, each with its rows by name (read by the tests).
ns.SettingsPages = Kit.pages
local NewPage, Text = Kit.NewPage, Kit.Text
local GOLD, GREY, GREY_TEXT = Kit.GOLD, Kit.GREY, Kit.GREY_TEXT
local AMBER_TEXT = "|cffff9f1a"
local NAME_X, NAME_W, C1, C2, FULL = Kit.NAME_X, Kit.NAME_W, Kit.C1, Kit.C2, Kit.FULL
-- The gear's panel (0.9.0): as wide as the rows.
local PANEL_W = Kit.C2 + Kit.CW + 14

-- Two clicks within 5 seconds for a reset; the first one asks.
local function TwoClicks(label, action)
    local armed
    return function(self)
        if armed and GetTime() - armed <= 5 then
            armed = nil
            self.label:SetText(label)
            action()
            return
        end
        armed = GetTime()
        self.label:SetText("Click again")
        C_Timer.After(5, function()
            if armed and GetTime() - armed >= 5 then
                armed = nil
                self.label:SetText(label)
            end
        end)
    end
end

local function Percent(value) return math.floor(value * 100 + 0.5) .. "%" end

-- The preview (0.7.0; AGENTS.md "Previews in settings", the user's choices of
-- 11 October 2026) ---------------------------------------------------------------
-- Pinned above the rows: two meters drawn by the meter's own code (Core.lua's
-- ns.NewSampleMeter and ns.DrawSampleMeter) from the saved settings, side by
-- side on a strip of world, each with a grey caption: a group fight, and you
-- solo with your pet holding the enemy. The threat moves as it does in game
-- (your bar rising toward the tank's and falling back, the rows sorted as the
-- meter sorts them), and the solo fight ends now and then, when the second
-- meter shows what the real one shows between fights: blank rows with Always
-- show, sample rows while unlocked, or nothing. The samples are made-up
-- people and plain numbers; only your own name and class are read.
local SCREEN_TIP = "Put a full party's sample rows on your real meter where it sits on your screen, for a few seconds."
local CAPTION_H, SAMPLE_GAP = 14, 16
-- The samples stand at most this tall, so the pinned box stays short.
local MAX_SAMPLE_H = 150
-- The solo sample: a fight this long, then this long between fights.
local SOLO_FIGHT, SOLO_AFTER = 5, 2.5
local TAU = 2 * math.pi
-- Each member: name (nil: you), class (nil: your class; false: a pet), the
-- still picture's threat, and the range and period it drifts over.
local GROUP = { mob = "Ogre Brute",
    { name = "Shieldmaiden", class = "WARRIOR", still = 100, low = 100, high = 100, period = 1 },
    { still = 82, low = 58, high = 96, period = 7 },
    { name = "Frostweaving", class = "MAGE", still = 64, low = 60, high = 70, period = 5 },
    { name = "Voidwalker", class = false, still = 41, low = 36, high = 47, period = 6 },
    { name = "Lightmending", class = "PRIEST", still = 22, low = 18, high = 27, period = 8 } }
local SOLO = { mob = "Defias Thug",
    { name = "Voidwalker", class = false, still = 100, low = 100, high = 100, period = 1 },
    { still = 71, low = 55, high = 88, period = 6 } }

-- Your own name and class: public, read for the samples only. 0.14.3: your
-- whole name, as your row shows it.
local function You()
    local name = ns.WholeName(UnitName("player")) or "You"
    local _, token = UnitClass("player")
    return name, (ns.Public(token) and type(token) == "string") and token or nil
end

-- A member's threat t seconds into the drift (nil: the still picture's),
-- which starts from the still picture's.
local function Threat(member, t)
    if not t or member.low == member.high then return member.still end
    local middle, swing = (member.low + member.high) / 2, (member.high - member.low) / 2
    local phase = math.asin(math.max(-1, math.min(1, (member.still - middle) / swing)))
    return middle + swing * math.sin(TAU * t / member.period + phase)
end

-- The rows a sample shows t seconds in, sorted as the meter sorts them.
local function SampleRows(members, t)
    local yourName, yourClass = You()
    local rows = {}
    for index, member in ipairs(members) do
        local scaled = Threat(member, t)
        local class = member.class
        if class == nil then class = yourClass end
        rows[index] = { name = member.name or yourName, scaled = scaled, value = scaled * 100, order = index,
            color = ns.SampleColor(class), class = class or nil }
    end
    ns.SortThreat(rows)
    return rows
end

local function MeterPreview(page)
    local preview = page.Pin(function() ns.ShowOnScreen() end, SCREEN_TIP)
    if not preview then return end
    local holder = preview.holder
    local group, solo = ns.NewSampleMeter(holder), ns.NewSampleMeter(holder)
    local boxes = { group, solo }
    local captions = { preview.Caption(), preview.Caption() }
    captions[1]:SetText("A group fight")
    preview.group, preview.solo, preview.captions = group, solo, captions

    local function DrawGroup(t) ns.DrawSampleMeter(group, GROUP.mob, SampleRows(GROUP, t)) end
    -- t nil: the still picture; from SOLO_FIGHT on, between fights.
    local function DrawSolo(t)
        if t and t >= SOLO_FIGHT then
            ns.DrawSampleMeter(solo, nil, nil)
            local caption = "Between fights: hidden"
            if not ns.Get("locked") then caption = "Between fights, unlocked"
            elseif ns.Get("always") then caption = "Between fights: Always show" end
            captions[2]:SetText(caption)
        else
            ns.DrawSampleMeter(solo, SOLO.mob, SampleRows(SOLO, t))
            captions[2]:SetText("Your pet holds it, solo")
        end
    end
    local groupStart, soloStart = 0, 0
    preview.loops[1] = {
        play = function(now) groupStart = now; DrawGroup(0) end,
        step = function(now) DrawGroup(now - groupStart) end,
        done = function() return false end,
        still = function() DrawGroup(nil) end,
        stop = function() end,
    }
    preview.loops[2] = {
        -- The first run after a change starts a second into the fight.
        play = function(now, first) soloStart = now - (first and 1 or 0); DrawSolo(now - soloStart) end,
        step = function(now) DrawSolo(now - soloStart) end,
        done = function() return GetTime() - soloStart >= SOLO_FIGHT + SOLO_AFTER end,
        -- Pointing at Always show holds the solo meter between fights.
        still = function() DrawSolo(preview.pointed == "always" and SOLO_FIGHT or nil) end,
        stop = function() end,
    }

    -- What each row changes, among what shows.
    local function Shown()
        local out = {}
        for _, box in ipairs(boxes) do if box:IsShown() then out[#out + 1] = box end end
        return out
    end
    local function Bars(first)
        local out = {}
        for _, box in ipairs(Shown()) do
            for index, bar in ipairs(box.bars) do
                if bar:IsShown() and (not first or index == 1) then out[#out + 1] = bar end
            end
        end
        return out
    end
    preview.parts.rows = function() return Bars(false), group end
    preview.parts.rowHeight = function() return Bars(true), group end
    -- The class icons the players' rows show (0.13.0); none while it is off.
    preview.parts.classIcons = function()
        local out = {}
        for _, bar in ipairs(Bars(false)) do if bar.icon:IsShown() then out[#out + 1] = bar.icon end end
        return out, group
    end
    preview.parts.width = function() return Shown(), group end
    preview.parts.scale = preview.parts.width
    preview.parts.opacity = function()
        local out = {}
        for _, box in ipairs(Shown()) do out[#out + 1] = box.background end
        return out, group
    end
    -- The blank rows the solo meter keeps between fights.
    preview.parts.always = function()
        if not (ns.Get("locked") and ns.Get("always") and solo:IsShown()) then return {}, solo end
        local out = {}
        for _, bar in ipairs(solo.bars) do if bar:IsShown() then out[#out + 1] = bar end end
        return out, solo
    end
    -- Unlocked: the corner note and the resize grip.
    preview.parts.lock = function()
        if ns.Get("locked") then return {}, group end
        local out = {}
        for _, box in ipairs(Shown()) do
            out[#out + 1] = box.note
            out[#out + 1] = box.grip
        end
        return out, group
    end

    page.OnRefresh(function()
        local width, rows = ns.Get("width"), ns.Get("rows")
        if not width or not rows then return end
        -- Room for the tallest either meter gets: the group's rows, or the
        -- rows the meter keeps between fights.
        local idle = (not ns.Get("locked") or ns.Get("always")) and rows or 0
        local tallest = ns.MeterHeight(math.max(math.min(#GROUP, rows), math.min(#SOLO, rows), idle))
        local notes = {}
        local scale = ns.PreviewKit.Scale(2 * width + SAMPLE_GAP, ns.Get("scale"), notes, preview.width - 12)
        if tallest * scale > MAX_SAMPLE_H then
            scale = MAX_SAMPLE_H / tallest
            notes = { "shrunk to fit" }
        end
        local y = preview.top + CAPTION_H
        local second = preview.left + (width + SAMPLE_GAP) * scale
        for index, box in ipairs(boxes) do
            local x = index == 1 and preview.left or second
            box:SetScale(scale)
            box:ClearAllPoints()
            box:SetPoint("TOPLEFT", holder, "TOPLEFT", x / scale, -y / scale)
            captions[index]:ClearAllPoints()
            captions[index]:SetPoint("TOPLEFT", holder, "TOPLEFT", x + 1, -preview.top)
        end
        captions[1]:SetWidth(second - preview.left - 6)
        captions[2]:SetWidth(preview.left + preview.width - 12 - second)
        preview.SetLabel("Preview: your target's threat, as the meter draws it"
            .. (#notes > 0 and (" · " .. table.concat(notes, " · ")) or ""))
        DrawGroup(nil)
        DrawSolo(nil)
        preview.Settle()
        preview.Fit(y + tallest * scale)
    end)
    return preview
end

-- Every row of the page, built on page: the settings page and (0.9.0) the
-- gear's panel hold the same rows, so the two never differ.
local function Fill(page)
    -- Pinned above the rows (0.7.0); nil without PreviewKit.lua (a missing
    -- file), and in the gear's panel, which sits beside the meter itself.
    page.preview = MeterPreview(page)
    -- The Move panel (0.10.0): first in the scrolling rows, right under the
    -- pinned preview; none in the gear's panel.
    page.Move({
        title = "Move the meter",
        hint = "It only shows in a fight (unless Always show is on). Unlock to see it with sample rows, then drag it where you want.",
        locked = function() return ns.Get("locked") == true end,
        setLocked = function(on) ns.Set("locked", on == true) end,
        onScreen = function() ns.ShowOnScreen() end,
        screenTip = "Put a full party's sample rows on your real meter where it sits, for a few seconds.",
        unlockTip = "Unlock the meter so it shows sample rows you can drag.",
        lockTip = "Lock the meter where it is: click-through, and shown only in a fight unless Always show is on.",
        how = "Drag the meter to move it, drag the dotted corner to resize it, Ctrl+click it to lock. The gear on its title opens its settings.",
    })
    local header = page.Block(52)
    Text(header, "Forever Threat " .. ns.Version, NAME_X, -10, GOLD, NAME_W)
    Text(header, "A tiny threat meter for your target", C1 + 4, -10, GREY, FULL - C1)
    local status = Text(header, "", NAME_X, -28, nil, FULL)
    page.OnRefresh(function()
        if not ns.Get("locked") then
            status:SetText(AMBER_TEXT .. "Unlocked: the meter shows sample rows so you can drag it into place.|r")
        elseif ns.Get("always") then
            status:SetText(GREY_TEXT .. "Locked and click-through; on screen between fights too.|r")
        else
            status:SetText(GREY_TEXT .. "Locked and click-through; it shows during a fight.|r")
        end
    end)

    page.Group("Meter", true, function()
        return (ns.Get("locked") and "Locked" or "Unlocked") .. " · "
            .. (ns.Get("always") and "always shown" or "in fights") .. " · "
            .. (ns.Get("solo") and "alone too" or "in groups")
            .. (ns.Get("battlegrounds") == false and " · not in battlegrounds" or "")
    end, "When the meter shows, whether it can be dragged, and its minimap button.")
    -- Rows of two (0.11.0; AGENTS.md "Two settings, one row"): Lock position
    -- with Reset position beside it, and the two switches for when the
    -- meter shows, each button named.
    local lock = page.Row("Lock position", "Unlocked, the meter stays visible with sample rows so you can drag it. Locked, it is click-through and shows only during a fight, unless Always show is on.", "lock")
    lock:Toggle(C1, "locked")
    lock:Tip(lock:Button(C2, "Reset position", TwoClicks("Reset position", function() ns.ResetPosition() end)),
        "Position", "Move the meter back to its default place and unlock it.")
    local show = page.Row("Show the meter", "Always show: keep the locked meter on screen between fights, with blank rows at the Rows size. It stays click-through. Unlocked, it always shows.", "always")
    show:Toggle(C1, "always", nil, "Always")
    show:Tip(show:Toggle(C2, "solo", nil, "When alone"), "Show when alone",
        "Also show the meter with no group and no pet out: just you. Soloing with a pet, it shows anyway.")
    -- 0.17.0 (the user, 24 November 2026): off hides the locked meter in
    -- battlegrounds, Always show's blank rows too (Core.lua's OffHere).
    page.Row("Show in battlegrounds", "Off: the meter stays hidden inside a battleground, in fights too, even with Always show on. "
        .. "Unlocked, it still shows its sample rows so you can move it. On by default.")
        :Toggle(C1, "battlegrounds")
    -- 0.15.0: the minimap button (ns.UpdateMinimapButton, Core.lua), off by
    -- default, and Put back for its spot, on one row.
    local minimapRow = page.Row("Minimap button", "Show Forever Threat's logo on the edge of the minimap: click or right-click "
        .. "opens this page, drag moves it round the edge. Off by default. Forever Threat is also listed, with the same clicks, "
        .. "in Blizzard's add-on list, the button by the minimap's clock.")
    minimapRow:Toggle(C1, "minimapButton")
    minimapRow:Tip(minimapRow:Button(C2, "Put back", function()
        if ns.minimapButton then ns.minimapButton:Reset() end
    end), "Put back", "Move the minimap button back to where it starts, the lower left of the minimap's edge.")

    page.Group("Size", true, function()
        return ns.Get("rows") .. " rows · " .. ns.Get("width") .. " px · " .. Percent(ns.Get("scale"))
            .. (ns.Get("classIcons") and " · class icons" or "")
    end, "How many rows the meter holds, how large it is drawn, and the class icons on its rows.")
    page.Row("Rows", "Most rows shown; the rest of the group is left out. Rows are sorted closest to pulling aggro first.", "rows")
        :Slider(C1, "rows", 1)
    local size = page.Row("Width and height", "Width: how wide the meter is (120 to 300 px).", "width")
    size:Slider(C1, "width", 5, " px")
    size:Tip(size:Slider(C2, "rowHeight", 1, " px"), "Row height",
        "How tall each row is (10 to 40 px); the names and percentages grow with it. Dragging the meter's corner up or down changes it too.", "rowHeight")
    -- 0.13.0 (the user's choice of 25 October 2026): on by default.
    page.Row("Class icons", "A small square of each player's class art at the left of their bar, as tall as the row. Pets get none; every bar keeps the same place.", "classIcons")
        :Toggle(C1, "classIcons")
    -- 0.16.0: shown, no More line (the user, 21 November 2026).
    page.Row("Scale", "How large the meter is drawn (75% to 200%).", "scale")
        :Slider(C1, { key = "scale", get = function() return ns.Get("scale") end,
            set = function(value) ns.Set("scale", value) end, limits = ns.Limits.scale,
            format = Percent }, 0.05)
    page.Row("Background opacity", "How solid the meter's dark background is, from 0% (see-through) to 100%.", "opacity")
        :Slider(C1, "opacity", 1, "%")

    -- How to use (0.8.0), always open at the bottom: how to read the meter,
    -- every mouse control, then every command, each what it is and then how
    -- in grey, in the words of the rows they were before. 0.9.0: its own tab;
    -- the slider arrow's line is Forever Settings' own How to use now.
    local READING = {
        { "100%", "has aggro", "The scaled threat percentage the game reports: how close each one is to pulling aggro." },
        { "unsorted", "the game hides threat on this enemy; rows keep group order", "Shown in the meter's corner when the game hides threat values on this enemy." },
        { "Which enemy", "your target, or a friendly target's target", "The meter follows your target; while your target is friendly (a healer targeting the tank), it follows that unit's target." },
    }
    local MOUSE = {
        -- 0.10.0: the Move panel at the top of the Settings tab.
        { "Unlock or show", "Move the meter, at the top of the page", "The gold Move the meter panel at the top of the Settings tab: Unlock to move unlocks the meter so it shows sample rows you can drag; Show on screen plays a full party's sample rows on the meter where it sits for a few seconds. Lock in place locks it again." },
        { "Move the meter", "Drag it while unlocked", "Unlocked, the meter can be dragged anywhere on screen; Lock position keeps it there." },
        { "Resize", "Drag the corner while unlocked", "Drag the dotted corner of the unlocked meter to change Width and Row height: the rows get bigger, their text too, and how many there are stays the Rows slider's. Its top left corner stays put. Double-click the corner to reset it to the default size, 170 px wide with 14 px rows." },
        { "Lock or unlock", "Ctrl+click the meter", "Same as Lock position. Locked, the meter catches clicks only while Ctrl is held." },
        { "Meter settings", "The gear on the meter's title", "Opens a small panel beside the meter with every setting on this page, so you can watch the meter change while you adjust it; a second click closes it. Drag the panel's title bar to move it; its x, or Escape out of combat, closes it, and All options... opens this page. The gear takes clicks while the meter is locked too, and in combat." },
        { "Mouse controls", "Hover the meter", "The meter's tooltip lists the mouse controls that work right now. Locked, it shows when you hover the meter too, though clicks still go through it unless Ctrl is held." },
        -- 0.15.0: the minimap button.
        { "Use the minimap button", "Click it, right-click it or drag it", "With Minimap button on: a click or a right-click opens this page, and a drag moves it round the minimap's edge. Blizzard's add-on list by the minimap's clock takes the same clicks." },
    }
    local COMMANDS = {
        { "Settings and list", "/fthreat", "Open this page and list every command in chat." },
        { "Lock the meter", "/fthreat lock", "Lock the meter and make it click-through." },
        { "Unlock the meter", "/fthreat unlock", "Unlock the meter so you can drag it." },
        { "Reset position", "/fthreat reset", "Put the meter back in its default place, unlocked." },
        { "Show or hide the minimap button", "/fthreat minimap", "Turn the minimap button on or off, as the Minimap button setting does." },
        { "Open settings", "/fthreat options", "Open this page without listing the commands." },
        { "List commands", "/fthreat help", "List every command in chat." },
    }
    -- Settings another addon named Forever Threat left in our save: Put back
    -- or Forget, on the settings page only, shown only while a copy is kept
    -- (SaveGuard.lua; nothing without the file).
    if ns.SaveGuard and not page.host then
        ns.SaveGuard.Heading(page, { kit = Kit, title = "Forever Threat", roots = {
            { get = function() return ForeverThreatDB end, put = function(data) ForeverThreatDB = data end } } })
    end
    page.Help(function() return #READING .. " readings · " .. #MOUSE .. " controls · " .. #COMMANDS .. " commands" end,
        "What the meter's percentages and its corner mark mean, what the mouse does on the meter and on this page, and the chat commands. Hover a line for more.")
    page.Topic("Reading the meter")
    for _, entry in ipairs(READING) do page.Note(entry[1], entry[2], entry[3]) end
    page.Topic("Mouse")
    for _, entry in ipairs(MOUSE) do page.Note(entry[1], entry[2], entry[3]) end
    page.Topic("Commands")
    for _, entry in ipairs(COMMANDS) do page.Note(entry[1], entry[2], entry[3]) end
    return page
end

function ns.CreateSettings()
    local page = Fill(NewPage("Forever Threat"))
    local category = Settings.RegisterCanvasLayoutCategory(page.panel, "Forever Threat")
    Settings.RegisterAddOnCategory(category)
    function ns.OpenSettings()
        -- With Forever Settings installed the page opens in its window, in
        -- combat too (ForeverSettings.OpenPage, ForeverSettings/Window.lua);
        -- false means open Options > AddOns instead.
        if type(ForeverSettings) == "table" and type(ForeverSettings.OpenPage) == "function"
            and ForeverSettings.OpenPage(category:GetID()) == true then
            return
        end
        -- Settings.OpenToCategory calls the restricted C_SettingsUtil.OpenSettingsPanel.
        if InCombatLockdown() then print("Forever Threat: open Options > AddOns > Forever Threat after combat."); return end
        Settings.OpenToCategory(category:GetID())
    end

    -- The gear's panel (0.9.0; AGENTS.md "What a gear opens": a panel, the
    -- whole page, where the 0.6.0 to 0.8.0 gear opened a 7-line menu): the
    -- panel kit's window (PanelKit.lua) beside the meter, the page's rows
    -- built into its content by the page kit (a host page: not searched, no
    -- Move panel or pinned preview, its headings saved as "panel/<title>").
    -- Nothing on it is protected, so it works in combat; Escape closes it out
    -- of combat. nil without PanelKit.lua (a missing file): the gear then
    -- opens this page.
    local panelPage
    if ns.PanelKit then
        local window = ns.PanelKit.New({ title = "Forever Threat", width = PANEL_W,
            allOptions = function() ns.OpenSettings() end,
            allTip = "Open every Forever Threat setting on its settings page.",
            onShow = function() panelPage.Shown() end })
        panelPage = Fill(NewPage("Forever Threat panel", { content = window.content, width = PANEL_W,
            fit = window.Fit, scroll = window.scroll, frame = window.frame }))
        panelPage.kit = window
    end
    -- The gear's click: the panel beside owner (the meter), or closed when
    -- it is open; the settings page without the kit.
    function ns.ToggleGearPanel(owner)
        if not panelPage then
            ns.OpenSettings()
            return
        end
        panelPage.kit.Toggle(owner)
    end

    -- A change made on the meter, on the page or in the panel shows on the
    -- other open view at once (0.6.0, 0.9.0; ns.Set calls this).
    function ns.RefreshSettings()
        if page.panel:IsVisible() then page.Refresh() end
        if panelPage and panelPage.panel:IsVisible() then panelPage.Refresh() end
    end
end
