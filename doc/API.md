# API de ViewerLog-Classic

Documentation de la table publique `_G.ViewerLogAPI` de l'addon World of Warcraft ViewerLog-Classic (anciennement ViewerLog). Dans ce document, « ViewerLog » désigne ViewerLog-Classic. Elle décrit ce que fait le code. Quand un commentaire du source contredit le code, la documentation suit le code et la contradiction est signalée dans la section Pièges.

Toutes les fonctions décrites ici sont des fonctions Lua globales accessibles par `_G.ViewerLogAPI`. Les fonctions internes (`ns.*`) ne sont pas documentées.

---

## 1. Introduction

### 1.1 Table publique et version

`_G.ViewerLogAPI` est créée vide par le noyau (`core/Init.lua`). Le noyau la remplit (`api/API.lua`), puis chaque module optionnel ajoute ses propres fonctions une fois chargé. Une fonction d'un module n'existe donc que si ce module est chargé.

Le champ `API_VERSION` vaut **2** (`core/Init.lua`, ligne 12). Il est distinct de la version du `.toc`, qui vaut `1.0.0`. Il est incrémenté à chaque changement cassant de l'API ou du format de `ViewerLogClassicDB`. Un consommateur écrit pour une version donnée doit vérifier l'égalité, ou refuser une version supérieure.

### 1.2 Déclaration de dépendance

Dans le `.toc` de votre addon :

```
## OptionalDeps: ViewerLog-Classic
```

Utilisez `## RequiredDeps: ViewerLog-Classic` si votre addon ne peut pas fonctionner sans ViewerLog. Une dépendance `OptionalDeps` garantit seulement l'ordre de chargement, si ViewerLog est installé. Elle ne garantit pas sa présence. Pour les modules, déclarez-les de la même façon (`## OptionalDeps: ViewerLog-Classic_Items`) et testez leur présence à l'exécution.

### 1.3 Exemple de démarrage

```lua
local ADDON_NAME, ns = ...

local function GetVL()
    local VL = _G.ViewerLogAPI
    if not VL or VL.API_VERSION ~= 2 then return nil end
    return VL
end

local f = CreateFrame("Frame")
f:RegisterEvent("PLAYER_LOGIN")
f:SetScript("OnEvent", function()
    local VL = GetVL()
    if not VL then
        print("ViewerLog absent ou version d'API incompatible.")
        return
    end

    -- Le noyau est là. Les modules sont optionnels : testez chacun.
    if VL.GetBags then
        print("Module ViewerLog-Classic_Items présent.")
    end
    if VL.GetCurrencies then
        print("Module ViewerLog-Classic_Monnaie présent.")
    end
end)
```

`ViewerLogClassicDB` est disponible dès le chargement des SavedVariables. Les données d'un personnage sont remplies seulement après `PLAYER_ENTERING_WORLD` et les scans différés décrits plus bas. `VL.IsReady()` ne signifie pas que le personnage est identifié (voir section 3.1).

### 1.4 Changement de nom

L'addon s'appelait `ViewerLog`. Avec le passage à `ViewerLog-Classic` :

| Élément | Avant | Maintenant |
|---|---|---|
| Dossier et nom dans les dépendances | `ViewerLog` | `ViewerLog-Classic` |
| Variable sauvegardée | `ViewerLogDB` | `ViewerLogClassicDB` |
| Table d'API | `_G.ViewerLogAPI` | `_G.ViewerLogAPI` (inchangée) |
| `API_VERSION` | 2 | 2 (inchangée) |
| Modules | `ViewerLog_Items`, etc. | `ViewerLog-Classic_Items`, etc. |

Un addon qui passe seulement par `_G.ViewerLogAPI` n'a que ses lignes de dépendances à modifier. Un addon qui lit `ViewerLogDB` directement doit lire `ViewerLogClassicDB`.

Les anciennes données sont copiées une seule fois, au chargement, si l'ancien addon `ViewerLog` est encore présent et activé (`core/Migration.lua`). L'ancienne table n'est pas modifiée.

---

## 2. Tableau récapitulatif

Légende des colonnes :
- **Réf.** : la fonction renvoie une référence directe vers la base ou vers un index interne. Modifier le résultat modifie les données sauvegardées.
- **Async** : l'effet est différé (frame suivante, délai `C_Timer`, ou attente de données du jeu).
- **Fenêtre** : la donnée n'est lisible que lorsqu'une fenêtre du jeu est ouverte.

### 2.1 Champs

| Nom | Type | Module | Section |
|---|---|---|---|
| `API_VERSION` | number (2) | noyau | 3.1 |

### 2.2 Fonctions

| Fonction | Module | Retour principal | Réf. | Async | Fenêtre | Section |
|---|---|---|---|---|---|---|
| `L(key)` | noyau | string | non | non | non | 3.1 |
| `IsReady()` | noyau | boolean | non | non | non | 3.1 |
| `IsRealm(key, value)` | noyau | boolean | non | non | non | 3.2 |
| `OpenOptionsPanel()` | noyau | aucun | non | non | non | 3.1 |
| `GetAllCharacters()` | noyau | table (liste de chaînes) | non | non | non | 3.2 |
| `GetCharacterByKey(key)` | noyau | table ou nil | **oui** | non | non | 3.2 |
| `GetCharacter(charName, realmName)` | noyau | table ou nil | **oui** | non | non | 3.2 |
| `GetCurrentCharData()` | noyau | charData, realm, player | **oui** (crée les entrées) | non | non | 3.2 |
| `ForEachCharacter(cb)` | noyau | aucun | **oui** (passé à cb) | non | non | 3.2 |
| `RegisterCallback(event, fn)` | noyau | boolean | non | non | non | 3.5 |
| `GetGold(charName, realmName)` | noyau | number | non | non | non | 3.3 |
| `GetAllGuilds()` | noyau | table ou nil | **oui** | non | non | 3.4 |
| `GetGuild(guildKey)` | noyau | table ou nil | **oui** | non | non | 3.4 |
| `DeleteGuildData(guildKey)` | noyau | boolean | suppression | non | non | 3.5 |
| `DeleteCharacter(realm, char)` | noyau | boolean | suppression | non | non | 3.5 |
| `GetCurrentCharacterKey()` | noyau | string ou nil | non | non | non | 3.6 |
| `GetPlayerIdentity()` | noyau | realm, name (ou nil, nil) | non | non | non | 3.6 |
| `GetReputations(charName, realmName)` | noyau | table ou nil | **oui** | non | non | 3.3 |
| `GetEstimatedRestedPct(charName, realmName)` | noyau | number ou nil | non | non | non | 3.3 |
| `GetFactionIconPath(faction)` | noyau | string ou nil, boolean | non | non | non | 3.7 |
| `GetBags(charName, realmName)` | Items | table ou nil | **oui** | non | non | 4.1 |
| `GetBank(charName, realmName)` | Items | table ou nil | **oui** | non | non | 4.1 |
| `GetInventoryInfo(itemID)` | Items | table ou nil | **oui** (index interne) | non (pas de reconstruction) | non | 4.1 |
| `GetTooltipEntry(itemID)` | Items | table ou nil | **oui** (index interne) | non (reconstruction synchrone si besoin) | non | 4.1 |
| `RefreshIndex()` | Items | aucun | non | différé | non | 4.1 |
| `InvalidateIndex(sources)` | Items | aucun | non | différé | non | 4.1 |
| `RegisterIndexSource(name, rebuild)` | Items | boolean | non | différé | non | 4.1 |
| `ScanItems()` | Items | aucun | non | **oui** | banque seulement | 4.1 |
| `ScanGuildBank()` | Guild | aucun | non | **oui** | coffre de guilde | 4.2 |
| `ScanReputations(debounce)` | Reput | aucun | non | **oui** si `debounce` | non | 4.3 |
| `GetBestReputationCharacter(factionID)` | Reput | charName, realm, class, entry ou nil | **oui** (entry) | non | non | 4.3 |
| `RegisterProfessionsCallback(fn)` | Professions | aucun | non | non | non | 4.4 |
| `ScanBasicProfessions()` | Professions | aucun | non | non | non | 4.4 |
| `ScanAllProfessions()` | Professions | aucun | non | **oui** | panneau de métier | 4.4 |
| `ScanCurrencies(debounce)` | Monnaie | aucun | non | **oui** si `debounce` | non | 4.5 |
| `GetCurrencies(charName, realmName)` | Monnaie | table ou nil | **oui** | non | non | 4.5 |
| `ScanOpenProfessionRecipes(debounce)` | Recette | aucun | non | **oui** si `debounce` | fenêtre de métier | 4.6 |
| `GetRecipes(charName, realmName)` | Recette | table ou nil | **oui** | non | non | 4.6 |

Le module `ViewerLog-Classic_Tooltip` n'ajoute aucune fonction (section 4.7).

---

## 3. Fonctions du noyau

Ces fonctions sont fournies par `ViewerLog-Classic` seul. Elles sont présentes dès que le noyau est chargé.

### 3.1 Version, état et localisation

#### `VL.API_VERSION`

- Type : number. Valeur actuelle : `2`.
- Effet : aucun.

#### `VL.L(key)`

- Paramètre : `key` (string), clé de chaîne interne au noyau.
- Retour : string. Langue du client, avec repli sur `enUS`. Si la clé est absente des deux, renvoie `"[VL:<key>]"`.
- Effet : aucun.
- Note : les clés appartiennent à l'interface de ViewerLog. Elles peuvent changer sans incrémenter `API_VERSION`. Ne les utilisez pas comme contrat stable.

#### `VL.IsReady()`

- Paramètre : aucun.
- Retour : boolean. `true` si `ViewerLogClassicDB` existe.
- Effet : aucun.
- Attention : `ViewerLogClassicDB` est créée au chargement du noyau. `IsReady()` vaut donc `true` bien avant que le personnage soit identifié. Pour savoir si un personnage est connu, utilisez `GetCurrentCharacterKey()`.

#### `VL.OpenOptionsPanel()`

- Paramètre : aucun.
- Retour : aucun.
- Effet : ouvre le panneau de réglages de ViewerLog.
- Attention : la fonction d'ouverture n'est définie qu'au `PLAYER_LOGIN` (`options/Minimap.lua`). Avant cet événement, l'appel ne fait rien, sans erreur.

### 3.2 Personnages

Les clés de personnage ont la forme `"Nom@Royaume"`. Le séparateur est `@`. Un royaume peut contenir des espaces et des tirets.

#### `VL.IsRealm(key, value)`

- Paramètres :
  - `key` (string), clé de premier niveau de `ViewerLogClassicDB`.
  - `value` (any), valeur associée.
- Retour : boolean. `true` si `key` n'est pas une clé réservée et si `value` est une table.
- Effet : aucun.
- Usage : filtrer les royaumes parmi les clés de `ViewerLogClassicDB`. Les clés réservées sont listées en section 6.4.

#### `VL.GetAllCharacters()`

- Paramètre : aucun.
- Retour : table, liste de chaînes `"Nom@Royaume"`. Liste vide si aucun personnage. L'ordre n'est pas défini.
- Effet : aucun. La liste est une copie, la modifier n'a pas d'effet sur la base.

#### `VL.GetCharacterByKey(key)`

- Paramètre : `key` (string), au format `"Nom@Royaume"`.
- Retour : table `charData`, ou `nil` si la clé ne contient pas de `@` ou si le personnage est inconnu. `key` doit être une chaîne : `nil` provoque une erreur.
- Effet : aucun.
- **Référence directe** : le résultat est la table sauvegardée. Ne la modifiez pas.

```lua
local ch = VL.GetCharacterByKey("Thrall@Hurlevent")
if ch then print(ch.class, ch.level) end
```

#### `VL.GetCharacter(charName, realmName)`

- Paramètres :
  - `charName` (string), nom du personnage.
  - `realmName` (string), royaume tel qu'il est stocké.
- Retour : table `charData`, ou `nil`.
- Effet : aucun.
- **Référence directe** : voir `GetCharacterByKey`.
- Attention à l'ordre des paramètres : `charName` d'abord, puis `realmName`. Cet ordre n'est pas celui de `DeleteCharacter` ni de `GetPlayerIdentity` (voir section 7).

#### `VL.GetCurrentCharData()`

- Paramètre : aucun.
- Retour : trois valeurs, dans cet ordre : `charData`, `realm`, `player`. En cas d'échec, `nil, nil, nil`. L'échec survient si l'identité du personnage n'est pas disponible.
- **Effet de bord** : crée `ViewerLogClassicDB[realm]` et `ViewerLogClassicDB[realm][player]` s'ils n'existent pas.
- **Référence directe** : `charData` est la table sauvegardée du personnage connecté.

```lua
local charData, realm, player = VL.GetCurrentCharData()
if charData then
    print(player, realm)
end
```

#### `VL.ForEachCharacter(cb)`

- Paramètre : `cb` (function), appelée comme `cb(charName, realmName, charData)` pour chaque personnage connu.
- Retour : aucun.
- Effet : aucun, sauf ce que fait `cb`.
- **Référence directe** : le troisième argument est la table sauvegardée.
- Attention : l'itération utilise `pairs` sur `ViewerLogClassicDB`. N'ajoutez pas de personnage ni de royaume dans `cb` : le comportement de Lua n'est alors pas défini. Une erreur dans `cb` n'est pas interceptée et interrompt le parcours.

### 3.3 Données personnage : or, XP reposé, réputations

#### `VL.GetGold(charName, realmName)`

- Paramètres : `charName` (string), `realmName` (string).
- Retour : number, or du personnage en cuivres. Renvoie `0` si le personnage ou le champ `gold` est absent.
- Effet : aucun.

#### `VL.GetReputations(charName, realmName)`

- Paramètres : `charName` (string), `realmName` (string).
- Retour : table `reputations` indexée par `factionID` (number), ou `nil` si le personnage ou ses réputations sont absents. Structure en section 6.3.
- Effet : aucun.
- **Référence directe** : table sauvegardée.

#### `VL.GetEstimatedRestedPct(charName, realmName)`

- Paramètres : `charName` (string), `realmName` (string).
- Retour : number entier entre 0 et 150 (pourcentage d'XP reposé estimé), ou `nil`. Renvoie `nil` si le personnage est absent, si ses données de repos manquent, ou si l'XP reposé estimé est nul. Une XP reposée inférieure à 1 % donne `0`.
- Effet : aucun.
- Détail : l'estimation est une projection hors ligne. Elle ajoute le gain accumulé depuis `rested.updatedAt` si le personnage était en zone de repos. Le gain vaut 5 % de l'XP maximum par tranche de 8 heures. Le plafond est de 150 % de l'XP maximum.

### 3.4 Guildes

Le format de clé d'une guilde est `"NomGuilde-Royaume"`, avec un tiret. Voir la note et les pièges en section 7.

#### `VL.GetAllGuilds()`

- Paramètre : aucun.
- Retour : table `ViewerLogClassicDB.guilds`, indexée par clé de guilde. Renvoie `nil` si aucune guilde n'a jamais été enregistrée.
- **Référence directe** : table sauvegardée.

#### `VL.GetGuild(guildKey)`

- Paramètre : `guildKey` (string), par exemple `"MaGuilde-Hurlevent"`.
- Retour : table d'entrée de guilde, ou `nil`.
- Effet : aucun.
- **Référence directe**.

Structure de l'entrée : section 6.6.

### 3.5 Suppression et callbacks

#### `VL.RegisterCallback(event, fn)`

- Paramètres :
  - `event` (string), nom d'événement interne. Événements disponibles : `"CHARACTER_DELETED"` et `"GUILD_DELETED"` (section 5).
  - `fn` (function), fonction appelée à chaque émission.
- Retour : boolean. `true` si l'enregistrement a réussi. `false` si `event` n'est pas une chaîne ou si `fn` n'est pas une fonction.
- Effet : ajoute `fn` à la liste des écouteurs de `event`. Il n'existe pas de fonction de désenregistrement.

```lua
VL.RegisterCallback("CHARACTER_DELETED", function(realm, char)
    print("Supprimé :", char, realm)
end)
```

#### `VL.DeleteCharacter(realm, char)`

- Paramètres :
  - `realm` (string), royaume. **Premier** paramètre.
  - `char` (string), nom du personnage. **Second** paramètre.
- Retour : boolean. `true` si le personnage existait et a été supprimé. `false` si les paramètres sont absents ou si le personnage est inconnu.
- **Effet de bord** : supprime `ViewerLogClassicDB[realm][char]`. Si le royaume n'a plus aucun personnage, supprime aussi `ViewerLogClassicDB[realm]`. Émet `CHARACTER_DELETED(realm, char)` après la suppression. La suppression est définitive.

#### `VL.DeleteGuildData(guildKey)`

- Paramètre : `guildKey` (string), clé de guilde.
- Retour : boolean. `true` si l'entrée existait et a été supprimée. `false` sinon.
- **Effet de bord** : supprime `ViewerLogClassicDB.guilds[guildKey]`. Émet `GUILD_DELETED(guildKey)`. La suppression est définitive.

### 3.6 Identité du personnage connecté

#### `VL.GetPlayerIdentity()`

- Paramètre : aucun.
- Retour : **deux valeurs, dans cet ordre : `realm`, `name`**. En cas d'échec, `nil, nil`.
- Effet : aucun. Le résultat est mis en cache pour la session dès qu'il est valide.
- Détail : sur WoW Forever (noms uniques régionaux), `name` contient le séparateur de nom de famille et `realm` est le nom du ruleset (`"PvE"`, `"PvP"`, `"RP"`, `"RPPvP"` ou `"HC"`).

```lua
local realm, name = VL.GetPlayerIdentity()
```

#### `VL.GetCurrentCharacterKey()`

- Paramètre : aucun.
- Retour : string `"Nom@Royaume"` du personnage connecté, ou `nil`.
- Effet : aucun.

### 3.7 Icônes de faction

#### `VL.GetFactionIconPath(faction)`

- Paramètre : `faction` (string), `"Horde"` ou `"Alliance"`.
- Retour : deux valeurs, dans cet ordre : `path` (string, chemin de texture sans balise `|T|t`), puis `isBig` (boolean).
  - `isBig` vaut `true` sur TBC Classic et MoP Classic, où les icônes d'origine sont absentes. Le chemin renvoyé est alors celui du cadre joueur, qu'il faut afficher plus grand.
  - Pour une faction inconnue, renvoie `nil` puis le booléen `isBig`. Le second retour n'est donc pas `nil` même dans ce cas.
- Effet : aucun.

---

## 4. Fonctions des modules

Chaque module ajoute ses fonctions à `_G.ViewerLogAPI` au moment de son chargement. **Une fonction de module est absente si le module n'est pas installé ou désactivé.** Testez sa présence avant de l'appeler :

```lua
if VL.GetBags then
    local bags = VL.GetBags("Thrall", "Hurlevent")
end
```

Chaque module dépend de `ViewerLog-Classic`. Les modules ne partagent que `ViewerLogClassicDB` et `_G.ViewerLogAPI`.

### 4.1 ViewerLog-Classic_Items

Données des sacs, de la banque, du courrier et des enchères, avec un index d'infobulle.

Ce module lit les données de sac à tout moment. La banque n'est lue que fenêtre ouverte. Le courrier n'est lu que boîte ouverte. Les enchères ne sont lues que maison des ventes ouverte. Voir section 7.

#### `VL.GetBags(charName, realmName)`

- Paramètres : `charName` (string), `realmName` (string).
- Retour : table `bags`, ou `nil`.
- Effet : aucun.
- **Référence directe**.
- Structure : `bags[bagID][slot] = { id = itemID, count = n, link = hyperlink }`. `bagID` est un identifiant Blizzard (de 0 au dernier sac équipé). Un emplacement sans sac équipé est absent de la table ; un sac équipé mais vide y figure comme table vide. Un slot vide est absent de son sac. Le champ `link` peut être `nil`.

```lua
local bags = VL.GetBags("Thrall", "Hurlevent")
if bags then
    for bagID, slots in pairs(bags) do
        for slot, item in pairs(slots) do
            print(bagID, slot, item.id, item.count)
        end
    end
end
```

#### `VL.GetBank(charName, realmName)`

- Paramètres : `charName` (string), `realmName` (string).
- Retour : table `bank`, ou `nil`.
- Effet : aucun.
- **Référence directe**.
- Structure : identique à `GetBags`, avec les identifiants de conteneurs de banque Blizzard (conteneur de banque et sacs de banque, ou onglets de banque selon le client).
- Donnée de fenêtre : la banque n'est mise à jour que lorsqu'elle est ouverte. Sa valeur précédente reste sinon.

#### `VL.GetInventoryInfo(itemID)`

- Paramètre : `itemID` (number).
- Retour : entrée d'index `{ chars, guildCount, guilds?, sources? }`, ou `nil`. Structure en section 4.1.1.
- Effet : aucun, et **aucune reconstruction** de l'index n'est déclenchée.
- **Référence directe** vers l'index interne. Ne la modifiez pas.
- Attention : si des données ont changé depuis la dernière reconstruction, le résultat est périmé. Utilisez `GetTooltipEntry` pour un résultat à jour.

#### `VL.GetTooltipEntry(itemID)`

- Paramètre : `itemID` (number).
- Retour : entrée d'index, ou `nil`. Structure en section 4.1.1.
- **Effet de bord** : si des sources sont en attente, reconstruit l'index **de façon synchrone** avant de répondre. Le coût est proportionnel au nombre de personnages et de guildes. Le premier appel après des changements peut donc être coûteux.
- **Référence directe** vers l'index interne.

#### 4.1.1 Entrée d'index

```lua
entry = {
    chars      = { ["Nom@Royaume"] = ce, ... },  -- toujours présent, peut être vide
    guildCount = N,                              -- toujours présent
    guilds     = { [guildName] = N, ... },       -- présent seulement si une guilde possède l'objet
    sources    = { [sourceName] = { total = N, labels = { [label] = N } } },  -- présent si une source externe possède l'objet
}

ce = {
    char = "Nom", realm = "Royaume", class = "WARRIOR", faction = "Horde",
    bagCount = N, bankCount = N, mailCount = N, auctionCount = N,
}
```

- `bagCount`, `bankCount`, `mailCount`, `auctionCount` : quantités possédées, par personnage.
- `guilds` regroupe les quantités par nom de guilde, et non par clé de guilde.
- Une entrée vide est supprimée de l'index à chaque reconstruction.

#### `VL.RefreshIndex()`

- Paramètre : aucun.
- Retour : aucun.
- Effet : marque toutes les sources de l'index comme à reconstruire. La reconstruction est **différée** jusqu'au prochain `GetTooltipEntry`.

#### `VL.InvalidateIndex(sources)`

- Paramètre : `sources` (table), dont les **clés** sont les noms de sources. Les valeurs sont ignorées.
  - Sources propres : `chars` (sacs, banque, courrier, enchères) et `guild` (coffre de guilde).
  - Sources externes : noms enregistrés avec `RegisterIndexSource`.
- Retour : aucun.
- Effet : marque les sources indiquées comme à reconstruire. La reconstruction est **différée**. Un nom inconnu est ignoré sans erreur. `sources` est obligatoire : `nil` provoque une erreur.

```lua
VL.InvalidateIndex({ chars = true })
```

#### `VL.RegisterIndexSource(name, rebuild)`

- Paramètres :
  - `name` (string), nom de la source.
  - `rebuild` (function), appelée comme `rebuild(add)`. Pour chaque objet possédé, elle doit appeler `add(itemID, count, label)`. `label` est optionnel.
- Retour : boolean. `true` si l'enregistrement a réussi. `false` si `name` n'est pas une chaîne ou si `rebuild` n'est pas une fonction.
- Effet : enregistre la source et la marque à reconstruire. Les quantités de cette source sont remises à zéro avant chaque reconstruction, puis recalculées. Une erreur dans `rebuild` est transmise au gestionnaire d'erreurs de Lua. Les autres sources ne sont pas touchées.

```lua
VL.RegisterIndexSource("MaSource", function(add)
    add(19019, 3, "Mon onglet")
end)
```

#### `VL.ScanItems()`

- Paramètre : aucun.
- Retour : aucun.
- **Asynchrone** : planifie un scan complet des sacs à la frame suivante. Lance aussi un scan de la banque, qui n'écrit que si la banque est ouverte.
- Non couvert : le courrier et les enchères.
- Utilisé par `/vl scan`.

### 4.2 ViewerLog-Classic_Guild

Coffre de guilde.

#### `VL.ScanGuildBank()`

- Paramètre : aucun.
- Retour : aucun.
- **Asynchrone**. Ne fait rien si le coffre de guilde n'est pas ouvert ou si aucune session de scan n'existe.
- Effet : scanne tous les onglets accessibles, puis écrit `ViewerLogClassicDB.guilds[guildKey]` en remplaçant l'entrée précédente. L'écriture a lieu quand tous les objets ont leurs données chargées. Elle ne se produit donc pas si certaines données ne sont jamais chargées.
- Émet une invalidation de l'index `guild` après l'écriture.
- Ne fait rien à l'appel si le coffre est fermé. Un message de confirmation peut tout de même s'afficher dans `/vl guild` (section 8).

Le module enregistre aussi des gestionnaires internes, qui ne sont pas publics. Ils surveillent l'ouverture du coffre, les changements de slots, d'onglets et d'or.

### 4.3 ViewerLog-Classic_Reput

Réputations du personnage connecté.

#### `VL.ScanReputations(debounce)`

- Paramètre : `debounce` (boolean, optionnel).
  - `true` : scan **différé**. Attend 2 secondes sans nouvel appel, puis scanne par petits lots répartis sur plusieurs frames. Ce scan est suspendu tant que la fenêtre de réputation Blizzard est ouverte. Il reprend à sa fermeture.
  - `nil` ou `false` : scan **synchrone**, immédiat, en un seul passage. Annule un scan différé en attente et un scan étalé en cours.
- Retour : aucun.
- Effet : écrit `charData.reputations`. Seules les factions modifiées sont réécrites, avec un nouvel `updatedAt`. Une faction qui disparaît de la liste n'est pas supprimée de la base.
- Attention : le scan synchrone ouvre puis referme toutes les lignes de réputation (`ExpandAllFactionHeaders` puis `CollapseAllFactionHeaders`). Si la fenêtre Blizzard est ouverte, son état d'affichage change. Le scan différé évite ce cas.

#### `VL.GetBestReputationCharacter(factionID)`

- Paramètre : `factionID` (number).
- Retour : quatre valeurs, dans cet ordre : `charName` (string), `realmName` (string), `class` (string), `entry` (table de réputation du personnage).
  - Toutes les valeurs sont `nil` si l'API n'est pas prête, si `factionID` est absent, ou si aucun personnage ne possède cette faction.
- Effet : aucun.
- **Référence directe** vers `entry`.
- Ordre de comparaison :
  - Faction majeure (renom) : niveau de renom, puis niveau de paragon.
  - Autre faction : palier de réaction, puis valeur dans le palier, puis niveau de paragon.
- Le personnage connecté est inclus dans la comparaison. C'est l'infobulle qui l'exclut de son affichage.

### 4.4 ViewerLog-Classic_Professions

Métiers. Ce module reçoit les événements de compétence et d'ouverture de fenêtre de métier.

#### `VL.RegisterProfessionsCallback(fn)`

- Paramètre : `fn` (function), appelée **sans argument**.
- Retour : aucun. Ne renvoie pas de booléen, contrairement à `RegisterCallback`.
- Effet : ajoute `fn` à la liste. Une valeur qui n'est pas une fonction est ignorée sans erreur. Il n'existe pas de désenregistrement.
- Déclencheurs : fin du scan de base, fin de chaque scan approfondi d'un métier, et fin de la file de scan.
- Attention : les appels ne sont pas protégés par `pcall`. Une erreur dans `fn` interrompt la notification. Pendant un scan approfondi, elle empêche aussi la suite de la file. Voir section 7.

#### `VL.ScanBasicProfessions()`

- Paramètre : aucun.
- Retour : aucun.
- Effet **synchrone** : lit `GetProfessions()` et écrit `charData.professions`. Met à jour nom, icône, rang et rang maximal. Ajoute les métiers nouveaux. Retire les métiers absents des emplacements actuels. Ne fait rien si aucun métier n'est trouvé. Notifie ensuite les callbacks.

#### `VL.ScanAllProfessions()`

- Paramètre : aucun.
- Retour : aucun.
- **Asynchrone** : scan approfondi séquentiel, un métier après l'autre, avec des délais de 0,3 seconde.
- Ne fait rien si `C_TradeSkillUI` est absent ou si un scan est déjà en cours.
- Retire d'abord les métiers absents des emplacements actuels.
- Pour chaque métier, le scan approfondi n'est fait que si la fenêtre de métier est ouverte. Sinon, une entrée de repli avec le rang de base est écrite. La fonction n'ouvre aucune fenêtre.
- Lit les paliers d'extension et le rang de base du métier ouvert.

### 4.5 ViewerLog-Classic_Monnaie

Monnaies découvertes, à l'exception de l'or.

#### `VL.ScanCurrencies(debounce)`

- Paramètre : `debounce` (boolean, optionnel).
  - `true` : scan différé de 1,5 seconde. Absorbe les rafales d'événements.
  - `nil` ou `false` : scan immédiat.
- Retour : aucun.
- Effet : **remplace** `charData.currencies` par la liste complète des monnaies découvertes. Une monnaie qui n'est plus découverte disparaît.
- Effet de bord : déplie temporairement les en-têtes repliés de la liste des monnaies, puis restaure leur état.

#### `VL.GetCurrencies(charName, realmName)`

- Paramètres : `charName` (string), `realmName` (string).
- Retour : table indexée par `currencyID` (number), ou `nil`. Structure en section 6.5.
- Effet : aucun.
- **Référence directe**.

### 4.6 ViewerLog-Classic_Recette

Recettes de métier.

#### `VL.ScanOpenProfessionRecipes(debounce)`

- Paramètre : `debounce` (boolean, optionnel).
  - `true` : scan différé de 1 seconde.
  - `nil` ou `false` : scan immédiat.
- Retour : aucun.
- Ne lit que la fenêtre de métier ouverte. Ne fait rien si elle n'est pas prête.
- Effet : **fusionne** les recettes lues dans `charData.recipes[profName].entries`. Une recette absente de la lecture actuelle n'est pas supprimée. La table est réécrite seulement si quelque chose a changé.
- Effet de bord sur les clients modernes : pendant la lecture, les filtres de la fenêtre de métier sont réglés pour afficher toutes les recettes, sans filtre de niveau ni de disponibilité, puis les réglages précédents sont restaurés.

#### `VL.GetRecipes(charName, realmName)`

- Paramètres : `charName` (string), `realmName` (string).
- Retour : table indexée par nom de métier, ou `nil`. Structure en section 6.5.
- Effet : aucun.
- **Référence directe**.

### 4.7 ViewerLog-Classic_Tooltip

Ce module **n'ajoute aucune fonction** à `_G.ViewerLogAPI`. Il ne fait qu'ajouter des lignes aux infobulles d'objets, à partir des données de `ViewerLog-Classic_Items` (`GetTooltipEntry`). Sans `ViewerLog-Classic_Items`, il n'affiche rien.

Réglages lus depuis `ViewerLogClassicDB.settings` : `disableTooltip`, `tooltipOnShift`, `hideTooltipIcons`, `hideGuildTooltip`, `hideRealmTooltip` (section 6.8).

---

## 5. Callbacks et événements

### 5.1 Événements du noyau (`RegisterCallback`)

Émis par `api/API.lua`. Chaque écouteur reçoit exactement les arguments indiqués.

| Événement | Arguments | Émis par | Moment |
|---|---|---|---|
| `CHARACTER_DELETED` | `realm` (string), `char` (string) | `DeleteCharacter` | Après la suppression, seulement si le personnage existait |
| `GUILD_DELETED` | `guildKey` (string) | `DeleteGuildData` | Après la suppression, seulement si l'entrée existait |

Ordre et erreurs :
- Les écouteurs d'un même événement sont appelés dans l'ordre d'enregistrement.
- Chaque écouteur est appelé sous `pcall`. Une erreur est transmise à `geterrorhandler()`, puis les écouteurs suivants sont appelés.
- La liste des écouteurs ne peut pas être réduite. Un écouteur enregistré reste actif jusqu'au rechargement de l'interface.
- Dans ViewerLog, `ViewerLog-Classic_Items` écoute les deux événements pour invalider son index.

Les suppressions faites par le module Guild (`ns.DeleteGuild`) et la fusion de doublons de guildes ne sont pas publiques. Elles n'émettent pas `GUILD_DELETED`.

### 5.2 Callback de métiers (`RegisterProfessionsCallback`)

- Argument : aucun.
- Moments : après `ScanBasicProfessions` si au moins un métier est trouvé ; après chaque métier du scan approfondi ; à la fin de la file.
- Erreurs : non protégées. Une erreur interrompt la notification. Pendant un scan approfondi, la file ne reprend plus, et `scanInProgress` reste vrai jusqu'au rechargement. Les scans suivants ne démarrent plus.

### 5.3 Source d'index (`RegisterIndexSource`)

- Argument : `add(itemID, count, label)`, fourni par ViewerLog.
- Moment : pendant la reconstruction de l'index, c'est-à-dire lors d'un `GetTooltipEntry` ou d'un `BuildTooltipIndex` interne qui suit une invalidation.
- Erreurs : protégées par `pcall`. Une erreur est transmise à `geterrorhandler()`. Les appels à `add` faits avant l'erreur restent comptés.

### 5.4 Événements Blizzard surveillés

Ces événements déclenchent les écritures. Ils ne sont pas des callbacks publics.

| Module | Événements | Effet |
|---|---|---|
| Noyau | `PLAYER_LOGIN`, `PLAYER_ENTERING_WORLD`, `PLAYER_ALIVE`, `PLAYER_LOGOUT`, `PLAYER_LEAVING_WORLD`, `PLAYER_EQUIPMENT_CHANGED`, `PLAYER_MONEY`, `PLAYER_GUILD_UPDATE`, `GUILD_ROSTER_UPDATE`, `UPDATE_EXHAUSTION`, `PLAYER_UPDATE_RESTING`, `PLAYER_XP_UPDATE`, `TIME_PLAYED_MSG` | Identité, or, équipement, guilde, XP reposé, temps joué |
| Items | `BAG_UPDATE`, `BANKFRAME_OPENED/CLOSED`, `PLAYERBANKSLOTS_CHANGED`, `MAIL_SHOW`, `MAIL_INBOX_UPDATE`, `MAIL_CLOSED`, `AUCTION_HOUSE_SHOW/CLOSED`, `AUCTION_CANCELED`, `AUCTION_HOUSE_AUCTION_CREATED`, `OWNED_AUCTIONS_UPDATED` (ou `AUCTION_OWNED_LIST_UPDATE` sur Classic) | Sacs, banque, courrier, enchères |
| Guild | `GUILDBANKBAGSLOTS_CHANGED`, `GUILDBANK_UPDATE_TABS`, `GUILDBANK_UPDATE_MONEY`, `GUILDBANK_UPDATE_WITHDRAWMONEY`, `PLAYER_INTERACTION_MANAGER_FRAME_SHOW/HIDE` (type coffre de guilde) | Coffre de guilde |
| Reput | `PLAYER_LOGIN`, `PLAYER_ENTERING_WORLD`, `PLAYER_LOGOUT`, `PLAYER_LEAVING_WORLD`, `UPDATE_FACTION`, `QUEST_LOG_UPDATE`, `MAJOR_FACTION_RENOWN_LEVEL_CHANGED`, `MAJOR_FACTION_UNLOCKED` | Réputations |
| Professions | `PLAYER_LOGIN`, `SKILL_LINES_CHANGED`, `TRADE_SKILL_SHOW` | Métiers |
| Monnaie | `PLAYER_ENTERING_WORLD`, `PLAYER_LOGOUT`, `PLAYER_LEAVING_WORLD`, `CURRENCY_DISPLAY_UPDATE` | Monnaies |
| Recette | `TRADE_SKILL_SHOW`, `TRADE_SKILL_LIST_UPDATE` | Recettes |

---

## 6. Structure de ViewerLogClassicDB

`ViewerLogClassicDB` est la variable sauvegardée (`SavedVariables: ViewerLogClassicDB`). Elle contient :
- une table par royaume, qui contient une table par personnage ;
- des clés réservées (section 6.4) ;
- la table `guilds` (section 6.6).

Les lignes indiquent quel module écrit le champ. Un champ absent signifie que le module correspondant n'a pas encore écrit la donnée, ou n'est pas installé.

### 6.1 Champs d'un personnage : `ViewerLogClassicDB[royaume][personnage]`

| Champ | Type | Écrit par | Détail |
|---|---|---|---|
| `level` | number | noyau (`ScanIdentity`) | Niveau. |
| `class` | string | noyau (`ScanIdentity`) | Nom de classe anglais, par exemple `"WARRIOR"`. |
| `faction` | string | noyau (`ScanIdentity`) | `"Horde"` ou `"Alliance"`. |
| `gold` | number | noyau (`ScanIdentity`, `PLAYER_MONEY`) | Or en cuivres. |
| `lastLogin` | number | noyau (`ScanIdentity`, hors déconnexion) | Horodatage `time()`. |
| `ilvl` | number | noyau (`ScanItemLevel`) | Niveau d'objet moyen équipé, arrondi. Écrit seulement si la valeur est supérieure à 0. |
| `guild` | string | noyau (`ScanCharacterMeta`, `PLAYER_GUILD_UPDATE`) | Nom de la guilde. Supprimé seulement par `PLAYER_GUILD_UPDATE` hors guilde. |
| `maxXP` | number | noyau (`ScanCharacterMeta`) | XP nécessaire au niveau suivant. |
| `rested` | table | noyau (`ScanCharacterMeta`) | Voir ci-dessous. |
| `timePlayed` | number | noyau (`TIME_PLAYED_MSG`) | Temps joué total, en secondes. |
| `gear` | table | noyau (`ScanEquipment`) | `gear[slotName]` = lien de l'objet équipé sans son enveloppe de couleur. Voir ci-dessous. |
| `equipIlvl` | table | noyau (`ScanEquipment`) | `equipIlvl[slotName]` = niveau d'objet de l'objet équipé. |
| `bags` | table | Items | `bags[bagID][slot] = { id, count, link }`. |
| `bank` | table | Items | Même format que `bags`, pour la banque. |
| `mail` | table (liste) | Items | `{ { id, count }, ... }`. Supprimé si le courrier est vide. |
| `auctions` | table | Items | `{ [itemID] = quantité }`. Supprimé si la liste est vide. |
| `reputations` | table | Reput | Section 6.3. |
| `professions` | table (liste) | Professions | Section 6.2. |
| `currencies` | table | Monnaie | Section 6.5. |
| `recipes` | table | Recette | Section 6.5. |

`rested` :

```lua
rested = {
    currentRestedXP = N,   -- XP reposé au moment du scan
    currentXP       = N,   -- XP actuel
    maxXP           = N,   -- XP maximum du niveau
    isRestingArea   = bool,
    updatedAt       = time(),
}
```

`gear` et `equipIlvl` ont pour clés les noms de slots `HEADSLOT`, `NECKSLOT`, `SHOULDERSLOT`, `BACKSLOT`, `CHESTSLOT`, `WRISTSLOT`, `HANDSSLOT`, `WAISTSLOT`, `LEGSSLOT`, `FEETSLOT`, `FINGER0SLOT`, `FINGER1SLOT`, `TRINKET0SLOT`, `TRINKET1SLOT`, `MAINHANDSLOT`, `SECONDARYHANDSLOT`. Un emplacement vide n'a pas d'entrée. Les objets de sac, de carquois, de munitions et les objets ignorés sont exclus.

La valeur de `gear[slotName]` est extraite par `link:match("|H(.+)|h")`. Le motif est gourmand : la chaîne contient l'identifiant et le nom affiché, sous la forme `item:19019:...|h[Nom]`. Pour l'identifiant seul, utilisez `tonumber(value:match("item:(%d+)"))`.

### 6.2 Métiers : `charData.professions`

`professions` est une **liste** (tableau). Pour trouver un métier, il faut parcourir la liste et comparer `name`.

Champs d'une entrée :

| Champ | Type | Écrit par | Détail |
|---|---|---|---|
| `name` | string | Professions | Nom localisé du métier. Clé de recherche. |
| `icon` | number ou string | Professions | Icône. |
| `skillLine` | number | Professions | Identifiant de compétence de base. |
| `rawSkillLine` | number | Professions (scan approfondi) | Identifiant brut de la compétence. Absent des entrées du scan de base. |
| `secondary` | boolean | Professions | `true` pour les métiers secondaires. |
| `basicRank`, `basicMax` | number | Professions | Rang et rang maximal du métier de base. |
| `tiers` | liste | Professions | Paliers. Chaque palier : `{ name, level, max, manual, tierID? }`. `manual` vaut toujours `false` dans le code actuel. |
| `knownRecipes` | table | Professions | Plus alimentée. Vide, sauf données conservées d'une ancienne version. Voir section 7. |
| `scanned` | boolean | Professions | `true` après un scan approfondi réussi. |
| `lastScan` | number | Professions | Horodatage du dernier scan. |

Les recettes sont stockées dans `charData.recipes`, et non ici.

### 6.3 Réputations : `charData.reputations`

Table indexée par `factionID` (number).

| Champ | Type | Détail |
|---|---|---|
| `name` | string | Nom de la faction. |
| `reaction` | number | Identifiant du palier de réaction (`standingID`). |
| `standing` | number | Valeur absolue de réputation. La progression dans le palier est `standing - bottom`, sur `top - bottom`. |
| `bottom`, `top` | number | Seuils du palier actuel. |
| `expansionGroup` | string | Nom de l'en-tête de niveau supérieur qui contient la faction. |
| `expansionOrder` | number | Index de cet en-tête. |
| `isMajor` | boolean | `true` pour une faction de renom. Présent seulement si l'API de renom renvoie des données. |
| `renown`, `renownEarned`, `renownCap`, `maxRenown` | number | Renom, progression, seuil et renom maximal. |
| `isUnlocked` | boolean | Présent seulement pour une faction de renom débloquée. |
| `paragonValue`, `paragonCap`, `paragonLevel` | number | Progression dans le cycle de paragon, seuil par niveau et niveau de paragon. |
| `paragonReady` | boolean | Présent si une récompense de paragon est disponible. |
| `updatedAt` | number | Horodatage de la dernière modification. |
| `isAccountWide` | — | **Documenté dans `api/API.lua` mais jamais écrit.** Voir section 7. |

### 6.4 Clés réservées et clés de premier niveau

`ViewerLogClassicDB` contient aussi des clés qui ne sont pas des royaumes. Elles sont exclues par `IsRealm` :

| Clé | Type | Statut |
|---|---|---|
| `settings` | table | Réglages (section 6.8). |
| `guilds` | table | Guildes (section 6.6). |
| `warbandBank`, `warbandGold`, `warbandCustomCategories`, `profFileIDs`, `disable2DPreview`, `hiddenExpansions`, `hiddenProfessions`, `woodPanelEnabled` | — | Héritées d'anciennes versions. Non écrites, mais réservées pour ignorer proprement une ancienne base. |
| `housing` | table | Réservée. Le module ViewerLog_Housing n'existe plus. |
| `guildsDedupVersion` | number | Écrit par le module Guild lors de la migration unique des doublons. Ce n'est pas une table, donc `IsRealm` l'ignore. Il n'est pas dans la liste réservée. |

Un royaume ne peut pas porter le nom d'une clé réservée. Toute table de premier niveau qui n'est pas réservée est considérée comme un royaume.

### 6.5 Monnaies, recettes

#### Monnaies : `charData.currencies`

Table indexée par `currencyID` (number).

```lua
currencies[currencyID] = {
    name      = "Nom de la monnaie",
    quantity  = N,
    icon      = iconFileID,   -- identifiant de fichier, pas un chemin
    updatedAt = time(),
}
```

Remplacée en entier à chaque scan.

#### Recettes : `charData.recipes`

Table indexée par nom de métier.

```lua
recipes["Forge"] = {
    entries       = { [key] = { name = "...", icon = ..., learned = bool, tier = "..." }, ... },
    total         = N,      -- nombre d'entrées
    known         = N,      -- nombre d'entrées apprises
    formatVersion = 2,
    updatedAt     = time(),
}
```

- `key` est le `recipeID` sur les clients modernes, et l'identifiant d'objet ou le nom sur les clients Classic. Traitez-le comme un identifiant opaque.
- `tier` est le nom de la racine de catégorie sur les clients modernes, et le nom du métier sur Classic.
- Sur Classic, `learned` vaut toujours `true`. La fenêtre ne liste que les recettes apprises.
- Si `formatVersion` change, la table du métier est recréée.

### 6.6 Guildes : `ViewerLogClassicDB.guilds`

Table indexée par clé de guilde `"NomGuilde-Royaume"`. Cette clé utilise un **tiret** comme séparateur.

```lua
guilds["MaGuilde-Hurlevent"] = {
    guildName   = "MaGuilde",
    realm       = "Hurlevent",
    scannedBy   = "Nom",            -- nom du personnage, sans royaume
    scanTime    = time(),
    guildLeader = "Nom",            -- sans royaume, peut être nil
    money       = N,                -- or du coffre, en cuivres
    details     = { visited = true },
    tabs        = {
        [i] = {
            name       = "Onglet",
            icon       = "...",
            isViewable = bool,
            items      = {
                [slot] = { id = itemID, count = N, link = "...", quality = N, icon = "..." },
            },
        },
    },
}
```

Le module Guild écrit cette table. Une entrée est remplacée en entier à chaque scan du coffre. Les onglets non accessibles ont `isViewable = false` et `items` vide.

### 6.7 Index d'infobulle

L'index n'est pas sauvegardé. Il est en mémoire, dans `ns.tooltipIndex` (interne). Il est construit à partir de `charData.bags`, `bank`, `mail`, `auctions` et de `guilds`. Sa structure est décrite en section 4.1.1.

### 6.8 Réglages : `ViewerLogClassicDB.settings`

Tous les réglages sont dans `ViewerLogClassicDB.settings`. Les clés `hide*` gardent leur nom, mais la case à cocher est inversée : **`true` signifie masqué**.

| Clé | Type | Écrit par l'interface | Lu par | Effet |
|---|---|---|---|---|
| `disableTooltip` | boolean | oui | Tooltip, Monnaie | Désactive les infobulles. Tooltip le lit à chaque affichage. Monnaie le lit au chargement pour décider d'enregistrer son hook, puis à chaque affichage. |
| `hideTooltipIcons` | boolean | oui | Tooltip, Monnaie | Masque les icônes de faction. |
| `hideGuildTooltip` | boolean | oui | Tooltip | Masque la ligne de guilde. |
| `hideRealmTooltip` | boolean | oui | Tooltip, Monnaie | Masque le royaume. |
| `tooltipOnShift` | boolean | non | Tooltip, Monnaie | Affiche l'infobulle seulement avec Maj. Aucune case de l'interface ne l'écrit. |
| `hideTooltip` | boolean | non | Monnaie | Désactive l'infobulle monnaie. Aucune case de l'interface ne l'écrit. |
| `theme` | string | oui | interface | Identifiant du thème. |
| `panelWidth`, `panelHeight` | number | oui | interface | Taille du panneau. |
| `legacyMigrated` | boolean | non | migration | `true` une fois les données de l'ancien `ViewerLogDB` reprises. Ne le modifiez pas. |
| `minimap` | table | oui | interface | Paramètres du bouton de minimap (LibDBIcon). |

---

## 7. Pièges

### 7.1 Ordre des paramètres

L'ordre n'est pas uniforme. Vérifiez chaque appel.

| Fonction | Ordre |
|---|---|
| `GetCharacter`, `GetBags`, `GetBank`, `GetReputations`, `GetCurrencies`, `GetRecipes`, `GetEstimatedRestedPct`, `GetGold` | `(charName, realmName)` |
| `GetCharacterByKey` | `("Nom@Royaume")` |
| `DeleteCharacter` | **`(realm, char)`** |
| `ForEachCharacter` (callback) | `cb(charName, realmName, charData)` |
| `GetPlayerIdentity` | **`(realm, name)`** |
| `GetCurrentCharData` | **`(charData, realm, player)`** |
| `GetBestReputationCharacter` | `(charName, realmName, class, entry)` |
| `CHARACTER_DELETED` | `(realm, char)` |

### 7.2 Références directes vers la base

Ces fonctions renvoient la table sauvegardée. Modifier le résultat modifie la base, et la donnée est sauvegardée à la fermeture :

`GetCharacter`, `GetCharacterByKey`, `GetCurrentCharData` (`charData`), `ForEachCharacter` (troisième argument), `GetReputations`, `GetAllGuilds`, `GetGuild`, `GetBags`, `GetBank`, `GetCurrencies`, `GetRecipes`, `GetBestReputationCharacter` (`entry`).

Ces fonctions renvoient une référence vers l'index interne. Ne la modifiez pas : elle serait écrasée à la prochaine reconstruction, ou elle fausserait l'affichage de l'infobulle : `GetInventoryInfo`, `GetTooltipEntry`.

Copiez les données avant de les modifier.

### 7.3 Effets de bord des lectures

- `GetCurrentCharData()` crée les entrées du personnage connecté. Appelez-la seulement pour écrire ou quand vous en avez besoin.
- `DeleteCharacter` et `DeleteGuildData` suppriment des données définitivement. Il n'y a pas de confirmation.
- `ScanCurrencies` déplie les en-têtes repliés de la liste des monnaies, puis les replie.
- `ScanReputations`, dans ses deux modes, déplie tous les en-têtes de réputation puis les replie **tous**. L'état précédent n'est pas restauré.
- `ScanOpenProfessionRecipes` modifie les filtres de la fenêtre de métier sur les clients modernes, puis les restaure.

### 7.4 Données lisibles seulement avec une fenêtre ouverte

- **Banque** : la partie banque de `ScanItems`, et la mise à jour de `bank`. Sans banque ouverte, la donnée précédente reste en place.
- **Courrier** : `charData.mail`. Mis à jour seulement boîte ouverte.
- **Hôtel des ventes** : `charData.auctions`. Mis à jour seulement maison des ventes ouverte.
- **Coffre de guilde** : `ScanGuildBank`, et `ViewerLogClassicDB.guilds`. Un scan n'est possible qu'à coffre ouvert.
- **Métier** : `ScanAllProfessions` (scan approfondi) et `ScanOpenProfessionRecipes`. Le panneau de métier doit être ouvert. `ScanBasicProfessions` ne demande pas de fenêtre.

Un scan appelé hors fenêtre ne lève pas d'erreur. Il ne fait simplement rien, ou il écrit une donnée de repli.

### 7.5 Opérations asynchrones

| Fonction | Délai |
|---|---|
| `ScanItems` | frame suivante |
| `ScanGuildBank` | attente des données d'objets, puis écriture |
| `ScanReputations(true)` | 2 secondes, puis scan par lots |
| `ScanCurrencies(true)` | 1,5 seconde |
| `ScanOpenProfessionRecipes(true)` | 1 seconde |
| `ScanAllProfessions` | 0,3 seconde par métier |
| `GetTooltipEntry` après invalidation | synchrone, reconstruction complète des sources en attente |

Après un appel asynchrone, la donnée n'est pas encore à jour. Relisez-la plus tard, ou utilisez un callback quand il existe.

### 7.6 Identité

- `IsReady()` est vrai dès que la base existe. Ne l'utilisez pas pour savoir si le personnage est connecté. Utilisez `GetCurrentCharacterKey()`.
- L'identité est mise en cache dès qu'elle est valide, pour toute la session.
- Sur WoW Forever (noms uniques régionaux), le royaume est le nom du ruleset (`"PvE"`, `"PvP"`, `"RP"`, `"RPPvP"`, `"HC"`), et non le nom du royaume.

### 7.7 Clés de guilde

- Le séparateur est un **tiret** : `"NomGuilde-Royaume"`. Le commentaire de `api/API.lua` indique `@`, ce qui ne correspond pas au code (`ViewerLog-Classic_Guild/scanner/Guild.lua`, fonction `GetGuildKey`).
- Ne découpez pas une clé de guilde sur `-` pour retrouver le royaume. Le nom de guilde et le royaume peuvent contenir des tirets. Utilisez `GetGuild` avec la clé complète, ou le champ `realm` de l'entrée.
- `scannedBy` et `guildLeader` sont des noms sans royaume.
- L'index d'infobulle regroupe les quantités de guilde par **nom** de guilde (`guilds[guildName]`). Deux guildes de même nom sur deux royaumes sont additionnées.

### 7.8 Index : lecture sans reconstruction

`GetInventoryInfo` ne reconstruit pas l'index. Après un changement, il peut renvoyer une donnée périmée, ou `nil` pour un objet qui vient d'être ajouté. Appelez `GetTooltipEntry` pour obtenir une valeur à jour.

`InvalidateIndex` ignore les **valeurs** de la table `sources`. Seules les clés comptent. `{ chars = false }` invalide quand même `chars`.

### 7.9 Callbacks de métiers

Une erreur dans un callback de `RegisterProfessionsCallback` n'est pas protégée. Pendant un scan approfondi, elle interrompt la file. `scanInProgress` reste vrai, donc `ScanAllProfessions` ne démarre plus jusqu'au rechargement de l'interface.

Protégez vos callbacks avec `pcall`.

### 7.10 Données de métiers

- `professions` est une liste. Ne l'indexez pas par nom.
- `knownRecipes` n'est plus alimentée : elle est vide, sauf données conservées d'une ancienne version. Les recettes sont dans `charData.recipes`.
- `ScanAllProfessions` ne change pas de métier dans la fenêtre. Si une fenêtre de métier est ouverte, les paliers lus sont ceux du métier affiché, mais ils sont enregistrés sous le nom de chaque métier de la file. Les `tiers` des autres métiers peuvent donc être faux jusqu'à leur prochaine ouverture.

### 7.11 Réputations

- `isAccountWide` est documenté dans `api/API.lua`, mais il n'est jamais écrit. Il est toujours `nil`.
- `ScanReputations()` sans argument ne suspend pas le scan si la fenêtre Blizzard est ouverte. Il ouvre puis referme les en-têtes. Utilisez `ScanReputations(true)` si la fenêtre peut être ouverte.
- Un scan ne supprime jamais une faction de `reputations`. Une faction retirée de la liste reste dans la base.

### 7.12 Monnaies et recettes

- `charData.currencies` est remplacée en entier à chaque scan. Une monnaie non découverte disparaît.
- `charData.recipes[métier].entries` est fusionné. Une recette absente de la lecture reste dans la table.

### 7.13 Guilde : valeur conservée

- `charData.guild` n'est effacé que par `PLAYER_GUILD_UPDATE` hors guilde. Si `GetGuildInfo` renvoie `nil` lors d'un autre scan, la valeur précédente est conservée.

### 7.14 Or à la déconnexion

Le commentaire de `scanner/Identity.lua` indique qu'à la déconnexion l'or n'est réécrit que s'il est supérieur à 0. Le code écrit l'or dès que `GetMoney()` renvoie un nombre, y compris 0. Le code fait foi : la valeur enregistrée à la déconnexion est toujours la valeur lue à cet instant.

### 7.15 Infobulles

- `ViewerLog-Classic_Tooltip` ne lit que `disableTooltip` pour désactiver. `hideTooltip` n'est pas vérifié, contrairement à Monnaie.
- L'infobulle d'objet n'affiche pas `auctionCount`. Les enchères sont dans l'index, mais pas dans le total affiché.

### 7.16 Table `ViewerLogClassicDB` pendant l'itération

`ForEachCharacter` et `GetAllCharacters` parcourent `ViewerLogClassicDB` avec `pairs`. Ajouter un personnage ou un royaume pendant ce parcours a un comportement indéfini. Lua autorise en revanche la suppression d'une entrée existante.

---

## 8. Commandes /vl

Les commandes `/vl` et `/viewerlog` sont insensibles à la casse et aux espaces de début et de fin.

| Commande | Action | Message affiché |
|---|---|---|
| `/vl options`, `/vl opt`, `/vl config` | Ouvre le panneau de réglages. Ne fait rien avant `PLAYER_LOGIN`. | aucun |
| `/vl scan` | Appelle `ScanItems()` et `ScanBasicProfessions()` si ces fonctions existent. | « Scan inventaire effectué. » Affiché même si ces modules sont absents. |
| `/vl reput` | Appelle `ScanReputations()` (synchrone) si le module existe. | « Scan réputations effectué. » ou « Dépendance ViewerLog-Classic_Reput non installée. » |
| `/vl guild` | Appelle `ScanGuildBank()` si le module existe. | « Scan coffre de guilde lancé. » ou « Aucun coffre de guilde ouvert. » si le module est absent. |
| Toute autre commande | Affiche l'aide. | aide |

Attention :
- `/vl guild` affiche « lancé » même si le coffre est fermé. Dans ce cas, `ScanGuildBank` ne fait rien.
- `/vl guild` affiche « Aucun coffre de guilde ouvert. » si le module est absent. Le message ne correspond pas à la cause.
- `/vl scan` n'inclut pas le courrier ni les enchères.

---

## Annexe : portée de cette documentation

Elle décrit le code du noyau et des modules `ViewerLog-Classic_*` en version 1.0.0. Elle a été établie par lecture du code, sans essai en jeu.
