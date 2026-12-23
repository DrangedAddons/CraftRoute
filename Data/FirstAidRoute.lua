-- First Aid route transcribed from wow-professions.com's WoW Forever First Aid guide
-- (https://www.wow-professions.com/forever/first-aid-leveling-guide, live data, as of 23 Dec 2026).
-- In Forever, First Aid also makes the healing potions that used to be Alchemy recipes.
-- {H:...} / {A:...} text is only shown to Horde / Alliance.
local _, CR = ...

-- Who sells the potion supplies, as the guide lists them (the step card pins the nearest)
local SPICES = "{H:Xen'to (Orgrimmar), Felicia Doan (Undercity) or Naal Mistrunner (Thunder Bluff)}{A:Edna Mullby "
  .. "(Stormwind), Emrul Riknussun (Ironforge) or Mythrin'dir (Darnassus)}"
local VIALS = "{H:Kor'geld (Orgrimmar), Felicia Doan (Undercity) or Mani Winterhoof (Thunder Bluff)}{A:Edna Mullby "
  .. "(Stormwind), Gwina Stonebranch (Ironforge) or Mythrin'dir (Darnassus)}"
local NOIR = "{H:Barkeep Morag (Orgrimmar)}{A:Roberto Pupellyverbos or Elly Langston (Stormwind), Bruuk Barleybeard "
  .. "(Ironforge)} or Nixxrax Fillamug (Booty Bay)"

CR.RegisterRoute("First Aid", {
  source = "wow-professions.com (Forever, 23 Dec 2026)",
  routeEnd = 300,
  maxSkill = 300,

  tiers = {
    { name = "Apprentice", cap = 75,  skill = 0,   level = 0 },
    { name = "Journeyman", cap = 150, skill = 50,  level = 0,
      text = "Train Journeyman First Aid at any First Aid trainer (skill 50). Learn Silk Bandage before you "
        .. "leave for Expert - it's the last recipe the trainers teach." },
    { name = "Expert",     cap = 225, skill = 125, level = 0, book = 16084,
      recipes = { 7929, 10840 },   -- Manual: Heavy Silk Bandage, Manual: Mageweave Bandage
      text = "Buy and read 'Expert First Aid - Under Wraps' (skill 125, no level needed) from "
        .. "{H:Balai Lok'Wein, Dustwallow Marsh}{A:Deneb Walker, Arathi Highlands}. Buy Manual: Heavy Silk "
        .. "Bandage and Manual: Mageweave Bandage there too (or on the AH). The three cost 1 gold, 22 silver and "
        .. "50 silver." },
    { name = "Artisan",    cap = 300, skill = 225, level = 35, quest = "Triage",
      questNpc = "{H:Doctor Gregory Victor}{A:Doctor Gustaf VanHowzen}",
      has = { { 4338, 90 }, { 14047, 70 } },   -- Mageweave, Runecloth: the doctor teaches the next bandages
      text = "Complete the Triage quest (level 35, skill 225 - the quest itself is level 45) from "
        .. "{H:Doctor Gregory Victor at Hammerfall, Arathi Highlands: turn left as you walk in, he is in the "
        .. "building on the left just past the entrance}{A:Doctor Gustaf VanHowzen at Theramore, Dustwallow "
        .. "Marsh: in the main keep (not the tower), go in, turn right, then left, he is in the corner room}. "
        .. "He shows no exclamation mark at a high level unless low-level quest tracking is on. If someone else "
        .. "is doing the quest, wait until they finish."
        .. "\n\nBring the cloth for the rest of the route (about 90 Mageweave and 70 Runecloth) - the doctor "
        .. "teaches the next three bandages. Allow 10 minutes: use the doctor's Triage Bandages, heal the "
        .. "critical patients first, and turn in as soon as 15 are saved." },
  },

  commonMats = {
    [2589] = true, [2592] = true, [4306] = true, [4338] = true, [14047] = true,   -- cloth
    [2447] = true, [3371] = true, [2678] = true, [3713] = true, [8838] = true, [8925] = true,
    [3174] = true, [2723] = true, [2453] = true, [2692] = true, [3372] = true, [13464] = true,
  },

  choices = {
    { key = "start", label = "1-75", options = {
      { key = "bandages", label = "Bandages (Linen Cloth)" },
      { key = "potions", label = "Minor Healing Potions (Peacebloom)" },
    }},
    { key = "j90", label = "90-150", options = {
      { key = "bandages", label = "Bandages (Wool Cloth)" },
      { key = "potions", label = "Simple Poultice + Healing Potions (cheaper if you buy everything)" },
    }},
    { key = "a260", label = "260-300", options = {
      { key = "bandages", label = "Runecloth + Heavy Runecloth Bandages" },
      { key = "potions", label = "Major Healing Potions (to sell or use)" },
    }},
  },

  steps = {
    { kind = "guide", from = 1, to = 75, when = { start = "potions" },
      title = "Vendor supplies for the potions",
      supplies = { { 2678 }, { 3371 } },
      text = "Mild Spices are from Cooking supply vendors, Empty Vials from Alchemy supply vendors. Most trainers "
        .. "have both nearby." },
    { from = 1,   to = 40,  spell = 3275,    crafts = 50, when = { start = "bandages" } },
    { from = 40,  to = 75,  spell = 3276,    crafts = 49, when = { start = "bandages" } },
    { from = 1,   to = 75,  spell = 1244431, crafts = 86, when = { start = "potions" } },
    { from = 75,  to = 80,  spell = 3276,    crafts = 16 },
    { from = 80,  to = 90,  spell = 3277,    crafts = 12 },
    { from = 90,  to = 115, spell = 3277,    crafts = 43, when = { j90 = "bandages" } },
    { from = 115, to = 150, spell = 3278,    crafts = 54, when = { j90 = "bandages" } },
    { kind = "guide", from = 90, to = 150, when = { j90 = "potions" },
      title = "Vendor supplies for the potions",
      supplies = { { 2678, SPICES }, { 2723, NOIR }, { 2692, SPICES }, { 3372, VIALS } },
      text = "Buy these in a capital. Starting zone vendors don't sell Hot Spices or Leaded Vials." },
    { from = 90,  to = 125, spell = 1259342, crafts = 54, when = { j90 = "potions" } },
    { from = 125, to = 150, spell = 1244433, crafts = 31, when = { j90 = "potions" } },
    { from = 150, to = 180, spell = 7928,    crafts = 47 },
    { from = 180, to = 210, spell = 7929,    crafts = 47, note = "Use Manual: Heavy Silk Bandage first" },
    { from = 210, to = 225, spell = 10840,   crafts = 19, note = "Use Manual: Mageweave Bandage first" },
    { from = 225, to = 240, spell = 10840,   crafts = 29 },
    { from = 240, to = 260, spell = 10841,   crafts = 30, note = "The Triage doctor teaches it at 240" },
    { from = 260, to = 290, spell = 18629,   crafts = 47, when = { a260 = "bandages" },
      note = "The Triage doctor teaches it at 260. Mageweave left? You can keep making Heavy Mageweave "
        .. "Bandages until 270" },
    { from = 290, to = 300, spell = 18630,   crafts = 12, when = { a260 = "bandages" },
      note = "The Triage doctor teaches it at 290" },
    { from = 260, to = 275, spell = 18629,   crafts = 24, when = { a260 = "potions" },
      note = "The Triage doctor teaches it at 260" },
    { from = 275, to = 300, spell = 1244436, crafts = 30, when = { a260 = "potions" },
      note = "Manual: Major Healing Potion - buy it on the AH if under 8g, else from Pexmit in Mount Hyjal (8g, hard "
        .. "to find){H:, or get it from Ortak Lomgok in Elderwild, Mount Hyjal (A Rest Without Pain, after Herbs "
        .. "for the Bruised and Weary)}" },
  },
})
