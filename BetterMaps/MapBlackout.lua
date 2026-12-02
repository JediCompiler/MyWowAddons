local ADDON, ns = ...
local L = ns.L

local B = {}
ns.mapBlackout = B

B.GAP = 0.5
B.ON = { on = true, an = true, ein = true, ["1"] = true, yes = true, ja = true }
B.OFF = { off = true, aus = true, ["0"] = true, no = true, nein = true }
B.TOGGLE = { toggle = true, umschalten = true, wechseln = true }
B.EMPTY = {}

B.driver = nil
B.eventFrame = nil
B.frameRef = nil
B.regionCount = nil
B.textures = {}
B.saved = {}
B.failed = {}
B.since = 0
B.lastError = nil
B.info = { applies = 0, restores = 0, steps = 0, collects = 0 }

function B.isSecret(value)
    if type(ns.isSecret) == "function" then
        return ns.isSecret(value)
    end
    if issecretvalue and issecretvalue(value) then
        return true
    end
    return false
end

function B.numberOrNil(value)
    if B.isSecret(value) or type(value) ~= "number" then
        return nil
    end
    if value ~= value or value == math.huge or value == -math.huge then
        return nil
    end
    return value
end

function B.call(object, method, ...)
    if type(object) ~= "table" or type(object[method]) ~= "function" then
        return nil
    end
    local ok, value = pcall(object[method], object, ...)
    if ok then
        return value
    end
    return nil
end

function B.say(text)
    if type(ns.say) == "function" then
        ns.say(text)
    elseif type(print) == "function" then
        print(text)
    end
end

function B.remember(err)
    local ok, text = pcall(tostring, err)
    B.lastError = ok and text or "?"
    if type(ns.errorLog) == "table" and type(ns.errorLog.module) == "function" then
        pcall(ns.errorLog.module, "MapBlackout", B.lastError)
    end
end

function B.db()
    if type(ns.getDB) == "function" then
        local ok, db = pcall(ns.getDB)
        if ok and type(db) == "table" then
            return db
        end
    end
    return B.EMPTY
end

function B.enabled()
    return B.db().blackoutClear ~= false
end

function B.map()
    local map = rawget(_G, "WorldMapFrame")
    if type(map) ~= "table" then
        return nil
    end
    return map
end

function B.field(object, key)
    if type(object) ~= "table" then
        return nil
    end
    local ok, value = pcall(function()
        return object[key]
    end)
    if not ok or B.isSecret(value) or type(value) ~= "table" then
        return nil
    end
    return value
end

function B.frame()
    return B.field(B.map(), "BlackoutFrame")
end

function B.maximized()
    local map = B.map()
    if not map or type(map.IsMaximized) ~= "function" then
        return false
    end
    local ok, value = pcall(map.IsMaximized, map)
    return ok and not B.isSecret(value) and value == true
end

function B.pack(...)
    return select("#", ...), { ... }
end

function B.regions(frame)
    if type(frame.GetRegions) ~= "function" then
        return 0, {}
    end
    local result = { pcall(function()
        return B.pack(frame:GetRegions())
    end) }
    if not result[1] then
        B.remember(result[2])
        return 0, {}
    end
    local count = B.numberOrNil(result[2]) or 0
    local list = type(result[3]) == "table" and result[3] or {}
    return count, list
end

function B.isTexture(region)
    if type(region) ~= "table" or B.isSecret(region) then
        return false
    end
    if type(region.SetAlpha) ~= "function" or type(region.GetAlpha) ~= "function" then
        return false
    end
    local kind = B.call(region, "GetObjectType")
    if type(kind) == "string" and not B.isSecret(kind) then
        return kind == "Texture"
    end
    return true
end

function B.collect(frame)
    local count, list = B.regions(frame)
    if frame == B.frameRef and count == B.regionCount then
        return
    end
    if frame ~= B.frameRef then
        B.saved = {}
    end
    B.frameRef = frame
    B.regionCount = count
    B.failed = {}
    local textures, seen = {}, {}
    for index = 1, count do
        local region = list[index]
        if B.isTexture(region) and not seen[region] then
            seen[region] = true
            textures[#textures + 1] = region
        end
    end
    local named = B.field(frame, "Blackout")
    if named and B.isTexture(named) and not seen[named] then
        textures[#textures + 1] = named
    end
    B.textures = textures
    B.info.collects = B.info.collects + 1
end

function B.hide()
    for index = 1, #B.textures do
        local texture = B.textures[index]
        if not B.failed[texture] then
            local alpha = B.numberOrNil(B.call(texture, "GetAlpha"))
            if alpha and alpha > 0 then
                local known = B.saved[texture] ~= nil
                if not known then
                    B.saved[texture] = alpha
                end
                local ok, err = pcall(texture.SetAlpha, texture, 0)
                if ok then
                    B.info.applies = B.info.applies + 1
                else
                    if not known then
                        B.saved[texture] = nil
                    end
                    B.failed[texture] = true
                    B.remember(err)
                end
            end
        end
    end
end

function B.restore()
    if next(B.saved) == nil then
        return
    end
    local saved = B.saved
    B.saved = {}
    for texture, alpha in pairs(saved) do
        local ok, err = pcall(texture.SetAlpha, texture, alpha)
        if ok then
            B.info.restores = B.info.restores + 1
        else
            B.remember(err)
        end
    end
end

function B.apply()
    local frame = B.frame()
    if not frame then
        return false
    end
    B.collect(frame)
    if B.enabled() then
        B.hide()
    else
        B.restore()
    end
    return true
end

function B.step()
    B.info.steps = B.info.steps + 1
    local ok, err = pcall(B.apply)
    if not ok then
        B.remember(err)
    end
end

if type(ns.perfWrap) == "function" then
    B.step = ns.perfWrap("blackout", B.step)
end

function B.onUpdate(_, elapsed)
    B.since = B.since + (B.numberOrNil(elapsed) or 0)
    if B.since < B.GAP then
        return
    end
    B.since = 0
    B.step()
end

function B.onMapShow()
    B.since = 0
    B.step()
end

function B.setEnabled(value)
    local db = B.db()
    if db == B.EMPTY then
        return false
    end
    db.blackoutClear = value and true or false
    B.since = 0
    B.step()
    if type(ns.notifySetting) == "function" then
        pcall(ns.notifySetting, "BMAPS_BLACKOUT")
    end
    return true
end

function B.ensureDriver()
    local map = B.map()
    if B.driver or not map or type(CreateFrame) ~= "function" then
        return
    end
    local driver = CreateFrame("Frame", nil, map)
    driver:SetScript("OnUpdate", B.onUpdate)
    B.driver = driver
end

function B.trySetup()
    local ok, err = pcall(B.ensureDriver)
    if not ok then
        B.remember(err)
    end
    B.step()
end

function B.onOff(value)
    if value then
        return L.STATE_ON
    end
    return L.STATE_OFF
end

function B.yesNo(value)
    if value then
        return L.STATE_YES
    end
    return L.STATE_NO
end

function B.stateText()
    return string.format(L.BLACKOUT_STATE, B.onOff(B.enabled()))
end

function B.alphaText()
    local parts = {}
    for index = 1, #B.textures do
        local alpha = B.numberOrNil(B.call(B.textures[index], "GetAlpha"))
        parts[#parts + 1] = alpha and string.format("%.2f", alpha) or "?"
    end
    if #parts == 0 then
        return "-"
    end
    return table.concat(parts, "/")
end

function B.summary()
    local frame = B.frame()
    if frame then
        B.collect(frame)
    end
    B.say(string.format(L.BLACKOUT_DBG, B.onOff(B.enabled()), B.yesNo(frame ~= nil), B.yesNo(B.maximized()),
        tostring(#B.textures), B.alphaText(), tostring(B.info.applies), tostring(B.info.restores),
        B.lastError or "-"))
end

function B.debug()
    B.say(B.stateText())
    B.summary()
end

function B.command(args)
    if type(args) ~= "table" then
        args = {}
    end
    local value = args[1]
    if value == nil then
        B.say(B.stateText())
        return
    end
    if type(value) ~= "string" or B.isSecret(value) then
        B.say(L.BLACKOUT_INVALID)
        return
    end
    value = string.lower(value)
    if value == "debug" then
        B.debug()
        return
    end
    if B.TOGGLE[value] then
        B.setEnabled(not B.enabled())
    elseif B.ON[value] or B.OFF[value] then
        B.setEnabled(B.ON[value] == true)
    else
        B.say(L.BLACKOUT_INVALID)
        return
    end
    B.say(B.stateText())
end

function B.onEvent(event, ...)
    if B.isSecret(event) or type(event) ~= "string" then
        return
    end
    if event == "ADDON_LOADED" then
        local name = ...
        if B.isSecret(name) or name ~= "Blizzard_WorldMap" then
            return
        end
    end
    B.trySetup()
end

if type(ns.onMapShow) == "function" then
    ns.onMapShow(B.onMapShow)
end

B.trySetup()

pcall(function()
    local events = CreateFrame("Frame")
    events:SetScript("OnEvent", function(_, event, ...)
        local ok, err = pcall(B.onEvent, event, ...)
        if not ok then
            B.remember(err)
        end
    end)
    for _, name in ipairs({ "ADDON_LOADED", "PLAYER_LOGIN", "PLAYER_ENTERING_WORLD" }) do
        pcall(events.RegisterEvent, events, name)
    end
    B.eventFrame = events
end)
