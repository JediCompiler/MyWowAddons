local MAJOR, MINOR = "BetterScroll-1.0", 1

if type(LibStub) ~= "table" then
    return
end

local lib = LibStub:NewLibrary(MAJOR, MINOR)
if not lib then
    return
end

local P = {}
lib.private = P

local type, pcall, pairs, ipairs, tostring = type, pcall, pairs, ipairs, tostring
local floor, abs, min, max = math.floor, math.abs, math.min, math.max

P.MINOR = MINOR
P.SWALLOW_PX = 6
P.GRIP_WIDTH = 14
P.THUMB_WIDTH = 4
P.THUMB_WIDE = 8
P.GRIP_LIFT = 20
P.DEFAULT_STEP = 40
P.DEFAULT_PAGE = 4
P.ERROR_LEN = 300
P.NO_DRAG = { CheckButton = true, Slider = true, EditBox = true, ScrollFrame = true }

P.handles = {}
P.owners = setmetatable({}, { __mode = "k" })
P.hooked = setmetatable({}, { __mode = "k" })
P.wrapped = setmetatable({}, { __mode = "k" })
P.wheeled = setmetatable({}, { __mode = "k" })
P.grips = setmetatable({}, { __mode = "k" })
P.recent = {}
P.sinks = {}
P.counts = { wheel = 0, drag = 0, grip = 0, key = 0 }
P.lastWay = nil
P.lastError = nil
P.errors = 0
P.swallow = false
P.drag = {
    active = false, mode = nil, handle = nil, grip = nil, startY = 0, scale = 1, used = 0, moved = false,
    startOffset = 0, maxOffset = 0, range = 0, clearSwallow = false,
}

function P.isSecret(value)
    local check = issecretvalue
    if type(check) ~= "function" then
        return false
    end
    local ok, secret = pcall(check, value)
    return ok and secret == true
end

function P.number(value)
    if type(value) ~= "number" or P.isSecret(value) then
        return nil
    end
    if value ~= value or value == math.huge or value == -math.huge then
        return nil
    end
    return value
end

function P.call(object, method, ...)
    if type(object) ~= "table" or P.isSecret(object) then
        return false, nil
    end
    local fn = object[method]
    if type(fn) ~= "function" then
        return false, nil
    end
    local ok, value = pcall(fn, object, ...)
    if not ok then
        return false, nil
    end
    if P.isSecret(value) then
        return true, nil
    end
    return true, value
end

function P.value(object, method, ...)
    local _, value = P.call(object, method, ...)
    return value
end

function P.fail(err, owner)
    P.errors = P.errors + 1
    local text = tostring(err)
    if #text > P.ERROR_LEN then
        text = text:sub(1, P.ERROR_LEN)
    end
    P.lastError = text
    local sink = (type(owner) == "string" and P.sinks[owner]) or P.sinks["*"]
    if type(sink) == "function" then
        pcall(sink, text)
    end
end

function P.run(owner, fn, ...)
    local ok, err = pcall(fn, ...)
    if not ok then
        P.fail(err, owner)
    end
    return ok
end

function P.live(handle)
    return type(handle) == "table" and handle.dead ~= true and P.handles[handle] == true
end

function P.visible(handle)
    if type(handle.isShown) == "function" then
        local ok, shown = pcall(handle.isShown)
        return ok and shown == true
    end
    return P.value(handle.frame, "IsVisible") == true
end

function P.stepOf(handle)
    local step = handle.step
    if type(step) == "function" then
        local ok, value = pcall(step)
        step = ok and value or nil
    end
    step = P.number(step)
    if not step or step < 1 then
        return P.DEFAULT_STEP
    end
    return step
end

function P.cursorY()
    if type(GetCursorPosition) ~= "function" then
        return nil
    end
    local ok, _, y = pcall(GetCursorPosition)
    if not ok then
        return nil
    end
    return P.number(y)
end

function P.leftDown()
    if type(IsMouseButtonDown) ~= "function" then
        return false
    end
    local ok, down = pcall(IsMouseButtonDown, "LeftButton")
    return ok and down == true
end

function P.scaleOf(frame)
    local scale = P.number(P.value(frame, "GetEffectiveScale"))
    if not scale or scale <= 0 then
        return 1
    end
    return scale
end

function P.now()
    if type(GetTime) == "function" then
        local ok, value = pcall(GetTime)
        if ok and P.number(value) then
            return value
        end
    end
    return 0
end

function P.scroll(handle, delta, way)
    if not P.live(handle) then
        return false
    end
    handle.lastUsed = P.now()
    P.recent[handle.owner] = handle
    P.lastWay = way
    P.counts[way] = (P.counts[way] or 0) + 1
    return P.run(handle.owner, handle.scroll, delta)
end

function P.onWheel(self, delta)
    local handle = P.owners[self]
    delta = P.number(delta)
    if not handle or not delta or delta == 0 then
        return
    end
    P.scroll(handle, delta > 0 and 1 or -1, "wheel")
end

function P.driverFrame()
    if P.driver then
        return P.driver
    end
    if type(CreateFrame) ~= "function" then
        return nil
    end
    local ok, frame = pcall(CreateFrame, "Frame")
    if not ok or type(frame) ~= "table" then
        return nil
    end
    frame:Hide()
    frame:SetScript("OnUpdate", P.onUpdate)
    P.driver = frame
    return frame
end

function P.startDrag(handle, frame, mode, grip)
    local y = P.cursorY()
    local driver = P.driverFrame()
    if not y or not driver then
        return false
    end
    local drag = P.drag
    drag.active = true
    drag.mode = mode
    drag.handle = handle
    drag.grip = grip
    drag.startY = y
    drag.scale = P.scaleOf(frame)
    drag.used = 0
    drag.moved = false
    drag.clearSwallow = false
    P.swallow = false
    driver:Show()
    return true
end

function P.follow()
    local drag = P.drag
    local handle = drag.handle
    if not drag.active or not P.live(handle) then
        return
    end
    local y = P.cursorY()
    if not y then
        return
    end
    if drag.mode == "grip" then
        local grip = drag.grip
        if not grip or drag.range <= 0 or drag.maxOffset <= 0 then
            return
        end
        local down = (drag.startY - y) / drag.scale
        local offset = drag.startOffset + down / drag.range * drag.maxOffset
        offset = max(0, min(drag.maxOffset, offset))
        if offset ~= grip.lastSet then
            grip.lastSet = offset
            handle.lastUsed = P.now()
            P.recent[handle.owner] = handle
            P.lastWay = "grip"
            P.counts.grip = P.counts.grip + 1
            P.run(handle.owner, grip.set, offset)
        end
        return
    end
    local dy = (y - drag.startY) / drag.scale
    if not drag.moved and abs(dy) > P.SWALLOW_PX then
        drag.moved = true
        P.swallow = true
    end
    local step = P.stepOf(handle)
    local rest = dy - drag.used
    local steps = floor(abs(rest) / step)
    if steps < 1 then
        return
    end
    local direction = rest > 0 and -1 or 1
    drag.used = drag.used + (rest > 0 and steps or -steps) * step
    for _ = 1, steps do
        if not P.scroll(handle, direction, "drag") then
            break
        end
    end
end

function P.endDrag()
    local drag = P.drag
    if not drag.active then
        return
    end
    drag.active = false
    if drag.mode == "grip" and drag.grip then
        P.gripWidth(drag.grip, P.value(drag.grip.button, "IsMouseOver") == true)
    end
    drag.handle = nil
    drag.grip = nil
    drag.mode = nil
    if P.swallow then
        drag.clearSwallow = true
    elseif P.driver then
        P.driver:Hide()
    end
end

function P.onUpdate(self)
    local drag = P.drag
    if not drag.active then
        if drag.clearSwallow then
            drag.clearSwallow = false
            P.swallow = false
        end
        self:Hide()
        return
    end
    if not P.leftDown() or not P.live(drag.handle) or not P.visible(drag.handle) then
        P.endDrag()
        return
    end
    P.run(drag.handle.owner, P.follow)
end

function P.onMouseDown(self, button)
    if button ~= "LeftButton" then
        return
    end
    local handle = P.owners[self]
    if not P.live(handle) or handle.drag == false then
        return
    end
    P.startDrag(handle, self, "drag")
end

function P.onMouseUp(_, button)
    if button ~= "LeftButton" then
        return
    end
    local drag = P.drag
    if drag.active and drag.mode == "drag" then
        P.run(drag.handle and drag.handle.owner, P.follow)
        P.endDrag()
    end
end

function P.setScript(frame, script, fn)
    local _, existing = P.call(frame, "GetScript", script)
    if type(existing) == "function" and type(frame.HookScript) == "function" then
        if pcall(frame.HookScript, frame, script, fn) then
            return true
        end
    end
    return (P.call(frame, "SetScript", script, fn))
end

function P.hookMouse(frame)
    if P.hooked[frame] then
        return
    end
    P.hooked[frame] = true
    P.setScript(frame, "OnMouseDown", P.onMouseDown)
    P.setScript(frame, "OnMouseUp", P.onMouseUp)
end

function P.wheel(frame)
    P.call(frame, "EnableMouseWheel", true)
    if P.wheeled[frame] then
        return
    end
    P.wheeled[frame] = true
    P.call(frame, "SetScript", "OnMouseWheel", P.onWheel)
end

function P.secure(frame)
    if P.value(frame, "IsProtected") == true then
        return true
    end
    local ok, kind = P.call(frame, "GetAttribute", "type")
    return ok and kind ~= nil
end

function P.wrapClick(row, script)
    local _, original = P.call(row, "GetScript", script)
    if type(original) ~= "function" then
        return
    end
    P.call(row, "SetScript", script, function(self, ...)
        if P.swallow and P.owners[self] ~= nil then
            return
        end
        return original(self, ...)
    end)
end

function P.gripWidth(grip, wide)
    P.call(grip.thumb, "SetWidth", wide and P.THUMB_WIDE or grip.width)
end

function P.gripOffsets(grip)
    local ok, offset, maxOffset = pcall(grip.get)
    if not ok then
        return nil, nil
    end
    offset, maxOffset = P.number(offset), P.number(maxOffset)
    if not offset or not maxOffset or maxOffset <= 0 then
        return nil, nil
    end
    return offset, maxOffset
end

function P.gripDown(self, button)
    if button ~= "LeftButton" then
        return
    end
    local grip = P.grips[self]
    local handle = grip and grip.handle
    if not P.live(handle) or P.value(grip.track, "IsShown") ~= true then
        return
    end
    local offset, maxOffset = P.gripOffsets(grip)
    local y = P.cursorY()
    if not offset or not y then
        return
    end
    local scale = P.scaleOf(grip.container)
    local trackTop = P.number(P.value(grip.track, "GetTop"))
    local trackHeight = P.number(P.value(grip.track, "GetHeight"))
    local thumbTop = P.number(P.value(grip.thumb, "GetTop"))
    local thumbHeight = P.number(P.value(grip.thumb, "GetHeight"))
    if not trackTop or not trackHeight or not thumbTop or not thumbHeight then
        return
    end
    local range = trackHeight - thumbHeight
    if range <= 0 then
        return
    end
    local cursor = y / scale
    if cursor > thumbTop or cursor < thumbTop - thumbHeight then
        local top = (trackTop - cursor) - thumbHeight / 2
        offset = max(0, min(maxOffset, top / range * maxOffset))
        grip.lastSet = offset
        P.lastWay = "grip"
        P.counts.grip = P.counts.grip + 1
        handle.lastUsed = P.now()
        P.recent[handle.owner] = handle
        P.run(handle.owner, grip.set, offset)
        offset = P.gripOffsets(grip) or offset
    end
    if P.startDrag(handle, grip.container, "grip", grip) then
        local drag = P.drag
        drag.startOffset = offset
        drag.maxOffset = maxOffset
        drag.range = range
        P.gripWidth(grip, true)
    end
end

function P.gripUp(_, button)
    if button ~= "LeftButton" then
        return
    end
    local drag = P.drag
    if drag.active and drag.mode == "grip" then
        P.run(drag.handle and drag.handle.owner, P.follow)
        P.endDrag()
    end
end

function P.gripEnter(self)
    local grip = P.grips[self]
    if grip and P.value(grip.track, "IsShown") == true then
        P.gripWidth(grip, true)
    end
end

function P.gripLeave(self)
    local grip = P.grips[self]
    local drag = P.drag
    if grip and not (drag.active and drag.grip == grip) then
        P.gripWidth(grip, false)
    end
end

function P.gripWheel(self, delta)
    local grip = P.grips[self]
    delta = P.number(delta)
    if grip and delta and delta ~= 0 then
        P.scroll(grip.handle, delta > 0 and 1 or -1, "wheel")
    end
end

function P.syncGrip(grip)
    if P.value(grip.track, "IsShown") == true then
        P.call(grip.button, "Show")
    else
        P.call(grip.button, "Hide")
        P.gripWidth(grip, false)
    end
end

function P.pick(owner)
    local best, bestPriority
    for handle in pairs(P.handles) do
        if handle.owner == owner and P.visible(handle) and P.value(handle.frame, "IsMouseOver") == true then
            if not best or handle.priority > bestPriority then
                best, bestPriority = handle, handle.priority
            end
        end
    end
    if best then
        return best
    end
    local recent = P.recent[owner]
    if P.live(recent) and P.visible(recent) then
        return recent
    end
    for handle in pairs(P.handles) do
        if handle.owner == owner and P.visible(handle) then
            if not best or handle.priority > bestPriority then
                best, bestPriority = handle, handle.priority
            end
        end
    end
    return best
end

function lib:Attach(frame, opts)
    if type(frame) ~= "table" or type(opts) ~= "table" or type(opts.scroll) ~= "function"
        or type(opts.owner) ~= "string" or opts.owner == "" then
        P.fail("Attach: frame, scroll and owner are required", type(opts) == "table" and opts.owner or nil)
        return nil
    end
    local handle = P.owners[frame]
    if not (P.live(handle) and handle.frame == frame) then
        handle = { frame = frame, rows = 0, grips = {} }
        P.handles[handle] = true
    end
    handle.scroll = opts.scroll
    handle.step = opts.step
    handle.owner = opts.owner
    handle.priority = P.number(opts.priority) or 0
    handle.page = P.number(opts.page) or P.DEFAULT_PAGE
    handle.isShown = type(opts.isShown) == "function" and opts.isShown or nil
    handle.drag = opts.drag ~= false
    handle.lastUsed = handle.lastUsed or 0
    P.owners[frame] = handle
    P.wheel(frame)
    if handle.drag then
        P.call(frame, "EnableMouse", true)
        P.hookMouse(frame)
    end
    return handle
end

function lib:AddRow(handle, row)
    if not P.live(handle) or type(row) ~= "table" then
        return false
    end
    if P.owners[row] == handle then
        return false
    end
    if P.secure(row) then
        return false
    end
    local _, kind = P.call(row, "GetObjectType")
    P.owners[row] = handle
    handle.rows = handle.rows + 1
    P.wheel(row)
    if P.NO_DRAG[kind] or not handle.drag then
        return true
    end
    P.call(row, "EnableMouse", true)
    P.hookMouse(row)
    if kind == "Button" and not P.wrapped[row] then
        P.wrapped[row] = true
        P.wrapClick(row, "OnClick")
        P.wrapClick(row, "OnDoubleClick")
    end
    return true
end

function lib:Grip(handle, spec)
    if not P.live(handle) or type(spec) ~= "table" or type(spec.get) ~= "function"
        or type(spec.set) ~= "function" or type(spec.track) ~= "table" or type(spec.thumb) ~= "table" then
        P.fail("Grip: track, thumb, get and set are required", P.live(handle) and handle.owner or nil)
        return nil
    end
    local container = spec.container or handle.frame
    if type(CreateFrame) ~= "function" then
        return nil
    end
    local ok, button = pcall(CreateFrame, "Button", nil, container)
    if not ok or type(button) ~= "table" then
        P.fail(button, handle.owner)
        return nil
    end
    local grip = { handle = handle, button = button, container = container, track = spec.track, thumb = spec.thumb,
        get = spec.get, set = spec.set, width = P.number(P.value(spec.thumb, "GetWidth")) or P.THUMB_WIDTH }
    if grip.width >= P.THUMB_WIDE then
        grip.width = P.THUMB_WIDTH
    end
    local x = P.number(spec.x) or 0
    P.call(button, "SetWidth", P.GRIP_WIDTH)
    P.call(button, "SetPoint", "TOPRIGHT", spec.track, "TOPRIGHT", x, 0)
    P.call(button, "SetPoint", "BOTTOMRIGHT", spec.track, "BOTTOMRIGHT", x, 0)
    local level = P.number(P.value(container, "GetFrameLevel")) or 1
    P.call(button, "SetFrameLevel", level + P.GRIP_LIFT)
    P.call(button, "EnableMouse", true)
    P.call(button, "EnableMouseWheel", true)
    P.call(button, "SetScript", "OnMouseDown", P.gripDown)
    P.call(button, "SetScript", "OnMouseUp", P.gripUp)
    P.call(button, "SetScript", "OnEnter", P.gripEnter)
    P.call(button, "SetScript", "OnLeave", P.gripLeave)
    P.call(button, "SetScript", "OnMouseWheel", P.gripWheel)
    P.grips[button] = grip
    handle.grips[#handle.grips + 1] = grip
    P.syncGrip(grip)
    return grip
end

function lib:Refresh(handle)
    if not P.live(handle) then
        return false
    end
    for _, grip in ipairs(handle.grips) do
        P.syncGrip(grip)
    end
    return true
end

function lib:Detach(handle)
    if not P.live(handle) then
        return false
    end
    handle.dead = true
    P.handles[handle] = nil
    for frame, owner in pairs(P.owners) do
        if owner == handle then
            P.owners[frame] = nil
            if P.wheeled[frame] then
                P.wheeled[frame] = nil
                P.call(frame, "SetScript", "OnMouseWheel", nil)
                P.call(frame, "EnableMouseWheel", false)
            end
        end
    end
    for _, grip in ipairs(handle.grips) do
        P.grips[grip.button] = nil
        P.call(grip.button, "Hide")
        P.call(grip.button, "EnableMouse", false)
        P.gripWidth(grip, false)
    end
    if P.recent[handle.owner] == handle then
        P.recent[handle.owner] = nil
    end
    if P.drag.handle == handle then
        P.endDrag()
    end
    return true
end

function lib:Key(owner, direction, pages)
    direction = P.number(direction)
    if type(owner) ~= "string" or not direction or direction == 0 then
        return false
    end
    local handle = P.pick(owner)
    if not handle then
        return false
    end
    local count = 1
    if pages == true then
        count = handle.page
    elseif P.number(pages) and pages >= 1 then
        count = floor(pages)
    end
    local delta = direction > 0 and 1 or -1
    for _ = 1, count do
        if not P.scroll(handle, delta, "key") then
            return false
        end
    end
    return true
end

function lib:SetErrorSink(fn, owner)
    if fn ~= nil and type(fn) ~= "function" then
        return false
    end
    local key = (type(owner) == "string" and owner ~= "") and owner or "*"
    P.sinks[key] = fn
    return true
end

function lib:Diagnostics()
    local targets, rows, grips = 0, 0, 0
    local byOwner = {}
    for handle in pairs(P.handles) do
        targets = targets + 1
        rows = rows + handle.rows
        grips = grips + #handle.grips
        byOwner[handle.owner] = (byOwner[handle.owner] or 0) + 1
    end
    return {
        minor = MINOR,
        targets = targets,
        rows = rows,
        grips = grips,
        owners = byOwner,
        lastWay = P.lastWay,
        lastError = P.lastError,
        errors = P.errors,
        dragging = P.drag.active,
        wheel = P.counts.wheel,
        drag = P.counts.drag,
        grip = P.counts.grip,
        key = P.counts.key,
    }
end
