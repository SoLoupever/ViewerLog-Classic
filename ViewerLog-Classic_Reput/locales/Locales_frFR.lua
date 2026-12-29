local addonName, ns = ...

ns.locales = {}

-- Français
ns.locales["frFR"] = {
    TT_BEST_CHAR = "Plus avancé :",
}

-- Langue du client, repli enUS.
local active, base
function ns.L(key)
    if not active then
        base   = ns.locales["enUS"]
        active = ns.locales[GetLocale()] or base
    end
    return active[key] or base[key] or ("[VLR:" .. key .. "]")
end
