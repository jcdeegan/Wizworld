# Working together

JC and Nate each work on Wizworld with their own Claude. These files keep the two from doing the same thing twice. **Both Claudes: read this before you change anything.**

## Before you start
1. `git pull`.
2. Read the newest files in this folder, and both files in `updates/now/`.
3. Check that what you are about to do is not already finished here or claimed by the other person. If it is, stop and tell your person.
4. Write what you are about to do, and which files you expect to change, in your own file: `updates/now/jc.md` or `updates/now/nate.md`. Push that on its own, before the work.

Only ever edit your own file in `updates/now/`.

## When something is finished
1. `git pull` again, and merge. Never overwrite the other person's changes with an older copy, and never force push.
2. Test it.
3. Add one new file here: `YYYY-MM-DD-who-what.md`, for example `2026-12-27-jc-windows-launcher.md`. Never edit somebody else's.
4. Clear the finished work from your file in `updates/now/`, then push everything together.

An update file says: what is new in the game, which files changed, new names (items, recipes, spells, beasts, sounds), what was tested, and anything the other Claude has to know.

## Easy to break when two people work at once
- **Recipes** (`RECIPES` in `kit.gd`): saves remember them by number. Only add at the very end, one result per pair. If both of you added some, keep the ones already on GitHub first and put yours after them. Never reorder.
- **Plants** (`Flora.GROWS`, `populate`): never change the order, for the same reason.
- **Saves**: old worlds must still open. Give anything new a default when it is missing.
- **main.gd, kit.gd, hud.gd and player.gd** are changed by almost everything. Make small edits there and put new things in files of their own.
- **File names** must work on Windows and Mac.
- **Godot 4.5.1** for both of you.

## Who decides what
The plans are in `Vision.md` and `Beasts-and-biomes.md`. Something planned there is not free to start until its owner is agreed: ask your person first.
