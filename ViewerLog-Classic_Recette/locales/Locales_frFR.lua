local addonName, ns = ...

-- Localisation ViewerLog-Classic_Recette. Table et ns.L propres à la dépendance.

ns.locales = ns.locales or {}

ns.locales["frFR"] = {
    RECIPES_LABEL   = "Recettes %d / %d",
    RECIPES_NO_DATA = "Aucune donnée — ouvrez ce métier une fois",
    RECIPES_TOOLTIP = "%d / %d recettes connues",
    RECIPES_FOLD    = "Replier",
    RECIPES_UNFOLD  = "Déplier",
    RECIPES_OTHER   = "Autres",
}

-- Langue du client, repli enUS.
local active, base
function ns.L(key)
    if not active then
        base   = ns.locales["enUS"]
        active = ns.locales[GetLocale()] or base
    end
    return active[key] or base[key] or ("[VLREC:" .. key .. "]")
end
