-- Any Demon Navi {VERSION}
-- Borrows Pixie's place as a navigator to bring along any demon.
-- The settings and the list of demons are on the screen of yayoi-mcm (menu.lua).
local LIST = require "demons"

local SLOT = "E_NAVI_DEVIL_DEV059_PIXIE"
local NONE = "E_NAVI_DEVIL_NONE"
local VOICE = "/Game/Sound/CueSheet/Devil/Devil_vo/"

local save = infinifusion.save
local by_id = {}
local by_sound = {}                 -- voice number -> demon. Used to find what an added demon is based on
for i, row in ipairs(LIST) do
    local d = { index = i, id = row[1], race = row[2], name = row[3], scale = row[5], walk = row[6], official = row[7] }
    local line = row[7] and "14" or "23"      -- the official navigators have voices of their own
    local file = row[4]:sub(1, 6) .. "_vo_" .. line
    d.sound = row[4]
    d.voice = VOICE .. row[4] .. "/" .. file .. "." .. file
    LIST[i] = d
    by_id[d.id] = d
    local number = tonumber(d.sound:match("^dev(%d+)"))
    by_sound[number] = by_sound[number] or d
end

local chosen                        -- the demon called now. With nil nothing is replaced
local sizes = require "sizes"       -- size of each demon (%)
local cap = require "cap"           -- upper limit of the size at 100%
local previous = NONE               -- the navigator before replacing
local off = true                    -- whether Enabled is off. Off until yayoi-mcm gives the value (switch below applies it)
local item_kind = 2                 -- what the navigator mostly finds, 1 to 5 (menu.lua). 2 is Pixie's own
local resting                       -- id of the demon that was called when switched off. Called again when switched on
local settle = 0                    -- after loading, seconds left to wait for the on / off of that save from yayoi-mcm
local spawned_id                    -- the demon id last given to the game
local last = 59                     -- id of the demon called last. The list starts there
local check_after_load = false
local wanted                        -- a demon id from the save that is not in the list yet
local prepare                       -- prepares the voice, size and dialogue of an added demon (defined below)

local function is_slot(value) return tostring(value):find("DEV059_PIXIE", 1, true) ~= nil end
local function is_none(value) return value == nil or tostring(value):find("NAVI_DEVIL_NONE", 1, true) ~= nil end
-- The factor set by the player. The real size is this times the factor of the limit (cap_of).
local function factor_of(d) return sizes.get(d.id) / 100 end

---------------------------------------------------------------- replacing figure, voice and size

smtvv.map_data.GetNaviDevilID_FromEnum.on("post", function(call)
    if chosen and is_slot(call.naviDevil) then call.ReturnValue = chosen.id end
end)

smtvv.navi_devil_data.GetNaviDevilData_FromEnum.on("post", function(call)
    if chosen and is_slot(call.devilEnum) then call.ReturnValue = { m_DevilID = chosen.id, m_ExcavateType = item_kind } end
end)

-- The game asks this each time the navigator finds something, with the number of Pixie or of the chosen demon.
-- m_ExcavateType picks one of 5 lists of finds for the same place (see Item Type in menu.lua). It is not kept in the save.
-- Demons that are not official navigators are not in the table, so answer with Pixie's abilities.
smtvv.navi_devil_data.GetNaviDevilData_FromDevilID.on("post", function(call)
    if not chosen or call.DevilID ~= 59 and call.DevilID ~= chosen.id then return end
    if call.ReturnValue.m_DevilID == 0 then
        call.ReturnValue = { m_DevilID = chosen.id, m_AddItemRate = 10, m_ExcavateType = item_kind, m_OpenFlag = 553 }
    else
        call.ReturnValue = { m_ExcavateType = item_kind }
    end
end)

unreal.class("/Game/Blueprints/Map/Gimic/Daath/NaviDevil/BP_NaviDevilCtrl.BP_NaviDevilCtrl_C")
    .GetDevilID_FromEnum.on("post", function(call)
        if not is_slot(call.naviDevil) then return end
        if chosen then call.DevilID = chosen.id end
        spawned_id = chosen and chosen.id or 59
    end)

local function param_for(d)
    prepare(d)
    local change = { GoVoice = d.voice or infinifusion.null, Scale = d.scale + 0.0 }
    if d.official then
        change.OnGround = d.walk
        change.BasePosition = d.official.base
        if d.official.mesh then change.MeshOffsetEnable, change.MeshOffeset = true, d.official.mesh end
    elseif d.walk then
        change.OnGround = true
        change.BasePosition = { X = -60, Y = 70, Z = 0 }
        change.MovingTrace_HalfHeight, change.MovingTrace_OffsetZ = 60, 40
    else
        change.OnGround = false
        change.BasePosition = { X = -40, Y = 70, Z = 20 }
    end
    return change
end

local follower                      -- the component that moves the current navigator (used to adjust the size)

for i, path in ipairs {
    "/Game/Blueprints/Map/Move/BPC_CharaFollower.BPC_CharaFollower_C",
    "/Game/Blueprints/Map/Gimic/Daath/BP_NaviDevilGimmick_IgnorePause.BP_NaviDevilGimmick_IgnorePause_C",
} do
    unreal.class(path).GetNaviParam.on("post", function(call)
        if not chosen then return end
        for key, value in pairs(call.Param) do
            if tostring(key):find("^NaviType") then
                if is_slot(value) then
                    call.Param = param_for(chosen)
                    if i == 1 then follower = call.self end
                end
                return
            end
        end
    end)
end

---------------------------------------------------------------- replacing the dialogue

local FILES = require "files"
local VOICES = require "voices"
local GARDEN = "/Game/Blueprints/Gamedata/BinTable/Garden/Unique/"
local NAVI = "/Game/Blueprints/Gamedata/BinTable/Map/NaviDevilMessage/"
local LANG, CUSTOM = {}, {}
for _, code in ipairs { "ja", "en", "ko", "zh-Hans", "zh-Hant" } do LANG[code] = require("lang." .. code) end
local CODES = { "ja", "en", "ko", "zh-Hans", "zh-Hant", "de", "es", "fr", "it", "pl", "pt", "ru", "tr" }

-- scene, its name in the game, voice number (71 glad, 72 very glad, 76 thinking, 77 timid, 78 calling out, 79 inviting)
local SCENES = {
    { "find", "Navi_CheckGimmick", 78 }, { "get", "Navi_Get", 71 }, { "encount", "Navi_Encount", 77 },
    { "after", "Navi_EncountEnd", 77 }, { "skip", "Navi_NotCheck", 76 }, { "rail", "Navi_FoundCoaster", 72 },
    { "bye", "Navi_GoodBye", 79 },
}

local SCENE = {}
for _, scene in ipairs(SCENES) do SCENE[scene[1]] = true end

-- Takes the usable lines from got, { [demon id] = { [scene] = text } }, and logs what is left out. where names the source in the log.
-- Ids may be texts, because a table from another mod has no other keys. allowed(id) gives the reason why a demon is left out, or nil.
local function check_lines(where, got, allowed)
    local lines, count = {}, 0
    for key, own in pairs(got) do
        local id = math.tointeger(tonumber(key))
        local why = not id and "not a demon number" or type(own) ~= "table" and "not { scene = text }" or allowed and allowed(id)
        if why then infinifusion.log(("%s: skipped: %s (%s)"):format(where, tostring(key), why))
        else
            lines[id], count = {}, count + 1
            for scene, text in pairs(own) do
                if SCENE[scene] and type(text) == "string" and text ~= "" then lines[id][scene] = text
                else infinifusion.log(("%s: skipped: [%d] %s"):format(where, id, tostring(scene))) end
            end
        end
    end
    infinifusion.log(("%s: %d demons"):format(where, count))
    return lines
end

-- Lines written by the player, custom/ja.lua and so on (optional). How to write them: README.md.
local function read_custom(code)
    local file = "custom/" .. code .. ".lua"
    local ok, got = pcall(require, "custom." .. code)
    if not ok then
        if not tostring(got):find("has no file", 1, true) then infinifusion.log(file .. ": " .. tostring(got)) end
        return {}
    end
    if type(got) ~= "table" then infinifusion.log(file .. ": must be return { ... }"); return {} end
    return check_lines(file, got)
end
for _, code in ipairs(CODES) do CUSTOM[code] = read_custom(code) end

local AUTHORS = {}                  -- lines from other mods for the demons they add { { who = mod id, lines = { [code] = { [demon id] = ... } } } }

-- The line that another mod gives, or nil. The mod that came first wins.
local function author_line(code, id, scene)
    for _, author in ipairs(AUTHORS) do
        local own = author.lines[code] and author.lines[code][id]
        if own and own[scene] then return own[scene] end
    end
end

-- One text per language. The game takes default for a language that has none, so a demon always says something:
-- the lines for the language of the game (see line_of), then the English ones.
local function by_language(pick, head)
    local value = {}
    for _, code in ipairs(CODES) do
        local text = pick(LANG[code], code)
        if text then value[code] = head .. text end
    end
    value.default = value.en
    return { { ["$type"] = "text", value = value } }
end

-- Looks for the player's lines first, then those of the mod that adds the demon, the demon's own here, and those for its way of speaking.
local function line_of(lines, code, id, voice, scene)
    local own = CUSTOM[code][id] and CUSTOM[code][id][scene] or author_line(code, id, scene)
    if not own and lines then
        own = lines[id] and lines[id][scene] or lines.styles[voice.style] and lines.styles[voice.style][scene]
    end
    return own and (own:gsub("{i}", voice.me):gsub("{u}", voice.you))
end

-- Adds the navigator lines of demon d to the dialogue file asset and gives the place of that dialogue.
local function put_lines(d, voice, asset, file)
    asset = asset .. file
    for _, scene in ipairs(SCENES) do
        local head, page = "<chara " .. d.id .. ">\n", { Name = tostring(d.id) }
        if d.sound then
            local sound = d.sound:sub(1, 6) .. "_vo_" .. scene[3]
            head = head .. "<voice " .. sound .. ">\n"
            page.Voice, page.Cue = sound, VOICE .. d.sound .. "/" .. sound .. "." .. sound
        end
        smtvv.script_message { asset = asset, label = scene[2], set = {
            MessageTextPages = by_language(function(lines, code) return line_of(lines, code, d.id, voice, scene[1]) end, head),
            MessagePageData = { page },
        } }
    end
    for label, key in pairs { Navi_CheckGimmick_Yes = "yes", Navi_CheckGimmick_No = "no" } do
        smtvv.script_message { asset = asset, label = label,
                               set = { MessageTextPages = by_language(function(lines) return lines and lines[key] end, "") } }
    end
    return asset .. "." .. file
end

local function add_lines(d, voice, asset, file) d.talk = put_lines(d, voice, asset, file) end

-- Adds the navigator lines to the garden dialogue file of each demon.
for id, voice in pairs(VOICES) do add_lines(by_id[id], voice, GARDEN, FILES[id]) end
for _, d in ipairs(LIST) do         -- an official navigator uses its own dialogue
    if d.official then
        local file = ("NaviDevil_Dev%03d"):format(d.id)
        d.talk = NAVI .. file .. "." .. file
    end
end

---------------------------------------------------------------- demons added by other mods

local ADDED = require "added"
local HOSTS = {}                    -- dialogue files not lent out yet { folder, file }
for _, d in ipairs(LIST) do if d.official then HOSTS[#HOSTS + 1] = { GARDEN, FILES[d.id] } end end
for _, group in ipairs(ADDED.hosts) do
    for i = 2, #group do HOSTS[#HOSTS + 1] = { group[1], group[i] } end
end
local scanned, relabel = false, false

-- Checks the free numbers and adds those in use to the end of the list. A free one is named Jack Frost (58) at level 1 (only 1200 is level 0).
local function scan()
    if scanned then return end
    local function base(id)
        local ok, data = pcall(smtvv.devil_data.GetDevilBaseData, id)
        return ok and type(data) == "table" and data.m_Lv and data or nil
    end
    local pixie = base(59)
    if not pixie or pixie.m_CharacterNameIndex ~= 59 then return end    -- not loaded yet
    scanned = true
    for _, range in ipairs(ADDED.free) do
        for id = range[1], range[2] do
            local data = base(id)
            if data and data.m_Lv > 0 and not (data.m_CharacterNameIndex == 58 and data.m_Lv == 1) then
                local d = { index = #LIST + 1, id = id, race = "added", name = "No." .. id, scale = 0.7, walk = false, added = true }
                LIST[d.index], by_id[id] = d, d
                relabel = true
                infinifusion.log(("added demon %d name=%s level=%s"):format(id, tostring(data.m_CharacterNameIndex), tostring(data.m_Lv)))
            end
        end
    end
end

-- Finds the demon that gives voice and size by the number of the figure. For a figure of its own, looks at the voice number in its blueprint.
local function base_of(d, figure)
    local found = by_sound[tonumber(figure:match("/[Dd]ev(%d+)%.[^/]*$"))]
    if found then return found end
    pcall(unreal.system.LoadClassAsset_Blocking, figure)
    local ok, number = pcall(unreal.object.get, (figure:gsub("%.([^./]+)$", ".Default__%1")), "CharacterId")
    if ok and by_sound[number] then return by_sound[number] end
    local got, cue = pcall(unreal.object.get, "/Game/Sound/DevilVoice/BP_DevilVoiceAssetMap.Default__BP_DevilVoiceAssetMap_C",
        ("DevilMap[%d].VoiceMap[Attack]"):format(d.id))
    return got and by_sound[tonumber(tostring(cue):match("/dev(%d+)_vo"))] or nil
end

-- true if it can be called. Nothing to do for demons of the game itself.
function prepare(d)
    if not d.added or d.ready then return true end
    local ok, figure = pcall(smtvv.devil_asset_table.GetDevilAssetClassData, d.id)
    if not ok or not figure then return false end
    d.ready = true
    local base = base_of(d, tostring(figure))
    if base then
        d.sound, d.voice, d.scale, d.walk, d.official = base.sound, base.voice, base.scale, base.walk, base.official
    end
    local host = table.remove(HOSTS, 1)
    if host then
        add_lines(d, base and (VOICES[base.id] or ADDED.voices[base.id]) or ADDED.unknown, host[1], host[2])
    end
    infinifusion.log(("added demon %d figure=%s base=%s talk=%s"):format(d.id, tostring(figure), base and base.name or "none", tostring(d.talk)))
    return true
end

-- For mods that bring lines for the demons they add (see template/). who is the id of that mod,
-- lines is { ja = { ["1042"] = { find = "...", get = "..." } }, en = ... }, with the scenes listed in README.md.
-- A dialogue does not change any more once it is prepared, so lines that come after calling the demon need a restart of the game.
infinifusion.offer("add_lines", function(who, lines)
    if type(who) ~= "string" or type(lines) ~= "table" then error("add_lines takes the id of your mod, then { ja = { ... }, en = { ... } }", 0) end
    local mine, place = { who = who, lines = {} }, #AUTHORS + 1
    for i, author in ipairs(AUTHORS) do if author.who == who then place = i end end
    local function allowed(id)
        local free = false
        for _, range in ipairs(ADDED.free) do free = free or id >= range[1] and id <= range[2] end
        if not free then return "not a demon added by a mod" end
        if by_id[id] and by_id[id].ready then infinifusion.log(("%s: [%d] was called before, restart the game to see the lines"):format(who, id)) end
    end
    for code, got in pairs(lines) do
        if not CUSTOM[code] then infinifusion.log(("%s: skipped: %s (not a language of the game)"):format(who, tostring(code)))
        elseif type(got) ~= "table" then infinifusion.log(("%s: skipped: %s (not a table)"):format(who, code))
        else mine.lines[code] = check_lines(who .. " " .. code, got, allowed) end
    end
    AUTHORS[place] = mine
end)

---------------------------------------------------------------- showing the dialogue

local function load_talk(path)
    if not path then return nil end
    local ok, asset = pcall(unreal.system.LoadAsset_Blocking, path)
    if ok and asset then return asset end
    infinifusion.log("cannot load " .. path .. (ok and "" or ": " .. tostring(asset)))
end

local watch = 0                     -- seconds left to look for the dialogue camera

-- Replaces the dialogue file where the game picks it, right before the navigator talks.
unreal.class("/Game/Blueprints/Map/Gimic/Daath/NaviDevil/BP_EventNaviDevil.BP_EventNaviDevil_C")
    .GetMsgAsset.on("post", function(call)
        if not chosen or not is_slot(call.NaviType) then return end     -- a navigator that was not chosen with this mod
        watch = 30
        prepare(chosen)
        if not chosen.talk then infinifusion.log("talk: no lines for " .. chosen.name); return end
        local asset = load_talk(chosen.talk)
        if asset then call.MsgAsset = asset end
        infinifusion.log("talk: " .. chosen.name .. " " .. tostring(asset))
    end)

-- For farewells when changing navigators and the like, other code hands Pixie's dialogue straight to the message window.
-- Right before the window gets it, replaces it with that of the demon that is called (or was until just now).
local leaving                       -- a demon that has just been replaced
local OURS = {}
for _, scene in ipairs(SCENES) do OURS[scene[2]] = true end

local function redirect(call, asset_name, label_name)
    if not OURS[tostring(call[label_name])] then return end
    watch = math.max(watch, 10)
    local d = chosen or leaving
    if not d or not d.talk or d.id == 59 or not tostring(call[asset_name]):find("NaviDevil_Dev059", 1, true) then return end
    local asset = load_talk(d.talk)
    if not asset then return end
    call[asset_name] = asset
    infinifusion.log("window: " .. d.name .. " " .. tostring(call[label_name]))
end

local window = unreal.class("/Game/Blueprints/UI/Message/BP_MsgCtrl.BP_MsgCtrl_C")
for name, inputs in pairs {
    IMsgCtrl_DrawCommonMsgTextLabel = { "ScriptMessageAsset", "Label" },
    IMsgCtrl_DrawCommonMsgTextLipSync = { "ScriptMessageAsset", "Label" },
    ISetMsgText = { "argScriptMessageAsset", "argLabel" },
    ISetRichMsgTextByLable = { "InScriptMessageAsset", "InLabel" },
} do
    window[name].on("pre", function(call) redirect(call, inputs[1], inputs[2]) end)
end

---------------------------------------------------------------- adjusting the size

-- Applies the factor to the size that the game chose (base), directly on the current navigator.
local sized = {}                    -- { pawn =, base =, applied = }
local caps = {}                     -- factors of the limit { [demon id] = 1 or less }

-- The pose of the current navigator varies (gestures right after calling). So spawn the same demon unseen, measure it in the idle pose and remove it at once.
local function cap_of(d, pawn)
    if caps[d.id] then return caps[d.id] end
    caps[d.id] = 1                  -- does not try again if it fails
    local call, world, actor = unreal.object.call, unreal.gameplay_statics, nil
    local ok, why = pcall(function()
        local class = smtvv.devil_asset_table.GetDevilAssetClassData(d.id)
        if not class or not unreal.system.LoadClassAsset_Blocking(class) then error("no figure", 0) end
        local place = { Translation = call(pawn, "K2_GetActorLocation"), Rotation = { X = 0, Y = 0, Z = 0, W = 1 }, Scale3D = { X = 1, Y = 1, Z = 1 } }
        actor = world.BeginDeferredActorSpawnFromClass(class, place, "AlwaysSpawn", nil)
        if not actor then error("not spawned", 0) end
        call(actor, "SetActorEnableCollision", false)
        call(actor, "SetActorHiddenInGame", true)
        world.FinishSpawningActor(actor, place)
        caps[d.id] = cap.of(actor, d.id)
    end)
    if actor then pcall(call, actor, "K2_DestroyActor") end
    if not ok then infinifusion.log(("cap: cannot show %d: %s"):format(d.id, tostring(why))) end
    return caps[d.id]
end

local function resize()
    if not chosen or not follower then return end
    local ok, pawn = pcall(unreal.object.call, follower, "GetOwner")
    if not ok or not pawn then follower = nil; return end
    local got, now = pcall(unreal.object.call, pawn, "GetActorScale3D")
    if not got or not now then follower = nil; return end
    if sized.pawn ~= pawn or math.abs(now.X - sized.applied) > 0.001 then
        if sized.pawn ~= pawn then
            infinifusion.log(("size: %s game=%.3f table=%.2f"):format(chosen.name, now.X, chosen.scale))
        end
        sized = { pawn = pawn, base = { X = now.X, Y = now.Y, Z = now.Z }, applied = now.X }
    end
    local f = factor_of(chosen) * cap_of(chosen, pawn)
    if math.abs(sized.base.X * f - now.X) <= 0.001 then return end
    unreal.object.call(pawn, "SetActorScale3D", { X = sized.base.X * f, Y = sized.base.Y * f, Z = sized.base.Z * f })
    sized.applied = sized.base.X * f
end

---------------------------------------------------------------- dialogue camera

-- The game puts the camera at the height of the demon's face at the moment of talking to it, and leaves it there (the size is taken into account).
-- If a gesture holds the face high at that moment, the demon is out of the picture once it is back in its usual pose.
-- So when the face moves far after that, moves the camera smoothly by as much. For demons above 100%, moves it back by the factor.
local CAMERA = "/Script/Engine.CameraComponent"
local shots = {}                    -- dialogue cameras { [camera] = { rel =, home =, shift =, from =, goal =, mean =, age =, left = } }
local seen                          -- the last view that was not used (for the log)

local function far(a, b) return math.sqrt((a.X - b.X) ^ 2 + (a.Y - b.Y) ^ 2 + (a.Z - b.Z) ^ 2) end
local function plus(a, b, k) return { X = a.X + b.X * k, Y = a.Y + b.Y * k, Z = a.Z + b.Z * k } end
local function show(v) return ("(%.0f, %.0f, %.0f)"):format(v.X, v.Y, v.Z) end
local ZERO = { X = 0, Y = 0, Z = 0 }

local function dot(a, b) return a.X * b.X + a.Y * b.Y + a.Z * b.Z end

-- The head bone. The bone that the game looks at if it is the head, otherwise the shortest name with head in it.
local gaze                          -- name of the bone that the game looks at in a dialogue
local bones = {}                    -- { pawn =, mesh =, name = }

unreal.class("/Game/Blueprints/Map/Gimic/Daath/NaviDevil/BP_EventNaviDevil.BP_EventNaviDevil_C")
    .GetGazeTargetSocket.on("post", function(call) gaze = tostring(call.Socket) end)

local function find_head(pawn)
    if bones.pawn == pawn and bones.gaze == gaze then return end
    bones = { pawn = pawn, gaze = gaze }
    local call, found = unreal.object.call, {}
    for _, mesh in ipairs(call(pawn, "K2_GetComponentsByClass", "/Script/Engine.SkeletalMeshComponent") or {}) do
        for _, name in ipairs(call(mesh, "GetAllSocketNames") or {}) do
            local low = tostring(name):lower()
            local rank = low:find("head", 1, true) and (name == gaze and 0 or #low) or name == gaze and 1000
            if rank then
                found[#found + 1] = tostring(name)
                if not bones.rank or rank < bones.rank then bones.rank, bones.mesh, bones.name = rank, mesh, name end
            end
        end
    end
    infinifusion.log(("camera: head=%s gaze=%s of %s"):format(tostring(bones.name), tostring(gaze), table.concat(found, " ", 1, math.min(#found, 12))))
end

local function head_of(pawn)
    find_head(pawn)
    if bones.mesh then return unreal.object.call(bones.mesh, "GetSocketLocation", bones.name) end
    local middle, half = unreal.object.call(pawn, "GetActorBounds", false, false)       -- a figure without a head bone
    return { X = middle.X, Y = middle.Y, Z = middle.Z + half.Z * 0.6 }
end

-- Only a camera nearby that faces the demon counts as the camera of a dialogue with the navigator.
local function faces(camera, at, navi)
    local distance = far(navi, at)
    if distance < 1 or distance > 1500 then return false end
    local ahead, to = unreal.object.call(camera, "GetForwardVector"), plus(navi, at, -1)
    return (ahead.X * to.X + ahead.Y * to.Y + ahead.Z * to.Z) / distance > 0.2
end

local function place_camera(camera, target, player, seconds)
    local call, get = unreal.object.call, unreal.object.get
    local at, factor, shot = call(camera, "K2_GetComponentLocation"), factor_of(chosen), shots[camera]
    if not shot then
        if watch == 0 then return end
        if not faces(camera, at, call(sized.pawn, "K2_GetActorLocation")) then seen = tostring(target) .. " looks elsewhere"; return end
        shot = { shift = ZERO, age = 0 }
        shots[camera], seen = shot, nil
    end
    shot.left, watch = nil, math.max(watch, 5)
    local head, ahead = head_of(sized.pawn), call(camera, "GetForwardVector")
    local rel = get(camera, "RelativeLocation")
    if not shot.rel or far(rel, shot.rel) > 0.5 then                -- the first time, or the game placed it again
        if shot.rel then infinifusion.log("camera: the game moved it to " .. show(at)) end
        shot.rel, shot.home, shot.shift, shot.from = rel, rel, ZERO, nil
    end
    local base = plus(at, shot.shift, -1)
    local first = not shot.from
    if first then
        -- If the game aims at the face as it is, follow only its movement from there. If it misses, move until the face is in the middle
        local to = plus(head, base, -1)
        shot.depth = dot(to, ahead) > 100 and dot(to, ahead) or 500
        local wide = math.tan(math.rad(get(camera, "FieldOfView") / 2)) * shot.depth
        local x, y = dot(to, call(camera, "GetRightVector")) / wide, dot(to, call(camera, "GetUpVector")) / (wide * 9 / 16)
        shot.from = math.abs(x) <= 0.5 and math.abs(y) <= 0.5 and head or plus(base, ahead, shot.depth)
        shot.goal, shot.mean, shot.moving = head, head, false
        infinifusion.log(("camera: %s %s ahead=(%.2f, %.2f, %.2f) fov=%.0f navi=%s head=%s size=%.2f factor=%.2f head on screen=(%.2f, %.2f)"):format(
            tostring(target):match("[^.:]*$"), show(base), ahead.X, ahead.Y, ahead.Z, get(camera, "FieldOfView"),
            show(call(sized.pawn, "K2_GetActorLocation")), show(head), call(sized.pawn, "GetActorScale3D").X, factor, x, y))
    end

    -- Does not follow small movements while talking. When the smoothed position is far off, follows until it rests
    local reach = shot.depth * math.max(1, factor)
    local step = plus(ZERO, plus(head, shot.mean, -1), math.min(1, seconds * 4))
    shot.mean = plus(shot.mean, step, 1)
    if not shot.moving and far(shot.mean, shot.goal) > reach * 0.05 then
        shot.moving = true
    elseif shot.moving and far(step, ZERO) < seconds * 15 then
        shot.moving = false
        infinifusion.log("camera: settled on head " .. show(shot.goal))
    end
    if shot.moving then shot.goal = shot.mean end

    local want = plus(plus(shot.goal, shot.from, -1), ahead, shot.depth - reach)
    if far(want, ZERO) > 1 then
        -- With a wall or the ground between face and camera, stays in front of it. A hit right at the face counts as the demon itself
        local ok, met, hit = pcall(unreal.system.SphereTraceSingle, shot.goal, plus(base, want, 1), 12, "TraceTypeQuery2", false,
            { sized.pawn, call(player, "K2_GetPawn") }, "None", true, {}, {}, 0)
        if not ok then infinifusion.log("camera: cannot look for walls: " .. tostring(met))
        elseif met and hit and hit.Location and far(hit.Location, shot.goal) > reach * 0.4 then want = plus(hit.Location, base, -1) end
    end
    if far(want, shot.shift) > 0.5 then
        shot.shift = plus(shot.shift, plus(want, shot.shift, -1), first and 1 or 1 - math.exp(-6 * seconds))
        call(camera, "K2_SetWorldLocation", plus(base, shot.shift, 1), false, true)
        shot.rel = get(camera, "RelativeLocation")
    end

    -- Logs where on the screen the face really is, after 1 and 4 seconds
    local age = shot.age
    shot.age = age + seconds
    if age < 1 and shot.age >= 1 or age < 4 and shot.age >= 4 then
        local ok, inside, point = pcall(call, player, "ProjectWorldLocationToScreen", head, false)
        infinifusion.log(("camera: after %.0f s at=%s eye=%s head=%s on screen=%s (%.0f, %.0f)"):format(shot.age, show(at),
            show(call(unreal.gameplay_statics.GetPlayerCameraManager(0), "GetCameraLocation")), show(head),
            tostring(ok and inside), ok and point and point.X or -1, ok and point and point.Y or -1))
    end
end

-- Logs what the game hands to the dialogue camera. A clue for when the correction does not fit.
for path, functions in pairs {
    ["BP_EventScriptCamera"] = { InitializeCore = { "ArmLength", "FieldOfView", "CameraRot" }, MovePosition = { "Location", "Time" } },
    ["BP_AutoRotateFocus"] = { SetInitialize = { "Height", "ArmLength", "FieldOfView", "GazeTarget" } },
} do
    local class = unreal.class(("/Game/Blueprints/Event/Script/ScriptManager/%s.%s_C"):format(path, path))
    for name, inputs in pairs(functions) do
        class[name].on("pre", function(call)
            if watch == 0 then return end
            local values = {}
            for i, input in ipairs(inputs) do
                local v = call[input]
                values[i] = input .. "=" .. (type(v) == "table" and v.X and show(v) or tostring(v))
            end
            infinifusion.log("camera: " .. name .. " " .. table.concat(values, " "))
        end)
    end
end

local function follow_camera(player, seconds)
    local before = watch
    watch = math.max(0, watch - seconds)
    if before == 0 and not next(shots) then return end
    if before > 0 and watch == 0 and seen then infinifusion.log("camera: not moved, the view is " .. seen); seen = nil end
    local target = unreal.object.call(player, "GetViewTarget")
    local camera = target and target ~= unreal.object.call(player, "K2_GetPawn")
        and unreal.object.call(target, "GetComponentByClass", CAMERA) or nil
    -- Puts a used camera back once the picture has fully changed
    for other, shot in pairs(shots) do
        if other ~= camera then
            if not shot.left and not camera then watch = 0 end      -- the dialogue is over
            shot.left = (shot.left or 3) - seconds
            if shot.left <= 0 then
                shots[other] = nil
                if shot.shift ~= ZERO then
                    local ok, rel = pcall(unreal.object.get, other, "RelativeLocation")
                    if ok and rel and far(rel, shot.rel) <= 0.5 then
                        pcall(unreal.object.call, other, "K2_SetRelativeLocation", shot.home, false, true)
                    end
                end
            end
        end
    end
    if camera and chosen and sized.pawn and follower then place_camera(camera, target, player, seconds)
    elseif watch > 0 and not next(shots) then seen = tostring(target) end
end

---------------------------------------------------------------- calling and saving

local function on_field()
    local map = smtvv.map_data.GetMapID()
    return map >= 60 and map <= 64 and not smtvv.external_reference.BPL_IsBattleExcuting()
end

local function remember()
    save.set("chosen", chosen and chosen.id or nil)
    save.set("last", last)
    save.set("previous", previous)
    save.set("resting", resting)
end

local function summon(d)
    if not prepare(d) then infinifusion.log("no figure for " .. d.name); return end
    local now = smtvv.map_data.GetCurrentNaviDevil()
    if is_none(now) then previous = NONE
    elseif not is_slot(now) then previous = tostring(now)
    elseif not chosen then previous = SLOT end
    chosen, resting, last = d, nil, d.id
    smtvv.navi_devil.SpawnNaviDevil(SLOT)
    remember()
    infinifusion.log(("summon %d %s factor=%.2f"):format(d.id, d.name, factor_of(d)))
end

local function give_back()
    chosen = nil
    if is_none(previous) then smtvv.navi_devil.DestroyNaviDevil()
    else smtvv.navi_devil.SpawnNaviDevil(previous) end
    remember()
    infinifusion.log("back to " .. tostring(previous))
end

local stale = true                   -- whether the rows of the list (names and sizes) must be made again
local function active() return chosen and is_slot(smtvv.map_data.GetCurrentNaviDevil()) end

save.loaded.on(function()
    sizes.load()
    scan()
    local id = save.get("chosen")
    chosen = by_id[id or -1]
    wanted = not chosen and id or nil
    previous = save.get("previous") or NONE
    resting, settle = save.get("resting"), 2
    last = save.get("last") or 59
    stale, relabel = true, true     -- right after starting, names may not be available yet
    check_after_load = true
end)

-- Stops replacing when the player talked to another navigator and changed to it (so that the real Pixie does not get mixed up).
infinifusion.every(1, function()
    if not chosen or check_after_load or not on_field() then return end
    local now = smtvv.map_data.GetCurrentNaviDevil()
    if is_none(now) or is_slot(now) then return end
    local d = chosen
    leaving, chosen, previous = d, nil, tostring(now)
    remember()
    infinifusion.log("replaced by " .. previous)
    infinifusion.after(30, function() if leaving == d then leaving = nil end end)
end)

-- After loading, calls again if the navigator appeared before the save was read.
infinifusion.every(2, function()
    if not check_after_load or not on_field() then return end
    check_after_load = false
    if wanted then                  -- not loaded in time, or the mod that added the demon was removed
        scan()
        chosen, wanted = by_id[wanted], nil
        if not chosen then
            if is_slot(smtvv.map_data.GetCurrentNaviDevil()) then give_back() end
            return
        end
    end
    if is_slot(smtvv.map_data.GetCurrentNaviDevil()) and spawned_id ~= (chosen and chosen.id or 59) then
        smtvv.navi_devil.SpawnNaviDevil(SLOT)
    end
end)

---------------------------------------------------------------- list

local language

local function ask(f, id, own)
    local got, text = pcall(f, id)
    if got and type(text) == "table" then text = text.value or text.source end
    if got and type(text) == "string" and text ~= "" and not text:find("NOT USED", 1, true) then return text end
    return own
end

-- Asks the game for the names of demons and races in its language. Falls back to the Japanese names here.
local function translate()
    local ok, now = pcall(smtvv.system_data.GetL10NName)
    now = ok and tostring(now) or "ja"
    if now == "" or now == "None" then now = "ja" end
    if now == language and not relabel then return false end
    language, relabel = now, false
    local missing = 0
    for _, d in ipairs(LIST) do
        local given = ask(smtvv.devil_data.GetDevilName, d.id)
        if not given then missing = missing + 1 end
        d.title = given or d.name
        d.kind = ask(smtvv.devil_data.GetDevilRaceName, d.id, d.added and "?" or d.race)
        if d.added then d.title = d.title .. "  [" .. d.id .. "]" end
    end
    infinifusion.log("language " .. now .. ", " .. missing .. " names not given")      -- also counts demons that never had a name
    return true
end

-- Who "Restore Original" goes back to. The current navigator if nothing was replaced.
local function origin()
    local navi = active() and previous or smtvv.map_data.GetCurrentNaviDevil()
    if is_none(navi) then return "None" end
    local d = by_id[tonumber(tostring(navi):match("DEV(%d+)"))]
    return d and d.title or tostring(navi)
end

local function try(what, ...)
    local ok, message = pcall(...)
    if not ok then infinifusion.log(what .. ": " .. tostring(message)) end
end

-- Gives the reason why the player does not control the character on the field, or nil.
local BUSY = {
    { "buttons", function(player) return unreal.object.call(player, "IsProjectActionInputIgnored") end },
    { "walking", function(player) return unreal.object.call(player, "IsProjectMoveInputIgnored") end },
    { "camera", function(player) return unreal.object.call(player, "IsProjectLookInputIgnored") end },
    { "pause", function() return unreal.gameplay_statics.IsGamePaused() end },
    { "menu", function() return smtvv.camp.IsCampOpen() end },
    { "icon help", function() return smtvv.game_data.IsBootingIconHelp() end },
}

local function busy(player)
    for _, check in ipairs(BUSY) do
        local ok, yes = pcall(check[2], player)
        if not ok then infinifusion.log("cannot ask " .. check[1] .. ": " .. tostring(yes)) end
        if ok and yes then return check[1] end
    end
end

local menu = require("menu") {
    set = function(enabled, kind) off, item_kind = not enabled, kind end,      -- Enabled on / off, Item Type
    -- The rows of the list, or nil if they need not be made again. Names may not be available before the field is there.
    rows = function()
        if not on_field() then return nil end
        scan()
        if not translate() and not stale then return nil end
        stale = false
        local rows = {}
        for i, d in ipairs(LIST) do rows[i] = { value = d.id, group = d.kind, title = d.title, amount = sizes.get(d.id) } end
        return rows
    end,
    start = function() return last end,
    -- The chosen demon. While off, the one to call again when switched on. An empty text if there is none.
    value = function()
        local d = chosen or by_id[resting or -1]
        return d and d.id or ""
    end,
    origin = function() return on_field() and "Original: " .. origin() or nil end,
    -- Chosen in the list. An empty text goes back to the original navigator.
    pick = function(id)
        if id == "" then
            if active() then give_back() elseif resting then resting = nil; remember() end
        elseif off then infinifusion.log("not summoned: not enabled")
        elseif by_id[id] and on_field() then summon(by_id[id]) end
    end,
    adjust = function(id, percent) sizes.set(id, math.max(10, math.min(500, percent))) end,
}

-- Applies Enabled on / off. Navigators cannot change during dialogues and events, so it waits until the player controls the field.
-- While off there is no chosen, so none of the replacements work.
local function switch(player, seconds)
    if settle > 0 then
        if on_field() then settle = settle - seconds end
        return
    end
    if check_after_load or not (off and chosen or not off and resting) then return end
    if not on_field() or busy(player) then return end
    if off then
        if not is_slot(smtvv.map_data.GetCurrentNaviDevil()) then return end    -- waits while an event has taken the navigator away
        resting = chosen.id
        infinifusion.log("enabled: off")
        give_back()
        return
    end
    local d = by_id[resting]
    if not d then scan(); d = by_id[resting] end
    infinifusion.log("enabled: on" .. (d and "" or ", but no demon " .. resting))
    resting = nil                   -- does not repeat, even if it cannot be called
    if d then summon(d) end
    remember()
end

infinifusion.tick.on(function(frame)
    try("menu", menu, frame.seconds)
    local player = unreal.gameplay_statics.GetPlayerController(0)
    if not player then return end
    try("enabled", switch, player, frame.seconds)
    resize()
    try("camera", follow_camera, player, frame.seconds)
end)
