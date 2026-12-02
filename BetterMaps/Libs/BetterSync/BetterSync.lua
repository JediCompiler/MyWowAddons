local MAJOR, MINOR = "BetterSync-1.0", 5

if type(LibStub) ~= "table" then
    return
end

local lib = LibStub:NewLibrary(MAJOR, MINOR)
if not lib then
    return
end

local P = {}
lib.private = P

P.MINOR = MINOR
P.AUTHOR = "Atommoehre"
P.MAX_BYTES = 255
P.MAX_PAYLOAD = 200
P.MAX_KEY = 32
P.MAX_KIND = 4
P.QUEUE_MAX = 500
P.RECEIVED_MAX = 20000
P.SENT_KEEP = 7 * 86400
P.ACK_WAIT = 60
P.MAX_TRIES = 3
P.ANNOUNCE_GAP = 600
P.ROSTER_GAP = 300
P.COLLECTOR_TTL = 900
P.BURST = 8
P.RATE = 4
P.PUMP_GAP = 0.25
P.TICK = 10
P.LOGIN_DELAY = 5
P.CONSENT_DELAY = 5
P.CONSENT_VERSION = 2
P.VERSION_DELAY = 15
P.VERSION_GAP = 1800
P.VERSION_REPLY_GAP = 300
P.ROSTER_CACHE = 60
P.FLUSH_MAX = 60
P.ACK_DELAY = 2
P.EARLY_MAX = 50
P.BRAND = "BetterSync"
P.SLASH = "/bettersync"
P.CONSENT_NAME = "BetterSyncConsentFrame"
P.CONSENT_WIDTH = 380
P.CONSENT_HEIGHT = 270
P.DIALOG_BACKDROP = {
    bgFile = "Interface\\DialogFrame\\UI-DialogBox-Background",
    edgeFile = "Interface\\DialogFrame\\UI-DialogBox-Border",
    tile = true, tileSize = 32, edgeSize = 32,
    insets = { left = 11, right = 12, top = 12, bottom = 11 },
}
P.GOOD = { 0.3, 1, 0.3 }

P.TEXTS = {
    en = {
        PREFIX = "|cff7fd4ff%s|r: ",
        CONSENT_TITLE = "Data collection",
        CONSENT_TEXT = "These addons collect boss drops, the positions of monsters such as bosses and rares, the names of dungeon rooms you pass and the places of dungeon quest givers, and send this short data to the addon author when he is online. Nothing else is collected – no chats, no personal data. You can switch this on or off at any time with %s.",
        CONSENT_ON = "Switch on",
        CONSENT_OFF = "Switch off",
        RESULT_ON = "Data for the addon author: on. Change it at any time with %s on|off.",
        RESULT_OFF = "Data for the addon author: off. Change it at any time with %s on|off.",
        UPDATE_CHAT = "|cffffd100%s by Atommoehre:|r new version %s available (installed %s). Update via CurseForge.",
        COLLECTOR_ON = "Collector mode on for: %s",
        COLLECTOR_OFF = "Collector mode off for: %s",
        SEND_ON = "Sending data to the addon author: on (%s).",
        SEND_OFF = "Sending data to the addon author: off (%s).",
        FLUSH_DONE = "Queues sent: %d message(s) on their way.",
        FLUSH_NONE = "Nothing to send right now (%s).",
        CLEARED = "Queues and confirmed keys cleared.",
        CLEARED_ALL = "Queues, confirmed keys and collected entries cleared.",
        NONE = "No addon uses BetterSync.",
        STATUS_HEAD = "%s: sending %s, collector mode %s",
        STATUS_QUEUE = "  queue %d, waiting for confirmation %d, confirmed %d",
        STATUS_COLLECTOR = "  collector %s, announcement %s",
        STATUS_NO_COLLECTOR = "  no collector known",
        STATUS_STATS = "  session: received %d, sent %d, confirmations %d, errors %d – total: received %d, sent %d, confirmations %d, errors %d",
        STATUS_RECEIVED = "  collected entries: %d",
        STATUS_AGE = "%d min ago",
        STATUS_PENDING = "decision pending",
        VERSIONS_OWN = "%s: installed %s, highest seen %s",
        VERSIONS_FROM = "%s (from %s)",
        VERSIONS_NONE = "none",
        REASON_OFF = "switched off",
        REASON_CONSENT = "no decision in the window yet",
        REASON_COLLECTOR = "no collector online",
        REASON_SELF = "you are the collector",
        REASON_GUILD = "not in a guild",
        ON = "on",
        OFF = "off",
        HELP = {
            "%s status - queue, collector and statistics per addon",
            "%s on|off - send data to the addon author (all these addons at once)",
            "%s window - show the decision window again",
            "%s flush - send now",
            "%s versions - own and highest seen versions",
            "%s clear [all] - clear queues (all: also collected entries)",
            "%s collector on|off - collector mode (addon author)",
        },
    },
    de = {
        PREFIX = "|cff7fd4ff%s|r: ",
        CONSENT_TITLE = "Datensammlung",
        CONSENT_TEXT = "Diese Addons sammeln Drops von Bossen, die Positionen von Monstern wie Bossen und Rares, die Namen der Instanzräume, die du durchquerst, und die Orte von Instanz-Questgebern und senden diese kurzen Daten an den Addon-Autor, wenn er online ist. Es wird nichts anderes gesammelt – keine Chats, keine persönlichen Daten. Du kannst das jederzeit mit %s an- oder ausschalten.",
        CONSENT_ON = "Einschalten",
        CONSENT_OFF = "Ausschalten",
        RESULT_ON = "Daten an den Addon-Autor: an. Jederzeit änderbar mit %s on|off.",
        RESULT_OFF = "Daten an den Addon-Autor: aus. Jederzeit änderbar mit %s on|off.",
        UPDATE_CHAT = "|cffffd100%s by Atommoehre:|r neue Version %s verfügbar (installiert %s). Update über CurseForge.",
        COLLECTOR_ON = "Sammler-Modus an für: %s",
        COLLECTOR_OFF = "Sammler-Modus aus für: %s",
        SEND_ON = "Daten an den Addon-Autor senden: an (%s).",
        SEND_OFF = "Daten an den Addon-Autor senden: aus (%s).",
        FLUSH_DONE = "Warteschlangen gesendet: %d Nachricht(en) unterwegs.",
        FLUSH_NONE = "Gerade nichts zu senden (%s).",
        CLEARED = "Warteschlangen und bestätigte Schlüssel geleert.",
        CLEARED_ALL = "Warteschlangen, bestätigte Schlüssel und gesammelte Einträge geleert.",
        NONE = "Kein Addon nutzt BetterSync.",
        STATUS_HEAD = "%s: Senden %s, Sammler-Modus %s",
        STATUS_QUEUE = "  Warteschlange %d, wartet auf Bestätigung %d, bestätigt %d",
        STATUS_COLLECTOR = "  Sammler %s, Ankündigung %s",
        STATUS_NO_COLLECTOR = "  kein Sammler bekannt",
        STATUS_STATS = "  Sitzung: empfangen %d, gesendet %d, Bestätigungen %d, Fehler %d – gesamt: empfangen %d, gesendet %d, Bestätigungen %d, Fehler %d",
        STATUS_RECEIVED = "  gesammelte Einträge: %d",
        STATUS_AGE = "vor %d min",
        STATUS_PENDING = "Entscheidung ausstehend",
        VERSIONS_OWN = "%s: installiert %s, höchste gesehene %s",
        VERSIONS_FROM = "%s (von %s)",
        VERSIONS_NONE = "keine",
        REASON_OFF = "abgeschaltet",
        REASON_CONSENT = "noch keine Entscheidung im Fenster",
        REASON_COLLECTOR = "kein Sammler online",
        REASON_SELF = "du bist der Sammler",
        REASON_GUILD = "in keiner Gilde",
        ON = "an",
        OFF = "aus",
        HELP = {
            "%s status - Warteschlange, Sammler und Statistik je Addon",
            "%s on|off - Daten an den Addon-Autor senden (alle diese Addons zugleich)",
            "%s fenster - Entscheidungsfenster erneut zeigen",
            "%s flush - jetzt senden",
            "%s versions - eigene und höchste gesehene Versionen",
            "%s clear [all] - Warteschlangen leeren (all: auch gesammelte Einträge)",
            "%s collector on|off - Sammler-Modus (Addon-Autor)",
        },
    },
}

lib.addons = lib.addons or {}
lib.order = lib.order or {}
lib.out = lib.out or {}
lib.acks = lib.acks or {}
lib.noticed = lib.noticed or {}
lib.highest = lib.highest or {}
lib.state = lib.state or {}

local S = lib.state
S.tokens = S.tokens or P.BURST
S.seq = S.seq or 0

function P.isSecret(value)
    if type(issecretvalue) == "function" then
        local ok, secret = pcall(issecretvalue, value)
        if ok and secret then
            return true
        end
    end
    return false
end

function P.isSecretTable(value)
    if type(issecrettable) == "function" then
        local ok, secret = pcall(issecrettable, value)
        if ok and secret then
            return true
        end
    end
    return false
end

function P.value(fn, ...)
    if type(fn) ~= "function" then
        return nil
    end
    local ok, result = pcall(fn, ...)
    if not ok or P.isSecret(result) then
        return nil
    end
    return result
end

function P.try(object, method, ...)
    if type(object) ~= "table" then
        return false
    end
    local fn = object[method]
    if type(fn) ~= "function" then
        return false
    end
    return pcall(fn, object, ...)
end

function P.now()
    local value = P.value(time)
    if type(value) == "number" then
        return value
    end
    return P.value(GetTime) or 0
end

function P.clock()
    local value = P.value(GetTime)
    if type(value) == "number" then
        return value
    end
    return P.now()
end

function P.after(delay, fn)
    if type(C_Timer) ~= "table" or type(C_Timer.After) ~= "function" then
        return false
    end
    return pcall(C_Timer.After, math.max(0, delay or 0), function()
        pcall(fn)
    end) == true
end

function P.hash(text)
    local h = 5381
    text = tostring(text or "")
    for index = 1, string.len(text) do
        h = (h * 33 + string.byte(text, index)) % 4294967296
    end
    return string.format("%08x", h)
end

P.FOLD = {
    ["\195\164"] = "ae", ["\195\182"] = "oe", ["\195\188"] = "ue", ["\195\132"] = "Ae",
    ["\195\150"] = "Oe", ["\195\156"] = "Ue", ["\195\159"] = "ss",
}

function P.clean(text, limit)
    if P.isSecret(text) or text == nil then
        return ""
    end
    text = tostring(text)
    text = string.gsub(text, "|c%x%x%x%x%x%x%x%x", "")
    text = string.gsub(text, "|r", "")
    text = string.gsub(text, "\195[\132\150\156\159\164\182\188]", P.FOLD)
    text = string.gsub(text, "[;|]", ",")
    text = string.gsub(text, "[%c]", " ")
    text = string.gsub(text, "[\128-\255]", "?")
    text = string.gsub(text, "%s+", " ")
    text = string.gsub(text, "^%s+", "")
    text = string.gsub(text, "%s+$", "")
    if limit and string.len(text) > limit then
        text = string.sub(text, 1, limit)
    end
    return text
end

function P.validPayload(payload)
    if type(payload) ~= "string" or P.isSecret(payload) then
        return false
    end
    if string.len(payload) > P.MAX_PAYLOAD then
        return false
    end
    if string.find(payload, "|", 1, true) or string.find(payload, "[%c\128-\255]") then
        return false
    end
    return true
end

function P.validKind(kind)
    return type(kind) == "string" and string.len(kind) >= 1 and string.len(kind) <= P.MAX_KIND
        and string.find(kind, "^%a%w*$") ~= nil
end

function P.validKey(key)
    return type(key) == "string" and string.len(key) >= 1 and string.len(key) <= P.MAX_KEY
        and string.find(key, "^[%w:_%.%-]+$") ~= nil
end

function P.normalKey(key)
    if P.isSecret(key) or key == nil then
        return nil
    end
    key = tostring(key)
    if P.validKey(key) then
        return key
    end
    return "h" .. P.hash(key)
end

P.CLIENT_LANG = {
    deDE = "de", enUS = "en", enGB = "en", frFR = "fr", esES = "es", esMX = "es", ruRU = "ru",
    ptBR = "pt", ptPT = "pt", itIT = "it", koKR = "ko", zhCN = "zhCN", zhTW = "zhTW",
}

function P.lang()
    for index = 1, #lib.order do
        local rec = lib.addons[lib.order[index]]
        local fn = rec and rec.handlers and rec.handlers.language
        local code = P.value(fn)
        if type(code) == "string" and code ~= "" and code ~= "auto" then
            return code
        end
    end
    local client = P.value(GetLocale)
    if type(client) == "string" and P.CLIENT_LANG[client] then
        return P.CLIENT_LANG[client]
    end
    return "en"
end

function P.handlerText(key)
    for index = 1, #lib.order do
        local rec = lib.addons[lib.order[index]]
        local fn = rec and rec.handlers and rec.handlers.text
        local value = P.value(fn, key)
        if type(value) == "string" and value ~= "" then
            return value
        end
        if type(value) == "table" and #value > 0 then
            return value
        end
    end
    return nil
end

function P.text(key)
    local found = P.handlerText(key)
    if found ~= nil then
        return found
    end
    local texts = P.TEXTS[P.lang()] or P.TEXTS.en
    return texts[key] or P.TEXTS.en[key] or key
end

function P.displayName(rec)
    local name = rec and rec.handlers and rec.handlers.displayName
    if type(name) == "string" and not P.isSecret(name) and name ~= "" then
        return name
    end
    return P.BRAND
end

function P.brand()
    local names, seen, base = {}, {}, false
    for index = 1, #lib.order do
        local name = P.displayName(lib.addons[lib.order[index]])
        if name == P.BRAND then
            base = true
        elseif not seen[name] then
            seen[name] = true
            names[#names + 1] = name
        end
    end
    table.sort(names)
    if base or #names == 0 then
        table.insert(names, 1, P.BRAND)
    end
    return table.concat(names, " & ")
end

function P.slash()
    local found
    for index = 1, #lib.order do
        local rec = lib.addons[lib.order[index]]
        local slash = rec and rec.handlers and rec.handlers.slash
        if type(slash) ~= "string" or P.isSecret(slash) or (found and found ~= slash) then
            return P.SLASH
        end
        found = slash
    end
    return found or P.SLASH
end

function P.say(text, name)
    if type(print) == "function" then
        pcall(print, string.format(P.text("PREFIX"), name or P.brand()) .. tostring(text))
    end
end

function P.parseVersion(text)
    if type(text) ~= "string" or P.isSecret(text) then
        return nil
    end
    local major, minor, patch = string.match(text, "^(%d+)%.(%d+)%.?(%d*)$")
    if not major then
        return nil
    end
    return { tonumber(major), tonumber(minor), tonumber(patch) or 0 }
end

function P.compare(a, b)
    local left, right = P.parseVersion(a), P.parseVersion(b)
    if not left or not right then
        return nil
    end
    for index = 1, 3 do
        if left[index] ~= right[index] then
            return left[index] < right[index] and -1 or 1
        end
    end
    return 0
end

function P.realm()
    local realm = P.value(GetNormalizedRealmName)
    if type(realm) == "string" and realm ~= "" then
        return realm
    end
    realm = P.value(GetRealmName)
    if type(realm) == "string" and realm ~= "" then
        return (string.gsub(realm, "[%s%-]", ""))
    end
    return nil
end

function P.selfName()
    local name = P.value(UnitName, "player")
    if type(name) ~= "string" or name == "" then
        return nil
    end
    local realm = P.realm()
    if realm then
        return name .. "-" .. realm
    end
    return name
end

function P.sameName(a, b)
    if type(a) ~= "string" or type(b) ~= "string" then
        return false
    end
    a, b = string.lower(a), string.lower(b)
    if a == b then
        return true
    end
    local realm = P.realm()
    if realm then
        realm = "-" .. string.lower(realm)
        return a .. realm == b or a == b .. realm
    end
    return false
end

function P.isSelf(name)
    return P.sameName(name, P.selfName())
end

function P.inGuild()
    local value = P.value(IsInGuild)
    return value and true or false
end

function P.buildRoster()
    local set = {}
    local count = P.value(GetNumGuildMembers)
    if type(count) == "number" then
        for index = 1, math.min(count, 1000) do
            local ok, name = pcall(GetGuildRosterInfo, index)
            if ok and type(name) == "string" and not P.isSecret(name) and name ~= "" then
                set[string.lower(name)] = true
            end
        end
    end
    S.roster = set
    S.rosterTime = P.clock()
    return set
end

function P.rosterHas(set, name)
    local lower = string.lower(name)
    if set[lower] then
        return true
    end
    local realm = P.realm()
    if realm and set[lower .. "-" .. string.lower(realm)] then
        return true
    end
    return false
end

function P.isGuildMember(name)
    if type(name) ~= "string" or name == "" or P.isSecret(name) or not P.inGuild() then
        return false
    end
    local set = S.roster
    if not set or not S.rosterTime or P.clock() - S.rosterTime > P.ROSTER_CACHE then
        set = P.buildRoster()
    end
    if P.rosterHas(set, name) then
        return true
    end
    if not S.rosterFresh then
        S.rosterFresh = true
        set = P.buildRoster()
        S.rosterFresh = false
        return P.rosterHas(set, name)
    end
    return false
end

function P.chatLocked()
    if type(C_ChatInfo) ~= "table" then
        return true
    end
    local value = P.value(C_ChatInfo.InChatMessagingLockdown)
    return value and true or false
end

function P.inCombat()
    local value = P.value(InCombatLockdown)
    return value and true or false
end

function P.ensureStore(store)
    if type(store.queue) ~= "table" or P.isSecretTable(store.queue) then
        store.queue = {}
    end
    if type(store.sent) ~= "table" or P.isSecretTable(store.sent) then
        store.sent = {}
    end
    if type(store.received) ~= "table" or P.isSecretTable(store.received) then
        store.received = {}
    end
    if type(store.receivedOrder) ~= "table" or P.isSecretTable(store.receivedOrder) then
        store.receivedOrder = {}
    end
    if type(store.stats) ~= "table" or P.isSecretTable(store.stats) then
        store.stats = {}
    end
    if type(store.stats.total) ~= "table" then
        store.stats.total = {}
    end
    store.stats.session = { received = 0, sent = 0, acks = 0, errors = 0 }
    for _, field in ipairs({ "received", "sent", "acks", "errors" }) do
        if type(store.stats.total[field]) ~= "number" then
            store.stats.total[field] = 0
        end
    end
    store.updateNotified = nil
    if store.enabled ~= false then
        store.enabled = true
    end
    store.collector = store.collector == true
    if store.consentShown ~= true then
        store.consentShown = nil
    end
    if type(store.consentVersion) ~= "number" or P.isSecret(store.consentVersion) then
        store.consentVersion = nil
    end
    if type(store.knownCollector) ~= "table" or type(store.knownCollector.name) ~= "string"
        or type(store.knownCollector.seen) ~= "number" then
        store.knownCollector = nil
    end
    local kept = {}
    for index = 1, #store.queue do
        local entry = store.queue[index]
        if type(entry) == "table" and P.validKind(entry.kind) and P.validKey(entry.key)
            and P.validPayload(entry.payload) then
            entry.h = entry.h or P.hash(entry.kind .. ";" .. entry.payload)
            kept[#kept + 1] = entry
        end
    end
    store.queue = kept
    local now = P.now()
    for key, info in pairs(store.sent) do
        if type(info) ~= "table" or type(info.t) ~= "number" or now - info.t > P.SENT_KEEP then
            store.sent[key] = nil
        end
    end
end

function P.count(store, field)
    local stats = store.stats
    stats.session[field] = (stats.session[field] or 0) + 1
    stats.total[field] = (stats.total[field] or 0) + 1
end

function P.records()
    local list = {}
    for index = 1, #lib.order do
        local rec = lib.addons[lib.order[index]]
        if rec then
            list[#list + 1] = rec
        end
    end
    return list
end

function P.answered()
    local records = P.records()
    for index = 1, #records do
        if records[index].store.consentShown == true then
            return true, records[index].store.enabled ~= false
        end
    end
    return false, true
end

function P.setAll(enabled)
    local records = P.records()
    for index = 1, #records do
        records[index].store.enabled = enabled and true or false
        records[index].store.consentShown = true
    end
    for index = 1, #records do
        local fn = records[index].handlers.onSetting
        if type(fn) == "function" then
            pcall(fn, enabled and true or false)
        end
    end
    if enabled then
        P.kick()
    end
end

function P.names()
    local names = {}
    local records = P.records()
    for index = 1, #records do
        names[#names + 1] = records[index].name
    end
    return table.concat(names, ", ")
end

function P.version(rec)
    local value = P.value(rec.handlers.version)
    if type(value) ~= "string" then
        if type(C_AddOns) == "table" then
            value = P.value(C_AddOns.GetAddOnMetadata, rec.name, "Version")
        end
        if type(value) ~= "string" and type(GetAddOnMetadata) == "function" then
            value = P.value(GetAddOnMetadata, rec.name, "Version")
        end
    end
    if type(value) == "string" and P.parseVersion(value) then
        return value
    end
    return nil
end

function P.registerPrefix(rec)
    if rec.prefixOK then
        return true
    end
    if type(C_ChatInfo) ~= "table" or type(C_ChatInfo.RegisterAddonMessagePrefix) ~= "function" then
        return false
    end
    local ok, result = pcall(C_ChatInfo.RegisterAddonMessagePrefix, rec.prefix)
    if ok and (result == true or result == 0 or result == nil) then
        rec.prefixOK = true
    end
    return rec.prefixOK == true
end

function P.send(prefix, text, channel, target, rec)
    if type(text) ~= "string" or string.len(text) > P.MAX_BYTES then
        return false
    end
    lib.out[#lib.out + 1] = { prefix = prefix, text = text, channel = channel, target = target, rec = rec, tries = 0 }
    P.pump()
    return true
end

function P.refill()
    local now = P.clock()
    local last = S.tokenTime or now
    if now > last then
        S.tokens = math.min(P.BURST, S.tokens + (now - last) * P.RATE)
    end
    S.tokenTime = now
end

function P.transmit(item)
    if type(C_ChatInfo) ~= "table" or type(C_ChatInfo.SendAddonMessage) ~= "function" then
        return false
    end
    local ok, result = pcall(C_ChatInfo.SendAddonMessage, item.prefix, item.text, item.channel, item.target)
    if not ok then
        return false
    end
    if result == false or (type(result) == "number" and result ~= 0) then
        return false
    end
    return true
end

function P.pump()
    S.pumpPending = false
    P.refill()
    if #lib.out > 0 and P.chatLocked() then
        P.schedulePump(1)
        return
    end
    while #lib.out > 0 and S.tokens >= 1 do
        local item = table.remove(lib.out, 1)
        S.tokens = S.tokens - 1
        if P.transmit(item) then
            if item.rec then
                P.count(item.rec.store, "sent")
            end
        else
            item.tries = item.tries + 1
            if item.rec then
                P.count(item.rec.store, "errors")
            end
            if item.tries < P.MAX_TRIES then
                table.insert(lib.out, 1, item)
                S.tokens = 0
                break
            end
        end
    end
    if #lib.out > 0 then
        P.schedulePump(P.PUMP_GAP)
    end
end

function P.schedulePump(delay)
    if S.pumpPending then
        return
    end
    S.pumpPending = true
    if not P.after(delay, P.pump) then
        S.pumpPending = false
    end
end

function P.collectorValid(store)
    local known = store.knownCollector
    if type(known) ~= "table" or type(known.name) ~= "string" or type(known.seen) ~= "number" then
        return false
    end
    return P.now() - known.seen < P.COLLECTOR_TTL
end

function P.blocker(rec)
    local store = rec.store
    local answered, enabled = P.answered()
    if store.enabled == false and answered then
        return "REASON_OFF"
    end
    if not answered then
        return "REASON_CONSENT"
    end
    if not enabled then
        return "REASON_OFF"
    end
    if store.collector then
        return "REASON_SELF"
    end
    if not P.inGuild() then
        return "REASON_GUILD"
    end
    if not P.collectorValid(store) then
        return "REASON_COLLECTOR"
    end
    return nil
end

function P.findQueued(store, key)
    for index = 1, #store.queue do
        if store.queue[index].key == key then
            return index, store.queue[index]
        end
    end
    return nil
end

function P.receivedCount(store)
    return #store.receivedOrder
end

function P.storeReceived(rec, kind, key, payload, sender)
    local store = rec.store
    local bucket = store.received[kind]
    if type(bucket) ~= "table" then
        bucket = {}
        store.received[kind] = bucket
    end
    local current = bucket[key]
    local same = type(current) == "table" and current.payload == payload and current.sender == sender
    if type(current) == "table" then
        current.payload = payload
        current.sender = sender
        current.time = P.now()
    else
        bucket[key] = { payload = payload, sender = sender, time = P.now() }
        store.receivedOrder[#store.receivedOrder + 1] = { kind = kind, key = key }
        while #store.receivedOrder > P.RECEIVED_MAX do
            local old = table.remove(store.receivedOrder, 1)
            local oldBucket = type(old) == "table" and store.received[old.kind]
            if type(oldBucket) == "table" then
                oldBucket[old.key] = nil
                if next(oldBucket) == nil then
                    store.received[old.kind] = nil
                end
            end
        end
    end
    return not same
end

function P.localIngest(rec)
    local store = rec.store
    local me = P.selfName() or "?"
    local moved = 0
    while #store.queue > 0 do
        local entry = table.remove(store.queue, 1)
        P.storeReceived(rec, entry.kind, entry.key, entry.payload, me)
        store.sent[entry.key] = { t = P.now(), h = entry.h }
        moved = moved + 1
    end
    return moved
end

function P.nextBatch()
    S.seq = (S.seq or 0) + 1
    return string.format("%04x", (math.floor(P.now()) * 7 + S.seq) % 65536)
end

function P.flush(rec, force)
    local store = rec.store
    if store.collector then
        P.localIngest(rec)
        return 0
    end
    if P.blocker(rec) or not P.registerPrefix(rec) then
        return 0
    end
    local now = P.clock()
    local list = {}
    for index = 1, #store.queue do
        local entry = store.queue[index]
        local pending = rec.pending[entry.key]
        local tries = rec.tries[entry.key] or 0
        local waiting = pending and now - pending.t < P.ACK_WAIT and pending.h == entry.h
        if not waiting and tries < P.MAX_TRIES then
            list[#list + 1] = entry
            if #list >= P.FLUSH_MAX then
                break
            end
        end
    end
    if #list == 0 then
        return 0
    end
    local batch = P.nextBatch()
    local target = store.knownCollector.name
    for index = 1, #list do
        local entry = list[index]
        local text = string.format("D;%s;%d/%d;%s;%s;%s", batch, index, #list, entry.kind, entry.key, entry.payload)
        if P.send(rec.prefix, text, "WHISPER", target, rec) then
            rec.pending[entry.key] = { t = now, h = entry.h, batch = batch }
            rec.tries[entry.key] = (rec.tries[entry.key] or 0) + (force and 0 or 1)
        end
    end
    P.startTicker()
    return #list
end

function P.kick()
    local records = P.records()
    for index = 1, #records do
        pcall(P.flush, records[index])
    end
end

function P.acked(rec, keys)
    local store = rec.store
    for key in string.gmatch(keys, "[^,]+") do
        local pending = rec.pending[key]
        if pending then
            rec.pending[key] = nil
            rec.tries[key] = nil
            local index, entry = P.findQueued(store, key)
            store.sent[key] = { t = P.now(), h = pending.h }
            if index and entry.h == pending.h then
                table.remove(store.queue, index)
            end
            P.count(store, "acks")
        end
    end
end

function P.queueAck(rec, sender, batch, key, final)
    local tag = rec.name .. "\t" .. sender .. "\t" .. batch
    local bucket = lib.acks[tag]
    if not bucket then
        bucket = { rec = rec, sender = sender, batch = batch, keys = {} }
        lib.acks[tag] = bucket
    end
    bucket.keys[#bucket.keys + 1] = key
    if final then
        P.sendAcks(tag)
    elseif not bucket.scheduled then
        bucket.scheduled = true
        if not P.after(P.ACK_DELAY, function() P.sendAcks(tag) end) then
            P.sendAcks(tag)
        end
    end
end

function P.sendAcks(tag)
    local bucket = lib.acks[tag]
    if not bucket then
        return
    end
    lib.acks[tag] = nil
    local head = "A;" .. bucket.batch .. ";"
    local line = ""
    for index = 1, #bucket.keys do
        local key = bucket.keys[index]
        if line ~= "" and string.len(head) + string.len(line) + 1 + string.len(key) > P.MAX_BYTES then
            P.send(bucket.rec.prefix, head .. line, "WHISPER", bucket.sender)
            line = ""
        end
        line = line == "" and key or (line .. "," .. key)
    end
    if line ~= "" then
        P.send(bucket.rec.prefix, head .. line, "WHISPER", bucket.sender)
    end
end

function P.onData(rec, text, sender)
    local store = rec.store
    if not store.collector then
        return
    end
    local batch, index, total, kind, key, payload = string.match(text,
        "^D;(%w+);(%d+)/(%d+);([^;]+);([^;]+);(.*)$")
    if not batch or not P.validKind(kind) or not P.validKey(key) or not P.validPayload(payload)
        or string.len(batch) > 8 then
        P.count(store, "errors")
        return
    end
    P.count(store, "received")
    local fresh = P.storeReceived(rec, kind, key, payload, sender)
    if fresh and type(rec.handlers.onReceive) == "function" then
        local ok = pcall(rec.handlers.onReceive, kind, payload, sender)
        if not ok then
            P.count(store, "errors")
        end
    end
    P.queueAck(rec, sender, batch, key, tonumber(index) == tonumber(total))
end

function P.onAck(rec, text, sender)
    local known = rec.store.knownCollector
    if type(known) ~= "table" or not P.sameName(known.name, sender) then
        return
    end
    local keys = string.match(text, "^A;%w+;([%w:_%.%-,]+)$")
    if keys then
        P.acked(rec, keys)
    end
end

function P.onAnnounce(rec, sender)
    if rec.store.collector then
        return
    end
    rec.store.knownCollector = { name = sender, seen = P.now() }
    P.flush(rec)
    P.versionReply()
end

function P.versionText()
    local parts = {}
    local records = P.records()
    for index = 1, #records do
        local version = P.version(records[index])
        if version then
            parts[#parts + 1] = records[index].name .. "=" .. version
        end
    end
    if #parts == 0 then
        return nil
    end
    local text = "V;" .. table.concat(parts, ",")
    if string.len(text) > P.MAX_BYTES then
        return nil
    end
    return text
end

function P.sendVersions()
    if not P.inGuild() then
        return false
    end
    local text = P.versionText()
    if not text then
        return false
    end
    S.lastVersion = P.clock()
    local records = P.records()
    for index = 1, #records do
        if P.registerPrefix(records[index]) then
            P.send(records[index].prefix, text, "GUILD")
        end
    end
    return true
end

function P.versionReply()
    local now = P.clock()
    if S.lastVersion and now - S.lastVersion < P.VERSION_REPLY_GAP then
        return
    end
    P.sendVersions()
end

function P.onVersions(text, sender)
    local list = string.match(text, "^V;(.+)$")
    if not list then
        return
    end
    for name, version in string.gmatch(list, "([%w_%-]+)=([%d%.]+)") do
        local rec = lib.addons[name]
        if rec and P.parseVersion(version) then
            local own = P.version(rec)
            local best = lib.highest[name]
            if not best or P.compare(version, best.version) == 1 then
                lib.highest[name] = { version = version, from = sender }
            end
            if own and P.compare(version, own) == 1 then
                P.offerUpdate(rec, version, own, sender)
            end
        end
    end
end

function P.offerUpdate(rec, version, own, sender)
    local fn = rec.handlers.onVersion
    if type(fn) == "function" then
        local ok = pcall(fn, version, sender)
        if ok then
            return
        end
    end
    P.updateNotice(rec, version, own)
end

function P.updateNotice(rec, version, own, line)
    if not P.parseVersion(version) then
        return false
    end
    local seen = lib.noticed[rec.name]
    if seen and (P.compare(version, seen) or 1) <= 0 then
        return false
    end
    lib.noticed[rec.name] = version
    if type(print) == "function" then
        local text = line
        if type(text) ~= "string" then
            text = string.format(P.text("UPDATE_CHAT"), rec.name, version, tostring(own or "?"))
        end
        pcall(print, text)
    end
    return true
end

function P.receive(prefix, text, channel, sender)
    if P.isSecret(prefix) or P.isSecret(text) or P.isSecret(channel) or P.isSecret(sender) then
        return
    end
    if type(prefix) ~= "string" or type(text) ~= "string" or type(channel) ~= "string"
        or type(sender) ~= "string" then
        return
    end
    local rec = lib.byPrefix and lib.byPrefix[prefix]
    if not rec then
        return
    end
    if text == "" or string.len(text) > P.MAX_BYTES or string.find(text, "|", 1, true) then
        return
    end
    if sender == "" or P.isSelf(sender) then
        return
    end
    if channel ~= "GUILD" and channel ~= "WHISPER" then
        return
    end
    if not P.isGuildMember(sender) then
        P.count(rec.store, "errors")
        return
    end
    local kind = string.sub(text, 1, 2)
    if kind == "D;" and channel == "WHISPER" then
        P.onData(rec, text, sender)
    elseif kind == "A;" and channel == "WHISPER" then
        P.onAck(rec, text, sender)
    elseif (kind == "C;" or text == "P") and channel == "GUILD" then
        P.onAnnounce(rec, sender)
    elseif kind == "V;" and channel == "GUILD" then
        P.onVersions(text, sender)
    end
end

function P.announce(force)
    local now = P.clock()
    local records = P.records()
    local any = false
    for index = 1, #records do
        if records[index].store.collector then
            any = true
        end
    end
    if not any or not P.inGuild() then
        return false
    end
    if not force and S.lastAnnounce and now - S.lastAnnounce < P.ANNOUNCE_GAP then
        return false
    end
    S.lastAnnounce = now
    for index = 1, #records do
        local rec = records[index]
        if rec.store.collector and P.registerPrefix(rec) then
            P.send(rec.prefix, "C;" .. P.MINOR, "GUILD")
            P.localIngest(rec)
        end
    end
    return true
end

function P.ping()
    local records = P.records()
    local sent = 0
    for index = 1, #records do
        local rec = records[index]
        if rec.store.collector and P.registerPrefix(rec) then
            P.send(rec.prefix, "P", "GUILD")
            sent = sent + 1
        end
    end
    return sent
end

function P.expire(rec)
    local now = P.clock()
    local due = false
    for key, pending in pairs(rec.pending) do
        if now - pending.t >= P.ACK_WAIT then
            rec.pending[key] = nil
            due = true
        end
    end
    return due
end

function P.tick()
    S.tickPending = false
    if not S.loggedIn then
        return
    end
    local now = P.clock()
    P.announce(false)
    if S.versionDue and now >= S.versionDue then
        S.versionDue = nil
        P.sendVersions()
    elseif S.lastVersion and now - S.lastVersion >= P.VERSION_GAP then
        P.sendVersions()
    end
    local records = P.records()
    for index = 1, #records do
        local rec = records[index]
        if P.expire(rec) then
            pcall(P.flush, rec)
        end
    end
    P.startTicker()
end

function P.startTicker()
    if S.tickPending or not S.loggedIn then
        return
    end
    S.tickPending = true
    if not P.after(P.TICK, P.tick) then
        S.tickPending = false
    end
end

function P.login()
    if S.loggedIn then
        return
    end
    S.loggedIn = true
    S.versionDue = P.clock() + P.VERSION_DELAY
    P.after(P.LOGIN_DELAY, function()
        P.announce(true)
    end)
    P.scheduleWindows(P.CONSENT_DELAY)
    P.startTicker()
end

function P.onEvent(event, ...)
    if event == "CHAT_MSG_ADDON" then
        P.receive(...)
    elseif event == "PLAYER_LOGIN" or event == "PLAYER_ENTERING_WORLD" then
        P.login()
    elseif event == "GUILD_ROSTER_UPDATE" then
        S.roster = nil
        local now = P.clock()
        if S.loggedIn and (not S.lastRosterAnnounce or now - S.lastRosterAnnounce >= P.ROSTER_GAP) then
            if P.announce(true) then
                S.lastRosterAnnounce = now
            end
        end
    elseif event == "PLAYER_REGEN_ENABLED" then
        if S.windowsWaiting then
            P.scheduleWindows(0)
        end
    end
end

function P.consentNeeded()
    if #lib.order == 0 then
        return false
    end
    local answered = P.answered()
    if not answered then
        return true
    end
    local records = P.records()
    for index = 1, #records do
        local store = records[index].store
        if store.consentShown == true and type(store.consentVersion) == "number"
            and store.consentVersion >= P.CONSENT_VERSION then
            return false
        end
    end
    return true
end

function P.frameShown(frame)
    if type(frame) ~= "table" or type(frame.IsShown) ~= "function" then
        return false
    end
    local ok, shown = pcall(frame.IsShown, frame)
    return ok and shown and true or false
end

function P.scheduleWindows(delay)
    if S.windowsPending then
        return
    end
    S.windowsPending = true
    if not P.after(delay or 0, P.windows) then
        S.windowsPending = false
        P.windows()
    end
end

function P.windows()
    S.windowsPending = false
    if not S.loggedIn then
        return
    end
    if P.inCombat() then
        S.windowsWaiting = true
        return
    end
    S.windowsWaiting = false
    if P.frameShown(S.consentFrame) then
        return
    end
    if S.forceConsent then
        S.forceConsent = false
        S.consentDone = true
        P.showConsent()
        return
    end
    if P.consentNeeded() and not S.consentDone then
        S.consentDone = true
        P.showConsent()
    end
end

function P.backdrop(frame)
    if type(frame.SetBackdrop) ~= "function" or not pcall(frame.SetBackdrop, frame, P.DIALOG_BACKDROP) then
        local fill = frame:CreateTexture(nil, "BACKGROUND")
        fill:SetAllPoints(frame)
        P.try(fill, "SetColorTexture", 0.05, 0.05, 0.08, 0.95)
    end
end

function P.dialog(name, width, height)
    local frame = _G[name]
    if type(frame) ~= "table" then
        local ok, created = pcall(CreateFrame, "Frame", name, UIParent, "BackdropTemplate")
        if ok and type(created) == "table" then
            frame = created
        else
            frame = CreateFrame("Frame", name, UIParent)
        end
        P.backdrop(frame)
    end
    frame:Hide()
    frame:SetSize(width, height)
    P.try(frame, "ClearAllPoints")
    frame:SetPoint("CENTER", UIParent, "CENTER", 0, 60)
    P.try(frame, "SetFrameStrata", "DIALOG")
    P.try(frame, "SetToplevel", true)
    P.try(frame, "EnableMouse", true)
    P.try(frame, "SetClampedToScreen", true)
    return frame
end

function P.label(parent, fonts, width)
    local text = parent:CreateFontString(nil, "OVERLAY")
    for index = 1, #fonts do
        local object = _G[fonts[index]]
        if object and P.try(text, "SetFontObject", object) then
            break
        end
    end
    if width then
        P.try(text, "SetWidth", width)
        P.try(text, "SetWordWrap", true)
    end
    P.try(text, "SetJustifyH", "CENTER")
    return text
end

function P.button(parent, width, text, onClick)
    local ok, button = pcall(CreateFrame, "Button", nil, parent, "UIPanelButtonTemplate")
    if not ok or type(button) ~= "table" then
        button = CreateFrame("Button", nil, parent)
        local fill = button:CreateTexture(nil, "BACKGROUND")
        fill:SetAllPoints(button)
        P.try(fill, "SetColorTexture", 0.35, 0.08, 0.06, 1)
        button.label = P.label(button, { "GameFontNormal", "GameFontHighlight" })
        button.label:SetPoint("CENTER", button, "CENTER", 0, 0)
    end
    button:SetSize(width, 24)
    if button.label then
        button.label:SetText(text)
    else
        P.try(button, "SetText", text)
    end
    button:SetScript("OnClick", function()
        pcall(onClick)
    end)
    return button
end

function P.paint(button, color)
    local text = button.label
    if not text and type(button.GetFontString) == "function" then
        local ok, value = pcall(button.GetFontString, button)
        if ok then
            text = value
        end
    end
    if type(text) == "table" then
        P.try(text, "SetTextColor", color[1], color[2], color[3])
    end
end

function P.buildConsent()
    local frame = P.dialog(P.CONSENT_NAME, P.CONSENT_WIDTH, P.CONSENT_HEIGHT)
    local title = P.label(frame, { "GameFontNormalLarge", "GameFontNormal" }, P.CONSENT_WIDTH - 44)
    title:SetPoint("TOP", frame, "TOP", 0, -20)
    local sub = P.label(frame, { "GameFontNormal" })
    sub:SetPoint("TOP", title, "BOTTOM", 0, -4)
    local body = P.label(frame, { "GameFontHighlight", "GameFontNormal" }, P.CONSENT_WIDTH - 44)
    body:SetPoint("TOP", sub, "BOTTOM", 0, -12)
    local on = P.button(frame, 150, "", function() P.decide(true) end)
    on:SetPoint("BOTTOMRIGHT", frame, "BOTTOM", -6, 20)
    local off = P.button(frame, 150, "", function() P.decide(false) end)
    off:SetPoint("BOTTOMLEFT", frame, "BOTTOM", 6, 20)
    P.try(frame, "EnableKeyboard", true)
    frame:SetScript("OnKeyDown", function(self, key)
        local enter = key == "ENTER"
        P.try(self, "SetPropagateKeyboardInput", not enter)
        if enter then
            pcall(P.decide, true)
        end
    end)
    S.consentFrame = frame
    S.consent = { frame = frame, title = title, sub = sub, body = body, on = on, off = off }
    return S.consent
end

function P.showConsent()
    local view = S.consent or P.buildConsent()
    view.title:SetText(P.brand())
    view.sub:SetText(P.text("CONSENT_TITLE"))
    view.body:SetText(string.format(P.text("CONSENT_TEXT"), P.slash()))
    if view.on.label then
        view.on.label:SetText(P.text("CONSENT_ON"))
    else
        P.try(view.on, "SetText", P.text("CONSENT_ON"))
    end
    if view.off.label then
        view.off.label:SetText(P.text("CONSENT_OFF"))
    else
        P.try(view.off, "SetText", P.text("CONSENT_OFF"))
    end
    P.paint(view.on, P.GOOD)
    view.frame:Show()
    P.try(view.frame, "Raise")
    return view.frame
end

function P.decide(enabled)
    local records = P.records()
    for index = 1, #records do
        records[index].store.consentVersion = P.CONSENT_VERSION
    end
    P.setAll(enabled)
    if S.consentFrame then
        S.consentFrame:Hide()
    end
    P.say(string.format(P.text(enabled and "RESULT_ON" or "RESULT_OFF"), P.slash()))
    P.scheduleWindows(0)
end

function P.age(seen)
    local minutes = math.floor(math.max(0, P.now() - seen) / 60)
    return string.format(P.text("STATUS_AGE"), minutes)
end

function P.pendingCount(rec)
    local count = 0
    for _ in pairs(rec.pending) do
        count = count + 1
    end
    return count
end

function P.sentCount(store)
    local count = 0
    for _ in pairs(store.sent) do
        count = count + 1
    end
    return count
end

function P.status()
    local records = P.records()
    if #records == 0 then
        P.say(P.text("NONE"))
        return
    end
    local answered = P.answered()
    for index = 1, #records do
        local rec = records[index]
        local store = rec.store
        local sending = answered and (store.enabled ~= false and P.text("ON") or P.text("OFF"))
            or P.text("STATUS_PENDING")
        local name = P.displayName(rec)
        P.say(string.format(P.text("STATUS_HEAD"), rec.name, sending,
            store.collector and P.text("ON") or P.text("OFF")), name)
        P.say(string.format(P.text("STATUS_QUEUE"), #store.queue, P.pendingCount(rec), P.sentCount(store)), name)
        local known = store.knownCollector
        if type(known) == "table" then
            P.say(string.format(P.text("STATUS_COLLECTOR"), known.name, P.age(known.seen)), name)
        else
            P.say(P.text("STATUS_NO_COLLECTOR"), name)
        end
        local session, total = store.stats.session, store.stats.total
        P.say(string.format(P.text("STATUS_STATS"), session.received, session.sent, session.acks, session.errors,
            total.received, total.sent, total.acks, total.errors), name)
        if store.collector or P.receivedCount(store) > 0 then
            P.say(string.format(P.text("STATUS_RECEIVED"), P.receivedCount(store)), name)
        end
    end
end

function P.versions()
    local records = P.records()
    for index = 1, #records do
        local rec = records[index]
        local best = lib.highest[rec.name]
        local seen = best and string.format(P.text("VERSIONS_FROM"), best.version, best.from)
            or P.text("VERSIONS_NONE")
        P.say(string.format(P.text("VERSIONS_OWN"), rec.name, tostring(P.version(rec) or "?"), seen),
            P.displayName(rec))
    end
end

function P.setCollector(enabled)
    local records = P.records()
    for index = 1, #records do
        records[index].store.collector = enabled and true or false
        if enabled then
            records[index].store.knownCollector = nil
        end
    end
    P.say(string.format(P.text(enabled and "COLLECTOR_ON" or "COLLECTOR_OFF"), P.names()))
    if enabled then
        P.announce(true)
        P.ping()
        P.startTicker()
    end
end

function P.clear(all)
    local records = P.records()
    for index = 1, #records do
        local rec = records[index]
        rec.store.queue = {}
        rec.store.sent = {}
        rec.pending = {}
        rec.tries = {}
        if all then
            rec.store.received = {}
            rec.store.receivedOrder = {}
        end
    end
    P.say(P.text(all and "CLEARED_ALL" or "CLEARED"))
end

function P.flushCommand()
    local records = P.records()
    local total = 0
    local reason
    for index = 1, #records do
        local rec = records[index]
        if rec.store.collector then
            P.localIngest(rec)
        else
            for key in pairs(rec.tries) do
                rec.tries[key] = nil
            end
            local ok, count = pcall(P.flush, rec, true)
            if ok and type(count) == "number" then
                total = total + count
            end
            reason = reason or P.blocker(rec)
        end
    end
    local pinged = P.ping()
    if total > 0 then
        P.say(string.format(P.text("FLUSH_DONE"), total))
    elseif pinged == 0 then
        P.say(string.format(P.text("FLUSH_NONE"), P.text(reason or "REASON_COLLECTOR")))
    end
end

function P.command(message)
    if P.isSecret(message) or type(message) ~= "string" then
        message = ""
    end
    local words = {}
    for word in string.gmatch(string.lower(message), "%S+") do
        words[#words + 1] = word
    end
    local first, second = words[1], words[2]
    if first == "status" then
        P.status()
    elseif first == "collector" or first == "sammler" then
        if second == "on" or second == "an" then
            P.setCollector(true)
        elseif second == "off" or second == "aus" then
            P.setCollector(false)
        else
            P.help()
        end
    elseif first == "flush" then
        P.flushCommand()
    elseif first == "on" or first == "an" then
        P.setAll(true)
        P.say(string.format(P.text("SEND_ON"), P.names()))
    elseif first == "off" or first == "aus" then
        P.setAll(false)
        P.say(string.format(P.text("SEND_OFF"), P.names()))
    elseif first == "clear" then
        P.clear(second == "all" or second == "alles")
    elseif first == "fenster" or first == "window" then
        if #lib.order == 0 then
            P.say(P.text("NONE"))
        elseif P.inCombat() then
            S.forceConsent = true
            S.windowsWaiting = true
        else
            S.consentDone = true
            P.showConsent()
        end
    elseif first == "versions" or first == "version" or first == "versionen" then
        P.versions()
    else
        P.help()
    end
end

function P.help()
    local lines = P.text("HELP")
    local slash = P.slash()
    for index = 1, #lines do
        P.say(string.format(lines[index], slash))
    end
end

function P.attachEarly(rec)
    local answered, enabled = P.answered()
    if answered and rec.store.consentShown ~= true then
        rec.store.consentShown = true
        rec.store.enabled = enabled
    end
    for index = 1, #lib.order do
        local other = lib.addons[lib.order[index]]
        if other ~= rec and other.store.collector then
            rec.store.collector = true
        end
    end
end

function lib:Register(addonName, prefix, store, handlers)
    if type(addonName) ~= "string" or type(prefix) ~= "string" or string.len(prefix) > 16
        or type(store) ~= "table" or P.isSecretTable(store) then
        return nil
    end
    local rec = lib.addons[addonName]
    if not rec then
        rec = { name = addonName, pending = {}, tries = {} }
        lib.addons[addonName] = rec
        lib.order[#lib.order + 1] = addonName
    end
    rec.prefix = prefix
    rec.store = store
    rec.handlers = type(handlers) == "table" and handlers or {}
    P.ensureStore(store)
    lib.byPrefix = lib.byPrefix or {}
    lib.byPrefix[prefix] = rec
    P.registerPrefix(rec)
    P.attachEarly(rec)
    if S.loggedIn then
        P.scheduleWindows(P.CONSENT_DELAY)
    end
    return store
end

function lib:Queue(addonName, kind, key, payload)
    local rec = lib.addons[addonName]
    if not rec then
        return false, "unknown"
    end
    if not P.validKind(kind) then
        return false, "kind"
    end
    if not P.validPayload(payload) then
        return false, "payload"
    end
    key = P.normalKey(key)
    if not key then
        return false, "key"
    end
    local store = rec.store
    local answered = P.answered()
    if answered and store.enabled == false then
        return false, "off"
    end
    local h = P.hash(kind .. ";" .. payload)
    local done = store.sent[key]
    if type(done) == "table" and done.h == h and type(done.t) == "number" and P.now() - done.t < P.SENT_KEEP then
        return false, "known"
    end
    local index, entry = P.findQueued(store, key)
    if entry then
        if entry.h == h then
            return true, "same"
        end
        entry.kind, entry.payload, entry.h, entry.t = kind, payload, h, P.now()
        rec.tries[key] = nil
    else
        store.queue[#store.queue + 1] = { kind = kind, key = key, payload = payload, h = h, t = P.now() }
        while #store.queue > P.QUEUE_MAX do
            local old = table.remove(store.queue, 1)
            if old then
                rec.pending[old.key] = nil
            end
        end
    end
    if not answered and S.loggedIn then
        P.scheduleWindows(0)
    end
    if not P.blocker(rec) then
        pcall(P.flush, rec)
    end
    return true
end

function lib:SetCollector(addonName, enabled)
    local rec = lib.addons[addonName]
    if not rec then
        return false
    end
    rec.store.collector = enabled and true or false
    if enabled then
        rec.store.knownCollector = nil
        P.announce(true)
        P.startTicker()
    end
    return true
end

function lib:IsCollector(addonName)
    local rec = lib.addons[addonName]
    return rec and rec.store.collector == true or false
end

function lib:SetEnabled(enabled)
    P.setAll(enabled)
    return true
end

function lib:IsEnabled(addonName)
    local rec = lib.addons[addonName]
    if not rec then
        return false
    end
    return rec.store.enabled ~= false
end

function lib:Flush()
    P.kick()
end

function lib:Hash(text)
    return P.hash(text)
end

function lib:Clean(text, limit)
    return P.clean(text, limit)
end

function lib:CompareVersions(a, b)
    return P.compare(a, b)
end

function lib:UpdateNotice(addonName, version, own, line)
    local rec = lib.addons[addonName]
    if not rec then
        return nil
    end
    return P.updateNotice(rec, version, own, line)
end

function lib:Received(addonName, kind)
    local rec = lib.addons[addonName]
    local list = {}
    if not rec then
        return list
    end
    local order = rec.store.receivedOrder
    for index = 1, #order do
        local item = order[index]
        if type(item) == "table" and (kind == nil or item.kind == kind) then
            local bucket = rec.store.received[item.kind]
            local entry = type(bucket) == "table" and bucket[item.key]
            if type(entry) == "table" then
                list[#list + 1] = { kind = item.kind, key = item.key, payload = entry.payload,
                    sender = entry.sender, time = entry.time }
            end
        end
    end
    return list
end

function lib:ClearReceived(addonName, kind)
    local rec = lib.addons[addonName]
    if not rec then
        return false
    end
    local kept = {}
    local order = rec.store.receivedOrder
    for index = 1, #order do
        local item = order[index]
        if type(item) == "table" and kind ~= nil and item.kind ~= kind then
            kept[#kept + 1] = item
        end
    end
    rec.store.receivedOrder = kept
    if kind == nil then
        rec.store.received = {}
    else
        rec.store.received[kind] = nil
    end
    return true
end

function lib:ShowConsent()
    return P.showConsent()
end

lib.frame = lib.frame or CreateFrame("Frame")
lib.frame:SetScript("OnEvent", function(_, event, ...)
    pcall(P.onEvent, event, ...)
end)
for _, event in ipairs({ "CHAT_MSG_ADDON", "PLAYER_LOGIN", "PLAYER_ENTERING_WORLD", "GUILD_ROSTER_UPDATE",
    "PLAYER_REGEN_ENABLED" }) do
    pcall(lib.frame.RegisterEvent, lib.frame, event)
end

SLASH_BETTERSYNCLIB1 = P.SLASH
local slashList = rawget(_G, "SlashCmdList")
if type(slashList) == "table" then
    slashList["BETTERSYNCLIB"] = function(message)
        pcall(P.command, message)
    end
end
