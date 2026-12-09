-- Editor.lua
-- Copyright (c) 2026 Konchius. All rights reserved. See LICENSE.
-- The cooldown layout editor and custom spell / item tracking.
local addonName, RR = ...   -- private namespace shared across the addon's files

-- From the files loaded before this one.
local AddActiveFX, BAR_W, ClassicLayout = RR.AddActiveFX, RR.BAR_W, RR.ClassicLayout
local CreateWindow, FindKey, IconKnown, L, LayGap = RR.CreateWindow, RR.FindKey, RR.IconKnown, RR.L, RR.LayGap
local LayoutIcons, MAX_ROWS, MakeIcon, NewRow = RR.LayoutIcons, RR.MAX_ROWS, RR.MakeIcon, RR.NewRow
local PlaceKey, ReconcileOrder, RowSize, SLOTS_MAX = RR.PlaceKey, RR.ReconcileOrder, RR.RowSize, RR.SLOTS_MAX
local SLOTS_MIN, SND_CAST_IDS, SPACING, SetActiveFX = RR.SLOTS_MIN, RR.SND_CAST_IDS, RR.SPACING, RR.SetActiveFX
local SpellName, SpellTex = RR.SpellName, RR.SpellTex

-- Defined further down; declared here so the code above them can call them.
local ToggleLayoutEditor

-- The two blocks below (custom tracking, layout editor) keep their helpers private in
-- do ... end scopes; only what the other code needs is exported.
local WireIconDrag, WireCooldownDone, BuildCustomIcons, ToggleCustomWindow, RefreshCustomItems
do   -- custom tracking block
-- ---------------------------------------------------------------------------
-- Icon wiring shared by the built-in and custom cooldown icons.
-- ---------------------------------------------------------------------------

-- While unlocked, dragging any icon moves the whole tracker, exactly like dragging the
-- bars -- so it stays movable even with every bar hidden. Reuses the frame's own drag
-- handlers (incl. position save). Icons are arranged in the layout editor instead.
function WireIconDrag(f, o)
    o:RegisterForDrag("LeftButton")
    o:SetScript("OnDragStart", function()
        if not RR.db.locked then
            f.movingViaIcon = true
            f:GetScript("OnDragStart")(f)
        end
    end)
    o:SetScript("OnDragStop", function()
        if f.movingViaIcon then
            f.movingViaIcon = nil
            f:GetScript("OnDragStop")(f)   -- stop moving + save the position
        end
    end)
end

-- When a cooldown icon's swipe ends: a buff's active phase hands over to the real
-- cooldown; a finished cooldown flashes once ("ready").
function WireCooldownDone(o)
    o.cd:SetScript("OnCooldownDone", function()
        -- Buff cooldowns: the active phase just ended -> drop the red comets and show
        -- the ability's remaining cooldown, with no ready flash yet.
        if o.phase == "active" then
            o.phase = "cd"
            SetActiveFX(o, false)
            RR.SetCooldownSwipe(o, o.castID)
            return
        end
        -- Flash once when the swipe completes (the ability is ready again).
        o.phase = nil
        o.running = false
        if o.flash then o.flash:Play() end
    end)
end

-- ---------------------------------------------------------------------------
-- Custom spells and items: anything the player drags in from the spellbook or bags.
-- Saved as RR.db.custom = { { kind = "spell"|"item", id = N, dur = secs }, ... }
-- Each becomes a normal cooldown icon (key "c:spell:N" / "c:item:N") that the layout
-- editor places like any other. A spell shows once known; an item always shows, greyed
-- out while you have none in your bags or equipped. `dur` (optional) gives it the red
-- "active" countdown first, like Blade Flurry. An item's cast is matched by its use spell.
-- ---------------------------------------------------------------------------
local MAX_CUSTOM = 8

local function CustomKey(e) return "c:" .. e.kind .. ":" .. e.id end

local function ItemCount(itemID)
    if C_Item and C_Item.GetItemCount then return C_Item.GetItemCount(itemID) or 0 end
    return GetItemCount and GetItemCount(itemID) or 0
end
local function ItemEquipped(itemID)
    if C_Item and C_Item.IsEquippedItem then return C_Item.IsEquippedItem(itemID) end
    return IsEquippedItem and IsEquippedItem(itemID)
end
local function ItemName(itemID)
    if C_Item and C_Item.GetItemNameByID then
        local n = C_Item.GetItemNameByID(itemID)
        if n then return n end
    end
    return GetItemInfo and GetItemInfo(itemID) or nil
end
local function ItemIcon(itemID)
    if C_Item and C_Item.GetItemIconByID then return C_Item.GetItemIconByID(itemID) end
    return GetItemIcon and GetItemIcon(itemID)
end
-- The spell an item casts when used (nil if it has no use effect, or isn't cached yet).
local function ItemUseSpell(itemID)
    local getter = (C_Item and C_Item.GetItemSpell) or GetItemSpell
    if not getter then return nil end
    local _, spellID = getter(itemID)
    return spellID
end

-- Give an icon the buff countdown (seconds), or remove it (nil / 0).
local function SetCustomBuff(o, dur)
    dur = tonumber(dur)
    if dur and dur > 0 then
        if o.sparks then o.activeDur = dur else AddActiveFX(o, dur) end
    else
        o.activeDur = nil
    end
end

-- Fill in an item icon's name, texture and use spell (item data can arrive late, so
-- this re-runs on GET_ITEM_INFO_RECEIVED).
-- How many of an item fit in one stack (1 = not stackable; nil while not cached yet).
local function ItemStackSize(itemID)
    if C_Item and C_Item.GetItemMaxStackSizeByID then return C_Item.GetItemMaxStackSizeByID(itemID) end
    return GetItemInfo and select(8, GetItemInfo(itemID)) or nil
end

-- Stack count in the icon's corner, like action bars: only for stackable items (potions,
-- Thistle Tea, ...), never for trinkets. Hidden at zero, where the icon is greyed out.
local function MakeItemCount(o)
    local tf = CreateFrame("Frame", nil, o)
    tf:SetAllPoints(o)
    tf:SetFrameLevel(o.cd:GetFrameLevel() + 3)   -- above the swipe
    local fs = tf:CreateFontString(nil, "OVERLAY", "NumberFontNormal")
    fs:SetPoint("BOTTOMRIGHT", o, "BOTTOMRIGHT", -2, 2)
    o.countText = fs
    function o:UpdateCount()
        local n = self.stackable and ItemCount(self.itemID) or 0
        self.countText:SetText(n > 0 and n or "")
    end
end

local function RefreshCustomItem(f, o)
    local name = ItemName(o.itemID)
    if name then o.label = name end
    local stack = ItemStackSize(o.itemID)
    if stack then o.stackable = stack > 1 end
    local tex = ItemIcon(o.itemID)
    if tex then o.icon:SetTexture(tex) end
    local useSpell = ItemUseSpell(o.itemID)
    if useSpell and o.ids[1] ~= useSpell then
        o.ids = { useSpell }
        f.cdByCast[useSpell] = o
    end
end

-- Build the icon for one custom entry and hook it into every lookup the built-in icons
-- use (cast matching, layout, unlocked dragging).
local function MakeCustomIcon(f, e)
    local o = MakeIcon(f, e.kind == "spell" and SpellTex(e.id) or ItemIcon(e.id))
    o.key, o.custom = CustomKey(e), e
    if e.kind == "spell" then
        o.ids = { e.id }
        o.label = SpellName(e.id) or ("spell " .. e.id)
        f.cdByCast[e.id] = o
        f.cdByName[o.label] = o   -- other ranks of the same spell, by name
    else
        o.itemID = e.id
        o.ids = {}
        o.label = "item " .. e.id
        o.available = function() return ItemCount(e.id) > 0 or ItemEquipped(e.id) end
        MakeItemCount(o)
        RefreshCustomItem(f, o)
        o:UpdateCount()
    end
    SetCustomBuff(o, e.dur)
    WireIconDrag(f, o)
    WireCooldownDone(o)
    o:EnableMouse(not RR.db.locked)
    f.icons[#f.icons + 1] = o
    f.cooldowns[#f.cooldowns + 1] = o
    f.iconByKey[o.key] = o
    return o
end

function BuildCustomIcons(f)
    if type(RR.db.custom) ~= "table" then RR.db.custom = {} end
    for _, e in ipairs(RR.db.custom) do MakeCustomIcon(f, e) end
end

-- Is this spell / item already on the bar (built in or custom)?
local function AlreadyTracked(f, kind, id)
    if kind == "item" then return f.iconByKey["c:item:" .. id] ~= nil end
    if f.cdByCast[id] or SND_CAST_IDS[id] then return true end
    local name = SpellName(id)
    return name and f.cdByName[name] ~= nil
end

-- Add a custom spell / item. Returns the new icon, or nil plus a message.
local function AddCustom(f, kind, id)
    local list = RR.db.custom
    if #list >= MAX_CUSTOM then return nil, L.customFull:format(MAX_CUSTOM) end
    if AlreadyTracked(f, kind, id) then return nil, L.customAlready end
    if kind == "item" and not ItemUseSpell(id) then return nil, L.customNoUse end
    local e = { kind = kind, id = id }
    list[#list + 1] = e
    local o = MakeCustomIcon(f, e)
    -- New icons go in the first free slot (or the end of the Classic order).
    if RR.db.layout then
        PlaceKey(RR.db.layout, o.key, 1)
    else
        table.insert(RR.db.iconOrder, o.key)
    end
    LayoutIcons(f)
    return o
end

-- Remove a custom entry and its icon everywhere.
local function RemoveCustom(f, e)
    local key = CustomKey(e)
    local o = f.iconByKey[key]
    for i, x in ipairs(RR.db.custom) do
        if x == e then table.remove(RR.db.custom, i) break end
    end
    local function Drop(list, item)
        for i, x in ipairs(list) do
            if x == item then table.remove(list, i) return end
        end
    end
    if o then
        o:Hide()
        Drop(f.icons, o)
        Drop(f.cooldowns, o)
        f.iconByKey[key] = nil
        for id, x in pairs(f.cdByCast) do if x == o then f.cdByCast[id] = nil end end
        for n, x in pairs(f.cdByName) do if x == o then f.cdByName[n] = nil end end
    end
    Drop(RR.db.iconOrder, key)
    local lay = RR.db.layout
    if lay then
        local r, s = FindKey(lay, key)
        if r == "hidden" then table.remove(lay.hidden, s) elseif r then lay.rows[r].keys[s] = false end
    end
    LayoutIcons(f)
end

-- What's on the cursor, as a spell or item id: "spell", id / "item", id / nil.
local function CursorSpellOrItem()
    local kind, a, b, c = GetCursorInfo()
    if kind == "item" then return "item", a end
    if kind == "spell" then
        local id = c
        if not id and C_SpellBook and C_SpellBook.GetSpellBookItemInfo then
            local info = C_SpellBook.GetSpellBookItemInfo(a, b)
            id = info and info.spellID
        end
        if id then return "spell", id end
    end
    return nil
end

-- The Custom Tracking window, docked beside the layout editor.
local CUSTOM_W = 350
local function BuildCustomWindow(f)
    if f.customWindow then return f.customWindow end
    local win, top, extraH = CreateWindow("RogueResourcesCustomFrame", L.customTitle)
    win:SetFrameStrata("FULLSCREEN_DIALOG")
    win:SetWidth(CUSTOM_W)
    local body = CreateFrame("Frame", nil, win)
    body:SetPoint("TOPLEFT", 18, top)
    body:SetSize(CUSTOM_W - 36, 10)
    local BODY_W = CUSTOM_W - 36
    local Refresh

    local hint = body:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
    hint:SetPoint("TOPLEFT", 0, 0)
    hint:SetWidth(BODY_W)
    hint:SetJustifyH("LEFT")
    hint:SetText(L.customHint)

    -- The drop box: an empty slot that accepts a spell or item dropped (or clicked) onto it.
    local drop = CreateFrame("Button", nil, body)
    drop:SetSize(40, 40)
    drop:SetPoint("TOPLEFT", hint, "BOTTOMLEFT", 0, -10)
    local dbg = drop:CreateTexture(nil, "BACKGROUND")
    dbg:SetAllPoints(); dbg:SetColorTexture(0, 0, 0, 0.45)
    local plus = drop:CreateFontString(nil, "OVERLAY", "GameFontNormalHuge")
    plus:SetPoint("CENTER", 0, 1); plus:SetText("+")
    for _, side in ipairs({ "TOP", "BOTTOM", "LEFT", "RIGHT" }) do
        local e = drop:CreateTexture(nil, "BORDER")
        e:SetColorTexture(1, 0.82, 0, 0.7)
        if side == "TOP" or side == "BOTTOM" then
            e:SetPoint(side .. "LEFT"); e:SetPoint(side .. "RIGHT"); e:SetHeight(1)
        else
            e:SetPoint("TOP" .. side); e:SetPoint("BOTTOM" .. side); e:SetWidth(1)
        end
    end
    drop:SetHighlightTexture("Interface\\Buttons\\ButtonHilight-Square", "ADD")

    local status = body:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
    status:SetPoint("LEFT", drop, "RIGHT", 12, 0)
    status:SetWidth(BODY_W - 56)
    status:SetJustifyH("LEFT")
    local function Say(text, ok)
        status:SetText(text or "")
        if ok then status:SetTextColor(0.3, 1, 0.3) else status:SetTextColor(1, 0.3, 0.3) end
    end

    local function TakeCursor()
        local kind, id = CursorSpellOrItem()
        if not GetCursorInfo() then return end   -- nothing held: a plain click
        ClearCursor()
        if not kind then Say(L.customOnly) return end
        local o, err = AddCustom(f, kind, id)
        if o then Say(L.customAdded:format(o.label), true) else Say(err) end
        Refresh()
        if f.layoutEditor and f.layoutEditor:IsShown() then f.layoutEditor.Refresh() end
    end
    drop:SetScript("OnReceiveDrag", TakeCursor)
    drop:SetScript("OnClick", TakeCursor)

    -- The list: icon, name, buff seconds, Delete.
    local colName = body:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall")
    colName:SetPoint("TOPLEFT", drop, "BOTTOMLEFT", 0, -12); colName:SetText(L.colName)
    local colBuff = body:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall")
    colBuff:SetPoint("TOPLEFT", drop, "BOTTOMLEFT", 174, -12); colBuff:SetText(L.colBuff)
    local buffHelp = CreateFrame("Frame", nil, body)   -- tooltip on the column title
    buffHelp:SetAllPoints(colBuff)
    buffHelp:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_TOP")
        GameTooltip:SetText(L.colBuff)
        GameTooltip:AddLine(L.buffTip:format(SpellName(13877) or "Blade Flurry"), 1, 1, 1, true)
        GameTooltip:Show()
    end)
    buffHelp:SetScript("OnLeave", function() GameTooltip:Hide() end)

    local ROW_H = 28
    local rows = {}
    for i = 1, MAX_CUSTOM do
        local r = CreateFrame("Frame", nil, body)
        r:SetSize(BODY_W, ROW_H)
        r:SetPoint("TOPLEFT", colName, "BOTTOMLEFT", 0, -4 - (i - 1) * ROW_H)
        r.icon = r:CreateTexture(nil, "ARTWORK")
        r.icon:SetSize(22, 22); r.icon:SetPoint("LEFT", 0, 0)
        r.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
        r.name = r:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
        r.name:SetPoint("LEFT", 30, 0); r.name:SetWidth(140)
        r.name:SetJustifyH("LEFT"); r.name:SetWordWrap(false)
        r.buff = CreateFrame("EditBox", nil, r, "InputBoxTemplate")
        r.buff:SetSize(34, 20); r.buff:SetPoint("LEFT", 180, 0)
        r.buff:SetAutoFocus(false); r.buff:SetNumeric(true); r.buff:SetMaxLetters(3)
        local function SaveBuff(self)
            local e = r.entry
            if not e then return end
            local v = tonumber(self:GetText())
            e.dur = (v and v > 0) and v or nil
            local o = f.iconByKey[CustomKey(e)]
            if o then SetCustomBuff(o, e.dur) end
            self:ClearFocus()
        end
        r.buff:SetScript("OnEnterPressed", SaveBuff)
        r.buff:SetScript("OnEditFocusLost", SaveBuff)
        r.buff:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)
        r.del = CreateFrame("Button", nil, r, "UIPanelButtonTemplate")
        r.del:SetSize(70, 22); r.del:SetPoint("RIGHT", 0, 0)
        r.del:SetText(L.deleteRow)
        r.del:SetScript("OnClick", function()
            if r.entry then
                RemoveCustom(f, r.entry)
                Say("")
                Refresh()
                if f.layoutEditor and f.layoutEditor:IsShown() then f.layoutEditor.Refresh() end
            end
        end)
        rows[i] = r
    end

    function Refresh()
        local list = RR.db.custom
        for i, r in ipairs(rows) do
            local e = list[i]
            r.entry = e
            if e then
                local o = f.iconByKey[CustomKey(e)]
                r.icon:SetTexture(o and o.icon:GetTexture())
                r.name:SetText(o and o.label or e.id)
                if not r.buff:HasFocus() then r.buff:SetText(e.dur and tostring(e.dur) or "") end
                r:Show()
            else
                r:Hide()
            end
        end
    end
    win.Refresh = Refresh

    local bodyH = (hint:GetStringHeight() or 24) + 10 + 40 + 12 + 14 + 4 + MAX_CUSTOM * ROW_H + 4
    body:SetHeight(bodyH)
    win:SetHeight(bodyH + extraH)
    -- Docked beside the layout editor, following it: on the right when there's room on
    -- screen, otherwise on the left, so it never ends up pushed on top of the editor at
    -- the screen edge. (Dragged on its own it stays put until it's next opened.)
    function win.Dock()
        local ed = f.layoutEditor
        if not ed then return end
        local edLeft, edRight, screenRight = ed:GetLeft(), ed:GetRight(), UIParent:GetRight()
        if edLeft and edRight and screenRight then
            -- Stay on the current side while it fits; switch only when the other side
            -- does fit. When neither does, keep whichever side has more room.
            local need = win:GetWidth() + 4
            local fitsR, fitsL = screenRight - edRight >= need, edLeft >= need
            local side = win.dockSide or "right"
            if side == "right" and not fitsR and (fitsL or edLeft > screenRight - edRight) then
                side = "left"
            elseif side == "left" and not fitsL and (fitsR or screenRight - edRight > edLeft) then
                side = "right"
            end
            win.dockSide = side
        end
        win:ClearAllPoints()
        if win.dockSide == "left" then
            win:SetPoint("TOPRIGHT", ed, "TOPLEFT", -4, 0)
        else
            win:SetPoint("TOPLEFT", ed, "TOPRIGHT", 4, 0)
        end
    end
    win:SetScript("OnShow", function()
        win.Dock()
        Say("")
        Refresh()
    end)
    f.customWindow = win
    return win
end

function ToggleCustomWindow(f)
    local win = BuildCustomWindow(f)
    win:SetShown(not win:IsShown())
end

-- Item data (names, icons, use spells) arriving late: refresh the custom item icons.
function RefreshCustomItems(f)
    if not f.icons then return end
    for _, o in ipairs(f.icons) do
        if o.itemID then
            RefreshCustomItem(f, o)
            o:UpdateCount()   -- the stack size may only be known now
        end
    end
    if f.customWindow and f.customWindow:IsShown() then f.customWindow.Refresh() end
end
end   -- custom tracking block

do   -- layout editor block (its helpers stay private; see the note above the custom block)
-- ---------------------------------------------------------------------------
-- Cooldown layout editor (/rr layout, or "Customize cooldown layout..." in options).
-- Rows of slots shown at 1.5x their in-game size: drag icons between slots (onto an
-- icon swaps, onto an empty slot moves) or into the Hidden tray; +/- set a row's slot
-- count, which sets its icon size. Every change applies to the bar straight away.
-- ---------------------------------------------------------------------------
local ED_W = 560        -- window width
local PV = 1.5          -- preview scale (in-game size x1.5)
local PV_X = 64         -- left edge of the preview column (row labels sit left of it)
local TRAY_CELL, TRAY_GAP = 28, 4
local ROWS_H = 250      -- fixed height of the rows area (the preview shrinks to fit)

-- Thin outline on a frame (the empty-slot look).
local function AddEdges(frame, r, g, b, a)
    local edges = {}
    for _, side in ipairs({ "TOP", "BOTTOM", "LEFT", "RIGHT" }) do
        local e = frame:CreateTexture(nil, "BORDER")
        e:SetColorTexture(r, g, b, a)
        if side == "TOP" or side == "BOTTOM" then
            e:SetPoint(side .. "LEFT"); e:SetPoint(side .. "RIGHT"); e:SetHeight(1)
        else
            e:SetPoint("TOP" .. side); e:SetPoint("BOTTOM" .. side); e:SetWidth(1)
        end
        edges[#edges + 1] = e
    end
    return edges
end

local function IconLabel(o)
    return o.label or (o.ids and SpellName(o.ids[1])) or o.key
end

local function BuildLayoutEditor(f)
    if f.layoutEditor then return f.layoutEditor end
    local win, top, extraH = CreateWindow("RogueResourcesLayoutFrame", L.layoutTitle)
    -- Keep the Custom Tracking window docked on the side with room while this one moves.
    win.OnMoved = function()
        if f.customWindow and f.customWindow:IsShown() then f.customWindow.Dock() end
    end
    win:SetFrameStrata("FULLSCREEN_DIALOG")   -- above the Options panel it can be opened from
    win:SetWidth(ED_W)
    local body = CreateFrame("Frame", nil, win)
    body:SetPoint("TOPLEFT", 18, top)
    body:SetSize(ED_W - 36, 10)
    local BODY_W = ED_W - 36

    local Refresh   -- defined below; every edit ends with it

    -- The layout on screen: the saved one, or Classic shown as rows. Edit() makes the
    -- saved copy on the first change.
    local function Lay() return RR.db.layout or ClassicLayout() end
    local function Edit()
        if not RR.db.layout then RR.db.layout = ClassicLayout() end
        return RR.db.layout
    end
    local function Changed()
        LayoutIcons(f)
        Refresh()
    end

    -- Move a key onto row r / slot s (swapping with whatever is there), or into the
    -- Hidden tray (r == "hidden").
    local function MoveKey(key, r, s)
        local lay = Edit()
        local sr, ss = FindKey(lay, key)
        if r == "hidden" then
            if sr == "hidden" then return end
            if sr then lay.rows[sr].keys[ss] = false end
            lay.hidden[#lay.hidden + 1] = key
        else
            local other = lay.rows[r].keys[s]
            if other == key then return end
            if sr == "hidden" then
                table.remove(lay.hidden, ss)
                if other then table.insert(lay.hidden, ss, other) end
            elseif sr then
                lay.rows[sr].keys[ss] = other or false
            end
            lay.rows[r].keys[s] = key
        end
        Changed()
    end

    local function ShowKey(key)   -- out of the tray, into the first free slot
        local lay = Edit()
        local _, i = FindKey(lay, key)
        if i then table.remove(lay.hidden, i) end
        PlaceKey(lay, key, 1)
        Changed()
    end

    -- Slot count: the icon removed from a shrinking row moves to a free slot in the same
    -- row, else on to the next rows (or a new row, or Hidden).
    local function ChangeSlots(i, d)
        local lay = Edit()
        local row = lay.rows[i]
        local n = row.slots + d
        if n < SLOTS_MIN or n > SLOTS_MAX then return end
        if d > 0 then
            row.slots = n
            row.keys[n] = false
        else
            local k = row.keys[row.slots]
            row.keys[row.slots] = nil
            row.slots = n
            if k then
                local placed
                for s = 1, n do
                    if not row.keys[s] then row.keys[s] = k; placed = true; break end
                end
                if not placed then PlaceKey(lay, k, i + 1) end
            end
        end
        Changed()
    end

    -- Removing a row sends its icons to free slots in the rows below, else Hidden.
    local function RemoveRow(i)
        local lay = Edit()
        if #lay.rows <= 1 then return end
        local row = table.remove(lay.rows, i)
        for s = 1, row.slots do
            if row.keys[s] then PlaceKey(lay, row.keys[s], i, true) end
        end
        Changed()
    end

    local function AddRow()
        local lay = Edit()
        if #lay.rows >= MAX_ROWS then return end
        lay.rows[#lay.rows + 1] = NewRow(lay.rows[#lay.rows].slots)
        Changed()
    end

    local function ResetLayout()
        RR.db.layout = nil
        RR.db.iconOrder = nil
        RR.db.iconEnabled = {}
        ReconcileOrder(f)
        Changed()
    end

    -- ----- dragging -----
    local dragKey
    local ghost = CreateFrame("Frame", nil, UIParent)
    ghost:SetFrameStrata("TOOLTIP")
    ghost:SetSize(34, 34)
    ghost.tex = ghost:CreateTexture(nil, "ARTWORK")
    ghost.tex:SetAllPoints()
    ghost.tex:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    ghost:SetAlpha(0.85)
    ghost:Hide()
    ghost:SetScript("OnUpdate", function(self)
        local x, y = GetCursorPosition()
        local s = self:GetEffectiveScale()
        self:ClearAllPoints()
        self:SetPoint("CENTER", UIParent, "BOTTOMLEFT", x / s, y / s)
    end)

    local rowUI, trayCells = {}, {}
    local tray   -- the Hidden tray frame (built below)

    local function StartDrag(key)
        dragKey = key
        ghost.tex:SetTexture(f.iconByKey[key].icon:GetTexture())
        ghost:Show()
    end

    -- Drop on whatever is under the cursor: a row slot, or the Hidden tray.
    local function EndDrag()
        local key = dragKey
        dragKey = nil
        ghost:Hide()
        if not key then return end
        local lay = Lay()
        for r = 1, #lay.rows do
            local u = rowUI[r]
            for s = 1, lay.rows[r].slots do
                local c = u and u.cells[s]
                if c and c:IsShown() and c:IsMouseOver() then MoveKey(key, r, s) return end
            end
        end
        if tray:IsMouseOver() then MoveKey(key, "hidden") end
    end

    -- Right-click: a placed icon goes to the Hidden tray; a hidden one comes back into the
    -- first free slot (a new row is added when every row is full).
    local function ToggleHidden(key)
        if FindKey(Lay(), key) == "hidden" then ShowKey(key) else MoveKey(key, "hidden") end
    end

    -- One icon cell (row slot or tray icon): the spell icon, or an empty outline.
    local function MakeCell()
        local c = CreateFrame("Button", nil, body)
        c.bg = c:CreateTexture(nil, "BACKGROUND")
        c.bg:SetAllPoints()
        c.bg:SetColorTexture(0, 0, 0, 0.45)
        c.icon = c:CreateTexture(nil, "ARTWORK")
        c.icon:SetPoint("TOPLEFT", 1, -1)
        c.icon:SetPoint("BOTTOMRIGHT", -1, 1)
        c.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
        c.edges = AddEdges(c, 0.6, 0.6, 0.6, 0.6)
        c:SetHighlightTexture("Interface\\Buttons\\ButtonHilight-Square", "ADD")
        c:RegisterForDrag("LeftButton")
        c:RegisterForClicks("RightButtonUp")
        c:SetScript("OnDragStart", function(self) if self.key then StartDrag(self.key) end end)
        c:SetScript("OnDragStop", EndDrag)
        c:SetScript("OnClick", function(self, button)
            if self.key and button == "RightButton" then ToggleHidden(self.key) end
        end)
        c:SetScript("OnEnter", function(self)
            local o = self.key and f.iconByKey[self.key]
            if not o then return end
            GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
            GameTooltip:SetText(IconLabel(o))
            if not IconKnown(o) then GameTooltip:AddLine(o.itemID and L.notCarried or L.notLearned, 0.6, 0.6, 0.6) end
            GameTooltip:AddLine(FindKey(Lay(), self.key) == "hidden" and L.rcShow or L.rcHide, 0.5, 0.8, 1)
            GameTooltip:Show()
        end)
        c:SetScript("OnLeave", function() GameTooltip:Hide() end)
        return c
    end

    local function SetCell(c, key)
        local o = key and f.iconByKey[key]
        c.key = o and key or nil
        if o then
            c.icon:SetTexture(o.icon:GetTexture())
            c.icon:SetDesaturated(not IconKnown(o))   -- unlearned: greyed, still placeable
            c.icon:Show()
        else
            c.icon:Hide()
        end
        for _, e in ipairs(c.edges) do e:SetShown(not o) end
    end

    local function TextButton(text, width, onClick)
        local b = CreateFrame("Button", nil, body, "UIPanelButtonTemplate")
        b:SetSize(width, 22)
        b:SetText(text)
        b:SetScript("OnClick", onClick)
        return b
    end

    local function SmallButton(text, onClick) return TextButton(text, 22, onClick) end

    local function GetRowUI(i)
        if rowUI[i] then return rowUI[i] end
        local u = { cells = {} }
        u.label = body:CreateFontString(nil, "ARTWORK", "GameFontNormal")
        u.size = body:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall")
        u.minus = SmallButton("-", function() ChangeSlots(i, -1) end)
        u.count = body:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
        u.plus = SmallButton("+", function() ChangeSlots(i, 1) end)
        u.remove = TextButton(L.deleteRow, 70, function() RemoveRow(i) end)
        rowUI[i] = u
        return u
    end

    local function Label(text, template)
        local fs = body:CreateFontString(nil, "ARTWORK", template or "GameFontNormal")
        fs:SetText(text)
        return fs
    end

    local function Check(text, onClick)
        local c = CreateFrame("CheckButton", nil, body, "UICheckButtonTemplate")
        c:SetSize(26, 26)
        local t = c:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
        t:SetPoint("LEFT", c, "RIGHT", 2, 0)
        t:SetText(text)
        c:SetScript("OnClick", onClick)
        return c
    end

    -- ----- static controls (positioned in Refresh) -----
    -- How-to lines at the top of the window.
    local help = body:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
    help:SetWidth(BODY_W)
    help:SetJustifyH("LEFT")
    help:SetSpacing(3)
    help:SetText(L.helpDrag .. "\n" .. L.helpSlots .. "\n" .. L.helpDelete .. "\n" .. L.helpSpec)

    local addRowBtn = TextButton(L.addRow, 110, AddRow)
    local customBtn = TextButton(L.customBtn, 210, function() ToggleCustomWindow(f) end)

    local trayLabel = Label(L.hiddenTray)
    local trayHint = Label(L.hiddenHint, "GameFontDisableSmall")
    tray = CreateFrame("Frame", nil, body)
    tray.bg = tray:CreateTexture(nil, "BACKGROUND")
    tray.bg:SetAllPoints()
    tray.bg:SetColorTexture(0, 0, 0, 0.3)
    AddEdges(tray, 0.4, 0.4, 0.4, 0.6)

    local spacingLabel = Label(L.spacing)
    local spacingBtns = {}
    for i, sp in ipairs({ { "tight", L.tight }, { "normal", L.normal }, { "wide", L.wide } }) do
        spacingBtns[i] = TextButton(sp[2], 78, function() Edit().spacing = sp[1]; Changed() end)
        spacingBtns[i].value = sp[1]
    end

    local keepCheck = Check(L.keepEmpty, function(self) Edit().keepEmpty = self:GetChecked() and true or false; Changed() end)

    local posLabel = Label(L.position)
    local posBtns = {
        TextButton(L.belowBars, 120, function() Edit().above = false; Changed() end),
        TextButton(L.aboveBars, 120, function() Edit().above = true; Changed() end),
    }

    local resetBtn = TextButton(L.reset, 90, ResetLayout)
    local doneBtn = TextButton(L.done, 90, function() win:Hide() end)
    -- Show every icon on the bar as if all abilities were learned (same as /rr showall;
    -- not saved, so a /reload turns it off). Stays lit while on.
    local previewBtn = TextButton(L.previewAll, 230, function()
        RR.showAll = not RR.showAll or nil
        Changed()
    end)

    local function Put(region, x, y)
        region:ClearAllPoints()
        region:SetPoint("TOPLEFT", body, "TOPLEFT", x, y)
        region:Show()
    end
    local function Select(btn, on) if on then btn:LockHighlight() else btn:UnlockHighlight() end end

    -- Lay out the whole window from the current layout (rows vary in height).
    function Refresh()
        local lay = Lay()
        local gap = LayGap(lay)
        local y = 0

        Put(help, 0, y)
        y = y - math.max(42, help:GetStringHeight() or 0) - 12   -- room for wrapped translations

        -- Rows: label + size, the slots, then the slot stepper and Delete. The rows area
        -- has a FIXED height, so adding rows, slot counts and spacing never resize the window:
        -- when the rows need more room than that, the preview just shrinks to fit.
        for _, u in pairs(rowUI) do
            u.label:Hide(); u.size:Hide(); u.minus:Hide(); u.count:Hide(); u.plus:Hide(); u.remove:Hide()
            for _, c in ipairs(u.cells) do c:Hide() end
        end
        local function RowH(row, pv)   -- from tight spacing, the largest this row can be
            return math.max(RowSize(row, SPACING.tight) * pv, 30)
        end
        local pv = PV
        for _ = 1, 3 do
            local need = (#lay.rows - 1) * 8
            for _, row in ipairs(lay.rows) do need = need + RowH(row, pv) end
            if need <= ROWS_H then break end
            pv = pv * ROWS_H / need
        end
        local ctlX = PV_X + BAR_W * PV + 12   -- fixed, whatever the preview scale
        local rowsTop = y
        for i, row in ipairs(lay.rows) do
            local u = GetRowUI(i)
            local size = RowSize(row, gap)
            local cs, cg = size * pv, gap * pv
            local h = RowH(row, pv)
            local mid = y - h / 2
            u.label:SetText(L.rowN:format(i))
            Put(u.label, 0, mid + 13)
            u.size:SetText(math.floor(size + 0.5) .. "px")
            Put(u.size, 0, mid - 2)
            for s = 1, row.slots do
                local c = u.cells[s]
                if not c then c = MakeCell(); u.cells[s] = c end
                c:SetSize(cs, cs)
                Put(c, PV_X + (s - 1) * (cs + cg), mid + cs / 2)
                SetCell(c, row.keys[s])
            end
            Put(u.minus, ctlX, mid + 11)
            u.count:SetText(row.slots)
            u.count:ClearAllPoints()
            u.count:SetPoint("CENTER", body, "TOPLEFT", ctlX + 34, mid)
            u.count:Show()
            Put(u.plus, ctlX + 46, mid + 11)
            if #lay.rows > 1 then Put(u.remove, ctlX + 76, mid + 11) end
            u.minus:SetEnabled(row.slots > SLOTS_MIN)
            u.plus:SetEnabled(row.slots < SLOTS_MAX)
            y = y - h - 8
        end
        y = rowsTop - ROWS_H - 6
        Put(addRowBtn, PV_X, y)
        Put(customBtn, PV_X + 120, y)
        addRowBtn:SetEnabled(#lay.rows < MAX_ROWS)
        y = y - 38

        -- Hidden tray: wraps its icons across the window width (fixed two-row height).
        Put(trayLabel, 0, y)
        trayHint:ClearAllPoints()
        trayHint:SetPoint("LEFT", trayLabel, "RIGHT", 8, 0)
        trayHint:Show()
        y = y - 18
        for _, c in ipairs(trayCells) do c:Hide() end
        local perRow = math.floor((BODY_W - 8 + TRAY_GAP) / (TRAY_CELL + TRAY_GAP))
        local trayRows = math.max(2, math.ceil(#lay.hidden / perRow))
        local trayH = trayRows * (TRAY_CELL + TRAY_GAP) + 4
        tray:SetSize(BODY_W, trayH)
        Put(tray, 0, y)
        for i, k in ipairs(lay.hidden) do
            local c = trayCells[i]
            if not c then c = MakeCell(); trayCells[i] = c end
            c:SetSize(TRAY_CELL, TRAY_CELL)
            c:SetFrameLevel(tray:GetFrameLevel() + 2)
            local col, row = (i - 1) % perRow, math.floor((i - 1) / perRow)
            Put(c, 4 + col * (TRAY_CELL + TRAY_GAP), y - 4 - row * (TRAY_CELL + TRAY_GAP))
            SetCell(c, k)
        end
        y = y - trayH - 14

        -- Options.
        Put(spacingLabel, 0, y - 5)
        for i, b in ipairs(spacingBtns) do
            Put(b, PV_X + (i - 1) * 84, y)
            Select(b, (lay.spacing or "normal") == b.value)
        end
        y = y - 30
        Put(keepCheck, -2, y); keepCheck:SetChecked(lay.keepEmpty and true or false)
        y = y - 32
        Put(posLabel, 0, y - 5)
        Put(posBtns[1], PV_X, y); Select(posBtns[1], not lay.above)
        Put(posBtns[2], PV_X + 126, y); Select(posBtns[2], lay.above and true or false)
        y = y - 40

        Put(resetBtn, 0, y)
        Put(doneBtn, BODY_W - doneBtn:GetWidth(), y)
        Put(previewBtn, (BODY_W - previewBtn:GetWidth()) / 2, y)
        Select(previewBtn, RR.showAll and true or false)
        y = y - 24

        body:SetHeight(-y)
        -- Keep the window's top edge where it is when its height changes (adding a row,
        -- changing a slot count), so it grows and shrinks downward instead of jumping.
        -- (The very first sizing keeps the centered opening position.)
        local left, topEdge = win:GetLeft(), win:GetTop()
        win:SetHeight(-y + extraH)
        if win.sized and left and topEdge then
            win:ClearAllPoints()
            win:SetPoint("TOPLEFT", UIParent, "BOTTOMLEFT", left, topEdge)
            win.SavePos()
        end
        win.sized = true
    end
    win.Refresh = Refresh

    -- While open, keep the bars visible (even with "Show only in combat") so changes can be
    -- seen live.
    win:SetScript("OnShow", function()
        RR.editing = true
        RR.UpdateCombatVisibility(f)
        Refresh()
    end)
    win:SetScript("OnHide", function()
        RR.editing = nil
        dragKey = nil
        ghost:Hide()
        if f.customWindow then f.customWindow:Hide() end   -- it belongs to the editor
        -- "Preview unlearned skills" is only for laying things out: closing ends it.
        if RR.showAll then
            RR.showAll = nil
            LayoutIcons(f)
        end
        RR.UpdateCombatVisibility(f)
    end)

    f.layoutEditor = win
    return win
end

function ToggleLayoutEditor(f)   -- forward-declared above (the options button uses it)
    local win = BuildLayoutEditor(f)
    win:SetShown(not win:IsShown())
end
end   -- layout editor block

-- For the files loaded after this one.
RR.BuildCustomIcons, RR.RefreshCustomItems = BuildCustomIcons, RefreshCustomItems
RR.ToggleLayoutEditor, RR.WireCooldownDone, RR.WireIconDrag = ToggleLayoutEditor, WireCooldownDone, WireIconDrag
