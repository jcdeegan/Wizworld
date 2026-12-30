# Field notes, ink map, broom, stables, beasts among themselves, morning fog (JC, December 29, 2026)

Picks 65, 79, 81, 106, 124 and 125 from Wizworld-ideas.md. Both players need this version: the multiplayer number is now 6. Names and sentences are SUGGESTED. The trophy wall (92) is set aside for now.

**Field notes (`notes.gd`):** they write themselves: brews, things made, spells, beasts, places, water and sky. Ribbons on the left are the chapters. Search also finds your own words. You can draw and type on every page. `notes.learn(key, more)` adds a line. Pages are kept in `pages`, the log in `pages["log"]`. Older worlds fill in what is already known, without days.

**Ink map (`inkmap.gd`, `main.inkmap`):** Hobby Table, 4 Reed Fiber and 3 Berries. M opens it. It draws the land as you explore, on other threads. Click to put down one of eight marks, name it, let it lead you, right click to rub it out. Pin it to the screen at any place and size. It never shows anything alive. Each player has their own ("map" in Net.OWN).

**Broom (`broom.gd`, `main.broom`):** Hobby Table, 4 Wood, 6 Reed Fiber, 1 Rope, 1 Crystal. Left click gets on, right click changes how it looks (`look.broom`). `riding` counts like `mount` wherever riding matters. Bit 4096 of a friend's flags means they are flying.

**Stable (`stable.gd`, `main.stable`):** Woodbench plan. Three stalls. E leads your nearest beast in or lets it out. The place is kept on the beast (`beast.stall`, Vector3.INF for none), so it is saved and sent with it. In a stall it cannot be hurt. An elk that rested runs faster for a while. Without the stable, the beasts walk free.

**Beasts among themselves (`kin.gd`, `main.kin`):** `WAYS` says who fights, hunts, plays or washes whom. It only steers (`goal`, `think`, `hurry`). Nobody loses health. Beasts that belong to somebody are left alone.

**Morning fog:** the global shader value `mist` (height, thickness, softness, time), used in `fogged()` in ps1.gdshaderinc and set by `mist()` in main.gd. Every shader that calls fogged() must set v_wp in its vertex part. Some mornings have none. `thick_today()` is the same on every computer.

Test parts: way1 to way7, and the pair duo7 with duo8.
