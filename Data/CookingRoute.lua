-- Cooking route transcribed from wow-professions.com's WoW Forever Cooking guide
-- (https://www.wow-professions.com/forever/cooking-leveling-guide, live data, as of 12 Dec 2026).
-- Two-option bands are "make around N of ONE of these" and become a choice; the guide's
-- shopping-list default (its first material) is the first option.
local _, CR = ...

local GIANT_EGG, ZESTY_CLAM, ALTERAC_SWISS = 12207, 7974, 8932

-- Band builds one choice + its steps from { {key, label, spell, crafts, faction, note}, ... }.
local choices, steps = {}, {}
local function Band(key, label, from, to, opts, note)
  local c = { key = key, label = label, options = {} }
  for _, o in ipairs(opts) do
    table.insert(c.options, { key = o[1], label = o[2], faction = o[5] })
    table.insert(steps, { from = from, to = to, spell = o[3], crafts = o[4], when = { [key] = o[1] },
                          faction = o[5], note = o[6] or note })
  end
  table.insert(choices, c)
end

-- Flint and Tinder vendors as the guide lists them; the named ones get map pins.
table.insert(steps, { kind = "guide", from = 1, to = 50, items = { { 4471, 1 } },
  title = "Get a fire to cook at",
      text = "You need a campfire to cook - there's often one burning next to the Cooking trainer. In Forever "
    .. "the campfire is an item: you learn the Basic Campfire Kit with Cooking and place the fire from your "
    .. "bags, so make a stack of kits in advance. The kits need Simple Wood and a Flint and Tinder (only "
    .. "needed to make them, it can stay in the bank). Flint and Tinder is sold by "
    .. "{H:Xen'to (Orgrimmar), Ronald Burch (Undercity) and Naal Mistrunner (Thunder Bluff), each next to the "
    .. "trainer; Jark in the Razor Hill barracks, Moorat Longstride in Bloodhoof Village, Mrs. Winters in Brill, "
    .. "and on Zephras Isle Antelariaa Cloudgaze in Valanaar or Zerril Softbreeze in Shen'dar Village}"
    .. "{A:Erika Tate (Stormwind City), Emrul Riknussun (Ironforge) and Fyldan (Darnassus), each next to the "
    .. "trainer; Brog Hamfist in Goldshire, Kreg Bilmn in the Thunderbrew Distillery, Nyoma in Dolanaar, "
    .. "and on Zephras Isle Antelariaa Cloudgaze in Valanaar or Zerril Softbreeze in Shen'dar Village}. "
    .. "The fish can all be bought on the Auction House. Buy Hot Spices and Refreshing Spring Water from a "
    .. "Cooking Supply vendor, not the AH." })

Band("c1", "1-50", 1, 50, {
  { "smallfish", "Brilliant Smallfish", 7751, 55 },
  { "mackerel", "Slitherskin Mackerel", 7752, 55 },
})
Band("c2", "50-100", 50, 100, {
  { "longjaw", "Longjaw Mud Snapper", 7753, 55 },
  { "albacore", "Rainbow Fin Albacore", 7827, 55 },
}, "Train Journeyman before 75 or skill-ups stop - don't go AFK while cooking")
table.insert(steps, { from = 100, to = 150, spell = 7755, crafts = 53 })
table.insert(steps, { from = 150, to = 175, spell = 6500, crafts = 28,
  note = "Learn it from your trainer; Hot Spices from a Cooking Supply vendor" })
Band("c6", "175-225", 175, 225, {
  { "raptor", "Roast Raptor (usually cheaper)", 15855, 55, nil, "The recipe binds when picked up" },
  { "trout", "Mithril Headed Trout", 20916, 55 },
})
Band("c7", "225-285", 225, 285, {
  { "yellowtail", "Spotted Yellowtail", 18238, 72 },
  { "redgill", "Filet of Redgill", 18241, 72 },
}, "Buy the fish that is cheaper")
Band("c8", "285-300", 285, 300, {
  { "nightfin", "Nightfin Soup", 18243, 18 },
  { "redgill", "Filet of Redgill (your own Raw Redgill)", 18241, 69 },
})

CR.RegisterRoute("Cooking", {
  label = "Cooking only",
  source = "wow-professions.com (Forever guide)",
  routeEnd = 300,
  maxSkill = 300,
  noAutoFill = true,

  tiers = {
    { name = "Apprentice", cap = 75, skill = 0, level = 0 },
    { name = "Journeyman", cap = 150, skill = 50, level = 0,
      text = "Train Journeyman Cooking at your Cooking trainer (skill 50). Do it before 75 or you stop "
        .. "getting skill points." },
    { name = "Expert", cap = 225, skill = 125, level = 0, book = 16072,
      text = "Buy and read the Expert Cookbook (skill 125) from {H:Wulan, Shadowprey Village, Desolace}"
        .. "{A:Shandrina, Mystral Lake, Ashenvale}. It costs 1 gold there, so check the Auction House first." },
    { name = "Artisan", cap = 300, skill = 225, level = 35, quest = "Clamlette Surprise", questNpc = "Dirge Quikcleave",
      recipes = { 18238, 18243 },   -- from Gikkix
      items = { { GIANT_EGG, 12 }, { ZESTY_CLAM, 10 }, { ALTERAC_SWISS, 20 } },
      text = "Artisan is the reward of 'Clamlette Surprise' from Dirge Quikcleave in Gadgetzan (level 35, skill "
        .. "225). Get the lead quest {H:'To Gadgetzan You Go!' from Zamja in Orgrimmar}{A:'I Know A Guy...' from "
        .. "Daryl Riknussun in Ironforge}. Buy 12 Giant Egg and 10 Zesty Clam Meat on the Auction House, and 20 "
        .. "Alterac Swiss from Innkeeper Abeqwa (Freewind Post), Dwane Wertle (Dustwallow Marsh), Ben Trias "
        .. "(Stormwind) or the AH. Go to Gadgetzan only when you have all of them. Before you leave Tanaris, buy "
        .. "Recipe: Spotted Yellowtail and Recipe: Nightfin Soup from Gikkix at Steamwheedle Port." },
  },

  choices = choices,
  steps = steps,
})

CR.extraNames[GIANT_EGG] = "Giant Egg"
CR.extraNames[ZESTY_CLAM] = "Zesty Clam Meat"
CR.extraNames[ALTERAC_SWISS] = "Alterac Swiss"
CR.extraNames[4471] = "Flint and Tinder"
