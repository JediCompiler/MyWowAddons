local _, ns = ...

-- Who is on the watched enemy's threat list, and how close each is to pulling
-- it. UnitDetailedThreatSituation (UnitDocumentation.lua) may return nothing
-- for a unit that is not on the list, and its values are
-- SecretWhenUnitThreatValuesRestricted: public for you, your pet or an ally
-- against a normal target, possibly secret against a boss
-- (SecretPredicatesDocumentation.lua). A secret is handed to the bars to draw
-- and never compared, so a list holding one keeps group order, you first.

local function Public(value) return not issecretvalue(value) end
local function Yes(value) return Public(value) and value == true end
ns.Public = Public

-- A Forever name whole (0.14.3): UnitName gives a character's first and
-- second name apart, never a realm, so both are joined as Blizzard's camelot
-- NameUtil does (up to 0.14.2 rows showed the first name only). A hidden
-- part is left out; nil when the first is hidden or missing.
local function Text(value) return Public(value) and type(value) == "string" and value ~= "" end
function ns.WholeName(first, second)
    if not Text(first) then return nil end
    if not Text(second) then return first end
    local util = type(NameUtil) == "table" and NameUtil.GetFullNameWithoutRealm
    if type(util) == "function" then
        local whole = util(first, second)
        if Text(whole) then return whole end
    end
    return first .. " " .. second
end

-- The target, or the target's target while the target is friendly (a healer
-- targeting the tank).
function ns.WatchedUnit()
    if not Yes(UnitExists("target")) then return end
    if Yes(UnitIsFriend("player", "target")) then
        return Yes(UnitExists("targettarget")) and "targettarget" or nil
    end
    return "target"
end

local function Same(unit, guid)
    if not Public(guid) or guid == nil then return false end
    local other = UnitGUID(unit)
    return Public(other) and other == guid
end

function ns.IsPet(unit) return unit:find("pet", 1, true) ~= nil end

local party, raid = {}, {}
for i = 1, 4 do party[#party + 1] = "party" .. i; party[#party + 1] = "partypet" .. i end
for i = 1, 40 do raid[#raid + 1] = "raid" .. i; raid[#raid + 1] = "raidpet" .. i end

-- Unit tokens for you and your pet first, then the group. In a raid you are
-- also one of raid1-40; that copy is skipped by GUID, which is public for
-- player-controlled units.
function ns.GroupUnits(list)
    for i = #list, 1, -1 do list[i] = nil end
    if Yes(UnitExists("player")) then list[#list + 1] = "player" end
    if Yes(UnitExists("pet")) then list[#list + 1] = "pet" end
    if not IsInGroup() then return list end
    local me, myPet = UnitGUID("player"), UnitGUID("pet")
    for _, unit in ipairs(IsInRaid() and raid or party) do
        if Yes(UnitExists(unit)) and not Same(unit, me) and not Same(unit, myPet) then
            list[#list + 1] = unit
        end
    end
    return list
end

local pool = {}

local function Higher(a, b)
    if a.scaled ~= b.scaled then return a.scaled > b.scaled end
    if a.value ~= b.value then return a.value > b.value end
    return a.order < b.order
end

-- Fills rows with everyone on mob's threat list, closest to pulling first, and
-- returns the count and whether any value was secret (rows then stay in
-- group order). Row tables are reused between calls.
function ns.ReadThreat(mob, units, rows)
    for i = #rows, 1, -1 do rows[i] = nil end
    local secret = false
    for index, unit in ipairs(units) do
        local _, status, scaled, _, value = UnitDetailedThreatSituation(unit, mob)
        local hidden = not (Public(status) and Public(scaled) and Public(value))
        if hidden or (status ~= nil and scaled ~= nil) then
            local row = pool[#rows + 1] or {}
            pool[#rows + 1] = row
            row.unit, row.order, row.secret = unit, index, hidden
            row.scaled = scaled -- may be secret: only ever drawn
            row.value = (not hidden and value) or 0
            rows[#rows + 1] = row
            secret = secret or hidden
        end
    end
    if not secret then table.sort(rows, Higher) end
    return #rows, secret
end

-- Sorts rows of plain values (scaled, value, order) as ReadThreat does: the
-- settings page's moving samples (0.7.0) keep the meter's order.
function ns.SortThreat(list) table.sort(list, Higher) end
