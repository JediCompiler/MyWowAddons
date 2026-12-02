local ADDON, ns = ...
local L = ns.L

local G = {}
ns.graveyards = G

G.FIELD = "graveyardsLearned"
G.GRID = 20
G.MERGE = 30
G.MAX_N = 20
G.CAP = 400
G.SPAWN_DELAY = 2
G.NPC_IDS = { [6491] = true }
G.NPC_NAMES = {
    ["Geistheiler"] = true,
    ["Spirit Healer"] = true,
    ["Esprit guérisseur"] = true,
    ["Ángel de la resurrección"] = true,
    ["Целитель душ"] = true,
    ["Curandeiro Espiritual"] = true,
    ["Guaritore degli Spiriti"] = true,
    ["영혼의 치유사"] = true,
    ["灵魂医者"] = true,
    ["靈魂醫者"] = true,
}
G.RANK = { spawn = 1, api = 2, npc = 3 }
G.SRC_LABELS = { api = "POI_GY_SRC_API", spawn = "POI_GY_SRC_SPAWN", npc = "POI_GY_SRC_NPC" }
G.INTERACT_INDEX = 3
G.EMPTY = {}

G.apiSeen = {}
G.npcSeen = {}
G.last = nil
G.failures = 0
G.lastError = nil
G.spawnPending = false

function G.isSecret(value)
    if type(ns.isSecret) == "function" then
        return ns.isSecret(value)
    end
    if issecretvalue and issecretvalue(value) then
        return true
    end
    return false
end

function G.isSecretTable(value)
    if type(ns.isSecretTable) == "function" then
        return ns.isSecretTable(value)
    end
    if issecrettable and issecrettable(value) then
        return true
    end
    return false
end

function G.pcallValue(fn, ...)
    if type(fn) ~= "function" then
        return nil
    end
    local ok, value = pcall(fn, ...)
    if ok then
        return value
    end
    return nil
end

function G.number(value)
    if G.isSecret(value) or type(value) ~= "number" then
        return nil
    end
    if value ~= value or value == math.huge or value == -math.huge then
        return nil
    end
    return value
end

function G.say(text)
    if type(ns.say) == "function" then
        ns.say(text)
    elseif type(print) == "function" then
        print(text)
    end
end

function G.errorText(err)
    if G.isSecret(err) then
        return "?"
    end
    local ok, text = pcall(tostring, err)
    if ok and type(text) == "string" then
        return text
    end
    return "?"
end

function G.fail(err)
    G.failures = G.failures + 1
    G.lastError = G.errorText(err)
    if type(ns.errorLog) == "table" and type(ns.errorLog.module) == "function" then
        pcall(ns.errorLog.module, "Graveyards", G.lastError)
    end
end

function G.safe(fn)
    return function(...)
        local ok, err = pcall(fn, ...)
        if not ok then
            G.fail(err)
        end
    end
end

function G.db()
    if type(ns.getDB) == "function" then
        local db = G.pcallValue(ns.getDB)
        if type(db) == "table" and not G.isSecretTable(db) then
            return db
        end
    end
    return nil
end

function G.store(create)
    local db = G.db()
    if not db then
        return nil
    end
    local store = db[G.FIELD]
    if type(store) ~= "table" or G.isSecretTable(store) then
        if not create then
            return nil
        end
        store = {}
        db[G.FIELD] = store
    end
    return store
end

function G.now()
    local value = G.number(G.pcallValue(time))
    return value and math.floor(value) or 0
end

function G.key(x, y)
    return string.format("%d:%d", math.floor(x / G.GRID), math.floor(y / G.GRID))
end

function G.flag(fn, unit)
    if type(fn) ~= "function" then
        return nil
    end
    local ok, value = pcall(fn, unit)
    if not ok or G.isSecret(value) then
        return nil
    end
    return value == true or value == 1
end

function G.isGhost()
    return G.flag(UnitIsGhost, "player")
end

function G.isDeadOrGhost()
    local value = G.flag(UnitIsDeadOrGhost, "player")
    if value == nil then
        local ghost = G.isGhost()
        if ghost == nil then
            return nil
        end
        local dead = G.flag(UnitIsDead, "player")
        return ghost or dead == true
    end
    return value
end

function G.inInstance()
    if type(IsInInstance) ~= "function" then
        return false
    end
    local ok, inside = pcall(IsInInstance)
    if not ok or G.isSecret(inside) then
        return true
    end
    return inside == true or inside == 1
end

function G.readEntry(raw)
    if type(raw) ~= "table" or G.isSecretTable(raw) then
        return nil
    end
    local x, y = G.number(raw.x), G.number(raw.y)
    if not x or not y or not G.RANK[raw.src] then
        return nil
    end
    return x, y
end

function G.count()
    local store = G.store(false)
    local total = 0
    if not store then
        return 0
    end
    for _, list in pairs(store) do
        if type(list) == "table" and not G.isSecretTable(list) then
            for _, raw in pairs(list) do
                if G.readEntry(raw) then
                    total = total + 1
                end
            end
        end
    end
    return total
end

function G.nearest(list, x, y)
    local bestKey, bestDist
    for key, raw in pairs(list) do
        local ex, ey = G.readEntry(raw)
        if ex then
            local dx, dy = ex - x, ey - y
            local dist = dx * dx + dy * dy
            if dist <= G.MERGE * G.MERGE and (not bestDist or dist < bestDist) then
                bestKey, bestDist = key, dist
            end
        end
    end
    return bestKey
end

function G.evict(store)
    local victimList, victimKey, victimRank, victimTime
    for _, list in pairs(store) do
        if type(list) == "table" and not G.isSecretTable(list) then
            for key, raw in pairs(list) do
                local rank = type(raw) == "table" and G.RANK[raw.src] or 0
                local stamp = type(raw) == "table" and G.number(raw.t) or 0
                if not victimKey or rank < victimRank or (rank == victimRank and stamp < victimTime) then
                    victimList, victimKey, victimRank, victimTime = list, key, rank, stamp
                end
            end
        end
    end
    if victimList then
        victimList[victimKey] = nil
    end
end

function G.place(list, oldKey, entry)
    local key = G.key(entry.x, entry.y)
    local clash = list[key]
    if clash ~= nil and clash ~= entry and G.readEntry(clash) and G.RANK[clash.src] > G.RANK[entry.src] then
        if not oldKey then
            return nil
        end
        list[oldKey] = entry
        return oldKey
    end
    if oldKey and oldKey ~= key then
        list[oldKey] = nil
    end
    list[key] = entry
    return key
end

function G.learn(instanceID, x, y, src, mapID)
    instanceID, x, y = G.number(instanceID), G.number(x), G.number(y)
    if not instanceID or not x or not y or not G.RANK[src] then
        return false
    end
    local store = G.store(true)
    if not store then
        return false
    end
    local list = store[instanceID]
    if type(list) ~= "table" or G.isSecretTable(list) then
        list = {}
        store[instanceID] = list
    end
    local now = G.now()
    mapID = G.number(mapID)
    local oldKey = G.nearest(list, x, y)
    local entry = oldKey and list[oldKey]
    if entry then
        local rank, old = G.RANK[src], G.RANK[entry.src]
        if rank < old then
            return false
        elseif rank > old then
            entry.x, entry.y, entry.n, entry.src = x, y, 1, src
        else
            local n = math.floor(G.number(entry.n) or 1)
            if n >= G.MAX_N then
                return false
            end
            entry.x = (entry.x * n + x) / (n + 1)
            entry.y = (entry.y * n + y) / (n + 1)
            entry.n = n + 1
        end
        entry.t = now
        entry.map = mapID or entry.map
    else
        if G.count() >= G.CAP then
            G.evict(store)
        end
        entry = { x = x, y = y, n = 1, t = now, src = src, map = mapID }
    end
    local key = G.place(list, oldKey, entry)
    if not key then
        return false
    end
    G.last = { src = src, t = now }
    G.send(instanceID, key, entry)
    return true
end

function G.send(instanceID, key, entry)
    local sync = ns.sync
    if type(sync) ~= "table" or type(sync.graveyard) ~= "function" then
        return
    end
    local ok, err = pcall(sync.graveyard, instanceID, entry.x, entry.y, entry.n, entry.src, entry.map, key)
    if not ok then
        G.fail(err)
    end
end

function G.mapShown()
    local poi = ns.mapPOI
    if type(poi) ~= "table" or type(poi.frameShown) ~= "function" then
        return false
    end
    return poi.frameShown(WorldMapFrame) == true
end

function G.refresh()
    if not G.mapShown() then
        return
    end
    local poi = ns.mapPOI
    if type(poi.refresh) == "function" then
        local ok, err = pcall(poi.refresh)
        if not ok then
            G.fail(err)
        end
    end
end

function G.worldOf(mapID, x, y)
    local poi = ns.mapPOI
    if type(poi) ~= "table" or type(poi.worldPos) ~= "function" then
        return nil
    end
    return poi.worldPos(mapID, x, y)
end

function G.fromList(mapID, list)
    mapID = G.number(mapID)
    if not mapID or type(list) ~= "table" or G.isSecretTable(list) or G.inInstance() then
        return 0
    end
    local learned = 0
    for index = 1, #list do
        local item = list[index]
        if type(item) == "table" and not G.isSecretTable(item) then
            local i, wx, wy = G.worldOf(mapID, G.number(item.x), G.number(item.y))
            i, wx, wy = G.number(i), G.number(wx), G.number(wy)
            if i and wx and wy then
                local seen = string.format("%d:%d:%d", i, math.floor(wx + 0.5), math.floor(wy + 0.5))
                if not G.apiSeen[seen] then
                    G.apiSeen[seen] = true
                    if G.learn(i, wx, wy, "api", mapID) then
                        learned = learned + 1
                    end
                end
            end
        end
    end
    return learned
end

function G.fromApi(mapID, list)
    local ok, result = pcall(G.fromList, mapID, list)
    if not ok then
        G.fail(result)
        return 0
    end
    return result
end

function G.readApi(mapID)
    local poi = ns.mapPOI
    if not mapID or type(poi) ~= "table" or type(poi.readGraveyards) ~= "function" then
        return nil
    end
    local ok, list = pcall(poi.readGraveyards, mapID)
    if not ok or type(list) ~= "table" then
        return nil
    end
    return list
end

function G.bestMap()
    if type(C_Map) ~= "table" or type(C_Map.GetBestMapForUnit) ~= "function" then
        return nil
    end
    return G.number(G.pcallValue(C_Map.GetBestMapForUnit, "player"))
end

function G.shownMap()
    if type(ns.gamepadSafe) == "function" then
        local ok, safe = pcall(ns.gamepadSafe)
        if not ok or safe then
            return nil
        end
    end
    if not G.mapShown() or type(WorldMapFrame.GetMapID) ~= "function" then
        return nil
    end
    return G.number(G.pcallValue(WorldMapFrame.GetMapID, WorldMapFrame))
end

function G.scanApi()
    if G.inInstance() then
        return 0
    end
    local learned = 0
    local best = G.bestMap()
    local shown = G.shownMap()
    if best then
        learned = learned + G.fromApi(best, G.readApi(best))
    end
    if shown and shown ~= best then
        learned = learned + G.fromApi(shown, G.readApi(shown))
    end
    if learned > 0 then
        G.refresh()
    end
    return learned
end

function G.playerPosition(unit)
    if type(UnitPosition) ~= "function" then
        return nil
    end
    local ok, north, west, _, instanceID = pcall(UnitPosition, unit or "player")
    if not ok then
        return nil
    end
    north, west, instanceID = G.number(north), G.number(west), G.number(instanceID)
    if not north or not west or not instanceID then
        return nil
    end
    return instanceID, north, west
end

function G.spawnCheck()
    G.spawnPending = false
    if G.isGhost() ~= true or G.inInstance() then
        return false
    end
    local i, x, y = G.playerPosition("player")
    if not i then
        return false
    end
    if G.learn(i, x, y, "spawn", G.bestMap()) then
        G.refresh()
        return true
    end
    return false
end

function G.scheduleSpawn()
    if G.spawnPending or type(C_Timer) ~= "table" or type(C_Timer.After) ~= "function" then
        return
    end
    local ok = pcall(C_Timer.After, G.SPAWN_DELAY, G.safe(G.spawnCheck))
    G.spawnPending = ok and true or false
end

function G.npcID(guid)
    if G.isSecret(guid) or type(guid) ~= "string" then
        return nil
    end
    return tonumber(string.match(guid, "^Creature%-%d+%-%d+%-%d+%-%d+%-(%d+)%-"))
end

function G.isHealer(unit)
    local guid = G.pcallValue(UnitGUID, unit)
    if G.isSecret(guid) or type(guid) ~= "string" then
        return false, nil
    end
    if G.flag(UnitIsPlayer, unit) then
        return false, nil
    end
    local id = G.npcID(guid)
    if id and G.NPC_IDS[id] then
        return true, guid
    end
    local name = G.pcallValue(UnitName, unit)
    if not G.isSecret(name) and type(name) == "string" and G.NPC_NAMES[name] then
        return true, guid
    end
    return false, nil
end

function G.nearUnit(unit)
    if type(CheckInteractDistance) ~= "function" then
        return false
    end
    if type(InCombatLockdown) == "function" then
        local combat = G.pcallValue(InCombatLockdown)
        if G.isSecret(combat) or combat then
            return false
        end
    end
    return G.flagArgs(CheckInteractDistance, unit, G.INTERACT_INDEX) == true
end

function G.flagArgs(fn, ...)
    if type(fn) ~= "function" then
        return nil
    end
    local ok, value = pcall(fn, ...)
    if not ok or G.isSecret(value) then
        return nil
    end
    return value == true or value == 1
end

function G.fromUnit(unit, close)
    if G.inInstance() then
        return false
    end
    local healer, guid = G.isHealer(unit)
    if not healer or G.npcSeen[guid] then
        return false
    end
    local i, x, y = G.playerPosition(unit)
    if not i and (close or G.nearUnit(unit)) then
        i, x, y = G.playerPosition("player")
    end
    if not i then
        return false
    end
    G.npcSeen[guid] = true
    if G.learn(i, x, y, "npc", G.bestMap()) then
        G.refresh()
        return true
    end
    return false
end

function G.fromHealerDialog()
    if G.inInstance() then
        return false
    end
    local i, x, y = G.playerPosition("player")
    if not i then
        return false
    end
    local key = string.format("dialog:%d:%d:%d", i, math.floor(x / G.GRID), math.floor(y / G.GRID))
    if G.npcSeen[key] then
        return false
    end
    G.npcSeen[key] = true
    if G.learn(i, x, y, "npc", G.bestMap()) then
        G.refresh()
        return true
    end
    return false
end

function G.items(mapID, instanceID)
    local out = {}
    local store = G.store(false)
    local poi = ns.mapPOI
    instanceID = G.number(instanceID)
    if not store or not instanceID or type(poi) ~= "table" or type(poi.mapPos) ~= "function" then
        return out
    end
    local list = store[instanceID]
    if type(list) ~= "table" or G.isSecretTable(list) then
        return out
    end
    for _, raw in pairs(list) do
        local x, y = G.readEntry(raw)
        if x then
            local _, mx, my = poi.mapPos(instanceID, x, y, mapID)
            mx, my = G.number(mx), G.number(my)
            if mx and my and mx >= 0 and mx <= 1 and my >= 0 and my <= 1 then
                out[#out + 1] = { kind = "graveyards", learned = true, mapID = mapID, x = mx, y = my,
                    iconKind = "graveyard", iconKey = "graveyard",
                    point = { i = instanceID, x = x, y = y, src = raw.src, n = raw.n } }
            end
        end
    end
    return out
end

function G.sourceLabel(src)
    local key = G.SRC_LABELS[src]
    return key and L[key] or L.POI_NONE
end

function G.debugLines(mapID, instanceID)
    local onMap = 0
    if mapID and instanceID then
        onMap = #G.items(mapID, instanceID)
    end
    local lines = { string.format(L.POI_DBG_GRAVE_LEARNED, G.count(), onMap) }
    lines[#lines + 1] = string.format(L.POI_DBG_GRAVE_LAST, G.last and G.sourceLabel(G.last.src) or L.POI_NONE)
    return lines
end

function G.onEvent(event, ...)
    if G.isSecret(event) or type(event) ~= "string" then
        return
    end
    if event == "PLAYER_TARGET_CHANGED" then
        G.fromUnit("target", false)
    elseif event == "UPDATE_MOUSEOVER_UNIT" then
        G.fromUnit("mouseover", false)
    elseif event == "GOSSIP_SHOW" then
        G.fromUnit("npc", true)
    elseif event == "CONFIRM_XP_LOSS" then
        G.fromHealerDialog()
    elseif event == "ZONE_CHANGED_NEW_AREA" then
        if G.isDeadOrGhost() == true then
            G.scanApi()
        end
    elseif event == "PLAYER_ALIVE" then
        G.scanApi()
        if G.isGhost() == true then
            G.scheduleSpawn()
        end
    elseif event == "PLAYER_DEAD" or event == "PLAYER_UNGHOST" then
        G.scanApi()
    end
end

G.EVENTS = { "PLAYER_DEAD", "PLAYER_ALIVE", "PLAYER_UNGHOST", "ZONE_CHANGED_NEW_AREA", "PLAYER_ENTERING_WORLD" }
G.OUTSIDE_EVENTS = { "PLAYER_TARGET_CHANGED", "UPDATE_MOUSEOVER_UNIT", "GOSSIP_SHOW", "CONFIRM_XP_LOSS" }
G.outsideOn = false

function G.updateEvents()
    local frame = G.frame
    if not frame then
        return
    end
    local want = not G.inInstance()
    if want == G.outsideOn then
        return
    end
    local method = want and "RegisterEvent" or "UnregisterEvent"
    if type(frame[method]) == "function" then
        for _, name in ipairs(G.OUTSIDE_EVENTS) do
            pcall(frame[method], frame, name)
        end
    end
    G.outsideOn = want
end

pcall(function()
    local frame = CreateFrame("Frame")
    frame:SetScript("OnEvent", function(_, event, ...)
        if event == "PLAYER_ENTERING_WORLD" or event == "ZONE_CHANGED_NEW_AREA" then
            local ok, err = pcall(G.updateEvents)
            if not ok then
                G.fail(err)
            end
        end
        local ok, err = pcall(G.onEvent, event, ...)
        if not ok then
            G.fail(err)
        end
    end)
    for _, name in ipairs(G.EVENTS) do
        pcall(frame.RegisterEvent, frame, name)
    end
    G.frame = frame
    G.updateEvents()
end)
