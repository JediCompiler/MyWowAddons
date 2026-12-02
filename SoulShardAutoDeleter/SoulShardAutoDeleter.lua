-- Soul Shard Auto Deleter: keeps a Warlock's Soul Shards at or below a number you choose.
--
-- Blizzard only lets an addon delete an item in response to a real key press or mouse click (one item per
-- input), so deletion cannot run silently in the background. This addon uses that rule instead of fighting it:
-- every key press or click on the game world removes ONE excess Soul Shard, so the extras disappear as you play.
--
-- Not a Warlock: the file stops right here. No frames, no events, no hooks, no settings page.
if select(2, UnitClass("player")) ~= "WARLOCK" then return end

local SOUL_SHARD_ITEM_ID = 6265
local MAX_CAP = 256
-- Gem item sounds the game plays around a shard being lifted out of / dropped into a bag slot (Wowhead sound IDs):
-- 567568 = "PickUpGems" (kit 1221), 567574 = "PutDownGems" (kit 1204). Only muted for the moment of a delete.
local GEM_SOUND_FILES = { 567568, 567574 }

-- Saved settings: db.cap (number), db.enabled, db.quietGlint, db.quietChat, and since 1.1.0 db.keepSoulBag
-- and db.quietGlint (default on), db.lootOnly, db.fullOnly, db.dciSkip, db.capFromSoulBag (default off), and the
-- count db.deletedTotal.
local DEFAULT_CAP = 20 -- 1.1.0 (players: "installing should be enabling"): works without any setup
-- WoW replaces SoulShardAutoDeleterDB with the saved copy AFTER this file has run, so the real table is only
-- picked up when ADDON_LOADED fires below. Everything reads `db` at call time, so it follows the swap.
-- 1.1.0 fix (settings not kept after /reload when another add-on loaded this one early): the saved table is
-- picked up on ADDON_LOADED and, as a safety net, again at PLAYER_LOGIN if that was missed.
local db = {}
local loader = CreateFrame("Frame")
loader:RegisterEvent("ADDON_LOADED")
loader:RegisterEvent("PLAYER_LOGIN")
loader:SetScript("OnEvent", function(self, event, addonName)
    if event == "ADDON_LOADED" and addonName ~= "SoulShardAutoDeleter" then return end
    if event == "PLAYER_LOGIN" and db == SoulShardAutoDeleterDB then return end
    SoulShardAutoDeleterDB = SoulShardAutoDeleterDB or {}
    db = SoulShardAutoDeleterDB
    -- never picked a number (a new install, or someone who thought it was broken): keep 20, on
    if db.cap == nil then
        db.cap = DEFAULT_CAP
        db.enabled = true
    end
    if db.keepSoulBag == nil then db.keepSoulBag = true end
    -- 1.1.0: the gem glint on every delete sounded like something was wrong; silenced unless you turned it off
    if db.quietGlint == nil then db.quietGlint = true end
    self:UnregisterAllEvents()
    if self.refreshPanel then self.refreshPanel() end
end)

local function active()
    return db.enabled and db.cap ~= nil
end

local function say(text)
    print("|cffa335eeSoul Shard Auto Deleter:|r " .. text)
end

-- 1.1.0 (players: "with a soul pouch in the 5th / reagent bag slot it stops deleting"): every bag you carry is
-- counted, the 5th (reagent) slot too; up to 1.0.1 only the backpack and bags 1-4 were. The last bag is the highest
-- of the game's own counts, as player aloftpanda's fix in the comments does.
local function lastBag()
    local last = 4
    for _, n in ipairs({ NUM_TOTAL_EQUIPPED_BAG_SLOTS, NUM_BAG_SLOTS, NUM_BAG_FRAMES }) do
        n = tonumber(n)
        if n and n > last then last = n end
    end
    return last
end

-- a Soul Bag (any special bag: only certain items fit in it)
local function isSpecialBag(bag)
    if bag == 0 then return false end
    local _, family = C_Container.GetContainerNumFreeSlots(bag)
    return family ~= nil and family ~= 0
end

-- total Soul Shards carried (every bag), and the shard to delete: one in a normal bag first; one in a Soul Bag only
-- when none is left in normal bags and "Keep my Soul Bag full" is off
local function findShards()
    local total, pick, soulPick = 0, nil, nil
    for bag = 0, lastBag() do
        local special = isSpecialBag(bag)
        for slot = 1, C_Container.GetContainerNumSlots(bag) or 0 do
            local info = C_Container.GetContainerItemInfo(bag, slot)
            -- a locked slot is an item that is mid-action (attached to a mail or trade, being moved): it is about to
            -- leave your bags, so it neither counts toward your total nor is ever picked for deletion
            if info and info.itemID == SOUL_SHARD_ITEM_ID and not info.isLocked then
                local count = info.stackCount or 1
                total = total + count
                if special then
                    if not soulPick then soulPick = { bag, slot, count } end
                elseif not pick then
                    pick = { bag, slot, count }
                end
            end
        end
    end
    if not pick and not db.keepSoulBag then pick = soulPick end
    if not pick then return total end
    return total, pick[1], pick[2], pick[3]
end

-- 1.1.0 (idea from Warlock Shard Manager): "Keep what my Soul Bag holds" uses the Soul Bags' total size as the number
-- (a 14-slot pouch keeps 14, a 32-slot bag 32), so swapping bags needs no setting. No Soul Bag: your own number.
local function soulBagSize()
    local size = 0
    for bag = 1, lastBag() do
        if isSpecialBag(bag) then size = size + (C_Container.GetContainerNumSlots(bag) or 0) end
    end
    return size
end
local function effectiveCap()
    if db.capFromSoulBag then
        local size = soulBagSize()
        if size > 0 then return size, true end
    end
    return db.cap, false
end

-- this session's deletes (the all-time count is db.deletedTotal)
local deletedSession = 0

-- free slots in normal bags (a Soul Bag can't take loot)
local function freeNormalSlots()
    local free = 0
    for bag = 0, lastBag() do
        local count, family = C_Container.GetContainerNumFreeSlots(bag)
        if family == 0 and count then free = free + count end
    end
    return free
end

-- "Only delete while looting": the loot window is open, or it opened / the game said "bags full" moments ago
local LOOT_WINDOW = 4
local lootUntil = 0
local function looting()
    if LootFrame and LootFrame.IsVisible and LootFrame:IsVisible() then return true end
    return GetTime() < lootUntil
end

-- Windows where you are moving items around with key presses and clicks (taking mail, trading, banking, buying,
-- auctions). Deleting there could remove shards you just collected or are about to send, so it waits.
local BUSY_WINDOWS = { "MailFrame", "SendMailFrame", "InboxFrame", "TradeFrame", "BankFrame", "MerchantFrame",
    "AuctionFrame", "AuctionHouseFrame", "GuildBankFrame", "VoidStorageFrame" }
local function inItemWindow()
    for _, name in ipairs(BUSY_WINDOWS) do
        local frame = _G[name]
        -- IsVisible, not IsShown: a child frame (InboxFrame, SendMailFrame) stays "shown" while its parent is closed
        if frame and frame.IsVisible and frame:IsVisible() then return name end
    end
    return nil
end

-- 1.1.1: Delete Cheapest Item asks "Delete this item?" in a pop-up. While that pop-up is up, a key press (Enter
-- accepts it) must not be spent on a Soul Shard: the game allows one delete per key press or click, and deleting
-- a shard first can also empty the very slot Delete Cheapest Item is about to delete. So it waits.
local function dciConfirming()
    for i = 1, 4 do
        local popup = _G["StaticPopup" .. i]
        if popup and popup:IsVisible() and type(popup.which) == "string" and popup.which:find("^DCI") then return true end
    end
    return false
end

local lastDelete = 0
local function why(reason) if db.debug then say("debug: " .. reason) end end
local function deleteOneExcessShard()
    if not active() then return why("inactive") end
    if InCombatLockdown() then return why("combat") end   -- never during combat
    local busy = inItemWindow()
    if busy then return why("item window open: " .. busy) end -- not while at the mailbox, bank, vendor, trade, auctions
    if dciConfirming() then return why("Delete Cheapest Item is asking to delete an item") end
    if GetTime() - lastDelete < 0.5 then return end        -- let the bags update between deletions
    if CursorHasItem() then return why("cursor holds item") end -- never interfere with something you are holding

    if db.lootOnly and not looting() then return why("only while looting") end
    if db.fullOnly and freeNormalSlots() > 0 then return why("bags not full") end

    local total, bag, slot, stack = findShards()
    local cap = effectiveCap()
    if total <= cap then return end
    if not bag then return why("the only shards left are in a Soul Bag (kept full)") end

    lastDelete = GetTime()
    -- Optional: silence the gem pick-up / put-down glints for this one delete only, so normal gem and bag sounds
    -- the rest of the time are untouched. They are unmuted again one second later.
    if db.quietGlint then
        for _, file in ipairs(GEM_SOUND_FILES) do pcall(MuteSoundFile, file) end
        C_Timer.After(1, function()
            for _, file in ipairs(GEM_SOUND_FILES) do pcall(UnmuteSoundFile, file) end
        end)
    end
    if stack > 1 then
        -- shards are stacked here: split exactly ONE off the stack onto the cursor. The bag info does not update in
        -- the same frame as the split, so it cannot be re-read to verify; the cursor check below is the safety net.
        C_Container.SplitContainerItem(bag, slot, 1)
    else
        C_Container.PickupContainerItem(bag, slot)
    end
    local cursorType, cursorItemID = GetCursorInfo()
    why("cursor after pickup: " .. tostring(cursorType) .. " " .. tostring(cursorItemID))
    if cursorType == "item" and cursorItemID == SOUL_SHARD_ITEM_ID then
        DeleteCursorItem()
        deletedSession = deletedSession + 1
        db.deletedTotal = (db.deletedTotal or 0) + 1
        if not db.quietChat then
            say(string.format("deleted 1 Soul Shard (%d -> %d, keeping %d)", total, total - 1, cap))
        end
    elseif cursorType then
        ClearCursor()                                      -- not a shard after all: put it back untouched
    end
end

-- Any key press (it still reaches the game) or click on the game world is the input that allows one deletion.
local keys = CreateFrame("Frame", nil, UIParent)
keys:EnableKeyboard(true)
keys:SetPropagateKeyboardInput(true)
keys:SetScript("OnKeyDown", deleteOneExcessShard)
WorldFrame:HookScript("OnMouseDown", deleteOneExcessShard)
-- a click on a loot window item is an input too (this runs inside that click)
-- Fix 2026-11-27 (error inbox: "SoulShardAutoDeleter tried DeleteCursorItem() (ADDON_ACTION_BLOCKED)"): auto loot
-- and fast-loot add-ons call LootSlot from an event, with no click, and the delete was blocked there. Only a
-- LootSlot made while the mouse is over the open loot window (a real click on it) counts now.
-- Revert: restore %LOCALAPPDATA%\Temp\SoulShardAutoDeleter.lua.bak-20261127-lootslot.
hooksecurefunc("LootSlot", function()
    if LootFrame and LootFrame:IsVisible() and LootFrame:IsMouseOver() then deleteOneExcessShard() end
end)

local lootEvents = CreateFrame("Frame")
lootEvents:RegisterEvent("LOOT_OPENED")
lootEvents:RegisterEvent("UI_ERROR_MESSAGE")
lootEvents:SetScript("OnEvent", function(_, event, _, message)
    if event == "LOOT_OPENED" or message == ERR_INV_FULL then lootUntil = GetTime() + LOOT_WINDOW end
end)

-- Delete Cheapest Item (its "Updated for Forever" and "Reloaded" versions too) lists items up to green quality by
-- default, and a Soul Shard (white, no sell price) is always its cheapest. "Leave my Soul Shards out" adds them
-- to its own ignore list and takes them out again when unticked (only if this add-on put them there).
-- 1.1.1 (player: "Doesn't work with Delete Cheapest Item", the day after its 2026-11-28 update): Delete Cheapest
-- Item Reloaded moved that list. It was DCI_DB.IgnoredItems (older still: the global DCI_IgnoredItems); since its
-- profiles update it is DCI_CharDB.IgnoredItems, and DCI_DB is only read once, to carry old settings over. This
-- add-on kept writing the old list, so the checkbox did nothing any more, and on a fresh install it was grayed
-- out. Now every list that exists is kept in step: the new one, and the old ones for older versions.
local function dciLoaded()
    return C_AddOns and C_AddOns.IsAddOnLoaded and C_AddOns.IsAddOnLoaded("DeleteCheapestItem") and true or false
end
-- 1.1.1 safeguard (owner: "create a safeguard so this never happens during the next update"). Two parts:
--   1. Finding the list no longer depends on one fixed name. Besides the places known today, every saved
--      table of Delete Cheapest Item (a global whose name starts with "DCI_") is searched for a list called
--      IgnoredItems, also one level down and inside its profile tables (profiles / char / global / realm,
--      the shapes its settings library uses). So if a later update moves the list into a profile or another
--      of its tables, it is still found and kept in step.
--   2. If Delete Cheapest Item is loaded and NO list can be found at all (it renamed the list, or stores it
--      some new way), the checkbox says so in its text and one chat line says it once per version, instead
--      of looking ticked while doing nothing. /ssad status reports what was found.
-- A list is only ever created in the two known places; anywhere else an existing list is used as it is.
local function dciLists()
    local lists, seen = {}, {}
    local function take(list)
        if type(list) == "table" and not seen[list] then
            seen[list] = true
            lists[#lists + 1] = list
        end
    end
    local function add(holder) -- one at a time: a list of the two would stop at the first missing one
        if type(holder) == "table" then
            holder.IgnoredItems = holder.IgnoredItems or {}
            take(holder.IgnoredItems)
        end
    end
    add(DCI_CharDB)
    add(DCI_DB)
    take(DCI_IgnoredItems)
    -- anywhere else in its saved tables: an existing list only
    local function look(t, depth)
        if type(t) ~= "table" then return end
        take(rawget(t, "IgnoredItems"))
        if depth >= 3 then return end
        for key, value in pairs(t) do
            if type(value) == "table" and (depth > 0 or key == "profiles" or key == "char" or key == "global"
                or key == "realm" or key == "profile" or key == "Character") then
                look(value, depth + 1)
            end
        end
    end
    for name, value in pairs(_G) do
        if type(name) == "string" and name:find("^DCI_") and type(value) == "table" then look(value, 0) end
    end
    return lists
end
-- Delete Cheapest Item is loaded but its list can't be found anywhere: an update changed how it is kept
local function dciBroken()
    return dciLoaded() and #dciLists() == 0
end
local function dciVersion()
    local get = C_AddOns and C_AddOns.GetAddOnMetadata
    return get and get("DeleteCheapestItem", "Version") or "?"
end
local function dciWarn()
    if not (db.dciSkip and dciBroken()) then return end
    local version = dciVersion()
    if db.dciWarned == version then return end -- once per version of that add-on
    db.dciWarned = version
    say("Delete Cheapest Item " .. version .. " keeps its ignore list in a new way this version can't reach, so \"leave my Soul Shards out of its list\" can't work right now. Your shards are still kept at your number here. Please check for a Soul Shard Auto Deleter update, or add Soul Shard to its Ignored Items by hand.")
end
local function syncDCI()
    if not dciLoaded() then return end
    local lists = dciLists()
    if #lists == 0 then return end -- its saved tables are not there yet: the timed calls below try again
    local had = false
    for _, list in ipairs(lists) do
        local found = false
        for i = #list, 1, -1 do
            if list[i] == SOUL_SHARD_ITEM_ID then
                found, had = true, true
                if not db.dciSkip and db.dciAdded then table.remove(list, i) end
            end
        end
        if db.dciSkip and not found then
            table.insert(list, SOUL_SHARD_ITEM_ID)
            db.dciAdded = true
        end
    end
    if not db.dciSkip and had and db.dciAdded then db.dciAdded = nil end
end
-- at login, and again a little later: Delete Cheapest Item carries its old settings over the first time it runs,
-- which replaces its list; the later calls put the Soul Shard back in if that happened after the first one
EventUtil.RegisterOnceFrameEventAndCallback("PLAYER_ENTERING_WORLD", function()
    syncDCI()
    C_Timer.After(3, syncDCI)
    C_Timer.After(10, function() syncDCI() dciWarn() end) -- by now its saved tables are in: say so if the list is nowhere
end)

-- ---------------------------------------------------------------------------------------------------------
-- Settings page: Game Menu > Options > AddOns > Soul Shard Auto Deleter  (or /ssad)
-- ---------------------------------------------------------------------------------------------------------
local panel = CreateFrame("Frame")
panel.name = "Soul Shard Auto Deleter"

local title = panel:CreateFontString(nil, "ARTWORK", "GameFontNormalHuge")
title:SetPoint("TOPLEFT", 16, -16)
title:SetText("Soul Shard Auto Deleter")

local help = panel:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
help:SetPoint("TOPLEFT", title, "BOTTOMLEFT", 0, -8)
help:SetWidth(520)
help:SetJustifyH("LEFT")
help:SetText("Choose how many Soul Shards to keep (20 to start). Extra shards are deleted automatically "
    .. "as you play: one for each key press or click, never during combat.")

local label = panel:CreateFontString(nil, "ARTWORK", "GameFontNormal")
label:SetPoint("TOPLEFT", help, "BOTTOMLEFT", 0, -24)
label:SetText("Keep at most")

-- The number is shown as plain text between four buttons (-10, -1, +1, +10). A typed-in box would not display the
-- saved number in this client, text on a label always does.
local stepCap -- assigned below, once setCap exists
local function stepButton(text, delta, anchor, gap)
    local button = CreateFrame("Button", nil, panel, "UIPanelButtonTemplate")
    button:SetSize(46, 24)
    button:SetText(text)
    button:SetPoint("LEFT", anchor, "RIGHT", gap, 0)
    button:SetScript("OnClick", function() stepCap(delta) end)
    return button
end
local minus10 = stepButton("-10", -10, label, 14)
local minus1 = stepButton("-1", -1, minus10, 4)
local valueText = panel:CreateFontString(nil, "ARTWORK", "GameFontNormalHuge")
valueText:SetPoint("LEFT", minus1, "RIGHT", 10, 0)
valueText:SetWidth(84)
valueText:SetJustifyH("CENTER")
local plus1 = stepButton("+1", 1, valueText, 10)
local plus10 = stepButton("+10", 10, plus1, 4)

local unit = panel:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
unit:SetPoint("LEFT", plus10, "RIGHT", 12, 0)
unit:SetText("Soul Shards (0 to " .. MAX_CAP .. ")")

local enable = CreateFrame("CheckButton", nil, panel, "UICheckButtonTemplate")
enable:SetPoint("TOPLEFT", label, "BOTTOMLEFT", -4, -18)
local enableText = panel:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
enableText:SetPoint("LEFT", enable, "RIGHT", 2, 0)
enableText:SetText("Delete extra Soul Shards automatically")

-- two small optional extras, both off by default
local function extraOption(anchor, text, key)
    local box = CreateFrame("CheckButton", nil, panel, "UICheckButtonTemplate")
    box:SetPoint("TOPLEFT", anchor, "BOTTOMLEFT", 0, -4)
    box:SetScript("OnClick", function(self) db[key] = self:GetChecked() and true or false end)
    -- after SetScript (which would drop it): labels that depend on the box update at once
    box:HookScript("OnClick", function() if panel.refresh then panel.refresh() end end)
    -- the label belongs to the box, so a hidden box hides its label too (1.1.0)
    local boxText = box:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
    boxText:SetPoint("LEFT", box, "RIGHT", 2, 0)
    boxText:SetText(text)
    box.key = key
    box.label = boxText -- 1.1.1: so a box can change its own text
    return box
end
local keepSoulBagBox = extraOption(enable, "Keep my Soul Bag full (delete from normal bags only)", "keepSoulBag")
local fromBagBox = extraOption(keepSoulBagBox, "Keep as many as my Soul Bag holds (instead of the number above)", "capFromSoulBag")
local lootOnlyBox = extraOption(fromBagBox, "Only delete while looting (not on every key press)", "lootOnly")
local fullOnlyBox = extraOption(lootOnlyBox, "Only delete when my bags are full (shards may fill the empty slots)", "fullOnly")
local quietGlintBox = extraOption(fullOnlyBox, "Silence the gem pick-up glint while a shard is deleted", "quietGlint")
local quietChatBox = extraOption(quietGlintBox, "Hide the chat message for each deleted shard", "quietChat")
local dciBox = extraOption(quietChatBox, "Delete Cheapest Item: leave my Soul Shards out of its list", "dciSkip")
dciBox:HookScript("OnClick", function() syncDCI() dciWarn() end)
local note = panel:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall")
note:SetPoint("TOPLEFT", dciBox, "BOTTOMLEFT", 4, -10) -- moved up under the last shown box in refresh()
note:SetWidth(540)
note:SetJustifyH("LEFT")
note:SetText("Your number counts every Soul Shard you carry: all bags, the 5th (reagent) bag slot and a Soul Bag. "
    .. "With \"Keep my Soul Bag full\" the extras come out of your normal bags and the Soul Bag is never touched.")

local function refresh()
    valueText:SetText(db.cap ~= nil and tostring(db.cap) or "-")
    enable:SetChecked(db.enabled and db.cap ~= nil)
    quietGlintBox:SetChecked(db.quietGlint == true)
    quietChatBox:SetChecked(db.quietChat == true)
    keepSoulBagBox:SetChecked(db.keepSoulBag == true)
    fromBagBox:SetChecked(db.capFromSoulBag == true)
    local cap, fromBag = effectiveCap()
    if fromBag then
        unit:SetText("Soul Shards (now " .. cap .. ": your Soul Bag's size)")
    elseif db.capFromSoulBag then
        unit:SetText("Soul Shards (no Soul Bag equipped: using this number)")
    else
        unit:SetText("Soul Shards (0 to " .. MAX_CAP .. ")")
    end
    lootOnlyBox:SetChecked(db.lootOnly == true)
    fullOnlyBox:SetChecked(db.fullOnly == true)
    dciBox:SetChecked(db.dciSkip == true)
    local dci = dciLoaded() and true or false
    dciBox:SetShown(dci)
    -- 1.1.1 safeguard: say it on the checkbox itself when Delete Cheapest Item's list can't be found
    if dciBox.label then
        dciBox.label:SetText(dciBroken() and "Delete Cheapest Item: leave my Soul Shards out of its list  |cffff6060(can't reach its list in this version)|r"
            or "Delete Cheapest Item: leave my Soul Shards out of its list")
    end
    -- gray out what does nothing right now (1.1.0): the boxes stay clickable, only dimmed, so they can be set
    -- ahead of time; the number buttons are switched off while the Soul Bag's size replaces the number
    local on = db.enabled and db.cap ~= nil
    local hasBag = soulBagSize() > 0
    local function dim(box, active) box:SetAlpha(active and 1 or 0.4) end
    dim(keepSoulBagBox, on and hasBag)
    dim(fromBagBox, on and hasBag)
    for _, box in ipairs({ lootOnlyBox, fullOnlyBox, quietGlintBox, quietChatBox, dciBox }) do dim(box, on) end
    for _, b in ipairs({ minus10, minus1, plus1, plus10 }) do b:SetEnabled(not fromBag) end
    valueText:SetAlpha(fromBag and 0.4 or 1)
    note:ClearAllPoints()
    note:SetPoint("TOPLEFT", dci and dciBox or quietChatBox, "BOTTOMLEFT", 4, -10)
end

-- choosing a number turns it on, so "pick a number, done" is all a new user needs
local function setCap(value, quiet)
    value = math.max(0, math.min(MAX_CAP, math.floor(value)))
    db.cap = value
    db.enabled = true
    refresh()
    if not quiet then say(string.format("keeping at most %d Soul Shards. Extras are deleted as you play.", value)) end
end

stepCap = function(delta) setCap((db.cap or 0) + delta, true) end

enable:SetScript("OnClick", function(self)
    if self:GetChecked() and db.cap == nil then
        self:SetChecked(false)
        say("pick a number first.")
        return
    end
    db.enabled = self:GetChecked() and true or false
    refresh()
end)

panel:SetScript("OnShow", refresh)
panel.refresh = refresh
-- a Soul Bag equipped or taken off while the page is open: the grayed-out options follow
panel:RegisterEvent("BAG_UPDATE_DELAYED")
panel:SetScript("OnEvent", function(self) if self:IsShown() then refresh() end end)
loader.refreshPanel = refresh -- once the saved settings load, show them

local category
local ok, err = pcall(function()
    category = Settings.RegisterCanvasLayoutCategory(panel, panel.name)
    Settings.RegisterAddOnCategory(category)
end)
if not ok then say("could not create the settings page (" .. tostring(err) .. "). Use /ssad cap <number> instead.") end

SLASH_SOULSHARDAUTODELETER1 = "/ssad"
SlashCmdList["SOULSHARDAUTODELETER"] = function(message)
    local argument = strtrim(message or ""):lower()
    local number = argument:match("^cap%s+(%d+)$")
    if number then
        setCap(tonumber(number))
    elseif argument == "debug" then
        db.debug = not db.debug
        say("debug " .. (db.debug and "on" or "off"))
    elseif argument == "off" then
        db.enabled = false
        refresh()
        say("off.")
    elseif argument == "status" then
        -- a quick health check: what is saved, what you carry, and whether anything blocks a deletion right now
        local total, bag, slot, stack = findShards()
        local cap, fromBag = effectiveCap()
        say(string.format("keeping at most: %s | on: %s | shards carried (all bags): %d | next to delete: %s | free normal slots: %d | keep Soul Bag full: %s | only while looting: %s | only when bags full: %s | in combat: %s | deleted: %d this session, %d in all",
            tostring(cap) .. (fromBag and " (your Soul Bag's size)" or ""), tostring(db.enabled == true), total,
            bag and ("bag " .. bag .. " slot " .. slot .. " (stack " .. stack .. ")") or "none",
            freeNormalSlots(), tostring(db.keepSoulBag == true), tostring(db.lootOnly == true),
            tostring(db.fullOnly == true), tostring(InCombatLockdown() and true or false),
            deletedSession, db.deletedTotal or 0))
        -- 1.1.1 safeguard: what was found of Delete Cheapest Item
        if dciLoaded() then
            local lists, inLists = dciLists(), 0
            for _, list in ipairs(lists) do
                for _, id in ipairs(list) do if id == SOUL_SHARD_ITEM_ID then inLists = inLists + 1 break end end
            end
            say(string.format("Delete Cheapest Item %s | its ignore lists found: %d | Soul Shard in: %d | leave my shards out: %s",
                dciVersion(), #lists, inLists, tostring(db.dciSkip == true)))
        end
    elseif category then
        -- the game refuses to open the settings window in combat; it opens once the fight is over
        if InCombatLockdown() then
            say("settings open when this fight is over.")
            EventUtil.RegisterOnceFrameEventAndCallback("PLAYER_REGEN_ENABLED", function()
                Settings.OpenToCategory(category:GetID())
            end)
        else
            Settings.OpenToCategory(category:GetID())
        end
    else
        say("/ssad cap <number> to set how many to keep, /ssad off to stop.")
    end
end
