local ADDON, ns = ...
local L = ns.L
local C = ns.core

local P = {}
ns.perf = P

P.MIN = 1
P.MAX = 30
P.DEFAULT = 5
P.running = false
P.duration = 0
P.elapsed = 0
P.frames = 0
P.sums = {}
P.counts = {}
P.names = {}
P.known = {}
P.frame = nil
P.now = nil
P.TOP = 6
P.mapOpen = false
P.states = { closed = { frames = 0, sums = {}, counts = {} }, open = { frames = 0, sums = {}, counts = {} } }
P.wrapped = {}
P.EXTRA_DRIVERS = { { "mapRoute", "mini", "route:mini" }, { "core", "watcher", "watch" },
    { "core", "sentinel", "watch:map" }, { "instanceMaps", "canvasFrame", "instancemap" } }

function P.say(text)
    if type(C) == "table" and type(C.say) == "function" then
        C.say(text)
    end
end

function P.numberOrNil(value)
    if type(C) == "table" and type(C.numberOrNil) == "function" then
        return C.numberOrNil(value)
    end
    if type(value) == "number" then
        return value
    end
    return nil
end

function P.shown(object)
    if type(C) == "table" and type(C.frameIsShown) == "function" then
        return C.frameIsShown(object)
    end
    return false
end

function P.zero()
    return 0
end

function P.pickClock()
    if type(debugprofilestop) == "function" then
        local ok, value = pcall(debugprofilestop)
        if ok and type(value) == "number" then
            return debugprofilestop
        end
    end
    if type(GetTimePreciseSec) == "function" then
        local ok, value = pcall(GetTimePreciseSec)
        if ok and type(value) == "number" then
            return function()
                return GetTimePreciseSec() * 1000
            end
        end
    end
    return P.zero
end

function P.record(name, start, ...)
    local took = P.now() - start
    P.sums[name] = (P.sums[name] or 0) + took
    P.counts[name] = (P.counts[name] or 0) + 1
    return ...
end

function P.wrap(name, fn)
    if type(fn) ~= "function" or type(name) ~= "string" then
        return fn
    end
    if not P.known[name] then
        P.known[name] = true
        P.names[#P.names + 1] = name
    end
    return function(...)
        if not P.running then
            return fn(...)
        end
        local start = P.now()
        return P.record(name, start, fn(...))
    end
end
ns.perfWrap = P.wrap

function P.ensureFrame()
    if P.frame or type(CreateFrame) ~= "function" then
        return P.frame
    end
    local frame = CreateFrame("Frame")
    frame:Hide()
    P.frame = frame
    return frame
end

function P.resetStates()
    for _, state in pairs(P.states) do
        state.frames = 0
        state.sums = {}
        state.counts = {}
    end
end

function P.recordDriver(name, start)
    local took = P.now() - start
    local state = P.mapOpen and P.states.open or P.states.closed
    state.sums[name] = (state.sums[name] or 0) + took
    state.counts[name] = (state.counts[name] or 0) + 1
end

function P.driverWrapper(name, original)
    return function(frame, elapsed, ...)
        if not P.running then
            return original(frame, elapsed, ...)
        end
        local start = P.now()
        original(frame, elapsed, ...)
        P.recordDriver(name, start)
    end
end

function P.wrapDriver(name, frame)
    if type(frame) ~= "table" or type(frame.GetScript) ~= "function" or type(frame.SetScript) ~= "function" then
        return false
    end
    for index = 1, #P.wrapped do
        if P.wrapped[index].frame == frame then
            return false
        end
    end
    local ok, original = pcall(frame.GetScript, frame, "OnUpdate")
    if not ok or type(original) ~= "function" then
        return false
    end
    local wrapper = P.driverWrapper(name, original)
    if not pcall(frame.SetScript, frame, "OnUpdate", wrapper) then
        return false
    end
    P.wrapped[#P.wrapped + 1] = { frame = frame, original = original, wrapper = wrapper, name = name }
    return true
end

function P.driverList()
    local list = {}
    for key, module in pairs(ns) do
        if type(module) == "table" and module ~= P and module ~= L then
            local driver = rawget(module, "driver")
            if type(driver) == "table" then
                list[#list + 1] = { key, driver }
            end
        end
    end
    local mapDriver = ns.mapDriver
    if type(mapDriver) == "table" and type(mapDriver.track) == "table" and type(mapDriver.track.driver) == "table" then
        list[#list + 1] = { "pins", mapDriver.track.driver }
    end
    for index = 1, #P.EXTRA_DRIVERS do
        local spec = P.EXTRA_DRIVERS[index]
        local module = ns[spec[1]]
        local frame = type(module) == "table" and rawget(module, spec[2]) or nil
        if type(frame) == "table" then
            list[#list + 1] = { spec[3], frame }
        end
    end
    return list
end

function P.wrapDrivers()
    local list = P.driverList()
    local count = 0
    for index = 1, #list do
        if P.wrapDriver(list[index][1], list[index][2]) then
            count = count + 1
        end
    end
    return count
end

function P.unwrapDrivers()
    for index = #P.wrapped, 1, -1 do
        local entry = P.wrapped[index]
        local ok, current = pcall(entry.frame.GetScript, entry.frame, "OnUpdate")
        if ok and current == entry.wrapper then
            pcall(entry.frame.SetScript, entry.frame, "OnUpdate", entry.original)
        end
        P.wrapped[index] = nil
    end
end

function P.onUpdate(_, elapsed)
    if not P.running then
        return
    end
    elapsed = P.numberOrNil(elapsed) or 0
    P.mapOpen = P.shown(WorldMapFrame)
    local state = P.mapOpen and P.states.open or P.states.closed
    state.frames = state.frames + 1
    P.frames = P.frames + 1
    P.elapsed = P.elapsed + elapsed
    if P.elapsed >= P.duration then
        local log = ns.errorLog
        local ok
        if type(log) == "table" and type(log.capture) == "function" then
            ok = log.capture("perf", P.finish)
        else
            ok = pcall(P.finish)
        end
        if not ok then
            P.stop()
        end
    end
end

function P.stop()
    P.running = false
    pcall(P.unwrapDrivers)
    local frame = P.frame
    if frame then
        pcall(frame.SetScript, frame, "OnUpdate", nil)
        pcall(frame.Hide, frame)
    end
end

function P.parseSeconds(value)
    if value == nil then
        return P.DEFAULT
    end
    if type(value) ~= "string" and type(value) ~= "number" then
        return nil
    end
    local number = tonumber(value)
    if not number or number ~= number then
        return nil
    end
    number = math.floor(number + 0.5)
    if number < P.MIN or number > P.MAX then
        return nil
    end
    return number
end

function P.start(seconds)
    if P.running then
        P.say(L.PERF_BUSY)
        return false
    end
    local frame = P.ensureFrame()
    if not frame then
        P.say(L.PERF_UNAVAILABLE)
        return false
    end
    P.now = P.pickClock()
    P.sums = {}
    P.counts = {}
    P.frames = 0
    P.elapsed = 0
    P.duration = seconds
    P.resetStates()
    P.mapOpen = P.shown(WorldMapFrame)
    P.running = true
    pcall(P.wrapDrivers)
    frame:SetScript("OnUpdate", P.onUpdate)
    frame:Show()
    P.say(string.format(L.PERF_START, tostring(seconds)))
    if not P.shown(WorldMapFrame) then
        P.say(L.PERF_MAP_CLOSED)
    end
    return true
end

function P.ms(value)
    return string.format("%.2f", value or 0)
end

function P.countVisible(list)
    local count = 0
    if type(list) ~= "table" then
        return 0
    end
    for _, object in pairs(list) do
        if P.shown(object) then
            count = count + 1
        end
    end
    return count
end

function P.visibleCounts()
    local result = { tiles = 0, masks = 0, labels = 0, lines = 0, pins = 0 }
    local terrain = ns.mapTerrain
    if type(terrain) == "table" and terrain.shown then
        result.tiles = P.countVisible(terrain.active) + P.countVisible(terrain.strips)
        if type(terrain.info) == "table" then
            result.masks = P.numberOrNil(terrain.info.masks) or 0
        end
    end
    local labels = ns.mapLabels
    if type(labels) == "table" then
        result.labels = P.countVisible(labels.used)
        result.lines = P.countVisible(labels.lines)
    end
    if type(ns.mapPinModules) == "function" then
        local ok, modules = pcall(ns.mapPinModules)
        if ok and type(modules) == "table" then
            for index = 1, #modules do
                result.pins = result.pins + P.countVisible(modules[index].pins)
            end
        end
    end
    return result
end

function P.finish()
    P.stop()
    local frames = P.frames
    local seconds = P.elapsed
    local frameMs = 0
    if frames > 0 then
        frameMs = seconds * 1000 / frames
    end
    local fps = 0
    if seconds > 0 then
        fps = frames / seconds
    end
    P.say(string.format(L.PERF_DONE, tostring(frames), string.format("%.1f", seconds), P.ms(frameMs),
        string.format("%.0f", fps)))
    local list = {}
    for name, sum in pairs(P.sums) do
        list[#list + 1] = { name = name, sum = sum, count = P.counts[name] or 0 }
    end
    table.sort(list, function(a, b)
        if a.sum ~= b.sum then
            return a.sum > b.sum
        end
        return a.name < b.name
    end)
    local total = 0
    local divisor = math.max(frames, 1)
    for index = 1, #list do
        local entry = list[index]
        if not string.find(entry.name, ":", 1, true) then
            total = total + entry.sum
        end
        P.say(string.format(L.PERF_LINE, entry.name, P.ms(entry.sum), P.ms(entry.sum / divisor),
            tostring(entry.count)))
    end
    if #list == 0 then
        P.say(L.PERF_NONE)
    end
    local share = 0
    if frameMs > 0 then
        share = total / divisor / frameMs * 100
    end
    P.say(string.format(L.PERF_TOTAL, P.ms(total / divisor), P.ms(frameMs), string.format("%.0f", share)))
    local counts = P.visibleCounts()
    P.say(string.format(L.PERF_COUNTS, tostring(counts.tiles), tostring(counts.masks), tostring(counts.labels),
        tostring(counts.lines), tostring(counts.pins)))
    local closedText = P.stateLine("closed", L.PERF_CLOSED)
    local openText = P.stateLine("open", L.PERF_OPEN)
    P.say(P.memoryLine())
    P.last = { frames = frames, seconds = seconds, total = total, list = list, counts = counts, closed = closedText,
        open = openText }
end

function P.stateLine(key, label)
    local state = P.states[key]
    if state.frames <= 0 then
        return nil
    end
    local parts, total = {}, 0
    for name, sum in pairs(state.sums) do
        parts[#parts + 1] = { name = name, sum = sum, count = state.counts[name] or 0 }
        total = total + sum
    end
    table.sort(parts, function(a, b)
        if a.sum ~= b.sum then
            return a.sum > b.sum
        end
        return a.name < b.name
    end)
    local texts = {}
    for index = 1, math.min(#parts, P.TOP) do
        local part = parts[index]
        texts[#texts + 1] = string.format("%s %.3f (%d)", part.name, part.sum / state.frames, part.count)
    end
    local detail = #texts > 0 and table.concat(texts, ", ") or L.PERF_STATE_IDLE
    local text = string.format(L.PERF_STATE, label, tostring(state.frames), string.format("%.3f", total / state.frames),
        detail)
    P.say(text)
    return text
end

function P.memoryKB()
    local update = rawget(_G, "UpdateAddOnMemoryUsage")
    local read = rawget(_G, "GetAddOnMemoryUsage")
    if type(C_AddOns) == "table" then
        update = update or C_AddOns.UpdateAddOnMemoryUsage
        read = read or C_AddOns.GetAddOnMemoryUsage
    end
    if type(read) ~= "function" then
        return nil
    end
    if type(update) == "function" then
        pcall(update)
    end
    local ok, value = pcall(read, ADDON)
    value = ok and P.numberOrNil(value) or nil
    return value
end

function P.memoryLine()
    local memory = P.memoryKB()
    local held, free, active, blank = 0, 0, 0, 0
    local terrain = ns.mapTerrain
    if type(terrain) == "table" and type(terrain.free) == "table" then
        free = #terrain.free
        active = type(terrain.activeCount) == "function" and terrain.activeCount() or 0
        blank = type(terrain.blank) == "table" and #terrain.blank or 0
        held = free + active
    end
    local mode = "-"
    local preload = ns.mapPreload
    if type(preload) == "table" and type(preload.modeText) == "function" then
        mode = preload.modeText()
    end
    return string.format(L.PERF_MEMORY, memory and string.format("%.0f", memory) or "?", tostring(held),
        tostring(free), tostring(active), tostring(blank), mode)
end

function P.command(value)
    local seconds = P.parseSeconds(value)
    if not seconds then
        P.say(string.format(L.PERF_INVALID, tostring(P.MIN), tostring(P.MAX)))
        return
    end
    P.start(seconds)
end
