# ConsumaBar

**The best consumable you can use, one button each.** ConsumaBar looks in your bags and shows only the best food, water, health potion, mana potion and bandage you can use right now. Click to use it, or bind a key.

For **WoW: Forever** (Interface 16001). Works on its own, and becomes a **Daylight UI plugin** with its own settings page when Daylight UI is installed.

## What it does

- **Best item per category.** Food, water, health potion, mana potion, bandage and buff food each get one button, always the highest-value item you can use at your level. When you run out, the button disappears.
- **Nothing to update.** Items are recognised from their class and tooltip text, not from a hard-coded list, so new Forever items work as soon as they are in your bags.
- **Mages.** Conjured food and water come first. With none left in your bags, the button turns into the Conjure Food / Conjure Water spell, using your highest rank.
- **Buff food by talent tree.** Forever has one talent tree per class, so ConsumaBar reads where your points are (for example, Arcane) and prefers the "Well Fed" food whose buff fits that tree: Intellect first for an Arcane mage, spell power first for Fire and Frost, and so on. You can set the priority by hand instead.
- **Other buffs.** Stat items that are not "Well Fed" food (a stat-boosting drink, for example) have their own optional category, off by default.
- **Key bindings** for every button (Options > Key Bindings > AddOns > ConsumaBar), with the key shown on the button.
- **Cooldowns and counts** on every button.

## Look and layout

- **Daylight UI look:** with Daylight UI installed, the buttons use its borders, font and colors, and follow its look settings.
- **Size follows an action bar:** pick a Daylight UI action bar and the buttons match its size and spacing, or set the size yourself.
- **Move it anywhere** with `/dui unlock` (grid and magnets), or with the built-in handle when Daylight UI is not installed.
- **Fade:** never, out of combat, in combat or always, with the mouse over the bar making it opaque.
- **Order and visibility:** choose which categories show and in what order. The default is food, water, buff food, health potion, mana potion, bandage.
- Horizontal or vertical.

## Settings

With Daylight UI: **Plugins > ConsumaBar** in the Daylight UI options window.
Without it, use slash commands (`/cbar`, or `/consumabar`):

| Command | What it does |
|---|---|
| `/cbar size 40`, `/cbar spacing 4`, `/cbar vertical` | Button size, spacing, orientation |
| `/cbar follow main`, `/cbar follow off` | Follow a Daylight UI action bar's size, or not |
| `/cbar fade ooc` (never, ooc, combat, always), `/cbar alpha 0.35` | Fade |
| `/cbar toggle <category>`, `/cbar order food,water,...` | Categories and their order |
| `/cbar stats intellect,spellpower,spirit` or `/cbar stats auto` | Buff food stat priority |
| `/cbar keys` | Show or hide the key text on the buttons |
| `/cbar unlock`, `/cbar lock` | Move the bar (without Daylight UI; with it, use `/dui unlock`) |
| `/cbar spec` | Show the detected talent tree and stat priority |
| `/cbar scan` | Show how each consumable in your bags was classified |
| `/cbar dump <item ID>` | Show an item's raw tooltip lines |
| `/cbar refresh` | Re-read your bags and talents |
| `/cbar probe`, `/cbar probe2`, `/cbar probe3` | Diagnostics for bug reports |

With Daylight UI's settings page active, the setting commands only point you to that page; everything else works the same.

## Installation

Extract the `ConsumaBar` folder into `_forever_/Interface/AddOns`, then `/reload`.

## Notes and limits

- **English client only for now.** Item classification reads tooltip text; the patterns live in `Locales/enUS.lua` and can be translated. Other languages are welcome as contributions.
- The buttons can only change out of combat (they are secure buttons), so a new item appears when the fight ends.
- Default stat priorities for classes other than mage are a first draft. Change them in the options, or tell me what is wrong.

## Feedback

Found an item that is classified wrong? Run `/cbar dump <item ID>` and `/cbar scan`, and post the output in the comments or on [GitHub](https://github.com/bsides/consumabar/issues). A short list of what you carry plus that output helps a lot. For bigger problems, `/cbar probe` collects what your client supports.

## License

MIT. See `LICENSE`.

*Not affiliated with or endorsed by Blizzard Entertainment or the Daylight UI authors. Daylight UI integration uses its public API only.*
