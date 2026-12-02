local ADDON, ns = ...
local L = ns.L

local R = {}
ns.mapRoute = R

local sqrt, floor, abs = math.sqrt, math.floor, math.abs

R.POLL = 1
R.REPLAN_MOVE = 25
R.REPLAN_GAPS = { 5, 10, 20, 40, 60 }
R.REPLAN_CALM = 15
R.BUDGET_FRONT = 3
R.BUDGET_BACK = 1
R.AUTO_REASONS = { offpath = true, moved = true }
R.BACK_REASONS = { resume = true, offpath = true, moved = true }
R.OFF_PATH = 15
R.ARRIVED = 8
R.WINDOW = 30
R.SAME_TARGET = 1
R.MAP_SIZE = 7
R.MAP_GAP = 13
R.MINI_SIZE = 5
R.MINI_GAP = 10
R.MINI_TICK = 0.05
R.MAX_DOTS = 1500
R.MINI_MAX = 400
R.SIZE_MIN = 50
R.SIZE_MAX = 200
R.SIZE_DEFAULT = 100
R.LINE_FACTOR = 0.7
R.LEVEL = 1800
R.MINI_LEVEL = 4
R.SCALE_EPS = 0.01
R.MOVE_EPS = 1
R.MOVE_DELAY = 0.1
R.COLOR = { 1, 0.18, 0.18, 0.9 }
R.LINE_COLOR = { 0.8, 0.1, 0.1, 0.5 }
R.TEXTURE = "Interface\\AddOns\\" .. ADDON .. "\\Textures\\routedot"
R.EMPTY = {}
R.EVENTS = { "PLAYER_ENTERING_WORLD", "USER_WAYPOINT_UPDATED", "SUPER_TRACKING_CHANGED" }
R.ON_WORDS = { an = true, on = true, ein = true }
R.OFF_WORDS = { aus = true, off = true }
R.TOGGLE_WORDS = { umschalten = true, toggle = true }
R.MINIMAP_WORDS = { minimap = true, minikarte = true }
R.SIZE_WORDS = { groesse = true, ["größe"] = true, size = true }
R.REPLAN_WORDS = { neu = true, replan = true }
R.SOURCE_KEYS = { waypoint = "ROUTE_SRC_WAYPOINT", game = "ROUTE_SRC_GAME", quest = "ROUTE_SRC_QUEST",
    tracked = "ROUTE_SRC_TRACKED" }
R.WHY_KEYS = { nodata = "ROUTE_WHY_NODATA", nopath = "ROUTE_WHY_NOPATH", limit = "ROUTE_WHY_LIMIT",
    start = "ROUTE_WHY_START", goal = "ROUTE_WHY_GOAL", calc = "ROUTE_WHY_CALC" }
R.STATE_KEYS = { off = "ROUTE_STATE_OFF", none = "ROUTE_STATE_NONE", nopos = "ROUTE_STATE_NOPOS",
    other = "ROUTE_STATE_OTHER", arrived = "ROUTE_STATE_ARRIVED", path = "ROUTE_STATE_PATH",
    line = "ROUTE_STATE_LINE" }

R.lastError = nil
R.target = nil
R.player = nil
R.job = nil
R.requesting = false
R.path = nil
R.pathInst = nil
R.pathId = 0
R.fallback = nil
R.start = nil
R.seg = 1
R.offDist = nil
R.offPath = false
R.state = "none"
R.version = 0
R.plans = 0
R.planReason = nil
R.nextReason = nil
R.replanStage = 1
R.planEndAt = nil
R.calmSince = nil
R.driver = nil
R.pollAt = 0
R.frame = nil
R.pool = {}
R.mapUsed = 0
R.mapStamp = nil
R.mapCache = nil
R.mapReadAt = nil
R.mini = nil
R.miniPool = {}
R.miniUsed = 0
R.miniAt = 0
R.sx = {}
R.sy = {}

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

function R.pcallValue(fn, ...)
    if type(fn) ~= "function" then
        return nil
    end
    local ok, value = pcall(fn, ...)
    if ok then
        return value
    end
    return nil
end

function R.call(object, method, ...)
    if type(object) ~= "table" or type(object[method]) ~= "function" then
        return nil
    end
    return R.pcallValue(object[method], object, ...)
end

function R.try(object, method, ...)
    if type(object) ~= "table" or type(object[method]) ~= "function" then
        return false
    end
    return (pcall(object[method], object, ...))
end

function R.say(text)
    if type(ns.say) == "function" then
        ns.say(text)
    elseif type(print) == "function" then
        print(text)
    end
end

function R.remember(err)
    if R.lastError == nil then
        R.lastError = tostring(err)
    end
    if type(ns.errorLog) == "table" and type(ns.errorLog.module) == "function" then
        pcall(ns.errorLog.module, "MapRoute", err)
    end
end

function R.safe(fn)
    return function(...)
        local ok, err = pcall(fn, ...)
        if not ok then
            R.remember(err)
        end
    end
end

function R.db()
    if type(ns.getDB) == "function" then
        local db = R.pcallValue(ns.getDB)
        if type(db) == "table" then
            return db
        end
    end
    return R.EMPTY
end

function R.wp()
    if type(ns.waypoints) == "table" then
        return ns.waypoints
    end
    return nil
end

function R.walk()
    if type(ns.mapWalk) == "table" then
        return ns.mapWalk
    end
    return nil
end

function R.now()
    return R.numberOrNil(R.pcallValue(GetTime)) or 0
end

function R.enabled()
    return R.db().routeDots ~= false
end

function R.minimapEnabled()
    return R.db().routeMinimap ~= false
end

function R.normalizeSize(value)
    if R.isSecret(value) then
        return nil
    end
    local number = tonumber(value)
    if not number or number ~= number then
        return nil
    end
    number = floor(number + 0.5)
    if number < R.SIZE_MIN or number > R.SIZE_MAX then
        return nil
    end
    return number
end

function R.sizePercent()
    return R.normalizeSize(R.db().routeSize) or R.SIZE_DEFAULT
end

function R.factor()
    return R.sizePercent() / 100
end

function R.distance(ax, ay, bx, by)
    local dx, dy = bx - ax, by - ay
    return sqrt(dx * dx + dy * dy)
end

function R.segmentDistance(px, py, ax, ay, bx, by)
    local dx, dy = bx - ax, by - ay
    local len2 = dx * dx + dy * dy
    local t = 0
    if len2 > 0 then
        t = ((px - ax) * dx + (py - ay) * dy) / len2
        if t < 0 then
            t = 0
        elseif t > 1 then
            t = 1
        end
    end
    return R.distance(px, py, ax + dx * t, ay + dy * t)
end

function R.lengthOf(list, first)
    local total = 0
    for index = (first or 1) * 2 - 1, #list - 3, 2 do
        total = total + R.distance(list[index], list[index + 1], list[index + 2], list[index + 3])
    end
    return total
end

function R.readPlayer()
    local W = R.wp()
    if not W or type(W.playerWorld) ~= "function" then
        return nil
    end
    local ok, inst, x, y, mapID = pcall(W.playerWorld)
    if not ok then
        return nil
    end
    inst, x, y = R.numberOrNil(inst), R.numberOrNil(x), R.numberOrNil(y)
    if not inst or not x or not y then
        return nil
    end
    return { i = inst, x = x, y = y, map = R.numberOrNil(mapID) }
end

function R.makeTarget(source, inst, x, y, extra)
    inst, x, y = R.numberOrNil(inst), R.numberOrNil(x), R.numberOrNil(y)
    if not inst or not x or not y then
        return nil
    end
    local target = { source = source, i = inst, x = x, y = y }
    if type(extra) == "table" then
        for key, value in pairs(extra) do
            target[key] = value
        end
    end
    return target
end

function R.targetFromWaypoint()
    local W = R.wp()
    if not W or type(W.get) ~= "function" then
        return nil
    end
    local point = R.pcallValue(W.get)
    if type(point) ~= "table" or R.isSecretTable(point) then
        return nil
    end
    return R.makeTarget("waypoint", point.i, point.x, point.y)
end

function R.targetFromGame()
    local W = R.wp()
    if not W or type(W.gameWaypoint) ~= "function" then
        return nil
    end
    local point = R.pcallValue(W.gameWaypoint)
    if type(point) ~= "table" or R.isSecretTable(point) then
        return nil
    end
    return R.makeTarget("game", point.i, point.x, point.y, { mapID = R.numberOrNil(point.mapID),
        mx = R.numberOrNil(point.mx), my = R.numberOrNil(point.my) })
end

function R.worldOf(mapID, x, y)
    local W = R.wp()
    if not W or type(W.worldPos) ~= "function" or not mapID or not x or not y then
        return nil
    end
    local ok, inst, wx, wy = pcall(W.worldPos, mapID, x, y)
    if not ok then
        return nil
    end
    return R.numberOrNil(inst), R.numberOrNil(wx), R.numberOrNil(wy)
end

function R.targetFromQuest()
    local finder = ns.questFinder
    if type(finder) ~= "table" or type(finder.target) ~= "function" then
        return nil
    end
    local target = R.pcallValue(finder.target)
    if type(target) ~= "table" or R.isSecretTable(target) then
        return nil
    end
    local mapID, x, y = R.numberOrNil(target.map), R.numberOrNil(target.x), R.numberOrNil(target.y)
    if not mapID or not x or not y then
        return nil
    end
    local inst, wx, wy = R.worldOf(mapID, x, y)
    return R.makeTarget("quest", inst, wx, wy, { mapID = mapID, mx = x, my = y,
        questID = R.numberOrNil(target.questID) })
end

function R.trackedOnMap(questID, mapID)
    if type(C_QuestLog) ~= "table" or not mapID then
        return nil
    end
    if type(C_QuestLog.GetNextWaypointForMap) == "function" then
        local ok, x, y = pcall(C_QuestLog.GetNextWaypointForMap, questID, mapID)
        x, y = R.numberOrNil(x), R.numberOrNil(y)
        if ok and x and y then
            return x, y
        end
    end
    if type(C_QuestLog.GetQuestsOnMap) == "function" then
        local list = R.pcallValue(C_QuestLog.GetQuestsOnMap, mapID)
        if type(list) == "table" and not R.isSecretTable(list) then
            for index = 1, #list do
                local info = list[index]
                if type(info) == "table" and not R.isSecretTable(info)
                    and R.numberOrNil(info.questID) == questID then
                    local x, y = R.numberOrNil(info.x), R.numberOrNil(info.y)
                    if x and y then
                        return x, y
                    end
                end
            end
        end
    end
    return nil
end

function R.targetFromTracked(playerMap)
    if type(C_SuperTrack) ~= "table" or type(C_SuperTrack.GetSuperTrackedQuestID) ~= "function" then
        return nil
    end
    local questID = R.numberOrNil(R.pcallValue(C_SuperTrack.GetSuperTrackedQuestID))
    if not questID or questID <= 0 then
        return nil
    end
    local x, y = R.trackedOnMap(questID, playerMap)
    if not x then
        return nil
    end
    local inst, wx, wy = R.worldOf(playerMap, x, y)
    return R.makeTarget("tracked", inst, wx, wy, { mapID = playerMap, mx = x, my = y, questID = questID })
end

function R.findTarget(playerMap)
    return R.targetFromWaypoint() or R.targetFromGame() or R.targetFromQuest() or R.targetFromTracked(playerMap)
end

function R.sameTarget(a, b)
    if not a or not b or a.i ~= b.i then
        return false
    end
    return abs(a.x - b.x) <= R.SAME_TARGET and abs(a.y - b.y) <= R.SAME_TARGET
end

function R.bump()
    R.version = R.version + 1
    R.mapStamp = nil
end

function R.drop()
    local changed = R.job ~= nil or R.path ~= nil or R.fallback ~= nil
    local Wk = R.walk()
    if R.job and not R.job.done and Wk and type(Wk.cancel) == "function" then
        pcall(Wk.cancel, R.job)
    end
    R.job, R.path, R.pathInst, R.fallback, R.start = nil, nil, nil, nil, nil
    R.seg, R.offDist, R.offPath = 1, nil, false
    R.mapCache = nil
    if changed then
        R.bump()
    end
end

function R.onJob(job)
    if type(job) ~= "table" or job.cancelled then
        return
    end
    if not R.requesting and job ~= R.job then
        return
    end
    local path = job.path
    if type(path) == "table" and #path >= 4 and not job.fallback then
        R.path = path
        R.fallback = nil
    else
        R.path = nil
        R.fallback = job.fallback or "nopath"
    end
    R.pathId = R.pathId + 1
    R.planEndAt = R.now()
    R.seg = 1
    R.mapCache = nil
    if R.path and R.player then
        R.track(R.player.x, R.player.y)
    end
    if R.target and R.state ~= "off" then
        R.state = R.path and "path" or "line"
    end
    R.bump()
end
R.onJobSafe = R.safe(R.onJob)

function R.plan(reason)
    local target, player = R.target, R.player
    if not target or not player then
        return false
    end
    R.drop()
    R.start = { x = player.x, y = player.y }
    R.pathInst = player.i
    R.plans = R.plans + 1
    R.planReason = reason
    R.planEndAt = R.now()
    R.calmSince = nil
    if R.AUTO_REASONS[reason] then
        R.replanStage = math.min(R.replanStage + 1, #R.REPLAN_GAPS)
    end
    R.bump()
    local Wk = R.walk()
    if not Wk or type(Wk.request) ~= "function" then
        R.fallback = "nodata"
        return true
    end
    local budget = R.BACK_REASONS[reason] and R.BUDGET_BACK or R.BUDGET_FRONT
    R.requesting = true
    local ok, job = pcall(Wk.request, player.i, player.x, player.y, target.x, target.y, R.onJobSafe, budget)
    R.requesting = false
    if not ok then
        R.remember(job)
        R.fallback = "nopath"
        return true
    end
    if type(job) == "table" then
        R.job = job
    end
    return true
end

function R.track(px, py)
    local path = R.path
    if not path then
        return
    end
    local count = floor(#path / 2)
    local first = math.max(1, R.seg - 1)
    local last = math.min(count - 1, R.seg + R.WINDOW)
    local best, bestDistance = nil, nil
    for index = first, last do
        local d = R.segmentDistance(px, py, path[2 * index - 1], path[2 * index], path[2 * index + 1],
            path[2 * index + 2])
        if not bestDistance or d < bestDistance - 1e-6 then
            best, bestDistance = index, d
        end
    end
    if not best then
        return
    end
    if best ~= R.seg then
        R.seg = best
        R.bump()
    end
    R.offDist = bestDistance
    R.offPath = bestDistance > R.OFF_PATH
end

function R.release()
    local Wk = R.walk()
    if Wk and type(Wk.releaseWork) == "function" then
        R.pcallValue(Wk.releaseWork)
    end
end

function R.replanGap()
    return R.REPLAN_GAPS[R.replanStage] or R.REPLAN_GAPS[#R.REPLAN_GAPS]
end

function R.replanAt()
    if not R.planEndAt then
        return nil
    end
    return R.planEndAt + R.replanGap()
end

function R.mayReplan(now)
    local at = R.replanAt()
    return at == nil or now >= at
end

function R.watchCalm(now)
    if R.offPath then
        R.calmSince = nil
    elseif not R.calmSince then
        R.calmSince = now
    elseif now - R.calmSince >= R.REPLAN_CALM then
        R.replanStage = 1
    end
end

function R.poll(force)
    if not R.enabled() then
        R.drop()
        R.target = nil
        R.state = "off"
        R.release()
        R.syncMinimap()
        R.mapHide()
        return
    end
    local player = R.readPlayer()
    R.player = player
    local target = R.findTarget(player and player.map)
    local before = R.state
    if not target then
        R.drop()
        R.target = nil
        R.state = "none"
        R.release()
    elseif not player then
        R.drop()
        R.target = target
        R.state = "nopos"
    elseif target.i ~= player.i then
        R.drop()
        R.target = target
        R.state = "other"
        R.release()
    elseif R.distance(player.x, player.y, target.x, target.y) <= R.ARRIVED then
        R.drop()
        R.target = target
        R.state = "arrived"
        R.release()
    else
        local same = R.sameTarget(target, R.target)
        R.target = target
        if force or not same then
            R.replanStage = 1
        end
        if force or not same or (not R.job and not R.path and not R.fallback) then
            local reason = R.nextReason or (force and "manual") or (same and "resume") or "target"
            R.nextReason = nil
            R.plan(reason)
        elseif not (R.job and not R.job.done) then
            local now = R.now()
            if R.path then
                R.track(player.x, player.y)
                R.watchCalm(now)
                if R.offPath and R.mayReplan(now) then
                    R.plan("offpath")
                end
            elseif R.fallback and R.fallback ~= "nodata" and R.start and R.mayReplan(now)
                and R.distance(player.x, player.y, R.start.x, R.start.y) > R.REPLAN_MOVE then
                R.plan("moved")
            end
        end
        R.state = R.path and "path" or "line"
    end
    if before ~= R.state then
        R.bump()
    end
    R.syncMinimap()
end

function R.active()
    return R.state == "path" or R.state == "line"
end

function R.fillWorld(player)
    local sx, sy = R.sx, R.sy
    sx[1], sy[1] = player.x, player.y
    local n = 1
    if R.state == "path" and R.path then
        local path = R.path
        for index = R.seg + 1, floor(#path / 2) do
            n = n + 1
            sx[n], sy[n] = path[2 * index - 1], path[2 * index]
        end
    elseif R.target then
        n = 2
        sx[2], sy[2] = R.target.x, R.target.y
    end
    return n
end

function R.dots(n, gap, gapCap, placeCap, emit, skip)
    local sx, sy = R.sx, R.sy
    local total = 0
    for k = 1, n - 1 do
        total = total + R.distance(sx[k], sy[k], sx[k + 1], sy[k + 1])
    end
    if total <= 0 or not gap or gap <= 0 then
        return 0
    end
    if gapCap and total / gap > gapCap then
        gap = total / gapCap
    end
    local limit = total - gap * 0.5
    local placed = 0
    local fromEnd = 0
    local mark = gap
    for k = n - 1, 1, -1 do
        local ax, ay, bx, by = sx[k], sy[k], sx[k + 1], sy[k + 1]
        local len = R.distance(ax, ay, bx, by)
        local segEnd = fromEnd + len
        if len > 0 then
            if skip and skip(k) then
                if mark <= segEnd then
                    mark = mark + (floor((segEnd - mark) / gap) + 1) * gap
                end
            else
                while mark <= segEnd and mark <= limit do
                    local t = (mark - fromEnd) / len
                    if emit(bx + (ax - bx) * t, by + (ay - by) * t) then
                        placed = placed + 1
                        if placeCap and placed >= placeCap then
                            return placed
                        end
                    end
                    mark = mark + gap
                end
            end
        end
        if mark > limit then
            break
        end
        fromEnd = segEnd
    end
    return placed
end

function R.newTexture(frame)
    local texture = frame:CreateTexture(nil, "OVERLAY")
    local ok, loaded = pcall(texture.SetTexture, texture, R.TEXTURE)
    if not ok or loaded == false then
        R.try(texture, "SetColorTexture", 1, 1, 1, 1)
    end
    texture:Hide()
    return texture
end

function R.paint(texture, size, color)
    texture:SetSize(size, size)
    texture:SetVertexColor(color[1], color[2], color[3], color[4])
    texture:Show()
end

function R.mapShown()
    local frame = rawget(_G, "WorldMapFrame")
    if type(frame) ~= "table" or R.isSecretTable(frame) or type(frame.IsShown) ~= "function" then
        return false
    end
    local ok, shown = pcall(frame.IsShown, frame)
    return ok and not R.isSecret(shown) and shown == true
end

function R.mapQuiet()
    return type(ns.mapQuiet) == "function" and ns.mapQuiet("route") == true
end

function R.suppressed()
    return type(ns.overlaysSuppressed) == "function" and ns.overlaysSuppressed() == true
end

function R.canvas()
    local frame = rawget(_G, "WorldMapFrame")
    if type(frame) ~= "table" then
        return nil
    end
    local canvas = R.call(frame, "GetCanvas")
    if type(canvas) ~= "table" then
        local container = frame.ScrollContainer
        if type(container) == "table" then
            canvas = container.Child
        end
    end
    if type(canvas) ~= "table" or type(canvas.GetWidth) ~= "function" or type(canvas.GetScale) ~= "function" then
        return nil
    end
    return canvas
end

function R.mapID()
    return R.numberOrNil(R.call(rawget(_G, "WorldMapFrame"), "GetMapID"))
end

function R.mapInstance(mapID)
    local W = R.wp()
    if not W or type(W.mapInstance) ~= "function" then
        return nil
    end
    return R.numberOrNil(R.pcallValue(W.mapInstance, mapID))
end

function R.mapPoint(inst, x, y, mapID)
    local W = R.wp()
    if not W or type(W.mapPos) ~= "function" then
        return nil
    end
    local ok, _, u, v = pcall(W.mapPos, inst, x, y, mapID)
    u, v = R.numberOrNil(u), R.numberOrNil(v)
    if not ok or not u or not v then
        return nil
    end
    return u, v
end

function R.ensureFrame(canvas)
    local frame = R.frame
    if not frame then
        frame = CreateFrame("Frame", "BetterMapsRoute", canvas)
        frame:SetAllPoints(canvas)
        frame:EnableMouse(false)
        R.frame = frame
    elseif R.call(frame, "GetParent") ~= canvas then
        R.try(frame, "SetParent", canvas)
        R.try(frame, "ClearAllPoints")
        R.try(frame, "SetAllPoints", canvas)
    end
    return frame
end

function R.mapHide()
    for index = 1, R.mapUsed do
        local texture = R.pool[index]
        if texture then
            texture:Hide()
        end
    end
    R.mapUsed = 0
    R.mapStamp = nil
end

function R.projected(mapID)
    local cache = R.mapCache
    if cache and cache.mapID == mapID and cache.pathId == R.pathId then
        return cache.list
    end
    local path, inst = R.path, R.pathInst
    if not path or not inst then
        return nil
    end
    local list = {}
    for index = 1, #path - 1, 2 do
        local u, v = R.mapPoint(inst, path[index], path[index + 1], mapID)
        if not u then
            return nil
        end
        list[index], list[index + 1] = u, v
    end
    R.mapCache = { mapID = mapID, pathId = R.pathId, list = list }
    return list
end

function R.fillMap(player, mapID, width, height)
    local sx, sy = R.sx, R.sy
    local u, v = R.mapPoint(player.i, player.x, player.y, mapID)
    if not u then
        return 0
    end
    sx[1], sy[1] = u * width, v * height
    local n = 1
    if R.state == "path" and R.path then
        local list = R.projected(mapID)
        if not list then
            return 0
        end
        for index = R.seg + 1, floor(#R.path / 2) do
            n = n + 1
            sx[n], sy[n] = list[2 * index - 1] * width, list[2 * index] * height
        end
    elseif R.target then
        local tu, tv = R.mapPoint(player.i, R.target.x, R.target.y, mapID)
        if not tu then
            return 0
        end
        n = 2
        sx[2], sy[2] = tu * width, tv * height
    end
    return n
end

function R.mapDraw(canvas, mapID, scale, width, height)
    local player = R.player
    local frame = R.ensureFrame(canvas)
    if type(ns.mapLayerPin) == "function" then
        pcall(ns.mapLayerPin, frame, canvas, R.LEVEL)
    end
    R.try(frame, "Show")
    local n = R.fillMap(player, mapID, width, height)
    local line = R.state ~= "path"
    local factor = R.factor()
    local size = R.MAP_SIZE * factor / scale
    local gap = R.MAP_GAP * factor / scale
    if line then
        size = size * R.LINE_FACTOR
    end
    local color = line and R.LINE_COLOR or R.COLOR
    local used = 0
    if n >= 2 then
        R.dots(n, gap, R.MAX_DOTS, R.MAX_DOTS, function(x, y)
            if x < 0 or x > width or y < 0 or y > height then
                return false
            end
            used = used + 1
            local texture = R.pool[used]
            if not texture then
                texture = R.newTexture(frame)
                R.pool[used] = texture
            end
            texture:ClearAllPoints()
            texture:SetPoint("CENTER", canvas, "TOPLEFT", x, -y)
            R.paint(texture, size, color)
            return true
        end)
    end
    for index = used + 1, R.mapUsed do
        local texture = R.pool[index]
        if texture then
            texture:Hide()
        end
    end
    R.mapUsed = used
    R.mapStamp = { mapID = mapID, scale = scale, width = width, height = height, version = R.version,
        px = player.x, py = player.y, factor = factor }
end

function R.refreshPlayer()
    local now = R.now()
    if R.mapReadAt and now - R.mapReadAt < R.MOVE_DELAY and now >= R.mapReadAt then
        return
    end
    R.mapReadAt = now
    local player = R.readPlayer()
    if player and R.player and player.i == R.player.i then
        R.player = player
        if R.path then
            R.track(player.x, player.y)
        end
    end
end

function R.mapTick()
    if not R.mapShown() or R.mapQuiet() or not R.enabled() or R.suppressed() then
        if R.mapUsed > 0 then
            R.mapHide()
        end
        return
    end
    if not R.active() or not R.player then
        if R.mapUsed > 0 then
            R.mapHide()
        end
        return
    end
    R.refreshPlayer()
    local canvas = R.canvas()
    local mapID = R.mapID()
    if not canvas or not mapID or R.mapInstance(mapID) ~= R.player.i then
        if R.mapUsed > 0 then
            R.mapHide()
        end
        return
    end
    local scale = R.numberOrNil(R.call(canvas, "GetScale")) or 1
    if scale <= 0 then
        scale = 1
    end
    local width = R.numberOrNil(R.call(canvas, "GetWidth"))
    local height = R.numberOrNil(R.call(canvas, "GetHeight"))
    if not width or not height or width <= 0 or height <= 0 then
        if R.mapUsed > 0 then
            R.mapHide()
        end
        return
    end
    local stamp, player = R.mapStamp, R.player
    if stamp and stamp.mapID == mapID and stamp.width == width and stamp.height == height
        and stamp.version == R.version and stamp.factor == R.factor()
        and abs(scale - stamp.scale) <= stamp.scale * R.SCALE_EPS
        and abs(player.x - stamp.px) < R.MOVE_EPS and abs(player.y - stamp.py) < R.MOVE_EPS then
        return
    end
    R.mapDraw(canvas, mapID, scale, width, height)
end
R.mapTickSafe = R.safe(R.mapTick)

function R.ensureMini()
    if R.mini then
        return R.mini
    end
    if type(Minimap) ~= "table" or type(CreateFrame) ~= "function" then
        return nil
    end
    local frame = CreateFrame("Frame", "BetterMapsRouteMinimap", Minimap)
    frame:SetAllPoints(Minimap)
    frame:EnableMouse(false)
    local level = R.numberOrNil(R.call(Minimap, "GetFrameLevel")) or 1
    R.try(frame, "SetFrameLevel", level + R.MINI_LEVEL)
    frame:SetScript("OnUpdate", R.safe(R.miniUpdate))
    frame:Hide()
    R.mini = frame
    return frame
end

function R.miniWanted()
    return R.enabled() and R.minimapEnabled() and R.active()
end

function R.miniHide()
    for index = 1, R.miniUsed do
        local texture = R.miniPool[index]
        if texture then
            texture:Hide()
        end
    end
    R.miniUsed = 0
end

function R.syncMinimap()
    if R.miniWanted() then
        local frame = R.ensureMini()
        if frame then
            if not R.call(frame, "IsShown") then
                R.miniAt = R.MINI_TICK
            end
            frame:Show()
        end
    elseif R.mini then
        R.mini:Hide()
        R.miniHide()
    end
end

function R.miniUpdate(_, elapsed)
    R.miniAt = R.miniAt + (R.numberOrNil(elapsed) or 0)
    if R.miniAt < R.MINI_TICK then
        return
    end
    R.miniAt = 0
    R.miniDraw()
end

function R.miniDraw()
    local W = R.wp()
    local player = R.readPlayer()
    if not W or not player or not R.player or player.i ~= R.player.i or not R.miniWanted()
        or type(W.minimapOffset) ~= "function" then
        R.miniHide()
        return
    end
    R.player = player
    if R.path then
        R.track(player.x, player.y)
    end
    local radius = R.numberOrNil(R.pcallValue(W.minimapRadius))
    local width = R.numberOrNil(R.call(Minimap, "GetWidth"))
    if not radius or radius <= 0 or not width or width <= 0 then
        R.miniHide()
        return
    end
    local half = width / 2
    local factor = R.factor()
    local line = R.state ~= "path"
    local gap = R.MINI_GAP * factor * radius / half
    local size = R.MINI_SIZE * factor
    if line then
        size = size * R.LINE_FACTOR
    end
    local color = line and R.LINE_COLOR or R.COLOR
    local n = R.fillWorld(player)
    local facing = R.numberOrNil(R.pcallValue(W.facing))
    local reach = radius + gap
    local sx, sy = R.sx, R.sy
    local px, py = player.x, player.y
    local used = 0
    if n >= 2 then
        R.dots(n, gap, nil, R.MINI_MAX, function(x, y)
            local ok, ox, oy, edge = pcall(W.minimapOffset, x - px, y - py, facing)
            ox, oy = R.numberOrNil(ox), R.numberOrNil(oy)
            if not ok or not ox or not oy or edge then
                return false
            end
            used = used + 1
            local texture = R.miniPool[used]
            if not texture then
                texture = R.newTexture(R.mini)
                R.miniPool[used] = texture
            end
            texture:ClearAllPoints()
            texture:SetPoint("CENTER", Minimap, "CENTER", ox, oy)
            R.paint(texture, size, color)
            return true
        end, function(k)
            return R.segmentDistance(px, py, sx[k], sy[k], sx[k + 1], sy[k + 1]) > reach
        end)
    end
    for index = used + 1, R.miniUsed do
        local texture = R.miniPool[index]
        if texture then
            texture:Hide()
        end
    end
    R.miniUsed = used
end

function R.ensureDriver()
    if R.driver or type(CreateFrame) ~= "function" or type(UIParent) ~= "table" then
        return R.driver
    end
    local frame = CreateFrame("Frame", nil, UIParent)
    frame:SetScript("OnUpdate", R.safe(R.driverUpdate))
    frame:SetScript("OnEvent", R.safe(R.onEvent))
    for index = 1, #R.EVENTS do
        pcall(frame.RegisterEvent, frame, R.EVENTS[index])
    end
    R.driver = frame
    if type(ns.onIdleStep) == "function" then
        ns.onIdleStep(R.safe(R.idleStep))
    end
    return frame
end

function R.syncDriver()
    local frame = R.ensureDriver()
    if not frame then
        return
    end
    if R.enabled() and R.busy() then
        frame:Show()
    else
        frame:Hide()
    end
end

function R.busy()
    return R.active() or (R.job ~= nil and not R.job.done)
end

function R.driverUpdate(_, elapsed)
    R.pollAt = R.pollAt + (R.numberOrNil(elapsed) or 0)
    if R.pollAt >= R.POLL then
        R.pollAt = 0
        R.poll()
        R.syncDriver()
    end
end

function R.idleStep(elapsed)
    local frame = R.driver
    if not frame or R.call(frame, "IsShown") or not R.enabled() then
        return
    end
    R.driverUpdate(nil, elapsed)
end

function R.onEvent(_, event)
    if event == "PLAYER_ENTERING_WORLD" then
        R.drop()
        R.nextReason = "loading"
    end
    R.pollAt = R.POLL
    local frame = R.driver
    if frame and R.enabled() then
        frame:Show()
    end
end

function R.settingsChanged()
    R.syncDriver()
    R.bump()
    R.poll()
    R.syncMinimap()
end

function R.setEnabled(value)
    local db = R.db()
    if db ~= R.EMPTY then
        db.routeDots = value and true or false
    end
    R.settingsChanged()
end

function R.setMinimap(value)
    local db = R.db()
    if db ~= R.EMPTY then
        db.routeMinimap = value and true or false
    end
    R.settingsChanged()
end

function R.setSize(value)
    local size = R.normalizeSize(value)
    if not size then
        return false
    end
    local db = R.db()
    if db ~= R.EMPTY then
        db.routeSize = size
    end
    R.settingsChanged()
    return true
end

function R.replan()
    R.drop()
    R.nextReason = "manual"
    R.poll(true)
end

function R.onOff(value)
    return value and L.STATE_ON or L.STATE_OFF
end

function R.stateText()
    return string.format(L.ROUTE_STATE, R.onOff(R.enabled()), R.onOff(R.minimapEnabled()), R.sizePercent())
end

function R.invalid()
    R.say(L.ROUTE_INVALID)
end

function R.word(value)
    if type(value) ~= "string" or R.isSecret(value) then
        return nil
    end
    return string.lower(value)
end

function R.command(args)
    if type(args) ~= "table" then
        args = {}
    end
    local word = R.word(args[1])
    if word == nil then
        R.say(R.stateText())
        return
    end
    if word == "debug" then
        R.debug()
        return
    end
    if R.REPLAN_WORDS[word] then
        R.replan()
        R.say(R.active() and L.ROUTE_REPLAN_DONE or R.stateName())
        return
    end
    if R.ON_WORDS[word] then
        R.setEnabled(true)
    elseif R.OFF_WORDS[word] then
        R.setEnabled(false)
    elseif R.TOGGLE_WORDS[word] then
        R.setEnabled(not R.enabled())
    elseif R.MINIMAP_WORDS[word] then
        local value = R.word(args[2])
        if value == nil or R.TOGGLE_WORDS[value] then
            R.setMinimap(not R.minimapEnabled())
        elseif R.ON_WORDS[value] then
            R.setMinimap(true)
        elseif R.OFF_WORDS[value] then
            R.setMinimap(false)
        else
            R.invalid()
            return
        end
    elseif R.SIZE_WORDS[word] then
        local value = R.word(args[2])
        local number = value and tonumber((string.gsub(value, "%%", "")))
        if not number or number < R.SIZE_MIN or number > R.SIZE_MAX or not R.setSize(number) then
            R.invalid()
            return
        end
    else
        R.invalid()
        return
    end
    R.say(R.stateText())
end

function R.fmt(value)
    value = R.numberOrNil(value)
    if not value then
        return "-"
    end
    return string.format("%.1f", value)
end

function R.stateName()
    return L[R.STATE_KEYS[R.state] or "ROUTE_STATE_NONE"]
end

function R.sourceText(source)
    local key = R.SOURCE_KEYS[source]
    return key and L[key] or tostring(source or "-")
end

function R.whyText(reason)
    local key = R.WHY_KEYS[reason]
    return key and L[key] or tostring(reason or "-")
end

function R.remaining()
    local player = R.player
    if not player or not R.active() then
        return nil
    end
    local n = R.fillWorld(player)
    local total = 0
    for k = 1, n - 1 do
        total = total + R.distance(R.sx[k], R.sy[k], R.sx[k + 1], R.sy[k + 1])
    end
    return total
end

function R.debugLines()
    local lines = {}
    lines[#lines + 1] = R.stateText()
    local target = R.target
    if target then
        lines[#lines + 1] = string.format(L.ROUTE_DBG_TARGET, R.sourceText(target.source), tostring(target.i),
            R.fmt(target.x), R.fmt(target.y))
    else
        lines[#lines + 1] = L.ROUTE_DBG_NOTARGET
    end
    local player = R.player
    if player then
        lines[#lines + 1] = string.format(L.ROUTE_DBG_PLAYER, tostring(player.i), R.fmt(player.x), R.fmt(player.y))
    end
    lines[#lines + 1] = string.format(L.ROUTE_DBG_STATE, R.stateName(), tostring(R.plans),
        tostring(R.planReason or "-"))
    local replanAt = R.replanAt()
    local wait = replanAt and math.max(0, replanAt - R.now()) or 0
    lines[#lines + 1] = string.format(L.ROUTE_DBG_REPLAN, tostring(R.replanStage), tostring(#R.REPLAN_GAPS),
        tostring(R.replanGap()), string.format("%.0f", wait))
    local Wk = R.walk()
    local has = Wk and player and R.pcallValue(Wk.hasData, player.i) == true
    lines[#lines + 1] = string.format(L.ROUTE_DBG_DATA, tostring(ns.mapWalkBuild or "-"),
        has and L.STATE_YES or L.STATE_NO)
    local job = R.job
    if job then
        local status = job.cancelled and L.ROUTE_JOB_CANCELLED or (job.done and L.ROUTE_JOB_DONE)
            or L.ROUTE_JOB_RUNNING
        lines[#lines + 1] = string.format(L.ROUTE_DBG_JOB, tostring(job.id), status,
            job.fallback and R.whyText(job.fallback) or "-", tostring(job.nodes or 0),
            string.format("%.1f", R.numberOrNil(job.ms) or 0))
    else
        lines[#lines + 1] = L.ROUTE_DBG_NOJOB
    end
    local remaining = R.remaining()
    local air = target and player and target.i == player.i and R.distance(player.x, player.y, target.x, target.y)
    if R.state == "path" and R.path then
        lines[#lines + 1] = string.format(L.ROUTE_DBG_PATH, tostring(floor(#R.path / 2)),
            string.format("%.0f", remaining or 0), string.format("%.0f", air or 0), tostring(R.seg + 1),
            R.fmt(R.offDist))
    elseif R.state == "line" then
        local why = R.fallback or ((job and not job.done) and "calc") or "calc"
        lines[#lines + 1] = string.format(L.ROUTE_DBG_LINE, string.format("%.0f", air or 0), R.whyText(why))
    end
    lines[#lines + 1] = string.format(L.ROUTE_DBG_DOTS, tostring(R.mapUsed), tostring(R.miniUsed))
    if Wk and type(Wk.debugInfo) == "function" then
        local info = R.pcallValue(Wk.debugInfo)
        if type(info) == "table" then
            for index = 1, #info do
                lines[#lines + 1] = tostring(info[index])
            end
        end
    end
    if R.lastError then
        lines[#lines + 1] = "MapRoute: " .. R.lastError
    end
    return lines
end

function R.debug()
    R.poll()
    local lines = R.debugLines()
    for index = 1, #lines do
        R.say(lines[index])
    end
end

function R.setup()
    R.syncDriver()
    if type(ns.onWatchTick) == "function" then
        ns.onWatchTick(R.mapTickSafe, "route")
    end
    if type(ns.onMapShow) == "function" then
        ns.onMapShow(function()
            R.mapStamp = nil
            R.pollAt = R.POLL
        end)
    end
    if type(ns.onMapHide) == "function" then
        ns.onMapHide(R.mapHide)
    end
end

do
    local ok, err = pcall(R.setup)
    if not ok then
        R.remember(err)
    end
end
