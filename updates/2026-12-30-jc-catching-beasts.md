# Catching beasts, stage 1 (JC, December 30, 2026)

JC is turning Wizworld into a game about collecting creatures. Survival and everything built so far stays. The whole plan is at the end of Vision.md. This is stage 1 of 5: jars, knockouts, the party, types, and full fights with the Thig, the Goohawk and the Black Lion. Both players need this version: the multiplayer number is now 7. Names, words and numbers are SUGGESTED.

**For the player**
- Four Beast Jars to begin with, also in older worlds. More: Glass Jar + Berries in the cauldron makes two.
- A Thig, Goohawk or Black Lion with no health left is knocked out for ten seconds. Throw a jar then. Hitting it again finishes it. Without a fight there is nearly no chance, a little more from behind. With a jar in hand a coloured light shows the odds. Failing makes it angry.
- Other beasts do not fit in a jar yet.
- Two are out with you, six fit on the belt, the rest live where you put them. None of yours can die. They rest in the jar, fastest by a fire or at home.
- Hold T: the party wheel, with four orders in the middle. Right click there: let it live here. Z: attack what you point at, or come back. E: pet or feed, R: name. Talking to a friend is Enter only now.
- Wild beasts have levels: higher the farther you are from the crash.

**In the code**
- `pals.gd` (`main.pals`): records in `all` (what is saved, "pals" in the save and in Net.OWN), `nodes` for the ones that are out, jars, odds, orders, types, the wheel and the name plates.
- `moves.gd` (`main.pals.moves`): `LIST` has four moves per beast, `DO` the function for each. Wild ones and yours use the same moves.
- Beast has new fields: `uid` (somebody's own, out of its jar), `lv`, `down`, `act`, `grudge`, `jarred`.
- Every hit on a wild beast goes through `pals.land()`, so new damage needs nothing special. Set `main.pals.ty` first if it has a type.

Test parts: party1 to party6, party7 with SAVE= (an older world), and the pair duo7 with duo8.
