-- Extras.lua
-- Copyright (c) 2026 Konchius. All rights reserved. See LICENSE.
-- Riposte proc icon, Well Fed reminder and Pick Pocket earnings.
local addonName, RR = ...   -- private namespace shared across the addon's files

-- From the files loaded before this one.
local ActiveOnUpdate, AddBorderFX, ICON_SIZE = RR.ActiveOnUpdate, RR.AddBorderFX, RR.ICON_SIZE
local IsSecret, L, MakeBuffNumber, MakeIcon = RR.IsSecret, RR.L, RR.MakeBuffNumber, RR.MakeIcon
local RegisterPulse, SetBorderFX, SpellName = RR.RegisterPulse, RR.SetBorderFX, RR.SpellName
local SpellTex = RR.SpellTex

-- Defined further down; declared here so the code above them can call them.
local PlaceRiposte, UpdateWellFed

local BuildRiposte, UpdateRiposte, RiposteCast
do   -- Riposte proc block
-- ---------------------------------------------------------------------------
-- Riposte (Combat talent) can only be used for a few seconds after you parry, so
-- "Riposte is usable" is the proc. Its icon gets its own small movable spot (just above
-- the bars until you drag it), shown only while the proc is up, with blue comets and a
-- countdown of the window -- the same look as Clearcasting in Druid Resources. While
-- unlocked it stays visible so it can be dragged into place. Its size is set in the options.
-- ---------------------------------------------------------------------------
local RIPOSTE_ID = 14251
local RIPOSTE_WINDOW = 5   -- seconds Riposte stays usable after a parry

-- Only the icon grows, around the spot's centre, so resizing never moves it.
local function SizeRiposte(f)
    if not f.ripFrame then return end
    local size = RR.db.ripSize or 1
    f.ripFrame:SetSize(ICON_SIZE * size, ICON_SIZE * size)
    f.ripIcon:SetScale(size)
end
RR.SizeRiposte = SizeRiposte   -- the options slider

local function RiposteKnown()
    return ((IsPlayerSpell and IsPlayerSpell(RIPOSTE_ID)) or (IsSpellKnown and IsSpellKnown(RIPOSTE_ID))) and true or false
end
RR.RiposteKnown = RiposteKnown   -- the options hide the Riposte settings without it

-- Usable = you've just parried. Lacking the energy still counts (the parry happened).
local function RiposteUp()
    local ok, usable, noPower
    if C_Spell and C_Spell.IsSpellUsable then
        ok, usable, noPower = pcall(C_Spell.IsSpellUsable, RIPOSTE_ID)
    elseif IsUsableSpell then
        ok, usable, noPower = pcall(IsUsableSpell, RIPOSTE_ID)
    end
    if not ok or IsSecret(usable) or IsSecret(noPower) then return false end
    return (usable or noPower) and true or false
end

function BuildRiposte(f)
    local rf = CreateFrame("Frame", nil, UIParent)
    rf:SetSize(ICON_SIZE, ICON_SIZE)
    rf:SetMovable(true)
    rf:SetClampedToScreen(true)
    rf:EnableMouse(false)   -- only interactive while unlocked
    rf:RegisterForDrag("LeftButton")
    rf:SetScript("OnDragStart", function(self) self:StartMoving() end)
    rf:SetScript("OnDragStop", function(self)
        self:StopMovingOrSizing()
        local p, _, rp, x, y = self:GetPoint()
        if p then RR.db.ripPos = { point = p, relativePoint = rp or p, x = x or 0, y = y or 0 } end
    end)
    local o = MakeIcon(rf, SpellTex(RIPOSTE_ID))
    o:SetPoint("CENTER", rf, "CENTER")
    AddBorderFX(o, 0.35, 0.65, 1.0)   -- blue
    MakeBuffNumber(o)
    o:Hide()
    f.ripFrame, f.ripIcon = rf, o
    f.ripMover = RR.AddMover(rf, SpellName(RIPOSTE_ID) or "Riposte")   -- unlock mode
    SizeRiposte(f)
end

-- The game keeps Riposte "usable" for the whole window, even after you've used it. So
-- the proc counts as spent once Riposte is cast, or once its window has run out, and stays
-- spent until Riposte stops being usable (the window really over). The next parry then
-- shows it again.
function RiposteCast(f, spellID)
    local o = f.ripIcon
    if not (o and spellID == RIPOSTE_ID) then return end
    o.spent = true
    UpdateRiposte(f)
end

function UpdateRiposte(f)
    local o = f.ripIcon
    if not o then return end
    local known = RiposteKnown()
    local usable = known and RiposteUp()
    if not usable then
        o.spent = nil   -- window over: ready for the next parry
    elseif o.procOn and o.activeUntil and GetTime() > o.activeUntil + 0.5 then
        o.spent = true  -- safety: never past the window, whatever the game reports
    end
    local up = usable and not o.spent
    if up ~= (o.procOn or false) then
        o.procOn = up
        if up then o.activeUntil = GetTime() + RIPOSTE_WINDOW end
        o.shownSecs = nil
        if not up and o.buffText then o.buffText:SetText("") end
        SetBorderFX(o, up)
        o:SetScript("OnUpdate", up and ActiveOnUpdate or nil)
    end
    local preview = RR.ripPreviewUntil and GetTime() < RR.ripPreviewUntil
    local wanted = not RR.db.ripHidden and (up or (known and not RR.db.locked))
    o:SetShown(wanted or preview)
    f.ripMover:SetShown(known and not RR.db.locked and not RR.db.ripHidden)
end

-- Place the Riposte spot: where you dragged it, or (the first time, and after "Reset
-- positions") just above the bars. Draggable while unlocked.
function PlaceRiposte(f)   -- forward-declared above (lock / reset)
    local rf, db = f.ripFrame, RR.db
    if not rf then return end
    if not db.ripPos then
        local x, top = f:GetCenter(), f:GetTop()   -- both frames share the UI scale
        if x and top then
            db.ripPos = { point = "CENTER", relativePoint = "BOTTOMLEFT", x = x,
                          y = top + 8 + ICON_SIZE * (db.ripSize or 1) / 2 }
        end
    end
    local pos = db.ripPos or { point = "CENTER", relativePoint = "CENTER", x = 0, y = -100 }
    rf:ClearAllPoints()
    rf:SetPoint(pos.point, UIParent, pos.relativePoint, pos.x, pos.y)
    rf:EnableMouse(not db.locked)
    UpdateRiposte(f)
end
end   -- Riposte proc block

local BuildWellFed
do   -- Well Fed warning block
-- ---------------------------------------------------------------------------
-- Optional "WELL FED MISSING" warning at the top of the screen. Buffs can only be read
-- out of combat on this client and you can't eat in combat, so the warning hides when a
-- fight starts and the check runs again once it ends. "Dismiss" hides it until you're Well
-- Fed again (saved, so it survives a reload); the next time the buff is gone, it warns again.
-- ---------------------------------------------------------------------------
-- Food buffs: most are called "Well Fed" (matched by the game's own name and icon); a
-- few foods give a differently named buff, matched by spell ID.
local WELL_FED_ID = 19705
local WF_CONFIRM = 5   -- seconds the buff must stay missing before warning, so one bad read can't
local FOOD_BUFF_IDS = {
    [19705] = true, [19706] = true, [19708] = true, [19709] = true, [19710] = true,
    [19711] = true, [24799] = true, [24870] = true, [25694] = true,
    [18192] = true,   -- Grilled Squid (Agility)
    [18193] = true,   -- Spirit
    [18194] = true,   -- Nightfin Soup (mana regeneration)
    [18222] = true,   -- Poached Sunscale Salmon (health regeneration)
    [22730] = true,   -- Runn Tum Tuber Surprise (Intellect)
    [25661] = true,   -- Dirge's Kickin' Chimaerok Chops (Stamina)
}

-- One of the player's buffs: name, icon, spell ID (nil when there are no more).
local function BuffAt(i)
    if C_UnitAuras and C_UnitAuras.GetAuraDataByIndex then
        local a = C_UnitAuras.GetAuraDataByIndex("player", i, "HELPFUL")
        if a then return a.name, a.icon, a.spellId end
        return nil
    end
    if UnitAura then
        local name, icon, _, _, _, _, _, _, _, spellId = UnitAura("player", i, "HELPFUL")
        return name, icon, spellId
    end
end

-- true / false, or nil when it can't be told right now (in combat, or the food buff
-- could be one of the buffs whose details are hidden). A buff with hidden details is
-- skipped, not a reason to give up: a readable Well Fed further down still counts.
local function HasWellFed()
    if InCombatLockdown() or UnitAffectingCombat("player") then return nil end
    local wfName, wfIcon = SpellName(WELL_FED_ID), SpellTex(WELL_FED_ID)
    local unsure = false
    for i = 1, 40 do
        local ok, name, icon, spellId = pcall(BuffAt, i)
        if not ok then return nil end
        if not IsSecret(name) and name == nil then             -- no more buffs
            -- In instances the list can come back empty, which says nothing about the buff.
            if i == 1 and IsInInstance() then return nil end
            break
        end
        -- Check whichever details are readable; any that aren't leave us unsure.
        if not IsSecret(spellId) and spellId and FOOD_BUFF_IDS[spellId] then return true end
        if not IsSecret(name) and wfName and name == wfName then return true end
        if not IsSecret(icon) and wfIcon and icon == wfIcon then return true end
        if IsSecret(name) or IsSecret(icon) or IsSecret(spellId) then unsure = true end
    end
    if unsure then return nil end
    return false
end

-- Where the warning sits: where you dragged it, or near the top of the screen.
function RR.PlaceWellFed(f)
    local w, pos = f.wellFed, RR.db.wellFedPos
    if not w then return end
    w:ClearAllPoints()
    if pos then
        w:SetPoint(pos.point, UIParent, pos.relativePoint, pos.x, pos.y)
    else
        w:SetPoint("TOP", UIParent, "TOP", 0, -150)
    end
end

function BuildWellFed(f)
    local w = CreateFrame("Frame", nil, UIParent)
    w:SetFrameStrata("HIGH")
    -- Draggable while unlocked (it's shown then, so it can be put where you want it).
    w:SetMovable(true)
    w:SetClampedToScreen(true)
    w:EnableMouse(false)
    w:RegisterForDrag("LeftButton")
    w:SetScript("OnDragStart", function(self) self:StartMoving() end)
    w:SetScript("OnDragStop", function(self)
        self:StopMovingOrSizing()
        local p, _, rp, x, y = self:GetPoint()
        if p then RR.db.wellFedPos = { point = p, relativePoint = rp or p, x = x or 0, y = y or 0 } end
    end)
    w.text = w:CreateFontString(nil, "OVERLAY")
    w.text:SetFont("Fonts\\FRIZQT__.TTF", 26, "THICKOUTLINE")
    w.text:SetPoint("TOP", w, "TOP", 0, 0)
    w.text:SetTextColor(1, 0.45, 0.1)
    w.text:SetText(L.wellFedMissing)
    w:SetSize(math.max(220, (w.text:GetStringWidth() or 0) + 24), 58)   -- snug, so the unlock box fits it
    RegisterPulse(w.text, 0.55, 1)   -- gentle pulse, in sync with the other effects
    local b = CreateFrame("Button", nil, w, "UIPanelButtonTemplate")
    b:SetSize(90, 20)
    b:SetPoint("TOP", w.text, "BOTTOM", 0, -6)
    b:SetText(L.dismiss)
    b:SetScript("OnClick", function()
        RR.db.wellFedDismissed = true
        w:Hide()
    end)
    w.dismiss = b
    w.mover = RR.AddMover(w, SpellName(WELL_FED_ID) or "Well Fed")
    w:Hide()
    f.wellFed = w
    RR.PlaceWellFed(f)
end

-- Is this spell one that gives a food buff ("Well Fed" by name, or a known food buff)?
local function IsFoodBuff(spellID)
    if FOOD_BUFF_IDS[spellID] then return true end
    local name, wfName = SpellName(spellID), SpellName(WELL_FED_ID)
    return (name and wfName and name == wfName) and true or false
end

-- `castID` (optional): a spell you just cast. Buffs can't be read in combat, but casts
-- can, so getting a food buff mid-fight clears the warning straight away instead of
-- only when the fight ends.
function UpdateWellFed(f, castID)   -- forward-declared above (the options checkbox uses it)
    local w = f.wellFed
    if not w then return end
    local db = RR.db
    if not db.wellFedWarn then w:Hide() return end
    -- Unlocked: shown (without its button) so it can be dragged into place.
    w:EnableMouse(not db.locked)
    w.mover:SetShown(not db.locked)
    w.dismiss:SetShown(db.locked and true or false)
    if not db.locked then w:Show() return end
    local has
    if castID then
        if not IsFoodBuff(castID) then return end   -- some other spell: nothing to do
        has = true
    else
        has = HasWellFed()
    end
    if has == nil then w.missingSince = nil return end   -- can't tell right now: keep the current state
    if has then
        w.missingSince = nil
        db.wellFedDismissed = nil   -- fed again: the next drop warns again
    else
        local now = GetTime()
        w.missingSince = w.missingSince or now
        if not w:IsShown() and now - w.missingSince < WF_CONFIRM then return end
    end
    w:SetShown(not has and not db.wellFedDismissed and not UnitIsDeadOrGhost("player"))
end
end   -- Well Fed warning block

-- ---------------------------------------------------------------------------
-- Counts what Pick Pocket earns: the coins (your money going up while its loot window is
-- open) and the vendor value of the items you take from it. Session totals live in memory,
-- all-time totals are saved per character. /rr pickpocket shows them.
-- ---------------------------------------------------------------------------
do   -- Pick Pocket earnings block
local PICK_POCKET_ID = 921
local session = { money = 0, items = 0, pockets = 0 }
local pendingUntil, watchUntil, active, lastMoney = 0, 0, false, nil
local slots = {}   -- loot slot -> { link, qty } for the pickpocket window that's open

local function Saved()
    local db = RogueResourcesDB   -- the account-wide table (see the login handler)
    if not db then return nil end
    if type(db.pickpocket) ~= "table" then db.pickpocket = {} end
    local key = (UnitName("player") or "?") .. "-" .. (GetRealmName() or "?")
    local t = db.pickpocket[key]
    if type(t) ~= "table" then
        t = { money = 0, items = 0, pockets = 0 }
        db.pickpocket[key] = t
    end
    return t
end

local function Add(field, n)
    if not n or n <= 0 then return end
    session[field] = session[field] + n
    local t = Saved()
    if t then t[field] = (t[field] or 0) + n end
end

local function Money()
    local m = GetMoney and GetMoney()
    if m == nil or IsSecret(m) then return nil end
    return m
end

local function SellPrice(link)
    local price
    if C_Item and C_Item.GetItemInfo then
        price = select(11, C_Item.GetItemInfo(link))
    elseif GetItemInfo then
        price = select(11, GetItemInfo(link))
    end
    if price == nil or IsSecret(price) then return 0 end
    return price
end

local function IsPickPocket(id)
    if IsSecret(id) then return false end
    if id == PICK_POCKET_ID then return true end
    local name = SpellName(PICK_POCKET_ID)
    return name ~= nil and SpellName(id) == name
end

local function OpenWindow()
    if active or GetTime() > pendingUntil then return end   -- not a pickpocket's loot
    pendingUntil, active = 0, true
    lastMoney = Money()
    Add("pockets", 1)
    wipe(slots)
    for i = 1, (GetNumLootItems and GetNumLootItems() or 0) do
        if LootSlotHasItem and LootSlotHasItem(i) then
            local link = GetLootSlotLink and GetLootSlotLink(i)
            local _, _, qty = GetLootSlotInfo(i)
            if link and not IsSecret(link) then
                slots[i] = { link = link, qty = (not IsSecret(qty) and tonumber(qty)) or 1 }
            end
        end
    end
end

local w = CreateFrame("Frame")
-- Started from the login handler, so it only ever listens on a rogue.
function RR.StartPickpocket()
    w:RegisterUnitEvent("UNIT_SPELLCAST_SUCCEEDED", "player")
    for _, e in ipairs({ "LOOT_READY", "LOOT_OPENED", "LOOT_SLOT_CLEARED", "LOOT_CLOSED", "PLAYER_MONEY" }) do
        pcall(w.RegisterEvent, w, e)
    end
end
w:SetScript("OnEvent", function(_, event, a1, _, a3)
    if event == "UNIT_SPELLCAST_SUCCEEDED" then
        if IsPickPocket(a3) then pendingUntil = GetTime() + 2 end
    elseif event == "LOOT_READY" or event == "LOOT_OPENED" then
        OpenWindow()
    elseif event == "LOOT_SLOT_CLEARED" then
        local slot = active and slots[a1]
        if slot then
            Add("items", SellPrice(slot.link) * slot.qty)
            slots[a1] = nil
        end
    elseif event == "PLAYER_MONEY" then
        -- The coins can land just after the window closes, hence the short grace period.
        if not (active or GetTime() < watchUntil) then return end
        local m = Money()
        if m and lastMoney and m > lastMoney then Add("money", m - lastMoney) end
        lastMoney = m
    elseif event == "LOOT_CLOSED" then
        if active then
            active, watchUntil = false, GetTime() + 1
            wipe(slots)
        end
    end
end)

local function Coins(c)
    c = math.floor(c or 0)
    if GetCoinTextureString then return GetCoinTextureString(c) end
    local g, sv, cp = math.floor(c / 10000), math.floor(c / 100) % 100, c % 100
    if g > 0 then return ("%dg %02ds %02dc"):format(g, sv, cp) end
    if sv > 0 then return ("%ds %02dc"):format(sv, cp) end
    return cp .. "c"
end

local function Line(label, t)
    local money, items = t.money or 0, t.items or 0
    return ("%s: |cffffffff%s|r from %d pockets (coins %s, items %s)"):format(
        label, Coins(money + items), t.pockets or 0, Coins(money), Coins(items))
end

function RR.PickpocketReport(reset)
    local t = Saved()
    if not t then return end
    if reset then
        t.money, t.items, t.pockets = 0, 0, 0
        session.money, session.items, session.pockets = 0, 0, 0
        print("|cff00ff88RogueResources:|r Pick Pocket earnings reset for this character.")
        return
    end
    print("|cff00ff88RogueResources:|r Pick Pocket earnings (items at vendor price)")
    print("  " .. Line("This session", session))
    print("  " .. Line("All time", t))
end
end   -- Pick Pocket earnings block

-- For the files loaded after this one.
RR.BuildRiposte, RR.BuildWellFed, RR.PlaceRiposte = BuildRiposte, BuildWellFed, PlaceRiposte
RR.RiposteCast, RR.UpdateRiposte, RR.UpdateWellFed = RiposteCast, UpdateRiposte, UpdateWellFed
