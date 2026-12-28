# Old places (JC, December 27, 2026)

Picks 47, 51 and 63 from Wizworld-ideas.md. Both players need this version: the multiplayer number is now 5. Names and sentences are SUGGESTED.

**Buildings (`oldtown.gd`, class Oldtown):** empty houses, pubs, windmills, graveyards and lighthouses. A town is a well with streets to seven to nine of them. Nobody lives there and nothing is explained. Any of them can be made into a home. Their look follows the land they stand in.

- They stand next to what relics.gd puts in a patch, never instead of it, so older worlds keep every structure they had. Their keys are `cell + (Oldtown.STEP * n, 0)` in `sites.plans` and `sites.state`. n = 1 is the well of a town, or the one lone building.
- `Oldtown.wants(bio, cell)` says what a patch gets. Towns keep far apart, and `first_town()` makes sure one is within reach of the crash site.
- A plan may have `reach` (how far the ground is known), `ways` (doors of the town), `town` and `land`.
- `w.spins` in works.gd: anything the wind turns, such as the sails.
- `w.steps()` now always makes a ramp. A ledge of a few centimetres used to stop you at some older doors.

**Lighthouse:** three ladders up. The lamp takes 1 Torch and 1 Crystal. `state[c].lit` holds where the light is. The beam (`beacon.gdshader`) is not touched by fog and can be seen from over a kilometre away at night.

**Treasure (`hoard.gd`, class Hoard, `main.hoard`):** Torn Map Pieces lie in old trunks, in lighthouses and at town wells. Hold three and left click to make a Treasure Map. The map draws the real land. Go to the cross, press E five times, open the chest. One treasure at a time. It is kept in `sites.state` under `Hoard.key(n)`, so it is saved and shared like any old trunk.

Also: the bulb of the Hanging Lantern glows now.

Test parts: old1 to old9, and the pair duo1 with duo2 digs up a treasure together.
