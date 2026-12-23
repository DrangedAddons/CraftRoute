-- Leveling route transcribed from wow-professions.com's WoW Forever Tailoring guide
-- (https://www.wow-professions.com/forever/tailoring-leveling-guide, as of 23 Dec 2026).
-- Counts are for characters without the Working Overtime Legacy Perk (the guide's amounts).
-- 270-300 depends on which world drop pattern you can get, so that's a choice between the two.
-- The guide's Loom recipes (Cenarion Circle, 285-300) aren't modelled: they need a Loom someone
-- else placed, and the guide has nothing for 280-285 on that path.
-- Bolts are Tailoring recipes, so any bolts you're short of are added as extra crafts.
-- {H:...} / {A:...} text is only shown to Horde / Alliance.
local _, CR = ...

CR.RegisterRoute("Tailoring", {
  source = "wow-professions.com (Forever)",
  routeEnd = 300,
  maxSkill = 300,

  tiers = {
    { name = "Apprentice", cap = 75,  skill = 0,   level = 0 },
    { name = "Journeyman", cap = 150, skill = 50,  level = 10,
      where = "{H:Magar (Orgrimmar), Rhiannon Davis (Undercity), Tepa (Thunder Bluff)}"
        .. "{A:Sellandus (Stormwind), Jormund Stonebrow (Ironforge), Me'lynn (Darnassus)} or Othesia Evengale / "
        .. "Taleen Shimmerthread (Zephras Isle) (5 silver)" },
    { name = "Expert",     cap = 225, skill = 125, level = 20,
      where = "{H:Josef Gregorian, Undercity}{A:Georgio Bolero, Stormwind City} (50 silver)" },
    { name = "Artisan",    cap = 300, skill = 200, level = 35,
      where = "{H:Daryl Stack, Tarren Mill, Hillsbrad Foothills}{A:Timothy Worthington, Theramore Isle, "
        .. "Dustwallow Marsh} (5 gold)" },
  },

  commonMats = {
    [2589] = true, [2592] = true, [4306] = true, [4338] = true, [14047] = true, [14256] = true,  -- cloth
    [2996] = true, [2997] = true, [4305] = true, [4339] = true, [14048] = true,                -- bolts
    [2320] = true, [2321] = true, [4291] = true, [8343] = true, [14341] = true,                -- thread
    [2324] = true, [2604] = true, [2605] = true, [4340] = true, [4341] = true, [4342] = true,  -- dyes
    [6260] = true, [6261] = true, [10290] = true, [2325] = true,
  },

  choices = {
    { key = "e150", label = "150-171", options = {
      { key = "vest", label = "Crimson Silk Vest" },
      { key = "cloak", label = "Azure Silk Cloak (vendor pattern, Arathi / Alterac)" },
    }},
    { key = "e215", label = "215-225", options = {
      { key = "bags", label = "Red Mageweave Bags" },
      { key = "belt", label = "Runecloth Belts" },
    }},
    { key = "a240", label = "240-250", options = {
      { key = "gloves", label = "Runecloth Gloves" },
      { key = "cloak", label = "Brightcloth Cloak (AH pattern)" },
    }},
    { key = "a250", label = "250-270", options = {
      { key = "headband", label = "Runecloth Headband (AH pattern, usually cheapest)" },
      { key = "cuffs", label = "Runecloth Cuffs (Mount Hyjal pattern)" },
      { key = "shoulders", label = "Runecloth Gloves, then Runecloth Shoulders (costs more)" },
    }},
    -- (still "a280": it was 280-300 before the guide moved it, and saved picks use the key)
    { key = "a280", label = "270-300", options = {
      { key = "shoulders", label = "Runecloth Shoulders (world drop pattern)" },
      { key = "turban", label = "Wizardweave Turban (rare world drop pattern)" },
    }},
  },

  steps = {
    -- Apprentice (1-55)
    { from = 1,   to = 30,  spell = 2963,  crafts = 30, note = "Keep the bolts for the belts" },
    { from = 30,  to = 55,  spell = 8776,  crafts = 28,
      note = "Coarse Thread from the Tailoring Supply vendor{H: - near the Tirisfal Glades trainer, Abigail Shiel "
        .. "in Brill}" },

    -- Journeyman (55-140)
    { from = 55,  to = 80,  spell = 2964,  crafts = 37,
      note = "Learn Journeyman first - no skill points above 75 until you do. Keep the bolts" },
    { from = 80,  to = 95,  spell = 2402,  crafts = 22,
      note = "If the bolts already took you past 80, make capes until 95" },
    { from = 95,  to = 100, spell = 3848,  crafts = 5 },
    { from = 100, to = 120, spell = 3839,  crafts = 55, note = "Keep the bolts - you need 203 by 185" },
    { from = 120, to = 125, spell = 8760,  crafts = 5 },
    { from = 125, to = 140, spell = 3813,  crafts = 15 },

    -- Expert (140-200)
    { from = 140, to = 150, spell = 3865,  crafts = 23,
      note = "Only the Expert trainers teach this. Keep the bolts - you need 144 by 225" },
    { from = 150, to = 171, spell = 8791,  crafts = 21, when = { e150 = "vest" },
      note = "Learn Expert first - they teach every recipe up to 200" },
    { from = 150, to = 171, spell = 8786,  crafts = 26, when = { e150 = "cloak" },
      note = "A bit cheaper, but the pattern is from {H:Jun'ha in Hammerfall, Arathi Highlands}{A:Norvin "
        .. "Alderman in Dalaran, Alterac Mountains} - binds when picked up. Learn Expert first" },
    { from = 171, to = 185, spell = 8799,  crafts = 16 },
    { from = 185, to = 200, spell = 12049, crafts = 22, note = "Yellow the whole way - you might need a few more. Cheaper in the end than Black Mageweave "
        .. "Gloves: cheaper thread, and they vendor for more" },

    -- Artisan (200-300)
    { from = 200, to = 205, spell = 12074, crafts = 5,
      note = "Only the Artisan trainers teach this - not the Expert trainers in Undercity / Stormwind"
        .. "{A:. You can't buy Rune Thread in Theramore - bring it}" },
    { from = 205, to = 215, spell = 18401, crafts = 23, note = "Keep the bolts - you need 200 by 270" },
    { from = 215, to = 225, spell = 12079, crafts = 17, when = { e215 = "bags" },
      note = "Yellow the whole way - if you don't reach 225, go on with the Runecloth Belts" },
    { from = 215, to = 225, spell = 18402, crafts = 10, when = { e215 = "belt" } },
    { kind = "guide", from = 225, to = 240,
      text = "Working Overtime Legacy Perk: the craft counts are for characters without it. With it, yellow "
        .. "and green steps need fewer crafts - buy their materials in smaller batches and stop at the next step." },
    { from = 225, to = 240, spell = 18402, crafts = 24,
      note = "Learn Artisan first - no skill points above 225 until you do" },
    { kind = "guide", optional = true, from = 230, to = 240, recipes = { 18560 }, title = "Learn Mooncloth",
      text = "At 230 you can learn Mooncloth: a 4 day cooldown, and many high level recipes need it, so start "
        .. "it early. Pattern: Mooncloth is sold by Qia in Winterspring, who also sells the Runecloth Gloves "
        .. "pattern. You make Mooncloth at a Moonwell." },
    { from = 240, to = 250, spell = 18417, crafts = 11, when = { a240 = "gloves" },
      note = "Pattern from Qia, Winterspring - binds when picked up" },
    { from = 240, to = 250, spell = 18420, crafts = 11, when = { a240 = "cloak" },
      note = "Pattern: Brightcloth Cloak from the AH, if it's cheap" },
    { from = 250, to = 270, spell = 18444, crafts = 21, when = { a250 = "headband" },
      note = "Usually the cheapest. Pattern: Runecloth Headband from the AH - don't pay more than 10 gold" },
    { from = 250, to = 270, spell = 1257487, crafts = 21, when = { a250 = "cuffs" },
      note = "Pattern from Pexmit, Mount Hyjal, for 10 gold (hard to find, binds when picked up){H:, or the "
        .. "reward for Threading a Solution from Kal'tinzan in Elderwild, Mount Hyjal - level 54, Tailoring 230, "
        .. "6 Bolt of Runecloth, after Final Death and Blight No More}" },
    { from = 250, to = 260, spell = 18417, crafts = 19, when = { a250 = "shoulders" },
      note = "Pattern from Qia, Winterspring - binds when picked up" },
    { from = 260, to = 270, spell = 18449, crafts = 10, when = { a250 = "shoulders" },
      note = "Pattern: Runecloth Shoulders from the AH (world drop)" },
    { from = 270, to = 300, spell = 18449, crafts = 68, when = { a280 = "shoulders" },
      note = "World drop pattern, on the AH. Green at the end, so you might need more. Headbands and Cuffs turn "
        .. "grey sooner and end up costing more here" },
    { from = 270, to = 300, spell = 18450, crafts = 68, when = { a280 = "turban" },
      note = "Rare world drop pattern - grab it if you see it on the AH. Green at the end, so you might need more" },
  },
})
