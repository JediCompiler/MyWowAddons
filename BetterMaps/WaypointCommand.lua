local ADDON, ns = ...
local L = ns.L

local WC = {}
ns.waypointCommand = WC

WC.KEY = "BETTERMAPSWAY"
WC.ALIAS_KEY = "BETTERMAPSWAYTO"
WC.SHORT = "/bm"
WC.ALIASES = { "/way", "/wegpunkt" }
WC.WAY_WORDS = { way = true, wegpunkt = true, waypoint = true, ziel = true }
WC.FALLBACK_OWNER = "BETTERMESSENGER"
WC.SLASH_MAX = 20

WC.previous = nil
WC.previousName = nil
WC.registered = false
WC.commands = {}
WC.aliases = {}
WC.words = {}
WC.lastError = nil

function WC.isSecret(value)
    if type(ns.isSecret) == "function" then
        return ns.isSecret(value)
    end
    if issecretvalue and issecretvalue(value) then
        return true
    end
    return false
end

function WC.remember(err)
    local ok, text = pcall(tostring, err)
    WC.lastError = ok and not WC.isSecret(text) and text or "?"
    if type(ns.errorLog) == "table" and type(ns.errorLog.module) == "function" then
        pcall(ns.errorLog.module, "WaypointCommand", WC.lastError)
    end
end

function WC.say(text)
    if type(ns.say) == "function" then
        ns.say(text)
    end
end

function WC.slashList()
    local list = rawget(_G, "SlashCmdList")
    if type(list) ~= "table" then
        return nil
    end
    return list
end

function WC.hashEntry(command)
    local hash = rawget(_G, "hash_SlashCmdList")
    if type(hash) ~= "table" then
        return nil
    end
    local entry = hash[string.upper(command)]
    if type(entry) ~= "function" then
        entry = hash[command]
    end
    if type(entry) == "function" then
        return entry
    end
    return nil
end

function WC.ownerOf(command)
    local list = WC.slashList()
    if not list then
        return nil, nil
    end
    for name, handler in pairs(list) do
        if name ~= WC.KEY and name ~= WC.ALIAS_KEY and type(name) == "string" and type(handler) == "function" then
            for index = 1, WC.SLASH_MAX do
                local text = rawget(_G, "SLASH_" .. name .. index)
                if type(text) ~= "string" or WC.isSecret(text) then
                    break
                end
                if string.lower(text) == command then
                    return handler, name
                end
            end
        end
    end
    return nil, nil
end

function WC.taken(command)
    local entry = WC.hashEntry(command)
    if entry and entry ~= WC.handler and entry ~= WC.aliasHandler then
        return entry, nil
    end
    return WC.ownerOf(command)
end

function WC.findPrevious()
    local handler, name = WC.taken(WC.SHORT)
    if not handler then
        local list = WC.slashList()
        local fallback = list and list[WC.FALLBACK_OWNER]
        if type(fallback) == "function" then
            handler, name = fallback, WC.FALLBACK_OWNER
        end
    end
    if handler and handler ~= WC.handler then
        WC.previous = handler
        WC.previousName = name
    end
end

function WC.register()
    if WC.registered then
        return
    end
    local list = WC.slashList()
    if not list then
        return
    end
    WC.registered = true
    WC.findPrevious()
    local aliases = WC.aliases
    for index = 1, #WC.ALIASES do
        local alias = WC.ALIASES[index]
        if not WC.taken(alias) then
            aliases[#aliases + 1] = alias
        end
    end
    _G["SLASH_" .. WC.KEY .. "1"] = WC.SHORT
    list[WC.KEY] = WC.handler
    WC.commands[1] = WC.SHORT
    for index = 1, #aliases do
        _G["SLASH_" .. WC.ALIAS_KEY .. index] = aliases[index]
        WC.commands[#WC.commands + 1] = aliases[index]
    end
    if #aliases > 0 then
        list[WC.ALIAS_KEY] = WC.aliasHandler
    end
end

function WC.registerSafe()
    local ok, err = pcall(WC.register)
    if not ok then
        WC.remember(err)
    end
end

function WC.split(message)
    local words = WC.words
    for index = #words, 1, -1 do
        words[index] = nil
    end
    for word in string.gmatch(message, "%S+") do
        words[#words + 1] = word
    end
    return words
end

function WC.rest(words)
    local rest = {}
    for index = 2, #words do
        rest[#rest + 1] = words[index]
    end
    return rest
end

function WC.forwardWanted()
    local forward = WC.previous
    return type(forward) == "function" and forward ~= WC.handler and forward ~= WC.aliasHandler
end

function WC.isCoordinate(word)
    if type(word) ~= "string" then
        return false
    end
    local clean = string.gsub(word, "[%(%)%[%]]", "")
    return string.find(clean, "^%d") ~= nil or string.find(clean, "^%.%d") ~= nil
end

function WC.zoneFirst(words)
    local waypoints = ns.waypoints
    if type(waypoints) ~= "table" or type(waypoints.zoneLookup) ~= "function" then
        return false
    end
    for index = 2, #words do
        if WC.isCoordinate(words[index]) then
            local mapID = waypoints.zoneLookup(table.concat(words, " ", 1, index - 1))
            return mapID ~= nil
        end
    end
    return false
end

function WC.waypoints()
    local waypoints = ns.waypoints
    if type(waypoints) ~= "table" or type(waypoints.command) ~= "function" then
        WC.say(L.WAY_UNAVAILABLE)
        return nil
    end
    return waypoints
end

function WC.dispatch(message, editBox, short)
    if WC.isSecret(message) or type(message) ~= "string" then
        message = ""
    end
    local words = WC.split(message)
    local first = words[1] and string.lower(words[1]) or nil
    if short and WC.forwardWanted() and (not first or (not WC.isCoordinate(first) and not WC.WAY_WORDS[first]
        and not WC.zoneFirst(words))) then
        return WC.previous(message, editBox)
    end
    local waypoints = WC.waypoints()
    if not waypoints then
        return
    end
    if first and WC.WAY_WORDS[first] then
        return waypoints.command(WC.rest(words))
    end
    return waypoints.command(words)
end

function WC.handler(message, editBox)
    local ok, err = pcall(WC.dispatch, message, editBox, true)
    if not ok then
        WC.remember(err)
    end
end

function WC.aliasHandler(message, editBox)
    local ok, err = pcall(WC.dispatch, message, editBox, false)
    if not ok then
        WC.remember(err)
    end
end

function WC.debugText()
    local names = #WC.commands > 0 and table.concat(WC.commands, ", ") or L.WAY_SOURCE_NONE
    local target = L.WAY_SOURCE_NONE
    if WC.forwardWanted() then
        target = WC.previousName or "?"
    end
    local entry = WC.hashEntry(WC.SHORT)
    local resolved = "-"
    if entry then
        resolved = entry == WC.handler and L.STATE_YES or L.STATE_NO
    end
    return string.format(L.WAY_DBG_ALIASES, names, target, resolved)
end

function WC.onEvent(event)
    if event == "PLAYER_LOGIN" then
        WC.registerSafe()
        if WC.events then
            pcall(WC.events.UnregisterEvent, WC.events, "PLAYER_LOGIN")
        end
    end
end

pcall(function()
    local events = CreateFrame("Frame")
    events:SetScript("OnEvent", function(_, event)
        local ok, err = pcall(WC.onEvent, event)
        if not ok then
            WC.remember(err)
        end
    end)
    events:RegisterEvent("PLAYER_LOGIN")
    WC.events = events
    if type(IsLoggedIn) == "function" and IsLoggedIn() then
        WC.registerSafe()
    end
end)
