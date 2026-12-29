-- Leveling route transcribed from wow-professions.com's WoW Forever Alchemy guide
-- (https://www.wow-professions.com/forever/alchemy-leveling-guide, live data, as of 23 Dec 2026).
-- Counts are for characters without the Working Overtime Legacy Perk (the guide's amounts).
-- 225-240 can take a transmute (one point each) whenever its cooldown is up, the potions between - a choice.
-- {H:...} / {A:...} text is only shown to Horde / Alliance.
local _, CR = ...

CR.RegisterRoute("Alchemy", {
  source = "wow-professions.com (Forever)",
  routeEnd = 300,
  maxSkill = 300,

  tiers = {
    { name = "Apprentice", cap = 75,  skill = 0,   level = 0 },
    { name = "Journeyman", cap = 150, skill = 50,  level = 10,
      where = "{H:Yelmak (Orgrimmar), Doctor Marsh (Undercity) or Bena Winterhoof (Thunder Bluff)}"
        .. "{A:Lilyssia Nightbreeze (Stormwind), Tally Berryfizz (Ironforge) or Sylvanna Forestmoon (Darnassus)}"
        .. " (5 silver)" },
    { name = "Expert",     cap = 225, skill = 125, level = 20,
      where = "{H:Doctor Herbert Halsey, Undercity}{A:Ainethil, Darnassus} or Master Mycologist Shurome, Felwood "
        .. "(50 silver). Shurome teaches Artisan too, so at level 35 you can level 150-300 next to him" },
    { name = "Artisan",    cap = 300, skill = 200, level = 35,
      where = "{H:Rogvar, Stonard, Swamp of Sorrows}{A:Kylanna Windwhisper, Feathermoon Stronghold, Feralas}"
        .. " or Master Mycologist Shurome, Felwood (5 gold)" },
  },

  commonMats = {
    [2447] = true, [765] = true, [785] = true, [2449] = true, [2450] = true, [3820] = true, [3355] = true,
    [3356] = true, [3357] = true, [3818] = true, [3821] = true, [3358] = true, [8836] = true, [8838] = true,
    [8839] = true, [8845] = true, [3371] = true, [3372] = true, [8925] = true,
  },

  choices = {
    { key = "a70", label = "70-90", options = {
      { key = "fortitude", label = "Elixir of Minor Fortitude" },
      { key = "rage", label = "Rage Potion (limited-supply recipe, fewer crafts)" },
    }},
    { key = "a225", label = "225-240", options = {
      { key = "potions", label = "Nature Protection Potion, then Elixir of Greater Intellect" },
      { key = "irongold", label = "Transmute: Iron to Gold when it's off cooldown, potions in between" },
      { key = "truesilver", label = "Transmute: Mithril to Truesilver when it's off cooldown, potions in between" },
    }},
    { key = "a265", label = "265-300", options = {
      { key = "defense", label = "Elixir of Greater Defense" },
      { key = "stoneshield", label = "Greater Defense, then Greater Stoneshield Potion (AH recipe, saves 29 Sungrass)" },
    }},
  },

  steps = {
    { kind = "guide", from = 1, to = 11,
      text = "Empty Vials are sold by Alchemy Supply and Trade Supply vendors near most trainers"
        .. "{H: - in Undercity the closest is Algernon}{A: - in Dolanaar it's Narret Shadowgrove}." },
    { from = 1,   to = 11,  spell = 1245250, crafts = 10 },
    { from = 11,  to = 56,  spell = 7183,    crafts = 45 },
    { from = 56,  to = 70,  spell = 2331,    crafts = 15 },
    { from = 70,  to = 90,  spell = 2334,    crafts = 23, when = { a70 = "fortitude" },
      note = "Learn Journeyman first - no skill points above 75 until you do" },
    { from = 70,  to = 90,  spell = 6617,    crafts = 20, when = { a70 = "rage" },
      note = "Learn Journeyman first - no skill points above 75 until you do. Recipe from {H:Hagrus (Orgrimmar) "
        .. "or }Ranik (Ratchet){A: or Xandar Goodbeard (Loch Modan)} - limited supply, else the AH" },
    { from = 90,  to = 120, spell = 3171,    crafts = 30 },
    { from = 120, to = 130, spell = 3173,    crafts = 10 },
    { from = 130, to = 150, spell = 7837,    crafts = 20,
      note = "Makes 2 each - keep 32 for Elixir of Fire Power. Lesser Mana Potions work until 145, but Fire Oil "
        .. "costs less" },
    { from = 150, to = 166, spell = 7845,    crafts = 16 },
    { from = 166, to = 195, spell = 3452,    crafts = 35,
      note = "Taught by the Expert trainers, not the Journeyman ones" },
    { kind = "guide", optional = true, from = 195, to = 225, recipes = { 7259 }, has = { { 9303, 1 }, { 12958, 1 } },
      title = "Recipes from Alchemist Pestlezugg",
      text = "If you're level 35, buy these from Alchemist Pestlezugg in Gadgetzan, Tanaris: Recipe: Nature "
        .. "Protection Potion (bind on pickup, for 195-225), Recipe: Philosopher's Stone (you need the stone for "
        .. "every transmute) and Recipe: Transmute Arcanite (learn it at 275 - an Arcanite Bar is worth a lot more "
        .. "than its materials, 47 hour cooldown). Below level 35, buy the potion recipe from Glyx Brewright in "
        .. "Booty Bay and the other two once you're 35." },
    { from = 195, to = 225, spell = 7259,    crafts = 36,
      note = "Recipe (bind on pickup - buy it on this character): Alchemist Pestlezugg (Tanaris), Glyx Brewright "
        .. "(Booty Bay), {A:Logannas (Feathermoon Stronghold, Feralas)}{H:Bronk (Camp Mojache, Feralas)}" },

    -- Artisan
    -- (the transmute paths can't start without the stone, so there it's a craft; else it's optional)
    { from = 225, to = 240, spell = 11459, crafts = 1, tool = true, when = { a225 = { "irongold", "truesilver" } },
      note = "Has to be in your bags for every transmute" },
    { kind = "guide", optional = true, from = 225, to = 240, recipes = { 11459 }, has = { { 9149, 1 } },
      when = { a225 = "potions" },
      title = "Make a Philosopher's Stone",
      text = "Make it now or later. It has to be in your bags for every transmute. The recipe is sold by Alchemist "
        .. "Pestlezugg in Tanaris." },
    { from = 225, to = 235, spell = 7259,    crafts = 31, when = { a225 = { "potions", "irongold", "truesilver" } },
      note = "Learn Artisan first - no skill points above 225 until you do. Green for the last 5 points" },
    { from = 235, to = 240, spell = 11465,   crafts = 5,  when = { a225 = { "potions", "irongold", "truesilver" } },
      note = "Taught by the Artisan trainers, not the Expert ones - they teach every recipe up to 265" },
    { from = 225, to = 240, spell = 11479,   crafts = 1, cooldown = true, when = { a225 = "irongold" },
      note = "Learn Artisan first. Recipe from Alchemist Pestlezugg (Tanaris). One per "
        .. "cooldown, so the route shows it again when it's ready" },
    { from = 225, to = 240, spell = 11480,   crafts = 1, cooldown = true, when = { a225 = "truesilver" },
      note = "Learn Artisan first. Recipe from Alchemist Pestlezugg (Tanaris). One per "
        .. "cooldown, so the route shows it again when it's ready" },
    { from = 240, to = 250, spell = 11467,   crafts = 10 },
    { from = 250, to = 260, spell = 17551,   crafts = 47, note = "Makes 2 each - keep them all, you need 88 at 265" },
    { from = 260, to = 265, spell = 11467,   crafts = 9 },
    { from = 265, to = 300, spell = 17554,   crafts = 44, when = { a265 = "defense" },
      note = "Recipe: Elixir of Superior Defense teaches it - from {H:Kor'geld, Orgrimmar}{A:Soolie Berryfizz, "
        .. "Ironforge}. Yellow from 280 - you might need a few more" },
    { from = 265, to = 280, spell = 17554,   crafts = 15, when = { a265 = "stoneshield" },
      note = "Recipe: Elixir of Superior Defense teaches it - from {H:Kor'geld, Orgrimmar}{A:Soolie Berryfizz, "
        .. "Ironforge}" },
    { from = 280, to = 300, spell = 17570,   crafts = 21, when = { a265 = "stoneshield" },
      note = "Recipe: Greater Stoneshield Potion from the AH" },
    { kind = "guide", optional = true, from = 275, to = 300, recipes = { 17187 }, has = { { 9149, 1 } },
      title = "Learn Transmute: Arcanite",
      text = "If you bought Recipe: Transmute Arcanite from Alchemist Pestlezugg in Tanaris, learn it now. It "
        .. "needs the Philosopher's Stone in your bags. Not needed for leveling." },
  },
})
