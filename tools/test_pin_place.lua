-- A drop TrainerSpells stored with no position must not be pinned on map 0.
-- Run from the repo root: lua5.1 tools/test_pin_place.lua
local fails = 0
local function eq(actual, expected, what)
  if actual ~= expected then
    fails = fails + 1
    io.stderr:write(string.format("FAIL %s: got %s, expected %s\n", what, tostring(actual), tostring(expected)))
  end
end

local prints, waypoint, canCalls = {}, nil, {}
local questieOn = false
local env = setmetatable({
  wipe = function(t) for k in pairs(t) do t[k] = nil end end,
  CreateFrame = function()
    local f = {}
    function f:RegisterEvent() end
    function f:SetScript() end
    return f
  end,
  C_Map = {
    GetMapInfo = function(id)
      if id == 1423 then return { name = "Eastern Plaguelands" } end
      if id == 1452 then return { name = "Winterspring" } end
    end,
    CanSetUserWaypointOnMap = function(id)
      canCalls[#canCalls + 1] = id
      return type(id) == "number" and id > 0
    end,
    SetUserWaypoint = function(point)
      if point.map == 0 then error("pinned map 0") end
      waypoint = point
    end,
  },
  UiMapPoint = {
    CreateFromCoordinates = function(map, x, y) return { map = map, x = x, y = y } end,
  },
  C_AddOns = { IsAddOnLoaded = function(name) return questieOn and name == "Questie" end },
}, { __index = _G })

local CR = {}
CR.Print = function(msg) prints[#prints + 1] = msg end
CR.FactionText = function(s) return s end
CR.InvalidatePlan = function() end
CR.professions = {
  Enchanting = {
    byItem = {},
    recipes = {
      [20028] = { name = "Enchant Chest - Major Intellect", spell = 20028, learn = 290, item = 0,
                  pattern = "Formula: Enchant Chest - Major Intellect",
                  src = "Dropped by Scarlet Enchanter (Eastern Plaguelands)" },
      [20029] = { name = "Enchant Weapon - Icy Chill", spell = 20029, learn = 290, item = 0,
                  src = "Dropped by Anguished Highborne (Winterspring)" },
    },
  },
}
env.TrainerSpellsBuiltin_ProfessionRecipe = {
  Enchanting = {
    [290] = {
      [20028] = {
        source = "Dropped by Scarlet Enchanter (Eastern Plaguelands)",
        sourceLocations = {
          { npcID = 9452, npcName = "Scarlet Enchanter", drop = true, uiMapID = 0,
            zoneName = "Eastern Plaguelands", x = 0, y = 0 },
        },
      },
      [20029] = {
        source = "Dropped by Anguished Highborne (Winterspring)",
        sourceLocations = {
          { npcID = 7524, npcName = "Anguished Highborne", drop = true, uiMapID = 1452,
            zoneName = "Winterspring", x = 53.5, y = 43.8 },
        },
      },
    },
  },
}

local function load(path)
  local chunk = assert(loadfile(path))
  setfenv(chunk, env)
  chunk("CraftRoute", CR)
end
load("Tasks.lua")
load("TrainerSpellsData.lua")
CR.ApplyTrainerSpells()

eq(not 0, false, "0 is truthy in Lua")
eq(CR.HasPinPoint({ uiMapID = 0, x = 0, y = 0 }), false, "map 0 is not a pin")
eq(CR.HasPinPoint({ uiMapID = 1452, x = 53.5, y = 43.8 }), true, "a real spot is a pin")

local vendors = CR.tsVendors.Enchanting
local scarlet = vendors[20028][1]
eq(scarlet.uiMapID, nil, "Scarlet Enchanter keeps no map id")
eq(scarlet.npcID, 9452, "Scarlet Enchanter keeps the npc id")
eq(scarlet.zone, "Eastern Plaguelands", "the zone name is kept for the button")
eq(vendors[20029][1].uiMapID, 1452, "a drop with coordinates still has its map")
eq(CR.npcIndex["Scarlet Enchanter"], nil, "a zero map is not indexed by name")
eq(type(CR.npcIndex["Anguished Highborne"]), "table", "a real drop is indexed")

local _, placed = CR.RecipeSource("Enchanting", CR.professions.Enchanting.recipes[20028])
eq(placed[1].npcID, 9452, "without Questie the pin still names the mob")
eq(placed[1].uiMapID, nil, "without Questie there is no map to pin")
CR.PinPlace(placed[1])
eq(waypoint, nil, "without Questie nothing is pinned")
eq(prints[#prints], "Questie is needed to find Scarlet Enchanter (Eastern Plaguelands).", "asks for Questie")
local sawZero = false
for _, id in ipairs(canCalls) do if id == 0 then sawZero = true end end
eq(sawZero, false, "map 0 is never offered to the client")

questieOn = true
env.LibQuestieDB = {}
env.NpcDB = {
  spawns = function(id)
    if id == 9452 then return { [139] = { { 83.2, 78.4 } } } end
    return {}
  end,
  name = function(id) if id == 9452 then return "Scarlet Enchanter" end end,
  friendlyToFaction = function() end,
}
env.QuestieLoader = {
  ImportModule = function()
    return { GetUiMapIdByAreaId = function(_, areaId) if areaId == 139 then return 1423 end end }
  end,
}
local _, found = CR.RecipeSource("Enchanting", CR.professions.Enchanting.recipes[20028])
eq(found[1].uiMapID, 1423, "Questie supplies Eastern Plaguelands")
eq(found[1].zone, "Eastern Plaguelands", "the pin names the zone, not map 0")
eq(found[1].x, 83.2, "Questie supplies the x")
CR.PinPlace(found[1])
eq(waypoint and waypoint.map, 1423, "the waypoint is on Eastern Plaguelands")
eq(math.abs((waypoint and waypoint.x or 0) - 0.832) < 0.001, true, "x is a 0-1 map fraction")

local _, chill = CR.RecipeSource("Enchanting", CR.professions.Enchanting.recipes[20029])
eq(chill[1].uiMapID, 1452, "a stored coordinate is used as-is")
eq(chill[1].zone, "Winterspring", "stored coordinate keeps its zone")

if fails > 0 then
  io.stderr:write(fails .. " failed\n")
  os.exit(1)
end
print("ok")
