local _, ns = ...

local Wk = {}
ns.mapWalk = Wk

local floor, sqrt, abs = math.floor, math.sqrt, math.abs
local byte, char = string.byte, string.char
local unpack = unpack or table.unpack

Wk.TILE = 1600 / 3
Wk.CELL = Wk.TILE / 64
Wk.ORIGIN = 32 * Wk.TILE
Wk.GRID = 4096
Wk.COST = { [1] = 1, [2] = 0.6, [3] = 2.2 }
Wk.HEURISTIC = 0.75
Wk.HEURISTIC_COARSE = 1.2
Wk.HEURISTIC_CORRIDOR = 1.0
Wk.CACHE_MAX = 256
Wk.COARSE_CACHE_MAX = 512
Wk.BUDGET_MS = 3
Wk.UNITS_PER_MS = 1500
Wk.CHECK_EVERY = 32
Wk.DIRECT_YARDS = 1500
Wk.FINE_LIMIT = 250000
Wk.COARSE_LIMIT = 80000
Wk.PROBE_LIMIT = 3000
Wk.CORRIDOR_RINGS = { 1, 3 }
Wk.SNAP = 6
Wk.SEGMENT = 60
Wk.COARSE_UNITS = 16
Wk.FINE_UNITS = 2
Wk.BLOCK_UNITS = 8
Wk.SIGHT_UNITS = 16
Wk.WIPE_UNITS = 1024

Wk.lastError = nil
Wk.tiles = {}
Wk.tileCount = 0
Wk.coarse = {}
Wk.coarseCount = 0
Wk.stamp = 0
Wk.queue = {}
Wk.nextId = 0
Wk.last = nil
Wk.driver = nil
Wk.sliceStart = nil
Wk.sliceBudget = 0
Wk.sliceUnits = 0
Wk.sliceLimit = 0
Wk.work = { g = {}, came = {}, hk = {}, hf = {}, nk = {}, nc = {} }
Wk.workUsed = false
Wk.decodeOut = {}
Wk.decodeParts = {}
Wk.label = { cls = {}, labels = {}, stack = {}, bytes = {}, parts = {} }

local POW = { 1, 4, 16, 64 }
local SQRT2 = sqrt(2)
local DR = { -1, 1, 0, 0, -1, -1, 1, 1 }
local DC = { 0, 0, -1, 1, -1, 1, -1, 1 }
local LEN = { 1, 1, 1, 1, SQRT2, SQRT2, SQRT2, SQRT2 }

local B64 = {}
do
    local alphabet = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
    for index = 1, 64 do
        B64[byte(alphabet, index)] = index - 1
    end
end

function Wk.isSecret(value)
    if type(ns.isSecret) == "function" then
        return ns.isSecret(value)
    end
    if issecretvalue and issecretvalue(value) then
        return true
    end
    return false
end

function Wk.numberOrNil(value)
    if Wk.isSecret(value) or type(value) ~= "number" then
        return nil
    end
    if value ~= value or value == math.huge or value == -math.huge then
        return nil
    end
    return value
end

function Wk.pcallValue(fn, ...)
    if type(fn) ~= "function" then
        return nil
    end
    local ok, value = pcall(fn, ...)
    if ok then
        return value
    end
    return nil
end

function Wk.remember(err)
    if Wk.lastError == nil then
        Wk.lastError = tostring(err)
    end
    if type(ns.errorLog) == "table" and type(ns.errorLog.module) == "function" then
        pcall(ns.errorLog.module, "MapWalk", err)
    end
end

function Wk.now()
    if type(debugprofilestop) == "function" then
        local value = Wk.numberOrNil(Wk.pcallValue(debugprofilestop))
        if value then
            return value
        end
    end
    if type(os) == "table" and type(os.clock) == "function" then
        local value = Wk.numberOrNil(Wk.pcallValue(os.clock))
        if value then
            return value * 1000
        end
    end
    return nil
end

function Wk.data()
    if type(ns.mapWalkData) == "table" then
        return ns.mapWalkData
    end
    return nil
end

function Wk.hasData(instanceID)
    local data = Wk.data()
    local inst = Wk.numberOrNil(instanceID)
    if not data or not inst then
        return false
    end
    local list = data[inst]
    return type(list) == "table" and next(list) ~= nil
end

function Wk.decode(text)
    if type(text) ~= "string" or #text % 4 ~= 0 then
        return nil
    end
    local out, n = Wk.decodeOut, 0
    for index = 1, #text - 3, 4 do
        local a, b, c, d = byte(text, index, index + 3)
        local va, vb, vc, vd = B64[a], B64[b], B64[c], B64[d]
        if not va or not vb then
            return nil
        end
        local value = va * 262144 + vb * 4096 + (vc or 0) * 64 + (vd or 0)
        n = n + 1
        out[n] = floor(value / 65536)
        if vc then
            n = n + 1
            out[n] = floor(value / 256) % 256
        end
        if vd then
            n = n + 1
            out[n] = value % 256
        end
    end
    if n ~= 1024 then
        return nil
    end
    local parts = Wk.decodeParts
    for first = 1, 4 do
        parts[first] = char(unpack(out, first * 256 - 255, first * 256))
    end
    return table.concat(parts, "", 1, 4)
end

function Wk.evict(store, countKey, limit)
    while Wk[countKey] > limit do
        local oldestKey, oldestStamp = nil, nil
        for key, entry in pairs(store) do
            if oldestStamp == nil or entry.t < oldestStamp then
                oldestKey, oldestStamp = key, entry.t
            end
        end
        if oldestKey == nil then
            Wk[countKey] = 0
            return
        end
        store[oldestKey] = nil
        Wk[countKey] = Wk[countKey] - 1
    end
end

function Wk.tileString(inst, tile)
    local key = inst * 4096 + tile
    local entry = Wk.tiles[key]
    Wk.stamp = Wk.stamp + 1
    if entry then
        entry.t = Wk.stamp
        return entry.s
    end
    local data = Wk.data()
    local list = data and data[inst]
    local text = type(list) == "table" and list[tile] or nil
    if type(text) ~= "string" then
        return false
    end
    local decoded = Wk.decode(text)
    if not decoded then
        Wk.remember("MapWalk: Kachel " .. tostring(inst) .. "/" .. tostring(tile) .. " nicht lesbar")
        return false
    end
    Wk.tiles[key] = { s = decoded, t = Wk.stamp }
    Wk.tileCount = Wk.tileCount + 1
    Wk.evict(Wk.tiles, "tileCount", Wk.CACHE_MAX)
    return decoded
end

local function classIn(s, cell)
    return floor(byte(s, floor(cell / 4) + 1) / POW[cell % 4 + 1]) % 4
end

function Wk.cellOf(x, y)
    local r = floor((Wk.ORIGIN - x) / Wk.CELL)
    local c = floor((Wk.ORIGIN - y) / Wk.CELL)
    if r < 0 or c < 0 or r >= Wk.GRID or c >= Wk.GRID then
        return nil
    end
    return r, c
end

function Wk.worldOf(r, c)
    return Wk.ORIGIN - (r + 0.5) * Wk.CELL, Wk.ORIGIN - (c + 0.5) * Wk.CELL
end

function Wk.keyOf(r, c)
    return (floor(r / 64) * 64 + floor(c / 64)) * 4096 + (r % 64) * 64 + c % 64
end

function Wk.posOf(key)
    local tile = floor(key / 4096)
    local cell = key % 4096
    return floor(tile / 64) * 64 + floor(cell / 64), (tile % 64) * 64 + cell % 64
end

function Wk.classAt(instanceID, x, y)
    local inst = Wk.numberOrNil(instanceID)
    x, y = Wk.numberOrNil(x), Wk.numberOrNil(y)
    if not inst or not x or not y or not Wk.hasData(inst) then
        return nil
    end
    local r, c = Wk.cellOf(x, y)
    if not r then
        return nil
    end
    local s = Wk.tileString(inst, floor(r / 64) * 64 + floor(c / 64))
    if not s then
        return nil
    end
    return classIn(s, (r % 64) * 64 + c % 64)
end

local function tick(units)
    if Wk.sliceStart then
        Wk.sliceUnits = Wk.sliceUnits + units
        if Wk.sliceUnits >= Wk.CHECK_EVERY then
            Wk.sliceUnits = 0
            local now = Wk.now()
            if now == nil or now - Wk.sliceStart >= Wk.sliceBudget then
                coroutine.yield()
            end
        end
    else
        Wk.sliceUnits = Wk.sliceUnits + units
        if Wk.sliceUnits >= Wk.sliceLimit then
            Wk.sliceUnits = 0
            coroutine.yield()
        end
    end
end

local function makeLookup(inst)
    local lastTile, lastString = -1, false
    return function(r, c)
        if r < 0 or c < 0 or r >= 4096 or c >= 4096 then
            return 0
        end
        local tile = floor(r / 64) * 64 + floor(c / 64)
        if tile ~= lastTile then
            lastTile = tile
            lastString = Wk.tileString(inst, tile)
        end
        if not lastString then
            return 0
        end
        return classIn(lastString, (r % 64) * 64 + c % 64)
    end
end

function Wk.components(inst, tile)
    local key = inst * 4096 + tile
    local entry = Wk.coarse[key]
    Wk.stamp = Wk.stamp + 1
    if entry then
        entry.t = Wk.stamp
        return entry.c
    end
    local s = Wk.tileString(inst, tile)
    local result = false
    if s then
        local cost = Wk.COST
        local buffers = Wk.label
        local cls = buffers.cls
        for i = 1, 1024 do
            local b = byte(s, i)
            local j = i * 4 - 3
            cls[j] = b % 4
            cls[j + 1] = floor(b / 4) % 4
            cls[j + 2] = floor(b / 16) % 4
            cls[j + 3] = floor(b / 64)
        end
        local labels = buffers.labels
        for i = 1, 4096 do
            labels[i] = 0
        end
        tick(Wk.BLOCK_UNITS * 4)
        local cells, costs, sizes = {}, {}, {}
        local n = 0
        local stack = buffers.stack
        for ci = 0, 63 do
            local br, bc = floor(ci / 8) * 8, (ci % 8) * 8
            for r = br, br + 7 do
                for c = bc, bc + 7 do
                    local index = r * 64 + c + 1
                    if labels[index] == 0 and n < 255 and cls[index] ~= 0 then
                        n = n + 1
                        local count, sum = 0, 0
                        local top = 1
                        stack[1] = index
                        labels[index] = n
                        while top > 0 do
                            local cur = stack[top]
                            top = top - 1
                            count = count + 1
                            sum = sum + cost[cls[cur]]
                            local cr = floor((cur - 1) / 64)
                            local cc = cur - 1 - cr * 64
                            local up, down = cr > br, cr < br + 7
                            local left, right = cc > bc, cc < bc + 7
                            local fu = up and cls[cur - 64] ~= 0
                            local fd = down and cls[cur + 64] ~= 0
                            local fl = left and cls[cur - 1] ~= 0
                            local fr = right and cls[cur + 1] ~= 0
                            if fu and labels[cur - 64] == 0 then
                                labels[cur - 64] = n
                                top = top + 1
                                stack[top] = cur - 64
                            end
                            if fd and labels[cur + 64] == 0 then
                                labels[cur + 64] = n
                                top = top + 1
                                stack[top] = cur + 64
                            end
                            if fl and labels[cur - 1] == 0 then
                                labels[cur - 1] = n
                                top = top + 1
                                stack[top] = cur - 1
                            end
                            if fr and labels[cur + 1] == 0 then
                                labels[cur + 1] = n
                                top = top + 1
                                stack[top] = cur + 1
                            end
                            if fu and fl and labels[cur - 65] == 0 and cls[cur - 65] ~= 0 then
                                labels[cur - 65] = n
                                top = top + 1
                                stack[top] = cur - 65
                            end
                            if fu and fr and labels[cur - 63] == 0 and cls[cur - 63] ~= 0 then
                                labels[cur - 63] = n
                                top = top + 1
                                stack[top] = cur - 63
                            end
                            if fd and fl and labels[cur + 63] == 0 and cls[cur + 63] ~= 0 then
                                labels[cur + 63] = n
                                top = top + 1
                                stack[top] = cur + 63
                            end
                            if fd and fr and labels[cur + 65] == 0 and cls[cur + 65] ~= 0 then
                                labels[cur + 65] = n
                                top = top + 1
                                stack[top] = cur + 65
                            end
                        end
                        cells[n], costs[n], sizes[n] = ci, sum / count, count
                    end
                end
            end
            tick(Wk.BLOCK_UNITS)
        end
        local parts, bytes = buffers.parts, buffers.bytes
        for part = 1, 16 do
            local first = part * 256 - 256
            for k = 1, 256 do
                bytes[k] = labels[first + k]
            end
            parts[part] = char(unpack(bytes, 1, 256))
        end
        result = { lab = table.concat(parts, "", 1, 16), cell = cells, cost = costs, size = sizes, n = n }
        tick(64)
    end
    Wk.coarse[key] = { c = result, t = Wk.stamp }
    Wk.coarseCount = Wk.coarseCount + 1
    Wk.evict(Wk.coarse, "coarseCount", Wk.COARSE_CACHE_MAX)
    return result
end

local function coarseKey(r8, c8)
    return (floor(r8 / 8) * 64 + floor(c8 / 8)) * 64 + (r8 % 8) * 8 + c8 % 8
end

local function octile(dr, dc)
    dr, dc = abs(dr), abs(dc)
    if dr > dc then
        return dr + (SQRT2 - 1) * dc
    end
    return dc + (SQRT2 - 1) * dr
end

local function fineGrid(look, corridor, gr, gc, inst)
    local cost = Wk.COST
    local keyOf, posOf = Wk.keyOf, Wk.posOf
    local weight = corridor and Wk.HEURISTIC_CORRIDOR or Wk.HEURISTIC
    local OFF = { -64, 64, -1, 1, -65, -63, 63, 65 }
    local classes = {}
    local lastTile, lastString = -1, false
    local function costAt(r, c)
        local class = look(r, c)
        if class == 0 then
            return nil
        end
        if corridor and not corridor[coarseKey(floor(r / 8), floor(c / 8))] then
            return nil
        end
        return cost[class]
    end
    local grid = { units = Wk.FINE_UNITS }
    grid.neighbors = function(key, nk, nc)
        local tile = floor(key / 4096)
        local cell = key - tile * 4096
        local ry = floor(cell / 64)
        local rx = cell - ry * 64
        local n = 0
        if ry > 0 and ry < 63 and rx > 0 and rx < 63 then
            if tile ~= lastTile then
                lastTile = tile
                lastString = Wk.tileString(inst, tile)
            end
            local s = lastString
            if not s then
                return 0
            end
            for d = 1, 8 do
                local ni = cell + OFF[d]
                classes[d] = floor(byte(s, floor(ni / 4) + 1) / POW[ni % 4 + 1]) % 4
            end
            local base = tile * 4096
            local coarseBase = tile * 64
            for d = 1, 8 do
                local class = classes[d]
                if class ~= 0 then
                    local ok = true
                    if d == 5 then
                        ok = classes[1] ~= 0 and classes[3] ~= 0
                    elseif d == 6 then
                        ok = classes[1] ~= 0 and classes[4] ~= 0
                    elseif d == 7 then
                        ok = classes[2] ~= 0 and classes[3] ~= 0
                    elseif d == 8 then
                        ok = classes[2] ~= 0 and classes[4] ~= 0
                    end
                    if ok then
                        local ni = cell + OFF[d]
                        if not corridor or corridor[coarseBase + floor(ni / 512) * 8 + floor((ni % 64) / 8)] then
                            n = n + 1
                            nk[n] = base + ni
                            nc[n] = LEN[d] * cost[class]
                        end
                    end
                end
            end
            return n
        end
        local r, c = posOf(key)
        for d = 1, 8 do
            local dr, dc = DR[d], DC[d]
            local value = costAt(r + dr, c + dc)
            if value and (d <= 4 or (look(r + dr, c) ~= 0 and look(r, c + dc) ~= 0)) then
                n = n + 1
                nk[n] = keyOf(r + dr, c + dc)
                nc[n] = LEN[d] * value
            end
        end
        return n
    end
    grid.h = function(key)
        local tile = floor(key / 4096)
        local cell = key - tile * 4096
        local r = floor(tile / 64) * 64 + floor(cell / 64)
        local c = (tile % 64) * 64 + cell % 64
        local dr, dc = r - gr, c - gc
        if dr < 0 then
            dr = -dr
        end
        if dc < 0 then
            dc = -dc
        end
        if dr > dc then
            return (dr + (SQRT2 - 1) * dc) * weight
        end
        return (dc + (SQRT2 - 1) * dr) * weight
    end
    return grid
end

local function coarseGrid(inst, look)
    local grid = {}
    local lastTile, lastComp = -1, false
    local function comps(tile)
        if tile ~= lastTile then
            lastTile = tile
            lastComp = Wk.components(inst, tile)
        end
        return lastComp
    end
    local function labelAt(r, c)
        if r < 0 or c < 0 or r >= 4096 or c >= 4096 then
            return 0, 0
        end
        local tile = floor(r / 64) * 64 + floor(c / 64)
        local comp = comps(tile)
        if not comp then
            return 0, tile
        end
        return byte(comp.lab, (r % 64) * 64 + c % 64 + 1), tile
    end
    local function centre(key)
        local tile, label = floor(key / 256), key % 256
        local comp = comps(tile)
        local ci = comp and comp.cell[label] or 0
        return floor(tile / 64) * 8 + floor(ci / 8), (tile % 64) * 8 + ci % 8
    end
    grid.labelAt = labelAt
    grid.centre = centre
    grid.units = Wk.COARSE_UNITS
    local seen = {}
    grid.neighbors = function(key, nk, nc)
        local tile, label = floor(key / 256), key % 256
        local comp = comps(tile)
        if not comp then
            return 0
        end
        local n = 0
        local ci = comp.cell[label]
        local lab = comp.lab
        local r0 = floor(tile / 64) * 64 + floor(ci / 8) * 8
        local c0 = (tile % 64) * 64 + (ci % 8) * 8
        local own8r, own8c = floor(r0 / 8), floor(c0 / 8)
        for k = 0, 27 do
            local r, c
            if k < 8 then
                r, c = r0, c0 + k
            elseif k < 16 then
                r, c = r0 + 7, c0 + k - 8
            elseif k < 22 then
                r, c = r0 + k - 15, c0
            else
                r, c = r0 + k - 21, c0 + 7
            end
            if byte(lab, (r % 64) * 64 + c % 64 + 1) == label then
                for d = 1, 8 do
                    local dr, dc = DR[d], DC[d]
                    local nr, ncol = r + dr, c + dc
                    if (floor(nr / 8) ~= own8r or floor(ncol / 8) ~= own8c)
                        and (d <= 4 or (look(nr, c) ~= 0 and look(r, ncol) ~= 0)) then
                        local other, otherTile = labelAt(nr, ncol)
                        if other > 0 then
                            local okey = otherTile * 256 + other
                            if not seen[okey] then
                                seen[okey] = true
                                local ocomp = comps(otherTile)
                                local oci = ocomp.cell[other]
                                local dr8 = floor(otherTile / 64) * 8 + floor(oci / 8) - own8r
                                local dc8 = (otherTile % 64) * 8 + oci % 8 - own8c
                                n = n + 1
                                nk[n] = okey
                                nc[n] = octile(dr8, dc8) * ocomp.cost[other]
                            end
                        end
                        comps(tile)
                    end
                end
            end
        end
        for i = 1, n do
            seen[nk[i]] = nil
        end
        return n
    end
    grid.target = function(goalKey)
        local gr8, gc8 = centre(goalKey)
        local weight = Wk.HEURISTIC_COARSE
        grid.h = function(key)
            local r8, c8 = centre(key)
            return octile(r8 - gr8, c8 - gc8) * weight
        end
    end
    return grid
end

local function wipeWork(store)
    local count = 0
    for key in pairs(store) do
        store[key] = nil
        count = count + 1
        if count >= Wk.WIPE_UNITS then
            count = 0
            tick(Wk.CHECK_EVERY)
        end
    end
end

local function astar(job, grid, startKey, goalKey, limit)
    local neighbors, h = grid.neighbors, grid.h
    local units = grid.units or 1
    local work = Wk.work
    Wk.workUsed = true
    local g, came = work.g, work.came
    local hk, hf, hn = work.hk, work.hf, 0
    local nk, nc = work.nk, work.nc
    wipeWork(g)
    wipeWork(came)
    local function push(key, f)
        hn = hn + 1
        local i = hn
        while i > 1 do
            local p = floor(i / 2)
            if hf[p] <= f then
                break
            end
            hk[i], hf[i] = hk[p], hf[p]
            i = p
        end
        hk[i], hf[i] = key, f
    end
    local function pop()
        local key = hk[1]
        local lk, lf = hk[hn], hf[hn]
        hk[hn], hf[hn] = nil, nil
        hn = hn - 1
        if hn > 0 then
            local i = 1
            while true do
                local l = i * 2
                if l > hn then
                    break
                end
                local r = l + 1
                if r <= hn and hf[r] < hf[l] then
                    l = r
                end
                if hf[l] >= lf then
                    break
                end
                hk[i], hf[i] = hk[l], hf[l]
                i = l
            end
            hk[i], hf[i] = lk, lf
        end
        return key
    end
    g[startKey] = 0
    came[startKey] = startKey + 1
    push(startKey, h(startKey))
    local expanded = 0
    while hn > 0 do
        local key = pop()
        local p = came[key]
        if p > 0 then
            came[key] = -p
            expanded = expanded + 1
            job.nodes = job.nodes + 1
            if key == goalKey then
                local list, n = {}, 0
                local k = key
                while true do
                    n = n + 1
                    list[n] = k
                    local parent = -came[k] - 1
                    if parent == k then
                        break
                    end
                    k = parent
                end
                local out = {}
                for i = 1, n do
                    out[i] = list[n - i + 1]
                end
                return out
            end
            if expanded > limit then
                return nil, "limit"
            end
            local gk = g[key]
            local count = neighbors(key, nk, nc)
            for i = 1, count do
                local nkey = nk[i]
                local ng = gk + nc[i]
                local old = came[nkey]
                if old == nil or (old > 0 and ng < g[nkey]) then
                    g[nkey] = ng
                    came[nkey] = key + 1
                    push(nkey, ng + h(nkey))
                end
            end
            tick(units)
        end
    end
    return nil, "nopath"
end

local function snap(look, r, c)
    if look(r, c) ~= 0 then
        return r, c
    end
    local best, br, bc = nil, nil, nil
    local range = Wk.SNAP
    for dr = -range, range do
        for dc = -range, range do
            local d2 = dr * dr + dc * dc
            if (best == nil or d2 < best) and look(r + dr, c + dc) ~= 0 then
                best, br, bc = d2, r + dr, c + dc
            end
        end
    end
    return br, bc
end

local function sight(look, ar, ac, br, bc, limit)
    local cost = Wk.COST
    local dr, dc = abs(br - ar), abs(bc - ac)
    local sr = ar < br and 1 or -1
    local sc = ac < bc and 1 or -1
    local err = dr - dc
    local r, c = ar, ac
    while r ~= br or c ~= bc do
        local e2 = 2 * err
        local moveR, moveC = false, false
        if e2 > -dc then
            err = err - dc
            moveR = true
        end
        if e2 < dr then
            err = err + dr
            moveC = true
        end
        if moveR and moveC then
            if look(r + sr, c) == 0 or look(r, c + sc) == 0 then
                return false
            end
        end
        if moveR then
            r = r + sr
        end
        if moveC then
            c = c + sc
        end
        local class = look(r, c)
        if class == 0 or cost[class] > limit + 1e-9 then
            return false
        end
    end
    return true
end

local function smooth(look, rs, cs)
    local cost = Wk.COST
    local n = #rs
    local keep = { 1 }
    local i = 1
    while i < n do
        local best = i + 1
        local worst = math.max(cost[look(rs[i], cs[i])] or 1, cost[look(rs[i + 1], cs[i + 1])] or 1)
        for j = i + 2, n do
            local class = look(rs[j], cs[j])
            local value = cost[class] or 1
            if value > worst then
                worst = value
            end
            tick(1 + floor((abs(rs[j] - rs[i]) + abs(cs[j] - cs[i])) / Wk.SIGHT_UNITS))
            if sight(look, rs[i], cs[i], rs[j], cs[j], worst) then
                best = j
            else
                break
            end
        end
        keep[#keep + 1] = best
        i = best
    end
    return keep
end

local function addPoint(path, x, y)
    local n = #path
    if n >= 2 then
        local px, py = path[n - 1], path[n]
        local dx, dy = x - px, y - py
        local dist = sqrt(dx * dx + dy * dy)
        if dist < 0.01 then
            return
        end
        local pieces = math.ceil(dist / Wk.SEGMENT)
        for k = 1, pieces - 1 do
            path[#path + 1] = px + dx * k / pieces
            path[#path + 1] = py + dy * k / pieces
        end
    end
    path[#path + 1] = x
    path[#path + 1] = y
end

local function finish(job, path, fallback)
    job.path = path
    job.fallback = fallback
    if path then
        local length = 0
        for k = 3, #path - 1, 2 do
            local dx, dy = path[k] - path[k - 2], path[k + 1] - path[k - 1]
            length = length + sqrt(dx * dx + dy * dy)
        end
        job.length = length
    end
    job.done = true
end

local function fineSearch(job, look, corridor, sr, sc, gr, gc)
    local keys, reason = astar(job, fineGrid(look, corridor, gr, gc, job.instance), Wk.keyOf(sr, sc), Wk.keyOf(gr, gc), Wk.FINE_LIMIT)
    if not keys then
        return nil, nil, reason
    end
    local rs, cs = {}, {}
    for i = 1, #keys do
        rs[i], cs[i] = Wk.posOf(keys[i])
    end
    return rs, cs
end

local function coarseSearch(job, look, sr, sc, gr, gc)
    local grid = coarseGrid(job.instance, look)
    local sl, st = grid.labelAt(sr, sc)
    local gl, gt = grid.labelAt(gr, gc)
    if sl == 0 then
        return nil, "start"
    end
    if gl == 0 then
        return nil, "goal"
    end
    local startKey, goalKey = st * 256 + sl, gt * 256 + gl
    grid.target(startKey)
    local _, back = astar(job, grid, goalKey, startKey, Wk.PROBE_LIMIT)
    if back == "nopath" then
        return nil, "nopath"
    end
    grid.target(goalKey)
    local keys, reason = astar(job, grid, startKey, goalKey, Wk.COARSE_LIMIT)
    if not keys then
        return nil, reason
    end
    local cells = {}
    for i = 1, #keys do
        local r8, c8 = grid.centre(keys[i])
        cells[i] = { r8, c8 }
    end
    return cells
end

local function runJob(job)
    local look = makeLookup(job.instance)
    local sr, sc = Wk.cellOf(job.x1, job.y1)
    if sr then
        sr, sc = snap(look, sr, sc)
    end
    if not sr then
        return finish(job, nil, "start")
    end
    local gr, gc = Wk.cellOf(job.x2, job.y2)
    if gr then
        gr, gc = snap(look, gr, gc)
    end
    if not gr then
        return finish(job, nil, "goal")
    end
    local dx, dy = job.x2 - job.x1, job.y2 - job.y1
    local rs, cs, reason
    if sqrt(dx * dx + dy * dy) <= Wk.DIRECT_YARDS then
        job.level = "fine"
        rs, cs, reason = fineSearch(job, look, nil, sr, sc, gr, gc)
    end
    if not rs and reason ~= "nopath" then
        job.level = "coarse"
        local cells
        cells, reason = coarseSearch(job, look, sr, sc, gr, gc)
        if not cells then
            return finish(job, nil, reason or "nopath")
        end
        job.coarseCells = #cells
        job.coarseNodes = job.nodes
        for _, ring in ipairs(Wk.CORRIDOR_RINGS) do
            local corridor = {}
            for k = 1, #cells do
                for a = -ring, ring do
                    for b = -ring, ring do
                        local r8, c8 = cells[k][1] + a, cells[k][2] + b
                        if r8 >= 0 and c8 >= 0 and r8 < 512 and c8 < 512 then
                            corridor[coarseKey(r8, c8)] = true
                        end
                    end
                end
                tick(ring)
            end
            job.ring = ring
            rs, cs, reason = fineSearch(job, look, corridor, sr, sc, gr, gc)
            if rs or reason == "limit" then
                break
            end
        end
    end
    if not rs then
        return finish(job, nil, reason or "nopath")
    end
    job.cells = #rs
    local keep = smooth(look, rs, cs)
    local path = {}
    addPoint(path, job.x1, job.y1)
    local sr0, sc0 = Wk.cellOf(job.x1, job.y1)
    local startSnapped = not (sr0 == rs[1] and sc0 == cs[1])
    local gr0, gc0 = Wk.cellOf(job.x2, job.y2)
    local goalSnapped = not (gr0 == rs[#rs] and gc0 == cs[#cs])
    for k = 1, #keep do
        local index = keep[k]
        local isFirst, isLast = index == 1, index == #rs
        if (not isFirst or startSnapped) and (not isLast or goalSnapped) then
            local x, y = Wk.worldOf(rs[index], cs[index])
            addPoint(path, x, y)
        end
    end
    addPoint(path, job.x2, job.y2)
    if #path < 4 then
        path[3], path[4] = job.x2, job.y2
    end
    return finish(job, path, nil)
end

function Wk.ensureDriver()
    if Wk.driver or type(CreateFrame) ~= "function" or type(UIParent) ~= "table" then
        return Wk.driver
    end
    local frame = CreateFrame("Frame", nil, UIParent)
    frame:SetScript("OnUpdate", function()
        local ok, err = pcall(Wk.step)
        if not ok then
            Wk.remember(err)
        end
    end)
    frame:Hide()
    Wk.driver = frame
    return frame
end

function Wk.setDriverShown(shown)
    local frame = Wk.driver
    if not frame then
        return
    end
    if shown then
        frame:Show()
    else
        frame:Hide()
    end
end

local function notify(job)
    if type(job.callback) == "function" then
        local ok, err = pcall(job.callback, job)
        if not ok then
            Wk.remember(err)
        end
    end
end

function Wk.step(budgetMs)
    local first = Wk.queue[1]
    local budget = Wk.numberOrNil(budgetMs) or (first and first.budget) or Wk.BUDGET_MS
    if budget < 0 then
        budget = 0
    end
    local start = Wk.now()
    Wk.sliceStart = start
    Wk.sliceBudget = budget
    Wk.sliceUnits = 0
    Wk.sliceLimit = math.max(1, floor(budget * Wk.UNITS_PER_MS))
    while true do
        local job = Wk.queue[1]
        if not job then
            Wk.sliceStart = nil
            Wk.setDriverShown(false)
            return false
        end
        if not job.co then
            job.co = coroutine.create(runJob)
        end
        local before = Wk.now()
        local ok, err = coroutine.resume(job.co, job)
        local after = Wk.now()
        if before and after then
            job.ms = job.ms + (after - before)
        end
        if not ok then
            Wk.remember(err)
            finish(job, nil, "nopath")
        elseif not job.done and coroutine.status(job.co) == "dead" then
            finish(job, nil, "nopath")
        end
        if job.done then
            job.co = nil
            table.remove(Wk.queue, 1)
            Wk.last = job
            notify(job)
        else
            Wk.sliceStart = nil
            return true
        end
        if start then
            local now = Wk.now()
            if now and now - start >= budget then
                Wk.sliceStart = nil
                return #Wk.queue > 0
            end
        end
    end
end

function Wk.request(instanceID, x1, y1, x2, y2, callback, budgetMs)
    Wk.nextId = Wk.nextId + 1
    local job = { done = false, path = nil, fallback = nil, nodes = 0, ms = 0, id = Wk.nextId }
    local budget = Wk.numberOrNil(budgetMs)
    if budget and budget > 0 then
        job.budget = budget
    end
    job.instance = Wk.numberOrNil(instanceID)
    job.x1, job.y1 = Wk.numberOrNil(x1), Wk.numberOrNil(y1)
    job.x2, job.y2 = Wk.numberOrNil(x2), Wk.numberOrNil(y2)
    if type(callback) == "function" then
        job.callback = callback
    end
    if not job.instance or not Wk.hasData(job.instance) then
        finish(job, nil, "nodata")
    elseif not job.x1 or not job.y1 then
        finish(job, nil, "start")
    elseif not job.x2 or not job.y2 then
        finish(job, nil, "goal")
    end
    if job.done then
        Wk.last = job
        notify(job)
        return job
    end
    Wk.queue[#Wk.queue + 1] = job
    Wk.ensureDriver()
    Wk.setDriverShown(true)
    return job
end

function Wk.releaseWork()
    if #Wk.queue > 0 or not Wk.workUsed then
        return false
    end
    Wk.work = { g = {}, came = {}, hk = {}, hf = {}, nk = {}, nc = {} }
    Wk.workUsed = false
    return true
end

function Wk.cancel(job)
    if type(job) ~= "table" or job.done then
        return false
    end
    for index = #Wk.queue, 1, -1 do
        if Wk.queue[index] == job then
            table.remove(Wk.queue, index)
        end
    end
    job.co = nil
    job.cancelled = true
    job.done = true
    if #Wk.queue == 0 then
        Wk.setDriverShown(false)
    end
    return true
end

function Wk.debugInfo()
    local lines = {}
    local data = Wk.data()
    local instances, tiles = 0, 0
    if data then
        for _, list in pairs(data) do
            if type(list) == "table" then
                instances = instances + 1
                for _ in pairs(list) do
                    tiles = tiles + 1
                end
            end
        end
    end
    lines[#lines + 1] = string.format("MapWalk build %s, %d instances, %d tiles", tostring(ns.mapWalkBuild or "-"), instances, tiles)
    lines[#lines + 1] = string.format("cache %d/%d tiles, %d coarse, queue %d", Wk.tileCount, Wk.CACHE_MAX, Wk.coarseCount, #Wk.queue)
    local job = Wk.last
    if job then
        lines[#lines + 1] = string.format("last job #%d: %s, nodes %d, %.1f ms, length %.0f yd, points %d, fallback %s",
            job.id, tostring(job.level or "-"), job.nodes or 0, job.ms or 0, job.length or 0,
            job.path and floor(#job.path / 2) or 0, tostring(job.fallback or "-"))
    else
        lines[#lines + 1] = "last job: -"
    end
    if Wk.lastError then
        lines[#lines + 1] = "error: " .. Wk.lastError
    end
    return lines
end
