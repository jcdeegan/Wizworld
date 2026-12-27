# New beasts, a livelier start, a real wave (JC, December 27, 2026)

Both players need this version: the multiplayer number is now 3.

**Beasts:** Mullet Eagle, Lili, Sporetail (working name, JC has not named it) and Teenster. Looks in looks.gd, behavior in wild.gd (functions `eagle`, `lili`, `sporetail`, `teenster`), homes in `LIVES` in herd.gd.
**Spells:** By Your Side (takes you to another player), Party in the Back, Lilypad, Sporecloud, Squeaky Clean. The last four are in a new group, From beasts.
**Items:** Proud Feather, Mullet, Eagle Statue, Sky Tonic, Lili Vine, Spore Sac, Clean Gel, Spore Jar, Slippery Jar, Lily Table. All recipes were added at the end of `RECIPES`.
**Poison:** `arts.poison(seconds)`. It wears you down but never kills. `arts.wash()` takes it off.
**Wave:** H waves. Your own hand comes up, and others see your arm wave. E on a friend with empty hands also waves. `Wizard.wave()`, `Player.wave()`.
**You could make this now:** a card slides in when you pick up the last thing you needed for a station, or for something at a station you own. Once per thing. `think_of()` in main.gd, `idea()` in hud.gd.
**The start:** more plants within 95 m of the crash (`Sprouts.START`), more small animals, Thigs, fairies and one Teenster nearby.

Next from JC's list of ideas, please leave these to JC's Claude: see updates/now/jc.md.

## Flickering surfaces (z-fighting)
- `Geo.sort_flat` finds every pair of surfaces in a structure that lie within 3.5 cm of each other and decides which is on top (stored in UV2). `solid.gdshader` then uses exact depths for them. New structures made through `Relics.raise` get this for free.
- Walls, floors and roofs you build use exact depths too (the `plane` option in `build.gd`).
- Checked in the school, church, shack, ships, treehouse, outhouse, drowned castle, demon castle, a built house and the crash. Test parts: `flat`, `figa` to `figh`.
