# Wizworld

JC's first-person wizard survival game with a PS1 look. Godot 4.5 (GL Compatibility). Read Vision.md first: it holds JC's answers and marks what is OPEN or only SUGGESTED. JC invents every monster and beast: ask him. Separate from Super Civil War and Unfortunate Nomad.

## Folders
- game/ is the Godot project. Wizworld.app only starts it with /Applications/Godot.app. It is not an export: Godot's export templates are not installed.
- tools/textures.py paints every texture and interface picture, tools/audio.py makes every sound. Run with ~/.cache/codex-runtimes/codex-primary-runtime/dependencies/python/bin/python3. No outside assets. The font is Godot's built-in one (Open Sans).
- Models are built in code with geo.gd, not Blender.

## Scripts
main.gd (loop, input, day and night, cauldron, saving), land.gd (heights, reshaping, tiles), biomes.gd (which biome is where and its land), flora.gd (what grows in each biome and its shapes), roam.gd (makes land ahead of you, puts it away behind you), nature.gd (trees, pickups, ruin, crash), build.gd (walls, roofs, corner pulling, furniture), magic.gd (spells), demon.gd, player.gd, hud.gd (Spore-style interface, redrawn each frame, clicks go through press()), notes.gd (field notes), wizard.gd (your wizard, built from the look dictionary), staffs.gd (staffs and their parts), salon.gd (the creator screen), beast.gd (one fairy, Bigfoot, Thig or Goohawk: looks in shapes(), one thinking function each, LINES), herd.gd (all of them, sparks, footprints, saving Goohawks), kit.gd (tables of items, recipes and spells), works.gd (tools for putting up a structure), relics.gd (the 18 structures and which biome gets which), sites.gd (where they stand, loot, doors, ladders, boats).

- A new spell: a row in Kit.SPELLS and ORDER, a case in Magic.cast, a magic.deed("id") where it is learned, and an s_<id> icon in textures.py.
- A new recipe: a row at the END of Kit.RECIPES (saves store recipes by number). Two of the same item is allowed. A new item: Kit.ITEMS, an i_<id> picture, and for furniture a case in Build.model.
- Everything built is a slab with two matching outlines. Corners within 0.62 m move together.
- Wizard choices are lists in Wizard.LISTS, rows on the creator pages are Salon.ROWS. The robe drawing is a 160 x 96 picture wrapped round the robe (u from the back, v from neck to hem).
- Energies are Kit.ENERGY: better spells, worse spells and moods. A staff has feelings but never speaks, because the player is the only intelligent life. Magic.power() is rank plus energy.
- A new staff part: Kit.ITEMS with "part", Nature.FINDS and hide_parts(), a case in Staffs.part, an i_ picture. New props must be added last in populate(), since saves refer to props by number.
- Build.corners() works out which walls meet. closes() finds a room made partly of walls you already had, loose() gives the unfinished ends.
- The world is endless: 40 m tiles. Tiles 0 to 8 (where you fell) live in Land.h and are always loaded, the rest in Land.tiles while near you. Always ask Land.y(), look(), biome(). Heights are worked out on other threads: Biomes.sample() must only read.
- Never change the numbers in biomes.gd or the order of rows in Flora.GROWS without a new save flag: saved worlds would shift. Biome numbers are saved too, so new ones go at the end.
- Worlds from before December 27, 2026 have no "wide" in the save: they keep their island with sea round it, and new land starts across the water.
- Plants past the first island have a Vector3i id (tile, tile, try). What you cut, picked or moved is in Nature.lost, bare and loose. Plants of the first island are still numbered.
- Staff parts are pushed out until no corner is inside the wood (Staffs.at, girth) and out of each other (tidy). Wizard.features() places the face, hand_at the staff.
- Test windows ignore clicks and focus on purpose: JC once got the mouse stuck in one.
- Structures: at most one per biome cell, planned from the world seed on other threads. While Geo.hard is true, what is drawn is also solid. Plants keep off (Sites.over_tile), but still use up the same random numbers, so numbering never shifts. A place where the player already built is skipped for good. A new kind: a row in Relics.KINDS and WHERE and a function of the same name. Changing WHERE moves the structures in saved worlds.
- Boats and the boathouse move. Things put on them carry t.on = [cell, place, turn], and home_on does the same for Homeward. Ask Sites.moor() whenever something is set down.
- Up to eight worlds: wizworld.save, wizworld-2.save and so on (Main.slot_file, read_shelf).
- Beasts: beast.gd is the first four and what all share. wild.gd (class Wild) is every biome beast, one function per kind. looks.gd has the bodies, herd.gd LIVES says who lives where. Nests come from the world seed and tile. Only tame ones and ridden elks are saved whole (kept), the dead come back after a while (gone).
- Main.seize(), struggle() and wriggle_free() are being held. climb_on() and climb_down() are riding: Wild.ridden() moves you, not player.gd.
- Anything that can stand on a boat must ride with it: things (t.on), drops, glow lights, Goohawks, sparks (Magic.burst's last argument) and the cauldron view (Main.watch_pot). Measure from the node, never from a remembered world position.
- Build.room_at() counts two metres of doorstep as indoors. Wild.within() is between the walls.
- GDScript: never write "if a: b; if c: d" on one line before an elif or else. The second if swallows it.
- Think through what happens when something disappears, moves or overlaps (JC, December 27, 2026: otherwise it looks "obviously AI coded"). Call herd.startle(place, reach) when anything a Goohawk could sit on breaks or moves. Goohawks claim landing spots (Herd.taken), Beast.apart() keeps bodies out of each other, Main.room_for() keeps furniture out of walls. The crash site is laid out again when its land changes.
- Entries on the 1 to 9 bar are a spell id, or "i:" and an item. Trunks and jar shelves keep their contents in t.box.
- JC has real saved worlds: user://wizworld.save and others. Never test on it, use a copy (SAVE=copy tools/test.sh folder old).
- Main.struck() finds the creature you point at, foes() lists what can be hurt. Beasts have no colliders. New plants go in Nature.plants(), after hide_parts().
- Goohawk words: Beast.LINES and tools/voices.py must match. voices.py needs Kokoro (the venv in the Super Civil War film folder has it). Shader options goo (wobble, see-through) and black (no light or fog ever) are in solid.gdshader.
- JC may be playing: the app runs straight from game/. Build in a copy, check nothing is running, then copy it in.
- A house is safe if 19 of 20 rays outward hit something built and 4 of 5 hit a roof (check_safe). Doors count as wall, open or shut.
- The world is drawn at a third of the window, then dithered to 15-bit colour. Only the nearest six lamps light it.

## Tests
tools/test.sh /some/folder plays every part, five at a time (about four minutes) and saves pictures, then measures speed alone. Add part names to run only those: learn build magic pot night save hand wizard finish new beasts tame zoo (portraits) map walk biomes1 to biomes3 fit worlds sites1 to sites4 (every structure, with pictures) sail (boats, diving, ladder) store birds crash, faces (portraits of every biome beast) hunt (land) drown (water) ride pets (gnome chores) shroom nests1 to nests3 (who lives where), and old and mine (both need SAVE= a copy; old expects the first save, wizworld-before-creator.save). Pictures work with a hidden window, but "hand" fails while a full-screen game covers it. "hand" uses real key and mouse events. Tests use their own save files. tools/sheet.py puts pictures side by side.

## Spells, brewing, farming and goblins (December 27, 2026)
- brew.gd is everything you see in the cauldron, with the shaders brew, rays and screen. It is a child of the cauldron, so it rides along on boats. The view leans in on purpose while the pot heats.
- arts.gd holds the 48 spells learned from beasts, plants and places: cast(), feelings that wear off (auras, guard), things that do not last (temps: ice, stalk, bridge, dome, bounce, pot), thrown jars (smash) and learning by watching (TEACH, PLACES, notice). magic.gd keeps the first nine and passes the rest on. Kit.GROUPS sorts them for the satchel and the F wheel.
- Ask main.feel("shade") and so on, never main.boost: a feeling can come from food or from a spell. main.might() is the damage multiplier.
- Things with the meta "temp" vanish: nothing may be built, moored or planted on them.
- Beasts are not solid. To aim at one use main.struck(), not the ray.
- wares.gd models the newer furniture and the crops. A garden bed is the thing "plot" with crop, g (0 to 1) and wet. Time passes through main.time_on(), used by the clock, sleeping and Turn the Sun, so beds always grow.
- Beast.still and iced hold a beast, dread makes it run (Wild has its own fright for elks and fish).
- Goblins (JC's) are in wild.gd. What they get away with is in main.stolen and saved. Hitting any goblin gives it all back. They never take what you hold, what is on the bar, staff parts or your last two of anything.
- Crouching is X (Ctrl too, but Ctrl and click is a right click on a Mac). Ice drift is grip in player.gd.
- Newer test parts: brew spells1 to spells4 farm goblin slide wares jars.

## Hobbies and the look (December 27, 2026)
- hobby.gd holds fishing, dyes, old things, runes, the sketchbook, the telescope and hand tools, and draws their screens. Hobby.MODES (stars, carve, sketch) are modes of main.gd: hud.gd passes drawing, presses and releases to it. Everything it saves is in pack().
- Items with the use "tool" show in your hand (tool_model) in place of the staff. "dye" and "carve" are the other new uses. main.hobby.rune("guard") says how many of a rune are worn, doubled by Runeflare.
- The sky chart is in degrees: SKY has where, size, lens, stars and lines. way() turns degrees into a direction that matches player.yaw, so the telescope opens where you were looking. No two shapes may come closer than 2.5 degrees (tested).
- A drawing is rendered from a copy of the beast's body in its own small viewport, then inked in ink().
- Things you set down save a dye as the seventh value in build.pack().
- main.mood() eases the screen shader: memory (each land's colour), haze (day), dread (night). MEMORY and HAZE have one value per biome.
- The texture "iron" is nearly black. For brass and steel use "pale" and a colour.
- A test window that is fully covered (a full-screen video) gets no frames on a Mac, so frame rates read 0. Part bench times the drawing itself instead.
- Test parts: bench fishing stars tools runes sketch look look2 knacks.

## Stations, steel, weapons and photography (December 27, 2026)
- craft.gd: the five stations, what each makes (MOVED: old recipes that left the cauldron but keep their number, MORE: new ones), steel tools and swords, bridges (lay, span), bow and spears (throw, fly). The cauldron keeps only magic.
- The Woodbench is a grid (JC's idea): PLANS are patterns as rows of letters, GROW is what each bigger grid costs, side is saved. Patterns work anywhere in the grid and mirrored. The two-item wood recipes work in it too.
- A bridge is one thing with t.span (from its start to its end). Pointing at the side of a bank means its top. Craft.settle() drops what stood on something you take away.
- Arrows and spears are Craft.shots. A save counts whatever still lies about as yours. Homing Spears always come back.
- photo.gd: the camera, lenses (LENS, the index is the look in lens.gdshader), film, album (webp pictures in the save, 48 at most), frames on walls and five spells. No brand names anywhere: the looks are there, the names are ours.
- limp.gd: ragdolls. Limp.drop() copies a beast into one body per part with a cone joint between. Limp.wizard() is one soft skin over seven bones. Physics layer 32. After 30 to 45 seconds crumble() samples the model into grains (dust.gdshader).
- passing.gd: dying. Third person, slow at first, grey, what did it, and Wake up. Engine.time_scale changes there: stop() must put it back.
- The spell wheel has six slices of at most 14.
- Test parts: couch stations steel photo flying limp wet dying.

## Not built
Next, in Vision.md: the "make it alive" list (animals, weather, desert, dangers, small touches, painting), then field notes that fill themselves in and the ink map. Giant beasts, castles, tech, the spaceship, controller support.

Beasts-and-biomes.md holds JC's approved list of ten new beasts, five new biomes and solid clouds (December 27, 2026). Not started: wait for JC to say go, and add no others. Never show the player favorite foods or how a spell is learned.
- The living world: sprouts.gd (extra plants, lava, quicksand), living.gd (weather, air, sky), critters.gd (animals, Nessie, Mothman), blaze.gd (burning trees), lucky.gd (rainbow and leprechaun), painting.gd (the easel). Plants from sprouts.gd have ids from 100000 and their own random numbers: never mix them into Flora.
- Never write `if a: b; if c: d` on one line right before an elif or else: the inner if takes it.

## Two people work on this
JC and Nate each have their own Claude. **Read updates/README.md before changing anything**, then the newest files in updates/ and both files in updates/now/. Say what you are starting in your own file there, and add an update file with everything you push. Never add something the other one has finished or claimed.
- GUI (December 27, 2026): hud.gd draws what you see while playing and has the building blocks (pane, hole, veil, box_, tile, btn, pill, meter, keycap, hints, scroll). pages.gd draws the pages and the tabs. show.gd makes 3D views, small stills and the acted spell scenes. panel.gdshader draws all glass panels behind everything else, 16 at most. tools/gui.py paints buttons and cards: run it after textures.py. Things on show stand at y 4200, where solid.gdshader lights them like a studio. Do not read v_wp in corner_light: it runs before v_wp is set and breaks the ground. JC wants it to feel like Spore, with a little RuneScape and Wizard101, and everything obvious.

## Playing together (December 27, 2026)
- net.gd is all of it, friend.gd is the other wizard, together.gd the screens. Alone, Net.on is false and none of it runs. ENet packets, no Godot RPC: `net.tell([kind, ...])` sends, `got()` receives. Raise Net.PROTO (now 6) whenever a message or the world changes shape.
- Pieces and things are compared five times a second (scan) and only changes are sent, so building code does not have to announce anything. A new field on a thing must be added to Build.pack_thing AND Net.thing_hash. Plants, land, drops and deaths are told by small hooks (nature.told, land.told, new_drop, dead).
- net.quiet is true while something from somebody else is put in: hooks must stay silent then.
- Each beast is run by one computer (far = false there). Before you change a beast in any way, call main.net.take_over(beast). Everything the others must know about it goes in Beast.facts() and learn_facts(). Same idea for the Demon (take_demon).
- main.foes() includes rival wizards, but only while both duel. A Friend has what spells need (hurt, hold, shove, mid, SIZE). The one who hits decides that it hit, the one who is hit does the damage.
- Never pause with `mode in ["title", "menu", "wizard"]`: ask main.stopped(). Never change Engine.time_scale while net.on.
- Things made with Arts.stand() are copied to the others by themselves. Other temps need a case in put_ghost().
- What is personal is in Net.OWN, everything else in a save belongs to the world. A guest never writes a save file: their things go to the host every 15 seconds and when they leave.
- Spell groups hold at most 14 (the wheel), and the wheel has seven slices now.
- Tests: duo1 with duo2 and duo3 with duo4 are pairs, always run both of a pair. together is the screens. Tests never touch the router. In a test, write files with leave_(): a file opened inline stays open until the function ends.

## Ossify, Hell and the Demon Castle (December 27, 2026)
- biomes.gd: HELL is one place of five cells (bio.hell is the middle, bio.pit its position, bio.pit_yaw the way the castle faces). It is saved. Older worlds get one when they load, at least 750 m from every place they have used (main.known_places). Lava is any land at Biomes.LAVA, sites.burns() is lava inside the castle.
- tyranny.gd: the castle. deal() hands out the rooms from the world's seed (5 x 4 patches, every room reachable: hell3 checks 300 of them), corner() furnishes a quarter of a room by theme, hall() is the throne room and always the same. Works has fires, pools, guards and plan for it. Big buildings are put up a piece a frame (sites.bit_by_bit).
- ossibody.gd is only his model and pose (hand_at, high). OssiBody.figure() is him in one piece, for statues. spiral.gdshader is the eyes.
- ossify.gd is the fight. Everything in it is measured from the middle of the castle. One computer runs him (keeper), says where he is ten times a second ("oss") and announces every attack ("ossact"), which every computer then plays by itself. Each player is only ever hurt by their own computer. If the keeper leaves or falls, the next one carries on.
- fiend.gd: anything of his you can hit. It extends Demon, so spells and weapons already know what to do. Ask f.fat for its size.
- Test parts: ossi hell1 to hell6, hell7 with SAVE= (an older world), and duo5 with duo6.

## Beasts from JC's notebook, the start and the wave (December 27, 2026)
- Tests: tools/test.sh folder eagle1 eagle2 lili sporetail teenster early wave.
- Kit.RECIPES, Sprouts.GROWS and the like: add only at the end. Sprouts.START grows round the crash with dice of its own, so older worlds keep their plants.
- A cloud of spores with pw -1 is a beast's and hurts you; from 0 up it is a player's.
- The free arm of a Wizard is five meshes of its own (`free_arm`), so that it can wave. Limp.wizard puts them back first.
- tools/textures.py runs gui.py at its end. Running it alone used to overwrite newer interface art.

## Flicker (z-fighting)
Vertices snap to screen dots, so two surfaces less than a few centimetres apart trade places. `Geo.sort_flat(arrays)` ranks them (UV2.x = layer, UV2.y = exact depth) and `solid.gdshader` does the rest. Call it on the arrays of anything big before `Geo.finish`; for a flat thing lying on another, `Kit.mat(name, {"plane": 1.0, "lift": 1.0})`. To check: parts `figa` to `figh` in tour.gd. For real fights only, run them in a throwaway copy whose solid.gdshader paints each triangle one flat colour (hash of `VERTEX_ID / 3`) and never discards.

## Fences, paths, lights, paper, glass, ivy (December 27, 2026)
- oldtown.gd is the towns, pubs, mills, graveyards and lighthouses (keys cell + STEP * n, beside the structures of relics.gd). hoard.gd is torn maps, treasure and the light of a lit lighthouse.
- yard.gd. LINES are drawn by dragging (main.act hands the mouse to yard while yard.k is set), SETS are put down with a click, PAPERS and GLASS go on a piece. yard.use() is asked before main.use_item does anything.
- Anything that hangs or stands high needs `t.up = true`, or shaping the land nearby puts it on the ground.
- Anything on legs must go through Beast.walk, or call main.yard.fenced() itself, or fences will not stop it.
- Tests: tools/test.sh folder yard1 yard2 yard3 yard4 yard5.

## Notes, map, broom, stables, kin, fog (December 29, 2026)
- notes.gd, inkmap.gd, broom.gd, stable.gd, kin.gd. What each does is in updates/2026-12-29-jc-notes-map-broom-stables.md.
- Anything that asks `main.mount` should ask `main.broom.riding` too.
- Anything that moves or hurts beasts must leave those with `stall != Vector3.INF` alone.
- A shader that calls fogged() must set v_wp, or it will not link.
- Tests: tools/test.sh folder way1 to way7, and duo7 with duo8 together. nests1, yard1 and the duos can fail when the computer is very busy: run them again on their own first.

## Catching beasts (December 30, 2026)
- pals.gd and moves.gd. What each does is in updates/2026-12-30-jc-catching-beasts.md, the plan is at the end of Vision.md.
- A beast with `uid != ""` belongs to somebody's belt. It is `tame`, but it is not saved with the world, does not go in a stable, and goes away with its player. Anything that loops over tame beasts should skip it unless you mean it.
- `jarred` beasts are inside a jar, `down > 0` ones are knocked out: leave both alone.
- To give another kind its fights: PLUCK, PACE and EASE in pals.gd, LIST and DO and its four functions in moves.gd, a case in gait(), and its look in show.gd's pose(). Animate only body, head and limbs, or friends will not see it. Everything else goes through moves.fx().
- Time runs slowly while the wheel is open, only when you are alone. pals.gd puts it back.
- Net.PROTO is 7.
- Tests: tools/test.sh folder party1 to party6, and duo7 with duo8 together. To measure damage in a test, give the target a high level first: a calm beast's health is held down to what its level allows.
