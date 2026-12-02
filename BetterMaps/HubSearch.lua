local ADDON, ns = ...
local L = ns.L

local S = {}
ns.hubSearch = S

local find, sub, gsub, gmatch, format = string.find, string.sub, string.gsub, string.gmatch, string.format
local max, min, floor = math.max, math.min, math.floor

S.DELAY = 0.15
S.MAX_ROWS = 8
S.ROW_HEIGHT = 50
S.LIST_WIDTH = 400
S.LIST_PAD = 4
S.BOX_WIDTH = 220
S.BOX_MIN_WIDTH = 120
S.MAX_LETTERS = 60
S.TIP_CHARS = 70
S.FLASH_TIME = 1.5
S.FLASH_IN = 0.2
S.FLASH_OUT = 0.5
S.FLASH_EDGE = 2
S.FLASH_INSET = 4
S.ICON = "Interface\\Common\\UI-Searchbox-Icon"
S.HEADER_HALF = 210
S.PLACES = {
    game = { x = -30, y = -1, height = 20 },
    classic = { x = -46, y = -9, height = 22 },
    flat = { x = -44, y = -7, height = 22 },
}
S.COLOR_LIST = { 0.05, 0.05, 0.06, 0.97 }
S.COLOR_EDGE = { 1, 0.82, 0, 0.6 }
S.COLOR_SELECTED = { 0.35, 0.28, 0.05, 0.75 }
S.COLOR_HINT = { 0.6, 0.6, 0.6 }
S.COLOR_TIP = { 0.5, 0.5, 0.5 }
S.COLOR_NONE = { 0.7, 0.7, 0.7 }

S.index = nil
S.results = {}
S.words = {}
S.rows = {}
S.count = 0
S.selected = 0
S.pending = false
S.due = 0
S.box = nil
S.list = nil
S.flashFrame = nil
S.flashTime = 0

S.ASCII = {}
S.FOLD = {}
S.FOLD_UMLAUT = {}
S.LATIN = {
    "a", "a", "a", "a", "a", "a", "ae", "c", "e", "e", "e", "e", "i", "i", "i", "i",
    "d", "n", "o", "o", "o", "o", "o", false, "o", "u", "u", "u", "u", "y", "th", "ss",
}
S.UMLAUTS = { [132] = "ae", [150] = "oe", [156] = "ue", [164] = "ae", [182] = "oe", [188] = "ue" }
do
    local char = string.char
    for code = 65, 90 do
        S.ASCII[char(code)] = char(code + 32)
    end
    for offset = 0, 63 do
        local base = S.LATIN[(offset % 32) + 1]
        if offset == 63 then
            base = "y"
        end
        if base then
            S.FOLD["\195" .. char(128 + offset)] = base
        end
    end
    for code = 144, 159 do
        S.FOLD["\208" .. char(code)] = "\208" .. char(code + 32)
    end
    for code = 160, 175 do
        S.FOLD["\208" .. char(code)] = "\209" .. char(code - 32)
    end
    S.FOLD["\208\129"] = "\209\145"
    S.FOLD["\197\146"] = "oe"
    S.FOLD["\197\147"] = "oe"
    for key, value in pairs(S.FOLD) do
        S.FOLD_UMLAUT[key] = value
    end
    for code, value in pairs(S.UMLAUTS) do
        S.FOLD_UMLAUT["\195" .. char(code)] = value
    end
end

local function hub()
    local H = ns.hub
    if type(H) == "table" then
        return H
    end
    return nil
end

local function fail(err)
    local H = hub()
    if H and type(H.fail) == "function" then
        H.fail(err)
    end
end

local function safe(fn)
    return function(...)
        local ok, err = pcall(fn, ...)
        if not ok then
            fail(err)
        end
    end
end

local function now()
    if type(GetTime) == "function" then
        local ok, value = pcall(GetTime)
        if ok and type(value) == "number" and not (type(ns.isSecret) == "function" and ns.isSecret(value)) then
            return value
        end
    end
    return 0
end

function S.plain(text)
    if type(text) ~= "string" then
        return ""
    end
    text = gsub(text, "|c%x%x%x%x%x%x%x%x", "")
    text = gsub(text, "|r", "")
    text = gsub(text, "|n", " ")
    text = gsub(text, "%s+", " ")
    return (string.match(text, "^%s*(.-)%s*$")) or ""
end

function S.normalize(text, umlauts)
    if type(text) ~= "string" or text == "" then
        return ""
    end
    text = gsub(text, "[A-Z]", S.ASCII)
    text = gsub(text, "[\195\197\208][\128-\191]", umlauts and S.FOLD_UMLAUT or S.FOLD)
    return text
end

function S.haystack(text)
    local plain = S.normalize(text)
    local spelled = S.normalize(text, true)
    if spelled == plain then
        return plain
    end
    return plain .. " " .. spelled
end

function S.snippet(text)
    if text == "" then
        return ""
    end
    local count, cut = 0, nil
    for position in gmatch(text, "()[%z\1-\127\194-\244][\128-\191]*") do
        count = count + 1
        if count > S.TIP_CHARS then
            cut = position
            break
        end
    end
    if not cut then
        return text
    end
    local head = gsub(sub(text, 1, cut - 1), "%s+$", "")
    return head .. "\226\128\166"
end

function S.optionWords(entry, H)
    if entry.kind ~= "choice" or entry.options == nil then
        return ""
    end
    local list = H.optionList(entry.options)
    local parts = {}
    for index = 1, #list do
        local option = list[index]
        if type(option) == "table" and type(option.text) == "string" then
            parts[#parts + 1] = option.text
        end
    end
    return table.concat(parts, " ")
end

function S.primaryPlacement(H, entry)
    local home = H.homeOf(entry)
    local first
    for index = 1, #H.placements do
        local placement = H.placements[index]
        if placement.var == entry.var then
            if placement.page == home then
                return placement
            end
            first = first or placement
        end
    end
    return first
end

function S.buildPages(H)
    if not H.window then
        return
    end
    local order = H.pageOrder()
    for index = 1, #order do
        local key = order[index]
        if not H.builtPages[key] then
            H.buildPage(key)
        end
    end
end

function S.buildIndex()
    local H = hub()
    if not H then
        return nil
    end
    S.buildPages(H)
    local index = {}
    local order = H.pageOrder()
    for position = 1, #order do
        local key = order[position]
        local title = S.plain(H.pageTitle(key))
        index[#index + 1] = { page = key, isPage = true, label = title, hint = L.HUB_SEARCH_OPEN_PAGE, tip = "",
            nLabel = S.haystack(title), nSpelled = S.normalize(title, true), nPlace = S.haystack(title), nTip = "" }
    end
    local registry = H.registry()
    for position = 1, #registry do
        local entry = registry[position]
        if type(entry) == "table" and type(entry.var) == "string" then
            local placement = S.primaryPlacement(H, entry)
            local page = placement and placement.page or H.homeOf(entry)
            local section = placement and S.plain(placement.section) or ""
            local label = S.plain(H.entryLabel(entry))
            local tip = S.plain(H.entryTip(entry))
            local pageTitle = S.plain(H.pageTitle(page))
            local hint = pageTitle
            if section ~= "" and section ~= pageTitle then
                hint = format(L.HUB_SEARCH_HINT, pageTitle, section)
            end
            index[#index + 1] = { var = entry.var, page = page, section = section, label = label, hint = hint,
                tip = S.snippet(tip), nLabel = S.haystack(label),
                nSpelled = S.normalize(label, true), nPlace = S.haystack(pageTitle .. " " .. section),
                nTip = S.haystack(tip .. " " .. S.optionWords(entry, H)) }
        end
    end
    for position = 1, #index do
        index[position].order = position
    end
    S.index = index
    return index
end

function S.ensureIndex()
    return S.index or S.buildIndex()
end

local function compareResults(a, b)
    if a.tier ~= b.tier then
        return a.tier < b.tier
    end
    return a.order < b.order
end

function S.tierOf(item, words, phrase)
    local tier = 0
    for position = 1, #words do
        local word = words[position]
        local best
        if find(item.nLabel, word, 1, true) then
            best = 2
        elseif find(item.nPlace, word, 1, true) then
            best = 3
        elseif find(item.nTip, word, 1, true) then
            best = 4
        else
            return nil
        end
        if best > tier then
            tier = best
        end
    end
    if tier == 2 and (sub(item.nLabel, 1, #phrase) == phrase or sub(item.nSpelled, 1, #phrase) == phrase) then
        tier = 1
    end
    return tier
end

function S.search(text)
    local results, words = S.results, S.words
    wipe(results)
    wipe(words)
    local needle = S.normalize(text)
    for word in gmatch(needle, "%S+") do
        words[#words + 1] = word
    end
    if #words == 0 then
        return 0
    end
    local phrase = table.concat(words, " ")
    local index = S.ensureIndex()
    if not index then
        return 0
    end
    for position = 1, #index do
        local item = index[position]
        local tier = S.tierOf(item, words, phrase)
        if tier then
            item.tier = tier
            results[#results + 1] = item
        end
    end
    table.sort(results, compareResults)
    return #results
end

function S.text()
    local H = hub()
    if not S.box or not H then
        return ""
    end
    return H.boxText(S.box)
end

function S.refreshClear()
    local clear = S.clearButton
    if not clear then
        return
    end
    if S.text() ~= "" then
        clear:Show()
    else
        clear:Hide()
    end
end

function S.row(position)
    local row = S.rows[position]
    if row then
        return row
    end
    local H = hub()
    local list = S.list
    row = CreateFrame("Button", nil, list)
    row:SetHeight(S.ROW_HEIGHT)
    row:SetPoint("TOPLEFT", list, "TOPLEFT", S.LIST_PAD, -S.LIST_PAD - (position - 1) * S.ROW_HEIGHT)
    row:SetPoint("TOPRIGHT", list, "TOPRIGHT", -S.LIST_PAD, -S.LIST_PAD - (position - 1) * S.ROW_HEIGHT)
    row.mark = row:CreateTexture(nil, "BACKGROUND")
    row.mark:SetAllPoints(row)
    row.mark:SetColorTexture(S.COLOR_SELECTED[1], S.COLOR_SELECTED[2], S.COLOR_SELECTED[3], S.COLOR_SELECTED[4])
    row.mark:Hide()
    local width = S.LIST_WIDTH - 2 * S.LIST_PAD - 16
    row.label = H.text(row, H.FONT_LABEL)
    row.label:SetPoint("TOPLEFT", row, "TOPLEFT", 8, -5)
    H.oneLine(row.label, width)
    row.hint = H.text(row, H.FONT_DESC)
    row.hint:SetPoint("TOPLEFT", row.label, "BOTTOMLEFT", 0, -3)
    H.oneLine(row.hint, width)
    row.tip = H.text(row, H.FONT_DESC)
    row.tip:SetPoint("TOPLEFT", row.hint, "BOTTOMLEFT", 0, -2)
    H.oneLine(row.tip, width)
    row.position = position
    row:SetScript("OnEnter", safe(function(self)
        if self.item then
            S.select(self.position)
        end
    end))
    row:SetScript("OnClick", safe(function(self)
        if self.item then
            S.choose(self.item)
        end
    end))
    S.rows[position] = row
    return row
end

function S.paintSelection()
    for position = 1, #S.rows do
        local row = S.rows[position]
        if position == S.selected and row.item then
            row.mark:Show()
        else
            row.mark:Hide()
        end
    end
end

function S.select(position)
    if S.count == 0 then
        S.selected = 0
    else
        S.selected = max(1, min(position, S.count))
    end
    S.paintSelection()
end

function S.fillRow(row, item)
    row.item = item
    row.label:SetText(item.label)
    row.label:SetTextColor(1, 1, 1)
    row.hint:SetText(item.hint or "")
    row.hint:SetTextColor(S.COLOR_HINT[1], S.COLOR_HINT[2], S.COLOR_HINT[3])
    row.tip:SetText(item.tip or "")
    row.tip:SetTextColor(S.COLOR_TIP[1], S.COLOR_TIP[2], S.COLOR_TIP[3])
    row:Show()
end

function S.render(total)
    local list = S.list
    if not list then
        return
    end
    local shown = min(total, S.MAX_ROWS)
    S.count = shown
    local used = max(shown, 1)
    for position = 1, shown do
        S.fillRow(S.row(position), S.results[position])
    end
    if shown == 0 then
        local row = S.row(1)
        row.item = nil
        row.label:SetText(L.HUB_SEARCH_NONE)
        row.label:SetTextColor(S.COLOR_NONE[1], S.COLOR_NONE[2], S.COLOR_NONE[3])
        row.hint:SetText("")
        row.tip:SetText("")
        row:Show()
    end
    for position = used + 1, #S.rows do
        S.rows[position].item = nil
        S.rows[position]:Hide()
    end
    list:SetHeight(used * S.ROW_HEIGHT + 2 * S.LIST_PAD)
    S.selected = shown > 0 and 1 or 0
    S.paintSelection()
    if not list:IsShown() then
        list:Show()
        pcall(list.RegisterEvent, list, "GLOBAL_MOUSE_DOWN")
    end
end

function S.update()
    S.pending = false
    S.due = 0
    local text = S.text()
    if text == "" then
        S.close()
        return 0
    end
    local total = S.search(text)
    S.render(total)
    return total
end

function S.tick()
    if not S.pending then
        return
    end
    local rest = S.due - now()
    if rest > 0.001 and C_Timer and type(C_Timer.After) == "function"
        and pcall(C_Timer.After, rest, S.tickSafe) then
        return
    end
    S.update()
end
S.tickSafe = safe(S.tick)

function S.schedule()
    S.due = now() + S.DELAY
    if S.pending then
        return
    end
    S.pending = true
    if not (C_Timer and type(C_Timer.After) == "function" and pcall(C_Timer.After, S.DELAY, S.tickSafe)) then
        S.update()
    end
end

function S.textChanged()
    S.refreshClear()
    if S.text() == "" then
        S.pending = false
        S.close()
        return
    end
    S.schedule()
end

function S.close()
    local list = S.list
    S.count = 0
    S.selected = 0
    if list and list:IsShown() then
        list:Hide()
        pcall(list.UnregisterEvent, list, "GLOBAL_MOUSE_DOWN")
    end
end

function S.isOpen()
    return S.list ~= nil and S.list:IsShown() and true or false
end

function S.clear()
    S.pending = false
    if S.box then
        S.box:SetText("")
    end
    S.close()
    S.refreshClear()
end

function S.move(step)
    if not S.isOpen() or S.count == 0 then
        return
    end
    local position = S.selected + step
    if position < 1 then
        position = S.count
    elseif position > S.count then
        position = 1
    end
    S.select(position)
end

function S.enter()
    if S.pending then
        S.update()
    end
    if S.count > 0 then
        local item = S.results[S.selected > 0 and S.selected or 1]
        if item then
            S.choose(item)
            return
        end
    end
    if S.box then
        S.box:ClearFocus()
    end
end

function S.escape()
    S.clear()
    if S.box then
        S.box:ClearFocus()
    end
end

function S.globalClick()
    local list, box = S.list, S.box
    if not list or not list:IsShown() then
        return
    end
    local overList = list.IsMouseOver and list:IsMouseOver()
    local overBox = box and box.IsMouseOver and box:IsMouseOver()
    if not overList and not overBox then
        S.close()
    end
end

function S.flashEdges(frame)
    local size, inset = S.FLASH_EDGE, S.FLASH_INSET
    local specs = {
        { "TOPLEFT", -inset, inset, "TOPRIGHT", inset, inset - size },
        { "BOTTOMLEFT", -inset, -inset + size, "BOTTOMRIGHT", inset, -inset },
        { "TOPLEFT", -inset, inset, "BOTTOMLEFT", -inset + size, -inset },
        { "TOPRIGHT", inset - size, inset, "BOTTOMRIGHT", inset, -inset },
    }
    for position = 1, #specs do
        local spec = specs[position]
        local edge = frame:CreateTexture(nil, "OVERLAY")
        edge:SetPoint("TOPLEFT", frame, spec[1], spec[2], spec[3])
        edge:SetPoint("BOTTOMRIGHT", frame, spec[4], spec[5], spec[6])
        edge:SetColorTexture(1, 0.82, 0, 1)
    end
    local fill = frame:CreateTexture(nil, "BACKGROUND")
    fill:SetPoint("TOPLEFT", frame, "TOPLEFT", -inset, inset)
    fill:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", inset, -inset)
    fill:SetColorTexture(1, 0.82, 0, 0.12)
end

function S.flashStep(frame, elapsed)
    S.flashTime = S.flashTime + (type(elapsed) == "number" and elapsed or 0)
    local time = S.flashTime
    if time >= S.FLASH_TIME then
        S.stopFlash()
        return
    end
    local alpha = 1
    if time < S.FLASH_IN then
        alpha = time / S.FLASH_IN
    elseif time > S.FLASH_TIME - S.FLASH_OUT then
        alpha = (S.FLASH_TIME - time) / S.FLASH_OUT
    end
    frame:SetAlpha(max(0, min(1, alpha)))
end
S.flashUpdate = safe(S.flashStep)

function S.flash(target)
    if type(target) ~= "table" then
        return false
    end
    local parent = target:GetParent() or target
    local frame = S.flashFrame
    if not frame then
        frame = CreateFrame("Frame", nil, parent)
        S.flashEdges(frame)
        S.flashFrame = frame
    end
    frame:SetParent(parent)
    frame:ClearAllPoints()
    frame:SetPoint("TOPLEFT", target, "TOPLEFT", 0, 0)
    frame:SetPoint("BOTTOMRIGHT", target, "BOTTOMRIGHT", 0, 0)
    local level = target.GetFrameLevel and target:GetFrameLevel()
    if type(level) == "number" then
        frame:SetFrameLevel(level + 5)
    end
    frame.target = target
    S.flashTime = 0
    frame:SetAlpha(0)
    frame:Show()
    frame:SetScript("OnUpdate", S.flashUpdate)
    return true
end

function S.stopFlash()
    local frame = S.flashFrame
    if not frame then
        return
    end
    frame:SetScript("OnUpdate", nil)
    frame:Hide()
    frame.target = nil
    S.flashTime = 0
end

function S.placement(H, page, var)
    for index = 1, #H.placements do
        local placement = H.placements[index]
        if placement.var == var and placement.page == page and placement.item then
            return placement
        end
    end
    return nil
end

function S.reveal(page, var)
    local H = hub()
    if not H then
        return false
    end
    local placement = S.placement(H, page, var)
    if not placement then
        return false
    end
    local stack, item = placement.stack, placement.item
    if stack and not stack.width then
        H.layoutPage(page)
    end
    if stack and type(item.top) == "number" then
        stack.offset = max(0, floor(item.top - H.SECTION_HEIGHT))
        H.applyScroll(stack)
    end
    return S.flash(item.frame)
end

function S.choose(item)
    local H = hub()
    if type(item) ~= "table" or not H then
        return false
    end
    S.clear()
    if S.box then
        S.box:ClearFocus()
    end
    if H.isShown() then
        H.show(item.page)
    elseif not H.open(item.page) then
        return false
    end
    if item.var then
        S.reveal(item.page, item.var)
    end
    return true
end

function S.reset()
    S.close()
    S.stopFlash()
end

function S.languageChanged()
    S.index = nil
    S.clear()
    S.stopFlash()
    S.applyPlaceholder()
    S.layout()
end

function S.applyPlaceholder()
    local box = S.box
    if not box then
        return
    end
    local instructions = box.Instructions
    if box.styleKind == "game" and type(instructions) == "table" and type(instructions.SetText) == "function" then
        pcall(instructions.SetText, instructions, L.HUB_SEARCH_PLACEHOLDER)
    elseif box.placeholderLabel then
        box.placeholderLabel:SetText(L.HUB_SEARCH_PLACEHOLDER)
    end
end

function S.layout()
    local H = hub()
    local window = H and H.window
    local box = S.box
    if not box or not window then
        return
    end
    local width = S.BOX_WIDTH
    if window.mode == "classic" then
        local frame = window.frame
        local frameWidth = H.numberOrNil(H.pcallValue(frame.GetWidth, frame)) or H.WIDTH
        local place = S.PLACES.classic
        width = max(S.BOX_MIN_WIDTH, min(S.BOX_WIDTH, floor(frameWidth / 2 - S.HEADER_HALF + place.x - 8)))
    end
    box:SetWidth(width)
end

function S.decorate(box, H)
    if box.styleKind == "game" then
        S.clearButton = box.clearButton
    else
        local icon = box:CreateTexture(nil, "OVERLAY")
        icon:SetSize(14, 14)
        icon:SetPoint("LEFT", box, "LEFT", box.templated and 0 or 5, -1)
        H.applyIcon(icon, S.ICON)
        box.searchIcon = box.searchIcon or icon
        H.try(box, "SetTextInsets", box.templated and 16 or 22, 18, 0, 0)
        local clear = CreateFrame("Button", nil, box)
        clear:SetSize(16, 16)
        clear:SetPoint("RIGHT", box, "RIGHT", -3, 0)
        clear.label = H.text(clear, H.FONT_SMALL)
        clear.label:SetPoint("CENTER", clear, "CENTER", 0, 0)
        clear.label:SetText(L.MSG_CLOSE)
        local highlight = clear:CreateTexture(nil, "HIGHLIGHT")
        highlight:SetAllPoints(clear)
        highlight:SetColorTexture(1, 1, 1, 0.15)
        S.clearButton = clear
    end
    local clear = S.clearButton
    if type(clear) == "table" and type(clear.SetScript) == "function" then
        H.hookOrSet(clear, "OnClick", safe(function()
            S.clear()
        end))
        clear:Hide()
    else
        S.clearButton = nil
    end
end

function S.buildList(frame, box, H)
    local list = CreateFrame("Frame", nil, frame)
    H.try(list, "SetFrameStrata", "FULLSCREEN_DIALOG")
    H.try(list, "SetToplevel", true)
    list:SetWidth(S.LIST_WIDTH)
    list:SetHeight(S.ROW_HEIGHT + 2 * S.LIST_PAD)
    list:SetPoint("TOPRIGHT", box, "BOTTOMRIGHT", 0, -4)
    list:EnableMouse(true)
    H.fill(list, "BACKGROUND", S.COLOR_LIST)
    local color = S.COLOR_EDGE
    local edges = {
        { "TOPLEFT", "TOPRIGHT", true }, { "BOTTOMLEFT", "BOTTOMRIGHT", true },
        { "TOPLEFT", "BOTTOMLEFT", false }, { "TOPRIGHT", "BOTTOMRIGHT", false },
    }
    for position = 1, #edges do
        local spec = edges[position]
        local edge = list:CreateTexture(nil, "BORDER")
        edge:SetPoint(spec[1], list, spec[1], 0, 0)
        edge:SetPoint(spec[2], list, spec[2], 0, 0)
        if spec[3] then
            edge:SetHeight(1)
        else
            edge:SetWidth(1)
        end
        edge:SetColorTexture(color[1], color[2], color[3], color[4])
    end
    list:SetScript("OnEvent", safe(function(_, event)
        if event == "GLOBAL_MOUSE_DOWN" then
            S.globalClick()
        end
    end))
    list:Hide()
    return list
end

function S.attach(window, frame)
    local H = hub()
    if not H or type(window) ~= "table" or type(frame) ~= "table" then
        return false
    end
    local parent = window.titleBar or frame
    local box = H.stdInput(parent, S.MAX_LETTERS)
    local place = S.PLACES[window.mode] or S.PLACES.classic
    box:SetHeight(place.height)
    box:SetWidth(S.BOX_WIDTH)
    box:SetPoint("TOPRIGHT", frame, "TOPRIGHT", place.x, place.y)
    S.box = box
    window.searchBox = box
    S.decorate(box, H)
    H.placeholder(box, L.HUB_SEARCH_PLACEHOLDER)
    if box.placeholderLabel then
        box.placeholderLabel:ClearAllPoints()
        box.placeholderLabel:SetPoint("LEFT", box, "LEFT", box.templated and 16 or 22, 0)
    end
    H.hookOrSet(box, "OnTextChanged", safe(S.textChanged))
    H.hookOrSet(box, "OnEnterPressed", safe(S.enter))
    H.hookOrSet(box, "OnEscapePressed", safe(S.escape))
    H.hookOrSet(box, "OnArrowPressed", safe(function(_, key)
        if key == "DOWN" then
            S.move(1)
        elseif key == "UP" then
            S.move(-1)
        end
    end))
    S.list = S.buildList(frame, box, H)
    window.searchList = S.list
    S.layout()
    return true
end

function S.command(text)
    local H = hub()
    if not H then
        return false
    end
    if not H.isShown() and not H.open() then
        return false
    end
    local box = S.box
    if not box then
        return false
    end
    text = type(text) == "string" and (string.match(text, "^%s*(.-)%s*$") or "") or ""
    box:SetText(text)
    box:SetFocus()
    S.refreshClear()
    if text == "" then
        S.close()
        return true
    end
    S.update()
    return true
end
