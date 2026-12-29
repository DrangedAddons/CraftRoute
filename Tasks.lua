-- Non-crafting steps as tasks the route stops at: training a rank, a book or quest that replaces
-- the trainer, buying supplies, learning a recipe before crafting it, and leveling steps that
-- aren't crafts (fishing). Each says what to do, where (nearest NPCs, with a Blizzard map pin),
-- what it needs and costs, and ticks itself off when the game shows it's done - with a manual
-- "Mark as done" as the fallback.
-- NPC locations come from the TrainerSpells addon when it's installed (profession trainers and
-- recipe vendors), plus a few guide NPCs it doesn't list. A reagent's Vendor button asks Questie
-- for that item's sellers when clicked; those coordinates are not saved here.
local _, CR = ...

---------------------------------------------------------------------------
-- NPC places
---------------------------------------------------------------------------
-- Guide NPCs TrainerSpells doesn't have (Classic positions).
local EXTRA_NPCS = {
  ["Old Man Heming"] = { { uiMapID = 1434, x = 27.8, y = 77.2 } },
  ["Shandrina"]      = { { uiMapID = 1440, x = 50.0, y = 67.2, faction = "A" } },
  ["Nat Pagle"]      = { { uiMapID = 1445, x = 58.4, y = 60.2 } },
}

-- Profession trainers missing from TrainerSpells' Forever data (positions from its Classic Era
-- data). Without them the Artisan recipe steps for that faction had no Pin.
local EXTRA_TRAINERS = {
  Leatherworking = { { name = "Drakk Stonehand", rank = 4, faction = "A", uiMapID = 1425, x = 13.39, y = 43.49 } },
  Alchemy        = { { name = "Rogvar", rank = 4, faction = "H", uiMapID = 1435, x = 48.53, y = 55.85 } },
}

local npcIndex   -- [name] = { { name, uiMapID, x, y, faction }, ... }
local indexedOn  -- which table Index last finished (ApplyTrainerSpells replaces CR.npcIndex)
local function AddNpc(name, loc, faction)
  if type(name) ~= "string" or name == "" or type(loc) ~= "table" or not loc.uiMapID or not loc.x then return end
  local list = npcIndex[name]
  if not list then list = {}; npcIndex[name] = list end
  for _, p in ipairs(list) do
    if p.uiMapID == loc.uiMapID and math.abs(p.x - loc.x) < 0.5 and math.abs(p.y - loc.y) < 0.5 then return end
  end
  table.insert(list, { name = name, uiMapID = loc.uiMapID, x = loc.x, y = loc.y, faction = faction })
end

local function AddTrainersAndExtras()
  for _, trainers in pairs(type(TrainerSpellsProfessionTrainers) == "table" and TrainerSpellsProfessionTrainers or {}) do
    for _, t in ipairs(trainers) do
      for _, loc in ipairs(t.locations or {}) do AddNpc(t.names and t.names.enUS, loc, t.faction) end
    end
  end
  -- spec trainers (Gnomish Engineer, Armorsmith, Dragonscale...) are in a table of their own
  local specTrainers = type(TrainerSpellsProfessionSpecTrainers) == "table" and TrainerSpellsProfessionSpecTrainers or {}
  for _, specs in pairs(specTrainers) do
    for _, spec in ipairs(specs) do
      for _, t in ipairs(spec.trainers or {}) do
        for _, loc in ipairs(t.locations or {}) do AddNpc(t.names and t.names.enUS, loc, t.faction) end
      end
    end
  end
  for _, list in pairs(EXTRA_TRAINERS) do
    for _, t in ipairs(list) do if not npcIndex[t.name] then AddNpc(t.name, t, t.faction) end end
  end
  for name, locs in pairs(EXTRA_NPCS) do
    if not npcIndex[name] then for _, l in ipairs(locs) do AddNpc(name, l, l.faction) end end
  end
end

local function Index()
  -- Vendor NPCs are recorded while ApplyTrainerSpells walks sourceLocations. Reuse that
  -- table. Still add profession trainers and the few guide NPCs it doesn't list.
  if CR.npcIndex and CR.tsVendors then
    if indexedOn == CR.npcIndex then return npcIndex end
    npcIndex = CR.npcIndex
    AddTrainersAndExtras()
    indexedOn = npcIndex
    return npcIndex
  end
  if npcIndex then return npcIndex end
  npcIndex = {}
  for _, bySkill in pairs(type(TrainerSpellsBuiltin_ProfessionRecipe) == "table" and TrainerSpellsBuiltin_ProfessionRecipe or {}) do
    for _, entries in pairs(bySkill) do
      for _, data in pairs(entries) do
        if type(data) == "table" then
          for _, loc in ipairs(data.sourceLocations or {}) do AddNpc(loc.npcName, loc, loc.faction) end
        end
      end
    end
  end
  AddTrainersAndExtras()
  indexedOn = npcIndex
  return npcIndex
end

-- "A" / "Alliance" / "H" / "Horde" / "AH" / nil
local function ForMyFaction(f)
  if not f or f == "" or f == "AH" then return true end
  local mine = UnitFactionGroup and UnitFactionGroup("player")
  if f == "A" or f == "Alliance" then return mine == "Alliance" end
  if f == "H" or f == "Horde" then return mine == "Horde" end
  return true
end

local function WorldPos(uiMapID, x, y)
  if not (C_Map and C_Map.GetWorldPosFromMapPos and CreateVector2D) then return nil end
  local ok, cont, pos = pcall(C_Map.GetWorldPosFromMapPos, uiMapID, CreateVector2D(x / 100, y / 100))
  if ok and cont and pos then return cont, pos.x, pos.y end
end

local function PlayerWorld()
  if not (C_Map and C_Map.GetBestMapForUnit and C_Map.GetPlayerMapPosition) then return nil end
  local mapID = C_Map.GetBestMapForUnit("player")
  local pos = mapID and C_Map.GetPlayerMapPosition(mapID, "player")
  if not pos then return nil end
  local x, y = pos:GetXY()
  return WorldPos(mapID, x * 100, y * 100)
end

local function ZoneName(uiMapID)
  local info = C_Map and C_Map.GetMapInfo and C_Map.GetMapInfo(uiMapID)
  return info and info.name or ("map " .. tostring(uiMapID))
end

-- Places for this faction, nearest first (same continent by distance, then the rest), with
-- .zone, .dist (yards, same continent only) and .far (other continent).
-- The same trainer list is asked for on every row. Remember the answer until the player
-- moves into another ~5% of the map (or the place list itself changes).
local nearestCache = {}
local nearestSeq = 0
local listIDs = setmetatable({}, { __mode = "k" })
local function PlaceListID(places)
  local id = listIDs[places]
  if not id then
    nearestSeq = nearestSeq + 1
    id = nearestSeq
    listIDs[places] = id
  end
  return id
end
local function Nearest(places, max)
  max = max or 3
  local mapID, bx, by = 0, 0, 0
  if C_Map and C_Map.GetBestMapForUnit then
    mapID = C_Map.GetBestMapForUnit("player") or 0
    if mapID ~= 0 and C_Map.GetPlayerMapPosition then
      local pos = C_Map.GetPlayerMapPosition(mapID, "player")
      if pos then
        local x, y = pos:GetXY()
        bx = math.floor((x or 0) * 20)
        by = math.floor((y or 0) * 20)
      end
    end
  end
  local key = PlaceListID(places) .. "\0" .. mapID .. "\0" .. bx .. "," .. by .. "\0" .. max
  local hit = nearestCache[key]
  if hit then return hit end
  local out = {}
  local pc, px, py = PlayerWorld()
  for _, p in ipairs(places) do
    if ForMyFaction(p.faction) then
      local e = { name = p.name, uiMapID = p.uiMapID, x = p.x, y = p.y, zone = ZoneName(p.uiMapID) }
      local c, wx, wy = WorldPos(p.uiMapID, p.x, p.y)
      if pc and c then
        if c == pc then e.dist = math.sqrt((wx - px) ^ 2 + (wy - py) ^ 2) else e.far = true end
      end
      table.insert(out, e)
    end
  end
  table.sort(out, function(a, b)
    if (a.dist ~= nil) ~= (b.dist ~= nil) then return a.dist ~= nil end
    if a.dist and b.dist then return a.dist < b.dist end
    return a.name < b.name
  end)
  local seen, trimmed = {}, {}
  for _, e in ipairs(out) do
    if not seen[e.name] then seen[e.name] = true; table.insert(trimmed, e) end
    if #trimmed >= max then break end
  end
  nearestCache[key] = trimmed
  return trimmed
end

-- Profession trainers who teach up to `rank` (1 Apprentice ... 4 Artisan) or beyond.
-- The list is stable for the session; callers must not rewrite its entries.
local trainerCache = {}
local function Trainers(profName, rank)
  rank = rank or 1
  local key = (profName or "") .. "\0" .. rank
  local cached = trainerCache[key]
  if cached then return cached end
  local list = {}
  local trainers = type(TrainerSpellsProfessionTrainers) == "table" and TrainerSpellsProfessionTrainers[profName]
  local listed = {}
  for _, t in ipairs(trainers or {}) do
    if t.names and t.names.enUS then listed[t.names.enUS] = true end
    if (t.rank or 1) >= rank then
      for _, loc in ipairs(t.locations or {}) do
        table.insert(list, { name = t.names and t.names.enUS or "?", uiMapID = loc.uiMapID, x = loc.x, y = loc.y,
                             faction = t.faction })
      end
    end
  end
  for _, t in ipairs(EXTRA_TRAINERS[profName] or {}) do
    if trainers and not listed[t.name] and t.rank >= rank then
      table.insert(list, { name = t.name, uiMapID = t.uiMapID, x = t.x, y = t.y, faction = t.faction })
    end
  end
  trainerCache[key] = list
  return list
end

-- The nearest `max` trainers (this faction) who teach profName from `rank` up - for the start page.
function CR.NearestTrainers(profName, rank, max)
  return Nearest(Trainers(profName, rank), max)
end

-- NPCs named in a step's text (faction-filtered text), whole names only.
local textCache = {}
local function NpcsInText(text)
  if not text or text == "" then return {} end
  if textCache[text] then return textCache[text] end
  local list = {}
  for name, locs in pairs(Index()) do
    if #name >= 4 then
      local s, e = text:find(name, 1, true)
      if s and not text:sub(s - 1, s - 1):match("%a") and not text:sub(e + 1, e + 1):match("%a") then
        for _, l in ipairs(locs) do table.insert(list, l) end
      end
    end
  end
  textCache[text] = list
  return list
end

-- Blizzard map pin (and the on-screen tracking arrow) on a place.
function CR.PinPlace(place)
  if not (C_Map and C_Map.SetUserWaypoint and UiMapPoint and UiMapPoint.CreateFromCoordinates) then
    CR.Print("Map pins aren't available in this client.")
    return
  end
  if C_Map.CanSetUserWaypointOnMap and not C_Map.CanSetUserWaypointOnMap(place.uiMapID) then
    CR.Print("Can't place a map pin in " .. (place.zone or "that zone") .. ".")
    return
  end
  -- WaypointUI installed: place it through its API so the waypoint carries the NPC's name (a
  -- plain Blizzard pin has no name - WaypointUI would call it "Map Pin"). It sets the Blizzard
  -- pin too. Coordinates are 0-100 there.
  local nav = WaypointUIAPI and WaypointUIAPI.Navigation
  local named = false
  if nav and nav.NewUserNavigation then
    local ok, res = pcall(nav.NewUserNavigation, { name = place.name, mapID = place.uiMapID, x = place.x, y = place.y })
    named = ok and res ~= nil
  end
  if not named then
    C_Map.SetUserWaypoint(UiMapPoint.CreateFromCoordinates(place.uiMapID, place.x / 100, place.y / 100))
    if C_SuperTrack and C_SuperTrack.SetSuperTrackedUserWaypoint then C_SuperTrack.SetSuperTrackedUserWaypoint(true) end
  end
  CR.Print(string.format("Map pin set: %s, %s (%.0f, %.0f).", place.name, place.zone or "", place.x, place.y))
end

-- Reagent sellers for one item, from Questie, for this character's faction. Kept for the session
-- so a busy vendor list (thread, vials) is only walked once. A miss while Questie's zone map is
-- still starting is not remembered, so the next click tries again. An empty list is remembered:
-- the lookup finished and there was nothing to pin. Questie's Forever coordinates are already on
-- the redrawn maps, so these percentages go straight to the pin.
local vendorPlaces = {}

-- Deployable camping vendors. Questie kept spots where a player put one down, so the
-- nearest seller can be a bot that is not standing there. Field Repair Bot 74A is on
-- some seller lists and has no spawns in this database.
local CAMP_VENDOR = {
  [14337] = true,  -- Field Repair Bot 74A
  [242498] = true, -- Reagent Bot
  [254695] = true, -- Repair Bot
}

local function CanPinMap(uiMap)
  if not (C_Map and C_Map.CanSetUserWaypointOnMap) then return true end
  local ok, can = pcall(C_Map.CanSetUserWaypointOnMap, uiMap)
  return ok and can
end

local function QuestieZoneDB()
  local loader = QuestieLoader
  if not (loader and loader.ImportModule) then return nil end
  local okMod, zone = pcall(loader.ImportModule, loader, "ZoneDB")
  if not okMod or type(zone) ~= "table" or type(zone.GetUiMapIdByAreaId) ~= "function" then return nil end
  return zone
end

-- One NPC's or object's spawns, as place records. nil, "down" if the zone map errors,
-- so the caller does not cache that lookup. Spawns, not a patrol path.
local function AddSpawns(places, zone, name, faction, spawns)
  if type(spawns) ~= "table" then return true end
  for areaId, spots in pairs(spawns) do
    local ok, uiMap = pcall(zone.GetUiMapIdByAreaId, zone, areaId)
    if not ok then return nil, "down" end
    -- Skip a map the pin cannot use, so the nearest pick is one PinPlace can place.
    if type(uiMap) == "number" and uiMap > 0 and CanPinMap(uiMap) and type(spots) == "table" then
      for s = 1, #spots do
        local spot = spots[s]
        local x, y = type(spot) == "table" and spot[1], type(spot) == "table" and spot[2]
        if type(x) == "number" and type(y) == "number" and x > 0 and x <= 100 and y > 0 and y <= 100 then
          places[#places + 1] = { name = name, uiMapID = uiMap, x = x, y = y, faction = faction }
        end
      end
    end
  end
  return true
end

-- One NPC's spawns from Questie (a guide's quest giver), as place records. {} without Questie.
local function NpcPlaces(npcID, fallbackName)
  if not (npcID and LibQuestieDB and NpcDB and type(NpcDB.spawns) == "function") then return {} end
  local zone = QuestieZoneDB()
  if not zone then return {} end
  local name = type(NpcDB.name) == "function" and NpcDB.name(npcID) or nil
  local faction = type(NpcDB.friendlyToFaction) == "function" and NpcDB.friendlyToFaction(npcID) or nil
  local places = {}
  pcall(AddSpawns, places, zone, (type(name) == "string" and name ~= "") and name or fallbackName, faction,
    NpcDB.spawns(npcID))
  return places
end

-- nil, "down" when ZoneDB is not ready. Otherwise the place list.
local function VendorPlaces(itemID)
  local cached = vendorPlaces[itemID]
  if cached then return cached end
  local ids
  if type(ItemDB.vendors) == "function" then ids = ItemDB.vendors(itemID)
  elseif type(ItemDB.Get) == "function" then ids = ItemDB.Get(itemID, "vendors") end
  if type(ids) ~= "table" then
    vendorPlaces[itemID] = {}
    return vendorPlaces[itemID]
  end
  local zone = QuestieZoneDB()
  if not zone then return nil, "down" end
  local places = {}
  for i = 1, #ids do
    local npcID = ids[i]
    if type(npcID) == "number" and not CAMP_VENDOR[npcID] and npcID ~= CR.BLACK_MARKET_NPC then
      local name = NpcDB.name(npcID)
      local faction = NpcDB.friendlyToFaction(npcID)
      -- Skip an id Questie doesn't name. A nil faction still counts as friendly, same as the
      -- trainer list.
      if type(name) == "string" and name ~= "" and ForMyFaction(faction) then
        local ok, down = AddSpawns(places, zone, name, faction, NpcDB.spawns(npcID))
        if not ok then return nil, down end
      end
    end
  end
  vendorPlaces[itemID] = places
  return places
end

-- Items never given a Vendor button, though Questie lists a seller (limited stock only).
local VENDOR_BLACKLIST = {
  [4304] = true,   -- Thick Leather
}

-- Does Questie know a vendor (for this faction) who sells itemID? false without Questie.
function CR.HasVendorPlaces(itemID)
  if VENDOR_BLACKLIST[itemID] or CR.IsBlackMarket(itemID) then return false end
  if not (itemID and LibQuestieDB and ItemDB and NpcDB and type(NpcDB.name) == "function"
    and type(NpcDB.friendlyToFaction) == "function" and type(NpcDB.spawns) == "function") then return false end
  local ok, places = pcall(VendorPlaces, itemID)
  return ok and type(places) == "table" and #places > 0
end

-- Pin the nearest vendor who sells itemID. The button stays "Vendor" when this cannot.
function CR.PinVendorItem(itemID)
  if not itemID then return end
  local loaded = (C_AddOns and C_AddOns.IsAddOnLoaded) or IsAddOnLoaded
  if not (loaded and loaded("Questie") and LibQuestieDB and ItemDB and NpcDB) then
    CR.Print("Questie is needed to find the nearest vendor.")
    return
  end
  if type(ItemDB.vendors) ~= "function" or type(NpcDB.name) ~= "function"
    or type(NpcDB.friendlyToFaction) ~= "function" or type(NpcDB.spawns) ~= "function"
    or (LibQuestieDB.RequireContract and not LibQuestieDB.RequireContract(4)) then
    CR.Print("Questie's database is too old to look up vendors.")
    return
  end
  local places, zoneDown = VendorPlaces(itemID)
  if zoneDown then
    CR.Print("Questie isn't ready to look up vendor maps yet.")
    return
  end
  local nearest = places and Nearest(places, 1)
  local place = nearest and nearest[1]
  if not place then
    CR.Print("No vendor location for " .. CR.ItemName(itemID) .. ".")
    return
  end
  CR.PinPlace(place)
end

-- Anvils, forges, and fires, one list per Questie object name. Same cache rules as vendors.
-- The first IdsByName builds Questie's object name index, so this stays on the click.
local objectPlaces = {}
local function ObjectPlaces(name)
  local cached = objectPlaces[name]
  if cached then return cached end
  local ids = ObjectDB.IdsByName(name)
  if type(ids) ~= "table" then
    objectPlaces[name] = {}
    return objectPlaces[name]
  end
  local zone = QuestieZoneDB()
  if not zone then return nil, "down" end
  local places = {}
  for i = 1, #ids do
    local id = ids[i]
    if type(id) == "number" then
      -- No faction filter. Object factionID is a mask, not "A" / "H". Distance picks the capital.
      local ok, down = AddSpawns(places, zone, name, nil, ObjectDB.spawns(id))
      if not ok then return nil, down end
    end
  end
  objectPlaces[name] = places
  return places
end

-- Pin the nearest Questie object among `names`. `phrase` finishes "No location for ...".
function CR.PinNearestStructure(names, phrase)
  if type(names) ~= "table" or #names == 0 then return end
  local loaded = (C_AddOns and C_AddOns.IsAddOnLoaded) or IsAddOnLoaded
  if not (loaded and loaded("Questie") and LibQuestieDB and ObjectDB) then
    CR.Print("Questie is needed to find the nearest one.")
    return
  end
  if type(ObjectDB.IdsByName) ~= "function" or type(ObjectDB.spawns) ~= "function"
    or (LibQuestieDB.RequireContract and not LibQuestieDB.RequireContract(4)) then
    CR.Print("Questie's database is too old to look up that.")
    return
  end
  local places = {}
  for i = 1, #names do
    local list, down = ObjectPlaces(names[i])
    if down then
      CR.Print("Questie isn't ready to look up maps yet.")
      return
    end
    if type(list) == "table" then
      for j = 1, #list do places[#places + 1] = list[j] end
    end
  end
  local nearest = Nearest(places, 1)
  local place = nearest and nearest[1]
  if not place then
    CR.Print("No location for " .. (phrase or "that") .. ".")
    return
  end
  CR.PinPlace(place)
end

---------------------------------------------------------------------------
-- Tasks
---------------------------------------------------------------------------
local RANK_NAMES = { "Apprentice", "Journeyman", "Expert", "Artisan" }
local function RankFor(learn)
  learn = learn or 1
  if learn <= 50 then return 1 elseif learn <= 125 then return 2 elseif learn <= 200 then return 3 end
  return 4
end

-- 75 Apprentice, 150 Journeyman, 225 Expert, 300 Artisan
local function RankOfCap(cap)
  if cap <= 75 then return 1 elseif cap <= 150 then return 2 elseif cap <= 225 then return 3 end
  return 4
end

local RANK_CAP = { 75, 150, 225, 300 }
-- Professions whose trainers all teach the same recipes.
local ONE_RANK = { ["First Aid"] = true, Cooking = true, Fishing = true }

-- Trainers who teach a recipe learned at `learn`. None listed for its rank (every First Aid trainer
-- is a Journeyman one): the next rank down that still teaches at that skill. Nobody: {} and who
-- the guide names instead, if it does.
local function RecipeTrainers(profName, learn)
  learn = learn or 1
  local first = RankFor(learn)
  for rank = first, 1, -1 do
    if rank < first and learn > RANK_CAP[rank] and not ONE_RANK[profName] then break end
    local places = Nearest(Trainers(profName, rank))
    if #places > 0 then return places end
  end
  local route = CR.Route(profName)
  return {}, route and learn > RANK_CAP[3] and route.artisanTrainer or nil
end

-- The rank (skill needed, level) that raises skillName's max to cap, from its own route.
local function RankTier(skillName, cap)
  local prof = CR.professions[skillName]
  for _, route in pairs(prof and prof.routes or {}) do
    if type(route) == "table" then
      for _, tier in ipairs(route.tiers or {}) do
        if tier.cap == cap then return tier end
      end
    end
  end
end

local function DoneTable(profName) return CR.ProfTable("tasksDone", profName) end

-- (total anywhere, for "more in your bank / on alts"; and on you)
local function Owned(itemID)
  local bags = CR.BagsAndElsewhere(itemID)
  local _, total = CR.GetLocations(itemID)
  return math.max(bags, total or 0), bags
end

-- First sentence of a step's text, for a title.
local function FirstSentence(text)
  local s = (text or ""):match("^(.-[%.!])%s") or text or ""
  if #s > 70 then s = s:sub(1, 67) .. "..." end
  return s
end

local emptyPlaces = {}
local function TrainerCost(profName, spell)
  local p = CR.professions[profName]
  local r = p and p.recipes[spell]
  if r and r.cost then return r.cost end
  local costs = CR.tsCost and CR.tsCost[profName]
  if costs then return costs[spell] end
  -- ApplyTrainerSpells hasn't run: walk the addon tables once for this spell.
  local data = type(TrainerSpellsBuiltin_Profession) == "table" and TrainerSpellsBuiltin_Profession[profName]
  for _, bucket in pairs(data or {}) do
    local e = bucket[spell]
    if type(e) == "table" and e.cost then return e.cost end
  end
end

local function RecipeVendors(profName, spell)
  local vendors = CR.tsVendors and CR.tsVendors[profName]
  if vendors then return vendors[spell] or emptyPlaces end
  local list = {}
  local data = type(TrainerSpellsBuiltin_ProfessionRecipe) == "table" and TrainerSpellsBuiltin_ProfessionRecipe[profName]
  for _, bucket in pairs(data or {}) do
    local e = bucket[spell]
    if type(e) == "table" then
      for _, loc in ipairs(e.sourceLocations or {}) do
        table.insert(list, { name = loc.npcName or "?", uiMapID = loc.uiMapID, x = loc.x, y = loc.y, faction = loc.faction })
      end
    end
  end
  return list
end

local function KeyOf(st)
  -- (the guide's own range: the plan's starts at your skill, and a step marked done came back at
  -- the next skill point)
  return string.format("%s:%s:%s:%s", st.kind or "?", tostring(st.stepFrom or st.from or 0),
    tostring(st.stepTo or st.to or ""),
    (st.text or ""):sub(1, 48))
end

-- Has this recipe been learned? nil when it can't be told (the profession was never opened
-- and no saved scan exists). false only when a scan exists and this spell isn't in it.
-- That nil-vs-false split is what the learn-task uses; the profession window's own check
-- (CR.RecipeLearned) stays nil when unknown.
local function RecipeLearned(profName, r)
  local info = CR.LiveRecipeInfo and CR.LiveRecipeInfo(profName, r.spell)
  if info and info.learned ~= nil then return info.learned end
  local known = CR.ProfTable("known", profName)
  if not next(known) then return nil end
  return known[r.spell] and true or false
end

local function Check(ok, text) return { ok = ok and true or false, text = text } end

-- Is a quest with this title in the quest log? nil when the log can't be read.
-- A readable answer is kept until QUEST_LOG_UPDATE. An unreadable log is not cached.
local questCache = {}
do
  local qf = CreateFrame("Frame")
  if pcall(qf.RegisterEvent, qf, "QUEST_LOG_UPDATE") then
    qf:SetScript("OnEvent", function() wipe(questCache) end)
  end
end
function CR.WipeQuestCache() wipe(questCache) end
local function QuestInLog(title)
  if questCache[title] ~= nil then return questCache[title] end
  local found
  if C_QuestLog and C_QuestLog.GetNumQuestLogEntries and C_QuestLog.GetInfo then
    found = false
    for i = 1, C_QuestLog.GetNumQuestLogEntries() or 0 do
      local info = C_QuestLog.GetInfo(i)
      if info and not info.isHeader and info.title == title then found = true; break end
    end
  elseif GetNumQuestLogEntries and GetQuestLogTitle then
    found = false
    for i = 1, GetNumQuestLogEntries() or 0 do
      local name, _, _, isHeader = GetQuestLogTitle(i)
      if not isHeader and name == title then found = true; break end
    end
  else
    return nil
  end
  questCache[title] = found
  return found
end

-- A checklist line's grey aside: "  (0/2)", "  (you: 180)".
local function Aside(s) return CR.ColorText("  (" .. s .. ")", "aaaaaa") end
-- "Leatherworking 225  (you: 200)"
local function NeedLine(what, n, have) return string.format("%s %d", what, n) .. Aside("you: " .. have) end
-- The word for a profession's recipe items: "Pattern: Tough Scorpid Gloves".
local RECIPE_WORD = { Blacksmithing = "Plans", Leatherworking = "Pattern", Engineering = "Schematic",
                      Tailoring = "Pattern", Alchemy = "Recipe", Enchanting = "Formula", Cooking = "Recipe",
                      ["First Aid"] = "Manual", Mining = "Plans" }

-- The rank's quest (st.quest = its title): done once the rank it rewards is learned. Shown, not
-- required - turning it in is what trains the rank.
local function QuestCheck(checks, title, trained, npc)
  if type(title) ~= "string" then return end
  local inLog = QuestInLog(title)
  table.insert(checks, Check(trained, "Complete " .. title .. ((not trained and inLog) and Aside("in your log") or "")))
  checks[#checks].place = CR.LinePlace and CR.LinePlace(npc)   -- (its quest giver)
end

-- Learned this recipe? Spellbook first (works with the profession closed), then what the
-- profession window showed. nil = can't tell yet.
local function KnowsRecipe(profName, spell)
  if IsPlayerSpell and IsPlayerSpell(spell) then return true end
  local p = CR.professions[profName]
  local r = p and p.recipes[spell]
  local known = r and RecipeLearned(profName, r)
  if known == nil and IsPlayerSpell then known = false end   -- the spellbook answered: not learned
  return known
end

-- The nearest of the NPCs a checklist line names, for its Pin. npc is one name or several
-- separated by "|", faction-tagged like step text ("{A:Peter Galen}{H:Thorkaf Dragoneye}").
local npcLists = {}   -- [names] = place list (kept, so Nearest's cache holds)
local function LinePlace(npc)
  if not npc then return nil end
  local names = CR.FactionText(npc)
  local list = npcLists[names]
  if not list then
    list = {}
    local index = Index()
    for name in names:gmatch("[^|]+") do
      for _, l in ipairs(index[name] or {}) do table.insert(list, l) end
    end
    npcLists[names] = list
  end
  return Nearest(list, 1)[1]
end
CR.LinePlace = LinePlace

-- A specialization quest's checklist (spec.steps), in order - short lines; the details of where
-- things are go in the step's text. Each line is one of:
--   { quest = "Title" }           "Complete <Title>": ticks once a later quest is in your log
--   { quests = { "A", "B" } }     the same for a group of quests (text = the line)
--   { talk = "line" }             nothing the game shows - ticks once a later quest is in your log
--   { recipes = { spell, ... } }  all learned ("Pattern: X" / "Plans: X" / "Schematic: X")
--   { item = id, count = n }      that many in your bags (verb = "Craft" / "Get")
-- npc = who to see (the line's Pin; "|" separates alternatives, nearest wins), optional = shown
-- only, faction = "Alliance" / "Horde". The last line is spec.final, the quest that teaches the
-- spec: "Complete <final>" (pinned to spec.finalNpc), ticked once it's learned (which ticks all).
local function SpecChecklist(spec, known, rprofName, Cond, checks)
  local list = {}
  for _, e in ipairs(spec.steps or {}) do
    if CR.FactionOK(e) then table.insert(list, e) end
  end
  local p = CR.professions[rprofName]
  local ok, labels, stage = {}, {}, {}
  for i, e in ipairs(list) do
    local own, label = false, e.text and CR.FactionText(e.text) or nil
    if e.quest then
      stage[i] = QuestInLog(e.quest) == true
      label = label or ("Complete " .. e.quest)
    elseif e.quests then
      stage[i] = false
      for _, q in ipairs(e.quests) do if QuestInLog(q) == true then stage[i] = true end end
    elseif e.talk then
      stage[i] = false
      label = CR.FactionText(e.talk)
    elseif e.recipes then
      own = true
      local names = {}
      for _, spell in ipairs(e.recipes) do
        if KnowsRecipe(rprofName, spell) ~= true then own = false end
        local r = p and p.recipes[spell]
        table.insert(names, r and r.name or ("recipe " .. spell))
      end
      label = label or ((RECIPE_WORD[rprofName] or "Recipe") .. ": " .. table.concat(names, ", "))
    elseif e.item then
      local _, have = Owned(e.item)
      own = have >= e.count
      label = string.format("%s %d %s", e.verb or "Get", e.count, CR.ItemName(e.item))
        .. (known and "" or Aside(string.format("%d/%d", math.min(have, e.count), e.count)))
    end
    ok[i], labels[i] = known or own, label or "?"
  end
  -- a quest / talk line is complete once a later quest is in the log (handed-in ones leave it)
  local reached = known or (spec.final and QuestInLog(spec.final) == true)
  for i = #list, 1, -1 do
    if stage[i] ~= nil and not list[i].optional then
      ok[i] = reached
      reached = reached or stage[i]
    end
  end
  for i, e in ipairs(list) do
    local label = e.optional and (labels[i] .. Aside("optional")) or labels[i]
    if e.optional then table.insert(checks, Check(ok[i], label)) else Cond(ok[i], label) end
    checks[#checks].place = LinePlace(e.npc)
  end
end

-- A specialization quest chain (Tribal's Wild Leather quests, The Art of the Armorsmith...): a
-- Prerequisites card (specPart = "prep") and a quest card (specPart = "quests") built from one spec
-- table. spec.path = "craft" (make the turn-in items: get the patterns, buy the materials), "buy"
-- (buy them finished) or nil (nothing to make - Elemental's elementals). spec.chain, in order:
--   { talk = "line" }              something to do the game can't check ("Tell Krathok Moltenfist
--                                  you wish to become an armorsmith"): ticks once a later quest is
--                                  in your log or handed in
--   { quest = "Title", ids = { A = id, H = id }, items = { {itemID, n}, ... } }  bring these;
--                                  done once handed in (without ids: once a later quest is reached)
--   { accept = { "Title", ... } }  "Accept these quests", each on a line under it
--   { final = true, items = { ... } }   spec.final, done once the spec is learned
-- Any entry: faction = "Alliance" / "Horde", npc = its Pin (default spec.giver), note = a line under
-- it ("Take the letter to Una"). Titles and text can be faction-tagged ("{A:...}{H:...}").
-- spec.patterns = { spell, ... } the patterns to get first (craft); { spell = n, optional = true }
-- for one that's only recommended, faction = for one faction's. spec.taught = { spell, ... }: recipes
-- a quest in the chain teaches that the recipe data doesn't say are quest rewards. spec.patternItems / patternNpcs = { [spell] = item / npc }: the
-- pattern's item (for Buy) and who sells it when the recipe data doesn't say.
local function FactionKey()
  return (UnitFactionGroup and UnitFactionGroup("player") == "Horde") and "H" or "A"
end
-- (ids[A / H] is one quest ID, or a list - Gnome Engineering has one per quest giver)
local function ChainQuestDone(e)
  local id = e.ids and e.ids[FactionKey()]
  if not (id and C_QuestLog and C_QuestLog.IsQuestFlaggedCompleted) then return false end
  for _, q in ipairs(type(id) == "table" and id or { id }) do
    if C_QuestLog.IsQuestFlaggedCompleted(q) then return true end
  end
  return false
end
local function QuestTitle(e) return e.quest and CR.FactionText(e.quest) end
local itemRecipe = {}   -- [prof name] = { [itemID] = recipe }
local function RecipeFor(prof, itemID)
  if not prof then return nil end
  local map = itemRecipe[prof.name or prof]
  if not map then
    map = {}
    for _, r in pairs(prof.recipes or {}) do
      -- (materials like Thick Leather are bought, not made from the hide before them)
      if type(r) == "table" and r.item and r.item > 0 and r.cat ~= "Reagents" and not map[r.item] then map[r.item] = r end
    end
    itemRecipe[prof.name or prof] = map
  end
  return map[itemID]
end

-- This character's part of the chain (faction entries dropped) and which entries are done.
local function ChainState(spec, known)
  local list, done = {}, {}
  for _, e in ipairs(spec.chain or {}) do
    if CR.FactionOK(e) then table.insert(list, e) end
  end
  local later = known   -- a later quest reached (in your log or handed in)
  for i = #list, 1, -1 do
    local e = list[i]
    if known then
      done[i] = true
    elseif e.final then
      done[i] = false
    elseif e.quest then
      done[i] = (e.ids and ChainQuestDone(e)) or (not e.ids and later) or false
    elseif e.talk then
      done[i] = later
    end
    local reached = done[i]
      or (e.quest and QuestInLog(QuestTitle(e)) == true)
      or (e.final and spec.final and QuestInLog(CR.FactionText(spec.final)) == true)
    later = later or reached or false
  end
  return list, done
end

-- Crafts to make `short` more items (Big Iron Bomb makes 2 a craft): what Craft casts.
local function CraftsFor(r, short) return math.ceil(math.max(0, short) / (r.makes or 1)) end

-- A recipe the chain itself teaches (a quest reward, or listed in spec.taught): not something to
-- get ahead - it's made on the quest card once the quest has taught it.
local function FromChain(spec, r)
  if not r then return false end
  if spec.taught then
    for _, spell in ipairs(spec.taught) do if spell == r.spell then return true end end
  end
  return (r.src or ""):find("^Quest reward") ~= nil
end

-- What the quests not handed in yet still need. Returns
--   mats   { {itemID, n, finished}, ... } in order - to buy or gather (finished = a turn-in item
--          bought made, on the buy path). Gross: bags aren't taken off (the shopping list does that).
--   crafts { {id, recipe, n}, ... } the craft path's items to make, parts before what they go into
--          (Bronze Tube before Accurate Scope): n of each wanted, those in your bags counted.
-- Craft path: turn-in items you can make are made, and so are their parts that have a recipe in
-- the profession (materials like Thick Leather or grinding stones are bought - RecipeFor), with
-- spec.tools (Gyromatic Micro-Adjustor) made once if you don't have one. Buy path: the turn-in items.
function CR.SpecChainNeeds(spec, prof)
  local known = CR.KnowsSpec(spec)
  local craft = spec.path == "craft"
  local mats, matAt, crafts, craftAt, stock = {}, {}, {}, {}, {}
  if known then return mats, crafts end
  local function AddMat(id, n, finished)
    if n <= 0 then return end
    if not matAt[id] then table.insert(mats, { id, 0, finished or nil }); matAt[id] = #mats end
    mats[matAt[id]][2] = mats[matAt[id]][2] + n
  end
  -- made items in your bags are used up once (two parents wanting the same part share the stock)
  local function Use(id, n)
    if stock[id] == nil then stock[id] = CR.BagsAndElsewhere and CR.BagsAndElsewhere(id) or 0 end
    local used = math.min(stock[id], n)
    stock[id] = stock[id] - used
    return used
  end
  local function Need(id, n, depth)
    local r = craft and depth < 6 and RecipeFor(prof, id)
    if not r then AddMat(id, n, not craft and RecipeFor(prof, id) ~= nil) return end
    local short = n - Use(id, n)
    if short > 0 then
      local times = math.ceil(short / (r.makes or 1))
      for _, rg in ipairs(r.reagents or {}) do Need(rg[1], rg[2] * times, depth + 1) end
    end
    -- (added after its parts, so parts come first)
    if not craftAt[id] then table.insert(crafts, { id, r, 0 }); craftAt[id] = #crafts end
    crafts[craftAt[id]][3] = crafts[craftAt[id]][3] + n
  end
  if craft then
    for _, id in ipairs(spec.tools or {}) do Need(id, 1, 0) end
  end
  local list, done = ChainState(spec, known)
  for i, e in ipairs(list) do
    if e.items and not done[i] then
      for _, it in ipairs(e.items) do Need(it[1], it[2], 0) end
    end
  end
  return mats, crafts
end

-- Where to get a pattern: the nearest trainer, else a vendor that sells it, else npc (the spec's
-- spec.patternNpcs entry: who sells it when the recipe data doesn't say).
local function PatternPlace(rprofName, r, npc)
  if (r.src or ""):find("Trainer") then return (RecipeTrainers(rprofName, CR.LearnAt(r)))[1] end
  local places = Nearest(RecipeVendors(rprofName, r.spell), 1)
  if #places == 0 then places = Nearest(NpcsInText(CR.FactionText(r.src or "")), 1) end
  return places[1] or LinePlace(npc)
end

-- The specialization's Prerequisites card (specPart = "prep"): everything to sort out before the
-- quests, with nothing tied to a quest yet - level, skill, the patterns to get (not the ones the
-- quests teach), the materials, then the items to make (craft) or buy (buy).
local function SpecPrep(spec, known, rprofName, Cond, checks)
  local p = CR.professions[rprofName]
  local craft = spec.path == "craft"
  local cur = CR.GetSkill(rprofName) or 0
  local lvl = UnitLevel and UnitLevel("player") or 1
  -- groups (level and skill / patterns / materials / items), a line between them
  local startGroup = false
  local function Mark()
    if startGroup and #checks > 1 then checks[#checks].sep = true end
    startGroup = false
  end
  local Cond0 = Cond
  Cond = function(ok, label) Cond0(ok, label); Mark() end
  local function Shown(ok, label) table.insert(checks, Check(ok, label)); Mark() end   -- (doesn't hold the card)
  if spec.level then Cond(known or lvl >= spec.level, NeedLine("Level", spec.level, lvl)) end
  if spec.skill then Cond(known or cur >= spec.skill, NeedLine(rprofName, spec.skill, cur)) end
  local function Count(id, n)
    local _, have = Owned(id)
    return have, Aside(string.format("%d/%d", math.min(have, n), n))
  end
  -- one line per pattern: Pin to its trainer / vendor, Vendor / Buy if it's sold
  startGroup = true
  if craft then
    for _, pe in ipairs(spec.patterns or {}) do
      local spell = type(pe) == "table" and pe.spell or pe
      local optional = type(pe) == "table" and pe.optional
      local r = p and p.recipes[spell]
      if r and (type(pe) ~= "table" or CR.FactionOK(pe)) then
        local ok = known or KnowsRecipe(rprofName, spell) == true
        local learnAt = CR.LearnAt(r)
        local label = (RECIPE_WORD[rprofName] or "Recipe") .. ": " .. r.name
          .. CR.ColorText("  (" .. learnAt .. ")", cur >= learnAt and "40ff40" or "ff4040")   -- skill it needs
          .. (optional and Aside("optional") or "")
        if optional then Shown(ok, label) else Cond(ok, label) end
        checks[#checks].place = PatternPlace(rprofName, r, spec.patternNpcs and spec.patternNpcs[spell])
        local item = spec.patternItems and spec.patternItems[spell]
        if item then checks[#checks].buy = { item = item, need = 1 } end
      end
    end
  end
  -- materials, then items: what the quests not handed in yet still need
  local mats, crafts = CR.SpecChainNeeds(spec, p)
  local items = {}
  startGroup = true
  for _, it in ipairs(mats) do
    if it[3] then
      table.insert(items, it)
    else
      local have, aside = Count(it[1], it[2])
      Cond(known or have >= it[2], CR.ItemName(it[1]) .. aside)
      checks[#checks].buy = { item = it[1], need = it[2] }
    end
  end
  startGroup = true
  if craft then
    -- the items you make, parts first, each with Craft (not the ones whose pattern a quest gives
    -- you - those are made on the quest card)
    for _, c in ipairs(crafts) do
      local id, r, n = c[1], c[2], c[3]
      if not FromChain(spec, r) then
        local have, aside = Count(id, n)
        Cond(known or have >= n, CR.ItemName(id) .. aside)
        checks[#checks].craft = { spell = r.spell, recipe = r, need = CraftsFor(r, n - have), prof = rprofName,
                                  learned = KnowsRecipe(rprofName, r.spell) }
      end
    end
  else
    for _, it in ipairs(items) do
      local have, aside = Count(it[1], it[2])
      Cond(known or have >= it[2], CR.ItemName(it[1]) .. aside)
      checks[#checks].buy = { item = it[1], need = it[2] }
    end
  end
end

-- The quest card: the chain in order, each quest on a line with what it wants on the lines under it.
-- Items whose pattern a quest teaches (Wild Leather Vest / Helmet) get Craft there.
local function SpecChain(spec, known, rprofName, Cond, checks)
  local p = CR.professions[rprofName]
  local craft = spec.path == "craft"
  local function Add(ok, label, npc)
    Cond(ok, label)
    checks[#checks].place = LinePlace(npc)
    return checks[#checks]
  end
  local function Note(e, done)
    if e.note and not done then
      Cond(done, CR.FactionText(e.note))
      checks[#checks].sub = true
    end
  end
  -- bag counts handed out to the quests in order, so 3 Wildvine covers the first quests that want
  -- it, not every one of them
  local avail = {}
  local function Take(id, n)
    if avail[id] == nil then
      local _, bags = Owned(id)
      avail[id] = bags
    end
    local got = math.min(avail[id], n)
    avail[id] = avail[id] - got
    return got
  end
  local list, done = ChainState(spec, known)
  local doneByTitle = {}
  for i, e in ipairs(list) do if e.quest then doneByTitle[QuestTitle(e)] = done[i] end end
  for i, e in ipairs(list) do
    if e.accept then
      -- "Accept these quests", then each quest on a line under it (in your log or handed in = ticked)
      local ok, each = true, {}
      for j, t in ipairs(e.accept) do
        local title = CR.FactionText(t)
        each[j] = known or doneByTitle[title] or QuestInLog(title) == true
        if not each[j] then ok = false end
      end
      Add(ok, e.text and CR.FactionText(e.text) or "Accept these quests", e.npc or spec.giver)
      for j, t in ipairs(e.accept) do
        Cond(each[j], CR.FactionText(t))
        checks[#checks].sub = true
      end
    elseif e.talk then
      Add(done[i], CR.FactionText(e.talk), e.npc or spec.giver)
      Note(e, done[i])
    else
      -- the quest on its own line, then what it wants underneath (one item per line). Handed in,
      -- or everything it wants in your bags ("ready"): just the quest line.
      local got, ready = {}, not done[i] and e.items and #e.items > 0
      if not done[i] then
        for j, it in ipairs(e.items or {}) do
          got[j] = Take(it[1], it[2])
          if got[j] < it[2] then ready = false end
        end
      end
      local title = e.final and CR.FactionText(spec.final) or QuestTitle(e)
      local label = title
      if ready then
        label = label .. CR.ColorText("  (ready)", "40ff40")
      elseif not done[i] and QuestInLog(title) == true then
        label = label .. Aside("in your log")
      end
      Add(done[i], label, e.npc or (e.final and spec.finalNpc) or spec.giver)
      Note(e, done[i])
      for j, it in ipairs((done[i] or ready) and {} or e.items or {}) do
        local have = got[j]
        local line = Add(have >= it[2], string.format("%d %s", it[2], CR.ItemName(it[1]))
          .. Aside(string.format("%d/%d", have, it[2])))
        line.sub = true
        -- (items whose pattern the chain teaches - Wild Leather Vest / Helmet - are made here: Craft)
        local r = craft and RecipeFor(p, it[1])
        if r and FromChain(spec, r) then
          line.craft = { spell = r.spell, recipe = r, need = CraftsFor(r, it[2] - have), prof = rprofName,
                         learned = KnowsRecipe(rprofName, r.spell) }
        end
      end
    end
  end
end

-- Where to buy the supplies you're short of: the nearest seller of each, one row per vendor with
-- what they sell ("Emrul Riknussun (Hot Spices)"). The guide's sellers first, else Questie's. One
-- with no known position is named in the step's text instead.
local function SupplyPlaces(st, t)
  local rows, byKey = {}, {}
  local unplaced, bySellers = {}, {}   -- (items with the same sellers share a line)
  local need = {}
  for _, it in ipairs(st.has or {}) do need[it[1]] = it[2] end
  for _, s in ipairs(st.supplies) do
    local id, sellers = s[1], CR.FactionText(s[2] or "")
    local _, bags = Owned(id)
    if need[id] and bags < need[id] then
      local place = Nearest(NpcsInText(sellers), 1)[1]
      if not place and CR.HasVendorPlaces(id) then place = Nearest(VendorPlaces(id), 1)[1] end
      if place then
        local key = place.name .. ":" .. tostring(place.uiMapID)
        local row = byKey[key]
        if not row then
          row = { place = place, items = {} }
          byKey[key] = row
          table.insert(rows, row)
        end
        table.insert(row.items, CR.ItemName(id))
      elseif sellers ~= "" then
        if not bySellers[sellers] then
          bySellers[sellers] = {}
          table.insert(unplaced, sellers)
        end
        table.insert(bySellers[sellers], CR.ItemName(id))
      end
    end
  end
  for _, sellers in ipairs(unplaced) do
    t.text = t.text .. "\n\n" .. table.concat(bySellers[sellers], ", ") .. ": " .. sellers .. "."
  end
  local places = {}
  for _, row in ipairs(rows) do
    local p = {}   -- (a copy: Nearest's list is cached and shared)
    for k, v in pairs(row.place) do p[k] = v end
    p.name = p.name .. " (" .. table.concat(row.items, ", ") .. ")"
    table.insert(places, p)
  end
  return places
end

-- The task for a train / guide step, or nil.
function CR.StepTask(st, profName)
  -- One task object per plan step. The step table is new on every plan build, so bag
  -- counts and skill checks are redone when the plan is. A second caller in the same
  -- refresh (the route list and the action list) reuses that object.
  if st._taskProf == profName then
    if st._taskNil then return nil end
    if st._task then return st._task end
  end
  local function Finish(t)
    st._taskProf = profName
    if t then st._task, st._taskNil = t, nil else st._task, st._taskNil = nil, true end
    return t
  end
  if st.recipe or (st.kind ~= "train" and st.kind ~= "guide") then return Finish(nil) end
  local skillName = st.skill or profName
  local cur, maxRank, learned = CR.GetSkill(skillName)
  local text = CR.FactionText(st.text or "")
  local t = { step = st, key = KeyOf(st), skillName = skillName, text = text, checks = {}, places = {},
              profName = profName }
  local conds = {}   -- what the game can confirm; all true = done
  local prep = {}    -- the part to do now (buy, learn) - for a rank you can't learn yet
  local function Cond(ok, label) table.insert(conds, ok and true or false); table.insert(t.checks, Check(ok, label)) end
  local function Prep(ok, label) table.insert(prep, ok and true or false); Cond(ok, label) end
  local need, trained   -- skill the rank needs; is it learned

  -- The step's objectives: supplies to have on you (items: also on the shopping list; has: already
  -- counted there as a later craft's reagents) and recipes to learn. Once the rank is trained,
  -- quest items handed in are gone - they show ticked.
  local rprofName = (CR.Route(profName) or {}).recipeProf or profName
  local recipeItems = (CR.Route(profName) or {}).recipeItems
  -- an optional step (a recommendation, not leveling): its lines tick but don't hold the route;
  -- it clears once your skill passes the step, or by hand
  local function Obj(ok, label)
    if st.optional then table.insert(t.checks, Check(ok, label .. Aside("optional"))) else Prep(ok, label) end
  end
  local function Objectives(trainedNow)
    local cost = 0
    for _, list in ipairs({ st.items or {}, st.has or {} }) do
      for _, it in ipairs(list) do
        local total, have = Owned(it[1])
        -- a tool you make yourself (Philosopher's Stone): Craft on its line, its reagents under it
        local made = CR.IsTool(it[1]) and RecipeFor(CR.professions[rprofName], it[1]) or nil
        local name = string.format("%s %d %s", made and "Craft" or "Get", it[2], CR.ItemName(it[1]))
        if trainedNow then
          table.insert(t.checks, Check(true, name .. Aside("handed in")))
        else
          local count = string.format("%d/%d", math.min(have, it[2]), it[2])
          if have < it[2] and total > have then count = count .. ", more in bank / alts" end
          Obj(have >= it[2], name .. Aside(count))
          -- where to get it (a fishing spot): the line gets its own Pin (its tooltip names the spot)
          local spot = it[3]
          -- no spot: the line gets Vendor / Buy (the card shows it when a vendor sells it)
          if made then
            local n = CraftsFor(made, it[2] - have)
            t.checks[#t.checks].craft = { spell = made.spell, recipe = made, need = n, prof = rprofName,
                                          learned = KnowsRecipe(rprofName, made.spell) }
            for _, rg in ipairs(total < it[2] and made.reagents or {}) do
              local _, bags = Owned(rg[1])
              local want = rg[2] * n
              table.insert(t.checks, Check(bags >= want, CR.ItemName(rg[1])
                .. Aside(string.format("%d/%d", math.min(bags, want), want))))
              t.checks[#t.checks].sub = true
              t.checks[#t.checks].buy = { item = rg[1], need = want }
            end
          elseif not spot then t.checks[#t.checks].buy = { item = it[1], need = it[2] } end
          if spot then
            t.checks[#t.checks].place = { name = CR.ItemName(it[1]) .. " - " .. spot.name, uiMapID = spot.uiMapID,
                                          x = spot.x, y = spot.y, zone = ZoneName(spot.uiMapID) }
          end
          local price = CR.GetUnitPrice and CR.GetUnitPrice(it[1])
          if price and total < it[2] then cost = cost + price * (it[2] - total) end
        end
      end
    end
    if cost > 0 then t.cost = (t.cost or 0) + cost end
    for _, spell in ipairs(st.recipes or {}) do
      local pr = CR.professions[rprofName]
      local r = pr and pr.recipes[spell]
      local known = KnowsRecipe(rprofName, spell)
      -- bought ahead: in your bags is enough here, its craft has a "learn it" step of its own
      local bought = known ~= true and r and r.pattern and (CR.GetItemCount(r.pattern) or 0) > 0
      Obj(known == true or bought, (RECIPE_WORD[rprofName] or "Recipe") .. ": " .. (r and r.name or ("recipe " .. spell))
        .. (bought and Aside("in your bags") or known == nil and Aside("open " .. rprofName .. " to check") or ""))
      -- Pin to its nearest seller, Vendor / Buy for its recipe item
      if r and known ~= true and not bought then
        t.checks[#t.checks].place = PatternPlace(rprofName, r)
        local item = recipeItems and recipeItems[spell]
        if item then t.checks[#t.checks].buy = { item = item, need = 1 } end
      end
    end
  end

  if st.kind == "train" then
    local rank = st.rankIndex or 1
    if st.apprentice or not st.cap then
      t.kind, t.title, t.icon = "train", "Learn " .. skillName, "Interface\\Icons\\INV_Misc_Book_09"
      t.text = "Find a " .. skillName .. " trainer and learn " .. skillName .. "."
      t.train = { skill = skillName, rank = "Apprentice" }
      -- other ways to learn it, for the characters they're for (Skyborne: a quest on Zephras Isle).
      -- Its quest is an optional tick (a trainer teaches it as well); its quest giver gets a pin.
      local lroute = CR.Route(skillName)
      local altPlaces = {}
      Cond(learned, skillName .. " learned")
      t.checks[#t.checks].train = true
      for _, alt in ipairs(lroute and lroute.learnAlso or {}) do
        if CR.FactionOK(alt) then
          t.text = t.text .. "\n\n" .. CR.FactionText(alt.text)
          if alt.quest then
            local done = C_QuestLog and C_QuestLog.IsQuestFlaggedCompleted
              and C_QuestLog.IsQuestFlaggedCompleted(alt.quest) or false
            table.insert(t.checks, Check(done, "Complete " .. (alt.questName or alt.quest) .. Aside("optional")))
          end
          if alt.npc then
            for _, p in ipairs(Nearest(NpcPlaces(alt.npc, alt.npcName), 1)) do table.insert(altPlaces, p) end
          end
        end
      end
      -- the nearest trainers, with room kept for the quest giver (the card shows 3)
      -- (a copy: Nearest's list is cached and shared)
      t.places = {}
      for _, p in ipairs(Nearest(Trainers(skillName, 1), 3 - #altPlaces)) do table.insert(t.places, p) end
      for _, p in ipairs(altPlaces) do table.insert(t.places, p) end
    else
      t.kind = st.book and "book" or (st.quest and "quest" or "train")
      t.title = (st.tierName or RANK_NAMES[rank] or "Next rank") .. " " .. skillName
      t.icon = st.book and "Interface\\Icons\\INV_Misc_Book_11" or (st.quest and "Interface\\Icons\\INV_Misc_Note_01"
        or "Interface\\Icons\\INV_Misc_Book_09")
      if st.need then table.insert(t.checks, Check(cur >= st.need, NeedLine(skillName, st.need, cur))) end
      if st.level and st.level > 0 then
        local lvl = UnitLevel("player") or 1
        table.insert(t.checks, Check(lvl >= st.level, NeedLine("Level", st.level, lvl)))
      end
      need, trained = st.need, learned and maxRank >= st.cap
      if st.book then
        local _, bags = Owned(st.book)
        local ok, label = bags > 0 or trained, "Buy " .. CR.ItemName(st.book)
        if st.need and cur < st.need and not trained then Prep(ok, label) else table.insert(t.checks, Check(ok, label)) end
      end
      QuestCheck(t.checks, st.quest, learned and maxRank >= st.cap, st.questNpc)
      Objectives(trained)
      Cond(learned and maxRank >= st.cap, string.format("Learn %s %s", st.tierName or "", skillName) .. Aside("max skill " .. st.cap))
      t.checks[#t.checks].train = true
      if st.book or st.quest then
        t.places = Nearest(NpcsInText(text))
      else
        t.places = Nearest(Trainers(skillName, rank))
        t.train = { skill = skillName, rank = st.tierName or RANK_NAMES[rank] }
        if t.text == "" then t.text = "Learn " .. t.title .. " from a " .. skillName .. " trainer." end
      end
      if st.book then
        local price = CR.GetUnitPrice and CR.GetUnitPrice(st.book)
        if price and not trained then t.cost = (t.cost or 0) + price end
      end
    end
  else
    -- guide step
    t.kind = "guide"
    t.icon = (CR.GATHER_ICON and CR.GATHER_ICON[skillName]) or "Interface\\Icons\\INV_Misc_Note_01"
    -- its title: the step's own, else its first sentence (then not repeated in the details)
    if st.title then
      t.title = st.title
    else
      t.title = FirstSentence(text)
      local rest = text:sub(#t.title + 1):gsub("^%s+", "")
      if t.title:sub(-3) ~= "..." and rest ~= "" then t.text = rest end
    end
    if st.learnStep then Cond(learned, skillName .. " learned") end
    if st.learns then Prep(learned, skillName .. " learned") end
    -- a specialization quest: the level it needs, its checklist, and done once its spell is known
    if st.spec then
      local lvl = UnitLevel and UnitLevel("player") or 1
      local known = CR.KnowsSpec(st.spec)
      if st.specPart == "prep" then
        SpecPrep(st.spec, known, rprofName, Cond, t.checks)
        t.cart = st.spec.name   -- (a cart button: one shopping list of everything on it, named this)
      elseif st.spec.chain then
        SpecChain(st.spec, known, rprofName, Cond, t.checks)
      else
        if st.spec.level then
          table.insert(t.checks, Check(lvl >= st.spec.level or known, NeedLine("Level", st.spec.level, lvl)))
        end
        SpecChecklist(st.spec, known, rprofName, Cond, t.checks)
        Cond(known, st.spec.final and ("Complete " .. st.spec.final) or (st.spec.name .. " learned"))
        t.checks[#t.checks].place = LinePlace(st.spec.finalNpc)
      end
      t.pinColumn = true
    end
    -- a gathering step's target herbs / veins and the skill each needs (the card colours them)
    if st.nodes then
      t.nodes = { label = st.nodes.label, list = {} }
      for _, n in ipairs(st.nodes.list) do
        table.insert(t.nodes.list, { name = n.name, skill = n.skill, ok = (cur or 0) >= n.skill })
      end
    end
    if st.trainCap then
      trained = learned and maxRank >= st.trainCap
      local tier = RankTier(skillName, st.trainCap)
      need = tier and tier.skill
      Cond(trained, string.format("Train %s to %d", skillName, st.trainCap))
      t.checks[#t.checks].train = true
      QuestCheck(t.checks, st.quest, trained, st.questNpc)
      if st.book then
        local _, bags = Owned(st.book)
        local ok, label = bags > 0 or trained, "Buy " .. CR.ItemName(st.book)
        if need and cur < need and not trained then Prep(ok, label) else table.insert(t.checks, Check(ok, label)) end
      end
    end
    -- books to buy now for a rank read later: { itemID, profession, cap it trains to }
    for _, b in ipairs(st.books or {}) do
      local _, bags = Owned(b[1])
      local _, bmax = CR.GetSkill(b[2])
      Prep(bags > 0 or (bmax or 0) >= b[3], "Buy " .. CR.ItemName(b[1]) .. ((bmax or 0) >= b[3] and Aside("read") or ""))
    end
    -- (a spec quest chain lists its own materials, before the quests)
    -- a recipe a quest teaches for a tribute (Smelt Dark Iron): skill and level, the items, the
    -- quest - done once the recipe is known
    local taught
    if st.learnsRecipe then
      taught = KnowsRecipe(rprofName, st.learnsRecipe) == true
      trained, need = taught, st.need
      if st.need then table.insert(t.checks, Check(cur >= st.need or taught, NeedLine(skillName, st.need, cur))) end
      if st.level then
        local lvl = UnitLevel and UnitLevel("player") or 1
        table.insert(t.checks, Check(lvl >= st.level or taught, NeedLine("Level", st.level, lvl)))
      end
    end
    if not (st.spec and st.spec.chain) then Objectives(trained) end
    if st.learnsRecipe then
      local r = CR.professions[rprofName] and CR.professions[rprofName].recipes[st.learnsRecipe]
      Cond(taught, "Complete " .. (st.questName or "the quest") .. Aside("learns " .. (r and r.name or "the recipe")))
      t.checks[#t.checks].place = st.questNpc and LinePlace(st.questNpc) or nil
      t.kind = "quest"
    end
    -- leveling that isn't crafting (fishing): done at the skill
    -- (a training / learning step's range only says when it applies - it's done once trained)
    -- (the solo Fishing guide's tips and shopping steps sit beside a "fish here" step over the
    -- same range, so only the chosen spot is the fishing itself. A chosen step of a crafting
    -- guide - supplies, plans, a quest - comes before the crafts that give its skill.)
    local activity = not st.trainCap and not st.learnStep
      and ((st.yields and #st.yields > 0) or st.catches or (st.chosen and skillName == "Fishing") or st.gather or st.ownSkill == "Fishing")
    if activity and st.to and st.to > (st.from or 0) then
      Cond(cur >= st.to, NeedLine(skillName, st.to, cur))
      -- over the guide's whole step (the plan's own range starts at your skill, so it'd never fill)
      t.progress = { from = st.stepFrom or st.from or 0, to = st.to, cur = cur }
    elseif ((st.items and #st.items > 0) or (st.has and #st.has > 0)) and not st.trainCap and not st.learnStep
      and not st.learnsRecipe then
      t.kind = "buy"
    end
    t.places = st.supplies and SupplyPlaces(st, t) or Nearest(NpcsInText(text))
    -- a spec checklist: its quest givers and recipe sellers
    if st.spec and st.spec.steps then t.places = {} end
    -- sold by supply vendors who stand next to these trainers - only when none of the vendors the
    -- step names has a known position (then the pins are the trainers, and say so)
    if st.nearTrainer and #t.places == 0 then
      local list = {}
      for _, p in ipairs(t.places) do table.insert(list, p) end
      for _, prof in ipairs(st.nearTrainer) do
        for _, p in ipairs(Trainers(prof, 1)) do
          -- Copy. Trainers() is cached, and rewriting p.name would stick on the next call.
          table.insert(list, { name = p.name .. " (" .. prof .. " trainer)", uiMapID = p.uiMapID,
                               x = p.x, y = p.y, faction = p.faction })
        end
      end
      t.places = Nearest(list)
      if #t.places > 0 then t.text = t.text .. "\n\nThe supply vendor stands next to the trainer." end
    end
    -- a rank learned from a trainer (combined guide): its requirements, and the trainers
    if st.trainCap then t.kind = st.book and "book" or (st.quest and "quest" or "train") end
    if st.trainCap then
      local tier = RankTier(skillName, st.trainCap)
      if tier then
        if tier.skill then
          table.insert(t.checks, 1, Check(cur >= tier.skill, NeedLine(skillName, tier.skill, cur)))
        end
        if tier.level and tier.level > 0 then
          local lvl = UnitLevel("player") or 1
          table.insert(t.checks, 2, Check(lvl >= tier.level, NeedLine("Level", tier.level, lvl)))
        end
      end
      if #t.places == 0 and not st.quest and not st.book then t.places = Nearest(Trainers(skillName, RankOfCap(st.trainCap))) end
      if not st.quest and not st.book then t.train = { skill = skillName, rank = RANK_NAMES[RankOfCap(st.trainCap)] } end
    end
    -- a tip with nothing to check and nobody to visit stays a note in the list - no stop
    if #conds == 0 and #t.places == 0 and not st.optional then return Finish(nil) end
    -- nothing the game can check: you're past it once your skill has moved beyond the step
    if #conds == 0 and st.to and st.to > (st.from or 0) and cur >= st.to then table.insert(conds, true) end
  end

  t.auto = #conds > 0
  t.done = t.auto
  for _, ok in ipairs(conds) do if not ok then t.done = false end end
  if not t.done and DoneTable(profName)[t.key] then t.done, t.manual = true, true end

  -- A rank you can't learn yet (skill below what it needs) doesn't hold up the route: whatever
  -- is to be done now (buy the book, the cheese, the recipes) stops it as its own task; then it
  -- waits, and the route stops on it again the moment your skill reaches `need`.
  if not t.done and need and cur < need and not trained then
    local prepDone = true
    for _, ok in ipairs(prep) do if not ok then prepDone = false end end
    local wait = string.format("At %s %d the route stops here again to %s.", skillName, need,
      st.book and "read the book" or (st.quest and "do the quest" or "train the rank"))
    -- (only a book is bought ahead; a quest's items come once you have the quest)
    if prepDone or not st.book or DoneTable(profName)[t.key .. ":prep"] then
      t.waiting = need
      t.text = t.text .. "\n\n" .. wait
    else
      t.key = t.key .. ":prep"
      t.prep = true
      t.text = t.text .. "\n\nGet these now. " .. wait
    end
  end
  return Finish(t)
end

-- A "learn this recipe first" task for a craft step, or nil (learned, or can't tell yet).
function CR.RecipeTask(st, profName)
  local r = st.recipe
  if not r then return nil end
  local route = CR.Route(profName)
  local rprofName = (route and route.recipeProf) or profName
  if not (CR.professions[rprofName] and CR.professions[rprofName].recipes[r.spell]) then return nil end
  local learned = RecipeLearned(rprofName, r)
  if learned ~= false then return nil end
  local key = "recipe:" .. r.spell
  if DoneTable(profName)[key] then return nil end
  local cur = CR.GetSkill(rprofName)
  local t = { key = key, kind = "recipe", step = st, recipe = r, profName = profName, skillName = rprofName,
              title = "Learn " .. r.name, icon = CR.RecipeIcon(r), checks = {}, places = {} }
  local learnAt = CR.LearnAt(r)
  table.insert(t.checks, Check(cur >= learnAt, NeedLine(rprofName, learnAt, cur)))
  local src = r.src or ""
  if src:find("Trainer") then
    local who
    t.places, who = RecipeTrainers(rprofName, learnAt)
    t.text = "Learn it from " .. (who or ("a " .. rprofName .. " trainer")) .. "."
    t.cost = TrainerCost(rprofName, r.spell)
    t.train = { recipe = r.name, spell = r.spell }   -- (a Train button while a trainer is open)
  else
    t.text = (r.pattern and ("Get " .. r.pattern .. ". ") or "") .. CR.FactionText(src) .. "."
    t.places = Nearest(RecipeVendors(rprofName, r.spell))
    if #t.places == 0 then t.places = Nearest(NpcsInText(CR.FactionText(src))) end
  end
  table.insert(t.checks, Check(false, "Learn " .. r.name))
  t.checks[#t.checks].train = true   -- (the Train button sits at the end of this line)
  t.auto = true
  return t
end

-- Where a recipe comes from, for the Destinations view: a line of text, the nearest places to get
-- it (map pins, from TrainerSpells), and the trainer's price if a trainer teaches it.
function CR.RecipeSource(profName, r)
  local src = r.src or ""
  if src:find("Trainer") then
    local places, who = RecipeTrainers(profName, CR.LearnAt(r))
    return "Taught by " .. (who or (profName .. " trainers")), places, TrainerCost(profName, r.spell)
  end
  local places = Nearest(RecipeVendors(profName, r.spell))
  if #places == 0 then places = Nearest(NpcsInText(CR.FactionText(src))) end
  return (r.pattern and (r.pattern .. ": ") or "") .. CR.FactionText(src), places
end

-- Does a trainer teach this recipe? (its source says so, or TrainerSpells has a training cost)
function CR.RecipeTrainerTaught(profName, r)
  if not r then return false end
  return (r.src or ""):find("Trainer") ~= nil or TrainerCost(profName, r.spell) ~= nil
end

-- The route as things to do, in order: open tasks (each as { task = ... }) and crafts (the step
-- itself). A craft whose recipe isn't learned yet is preceded by a "learn it" task. Finished
-- tasks drop out.
function CR.ActionSteps(entry, profName)
  local list = {}
  local learning = {}   -- a recipe two steps craft is learned once, before the first
  for _, st in ipairs(entry and entry.plan.steps or {}) do
    if (st.kind == "craft" or st.kind == "extra" or st.kind == "target") and st.recipe then
      local rt = CR.RecipeTask(st, profName)
      if rt and not learning[rt.key] then
        learning[rt.key] = true
        table.insert(list, { task = rt, kind = "task", from = st.from, planStep = st })
      end
      table.insert(list, st)
    elseif st.kind == "train" or st.kind == "guide" then
      local t = CR.StepTask(st, profName)
      if t and not t.done and not t.waiting then table.insert(list, { task = t, kind = "task", from = st.from, planStep = st }) end
    end
  end
  return list
end

function CR.MarkTaskDone(task, done)
  DoneTable(task.profName)[task.key] = done and true or nil
  CR.InvalidatePlan()
  CR.NotifyChanged()
end

-- Forget manual ticks (/cr tasks reset).
function CR.ResetTasks(profName)
  wipe(DoneTable(profName))
  CR.InvalidatePlan()
  CR.NotifyChanged()
end
