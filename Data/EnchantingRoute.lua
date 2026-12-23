-- Leveling route transcribed from wow-professions.com's WoW Forever Enchanting guide
-- (https://www.wow-professions.com/forever/enchanting-leveling-guide, live data, as of 23 Dec 2026).
-- Counts are for characters without the Working Overtime Legacy Perk (the guide's amounts).
-- {H:...} / {A:...} text is only shown to Horde / Alliance.
local _, CR = ...

local MINOR_MANA_OIL_SELLERS = "{H:Kithas (Orgrimmar), Nata Dawnstrider (Thunder Bluff) or Thaddeus Webb "
  .. "(Undercity)}{A:Vaean (Darnassus), Tilli Thistlefuzz (Ironforge) or Jessara Cordell (Stormwind)}"

CR.RegisterRoute("Enchanting", {
  source = "wow-professions.com (Forever)",
  routeEnd = 300,
  maxSkill = 300,
  -- the only trainer for recipes above what the Expert trainers teach (225)
  artisanTrainer = "Annora in Uldaman (back entrance)",

  tiers = {
    { name = "Apprentice", cap = 75,  skill = 0,   level = 0 },
    { name = "Journeyman", cap = 150, skill = 50,  level = 10,
      where = "{H:Godan (Orgrimmar), Lavinia Crowe (Undercity) or Teg Dawnstrider (Thunder Bluff)}"
        .. "{A:Lucan Cordell (Stormwind), Gimble Thistlefuzz (Ironforge) or Taladan (Darnassus)} (5 silver)" },
    { name = "Expert",     cap = 225, skill = 125, level = 20,
      where = "{H:Hgarth, on the hill above Sun Rock Retreat, Stonetalon Mountains}{A:Kitta Firewind, top of the "
        .. "Tower of Azora, Elwynn Forest}, Vanessa Sellers (Dalaran) or Melanie Sable (Riverglades) (50 silver)" },
    { name = "Artisan",    cap = 300, skill = 200, level = 35,
      text = "Learn Artisan Enchanting (level 35, skill 200) from Annora in Uldaman (back entrance - you can't solo "
        .. "it at 35, bring a group or a level 60). She only spawns once every mob in her area is dead. Learn every "
        .. "recipe she teaches - the 230+ ones aren't taught anywhere else, about 12 gold in all - and bring enough "
        .. "mats for 250 (about 50 Vision Dust)." },
  },

  commonMats = {
    [10940] = true, [10938] = true, [10939] = true, [11083] = true, [11082] = true, [11084] = true,
    [11137] = true, [11134] = true, [11135] = true, [11176] = true, [11174] = true, [16204] = true,
    [247786] = true, [6217] = true,
  },

  choices = {
    { key = "e20", label = "21-70", options = {
      { key = "dust", label = "Chest - Inferior Stamina (Strange Dust)" },
      { key = "essence", label = "Minor Deflect (Lesser Magic Essence)" },
    }},
    { key = "e70", label = "70-150", options = {
      { key = "dust", label = "Strange Dust path" },
      { key = "essence", label = "Lesser Magic Essence path" },
    }},
    { key = "e125", label = "125-150", options = {
      { key = "intellect", label = "2H Weapon - Lesser Intellect (vendor formula)" },
      { key = "boots", label = "Boots - Minor Stamina (no formula, Strange Dust)" },
    }},
    { key = "e130", label = "130-150", options = {
      { key = "boots", label = "Boots - Minor Stamina (Strange Dust)" },
      { key = "bracer", label = "Bracer - Lesser Stamina (if 20 Soul Dust cost less than 80 Strange Dust)" },
    }},
    { key = "e165", label = "165-200", options = {
      { key = "boots", label = "Boots - Lesser Agility all the way (Soul Dust)" },
      { key = "bracer", label = "Bracer - Strength from 185 (if 2 Vision Dust cost less than 3 Soul Dust)" },
    }},
    { key = "e250", label = "250-270", options = {
      { key = "oil", label = "Lesser Mana Oil (Purple Lotus)" },
      { key = "bracer", label = "Bracer - Greater Strength (no Purple Lotus)" },
    }},
    { key = "e275", label = "275-295", options = {
      { key = "wizard", label = "Wizard Oil (Illusion Dust)" },
      { key = "shield", label = "Shield - Greater Stamina (if Illusion Dust is expensive)" },
    }},
    { key = "e295", label = "295-299", options = {
      { key = "shield", label = "Shield - Greater Stamina" },
      { key = "wizard", label = "Wizard Oil (if it sells well)" },
    }},
    { key = "e299", label = "299-300", options = {
      { key = "rod", label = "Runed Arcanite Rod" },
      { key = "shield", label = "One more Shield - Greater Stamina (make the rod later)" },
    }},
  },

  steps = {
    { kind = "guide", from = 1, to = 2, has = { { 6217, 1 }, { 247786, 1 } }, nearTrainer = { "Enchanting" },
      text = "Buy the Motes of Magic from the Enchanting Supply vendor next to your trainer, not the AH. In the "
        .. "starting zones only the trainers on Zephras Isle and in Brill (Tirisfal Glades) sell them - elsewhere "
        .. "use the capital city trainer. A trade vendor in the starting zone sells the Copper Rod too." },
    { from = 1,   to = 2,   spell = 7421,  crafts = 1 },
    { from = 2,   to = 21,  spell = 7418,  crafts = 19,
      note = "Disenchanting gives skill points too (every time until 20, less often until 60) - disenchant what "
        .. "you have first and you need fewer" },
    { from = 21,  to = 70,  spell = 7428,  crafts = 49, when = { e20 = "essence" },
      note = "A Greater Magic Essence splits into 3 Lesser (right-click it)" },
    { from = 21,  to = 70,  spell = 7420,  crafts = 49, when = { e20 = "dust" } },

    -- 70-150: Lesser Magic Essence path
    { from = 70,  to = 109, spell = 7426,  crafts = 49, when = { e70 = "essence" },
      note = "Learn Journeyman first - no skill points above 75 until you do" },
    { from = 109, to = 110, spell = 7795,  crafts = 1,  when = { e70 = "essence" },
      note = "Silver Rod is made by Blacksmiths (the Golden, Truesilver and Arcanite rods too) - buy it on the AH" },
    { from = 110, to = 125, spell = 14807, crafts = 23, when = { e70 = "essence" } },
    { from = 125, to = 150, spell = 7793,  crafts = 37, when = { e70 = "essence", e125 = "intellect" },
      note = "Formula from {H:Kithas (Orgrimmar), Nata Dawnstrider (Thunder Bluff) or Leo Sarn (Silverpine)}"
        .. "{A:Tilli Thistlefuzz (Ironforge)} - buy Formula: Minor Mana Oil and Formula: Lesser Wizard Oil there too, "
        .. "for 150 and 200" },
    { from = 125, to = 150, spell = 7863,  crafts = 25, when = { e70 = "essence", e125 = "boots" } },
    -- 70-150: Strange Dust path
    { from = 70,  to = 85,  spell = 7420,  crafts = 21, when = { e70 = "dust" },
      note = "Learn Journeyman first - no skill points above 75 until you do" },
    { from = 85,  to = 100, spell = 7457,  crafts = 15, when = { e70 = "dust" } },
    { from = 100, to = 109, spell = 7771,  crafts = 9,  when = { e70 = "dust" } },
    { from = 109, to = 110, spell = 7795,  crafts = 1,  when = { e70 = "dust" },
      note = "Silver Rod is made by Blacksmiths (the Golden, Truesilver and Arcanite rods too) - buy it on the AH" },
    { from = 110, to = 130, spell = 7771,  crafts = 29, when = { e70 = "dust" },
      note = "Yellow the whole way - if you don't reach 130, start the next step's boots" },
    { from = 130, to = 150, spell = 7863,  crafts = 20, when = { e70 = "dust", e130 = "boots" } },
    { from = 130, to = 150, spell = 13501, crafts = 20, when = { e70 = "dust", e130 = "bracer" } },

    -- Expert
    { kind = "guide", from = 150, to = 151, recipes = { 25125 }, has = { { 20753, 1 } },
      title = "Buy the oil formulas",
      text = "Before you go to the Expert trainer, buy Formula: Minor Mana Oil and Formula: Lesser Wizard Oil from "
        .. "the Enchanting Supplies vendor next to your capital city trainer - you need them at 151 and 200. Make "
        .. "sure you're at 150 before you leave; if not, make a few more of the last recipe first." },
    { from = 150, to = 151, spell = 13628, crafts = 1 },
    { from = 151, to = 165, spell = 25125, crafts = 16,
      note = "The oils don't stack - make bag space. Formula from " .. MINOR_MANA_OIL_SELLERS .. " (or have an alt "
        .. "mail it). Maple Seed and Leaded Vial near the Expert trainers: {H:Jeeda and Kulwia, Sun Rock Retreat}"
        .. "{A:Dawn Brightstar, Tower of Azora}, or Hagatha Moorehead and Jack Findle in Dalaran" },
    { from = 165, to = 200, spell = 13637, crafts = 44, when = { e165 = "boots" },
      note = "Taught by the Expert trainers, not the Journeyman ones. Yellow from 180 - you might need a few more" },
    { from = 165, to = 185, spell = 13637, when = { e165 = "bracer" },
      note = "Taught by the Expert trainers, not the Journeyman ones" },
    { from = 185, to = 200, spell = 13661, crafts = 15, when = { e165 = "bracer" } },
    { from = 200, to = 201, spell = 13702, crafts = 1 },
    { from = 201, to = 220, spell = 25126, crafts = 25,
      note = "Formula from " .. MINOR_MANA_OIL_SELLERS .. ". Stranglethorn Seed and Leaded Vial from the same "
        .. "vendors as the Maple Seed at 151" },
    { from = 220, to = 225, spell = 13746, crafts = 5 },

    -- Artisan
    { from = 225, to = 250, spell = 13815, crafts = 37, note = "Yellow from 230 - you might need a few more" },
    { from = 250, to = 270, spell = 25127, crafts = 26, when = { e250 = "oil" },
      note = "Formula from Kania (Silithus inn, upstairs) - buy Formula: Wizard Oil there too, for 275. Crystal "
        .. "Vial from Mishta (Silithus) or any Alchemy Supply vendor" },
    { from = 250, to = 270, spell = 13939, crafts = 23, when = { e250 = "bracer" }, note = "Taught by Annora" },
    { from = 270, to = 275, spell = 20017, crafts = 5,
      note = "Formula (bind on pickup - buy it on this character) from {H:Daniel Bartlett, Undercity}"
        .. "{A:Mythrin'dir, Darnassus}. You make these again at 295" },
    { from = 275, to = 295, spell = 25128, crafts = 26, when = { e275 = "wizard" },
      note = "Formula from Kania, Silithus. From 290 you can make the Runed Arcanite Rod (299-300)" },
    { from = 275, to = 295, spell = 20017, crafts = 23, when = { e275 = "shield" } },
    { from = 295, to = 299, spell = 20017, crafts = 8,  when = { e295 = "shield" } },
    { from = 295, to = 299, spell = 25128, crafts = 15, when = { e295 = "wizard" },
      note = "Formula from Kania, Silithus" },
    { from = 299, to = 300, spell = 20051, crafts = 1,  when = { e299 = "rod" },
      note = "Formula (bind on pickup) from Lorelae Wintersong, Nighthaven, Moonglade. You need the rod for some "
        .. "290+ recipes and most 300 ones (Crusader)" },
    { from = 299, to = 300, spell = 20017, crafts = 1,  when = { e299 = "shield" },
      note = "Make the Runed Arcanite Rod later, when you need it" },
  },
})
