-- Leveling route transcribed from wow-professions.com's WoW Forever Blacksmithing guide
-- (https://www.wow-professions.com/forever/blacksmithing-leveling-guide, live data, as of 12 Dec 2026).
-- Reagents per craft come from the recipe database; only skill ranges + craft counts live here.
-- Craft counts are the guide's, for players without the Working Overtime Legacy Perk.
-- From 175 the guide forks on which world drop plans you can buy (Mithril Spurs, the 245-255
-- plans, Thorium Leggings / Radiant); each fork's default is the path that needs none of them.
-- The Imperial Plate plans are quest rewards from Derotain Mudsipper (Tanaris), each quest taking
-- Thorium Bars.
-- {H:...} / {A:...} text is only shown to Horde / Alliance.
local _, CR = ...

local HAMMER = 5956
local THORIUM = 12359
local DROPS = { "rapier", "hammer", "tbracers", "tbelt" }   -- the 245-255 world drop plans
local BLUE_LIGHT = " Do his A Blue Light Bargain quest first if you haven't - it unlocks the Imperial Plate quests."

-- Armorsmith / Weaponsmith (Wowhead Forever, Nov 2026). Tell the Blacksmithing trainer which you want
-- first - without it the spec quest doesn't show - then the quest is from the smith next to them.
local CHOOSE_ARMOR = { talk = "Tell {A:Myolor Sunderfury}{H:Krathok Moltenfist} \"I wish to become an armorsmith\"",
  npc = "{A:Myolor Sunderfury}{H:Krathok Moltenfist}" }
local CHOOSE_WEAPON = { talk = "Tell {A:Myolor Sunderfury}{H:Krathok Moltenfist} \"I wish to become a weaponsmith\"",
  npc = "{A:Myolor Sunderfury}{H:Krathok Moltenfist}" }
local ARMOR_FINAL_TEXT = "Tell {A:Myolor Sunderfury in Ironforge}{H:Krathok Moltenfist in Orgrimmar} you wish to "
  .. "become an armorsmith, then The Art of the Armorsmith is from {A:Grumnus Steelshaper}{H:Okothos Ironrager} "
  .. "next to them."
local WEAPON_FINAL_TEXT = "Tell {A:Myolor Sunderfury in Ironforge}{H:Krathok Moltenfist in Orgrimmar} you wish to "
  .. "become a weaponsmith, then The Way of the Weaponsmith is from {A:Ironus Coldsteel}{H:Borgosh Corebender} "
  .. "next to them. Afterwards you can become a Master Axesmith, Hammersmith or Swordsmith in Everlook, Winterspring."
local ARMOR_ITEMS = { { 7937, 4 }, { 7936, 2 }, { 7935, 1 } }   -- Ornate Mithril Helm, Boots, Breastplate
local function ArmorSpec(path, chain)
  return { spell = 9788, name = "Armorsmith", level = 40, skill = 200, final = "The Art of the Armorsmith",
    finalNpc = "{A:Grumnus Steelshaper}{H:Okothos Ironrager}", path = path,
    giver = "{A:Grumnus Steelshaper}{H:Okothos Ironrager}",
    patterns = {
      { spell = 7223, faction = "Alliance" },   -- Golden Scale Bracers (The Origins of Smithing)
      { spell = 9916, faction = "Horde" },      -- Steel Breastplate (The Old Ways)
      { spell = 9935, faction = "Horde" },      -- Steel Plate Helm
      9961, 9968, 9959,                         -- Mithril Coif, Heavy Mithril Boots / Breastplate (Trenton)
    },
    taught = { 9980, 9979, 9972 },   -- Ornate Mithril Helm / Boots / Breastplate: Trenton Lighthammer's quests
    chain = chain }
end
local ARMOR_CRAFT = ArmorSpec("craft", {
  { quest = "The Origins of Smithing", faction = "Alliance", ids = { A = 2758 }, items = { { 6040, 6 } },
    npc = "Hank the Hammer" },
  { quest = "The Old Ways", faction = "Horde", ids = { H = 2756 }, items = { { 7963, 4 }, { 7922, 4 } },
    npc = "Aturk the Anvil" },
  { quest = "In Search of Galvan", faction = "Alliance", ids = { A = 2759 }, npc = "Hank the Hammer",
    note = "Take it to McGavan in Booty Bay" },
  { quest = "Booty Bay or Bust!", faction = "Horde", ids = { H = 2757 }, npc = "Ox",
    note = "Take it to McGavan in Booty Bay" },
  { quest = "The Mithril Order", ids = { A = 2760, H = 2760 }, npc = "McGavan",
    note = "Take it to Galvan the Ancient in northern Stranglethorn Vale" },
  { accept = { "Smelt On, Smelt Off", "The Art of the Imbue", "The Great Silver Deceiver" }, npc = "Galvan the Ancient" },
  { quest = "Smelt On, Smelt Off", ids = { A = 2761, H = 2761 }, items = { { 3575, 40 }, { 3860, 40 } },
    npc = "Galvan the Ancient" },
  { quest = "The Art of the Imbue", ids = { A = 2763, H = 2763 }, items = { { 3860, 40 }, { 3864, 4 } },
    npc = "Galvan the Ancient" },
  { quest = "The Great Silver Deceiver", ids = { A = 2762, H = 2762 }, items = { { 3860, 40 }, { 6037, 5 } },
    npc = "Galvan the Ancient" },
  { quest = "Galvan's Finest Pupil", ids = { A = 2764, H = 2764 }, npc = "Galvan the Ancient",
    note = "Take it to Trenton Lighthammer in Gadgetzan, Tanaris" },
  { accept = { "A Good Head On Your Shoulders", "The World At Your Feet", "The Mithril Kid" },
    npc = "Trenton Lighthammer" },
  { quest = "A Good Head On Your Shoulders", ids = { A = 2771, H = 2771 }, items = { { 7931, 2 }, { 7928, 1 } },
    npc = "Trenton Lighthammer" },
  { quest = "The World At Your Feet", ids = { A = 2772, H = 2772 }, items = { { 7933, 2 }, { 7926, 1 } },
    npc = "Trenton Lighthammer" },
  { quest = "The Mithril Kid", ids = { A = 2773, H = 2773 }, items = { { 7930, 2 }, { 7927, 1 } },
    npc = "Trenton Lighthammer" },
  CHOOSE_ARMOR,
  { final = true, ids = { A = 5283, H = 5301 }, items = ARMOR_ITEMS },
})
local ARMOR_BUY = ArmorSpec("buy", { CHOOSE_ARMOR, { final = true, ids = { A = 5283, H = 5301 }, items = ARMOR_ITEMS } })

local WEAPON_ITEMS = { { 3853, 4 }, { 3855, 4 }, { 7941, 2 }, { 7945, 2 } }   -- Moonsteel, Massive Iron Axe, HM Axe, BB Mace
local function WeaponSpec(path)
  return { spell = 9787, name = "Weaponsmith", level = 40, skill = 200, final = "The Way of the Weaponsmith",
    finalNpc = "{A:Ironus Coldsteel}{H:Borgosh Corebender}", path = path,
    giver = "{A:Ironus Coldsteel}{H:Borgosh Corebender}",
    patterns = { 3496, 3498, 9993, 10001 },
    patternItems = { [3496] = 12163, [3498] = 12164 },
    patternNpcs = { [3496] = "Zarena Cromwind", [3498] = "Jaquilina Dramet{H:|Vharr}" },
    chain = { CHOOSE_WEAPON, { final = true, ids = { A = 5284, H = 5302 }, items = WEAPON_ITEMS } } }
end
local WEAPON_CRAFT, WEAPON_BUY = WeaponSpec("craft"), WeaponSpec("buy")

CR.RegisterRoute("Blacksmithing", {
  -- Change Specialisation, at the end once you have one
  specChange = { at = 300,
    text = "To switch, unlearn Blacksmithing in the Skills tab of your character window - you lose every "
      .. "recipe and all your skill. Level it back to 200, then do the other specialization's quest (pick it "
      .. "below)." },
  source = "wow-professions.com (Forever)",
  routeEnd = 300,
  maxSkill = 300,

  tiers = {
    { name = "Apprentice", cap = 75,  skill = 0,   level = 0 },
    { name = "Journeyman", cap = 150, skill = 50,  level = 10,
      where = "{H:Snarl (Orgrimmar), James Van Brunt (Undercity), Karn Stonehoof (Thunder Bluff), Angus "
        .. "Hammerhand (Bandarion Keep, Tirisfal) or Daeann Steelwind (Valanaar, Zephras Isle)}{A:Therum "
        .. "Deepforge (Stormwind), Rotgath Stonebeard (Ironforge) or Daeann Steelwind (Valanaar, Zephras Isle)} "
        .. "(5 silver)" },
    { name = "Expert",     cap = 225, skill = 125, level = 20,
      where = "{H:Saru Steelfury, Orgrimmar}{A:Bengus Deepforge, Ironforge} (50 silver)" },
    { name = "Artisan",    cap = 300, skill = 200, level = 35,
      where = "Brikk Keencraft, Booty Bay (both factions, 5 gold)" },
  },

  -- Bars are smelted with Mining, not made by Blacksmithing - buy or smelt them.
  noExpand = {},

  -- Everyday leveling mats, used only to rank auto-filled recipes before Auctionator has prices.
  commonMats = {
    [2835] = true, [2836] = true, [2838] = true, [7912] = true, [12365] = true,   -- stones
    [2840] = true, [2841] = true, [3576] = true, [3575] = true, [3859] = true,    -- copper, bronze, tin, iron, steel
    [3860] = true, [12359] = true, [2842] = true, [3577] = true, [6037] = true,   -- mithril, thorium, silver, gold, truesilver
    [2880] = true, [3466] = true, [2605] = true, [2604] = true, [4340] = true,    -- fluxes, dyes
    [2318] = true, [2319] = true, [4234] = true, [4304] = true, [8170] = true,    -- leathers
    [2589] = true, [2592] = true, [4306] = true, [4338] = true, [14047] = true,   -- cloth
  },

  choices = {
    { key = "spec", label = "210 specialization", options = {
      { key = "none", label = "Not now" },
      { key = "armor", label = "Armorsmith" },
      { key = "weapon", label = "Weaponsmith" },
    }},
    { key = "armor", label = "Armorsmith quest items", options = {
      { key = "craft", label = "Craft them (The Mithril Order chain teaches the Ornate Mithril plans)" },
      { key = "buy", label = "Buy the finished items on the AH" },
    }},
    { key = "weapon", label = "Weaponsmith quest items", options = {
      { key = "craft", label = "Craft them (get the plans, buy the materials)" },
      { key = "buy", label = "Buy the finished weapons on the AH" },
    }},
    { key = "m210", label = "175-245: Mithril recipes", options = {
      { key = "heavy", label = "Heavy Mithril (to 240)" },
      { key = "spurs", label = "Mithril Spurs (to 245, Plans: Mithril Spurs from the AH)" },
    }},
    { key = "m235", label = "235-240", options = {
      { key = "mace", label = "Big Black Mace" },
      { key = "boots", label = "Heavy Mithril Boots (if Black Pearls or Shadowgems are dear)" },
    }},
    { key = "a245", label = "240-255", options = {
      { key = "imperial", label = "Imperial Plate Belt + Bracers (quests)" },
      { key = "rapier", label = "Dazzling Mithril Rapier (world drop plans)" },
      { key = "hammer", label = "Runed Mithril Hammer (world drop plans)" },
      { key = "tbracers", label = "Thorium Bracers (world drop plans)" },
      { key = "tbelt", label = "Thorium Belt (world drop plans)" },
    }},
    { key = "a255", label = "255-270", options = {
      { key = "bracers", label = "Imperial Plate Bracers (quest, level 50)" },
      { key = "tboots", label = "Thorium Boots (world drop plans, below level 50)" },
      { key = "thelm", label = "Thorium Helm (world drop plans, below level 50)" },
    }},
    { key = "a270", label = "270-300", options = {
      { key = "imperial", label = "Imperial Plate Boots + Leggings (quests)" },
      { key = "tlegs", label = "Thorium Leggings (world drop plans)" },
      { key = "radiant", label = "Radiant Boots + Leggings (world drop plans)" },
    }},
  },

  steps = {
    -- Apprentice
    { kind = "guide", from = 1, to = 75, items = { { HAMMER, 1 } }, nearTrainer = { "Blacksmithing" },
      -- hammer vendors as the guide lists them (Dec 2026); the named ones get map pins
      text = "Buy a Blacksmith Hammer - most recipes need it. Sold by "
        .. "{H:Sumi (Orgrimmar), Samuel Van Brunt (Undercity) and Taur Stonehoof (Thunder Bluff), each right next "
        .. "to the trainer; Flakk in Razor Hill; Walter Mason in Deathknell or Abigail Shiel in Brill (nobody near "
        .. "Angus Hammerhand sells one); on Zephras Isle Halavuul Cragwind (the Mining trainer) in Valanaar or "
        .. "Aedi Thriceforged in Shen'dar Village}"
        .. "{A:Kaita Deepforge (Stormwind City) and Thurgrum Deepforge (Ironforge), each right next to the "
        .. "trainer; Tharynn Bouden in Goldshire; Thrawn Boltar in Kharanos; Elisa Steelhand in Auberdine; on "
        .. "Zephras Isle Halavuul Cragwind (the Mining trainer) in Valanaar or Aedi Thriceforged in Shen'dar "
        .. "Village}." },
    { from = 1,   to = 25,  spell = 2660, crafts = 30,
      note = "Counts are for players without the Working Overtime Legacy Perk - with it you need fewer crafts "
        .. "in the yellow and green steps" },
    { from = 25,  to = 75,  spell = 3320, crafts = 84 },

    -- Journeyman
    { from = 75,  to = 84,  spell = 3326, crafts = 60,
      note = "Make all 60 - for the bracers at 95 and 115, the boots at 126 and the gauntlets at 136. They're "
        .. "green, so if you don't reach 84, start the Rough Bronze Leggings" },
    { from = 84,  to = 95,  spell = 2668, crafts = 11 },
    { from = 95,  to = 100, spell = 2672, crafts = 5, note = "Use 10 of the Coarse Grinding Stones from 75 - keep the other 50" },
    { from = 100, to = 115, spell = 3337, crafts = 30, note = "Keep all 30 - for the Golden Scale Bracers at 185" },
    { from = 115, to = 126, spell = 2672, crafts = 11 },
    { from = 126, to = 136, spell = 3331, crafts = 10, note = "Use 20 of the Coarse Grinding Stones you kept" },
    { from = 136, to = 140, spell = 3333, crafts = 4, note = "Use the last 8 Coarse Grinding Stones" },

    -- Expert
    { from = 140, to = 175, spell = 3501, crafts = 40,
      note = "Your Journeyman trainer doesn't teach it - learn it and Expert Blacksmithing from {H:Saru "
        .. "Steelfury in Orgrimmar}{A:Bengus Deepforge in Ironforge} first, you get no points above 150 without "
        .. "Expert. Green Dye from the Leatherworking Supply vendor {H:Tamar (Orgrimmar)}{A:Bombus Finespindle "
        .. "(Ironforge)}" },
    { from = 175, to = 180, spell = 9920, crafts = 8, when = { m210 = "heavy" }, note = "Keep them - you need them at 210" },
    { kind = "guide", from = 175, to = 185, when = { m210 = "spurs" }, recipes = { 9964 },
      title = "Plans: Mithril Spurs",
      text = "The Mithril Spurs are usually the cheapest way to 245, but Plans: Mithril Spurs is a world drop - "
        .. "buy it on the AH. You learn it at 210 (the 215 on the tooltip is for using the spurs). It saves "
        .. "around 130 Thorium Bars and 150 Mithril Bars. With the plans in hand, make every Solid Grinding Stone "
        .. "the spurs need now - they take you to 185." },
    { from = 175, to = 185, spell = 9920, crafts = 129, when = { m210 = "spurs" },
      note = "All the stones for the spurs (516 Solid Stone) - skip the Solid Sharpening Stones" },
    { from = 180, to = 185, spell = 9918, crafts = 28, when = { m210 = "heavy" },
      note = "They're green - make a few more if you don't reach 185" },
    { from = 185, to = 195, spell = 7223, crafts = 15,
      note = "Uses the 30 Heavy Grinding Stones from 100. With Mining 165 you can smelt the Steel Bars from "
        .. "Iron Bar and Coal - Coal is sold by the Blacksmithing Supply vendor in any capital.{A: Keep 6 - you "
        .. "might need them for Armorsmithing.}" },
    { from = 195, to = 210, spell = 9931, crafts = 17,
      note = "They vendor for more than Heavy Mithril Gauntlets, so they end up cheaper" },

    -- Specialization quests (wow-professions.com's Armorsmith / Weaponsmith guides, Nov 2026)
    { kind = "guide", from = 210, to = 210,
      text = "Blacksmithing specialization: at Blacksmithing 200 and level 40 you can become an Armorsmith or a "
        .. "Weaponsmith. Optional - you don't need one to level, and you can choose later. The items this route "
        .. "tells you to keep are only a small part of what the quests need. Pick one under the 210 "
        .. "specialization choice for its quest steps." },
    -- Armorsmith / Weaponsmith: a Prerequisites card, then the quest card - crafting the pieces or
    -- buying them. Crafting Armorsmith's goes through The Mithril Order chain (it teaches the plans).
    { kind = "guide", from = 210, to = 210, when = { spec = "armor", armor = "craft" }, specPart = "prep",
      title = "Armorsmith: Prerequisites",
      text = "Get all of this before you start The Mithril Order chain. The chain teaches the Ornate Mithril "
        .. "plans - Galvan the Ancient's quests the Pants, Shoulders and Gloves, Trenton Lighthammer's the Helm, "
        .. "Boots and Breastplate. Mithril Coif, Heavy Mithril Boots and Heavy Mithril Breastplate are also "
        .. "taught by Brikk Keencraft in Booty Bay.",
      spec = ARMOR_CRAFT },
    { kind = "guide", from = 210, to = 210, when = { spec = "armor", armor = "craft" }, specPart = "quests",
      title = "Become an Armorsmith",
      text = "The Mithril Order starts with {A:Hank the Hammer in Stormwind}{H:Aturk the Anvil in Orgrimmar}, "
        .. "then McGavan in Booty Bay, Galvan the Ancient in northern Stranglethorn Vale and Trenton Lighthammer "
        .. "in Gadgetzan. Do all three of Galvan's quests before you leave him. " .. ARMOR_FINAL_TEXT,
      spec = ARMOR_CRAFT },
    { kind = "guide", from = 210, to = 210, when = { spec = "armor", armor = "buy" }, specPart = "prep",
      title = "Armorsmith: Prerequisites",
      text = "Buy all of this before you go to the quest. The pieces only have to be in your bags.",
      spec = ARMOR_BUY },
    { kind = "guide", from = 210, to = 210, when = { spec = "armor", armor = "buy" }, specPart = "quests",
      title = "Become an Armorsmith", text = ARMOR_FINAL_TEXT, spec = ARMOR_BUY },
    { kind = "guide", from = 210, to = 210, when = { spec = "weapon", weapon = "craft" }, specPart = "prep",
      title = "Weaponsmith: Prerequisites",
      text = "Get all of this before you go to the quest. Plans: Moonsteel Broadsword is sold by Zarena Cromwind "
        .. "in Booty Bay, Plans: Massive Iron Axe by Jaquilina Dramet at Nesingwary's Camp{H: or Vharr in "
        .. "Grom'gol}. Brikk Keencraft in Booty Bay teaches Big Black Mace.",
      spec = WEAPON_CRAFT },
    { kind = "guide", from = 210, to = 210, when = { spec = "weapon", weapon = "craft" }, specPart = "quests",
      title = "Become a Weaponsmith", text = WEAPON_FINAL_TEXT, spec = WEAPON_CRAFT },
    { kind = "guide", from = 210, to = 210, when = { spec = "weapon", weapon = "buy" }, specPart = "prep",
      title = "Weaponsmith: Prerequisites",
      text = "Buy all of this before you go to the quest. The weapons only have to be in your bags.",
      spec = WEAPON_BUY },
    { kind = "guide", from = 210, to = 210, when = { spec = "weapon", weapon = "buy" }, specPart = "quests",
      title = "Become a Weaponsmith", text = WEAPON_FINAL_TEXT, spec = WEAPON_BUY },

    -- Artisan. Brikk Keencraft in Booty Bay teaches the recipes the capital trainers don't, and Artisan.
    -- Heavy Mithril path
    { from = 210, to = 215, spell = 9993, crafts = 6, when = { m210 = "heavy" },
      note = "Keep 2 - you might need them for Weaponsmithing" },
    { from = 215, to = 225, spell = 9961, crafts = 10, when = { m210 = "heavy" },
      note = "Only Brikk Keencraft in Booty Bay teaches it. Keep 2 - you might need them for Armorsmithing" },
    -- Mithril Spurs path
    { from = 210, to = 225, spell = 9964, crafts = 15, when = { m210 = "spurs" },
      note = "If you choose Weaponsmithing, make 2 Heavy Mithril Axes too - you might need them for the quest" },
    { from = 225, to = 235, spell = 16641, crafts = 16,
      note = "Only Brikk Keencraft in Booty Bay teaches it. Learn Artisan Blacksmithing from him first - you get "
        .. "no points above 225 without it" },
    { from = 235, to = 240, spell = 10001, crafts = 9, when = { m210 = "heavy", m235 = "mace" },
      note = "If you choose Armorsmithing, make 2 Heavy Mithril Boots too - you might need them for the quest" },
    { from = 235, to = 240, spell = 9968, crafts = 11, when = { m210 = "heavy", m235 = "boots" },
      note = "The mats cost about the same as the maces, but a vendor pays a lot more for the maces" },
    { from = 235, to = 245, spell = 9964, crafts = 28, when = { m210 = "spurs" } },

    { kind = "guide", from = 240, to = 245,
      title = "Blessed Plate plans",
      text = "If you get one of the eight Blessed Plate plans (bind on pickup, about a 2% drop), they're worth "
        .. "crafting and selling - most cost more to make than this route's recipes, but the sales pay it back. "
        .. "Pauldrons (240-280): Highborne in Azshara. Boots (240-280): Dark Iron Lookout, Taskmaster and Sentry "
        .. "in Searing Gorge. Gauntlet (245-285): Deadwood furbolgs in Felwood. Bracers (255-295): Jadefire "
        .. "Betrayer and Trickster in Felwood. Leggings (270-300): owlbeasts in Winterspring. Belt (270-300): "
        .. "Plaguebats and Plaguehounds in Eastern Plaguelands. Helm (275-300): Scarlet Paladin and Sentinel in "
        .. "Western Plaguelands. Chest (280-300): Wormwing harpies in Mount Hyjal." },

    -- 240-255: Imperial Plate (quests) or a world drop plan
    { kind = "guide", from = 240, to = 245, when = { a245 = "imperial", m210 = "heavy" }, learnsRecipe = 16647,
      need = 240, level = 50, questName = "Imperial Plate Belt", questNpc = "Derotain Mudsipper",
      items = { { THORIUM, 20 } }, title = "Learn Imperial Plate Belt",
      text = "Do the Imperial Plate Belt quest from Derotain Mudsipper in Tanaris (level 50, 20 Thorium Bars). "
        .. "The Imperial Plate Bracers plans are his too, so bring at least 40 Thorium Bars to get both."
        .. BLUE_LIGHT },
    { from = 240, to = 245, spell = 16647, crafts = 5, when = { a245 = "imperial", m210 = "heavy" } },
    { kind = "guide", from = 245, to = 270, when = { a245 = "imperial" }, learnsRecipe = 16649,
      need = 245, level = 50, questName = "Imperial Plate Bracer", questNpc = "Derotain Mudsipper",
      items = { { THORIUM, 20 } }, title = "Learn Imperial Plate Bracers",
      text = "Do the Imperial Plate Bracer quest from Derotain Mudsipper in Tanaris (level 50, 20 Thorium Bars)."
        .. BLUE_LIGHT },
    { from = 245, to = 270, spell = 16649, crafts = 27, when = { a245 = "imperial" },
      note = "If you already have the Plans: Officer's Gloves (bind on pickup, dungeon drop), they're cheaper "
        .. "from 250 to 255" },
    { kind = "guide", from = 240, to = 255, when = { a245 = "rapier" }, recipes = { 10005 },
      title = "Plans: Dazzling Mithril Rapier",
      text = "A world drop plan is usually the cheapest way to 255 - buy Plans: Dazzling Mithril Rapier on the AH." },
    { kind = "guide", from = 240, to = 255, when = { a245 = "hammer" }, recipes = { 10009 },
      title = "Plans: Runed Mithril Hammer",
      text = "A world drop plan is usually the cheapest way to 255 - buy Plans: Runed Mithril Hammer on the AH." },
    { kind = "guide", from = 240, to = 255, when = { a245 = "tbracers" }, recipes = { 16644 },
      title = "Plans: Thorium Bracers",
      text = "A world drop plan is usually the cheapest way to 255 - buy Plans: Thorium Bracers on the AH." },
    { kind = "guide", from = 240, to = 255, when = { a245 = "tbelt" }, recipes = { 16643 },
      title = "Plans: Thorium Belt",
      text = "A world drop plan is usually the cheapest way to 255 - buy Plans: Thorium Belt on the AH. It saves "
        .. "the least of the four." },
    -- (from 240 after the Heavy Mithril path: 5 more of each, 6 more rapiers)
    { from = 245, to = 255, spell = 10005, crafts = 21, when = { a245 = "rapier", m210 = "spurs" } },
    { from = 240, to = 255, spell = 10005, crafts = 27, when = { a245 = "rapier", m210 = "heavy" } },
    { from = 245, to = 255, spell = 10009, crafts = 15, when = { a245 = "hammer", m210 = "spurs" } },
    { from = 240, to = 255, spell = 10009, crafts = 20, when = { a245 = "hammer", m210 = "heavy" } },
    { from = 245, to = 255, spell = 16644, crafts = 12, when = { a245 = "tbracers", m210 = "spurs" } },
    { from = 240, to = 255, spell = 16644, crafts = 17, when = { a245 = "tbracers", m210 = "heavy" } },
    { from = 245, to = 255, spell = 16643, crafts = 16, when = { a245 = "tbelt", m210 = "spurs" } },
    { from = 240, to = 255, spell = 16643, crafts = 21, when = { a245 = "tbelt", m210 = "heavy" } },

    -- 255-270 after a world drop plan
    { kind = "guide", from = 255, to = 270, when = { a245 = DROPS, a255 = "bracers" }, learnsRecipe = 16649,
      need = 245, level = 50, questName = "Imperial Plate Bracer", questNpc = "Derotain Mudsipper",
      items = { { THORIUM, 20 } }, title = "Learn Imperial Plate Bracers",
      text = "Do the Imperial Plate Bracer quest from Derotain Mudsipper in Tanaris (level 50, 20 Thorium Bars)."
        .. BLUE_LIGHT },
    { from = 255, to = 270, spell = 16649, crafts = 17, when = { a245 = DROPS, a255 = "bracers" } },
    { kind = "guide", from = 255, to = 270, when = { a245 = DROPS, a255 = "tboots" }, recipes = { 16652 },
      title = "Plans: Thorium Boots",
      text = "Below level 50 (too low for the Imperial Plate quests): buy Plans: Thorium Boots on the AH. They "
        .. "cost about the same as the Imperial Plate Bracers." },
    { from = 255, to = 270, spell = 16652, crafts = 15, when = { a245 = DROPS, a255 = "tboots" } },
    { kind = "guide", from = 255, to = 270, when = { a245 = DROPS, a255 = "thelm" }, recipes = { 16653 },
      title = "Plans: Thorium Helm",
      text = "Below level 50 (too low for the Imperial Plate quests): buy Plans: Thorium Helm on the AH. They "
        .. "cost about the same as the Imperial Plate Bracers." },
    { from = 255, to = 270, spell = 16653, crafts = 15, when = { a245 = DROPS, a255 = "thelm" } },

    -- 270-300
    { kind = "guide", from = 270, to = 290, when = { a270 = "imperial" }, learnsRecipe = 16657,
      need = 270, level = 50, questName = "Imperial Plate Boots", questNpc = "Derotain Mudsipper",
      items = { { THORIUM, 40 } }, title = "Learn Imperial Plate Boots",
      text = "Without the Thorium Leggings or Radiant plans: do the Imperial Plate Boots quest from Derotain "
        .. "Mudsipper in Tanaris (40 Thorium Bars)." .. BLUE_LIGHT },
    { from = 270, to = 290, spell = 16657, crafts = 20, when = { a270 = "imperial" } },
    { kind = "guide", from = 290, to = 300, when = { a270 = "imperial" }, learnsRecipe = 16730,
      need = 280, level = 50, questName = "Imperial Plate Leggings", questNpc = "Derotain Mudsipper",
      items = { { THORIUM, 60 } }, title = "Learn Imperial Plate Leggings",
      text = "Do the Imperial Plate Leggings quest from Derotain Mudsipper in Tanaris (60 Thorium Bars)." },
    { from = 290, to = 300, spell = 16730, crafts = 10, when = { a270 = "imperial" } },

    { kind = "guide", from = 270, to = 300, when = { a270 = "tlegs" }, recipes = { 16662 },
      title = "Plans: Thorium Leggings",
      text = "The Thorium Leggings are usually the cheapest way to 300, but the plan is a world drop - buy Plans: "
        .. "Thorium Leggings on the AH. You learn it at 275, so make a few more Imperial Plate Bracers first." },
    -- (Imperial Plate Bracers not learned yet on the Thorium Boots / Helm path)
    { kind = "guide", from = 270, to = 275, when = { a270 = "tlegs", a245 = DROPS, a255 = { "tboots", "thelm" } },
      learnsRecipe = 16649, need = 245, level = 50, questName = "Imperial Plate Bracer",
      questNpc = "Derotain Mudsipper", items = { { THORIUM, 20 } }, title = "Learn Imperial Plate Bracers",
      text = "Do the Imperial Plate Bracer quest from Derotain Mudsipper in Tanaris (level 50, 20 Thorium Bars)."
        .. BLUE_LIGHT },
    { from = 270, to = 275, spell = 16649, crafts = 8, when = { a270 = "tlegs" },
      note = "Most players need 8 or fewer, but it can take up to 11 - stop at 275" },
    { from = 275, to = 300, spell = 16662, crafts = 27, when = { a270 = "tlegs" } },

    { kind = "guide", from = 270, to = 300, when = { a270 = "radiant" }, recipes = { 16656, 16725 },
      title = "Plans: Radiant Boots and Leggings",
      text = "Buy Plans: Radiant Boots and Plans: Radiant Leggings on the AH (world drops)." },
    { from = 270, to = 290, spell = 16656, crafts = 22, when = { a270 = "radiant" } },
    { from = 290, to = 300, spell = 16725, crafts = 10, when = { a270 = "radiant" } },
  },
})

CR.extraNames[HAMMER] = "Blacksmith Hammer"
