local ADDON, ns = ...
local L = ns.L

local A = {}
ns.mapArrow = A

A.TEMPLATE = "GroupMembersPinTemplate"
A.UNIT = "player"
A.BASE_SIZE = 27
A.PING = 0.65
A.MIN = 100
A.MAX = 300
A.STEP = 10
A.DEFAULT_SIZE = 100
A.DEFAULT_COLOR = "default"
A.INTERVAL = 0.5
A.ATLAS = "UI-WorldMapArrow"
A.FILE = "Interface\\WorldMap\\WorldMapArrow"
A.TEXTURE = "Interface\\AddOns\\" .. ADDON .. "\\Textures\\playerarrow_%s.tga"
A.COLORS = { "default", "white", "yellow", "orange", "red", "green", "cyan", "pink" }
A.COLOR_KEYS = {
    default = "PLAYERARROW_COLOR_DEFAULT", white = "PLAYERARROW_COLOR_WHITE", yellow = "PLAYERARROW_COLOR_YELLOW",
    orange = "PLAYERARROW_COLOR_ORANGE", red = "PLAYERARROW_COLOR_RED", green = "PLAYERARROW_COLOR_GREEN",
    cyan = "PLAYERARROW_COLOR_CYAN", pink = "PLAYERARROW_COLOR_PINK",
}
A.COLOR_ALIASES = {
    default = "default", standard = "default", blizzard = "default", normal = "default", reset = "default",
    white = "white", weiss = "white", ["wei\195\159"] = "white",
    yellow = "yellow", gelb = "yellow",
    orange = "orange",
    red = "red", rot = "red",
    green = "green", gruen = "green", ["gr\195\188n"] = "green",
    cyan = "cyan", tuerkis = "cyan", ["t\195\188rkis"] = "cyan", blue = "cyan", blau = "cyan",
    pink = "pink", rosa = "pink", magenta = "pink",
}
A.SIZE_WORDS = { groesse = true, ["gr\195\182\195\159e"] = true, size = true, scale = true }
A.COLOR_WORDS = { farbe = true, color = true, colour = true }
A.RESET_WORDS = { reset = true, standard = true, zuruecksetzen = true, ["zur\195\188cksetzen"] = true, default = true }
A.EMPTY = {}

function A.lowerKeys(list)
    local extra = {}
    for key, value in pairs(list) do
        local ok, lowered = pcall(string.lower, key)
        if ok and type(lowered) == "string" and lowered ~= key and list[lowered] == nil then
            extra[lowered] = value
        end
    end
    for key, value in pairs(extra) do
        list[key] = value
    end
    return list
end

A.lowerKeys(A.COLOR_ALIASES)
A.lowerKeys(A.SIZE_WORDS)
A.lowerKeys(A.COLOR_WORDS)
A.lowerKeys(A.RESET_WORDS)

A.lastError = nil
A.applied = nil
A.applyCount = 0
A.dirty = false
A.force = false
A.wasShown = false
A.textureSet = nil
A.watching = false

function A.isSecret(value)
    if type(ns.isSecret) == "function" then
        return ns.isSecret(value)
    end
    if issecretvalue and issecretvalue(value) then
        return true
    end
    return false
end

function A.isSecretTable(value)
    if type(ns.isSecretTable) == "function" then
        return ns.isSecretTable(value)
    end
    if issecrettable and issecrettable(value) then
        return true
    end
    return false
end

function A.numberOrNil(value)
    if A.isSecret(value) or type(value) ~= "number" then
        return nil
    end
    if value ~= value or value == math.huge or value == -math.huge then
        return nil
    end
    return value
end

function A.pcallValue(fn, ...)
    if type(fn) ~= "function" then
        return nil
    end
    local ok, value = pcall(fn, ...)
    if ok then
        return value
    end
    return nil
end

function A.call(object, method, ...)
    if type(object) ~= "table" or A.isSecretTable(object) or type(object[method]) ~= "function" then
        return nil
    end
    return A.pcallValue(object[method], object, ...)
end

function A.say(text)
    if type(ns.say) == "function" then
        ns.say(text)
    elseif type(print) == "function" then
        print(text)
    end
end

function A.remember(err)
    local text = "?"
    if not A.isSecret(err) then
        local ok, value = pcall(tostring, err)
        if ok and type(value) == "string" then
            text = value
        end
    end
    A.lastError = text
    if type(ns.errorLog) == "table" and type(ns.errorLog.module) == "function" then
        pcall(ns.errorLog.module, "MapArrow", text)
    end
end

function A.safe(fn)
    return function(...)
        local ok, err = pcall(fn, ...)
        if not ok then
            A.remember(err)
        end
    end
end

function A.db()
    if type(ns.getDB) == "function" then
        local db = A.pcallValue(ns.getDB)
        if type(db) == "table" then
            return db
        end
    end
    return A.EMPTY
end

function A.clampSize(value)
    value = A.numberOrNil(value)
    if not value then
        return nil
    end
    value = math.floor(value / A.STEP + 0.5) * A.STEP
    return math.min(A.MAX, math.max(A.MIN, value))
end

function A.validColor(value)
    if A.isSecret(value) or type(value) ~= "string" then
        return nil
    end
    if A.COLOR_KEYS[value] then
        return value
    end
    return nil
end

function A.size()
    return A.clampSize(A.db().playerArrowSize) or A.DEFAULT_SIZE
end

function A.color()
    return A.validColor(A.db().playerArrowColor) or A.DEFAULT_COLOR
end

function A.active()
    return A.size() ~= A.DEFAULT_SIZE or A.color() ~= A.DEFAULT_COLOR
end

function A.quiet()
    if type(ns.mapQuiet) == "function" then
        local value = A.pcallValue(ns.mapQuiet)
        return value == true
    end
    return false
end

function A.now()
    if type(GetTime) == "function" then
        local value = A.numberOrNil(A.pcallValue(GetTime))
        if value then
            return value
        end
    end
    if type(time) == "function" then
        return A.numberOrNil(A.pcallValue(time)) or 0
    end
    return 0
end

function A.visible()
    if type(WorldMapFrame) ~= "table" then
        return false
    end
    local shown = A.call(WorldMapFrame, "IsShown")
    return not A.isSecret(shown) and shown == true
end

function A.canvasScale()
    if type(WorldMapFrame) ~= "table" then
        return nil
    end
    local container = WorldMapFrame.ScrollContainer
    local scale = A.numberOrNil(A.call(container, "GetCanvasScale"))
    if not scale then
        scale = A.numberOrNil(A.call(WorldMapFrame, "GetCanvasScale"))
    end
    if not scale or scale <= 0 then
        return nil
    end
    return scale
end

function A.pin()
    if type(WorldMapFrame) ~= "table" or type(WorldMapFrame.EnumeratePinsByTemplate) ~= "function" then
        return nil
    end
    local ok, iter, state, init = pcall(WorldMapFrame.EnumeratePinsByTemplate, WorldMapFrame, A.TEMPLATE)
    if not ok or type(iter) ~= "function" then
        return nil
    end
    local found, first, second = pcall(iter, state, init)
    if not found then
        return nil
    end
    local pin
    if type(first) == "table" then
        pin = first
    elseif type(second) == "table" then
        pin = second
    end
    if pin == nil or A.isSecretTable(pin) then
        return nil
    end
    return pin
end

function A.baseSize(pin)
    local ok, value = pcall(function()
        local provider = pin.dataProvider
        if type(provider) ~= "table" or A.isSecretTable(provider) then
            return nil
        end
        local sizes = provider.unitPinSizes
        if type(sizes) ~= "table" or A.isSecretTable(sizes) then
            return nil
        end
        return sizes[A.UNIT]
    end)
    value = ok and A.numberOrNil(value) or nil
    if value and value > 0 then
        return value
    end
    return A.BASE_SIZE
end

function A.defaultTexture()
    if type(C_Texture) == "table" and type(C_Texture.GetAtlasInfo) == "function" then
        local info = A.pcallValue(C_Texture.GetAtlasInfo, A.ATLAS)
        if info ~= nil and not A.isSecret(info) then
            return A.ATLAS
        end
    end
    return A.FILE
end

function A.texture(color)
    if color == A.DEFAULT_COLOR then
        return A.defaultTexture()
    end
    return string.format(A.TEXTURE, color)
end

function A.method(pin, name)
    return type(pin) == "table" and type(pin[name]) == "function"
end

function A.apply(pin, scale, percent, color)
    local base = A.baseSize(pin)
    local factor = percent / 100
    local size = base * factor / scale
    local ping = A.PING / scale * factor
    local record = { base = base, scale = scale, size = size, ping = ping, percent = percent, color = color,
        at = A.now() }
    if A.method(pin, "SetPinSize") then
        local ok, err = pcall(pin.SetPinSize, pin, A.UNIT, size)
        if not ok then
            A.remember(err)
        end
    end
    if A.method(pin, "SetPlayerPingScale") then
        local ok, err = pcall(pin.SetPlayerPingScale, pin, ping)
        if not ok then
            A.remember(err)
        end
    end
    local wanted = color ~= A.DEFAULT_COLOR or (A.textureSet ~= nil and A.textureSet.pin == pin)
    if wanted then
        local texture = A.texture(color)
        record.texture = texture
        local same = A.textureSet ~= nil and A.textureSet.pin == pin and A.textureSet.texture == texture
        if not same and A.method(pin, "SetPinTexture") then
            local ok, err = pcall(pin.SetPinTexture, pin, A.UNIT, texture)
            if not ok then
                A.remember(err)
            end
            if color == A.DEFAULT_COLOR then
                A.textureSet = nil
            else
                A.textureSet = { pin = pin, texture = texture }
            end
        end
    end
    A.applyCount = A.applyCount + 1
    A.applied = record
    return record
end

function A.due(scale)
    local last = A.applied
    if A.force or type(last) ~= "table" then
        return true
    end
    if last.scale ~= scale then
        return true
    end
    return A.now() - (last.at or 0) >= A.INTERVAL
end

function A.tick()
    if A.quiet() then
        A.wasShown = false
        return
    end
    if not A.visible() then
        A.wasShown = false
        return
    end
    local justShown = not A.wasShown
    A.wasShown = true
    local active = A.active()
    if not active and not A.dirty then
        A.force = false
        return
    end
    local scale = A.canvasScale()
    if not scale then
        return
    end
    if active and not justShown and not A.due(scale) then
        return
    end
    local pin = A.pin()
    if not pin then
        return
    end
    A.force = false
    if active then
        A.apply(pin, scale, A.size(), A.color())
        A.dirty = true
    else
        A.apply(pin, scale, A.DEFAULT_SIZE, A.DEFAULT_COLOR)
        A.dirty = false
    end
end

function A.watch()
    if A.watching or type(ns.onWatchTick) ~= "function" then
        return
    end
    A.watching = true
    ns.onWatchTick(A.safe(A.tick))
end

function A.changed(variable)
    A.force = true
    local ok, err = pcall(A.tick)
    if not ok then
        A.remember(err)
    end
    if type(ns.notifySetting) == "function" then
        pcall(ns.notifySetting, variable)
    end
end

function A.setSize(value)
    local db = A.db()
    value = A.clampSize(value)
    if db == A.EMPTY or not value then
        return false
    end
    db.playerArrowSize = value
    A.changed("BMAPS_PLAYERARROWSIZE")
    return true
end

function A.setColor(value)
    local db = A.db()
    value = A.validColor(value)
    if db == A.EMPTY or not value then
        return false
    end
    db.playerArrowColor = value
    A.changed("BMAPS_PLAYERARROWCOLOR")
    return true
end

function A.colorName(color)
    local key = A.COLOR_KEYS[color]
    if key and type(L[key]) == "string" then
        return L[key]
    end
    return tostring(color)
end

function A.options()
    local list = {}
    for index = 1, #A.COLORS do
        local color = A.COLORS[index]
        local texture
        if color == A.DEFAULT_COLOR then
            texture = A.FILE
        else
            texture = string.format(A.TEXTURE, color)
        end
        list[#list + 1] = { value = color, text = A.colorName(color), texture = texture }
    end
    return list
end

function A.colorList()
    local names = {}
    for index = 1, #A.COLORS do
        names[#names + 1] = A.COLORS[index]
    end
    return table.concat(names, ", ")
end

function A.yesNo(value)
    if value then
        return L.STATE_YES
    end
    return L.STATE_NO
end

function A.number(value, pattern)
    value = A.numberOrNil(value)
    if not value then
        return "-"
    end
    return string.format(pattern or "%.3f", value)
end

function A.stateText()
    return string.format(L.PLAYERARROW_STATE, tostring(A.size()), A.colorName(A.color()))
end

function A.debug()
    A.say(string.format(L.PLAYERARROW_DBG_STATE, tostring(A.size()), A.color(), A.yesNo(A.active()),
        A.yesNo(A.quiet())))
    local pin
    if not A.quiet() then
        pin = A.pin()
    end
    A.say(string.format(L.PLAYERARROW_DBG_PIN, A.yesNo(pin ~= nil), A.yesNo(A.visible()), tostring(A.applyCount)))
    local last = A.applied
    if type(last) == "table" then
        A.say(string.format(L.PLAYERARROW_DBG_LAST, A.number(last.size), A.number(last.base, "%.2f"),
            A.number(last.scale), A.number(last.ping), tostring(last.texture or "-")))
    else
        A.say(L.PLAYERARROW_DBG_NONE)
    end
    A.say(string.format(L.PLAYERARROW_DBG_ERROR, A.lastError or "-"))
end

function A.invalid()
    A.say(string.format(L.PLAYERARROW_INVALID, A.colorList()))
end

function A.command(args)
    if type(args) ~= "table" then
        args = {}
    end
    local word = args[1]
    if word == nil then
        A.say(A.stateText())
        return
    end
    if type(word) ~= "string" or A.isSecret(word) then
        A.invalid()
        return
    end
    word = string.lower(word)
    if word == "debug" then
        A.debug()
        return
    end
    if A.RESET_WORDS[word] then
        A.setSize(A.DEFAULT_SIZE)
        A.setColor(A.DEFAULT_COLOR)
        A.say(A.stateText())
        return
    end
    local value = args[2]
    if type(value) ~= "string" or A.isSecret(value) then
        value = nil
    else
        value = string.lower(value)
    end
    if A.SIZE_WORDS[word] then
        local number = value and tonumber((string.gsub(value, "%%", "")))
        if not number or number < A.MIN or number > A.MAX or not A.setSize(number) then
            A.invalid()
            return
        end
    elseif A.COLOR_WORDS[word] then
        local color = value and A.COLOR_ALIASES[value]
        if not color or not A.setColor(color) then
            A.invalid()
            return
        end
    else
        A.invalid()
        return
    end
    A.say(A.stateText())
end

function A.trySetup()
    local ok, err = pcall(A.watch)
    if not ok then
        A.remember(err)
    end
end

A.trySetup()
