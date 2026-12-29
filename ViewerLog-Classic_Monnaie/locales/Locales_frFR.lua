local addonName, ns = ...

-- Localisation ViewerLog-Classic_Monnaie. Table et ns.L propres à la dépendance.

ns.locales = ns.locales or {}

ns.locales["frFR"] = {
    TT_OWNED_BY   = "Possédé par",
    TT_TOTAL      = "Total",
}

-- Langue du client, repli enUS.
local active, base
function ns.L(key)
    if not active then
        base   = ns.locales["enUS"]
        active = ns.locales[GetLocale()] or base
    end
    return active[key] or base[key] or ("[VLM:" .. key .. "]")
end
