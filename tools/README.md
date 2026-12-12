# CraftRoute data tools

`build_recipes.py` regenerates `Data/<Profession>Recipes.lua`. Run it from this `tools` folder.

Inputs:
- `sources/endgametools_<prof>.html`: https://endgametools.com/en/wow-forever/professions/<prof>. Provides reagents, yellow/green/grey thresholds, stats, categories and crafted item IDs.
- The TrainerSpells addon's `data/forever` folder. Provides the learn skill (what the trainer asks), recipe sources and each vendor's faction. It's the reference for learn skills: an addon its developers keep updating, where the alternative is a formula.
- `sources/ahledger_<prof>.html`: https://ahledger.com/wow-forever/professions/<prof>. Provides yields, and the learn skill only for recipes TrainerSpells doesn't list - its "skill" is mostly the yellow point minus 40, an estimate. There is no First Aid page, so leave that argument off for it.

At login CraftRoute also reads TrainerSpells' data live (`TrainerSpellsData.lua`): each recipe's learn skill, trainer cost and vendors/quests, keyed by recipe, so a TrainerSpells update reaches CraftRoute without a rebuild. The built values (and `ps`, the skill a pattern needs to read, which learn never drops below) are the fallback for recipes TrainerSpells doesn't list. A recipe that's entirely new still needs a rebuild to exist in CraftRoute at all. `/cr data` says how many recipes came from TrainerSpells.

`specs.json` (committed) lists the recipes that need a specialization: spell ID -> the spec's spell ID (Armorsmith, Gnomish Engineer, Dragonscale Leatherworking...). It comes from the `specialization` field in Wowhead's Forever spell listings (`/forever/spells/professions/<prof>`, browser only). The script writes it as `spec = <id>` on each recipe.

The saved pages in `sources/` are not committed; they're third-party pages. To refresh the data after a Forever patch, download the two pages for each profession into `sources/` and run, e.g.:

```
python build_recipes.py sources/endgametools_leatherworking.html "<AddOns>/TrainerSpells/data/forever" Leatherworking ../Data/LeatherworkingRecipes.lua sources/ahledger_leatherworking.html
```

The endgametools pages also carry paragraphs that aren't stats ("Taught by profession trainers (skill N)", "Bought for N Merchant's Favor", "Not craftable yet"); the script skips them, and keeps each enchant-style recipe's description (`fx`, recipes with no crafted item) for the text search. After a rebuild, diff the new files against the old before committing: a change in the site's layout shows up as hundreds of changed lines.

Every profession is built the same way: Leatherworking, Blacksmithing, Tailoring, Alchemy, Enchanting, Engineering, Cooking and First Aid. Use the profession name as shown in-game, e.g. `"First Aid"`; the TrainerSpells file name drops the space. The script fills a few gaps in the sources itself through its `OVERRIDES` table, such as Mithril Headed Trout's item ID.

The routes (`Data/<Profession>Route.lua`) are entered by hand from the wow-professions.com Forever guides, `https://www.wow-professions.com/forever/<prof>-leveling-guide`. As of 12 Dec 2026 every guide is the live Forever guide, 1-300, including Mining, Herbalism and Skinning. Counts are for players without the Working Overtime perk, as the guides give them.

## Guide updates

The routes in `Data/*Route.lua` follow the wow-professions.com Forever guides listed in
`guides.txt` (add a line there to track another guide). `python tools/check_guides.py` fetches
them all and shows what changed since the last snapshot (`tools/guides/`, gitignored);
`--save` makes the current versions the new snapshot once the routes are updated.
