local ADDON, ns = ...

local L = {}
ns.L = L

ns.LOCALES = { "enUS", "deDE", "frFR", "esES", "ruRU", "ptBR", "itIT", "koKR", "zhCN", "zhTW" }
ns.LOCALE_ALIASES = { enGB = "enUS", esMX = "esES", ptPT = "ptBR" }
ns.LOCALE_SHORT = {
    enUS = "en", deDE = "de", frFR = "fr", esES = "es", ruRU = "ru",
    ptBR = "pt", itIT = "it", koKR = "ko", zhCN = "zhCN", zhTW = "zhTW",
}
ns.LANGUAGE_ORDER = { "auto", "en", "de", "fr", "es", "ru", "pt", "it", "ko", "zhCN", "zhTW" }
ns.LANGUAGE_KEYS = {
    auto = "LANG_AUTO", en = "LANG_EN", de = "LANG_DE", fr = "LANG_FR", es = "LANG_ES", ru = "LANG_RU",
    pt = "LANG_PT", it = "LANG_IT", ko = "LANG_KO", zhCN = "LANG_ZHCN", zhTW = "LANG_ZHTW",
}
ns.LANGUAGES = { auto = true }
ns.LOCALE_OF = {}
for code, short in pairs(ns.LOCALE_SHORT) do
    ns.LANGUAGES[short] = true
    ns.LOCALE_OF[short] = code
end

local BASE = "enUS"
local stores = {}
ns.locales = setmetatable(stores, { __index = function(_, key)
    if type(key) ~= "string" then
        return nil
    end
    local code = ns.LOCALE_OF[key] or ns.LOCALE_ALIASES[key]
    if code then
        return rawget(stores, code)
    end
    return nil
end })

ns.localeProblems = ns.localeProblems or {}
ns.activeLocale = BASE
ns.activeLanguage = "en"

local function store(code)
    local found = rawget(stores, code)
    if type(found) ~= "table" then
        found = {}
        rawset(stores, code, found)
    end
    return found
end

local function lookup(key)
    local active = rawget(stores, ns.activeLocale)
    local value = active and rawget(active, key)
    if value == nil then
        local base = rawget(stores, BASE)
        value = base and rawget(base, key)
    end
    return value
end

function ns.registerLocale(code)
    local known = type(code) == "string" and ns.LOCALE_SHORT[code] ~= nil
    if not known then
        local problems = ns.localeProblems
        problems[#problems + 1] = "unknown locale " .. tostring(code)
        local log = ns.errorLog
        if type(log) == "table" and type(log.module) == "function" then
            pcall(log.module, "Locales", "unknown locale " .. tostring(code))
        end
        code = tostring(code)
    end
    local target = store(code)
    local writer = {}
    setmetatable(writer, {
        __index = target,
        __newindex = function(_, key, value)
            rawset(target, key, value)
            if not known or type(key) ~= "string" then
                return
            end
            if code == ns.activeLocale then
                rawset(L, key, value)
            elseif code == BASE then
                local active = rawget(stores, ns.activeLocale)
                if not (active and rawget(active, key) ~= nil) then
                    rawset(L, key, value)
                end
            end
        end,
    })
    return writer
end

function ns.hasText(key)
    if type(key) ~= "string" then
        return false
    end
    local ok, value = pcall(lookup, key)
    return ok and type(value) == "string" and value ~= ""
end

function ns.languageCode(value)
    if type(value) ~= "string" or value == "" then
        return nil
    end
    local wanted = string.lower(value)
    if wanted == "auto" then
        return "auto"
    end
    for code, short in pairs(ns.LOCALE_SHORT) do
        if string.lower(short) == wanted or string.lower(code) == wanted then
            return short
        end
    end
    for alias, code in pairs(ns.LOCALE_ALIASES) do
        if string.lower(alias) == wanted then
            return ns.LOCALE_SHORT[code]
        end
    end
    return nil
end

function ns.clientLanguage()
    local ok, client = pcall(GetLocale)
    if not ok or type(client) ~= "string" then
        return nil
    end
    local okSecret, secret = pcall(function()
        return type(issecretvalue) == "function" and issecretvalue(client)
    end)
    if okSecret and secret then
        return nil
    end
    local code = ns.LOCALE_ALIASES[client] or client
    return ns.LOCALE_SHORT[code]
end

function ns.languageFor(setting)
    local code = ns.languageCode(setting)
    if code and code ~= "auto" then
        return code
    end
    return ns.clientLanguage() or "en"
end

function ns.languageName(code)
    local key = ns.LANGUAGE_KEYS[code]
    if key then
        return L[key]
    end
    return tostring(code)
end

function ns.applyLanguage(code)
    code = ns.languageCode(code) or "auto"
    local target = ns.languageFor(code)
    local locale = ns.LOCALE_OF[target] or BASE
    for key in pairs(L) do
        L[key] = nil
    end
    local base = rawget(stores, BASE)
    if base then
        for key, value in pairs(base) do
            rawset(L, key, value)
        end
    end
    local active = rawget(stores, locale)
    if active and locale ~= BASE then
        for key, value in pairs(active) do
            rawset(L, key, value)
        end
    end
    ns.languageSetting = code
    ns.activeLanguage = target
    ns.activeLocale = locale
    for _, fn in ipairs(ns.languageCallbacks or {}) do
        pcall(fn, target)
    end
    return target
end

ns.languageCallbacks = ns.languageCallbacks or {}

function ns.onLanguageChanged(fn)
    if type(fn) == "function" then
        table.insert(ns.languageCallbacks, fn)
    end
end

local function textOrNil(value)
    if type(value) == "string" and value ~= "" then
        return value
    end
    return nil
end

function ns.dataName(entry, apiName)
    local lang = ns.activeLanguage
    local german, english
    if type(entry) == "table" then
        german = textOrNil(rawget(entry, "name"))
        english = textOrNil(rawget(entry, "en"))
    end
    local function api()
        if type(apiName) == "function" then
            local ok, value = pcall(apiName)
            if ok then
                local okText, text = pcall(textOrNil, value)
                if okText then
                    return text
                end
            end
            return nil
        end
        local okText, text = pcall(textOrNil, apiName)
        if okText then
            return text
        end
        return nil
    end
    if lang ~= "de" and lang ~= "en" then
        return api() or english or german
    end
    local static = german
    if lang == "en" then
        static = english
    end
    if ns.clientLanguage() == lang then
        return api() or static or german or english
    end
    return static or api() or german or english
end

ns.applyLanguage("auto")

setmetatable(L, { __index = function(_, key)
    local ok, value = pcall(lookup, key)
    if ok and value ~= nil then
        return value
    end
    return key
end })
