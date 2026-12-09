-- Core.lua
-- Copyright (c) 2026 Konchius. All rights reserved. See LICENSE.
-- Shared basics: game API helpers, saved settings, the icon widget and its effects,
-- and the cooldown layout.
local addonName, RR = ...   -- private namespace shared across the addon's files

-- ---------------------------------------------------------------------------
-- Resource reads, tolerant of the client's API surface.
--
-- This is an Anniversary client running on the modern ("retail") engine, so it
-- can expose BOTH the classic and the retail resource APIs at once, and they can
-- briefly disagree during a combo-point spend. Each getter below prefers the API
-- that actually returns data on this client, mirroring the dual-API style the
-- ShadowRotation addon uses for spell lookups.
-- ---------------------------------------------------------------------------

-- Enum.PowerType may not exist on older API surfaces; fall back to the numeric
-- constants (Energy = 3, ComboPoints = 4) that those clients expect.
local POWER_ENERGY = (Enum and Enum.PowerType and Enum.PowerType.Energy) or 3
local POWER_COMBO  = (Enum and Enum.PowerType and Enum.PowerType.ComboPoints) or 4

local function IsSecret(v) return issecretvalue and issecretvalue(v) end

-- Energy and its maximum, for the bar and its number. Only plain values are tidied up; a
-- hidden ("secret") one is handed on untouched, so this keeps working if the client ever
-- hides energy from addons the way it hides health.
local function GetEnergy()
    local cur = UnitPower("player", POWER_ENERGY)
    local max = UnitPowerMax("player", POWER_ENERGY)
    if not IsSecret(max) and (not max or max == 0) then max = 100 end   -- a 0 max during load
    if not IsSecret(cur) and cur == nil then cur = 0 end
    return cur, max
end

-- Combo points are a SECRET value on this client (WoW: Forever / patch 12 "Secret
-- Values"). Tainted addon code may STORE and PASS the value, but must never compare
-- it, do arithmetic on it, or boolean-test it -- any of those throw an immediate Lua
-- error. So GetCP reads the value and returns it completely untouched, for a
-- whitelisted widget "sink" (StatusBar:SetValue) to render without ever revealing it.
-- Note we can't even write `a or b` here: `or` boolean-tests the secret and errors.
-- GetComboPoints is the read (combo points are target-attached on this client); we
-- only nil-check the FUNCTION, never its returned value.
local function GetCP()
    if GetComboPoints then return GetComboPoints("player", "target") end
    return UnitPower("player", POWER_COMBO)
end

local MAX_CP = 5   -- base rogue; talents/anticipation handled later if needed

-- Combo point count for Slice and Dice (cpReal; nil -> builder-count fallback).
local CP_METER_W = 100
local cpMeter, cpMeterFill
local cpReal                            -- current combo points, or nil if unavailable
local cpBeforeDrop, cpDropTime = 0, 0   -- CP just before the last decrease, and when
local cpRiseTime = 0                    -- when they last went up
-- The same moments taken straight from the game's value, when it's a plain number (see
-- RR.NoteComboPoints), and when the points last changed because the target did.
local cpSeen
local cpRiseSeen, cpDropSeen, cpRetargetTime = 0, 0, 0

-- `retarget`: the change came from switching targets, not from spending points, so it
-- must not count as a spend (casting SnD on the new target would otherwise use the old
-- target's points).
local function ReadCPMeter(retarget)
    local w = cpMeterFill:GetWidth()
    if issecretvalue and issecretvalue(w) then cpReal = nil return end
    local n = math.floor((w or 0) / CP_METER_W * MAX_CP + 0.5)
    if retarget then
        cpDropTime = 0
    elseif cpReal and n < cpReal then
        cpBeforeDrop, cpDropTime = cpReal, GetTime()
    elseif cpReal and n > cpReal then
        cpRiseTime = GetTime()
    end
    cpReal = n
end

local function MeasureCP(v, retarget)
    if not cpMeter then
        cpMeter = CreateFrame("StatusBar", nil, WorldFrame)
        cpMeter:SetSize(CP_METER_W, 1)
        cpMeter:SetPoint("TOPLEFT", WorldFrame, "BOTTOMLEFT", 0, -20)
        cpMeter:SetStatusBarTexture("Interface/Buttons/WHITE8x8")
        cpMeter:SetMinMaxValues(0, MAX_CP)
        cpMeter:SetAlpha(0)
        cpMeterFill = cpMeter:GetStatusBarTexture()
        cpMeter.settle = function(self)   -- re-read once on the next frame
            self:SetScript("OnUpdate", nil)
            ReadCPMeter(self.retarget)
        end
    end
    cpMeter:SetValue(v)
    ReadCPMeter(retarget)
    cpMeter.retarget = retarget
    cpMeter:SetScript("OnUpdate", cpMeter.settle)
end

-- Slice and Dice tracking.
--
-- IMPORTANT: on WoW: Forever, addon (tainted) code CANNOT read auras at all. Both
-- C_UnitAuras.GetPlayerAuraBySpellID and GetAuraDataBySpellName return nil for us
-- even while SnD is clearly up (confirmed via /rr snd) -- the same secret-value
-- lockdown that hides combo points, extended to buffs. Only Blizzard's secure UI can
-- read them. So we can't know SnD's real remaining time.
--
-- Instead we time it LOCALLY from the (non-secret) cast spellID, with the duration from
-- the combo points spent (cpReal), or, if that's unavailable, a COUNT of combo-point
-- builders since the last finisher. SnD length
-- by CP is the rank-1 tooltip: 1->9s, 2->12, 3->15, 4->18, 5->21 (i.e. 6 + 3*CP). The
-- Cooldown widget is driven by OUR OWN numbers (GetTime, duration) so the swipe +
-- countdown text work without touching any secret value.
local SND_CAST_IDS = { [5171] = true, [6774] = true }   -- SnD ranks 1/2 (cast spellIDs)
local SND_FALLBACK_ICON = 132306                        -- ability_rogue_slicedice
local CP_DURATION = { 9, 12, 15, 18, 21 }               -- SnD seconds by combo points 1..5
local SND_WARN = 5                                      -- seconds left when the yellow cue starts
RR.cpEstimate = 0                                    -- fallback: builders counted since the last finisher

-- Combo points spent by the Slice and Dice just cast. The spend may already have landed
-- (CP dropped to 0 a moment ago), so a drop in the last half second means "use the count
-- from just before it" -- the GCD rules out an earlier finisher being that recent.
local function SndComboPoints()
    local cp
    if cpReal then
        cp = (GetTime() - cpDropTime < 0.5) and cpBeforeDrop or cpReal
    else
        cp = RR.cpEstimate
    end
    if cp < 1 then cp = 1 elseif cp > MAX_CP then cp = MAX_CP end
    return cp
end

-- For the diminishing-returns tracker (DR.lua): the combo points right now (nil if they
-- can't be told), when they last went up and down, and how many the finisher just cast
-- spent.
function RR.ComboPoints()
    if cpSeen ~= nil then return cpSeen end
    return cpReal
end
function RR.ComboTimes()
    return math.max(cpRiseTime, cpRiseSeen), math.max(cpDropTime, cpDropSeen), cpRetargetTime
end
RR.SpentComboPoints = SndComboPoints

-- Called with every combo-point value as it arrives (`retarget`: it changed because the
-- target did). A plain number is timed here, the instant it changes; the measuring above
-- notices a frame later, which can fall on the wrong side of a target change.
function RR.NoteComboPoints(v, retarget)
    if retarget then cpRetargetTime = GetTime() end
    if IsSecret(v) or type(v) ~= "number" then
        cpSeen = nil
        return
    end
    if cpSeen and not retarget then
        if v > cpSeen then
            cpRiseSeen = GetTime()
        elseif v < cpSeen then
            cpDropSeen = GetTime()
        end
    end
    cpSeen = v
end

local function SpellTex(id)
    if C_Spell and C_Spell.GetSpellTexture then return C_Spell.GetSpellTexture(id) end
    return GetSpellTexture and GetSpellTexture(id)
end

local function SpellName(id)
    if C_Spell and C_Spell.GetSpellInfo then
        local info = C_Spell.GetSpellInfo(id)
        if info and info.name then return info.name end
    end
    return GetSpellInfo and GetSpellInfo(id) or nil
end

-- WoW: Forever's own rogue spells (the launch rework).
RR.DEATHMARK_ID = 1325758   -- Death Mark (Subtlety): a finisher that pays out after 6 seconds
RR.VENOM_ID     = 1329328   -- Venom (talent): Shank strengthens your poisons for 6 seconds

-- Combo-point builders / finishers, keyed by localized name so EVERY rank matches by
-- its shared name. Resolved from representative spell IDs at load and again at login.
local BUILDERS, FINISHERS = {}, {}
local COLDBLOOD_USERS = {}   -- names of the attacks that use up Cold Blood
local function RefreshSpellSets()
    wipe(BUILDERS); wipe(FINISHERS); wipe(COLDBLOOD_USERS)
    -- spell ID -> combo points awarded
    local builders = {
        [1752] = 1, [53] = 1, [1776] = 1, [14278] = 1, [16511] = 1,  -- Sinister Strike, Backstab, Gouge, Ghostly Strike, Hemorrhage
        [8676] = 1, [703] = 1,                                      -- Ambush, Garrote
        [1833] = 2, [14183] = 2,                                    -- Cheap Shot, Premeditation
        [1329] = 2,                                                 -- Mutilate
    }
    for id, points in pairs(builders) do
        local n = SpellName(id); if n then BUILDERS[n] = points end
    end
    -- Eviscerate, Kidney Shot, Rupture, Expose Armor, Death Mark
    for _, id in ipairs({ 2098, 408, 1943, 8647, RR.DEATHMARK_ID }) do
        local n = SpellName(id); if n then FINISHERS[n] = true end
    end
    -- Sinister Strike, Backstab, Ambush, Hemorrhage, Ghostly Strike, Mutilate, Gouge,
    -- Eviscerate, Riposte, Shank: the attacks that can crit, so the next one uses up Cold
    -- Blood. By name, so every rank counts.
    for _, id in ipairs({ 1752, 53, 8676, 16511, 14278, 1329, 1776, 2098, 14251, 1329283 }) do
        local n = SpellName(id); if n then COLDBLOOD_USERS[n] = true end
    end
end
RefreshSpellSets()

-- Cooldown-tracked abilities. Each lists candidate spell IDs (ranks); we track the one
-- the player actually knows. Evasion is single-rank; Vanish has two.
local EVASION_IDS = { 5277 }
local VANISH_IDS  = { 1856, 1857 }
local KICK_IDS    = { 1766, 1767, 1768, 1769 }   -- Kick ranks 1-4
local SPRINT_IDS  = { 2983, 8696, 11305 }       -- Sprint ranks 1-3
local BLADEFLURRY_IDS = { 13877 }                -- Blade Flurry
local ADRENALINE_IDS  = { 13750 }                -- Adrenaline Rush
local BLIND_IDS   = { 2094 }                     -- Blind
local KIDNEY_IDS  = { 408, 8643 }                -- Kidney Shot ranks 1-2
local GOUGE_IDS   = { 1776, 1777, 8629, 11285, 11286 }   -- Gouge ranks 1-5
local SND_LIST    = { 5171, 6774 }               -- Slice and Dice ranks (for the known-check)
-- Talent-granted cooldowns (only shown once the talent is taken, via the known-check).
local COLDBLOOD_IDS     = { 14177 }              -- Cold Blood (Assassination)
local PREPARATION_IDS   = { 14185 }              -- Preparation (Subtlety)
local PREMEDITATION_IDS = { 14183 }              -- Premeditation (Subtlety)
local GHOSTSTRIKE_IDS   = { 14278 }              -- Ghostly Strike (Subtlety)

-- Racial abilities (WoW: Forever), tracked like the other cooldowns. `dur` = the buff's
-- length, for the red "active" phase; nil = cooldown only (instant effects). Identified
-- by spell ID, so they work in every client language; only the racials your character
-- actually has get an icon.
local RACIALS = {
    { key = "willtosurvive", id = 1259718 },              -- Human: Will to Survive
    { key = "perception",    id = 20600,   dur = 20 },    -- Human: Perception
    { key = "stoneform",     id = 20594,   dur = 8 },     -- Dwarf: Stoneform
    { key = "eluneslight",   id = 1259799, dur = 15 },    -- Night Elf: Elune's Light
    { key = "escapeartist",  id = 20589 },                -- Gnome: Escape Artist
    { key = "eureka",        id = 1259812 },              -- Gnome: Eureka!
    { key = "bloodfury",     id = 20572,   dur = 15 },    -- Orc: Blood Fury
    { key = "shattercurse",  id = 1299026, dur = 8 },     -- Orc: Shatter Curse
    { key = "willforsaken",  id = 7744 },                 -- Undead: Will of the Forsaken
    { key = "berserking",    id = 20554,   dur = 10 },    -- Troll: Berserking
    { key = "rapidregen",    id = 1260270 },              -- Troll: Rapid Regeneration
}

-- Pick the known rank from a candidate list (its cooldown reflects the shared CD).
local function KnownID(ids)
    for _, id in ipairs(ids) do
        if IsSpellKnown and IsSpellKnown(id) then return id end
        if IsPlayerSpell and IsPlayerSpell(id) then return id end
    end
    return ids[1]
end

-- Read a spell's cooldown start/duration, tolerant of the API surface. Values may be
-- plain numbers OR secret (we find out live); the caller handles both.
local function GetCooldown(spellID)
    if C_Spell and C_Spell.GetSpellCooldown then
        local info = C_Spell.GetSpellCooldown(spellID)
        if info then return info.startTime, info.duration end
    end
    if GetSpellCooldown then
        local start, dur = GetSpellCooldown(spellID)
        return start, dur
    end
end

-- The weapon buttons are protected frames, and so is the frame that holds them: the game
-- blocks moving, scaling, showing or hiding those in combat. RR.AfterCombat(key, fn) runs
-- fn straight away, or -- in combat -- once the fight ends (one waiting call per key; the
-- latest wins).
do
    local waiting, waiter = {}, nil
    function RR.AfterCombat(key, fn)
        if not (InCombatLockdown and InCombatLockdown()) then fn() return end
        waiting[key] = fn
        if not waiter then
            waiter = CreateFrame("Frame")
            waiter:RegisterEvent("PLAYER_REGEN_ENABLED")
            waiter:SetScript("OnEvent", function()
                local run = waiting
                waiting = {}
                for _, f in pairs(run) do f() end
            end)
        end
    end
end

-- A "move me" box for unlock mode: a tinted outline with a name tag, drawn on `host` around
-- `region` (the host itself by default). Returns the box; box:SetShown(true / false).
function RR.AddMover(host, label, region)
    region = region or host
    local box = { parts = {}, shown = false }
    local function Part(p)
        p:Hide()
        box.parts[#box.parts + 1] = p
        return p
    end
    local fill = Part(host:CreateTexture(nil, "BACKGROUND", nil, -8))
    fill:SetColorTexture(0.2, 0.6, 1, 0.18)
    fill:SetPoint("TOPLEFT", region, "TOPLEFT", -3, 3)
    fill:SetPoint("BOTTOMRIGHT", region, "BOTTOMRIGHT", 3, -3)
    for _, side in ipairs({ "TOP", "BOTTOM", "LEFT", "RIGHT" }) do
        local e = Part(host:CreateTexture(nil, "OVERLAY", nil, 7))
        e:SetColorTexture(0.35, 0.7, 1, 0.9)
        if side == "TOP" or side == "BOTTOM" then
            e:SetPoint(side .. "LEFT", fill, side .. "LEFT")
            e:SetPoint(side .. "RIGHT", fill, side .. "RIGHT")
            e:SetHeight(1)
        else
            e:SetPoint("TOP" .. side, fill, "TOP" .. side)
            e:SetPoint("BOTTOM" .. side, fill, "BOTTOM" .. side)
            e:SetWidth(1)
        end
    end
    local tag = Part(host:CreateFontString(nil, "OVERLAY"))
    tag:SetFont("Fonts\\FRIZQT__.TTF", 10, "OUTLINE")
    tag:SetTextColor(0.6, 0.85, 1)
    tag:SetPoint("BOTTOM", fill, "TOP", 0, 2)
    tag:SetText(label or "")
    function box:SetShown(show)
        show = show and true or false
        if self.shown == show then return end
        self.shown = show
        for _, p in ipairs(self.parts) do p:SetShown(show) end
    end
    return box
end

-- An item's cooldown (start, duration), tolerant of the API surface.
local function GetItemCD(itemID)
    if C_Container and C_Container.GetItemCooldown then return C_Container.GetItemCooldown(itemID) end
    if C_Item and C_Item.GetItemCooldown then return C_Item.GetItemCooldown(itemID) end
    if GetItemCooldown then return GetItemCooldown(itemID) end
end

-- ---------------------------------------------------------------------------
-- Saved settings
-- ---------------------------------------------------------------------------
RR.defaults = {
    locked      = true,
    position    = { point = "CENTER", relativePoint = "CENTER", x = 0, y = -179 },
    poisonPos   = { point = "CENTER", relativePoint = "CENTER", x = 144, y = -179 },
    sndMult     = 1.0,  -- Improved SnD multiplier, used only if the talent can't be read (/rr sndmult)
    scale       = 1.0,  -- UI scale for the bars + poison frame (0.5 .. 2.0)
    energyHidden  = false, -- hide the energy bar
    cpHidden      = false, -- hide the combo-point bar
    healthShown   = false, -- show the (optional) health bar
    cooldownsHidden = false, -- hide the whole cooldown icon row
    barOrder      = { "cp", "energy", "health" },   -- bar stacking order, top to bottom
    combatOnly    = false, -- show the bars + icons only while in combat
    textPercent   = false, -- the health number as a percentage
    wellFedWarn   = false, -- show a warning when the Well Fed food buff is missing
    minimapAngle  = 200,   -- minimap button position, degrees around the ring
    drShown       = false, -- show diminishing returns on enemy players (DR.lua)
    drPos         = { point = "CENTER", relativePoint = "CENTER", x = -190, y = -179 },
}

-- Fill only MISSING keys from defaults (recursively), so a saved position/duration is
-- never clobbered on load, and default sub-tables aren't shared by reference.
local function ApplyDefaults(src, dst)
    dst = dst or {}
    for k, v in pairs(src) do
        if type(v) == "table" then
            dst[k] = ApplyDefaults(v, dst[k])
        elseif dst[k] == nil then
            dst[k] = v
        end
    end
    return dst
end

-- A full copy of a settings table, without the Pick Pocket totals (those stay with the
-- account).
function RR.CopySettings(src)
    local function Copy(t)
        local c = {}
        for k, v in pairs(t) do
            if type(v) == "table" then c[k] = Copy(v) else c[k] = v end
        end
        return c
    end
    local copy = Copy(type(src) == "table" and src or {})
    copy.pickpocket = nil
    return copy
end

-- ---------------------------------------------------------------------------
-- Display: an energy StatusBar with a segmented combo-point bar above it.
-- CP can't drive discrete pips (that needs a comparison on a secret value), so it's
-- a 0..MAX_CP StatusBar split by dividers to still read as segments.
-- ---------------------------------------------------------------------------
local BAR_W, BAR_H = 200, 16
local CP_H, GAP = 14, 5
-- The bar frame always has room for all three bars (health, energy, combo), so its
-- height never changes. OLD_FRAME_H is the two-bar height of versions before the
-- health bar, used once to move older saved positions (see PLAYER_LOGIN).
local FRAME_H     = BAR_H * 2 + CP_H + GAP * 2
local OLD_FRAME_H = BAR_H + CP_H + GAP
local BAR_TEX = "Interface\\TargetingFrame\\UI-StatusBar"

-- A crisp 1px dark outline just outside a region, drawn on `host` behind the bars.
local function Outline(region, host, thick)
    thick = thick or 1
    local t = host:CreateTexture(nil, "BACKGROUND", nil, -6)
    t:SetColorTexture(0, 0, 0, 1)
    t:SetPoint("TOPLEFT", region, "TOPLEFT", -thick, thick)
    t:SetPoint("BOTTOMRIGHT", region, "BOTTOMRIGHT", thick, -thick)
    return t
end

-- Subtle sheen on a bar: a faint additive block over the top plus a 1px highlight
-- line, giving the fill some depth without needing any gradient API.
local function Gloss(bar)
    local g = bar:CreateTexture(nil, "ARTWORK", nil, 2)
    g:SetColorTexture(1, 1, 1, 0.06)
    g:SetBlendMode("ADD")
    g:SetPoint("TOPLEFT", bar, "TOPLEFT", 1, -1)
    g:SetPoint("BOTTOMRIGHT", bar, "TOPRIGHT", -1, -math.max(2, bar:GetHeight() * 0.5))
    local hl = bar:CreateTexture(nil, "ARTWORK", nil, 3)
    hl:SetColorTexture(1, 1, 1, 0.20)
    hl:SetHeight(1)
    hl:SetPoint("TOPLEFT", bar, "TOPLEFT", 1, -1)
    hl:SetPoint("TOPRIGHT", bar, "TOPRIGHT", -1, -1)
end

local ICON_SIZE, ICON_GAP = 32, 5

-- A bordered spell icon with a Cooldown swipe overlay. Used for the SnD timer and the
-- Evasion/Vanish cooldown trackers.
local function MakeIcon(parent, tex)
    local o = CreateFrame("Frame", nil, parent)
    o:SetSize(ICON_SIZE, ICON_SIZE)

    local border = o:CreateTexture(nil, "BACKGROUND")
    border:SetPoint("TOPLEFT", o, "TOPLEFT", -1, 1)
    border:SetPoint("BOTTOMRIGHT", o, "BOTTOMRIGHT", 1, -1)
    border:SetColorTexture(0, 0, 0, 1)

    local icon = o:CreateTexture(nil, "ARTWORK")
    icon:SetAllPoints(o)
    icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)   -- trim the default icon border
    if tex then icon:SetTexture(tex) end

    local cd = CreateFrame("Cooldown", nil, o, "CooldownFrameTemplate")
    cd:SetAllPoints(o)
    cd:SetHideCountdownNumbers(false)
    cd:SetDrawEdge(true)

    -- One-shot "ready" flash: a white overlay that pulses up then fades. Played when a
    -- tracked cooldown finishes (wired per-icon in BuildUI).
    local flash = o:CreateTexture(nil, "OVERLAY")
    flash:SetAllPoints(o)
    flash:SetColorTexture(1, 1, 1, 1)
    flash:SetBlendMode("ADD")
    flash:SetAlpha(0)
    local ag = flash:CreateAnimationGroup()
    local up = ag:CreateAnimation("Alpha")
    up:SetFromAlpha(0); up:SetToAlpha(0.85); up:SetDuration(0.12); up:SetOrder(1)
    local down = ag:CreateAnimation("Alpha")
    down:SetFromAlpha(0.85); down:SetToAlpha(0); down:SetDuration(0.40); down:SetOrder(2)

    o.icon, o.cd, o.flash, o.border = icon, cd, ag, border
    return o
end

-- "Active" look for buff cooldowns (Blade Flurry, Adrenaline Rush): a red spark with a
-- fading tail that runs around the icon's border, plus a soft red halo, shown only while
-- the buff is up. The buff can't be read on this client (auras are secret), so its fixed
-- duration is timed locally from the cast.
local SPARK_LAP, SPARK_GAP = 1.6, 4          -- seconds per lap, px between tail sparks
local SPARK_ALPHA = { 1, 0.6, 0.35, 0.18 }   -- head first, then the fading tail
local SPARK_HEADS = 2                        -- comets per icon, evenly spaced round the border

-- Clock-driven pulses: every registered region's alpha follows the same triangle wave
-- off GetTime() (up for half a period, down for the other half -- like an AnimationGroup
-- BOUNCE), so all pulsing effects (both poison icons, the max-CP flash) stay in sync no
-- matter when each one started. Replaces per-texture AnimationGroups.
local PULSE_PERIOD = 1.0                     -- seconds for one full up-and-down
local pulseRegions = {}
local function RegisterPulse(region, lo, hi)
    pulseRegions[#pulseRegions + 1] = { region, lo, hi }
end
local pulseDriver = CreateFrame("Frame")
pulseDriver:SetScript("OnUpdate", function()
    local p = (GetTime() / PULSE_PERIOD) % 1
    local tri = (p < 0.5) and (p * 2) or ((1 - p) * 2)
    for _, e in ipairs(pulseRegions) do
        if e[1]:IsVisible() then e[1]:SetAlpha(e[2] + (e[3] - e[2]) * tri) end
    end
end)
local EDGE_RING_ALPHA = { 1, 0.5, 0.2 }      -- "ring" style: solid edge line, fading outward

-- A countdown number for a BUFF's remaining time, rounded DOWN like the game's own buff
-- timers. The cooldown frame's built-in numbers round UP (4.2s shows "5"), which read a
-- second high next to the buff. Sits on a frame above the cooldown swipe, in the
-- countdown's own font when available. Used for Slice and Dice and the active phase of
-- the buff cooldowns (Blade Flurry, Adrenaline Rush).
local function MakeBuffNumber(o)
    local tf = CreateFrame("Frame", nil, o)
    tf:SetAllPoints(o)
    tf:SetFrameLevel(o.cd:GetFrameLevel() + 2)
    local num = tf:CreateFontString(nil, "OVERLAY")
    local cdText = o.cd.GetCountdownFontString and o.cd:GetCountdownFontString()
    local font, size, flags
    if cdText then font, size, flags = cdText:GetFont() end
    if font then num:SetFont(font, size, flags) else num:SetFont("Fonts\\FRIZQT__.TTF", 14, "OUTLINE") end
    num:SetPoint("CENTER", o, "CENTER", 0, 0)
    o.buffText = num
    return num
end

-- Show `rem` seconds (rounded down) on an icon's buff number; the text is only touched
-- when the whole second changes.
local function SetBuffNumber(o, rem)
    local secs = (rem and rem > 0) and math.floor(rem) or nil
    if secs ~= o.shownSecs then
        o.shownSecs = secs
        o.buffText:SetText(secs and tostring(secs) or "")
    end
end

-- Build the border comet + an edge glow on an icon, in the given colour (hidden until
-- SetBorderFX turns it on). Used red for the buff cooldowns, yellow for Slice and Dice.
-- style "halo" (default): the soft action-button proc-glow ring over the icon.
-- style "ring": a crisp 1px line on the icon's edge (over its black border) with two
--   fainter 1px rings outside it -- a clear edge line that softens outward, no tint on
--   the icon itself.
local function AddBorderFX(o, r, g, b, style)
    if style == "ring" then
        o.rings = {}
        for k, a in ipairs(EDGE_RING_ALPHA) do   -- ring k sits k px outside the icon
            local function edge(horiz)
                local t = o:CreateTexture(nil, "OVERLAY", nil, 1)
                t:SetColorTexture(r, g, b, a)
                t:Hide()
                t.horiz = horiz   -- which way it's thin (see PlaceIcon: kept 1 screen px)
                o.rings[#o.rings + 1] = t
                return t
            end
            local top, bottom, left, right = edge(true), edge(true), edge(false), edge(false)
            top:SetPoint("TOPLEFT", o, "TOPLEFT", -k, k)
            top:SetPoint("TOPRIGHT", o, "TOPRIGHT", k, k)
            top:SetHeight(1)
            bottom:SetPoint("BOTTOMLEFT", o, "BOTTOMLEFT", -k, -k)
            bottom:SetPoint("BOTTOMRIGHT", o, "BOTTOMRIGHT", k, -k)
            bottom:SetHeight(1)
            left:SetPoint("TOPLEFT", o, "TOPLEFT", -k, k - 1)       -- between top/bottom rows
            left:SetPoint("BOTTOMLEFT", o, "BOTTOMLEFT", -k, -(k - 1))
            left:SetWidth(1)
            right:SetPoint("TOPRIGHT", o, "TOPRIGHT", k, k - 1)
            right:SetPoint("BOTTOMRIGHT", o, "BOTTOMRIGHT", k, -(k - 1))
            right:SetWidth(1)
        end
    else
        -- Soft halo instead of a hard border: the action-button proc-glow ring, sized in
        -- Blizzard's proportion (62px glow on a 36px button), tinted.
        local halo = o:CreateTexture(nil, "OVERLAY", nil, 1)
        halo:SetTexture("Interface\\Buttons\\UI-ActionButton-Border")
        halo:SetBlendMode("ADD")
        halo:SetVertexColor(r, g, b)
        halo:SetPoint("CENTER")
        halo:SetSize(ICON_SIZE * 1.72, ICON_SIZE * 1.72)
        halo:Hide()
        o.halo = halo
    end
    -- SPARK_HEADS comets, each a head plus its fading tail.
    o.sparks = {}
    for h = 0, SPARK_HEADS - 1 do
        for i, a in ipairs(SPARK_ALPHA) do
            local s = o:CreateTexture(nil, "OVERLAY", nil, 3)
            s:SetTexture("Interface\\Cooldown\\star4")
            s:SetBlendMode("ADD")
            s:SetVertexColor(r, g, b)
            s:SetAlpha(a)
            s:SetSize(14, 14)
            s:Hide()
            s.head, s.tail = h, i - 1
            o.sparks[#o.sparks + 1] = s
        end
    end
end

local function AddActiveFX(o, activeDur)
    o.activeDur = activeDur
    AddBorderFX(o, 1, 0.2, 0.1)   -- red
    MakeBuffNumber(o):Hide()      -- shown only during the active phase
end

-- OnUpdate while active: place each comet head (spaced evenly round the border) and its
-- tail (SPARK_GAP px behind per step) on the icon's perimeter, clockwise from top-left.
-- The lap position comes from the shared game clock (not per-icon start times), so every
-- icon's comets stay in sync no matter when each effect turned on.
local function PlaceSparks(o)
    local S = o:GetWidth()
    local P = 4 * S
    local head = (GetTime() / SPARK_LAP % 1) * P
    for _, s in ipairs(o.sparks) do
        local d = (head + s.head * P / SPARK_HEADS - s.tail * SPARK_GAP) % P
        local x, y
        if d < S then          x, y = d, 0                   -- top edge, left -> right
        elseif d < 2 * S then  x, y = S, d - S               -- right edge, downward
        elseif d < 3 * S then  x, y = 3 * S - d, S           -- bottom edge, right -> left
        else                   x, y = 0, 4 * S - d           -- left edge, upward
        end
        s:ClearAllPoints()
        s:SetPoint("CENTER", o, "TOPLEFT", x, -y)
    end
end

-- Show/hide the comet + halo (visuals only; the caller drives PlaceSparks each frame).
local function SetBorderFX(o, on)
    if not o.sparks then return end
    o.fxOn = on
    if o.halo then o.halo:SetShown(on) end
    if o.rings then for _, t in ipairs(o.rings) do t:SetShown(on) end end
    for _, s in ipairs(o.sparks) do s:SetShown(on) end
end

-- Per-frame while a buff cooldown is active: move the comets and tick the buff number.
local function ActiveOnUpdate(o)
    PlaceSparks(o)
    SetBuffNumber(o, o.activeUntil and (o.activeUntil - GetTime()))
end

local function SetActiveFX(o, on)
    if not o.sparks then return end
    SetBorderFX(o, on)
    o:SetScript("OnUpdate", on and ActiveOnUpdate or nil)
    -- The buff's countdown is our own rounded-down number (matches the buff timer); the
    -- built-in cooldown numbers come back for the cooldown phase (they match the bars).
    o.cd:SetHideCountdownNumbers(on and true or false)
    if o.buffText then
        o.shownSecs = nil
        o.buffText:SetText("")
        o.buffText:SetShown(on and true or false)
    end
    -- The active phase shows only the buff's countdown number: no swipe, edge, or bling
    -- (the finish bling would otherwise fire when the buff ends, mid-cooldown).
    o.cd:SetDrawSwipe(not on)
    o.cd:SetDrawEdge(not on)
    if o.cd.SetDrawBling then o.cd:SetDrawBling(not on) end
end

-- Start the active phase: red comets + a countdown of the buff's duration. When it ends,
-- the icon's OnCooldownDone (see BuildUI) switches to the ability's remaining cooldown,
-- read from the spell.
local function StartActive(o, castID)
    o.running = true
    o.phase = "active"
    o.castID = castID
    o.activeUntil = GetTime() + o.activeDur
    SetActiveFX(o, true)
    o.cd:SetCooldown(GetTime(), o.activeDur)
end

-- True if the player knows any rank of this icon's ability (so we only show learned
-- skills). IsSpellKnown/IsPlayerSpell are both tried since neither is fully reliable.
local function IconKnown(o)
    if o.available then return o.available() end   -- custom check (e.g. poisons)
    if not o.ids then return true end
    for _, id in ipairs(o.ids) do
        if (IsSpellKnown and IsSpellKnown(id)) or (IsPlayerSpell and IsPlayerSpell(id)) then
            return true
        end
    end
    return false
end

-- User's show/hide preference for an icon (default shown). Independent of "known".
local function IsEnabled(o)
    local e = RR.db.iconEnabled
    return not (e and e[o.key] == false)
end

-- The default left-to-right icon order (by key). The user can reorder via /rr options;
-- the chosen order is saved and reconciled against the real icon set on load.
local DEFAULT_ORDER = {
    "snd", "evasion", "vanish", "kick", "shank", "sprint", "bladeflurry", "adrenaline", "blind", "kidney", "gouge",
    "coldblood", "ghostlystrike", "deathmark", "premeditation", "preparation",
    -- Racials (only your own race's exist; see RACIALS)
    "willtosurvive", "perception", "stoneform", "eluneslight", "escapeartist",
    "eureka", "bloodfury", "shattercurse", "willforsaken", "berserking", "rapidregen",
}

-- Make RR.db.iconOrder a clean list of every existing icon key: kept in the
-- saved order, dropping stale keys and appending any new abilities (in default order).
local function ReconcileOrder(f)
    if type(RR.db.iconEnabled) ~= "table" then RR.db.iconEnabled = {} end
    if type(RR.db.poisonChoice) ~= "table" then RR.db.poisonChoice = {} end
    if type(RR.db.stoneChoice) ~= "table" then RR.db.stoneChoice = {} end
    local saved = type(RR.db.iconOrder) == "table" and RR.db.iconOrder or {}
    local seen, clean = {}, {}
    for _, key in ipairs(saved) do
        if f.iconByKey[key] and not seen[key] then clean[#clean + 1] = key; seen[key] = true end
    end
    for _, key in ipairs(DEFAULT_ORDER) do
        if f.iconByKey[key] and not seen[key] then clean[#clean + 1] = key; seen[key] = true end
    end
    for _, o in ipairs(f.icons) do   -- anything else (custom spells / items) at the end
        if not seen[o.key] then clean[#clean + 1] = o.key; seen[o.key] = true end
    end
    RR.db.iconOrder = clean
end

-- ---------------------------------------------------------------------------
-- Cooldown layout. With no saved layout the icons use the "Classic" look: one size,
-- wrapped under the bars in iconOrder (iconEnabled hides). Once the layout editor is
-- used, RR.db.layout holds rows of slots instead:
--   layout = { rows = { { slots = 4, keys = { "snd", "kick", false, ... } }, ... },
--              hidden = { keys... }, spacing = "normal", keepEmpty = false,
--              above = false }
-- Each row's icon size is chosen so a full row exactly spans the bar width. Icons are
-- always BUILT at ICON_SIZE and just scaled, so their swipe, numbers and effects all
-- resize together.
-- ---------------------------------------------------------------------------
local MAX_ROWS, SLOTS_MIN, SLOTS_MAX = 4, 4, 10
local SPACING = { tight = 2, normal = ICON_GAP, wide = 8 }

local function LayGap(lay) return SPACING[lay.spacing] or ICON_GAP end
local function RowSize(row, gap) return (BAR_W - (row.slots - 1) * gap) / row.slots end

local function NewRow(slots)
    local row = { slots = slots, keys = {} }
    for s = 1, slots do row.keys[s] = false end
    return row
end

-- Where a key is: row index + slot, or "hidden" + its index in the tray.
local function FindKey(lay, key)
    for r, row in ipairs(lay.rows) do
        for s = 1, row.slots do
            if row.keys[s] == key then return r, s end
        end
    end
    for i, k in ipairs(lay.hidden) do
        if k == key then return "hidden", i end
    end
end

-- Put a key in the first empty slot from row `from` onward. If every row is full, add a
-- row the size of the last one; with all rows in use, widen the last row by a slot. Only
-- when that's not allowed (noGrow, or the last row is already at its widest) is it hidden.
-- (A `from` past the last row never widens it: shrinking that row mustn't grow it back.)
local function PlaceKey(lay, key, from, noGrow)
    from = from or 1
    for r = from, #lay.rows do
        local row = lay.rows[r]
        for s = 1, row.slots do
            if not row.keys[s] then row.keys[s] = key; return end
        end
    end
    local last = lay.rows[#lay.rows]
    if not noGrow and #lay.rows < MAX_ROWS then
        local row = NewRow(last and last.slots or 7)
        row.keys[1] = key
        lay.rows[#lay.rows + 1] = row
    elseif not noGrow and last and from <= #lay.rows and last.slots < SLOTS_MAX then
        last.slots = last.slots + 1
        last.keys[last.slots] = key
    else
        lay.hidden[#lay.hidden + 1] = key
    end
end

-- The Classic look expressed as rows (as many per row as fit at the classic size, more
-- when there are too many icons for four such rows), so the editor can start from what's
-- on screen without pushing anything into Hidden.
local function ClassicLayout()
    local enabled = RR.db.iconEnabled or {}
    local shown = 0
    for _, key in ipairs(RR.db.iconOrder) do
        if enabled[key] ~= false then shown = shown + 1 end
    end
    local perRow = math.max(1, math.floor((BAR_W + ICON_GAP) / (ICON_SIZE + ICON_GAP)))
    perRow = math.min(SLOTS_MAX, math.max(perRow, math.ceil(shown / MAX_ROWS)))
    local lay = { rows = { NewRow(perRow) }, hidden = {}, spacing = "normal",
                  keepEmpty = false, above = false }
    for _, key in ipairs(RR.db.iconOrder) do
        if enabled[key] == false then
            lay.hidden[#lay.hidden + 1] = key
        else
            PlaceKey(lay, key)
        end
    end
    return lay
end

-- Make the saved layout consistent with the icons that exist: drop unknown keys, keep
-- every row's slot list the right length, and put new abilities at the end of the last
-- row (wrapping onto a new row when it's full).
local function ReconcileLayout(f)
    local lay = RR.db.layout
    if type(lay) ~= "table" then RR.db.layout = nil return end
    lay.rows = type(lay.rows) == "table" and lay.rows or {}
    lay.hidden = type(lay.hidden) == "table" and lay.hidden or {}
    local seen = {}
    for _, row in ipairs(lay.rows) do
        row.slots = math.max(SLOTS_MIN, math.min(SLOTS_MAX, tonumber(row.slots) or 7))
        row.keys = type(row.keys) == "table" and row.keys or {}
        for s = 1, row.slots do
            local k = row.keys[s]
            if not (k and f.iconByKey[k]) or seen[k] then row.keys[s] = false else seen[k] = true end
        end
        for s = #row.keys, row.slots + 1, -1 do row.keys[s] = nil end
    end
    local hidden = {}
    for _, k in ipairs(lay.hidden) do
        if f.iconByKey[k] and not seen[k] then hidden[#hidden + 1] = k; seen[k] = true end
    end
    lay.hidden = hidden
    if #lay.rows == 0 then lay.rows[1] = NewRow(5) end
    for _, key in ipairs(RR.db.iconOrder) do
        if not seen[key] then PlaceKey(lay, key, #lay.rows) end
    end
end

-- Place one icon at (x, y) in the anchor's coordinates, at the given size. Offsets are
-- in the icon's own (scaled) units, hence the division.
local function PlaceIcon(o, anchor, point, x, y, size)
    local scale = size / ICON_SIZE
    o:SetScale(scale)
    o:ClearAllPoints()
    o:SetPoint("TOPLEFT", anchor, point, x / scale, y / scale)
    -- Edge-line rings (Slice and Dice's warning) are 1px lines that would scale with the
    -- icon and turn sub-pixel (flickering) on small icons: keep them one screen pixel.
    if o.rings then
        for _, t in ipairs(o.rings) do
            if t.horiz then t:SetHeight(1 / scale) else t:SetWidth(1 / scale) end
        end
    end
    -- A custom item you've run out of stays on the bar, greyed out.
    o.icon:SetDesaturated((o.itemID and not IconKnown(o)) and true or false)
    if o.UpdateCount then o:UpdateCount() end   -- custom stackable items: how many are left
    o:Show()
end

-- Whether an icon belongs on the bar: learned abilities, and custom items always (greyed
-- out while you have none), or everything with "Preview unlearned skills" on.
local function OnBar(o)
    return RR.showAll or o.itemID ~= nil or IconKnown(o)
end

-- Show the known icons in their layout under (or above) the bars. Re-run on spell,
-- layout and option changes.
local function LayoutIcons(f)
    for _, o in ipairs(f.icons) do o:Hide() end
    if RR.db.cooldownsHidden then return end
    local lay = RR.db.layout

    if not lay then
        -- Classic: known + enabled icons in iconOrder, wrapped and centered under the bars.
        local visible = {}
        for _, key in ipairs(RR.db.iconOrder) do
            local o = f.iconByKey[key]
            if o and OnBar(o) and IsEnabled(o) then visible[#visible + 1] = o end
        end
        local perRow = math.max(1, math.floor((BAR_W + ICON_GAP) / (ICON_SIZE + ICON_GAP)))
        for i, o in ipairs(visible) do
            local row = math.floor((i - 1) / perRow)
            local col = (i - 1) % perRow
            local rowCount = math.min(perRow, #visible - row * perRow)   -- icons in this row
            local rowW = rowCount * ICON_SIZE + (rowCount - 1) * ICON_GAP
            local x0 = (BAR_W - rowW) / 2
            PlaceIcon(o, f, "BOTTOMLEFT", x0 + col * (ICON_SIZE + ICON_GAP),
                -GAP - row * (ICON_SIZE + ICON_GAP), ICON_SIZE)
        end
        return
    end

    -- Rows of slots: collect each row's known icons; rows with none take no space.
    local gap = LayGap(lay)
    local rows = {}
    for _, row in ipairs(lay.rows) do
        local cells = {}
        for s = 1, row.slots do
            local o = row.keys[s] and f.iconByKey[row.keys[s]]
            if o and OnBar(o) then cells[#cells + 1] = { o = o, slot = s } end
        end
        if #cells > 0 then rows[#rows + 1] = { size = RowSize(row, gap), slots = row.slots, cells = cells } end
    end

    -- Below the bars: hang from the frame's bottom edge. Above: sit on the topmost shown
    -- bar (so hidden bars leave no gap), first row on top.
    local anchor, point, y = f, "BOTTOMLEFT", -GAP
    if lay.above then
        anchor, point, y = f.topBar or f, "TOPLEFT", GAP - gap
        for _, r in ipairs(rows) do y = y + r.size + gap end
    end
    for _, r in ipairs(rows) do
        local n = #r.cells
        local rowW = n * r.size + (n - 1) * gap
        for i, c in ipairs(r.cells) do
            -- Keep empty slots: every icon stays in its own slot. Otherwise the row's
            -- icons are packed together and centered.
            local x = lay.keepEmpty and (c.slot - 1) * (r.size + gap)
                or (BAR_W - rowW) / 2 + (i - 1) * (r.size + gap)
            PlaceIcon(c.o, anchor, point, x, y, r.size)
        end
        y = y - r.size - gap
    end
end

-- Improved Slice and Dice: each talent rank adds 15% duration (max 45% at rank 3). The
-- rank is read straight off the talent (see DetectSndRank); /rr sndmult sets a fallback
-- multiplier used only if the talent can't be read.
local SND_MULT_PER_RANK = 0.15
local function MultText(v) return string.format("x%.2f", v or 1) end

-- Read the Improved Slice and Dice talent rank. Returns rank (0 = not taken) or nil when
-- no talent API could be read. Everything is pcall-guarded.
-- This client uses the retail trait system (C_ClassTalents / C_Traits): the talent is ONE
-- spell (14165) at every rank, and the rank lives on its talent-tree node. We read the
-- node's rank, finding the node by its spell (the known node ID is just a fast first try).
local IMP_SND_RANK_IDS = { 14165, 14166, 14167 }   -- Improved Slice and Dice ranks 1-3
local IMP_SND_SPELL    = 14165
local impSndNodeID     = 105739                    -- found on this client; re-scanned if wrong

local function NodeRank(info)
    if type(info) ~= "table" then return nil end
    return info.activeRank or info.ranksPurchased or info.currentRank
end

-- Does this trait node's entry grant the given spell?
local function NodeHasSpell(configID, info, spellID)
    if type(info) ~= "table" or type(info.entryIDs) ~= "table" then return false end
    for _, entryID in ipairs(info.entryIDs) do
        local entry = C_Traits.GetEntryInfo(configID, entryID)
        local def = entry and entry.definitionID and C_Traits.GetDefinitionInfo(entry.definitionID)
        if def and def.spellID == spellID then return true end
    end
    return false
end

-- Rank of Improved Slice and Dice from the trait tree, or nil if that API isn't usable.
local function TraitSndRank()
    if not (C_ClassTalents and C_ClassTalents.GetActiveConfigID and C_Traits
            and C_Traits.GetNodeInfo and C_Traits.GetConfigInfo and C_Traits.GetTreeNodes) then
        return nil
    end
    local ok, rank = pcall(function()
        local configID = C_ClassTalents.GetActiveConfigID()
        if not configID then return nil end
        -- Fast path: the known node, checked to really be this talent.
        local info = C_Traits.GetNodeInfo(configID, impSndNodeID)
        if NodeHasSpell(configID, info, IMP_SND_SPELL) then return NodeRank(info) end
        -- Otherwise search every node of the class tree for the talent's spell (not again
        -- soon if it isn't there).
        if RR.sndScanMiss and GetTime() - RR.sndScanMiss < 30 then return nil end
        local config = C_Traits.GetConfigInfo(configID)
        for _, treeID in ipairs(config and config.treeIDs or {}) do
            for _, nodeID in ipairs(C_Traits.GetTreeNodes(treeID) or {}) do
                info = C_Traits.GetNodeInfo(configID, nodeID)
                if NodeHasSpell(configID, info, IMP_SND_SPELL) then
                    impSndNodeID = nodeID
                    return NodeRank(info)
                end
            end
        end
        RR.sndScanMiss = GetTime()
        return nil
    end)
    return ok and rank or nil
end

local function DetectSndRank()
    local traitRank = TraitSndRank()
    if traitRank then return traitRank end
    -- Classic-style fallbacks: rank spells, then the old talent tables (matched by the
    -- talent's name containing the ability name, or by sharing its icon).
    for rank = #IMP_SND_RANK_IDS, 1, -1 do
        local id = IMP_SND_RANK_IDS[rank]
        if (IsPlayerSpell and IsPlayerSpell(id)) or (IsSpellKnown and IsSpellKnown(id)) then
            return rank
        end
    end
    if type(GetNumTalentTabs) ~= "function" or type(GetTalentInfo) ~= "function" then return nil end
    local sndName = SpellName(5171)
    local sndTex  = SpellTex(5171)
    local numTabs = GetNumTalentTabs() or 0
    for tab = 1, numTabs do
        local numT = (type(GetNumTalents) == "function" and GetNumTalents(tab)) or 0
        for i = 1, numT do
            local ok, name, icon, _, _, rank = pcall(GetTalentInfo, tab, i)
            if ok and name then
                local iconStr = (type(icon) == "string") and icon:lower() or nil
                local match =
                    (sndName and name ~= sndName and name:find(sndName, 1, true) ~= nil) or
                    (iconStr and iconStr:find("slicedice", 1, true) ~= nil) or
                    (type(icon) == "number" and sndTex and icon == sndTex)
                if match then return rank or 0 end
            end
        end
    end
    return nil
end

-- Cache the detected multiplier on RR (recomputed at login and on talent changes).
local function UpdateAutoSndMult()
    local rank = DetectSndRank()
    RR.autoSndMult = rank and (1 + SND_MULT_PER_RANK * rank) or nil
end

-- The multiplier applied to a Slice and Dice cast: the detected one, else the fallback.
local function EffectiveSndMult()
    return RR.autoSndMult or RR.db.sndMult or 1
end

-- For the files loaded after this one.
RR.ADRENALINE_IDS, RR.ActiveOnUpdate, RR.AddActiveFX = ADRENALINE_IDS, ActiveOnUpdate, AddActiveFX
RR.AddBorderFX, RR.ApplyDefaults, RR.BAR_H, RR.BAR_TEX = AddBorderFX, ApplyDefaults, BAR_H, BAR_TEX
RR.BAR_W, RR.BLADEFLURRY_IDS, RR.BLIND_IDS, RR.BUILDERS = BAR_W, BLADEFLURRY_IDS, BLIND_IDS, BUILDERS
RR.COLDBLOOD_IDS, RR.CP_DURATION, RR.CP_H, RR.ClassicLayout = COLDBLOOD_IDS, CP_DURATION, CP_H, ClassicLayout
RR.EVASION_IDS, RR.EffectiveSndMult, RR.FINISHERS = EVASION_IDS, EffectiveSndMult, FINISHERS
RR.FRAME_H, RR.FindKey, RR.GAP, RR.GHOSTSTRIKE_IDS = FRAME_H, FindKey, GAP, GHOSTSTRIKE_IDS
RR.GOUGE_IDS, RR.GetCP, RR.GetCooldown, RR.GetEnergy = GOUGE_IDS, GetCP, GetCooldown, GetEnergy
RR.GetItemCD, RR.Gloss, RR.ICON_GAP, RR.ICON_SIZE = GetItemCD, Gloss, ICON_GAP, ICON_SIZE
RR.IconKnown, RR.IsSecret, RR.KICK_IDS, RR.KIDNEY_IDS = IconKnown, IsSecret, KICK_IDS, KIDNEY_IDS
RR.LayGap, RR.LayoutIcons, RR.MAX_CP, RR.MAX_ROWS = LayGap, LayoutIcons, MAX_CP, MAX_ROWS
RR.MakeBuffNumber, RR.MakeIcon, RR.MeasureCP, RR.MultText = MakeBuffNumber, MakeIcon, MeasureCP, MultText
RR.NewRow, RR.OLD_FRAME_H, RR.Outline, RR.PREMEDITATION_IDS = NewRow, OLD_FRAME_H, Outline, PREMEDITATION_IDS
RR.PREPARATION_IDS, RR.PlaceKey, RR.PlaceSparks, RR.RACIALS = PREPARATION_IDS, PlaceKey, PlaceSparks, RACIALS
RR.ReconcileLayout, RR.ReconcileOrder, RR.RefreshSpellSets = ReconcileLayout, ReconcileOrder, RefreshSpellSets
RR.RegisterPulse, RR.RowSize, RR.SLOTS_MAX, RR.SLOTS_MIN = RegisterPulse, RowSize, SLOTS_MAX, SLOTS_MIN
RR.SND_CAST_IDS, RR.SND_FALLBACK_ICON, RR.SND_LIST = SND_CAST_IDS, SND_FALLBACK_ICON, SND_LIST
RR.SND_WARN, RR.SPACING, RR.SPRINT_IDS, RR.SetActiveFX = SND_WARN, SPACING, SPRINT_IDS, SetActiveFX
RR.SetBorderFX, RR.SetBuffNumber, RR.SndComboPoints = SetBorderFX, SetBuffNumber, SndComboPoints
RR.SpellName, RR.SpellTex, RR.StartActive = SpellName, SpellTex, StartActive
RR.UpdateAutoSndMult, RR.VANISH_IDS = UpdateAutoSndMult, VANISH_IDS
RR.KnownID = KnownID
RR.COLDBLOOD_USERS = COLDBLOOD_USERS
