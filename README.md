# Any Demon Navi

Use any demon as your navigator in *Shin Megami Tensei V: Vengeance*. The navigator is the partner who walks with you on the field and finds items.

This is a fan-made mod and has nothing to do with the makers of the game.

## Features

- Pick any of the 275 demons in the game, or one added by another mod
- Every demon has its own lines in Japanese, English, Korean, Simplified Chinese and Traditional Chinese. You can write your own too
- Change the size of each demon
- Choose what your navigator finds most
- Your navigator and the sizes are saved in your save data

## Requirements

- Shin Megami Tensei V: Vengeance (Steam, version 1.0.3a)
- [Infinifusion](https://github.com/mugenrei/infinifusion/releases) (tested with 2026.0453)
- [Yayoi MCM](https://github.com/makiyayoi/yayoi-mcm/releases) 1.0.0 or newer, the settings menu (folder name `yayoi-mcm`)

## Installation

1. Install [Infinifusion](https://github.com/mugenrei/infinifusion/releases) (see its own instructions)
2. Put the `any-demon-navi` folder into `Project\Content\Paks\~mods\Infinifusion` in the game folder
3. Do the same with the `yayoi-mcm` folder from Yayoi MCM, if you don't have it yet
4. Restart the game

Press F8 on the field (Da'at). If you see **Any Demon Navi** in the list, it's working.

## Getting started

The mod is off by default, so turn it on first.

1. On the field, press F8 or hold D-pad Right to open Yayoi MCM
2. Select **Any Demon Navi** and turn on **Enabled**
3. Select **Selected Demon**, pick a demon from the list and press Enter (A)

### Settings

| Setting | What it does |
|---|---|
| **Enabled** | Turns the mod on or off. Off brings your original navigator back |
| **Selected Demon** | Opens the list of demons, where you choose your navigator and its size |
| **Item Type** | What the navigator chosen with this mod mostly finds: Supplies, Relics & Macca, Gems, Attack Items, or Relics & Macca (More Battles). It counts from the next find |

### Controls of the list

| | Keyboard and mouse | Gamepad (Xbox names) |
|---|---|---|
| Move one demon | Up / Down, mouse wheel | D-pad Up / Down |
| Previous / next race | Left / Right | D-pad Left / Right |
| Make it your navigator | Enter, click | A |
| Back to your original navigator | R | X |
| Smaller / bigger | F9 / F10 | LB / RB |
| Back to the settings | Backspace, Esc | B |

### Write your own lines

You can replace the lines of any demon except the 25 official navigators, who use their lines from the game.

1. Create a folder `custom` inside the folder `any-demon-navi`
2. In it, create a file named after the language of your game, saved as UTF-8: `en.lua`, `ja.lua`, `ko.lua`, `zh-Hans.lua`, `zh-Hant.lua`, `de.lua`, `es.lua`, `fr.lua`, `it.lua`, `pl.lua`, `pt.lua`, `ru.lua` or `tr.lua`
3. Write your lines like this, and restart the game

```lua
return {
    [58] = { -- Jack Frost
        find = "Looks like something's here.\nWant to check it out?",
        get = "We did it!",                 -- got an item
        encount = "Whoa, enemies!",         -- enemies appeared
        after = "Phew, that was a surprise.", -- after that battle
        skip = "Okay, let's move on.",      -- you did not examine the spot
        rail = "Wow, what a road!",         -- a Magatsu Rail
        bye = "See you!",                   -- farewell
    },
    -- add more demons here in the same way
}
```

The number is the number of the demon. The files in the folder `lang` show it with the name of each demon, and demons added by other mods have it in [brackets] in the list. `\n` starts a new line; keep to 2 lines of about 48 letters. If you leave a scene out, the demon keeps its usual line or uses a shared one. If the mod stops starting, you're probably missing a quote, comma or brace. `infinifusion.log` tells you which line.

## Updating

Close the game, delete the old `any-demon-navi` folder and put the new one there. Your settings are in your save data, so you won't lose them. If you wrote your own lines, back up the `custom` folder first.

## Uninstalling

1. Turn off **Enabled** and close the menu, so that your original navigator comes back
2. Save
3. Close the game and delete the `any-demon-navi` folder from `Project\Content\Paks\~mods\Infinifusion`

If you skip the first two steps, Pixie may appear as your navigator.

## Good to know

- The mod borrows Pixie's place as a navigator. **Item Type** is Supplies at first, which is what Pixie finds
- **Item Type** changes what turns up most, not the places. Other things still turn up, and places that give something only once stay the same
- With Attack Items and Relics & Macca (More Battles), a find turns into a battle more often
- If your game is in a language other than the five above, the lines are in English
- Very big demons are scaled down so that you can see them properly. Go above 100% if you want them bigger
- Demons added by other mods are supported only if they are added through the Infinifusion framework
- Don't use it while Amanozako is with you in the story

## For mod authors

If your mod adds demons, you can give them their own lines: [template/README.md](template/README.md).

## License

[GPL-3.0-only](LICENSE). The folder `template/` is MIT. Copyright (c) 2026 makiyayoi

The game and everything in it belong to their owners.
