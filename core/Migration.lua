local addonName, ns = ...

-- Reprise des données de l'ancien dossier "ViewerLog" (ViewerLogDB) dans la
-- nouvelle variable ViewerLogClassicDB, à la première connexion.
-- WoW nomme la sauvegarde d'après le dossier : seul l'ancien addon (réduit à son .toc,
-- chargé avant nous via OptionalDeps) peut relire les anciennes données.
-- Tout est copié : l'ancienne table reste intacte et sert de sauvegarde.

local legacy = _G.ViewerLogDB

-- Instantanés de scan : repris en bloc, jamais mélangés case par case
-- (sinon des objets disparus depuis réapparaîtraient).
local SNAPSHOT = {
    bags = true, bank = true, mail = true, auctions = true,
    gear = true, equipIlvl = true, currencies = true, rested = true,
    tabs = true, items = true,
}

local function Copy(value)
    if type(value) ~= "table" then return value end
    local t = {}
    for k, v in pairs(value) do t[k] = Copy(v) end
    return t
end

-- Table indexée 1..n.
local function IsList(t)
    local n = 0
    for _ in pairs(t) do n = n + 1 end
    for i = 1, n do
        if t[i] == nil then return false end
    end
    return n > 0
end

-- Complète dst avec src ; ce que dst contient déjà est conservé.
-- Une table vide (créée à la demande) compte comme absente.
local function Merge(dst, src)
    for key, value in pairs(src) do
        local current = dst[key]
        if current == nil or (type(current) == "table" and next(current) == nil) then
            dst[key] = Copy(value)
        elseif type(current) == "table" and type(value) == "table"
            and not SNAPSHOT[key]
            and not IsList(current) and not IsList(value) then
            Merge(current, value)
        end
    end
end

local frame = CreateFrame("Frame")
frame:RegisterEvent("ADDON_LOADED")
frame:SetScript("OnEvent", function(self, _, name)
    if name ~= addonName then return end
    self:UnregisterAllEvents()
    -- Ancien addon absent ou désactivé : on retentera à la prochaine connexion.
    if not legacy then return end

    local db = _G.ViewerLogClassicDB
    if not db then
        db = {}
        _G.ViewerLogClassicDB = db
    end
    -- Une seule fois : un perso supprimé ensuite ne doit pas réapparaître.
    -- Drapeau dans settings : à la racine, les tables sont des royaumes.
    if db.settings and db.settings.legacyMigrated then return end

    Merge(db, legacy)
    db.settings = db.settings or {}
    db.settings.legacyMigrated = true
end)
