local ADDON, ns = ...
local L = ns.L

local P = {}
ns.mapPreload = P

P.START_DELAY = 5
P.ZONE_DELAY = 0.5
P.MODES = { "off", "near", "all" }
P.MODE_SET = { off = true, near = true, all = true }
P.DEFAULT_MODE = "near"
P.NEAR_LIMIT = 300
P.NEAR_RADIUS = 10
P.MAX_TOTAL = 2600
P.BUDGET_NEAR = 4
P.BUDGET_ALL = 8
P.FAST_FRAME = 1 / 30
P.SKIP_FACTOR = 20
P.INFLIGHT_MAX = 48
P.KEEP_NEAR = 300
P.TRIM_DELAY_NEAR = 2
P.TRIM_DELAY_OFF = 60
P.TRIM_BUDGET = 100
P.CONTINENTS = { 0, 1 }
P.GRID = 64
P.WORDS = {
    off = "off", aus = "off", ["0"] = "off", no = "off", nein = "off",
    near = "near", umgebung = "near", nah = "near", on = "near", an = "near", ein = "near", ["1"] = "near",
    yes = "near", ja = "near",
    all = "all", alles = "all", full = "all", voll = "all",
}
P.TOGGLE = { toggle = true, umschalten = true, wechseln = true }
P.NOW = { now = true, jetzt = true, start = true }
P.EVENTS = { "PLAYER_ENTERING_WORLD", "ZONE_CHANGED_NEW_AREA" }
P.EMPTY = {}

P.driver = nil
P.eventFrame = nil
P.queue = {}
P.pos = 1
P.wait = nil
P.pending = false
P.order = {}
P.mapKey = nil
P.state = "idle"
P.lastError = nil
P.builtKey = nil
P.keep = {}
P.trimDue = false
P.closedAt = nil
P.awake = false
P.info = { builds = 0, reuses = 0, steps = 0, created = 0, skipped = 0, revived = 0, combatWaits = 0, lastBudget = 0,
    lastStep = 0, slowSkips = 0, taxiWaits = 0, trims = 0, cleared = 0, sleeps = 0, wakes = 0 }

function P.isSecret(value)
    if type(ns.isSecret) == "function" then
        return ns.isSecret(value)
    end
    if issecretvalue and issecretvalue(value) then
        return true
    end
    return false
end

function P.numberOrNil(value)
    if P.isSecret(value) or type(value) ~= "number" then
        return nil
    end
    if value ~= value or value == math.huge or value == -math.huge then
        return nil
    end
    return value
end

function P.say(text)
    if type(ns.say) == "function" then
        ns.say(text)
    elseif type(print) == "function" then
        print(text)
    end
end

function P.remember(err)
    local ok, text = pcall(tostring, err)
    P.lastError = ok and text or "?"
    if type(ns.errorLog) == "table" and type(ns.errorLog.module) == "function" then
        pcall(ns.errorLog.module, "MapPreload", P.lastError)
    end
end

function P.db()
    if type(ns.getDB) == "function" then
        local ok, db = pcall(ns.getDB)
        if ok and type(db) == "table" then
            return db
        end
    end
    return P.EMPTY
end

function P.terrain()
    local terrain = ns.mapTerrain
    if type(terrain) ~= "table" or type(terrain.preloadTile) ~= "function" then
        return nil
    end
    return terrain
end

function P.mode()
    local value = P.db().terrainPreloadMode
    if P.isSecret(value) or not P.MODE_SET[value] then
        return P.DEFAULT_MODE
    end
    return value
end

function P.enabled()
    return P.mode() ~= "off"
end

function P.cacheOn()
    local value = P.db().terrainCache
    return P.isSecret(value) or value ~= false
end

function P.budget()
    if P.mode() == "all" then
        return P.BUDGET_ALL
    end
    return P.BUDGET_NEAR
end

function P.quiet()
    if type(ns.mapQuiet) ~= "function" then
        return false
    end
    if ns.mapQuiet() or ns.mapQuiet("terrain") then
        return true
    end
    return false
end

function P.inCombat()
    if type(InCombatLockdown) ~= "function" then
        return false
    end
    local ok, value = pcall(InCombatLockdown)
    return ok and not P.isSecret(value) and value == true
end

function P.onTaxi()
    local flights = ns.flightTimes
    return type(flights) == "table" and flights.flight ~= nil
end

function P.mapOpen()
    local map = rawget(_G, "WorldMapFrame")
    if type(map) ~= "table" or type(map.IsShown) ~= "function" then
        return false
    end
    local ok, value = pcall(map.IsShown, map)
    return ok and not P.isSecret(value) and value == true
end

function P.now()
    if type(GetTime) ~= "function" then
        return 0
    end
    local ok, value = pcall(GetTime)
    if not ok then
        return 0
    end
    return P.numberOrNil(value) or 0
end

function P.schedule(delay)
    delay = P.numberOrNil(delay) or 0
    if P.wait == nil or P.wait < delay then
        P.wait = delay
    end
    P.wake()
end

function P.mapInstances(mapID, list, seen)
    local terrain = P.terrain()
    mapID = P.numberOrNil(mapID)
    if not terrain or not mapID then
        return
    end
    local geo = terrain.geometry(mapID)
    if type(geo) ~= "table" then
        return
    end
    if geo.composite and type(geo.parts) == "table" then
        for _, part in ipairs(geo.parts) do
            local id = P.numberOrNil(part.instanceID)
            if id and not seen[id] then
                seen[id] = true
                list[#list + 1] = id
            end
        end
        return
    end
    local id = P.numberOrNil(geo.instanceID)
    if id and not seen[id] then
        seen[id] = true
        list[#list + 1] = id
    end
end

function P.playerMap()
    if type(C_Map) ~= "table" or type(C_Map.GetBestMapForUnit) ~= "function" then
        return nil
    end
    local ok, mapID = pcall(C_Map.GetBestMapForUnit, "player")
    if not ok then
        return nil
    end
    return P.numberOrNil(mapID)
end

function P.openMap()
    local terrain = P.terrain()
    if not terrain or not P.mapOpen() then
        return nil
    end
    local info = terrain.info
    local mapID = type(info) == "table" and P.numberOrNil(info.mapID) or nil
    return mapID
end

function P.isContinent(id)
    for _, continent in ipairs(P.CONTINENTS) do
        if continent == id then
            return true
        end
    end
    return false
end

function P.instanceOrder()
    local list, seen = {}, {}
    local own = {}
    P.mapInstances(P.playerMap(), own, {})
    for _, id in ipairs(own) do
        if not seen[id] then
            seen[id] = true
            list[#list + 1] = id
        end
    end
    if P.mode() ~= "all" then
        return list
    end
    local shown = {}
    P.mapInstances(P.openMap(), shown, {})
    for _, id in ipairs(shown) do
        if not seen[id] and P.isContinent(id) then
            seen[id] = true
            list[#list + 1] = id
        end
    end
    for _, id in ipairs(P.CONTINENTS) do
        if not seen[id] then
            seen[id] = true
            list[#list + 1] = id
        end
    end
    return list
end

function P.playerSpot(instanceID)
    local terrain = P.terrain()
    if not terrain or type(terrain.playerTile) ~= "function" then
        return nil
    end
    local ok, x, y, _, inst = pcall(terrain.playerTile)
    if not ok or not x or inst ~= instanceID then
        return nil
    end
    return x, y
end

function P.entry(terrain, tiles, embeds, masks, instanceID, key, rank)
    local fileID = terrain.tileFile(tiles, embeds, key)
    if fileID == nil then
        return nil
    end
    local x, y = key % P.GRID, math.floor(key / P.GRID)
    local mask = masks and masks[key] == true and terrain.maskPath(instanceID, x, y) or nil
    return { fileID = fileID, mask = mask, rank = rank }
end

function P.byRank(a, b)
    return a.rank < b.rank
end

function P.nearEntries(instanceID)
    local terrain = P.terrain()
    local tiles = terrain and terrain.instanceTiles(instanceID)
    if not tiles then
        return {}
    end
    local px, py = P.playerSpot(instanceID)
    if not px then
        return {}
    end
    local embeds = terrain.instanceEmbeds(instanceID)
    local masks = terrain.instanceMasks(instanceID)
    local radius = P.NEAR_RADIUS
    local list = {}
    for y = math.max(0, py - radius), math.min(P.GRID - 1, py + radius) do
        for x = math.max(0, px - radius), math.min(P.GRID - 1, px + radius) do
            local key = y * P.GRID + x
            if tiles[key] ~= nil then
                local dx, dy = x - px, y - py
                local entry = P.entry(terrain, tiles, embeds, masks, instanceID, key,
                    (dx * dx + dy * dy) * P.GRID * P.GRID + key)
                if entry then
                    list[#list + 1] = entry
                end
            end
        end
    end
    table.sort(list, P.byRank)
    return list
end

function P.entries(instanceID)
    local terrain = P.terrain()
    local tiles = terrain and terrain.instanceTiles(instanceID)
    if not tiles then
        return {}
    end
    local embeds = terrain.instanceEmbeds(instanceID)
    local masks = terrain.instanceMasks(instanceID)
    local px, py = P.playerSpot(instanceID)
    local list = {}
    for key in pairs(tiles) do
        if type(key) == "number" and not P.isSecret(key) then
            local rank = key
            if px then
                local x, y = key % P.GRID, math.floor(key / P.GRID)
                local dx, dy = x - px, y - py
                rank = (dx * dx + dy * dy) * P.GRID * P.GRID + key
            end
            local entry = P.entry(terrain, tiles, embeds, masks, instanceID, key, rank)
            if entry then
                list[#list + 1] = entry
            end
        end
    end
    table.sort(list, P.byRank)
    return list
end

function P.orderKey(order)
    local parts = {}
    for index = 1, #order do
        parts[#parts + 1] = tostring(order[index])
    end
    return table.concat(parts, "+")
end

function P.refresh()
    local order = P.instanceOrder()
    local key = P.orderKey(order)
    if P.mode() == "all" and key == P.builtKey and P.remaining() == 0 and #P.queue > 0 then
        P.pending = false
        P.info.reuses = P.info.reuses + 1
        return #P.queue
    end
    return P.build(order)
end

function P.build(order)
    order = order or P.instanceOrder()
    local near = P.mode() ~= "all"
    local limit = near and P.NEAR_LIMIT or P.MAX_TOTAL
    local queue, seen, keep = {}, {}, {}
    for _, instanceID in ipairs(order) do
        local list = near and P.nearEntries(instanceID) or P.entries(instanceID)
        for index = 1, #list do
            local entry = list[index]
            if #queue >= limit then
                break
            end
            if not seen[entry.fileID] then
                seen[entry.fileID] = true
                queue[#queue + 1] = entry
                keep[entry.fileID] = true
            end
        end
    end
    P.queue = queue
    P.keep = keep
    P.pos = 1
    P.order = order
    P.builtKey = P.orderKey(order)
    P.pending = false
    P.info.builds = P.info.builds + 1
    return #queue
end

function P.remaining()
    return math.max(0, #P.queue - P.pos + 1)
end

function P.full(terrain)
    return terrain.textureCount >= P.MAX_TOTAL and #terrain.blank == 0
end

function P.inflight(terrain)
    local list = terrain and terrain.inflight
    if type(list) ~= "table" then
        return 0
    end
    return #list
end

function P.finished(terrain)
    if P.inflight(terrain) > 0 then
        return "loading"
    end
    return "done"
end

function P.step(budget)
    local terrain = P.terrain()
    if not terrain then
        return 0
    end
    local created, looked = 0, 0
    local limit = budget * P.SKIP_FACTOR
    local activeFiles = terrain.activeFiles()
    while P.pos <= #P.queue and created < budget and looked < limit and P.inflight(terrain) < P.INFLIGHT_MAX do
        if P.full(terrain) then
            P.state = "full"
            return created
        end
        local entry = P.queue[P.pos]
        P.pos = P.pos + 1
        looked = looked + 1
        if terrain.hasFile(entry.fileID, activeFiles) then
            if terrain.preloadRevive(entry.fileID) then
                created = created + 1
                P.info.revived = P.info.revived + 1
            else
                P.info.skipped = P.info.skipped + 1
            end
        elseif terrain.preloadTile(entry.fileID, entry.mask) then
            created = created + 1
            P.info.created = P.info.created + 1
        end
    end
    P.info.steps = P.info.steps + 1
    P.info.lastBudget = budget
    P.info.lastStep = created
    if P.pos > #P.queue then
        P.state = P.finished(terrain)
    end
    return created
end

if type(ns.perfWrap) == "function" then
    P.step = ns.perfWrap("preload", P.step)
end

function P.watchMap()
    if P.mode() ~= "all" then
        return
    end
    local mapID = P.openMap()
    if not mapID then
        return
    end
    local list = {}
    P.mapInstances(mapID, list, {})
    local key = table.concat(list, "+")
    if key ~= "" and key ~= P.mapKey then
        P.mapKey = key
        P.pending = true
    end
end

function P.blocked()
    if not P.enabled() or not P.cacheOn() then
        return "off"
    end
    if P.quiet() then
        return "quiet"
    end
    if P.inCombat() then
        return "combat"
    end
    if P.onTaxi() then
        return "taxi"
    end
    return nil
end

function P.trimLimit()
    local mode = P.mode()
    if mode == "near" then
        return P.KEEP_NEAR, P.TRIM_DELAY_NEAR
    end
    if mode == "off" then
        return 0, P.TRIM_DELAY_OFF
    end
    return nil, nil
end

function P.trimReady()
    if not P.trimDue or not P.closedAt then
        return false
    end
    local limit, delay = P.trimLimit()
    if not limit then
        P.trimDue = false
        return false
    end
    return P.now() - P.closedAt >= delay
end

function P.trimStep()
    if not P.trimReady() then
        return false
    end
    if P.mapOpen() then
        P.trimDue = false
        return false
    end
    local terrain = P.terrain()
    if not terrain or type(terrain.trimFree) ~= "function" then
        P.trimDue = false
        return false
    end
    local limit = P.trimLimit()
    local keep = P.mode() == "near" and P.keep or nil
    local cleared, done = terrain.trimFree(keep, limit, P.TRIM_BUDGET)
    P.info.cleared = P.info.cleared + cleared
    if done then
        P.trimDue = false
        P.info.trims = P.info.trims + 1
    end
    return true
end

function P.needed()
    if P.trimReady() then
        return true
    end
    local terrain = P.terrain()
    if P.inflight(terrain) > 0 then
        return true
    end
    if P.wait == nil and not P.pending and P.remaining() == 0 then
        return false
    end
    return P.blocked() == nil
end

function P.wake()
    local driver = P.driver
    if driver and not P.awake then
        P.awake = true
        P.info.wakes = P.info.wakes + 1
        driver:Show()
    end
end

function P.sleep()
    local driver = P.driver
    if driver and P.awake then
        P.awake = false
        P.info.sleeps = P.info.sleeps + 1
        driver:Hide()
    end
end

function P.tick(elapsed)
    P.advance(elapsed)
    P.settle()
    P.trimStep()
    if not P.needed() then
        local reason = P.blocked()
        if reason and (P.wait ~= nil or P.pending or P.remaining() > 0) then
            P.state = reason
        end
        P.sleep()
    end
end

function P.settle()
    local terrain = P.terrain()
    if not terrain or type(terrain.preloadSettle) ~= "function" then
        return
    end
    if P.inflight(terrain) == 0 then
        return
    end
    terrain.preloadSettle(P.now())
    if (P.state == "done" or P.state == "loading") and P.remaining() == 0 and #P.queue > 0 then
        P.state = P.finished(terrain)
    end
end

function P.advance(elapsed)
    if not P.enabled() or not P.cacheOn() then
        P.state = "off"
        return
    end
    if P.quiet() then
        P.state = "quiet"
        return
    end
    if P.wait ~= nil then
        P.wait = P.wait - elapsed
        if P.wait > 0 then
            P.state = "wait"
            return
        end
        P.wait = nil
        P.pending = true
    end
    P.watchMap()
    if P.inCombat() then
        if P.pending or P.remaining() > 0 then
            P.state = "combat"
            P.info.combatWaits = P.info.combatWaits + 1
        end
        return
    end
    if P.pending then
        P.refresh()
    end
    if P.remaining() == 0 then
        if P.state ~= "full" then
            P.state = #P.queue > 0 and P.finished(P.terrain()) or "idle"
        end
        return
    end
    local terrain = P.terrain()
    if not terrain then
        return
    end
    if P.full(terrain) then
        P.state = "full"
        return
    end
    if P.onTaxi() then
        P.state = "taxi"
        P.info.taxiWaits = P.info.taxiWaits + 1
        return
    end
    if elapsed >= P.FAST_FRAME then
        P.state = "slow"
        P.info.slowSkips = P.info.slowSkips + 1
        return
    end
    P.state = "run"
    P.step(P.budget())
end

function P.onUpdate(_, elapsed)
    elapsed = P.numberOrNil(elapsed) or 0
    local ok, err = pcall(P.tick, elapsed)
    if not ok then
        P.remember(err)
        P.queue = {}
        P.pos = 1
    end
end

function P.idleCheck()
    if not P.awake and P.needed() then
        P.wake()
    end
end

function P.ensureDriver()
    if P.driver or type(CreateFrame) ~= "function" or type(UIParent) ~= "table" then
        return
    end
    local driver = CreateFrame("Frame", nil, UIParent)
    driver:SetScript("OnUpdate", P.onUpdate)
    driver:Hide()
    P.driver = driver
    P.awake = false
    if type(ns.onIdleStep) == "function" then
        ns.onIdleStep(P.idleCheck)
    end
    if type(ns.onMapHide) == "function" then
        ns.onMapHide(P.onMapHide)
    end
    if type(ns.onMapShow) == "function" then
        ns.onMapShow(P.onMapShow)
    end
end

function P.onMapHide()
    local limit = P.trimLimit()
    if limit then
        P.trimDue = true
        P.closedAt = P.now()
    end
end

function P.onMapShow()
    P.trimDue = false
    P.closedAt = nil
    if P.mode() == "all" and P.enabled() then
        P.wake()
    end
end

function P.setMode(value)
    if P.isSecret(value) or type(value) ~= "string" or not P.MODE_SET[value] then
        return false
    end
    local db = P.db()
    if db == P.EMPTY then
        return false
    end
    db.terrainPreloadMode = value
    db.terrainPreload = nil
    local terrain = P.terrain()
    if value ~= "off" then
        if terrain and type(terrain.preloadResume) == "function" then
            terrain.preloadResume()
        end
        P.pending = true
        P.schedule(0)
    else
        if terrain and type(terrain.preloadPause) == "function" then
            terrain.preloadPause()
        end
        P.queue = {}
        P.keep = {}
        P.pos = 1
        P.wait = nil
        P.pending = false
        P.state = "off"
    end
    if not P.mapOpen() then
        P.onMapHide()
        P.wake()
    end
    if type(ns.notifySetting) == "function" then
        pcall(ns.notifySetting, "BMAPS_TERRAINPRELOAD")
    end
    return true
end

function P.setEnabled(value)
    return P.setMode(value and "near" or "off")
end

function P.modeText(mode)
    return L["PRELOAD_MODE_" .. string.upper(mode or P.mode())] or tostring(mode)
end

function P.options()
    local list = {}
    for index = 1, #P.MODES do
        local mode = P.MODES[index]
        list[#list + 1] = { value = mode, text = P.modeText(mode) }
    end
    return list
end

function P.onOff(value)
    if value then
        return L.STATE_ON
    end
    return L.STATE_OFF
end

function P.stateText()
    return string.format(L.PRELOAD_STATE, P.modeText(P.mode()), P.onOff(P.cacheOn()))
end

function P.statusText()
    local key = "PRELOAD_S_" .. string.upper(P.state or "idle")
    if type(ns.hasText) == "function" and not ns.hasText(key) then
        return tostring(P.state)
    end
    local text = L[key]
    if type(text) ~= "string" then
        return tostring(P.state)
    end
    return text
end

function P.counts()
    local terrain = P.terrain()
    if not terrain then
        return 0, 0, 0, nil, 0
    end
    local free = #terrain.free
    local active = terrain.activeCount()
    local loaded, total = terrain.loadedCount()
    return terrain.textureCount, free, active, loaded, total
end

function P.held()
    local terrain = P.terrain()
    if not terrain then
        return 0
    end
    return #terrain.free + terrain.activeCount()
end

function P.loadedText(loaded, total)
    if loaded == nil then
        return "?"
    end
    return string.format("%d/%d", loaded, total)
end

function P.holderAlpha(terrain)
    local holder = terrain and terrain.holder
    if type(holder) ~= "table" or type(holder.GetAlpha) ~= "function" then
        return "-"
    end
    local ok, value = pcall(holder.GetAlpha, holder)
    value = ok and P.numberOrNil(value) or nil
    if not value then
        return "-"
    end
    return string.format("%.2f", value)
end

function P.summary()
    local terrain = P.terrain()
    P.say(string.format(L.MAPDBG_PRELOAD, P.modeText(P.mode()), P.statusText(), #P.queue - P.remaining(),
        #P.queue, P.held(), terrain and terrain.cacheHits or 0, terrain and terrain.cacheMisses or 0))
end

function P.limitText()
    local limit = P.trimLimit()
    if not limit then
        return "-"
    end
    return tostring(limit)
end

function P.debug()
    local terrain = P.terrain()
    local pool, free, active, loaded, total = P.counts()
    local order = {}
    for index = 1, #P.order do
        order[#order + 1] = tostring(P.order[index])
    end
    P.say(string.format(L.PRELOAD_DBG_STATE, P.modeText(P.mode()), P.onOff(P.cacheOn()), P.statusText(),
        P.wait and string.format("%.1f", P.wait) or "-"))
    P.say(string.format(L.PRELOAD_DBG_QUEUE, P.remaining(), #P.queue,
        #order > 0 and table.concat(order, ", ") or "-", P.budget()))
    P.say(string.format(L.PRELOAD_DBG_POOL, pool, P.MAX_TOTAL, free, active,
        terrain and terrain.preloads or 0, P.loadedText(loaded, total)))
    P.say(string.format(L.PRELOAD_DBG_INFLIGHT, P.inflight(terrain), terrain and terrain.preloadLoaded or 0,
        terrain and terrain.preloadStalls or 0, P.onOff(terrain and terrain.holderShown() or false),
        P.holderAlpha(terrain)))
    P.say(string.format(L.PRELOAD_DBG_TRIM, P.held(), P.limitText(), P.info.cleared,
        terrain and #terrain.blank or 0))
    for index = 1, terrain and #P.order or 0 do
        local instanceID = P.order[index]
        local done, all = terrain.preloadProgress(instanceID)
        P.say(string.format(L.PRELOAD_DBG_INSTANCE, tostring(instanceID), P.loadedText(done, all)))
    end
    P.say(string.format(L.PRELOAD_DBG_CACHE, terrain and terrain.cacheHits or 0, terrain and terrain.cacheMisses or 0,
        terrain and terrain.repurposed or 0))
    P.say(string.format(L.PRELOAD_DBG_ERROR, P.lastError or (terrain and terrain.lastError) or L.TERRAIN_NONE))
end

function P.startNow()
    if not P.enabled() then
        P.say(P.stateText())
        return
    end
    P.wait = nil
    if P.quiet() then
        P.pending = true
        P.say(L.PRELOAD_NOW_QUIET)
        return
    end
    if P.inCombat() then
        P.pending = true
        P.say(L.PRELOAD_NOW_COMBAT)
        return
    end
    local ok, count = pcall(P.build)
    if not ok then
        P.remember(count)
        P.say(string.format(L.PRELOAD_DBG_ERROR, P.lastError))
        return
    end
    P.wake()
    P.say(string.format(L.PRELOAD_NOW, count))
end

function P.command(args)
    if type(args) ~= "table" then
        args = {}
    end
    local value = args[1]
    if value == nil then
        P.say(P.stateText())
        return
    end
    if type(value) ~= "string" or P.isSecret(value) then
        P.say(L.PRELOAD_INVALID)
        return
    end
    value = string.lower(value)
    if value == "debug" then
        P.debug()
        return
    end
    if P.NOW[value] then
        P.startNow()
        return
    end
    if P.TOGGLE[value] then
        P.setMode(P.enabled() and "off" or "near")
    elseif P.WORDS[value] then
        P.setMode(P.WORDS[value])
    else
        P.say(L.PRELOAD_INVALID)
        return
    end
    P.say(P.stateText())
end

function P.onEvent(event)
    if P.isSecret(event) or type(event) ~= "string" then
        return
    end
    P.ensureDriver()
    if event == "PLAYER_ENTERING_WORLD" then
        P.schedule(P.START_DELAY)
    else
        P.schedule(P.ZONE_DELAY)
    end
end

function P.trySetup()
    local ok, err = pcall(P.ensureDriver)
    if not ok then
        P.remember(err)
    end
end

P.trySetup()

pcall(function()
    local events = CreateFrame("Frame")
    events:SetScript("OnEvent", function(_, event, ...)
        local ok, err = pcall(P.onEvent, event, ...)
        if not ok then
            P.remember(err)
        end
    end)
    for _, name in ipairs(P.EVENTS) do
        pcall(events.RegisterEvent, events, name)
    end
    P.eventFrame = events
end)
