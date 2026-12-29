-- Tables for demons that other mods add
return {
    -- Demon numbers that the game does not use. An added demon gets one of these (from Demon IDs in the documentation of Infinifusion)
    free = {
        { 541, 549 }, { 599, 600 }, { 631, 640 }, { 642, 642 }, { 644, 649 }, { 651, 680 }, { 694, 699 },
        { 702, 704 }, { 787, 789 }, { 791, 800 }, { 894, 895 }, { 900, 909 }, { 914, 920 }, { 949, 957 },
        { 981, 1000 }, { 1003, 1100 }, { 1149, 1149 }, { 1163, 1200 },
    },
    -- Dialogue files that lend room for the lines of added demons, one for each: a folder and the files in it. main.lua puts those of the 25 official navigators first.
    -- The last two groups are the garden and negotiation talks for each way of speaking.
    hosts = {
        { "/Game/Blueprints/Gamedata/BinTable/Garden/Unique/",
          "GardenMsg_0071_Lilith", "GardenMsg_0364_Tao", "GardenMsg_0365_Tao", "GardenMsg_0366_Yoko",
          "GardenMsg_1150_Yuduru1", "GardenMsg_1151_Ichiro", "GardenMsg_1152_Tao1", "GardenMsg_1153_Yuduru2",
          "GardenMsg_1154_Tao2", "GardenMsg_1155_Tao3", "GardenMsg_1156_Tao4", "GardenMsg_1157_Yoko1",
          "GardenMsg_1158_Yoko2", "GardenMsg_1159_Yoko3", "GardenMsg_1160_Yoko4", "GardenMsg_1161_Hitoshura",
          "GardenMsg_1162_Yuduru3",
        },
        { "/Game/Blueprints/Gamedata/BinTable/Garden/SpeechType/",
          "GardenSpeechMsg_001_Boy", "GardenSpeechMsg_002_Young", "GardenSpeechMsg_003_Hero", "GardenSpeechMsg_005_Gentle",
          "GardenSpeechMsg_006_Ijin", "GardenSpeechMsg_007_Oldman", "GardenSpeechMsg_008_Girl", "GardenSpeechMsg_009_Gal",
          "GardenSpeechMsg_010_Lady", "GardenSpeechMsg_011_Witch", "GardenSpeechMsg_012_Beast", "GardenSpeechMsg_013_Heeho",
          "GardenSpeechMsg_014_Kaijin", "GardenSpeechMsg_016_Kayano", "GardenSpeechMsg_019_Mermaid", "GardenSpeechMsg_032_Tao",
          "GardenSpeechMsg_033_Hayataro", "GardenSpeechMsg_034_Abdiel", "GardenSpeechMsg_036_Joka", "GardenSpeechMsg_037_Lahmu",
          "GardenSpeechMsg_038_Fionn", "GardenSpeechMsg_043_Zeus", "GardenSpeechMsg_044_Khons", "GardenSpeechMsg_048_Ishtar",
          "GardenSpeechMsg_049_Ithunn", "GardenSpeechMsg_051_Artemis", "GardenSpeechMsg_056_Inanna", "GardenSpeechMsg_057_Demeter",
          "GardenSpeechMsg_062_Mother", "GardenSpeechMsg_067_Hells", "GardenSpeechMsg_082_Amano", "GardenSpeechMsg_083_Hero_Wa",
          "GardenSpeechMsg_084_Gal_Wa", "GardenSpeechMsg_087_Madame", "GardenSpeechMsg_088_Fiend", "GardenSpeechMsg_091_Dagda",
          "GardenSpeechMsg_092_Kresnik", "GardenSpeechMsg_093_Anansi", "GardenSpeechMsg_100_Amabie", "GardenSpeechMsg_101_Lilith",
          "GardenSpeechMsg_102_Agrat", "GardenSpeechMsg_103_Naamah", "GardenSpeechMsg_104_Eisheth", "GardenSpeechMsg_105_Tao_Human",
          "GardenSpeechMsg_106_Yuduru", "GardenSpeechMsg_107_Ichiro", "GardenSpeechMsg_108_Yoko_Human", "GardenSpeechMsg_109_Yoko",
          "GardenSpeechMsg_110_Hitoshura", "GardenSpeechMsg_111_Konohanasakuya",
        },
        { "/Game/Blueprints/Gamedata/BinTable/Devil/",
          "DevilMsg_Abdiel", "DevilMsg_Abdiel_II", "DevilMsg_Agrat", "DevilMsg_Alice",
          "DevilMsg_Amabie", "DevilMsg_Amano", "DevilMsg_Amon", "DevilMsg_Anahita",
          "DevilMsg_Ananisi", "DevilMsg_Angel", "DevilMsg_Arioch", "DevilMsg_Artemis",
          "DevilMsg_Beast", "DevilMsg_Beelzebub", "DevilMsg_Bishamon", "DevilMsg_Black",
          "DevilMsg_Boy", "DevilMsg_Cleo", "DevilMsg_Cuchulainn", "DevilMsg_Dagda",
          "DevilMsg_Daisoujou", "DevilMsg_Danu", "DevilMsg_Demeter", "DevilMsg_Eisheth",
          "DevilMsg_Fiend", "DevilMsg_Fionn", "DevilMsg_Gabriel", "DevilMsg_Gal",
          "DevilMsg_Gal_Wa", "DevilMsg_Gentle", "DevilMsg_Girl", "DevilMsg_Hayataro",
          "DevilMsg_Heeho", "DevilMsg_Hells", "DevilMsg_Hero", "DevilMsg_Hero_Wa",
          "DevilMsg_Hitoshura", "DevilMsg_Ichiro", "DevilMsg_Ijin", "DevilMsg_Inanna",
          "DevilMsg_Ishtar", "DevilMsg_Ithunn", "DevilMsg_Jikoku", "DevilMsg_Joka",
          "DevilMsg_Kaijin", "DevilMsg_Kayano", "DevilMsg_Khons", "DevilMsg_KhonsRa",
          "DevilMsg_Konohanasakuya", "DevilMsg_Koumoku", "DevilMsg_Kresnik", "DevilMsg_Lady",
          "DevilMsg_Lahmu", "DevilMsg_Lilith", "DevilMsg_Loupgarou", "DevilMsg_Madame",
          "DevilMsg_Mansemat", "DevilMsg_Mara", "DevilMsg_Maria", "DevilMsg_Masakado",
          "DevilMsg_Matador", "DevilMsg_Mephisto", "DevilMsg_Mermaid", "DevilMsg_Metatron",
          "DevilMsg_Mikael", "DevilMsg_Mother", "DevilMsg_Naamah", "DevilMsg_Nahobiho",
          "DevilMsg_Odin", "DevilMsg_Oldman", "DevilMsg_Onyankopon", "DevilMsg_Pale",
          "DevilMsg_Raphael", "DevilMsg_Red", "DevilMsg_Rucifer", "DevilMsg_Sandal",
          "DevilMsg_Satan", "DevilMsg_Scathacha", "DevilMsg_Shiva", "DevilMsg_Sukuna",
          "DevilMsg_Surt", "DevilMsg_Tao", "DevilMsg_Tao_Human", "DevilMsg_Trumpeter",
          "DevilMsg_Turbo", "DevilMsg_Uriel", "DevilMsg_Vasuki", "DevilMsg_White",
          "DevilMsg_Witch", "DevilMsg_Yoko", "DevilMsg_Yoko_Human", "DevilMsg_Young",
          "DevilMsg_Yuduru", "DevilMsg_Zeus", "DevilMsg_Zocho",
        },
    },
    -- when the demon it is based on is not known
    unknown = { style = "gentle", me = "私", you = "あなた" },
    -- The 25 official navigators are not in voices.lua, so this sets how demons based on them speak
    voices = {
        [23] = { style = "lady", me = "私", you = "あなた" }, -- イズン
        [35] = { style = "hero", me = "私", you = "君" }, -- フィン・マックール
        [38] = { style = "girl", me = "わたし", you = "あなた" }, -- アマノザコ
        [44] = { style = "boy", me = "オイラ", you = "キミ" }, -- アガシオン
        [57] = { style = "heeho", me = "オイラ", you = "キミ" }, -- ジャックランタン
        [59] = { style = "girl", me = "わたし", you = "あなた" }, -- ピクシー
        [60] = { style = "heeho", me = "オイラ", you = "キミ" }, -- ナホビホ
        [67] = { style = "gal", me = "あたし", you = "あんた" }, -- リリム
        [77] = { style = "oldman", me = "ワシ", you = "オヌシ" }, -- マーラ
        [114] = { style = "beast", me = "オレサマ", you = "オマエ" }, -- アイトワラス
        [128] = { style = "boy", me = "オイラ", you = "キミ" }, -- チロンヌプ
        [144] = { style = "beast", me = "オレサマ", you = "オマエ" }, -- バグス
        [147] = { style = "kaijin", me = "オレ様", you = "オマエ" }, -- モスマン
        [191] = { style = "madame", me = "私", you = "あなた" }, -- キュベレ
        [214] = { style = "boy", me = "オイラ", you = "キミ" }, -- スクナヒコナ
        [273] = { style = "kaijin", me = "オレ様", you = "オマエ" }, -- デカラビア
        [280] = { style = "noble", me = "私", you = "そなた" }, -- ヤタガラス
        [289] = { style = "girl", me = "わたし", you = "あなた" }, -- モー・ショボー
        [295] = { style = "queen", me = "妾", you = "ヌシ" }, -- クレオパトラ
        [304] = { style = "lady", me = "私", you = "あなた" }, -- マーメイド
        [316] = { style = "kaijin", me = "オレ様", you = "オマエ" }, -- イッポンダタラ
        [333] = { style = "girl", me = "わたし", you = "あなた" }, -- カハク
        [355] = { style = "girl", me = "わたし", you = "あなた" }, -- アリス
        [356] = { style = "young", me = "オレ", you = "オマエ" }, -- ヘルズエンジェル
        [387] = { style = "lady", me = "私", you = "あなた" }, -- アマビエ
    },
}
