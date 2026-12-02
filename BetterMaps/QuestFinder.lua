local ADDON, ns = ...
local L = ns.L

local F = {}
ns.questFinder = F

F.MIN_CHARS = 2
F.HUB_MAX = 10
F.CHAT_MAX = 15
F.CHECK = 0.5
F.NEAR_SHARE = 0.02
F.NEAR_YARDS = 40
F.SIZE = 26
F.LEVEL = 2300
F.DUNGEON_GAP = 5
F.PULSE = 0.8
F.CLICK_WINDOW = 3
F.CLICK_WAIT = 1
F.STAR = 1
F.MOVE_EPSILON = 0.5
F.STRATA = "FULLSCREEN_DIALOG"
F.ICON = "Interface\\RaidFrame\\ReadyCheck-NotReady"
F.COLOR_IDLE = { 1, 1, 1 }
F.COLOR_ACTIVE = { 1, 0.82, 0 }
F.COLOR_GOLD = { 1, 0.82, 0 }
F.COLOR_WHITE = { 1, 1, 1 }
F.COLOR_GRAY = { 0.65, 0.65, 0.65 }
F.COLOR_HINT = { 0.4, 1, 0.4 }
F.COLOR_WARN = { 1, 0.55, 0.3 }
F.KINDS = { giver = true, turnin = true }
F.FIELDS = { "giver", "turnin" }
F.FIND_WORDS = { find = true, search = true, suchen = true, suche = true }
F.SHOW_WORDS = { show = true, zeigen = true, zeige = true }
F.CLEAR_WORDS = { ["clear-x"] = true, clearx = true, ["x-entfernen"] = true, ["x-weg"] = true }
F.UPPER = { ["\195\132"] = "\195\164", ["\195\150"] = "\195\182", ["\195\156"] = "\195\188" }
F.EVENTS = { "PLAYER_LOGIN", "ADDON_LOADED", "PLAYER_ENTERING_WORLD", "ZONE_CHANGED_NEW_AREA", "ZONE_CHANGED",
    "ZONE_CHANGED_INDOORS", "PLAYER_REGEN_DISABLED", "PLAYER_REGEN_ENABLED", "PLAYER_TARGET_CHANGED",
    "RAID_TARGET_UPDATE", "QUEST_ACCEPTED", "QUEST_TURNED_IN", "QUEST_REMOVED" }

F.EMPTY = {}
F.pin = nil
F.button = nil
F.driver = nil
F.eventFrame = nil
F.since = 0
F.near = false
F.lastFind = {}
F.pendingOpen = false
F.pendingSync = false
F.clickAt = nil
F.failures = 0
F.lastError = nil
F.info = { checks = 0, dist = nil, unit = nil, where = "-", syncs = 0, blocked = 0, clicks = 0, starred = 0,
    opened = 0, mapSet = 0, room = nil }

function F.isSecret(value)
    if type(ns.isSecret) == "function" then
        return ns.isSecret(value) == true
    end
    return issecretvalue ~= nil and issecretvalue(value) == true
end

function F.isSecretTable(value)
    if type(ns.isSecretTable) == "function" then
        return ns.isSecretTable(value) == true
    end
    return issecrettable ~= nil and issecrettable(value) == true
end

function F.numberOrNil(value)
    if F.isSecret(value) or type(value) ~= "number" or value ~= value or value == math.huge
        or value == -math.huge then
        return nil
    end
    return value
end

function F.stringOrNil(value)
    if F.isSecret(value) or type(value) ~= "string" or value == "" then
        return nil
    end
    return value
end

function F.call(object, method, ...)
    if type(object) ~= "table" or type(object[method]) ~= "function" then
        return nil
    end
    local ok, value = pcall(object[method], object, ...)
    if ok then
        return value
    end
    return nil
end

function F.fail(err)
    F.failures = F.failures + 1
    local ok, text = pcall(tostring, err)
    F.lastError = ok and text or "?"
    if type(ns.errorLog) == "table" and type(ns.errorLog.module) == "function" then
        pcall(ns.errorLog.module, "QuestFinder", F.lastError)
    end
end

function F.safe(fn)
    return function(...)
        local ok, err = pcall(fn, ...)
        if not ok then
            F.fail(err)
        end
    end
end

function F.say(text)
    if type(text) ~= "string" then
        return
    end
    if type(ns.say) == "function" then
        pcall(ns.say, text)
    elseif type(print) == "function" then
        print(text)
    end
end

function F.after(delay, fn)
    if not (C_Timer and type(C_Timer.After) == "function") then
        return false
    end
    return pcall(C_Timer.After, delay, F.safe(fn)) == true
end

function F.now()
    local ok, value = pcall(GetTime)
    return ok and F.numberOrNil(value) or 0
end

function F.q()
    local q = ns.instanceQuests
    if type(q) ~= "table" then
        return nil
    end
    return q
end

function F.db()
    if type(ns.getDB) == "function" then
        local ok, db = pcall(ns.getDB)
        if ok and type(db) == "table" and not F.isSecretTable(db) then
            return db
        end
    end
    if type(BetterMapsDB) == "table" and not F.isSecretTable(BetterMapsDB) then
        return BetterMapsDB
    end
    return F.EMPTY
end

function F.combat()
    if type(InCombatLockdown) ~= "function" then
        return false
    end
    local ok, value = pcall(InCombatLockdown)
    return ok and not F.isSecret(value) and value == true
end

function F.gamepad()
    if type(ns.gamepadSafe) ~= "function" then
        return false
    end
    local ok, value = pcall(ns.gamepadSafe)
    return ok and value == true
end

function F.map()
    local map = rawget(_G, "WorldMapFrame")
    if type(map) ~= "table" then
        return nil
    end
    return map
end

function F.mapShown()
    return F.call(F.map(), "IsShown") == true
end

function F.canvas()
    local map = F.map()
    if not map then
        return nil
    end
    local canvas = F.call(map, "GetCanvas")
    if type(canvas) ~= "table" then
        local container = map.ScrollContainer
        canvas = type(container) == "table" and container.Child or nil
    end
    if type(canvas) ~= "table" or type(canvas.GetWidth) ~= "function" then
        return nil
    end
    return canvas
end

function F.view()
    local view = ns.dungeonView
    if type(view) ~= "table" then
        return nil
    end
    return view
end

function F.chars(text)
    local count = 0
    for _ in string.gmatch(text, "[^\128-\191]") do
        count = count + 1
    end
    return count
end

function F.fold(text)
    text = string.gsub(text, "[A-Z]", function(char)
        return string.char(string.byte(char) + 32)
    end)
    text = string.gsub(text, "\195[\132\150\156]", F.UPPER)
    return text
end

function F.needle(text)
    if F.isSecret(text) or type(text) ~= "string" then
        return nil
    end
    text = string.match(text, "^%s*(.-)%s*$") or ""
    if F.chars(text) < F.MIN_CHARS then
        return nil
    end
    return F.fold(text)
end

function F.usable(place)
    local Q = F.q()
    if not Q or type(place) ~= "table" then
        return false
    end
    if Q.idOrNil(place.map, Q.MAX_MAP) then
        return Q.inUnit(Q.numberOrNil(place.x), Q.numberOrNil(place.y))
    end
    return Q.idOrNil(place.inst, Q.MAX_MAP) ~= nil and Q.stringOrNil(place.room) ~= nil
end

function F.placeFor(questID)
    local Q = F.q()
    questID = Q and Q.idOrNil(questID)
    if not questID then
        return nil, nil, "none"
    end
    local status = Q.status(questID)
    if status == "done" then
        return nil, nil, "done"
    end
    local field = status == "log" and "turnin" or "giver"
    local place = Q.tableOrNil((Q.fieldPlace(Q.record(questID, false), Q.shipped(questID), field)))
    if not F.usable(place) then
        return nil, field, "noplace"
    end
    return place, field, "ok"
end

function F.canShow(questID)
    local place = F.placeFor(questID)
    return place ~= nil
end

function F.instOf(questID)
    local Q = F.q()
    local _, inst = Q.dataQuest(questID)
    if inst then
        return inst
    end
    local rec = Q.record(questID, false)
    inst = rec and Q.idOrNil(rec.inst, Q.MAX_MAP)
    if inst then
        return inst
    end
    local ship = Q.shipped(questID)
    return ship and ship.inst or nil
end

function F.hay(questID, title)
    local Q = F.q()
    local rec, ship = Q.record(questID, false), Q.shipped(questID)
    local parts = { title or Q.titleOf(questID) }
    for index = 1, #F.FIELDS do
        local place = Q.tableOrNil((Q.fieldPlace(rec, ship, F.FIELDS[index])))
        local text = place and Q.placeText(place, true)
        if text then
            parts[#parts + 1] = text
        end
    end
    local inst = F.instOf(questID)
    if inst then
        parts[#parts + 1] = Q.instanceName(inst)
    end
    return F.fold(table.concat(parts, "\n"))
end

function F.matches(questID, title, needle)
    if not needle then
        return true
    end
    return string.find(F.hay(questID, title), needle, 1, true) ~= nil
end

function F.allIDs()
    local Q = F.q()
    local ids, seen = {}, {}
    local list = Q.allIDs(Q.store(false))
    for index = 1, #list do
        if not seen[list[index]] then
            seen[list[index]] = true
            ids[#ids + 1] = list[index]
        end
    end
    for id in pairs(Q.dataIndex()) do
        if not seen[id] then
            seen[id] = true
            ids[#ids + 1] = id
        end
    end
    return ids
end

function F.search(text)
    local Q = F.q()
    local needle = F.needle(text)
    local list = {}
    if not Q or not needle then
        return list, needle
    end
    local ids = F.allIDs()
    for index = 1, #ids do
        local id = ids[index]
        local title = Q.titleOf(id)
        if F.matches(id, title, needle) then
            local place, field, state = F.placeFor(id)
            list[#list + 1] = { id = id, title = title, inst = F.instOf(id), place = place, field = field,
                state = state, showable = place ~= nil }
        end
    end
    table.sort(list, function(a, b)
        if a.showable ~= b.showable then
            return a.showable
        end
        if a.title ~= b.title then
            return a.title < b.title
        end
        return a.id < b.id
    end)
    return list, needle
end

function F.whereText(target)
    local Q = F.q()
    if target.room then
        return string.format("%s, %s", target.room, Q.instanceName(target.inst))
    end
    if target.map then
        return Q.zoneName(target.map) or ("#" .. tostring(target.map))
    end
    return "?"
end

function F.resultText(item)
    local Q = F.q()
    local parts = { item.title }
    if item.place then
        local where = Q.placeText(item.place, true)
        if where then
            parts[#parts + 1] = where
        end
    else
        parts[#parts + 1] = item.state == "done" and L.QFIND_STATE_DONE or L.QFIND_STATE_NOPLACE
    end
    if item.inst then
        parts[#parts + 1] = "[" .. Q.instanceName(item.inst) .. "]"
    end
    return table.concat(parts, " - ")
end

function F.target()
    local db = F.db()
    local target = db ~= F.EMPTY and db.questTarget or nil
    if type(target) ~= "table" or F.isSecretTable(target) then
        return nil
    end
    local Q = F.q()
    if not Q or not Q.idOrNil(target.questID) or not F.KINDS[target.kind] then
        return nil
    end
    if not (Q.idOrNil(target.map, Q.MAX_MAP) or Q.idOrNil(target.inst, Q.MAX_MAP)) then
        return nil
    end
    return target
end

function F.panelChanged()
    local Q = F.q()
    if Q and type(Q.schedulePanel) == "function" then
        pcall(Q.schedulePanel)
    end
    local view = F.view()
    if view and type(view.now) == "function" then
        pcall(view.now)
    end
    local hub = ns.hub
    if type(hub) == "table" and type(hub.questFinderChanged) == "function" then
        pcall(hub.questFinderChanged)
    end
end

function F.show(questID)
    local Q = F.q()
    questID = Q and Q.idOrNil(questID)
    if not questID then
        return false
    end
    local place, field, state = F.placeFor(questID)
    if not place then
        if state == "done" then
            F.say(string.format(L.QFIND_ALREADY_DONE, Q.titleOf(questID)))
        else
            F.say(L.INSTQ_NO_PLACE)
        end
        return false
    end
    local db = F.db()
    if db == F.EMPTY then
        return false
    end
    local target = { questID = questID, kind = field, npc = Q.idOrNil(place.npc), name = Q.stringOrNil(place.name),
        title = Q.titleOf(questID) }
    if Q.idOrNil(place.map, Q.MAX_MAP) then
        target.map, target.x, target.y = place.map, place.x, place.y
    else
        target.inst, target.room = place.inst, place.room
    end
    local id, inside = Q.currentInstance()
    if target.inst and inside and id == target.inst then
        target.wasInside = true
    end
    db.questTarget = target
    F.near = false
    F.clickAt = nil
    F.since = F.CHECK
    F.say(string.format(L.QFIND_SET, target.name or L.QFIND_NPC_UNKNOWN, target.title, F.whereText(target)))
    if not target.name then
        F.say(L.QFIND_NO_NAME)
    end
    F.panelChanged()
    if target.inst and not (inside and id == target.inst) then
        F.say(string.format(L.QFIND_INSIDE_LATER, Q.instanceName(target.inst)))
        F.sync()
        return true
    end
    F.openMap(target)
    F.check()
    return true
end

function F.openMap(target)
    target = target or F.target()
    if not target then
        return false
    end
    if F.gamepad() then
        F.say(L.INSTQ_GAMEPAD_MAP)
        return false
    end
    if F.combat() then
        F.pendingOpen = true
        F.say(L.QFIND_COMBAT_OPEN)
        return false
    end
    F.pendingOpen = false
    F.ensureDriver()
    local map = F.map()
    if not map then
        F.say(L.INSTQ_MAP_FAILED)
        return false
    end
    if not F.mapShown() then
        local opened = false
        if type(ToggleWorldMap) == "function" then
            opened = pcall(ToggleWorldMap) == true
        end
        if not opened and type(ShowUIPanel) == "function" then
            opened = pcall(ShowUIPanel, map) == true
        end
        if not opened then
            F.say(L.INSTQ_MAP_FAILED)
            return false
        end
    end
    F.info.opened = F.info.opened + 1
    if target.map then
        local shown = F.numberOrNil(F.call(map, "GetMapID"))
        if shown ~= target.map and type(map.SetMapID) == "function" then
            if pcall(map.SetMapID, map, target.map) then
                F.info.mapSet = F.info.mapSet + 1
            end
        end
    end
    return true
end

function F.clear(reason, quiet)
    local target = F.target()
    local db = F.db()
    if db ~= F.EMPTY then
        db.questTarget = nil
    end
    F.near = false
    F.clickAt = nil
    F.pendingOpen = false
    F.hidePin()
    F.sync()
    F.info.lastClear = reason
    if target and not quiet then
        local title = target.title or "?"
        if reason == "accepted" then
            F.say(string.format(L.QFIND_DONE_GIVER, title))
        elseif reason == "turnedin" then
            F.say(string.format(L.QFIND_DONE_TURNIN, title))
        elseif reason == "left" then
            F.say(string.format(L.QFIND_LEFT, title))
        else
            F.say(L.QFIND_CLEARED)
        end
    elseif not target and not quiet and reason == "user" then
        F.say(L.QFIND_NONE)
    end
    F.panelChanged()
    return target ~= nil
end

function F.wantsWorld(id)
    local target = F.target()
    if not target or not target.inst or target.inst ~= id then
        return false
    end
    local Q = F.q()
    local room = Q.roomByName(target.inst, target.room)
    return room ~= nil and room.view == "world" and Q.numberOrNil(room.x) ~= nil
end

function F.roomMatches(target, room)
    if type(room) ~= "table" then
        return false
    end
    if room.name == target.room or room.en == target.room then
        return true
    end
    local Q = F.q()
    return Q.roomByName(target.inst, target.room) == room
end

function F.worldSize(map)
    if not (C_Map and type(C_Map.GetMapWorldSize) == "function") then
        return nil, nil
    end
    local ok, width, height = pcall(C_Map.GetMapWorldSize, map)
    width, height = ok and F.numberOrNil(width), ok and F.numberOrNil(height)
    if not width or not height or width <= 0 or height <= 0 then
        return nil, nil
    end
    return width, height
end

function F.isNear(target, id, inside)
    local Q = F.q()
    F.info.dist, F.info.unit, F.info.room = nil, nil, nil
    if target.inst then
        if not inside or id ~= target.inst then
            return false
        end
        local room = Q.currentRoom(id)
        F.info.room = room and Q.roomName(room) or nil
        return F.roomMatches(target, room)
    end
    if inside or not (C_Map and type(C_Map.GetPlayerMapPosition) == "function") then
        return false
    end
    local ok, vector = pcall(C_Map.GetPlayerMapPosition, target.map, "player")
    local x, y = Q.vectorXY(ok and vector or nil)
    if not Q.inUnit(x, y) or not Q.numberOrNil(target.x) or not Q.numberOrNil(target.y) then
        return false
    end
    local dx, dy = x - target.x, y - target.y
    local width, height = F.worldSize(target.map)
    if width then
        local dist = math.sqrt((dx * width) ^ 2 + (dy * height) ^ 2)
        F.info.dist, F.info.unit = dist, "yd"
        return dist < F.NEAR_YARDS
    end
    local dist = math.sqrt(dx * dx + dy * dy)
    F.info.dist, F.info.unit = dist, "share"
    return dist < F.NEAR_SHARE
end

function F.check()
    F.info.checks = F.info.checks + 1
    local target = F.target()
    local Q = F.q()
    if not target or not Q then
        F.near = false
        F.hidePin()
        F.sync()
        return
    end
    local status = Q.status(target.questID)
    if target.kind == "giver" and status ~= "open" then
        F.clear("accepted")
        return
    end
    if target.kind == "turnin" and status == "done" then
        F.clear("turnedin")
        return
    end
    local id, inside = Q.currentInstance()
    if target.inst then
        if inside and id == target.inst then
            target.wasInside = true
        elseif target.wasInside then
            F.clear("left")
            return
        end
    end
    local near = F.isNear(target, id, inside)
    if near ~= F.near then
        F.near = near
        if near then
            F.say(string.format(target.name and L.QFIND_ARRIVED or L.QFIND_ARRIVED_NONAME, target.name or "?"))
        end
    end
    F.sync()
end

function F.spot(target)
    if not F.mapShown() then
        return nil, nil, "closed"
    end
    if F.gamepad() then
        return nil, nil, "gamepad"
    end
    local view = F.view()
    local active = view and view.active == true
    if target.inst then
        if not active or type(view.state) ~= "table" or view.state.id ~= target.inst then
            return nil, nil, "noview"
        end
        local layout = view.layout
        if type(layout) ~= "table" then
            return nil, nil, "nolayout"
        end
        local fw, fh = F.numberOrNil(layout.frameWidth), F.numberOrNil(layout.frameHeight)
        if not fw or not fh or fw <= 0 or fh <= 0 then
            return nil, nil, "nolayout"
        end
        local Q = F.q()
        local room = Q.roomByName(target.inst, target.room)
        local rx, ry = room and Q.numberOrNil(room.x), room and Q.numberOrNil(room.y)
        local mode = "room"
        if layout.view ~= "world" or not rx or not ry or room.view ~= "world" then
            rx, ry, mode = 0.5, 0.5, "center"
        end
        local px = layout.left + rx * layout.width
        local py = layout.top + ry * layout.height
        return px / fw, py / fh, mode
    end
    if active then
        return nil, nil, "dungeon"
    end
    local shown = F.numberOrNil(F.call(F.map(), "GetMapID"))
    if shown ~= target.map then
        return nil, nil, "othermap"
    end
    return target.x, target.y, "zone"
end

function F.ensurePin(canvas)
    local pin = F.pin
    if not pin then
        pin = CreateFrame("Frame", nil, canvas)
        pin:SetSize(F.SIZE, F.SIZE)
        local icon = pin:CreateTexture(nil, "OVERLAY")
        icon:SetAllPoints(pin)
        icon:SetTexture(F.ICON)
        pin.icon = icon
        pin:EnableMouse(true)
        if type(pin.SetMouseClickEnabled) == "function" then
            pcall(pin.SetMouseClickEnabled, pin, false)
        end
        if type(pin.SetMouseMotionEnabled) == "function" then
            pcall(pin.SetMouseMotionEnabled, pin, true)
        end
        if type(ns.hoverRegister) == "function" then
            ns.hoverRegister(pin, F.safe(F.pinEnter), F.safe(F.hideTip))
        end
        pin:Hide()
        F.pin = pin
    elseif F.call(pin, "GetParent") ~= canvas then
        pcall(pin.SetParent, pin, canvas)
        pin.mapCanvasScale = nil
    end
    return pin
end

function F.hidePin()
    local pin = F.pin
    if pin then
        pin.mapActive = false
        pcall(pin.Hide, pin)
    end
    F.info.where = "-"
end

function F.layer(pin, canvas, mode)
    local view = F.view()
    if (mode == "room" or mode == "center") and view and type(view.levels) == "table" then
        local level = F.numberOrNil(view.levels.marker)
        if level then
            local strata = F.call(canvas, "GetFrameStrata")
            if type(strata) == "string" and not F.isSecret(strata) and F.call(pin, "GetFrameStrata") ~= strata then
                pcall(pin.SetFrameStrata, pin, strata)
            end
            if F.call(pin, "GetFrameLevel") ~= level + F.DUNGEON_GAP then
                pcall(pin.SetFrameLevel, pin, level + F.DUNGEON_GAP)
            end
            return
        end
    end
    if type(ns.mapLayerPin) == "function" then
        pcall(ns.mapLayerPin, pin, canvas, F.LEVEL)
    end
end

function F.style(pin)
    local color = F.near and F.COLOR_ACTIVE or F.COLOR_IDLE
    if pin.colorActive ~= F.near then
        pin.colorActive = F.near
        pcall(pin.icon.SetVertexColor, pin.icon, color[1], color[2], color[3])
    end
    local alpha = 1
    if F.near then
        alpha = 0.55 + 0.45 * math.abs(math.sin(F.now() * math.pi / F.PULSE))
    end
    pcall(pin.SetAlpha, pin, alpha)
end

function F.place()
    local target = F.target()
    local canvas = F.canvas()
    if not target or not canvas then
        F.hidePin()
        return
    end
    local nx, ny, mode = F.spot(target)
    F.info.where = mode
    local Q = F.q()
    if not nx or not Q.inUnit(nx, ny) then
        if F.pin then
            F.pin.mapActive = false
            pcall(F.pin.Hide, F.pin)
        end
        return
    end
    local pin = F.ensurePin(canvas)
    pin.mapX, pin.mapY, pin.mapActive, pin.mode = nx, ny, true, mode
    F.layer(pin, canvas, mode)
    F.style(pin)
    if type(ns.mapPlacePin) == "function" then
        ns.mapPlacePin(pin, true)
    else
        pin:ClearAllPoints()
        pin:SetPoint("CENTER", canvas, "TOPLEFT", nx * (F.numberOrNil(F.call(canvas, "GetWidth")) or 0),
            -ny * (F.numberOrNil(F.call(canvas, "GetHeight")) or 0))
        pin:Show()
    end
    F.follow(false)
end

function F.macroText(name)
    name = string.gsub(name, "[\r\n]", "")
    return "/targetexact " .. name .. "\n/tm " .. tostring(F.STAR)
end

function F.ensureButton()
    if F.button then
        return F.button
    end
    if F.combat() or type(CreateFrame) ~= "function" then
        return nil
    end
    local ok, button = pcall(CreateFrame, "Button", nil, UIParent, "SecureActionButtonTemplate")
    if not ok or type(button) ~= "table" then
        F.info.buttonError = tostring(button)
        return nil
    end
    pcall(button.SetFrameStrata, button, F.STRATA)
    pcall(button.RegisterForClicks, button, "LeftButtonUp", "LeftButtonDown")
    pcall(button.SetAttribute, button, "type", "macro")
    pcall(button.SetSize, button, F.SIZE, F.SIZE)
    button:SetScript("OnEnter", F.safe(F.buttonEnter))
    button:SetScript("OnLeave", F.safe(F.hideTip))
    button:SetScript("PostClick", F.safe(F.onClicked))
    button:Hide()
    F.button = button
    return button
end

function F.pinVisible()
    local pin = F.pin
    return pin ~= nil and pin.mapActive == true and F.call(pin, "IsVisible") == true
end

function F.wanted()
    local target = F.target()
    return target ~= nil and F.near and target.name ~= nil and F.mapShown() and F.pinVisible()
end

function F.sync()
    if F.combat() then
        F.pendingSync = true
        F.info.blocked = F.info.blocked + 1
        return false
    end
    F.pendingSync = false
    F.info.syncs = F.info.syncs + 1
    local want = F.wanted()
    local button = want and F.ensureButton() or F.button
    if not button then
        return true
    end
    if want then
        local text = F.macroText(F.target().name)
        if button.macro ~= text then
            pcall(button.SetAttribute, button, "macrotext", text)
            button.macro = text
        end
        F.follow(true)
        if F.call(button, "IsShown") ~= true then
            pcall(button.Show, button)
        end
    elseif F.call(button, "IsShown") == true then
        pcall(button.Hide, button)
        button.placedX = nil
    end
    return true
end

function F.follow(force)
    local button, pin = F.button, F.pin
    if not button or not pin or F.combat() then
        return
    end
    if not force and F.call(button, "IsShown") ~= true then
        return
    end
    local ok, cx, cy = pcall(pin.GetCenter, pin)
    cx, cy = ok and F.numberOrNil(cx), ok and F.numberOrNil(cy)
    local eff = F.numberOrNil(F.call(pin, "GetEffectiveScale"))
    local parentEff = F.numberOrNil(F.call(UIParent, "GetEffectiveScale")) or 1
    local width = F.numberOrNil(F.call(pin, "GetWidth")) or F.SIZE
    if not cx or not cy or not eff or eff <= 0 or parentEff <= 0 then
        return
    end
    local x, y = cx * eff / parentEff, cy * eff / parentEff
    local size = width * eff / parentEff
    if button.placedX and math.abs(button.placedX - x) < F.MOVE_EPSILON
        and math.abs(button.placedY - y) < F.MOVE_EPSILON and math.abs(button.placedSize - size) < F.MOVE_EPSILON then
        return
    end
    pcall(button.ClearAllPoints, button)
    pcall(button.SetPoint, button, "CENTER", UIParent, "BOTTOMLEFT", x, y)
    pcall(button.SetSize, button, size, size)
    button.placedX, button.placedY, button.placedSize = x, y, size
end

function F.combatStart()
    if F.combat() then
        return
    end
    local button = F.button
    if button and F.call(button, "IsShown") == true then
        pcall(button.Hide, button)
        button.placedX = nil
    end
end

function F.combatEnd()
    if F.pendingOpen and F.target() then
        F.openMap()
    end
    F.pendingOpen = false
    F.check()
end

function F.tip()
    if type(ns.tip) ~= "function" then
        return nil
    end
    local ok, tip = pcall(ns.tip)
    if ok and type(tip) == "table" then
        return tip
    end
    return nil
end

function F.hideTip()
    local tip = F.tip()
    if tip then
        pcall(tip.Hide, tip)
    end
end

function F.tipLines(tip)
    local target = F.target()
    if not target then
        return false
    end
    local function line(text, color, wrap)
        color = color or F.COLOR_WHITE
        pcall(tip.AddLine, tip, text, color[1], color[2], color[3], wrap and true or false)
    end
    line(target.title or "?", F.COLOR_GOLD)
    line(string.format(target.kind == "turnin" and L.QFIND_TIP_TURNIN or L.QFIND_TIP_GIVER,
        target.name or L.QFIND_NPC_UNKNOWN))
    line(F.whereText(target), F.COLOR_GRAY)
    if F.pin and F.pin.mode == "center" then
        line(L.QFIND_TIP_ROOM_ONLY, F.COLOR_GRAY, true)
    end
    if not F.near then
        line(L.QFIND_TIP_GO, F.COLOR_HINT, true)
    elseif not target.name then
        line(L.QFIND_NO_NAME, F.COLOR_WARN, true)
    elseif F.combat() then
        line(L.QFIND_TIP_COMBAT, F.COLOR_WARN, true)
    else
        line(L.QFIND_TIP_CLICK, F.COLOR_HINT, true)
        line(L.QFIND_TIP_RAID, F.COLOR_GRAY, true)
    end
    return true
end

function F.pinEnter(pin)
    local tip = F.tip()
    if not tip then
        return
    end
    if type(ns.mapTooltipOwner) == "function" then
        pcall(ns.mapTooltipOwner, pin)
    else
        pcall(tip.SetOwner, tip, pin, "ANCHOR_RIGHT")
    end
    if F.tipLines(tip) then
        pcall(tip.Show, tip)
    end
end

function F.buttonEnter(button)
    local tip = F.tip()
    if not tip then
        return
    end
    pcall(tip.SetOwner, tip, button, "ANCHOR_RIGHT")
    if F.tipLines(tip) then
        pcall(tip.Show, tip)
    end
end

function F.onClicked()
    F.clickAt = F.now()
    F.info.clicks = F.info.clicks + 1
    if not F.checkStar() then
        F.after(F.CLICK_WAIT, F.clickResult)
    end
end

function F.targetName()
    if type(UnitName) ~= "function" then
        return nil
    end
    local ok, name = pcall(UnitName, "target")
    return ok and F.stringOrNil(name) or nil
end

function F.starIndex()
    if type(GetRaidTargetIndex) ~= "function" then
        return nil
    end
    local ok, index = pcall(GetRaidTargetIndex, "target")
    return ok and F.numberOrNil(index) or nil
end

function F.checkStar()
    local target = F.target()
    if not F.clickAt or not target or F.now() - F.clickAt > F.CLICK_WINDOW then
        return false
    end
    local name = F.targetName()
    if name and name == target.name and F.starIndex() == F.STAR then
        F.clickAt = nil
        F.info.starred = F.info.starred + 1
        F.say(string.format(L.QFIND_STARRED, name))
        return true
    end
    return false
end

function F.clickResult()
    if not F.clickAt then
        return
    end
    if F.checkStar() then
        return
    end
    F.clickAt = nil
    local target = F.target()
    if not target then
        return
    end
    if F.targetName() == target.name then
        F.say(string.format(L.QFIND_NO_STAR, target.name))
    else
        F.say(string.format(L.QFIND_NOT_FOUND, target.name or "?"))
    end
end

function F.tick(elapsed)
    if not F.target() then
        if F.pin and F.pin.mapActive then
            F.hidePin()
        end
        return
    end
    F.since = F.since + (F.numberOrNil(elapsed) or 0)
    if F.since >= F.CHECK then
        F.since = 0
        F.check()
    end
    F.place()
    local shown = F.button ~= nil and F.call(F.button, "IsShown") == true
    if F.wanted() ~= shown and not F.combat() then
        F.sync()
    end
end

if type(ns.perfWrap) == "function" then
    F.tick = ns.perfWrap("questfinder", F.tick)
end

function F.onUpdate(_, elapsed)
    local ok, err = pcall(F.tick, elapsed)
    if not ok then
        F.fail(err)
    end
end

function F.ensureDriver()
    if F.driver then
        return true
    end
    local map = F.map()
    if not map or type(CreateFrame) ~= "function" then
        return false
    end
    local driver = CreateFrame("Frame", nil, map)
    driver:SetScript("OnUpdate", F.onUpdate)
    F.driver = driver
    return true
end

function F.onMapShow()
    F.ensureDriver()
    F.since = F.CHECK
end

function F.onMapHide()
    F.hidePin()
    F.sync()
end

function F.find(text)
    local list, needle = F.search(text)
    if not needle then
        F.say(string.format(L.QFIND_TOO_SHORT, F.MIN_CHARS))
        return list
    end
    F.lastFind = {}
    if #list == 0 then
        F.say(L.QFIND_NO_HITS)
        return list
    end
    if #list == 1 then
        F.lastFind[1] = list[1].id
        F.show(list[1].id)
        return list
    end
    F.say(string.format(L.QFIND_HITS, #list))
    for index = 1, math.min(#list, F.CHAT_MAX) do
        F.lastFind[index] = list[index].id
        F.say(string.format("%d. %s", index, F.resultText(list[index])))
    end
    if #list > F.CHAT_MAX then
        F.say(string.format(L.QFIND_MORE, #list - F.CHAT_MAX))
    end
    F.say(L.QFIND_PICK)
    return list
end

function F.showFound(number)
    number = tonumber(number)
    local id = number and F.lastFind[math.floor(number)]
    if not id then
        F.say(L.QFIND_BAD_NUMBER)
        return false
    end
    return F.show(id)
end

function F.isCommand(word)
    return F.FIND_WORDS[word] == true or F.SHOW_WORDS[word] == true or F.CLEAR_WORDS[word] == true
end

function F.command(action, raw)
    raw = type(raw) == "table" and raw or {}
    if F.FIND_WORDS[action] then
        local parts = {}
        for index = 2, #raw do
            if type(raw[index]) == "string" and not F.isSecret(raw[index]) then
                parts[#parts + 1] = raw[index]
            end
        end
        F.find(table.concat(parts, " "))
    elseif F.SHOW_WORDS[action] then
        F.showFound(raw[2])
    elseif F.CLEAR_WORDS[action] then
        F.clear("user")
    end
end

function F.onOff(value)
    return value and L.STATE_ON or L.STATE_OFF
end

function F.debugLines()
    local lines = {}
    local target = F.target()
    local Q = F.q()
    if target then
        lines[#lines + 1] = string.format(L.QFIND_DBG_TARGET, target.title or "?", target.questID,
            target.kind == "turnin" and L.QFIND_KIND_TURNIN or L.QFIND_KIND_GIVER, target.name or "?",
            F.whereText(target), target.x and string.format("%.3f/%.3f", target.x, target.y) or "-")
        local dist = "-"
        if F.info.dist then
            dist = F.info.unit == "yd" and string.format("%.0f m", F.info.dist)
                or string.format("%.1f %%", F.info.dist * 100)
        end
        lines[#lines + 1] = string.format(L.QFIND_DBG_STATE, L[Q.STATUS_TEXT[Q.status(target.questID)]], dist,
            F.info.room or "-", F.onOff(F.near), tostring(F.info.where or "-"))
    else
        lines[#lines + 1] = L.QFIND_DBG_NONE
    end
    local button = F.button
    lines[#lines + 1] = string.format(L.QFIND_DBG_BUTTON, button and L.STATE_YES or L.STATE_NO,
        F.onOff(button and F.call(button, "IsShown") == true), button and button.macro and
        (string.gsub(button.macro, "\n", " | ")) or "-", F.onOff(F.combat()), F.onOff(F.pendingOpen),
        F.onOff(F.pendingSync), F.info.clicks, F.info.starred, F.info.checks)
    return lines
end

function F.onEvent(event, ...)
    if F.isSecret(event) or type(event) ~= "string" then
        return
    end
    if event == "ADDON_LOADED" then
        local name = ...
        if F.isSecret(name) or name ~= "Blizzard_WorldMap" then
            return
        end
        F.ensureDriver()
    elseif event == "PLAYER_LOGIN" then
        F.ensureDriver()
    elseif event == "PLAYER_REGEN_DISABLED" then
        F.combatStart()
    elseif event == "PLAYER_REGEN_ENABLED" then
        F.combatEnd()
    elseif event == "PLAYER_TARGET_CHANGED" or event == "RAID_TARGET_UPDATE" then
        F.checkStar()
    elseif event == "QUEST_TURNED_IN" or event == "QUEST_REMOVED" then
        if F.target() then
            F.check()
            F.after(0.3, F.check)
        end
    elseif F.target() then
        F.check()
    end
end

if type(ns.onMapShow) == "function" then
    ns.onMapShow(F.safe(F.onMapShow))
end
if type(ns.onMapHide) == "function" then
    ns.onMapHide(F.safe(F.onMapHide))
end

pcall(F.ensureDriver)

pcall(function()
    local frame = CreateFrame("Frame")
    frame:SetScript("OnEvent", function(_, event, ...)
        local ok, err = pcall(F.onEvent, event, ...)
        if not ok then
            F.fail(err)
        end
    end)
    for index = 1, #F.EVENTS do
        pcall(frame.RegisterEvent, frame, F.EVENTS[index])
    end
    F.eventFrame = frame
end)
