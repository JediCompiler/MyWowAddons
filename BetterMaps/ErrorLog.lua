local ADDON, ns = ...
local L = ns.L

local E = {}
ns.errorLog = E

E.VERSION = "1.36.3"
E.MAX = 200
E.MAX_OTHER = 50
E.MAX_DEBUG = 15
E.MSG_LEN = 500
E.STACK_LEN = 1500
E.ADDON_LEN = 100
E.MERGE = 60
E.SHOW_LAST = 5
E.PAGE = 30
E.ROWS = 12
E.ROW_HEIGHT = 18
E.COPY_LIMIT = 60000
E.WIDTH = 700
E.HEIGHT = 500
E.NAME = "BetterMapsErrorFrame"
E.KINDS = { "lua", "blocked", "forbidden", "module", "debug" }
E.KIND_KEYS = { lua = "ERR_KIND_LUA", blocked = "ERR_KIND_BLOCKED", forbidden = "ERR_KIND_FORBIDDEN",
    module = "ERR_KIND_MODULE", debug = "ERR_KIND_DEBUG" }
E.KIND_COLORS = { lua = { 1, 0.35, 0.35 }, blocked = { 1, 0.6, 0.2 }, forbidden = { 1, 0.3, 0.8 },
    module = { 0.6, 0.8, 1 }, debug = { 0.6, 1, 0.6 } }
E.DEBUG_COMMANDS = {
    passages = "passages", uebergaenge = "passages", ["übergänge"] = "passages",
    caves = "caves", hoehlen = "caves", ["höhlen"] = "caves",
    switch = "switch", folgen = "switch",
    poi = "poi", kartenpunkte = "poi",
    way = "way", wegpunkt = "way",
    terrain = "terrain", gelaende = "terrain",
    dungeon = "dungeon", instanz = "dungeon", instance = "dungeon",
    hub = "hub", window = "hub",
}
E.collecting = nil
E.STYLE_NAMES = { game = true, classic = true, flat = true }
E.DIALOG_BACKDROP = {
    bgFile = "Interface\\DialogFrame\\UI-DialogBox-Background-Dark",
    edgeFile = "Interface\\DialogFrame\\UI-DialogBox-Border",
    tile = true, tileSize = 32, edgeSize = 32,
    insets = { left = 11, right = 12, top = 12, bottom = 11 },
}
E.INSET_BACKDROP = {
    bgFile = "Interface\\ChatFrame\\ChatFrameBackground",
    edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
    tile = true, tileSize = 16, edgeSize = 14,
    insets = { left = 3, right = 3, top = 3, bottom = 3 },
}
E.COLOR_WINDOW = { 0.09, 0.11, 0.14, 0.97 }
E.COLOR_PANEL = { 0.05, 0.05, 0.06, 0.85 }
E.COLOR_BUTTON = { 0.35, 0.08, 0.06, 1 }
E.COLOR_HOVER = { 1, 1, 1, 0.08 }
E.COLOR_SELECTED = { 1, 0.82, 0, 0.18 }
E.COLOR_DIM = { 0.65, 0.65, 0.65 }

E.memory = { entries = {}, dropped = 0 }
E.attached = nil
E.busy = false
E.STORM_WINDOW = 1
E.STORM_MAX = 5
E.stormStart = nil
E.stormUsed = 0
E.stormSkipped = 0
E.chained = false
E.previous = nil
E.handler = nil
E.blockedNoted = false
E.buildText = nil
E.versionText = nil
E.window = nil
E.broken = false
E.buildError = nil
E.mode = nil
E.selected = nil
E.offset = 0
E.failures = 0

function E.isSecret(value)
    if type(ns.isSecret) == "function" then
        local ok, result = pcall(ns.isSecret, value)
        return ok and result and true or false
    end
    if type(issecretvalue) == "function" then
        local ok, result = pcall(issecretvalue, value)
        return ok and result and true or false
    end
    return false
end

function E.isSecretTable(value)
    if type(issecrettable) == "function" then
        local ok, result = pcall(issecrettable, value)
        return ok and result and true or false
    end
    return false
end

function E.text(value, limit)
    if value == nil or E.isSecret(value) then
        return nil
    end
    local text = value
    if type(text) ~= "string" then
        local ok, converted = pcall(tostring, value)
        if not ok or type(converted) ~= "string" then
            return "?"
        end
        text = converted
    end
    if limit and #text > limit then
        text = string.sub(text, 1, limit)
    end
    return text
end

function E.say(text)
    if type(ns.say) == "function" then
        pcall(ns.say, text)
    elseif type(print) == "function" then
        pcall(print, "BetterMaps: " .. tostring(text))
    end
end

function E.now()
    if type(time) == "function" then
        local ok, value = pcall(time)
        if ok and type(value) == "number" and not E.isSecret(value) then
            return value
        end
    end
    return 0
end

function E.version()
    if E.versionText then
        return E.versionText
    end
    local value
    if type(C_AddOns) == "table" and type(C_AddOns.GetAddOnMetadata) == "function" then
        local ok, result = pcall(C_AddOns.GetAddOnMetadata, ADDON, "Version")
        if ok then
            value = result
        end
    end
    if value == nil and type(GetAddOnMetadata) == "function" then
        local ok, result = pcall(GetAddOnMetadata, ADDON, "Version")
        if ok then
            value = result
        end
    end
    value = E.text(value, 40)
    if not value or value == "" then
        value = E.VERSION
    end
    E.versionText = value
    return value
end

function E.build()
    if E.buildText then
        return E.buildText
    end
    local text = "?"
    if type(GetBuildInfo) == "function" then
        local ok, version, build, _, toc = pcall(GetBuildInfo)
        if ok then
            local parts = {}
            local versionText = E.text(version, 40)
            local buildText = E.text(build, 40)
            local tocText = E.text(toc, 40)
            if versionText and versionText ~= "" then
                parts[#parts + 1] = versionText
            end
            if buildText and buildText ~= "" then
                parts[#parts + 1] = buildText
            end
            if #parts > 0 then
                text = table.concat(parts, ".")
                if tocText and tocText ~= "" then
                    text = text .. " (" .. tocText .. ")"
                end
            end
        end
    end
    E.buildText = text
    return text
end

function E.mapID()
    if type(C_Map) ~= "table" or type(C_Map.GetBestMapForUnit) ~= "function" then
        return nil
    end
    local ok, mapID = pcall(C_Map.GetBestMapForUnit, "player")
    if ok and type(mapID) == "number" and not E.isSecret(mapID) then
        return mapID
    end
    return nil
end

function E.zone()
    if type(GetRealZoneText) ~= "function" then
        return nil
    end
    local ok, zone = pcall(GetRealZoneText)
    if ok and type(zone) == "string" and not E.isSecret(zone) and zone ~= "" then
        return string.sub(zone, 1, 100)
    end
    return nil
end

function E.stack(level)
    if type(debugstack) ~= "function" then
        return nil
    end
    local ok, stack = pcall(debugstack, level)
    if ok then
        return E.text(stack, E.STACK_LEN)
    end
    return nil
end

function E.enabled()
    local saved = BetterMapsDB
    if type(saved) == "table" and not E.isSecretTable(saved) and saved.errorLogEnabled == false then
        return false
    end
    return true
end

function E.clean(log)
    local entries = log.entries
    local kept = {}
    for index = 1, #entries do
        local entry = entries[index]
        if type(entry) == "table" and type(entry.msg) == "string" and type(entry.kind) == "string" then
            if type(entry.t) ~= "number" then
                entry.t = 0
            end
            if type(entry.count) ~= "number" or entry.count < 1 then
                entry.count = 1
            end
            kept[#kept + 1] = entry
        end
    end
    log.entries = kept
end

function E.trim(log)
    local entries = log.entries
    local extra = #entries - E.MAX
    if extra > 0 then
        local kept = {}
        for index = extra + 1, #entries do
            kept[#kept + 1] = entries[index]
        end
        log.entries = kept
        log.dropped = log.dropped + extra
    end
end

function E.attach(log)
    if type(log.entries) ~= "table" or E.isSecretTable(log.entries) then
        log.entries = {}
    end
    if type(log.dropped) ~= "number" or E.isSecret(log.dropped) or log.dropped < 0 then
        log.dropped = 0
    end
    E.clean(log)
    local memory = E.memory
    if memory ~= log then
        for index = 1, #memory.entries do
            log.entries[#log.entries + 1] = memory.entries[index]
        end
        log.dropped = log.dropped + (memory.dropped or 0)
        memory.entries = {}
        memory.dropped = 0
    end
    E.trim(log)
    E.attached = log
end

function E.data()
    local saved = BetterMapsDB
    if type(saved) ~= "table" or E.isSecretTable(saved) then
        return E.memory
    end
    local log = saved.errorLog
    if type(log) ~= "table" or E.isSecretTable(log) then
        log = { entries = {}, dropped = 0 }
        saved.errorLog = log
    end
    if E.attached ~= log or type(log.entries) ~= "table" or type(log.dropped) ~= "number" then
        E.attach(log)
    end
    return log
end

function E.owner(msg, stack)
    if type(msg) == "string" and string.find(msg, ADDON, 1, true) then
        return ADDON
    end
    if type(stack) == "string" and string.find(stack, ADDON, 1, true) then
        return ADDON
    end
    return "other"
end

function E.foreignCount(entries)
    local count = 0
    for index = 1, #entries do
        if entries[index].addon ~= ADDON then
            count = count + 1
        end
    end
    return count
end

function E.insert(kind, msg, stack, addon)
    if type(kind) ~= "string" then
        kind = "lua"
    end
    local text = E.text(msg, E.MSG_LEN)
    if not text or text == "" then
        text = "?"
    end
    local trace = E.text(stack, E.STACK_LEN)
    local who = E.text(addon, E.ADDON_LEN)
    if not who or who == "" then
        who = E.owner(text, trace)
    end
    local log = E.data()
    if E.stormSkipped > 0 then
        log.dropped = log.dropped + E.stormSkipped
        E.stormSkipped = 0
    end
    local entries = log.entries
    local now = E.now()
    for index = #entries, 1, -1 do
        local entry = entries[index]
        if now - entry.t > E.MERGE then
            break
        end
        if entry.msg == text and entry.kind == kind then
            entry.count = entry.count + 1
            E.changed()
            E.share(entry)
            return entry
        end
    end
    if who ~= ADDON and E.foreignCount(entries) >= E.MAX_OTHER then
        log.dropped = log.dropped + 1
        return nil
    end
    local entry = {
        t = now, kind = kind, addon = who, msg = text, stack = trace,
        version = E.version(), build = E.build(), map = E.mapID(), zone = E.zone(), pad = E.padState(), count = 1,
    }
    entries[#entries + 1] = entry
    E.trim(log)
    E.changed()
    E.share(entry)
    return entry
end

function E.share(entry)
    local sync = ns.sync
    if type(sync) == "table" and type(sync.error) == "function" then
        pcall(sync.error, entry)
    end
end

function E.add(kind, msg, stack, addon)
    if E.busy or not E.enabled() then
        return nil
    end
    E.busy = true
    local ok, entry = pcall(E.insert, kind, msg, stack, addon)
    E.busy = false
    if ok then
        return entry
    end
    E.failures = E.failures + 1
    return nil
end

function E.plain(text)
    text = string.gsub(text, "|c%x%x%x%x%x%x%x%x", "")
    text = string.gsub(text, "|r", "")
    text = string.gsub(text, "|T.-|t", "")
    text = string.gsub(text, "|A.-|a", "")
    text = string.gsub(text, "|H.-|h(.-)|h", "%1")
    text = string.gsub(text, "||", "|")
    return text
end

function E.insertNote(title, lines)
    local parts = {}
    for index = 1, #lines do
        local line = E.text(lines[index])
        if line then
            parts[#parts + 1] = E.plain(line)
        end
    end
    local text = E.text(E.plain(E.text(title) or "?"), E.MSG_LEN)
    if not text or text == "" then
        text = "?"
    end
    local log = E.data()
    local entries = log.entries
    local entry = {
        t = E.now(), kind = "debug", addon = ADDON, msg = text,
        stack = E.text(table.concat(parts, "\n"), E.STACK_LEN),
        version = E.version(), build = E.build(), map = E.mapID(), zone = E.zone(), pad = E.padState(), count = 1,
    }
    entries[#entries + 1] = entry
    local debugCount = 0
    for index = 1, #entries do
        if entries[index].kind == "debug" then
            debugCount = debugCount + 1
        end
    end
    local index = 1
    while debugCount > E.MAX_DEBUG and index <= #entries do
        if entries[index].kind == "debug" then
            table.remove(entries, index)
            debugCount = debugCount - 1
        else
            index = index + 1
        end
    end
    E.trim(log)
    E.changed()
    return entry
end

function E.note(title, lines)
    if E.busy or not E.enabled() or type(lines) ~= "table" or E.isSecretTable(lines) then
        return nil
    end
    E.busy = true
    local ok, entry = pcall(E.insertNote, title, lines)
    E.busy = false
    if ok then
        return entry
    end
    E.failures = E.failures + 1
    return nil
end

function E.collect(text)
    local lines = E.collecting
    if type(lines) == "table" then
        lines[#lines + 1] = text
    end
end

function E.debugTitle(message)
    if type(message) ~= "string" or E.isSecret(message) then
        return nil
    end
    local first, second = string.match(string.lower(message), "^%s*(%S+)%s*(%S*)")
    if not first then
        return nil
    end
    if first == "mapdebug" or first == "debug" then
        return first
    end
    if first == "zoom" and second == "" then
        return "zoom"
    end
    local name = E.DEBUG_COMMANDS[first]
    if name and second == "debug" then
        return name .. " debug"
    end
    return nil
end

function E.capture(title, fn, ...)
    if E.collecting then
        return pcall(fn, ...)
    end
    local lines = {}
    E.collecting = lines
    local ok, err = pcall(fn, ...)
    E.collecting = nil
    E.note(title, lines)
    return ok, err
end

function E.module(name, err)
    local label = E.text(name, 60) or "?"
    local text = E.text(err, E.MSG_LEN) or "?"
    return E.add("module", label .. ": " .. text, nil, ADDON)
end

function E.finish(name, ok, ...)
    if not ok then
        E.module(name, (...))
    end
    return ok, ...
end

function ns.safeCall(name, fn, ...)
    if type(fn) ~= "function" then
        E.module(name, "no function")
        return false
    end
    return E.finish(name, pcall(fn, ...))
end

function E.gate()
    local now = 0
    if type(GetTime) == "function" then
        local ok, value = pcall(GetTime)
        if ok and type(value) == "number" and not E.isSecret(value) then
            now = value
        end
    end
    if not E.stormStart or now - E.stormStart >= E.STORM_WINDOW or now < E.stormStart then
        E.stormStart = now
        E.stormUsed = 0
    end
    if E.stormUsed >= E.STORM_MAX then
        E.stormSkipped = E.stormSkipped + 1
        return false
    end
    E.stormUsed = E.stormUsed + 1
    return true
end

function E.onLuaError(msg, stack)
    E.add("lua", msg, stack)
end

function E.chain()
    if E.chained or type(seterrorhandler) ~= "function" or type(geterrorhandler) ~= "function" then
        return false
    end
    local ok, previous = pcall(geterrorhandler)
    if not ok or type(previous) ~= "function" then
        return false
    end
    E.previous = previous
    local handler = function(msg, ...)
        if not E.busy and E.gate() then
            local stack
            if type(debugstack) == "function" then
                local okStack, text = pcall(debugstack, 3)
                if okStack then
                    stack = text
                end
            end
            pcall(E.onLuaError, msg, stack)
        end
        return previous(msg, ...)
    end
    if pcall(seterrorhandler, handler) then
        E.chained = true
        E.handler = handler
        return true
    end
    E.previous = nil
    return false
end

function E.onBlocked(event, addonName, functionName)
    if not E.gate() then
        return
    end
    local kind = event == "ADDON_ACTION_FORBIDDEN" and "forbidden" or "blocked"
    local who = E.text(addonName, E.ADDON_LEN)
    if not who or who == "" then
        who = "?"
    end
    local stack
    if who == ADDON then
        stack = E.stack(2)
    end
    local entry = E.add(kind, functionName, stack, who)
    if type(entry) == "table" then
        entry.pad = E.padState()
    end
    if who == ADDON and entry then
        E.blockedNotice(functionName)
    end
end

E.BLOCKED_NOTICE_MAX = 3

function E.blockedNotice(functionName)
    local name = E.text(functionName, E.ADDON_LEN)
    if not name or name == "" then
        name = "?"
    end
    E.blockedNames = E.blockedNames or {}
    E.blockedShown = E.blockedShown or 0
    if E.blockedNames[name] or E.blockedShown >= E.BLOCKED_NOTICE_MAX then
        return false
    end
    E.blockedNames[name] = true
    E.blockedShown = E.blockedShown + 1
    E.say(string.format(L.ERR_BLOCKED_NAMED, name))
    return true
end

function E.flag(value)
    if value == nil then
        return "?"
    end
    return value and "1" or "0"
end

function E.padState()
    local enabled, support, cursor, safe
    if type(ns.gamepadEnabled) == "function" then
        local ok, value = pcall(ns.gamepadEnabled)
        enabled = ok and value == true
    end
    if type(ns.gamepadSupport) == "function" then
        local ok, value = pcall(ns.gamepadSupport)
        support = ok and value == true
    end
    if type(ns.gamepadCursorControl) == "function" then
        local ok, value = pcall(ns.gamepadCursorControl)
        if ok then
            cursor = value
        end
    end
    if type(ns.gamepadSafe) == "function" then
        local ok, value = pcall(ns.gamepadSafe)
        safe = ok and value == true
    end
    local text = "gamepad=" .. E.flag(enabled) .. " support=" .. E.flag(support) .. " cursor=" .. E.flag(cursor) .. " safe=" .. E.flag(safe)
    if type(ns.core) == "table" and type(ns.core.gamepadUsedReason) == "function" then
        local ok, reason = pcall(ns.core.gamepadUsedReason)
        if ok and type(reason) == "string" then
            text = text .. " by=" .. reason
        end
    end
    return text
end

function E.onEvent(event, ...)
    if event == "ADDON_ACTION_BLOCKED" or event == "ADDON_ACTION_FORBIDDEN" then
        E.onBlocked(event, ...)
    elseif event == "ADDON_LOADED" then
        if (...) == ADDON then
            E.data()
        end
    elseif event == "PLAYER_LOGIN" then
        E.data()
    end
end

function E.entries()
    return E.data().entries
end

function E.count()
    local log = E.data()
    return #log.entries, log.dropped
end

function E.clear()
    local log = E.data()
    log.entries = {}
    log.dropped = 0
    E.selected = nil
    E.offset = 0
    E.changed()
end

function E.dateText(stamp)
    if type(date) == "function" and type(stamp) == "number" then
        local ok, text = pcall(date, "%Y-%m-%d %H:%M:%S", stamp)
        if ok and type(text) == "string" then
            return text
        end
    end
    return tostring(stamp)
end

function E.shortText(entry, limit)
    local text = string.gsub(entry.msg or "?", "[\r\n]+", " ")
    if #text > limit then
        text = string.sub(text, 1, limit - 3) .. "..."
    end
    return text
end

function E.kindText(kind)
    local key = E.KIND_KEYS[kind]
    if key then
        return L[key]
    end
    return tostring(kind)
end

function E.escape(text)
    return (string.gsub(text, "|", "||"))
end

function E.entryText(entry)
    local lines = {}
    local head = E.dateText(entry.t) .. " | " .. E.kindText(entry.kind) .. " | " .. tostring(entry.addon)
    if (entry.count or 1) > 1 then
        head = head .. " | x" .. tostring(entry.count)
    end
    lines[#lines + 1] = head
    lines[#lines + 1] = string.format(L.ERR_ENTRY_META, tostring(entry.version or "?"),
        tostring(entry.build or "?"), tostring(entry.map or "-"), tostring(entry.zone or "-"))
    if type(entry.pad) == "string" and entry.pad ~= "" then
        lines[#lines + 1] = string.format(L.ERR_ENTRY_PAD, entry.pad)
    end
    lines[#lines + 1] = tostring(entry.msg)
    if type(entry.stack) == "string" and entry.stack ~= "" then
        lines[#lines + 1] = entry.stack
    end
    return table.concat(lines, "\n")
end

function E.allText()
    local entries = E.entries()
    local total, dropped = E.count()
    local parts = { string.format(L.ERR_HEADER, total, dropped) }
    local size = #parts[1]
    for index = #entries, 1, -1 do
        local block = E.entryText(entries[index])
        if size + #block + 2 > E.COPY_LIMIT then
            break
        end
        parts[#parts + 1] = block
        size = size + #block + 2
    end
    return table.concat(parts, "\n\n")
end

function E.summary()
    local total, dropped = E.count()
    E.say(string.format(L.ERR_SUMMARY, total, dropped, E.enabled() and L.STATE_ON or L.STATE_OFF))
    if total == 0 then
        E.say(L.ERR_NONE)
        E.say(L.ERR_HINT_COMMANDS)
        return
    end
    local counts = {}
    local entries = E.entries()
    for index = 1, #entries do
        local kind = entries[index].kind
        counts[kind] = (counts[kind] or 0) + 1
    end
    local parts = {}
    for index = 1, #E.KINDS do
        local kind = E.KINDS[index]
        parts[#parts + 1] = E.kindText(kind) .. " " .. tostring(counts[kind] or 0)
    end
    E.say(table.concat(parts, ", "))
    E.say(L.ERR_LAST)
    for index = #entries, math.max(1, #entries - E.SHOW_LAST + 1), -1 do
        local entry = entries[index]
        local line = E.dateText(entry.t) .. " " .. E.kindText(entry.kind) .. " [" .. tostring(entry.addon) .. "] "
            .. E.shortText(entry, 90)
        if entry.count > 1 then
            line = line .. " (x" .. tostring(entry.count) .. ")"
        end
        E.say(E.escape(line))
    end
    E.say(L.ERR_HINT_COMMANDS)
end

function E.test()
    if not E.enabled() then
        E.say(L.ERR_DISABLED)
        return nil
    end
    local entry = E.add("lua", L.ERR_TEST_MESSAGE, E.stack(2), ADDON)
    if entry then
        E.say(L.ERR_TEST_DONE)
    end
    return entry
end

function E.command(args)
    local word = type(args) == "table" and args[1] or nil
    if type(word) == "string" then
        word = string.lower(word)
    end
    if word == nil or word == "" then
        E.summary()
    elseif word == "show" or word == "window" or word == "zeigen" then
        E.show()
    elseif word == "clear" or word == "leeren" then
        E.clear()
        E.say(L.ERR_CLEARED)
    elseif word == "test" then
        E.test()
    else
        E.say(L.HELP_ERRORS)
    end
end

function E.changed()
    if E.window and E.window.frame and E.shown() then
        pcall(E.refresh)
    end
    local hub = ns.hub
    if type(hub) == "table" and type(hub.errorLogChanged) == "function" then
        pcall(hub.errorLogChanged)
    end
end

function E.shown()
    local frame = E.window and E.window.frame
    if type(frame) ~= "table" or type(frame.IsShown) ~= "function" then
        return false
    end
    local ok, shown = pcall(frame.IsShown, frame)
    return ok and shown and true or false
end

function E.try(object, method, ...)
    if type(object) ~= "table" then
        return false
    end
    local fn = object[method]
    if type(fn) ~= "function" then
        return false
    end
    return pcall(fn, object, ...)
end

function E.font(fontString, names)
    for index = 1, #names do
        local object = _G[names[index]]
        if object and E.try(fontString, "SetFontObject", object) then
            return true
        end
    end
    return false
end

function E.label(parent, names, layer)
    local text = parent:CreateFontString(nil, layer or "OVERLAY")
    E.font(text, names)
    E.try(text, "SetJustifyH", "LEFT")
    return text
end

function E.chosenStyle()
    local saved = BetterMapsDB
    local style = type(saved) == "table" and saved.messengerStyle or nil
    if E.STYLE_NAMES[style] then
        return style
    end
    return "game"
end

function E.flatBackground(frame, color)
    local fill = frame:CreateTexture(nil, "BACKGROUND")
    fill:SetAllPoints(frame)
    fill:SetColorTexture(color[1], color[2], color[3], color[4])
    frame.fill = fill
end

function E.backdrop(frame, backdrop, background)
    if type(frame.SetBackdrop) ~= "function" then
        return false
    end
    if not pcall(frame.SetBackdrop, frame, backdrop) then
        return false
    end
    E.try(frame, "SetBackdropColor", background[1], background[2], background[3], background[4])
    return true
end

function E.createWindowFrame(chosen)
    if chosen == "game" then
        local ok, frame = pcall(CreateFrame, "Frame", E.NAME, UIParent, "ButtonFrameTemplate")
        if ok and type(frame) == "table" then
            if type(ButtonFrameTemplate_HidePortrait) == "function" then
                pcall(ButtonFrameTemplate_HidePortrait, frame)
            end
            if type(ButtonFrameTemplate_HideButtonBar) == "function" then
                pcall(ButtonFrameTemplate_HideButtonBar, frame)
            end
            if type(frame.Inset) == "table" then
                E.try(frame.Inset, "Hide")
            end
            return frame, "game"
        end
    end
    local frame = _G[E.NAME]
    if type(frame) ~= "table" and chosen ~= "flat" then
        local ok, created = pcall(CreateFrame, "Frame", E.NAME, UIParent, "BackdropTemplate")
        if ok and type(created) == "table" then
            frame = created
        end
    end
    if type(frame) ~= "table" then
        frame = CreateFrame("Frame", E.NAME, UIParent)
    end
    if chosen ~= "flat" and E.backdrop(frame, E.DIALOG_BACKDROP, { 1, 1, 1, 1 }) then
        return frame, "classic"
    end
    E.flatBackground(frame, E.COLOR_WINDOW)
    return frame, "flat"
end

function E.panel(parent)
    local panel
    if E.mode ~= "flat" then
        local ok, created = pcall(CreateFrame, "Frame", nil, parent, "BackdropTemplate")
        if ok and type(created) == "table" and E.backdrop(created, E.INSET_BACKDROP, { 0, 0, 0, 0.6 }) then
            panel = created
        elseif ok and type(created) == "table" then
            panel = created
            E.flatBackground(panel, E.COLOR_PANEL)
        end
    end
    if not panel then
        panel = CreateFrame("Frame", nil, parent)
        E.flatBackground(panel, E.COLOR_PANEL)
    end
    return panel
end

function E.button(parent, width, height, text)
    if E.mode ~= "flat" then
        local ok, button = pcall(CreateFrame, "Button", nil, parent, "UIPanelButtonTemplate")
        if ok and type(button) == "table" and E.try(button, "SetText", text) then
            button:SetSize(width, height)
            return button
        end
        if ok and type(button) == "table" then
            E.try(button, "Hide")
        end
    end
    local button = CreateFrame("Button", nil, parent)
    button:SetSize(width, height)
    E.flatBackground(button, E.COLOR_BUTTON)
    button.label = E.label(button, { "GameFontNormal", "GameFontHighlight" })
    button.label:SetPoint("CENTER", button, "CENTER", 0, 0)
    button.label:SetText(text)
    return button
end

function E.closeButton(window, frame)
    if type(frame.CloseButton) == "table" then
        return
    end
    local ok, button = pcall(CreateFrame, "Button", nil, frame, "UIPanelCloseButton")
    if not ok or type(button) ~= "table" then
        button = E.button(frame, 24, 22, "X")
    end
    button:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -4, -4)
    button:SetScript("OnClick", function()
        E.hide()
    end)
    window.close = button
end

function E.titleText(window, frame)
    local title = L.ERR_TITLE
    if type(frame.SetTitle) == "function" and pcall(frame.SetTitle, frame, title) then
        return
    end
    local container = frame.TitleContainer
    if type(container) == "table" and type(container.TitleText) == "table"
        and E.try(container.TitleText, "SetText", title) then
        return
    end
    window.title = E.label(frame, { "GameFontNormal", "GameFontHighlight" })
    window.title:SetPoint("TOP", frame, "TOP", 0, -10)
    window.title:SetText(title)
end

E.SCROLL_LIB = "BetterScroll-1.0"
E.SCROLL_OWNER = "BetterMaps"
E.SCROLL_PRIORITY = 35

function E.scrollLib()
    if type(LibStub) ~= "table" or type(LibStub.GetLibrary) ~= "function" then
        return nil
    end
    local ok, lib = pcall(LibStub.GetLibrary, LibStub, E.SCROLL_LIB, true)
    if ok and type(lib) == "table" and type(lib.Attach) == "function" then
        return lib
    end
    return nil
end

function E.attachScroll(frame, fn, step, drag)
    local function scroll(delta)
        pcall(fn, delta)
    end
    local lib = E.scrollLib()
    if lib then
        local ok, handle = pcall(lib.Attach, lib, frame, { scroll = scroll, step = step, owner = E.SCROLL_OWNER,
            priority = E.SCROLL_PRIORITY, page = 4, drag = drag })
        if ok and type(handle) == "table" then
            return handle
        end
    end
    E.try(frame, "EnableMouseWheel", true)
    frame:SetScript("OnMouseWheel", function(_, delta)
        scroll(delta)
    end)
    return nil
end

function E.attachRow(handle, row)
    local lib = E.scrollLib()
    if lib and handle then
        local ok, added = pcall(lib.AddRow, lib, handle, row)
        if ok and added then
            return
        end
    end
    E.try(row, "EnableMouseWheel", true)
    row:SetScript("OnMouseWheel", function(_, delta)
        pcall(E.scroll, delta)
    end)
end

function E.buildRows(window, frame)
    local list = E.panel(frame)
    list:SetPoint("TOPLEFT", frame, "TOPLEFT", 14, -54)
    list:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -14, -54)
    list:SetHeight(E.ROWS * E.ROW_HEIGHT + 8)
    window.scrollHandle = E.attachScroll(list, E.scroll, E.ROW_HEIGHT, true)
    window.list = list
    window.rows = {}
    for index = 1, E.ROWS do
        local row = CreateFrame("Button", nil, list)
        row:SetHeight(E.ROW_HEIGHT)
        row:SetPoint("TOPLEFT", list, "TOPLEFT", 4, -4 - (index - 1) * E.ROW_HEIGHT)
        row:SetPoint("TOPRIGHT", list, "TOPRIGHT", -4, -4 - (index - 1) * E.ROW_HEIGHT)
        local hover = row:CreateTexture(nil, "HIGHLIGHT")
        hover:SetAllPoints(row)
        hover:SetColorTexture(E.COLOR_HOVER[1], E.COLOR_HOVER[2], E.COLOR_HOVER[3], E.COLOR_HOVER[4])
        local mark = row:CreateTexture(nil, "BACKGROUND")
        mark:SetAllPoints(row)
        mark:SetColorTexture(E.COLOR_SELECTED[1], E.COLOR_SELECTED[2], E.COLOR_SELECTED[3],
            E.COLOR_SELECTED[4])
        mark:Hide()
        row.mark = mark
        row.text = E.label(row, { "GameFontHighlightSmall", "GameFontNormalSmall", "GameFontNormal" })
        row.text:SetPoint("LEFT", row, "LEFT", 4, 0)
        row.text:SetPoint("RIGHT", row, "RIGHT", -4, 0)
        E.try(row.text, "SetWordWrap", false)
        row:SetScript("OnClick", function(self)
            pcall(E.select, self.entry)
        end)
        E.attachRow(window.scrollHandle, row)
        row:Hide()
        window.rows[index] = row
    end
end

function E.buildDetail(window, frame)
    local panel = E.panel(frame)
    panel:SetPoint("TOPLEFT", window.list, "BOTTOMLEFT", 0, -6)
    panel:SetPoint("TOPRIGHT", window.list, "BOTTOMRIGHT", 0, -6)
    panel:SetHeight(140)
    window.detailPanel = panel
    local scroll = CreateFrame("ScrollFrame", nil, panel)
    scroll:SetPoint("TOPLEFT", panel, "TOPLEFT", 6, -6)
    scroll:SetPoint("BOTTOMRIGHT", panel, "BOTTOMRIGHT", -6, 6)
    local box = CreateFrame("EditBox", nil, scroll)
    E.try(box, "SetMultiLine", true)
    E.try(box, "SetAutoFocus", false)
    E.try(box, "SetMaxLetters", 0)
    E.try(box, "SetMaxBytes", 0)
    E.font(box, { "ChatFontSmall", "ChatFontNormal", "GameFontHighlightSmall" })
    box:SetWidth(E.WIDTH - 50)
    box:SetHeight(128)
    box:SetScript("OnEscapePressed", function(self)
        E.try(self, "ClearFocus")
    end)
    box:SetScript("OnCursorChanged", function(_, _, y, _, height)
        pcall(E.follow, y, height)
    end)
    E.try(scroll, "SetScrollChild", box)
    window.detailHandle = E.attachScroll(scroll, E.scrollDetail, 40, false)
    box:SetText(L.ERR_SELECT_HINT)
    window.scroll = scroll
    window.box = box
end

function E.follow(y, height)
    local scroll = E.window and E.window.scroll
    if type(y) ~= "number" or type(height) ~= "number" or not scroll then
        return
    end
    local ok, current = pcall(scroll.GetVerticalScroll, scroll)
    local okHeight, view = pcall(scroll.GetHeight, scroll)
    if not ok or not okHeight or type(current) ~= "number" or type(view) ~= "number" then
        return
    end
    local top = -y
    if top < current then
        E.try(scroll, "SetVerticalScroll", top)
    elseif top + height > current + view then
        E.try(scroll, "SetVerticalScroll", top + height - view)
    end
end

function E.scrollDetail(delta)
    local scroll = E.window and E.window.scroll
    if not scroll or type(delta) ~= "number" then
        return
    end
    local ok, current = pcall(scroll.GetVerticalScroll, scroll)
    local okRange, range = pcall(scroll.GetVerticalScrollRange, scroll)
    if not ok or type(current) ~= "number" then
        current = 0
    end
    if not okRange or type(range) ~= "number" then
        range = 0
    end
    local target = math.max(0, math.min(range, current - delta * 40))
    E.try(scroll, "SetVerticalScroll", target)
end

function E.buildButtons(window, frame)
    local copy = E.button(frame, 160, 24, L.ERR_COPY_ALL)
    copy:SetPoint("TOPLEFT", window.detailPanel, "BOTTOMLEFT", 0, -6)
    copy:SetScript("OnClick", function()
        pcall(E.copyAll)
    end)
    local clear = E.button(frame, 120, 24, L.ERR_CLEAR)
    clear:SetPoint("LEFT", copy, "RIGHT", 8, 0)
    clear:SetScript("OnClick", function()
        pcall(E.clear)
    end)
    window.copy = copy
    window.clear = clear
    local footer = E.label(frame, { "GameFontDisableSmall", "GameFontHighlightSmall", "GameFontNormal" })
    footer:SetPoint("TOPLEFT", copy, "BOTTOMLEFT", 0, -6)
    footer:SetPoint("RIGHT", frame, "RIGHT", -14, 0)
    E.try(footer, "SetWordWrap", true)
    footer:SetText(L.ERR_FOOTER)
    window.footer = footer
end

function E.buildWindow()
    if type(CreateFrame) ~= "function" or not UIParent then
        return nil
    end
    local window = {}
    local frame, mode = E.createWindowFrame(E.chosenStyle())
    E.mode = mode
    window.frame = frame
    window.mode = mode
    frame:Hide()
    E.try(frame, "SetFrameStrata", "DIALOG")
    frame:SetSize(E.WIDTH, E.HEIGHT)
    frame:SetPoint("CENTER", UIParent, "CENTER", 0, 0)
    E.try(frame, "EnableMouse", true)
    E.try(frame, "SetMovable", true)
    E.try(frame, "SetClampedToScreen", true)
    E.try(frame, "SetToplevel", true)
    E.try(frame, "RegisterForDrag", "LeftButton")
    frame:SetScript("OnDragStart", function(self)
        E.try(self, "StartMoving")
    end)
    frame:SetScript("OnDragStop", function(self)
        E.try(self, "StopMovingOrSizing")
    end)
    frame:SetScript("OnHide", function()
        E.try(window.box, "ClearFocus")
    end)
    E.titleText(window, frame)
    E.closeButton(window, frame)
    window.header = E.label(frame, { "GameFontNormal", "GameFontHighlight" })
    window.header:SetPoint("TOPLEFT", frame, "TOPLEFT", 16, -32)
    E.buildRows(window, frame)
    E.buildDetail(window, frame)
    E.buildButtons(window, frame)
    if type(UISpecialFrames) == "table" then
        local present = false
        for index = 1, #UISpecialFrames do
            if UISpecialFrames[index] == E.NAME then
                present = true
            end
        end
        if not present then
            table.insert(UISpecialFrames, E.NAME)
        end
    end
    return window
end

function E.getWindow()
    if E.window then
        return E.window
    end
    if E.broken then
        return nil
    end
    local ok, window = pcall(E.buildWindow)
    if ok and type(window) == "table" then
        E.window = window
        return window
    end
    E.broken = true
    E.buildError = window
    E.module("ErrorLog", window)
    local partial = _G[E.NAME]
    if type(partial) == "table" then
        E.try(partial, "Hide")
    end
    return nil
end

function E.newest()
    local entries = E.entries()
    local list = {}
    for index = #entries, math.max(1, #entries - E.PAGE + 1), -1 do
        list[#list + 1] = entries[index]
    end
    return list
end

function E.scroll(delta)
    if type(delta) ~= "number" then
        return
    end
    local count = #E.newest()
    local maxOffset = math.max(0, count - E.ROWS)
    E.offset = math.max(0, math.min(maxOffset, E.offset - (delta > 0 and 1 or -1)))
    E.refresh()
end

function E.rowText(entry)
    local line = E.dateText(entry.t) .. "  " .. E.kindText(entry.kind) .. "  [" .. tostring(entry.addon) .. "]  "
        .. E.shortText(entry, 120)
    if entry.count > 1 then
        line = line .. "  x" .. tostring(entry.count)
    end
    return E.escape(line)
end

function E.refresh()
    local window = E.window
    if not window then
        return
    end
    local total, dropped = E.count()
    window.header:SetText(string.format(L.ERR_HEADER, total, dropped))
    local list = E.newest()
    local maxOffset = math.max(0, #list - E.ROWS)
    if E.offset > maxOffset then
        E.offset = maxOffset
    end
    local selectedVisible = false
    for index = 1, E.ROWS do
        local row = window.rows[index]
        local entry = list[index + E.offset]
        row.entry = entry
        if entry then
            row.text:SetText(E.rowText(entry))
            local color = E.KIND_COLORS[entry.kind] or E.COLOR_DIM
            E.try(row.text, "SetTextColor", color[1], color[2], color[3])
            if entry == E.selected then
                row.mark:Show()
                selectedVisible = true
            else
                row.mark:Hide()
            end
            row:Show()
        else
            row.mark:Hide()
            row:Hide()
        end
    end
    if E.selected and not selectedVisible then
        local still = false
        local entries = E.entries()
        for index = 1, #entries do
            if entries[index] == E.selected then
                still = true
            end
        end
        if not still then
            E.selected = nil
            window.box:SetText(L.ERR_SELECT_HINT)
        end
    elseif not E.selected and total == 0 then
        window.box:SetText(L.ERR_SELECT_HINT)
    end
end

function E.fill(text)
    local window = E.window
    if not window then
        return
    end
    window.box:SetText(text)
    E.try(window.box, "SetCursorPosition", 0)
    E.try(window.scroll, "SetVerticalScroll", 0)
    E.try(window.box, "SetFocus")
    E.try(window.box, "HighlightText")
end

function E.select(entry)
    if type(entry) ~= "table" then
        return
    end
    E.selected = entry
    E.fill(E.entryText(entry))
    E.refresh()
end

function E.copyAll()
    E.selected = nil
    E.fill(E.allText())
    E.refresh()
end

function E.show()
    local window = E.getWindow()
    if not window then
        E.say(L.ERR_UNAVAILABLE)
        return false
    end
    E.offset = 0
    window.frame:Show()
    E.refresh()
    return true
end

function E.hide()
    local window = E.window
    if window and window.frame then
        E.try(window.box, "ClearFocus")
        window.frame:Hide()
    end
end

function E.toggle()
    if E.shown() then
        E.hide()
    else
        E.show()
    end
end

E.chain()

pcall(function()
    local events = CreateFrame("Frame")
    events:SetScript("OnEvent", function(_, event, ...)
        pcall(E.onEvent, event, ...)
    end)
    for _, name in ipairs({ "ADDON_ACTION_BLOCKED", "ADDON_ACTION_FORBIDDEN", "ADDON_LOADED", "PLAYER_LOGIN" }) do
        pcall(events.RegisterEvent, events, name)
    end
    E.events = events
end)

pcall(function()
    local problems = ns.localeProblems
    if type(problems) == "table" then
        for index = 1, #problems do
            E.module("Locales", problems[index])
        end
    end
end)
