local ADDON, ns = ...
local L = ns.L

local Lc = {}
ns.mapLocate = Lc

Lc.ICON = "Interface\\Minimap\\MinimapArrow"
Lc.GAP = 4
Lc.ZOOMED = 1.05
Lc.PENDING_WINDOW = 2
Lc.ON = { on = true, an = true, ein = true, ["1"] = true, yes = true, ja = true }
Lc.OFF = { off = true, aus = true, ["0"] = true, no = true, nein = true }
Lc.TOGGLE = { toggle = true, umschalten = true, wechseln = true }
Lc.EMPTY = {}
Lc.KIND_KEYS = { here = "LOCATE_DBG_KIND_HERE", switch = "LOCATE_DBG_KIND_SWITCH",
    instance = "LOCATE_DBG_KIND_INSTANCE" }
Lc.WHY_KEYS = { ok = "LOCATE_DBG_WHY_OK", gamepad = "LOCATE_DBG_WHY_GAMEPAD", combat = "LOCATE_DBG_WHY_COMBAT",
    hidden = "LOCATE_DBG_WHY_HIDDEN", unknown = "LOCATE_DBG_WHY_UNKNOWN", failed = "LOCATE_DBG_WHY_FAILED" }
Lc.FROM_KEYS = { current = "LOCATE_DBG_FROM_CURRENT", density = "LOCATE_DBG_FROM_DENSITY",
    middle = "LOCATE_DBG_FROM_MIDDLE" }
Lc.VIA_KEYS = { button = "LOCATE_DBG_VIA_BUTTON", command = "LOCATE_DBG_VIA_COMMAND",
    binding = "LOCATE_DBG_VIA_BINDING", follow = "LOCATE_DBG_VIA_FOLLOW" }
Lc.FOLLOW_GAP = Lc.GAP
Lc.FOLLOW_STEP = 0.25
Lc.FOLLOW_EPS = 0.002
Lc.FOLLOW_ICONS = { "Interface\\Cursor\\Crosshairs", "Interface\\Minimap\\Tracking\\None",
    "Interface\\Minimap\\MinimapArrow" }
Lc.FOLLOW_RING = { 0.2, 0.9, 0.2 }
Lc.FOLLOW_ICON_TINT = { 0.6, 1, 0.6 }
Lc.FOLLOW_ICON_WHITE = { 1, 1, 1 }
Lc.FOLLOW_PAUSED_ALPHA = 0.45
Lc.FOLLOW_WORDS = { follow = true, verfolgen = true, verfolgung = true }
Lc.FOLLOW_SAY = { button = true, command = true, binding = true }
Lc.FOLLOW_TIP_KEYS = { on = "LOCATE_FOLLOW_TIP_ON", off = "LOCATE_FOLLOW_TIP_OFF",
    paused = "LOCATE_FOLLOW_TIP_PAUSED" }

Lc.button = nil
Lc.eventFrame = nil
Lc.last = nil
Lc.clicks = 0
Lc.lastError = nil
Lc.pending = nil
Lc.watching = false
Lc.followButton = nil
Lc.followPaused = false
Lc.followSince = 0
Lc.followLast = { map = nil, x = nil, y = nil, vx = nil, vy = nil, s = nil, wheel = nil, time = 0 }
Lc.followCount = 0
Lc.followClock = nil
Lc.followSeen = nil

function Lc.isSecret(value)
    if type(ns.isSecret) == "function" then
        return ns.isSecret(value)
    end
    if issecretvalue and issecretvalue(value) then
        return true
    end
    return false
end

function Lc.numberOrNil(value)
    if Lc.isSecret(value) or type(value) ~= "number" then
        return nil
    end
    if value ~= value or value == math.huge or value == -math.huge then
        return nil
    end
    return value
end

function Lc.pcallValue(fn, ...)
    if type(fn) ~= "function" then
        return nil
    end
    local ok, value = pcall(fn, ...)
    if ok then
        return value
    end
    return nil
end

function Lc.call(object, method, ...)
    if type(object) ~= "table" or type(object[method]) ~= "function" then
        return nil
    end
    return Lc.pcallValue(object[method], object, ...)
end

function Lc.say(text)
    if type(ns.say) == "function" then
        ns.say(text)
    elseif type(print) == "function" then
        print(text)
    end
end

function Lc.remember(err)
    local text = "?"
    if not Lc.isSecret(err) then
        local ok, value = pcall(tostring, err)
        if ok and type(value) == "string" then
            text = value
        end
    end
    Lc.lastError = text
    if type(ns.errorLog) == "table" and type(ns.errorLog.module) == "function" then
        pcall(ns.errorLog.module, "MapLocate", text)
    end
end

function Lc.safe(fn)
    return function(...)
        local ok, err = pcall(fn, ...)
        if not ok then
            Lc.remember(err)
        end
    end
end

function Lc.db()
    if type(ns.getDB) == "function" then
        local db = Lc.pcallValue(ns.getDB)
        if type(db) == "table" then
            return db
        end
    end
    return Lc.EMPTY
end

function Lc.enabled()
    local value = Lc.db().locateButton
    return Lc.isSecret(value) or value ~= false
end

function Lc.now()
    if type(time) == "function" then
        return Lc.numberOrNil(Lc.pcallValue(time)) or 0
    end
    return 0
end

function Lc.clock()
    if type(GetTime) == "function" then
        local value = Lc.numberOrNil(Lc.pcallValue(GetTime))
        if value then
            return value
        end
    end
    return Lc.now()
end

function Lc.following()
    local value = Lc.db().locateFollow
    return not Lc.isSecret(value) and value == true
end

function Lc.terrain()
    local terrain = ns.mapTerrain
    if type(terrain) == "table" then
        return terrain
    end
    return nil
end

function Lc.zoom()
    local zoom = ns.mapZoom
    if type(zoom) == "table" then
        return zoom
    end
    return nil
end

function Lc.gamepad()
    return type(ns.gamepadSafe) == "function" and ns.gamepadSafe() == true
end

function Lc.inCombat()
    if type(InCombatLockdown) ~= "function" then
        return false
    end
    local value = Lc.pcallValue(InCombatLockdown)
    return not Lc.isSecret(value) and value == true
end

function Lc.visible()
    if type(WorldMapFrame) ~= "table" then
        return false
    end
    local shown = Lc.call(WorldMapFrame, "IsShown")
    return not Lc.isSecret(shown) and shown == true
end

function Lc.shownMap()
    if type(WorldMapFrame) ~= "table" then
        return nil
    end
    return Lc.numberOrNil(Lc.call(WorldMapFrame, "GetMapID"))
end

function Lc.container()
    if type(WorldMapFrame) ~= "table" then
        return nil
    end
    local container = WorldMapFrame.ScrollContainer
    if type(container) ~= "table" then
        return nil
    end
    return container
end

function Lc.dungeonHidden()
    local terrain = Lc.terrain()
    if not terrain or type(terrain.dungeonHidden) ~= "function" then
        return false
    end
    local ok, hidden = pcall(terrain.dungeonHidden)
    return ok and not Lc.isSecret(hidden) and hidden == true
end

function Lc.buttonEnter(button)
    local tip = type(ns.tip) == "function" and ns.tip() or nil
    if type(tip) ~= "table" then
        return
    end
    if type(ns.mapTooltipOwner) == "function" then
        ns.mapTooltipOwner(button)
    end
    pcall(tip.AddLine, tip, L.LOCATE_BTN, 1, 1, 1)
    pcall(tip.AddLine, tip, L.LOCATE_BTN_TIP, 1, 0.82, 0)
    pcall(tip.Show, tip)
end

function Lc.buttonLeave()
    local tip = type(ns.tip) == "function" and ns.tip() or nil
    if type(tip) == "table" then
        pcall(tip.Hide, tip)
    end
end

function Lc.onButton()
    local ok, err = pcall(Lc.locate, "button")
    if not ok then
        Lc.remember(err)
    end
end

function Lc.ensureButton()
    if Lc.button then
        return Lc.button
    end
    local terrain = Lc.terrain()
    if not terrain or type(terrain.roundButton) ~= "function" or type(WorldMapFrame) ~= "table"
        or type(CreateFrame) ~= "function" then
        return nil
    end
    local button = terrain.roundButton(WorldMapFrame)
    local icon = terrain.roundLayer(button, "ARTWORK", 0, terrain.BUTTON_ICON)
    terrain.roundMask(icon)
    pcall(icon.SetTexture, icon, Lc.ICON)
    button.icon = icon
    local anchor = Lc.container() or WorldMapFrame
    button:ClearAllPoints()
    button:SetPoint("BOTTOMLEFT", anchor, "BOTTOMLEFT", terrain.BUTTON_X + terrain.BUTTON_SIZE + Lc.GAP,
        terrain.BUTTON_Y)
    button:SetScript("OnClick", Lc.onButton)
    if type(ns.hoverRegister) == "function" then
        ns.hoverRegister(button, Lc.safe(Lc.buttonEnter), Lc.safe(Lc.buttonLeave))
    end
    Lc.button = button
    Lc.refresh()
    return button
end

function Lc.refresh()
    Lc.refreshFollow()
    local button = Lc.button
    if not button then
        return
    end
    local hidden = not Lc.enabled() or Lc.dungeonHidden()
    if button.hiddenState == hidden then
        return
    end
    button.hiddenState = hidden
    if hidden then
        pcall(button.Hide, button)
    else
        pcall(button.Show, button)
    end
end

function Lc.iconExists(path)
    if type(GetFileIDFromPath) ~= "function" then
        return true
    end
    local fileID = Lc.numberOrNil(Lc.pcallValue(GetFileIDFromPath, path))
    return fileID ~= nil and fileID > 0
end

function Lc.applyFollowIcon(icon)
    for index = 1, #Lc.FOLLOW_ICONS do
        local path = Lc.FOLLOW_ICONS[index]
        if Lc.iconExists(path) then
            local ok, result = pcall(icon.SetTexture, icon, path)
            if ok and (Lc.isSecret(result) or result ~= false) then
                return path
            end
        end
    end
    return nil
end

function Lc.followState()
    if not Lc.following() then
        return "off"
    end
    if Lc.followPaused then
        return "paused"
    end
    return "on"
end

function Lc.followEnter(button)
    local tip = type(ns.tip) == "function" and ns.tip() or nil
    if type(tip) ~= "table" then
        return
    end
    if type(ns.mapTooltipOwner) == "function" then
        ns.mapTooltipOwner(button)
    end
    pcall(tip.AddLine, tip, L.LOCATE_FOLLOW_BTN, 1, 1, 1)
    pcall(tip.AddLine, tip, L.LOCATE_FOLLOW_BTN_TIP, 1, 0.82, 0, true)
    pcall(tip.AddLine, tip, Lc.text(Lc.FOLLOW_TIP_KEYS, Lc.followState()), 0.8, 0.8, 0.8)
    pcall(tip.Show, tip)
end

function Lc.followTipRefresh()
    local button = Lc.followButton
    if button and Lc.call(button, "IsMouseOver") == true then
        Lc.followEnter(button)
    end
end

function Lc.followMark()
    local zoom = Lc.zoom()
    Lc.followSeen = zoom and zoom.lastAdopt or nil
    Lc.followSince = Lc.now()
    Lc.followClock = nil
end

function Lc.followCentered(mapID, x, y, kind, scale)
    Lc.followBaseline(mapID, x, y, kind, scale)
    Lc.followLast.time = Lc.now()
    Lc.followCount = Lc.followCount + 1
end

function Lc.followBaseline(mapID, x, y, kind, scale)
    local last = Lc.followLast
    local zoom = Lc.zoom()
    last.map, last.x, last.y, last.s = mapID, x, y, scale
    last.vx, last.vy = nil, nil
    last.wheel = zoom and zoom.lastWheel or nil
    if kind == "here" then
        if zoom and type(zoom.readView) == "function" then
            local _, viewX, viewY = zoom.readView()
            last.vx, last.vy = viewX, viewY
        end
    elseif kind == "switch" then
        last.vx, last.vy = x, y
    end
    Lc.followMark()
    Lc.followClock = Lc.clock()
end

function Lc.followResume()
    Lc.followPaused = false
    Lc.followMark()
    Lc.locate("follow")
    Lc.refreshFollow()
end

function Lc.onFollowButton()
    if Lc.gamepad() then
        Lc.say(L.LOCATE_GAMEPAD)
        return
    end
    if not Lc.following() then
        Lc.setFollow(true, "button")
    elseif Lc.followPaused then
        Lc.followResume()
    else
        Lc.setFollow(false, "button")
    end
    Lc.followTipRefresh()
end

function Lc.ensureFollowButton()
    if Lc.followButton then
        return Lc.followButton
    end
    local terrain = Lc.terrain()
    if not terrain or type(terrain.roundButton) ~= "function" or type(WorldMapFrame) ~= "table"
        or type(CreateFrame) ~= "function" then
        return nil
    end
    local button = terrain.roundButton(WorldMapFrame)
    local icon = terrain.roundLayer(button, "ARTWORK", 0, terrain.BUTTON_ICON)
    terrain.roundMask(icon)
    Lc.applyFollowIcon(icon)
    button.icon = icon
    local anchor = Lc.container() or WorldMapFrame
    button:ClearAllPoints()
    button:SetPoint("BOTTOMLEFT", anchor, "BOTTOMLEFT",
        terrain.BUTTON_X + 2 * (terrain.BUTTON_SIZE + Lc.FOLLOW_GAP), terrain.BUTTON_Y)
    button:SetScript("OnClick", Lc.safe(Lc.onFollowButton))
    if type(ns.hoverRegister) == "function" then
        ns.hoverRegister(button, Lc.safe(Lc.followEnter), Lc.safe(Lc.buttonLeave))
    end
    Lc.followButton = button
    Lc.refreshFollow()
    return button
end

function Lc.refreshFollow()
    local button = Lc.followButton
    if not button then
        return
    end
    local hidden = not Lc.enabled() or Lc.dungeonHidden()
    if button.hiddenState ~= hidden then
        button.hiddenState = hidden
        if hidden then
            pcall(button.Hide, button)
        else
            pcall(button.Show, button)
        end
    end
    local state = Lc.followState()
    if button.followState == state then
        return
    end
    button.followState = state
    local color, tint, alpha = Lc.FOLLOW_RING, Lc.FOLLOW_ICON_WHITE, 1
    if state == "off" then
        local terrain = Lc.terrain()
        color = terrain and terrain.BUTTON_RING_COLOR or color
    elseif state == "on" then
        tint = Lc.FOLLOW_ICON_TINT
    else
        alpha = Lc.FOLLOW_PAUSED_ALPHA
    end
    if button.ring then
        pcall(button.ring.SetColorTexture, button.ring, color[1], color[2], color[3], 1)
    end
    if button.icon then
        pcall(button.icon.SetVertexColor, button.icon, tint[1], tint[2], tint[3])
        pcall(button.icon.SetAlpha, button.icon, alpha)
    end
end

function Lc.position()
    if type(C_Map) ~= "table" or type(C_Map.GetPlayerMapPosition) ~= "function" then
        return nil
    end
    local mapID = Lc.playerMap()
    if not mapID then
        return nil
    end
    local zoom = Lc.zoom()
    if not zoom then
        return nil
    end
    local vector = Lc.pcallValue(C_Map.GetPlayerMapPosition, mapID, "player")
    local x, y = zoom.vectorXY(vector)
    x, y = zoom.position(x), zoom.position(y)
    if not x or not y then
        return mapID, nil, nil
    end
    return mapID, x, y
end

function Lc.targetScale(container, fromMap, toMap)
    local zoom = Lc.zoom()
    local minScale, maxScale = zoom.scaleBounds(container)
    local current = Lc.numberOrNil(Lc.call(container, "GetCanvasScale"))
    if current and current > 0 and (not minScale or current > minScale * Lc.ZOOMED) then
        local scale = current
        if fromMap and fromMap ~= toMap then
            local fromYards, toYards = zoom.yards(fromMap), zoom.yards(toMap)
            if fromYards and toYards then
                scale = current * toYards / fromYards
            end
        end
        return zoom.clampScale(container, scale), "current"
    end
    local density = zoom.densityScale(toMap)
    if density and density > 0 then
        return zoom.clampScale(container, density), "density"
    end
    if minScale and maxScale then
        return zoom.clampScale(container, (minScale + maxScale) / 2), "middle"
    end
    return zoom.clampScale(container, current or 1), "current"
end

function Lc.note(via, reason, mapID, scale, x, y, kind, from)
    Lc.last = { map = mapID, s = scale, x = x, y = y, kind = kind, from = from, time = Lc.now(),
        reason = reason, via = via }
    if reason == "failed" and via ~= "follow" then
        Lc.say(L.LOCATE_FAILED)
    end
    if reason == "ok" and via == "follow" then
        Lc.followCentered(mapID, x, y, kind, scale)
    elseif reason == "ok" and Lc.followPaused and Lc.following() then
        Lc.followPaused = false
        Lc.followBaseline(mapID, x, y, kind, scale)
        Lc.refreshFollow()
        Lc.followTipRefresh()
    end
    return reason == "ok"
end

function Lc.playerMap()
    if type(C_Map) ~= "table" or type(C_Map.GetBestMapForUnit) ~= "function" then
        return nil
    end
    return Lc.numberOrNil(Lc.pcallValue(C_Map.GetBestMapForUnit, "player"))
end

function Lc.openFor(via)
    if via == "button" then
        return
    end
    Lc.pending = nil
    local opened = type(ns.openWorldMapSafe) == "function"
        and Lc.pcallValue(ns.openWorldMapSafe, Lc.playerMap()) == true
    if not opened then
        Lc.say(L.LOCATE_HIDDEN)
        return
    end
    Lc.pending = { via = via, t = Lc.now() }
end

function Lc.watchPending()
    local pending = Lc.pending
    if type(pending) ~= "table" then
        return
    end
    if Lc.now() - (pending.t or 0) > Lc.PENDING_WINDOW then
        Lc.pending = nil
        return
    end
    if not Lc.visible() then
        return
    end
    Lc.pending = nil
    Lc.locate(pending.via, true)
end

function Lc.watch()
    if Lc.watching or type(ns.onWatchTick) ~= "function" then
        return
    end
    Lc.watching = true
    ns.onWatchTick(Lc.safe(Lc.watchPending))
    ns.onWatchTick(Lc.safe(Lc.followTick))
    if type(ns.onMapShow) == "function" and type(ns.onMapHide) == "function" then
        ns.onMapShow(Lc.safe(Lc.followShow))
        ns.onMapHide(Lc.safe(Lc.followHide))
    end
end

function Lc.followShow()
    Lc.followPaused = false
    Lc.followLast.map = nil
    Lc.followMark()
    if Lc.following() then
        Lc.pending = { via = "follow", t = Lc.now() }
    end
    Lc.refreshFollow()
end

function Lc.followHide()
    Lc.followPaused = false
    local pending = Lc.pending
    if type(pending) == "table" and pending.via == "follow" then
        Lc.pending = nil
    end
    Lc.refreshFollow()
end

function Lc.followDragged()
    local zoom = Lc.zoom()
    local adopt = zoom and zoom.lastAdopt
    return type(adopt) == "table" and adopt ~= Lc.followSeen and adopt.kind == "drag"
end

function Lc.followNear(ax, ay, bx, by)
    local dx, dy = ax - bx, ay - by
    return dx * dx + dy * dy <= Lc.FOLLOW_EPS * Lc.FOLLOW_EPS
end

function Lc.followTick()
    if not Lc.following() or Lc.followPaused or not Lc.visible() then
        return
    end
    if Lc.followDragged() then
        Lc.followPaused = true
        Lc.refreshFollow()
        Lc.followTipRefresh()
        return
    end
    local now = Lc.clock()
    if Lc.followClock and now - Lc.followClock < Lc.FOLLOW_STEP then
        return
    end
    Lc.followClock = now
    if Lc.pending ~= nil or Lc.gamepad() or Lc.inCombat() or Lc.dungeonHidden() then
        return
    end
    local zoom, container = Lc.zoom(), Lc.container()
    if not zoom or not container or zoom.anim ~= nil or zoom.mouseDown(container) then
        return
    end
    local mapID, x, y = Lc.position()
    if not x or Lc.shownMap() ~= mapID or type(zoom.view) ~= "table" or zoom.view.mapID ~= mapID then
        return
    end
    local last = Lc.followLast
    local scale, viewX, viewY = zoom.readView()
    if last.map == mapID and Lc.followNear(x, y, last.x, last.y) then
        if not viewX then
            return
        end
        if not last.vx then
            last.vx, last.vy = viewX, viewY
            return
        end
        if Lc.followNear(viewX, viewY, last.vx, last.vy) then
            return
        end
    end
    if not scale or scale <= 0 then
        scale = Lc.numberOrNil(Lc.call(container, "GetCanvasScale"))
    end
    if Lc.followReset(zoom, container, mapID, scale, viewX, viewY) then
        scale = last.s
    end
    if not scale or scale <= 0 then
        return
    end
    scale = zoom.clampScale(container, scale)
    local method, applied = zoom.locateHere(mapID, scale, x, y)
    if method then
        Lc.followCentered(mapID, x, y, "here", applied or scale)
    end
end

function Lc.followReset(zoom, container, mapID, scale, viewX, viewY)
    local last = Lc.followLast
    if last.map ~= mapID or not last.s or not scale or not viewX or zoom.lastWheel ~= last.wheel
        or type(zoom.isResetShape) ~= "function" then
        return false
    end
    local ok, reset = pcall(zoom.isResetShape, container, last.s, scale, viewX, viewY)
    return ok and reset == true
end

function Lc.followAnchor()
    if not Lc.following() or Lc.followPaused or not Lc.visible() then
        return nil
    end
    local mapID, x, y = Lc.position()
    if not x or Lc.shownMap() ~= mapID then
        return nil
    end
    return x, y
end

function Lc.switchMap(mapID)
    local switch = ns.mapSwitch
    local done
    if type(switch) == "table" and type(switch.switchTo) == "function" then
        local ok, value = pcall(switch.switchTo, mapID)
        done = ok and value == true
        if not ok then
            Lc.remember(value)
        end
        switch.manual = true
    elseif type(WorldMapFrame) == "table" and type(WorldMapFrame.SetMapID) == "function" then
        local ok, err = pcall(WorldMapFrame.SetMapID, WorldMapFrame, mapID)
        done = ok
        if not ok then
            Lc.remember(err)
        end
    end
    return done == true and Lc.shownMap() == mapID
end

function Lc.locate(via, again)
    via = via or "command"
    local quiet = via == "follow"
    if not again then
        if not quiet then
            Lc.clicks = Lc.clicks + 1
        end
        Lc.pending = nil
    end
    if Lc.gamepad() then
        if not quiet then
            Lc.say(L.LOCATE_GAMEPAD)
        end
        return Lc.note(via, "gamepad")
    end
    if Lc.inCombat() then
        if not quiet then
            Lc.say(L.LOCATE_COMBAT)
        end
        return Lc.note(via, "combat")
    end
    if not Lc.visible() then
        if not again and not quiet then
            Lc.openFor(via)
        end
        return Lc.note(via, "hidden")
    end
    local zoom = Lc.zoom()
    local container = Lc.container()
    if not zoom or not container then
        return Lc.note(via, "failed")
    end
    local mapID, x, y = Lc.position()
    if not x then
        if not quiet then
            Lc.say(L.LOCATE_UNKNOWN)
        end
        return Lc.note(via, "unknown", mapID)
    end
    local shown = Lc.shownMap()
    local scale, from = Lc.targetScale(container, shown, mapID)
    if shown == mapID then
        local method, applied = zoom.locateHere(mapID, scale, x, y)
        if not method then
            return Lc.note(via, "failed", mapID, scale, x, y, "here", from)
        end
        return Lc.note(via, "ok", mapID, applied or scale, x, y, "here", from)
    end
    local kind = "switch"
    if zoom.inInstance() then
        kind = "instance"
    else
        zoom.setLocate(mapID, scale, x, y)
    end
    if not Lc.switchMap(mapID) then
        zoom.locateTarget = nil
        return Lc.note(via, "failed", mapID, scale, x, y, kind, from)
    end
    return Lc.note(via, "ok", mapID, scale, x, y, kind, from)
end

function Lc.bindingLocate()
    local ok, err = pcall(Lc.locate, "binding")
    if not ok then
        Lc.remember(err)
    end
end

_G.BetterMaps_Locate = Lc.bindingLocate

function Lc.bindingFollow()
    local ok, err = pcall(Lc.setFollow, not Lc.following(), "binding")
    if not ok then
        Lc.remember(err)
    end
end

_G.BetterMaps_Follow = Lc.bindingFollow

function Lc.bindingTexts()
    local header, name = L.BINDING_HEADER, L.BINDING_LOCATE
    if type(header) == "string" then
        _G.BINDING_HEADER_BETTERMAPS = header
    end
    if type(name) == "string" then
        _G.BINDING_NAME_BETTERMAPS_LOCATE = name
    end
    local follow = L.BINDING_FOLLOW
    if type(follow) == "string" then
        _G.BINDING_NAME_BETTERMAPS_FOLLOW = follow
    end
end

function Lc.setEnabled(value)
    local db = Lc.db()
    if db == Lc.EMPTY then
        return false
    end
    db.locateButton = value and true or false
    Lc.refresh()
    if type(ns.notifySetting) == "function" then
        pcall(ns.notifySetting, "BMAPS_LOCATE")
    end
    return true
end

function Lc.setFollow(value, via)
    local db = Lc.db()
    if db == Lc.EMPTY then
        return false
    end
    local on = value and true or false
    db.locateFollow = on
    Lc.followPaused = false
    Lc.followLast.map = nil
    Lc.followMark()
    if on and Lc.visible() then
        Lc.locate("follow")
    end
    Lc.refreshFollow()
    if type(ns.notifySetting) == "function" then
        pcall(ns.notifySetting, "BMAPS_LOCATEFOLLOW")
    end
    if Lc.FOLLOW_SAY[via] then
        Lc.say(Lc.followStateText())
    end
    return true
end

function Lc.onOff(value)
    if value then
        return L.STATE_ON
    end
    return L.STATE_OFF
end

function Lc.yesNo(value)
    if value then
        return L.STATE_YES
    end
    return L.STATE_NO
end

function Lc.number(value)
    value = Lc.numberOrNil(value)
    if not value then
        return "-"
    end
    return string.format("%.3f", value)
end

function Lc.stateText()
    return string.format(L.LOCATE_STATE, Lc.onOff(Lc.enabled()))
end

function Lc.followStateText()
    return string.format(L.LOCATE_FOLLOW_STATE, Lc.onOff(Lc.following()))
end

function Lc.debugFollow()
    local age = "-"
    if Lc.followCount > 0 then
        age = tostring(math.max(0, math.floor(Lc.now() - (Lc.followLast.time or 0))))
    end
    Lc.say(string.format(L.LOCATE_DBG_FOLLOW, Lc.onOff(Lc.following()), Lc.yesNo(Lc.followPaused),
        tostring(Lc.followCount), age))
end

function Lc.text(keys, value)
    local key = keys[value]
    if key and type(L[key]) == "string" then
        return L[key]
    end
    return "-"
end

function Lc.debugLast()
    local last = Lc.last
    if type(last) ~= "table" then
        Lc.say(L.LOCATE_DBG_NONE)
        return
    end
    local age = tostring(math.max(0, math.floor(Lc.now() - (last.time or 0))))
    Lc.say(string.format(L.LOCATE_DBG_LAST, Lc.text(Lc.VIA_KEYS, last.via), Lc.text(Lc.WHY_KEYS, last.reason),
        age))
    if last.map then
        Lc.say(string.format(L.LOCATE_DBG_TARGET, tostring(last.map), Lc.number(last.s), Lc.number(last.x),
            Lc.number(last.y), Lc.text(Lc.KIND_KEYS, last.kind), Lc.text(Lc.FROM_KEYS, last.from)))
    end
end

function Lc.debugPlayer()
    if Lc.gamepad() then
        Lc.say(L.LOCATE_DBG_GAMEPAD)
        return
    end
    local mapID, x, y = Lc.position()
    if x then
        Lc.say(string.format(L.LOCATE_DBG_PLAYER, tostring(mapID), Lc.number(x), Lc.number(y)))
    else
        Lc.say(string.format(L.LOCATE_DBG_PLAYER_NONE, tostring(mapID or "-")))
    end
end

function Lc.debug()
    local button = Lc.button
    local shown = button and Lc.call(button, "IsShown") == true
    Lc.say(string.format(L.LOCATE_DBG_STATE, Lc.onOff(Lc.enabled()), Lc.yesNo(button ~= nil), Lc.yesNo(shown),
        Lc.yesNo(Lc.dungeonHidden()), tostring(Lc.clicks)))
    Lc.debugFollow()
    Lc.debugLast()
    Lc.say(string.format(L.LOCATE_DBG_PENDING, Lc.yesNo(type(Lc.pending) == "table")))
    Lc.debugPlayer()
    local zoom = Lc.zoom()
    if zoom and type(zoom.debugResets) == "function" then
        pcall(zoom.debugResets)
    end
    Lc.say(string.format(L.LOCATE_DBG_ERROR, Lc.lastError or "-"))
end

function Lc.command(args)
    if type(args) ~= "table" then
        args = {}
    end
    local value = args[1]
    if value == nil then
        Lc.locate("command")
        return
    end
    if type(value) ~= "string" or Lc.isSecret(value) then
        Lc.say(L.LOCATE_INVALID)
        return
    end
    value = string.lower(value)
    if value == "debug" then
        Lc.debug()
        return
    end
    if Lc.FOLLOW_WORDS[value] then
        Lc.followCommand(args[2])
        return
    end
    if Lc.TOGGLE[value] then
        Lc.setEnabled(not Lc.enabled())
    elseif Lc.ON[value] or Lc.OFF[value] then
        Lc.setEnabled(Lc.ON[value] == true)
    else
        Lc.say(L.LOCATE_INVALID)
        return
    end
    Lc.say(Lc.stateText())
end

function Lc.followCommand(value)
    if value == nil then
        Lc.say(Lc.followStateText())
        return
    end
    if type(value) ~= "string" or Lc.isSecret(value) then
        Lc.say(L.LOCATE_INVALID)
        return
    end
    value = string.lower(value)
    if Lc.TOGGLE[value] then
        Lc.setFollow(not Lc.following(), "command")
    elseif Lc.ON[value] or Lc.OFF[value] then
        Lc.setFollow(Lc.ON[value] == true, "command")
    else
        Lc.say(L.LOCATE_INVALID)
    end
end

function Lc.trySetup()
    local ok, err = pcall(Lc.watch)
    if not ok then
        Lc.remember(err)
    end
    ok, err = pcall(Lc.ensureButton)
    if not ok then
        Lc.remember(err)
    end
    ok, err = pcall(Lc.ensureFollowButton)
    if not ok then
        Lc.remember(err)
    end
    ok, err = pcall(Lc.refresh)
    if not ok then
        Lc.remember(err)
    end
    ok, err = pcall(Lc.bindingTexts)
    if not ok then
        Lc.remember(err)
    end
end

function Lc.onEvent(event, ...)
    if Lc.isSecret(event) or type(event) ~= "string" then
        return
    end
    if event == "ADDON_LOADED" then
        local name = ...
        if Lc.isSecret(name) or name ~= "Blizzard_WorldMap" then
            return
        end
    end
    Lc.trySetup()
end

Lc.trySetup()

pcall(function()
    local events = CreateFrame("Frame")
    events:SetScript("OnEvent", function(_, event, ...)
        local ok, err = pcall(Lc.onEvent, event, ...)
        if not ok then
            Lc.remember(err)
        end
    end)
    for _, name in ipairs({ "ADDON_LOADED", "PLAYER_LOGIN", "PLAYER_ENTERING_WORLD" }) do
        pcall(events.RegisterEvent, events, name)
    end
    Lc.eventFrame = events
end)
