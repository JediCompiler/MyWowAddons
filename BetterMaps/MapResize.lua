local ADDON, ns = ...
local L = ns.L

local R = {}
ns.mapResize = R

R.MIN = 50
R.MAX = 200
R.STEP = 5
R.DEFAULT = 100
R.EPSILON = 0.001
R.GRIP_SIZE = 16
R.GRIP_X = -4
R.GRIP_Y = 4
R.GRIP_LEVEL = 5000
R.TEXTURE_UP = "Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Up"
R.TEXTURE_DOWN = "Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Down"
R.TEXTURE_HIGHLIGHT = "Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Highlight"
R.ON = { on = true, an = true, ein = true, ["1"] = true, yes = true, ja = true }
R.OFF = { off = true, aus = true, ["0"] = true, no = true, nein = true }
R.RESET = { reset = true, zuruecksetzen = true, ["zur\195\188cksetzen"] = true, standard = true }
R.EMPTY = {}
R.FOREIGN_NAOWH = "Naowh Forever"
R.NAOWH_GLOBAL = "NaowhForever"
R.NAOWH_QOL = "NaowhForever_QoL"
R.FOREIGN_CACHE = 1

R.grip = nil
R.driver = nil
R.eventFrame = nil
R.dragging = false
R.dragScale = nil
R.pending = nil
R.applied = false
R.lastWindowed = nil
R.lastError = nil
R.foreignCache = nil
R.lastForeign = nil
R.foreignTold = false
R.info = { applies = 0, deferred = 0, clamped = 0, yielded = 0 }

function R.isSecret(value)
    if type(ns.isSecret) == "function" then
        return ns.isSecret(value)
    end
    if issecretvalue and issecretvalue(value) then
        return true
    end
    return false
end

function R.isSecretTable(value)
    if type(ns.isSecretTable) == "function" then
        return ns.isSecretTable(value)
    end
    if issecrettable and issecrettable(value) then
        return true
    end
    return false
end

function R.numberOrNil(value)
    if R.isSecret(value) or type(value) ~= "number" then
        return nil
    end
    if value ~= value or value == math.huge or value == -math.huge then
        return nil
    end
    return value
end

function R.call(object, method, ...)
    if type(object) ~= "table" or type(object[method]) ~= "function" then
        return nil
    end
    local ok, value = pcall(object[method], object, ...)
    if ok then
        return value
    end
    return nil
end

function R.say(text)
    if type(ns.say) == "function" then
        ns.say(text)
    elseif type(print) == "function" then
        print(text)
    end
end

function R.remember(err)
    local ok, text = pcall(tostring, err)
    R.lastError = ok and text or "?"
    if type(ns.errorLog) == "table" and type(ns.errorLog.module) == "function" then
        pcall(ns.errorLog.module, "MapResize", R.lastError)
    end
end

function R.db()
    if type(ns.getDB) == "function" then
        local ok, db = pcall(ns.getDB)
        if ok and type(db) == "table" then
            return db
        end
    end
    return R.EMPTY
end

function R.enabled()
    return R.db().mapResize ~= false
end

function R.percent()
    local value = R.numberOrNil(R.db().mapScale)
    if not value then
        return R.DEFAULT
    end
    return math.min(R.MAX, math.max(R.MIN, math.floor(value + 0.5)))
end

function R.map()
    local map = rawget(_G, "WorldMapFrame")
    if type(map) ~= "table" then
        return nil
    end
    return map
end

function R.parent()
    local parent = rawget(_G, "UIParent")
    if type(parent) ~= "table" then
        return nil
    end
    return parent
end

function R.windowed()
    local map = R.map()
    if not map then
        return false
    end
    if type(map.IsMaximized) ~= "function" then
        return true
    end
    local ok, value = pcall(map.IsMaximized, map)
    if not ok or R.isSecret(value) then
        return false
    end
    return value ~= true
end

function R.combat()
    if type(InCombatLockdown) ~= "function" then
        return false
    end
    local ok, value = pcall(InCombatLockdown)
    return ok and not R.isSecret(value) and value == true
end

function R.bool(fn, ...)
    if type(fn) ~= "function" then
        return false
    end
    local ok, value = pcall(fn, ...)
    if not ok or R.isSecret(value) then
        return false
    end
    return value and true or false
end

function R.addonLoaded(name)
    if type(C_AddOns) == "table" and type(C_AddOns.IsAddOnLoaded) == "function" then
        return R.bool(C_AddOns.IsAddOnLoaded, name)
    end
    if type(IsAddOnLoaded) == "function" then
        return R.bool(IsAddOnLoaded, name)
    end
    return false
end

function R.fieldOf(owner, key)
    if type(owner) ~= "table" or R.isSecretTable(owner) then
        return nil
    end
    local ok, value = pcall(function()
        return owner[key]
    end)
    if not ok or R.isSecret(value) then
        return nil
    end
    return value
end

function R.naowhQolOn(owner)
    local settings = R.fieldOf(owner, "QoLSettings")
    if type(settings) ~= "table" then
        return true
    end
    local get = R.fieldOf(settings, "Get")
    if type(get) ~= "function" then
        return true
    end
    local ok, value = pcall(get, "enabled")
    if not ok or R.isSecret(value) then
        return true
    end
    return value ~= false
end

function R.shifterOn()
    local eui = rawget(_G, "EllesmereUIDB")
    if type(eui) ~= "table" then
        return false
    end
    local value = R.fieldOf(eui, "shifterEnabled")
    return value ~= nil and value ~= false
end

function R.foreignOwner()
    local owner = rawget(_G, R.NAOWH_GLOBAL)
    if type(owner) ~= "table" or R.isSecretTable(owner) then
        return nil
    end
    if not R.addonLoaded(R.NAOWH_QOL) then
        return nil
    end
    if not R.naowhQolOn(owner) or R.shifterOn() then
        return nil
    end
    return R.FOREIGN_NAOWH
end

function R.now()
    if type(GetTime) ~= "function" then
        return nil
    end
    local ok, value = pcall(GetTime)
    if not ok then
        return nil
    end
    return R.numberOrNil(value)
end

function R.foreignOwnerCached()
    local now = R.now()
    if not now then
        return R.foreignOwner()
    end
    local cache = R.foreignCache
    if cache and now >= cache.at and now - cache.at < R.FOREIGN_CACHE then
        return cache.owner
    end
    local owner = R.foreignOwner()
    R.foreignCache = { at = now, owner = owner }
    return owner
end

function R.tellForeign(owner)
    if not owner or R.foreignTold then
        return
    end
    R.foreignTold = true
    R.say(string.format(L.MAPSCALE_FOREIGN, owner))
end

function R.currentScale()
    return R.numberOrNil(R.call(R.map(), "GetScale"))
end

function R.setScale(scale)
    local map = R.map()
    if not map or type(map.SetScale) ~= "function" then
        return false
    end
    if R.combat() then
        R.pending = scale
        R.info.deferred = R.info.deferred + 1
        return false
    end
    local ok, err = pcall(map.SetScale, map, scale)
    if not ok then
        R.remember(err)
        return false
    end
    R.info.applies = R.info.applies + 1
    return true
end

function R.layout()
    local map, parent = R.map(), R.parent()
    if not map or not parent then
        return nil
    end
    local layout = {
        left = R.numberOrNil(R.call(map, "GetLeft")),
        top = R.numberOrNil(R.call(map, "GetTop")),
        width = R.numberOrNil(R.call(map, "GetWidth")),
        height = R.numberOrNil(R.call(map, "GetHeight")),
        eff = R.numberOrNil(R.call(map, "GetEffectiveScale")),
        uiWidth = R.numberOrNil(R.call(parent, "GetWidth")),
        uiHeight = R.numberOrNil(R.call(parent, "GetHeight")),
        uiEff = R.numberOrNil(R.call(parent, "GetEffectiveScale")),
    }
    for _, key in ipairs({ "left", "top", "width", "height", "eff", "uiWidth", "uiHeight", "uiEff" }) do
        if not layout[key] then
            return nil
        end
    end
    if layout.width <= 0 or layout.height <= 0 or layout.eff <= 0 or layout.uiEff <= 0 then
        return nil
    end
    return layout
end

function R.clamp(scale)
    scale = math.min(R.MAX / 100, math.max(R.MIN / 100, scale))
    local layout = R.layout()
    if not layout then
        return scale
    end
    local leftPx, topPx = layout.left * layout.eff, layout.top * layout.eff
    local maxX = (layout.uiWidth * layout.uiEff - leftPx) / (layout.width * layout.uiEff)
    local maxY = topPx / (layout.height * layout.uiEff)
    local limit = math.max(R.MIN / 100, math.min(maxX, maxY))
    if scale > limit then
        R.info.clamped = R.info.clamped + 1
        return limit
    end
    return scale
end

function R.cursorScale()
    if type(GetCursorPosition) ~= "function" then
        return nil
    end
    local ok, x, y = pcall(GetCursorPosition)
    x, y = ok and R.numberOrNil(x), ok and R.numberOrNil(y)
    local layout = R.layout()
    if not x or not y or not layout then
        return nil
    end
    local sx = (x - layout.left * layout.eff) / (layout.width * layout.uiEff)
    local sy = (layout.top * layout.eff - y) / (layout.height * layout.uiEff)
    return math.max(sx, sy)
end

function R.round(scale)
    local value = math.floor(scale * 100 / R.STEP + 0.5) * R.STEP
    return math.min(R.MAX, math.max(R.MIN, value))
end

function R.applyTarget()
    if not R.enabled() or not R.windowed() then
        return false
    end
    if R.foreignOwnerCached() ~= nil then
        R.info.yielded = R.info.yielded + 1
        return false
    end
    local target = R.clamp(R.percent() / 100)
    local current = R.currentScale()
    if current and math.abs(current - target) <= R.EPSILON then
        return true
    end
    return R.setScale(target)
end

function R.refresh()
    local windowed = R.windowed()
    local owner = R.foreignOwnerCached()
    if owner ~= R.lastForeign then
        R.lastForeign = owner
        R.applied = false
    end
    if owner and R.call(R.map(), "IsShown") == true then
        R.tellForeign(owner)
    end
    local grip = R.grip
    if grip then
        if R.enabled() and windowed and owner == nil then
            grip:Show()
        else
            grip:Hide()
        end
    end
    if windowed ~= R.lastWindowed then
        R.lastWindowed = windowed
        R.applied = false
    end
    if R.dragging or R.applied then
        return
    end
    R.applied = true
    R.applyTarget()
end

function R.onMapShow()
    R.applied = false
    R.lastWindowed = nil
    local ok, err = pcall(R.refresh)
    if not ok then
        R.remember(err)
    end
end

function R.onDriver()
    if R.dragging then
        return
    end
    local ok, err = pcall(R.refresh)
    if not ok then
        R.remember(err)
    end
end

if type(ns.perfWrap) == "function" then
    R.onDriver = ns.perfWrap("resize", R.onDriver)
end

function R.dragStep()
    local scale = R.cursorScale()
    if not scale then
        return
    end
    scale = R.clamp(scale)
    R.dragScale = scale
    local current = R.currentScale()
    if not current or math.abs(current - scale) > R.EPSILON then
        R.setScale(scale)
    end
end

function R.onDragUpdate()
    local ok, err = pcall(R.dragStep)
    if not ok then
        R.remember(err)
    end
end

function R.setGripTexture(file)
    local grip = R.grip
    if grip and grip.icon then
        pcall(grip.icon.SetTexture, grip.icon, file)
    end
end

function R.startDrag(button)
    if button ~= nil and button ~= "LeftButton" then
        return
    end
    if not R.enabled() or not R.windowed() or R.foreignOwnerCached() ~= nil then
        return
    end
    if R.combat() then
        R.say(L.MAPSCALE_COMBAT)
        return
    end
    R.dragging = true
    R.dragScale = nil
    R.setGripTexture(R.TEXTURE_DOWN)
    R.grip:SetScript("OnUpdate", R.onDragUpdate)
end

function R.stopDrag()
    if not R.dragging then
        return
    end
    R.dragging = false
    R.setGripTexture(R.TEXTURE_UP)
    R.grip:SetScript("OnUpdate", nil)
    local scale = R.dragScale or R.currentScale()
    R.dragScale = nil
    if not scale then
        return
    end
    local percent = R.round(scale)
    local limit = R.clamp(R.MAX / 100)
    while percent > R.MIN and percent / 100 > limit + R.EPSILON do
        percent = percent - R.STEP
    end
    R.setPercent(percent)
end

function R.onMouseDown(_, button)
    local ok, err = pcall(R.startDrag, button)
    if not ok then
        R.remember(err)
    end
end

function R.onMouseUp()
    local ok, err = pcall(R.stopDrag)
    if not ok then
        R.remember(err)
    end
end

function R.setPercent(value)
    value = R.numberOrNil(value)
    local db = R.db()
    if not value or db == R.EMPTY or value < R.MIN or value > R.MAX then
        return false
    end
    db.mapScale = math.floor(value + 0.5)
    R.applied = true
    R.applyTarget()
    R.tellForeign(R.foreignOwnerCached())
    if type(ns.notifySetting) == "function" then
        pcall(ns.notifySetting, "BMAPS_MAPSCALE")
    end
    return true
end

function R.reset()
    return R.setPercent(R.DEFAULT)
end

function R.setEnabled(value)
    local db = R.db()
    if db == R.EMPTY then
        return false
    end
    db.mapResize = value and true or false
    if not db.mapResize then
        if R.dragging then
            R.dragging = false
            R.grip:SetScript("OnUpdate", nil)
            R.setGripTexture(R.TEXTURE_UP)
        end
        R.pending = nil
        local current = R.currentScale()
        if R.foreignOwnerCached() == nil and R.windowed() and current and math.abs(current - 1) > R.EPSILON then
            R.setScale(1)
        end
        if R.grip then
            R.grip:Hide()
        end
    else
        R.applied = false
        if R.map() and R.call(R.map(), "IsShown") == true then
            R.refresh()
        end
    end
    if type(ns.notifySetting) == "function" then
        pcall(ns.notifySetting, "BMAPS_MAPRESIZE")
    end
    return true
end

function R.combatEnded()
    local scale = R.pending
    R.pending = nil
    if not scale or not R.windowed() or R.foreignOwnerCached() ~= nil then
        return
    end
    if R.enabled() then
        R.applied = true
        R.applyTarget()
    else
        R.setScale(1)
    end
end

function R.ensureGrip()
    local map = R.map()
    if R.grip or not map or type(CreateFrame) ~= "function" then
        return
    end
    local grip = CreateFrame("Button", "BetterMapsResizeGrip", map)
    grip:SetSize(R.GRIP_SIZE, R.GRIP_SIZE)
    grip:SetPoint("BOTTOMRIGHT", map, "BOTTOMRIGHT", R.GRIP_X, R.GRIP_Y)
    local strata = R.call(map, "GetFrameStrata")
    if type(strata) == "string" and not R.isSecret(strata) then
        pcall(grip.SetFrameStrata, grip, strata)
    end
    pcall(grip.SetFrameLevel, grip, R.GRIP_LEVEL)
    pcall(grip.EnableMouse, grip, true)
    local icon = grip:CreateTexture(nil, "OVERLAY")
    icon:SetAllPoints(grip)
    grip.icon = icon
    local highlight = grip:CreateTexture(nil, "HIGHLIGHT")
    highlight:SetAllPoints(grip)
    pcall(highlight.SetTexture, highlight, R.TEXTURE_HIGHLIGHT)
    grip.highlight = highlight
    grip:SetScript("OnMouseDown", R.onMouseDown)
    grip:SetScript("OnMouseUp", R.onMouseUp)
    grip:Hide()
    R.grip = grip
    R.setGripTexture(R.TEXTURE_UP)
end

function R.ensureDriver()
    local map = R.map()
    if R.driver or not map or type(CreateFrame) ~= "function" then
        return
    end
    local driver = CreateFrame("Frame", nil, map)
    driver:SetScript("OnUpdate", R.onDriver)
    R.driver = driver
end

function R.trySetup()
    local ok, err = pcall(R.ensureGrip)
    if not ok then
        R.remember(err)
    end
    ok, err = pcall(R.ensureDriver)
    if not ok then
        R.remember(err)
    end
end

function R.onOff(value)
    if value then
        return L.STATE_ON
    end
    return L.STATE_OFF
end

function R.stateText()
    local owner = R.foreignOwner()
    if owner then
        return string.format(L.MAPSCALE_FOREIGN_STATE, owner, R.percent())
    end
    return string.format(L.MAPSCALE_STATE, R.percent(), R.onOff(R.enabled()))
end

function R.setText()
    if R.foreignOwner() then
        return R.stateText()
    end
    return string.format(L.MAPSCALE_SET, R.percent())
end

function R.valueText(value)
    value = R.numberOrNil(value)
    if not value then
        return "-"
    end
    return string.format("%.2f", value)
end

function R.debug()
    R.say(R.stateText())
    R.say(string.format(L.MAPSCALE_DBG, R.valueText(R.currentScale()), R.valueText(R.percent() / 100),
        R.windowed() and L.STATE_YES or L.STATE_NO, R.pending and R.valueText(R.pending) or "-",
        tostring(R.info.applies), tostring(R.info.deferred), R.lastError or "-"))
    R.say(string.format(L.MAPSCALE_FOREIGN_DBG, R.foreignOwner() or "-", tostring(R.info.yielded)))
end

function R.command(args)
    if type(args) ~= "table" then
        args = {}
    end
    local value = args[1]
    if value == nil then
        R.say(R.stateText())
        return
    end
    if type(value) ~= "string" or R.isSecret(value) then
        R.say(L.MAPSCALE_INVALID)
        return
    end
    value = string.lower(value)
    if value == "debug" then
        R.debug()
        return
    end
    if R.RESET[value] then
        R.reset()
        R.say(R.setText())
        return
    end
    if R.ON[value] or R.OFF[value] then
        R.setEnabled(R.ON[value] == true)
        R.say(R.stateText())
        return
    end
    local number = tonumber((string.gsub(value, "%%", "")))
    if not R.setPercent(number) then
        R.say(L.MAPSCALE_INVALID)
        return
    end
    R.say(R.setText())
    if R.pending then
        R.say(L.MAPSCALE_COMBAT)
    end
end

function R.onEvent(event, ...)
    if R.isSecret(event) or type(event) ~= "string" then
        return
    end
    if event == "PLAYER_REGEN_ENABLED" then
        R.combatEnded()
        return
    end
    if event == "ADDON_LOADED" then
        local name = ...
        if R.isSecret(name) or name ~= "Blizzard_WorldMap" then
            return
        end
    end
    R.trySetup()
end

if type(ns.onMapShow) == "function" then
    ns.onMapShow(R.onMapShow)
end

R.trySetup()

pcall(function()
    local events = CreateFrame("Frame")
    events:SetScript("OnEvent", function(_, event, ...)
        local ok, err = pcall(R.onEvent, event, ...)
        if not ok then
            R.remember(err)
        end
    end)
    for _, name in ipairs({ "ADDON_LOADED", "PLAYER_LOGIN", "PLAYER_ENTERING_WORLD", "PLAYER_REGEN_ENABLED" }) do
        pcall(events.RegisterEvent, events, name)
    end
    R.eventFrame = events
end)
