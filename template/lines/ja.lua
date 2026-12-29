-- Japanese lines. my_mod_mira is the "name" of the demon in the JSON file of the mod that adds it
-- \n starts a new line. Keep to 2 lines of about 24 characters. Scenes you leave out use shared lines
return {
    ["my_mod_mira"] = { -- name of the demon
        find = "ここに何かあるみたい\n調べてみる？", -- found something
        get = "やったね！", -- got it
        encount = "わっ、敵だよ！", -- enemies appear
        after = "ふう、びっくりした", -- after a battle
        skip = "じゃあ、先に行こう", -- not examined
        rail = "わあ、すごい道！", -- Magatsu Rail
        bye = "またね！\n龍穴で待ってるよ", -- farewell
    },
    -- add more demons here in the same way
}
