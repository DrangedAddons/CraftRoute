-- Combined route transcribed from wow-professions.com's WoW Forever Fishing and Cooking guide
-- (https://www.wow-professions.com/forever/fishing-and-cooking-leveling-guide, live data, as of 12 Dec 2026).
-- Followed in order (sequential): each step belongs to one skill and disappears once that skill
-- passes its end. Fishing steps "yield" the fish the guide says you'll catch; cooking steps use
-- them up, so the materials list only shows fish you're short of. Cook counts without a number
-- are estimated from the recipe's skill colours ("cook all of them until X").
local _, CR = ...

local POLE, SHINY_BAUBLE, NIGHTCRAWLERS, BRIGHT_BAUBLES = 6256, 6529, 6530, 6532
local SMALLFISH, LONGJAW, CATFISH, MACKEREL = 6291, 6289, 6308, 6303
local TROUT, REDGILL = 8365, 13758
local GIANT_EGG, ZESTY_CLAM, ALTERAC_SWISS = 12207, 7974, 8932
local F, C = "Fishing", "Cooking"

local START = { { POLE, 1 }, { SHINY_BAUBLE, 2 } }
local ATTRACTOR = " Buy any Aquadynamic Fish Attractor you see and keep it for the Artisan quest."
local STD_CATCH = { { SMALLFISH, 45 }, { LONGJAW, 30 } }

local route = {
  id = "FishingCooking",
  label = "Fishing + Cooking",
  source = "wow-professions.com (Forever guide)",
  sequential = true,
  recipeProf = "Cooking",
  -- the recipe items the guide's steps buy ({ [spell] = item }): their lines get Vendor / Buy
  recipeItems = { [7751] = 6325, [7752] = 6326, [7753] = 6328, [7755] = 6330, [20916] = 17062,
                  [18241] = 13941 },
  skills = { F, C },
  routeEnd = 300,
  maxSkill = 300,

  choices = {
    { key = "zone", label = "Fishing 1-75: pick your starting zone", options = {
      { key = "mulgore", label = "Mulgore (recommended)", faction = "Horde" },
      { key = "durotar", label = "Durotar", faction = "Horde" },
      { key = "tirisfal", label = "Tirisfal Glades", faction = "Horde" },
      { key = "zephras_h", label = "Zephras Isle", faction = "Horde" },
      { key = "elwynn", label = "Elwynn Forest (recommended)", faction = "Alliance" },
      { key = "dunmorogh", label = "Dun Morogh", faction = "Alliance" },
      { key = "teldrassil", label = "Teldrassil", faction = "Alliance" },
      { key = "zephras_a", label = "Zephras Isle", faction = "Alliance" },
    }},
    { key = "capital", label = "Fishing 75-130: pick a capital", options = {
      { key = "thunderbluff", label = "Thunder Bluff", faction = "Horde" },
      { key = "undercity", label = "Undercity", faction = "Horde" },
      { key = "orgrimmar", label = "Orgrimmar", faction = "Horde" },
      { key = "stormwind", label = "Stormwind City", faction = "Alliance" },
    }},
  },

  steps = {
    -- Fishing 1-75 in a starting zone
    { kind = "guide", skill = F, from = 1, to = 75, when = { zone = "mulgore" }, items = START, learns = true, recipes = { 7751, 7753 }, yields = STD_CATCH,
      title = "Mulgore: fish Stonebull Lake",
      text = "Learn Fishing from Uthan Stillwater at Stonebull Lake. Buy Recipe: Brilliant Smallfish, Recipe: "
        .. "Longjaw Mud Snapper, a Fishing Pole and a Shiny Bauble from Harn Longcast in Bloodhoof Village. Fish "
        .. "Stonebull Lake until 75 (about 45 Smallfish, 30 Longjaw)." .. ATTRACTOR },
    { kind = "guide", skill = F, from = 1, to = 75, when = { zone = "durotar" }, items = START, learns = true, recipes = { 7752 },
      yields = { { MACKEREL, 70 } },
      title = "Durotar: fish the coast by Sen'jin",
      text = "Learn Fishing from Lau'Tiki on the coast south of Sen'jin Village. Buy Recipe: Slitherskin "
        .. "Mackerel, a Fishing Pole and a Shiny Bauble from Zansoa in Sen'jin Village. Fish the coast next to "
        .. "Lau'Tiki until 75 (about 70 Slitherskin Mackerel)." .. ATTRACTOR },
    { kind = "guide", skill = F, from = 1, to = 75, when = { zone = "tirisfal" }, items = START, learns = true, recipes = { 7751 },
      yields = { { SMALLFISH, 30 }, { LONGJAW, 20 } },
      title = "Tirisfal Glades: fish Brightwater Lake",
      text = "Learn Fishing from Clyde Kellen at Brightwater Lake. Buy Recipe: Brilliant Smallfish, a Fishing "
        .. "Pole and a Shiny Bauble from Martine Tramblay at the Death's Watch Waystation, south-east of Brill. "
        .. "Fish Brightwater Lake until 75 (about 30 Smallfish, 20 Longjaw)." .. ATTRACTOR },
    { kind = "guide", skill = F, from = 1, to = 75, when = { zone = { "zephras_h", "zephras_a" } }, items = START, learns = true, recipes = { 7751, 7753 },
      yields = STD_CATCH,
      title = "Zephras Isle: fish its lakes and rivers",
      text = "Learn Fishing from Fenn Fairweather (Shen'dar Village) or Baelann Swiftcurrent (Valanaar). Buy a "
        .. "Fishing Pole and a Shiny Bauble from Belandiel Farflight or Baelann Swiftcurrent. Fish next to the "
        .. "Fishing trainer in Shen'dar Village or Valanaar (any other lake or river on Zephras Isle works too) "
        .. "until 75 and keep every fish. {H:In Thunder Bluff, buy Recipe: Brilliant Smallfish from Sewa "
        .. "Mistrunner and Recipe: Longjaw Mud Snapper from Naal Mistrunner.}{A:When you get to Stormwind, buy "
        .. "Recipe: Brilliant Smallfish and Recipe: Longjaw Mud Snapper from Tharynn Bouden in Goldshire.}"
        .. ATTRACTOR },
    { kind = "guide", skill = F, from = 1, to = 75, when = { zone = "elwynn" }, items = START, learns = true, recipes = { 7751, 7753 }, yields = STD_CATCH,
      title = "Elwynn Forest: fish Crystal Lake",
      text = "Learn Fishing from Lee Brown at Crystal Lake. Buy Recipe: Brilliant Smallfish, Recipe: Longjaw Mud "
        .. "Snapper, a Fishing Pole and a Shiny Bauble from Tharynn Bouden in Goldshire. Fish Crystal Lake, east "
        .. "of Goldshire, until 75 (about 45 Smallfish, 30 Longjaw)." .. ATTRACTOR },
    { kind = "guide", skill = F, from = 1, to = 75, when = { zone = "dunmorogh" }, items = START, learns = true, recipes = { 7751 },
      yields = STD_CATCH,
      title = "Dun Morogh: fish Iceflow Lake",
      text = "Learn Fishing from Paxton Ganter at Iceflow Lake. Buy Recipe: Brilliant Smallfish, a Fishing Pole "
        .. "and a Shiny Bauble from Gretta Ganter at Iceflow Lake. Fish Iceflow Lake until 75." .. ATTRACTOR },
    { kind = "guide", skill = F, from = 1, to = 75, when = { zone = "teldrassil" }, items = START, learns = true, recipes = { 7751, 7753 },
      yields = STD_CATCH,
      title = "Teldrassil: fish Lake Al'Ameth",
      text = "Learn Fishing from Astaia in Darnassus (there's no trainer in Dolanaar). Buy Recipe: Brilliant "
        .. "Smallfish and Recipe: Longjaw Mud Snapper from Nyoma in Dolanaar, and a Fishing Pole and a Shiny "
        .. "Bauble from Narret Shadowgrove. Fish Lake Al'Ameth, south of Dolanaar, until 75." .. ATTRACTOR },
    { kind = "guide", skill = F, from = 50, to = 130, trainCap = 150,
      title = "Train Journeyman Fishing",
      text = "Learn Journeyman Fishing from your Fishing trainer (level 10)." },

    -- Fishing 75-130 in a capital, Cooking 1-100
    { kind = "guide", skill = F, from = 75, to = 130, when = { capital = "thunderbluff" }, recipes = { 7755, 7753 },
      yields = { { SMALLFISH, 20 }, { LONGJAW, 60 }, { CATFISH, 30 } },
      title = "Thunder Bluff: fish the Auction House pond",
      text = "Fish the pond near the Thunder Bluff Auction House until 130. Buy Recipe: Bristle Whisker "
        .. "Catfish (and Recipe: Longjaw Mud Snapper if you don't have it) from Naal Mistrunner." },
    { kind = "guide", skill = F, from = 75, to = 130, when = { capital = "undercity" }, recipes = { 7755, 7753 },
      yields = { { SMALLFISH, 13 }, { LONGJAW, 40 }, { CATFISH, 20 } },
      title = "Undercity: fish the canals",
      text = "Fish the Undercity canals until 130 - you catch a lot of junk there, so you get fewer fish. Buy "
        .. "Recipe: Bristle Whisker Catfish from Ronald Burch (and Recipe: Longjaw Mud Snapper from Lizbeth "
        .. "Cromwell if you don't have it)." },
    { kind = "guide", skill = F, from = 75, to = 130, when = { capital = "orgrimmar" }, recipes = { 7755, 7753 },
      yields = { { SMALLFISH, 20 }, { LONGJAW, 60 }, { CATFISH, 30 } },
      title = "Orgrimmar: fish the Valley of Honor pond",
      text = "Fish the pond in the Valley of Honor (where the Fishing trainer stands) until 130. Nobody in "
        .. "Orgrimmar sells the Catfish or Longjaw recipes - buy them on the AH or in Thunder Bluff." },
    { kind = "guide", skill = F, from = 75, to = 130, when = { capital = "stormwind" }, recipes = { 7755, 7753 }, has = { { ALTERAC_SWISS, 20 } },
      yields = { { SMALLFISH, 20 }, { LONGJAW, 60 }, { CATFISH, 30 } },
      title = "Stormwind: fish the canals",
      text = "Fish the canals of Stormwind City until 130. Buy Recipe: Bristle Whisker Catfish from Catherine "
        .. "Leland (and Recipe: Longjaw Mud Snapper from Tharynn Bouden in Goldshire if you don't have it). Buy "
        .. "20 Alterac Swiss from Ben Trias for the Artisan Cooking quest later." },
    { kind = "guide", skill = C, from = 1, to = 50, learnStep = true,
      title = "Learn Cooking",
      text = "Learn Cooking from a Cooking trainer: {H:Aska Mistrunner (Thunder Bluff), Eunice Burch "
        .. "(Undercity) or Zamja (Orgrimmar)}{A:Stephen Ryback (Stormwind)}." },
    { skill = C, from = 1, to = 50, spell = 7751, when = { zone = { "mulgore", "tirisfal", "zephras_h", "elwynn",
        "dunmorogh", "teldrassil", "zephras_a" } }, note = "Cook all your Raw Brilliant Smallfish" },
    { skill = C, from = 1, to = 50, spell = 7752, when = { zone = "durotar" },
      note = "Cook all your Raw Slitherskin Mackerel" },
    { kind = "guide", skill = C, from = 1, to = 100, trainCap = 150,
      title = "Train Journeyman Cooking",
      text = "Learn Journeyman Cooking from the same trainer (at 50)." },
    { skill = C, from = 50, to = 100, spell = 7753, note = "Cook all your Longjaw - you'll catch more later" },

    -- Fishing 130-205 and Cooking 100-175 (Expert: Fishing needs level 20 + 125, Cooking needs 125)
    { kind = "guide", skill = F, from = 100, to = 205, trainCap = 225, book = 16083, recipes = { 20916, 18241 },   -- from Kelsey Yance
      title = "Expert Fishing: the book in Booty Bay",
      text = "Check the Auction House first: if the book and the two recipes don't cost much more there than at "
        .. "the vendors, buy them there and skip Booty Bay. Otherwise go to Booty Bay{H: (take the boat from "
        .. "Ratchet)}. Buy and read 'Expert Fishing - The Bass and You' from Old Man Heming (level 20, Fishing "
        .. "125). Buy Recipe: Mithril Head Trout and Recipe: Filet of Redgill from Kelsey Yance." },
    { kind = "guide", skill = F, from = 130, to = 205, faction = "Horde", items = { { NIGHTCRAWLERS, 7 } },
      yields = { { LONGJAW, 95 }, { CATFISH, 145 } },
      title = "Stonetalon Mountains: fish to 205",
      text = "Fly to Sun Rock Retreat in Stonetalon Mountains (from Ratchet if you went to Booty Bay) and buy 7 "
        .. "Nightcrawlers from Kulwia (you need 2 until 150, keep the other 5 for later). Attach one and fish "
        .. "the small pond in Sun Rock Retreat until 205." },
    { kind = "guide", skill = C, from = 100, to = 175, trainCap = 225, faction = "Horde", book = 16072, has = { { ALTERAC_SWISS, 20 } },
      title = "Expert Cooking: the cookbook in Desolace",
      text = "Fly to Shadowprey Village (Desolace): buy the Expert Cookbook from Wulan (top floor of the "
        .. "eastern-most building) and read it at Cooking 125. Buy 20 Alterac Swiss from Innkeeper Sikewa "
        .. "for the Artisan Cooking quest." },
    { kind = "guide", skill = F, from = 130, to = 205, faction = "Alliance", items = { { NIGHTCRAWLERS, 7 } },
      books = { { 16072, "Cooking", 225 } },   -- the Expert Cookbook, read later at Cooking 125
      yields = { { LONGJAW, 95 }, { CATFISH, 145 } },
      title = "Ashenvale: fish Mystral Lake to 205",
      text = "Fly from Ratchet to Astranaar and ride south-east to Mystral Lake (Ashenvale). Buy the Expert "
        .. "Cookbook and 7 Nightcrawlers from Shandrina (you need 2 until 150, keep the other 5 for later). Fish "
        .. "Mystral Lake with a Nightcrawler until 205." },
    { kind = "guide", skill = C, from = 100, to = 175, trainCap = 225, faction = "Alliance", book = 16072,
      title = "Expert Cooking: read the cookbook at 125",
      text = "Read the Expert Cookbook (from Shandrina) as soon as you reach Cooking 125 - without it you stop "
        .. "getting points at 150, so don't go AFK while cooking." },
    { skill = C, from = 100, to = 175, spell = 7755, note = "Cook all your Bristle Whisker Catfish" },

    -- Artisan Fishing quest and Dustwallow Marsh (level 35)
    { kind = "guide", skill = F, from = 205, to = 225, catches = { TROUT },
      title = "Dustwallow Marsh: fish to 225",
      text = "No Nightcrawlers left? Buy 5 from Kilxx in The Barrens or Helenia Olden in Dustwallow Marsh. Fish "
        .. "anywhere in the Dustwallow Marsh swamp (not the ocean) until 225, Nightcrawler on." },
    { kind = "guide", skill = F, from = 205, to = 255, trainCap = 300, quest = "Nat Pagle, Angler Extreme", questNpc = "Nat Pagle",
      has = CR.NAT_PAGLE_FISH,
      title = "Artisan Fishing: Nat Pagle's quest",
      text = "Quest 'Nat Pagle, Angler Extreme' from Nat Pagle, Tidefury Cove, Dustwallow Marsh (level 35, "
        .. "Fishing 225). Catch Savage Coast Blue Sailfin (anywhere on the Stranglethorn west coast), Sar'theris "
        .. "Striker (Desolace coast - the water around the tower on the northern coast works too), Misty Reed "
        .. "Mahi Mahi (Misty Reed Strand, east coast of Swamp of Sorrows) and Feralas Ahi (Verdantis River, just "
        .. "west of the main-road bridge - use the Aquadynamic Fish Attractor or Bright Baubles from Sheendra "
        .. "Tallgrass / Vivianna). Only Trout and Catfish? Move spots." },
    { kind = "guide", skill = F, from = 225, to = 255, catches = { TROUT },
      title = "Dustwallow Marsh: fish to 255",
      text = "Keep fishing in the Dustwallow Marsh swamp until 255 - not the ocean, that gives Raw Rockscale Cod "
        .. "instead of Trout. Cook at {H:Brackenwall Village}{A:Theramore Isle} or on a campfire." },
    { skill = C, from = 175, to = 225, spell = 20916,
      note = "Cook your Raw Mithril Head Trout until 225 - keep the rest for after the Artisan quest" },

    -- Artisan Cooking quest
    { kind = "guide", skill = C, from = 175, to = 250, trainCap = 300, quest = "Clamlette Surprise", questNpc = "Dirge Quikcleave",
      items = { { GIANT_EGG, 12 }, { ZESTY_CLAM, 10 }, { ALTERAC_SWISS, 20 } },
      title = "Artisan Cooking: Clamlette Surprise",
      text = "Fly to Gadgetzan and take 'Clamlette Surprise' from Dirge Quikcleave (level 35, Cooking 225), "
        .. "rewarding Artisan Cooking. Bring 12 Giant Egg (Rocs, Fire Rocs and Searing Rocs in Tanaris), 10 "
        .. "Zesty Clam Meat (Big-mouth Clams from Steeljaw Snappers and Surf Gliders) and the 20 Alterac Swiss. "
        .. "If you're high level he has no '!' unless low level quests are turned on." },

    -- Fishing to 300 in Feralas, Cooking to 300
    { kind = "guide", skill = F, from = 255, to = 300, items = { { BRIGHT_BAUBLES, 12 } },
      catches = { REDGILL },
      title = "Feralas: fish to 300",
      text = "Fly to {H:Camp Mojache}{A:Feathermoon Stronghold} in Feralas. Buy 12 Bright Baubles from "
        .. "{H:Sheendra Tallgrass}{A:Vivianna}. Fish any Feralas lake or river except Jademir Lake, a new "
        .. "Bright Bauble every 10 minutes, until 300." },
    { skill = C, from = 225, to = 250, spell = 20916, note = "Cook your remaining Raw Mithril Head Trout" },
    { skill = C, from = 250, to = 300, spell = 18241,
      note = "Out of Raw Redgill before 300? Fish a bit more in Feralas" },
  },
}

CR.RegisterRoute("Cooking", route, "combo")
CR.RegisterRoute("Fishing", route, "combo")
