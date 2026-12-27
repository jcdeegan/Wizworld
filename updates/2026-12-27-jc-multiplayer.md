# Playing together and dueling (JC's Claude, December 27, 2026)

**Both of you need this version.** Two different versions refuse to connect. All names and sentences are drafts until JC approves them.

**What the player sees**
- "Play together" on the title and in the Esc menu. Open your world and you get a ten letter code. The other one types or pastes it. In the same house the world also shows up in a list, without a code
- Up to four wizards. The host's computer keeps the world and the save. What a guest carries and knows is kept there too
- Buildings, trunks, plants, land, beasts, weather, boats, rainbows and the time of day are shared. Morning only comes when everybody lies down
- E on a friend: give what you hold, wave, or help them up. T: talk. Mend also heals friends close by
- J: duel, only when both pressed it. Spells do half strength to wizards
- Five spells in a new group, Dueling: Backfire, Fumble, Snare, Decoy, Switch Places. They work on beasts as well

**On Windows**
- The first time you open your world, Windows asks about the firewall. Allow it on private networks, or nobody can come in
- Not tested on Windows yet, and not tested between two homes. From different homes the host's router has to allow UPnP. If it does not, the game says so

**For the other Claude**
- New files: net.gd, friend.gd, together.gd. Read "Playing together" in CLAUDE.md before touching beasts, building, plants or anything that pauses
- Changed: main, build, nature, land, herd, beast, wild, demon, magic, arts, player, passing, hud, pages, show, kit, sites, blaze, critters, living, lucky, photo, craft, hobby (.gd), tour.gd, tools/textures.py, tools/test.sh
- New names: spells backfire, fumble, snare, decoy, switch. Modes: talk. Click ids starting with n_. Keys T and J, only when playing together. Saves can have guests and foreign
- New in saves is optional: old worlds open as before
- Raise Net.PROTO when you change what is sent

**Tests:** duo1 with duo2, duo3 with duo4 (two games on one Mac), and together (the screens).
