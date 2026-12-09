-- RogueResources.lua
-- Copyright (c) 2026 Konchius. All rights reserved. See LICENSE.
-- The bars and cooldown icons themselves, their updates, the game events and /rr.
local addonName, RR = ...   -- private namespace shared across the addon's files

-- From the files loaded before this one.
local ADRENALINE_IDS, AddActiveFX, AddBorderFX = RR.ADRENALINE_IDS, RR.AddActiveFX, RR.AddBorderFX
local ApplyDefaults, ApplyPoisonPosition, ApplyScale = RR.ApplyDefaults, RR.ApplyPoisonPosition, RR.ApplyScale
local BAR_H, BAR_TEX, BAR_W, BLADEFLURRY_IDS = RR.BAR_H, RR.BAR_TEX, RR.BAR_W, RR.BLADEFLURRY_IDS
local BLIND_IDS, BUILDERS, BarOrder, BarShown = RR.BLIND_IDS, RR.BUILDERS, RR.BarOrder, RR.BarShown
local BuildCustomIcons, BuildMinimapButton = RR.BuildCustomIcons, RR.BuildMinimapButton
local BuildPoisonFrame, BuildRiposte = RR.BuildPoisonFrame, RR.BuildRiposte
local BuildSettingsPanel, BuildWellFed, COLDBLOOD_IDS = RR.BuildSettingsPanel, RR.BuildWellFed, RR.COLDBLOOD_IDS
local CP_DURATION, CP_H, EVASION_IDS = RR.CP_DURATION, RR.CP_H, RR.EVASION_IDS
local EffectiveSndMult, FINISHERS, FRAME_H, GAP = RR.EffectiveSndMult, RR.FINISHERS, RR.FRAME_H, RR.GAP
local GHOSTSTRIKE_IDS, GOUGE_IDS, GetCP = RR.GHOSTSTRIKE_IDS, RR.GOUGE_IDS, RR.GetCP
local GetCooldown, GetEnergy, GetItemCD, Gloss = RR.GetCooldown, RR.GetEnergy, RR.GetItemCD, RR.Gloss
local IsSecret, KICK_IDS, KIDNEY_IDS, LayoutIcons = RR.IsSecret, RR.KICK_IDS, RR.KIDNEY_IDS, RR.LayoutIcons
local MAX_CP, MakeBuffNumber, MakeIcon, MeasureCP = RR.MAX_CP, RR.MakeBuffNumber, RR.MakeIcon, RR.MeasureCP
local MultText, OLD_FRAME_H, Outline = RR.MultText, RR.OLD_FRAME_H, RR.Outline
local POISON_ID_TO_KEY = RR.POISON_ID_TO_KEY
local PREMEDITATION_IDS, PREPARATION_IDS = RR.PREMEDITATION_IDS, RR.PREPARATION_IDS
local PlaceRiposte, PlaceSparks, PoisonsAvailable = RR.PlaceRiposte, RR.PlaceSparks, RR.PoisonsAvailable
local RACIALS, ReconcileLayout, ReconcileOrder = RR.RACIALS, RR.ReconcileLayout, RR.ReconcileOrder
local RefreshCustomItems, RefreshOptions = RR.RefreshCustomItems, RR.RefreshOptions
local RefreshPoisonNames, RefreshSpellSets = RR.RefreshPoisonNames, RR.RefreshSpellSets
local RegisterAddonCompartment, RegisterPulse = RR.RegisterAddonCompartment, RR.RegisterPulse
local RiposteCast, SCALE_MAX, SCALE_MIN = RR.RiposteCast, RR.SCALE_MAX, RR.SCALE_MIN
local SND_CAST_IDS, SND_FALLBACK_ICON, SND_LIST = RR.SND_CAST_IDS, RR.SND_FALLBACK_ICON, RR.SND_LIST
local SND_WARN, SPRINT_IDS, SetBorderFX = RR.SND_WARN, RR.SPRINT_IDS, RR.SetBorderFX
local SetBuffNumber, SndComboPoints, SpellName = RR.SetBuffNumber, RR.SndComboPoints, RR.SpellName
local SpellTex, StartActive, ToggleLayoutEditor = RR.SpellTex, RR.StartActive, RR.ToggleLayoutEditor
local ToggleOptions, UpdateAutoSndMult, UpdatePoisons = RR.ToggleOptions, RR.UpdateAutoSndMult, RR.UpdatePoisons
local UpdateRiposte, UpdateWellFed, VANISH_IDS = RR.UpdateRiposte, RR.UpdateWellFed, RR.VANISH_IDS
local WireCooldownDone, WireIconDrag = RR.WireCooldownDone, RR.WireIconDrag
local SetActiveFX = RR.SetActiveFX
local KnownID = RR.KnownID
local L = RR.L

-- Defined further down; declared here so the code above them can call them.
local SetLocked, ApplyPosition, SetCooldownSwipe, ApplyBarVisibility, UpdateCombatVisibility
local UpdateHealth

local function BuildUI()
    -- Anonymous (no global name) ON PURPOSE: a NAMED movable UIParent child gets
    -- captured by the client's frame-position/Edit-Mode manager (it appears in
    -- layout-local.txt) and forced back to its cached anchor on every login,
    -- overriding our own saved position. Staying nameless keeps position fully ours.
    local f = CreateFrame("Frame", nil, UIParent)
    f:SetSize(BAR_W, FRAME_H)
    f:SetMovable(true)
    f:SetClampedToScreen(true)
    f:EnableMouse(false)   -- only interactive while unlocked
    f:RegisterForDrag("LeftButton")
    f:SetScript("OnDragStart", function(self) self:StartMoving() end)
    f:SetScript("OnDragStop", function(self)
        self:StopMovingOrSizing()
        local p, _, rp, x, y = self:GetPoint()
        if p then RR.db.position = { point = p, relativePoint = rp or p, x = x or 0, y = y or 0 } end
    end)

    -- Energy bar
    local bar = CreateFrame("StatusBar", nil, f)
    bar:SetSize(BAR_W, BAR_H)
    bar:SetPoint("BOTTOM", f, "BOTTOM", 0, 0)
    bar:SetStatusBarTexture(BAR_TEX)
    bar:SetStatusBarColor(1.0, 0.82, 0.06)   -- energy yellow
    bar:SetMinMaxValues(0, 100)

    local bg = bar:CreateTexture(nil, "BACKGROUND")
    bg:SetAllPoints(bar)
    bg:SetColorTexture(0.12, 0.10, 0.02, 0.55)   -- dark warm backing

    Gloss(bar)

    local text = bar:CreateFontString(nil, "OVERLAY")
    text:SetFont("Fonts\\FRIZQT__.TTF", 11, "OUTLINE")
    text:SetPoint("CENTER", bar, "CENTER", 0, 0)
    text:SetTextColor(1, 1, 1, 1)

    -- Health bar (optional, off by default). Positions for all three bars are set by
    -- ApplyBarVisibility from the saved order.
    local health = CreateFrame("StatusBar", nil, f)
    health:SetSize(BAR_W, BAR_H)
    health:SetStatusBarTexture(BAR_TEX)
    health:SetStatusBarColor(0.18, 0.78, 0.22)   -- health green
    health:SetMinMaxValues(0, 1)
    health:SetValue(1)
    local hbg = health:CreateTexture(nil, "BACKGROUND")
    hbg:SetAllPoints(health)
    hbg:SetColorTexture(0.03, 0.12, 0.03, 0.55)
    Gloss(health)
    -- Incoming heals, Blizzard style: a light green strip right after your current health.
    -- It's its own bar (same width and max as the health bar) hung off the end of the
    -- health fill, so no maths is done on the (possibly hidden) numbers; a clip frame the
    -- size of the health bar cuts off any part past full health.
    local clip = CreateFrame("Frame", nil, health)
    clip:SetAllPoints(health)
    clip:SetClipsChildren(true)
    local heal = CreateFrame("StatusBar", nil, clip)
    heal:SetPoint("TOPLEFT", health:GetStatusBarTexture(), "TOPRIGHT")
    heal:SetPoint("BOTTOMLEFT", health:GetStatusBarTexture(), "BOTTOMRIGHT")
    heal:SetWidth(BAR_W)
    heal:SetStatusBarTexture(BAR_TEX)
    heal:SetStatusBarColor(0.45, 1.0, 0.45, 0.55)
    heal:SetMinMaxValues(0, 1)
    heal:SetValue(0)
    -- The number sits above the incoming-heal strip.
    local htf = CreateFrame("Frame", nil, health)
    htf:SetAllPoints(health)
    htf:SetFrameLevel(clip:GetFrameLevel() + 2)
    local htext = htf:CreateFontString(nil, "OVERLAY")
    htext:SetFont("Fonts\\FRIZQT__.TTF", 11, "OUTLINE")
    htext:SetPoint("CENTER", health, "CENTER", 0, 0)
    htext:SetTextColor(1, 1, 1, 1)
    health.incoming = heal
    health:Hide()

    -- Combo points: five separate pips. Each pip is its own small bar covering one point
    -- (pip 3 runs from 2 to 3) and is handed the combo-point value as it comes, so it is
    -- either empty or full. `cp` is just the row that holds them.
    local cp = CreateFrame("Frame", nil, f)
    cp:SetSize(BAR_W, CP_H)
    cp:SetPoint("TOP", f, "TOP", 0, 0)
    local PIP_GAP = 4
    local pipW = (BAR_W - PIP_GAP * (MAX_CP - 1)) / MAX_CP
    f.cpBars = {}   -- every bar that takes the combo-point value (see UpdateCP)
    local function PipBar(parent, from, tex, r, g, b)
        local s = CreateFrame("StatusBar", nil, parent)
        s:SetStatusBarTexture(tex)
        s:SetStatusBarColor(r, g, b)
        s:SetMinMaxValues(from, from + 1)
        s:SetValue(0)
        f.cpBars[#f.cpBars + 1] = s
        return s
    end
    for i = 1, MAX_CP do
        local pip = PipBar(cp, i - 1, BAR_TEX, 0.92, 0.20, 0.16)   -- combo red
        pip:SetSize(pipW, CP_H)
        pip:SetPoint("LEFT", cp, "LEFT", (i - 1) * (pipW + PIP_GAP), 0)
        local pbg = pip:CreateTexture(nil, "BACKGROUND")
        pbg:SetAllPoints(pip)
        pbg:SetColorTexture(0.16, 0.03, 0.03, 0.55)
        -- "Combo points maxed": a brighter fill over every pip that only appears with the
        -- last point (its bar covers that point alone)...
        local hi = PipBar(pip, MAX_CP - 1, BAR_TEX, 1.0, 0.45, 0.35)
        hi:SetAllPoints(pip)
        -- ...and the last pip also pulses, in step with the unpoisoned-weapon flash.
        local top = hi
        if i == MAX_CP then
            local pulse = CreateFrame("Frame", nil, pip)
            pulse:SetAllPoints(pip)
            pulse:SetFrameLevel(hi:GetFrameLevel() + 1)
            local flash = PipBar(pulse, MAX_CP - 1, "Interface\\Buttons\\WHITE8X8", 1.0, 0.25, 0.15)
            flash:GetStatusBarTexture():SetBlendMode("ADD")
            flash:SetAllPoints(pulse)
            RegisterPulse(pulse, 0.15, 0.8)   -- shared-clock pulse
            top = flash
        end
        -- The sheen sits above all of it, so a pip looks the same lit or not.
        local sheen = CreateFrame("Frame", nil, pip)
        sheen:SetSize(pipW, CP_H)
        sheen:SetPoint("CENTER", pip, "CENTER")
        sheen:SetFrameLevel(top:GetFrameLevel() + 2)
        Gloss(sheen)
    end

    -- Framed backing behind both bars for a cohesive, "fits the UI" look.
    local panel = f:CreateTexture(nil, "BACKGROUND", nil, -7)
    panel:SetColorTexture(0.05, 0.05, 0.06, 0.9)
    panel:SetPoint("TOPLEFT", cp, "TOPLEFT", -1, 1)
    panel:SetPoint("BOTTOMRIGHT", bar, "BOTTOMRIGHT", 1, -1)
    -- Keep handles so ApplyBarVisibility can hide a bar's outline and refit the backing
    -- panel when the energy or combo bar is turned off.
    f.panel = panel
    f.panelOutline = Outline(panel, f)   -- outer frame
    f.barOutline = Outline(bar, f)       -- crisp edge around each bar
    f.cpOutline = Outline(cp, f)
    f.health, f.healthText = health, htext
    f.healthOutline = Outline(health, f)
    f.healthOutline:Hide()
    f.mover = RR.AddMover(f, L.secBars, panel)   -- unlock mode: outlines the bars that are shown

    -- Icon row below the bars, centered, showing only abilities you've learned:
    -- [Slice and Dice] [Evasion] [Vanish] [Kick] [Sprint] [Blade Flurry] [Adrenaline Rush].
    -- SnD shows an estimated buff timer; the rest show real cooldown swipes.
    local snd = MakeIcon(f, SpellTex(5171) or SND_FALLBACK_ICON)
    snd.key, snd.ids, snd.label = "snd", SND_LIST, SpellName(5171) or "Slice and Dice"
    -- Yellow border comet + halo for the last SND_WARN seconds, as a "refresh me" cue.
    AddBorderFX(snd, 1, 0.85, 0.1, "ring")   -- yellow edge line, fading outward
    -- Our own rounded-down countdown instead of the cooldown's built-in one (which rounds
    -- up and read a second high next to the buff timer) -- see MakeBuffNumber.
    snd.cd:SetHideCountdownNumbers(true)
    MakeBuffNumber(snd)
    -- Drive everything from our own (non-secret) expiry each frame: the countdown number,
    -- the comet while 0 < remaining <= SND_WARN, and the dim when the duration runs out.
    snd:SetScript("OnUpdate", function(self)
        local rem = self.expires and (self.expires - GetTime())
        SetBuffNumber(self, rem)
        if rem and rem > 0 and rem <= SND_WARN then
            if not self.fxOn then SetBorderFX(self, true) end
            PlaceSparks(self)
        elseif self.fxOn then
            SetBorderFX(self, false)
        end
        if rem and rem <= 0 then
            self.expires = nil
            self:SetAlpha(0.35)
        end
    end)

    -- Helper: a cooldown-tracked ability icon with key/ids/label.
    local function AddCD(key, ids)
        local o = MakeIcon(f, SpellTex(ids[1]))
        o.key, o.ids, o.label = key, ids, (SpellName(ids[1]) or key)
        return o
    end
    local evasion    = AddCD("evasion", EVASION_IDS)
    local vanish     = AddCD("vanish", VANISH_IDS)
    local kick       = AddCD("kick", KICK_IDS)
    local shank      = AddCD("shank", { 1329283, 1329549 })   -- Shank ranks 1-2
    local sprint     = AddCD("sprint", SPRINT_IDS)
    local bladeflurry= AddCD("bladeflurry", BLADEFLURRY_IDS)
    local adrenaline = AddCD("adrenaline", ADRENALINE_IDS)
    local blind      = AddCD("blind", BLIND_IDS)
    local kidney     = AddCD("kidney", KIDNEY_IDS)
    local gouge      = AddCD("gouge", GOUGE_IDS)
    local coldblood     = AddCD("coldblood", COLDBLOOD_IDS)         -- Assassination talent
    local ghostlystrike = AddCD("ghostlystrike", GHOSTSTRIKE_IDS)  -- Subtlety talent
    local premeditation = AddCD("premeditation", PREMEDITATION_IDS)-- Subtlety talent
    local preparation   = AddCD("preparation", PREPARATION_IDS)    -- Subtlety talent
    -- Death Mark (Subtlety, WoW: Forever). Only built if this client knows the spell.
    local deathmark = SpellName(RR.DEATHMARK_ID) and AddCD("deathmark", { RR.DEATHMARK_ID })
    -- Buff cooldowns: show a red spinning "active" phase for the buff's duration first.
    AddActiveFX(evasion, 15)       -- Evasion: 15s buff
    AddActiveFX(sprint, 15)        -- Sprint: 15s buff (all ranks)
    AddActiveFX(bladeflurry, 15)   -- Blade Flurry: 15s buff, 2 min cooldown
    AddActiveFX(adrenaline, 15)    -- Adrenaline Rush: 15s buff, 5 min cooldown
    AddActiveFX(ghostlystrike, 7)  -- Ghostly Strike: its effect lasts 7s
    -- Cold Blood: the buff lasts until your next attack uses it, and only then does the
    -- cooldown start (see ArmUntilUsed). Red comets with no countdown until then.
    AddActiveFX(coldblood, nil)
    coldblood.untilUsed = true
    if deathmark then AddActiveFX(deathmark, 6) end   -- Death Mark: pays out after 6s
    -- Shank: with the Venom talent it strengthens your poisons for 6s; without it there's
    -- no buff to count down, so the icon goes straight to the cooldown.
    AddActiveFX(shank, 6)
    shank.activeIf = function()
        local id = RR.VENOM_ID
        return ((IsPlayerSpell and IsPlayerSpell(id)) or (IsSpellKnown and IsSpellKnown(id))) and true or false
    end

    -- Racial abilities (see RACIALS): only the ones this character actually has get an
    -- icon (your race never changes), so other races' racials don't clutter arrange mode.
    -- Buff racials get the red "active" phase; the rest are cooldown-only.
    local racials = {}
    for _, r in ipairs(RACIALS) do
        local id = r.id
        if (IsPlayerSpell and IsPlayerSpell(id)) or (IsSpellKnown and IsSpellKnown(id)) then
            local o = AddCD(r.key, { id })
            if r.dur then AddActiveFX(o, r.dur) end
            racials[#racials + 1] = o
        end
    end
    f.bar, f.text, f.cp, f.snd = bar, text, cp, snd
    f.icons = { snd, evasion, vanish, kick, shank, sprint, bladeflurry, adrenaline, blind, kidney, gouge,
                coldblood, ghostlystrike, premeditation, preparation }
    f.cooldowns = { evasion, vanish, kick, shank, sprint, bladeflurry, adrenaline, blind, kidney, gouge,
                    coldblood, ghostlystrike, premeditation, preparation }
    if deathmark then
        f.icons[#f.icons + 1] = deathmark
        f.cooldowns[#f.cooldowns + 1] = deathmark
    end
    for _, o in ipairs(racials) do
        f.icons[#f.icons + 1] = o
        f.cooldowns[#f.cooldowns + 1] = o
    end
    f.iconByKey = {}
    for _, o in ipairs(f.icons) do f.iconByKey[o.key] = o end

    for _, o in ipairs(f.icons) do WireIconDrag(f, o) end
    -- Map every rank of each tracked ability to its icon, so a cast of ANY rank triggers
    -- the right swipe (sidesteps the unreliable IsSpellKnown rank guessing).
    f.cdByCast = {}
    -- A racial's cast can report a different spell ID than its spellbook entry, so racials
    -- are also matched by (localized) spell name as a fallback.
    f.cdByName = {}
    for _, o in ipairs(racials) do
        if o.label then f.cdByName[o.label] = o end
    end
    for _, o in ipairs(f.cooldowns) do
        for _, id in ipairs(o.ids) do f.cdByCast[id] = o end
        WireCooldownDone(o)
    end
    BuildCustomIcons(f)   -- the player's own spells / items (wired as they're made)
    ReconcileOrder(f)
    ReconcileLayout(f)
    LayoutIcons(f)   -- position only the learned abilities, in the saved order
    return f
end

local function UpdateEnergy(f)
    local cur, max = GetEnergy()
    f.bar:SetMinMaxValues(0, max)
    f.bar:SetValue(cur)
    f.text:SetText(cur)
end

-- Health bar colour by health left: green when healthy, fading through orange at 50%
-- to full red at 20% and below.
local HP_GREEN  = { 0.18, 0.78, 0.22 }
local HP_ORANGE = { 1.00, 0.50, 0.08 }
local HP_RED    = { 0.90, 0.15, 0.12 }
local HP_LOW, HP_MID = 0.20, 0.50

local function Blend(a, b, t)
    return a[1] + (b[1] - a[1]) * t, a[2] + (b[2] - a[2]) * t, a[3] + (b[3] - a[3]) * t
end

local function HealthColor(p)
    if p <= HP_LOW then return HP_RED[1], HP_RED[2], HP_RED[3] end
    if p < HP_MID then return Blend(HP_RED, HP_ORANGE, (p - HP_LOW) / (HP_MID - HP_LOW)) end
    return Blend(HP_ORANGE, HP_GREEN, math.min(1, (p - HP_MID) / (1 - HP_MID)))
end

-- The same green -> orange -> red scale as a colour curve, for the game's own
-- UnitHealthPercent to evaluate when health is hidden from addons. Built once; false if
-- this client has no colour curves.
local hpCurve
local function HealthCurve()
    if hpCurve == nil then
        hpCurve = false
        if C_CurveUtil and C_CurveUtil.CreateColorCurve and CreateColor then
            local ok, c = pcall(function()
                local c = C_CurveUtil.CreateColorCurve()
                if c.SetType and Enum and Enum.LuaCurveType then c:SetType(Enum.LuaCurveType.Linear) end
                c:AddPoint(0,      CreateColor(HP_RED[1], HP_RED[2], HP_RED[3]))
                c:AddPoint(HP_LOW, CreateColor(HP_RED[1], HP_RED[2], HP_RED[3]))
                c:AddPoint(HP_MID, CreateColor(HP_ORANGE[1], HP_ORANGE[2], HP_ORANGE[3]))
                c:AddPoint(1,      CreateColor(HP_GREEN[1], HP_GREEN[2], HP_GREEN[3]))
                return c
            end)
            if ok and c then hpCurve = c end
        end
    end
    return hpCurve or nil
end

-- 0..1 -> 0..100, for the game to turn hidden health into a percentage. false if this
-- client has no number curves.
local pctCurve
local function PercentCurve()
    if pctCurve == nil then
        pctCurve = false
        if C_CurveUtil and C_CurveUtil.CreateCurve then
            local ok, c = pcall(function()
                local c = C_CurveUtil.CreateCurve()
                if c.SetType and Enum and Enum.LuaCurveType then c:SetType(Enum.LuaCurveType.Linear) end
                c:AddPoint(0, 0)
                c:AddPoint(1, 100)
                return c
            end)
            if ok and c then pctCurve = c end
        end
    end
    return pctCurve or nil
end

-- The number on the health bar: the health itself, or (option) a percentage. Hidden
-- health (in combat) is turned into a percentage by the game; if that can't be done, the
-- plain number shows instead.
local function SetHealthText(f, hp, maxHp)
    if RR.db.textPercent then
        if not IsSecret(hp) and not IsSecret(maxHp) then
            if maxHp and maxHp > 0 then
                f.healthText:SetText(math.floor(hp / maxHp * 100 + 0.5) .. "%")
                return
            end
        else
            local curve = UnitHealthPercent and PercentCurve()
            if curve and pcall(function()
                f.healthText:SetFormattedText("%.0f%%", UnitHealthPercent("player", false, curve))
            end) then
                return
            end
        end
    end
    f.healthText:SetText(hp)
end

local function SetHealthRGB(f, r, g, b)
    f.health:GetStatusBarTexture():SetVertexColor(r, g, b)
end

-- Colour the health bar by health left, by whichever route this client allows:
-- plain numbers -> our own maths; hidden health -> the game evaluates our colour curve;
-- failing that, the bar's fill width.
local function ColorHealth(f, hp, maxHp)
    if not (issecretvalue and (issecretvalue(hp) or issecretvalue(maxHp))) then
        if maxHp and maxHp > 0 then
            SetHealthRGB(f, HealthColor(math.max(0, math.min(1, hp / maxHp))))
        end
        return
    end
    local curve = UnitHealthPercent and HealthCurve()
    if curve then
        local ok = pcall(function()
            local color = UnitHealthPercent("player", false, curve)
            SetHealthRGB(f, color:GetRGB())
        end)
        if ok then return end
    end
    local w = f.health:GetStatusBarTexture():GetWidth()
    if issecretvalue(w) then return end
    SetHealthRGB(f, HealthColor(math.max(0, math.min(1, w / f.health:GetWidth()))))
end

-- Health values are handed to the bar and text untouched, so this stays safe even when
-- the client makes them secret.
function UpdateHealth(f)   -- forward-declared above (the options checkbox uses it)
    if not f.health:IsShown() then return end
    local maxHp = UnitHealthMax("player")
    f.health:SetMinMaxValues(0, maxHp)
    local hp = UnitHealth("player")
    f.health:SetValue(hp)
    SetHealthText(f, hp, maxHp)
    -- Incoming heals (see BuildUI). Handed straight to the bar; a plain "none" (nil) is
    -- shown as 0, a hidden value is passed on untouched.
    local inc = f.health.incoming
    if inc then
        inc:SetMinMaxValues(0, maxHp)
        local amount = UnitGetIncomingHeals and UnitGetIncomingHeals("player")
        if IsSecret(amount) then
            inc:SetValue(amount)
        else
            inc:SetValue(amount or 0)
        end
    end
    ColorHealth(f, hp, maxHp)
    -- Re-check once on the next frame, after the bar has settled.
    f.health:SetScript("OnUpdate", function(self)
        self:SetScript("OnUpdate", nil)
        ColorHealth(f, hp, maxHp)
    end)
end

local function UpdateCP(f, retarget)
    -- The value goes to the pips (and the "maxed" bars over them) exactly as it comes: no
    -- comparison, arithmetic or boolean test, so it's safe whatever the client hides.
    local v = GetCP()
    for _, s in ipairs(f.cpBars) do s:SetValue(v) end
    RR.NoteComboPoints(v, retarget)
    MeasureCP(v, retarget)
end

-- "Not enough energy": tint the icon blue, like the game's action buttons. Checked for
-- the rank you know (remembered per icon until your spells change).
local NO_POWER_COLOR = { 0.5, 0.5, 1.0 }
local noPowerC, normalC
local function UpdateUsable(f)
    if not (f.icons and C_Spell and C_Spell.IsSpellUsable) then return end
    if CreateColor and not noPowerC then
        noPowerC = CreateColor(NO_POWER_COLOR[1], NO_POWER_COLOR[2], NO_POWER_COLOR[3], 1)
        normalC = CreateColor(1, 1, 1, 1)
    end
    for _, o in ipairs(f.icons) do
        if o:IsShown() and not o.itemID and o.ids and o.ids[1] then
            local id = o.usableID
            if not id then
                id = KnownID(o.ids)
                o.usableID = id
            end
            local ok, _, noPower = pcall(C_Spell.IsSpellUsable, id)
            if not ok then
                o.icon:SetVertexColor(1, 1, 1)
            elseif IsSecret(noPower) then
                if o.icon.SetVertexColorFromBoolean and noPowerC then
                    pcall(o.icon.SetVertexColorFromBoolean, o.icon, noPower, noPowerC, normalC)
                end
            elseif noPower then
                o.icon:SetVertexColor(NO_POWER_COLOR[1], NO_POWER_COLOR[2], NO_POWER_COLOR[3])
            else
                o.icon:SetVertexColor(1, 1, 1)
            end
        end
    end
end

-- Cooldowns are tracked by the ability's CAST, not by polling: polling GetSpellCooldown
-- picks up the 1.5s global cooldown too (which is SECRET in combat, so it can't be
-- filtered out), making on-GCD abilities like Kick misbehave. Instead, when a tracked
-- spell is cast we read ITS cooldown once and start the swipe. The value may be plain or
-- secret; SetCooldown accepts both. The swipe runs to completion so OnCooldownDone fires
-- the ready-flash (we never Clear() it mid-run, which would preempt the flash).
-- Display a spell's cooldown on the icon. In-combat cooldown values are SECRET and plain
-- SetCooldown rejects them, so we use the sanctioned secret-safe path:
-- C_Spell.GetSpellCooldownDuration -> a Duration object -> SetCooldownFromDurationObject.
-- Falls back to plain SetCooldown only when that API is missing (readable values).
function SetCooldownSwipe(o, id)   -- forward-declared above (BuildUI's cooldown-done uses it)
    -- Custom items: the item's own cooldown (SetCooldown takes it plain or secret); if
    -- that can't be shown, fall back to the item's use spell below.
    if o.itemID then
        local start, dur = GetItemCD(o.itemID)
        if start and pcall(o.cd.SetCooldown, o.cd, start, dur) then return true end
        id = o.ids and o.ids[1]
        if not id then return false end
    end
    if C_Spell and C_Spell.GetSpellCooldownDuration and o.cd.SetCooldownFromDurationObject then
        local d = C_Spell.GetSpellCooldownDuration(id)
        if d then
            local ok = pcall(o.cd.SetCooldownFromDurationObject, o.cd, d)
            if ok then return true end
        end
    end
    local start, dur = GetCooldown(id)
    return pcall(o.cd.SetCooldown, o.cd, start, dur)
end

-- A spell's cooldown as plain values: duration, and whether it's actually ticking
-- (false while it waits, e.g. Stealth's while you're stealthed). nil if secret/unknown.
local function PlainCooldown(id)
    local dur, enabled
    if C_Spell and C_Spell.GetSpellCooldown then
        local info = C_Spell.GetSpellCooldown(id)
        if info then dur, enabled = info.duration, info.isEnabled end
    elseif GetSpellCooldown then
        local _, d, e = GetSpellCooldown(id)
        dur, enabled = d, (e ~= 0 and e ~= false)
    end
    if dur == nil or IsSecret(dur) or IsSecret(enabled) then return nil end
    return dur, enabled ~= false
end

-- Has this spell's real cooldown started (ticking, and longer than a global cooldown)?
-- nil when it can't be told (secret values).
local function CooldownStarted(id)
    local dur, ticking = PlainCooldown(id)
    if dur == nil then return nil end
    return ticking and dur > 1.5
end

-- A buff that lasts until it's used, with the cooldown starting only then (Cold Blood):
-- the red comets show, with no countdown and no swipe, until UseUpBuff.
local function ArmUntilUsed(o, castID)
    o.running, o.phase, o.castID, o.activeUntil = true, "active", castID, nil
    o.pendingCD = nil
    if o.cd.Clear then o.cd:Clear() end
    SetActiveFX(o, true)
end

-- The buff was just used: the cooldown starts. When the cooldown can be read and still
-- hasn't started, that attack didn't use the buff after all, so it stays up.
local function UseUpBuff(o)
    if not (o.untilUsed and o.phase == "active") then return end
    o.phase = "cd"
    SetActiveFX(o, false)
    C_Timer.After(0.2, function()
        if o.phase ~= "cd" then return end
        if CooldownStarted(o.castID) == false then
            ArmUntilUsed(o, o.castID)
        else
            SetCooldownSwipe(o, o.castID)
        end
    end)
end

local function StartCooldownSwipe(o, castID)
    -- Defer a frame so the cooldown is registered after the cast succeeds.
    C_Timer.After(0.05, function()
        -- When the cooldown can be read (plain values; items show their own cooldown):
        if not o.itemID then
            local dur, ticking = PlainCooldown(castID)
            if dur and not ticking then
                -- Paused until something ends, e.g. Stealth's starts when stealth breaks:
                -- wait for it (see CheckPendingCooldowns).
                o.pendingCD, o.running = castID, false
                if o.cd.Clear then o.cd:Clear() end
                return
            end
            -- No real cooldown at all (just the global one, e.g. a custom Sinister
            -- Strike): nothing to show, and no "ready" flash.
            if dur and dur <= 1.5 then return end
        end
        o.running, o.castID = true, castID
        SetCooldownSwipe(o, castID)
    end)
end

-- Start the swipe on icons whose cooldown began after the cast. Called when stealth
-- breaks (the cooldown starts then, so no reading is needed) and on cooldown updates
-- (once it's actually ticking and longer than a global cooldown).
local function CheckPendingCooldowns(f, stealthEnded)
    if not f.cooldowns then return end
    for _, o in ipairs(f.cooldowns) do
        local id = o.pendingCD
        -- Cold Blood used by an attack not on the list (seen once the cooldown is readable).
        if o.untilUsed and o.phase == "active" and o.castID and CooldownStarted(o.castID) then
            UseUpBuff(o)
        end
        if id then
            if stealthEnded or CooldownStarted(id) then
                o.pendingCD = nil
                o.running, o.castID = true, id
                SetCooldownSwipe(o, id)
            end
        end
    end
end

-- Preparation (or anything else that resets cooldowns) would leave the icons counting
-- down cooldowns that are already over. So re-read every running icon from the game: one
-- that was reset is cleared with a "ready" flash, the rest carry on as they were. When
-- the values are hidden (in combat) the icon simply shows whatever the game reports.
local function ResyncCooldowns(f, skip)
    if not f.cooldowns then return end
    for _, o in ipairs(f.cooldowns) do
        if o ~= skip and o.running and o.phase ~= "active" and (o.itemID or o.castID) then
            local started
            if o.itemID then
                local _, dur = GetItemCD(o.itemID)
                if dur ~= nil and not IsSecret(dur) then started = dur > 1.5 end
            else
                started = CooldownStarted(o.castID)
            end
            if started == false then
                o.running, o.phase = false, nil
                if o.cd.Clear then o.cd:Clear() end
                if o.flash then o.flash:Play() end
            else
                SetCooldownSwipe(o, o.castID)
            end
        end
    end
end

-- Dying ends your buffs: stop the Slice and Dice timer and the red "active" countdowns
-- (those icons go on to show their cooldown).
local StopSnD
local function EndBuffTimers(f)
    StopSnD(f)
    for _, o in ipairs(f.cooldowns or {}) do
        if o.phase == "active" then
            o.phase = "cd"
            SetActiveFX(o, false)
            SetCooldownSwipe(o, o.castID)
        end
    end
end

-- At login, catch any tracked ability ALREADY on cooldown. Uses the Duration object's
-- IsZero() to tell whether it's on cooldown (gated by HasSecretValues so a secret can't
-- throw); a secret value means we can't tell, so assume it's running and show it.
local function PollCooldown(o)
    if o.running then return end
    if o.itemID then
        -- Items: on cooldown if its duration is longer than a global cooldown (a secret
        -- value means we can't tell, so show it).
        local ok, onCD = pcall(function()
            local _, dur = GetItemCD(o.itemID)
            if IsSecret(dur) then return true end
            return (dur or 0) > 1.5
        end)
        if ok and onCD then
            o.running = true
            SetCooldownSwipe(o)
        end
        return
    end
    if not o.ids then return end
    if not (C_Spell and C_Spell.GetSpellCooldownDuration) then return end
    for _, id in ipairs(o.ids) do
        local d = C_Spell.GetSpellCooldownDuration(id)
        if d then
            local ok, onCD = pcall(function()
                if d.HasSecretValues and d:HasSecretValues() then return true end
                if d.IsZero then return not d:IsZero() end
                return false
            end)
            if ok and onCD then
                local dur, ticking = PlainCooldown(id)
                if o.untilUsed and dur and not ticking then
                    ArmUntilUsed(o, id)   -- Cold Blood is up and not used yet (e.g. a /reload)
                    return
                end
                o.running, o.castID = true, id
                SetCooldownSwipe(o, id)
                return
            end
        end
    end
end

local function PollCooldowns(f)
    if not f.cooldowns then return end
    for _, o in ipairs(f.cooldowns) do PollCooldown(o) end
end

-- Start the SnD countdown from an estimated (non-secret) duration.
local function StartSnD(f, dur)
    f.snd:SetAlpha(1)
    f.snd.expires = GetTime() + dur   -- OnUpdate dims at this time
    f.snd.cd:SetCooldown(GetTime(), dur)
end

-- Reset to the inactive (dim) state; used at login before any cast, and when you die.
function StopSnD(f)   -- declared above (EndBuffTimers uses it)
    f.snd:SetAlpha(0.35)
    f.snd.expires = nil
    if f.snd.cd.Clear then f.snd.cd:Clear() end
end

function ApplyPosition(f)   -- forward-declared above (options reset button uses it)
    local pos = RR.db.position or RR.defaults.position
    f:ClearAllPoints()
    f:SetPoint(pos.point or "CENTER", UIParent, pos.relativePoint or "CENTER", pos.x or 0, pos.y or 0)
end

-- Show/hide the health, energy and combo-point bars per the options and stack the shown
-- ones in the saved order. The frame keeps a FIXED height (room for all three bars) and
-- the stack sits on its bottom edge, so the cooldown icons below never move when a bar is
-- turned on or off; the bars just grow or shrink upward. The backing panel refits around
-- the shown bars.
function ApplyBarVisibility(f)   -- forward-declared above (the options checkboxes use it)
    local bars     = { cp = f.cp, energy = f.bar, health = f.health }
    local outlines = { cp = f.cpOutline, energy = f.barOutline, health = f.healthOutline }
    local order = BarOrder()
    local top, below   -- topmost shown bar, and the bar placed just before (beneath) it
    local bottom
    for idx = #order, 1, -1 do   -- bottom-up
        local k = order[idx]
        local b, show = bars[k], BarShown(k)
        b:SetShown(show); outlines[k]:SetShown(show)
        if show then
            b:ClearAllPoints()
            if below then
                b:SetPoint("BOTTOM", below, "TOP", 0, GAP)
            else
                b:SetPoint("BOTTOM", f, "BOTTOM", 0, 0)
                bottom = b
            end
            below, top = b, b
        end
    end
    -- Icons placed above the bars sit on the topmost shown bar, so re-place them.
    f.topBar = top
    if RR.db.layout and RR.db.layout.above then LayoutIcons(f) end
    f.panel:SetShown(top ~= nil); f.panelOutline:SetShown(top ~= nil)
    if f.mover then f.mover:SetShown(not RR.db.locked and top ~= nil) end
    if top then
        f.panel:ClearAllPoints()
        f.panel:SetPoint("TOPLEFT", top, "TOPLEFT", -1, 1)
        f.panel:SetPoint("BOTTOMRIGHT", bottom, "BOTTOMRIGHT", 1, -1)
    end
end

-- "Show only in combat": hide the bars + icons outside combat. Stealth does NOT count:
-- players use the bars appearing as their "in combat" signal. They also show while
-- unlocked or while the layout editor is open, so they can be positioned and previewed.
-- The poison icons are NOT affected (poisons are applied out of combat; they keep their
-- own toggle).
local inCombat = false
function UpdateCombatVisibility(f)   -- forward-declared above
    local show = not RR.db.combatOnly or inCombat or not RR.db.locked or RR.editing
    f:SetShown(show and true or false)
end

function SetLocked(f, locked)   -- forward-declared above (options Lock button uses it)
    RR.db.locked = locked
    f:EnableMouse(not locked)
    -- Icons take the mouse while unlocked (dragging one moves the tracker); locked, clicks
    -- pass straight through them.
    for _, o in ipairs(f.icons) do o:EnableMouse(not locked) end
    -- Unlocked, every movable piece gets a labelled outline (the Riposte spot and the Well
    -- Fed warning look after their own) and the energy bar turns blue.
    if f.mover then f.mover:SetShown(not locked and f.topBar ~= nil) end   -- no bars shown: nothing to outline
    if f.poisonMover then f.poisonMover:SetShown(not locked) end
    if locked then
        f.bar:SetStatusBarColor(1.0, 0.85, 0.10)
    else
        f.bar:SetStatusBarColor(0.10, 0.60, 1.00)   -- blue tint = "movable"
        print("|cff00ff88RogueResources:|r unlocked: drag the outlined boxes to move them, then /rr lock.")
    end
    UpdatePoisons(f)   -- (dis)arm the click-to-apply macros for the new lock state
    PlaceRiposte(f)             -- its own spot shows (and drags) while unlocked
    if f.wellFed then
        if locked then f.wellFed:Hide() end   -- its unlocked preview ends; the real check decides
        UpdateWellFed(f)
    end
    RR.UpdateDR(f)              -- its row shows placeholders while unlocked
    UpdateCombatVisibility(f)   -- unlocked always shows (so it can be moved)
end

-- ---------------------------------------------------------------------------
-- Wiring
-- ---------------------------------------------------------------------------
local frame
local ev = CreateFrame("Frame")
ev:RegisterEvent("PLAYER_LOGIN")   -- DB is seeded here; SVs aren't ready at ADDON_LOADED
-- This client runs the retail engine: energy AND combo points are both player
-- powers delivered through UNIT_POWER_UPDATE (the classic UNIT_COMBO_POINTS event
-- doesn't exist here and errors on registration). UNIT_POWER_FREQUENT carries the
-- smooth energy-regen ticks. PLAYER_TARGET_CHANGED is kept only to redraw on
-- retarget, since CP now lives on the player, not the target.
ev:RegisterUnitEvent("UNIT_POWER_UPDATE", "player")
ev:RegisterUnitEvent("UNIT_POWER_FREQUENT", "player")
ev:RegisterUnitEvent("UNIT_HEALTH", "player")      -- optional health bar
ev:RegisterUnitEvent("UNIT_MAXHEALTH", "player")
pcall(ev.RegisterUnitEvent, ev, "UNIT_HEAL_PREDICTION", "player")   -- incoming heals
ev:RegisterEvent("PLAYER_TARGET_CHANGED")
-- UNIT_SPELLCAST_SUCCEEDED reports the non-secret cast spellID -- the trigger for BOTH
-- the SnD estimate and the cooldown swipes.
ev:RegisterUnitEvent("UNIT_SPELLCAST_SUCCEEDED", "player")
-- Cooldowns that start after their cast (Stealth starts when stealth breaks).
pcall(ev.RegisterEvent, ev, "UPDATE_STEALTH")
ev:RegisterEvent("SPELL_UPDATE_COOLDOWN")
-- A spell became usable / unusable: the blue "not enough energy" tint on the icons.
ev:RegisterEvent("SPELL_UPDATE_USABLE")
-- Re-lay-out the icon row when spells are learned/leveled, so newly-learned abilities
-- (Vanish, Blade Flurry, Adrenaline Rush, ...) appear and unknown ones stay hidden.
ev:RegisterEvent("SPELLS_CHANGED")
-- Reveal the poison tracker when the rogue reaches the level that unlocks Poisons.
ev:RegisterEvent("PLAYER_LEVEL_UP")
-- Entering / leaving combat, for the "Show only in combat" option.
ev:RegisterEvent("PLAYER_REGEN_DISABLED")
ev:RegisterEvent("PLAYER_REGEN_ENABLED")
-- Buff changes, death and coming back to life: the optional Well Fed warning.
ev:RegisterUnitEvent("UNIT_AURA", "player")
ev:RegisterEvent("PLAYER_DEAD")
ev:RegisterEvent("PLAYER_ALIVE")
ev:RegisterEvent("PLAYER_UNGHOST")
-- Weapon poison changes: applying/removing a poison and swapping weapons.
ev:RegisterUnitEvent("UNIT_INVENTORY_CHANGED", "player")   -- not party members' gear
ev:RegisterEvent("PLAYER_EQUIPMENT_CHANGED")
-- Localized poison names resolve from item ids as those items get cached.
ev:RegisterEvent("GET_ITEM_INFO_RECEIVED")
pcall(ev.RegisterEvent, ev, "BAG_UPDATE_DELAYED")   -- custom items entering / leaving the bags
-- Talent changes (re-detect Improved Slice and Dice). Not every client has all of these,
-- and registering an unknown event errors, so each is pcall-guarded.
local TALENT_EVENTS = { "CHARACTER_POINTS_CHANGED", "PLAYER_TALENT_UPDATE", "ACTIVE_TALENT_GROUP_CHANGED",
                        "TRAIT_CONFIG_UPDATED", "TRAIT_NODE_CHANGED" }
local isTalentEvent = {}
for _, e in ipairs(TALENT_EVENTS) do
    isTalentEvent[e] = true
    pcall(ev.RegisterEvent, ev, e)
end
-- Belt-and-suspenders: persist the frame position on logout/reload too, so it never
-- reverts even if an OnDragStop was somehow missed.
ev:RegisterEvent("PLAYER_LOGOUT")

-- ---------------------------------------------------------------------------
-- The cooldown layout (its rows, the icon order and what's hidden) is kept per spec: the
-- active talent loadout. Everything else is shared by both specs. RR.db.layout / iconOrder
-- / iconEnabled always hold the current spec's; RR.db.specLayouts keeps every spec's.
-- ---------------------------------------------------------------------------
local function SpecKey()
    if C_ClassTalents and C_ClassTalents.GetActiveConfigID then
        local ok, id = pcall(C_ClassTalents.GetActiveConfigID)
        if ok and id and not IsSecret(id) then return "c" .. id end
    end
    local get = GetActiveTalentGroup or (C_SpecializationInfo and C_SpecializationInfo.GetActiveSpecGroup)
    if get then
        local ok, g = pcall(get)
        if ok and g and not IsSecret(g) then return "g" .. g end
    end
    return nil   -- can't tell (yet)
end

local function StoreSpecLayout()
    if not RR.specKey then return end
    if type(RR.db.specLayouts) ~= "table" then RR.db.specLayouts = {} end
    RR.db.specLayouts[RR.specKey] = { layout = RR.db.layout, iconOrder = RR.db.iconOrder,
                                      iconEnabled = RR.db.iconEnabled }
end

-- Use the layout of the spec you're in (at login, and when you switch). A spec seen for
-- the first time starts from a copy of the one you were using.
local function LoadSpecLayout(f)
    local key = SpecKey()
    if not key or key == RR.specKey then return end
    StoreSpecLayout()
    local saved = type(RR.db.specLayouts) == "table" and RR.db.specLayouts[key]
    if type(saved) == "table" then
        RR.db.layout, RR.db.iconOrder = saved.layout, saved.iconOrder
        RR.db.iconEnabled = type(saved.iconEnabled) == "table" and saved.iconEnabled or {}
    elseif RR.specKey then
        local copy = RR.CopySettings({ layout = RR.db.layout, iconOrder = RR.db.iconOrder,
                                       iconEnabled = RR.db.iconEnabled })
        RR.db.layout, RR.db.iconOrder, RR.db.iconEnabled = copy.layout, copy.iconOrder, copy.iconEnabled or {}
    end
    RR.specKey = key
    StoreSpecLayout()
    if f and f.iconByKey then
        ReconcileOrder(f)
        ReconcileLayout(f)
        LayoutIcons(f)
        if f.layoutEditor and f.layoutEditor:IsShown() then f.layoutEditor.Refresh() end
    end
end

function RR.RunUsable()
    RR.usableQueued = nil
    if frame then UpdateUsable(frame) end
end

ev:SetScript("OnEvent", function(self, event, arg1, arg2, arg3)
    if event == "PLAYER_LOGIN" then
        -- Rogue-only: this addon tracks rogue resources, so on any other class we build
        -- nothing and drop all events (the folder can sit installed on an alt harmlessly).
        local _, class = UnitClass("player")
        if class ~= "ROGUE" then
            self:UnregisterAllEvents()
            return
        end
        -- Seed the DB HERE, not at ADDON_LOADED: on this client SavedVariables aren't
        -- loaded until after ADDON_LOADED, so touching the global that early would
        -- replace it with defaults and make the client skip loading the real saved
        -- data. By PLAYER_LOGIN the saved values are present.
        -- Settings are saved per character (RogueResourcesCharDB). The account-wide table
        -- keeps the Pick Pocket totals and a copy of the settings last used, which a
        -- character with none of its own starts from -- so characters from before settings
        -- were per character keep what they had.
        local account = RogueResourcesDB
        local freshInstall = (account == nil and RogueResourcesCharDB == nil)
        if type(account) ~= "table" then
            account = {}
            RogueResourcesDB = account
        end
        if type(RogueResourcesCharDB) ~= "table" then
            RogueResourcesCharDB = RR.CopySettings(account)
        end
        RR.db = ApplyDefaults(RR.defaults, RogueResourcesCharDB)
        -- One time only: the bar frame grew taller (room for the health bar). Move an older
        -- saved position so the frame's bottom edge, and the icon row under it, stays where
        -- it was. Fresh installs start on the new layout and skip this.
        if not RR.db.tallFrame then
            local pos = RR.db.position
            if not freshInstall and pos and pos.point then
                local d = FRAME_H - OLD_FRAME_H
                if pos.point:find("TOP") then
                    pos.y = (pos.y or 0) + d
                elseif not pos.point:find("BOTTOM") then
                    pos.y = (pos.y or 0) + d / 2
                end
            end
            RR.db.tallFrame = true
        end
        RR.db.sndAuto = nil         -- retired settings: the talent rank is always
        RR.db.minimapHidden = nil   -- read now, and the minimap button always shows
        LoadSpecLayout()            -- this spec's cooldown layout (the icons are built below)
        RefreshSpellSets()      -- re-resolve spell names now that the spellbook is loaded
        RR.bagsDirty = true     -- the bags weren't loaded when the file ran
        RefreshPoisonNames()    -- re-resolve localized poison names
        UpdateAutoSndMult()     -- detect the Improved Slice and Dice talent rank
        frame = BuildUI()
        BuildRiposte(frame)         -- the Riposte proc's own spot (placed by SetLocked below)
        BuildWellFed(frame)         -- the optional "Well Fed missing" warning
        RR.BuildDR(frame)           -- the optional diminishing-returns icons
        BuildSettingsPanel(frame)   -- register the Options -> AddOns panel up front
        BuildMinimapButton(frame)
        RegisterAddonCompartment(frame)
        ApplyScale(frame)
        ApplyPosition(frame)
        -- The poison buttons are secure frames, which the game won't let addons create or
        -- place mid-combat (a /reload in a fight): then build them once combat ends.
        local function SetupPoisonFrame()
            BuildPoisonFrame(frame)
            ApplyScale(frame)
            ApplyPoisonPosition(frame)
            frame.poisonFrame:SetShown(PoisonsAvailable() and not RR.db.poisonHidden)
            frame.poisonMover:SetShown(not RR.db.locked)
            UpdatePoisons(frame)
        end
        if InCombatLockdown and InCombatLockdown() then
            local waiter = CreateFrame("Frame")
            waiter:RegisterEvent("PLAYER_REGEN_ENABLED")
            waiter:SetScript("OnEvent", function(w)
                w:UnregisterAllEvents()
                SetupPoisonFrame()
            end)
        else
            SetupPoisonFrame()
        end
        ApplyBarVisibility(frame)   -- health / energy / combo bar toggles and order
        UpdateHealth(frame)
        inCombat = UnitAffectingCombat("player") and true or false   -- e.g. /reload mid-fight
        SetLocked(frame, RR.db.locked)   -- also applies "only in combat"
        UpdateEnergy(frame)
        UpdateCP(frame)
        StopSnD(frame)   -- start inactive until the first SnD cast
        PollCooldowns(frame)   -- catch anything already on cooldown at login
        UpdatePoisons(frame)
        UpdateWellFed(frame)
        RR.StartPickpocket()   -- the Pick Pocket earnings counter
        RR.StartDR(frame)      -- your crowd control, for the diminishing-returns icons
        UpdateUsable(frame)
        -- Poll poisons periodically: expiry has no event, so keep the timer/state fresh.
        if C_Timer and C_Timer.NewTicker then
            C_Timer.NewTicker(2, function()
                if frame then
                    UpdatePoisons(frame); UpdateWellFed(frame); UpdateHealth(frame)
                    RR.TickDR(frame)
                end
            end)
            -- A parry sends no event addons can use, so check for the Riposte proc often.
            C_Timer.NewTicker(0.1, function()
                if frame then
                    UpdateRiposte(frame)
                    -- The game announces combo points only when your total changes. One
                    -- left on the last mob, then one on a new mob, is no change, so the
                    -- target's points are also re-read here. Not right after a target
                    -- change, which has its own read (and isn't a spend).
                    local _, _, retargeted = RR.ComboTimes()
                    if GetTime() - retargeted >= 0.1 then UpdateCP(frame) end
                end
            end)
        end
        return
    end

    if event == "PLAYER_LOGOUT" then
        if frame then
            local p, _, rp, x, y = frame:GetPoint()
            if p then RR.db.position = { point = p, relativePoint = rp, x = x, y = y } end
            StoreSpecLayout()
            -- Leave a copy of this character's settings with the account, for a character
            -- that has none yet to start from.
            local account = RogueResourcesDB
            if type(account) == "table" then
                for k in pairs(account) do
                    if k ~= "pickpocket" then account[k] = nil end
                end
                for k, v in pairs(RR.CopySettings(RR.db)) do account[k] = v end
            end
        end
        return
    end

    if not frame then return end
    if event == "UNIT_HEALTH" or event == "UNIT_MAXHEALTH" or event == "UNIT_HEAL_PREDICTION" then
        UpdateHealth(frame)
    elseif event == "UNIT_POWER_UPDATE" or event == "UNIT_POWER_FREQUENT" then
        -- arg2 names the power that changed. Energy ticks many times a second, so once the
        -- client has been seen to announce combo points by name, an energy tick refreshes
        -- only the energy bar. Until then (or for anything unnamed) both are refreshed.
        local kind = arg2
        if IsSecret(kind) or type(kind) ~= "string" then kind = nil end
        if kind == "COMBO_POINTS" then
            RR.cpEvents = true
            UpdateCP(frame)
        elseif kind == "ENERGY" and RR.cpEvents then
            UpdateEnergy(frame)
        else
            UpdateEnergy(frame)
            UpdateCP(frame)
        end
    elseif event == "PLAYER_REGEN_DISABLED" or event == "PLAYER_REGEN_ENABLED" then
        inCombat = (event == "PLAYER_REGEN_DISABLED")
        if not inCombat then
            UpdateWellFed(frame)   -- buffs readable again
            -- Health is readable again too: re-colour the health bar now, or a colour from
            -- mid-fight could stick when you're already at full health (no change, no event).
            UpdateHealth(frame)
            ResyncCooldowns(frame)   -- cooldowns are readable again: put right any that were reset mid-fight
        elseif frame.wellFed then
            frame.wellFed:Hide()   -- nothing to do about it mid-fight
        end
        UpdateCombatVisibility(frame)
    elseif event == "UNIT_AURA" or event == "PLAYER_DEAD" or event == "PLAYER_ALIVE"
        or event == "PLAYER_UNGHOST" then
        if event == "PLAYER_DEAD" then EndBuffTimers(frame) end
        UpdateWellFed(frame)
    elseif event == "SPELLS_CHANGED" then
        -- It often fires several times in a row: handle the burst once.
        if not RR.spellsQueued then
            RR.spellsQueued = true
            C_Timer.After(0.2, function()
                RR.spellsQueued = nil
                for _, o in ipairs(frame.icons) do o.usableID = nil end   -- a new rank may be known
                LoadSpecLayout(frame)   -- a spec switch can arrive as this alone
                LayoutIcons(frame)      -- show/hide icons as abilities are learned
                UpdateUsable(frame)
                if frame.layoutEditor and frame.layoutEditor:IsShown() then frame.layoutEditor.Refresh() end
                PollCooldowns(frame)    -- catch any newly-known ability already on cooldown
                UpdateAutoSndMult()     -- talents change spells too; re-detect the SnD rank
                RefreshOptions(frame)   -- keep the options button caption current
            end)
        end
    elseif isTalentEvent[event] then
        RR.sndScanMiss = nil    -- the talent tree changed: allow a fresh search
        LoadSpecLayout(frame)   -- switched spec: its own cooldown layout
        LayoutIcons(frame)      -- talent abilities (Cold Blood, ...) may have appeared
        UpdateAutoSndMult()
        RefreshOptions(frame)
    elseif event == "UNIT_INVENTORY_CHANGED" or event == "PLAYER_EQUIPMENT_CHANGED"
        or event == "PLAYER_LEVEL_UP" then
        RR.QueuePoisons(frame)   -- poison applied/removed, weapon swapped, or hit level 20
        if event == "PLAYER_EQUIPMENT_CHANGED" then LayoutIcons(frame) end   -- custom trinkets etc.
    elseif event == "BAG_UPDATE_DELAYED" then
        RR.bagsDirty = true      -- poisons / stones used up or gained
        RR.QueuePoisons(frame)
        for _, o in ipairs(frame.icons) do
            if o.itemID then LayoutIcons(frame) break end   -- custom items gained / used up
        end
    elseif event == "GET_ITEM_INFO_RECEIVED" then
        -- Fires for every item the game loads (thousands during an auction house scan), so
        -- only react to the items this addon uses.
        local id = tonumber(arg1)
        if id and (POISON_ID_TO_KEY[id] or RR.stoneIDs[id]) then
            RR.bagsDirty = true
            RefreshPoisonNames()   -- localized poison names are now available
            RR.QueuePoisons(frame)
        end
        if id and frame.iconByKey and frame.iconByKey["c:item:" .. id] then
            RefreshCustomItems(frame)   -- custom item names / icons / use spells
        end
    elseif event == "UPDATE_STEALTH" then
        -- Leaving stealth starts Stealth's cooldown; give the game a moment to register it.
        if not (IsStealthed and IsStealthed()) then
            C_Timer.After(0.1, function() CheckPendingCooldowns(frame, true) end)
        end
    elseif event == "SPELL_UPDATE_COOLDOWN" then
        CheckPendingCooldowns(frame)
    elseif event == "SPELL_UPDATE_USABLE" then
        -- Fires in bursts (every energy tick can change what's affordable): at most one
        -- refresh every 0.2s.
        if not RR.usableQueued then
            RR.usableQueued = true
            C_Timer.After(0.2, RR.RunUsable)
        end
    elseif event == "PLAYER_TARGET_CHANGED" then
        UpdateCP(frame, true)   -- reads the new target's points; not a spend
        RR.cpEstimate = 0   -- combo points are per-target on this build; reset the count
    elseif event == "UNIT_SPELLCAST_SUCCEEDED" then
        -- arg3=spellID for SUCCEEDED (unit, castGUID, spellID); safe to index.
        if arg3 then
            RiposteCast(frame, arg3)   -- using Riposte ends its proc icon
            UpdateWellFed(frame, arg3) -- a food buff landing mid-fight clears the warning
            -- Cooldown swipe and combo-point logic are independent -- Kidney Shot, for
            -- example, is both a tracked cooldown AND a finisher, so run both.
            local cdIcon = frame.cdByCast and frame.cdByCast[arg3]
            if not cdIcon and frame.cdByName and next(frame.cdByName) then
                cdIcon = frame.cdByName[SpellName(arg3) or ""]   -- racial fallback (see BuildUI)
            end
            -- An attack that uses up Cold Blood: its cooldown starts now.
            local cb = frame.iconByKey and frame.iconByKey.coldblood
            if cb and cb.phase == "active" and cdIcon ~= cb and RR.COLDBLOOD_USERS[SpellName(arg3) or ""] then
                UseUpBuff(cb)
            end
            if cdIcon then
                if cdIcon.untilUsed then
                    ArmUntilUsed(cdIcon, arg3)
                elseif cdIcon.activeDur and not (cdIcon.activeIf and not cdIcon.activeIf()) then
                    StartActive(cdIcon, arg3)         -- buff first, then the cooldown
                else
                    StartCooldownSwipe(cdIcon, arg3)
                end
                if cdIcon.key == "preparation" then
                    -- Give the game a moment to reset the cooldowns, then re-read them.
                    C_Timer.After(0.2, function() ResyncCooldowns(frame, cdIcon) end)
                end
            end
            if SND_CAST_IDS[arg3] then
                StartSnD(frame, CP_DURATION[SndComboPoints()] * EffectiveSndMult())
                RR.cpEstimate = 0   -- finisher spent the combo points
            else
                local name = SpellName(arg3)
                if name then
                    if BUILDERS[name] then
                        RR.cpEstimate = RR.cpEstimate + BUILDERS[name]
                        if RR.cpEstimate > 5 then RR.cpEstimate = 5 end
                    elseif FINISHERS[name] then
                        RR.cpEstimate = 0
                    end
                end
            end
        end
    end
end)

-- ---------------------------------------------------------------------------
-- Slash command: /rr lock | unlock
-- ---------------------------------------------------------------------------
SLASH_ROGUERESOURCES1 = "/rr"
SlashCmdList.ROGUERESOURCES = function(msg)
    if not frame then return end
    msg = (msg or ""):lower():gsub("%s+", "")
    if msg == "lock" then
        SetLocked(frame, true)
        RefreshOptions(frame)
    elseif msg == "unlock" then
        SetLocked(frame, false)
        RefreshOptions(frame)
    elseif msg == "options" or msg == "config" or msg == "" then
        ToggleOptions(frame)
    elseif msg == "layout" or msg == "arrange" then
        ToggleLayoutEditor(frame)
    elseif msg == "showall" then
        -- Testing aid: lay out every icon as if all abilities were learned. Not saved, so
        -- a /reload turns it off.
        RR.showAll = not RR.showAll or nil
        LayoutIcons(frame)
        if frame.layoutEditor and frame.layoutEditor:IsShown() then frame.layoutEditor.Refresh() end
        print("|cff00ff88RogueResources:|r show all icons " ..
            (RR.showAll and "ON (testing; /rr showall or /reload to turn off)." or "OFF."))
    elseif msg == "poison" or msg == "poisons" then
        if InCombatLockdown and InCombatLockdown() then
            print("|cff00ff88RogueResources:|r can't toggle poison icons in combat.")
        else
            RR.db.poisonHidden = not RR.db.poisonHidden
            if frame.poisonFrame then
                frame.poisonFrame:SetShown(PoisonsAvailable() and not RR.db.poisonHidden)
            end
            RefreshOptions(frame)
            if not PoisonsAvailable() then
                print("|cff00ff88RogueResources:|r poison preference saved; the weapon icons appear once you carry a poison or a stone.")
            else
                print("|cff00ff88RogueResources:|r poison icons " ..
                    (RR.db.poisonHidden and "hidden." or "shown."))
            end
        end
    elseif msg:match("^scale") then
        local n = tonumber(msg:match("scale(%d+%.?%d*)"))
        if n then
            n = math.max(SCALE_MIN, math.min(SCALE_MAX, n))
            RR.db.scale = n
            ApplyScale(frame)
            RefreshOptions(frame)   -- reflect the new value in any open options view
            print(("|cff00ff88RogueResources:|r scale set to %d%%."):format(math.floor(n * 100 + 0.5)))
        else
            print(("|cff00ff88RogueResources:|r current scale %d%%. Usage: /rr scale 1.25 (%d-%d%%)."):format(
                math.floor((RR.db.scale or 1) * 100 + 0.5),
                math.floor(SCALE_MIN * 100), math.floor(SCALE_MAX * 100)))
        end
    elseif msg == "drtest" then
        -- Testing aid: count crowd control on anything you can attack, not just players,
        -- show the icons whether or not the option is ticked, and say in chat what the
        -- tracker makes of each cast. Not saved; a /reload turns it off.
        RR.drTest = not RR.drTest or nil
        RR.UpdateDR(frame)
        print("|cff00ff88RogueResources:|r diminishing returns test mode " ..
            (RR.drTest and "ON: mobs count too, and each Cheap Shot, Kidney Shot, Gouge, Sap or Blind is explained here (/rr drtest again or /reload to turn off)."
                or "OFF."))
    elseif msg == "pickpocket" or msg == "pp" then
        RR.PickpocketReport()
    elseif msg == "pickpocketreset" or msg == "ppreset" then
        RR.PickpocketReport(true)
    elseif msg:match("^sndmult") then
        -- Fallback only: the detected talent rank always wins when it can be read.
        local n = tonumber(msg:match("sndmult(%d+%.?%d*)"))
        if n and n > 0 then
            RR.db.sndMult = n
            print("|cff00ff88RogueResources:|r fallback Improved SnD multiplier set to " .. MultText(n) .. ".")
        end
        UpdateAutoSndMult()
        print("|cff00ff88RogueResources:|r Slice and Dice multiplier " .. MultText(EffectiveSndMult()) ..
            (RR.autoSndMult and " (from talent)." or " (talent not readable, using fallback). Usage: /rr sndmult 1.30"))
    else
        print("|cff00ff88RogueResources:|r /rr options | layout | unlock | lock | poison | scale <0.5-2.0> | pickpocket")
    end
end

-- For the files loaded after this one.
RR.ApplyBarVisibility, RR.ApplyPosition = ApplyBarVisibility, ApplyPosition
RR.SetCooldownSwipe, RR.SetLocked = SetCooldownSwipe, SetLocked
RR.UpdateCombatVisibility, RR.UpdateHealth = UpdateCombatVisibility, UpdateHealth
