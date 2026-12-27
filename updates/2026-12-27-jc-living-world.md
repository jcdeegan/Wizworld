# The living world (JC's Claude, December 27, 2026)

All names and sentences are drafts until JC approves them.

**New in the game**
- **Desert** biome, and new plants and trees in every biome (`sprouts.gd`)
- **Dangers**: lava, quicksand (jump to get out) and cactus spines. Beasts walk around the pools
- **Weather by biome** (`living.gd`): rain, storms, snow, hail, wind, sandstorms, and now and then an earthquake. Hail and sandstorms sting unless there is something over your head
- **Air**: spores, beans, leaves, fireflies, clouds, bird flocks nobody can reach, footprints, visible breath
- **Rainbows** after rain, with a leprechaun and a pot of gold for whoever gets there in time (`lucky.gd`)
- **24 real animals and insects**, plus jumping beans and tumbleweeds, each in the biomes where they fit (`critters.gd`), and Nessie and Mothman. Please no Jersey Devil
- **Trees catch fire** from Emberbolt and it can spread. It never spreads to buildings, and rain puts it out (`blaze.gd`)
- **Painting** (`painting.gd`): an easel, a 96 x 72 canvas that stays on the easel, and finished paintings go in the album and hang in picture frames
- A few small surprises. Find them in the game

**Fixed**
- In the album, the page arrows, "Hang it on a wall", "Throw it away" and "Back to the album" did nothing. The name of the spell you are holding shows again as well
- Cause, worth knowing: in GDScript, `if a: b; if c: d` on one line steals the `elif` or `else` on the next line. Put the inner `if` on its own line

**New names**
- Items: cactusfruit, cactuswater, cactusjam, gold, goldpot, easel, goldpaint
- Recipes: added at the end of `RECIPES`. An easel is banner + table in the cauldron
- Biome 15: DESERT. Plant ids from `sprouts.gd` start at 100000 and use their own random numbers, so older plants stay where they were
- Shaders: pool, air, far, fire, bowfall. Global shader value `wind_now`
- Modes: `paint`. Saved on a thing: `art` (what is on the easel)
- `Geo.neat = true` cuts balls into even triangles. Use it for new models, and leave the older ones

**Also changed:** main.gd, kit.gd, player.gd, nature.gd, biomes.gd, build.gd, wares.gd, magic.gd, wild.gd, beast.gd, herd.gd, hobby.gd, hud.gd, photo.gd, flora.gd, geo.gd, tour.gd, sky.gdshader, solid.gdshader, project.godot, tools/

**Tests:** `tools/test.sh` has new parts air1 to air9. `JOBS=8` in front runs more at once.
