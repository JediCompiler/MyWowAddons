-- Poisons.lua
-- Copyright (c) 2026 Konchius. All rights reserved. See LICENSE.
-- Weapon poisons and stones: the two weapon buttons, their timers and click-to-apply.
local addonName, RR = ...   -- private namespace shared across the addon's files

-- From the files loaded before this one.
local ICON_GAP, ICON_SIZE, IsSecret, L = RR.ICON_GAP, RR.ICON_SIZE, RR.IsSecret, RR.L
local RegisterPulse = RR.RegisterPulse

-- Defined further down; declared here so the code above them can call them.
local ApplyPoisonPosition, UpdatePoisons

-- Poisons and stones apply as temporary WEAPON ENCHANTS, not auras, and a weapon can hold
-- one of each.
local MAINHAND_SLOT, OFFHAND_SLOT = 16, 17
local FALLBACK_WEAPON_TEX = "Interface\\Icons\\INV_Sword_04"

local function HasWeapon(slot) return GetInventoryItemID and GetInventoryItemID("player", slot) ~= nil end
local function WeaponTex(slot) return GetInventoryItemTexture and GetInventoryItemTexture("player", slot) end

-- Rogues train Poisons at level 20. Before that the weapon icons stay hidden until you
-- carry something to put on a weapon (a stone, or a poison): see PoisonsAvailable below.
local POISON_MIN_LEVEL = 20
local PoisonsAvailable, CanPoison

-- Poison types by internal key + rank-1 item id + English fallback (used only for the
-- menu when a type isn't carried and can't be resolved yet).
local POISON_DEFS = {
    { key = "instant",   id = 6947,  en = "Instant Poison" },
    { key = "deadly",    id = 2892,  en = "Deadly Poison" },
    { key = "wound",     id = 10918, en = "Wound Poison" },
    { key = "mindnumb",  id = 5237,  en = "Mind-numbing Poison" },
    { key = "crippling", id = 3775,  en = "Crippling Poison" },
}

-- Every poison rank's item id -> type key. We identify poisons in bags by ID (identical
-- in every language) rather than by name, which is what makes this locale-independent.
local POISON_ID_TO_KEY = {}
do
    local ranks = {
        instant   = { 6947, 6949, 6950, 8926, 8927, 8928 },
        deadly    = { 2892, 2893, 8984, 8985, 20844, 22053, 22054 },
        wound     = { 10918, 10920, 10921, 10922 },
        mindnumb  = { 5237, 6951, 9186 },
        crippling = { 3775, 3776 },
    }
    for key, ids in pairs(ranks) do for _, id in ipairs(ids) do POISON_ID_TO_KEY[id] = key end end
end

-- Strip a trailing rank numeral (" VI") so "Sofortgift VI" -> "Sofortgift" for matching.
local function PoisonBase(name) return (name:gsub("%s+[IVXLCDM]+$", "")) end

-- What's in the bags, as item ID -> name. Scanned once and reused by the poison and stone
-- lookups until the bags change (RR.bagsDirty, set on BAG_UPDATE_DELAYED), instead of
-- walking every bag slot on every poison check.
RR.bagsDirty = true
-- An item whose details the game hasn't loaded yet (common right after logging in on a
-- fresh install) comes back with an EMPTY name. Such a name is never used: the item is
-- asked for, and the bags are scanned again until every poison and stone has its name
-- (GET_ITEM_INFO_RECEIVED also triggers a rescan).
local function Named(s) return (s ~= nil and s ~= "") and s or nil end
function RR.BagItems()
    if not RR.bagsDirty and RR.bagItems then return RR.bagItems end
    local items, incomplete = {}, false
    for bag = 0, 4 do
        local slots = (C_Container and C_Container.GetContainerNumSlots and C_Container.GetContainerNumSlots(bag))
            or (GetContainerNumSlots and GetContainerNumSlots(bag)) or 0
        for s = 1, slots do
            local id, name
            if C_Container and C_Container.GetContainerItemInfo then
                local info = C_Container.GetContainerItemInfo(bag, s)
                if info then
                    id = info.itemID
                    name = Named(info.itemName) or Named(info.hyperlink and info.hyperlink:match("%[(.-)%]"))
                end
            end
            if not name and GetContainerItemLink then
                local link = GetContainerItemLink(bag, s)
                name = Named(link and link:match("%[(.-)%]"))
                id = id or (link and tonumber(link:match("item:(%d+)")))
            end
            if id and not name then
                name = Named(C_Item and C_Item.GetItemNameByID and C_Item.GetItemNameByID(id))
                    or Named(GetItemInfo and GetItemInfo(id))
                if not name and (POISON_ID_TO_KEY[id] or (RR.stoneIDs and RR.stoneIDs[id])) then
                    incomplete = true
                    if C_Item and C_Item.RequestLoadItemDataByID then C_Item.RequestLoadItemDataByID(id) end
                end
            end
            if id and name then items[id] = name end
        end
    end
    RR.bagItems, RR.bagsDirty = items, incomplete   -- a missing name: look again next time
    return items
end

-- Whether the weapon icons have anything to do: at level 20 always, earlier only with a
-- stone or poison in the bags.
function PoisonsAvailable()
    if (UnitLevel and UnitLevel("player") or 0) >= POISON_MIN_LEVEL then return true end
    for id in pairs(RR.BagItems()) do
        if POISON_ID_TO_KEY[id] or (RR.stoneIDs and RR.stoneIDs[id]) then return true end
    end
    -- Something already on a weapon (a stone a friend put on, say) is worth showing too.
    local ok, hasMH, _, _, _, hasOH = pcall(GetWeaponEnchantInfo)
    return (ok and (hasMH or hasOH)) and true or false
end

-- Whether a missing poison is worth a warning: not before level 20, unless you're
-- already carrying poison.
function CanPoison()
    if (UnitLevel and UnitLevel("player") or 0) >= POISON_MIN_LEVEL then return true end
    for id in pairs(RR.BagItems()) do
        if POISON_ID_TO_KEY[id] then return true end
    end
    return false
end

local poisonName = {}   -- key -> localized base name
local function RefreshPoisonNames()
    wipe(poisonName)
    -- Primary source: read localized names straight off the poison items you carry.
    for id, nm in pairs(RR.BagItems()) do
        local key = POISON_ID_TO_KEY[id]
        if key then poisonName[key] = PoisonBase(nm) end
    end
    -- Fallback (menu display for types you aren't carrying): resolve rank 1 by id.
    for _, d in ipairs(POISON_DEFS) do
        if not poisonName[d.key] then
            local n = Named(GetItemInfo and GetItemInfo(d.id))
            poisonName[d.key] = n and PoisonBase(n) or d.en
            if not n and C_Item and C_Item.RequestLoadItemDataByID then C_Item.RequestLoadItemDataByID(d.id) end
        end
    end
end
RefreshPoisonNames()

-- Find a poison in the bags for the /use macro, identified by item id (locale-free). With
-- a type key it returns that type's highest-rank item name; with none, any poison.
local function FindBagPoison(typeKey)
    local bestName, bestID
    for id, name in pairs(RR.BagItems()) do
        local key = POISON_ID_TO_KEY[id]
        if key and (not typeKey or key == typeKey) and id > (bestID or -1) then
            bestName, bestID = name, id
        end
    end
    return bestName
end

-- Weapon stones. Blunt weapons take weightstones, everything else sharpening stones. Each
-- list runs weakest to strongest.
do
    local STONES = {
        sharp  = { 2862, 2863, 2871, 7964, 12404, 18262 },
        weight = { 3239, 3240, 3241, 7965, 12643 },
    }
    local BLUNT = { [4] = true, [5] = true, [10] = true, [13] = true }   -- maces, staves, fist weapons
    RR.stoneIDs = {}
    for _, ids in pairs(STONES) do for _, id in ipairs(ids) do RR.stoneIDs[id] = true end end
    RR.stoneIcon = {
        sharp  = "Interface\\Icons\\INV_Stone_SharpeningStone_01",
        weight = "Interface\\Icons\\INV_Stone_WeightStone_01",
    }

    function RR.StoneGroup(slot)
        local id = GetInventoryItemID and GetInventoryItemID("player", slot)
        local classID, subID, _
        if id and C_Item and C_Item.GetItemInfoInstant then
            _, _, _, _, _, classID, subID = C_Item.GetItemInfoInstant(id)
        end
        return (classID == 2 and BLUNT[subID]) and "weight" or "sharp"
    end

    -- The stones in your bags that fit this weapon, strongest first.
    function RR.BagStones(slot)
        local carried = RR.BagItems()
        local list, ids = {}, STONES[RR.StoneGroup(slot)]
        for i = #ids, 1, -1 do
            local name = carried[ids[i]]
            if name then list[#list + 1] = { id = ids[i], name = name } end
        end
        return list
    end
end

-- Scan a weapon's tooltip for its temporary enchants. Returns the poison line and the
-- other enchant's line (a stone or oil): green, with a time in brackets, and no colon,
-- which rules out green "Use:" and "Equip:" lines.
local function WeaponEnchantText(slot)
    local poison, other
    if C_TooltipInfo and C_TooltipInfo.GetInventoryItem then
        local data = C_TooltipInfo.GetInventoryItem("player", slot)
        if data and data.lines then
            for _, line in ipairs(data.lines) do
                local t = line.leftText
                if t then
                    local isPoison = false
                    for _, d in ipairs(POISON_DEFS) do
                        local bn = poisonName[d.key]
                        if bn and t:find(bn, 1, true) then isPoison = true break end
                    end
                    local c = line.leftColor
                    if isPoison then
                        poison = poison or t
                    elseif not other and c and c.g > 0.9 and c.r < 0.1 and t:find("%(%s*%d")
                        and not t:find(":", 1, true) and not t:find("\239\188\154", 1, true) then
                        other = t
                    end
                end
            end
        end
    end
    return poison, other
end

local function PoisonKey(b) return (b.slot == MAINHAND_SLOT) and "mh" or "oh" end

-- The half of a click that applies. The game's secure buttons act on the press when "cast
-- action keybinds on key down" is on, and on the release when it's off; a button that
-- listens to the wrong half never fires. Only that half is registered: listening to both
-- would apply twice on a client whose buttons don't check the setting.
local function ClickHalf()
    local down = true
    if GetCVarBool then
        local ok, v = pcall(GetCVarBool, "ActionButtonUseKeyDown")
        if ok and v ~= nil and not RR.IsSecret(v) then down = v and true or false end
    end
    return down and "AnyDown" or "AnyUp"
end

-- (Re)arm a weapon button's apply macro. Left-click applies what the weapon needs most: a
-- missing or wrong poison, then a missing stone, then whichever runs out first. Shift +
-- left-click always applies the stone. Only armed while LOCKED (so an unlocked click just
-- repositions, never applies) and out of combat (secure attrs are locked in combat). Uses
-- the per-weapon choices, or any poison and the best fitting stone if unset.
local function ArmPoisonButton(b)
    if InCombatLockdown and InCombatLockdown() then return end
    local half = ClickHalf()
    if b.clickHalf ~= half then   -- the setting changed since the button was made
        b.clickHalf = half
        b:RegisterForClicks(half)
    end
    RR.db.poisonChoice = RR.db.poisonChoice or {}
    RR.db.stoneChoice = RR.db.stoneChoice or {}
    local key = PoisonKey(b)
    local poison, stone
    if RR.db.locked then
        poison = FindBagPoison(RR.db.poisonChoice[key])   -- stable key like "instant"
        local list = RR.BagStones(b.slot)
        stone = list[1] and list[1].name
        for _, s in ipairs(list) do
            if s.id == RR.db.stoneChoice[key] then stone = s.name end
        end
    end
    local macro
    if poison and stone then
        local tip, stoneTip = b.tip, b.stoneTip   -- read by the last UpdatePoisons
        local chosen = poisonName[RR.db.poisonChoice[key]]
        local item = poison
        if tip and not (chosen and not tip:find(chosen, 1, true)) then
            local function Secs(t)
                local n, isMin = RR.EnchantTime(t)
                return n and (isMin and n * 60 or n) or 0
            end
            if not stoneTip or Secs(stoneTip) < Secs(tip) then item = stone end
        end
        macro = "/use [mod:shift] " .. stone .. "; " .. item .. "\n/use " .. b.slot
    elseif stone then
        macro = "/use " .. stone .. "\n/use " .. b.slot
    elseif poison then
        macro = "/use [nomod:shift] " .. poison .. "\n/use [nomod:shift] " .. b.slot
    end
    if macro == b.armed then return end   -- unchanged: leave the secure button alone
    b.armed = macro
    -- "*type1": a left click with ANY modifier held. A plain "type1" only counts when no
    -- modifier is held, so Shift + left-click did nothing; the macro itself tells Shift apart.
    if macro then
        b:SetAttribute("*type1", "macro")
        b:SetAttribute("*macrotext1", macro)
    else
        b:SetAttribute("*type1", nil)
        b:SetAttribute("*macrotext1", nil)
    end
end

-- Right-click a weapon button to choose which poison it applies. Saved per weapon by a
-- stable key; the menu shows the client's localized poison names.
local function OpenPoisonMenu(b)
    RR.db.poisonChoice = RR.db.poisonChoice or {}
    RR.db.stoneChoice = RR.db.stoneChoice or {}
    local key = PoisonKey(b)
    local label = (key == "mh") and L.mhPoison or L.ohPoison
    if MenuUtil and MenuUtil.CreateContextMenu then
        local menu = MenuUtil.CreateContextMenu(b, function(_, root)
            root:CreateTitle(label)
            for _, d in ipairs(POISON_DEFS) do
                local mark = (RR.db.poisonChoice[key] == d.key) and "|cff40ff40> |r" or ""
                root:CreateButton(mark .. (poisonName[d.key] or d.en), function()
                    RR.db.poisonChoice[key] = d.key
                    ArmPoisonButton(b)
                end)
            end
            root:CreateDivider()
            root:CreateButton(L.anyPoison, function()
                RR.db.poisonChoice[key] = nil
                ArmPoisonButton(b)
            end)
            root:CreateDivider()
            root:CreateTitle(L.stoneHeader)
            for _, s in ipairs(RR.BagStones(b.slot)) do
                local mark = (RR.db.stoneChoice[key] == s.id) and "|cff40ff40> |r" or ""
                root:CreateButton(mark .. s.name, function()
                    RR.db.stoneChoice[key] = s.id
                    ArmPoisonButton(b)
                end)
            end
            root:CreateButton(L.anyStone, function()
                RR.db.stoneChoice[key] = nil
                ArmPoisonButton(b)
            end)
        end)
        -- A context menu opens at the cursor; pin it just below the weapon icon instead,
        -- so it always appears in the same place.
        if menu and menu.ClearAllPoints then
            pcall(function()
                menu:ClearAllPoints()
                menu:SetPoint("TOPLEFT", b, "BOTTOMLEFT", 0, -4)
            end)
        end
    else   -- fallback: cycle through the types
        local cur, idx = RR.db.poisonChoice[key], 0
        for i, d in ipairs(POISON_DEFS) do if d.key == cur then idx = i break end end
        local nextDef = POISON_DEFS[(idx % #POISON_DEFS) + 1]
        RR.db.poisonChoice[key] = nextDef.key
        ArmPoisonButton(b)
        print("|cff00ff88RogueResources:|r " .. label .. ": " .. (poisonName[nextDef.key] or nextDef.en))
    end
end

-- A SEPARATE, independently movable pair of weapon buttons for poisons. Each shows the
-- equipped weapon's icon, red-pulses when that weapon is unpoisoned, and (via a secure
-- button) one-click applies a poison from your bags to that weapon.
local function BuildPoisonFrame(f)
    local pf = CreateFrame("Frame", nil, UIParent)
    pf:SetSize(ICON_SIZE * 2 + ICON_GAP, ICON_SIZE)
    pf:SetMovable(true)
    pf:SetClampedToScreen(true)

    -- A poison running out sends no reliable event, so normally it's caught by the 2s
    -- poll (up to 2s late). In a poison's last minutes (RR.poisonFastUntil, kept alive by
    -- UpdatePoisonIcon while the tooltip reads <= 2 min or seconds) re-check every 0.25s
    -- instead, so the seconds match the game and the icon turns red right away.
    pf:SetScript("OnUpdate", function(self, elapsed)
        if not RR.poisonFastUntil or GetTime() > RR.poisonFastUntil then return end
        self._acc = (self._acc or 0) + elapsed
        if self._acc < 0.25 then return end
        self._acc = 0
        UpdatePoisons(f)
    end)

    local function MakeWeaponBtn(slot)
        local b = CreateFrame("Button", nil, pf, "SecureActionButtonTemplate")
        b:SetSize(ICON_SIZE, ICON_SIZE)
        b.clickHalf = ClickHalf()
        b:RegisterForClicks(b.clickHalf)   -- once per click: see ClickHalf
        b.slot = slot

        local border = b:CreateTexture(nil, "BACKGROUND")
        border:SetPoint("TOPLEFT", -1, 1); border:SetPoint("BOTTOMRIGHT", 1, -1)
        border:SetColorTexture(0, 0, 0, 1)
        local icon = b:CreateTexture(nil, "ARTWORK")
        icon:SetAllPoints(b); icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
        local red = b:CreateTexture(nil, "OVERLAY", nil, 4)
        red:SetAllPoints(b); red:SetColorTexture(1, 0, 0, 1); red:SetBlendMode("ADD"); red:Hide()
        RegisterPulse(red, 0.15, 0.55)   -- shared-clock pulse: MH/OH (and max-CP) stay in sync
        local mins = b:CreateFontString(nil, "OVERLAY")
        mins:SetFont("Fonts\\FRIZQT__.TTF", 11, "OUTLINE"); mins:SetPoint("BOTTOM", 0, 1)

        b.icon, b.red, b.mins = icon, red, mins

        -- Stone badge: a small stone in the top corner with its own time. Sits above the
        -- red pulse, so a stone stays readable on a weapon with no poison.
        local stoneBorder = b:CreateTexture(nil, "OVERLAY", nil, 5)
        stoneBorder:SetSize(15, 15); stoneBorder:SetPoint("TOPRIGHT", 0, 0)
        stoneBorder:SetColorTexture(0, 0, 0, 1); stoneBorder:Hide()
        local stoneIcon = b:CreateTexture(nil, "OVERLAY", nil, 6)
        stoneIcon:SetSize(13, 13); stoneIcon:SetPoint("TOPRIGHT", -1, -1)
        stoneIcon:SetTexCoord(0.08, 0.92, 0.08, 0.92); stoneIcon:Hide()
        local stoneMins = b:CreateFontString(nil, "OVERLAY")
        stoneMins:SetDrawLayer("OVERLAY", 6)
        stoneMins:SetFont("Fonts\\FRIZQT__.TTF", 10, "OUTLINE"); stoneMins:SetPoint("TOPLEFT", 1, -1)
        b.stone = { icon = stoneIcon, border = stoneBorder, mins = stoneMins }

        -- Live countdown: when b.expiry (absolute GetTime) is set, tick the label down
        -- smoothly (minutes above 60s, seconds below), so it stays in sync with the buff
        -- instead of only refreshing on the 2s poll. Throttled to ~0.1s.
        b:SetScript("OnUpdate", function(self, elapsed)
            if not self.expiry then return end
            self._acc = (self._acc or 0) + elapsed
            if self._acc < 0.1 then return end
            self._acc = 0
            local rem = self.expiry - GetTime()
            -- Timed countdown (precise API expiry) in its last minute: keep the fast
            -- re-check running until a few seconds past the expected expiry, so the red
            -- "unpoisoned" state appears as soon as the enchant actually drops.
            if rem <= 60 then
                RR.poisonFastUntil = math.max(RR.poisonFastUntil or 0, self.expiry + 4)
            end
            if rem <= 0 then
                self.expiry = nil
                self.settleUntil = GetTime() + 3   -- brief window: ignore stale expiry-time blips
                self.mins:SetText("")
            else
                self.mins:SetText(rem >= 60 and (math.ceil(rem / 60) .. "m") or (math.floor(rem) .. "s"))
                if rem <= 120 then self.mins:SetTextColor(1, 0.5, 0.2) else self.mins:SetTextColor(1, 1, 1) end
            end
        end)

        -- Hover: what's on the weapon (the game's own lines, so with time and charges)
        -- and what the clicks do.
        b:SetScript("OnEnter", function(self)
            GameTooltip:SetOwner(self, "ANCHOR_TOP")
            if slot == MAINHAND_SLOT then
                GameTooltip:SetText(INVTYPE_WEAPONMAINHAND or L.mhPoison)
            else
                GameTooltip:SetText(INVTYPE_WEAPONOFFHAND or L.ohPoison)
            end
            if self.tip then
                GameTooltip:AddLine(self.tip, 0, 1, 0)
            elseif self.noPoison and CanPoison() then
                GameTooltip:AddLine(L.tipNoPoison, 1, 0.3, 0.3)
            end
            if self.stoneTip then GameTooltip:AddLine(self.stoneTip, 0, 1, 0) end
            GameTooltip:AddLine(" ")
            if RR.db.locked then
                GameTooltip:AddLine(L.tipApply, 0.5, 0.8, 1)
                if RR.BagStones(slot)[1] then GameTooltip:AddLine(L.tipStone, 0.5, 0.8, 1) end
                GameTooltip:AddLine(L.tipChoose, 0.5, 0.8, 1)
            else
                GameTooltip:AddLine(L.tipDrag, 0.5, 0.8, 1)
            end
            GameTooltip:Show()
        end)
        b:SetScript("OnLeave", function() GameTooltip:Hide() end)

        -- Right-click opens the poison-choice menu (only one half of a click is registered).
        b:SetScript("PostClick", function(self, button)
            if button == "RightButton" then OpenPoisonMenu(self) end
        end)

        -- Left-drag the pair to move it while unlocked; left-click (armed only when
        -- locked) applies the poison.
        b:RegisterForDrag("LeftButton")
        b:SetScript("OnDragStart", function()
            if not RR.db.locked and not InCombatLockdown() then pf:StartMoving() end   -- not movable mid-fight
        end)
        b:SetScript("OnDragStop", function()
            pf:StopMovingOrSizing()
            local p, _, rp, x, y = pf:GetPoint()
            if p then RR.db.poisonPos = { point = p, relativePoint = rp or p, x = x or 0, y = y or 0 } end
        end)
        return b
    end

    local mh = MakeWeaponBtn(MAINHAND_SLOT)
    mh:SetPoint("LEFT", pf, "LEFT", 0, 0)
    local oh = MakeWeaponBtn(OFFHAND_SLOT)
    oh:SetPoint("LEFT", mh, "RIGHT", ICON_GAP, 0)

    f.poisonFrame, f.mhPoison, f.ohPoison = pf, mh, oh
    f.poisonMover = RR.AddMover(pf, L.secPoisons)   -- unlock mode
    return pf
end

function ApplyPoisonPosition(f)   -- forward-declared above (options reset button uses it)
    if not f.poisonFrame then return end   -- not built yet (loaded mid-combat)
    -- Can't be moved mid-fight: then it's placed when the fight ends.
    RR.AfterCombat("poisonPos", function()
        local pos = RR.db.poisonPos or RR.defaults.poisonPos
        f.poisonFrame:ClearAllPoints()
        f.poisonFrame:SetPoint(pos.point or "CENTER", UIParent, pos.relativePoint or "CENTER", pos.x or 0, pos.y or 0)
    end)
end

-- Format a remaining time (seconds) as "Nm" above a minute, "Ns" below it. Under two
-- minutes it's tinted orange as a low warning.
local function SetPoisonTime(o, sec)
    if sec and sec > 0 then
        -- Same rounding as the game's buff timers: minutes up, seconds down.
        if sec >= 60 then
            o.mins:SetText(math.ceil(sec / 60) .. "m")
        else
            o.mins:SetText(math.floor(sec) .. "s")
        end
        if sec <= 120 then o.mins:SetTextColor(1, 0.5, 0.2) else o.mins:SetTextColor(1, 1, 1) end
    else
        o.mins:SetText("")
    end
end

-- Set the countdown target (absolute GetTime) from a fresh remaining-seconds reading, but
-- keep it smooth and blip-proof: while a timer is already running we ignore any SHORT
-- (< 5 min) reading that isn't a clean decrease -- that covers the per-poll jitter AND the
-- stale "~60s" value the client emits right at expiry. Only a full reapplication (which
-- restores minutes of duration) restarts the timer. The per-frame OnUpdate does the ticking.
local POISON_REFRESH_MIN = 300   -- seconds; a reading at/above this is treated as a reapply
local function SetPoisonExpiry(o, cand)
    if cand < POISON_REFRESH_MIN then
        if o.expiry then
            local cur = o.expiry - GetTime()
            if cand > cur - 1 then return end          -- not a genuine tick-down: keep the timer
        elseif o.settleUntil and GetTime() < o.settleUntil then
            return                                      -- just expired: ignore stale short readings
        end
    end
    o.expiry = GetTime() + cand
    o.settleUntil = nil
    SetPoisonTime(o, cand)
end

-- The time in an enchant's tooltip line: the number, and whether it's in minutes. Read from
-- the bracket that holds it, e.g. "(45 sec)" / "(12 min)", never from the enchant's name
-- ("Mind-numbing" contains "min", "Sharpened +2" a number).
function RR.EnchantTime(tip)
    local timeText
    for inner in tip:gmatch("%(([^%)]*)%)") do
        if inner:find("%d") then timeText = inner break end
    end
    timeText = timeText or tip
    return tonumber(timeText:match("(%d+)")), timeText:find("[Mm]in") ~= nil
end

function RR.UpdateStoneBadge(o, tip, secs)
    if not o then return end
    local s = o.stone
    local shown = (tip or secs) and true or false
    s.icon:SetShown(shown); s.border:SetShown(shown)
    if not shown then s.lastSecs = nil; s.mins:SetText("") return end
    s.icon:SetTexture(RR.stoneIcon[RR.StoneGroup(o.slot)])
    if secs then                                       -- exact, from the enchant API
        s.lastSecs = nil
        SetPoisonTime(s, secs)
        if secs <= 120 then RR.poisonFastUntil = GetTime() + 3 end
        return
    end
    local n, isMin = RR.EnchantTime(tip)
    if n and not isMin then
        -- As with poisons: the tooltip's seconds round up, the buff timer's down, and a jump
        -- up is a stale blip right at expiry.
        if not (s.lastSecs and n > s.lastSecs + 1) then
            s.lastSecs = n
            s.mins:SetText(math.max(n - 1, 0) .. "s")
            s.mins:SetTextColor(1, 0.5, 0.2)
        end
        RR.poisonFastUntil = GetTime() + 3
    elseif n then
        if not (s.lastSecs and n <= 2) then            -- a small value after seconds is stale
            s.lastSecs = nil
            SetPoisonTime(s, n * 60)
        end
        if n <= 2 then RR.poisonFastUntil = GetTime() + 3 end
    else
        s.lastSecs = nil
        s.mins:SetText("")
    end
end

local function UpdatePoisonIcon(o, on, exp, tip)
    if not o then return end
    o.icon:SetTexture(WeaponTex(o.slot) or FALLBACK_WEAPON_TEX)
    if on then
        o.red:Hide()   -- the shared pulse driver only animates it while shown
        o.icon:SetVertexColor(1, 1, 1)
        if exp and not IsSecret(exp) and exp > 0 then
            o.lastSecs = nil
            SetPoisonExpiry(o, exp / 1000)            -- precise remaining from the enchant API (ms)
        elseif tip then
            local n, isMin = RR.EnchantTime(tip)
            if n and not isMin then
                -- Last minute ("N sec", or a bare number): show the tooltip's own number.
                -- It's re-read every 0.25s in this phase (the fast re-check), so it tracks
                -- the game's timer exactly. Seconds only ever count DOWN until the poison
                -- ends (a reapplication reads minutes), so a jump up is a stale blip right
                -- at expiry -- ignore it.
                if not (o.lastSecs and n > o.lastSecs + 1) then
                    o.lastSecs = n
                    o.expiry = nil
                    -- The tooltip rounds its seconds UP while the game's buff-area timer
                    -- rounds DOWN, so it reads one second high; show one less to match
                    -- the buff timer (0s in the final second, like Slice and Dice).
                    o.mins:SetText(math.max(n - 1, 0) .. "s")
                    o.mins:SetTextColor(1, 0.5, 0.2)
                end
                RR.poisonFastUntil = GetTime() + 3
            elseif n then
                -- Minutes, straight from the tooltip. Coming out of the seconds phase, a
                -- small minute value is a stale reading (a real reapplication reads many
                -- minutes); likewise during the settle window after a timed expiry.
                local stale = (o.lastSecs and n <= 2)
                    or (o.settleUntil and GetTime() < o.settleUntil and n < 5)
                if not stale then
                    o.lastSecs = nil
                    o.expiry = nil
                    SetPoisonTime(o, n * 60)
                end
                -- In the last couple of minutes, re-check fast so the switch to seconds
                -- (and everything after it) shows up right away.
                if n <= 2 then RR.poisonFastUntil = GetTime() + 3 end
            else
                o.expiry = nil
                o.mins:SetText("")
            end
        else
            o.expiry = nil
            o.mins:SetText("")
        end
    else
        o.expiry = nil
        o.settleUntil = nil
        o.lastSecs = nil
        o.icon:SetVertexColor(1, 0.35, 0.35)
        o.mins:SetText("")
        o.red:Show()
    end
end

function UpdatePoisons(f)   -- forward-declared above (the poison icons' fast re-check uses it)
    if not f.poisonFrame then return end
    -- Below level 20 (no Poisons skill) there's nothing to track: keep the frame hidden.
    -- Secure-frame Show/Hide is only allowed out of combat, so gate on that.
    local inCombat = InCombatLockdown and InCombatLockdown()
    if not PoisonsAvailable() then
        if not inCombat then f.poisonFrame:Hide() end
        return
    end
    local res = { pcall(GetWeaponEnchantInfo) }   -- ok, hasMH, mhExp, mhChg, mhID, hasOH, ohExp, ...
    -- The API reports only one enchant per weapon, so the tooltip, which lists both, says
    -- what's on it. Charges prove a poison, but no charges prove nothing: not every poison
    -- has them. The API's exact time is used only when it can't belong to the other enchant.
    local function ShowWeapon(o, slot, has, exp, chg)
        local tip, stoneTip = WeaponEnchantText(slot)
        local charged = has and not IsSecret(chg) and (chg or 0) > 0
        if charged and not tip then tip, stoneTip = stoneTip, nil end   -- a poison we couldn't name
        o.tip, o.stoneTip = tip, stoneTip   -- for ArmPoisonButton's smart click
        local stoneSecs
        if stoneTip and not tip and has and exp and not IsSecret(exp) and exp > 0 then
            stoneSecs = exp / 1000
        end
        local on = (tip ~= nil) or (has and not stoneTip)
        o.noPoison = not on                       -- for the tooltip
        if not on and not CanPoison() then
            UpdatePoisonIcon(o, true)             -- can't use poisons yet: nothing to warn about
        else
            UpdatePoisonIcon(o, on, (charged or not stoneTip) and exp or nil, tip)
        end
        RR.UpdateStoneBadge(o, stoneTip, stoneSecs)
    end
    ShowWeapon(f.mhPoison, MAINHAND_SLOT, res[1] and res[2], res[3], res[4])
    ShowWeapon(f.ohPoison, OFFHAND_SLOT, res[1] and res[6], res[7], res[8])
    -- Secure-frame changes (Show/Hide, attributes) are only allowed out of combat.
    if not inCombat then
        f.poisonFrame:SetShown(not RR.db.poisonHidden)   -- respect the user's toggle
        f.ohPoison:SetShown(HasWeapon(OFFHAND_SLOT))   -- hide OH when not dual-wielding
        ArmPoisonButton(f.mhPoison)
        ArmPoisonButton(f.ohPoison)
    end
end

-- Event-driven poison updates (charges ticking down, bag shuffles) come in bursts: run one
-- update shortly after the first instead of one per event.
function RR.QueuePoisons(f)
    if RR.poisonsQueued then return end
    RR.poisonsQueued = true
    C_Timer.After(0.2, function()
        RR.poisonsQueued = nil
        UpdatePoisons(f)
    end)
end

-- For the files loaded after this one.
RR.ApplyPoisonPosition, RR.BuildPoisonFrame = ApplyPoisonPosition, BuildPoisonFrame
RR.POISON_ID_TO_KEY = POISON_ID_TO_KEY
RR.PoisonsAvailable, RR.RefreshPoisonNames = PoisonsAvailable, RefreshPoisonNames
RR.UpdatePoisons = UpdatePoisons
