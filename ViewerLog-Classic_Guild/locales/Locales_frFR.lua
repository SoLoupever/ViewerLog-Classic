local addonName, ns = ...

-- Localisation ViewerLog-Classic_Guild. Table et ns.L propres à la dépendance.

ns.locales = {}

ns.locales["frFR"] = {
    -- scanner/Guild.lua — nom de fallback pour un onglet sans nom
    GUILD_TAB_FALLBACK = "Onglet ",
}

-- Langue du client, repli enUS.
local active, base
function ns.L(key)
    if not active then
        base   = ns.locales["enUS"]
        active = ns.locales[GetLocale()] or base
    end
    return active[key] or base[key] or ("[VLG:" .. key .. "]")
end
