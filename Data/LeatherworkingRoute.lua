-- Leveling route transcribed from wow-professions.com's WoW Forever Leatherworking guide
-- (https://www.wow-professions.com/forever/leatherworking-leveling-guide, as of 23 Dec 2026).
-- Reagents per craft come from the recipe database; only skill ranges + craft counts live here.
-- Steps, counts and choices follow the guide exactly - re-check it when the guide is updated.
-- Counts are for characters without the Working Overtime Legacy Perk (the guide's amounts).
-- {H:...} / {A:...} text is only shown to Horde / Alliance.
local _, CR = ...

-- Tribal's Wild Leather quests (Wowhead, Nov 2026): what each wants, in order. Both paths share it.
local TRIBAL_CHAIN = {
  { quest = "Wild Leather Armor", ids = { A = 2847, H = 2854 }, items = { { 4304, 10 } } },
  { accept = { "Wild Leather Shoulders", "Wild Leather Vest", "Wild Leather Helmet", "Wild Leather Boots",
               "Wild Leather Leggings" } },
  { quest = "Wild Leather Shoulders", ids = { A = 2848, H = 2855 }, items = { { 8173, 6 }, { 8153, 1 } } },
  { quest = "Wild Leather Vest", ids = { A = 2849, H = 2856 }, items = { { 8189, 2 }, { 8187, 2 }, { 8153, 1 } } },
  { quest = "Wild Leather Helmet", ids = { A = 2850, H = 2857 }, items = { { 8175, 2 }, { 8176, 2 }, { 8153, 1 } } },
  { quest = "Wild Leather Boots", ids = { A = 2851, H = 2858 }, items = { { 8193, 2 }, { 8197, 2 }, { 8153, 2 } } },
  { quest = "Wild Leather Leggings", ids = { A = 2852, H = 2859 }, items = { { 8191, 2 }, { 8198, 2 }, { 8153, 2 } } },
  { quest = "Master of the Wild Leather", ids = { A = 2853, H = 2860 }, npc = "{A:Telonis}{H:Una}",
    note = "Take the letter to {A:Telonis in Darnassus}{H:Una in Thunder Bluff}" },
  { final = true, items = { { 8211, 1 }, { 8214, 1 } } },
}
local TRIBAL_QUEST_TEXT = "The Wild Leather quests are from {A:Pratt McGrubben in Feathermoon Stronghold}"
  .. "{H:Jangdor Swiftstrider in Camp Mojache}, Feralas. Master of the Wild Leather goes to {A:Telonis in "
  .. "Darnassus}{H:Una in Thunder Bluff}, then Tribal Leatherworking is from {A:Caryssia Moonhunter in Feralas}"
  .. "{H:Se'Jib in Stranglethorn Vale}."
local function TribalSpec(path)
  return { spell = 10660, name = "Tribal Leatherworking", level = 40, skill = 225, final = "Tribal Leatherworking",
    finalNpc = "{A:Caryssia Moonhunter}{H:Se'Jib}", path = path,
    giver = "{A:Pratt McGrubben}{H:Jangdor Swiftstrider}",
    patterns = { 10487, 10511, 10509, 10518, 10552, 10499, 10507, 10548, 10558 },
    patternItems = { [10509] = 8385 },   -- Pattern: Turtle Scale Gloves (sold by the quest giver)
    patternNpcs = { [10509] = "{A:Pratt McGrubben}{H:Jangdor Swiftstrider}" },
    chain = TRIBAL_CHAIN }
end
local TRIBAL_CRAFT, TRIBAL_BUY = TribalSpec("craft"), TribalSpec("buy")

-- Dragonscale (quests 5141 / 5145, Wowhead Nov 2026): one quest, from the trainer it's handed to.
local DRAGONSCALE_QUEST_TEXT = "Dragonscale Leatherworking is from {A:Peter Galen at the Ruins of Eldarath, "
  .. "Azshara}{H:Thorkaf Dragoneye south of Dustwind Gulch, Badlands}."
local function DragonscaleSpec(path)
  return { spell = 10656, name = "Dragonscale Leatherworking", level = 40, skill = 225,
    final = "Dragonscale Leatherworking", finalNpc = "{A:Peter Galen}{H:Thorkaf Dragoneye}", path = path,
    giver = "{A:Peter Galen}{H:Thorkaf Dragoneye}",
    patterns = { 10525, 10542 },
    patternItems = { [10525] = 8395, [10542] = 8398 },   -- world drops (Wastewander Bandit / Thief, Tanaris)
    chain = {
      { final = true, ids = { A = 5141, H = 5145 }, items = { { 8203, 2 }, { 8204, 2 }, { 8165, 10 } } },
    } }
end
local DRAGONSCALE_CRAFT, DRAGONSCALE_BUY = DragonscaleSpec("craft"), DragonscaleSpec("buy")

-- Elemental (quests 5144 / 5146): the four elementals, nothing to make.
local ELEMENTAL = { spell = 10658, name = "Elemental Leatherworking", level = 40, skill = 225,
  final = "Elemental Leatherworking", finalNpc = "{A:Sarah Tanner}{H:Brumn Winterhoof}",
  giver = "{A:Sarah Tanner}{H:Brumn Winterhoof}",
  chain = {
    { final = true, ids = { A = 5144, H = 5146 }, items = { { 7077, 2 }, { 7079, 2 }, { 7075, 2 }, { 7081, 2 } } },
  } }

CR.RegisterRoute("Leatherworking", {
  -- Change Specialisation, at the end once you have one
  specChange = { at = 300,
    text = "To switch, unlearn Leatherworking in the Skills tab of your character window - you lose every "
      .. "recipe and all your skill. Level it back to 225, then do the other specialization's quest (pick it "
      .. "below)." },
  id = "Leatherworking",   -- keeps choices saved before routes had ids
  source = "wow-professions.com (Forever)",
  routeEnd = 300,
  maxSkill = 300,

  tiers = {
    { name = "Apprentice", cap = 75,  skill = 0,   level = 0 },
    { name = "Journeyman", cap = 150, skill = 50,  level = 10,
      where = "{H:Karolek (Orgrimmar), Arthur Moore (Undercity), Tarn (Thunder Bluff) or Emerii Tallgust (Zephras "
        .. "Isle)}{A:Simon Tanner (Stormwind), Fimble Finespindle (Ironforge), Faldron (Darnassus) or Emerii "
        .. "Tallgust (Zephras Isle)} (5 silver)" },
    { name = "Expert",     cap = 225, skill = 125, level = 20,
      where = "{H:Una, Thunder Bluff}{A:Telonis, Darnassus} (50 silver)" },
    { name = "Artisan",    cap = 300, skill = 200, level = 35,
      where = "{H:Hahrana Ironhide, Camp Mojache, Feralas}{A:Drakk Stonehand, Aerie Peak, The Hinterlands} (5 gold)" },
  },

  -- Bulk leather is never auto-crafted from the tier below when short; buy/farm it instead.
  noExpand = { [2318] = true, [2319] = true, [4234] = true, [4304] = true, [8170] = true },

  -- Everyday leveling mats (leathers, hides, threads, dyes, salt). Only used to rank auto-filled
  -- recipes when Auctionator has no price yet - anything not listed is treated as expensive.
  commonMats = {
    [2318] = true, [2319] = true, [4234] = true, [4304] = true, [8170] = true,     -- leathers
    [783] = true, [4232] = true, [4235] = true, [8169] = true, [8171] = true,      -- hides
    [4231] = true, [4233] = true, [4236] = true, [8172] = true, [15407] = true,    -- cured hides
    [2320] = true, [2321] = true, [4291] = true, [8343] = true, [14341] = true,    -- threads
    [4289] = true, [8150] = true, [15409] = true,                                  -- salt
    [2324] = true, [2325] = true, [2604] = true, [2605] = true, [4340] = true,     -- dyes
    [4341] = true, [4342] = true, [6260] = true, [6261] = true, [10290] = true,
  },

  choices = {
    { key = "a30", label = "30-40 and 70-80", options = {
      { key = "hides", label = "Cured Light Hide + Embossed Leather Pants" },
      { key = "kits", label = "Light Armor Kit + Embossed Leather Gloves (no Light Hides)" },
    }},
    { key = "medium", label = "80-95 and 105-125", options = {
      { key = "hides", label = "Cured Medium Hide + Dark Leather Belt" },
      { key = "leather", label = "No Medium Hides: Fine Leather Belt, then Dark Leather Pants + Hillman's Gloves" },
    }},
    { key = "expert", label = "130-175", options = {
      { key = "hide",    label = "Cured Heavy Hide" },
      { key = "nohide",  label = "Without Heavy Hide" },
    }},
    { key = "e175", label = "175-185", options = {
      { key = "harness", label = "Barbaric Harness" },
      { key = "kits", label = "Thick Armor Kit (no Iron Buckles on the AH)" },
    }},
    { key = "spec", label = "225 specialization", options = {
      { key = "none", label = "Not now" },
      { key = "dragonscale", label = "Dragonscale" },
      { key = "elemental", label = "Elemental" },
      { key = "tribal", label = "Tribal" },
    }},
    { key = "dragonscale", label = "Dragonscale quest items", options = {
      { key = "craft", label = "Craft them (get the patterns, buy the materials)" },
      { key = "buy", label = "Buy the finished items on the AH" },
    }},
    { key = "tribal", label = "Tribal quest items", options = {
      { key = "craft", label = "Craft them (learn the patterns, buy the materials)" },
      { key = "buy", label = "Buy the finished items on the AH" },
    }},
    { key = "a235", label = "235-265", options = {
      { key = "shoes", label = "Blue Suede Shoes (pattern from the AH)" },
      { key = "boots", label = "Wicked Leather Gauntlets, then Tooled Leather Boots (vendor and AH patterns)" },
      { key = "gauntlets", label = "Wicked Leather Gauntlets (vendor pattern)" },
    }},
    { key = "a265", label = "265-300", options = {
      { key = "headband", label = "Only Runic Leather Headbands" },
      { key = "chimeric", label = "Chimeric Vest (Tribal only, AH pattern)" },
      { key = "crown", label = "Tooled Leather Crown (AH pattern)" },
      { key = "tooled", label = "Tooled Leather Bracers (AH pattern)" },
      { key = "bracers", label = "Blue Suede Bracers (AH pattern)" },
      { key = "hat", label = "Blue Suede Hat (needs a Sewing Machine)" },
    }},
  },

  steps = {
    -- Apprentice (1-70)
    { from = 1,   to = 30,  spell = 2881,  crafts = 35 },
    { from = 30,  to = 40,  spell = 3816,  crafts = 10, when = { a30 = "hides" },
      note = "Keep all 10 for the Embossed Leather Pants at 70. Salt and Coarse Thread from the Leatherworking "
        .. "Supply vendor{A: - near the Elwynn Forest trainer, Tharynn Bouden in Goldshire}{H: - near the "
        .. "Tirisfal Glades trainer, Abigail Shiel in Brill}" },
    { from = 30,  to = 40,  spell = 2152,  crafts = 14, when = { a30 = "kits" } },
    { from = 40,  to = 70,  spell = 3756,  crafts = 30 },

    -- Journeyman (70-150)
    { from = 70,  to = 80,  spell = 3759,  crafts = 10, when = { a30 = "hides" },
      note = "Learn Journeyman first - no skill points above 75 until you do. Uses the 10 Cured Light Hides" },
    { from = 70,  to = 80,  spell = 3756,  crafts = 14, when = { a30 = "kits" },
      note = "Learn Journeyman first - no skill points above 75 until you do" },
    { from = 80,  to = 95,  spell = 3817,  crafts = 20, when = { medium = "hides" },
      note = "Keep all 20 for the Dark Leather Belts at 105" },
    { from = 80,  to = 95,  spell = 3763,  crafts = 19, when = { medium = "leather" } },
    { from = 95,  to = 105, spell = 3763,  crafts = 22,
      note = "Keep 20 for the Dark Leather Belts at 105" },
    { from = 105, to = 125, spell = 3766,  crafts = 20, when = { medium = "hides" } },
    { from = 105, to = 120, spell = 7135,  crafts = 16, when = { medium = "leather" } },
    { from = 120, to = 125, spell = 3764,  crafts = 5,  when = { medium = "leather" } },
    { from = 125, to = 130, spell = 20649, crafts = 8,  note = "Keep them - you need them later" },
    -- 130-175: Cured Heavy Hide path
    { from = 130, to = 143, spell = 3818,  crafts = 25, when = { expert = "hide" },
      note = "Keep them: 15 for the Barbaric Shoulders at 150, 10 for the Guardian Gloves at 165" },
    { from = 143, to = 150, spell = 3764,  crafts = 8,  when = { expert = "hide" },
      note = "Mystic or Forceful Heavy Armor Kits also work to 155, but cost more and don't vendor - only "
        .. "if they sell on the AH" },
    -- 130-175: without Heavy Hide
    { from = 130, to = 150, spell = 3764,  crafts = 21, when = { expert = "nohide" } },

    -- Expert (150-205)
    { from = 150, to = 165, spell = 7151,  crafts = 15, when = { expert = "hide" } },
    { from = 150, to = 165, spell = 7149,  crafts = 15, when = { expert = "nohide" },
      note = "Pattern from {H:Jandia, Freewind Post, Thousand Needles}{A:Lardan, Astranaar, Ashenvale}. "
        .. "Moss Agate from the AH" },
    { from = 165, to = 175, spell = 7156,  crafts = 10, when = { expert = "hide" },
      note = "Orange until 185 - with spare Cured Heavy Hides keep making these to 185 and skip the Barbaric Harness" },
    { from = 165, to = 175, spell = 6661,  crafts = 10, when = { expert = "nohide" } },
    { from = 175, to = 185, spell = 6661,  crafts = 10, when = { e175 = "harness" } },
    { from = 175, to = 185, spell = 10487, crafts = 10, when = { e175 = "kits" },
      note = "Orange until 195, but switch to the Nightscape Headbands at 185 - they vendor for more" },
    { from = 185, to = 205, spell = 10507, crafts = 22,
      note = "Mystic or Forceful Thick Armor Kits also work, but cost more and don't vendor - only if they sell on "
        .. "the AH. Forceful pattern: {H:Pawani, The Barrens}{A:Daniel Stitchsong, Redridge Mountains}, for "
        .. "Merchant's Favor. Mystic pattern: Molkar, Desolace, for Carved Centaur Totems, Honored with the "
        .. "Gelkis" },

    -- Artisan (205-300)
    { from = 205, to = 235, spell = 10548, crafts = 36,
      note = "Only the Artisan trainers teach this - not the Expert trainers in Thunder Bluff / Darnassus. "
        .. "Learn Artisan first - no skill points above 225 until you do" },
    -- Specialization quests (wow-professions.com's Dragonscale / Elemental / Tribal guides, Nov 2026)
    { kind = "guide", from = 225, to = 225,
      text = "Leatherworking specialization: at Leatherworking 225 and level 40 you can pick Dragonscale (mail "
        .. "gear), Elemental (elemental resistance and agility leather gear) or Tribal (intellect and agility "
        .. "leather gear, and the Devilsaur set). Optional. Pick one under the 225 specialization choice for its "
        .. "quest steps." },
    -- Dragonscale: Prerequisites, then the quest - crafting the two Tough Scorpid pieces or buying them
    { kind = "guide", from = 225, to = 225, when = { spec = "dragonscale", dragonscale = "craft" }, specPart = "prep",
      title = "Dragonscale Leatherworking: Prerequisites",
      text = "Get all of this before you go to the quest. Pattern: Tough Scorpid Breastplate drops from "
        .. "Wastewander Bandits and Pattern: Tough Scorpid Gloves from Wastewander Thieves, both in Tanaris - or "
        .. "buy them on the AH. Worn Dragonscale is on the AH.",
      spec = DRAGONSCALE_CRAFT },
    { kind = "guide", from = 225, to = 225, when = { spec = "dragonscale", dragonscale = "craft" }, specPart = "quests",
      title = "Become a Dragonscale Leatherworker", text = DRAGONSCALE_QUEST_TEXT, spec = DRAGONSCALE_CRAFT },
    { kind = "guide", from = 225, to = 225, when = { spec = "dragonscale", dragonscale = "buy" }, specPart = "prep",
      title = "Dragonscale Leatherworking: Prerequisites",
      text = "Buy all of this before you go to the quest.",
      spec = DRAGONSCALE_BUY },
    { kind = "guide", from = 225, to = 225, when = { spec = "dragonscale", dragonscale = "buy" }, specPart = "quests",
      title = "Become a Dragonscale Leatherworker", text = DRAGONSCALE_QUEST_TEXT, spec = DRAGONSCALE_BUY },
    -- Elemental: nothing to make - the four elementals, then the quest
    { kind = "guide", from = 225, to = 225, when = { spec = "elemental" }, specPart = "prep",
      title = "Elemental Leatherworking: Prerequisites",
      text = "Get all of this before you go to the quest. The elementals are on the AH.",
      spec = ELEMENTAL },
    { kind = "guide", from = 225, to = 225, when = { spec = "elemental" }, specPart = "quests",
      title = "Become an Elemental Leatherworker",
      text = "Elemental Leatherworking is from {A:Sarah Tanner at the Tanner Camp, Searing Gorge}{H:Brumn "
        .. "Winterhoof in Arathi Highlands, on the hill west of Boulder'gor}.",
      spec = ELEMENTAL },
    -- Tribal: a Prerequisites card (specPart = "prep"), then the quest card - each for crafting the
    -- quest items or buying them
    { kind = "guide", from = 225, to = 225, when = { spec = "tribal", tribal = "craft" }, specPart = "prep",
      title = "Tribal Leatherworking: Prerequisites",
      text = "Get all of this before you start the quests. The quests teach the Wild Leather Vest and Helmet "
        .. "patterns themselves.",
      spec = TRIBAL_CRAFT },
    { kind = "guide", from = 225, to = 225, when = { spec = "tribal", tribal = "craft" }, specPart = "quests",
      title = "Become a Tribal Leatherworker", text = TRIBAL_QUEST_TEXT, spec = TRIBAL_CRAFT },
    { kind = "guide", from = 225, to = 225, when = { spec = "tribal", tribal = "buy" }, specPart = "prep",
      title = "Tribal Leatherworking: Prerequisites",
      text = "Buy all of this before you start the quests.",
      spec = TRIBAL_BUY },
    { kind = "guide", from = 225, to = 225, when = { spec = "tribal", tribal = "buy" }, specPart = "quests",
      title = "Become a Tribal Leatherworker", text = TRIBAL_QUEST_TEXT, spec = TRIBAL_BUY },
    { kind = "guide", from = 225, to = 235,
      text = "Working Overtime Legacy Perk: the craft counts are for characters without it. With it, yellow "
        .. "and green steps need fewer crafts - buy their materials in smaller batches and stop at the next step." },
    { from = 235, to = 265, spell = 1255048, crafts = 36, when = { a235 = "shoes" },
      note = "Pattern: Blue Suede Shoes from the AH - worth it under 13 gold and if it's cheaper than the Tooled "
        .. "Leather Boots one. The shoes vendor for much more than the gauntlets" },
    { from = 235, to = 240, spell = 19049, crafts = 5, when = { a235 = "boots" },
      note = "Pattern from {H:Werg Thickblade, Tirisfal Glades}{A:Leonard Porter, Western Plaguelands}" },
    { from = 240, to = 265, spell = 1255042, crafts = 27, when = { a235 = "boots" },
      note = "Pattern: Tooled Leather Boots from the AH - worth it under 13 gold and if it's cheaper than the Blue "
        .. "Suede Shoes one. The boots vendor for much more than the gauntlets" },
    { from = 235, to = 265, spell = 19049, crafts = 36, when = { a235 = "gauntlets" },
      note = "Pattern from {H:Werg Thickblade, Tirisfal Glades}{A:Leonard Porter, Western Plaguelands}" },
    -- 265-300: Pattern: Runic Leather Headband from Jase Farlane, Light's Hope Chapel, for every option but
    -- the Chimeric Vest and Tooled Leather Crown; the others are AH patterns
    { from = 265, to = 300, spell = 19082, crafts = 49, when = { a265 = "headband" },
      note = "Pattern from Jase Farlane, Light's Hope Chapel, Eastern Plaguelands. Yellow from 285, green "
        .. "from 295 - you might need a few more" },
    { from = 265, to = 300, spell = 19081, crafts = 49, when = { a265 = "chimeric" },
      note = "Tribal Leatherworkers only. Worth it if Chimera Leather is cheaper than Rugged Leather - "
        .. "short of 490, make Tooled Leather Crowns or Runic Leather Headbands for the rest. You might need a few "
        .. "more" },
    { from = 265, to = 300, spell = 1255025, crafts = 49, when = { a265 = "crown" },
      note = "Pattern from the AH - worth it under the price of 300 Runecloth. You might need a few more" },
    { from = 265, to = 270, spell = 19082, crafts = 5,  when = { a265 = "tooled" },
      note = "Pattern from Jase Farlane, Light's Hope Chapel, Eastern Plaguelands" },
    { from = 270, to = 300, spell = 1255022, crafts = 36, when = { a265 = "tooled" },
      note = "Pattern from the AH - worth it under the price of 230 Rugged Leather" },
    { from = 265, to = 275, spell = 19082, crafts = 10, when = { a265 = "bracers" },
      note = "Pattern from Jase Farlane, Light's Hope Chapel, Eastern Plaguelands" },
    { from = 275, to = 300, spell = 1255019, crafts = 27, when = { a265 = "bracers" },
      note = "Pattern from the AH - worth it under the price of 280 Rugged Leather" },
    { from = 265, to = 280, spell = 19082, crafts = 15, when = { a265 = "hat" },
      note = "Pattern from Jase Farlane, Light's Hope Chapel, Eastern Plaguelands" },
    { from = 280, to = 300, spell = 1255017, crafts = 20, when = { a265 = "hat" },
      note = "Pattern from the AH - worth it under the price of 230 Rugged Leather. Needs a Sewing Machine "
        .. "placed by someone with Leatherworking 300 - you can't place one yourself before 300" },
  },
})
