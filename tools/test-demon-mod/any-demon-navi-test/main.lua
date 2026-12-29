-- Tells other mods the number of a demon of this mod, by its "name" in the JSON file.
infinifusion.offer("demon_number", function(name) return infinifusion.id(name) end)
