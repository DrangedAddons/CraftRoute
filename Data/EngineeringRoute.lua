-- Leveling route transcribed from wow-professions.com's WoW Forever Engineering guide
-- (https://www.wow-professions.com/forever/engineering-leveling-guide, live data, as of 12 Dec 2026).
-- Craft counts are the guide's, for players without the Working Overtime Legacy Perk.
-- Powders, bolts, tubes and frames are Engineering recipes, so shortfalls become extra crafts.
-- {H:...} / {A:...} text is only shown to Horde / Alliance.
local _, CR = ...

local HAMMER = 5956

-- Gnomish / Goblin (quest IDs from the vanilla database, the same in Forever; Nov 2026). The first
-- quest has an ID per quest giver. The Pledge of Secrecy: right-click the pledge to sign it.
local ENG_GIVERS = "{A:Springspindle Fizzlegear|Lilliam Sparkspindle|Tinkerwiz}{H:Tinkerwiz|Graham Van Talen}"
local GNOMISH_TEXT = "Gnome Engineering is from {A:Springspindle Fizzlegear in Ironforge, Lilliam Sparkspindle in "
  .. "Stormwind or Tinkerwiz in Ratchet; hand it in to Tinkmaster Overspark in Tinker Town, Ironforge}{H:Tinkerwiz "
  .. "in Ratchet or Graham Van Talen in Undercity; take the boat from Ratchet to Booty Bay and hand it in to "
  .. "Oglethorpe Obnoticus}. He gives The Pledge of Secrecy and Show Your Work."
  .. "\n\nYou get the Ultrasafe Transporter - Gadgetzan (Gnomish only), and can make the Gnomish Death Ray "
  .. "and Gnomish Battle Chicken (bind on pickup)."
  .. "\n\nSwitching from Goblin? Read Soothsaying for Dummies at Steamwheedle Port, Tanaris first."
local GOBLIN_TEXT = "Goblin Engineering is from {A:Springspindle Fizzlegear in Ironforge, Lilliam Sparkspindle in "
  .. "Stormwind or Tinkerwiz in Ratchet}{H:Tinkerwiz in Ratchet or Graham Van Talen in Undercity}. Hand it in to "
  .. "Nixx Sprocketspring in Gadgetzan, Tanaris: he gives The Pledge of Secrecy and Show Your Work."
  .. "\n\nYou get the Dimensional Ripper - Everlook (Goblin only), and can make Goblin Sapper Charges and "
  .. "Goblin Rocket Boots."
  .. "\n\nSwitching from Gnomish? Read Soothsaying for Dummies at Steamwheedle Port, Tanaris first."
local function GnomishSpec(path)
  return { spell = 20219, name = "Gnomish Engineer", level = 30, skill = 200, card = 10790, final = "Show Your Work",
    finalNpc = "{A:Tinkmaster Overspark}{H:Oglethorpe Obnoticus}", path = path,
    giver = "{A:Tinkmaster Overspark}{H:Oglethorpe Obnoticus}",
    -- Mithril Tube, Accurate Scope (schematic), Bronze Tube, Gyromatic Micro-Adjustor, Advanced Target
    -- Dummy and its parts: Iron Strut, Bronze Framework, Gyrochronatom, Gold Power Core
    patterns = { 12589, 3979, 3938, 12590, 3965, 3958, 3953, 3961, 12584 },
    patternItems = { [3979] = 13310 },
    patternNpcs = { [3979] = "Mazk Snipeshot" },
    tools = { 10498 },   -- Gyromatic Micro-Adjustor (the Accurate Scope needs it)
    chain = {
      { quest = "Gnome Engineering", ids = { A = { 3630, 3632, 3634 }, H = { 3635, 3637 } }, npc = ENG_GIVERS,
        note = "{A:Take the manual to Tinkmaster Overspark in Tinker Town, Ironforge}"
          .. "{H:Take the manual to Oglethorpe Obnoticus in Booty Bay}" },
      { quest = "The Pledge of Secrecy", ids = { A = 3640, H = 3642 },
        note = "Right-click the pledge in your bags to sign it, then hand it in" },
      { final = true, ids = { A = 3641, H = 3643 }, items = { { 10559, 6 }, { 4407, 1 }, { 4392, 2 } } },
    } }
end
local GNOMISH_CRAFT, GNOMISH_BUY = GnomishSpec("craft"), GnomishSpec("buy")
local function GoblinSpec(path)
  return { spell = 20222, name = "Goblin Engineer", level = 30, skill = 200, card = 10791, final = "Show Your Work",
    finalNpc = "Nixx Sprocketspring", path = path, giver = "Nixx Sprocketspring",
    -- Big Iron Bomb, Solid Dynamite, Explosive Sheep and their parts: Heavy Blasting Powder, Silver
    -- Contact, Solid Blasting Powder, Whirring Bronze Gizmo, Bronze Framework
    patterns = { 3967, 12586, 3955, 3945, 3973, 12585, 3942, 3953 },
    chain = {
      { quest = "Goblin Engineering", ids = { A = { 3629, 4181, 3633 }, H = { 3526, 3633 } }, npc = ENG_GIVERS,
        note = "Take the manual to Nixx Sprocketspring in Gadgetzan, Tanaris" },
      { quest = "The Pledge of Secrecy", ids = { A = 3638, H = 3638 },
        note = "Right-click the pledge in your bags to sign it, then hand it in" },
      { final = true, ids = { A = 3639, H = 3639 }, items = { { 4394, 20 }, { 10507, 20 }, { 4384, 5 } } },
    } }
end
local GOBLIN_CRAFT, GOBLIN_BUY = GoblinSpec("craft"), GoblinSpec("buy")

CR.RegisterRoute("Engineering", {
  -- Change Specialisation, at the end once you have one (wow-professions.com's Gnomish vs Goblin guide)
  specChange = { at = 300,
    text = "To switch, unlearn Engineering in the Skills tab of your character window - you lose every "
      .. "recipe and all your skill. Level it back to 200, then read Soothsaying for Dummies in a hut at "
      .. "Steamwheedle Port, Tanaris. Then do the other specialization's quest (pick it below)." },
  source = "wow-professions.com (Forever, 12 Dec 2026)",
  routeEnd = 300,
  maxSkill = 300,

  tiers = {
    { name = "Apprentice", cap = 75,  skill = 0,   level = 0 },
    { name = "Journeyman", cap = 150, skill = 50,  level = 10,
      where = "{H:Nogg (Orgrimmar) or Franklin Lloyd (Undercity)}{A:Lilliam Sparkspindle (Stormwind), Trixie "
        .. "Quikswitch (Ironforge) or Finbus Geargrind (Duskwood)} (5 silver)" },
    { name = "Expert",     cap = 225, skill = 125, level = 20,
      where = "{H:Roxxik, Orgrimmar}{A:Springspindle Fizzlegear, Ironforge} (50 silver)" },
    { name = "Artisan",    cap = 300, skill = 200, level = 35,
      where = "Buzzek Bracketswing, outside the inn near the mailbox in Gadgetzan, or Kaylaena Springwhisper in "
        .. "Mount Hyjal (5 gold) - they also teach the 200+ recipes, so go at 200" },
  },

  commonMats = {
    [2835] = true, [2836] = true, [2838] = true, [7912] = true, [12365] = true,
    [2840] = true, [2841] = true, [3575] = true, [3859] = true, [3860] = true, [12359] = true, [2842] = true,
    [2589] = true, [2592] = true, [4306] = true, [4338] = true, [14047] = true,
    [2880] = true, [2318] = true, [2319] = true, [1206] = true, [3577] = true,
  },

  choices = {
    { key = "a260", label = "260-280", options = {
      { key = "widget", label = "Thorium Widget" },
      { key = "grenade", label = "Thorium Widget + Thorium Grenade (PvP ruleset)" },
    }},
    { key = "a285", label = "285-300", options = {
      { key = "shells", label = "Thorium Shells (AH schematic)" },
      { key = "tube", label = "Thorium Tube (if you can't get the Shells schematic)" },
    }},
    { key = "spec", label = "200 specialization", options = {
      { key = "none", label = "Not now" },
      { key = "gnomish", label = "Gnomish Engineering" },
      { key = "goblin", label = "Goblin Engineering" },
    }},
    { key = "gnomish", label = "Gnomish quest items", options = {
      { key = "craft", label = "Craft them (get the schematics, buy the materials)" },
      { key = "buy", label = "Buy the finished items on the AH" },
    }},
    { key = "goblin", label = "Goblin quest items", options = {
      { key = "craft", label = "Craft them (buy the materials)" },
      { key = "buy", label = "Buy the finished items on the AH" },
    }},
  },

  steps = {
    { kind = "guide", from = 1, to = 35, items = { { HAMMER, 1 } }, nearTrainer = { "Engineering", "Blacksmithing" },
      text = "Buy a Blacksmith Hammer - most recipes need it. It's usually sold by a Blacksmithing or Engineering "
        .. "Supply vendor near your trainer{A:; in Dun Morogh buy it from Thrawn Boltar in Kharanos}; on Zephras "
        .. "Isle buy it from Aedi Thriceforged in Shen'dar Village. In the capitals (the Blacksmithing guide's list): "
        .. "{H:Sumi (Orgrimmar), Samuel Van Brunt (Undercity), Taur Stonehoof (Thunder Bluff)}"
        .. "{A:Kaita Deepforge (Stormwind City), Thurgrum Deepforge (Ironforge)}."
        .. "\n\nThe amounts are for players without the Working Overtime Legacy Perk. With it you need fewer "
        .. "crafts in the yellow and green steps, so past 150 buy materials in smaller batches." },
    { from = 1,   to = 35,  spell = 3918,  crafts = 56, note = "Keep all of them for the bombs" },
    { from = 35,  to = 55,  spell = 3922,  crafts = 28, note = "Keep all 28 for the bombs too" },
    { from = 55,  to = 56,  spell = 7430,  crafts = 1,  note = "Keep the spanner - recipes need it" },
    { from = 56,  to = 75,  spell = 3923,  crafts = 28,
      note = "Haven't learned Journeyman yet? Don't AFK craft - you might reach 75 before you make all of them" },
    { from = 75,  to = 93,  spell = 3929,  crafts = 27 },
    { from = 93,  to = 97,  spell = 3931,  crafts = 9 },
    { from = 97,  to = 105, spell = 3973,  crafts = 10, note = "One craft makes 5 - keep 49 for the bombs at 145" },
    { from = 105, to = 125, spell = 3938,  crafts = 27,
      note = "Make these until 125. Weak Flux from the Engineering Supply vendor near your trainer" },
    { from = 125, to = 145, spell = 3945,  crafts = 98,
      note = "Grey at 145, but you need all 98 for the bombs. Only going to 150 for the Legacy points? Make 36, "
        .. "then 12 Big Bronze Bombs" },
    { from = 145, to = 150, spell = 3950,  crafts = 7 },
    { from = 150, to = 170, spell = 3950,  crafts = 42, note = "Learn Expert Engineering before you start these" },
    { from = 170, to = 172, spell = 12584, crafts = 3,
      note = "Learn 170-200 from the Expert trainer. You get 9 cores - keep them, you might need them later" },
    { from = 172, to = 175, spell = 3961,  crafts = 5,  note = "Skip these if you're already at 175" },
    { from = 175, to = 193, spell = 12585, crafts = 69, note = "Keep all of them for later" },
    { from = 193, to = 194, spell = 12590, crafts = 1,  note = "Keep it - recipes need it" },
    { from = 194, to = 195, spell = 3961,  crafts = 4,  note = "Skip these if you're already at 195" },
    { from = 195, to = 200, spell = 12589, crafts = 6,  note = "Keep all 6 if you might pick Gnomish Engineering" },

    -- Artisan
    -- Specialization quests (wow-professions.com's Gnomish vs Goblin Engineering guide, Nov 2026)
    { kind = "guide", from = 200, to = 200,
      text = "Engineering specialization: at Engineering 200 and level 30 you can pick Gnomish or Goblin "
        .. "Engineering with a short quest chain. Optional - you don't need one to level. Most items one makes "
        .. "can be used by either, so the choice mostly comes down to the teleporter and a few bind on pickup "
        .. "trinkets. Pick one under the 200 specialization choice for its quest steps. Switching later: see "
        .. "Change Specialisation at the end of the route." },
    -- Gnomish / Goblin: a Prerequisites card, then the quest card - crafting the items or buying them
    { kind = "guide", from = 200, to = 200, when = { spec = "gnomish", gnomish = "craft" }, specPart = "prep",
      title = "Gnomish Engineering: Prerequisites",
      text = "Get all of this before you start the quests. Schematic: Accurate Scope is sold by Mazk Snipeshot "
        .. "in the Old Port Authority, Booty Bay. The Accurate Scope also needs a Gyromatic Micro-Adjustor (a "
        .. "tool - it isn't used up) and your Arclight Spanner.",
      spec = GNOMISH_CRAFT },
    { kind = "guide", from = 200, to = 200, when = { spec = "gnomish", gnomish = "craft" }, specPart = "quests",
      title = "Become a Gnomish Engineer", text = GNOMISH_TEXT, spec = GNOMISH_CRAFT },
    { kind = "guide", from = 200, to = 200, when = { spec = "gnomish", gnomish = "buy" }, specPart = "prep",
      title = "Gnomish Engineering: Prerequisites",
      text = "Buy all of this before you start the quests.",
      spec = GNOMISH_BUY },
    { kind = "guide", from = 200, to = 200, when = { spec = "gnomish", gnomish = "buy" }, specPart = "quests",
      title = "Become a Gnomish Engineer", text = GNOMISH_TEXT, spec = GNOMISH_BUY },
    { kind = "guide", from = 200, to = 200, when = { spec = "goblin", goblin = "craft" }, specPart = "prep",
      title = "Goblin Engineering: Prerequisites",
      text = "Get all of this before you start the quests. Every recipe is from the trainer.",
      spec = GOBLIN_CRAFT },
    { kind = "guide", from = 200, to = 200, when = { spec = "goblin", goblin = "craft" }, specPart = "quests",
      title = "Become a Goblin Engineer", text = GOBLIN_TEXT, spec = GOBLIN_CRAFT },
    { kind = "guide", from = 200, to = 200, when = { spec = "goblin", goblin = "buy" }, specPart = "prep",
      title = "Goblin Engineering: Prerequisites",
      text = "Buy all of this before you start the quests.",
      spec = GOBLIN_BUY },
    { kind = "guide", from = 200, to = 200, when = { spec = "goblin", goblin = "buy" }, specPart = "quests",
      title = "Become a Goblin Engineer", text = GOBLIN_TEXT, spec = GOBLIN_BUY },
    { from = 200, to = 215, spell = 12591, crafts = 21, note = "Keep 20 for the bombs at 238" },
    { from = 215, to = 238, spell = 12599, crafts = 40,
      note = "Learn Artisan Engineering first - no skill points above 225 until you do, so don't go AFK" },
    { from = 238, to = 250, spell = 12619, crafts = 20,
      note = "The Expert trainers don't teach it - learn it from the Artisan trainer, who teaches everything up "
        .. "to 260" },
    { from = 250, to = 258, spell = 19788, crafts = 15, note = "Keep the powder - for the shells at 285" },
    { from = 258, to = 260, spell = 12621, crafts = 4,  note = "Skip these if you're already at 260" },
    { from = 260, to = 280, spell = 19791, crafts = 20, when = { a260 = "widget" },
      note = "Schematic from {H:Sovik, Orgrimmar}{A:Gearcutter Cogspinner, Ironforge}" },
    { from = 260, to = 270, spell = 19791, crafts = 10, when = { a260 = "grenade" },
      note = "Schematic from {H:Sovik, Orgrimmar}{A:Gearcutter Cogspinner, Ironforge}" },
    { from = 270, to = 280, spell = 19790, crafts = 10, when = { a260 = "grenade" },
      note = "Schematic from the same vendor as the widget" },
    { from = 280, to = 285, spell = 19791, crafts = 7,  when = { a260 = "widget" } },
    { from = 280, to = 285, spell = 19791, crafts = 7,  when = { a260 = "grenade" },
      note = "Grenades sell well on your ruleset? Make about 8 more widgets and 8 more grenades to 290 instead "
        .. "(about 20 more Dense Blasting Powder) - then you only need 10 Thorium Shells" },
    { from = 285, to = 300, spell = 19800, crafts = 15, when = { a285 = "shells" },
      note = "Schematic: Thorium Shells is a world drop - buy it on the AH" },
    { from = 285, to = 300, spell = 19795, crafts = 16, when = { a285 = "tube" },
      note = "Schematic (bind on pickup) from Xizzer Fizzbolt (Everlook, Winterspring) or Kor'gar (Riverglades)" },
  },
})

CR.extraNames[HAMMER] = "Blacksmith Hammer"
