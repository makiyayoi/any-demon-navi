-- Gives the lines in the lines folder to Any Demon Navi. Change only the two ids below. The rest can stay as it is.
local ME = "makiyayoi.any-demon-navi-test-lines"         -- the same as id in mod.json
local DEMONS = "makiyayoi.any-demon-navi-test"           -- the id of the mod that adds the demons, the same as in needs of mod.json
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 makiyayoi

local LANGUAGES = { "ja", "en", "ko", "zh-Hans", "zh-Hant", "de", "es", "fr", "it", "pl", "pt", "ru", "tr" }

-- The number of a demon can differ on each computer, so ask the mod that adds it.
local function number_of(name)
    local ok, number = pcall(infinifusion.mod(DEMONS).demon_number, name)
    if ok and math.type(number) == "integer" then return number end
    infinifusion.log(("no demon %s in %s: %s"):format(tostring(name), DEMONS, tostring(number)))
end

local given = false
infinifusion.tick.on(function()
    if given then return end
    given = true
    local lines = {}
    for _, code in ipairs(LANGUAGES) do
        local ok, got = pcall(require, "lines." .. code)
        if ok and type(got) == "table" then
            lines[code] = {}
            for name, scenes in pairs(got) do
                local number = number_of(name)
                if number then lines[code][tostring(number)] = scenes end           -- between mods, keys are texts
            end
        elseif ok then infinifusion.log("lines/" .. code .. ".lua must be return { ... }")
        elseif not tostring(got):find("has no file", 1, true) then infinifusion.log(tostring(got)) end
    end
    infinifusion.mod("makiyayoi.any-demon-navi").add_lines(ME, lines)
end)
