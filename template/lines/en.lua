-- English lines. my_mod_mira is the "name" of the demon in the JSON file of the mod that adds it
-- \n starts a new line. Keep to 2 lines of about 48 letters. Scenes you leave out use shared lines
return {
    ["my_mod_mira"] = { -- name of the demon
        find = "Looks like something's here.\nWant to check it out?", -- found something
        get = "We did it!", -- got it
        encount = "Whoa, enemies!", -- enemies appear
        after = "Phew, that was a surprise.", -- after a battle
        skip = "Okay, let's move on.", -- not examined
        rail = "Wow, what a road!", -- Magatsu Rail
        bye = "See you!\nI'll be at the leyline fount.", -- farewell
    },
    -- add more demons here in the same way
}
