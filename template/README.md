# Template for the lines of demons you add

If your mod adds demons, you can use this to give them their own lines in Any Demon Navi.

First add this line to `main.lua` of the mod that adds the demons (make the file if there is none). The number of a demon can differ
on each computer, and this finds it by name. That mod still works without Any Demon Navi.

```lua
infinifusion.offer("demon_number", function(name) return infinifusion.id(name) end)
```

Then make the mod with the lines.

1. Copy this `template` folder and rename it (such as `my-demons-lines`)
2. Change `id` (`author.mod`, unique) and `name` in `mod.json`, and in `needs` change `author.my-demons` to the id and version of the mod that adds the demons
3. Set `ME` and `DEMONS` in `main.lua` to the same two ids
4. Write the lines in `lines/en.lua` and other languages (UTF-8). `my_mod_mira` is the `"name"` in the JSON file of the mod that adds the demon. Delete the files you do not need
5. Put the folder where the other mods are (`~mods\Infinifusion`) and restart the game

The file for the language of the game is used. Without one, the shared lines of Any Demon Navi in that language come first
(Japanese, English, Korean, Chinese), then your English lines, then the shared English ones. Only demons added by mods work.
Lines that players write in their `custom` folder win over yours. Release this separately from the mod with the demons, because it won't start
without Any Demon Navi.

`template/` is MIT, so your mod can have any license.

| Scene | When it is spoken |
|---|---|
| `find` | A spot with something was found |
| `get` | You got an item |
| `encount` | Enemies appeared |
| `after` | After that battle |
| `skip` | You did not examine the spot |
| `rail` | A Magatsu Rail |
| `bye` | Farewell, when you change your navigator |

If a demon is not found, `infinifusion.log` says `no demon ...`. A mistake in a file only stops this mod, and the log names the file and the line.
