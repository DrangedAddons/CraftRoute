-- Mining route from wow-professions.com's Forever Mining guide
-- (https://www.wow-professions.com/forever/mining-leveling-guide, as of 23 Dec 2026 - the live
-- Forever guide, no longer the beta one).
-- 1-175 is a choice: smelt bought ore (crafts, from MiningRecipes.lua) or mine. Smelting covers
-- Copper, Tin, Bronze and Silver to 120, Iron 125-138 and Gold 155-175; it still mines 120-125 and
-- 138-155, as no smelting recipe gives points from 140 to 155. Each mining band's zones are a choice
-- too, so you pick the one that suits you; the 1-65 zones only apply when you mine, and the smelting
-- path uses the 65-125 zones from 120 and the 125-175 zones from 138 to 155.
local _, CR = ...

local PICK = 2901

local choices, steps = {}, {}

-- The veins each band is after, with the Mining skill each needs (the guide's values) - the step's
-- card lists them, green when you can mine them and red when you can't yet.
local VEIN = {
  ["Copper Vein"] = 1, ["Tin Vein"] = 65, ["Incendicite Mineral Vein"] = 65, ["Silver Vein"] = 75,
  ["Iron Deposit"] = 125, ["Gold Vein"] = 155, ["Mithril Deposit"] = 175, ["Truesilver Deposit"] = 230,
  ["Small Thorium Vein"] = 245, ["Rich Thorium Vein"] = 275,
}
local function Veins(...)
  local out = {}
  for _, name in ipairs({ ... }) do table.insert(out, { name = name, skill = VEIN[name] }) end
  table.sort(out, function(a, b) return a.skill < b.skill end)
  return { label = "Veins to mine", list = out }
end
local NODES = {
  copper = Veins("Copper Vein"),
  tin = Veins("Copper Vein", "Tin Vein", "Silver Vein"),
  iron = Veins("Tin Vein", "Iron Deposit", "Gold Vein"),
  mithril = Veins("Mithril Deposit", "Truesilver Deposit"),
  thorium = Veins("Mithril Deposit", "Truesilver Deposit", "Small Thorium Vein"),
  richthorium = Veins("Small Thorium Vein", "Rich Thorium Vein"),
}

local KEEP_DARK_IRON = " Keep 20 Gold Bars, 10 Truesilver Bars and 2 Star Rubies (Star Rubies come out of Mithril and "
  .. "Truesilver veins): they're the tribute for Smelt Dark Iron, an optional recipe from 230."

-- One choice whose options are zones; each option becomes a gathering step over [from, to]. The
-- band's advice, if any, goes in every zone's step - not a step of its own, which would only be a
-- line to read with nothing to do. `also` adds more conditions to every step (the 1-65 zones are
-- only for mining); `starts` gives each method its own range and advice ({ smelt = { 120, 125, text } }:
-- after smelting the 65-125 zones pick up at 120) - one step per method, only the picked one is
-- planned. "{to}" in a zone's text becomes its step's end.
local function Zones(key, label, from, to, zones, advice, also, starts)
  local c = { key = key, label = label, options = {} }
  for _, z in ipairs(zones) do
    table.insert(c.options, { key = z[1], label = z[2], faction = z[4] })
    local function Add(f, t, when, adv)
      local text = z[3]:gsub("{to}", tostring(t))
      if adv then text = text .. " " .. adv end
      table.insert(steps, { kind = "guide", from = f, to = t, when = when, faction = z[4], gather = true,
                            title = "Mine in " .. z[2], nodes = NODES[key], text = text })
    end
    if starts then
      for method, r in pairs(starts) do Add(r[1], r[2], { [key] = z[1], method = method }, r[3] or advice) end
    else
      local when = { [key] = z[1] }
      for k, v in pairs(also or {}) do when[k] = v end
      Add(from, to, when, advice)
    end
  end
  table.insert(choices, c)
end

-- 1-175: mine, or smelt bought ore. (Mine first, the default: smelting is only quicker with the
-- gold for the ore.)
table.insert(choices, { key = "method", label = "1-175: mine, or smelt bought ore", options = {
  { key = "mine", label = "Mine" },
  { key = "smelt", label = "Smelt bought ore" },
} })

table.insert(steps, { kind = "guide", from = 1, to = 65, items = { { PICK, 1 } },
  title = "Get a Mining Pick",
  text = "Buy a Mining Pick from the Mining Supplier near your trainer, or from the trainer. It only has to "
    .. "be in your bags, not equipped." })

-- smelting: the guide's counts (Copper Bars kept for the Bronze, all the Tin Bars go into it)
table.insert(steps, { from = 1, to = 65, spell = 2657, crafts = 140, when = { method = "smelt" },
  note = "Keep 70 Copper Bars for the Bronze. Smelting Pants (Gilnid, The Deadmines) make Copper, Tin, Bronze and "
    .. "Silver take 25% less time to smelt" })
table.insert(steps, { from = 65, to = 75, spell = 3304, crafts = 70, when = { method = "smelt" },
  note = "Make all 70 - every Tin Bar goes into Bronze" })
table.insert(steps, { from = 75, to = 105, spell = 2659, crafts = 70, when = { method = "smelt" } })
table.insert(steps, { from = 105, to = 120, spell = 2658, crafts = 43, when = { method = "smelt" },
  note = "Check the Silver Ore price first - this part can get expensive" })
-- (120-125 and 138-155 are mined: the 65-125 and 125-175 zones below)
table.insert(steps, { from = 125, to = 138, spell = 3307, crafts = 20, when = { method = "smelt" } })
table.insert(steps, { from = 155, to = 175, spell = 3308, crafts = 25, when = { method = "smelt" },
  note = "You'll probably reach about 177 - on to Mithril right away" })

Zones("copper", "1-65: Copper - one starting zone", 1, 65, {
  { "durotar", "Durotar", "Mine Copper in Durotar until 65. One or two laps get you there; Razor Hill has a "
    .. "forge for smelting the ore after a lap.", "Horde" },
  { "mulgore", "Mulgore", "Mine Copper in Mulgore until 65. The cave by Bael'dun Digsite has 5 Copper Veins "
    .. "that respawn fast enough to stay inside, with a drop at the end back to the start. The dwarf camp "
    .. "north of it has a forge and an anvil (its dwarves are hostile).", "Horde" },
  { "tirisfal", "Tirisfal Glades", "Mine Copper in Tirisfal Glades until 65. The east side has fewer quest "
    .. "hubs, so fewer people; Brill has a forge for smelting the ore after a lap.", "Horde" },
  { "elwynn", "Elwynn Forest", "Mine Copper in Elwynn Forest until 65, back and forth along the route. The "
    .. "cave respawns fast if you're high enough to clear it; without it, take the small detour north too. "
    .. "Goldshire has a forge for smelting the ore after a lap.", "Alliance" },
  { "dunmorogh", "Dun Morogh", "Mine Copper in Dun Morogh until 65, in loops - the veins outside respawn "
    .. "fast, so the cave is optional. Kharanos has a forge for smelting the ore after a lap.", "Alliance" },
  { "teldrassil", "Teldrassil", "Mine Copper in Teldrassil until 65. Its two caves respawn fast enough to "
    .. "stay inside. Teldrassil has no forge: the nearest is at the Warrior's Terrace in Darnassus.",
    "Alliance" },
  { "zephras", "Zephras Isle", "Mine Copper on Zephras Isle until 65 - the veins around Thendal Village "
    .. "respawn very fast. Shen'dar Village has a forge for smelting the ore after a lap." },
}, nil, { method = "mine" })

local TIN_VEINS = "You can mine Tin Veins from 65 and Silver Veins from 75. Iron Deposits need 125 - with +5 "
  .. "Mining from a bonus (gloves enchant, Goblin Mining Helmet) you can mine them from 120."
Zones("tin", "65-125: Copper, Tin and Silver", 65, 125, {
  { "wetlands", "Wetlands", "Mine in the Wetlands cave until 125 - full of Tin and Incendicite Mineral Veins "
    .. "with a very fast respawn. Its mobs are around level 20 and respawn fast, so outlevel them well.",
    "Alliance" },
  { "silverpine", "Silverpine Forest", "Mine in the Silverpine Forest cave until 125: 3 vein spawns that come "
    .. "back in about 2 minutes. Its mobs are level 21-22 and respawn fast, so outlevel them well.", "Horde" },
  { "westfall", "Westfall", "Mine in the Westfall cave until 125 - Tin Veins that respawn very fast, and more "
    .. "outside. Its mobs are level 13-15 and respawn fast, so outlevel them well.", "Alliance" },
  { "hillsbrad", "Hillsbrad Foothills", "Mine in Hillsbrad Foothills until 125. Busy, but the best open-air "
    .. "route; it circles a Horde town." },
  { "barrens", "The Barrens", "Mine in The Barrens until 125 - fast respawns, but the mobs are level 22-26.",
    "Horde" },
  { "ashenvale", "Ashenvale", "Mine in Ashenvale until 125 - an easy route to follow, often busy." },
  { "stonetalon", "Stonetalon Mountains", "Mine in the Stonetalon Mountains until 125 - quiet, though an Iron "
    .. "Deposit sometimes spawns where a Tin Vein would." },
}, nil, nil, {
  mine = { 65, 125, "Smelt any Copper and Tin Ore you have into Bronze Bars before you head out - Bronze "
    .. "stops giving points around 105. " .. TIN_VEINS },
  smelt = { 120, 125, "Smelt Silver rarely gives a point after 120, so these 5 points could take around 60 "
    .. "more Silver Ore - or keep smelting if you have the gold. " .. TIN_VEINS },
})

local IRON_VEINS = "Iron Deposits need 125 and Gold Veins 155."
Zones("iron", "125-175: Iron and Gold", 125, 175, {
  { "riverglades", "Riverglades", "Mine in the Riverglades until {to} - it's full of Iron Deposits. Best with a "
    .. "higher-level character or a mount." },
  { "arathi", "Arathi Highlands", "Mine in the Arathi Highlands until {to}. Go to the back of each of its 4 "
    .. "caves - not every vein shows from the entrance. Low levels: skip the caves, and Alliance go south of "
    .. "Hammerfall." },
  { "needles", "Thousand Needles", "Mine in Thousand Needles until {to} - the safest route around level 30." },
  { "desolace", "Desolace", "Mine in Desolace until {to}." },
}, nil, nil, {
  mine = { 125, 175, IRON_VEINS .. " Optional, with the gold: smelt about 20 Iron Ore before you head out (to "
    .. "about 138), and at 155 learn Smelt Gold from your trainer - a point every time until 170, so 25 Gold "
    .. "Ore takes you to about 177. Check the ore and bar prices first." .. KEEP_DARK_IRON },
  smelt = { 138, 155, IRON_VEINS .. " No smelting recipe gives points from 140 to 155, so mine Iron Deposits "
    .. "until 155, then smelt Gold." .. KEEP_DARK_IRON },
})

Zones("mithril", "175-245: Mithril and Truesilver", 175, 245, {
  { "hinterlands", "The Hinterlands", "Mine in The Hinterlands until 245. Low levels: skip the area with level "
    .. "62 elites, and maybe the cave." },
  { "tanaris", "Tanaris", "Mine in Tanaris until 245 (below level 60: skip the 4 caves)." },
}, "Mithril Deposits need 175 and Truesilver Deposits 230." .. KEEP_DARK_IRON)

-- Smelt Dark Iron: Gloom'Rel's quest The Spectral Chalice in Blackrock Depths (Mining 230), a
-- tribute of 2 Star Ruby, 20 Gold Bar and 10 Truesilver Bar put in the chalice. Not part of the
-- leveling: a choice of learning it at 230 or not now - then it waits at the end of the route (like
-- the specializations' "Not now"). Done once the recipe is known; until then the tribute counts in
-- the materials.
table.insert(choices, { key = "darkiron", label = "230: Smelt Dark Iron (optional)", options = {
  { key = "now", label = "Learn it at 230" },
  { key = "later", label = "Not now (at the end of the route)" },
} })
local function DarkIron(from, when)
  table.insert(steps, { kind = "guide", from = from, to = 300, when = when, learnsRecipe = 14891, need = 230,
    questName = "The Spectral Chalice", questNpc = "Gloom'Rel",
    items = { { 7910, 2 }, { 3577, 20 }, { 6037, 10 } },
    title = "Learn Smelt Dark Iron",
    text = "Optional - not needed to level Mining. Gloom'Rel, one of the Seven in Blackrock Depths, teaches "
      .. "Smelt Dark Iron for a tribute: put 2 Star Ruby, 20 Gold Bar and 10 Truesilver Bar in the Spectral "
      .. "Chalice, then talk to him again. Dark Iron Ore is mined in Blackrock Depths and Molten Core, and only "
      .. "smelts at the Black Forge in Blackrock Depths." })
end
DarkIron(230, { darkiron = "now" })
DarkIron(300, { darkiron = "later" })

Zones("thorium", "245-275: Mithril, Truesilver and Thorium", 245, 275, {
  { "ungoro", "Un'Goro Crater", "Mine in Un'Goro Crater until 275 - its two caves hold 2-3 veins each "
    .. "(low levels: maybe skip the southern one)." },
  { "blasted", "Blasted Lands", "Mine in the Blasted Lands until 275. Both caves are full of mobs - for "
    .. "well-geared level 60s or stealth. Alliance can't mine in the Garrison Armory." },
  { "felwood", "Felwood", "Mine in Felwood until 275. The small cave usually has 2 veins and few mobs; skip "
    .. "the two caves at Jaedenar, Shadow Hold above all, unless you have stealth." },
}, "Small Thorium Veins need 245.")

Zones("richthorium", "275-300: Thorium and Rich Thorium", 275, 300, {
  { "ungoro2", "Un'Goro Crater", "Mine in Un'Goro Crater until 300." },
  { "epl", "Eastern Plaguelands", "Mine in the Eastern Plaguelands until 300. Part of the route has level "
    .. "57-58 elites - skip it with weak gear unless you have stealth." },
  { "winterspring", "Winterspring", "Mine in Winterspring until 300. The cave is clearable for most classes, "
    .. "or at least its first part without pulling aggro; the gorge has elite patrols, but you can usually "
    .. "pass most of them (sometimes you have to kill 1 or 2)." },
  { "darkwhisper", "Darkwhisper Gorge", "Mine in Darkwhisper Gorge, Winterspring, until 300. It's full of "
    .. "elites, so it's hard to farm without pulling a bunch of them - Hunters can Feign Death and farm it "
    .. "almost like a normal route. Other classes can do the repeatable Shroud of the Winter Wilds quest in "
    .. "Everlook first (about 10 minutes, no blue question mark): its 3 Potions of Winterspring Shrouding "
    .. "cut your aggro range to almost melee range, though the narrow cave passages can still pull." },
  { "steppes", "Burning Steppes", "Mine in the Burning Steppes until 300. Its two caves have level 50 mobs - "
    .. "low levels may want to skip them." },
}, "Rich Thorium Veins need 275.")

CR.RegisterRoute("Mining", {
  label = "Mining",
  source = "wow-professions.com (Forever guide)",
  routeEnd = 300,
  maxSkill = 300,
  noAutoFill = true,

  -- Learn Mining: besides any trainer, Skyborne can take it as a quest reward where they start
  learnAlso = {
    { race = "Skyborne", quest = 93552, questName = "Harvesting Windstones", npc = 251363,
      npcName = "Dalia the Collector",
      text = "Or on Zephras Isle: take Harvesting Windstones from Dalia the Collector in Thendal Village, and "
        .. "pick Mining for Dummies as your reward. Thendal Village has no trainer; the island's are Halavuul "
        .. "Cragwind in Valanaar and Messana Crestwind in Shen'dar Village." },
  },

  tiers = {
    { name = "Apprentice", cap = 75, skill = 0, level = 0 },
    { name = "Journeyman", cap = 150, skill = 50, level = 10,
      text = "Train Journeyman Mining at a Mining trainer (skill 50, level 10). The Junior Mining Trainers in "
        .. "the starting areas only teach up to 75." },
    { name = "Expert", cap = 225, skill = 125, level = 20,
      text = "Train Expert Mining at a Mining trainer (skill 125, level 20)." },
    { name = "Artisan", cap = 300, skill = 200, level = 35,
      text = "Train Artisan Mining at a Mining trainer (skill 200, level 35)." },
  },

  choices = choices,
  steps = steps,
})

CR.extraNames[PICK] = "Mining Pick"
