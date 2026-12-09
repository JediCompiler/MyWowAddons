-- DR.lua
-- Copyright (c) 2026 Konchius. All rights reserved. See LICENSE.
-- Diminishing returns on enemy players: how much shorter your next stun, Gouge / Sap or
-- Blind on your target will be, and when that resets.
local addonName, RR = ...   -- private namespace shared across the addon's files

-- From the files loaded before this one.
local ICON_GAP, ICON_SIZE, IsSecret, L = RR.ICON_GAP, RR.ICON_SIZE, RR.IsSecret, RR.L
local MAX_CP, MakeIcon, SpellName, SpellTex = RR.MAX_CP, RR.MakeIcon, RR.SpellName, RR.SpellTex

-- ---------------------------------------------------------------------------
-- Every crowd control you land on a player makes the next one of the same kind shorter:
-- full length, then half, then a quarter, then nothing at all, until some time has passed
-- since the last one ended. For your target, this shows where each kind stands and when
-- it's back to full.
--
-- It is worked out from your own casts:
--   * what you cast, and on whom;
--   * whether it landed -- Cheap Shot and Gouge add combo points and Kidney Shot spends
--     them, so the combo points say; for Sap and Blind, that the target avoided nothing
--     at that moment;
--   * when it ends -- its length (shortened by how diminished it was), or sooner when
--     damage breaks a Gouge, Sap or Blind.
-- It only knows about YOUR crowd control, and a trinket or dispel ending one early goes
-- unseen, so it's a good estimate rather than the game's own count.
-- ---------------------------------------------------------------------------
local RESET   = 18                 -- seconds after one ends until its kind is back to full
-- The combo points and the cast don't reach the addon at the same instant. A change this
-- many seconds BEFORE the cast still belongs to it (a gain keeps clear of the previous
-- ability's, a second earlier; nothing else spends points)...
local EARLY_GAIN, EARLY_SPEND = 0.6, 1.0
-- ...and these are the moments AFTER the cast to look for one (the last look is final).
local CHECKS  = { 0.3, 0.6, 1.0 }
local FACTOR  = { 1, 0.5, 0.25 }   -- length of the 1st, 2nd and 3rd in a row

-- The kinds (each diminishes on its own), in the order their icons are shown, and the
-- spell that stands for each while the row is being positioned.
local CATS = { "stun", "kidney", "incap", "blind" }
local PREVIEW = { stun = 1833, kidney = 408, incap = 1776, blind = 2094 }

-- Your crowd control. `dur` = full length in seconds; `breaks` = damage ends it;
-- `builder` / `finisher` = how the combo points tell that it landed.
local SPELLS = {
    { cat = "stun", ids = { 1833 }, dur = 4, builder = true },                        -- Cheap Shot
    -- Kidney Shot: a base per rank plus one second per combo point.
    { cat = "kidney", ids = { 408, 8643 }, base = { [408] = 0, [8643] = 1 }, finisher = true },
    -- Gouge, at its talented longest (an early reset is the worse mistake).
    { cat = "incap", ids = { 1776, 1777, 8629, 11285, 11286 }, dur = 5.5, builder = true, breaks = true },
    { cat = "incap", ids = { 6770, 2070, 11297 }, dur = 45, breaks = true,            -- Sap
      durs = { [6770] = 25, [2070] = 35, [11297] = 45 } },
    { cat = "blind", ids = { 2094 }, dur = 10, breaks = true },                       -- Blind
}

-- The next one's length, per stage: border / label colour and the label itself.
local STAGE_COLOR = { { 0.25, 0.90, 0.25 }, { 1.00, 0.60, 0.10 }, { 1.00, 0.15, 0.10 } }
local STAGE_TEXT  = { "50%", "25%", "0%" }

-- What the target can do to a melee attack or a spell instead of taking it.
local AVOID = { MISS = true, DODGE = true, PARRY = true, RESIST = true, IMMUNE = true,
                EVADE = true, DEFLECT = true, REFLECT = true }

-- Spells by ID, and by name so every rank (and any ID this list doesn't know) matches.
local byID, byName = {}, {}
local function IndexSpells()
    for _, e in ipairs(SPELLS) do
        for _, id in ipairs(e.ids) do
            byID[id] = e
            local name = SpellName(id)
            if name then byName[name] = e end
        end
    end
end

local function SpellEntry(spellID)
    if not spellID or IsSecret(spellID) then return nil end
    local e = byID[spellID]
    if e then return e end
    local name = SpellName(spellID)
    return name and byName[name] or nil
end

-- A unit's name as the game writes it for a cast ("Name" or "Name-Realm"); nil if hidden.
local function FullName(unit)
    local name, realm = UnitName(unit)
    if not name or IsSecret(name) then return nil end
    if realm and not IsSecret(realm) and realm ~= "" then return name, name .. "-" .. realm end
    return name, name
end

-- On while the option is ticked, and for as long as /rr drtest is.
local function Enabled() return (RR.db.drShown or RR.drTest) and true or false end

-- /rr drtest also says in chat what the tracker makes of each cast.
local function Say(...)
    if RR.drTest then print("|cff00ff88RogueResources DR:|r", ...) end
end

-- Who a unit is, for keeping its state. Enemy players go by name. nil (plus why) for
-- anything this doesn't track.
local function UnitKey(unit)
    if not (UnitExists and UnitExists(unit)) then return nil, "no " .. unit end
    local can = UnitCanAttack and UnitCanAttack("player", unit)
    if not IsSecret(can) and not can then return nil, "you can't attack it" end
    local isPlayer = UnitIsPlayer and UnitIsPlayer(unit)
    if IsSecret(isPlayer) then isPlayer = false end
    if isPlayer then
        local _, full = FullName(unit)
        if not full then return nil, "its name is hidden" end
        return "p:" .. full
    end
    if RR.drTest then   -- /rr drtest: anything you can attack counts, to try it out on mobs
        local name = FullName(unit)   -- by name: good enough for a test, and it's what a cast reports
        if name then return "m:" .. name end
        return nil, "its name is hidden"
    end
    return nil, "not a player"
end

-- The units a cast of yours can be aimed at: your target, the enemy the game picks for you
-- when you have none ("soft" target), and whoever is under the mouse.
local UNITS = { "target", "softenemy", "mouseover", "focus" }

-- Who a cast went to: the unit carrying the name the game reported for it (an opener or a
-- Sap can go to someone you never targeted). Without a name, your target. nil plus why
-- when it can't be told or isn't tracked.
local function CastTargetKey(sentName)
    if sentName then
        for _, unit in ipairs(UNITS) do
            if UnitExists and UnitExists(unit) then
                local name, full = FullName(unit)
                if name and (name == sentName or full == sentName) then return UnitKey(unit) end
            end
        end
        if RR.drTest then return "m:" .. sentName end
        return nil, "can't see who " .. sentName .. " is"
    end
    local key, why = UnitKey("target")
    if key then return key end
    local soft = UnitKey("softenemy")
    if soft then return soft end
    return nil, why
end

-- key -> { [kind] = { stage, startedAt, endsAt, resetAt, breaks, spell } }
-- `stage` counts the crowd controls in a row: 1 means the next one is half length.
local targets = {}

local function State(key, cat, now)
    local t = targets[key]
    local s = t and t[cat]
    if s and now >= s.resetAt - 0.05 then
        t[cat] = nil
        return nil
    end
    return s
end

local lastAvoid, lastImmune = 0, 0   -- when the target last avoided something / was immune

-- "0.12s after the cast" / "never", for the test-mode chat lines.
local function When(t, at)
    if not t or t <= 0 then return "never" end
    local d = t - at
    return ("%.2fs %s the cast"):format(math.abs(d), d >= 0 and "after" or "before")
end

-- Has the cast `p` landed? true / false, or nil while that can't be said yet (`final`: the
-- last look, no more waiting). Second value: how it could tell.
local function Verdict(p, final)
    local e = p.entry
    local cp = RR.ComboPoints()
    if cp ~= nil and (e.finisher or e.builder) then
        local rose, dropped, retargeted = RR.ComboTimes()
        local changed = e.finisher and dropped or rose
        local what = e.finisher and "spent" or "went up"
        if changed >= p.at - (e.finisher and EARLY_SPEND or EARLY_GAIN) then
            return true, "combo points " .. what .. " " .. When(changed, p.at)
        end
        if not final then return nil end   -- they may still be on their way
        if retargeted >= p.at - 1 then
            -- Your target changed with the cast (an opener on someone you hadn't targeted):
            -- the points on the new target say nothing about going up.
            return lastAvoid < p.at - 0.2, "new target, and it avoided nothing"
        end
        -- A finisher always spends them; a builder adds some unless you were already full.
        if e.finisher or cp < MAX_CP then
            return false, ("combo points never %s: now %d, last %s %s"):format(what, cp, what, When(changed, p.at))
        end
    end
    -- Nothing to go by but the target not avoiding it.
    return lastAvoid < p.at - 0.2, "the target avoided nothing"
end

-- The cast landed: move its kind on a stage and time it.
local function Apply(p)
    local e, key, now = p.entry, p.key, p.at
    local s = State(key, e.cat, now)
    local stage = s and s.stage or 0
    if stage >= 3 then return end   -- the target was immune to it: nothing changes
    local dur
    if e.finisher then
        dur = (e.base[p.spell] or 1) + RR.SpentComboPoints()
    else
        dur = (e.durs and e.durs[p.spell]) or e.dur
    end
    dur = dur * FACTOR[stage + 1]
    targets[key] = targets[key] or {}
    targets[key][e.cat] = { stage = stage + 1, startedAt = now, endsAt = now + dur,
                            resetAt = now + dur + RESET, breaks = e.breaks, spell = p.spell }
end

-- The game said "immune". That's diminishing returns only if the target was one step away
-- from it by our count (someone else's crowd control got there first); otherwise it's a
-- bubble or the like and says nothing.
local function MarkImmune(p)
    local s = State(p.key, p.entry.cat, p.at)
    if s and s.stage == 2 then
        s.stage, s.spell = 3, p.spell
    end
end

-- Look at a cast again: once it's clear whether it landed, count it (or not) and say so.
local function Settle(f, p, final)
    if p.done then return end
    local spell = SpellName(p.spell) or p.spell
    if lastImmune >= p.at - 0.2 then
        p.done = true
        MarkImmune(p)
        Say(spell, "the target was immune")
    else
        local landed, how = Verdict(p, final)
        if landed == nil then return end   -- not clear yet: the next look decides
        p.done = true
        if landed then Apply(p) end
        local s = State(p.key, p.entry.cat, GetTime())
        Say(spell, landed and "landed" or "did not land", "(" .. how .. ");",
            s and ("the next one lasts " .. STAGE_TEXT[s.stage]) or "nothing counted")
    end
    RR.UpdateDR(f)
end

function RR.PlaceDR(f)
    local df = f.drFrame
    if not df then return end
    local pos = RR.db.drPos or RR.defaults.drPos
    df:ClearAllPoints()
    df:SetPoint(pos.point or "CENTER", UIParent, pos.relativePoint or "CENTER", pos.x or 0, pos.y or 0)
end

-- Show the current target's diminishing returns: one icon per kind that isn't at full,
-- packed from the left. While unlocked every kind shows as a grey placeholder, so the row
-- can be seen and dragged.
function RR.UpdateDR(f)
    local df = f and f.drFrame
    if not df then return end
    local db = RR.db
    local on = Enabled()
    local unlocked = on and not db.locked
    df:EnableMouse(unlocked)
    df.mover:SetShown(unlocked)
    df:SetShown(on)
    if not on then return end
    local now = GetTime()
    local key = UnitKey("target") or UnitKey("softenemy")   -- no target: the one the game would pick
    local x = 0
    for _, cat in ipairs(CATS) do
        local o = df.icons[cat]
        local s = key and State(key, cat, now)
        if s then
            local c = STAGE_COLOR[s.stage]
            o.icon:SetTexture(SpellTex(s.spell) or SpellTex(PREVIEW[cat]))
            o.icon:SetDesaturated(false)
            o.border:SetColorTexture(c[1], c[2], c[3], 1)
            o.stage:SetText(STAGE_TEXT[s.stage])
            o.stage:SetTextColor(c[1], c[2], c[3])
            -- The swipe runs from the cast to the reset; restarted only when that changes.
            if o.shownStart ~= s.startedAt or o.shownReset ~= s.resetAt then
                o.shownStart, o.shownReset = s.startedAt, s.resetAt
                o.cd:SetCooldown(s.startedAt, s.resetAt - s.startedAt)
            end
        else
            o.shownStart, o.shownReset = nil, nil
            if unlocked then
                o.icon:SetTexture(SpellTex(PREVIEW[cat]))
                o.icon:SetDesaturated(true)
                o.border:SetColorTexture(0, 0, 0, 1)
                o.stage:SetText("")
                if o.cd.Clear then o.cd:Clear() end
            end
        end
        if s or unlocked then
            o:ClearAllPoints()
            o:SetPoint("LEFT", df, "LEFT", x, 0)
            o:Show()
            x = x + ICON_SIZE + ICON_GAP
        else
            o:Hide()
        end
    end
end

-- Every couple of seconds: forget what has reset, and refresh the icons.
function RR.TickDR(f)
    local now = GetTime()
    for key, t in pairs(targets) do
        for cat, s in pairs(t) do
            if now >= s.resetAt then t[cat] = nil end
        end
        if next(t) == nil then targets[key] = nil end
    end
    RR.UpdateDR(f)
end

function RR.BuildDR(f)
    local df = CreateFrame("Frame", nil, UIParent)
    df:SetSize(#CATS * ICON_SIZE + (#CATS - 1) * ICON_GAP, ICON_SIZE)
    df:SetMovable(true)
    df:SetClampedToScreen(true)
    df:EnableMouse(false)   -- only interactive while unlocked
    df:RegisterForDrag("LeftButton")
    df:SetScript("OnDragStart", function(self) self:StartMoving() end)
    df:SetScript("OnDragStop", function(self)
        self:StopMovingOrSizing()
        local p, _, rp, x, y = self:GetPoint()
        if p then RR.db.drPos = { point = p, relativePoint = rp or p, x = x or 0, y = y or 0 } end
    end)
    df.icons = {}
    for _, cat in ipairs(CATS) do
        local o = MakeIcon(df, SpellTex(PREVIEW[cat]))
        -- A thicker frame round the icon, coloured by how diminished the next one is.
        o.border:ClearAllPoints()
        o.border:SetPoint("TOPLEFT", o, "TOPLEFT", -2, 2)
        o.border:SetPoint("BOTTOMRIGHT", o, "BOTTOMRIGHT", 2, -2)
        -- "50%" / "25%" / "0%" along the bottom, above the swipe.
        local tf = CreateFrame("Frame", nil, o)
        tf:SetAllPoints(o)
        tf:SetFrameLevel(o.cd:GetFrameLevel() + 2)
        o.stage = tf:CreateFontString(nil, "OVERLAY")
        o.stage:SetFont("Fonts\\FRIZQT__.TTF", 10, "OUTLINE")
        o.stage:SetPoint("BOTTOM", o, "BOTTOM", 0, 1)
        o.cd:SetScript("OnCooldownDone", function() RR.UpdateDR(f) end)   -- its reset
        o:Hide()
        df.icons[cat] = o
    end
    df.mover = RR.AddMover(df, L.secDR)   -- unlock mode
    f.drFrame = df
    RR.PlaceDR(f)
    RR.UpdateDR(f)
end

-- Started from the login handler (rogues only).
function RR.StartDR(f)
    IndexSpells()
    local sent = { at = 0 }   -- what the game said the last cast was aimed at
    local w = CreateFrame("Frame")
    w:RegisterUnitEvent("UNIT_SPELLCAST_SENT", "player")
    w:RegisterUnitEvent("UNIT_SPELLCAST_SUCCEEDED", "player")
    pcall(w.RegisterUnitEvent, w, "UNIT_COMBAT", "target")
    w:RegisterEvent("PLAYER_TARGET_CHANGED")
    w:SetScript("OnEvent", function(_, event, _, a2, a3, a4)
        if event == "PLAYER_TARGET_CHANGED" then
            RR.UpdateDR(f)
            return
        end
        if not Enabled() then return end
        if event == "UNIT_SPELLCAST_SENT" then
            -- (unit, target name, castGUID, spellID). Who it's aimed at is looked up right
            -- away, while that unit is still your target / under the mouse.
            if SpellEntry(a4) then
                sent.spell, sent.at = a4, GetTime()
                sent.name = (type(a2) == "string" and not IsSecret(a2) and a2 ~= "") and a2 or nil
                sent.key, sent.why = CastTargetKey(sent.name)
            end
        elseif event == "UNIT_SPELLCAST_SUCCEEDED" then
            -- (unit, castGUID, spellID)
            local e = SpellEntry(a3)
            if not e then return end
            local now = GetTime()
            local key, why
            if sent.spell == a3 and now - sent.at < 1.5 then
                key, why = sent.key, sent.why
                -- Not found when it was sent: an opener may have made it your target since.
                if not key then key, why = CastTargetKey(sent.name) end
            else
                key, why = CastTargetKey(nil)
            end
            local spell = SpellName(a3) or a3
            if not key then
                Say(spell, "ignored:", why)
                return
            end
            local p = { entry = e, spell = a3, key = key, at = now }
            for i, delay in ipairs(CHECKS) do
                C_Timer.After(delay, function() Settle(f, p, i == #CHECKS) end)
            end
        else   -- UNIT_COMBAT on your target: (unit, action, ...)
            if type(a2) ~= "string" or IsSecret(a2) then return end
            local now = GetTime()
            if AVOID[a2] then
                lastAvoid = now
                if a2 == "IMMUNE" then lastImmune = now end
            elseif a2 == "WOUND" then
                -- Your target took damage: a Gouge, Sap or Blind on it is over, and its
                -- reset starts counting from now.
                local key = UnitKey("target")
                local t = key and targets[key]
                if not t then return end
                local changed = false
                for _, s in pairs(t) do
                    if s.breaks and now < s.endsAt then
                        s.endsAt, s.resetAt = now, now + RESET
                        changed = true
                    end
                end
                if changed then RR.UpdateDR(f) end
            end
        end
    end)
end
