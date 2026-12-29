"""Runs the mod in build/ in a simple model instead of the game (the game is not needed).

    pip install lupa
    python tools/build.py
    python tools/test.py

Tests: every demon can be called / voices and abilities / dialogue in all 5 languages / lines from other mods / farewells / size / saves.
How it looks and really behaves cannot be tested here. Check that in the game.
"""
import collections
import json
import re
import sys
from pathlib import Path

try:
    from lupa.lua54 import LuaRuntime
except ImportError:
    sys.exit("lupa is needed: pip install lupa")

if hasattr(sys.stdout, "reconfigure"):
    sys.stdout.reconfigure(encoding="utf-8", errors="replace")
MOD = Path(__file__).resolve().parent.parent / "build" / "any-demon-navi"
if not MOD.is_dir():
    sys.exit("Run python tools/build.py first.")

GAME = r'''

H={} LOG={} KEY=nil HOLD=nil MAP=62 cur="E_NAVI_DEVIL_DEV355_ALICE" BATTLE=false S={} LIVE={} n=0 ONLOAD=nil
function fn(n) return setmetatable({on=function(w,f) H[n]=H[n] or {} table.insert(H[n],f) end},{}) end
function fire(n,c) for _,f in ipairs(H[n] or {}) do f(c) end return c end
OFFER={} infinifusion={offer=function(n,f) assert(not OFFER[n]) OFFER[n]=f end,log=function(s) LOG[#LOG+1]=s end,tick={on=function(f) TICK=f end},every=function(s,f) if s==1 then EV1=f else EVERY=f end end,after=function(_,f) AFTER=f end,
 save={get=function(k) return S[k] end,set=function(k,v) S[k]=v end,loaded={on=function(f) local before=ONLOAD ONLOAD=function() if before then before() end f() end end}}}
LG='ja' SC={}
smtvv={system_data={GetL10NName=function() return LG end},devil_data={GetDevilName=function(i) return i==4 and 'NOT USED:x' or LG..'N'..i end,GetDevilRaceName=function(i) return LG..'R' end},map_data={GetNaviDevilID_FromEnum=fn("a"),GetMapID=function() return MAP end,GetCurrentNaviDevil=function() return cur end},
 navi_devil_data={GetNaviDevilData_FromEnum=fn("b"),GetNaviDevilData_FromDevilID=fn("d")},external_reference={BPL_IsBattleExcuting=function() return BATTLE end},
 navi_devil={DestroyNaviDevil=function() cur="E_NAVI_DEVIL_NONE" end,SpawnNaviDevil=function(e) cur=e
  local base=e:find("PIXIE") and 59 or 355
  id=fire("c",{naviDevil=e,DevilID=base}).DevilID
  assert(fire("a",{naviDevil=e,ReturnValue=base}).ReturnValue==id)
  assert(fire("b",{devilEnum=e,ReturnValue={m_DevilID=base}}).ReturnValue.m_DevilID==id)
  kind=fire("d",{DevilID=id,ReturnValue={m_DevilID=0}}).ReturnValue.m_ExcavateType
  pw="pawn"..n..id P=fire("p",{self="comp",Param={NaviType=e,GoVoice="orig"}}).Param SC[pw]=P.Scale or 1 end}}
unreal={class=function(p) return {GetDevilID_FromEnum=fn("c"),GetNaviParam=fn("p")} end,
 gameplay_statics={GetPlayerController=function() return PC end},
 widget=function(d) n=n+1 local w={d=d} LIVE[w]=true function w:replace(x) self.d=x end function w:remove() LIVE[self]=nil end return w end,
 object={call=function(_,f,k) if f=="GetOwner" then return pw elseif f=="GetActorScale3D" then return {X=SC[pw],Y=SC[pw],Z=SC[pw]} elseif f=="SetActorScale3D" then SC[pw]=k.X return end if f=="IsInputKeyDown" then return k==HOLD end return k==KEY end,
  find=function() return {"t1","t2"} end,get=function(p,k) if k=="Text" then return p=="t2" and "日本語" or "abc" end return k=="Font.FontObject" and "/Game/F.F" or "Bold" end}}
function texts() local t={} for w in pairs(LIVE) do if w.d.set.Text then t[#t+1]={w.d.slot.Position.Y,w.d.set.Text,w.d.slot.Position.X} end end table.sort(t,function(a,b) if a[1]~=b[1] then return a[1]<b[1] end return a[3]<b[3] end) local s="" for _,x in ipairs(t) do s=s..x[2].."\n" end return s end
function count() local c=0 for _ in pairs(LIVE) do c=c+1 end return c end

M={} smtvv.script_message=function(d) M[#M+1]=d end unreal.system={LoadAsset_Blocking=function(p) return p end} local U=unreal.class unreal.class=function(p) local c=U(p) c.GetMsgAsset=fn("m") c.GetGazeTargetSocket=fn("gaze") c.InitializeCore=fn("cam_init") c.MovePosition=fn("cam_move") c.SetInitialize=fn("cam_focus") for _,k in ipairs{"IMsgCtrl_DrawCommonMsgTextLabel","IMsgCtrl_DrawCommonMsgTextLipSync","ISetMsgText","ISetRichMsgTextByLable","ISetMsgTextByIndex","ISetRichMsgTextByIndex","IMsgCtrl_DrawCommonMsgTextIndex","IMsgCtrl_DrawCommonMsgSelectEx","ISetMsgSelectMenu","ISetMsgSelectMenuByLabelAfterBuild","IMsgWindowOut","IExecutionMsgWindowOut"} do c[k]=fn(k) end return c end function require(n) local t=R(n) if not t then error('require: this mod has no file "'..n..'"; it has main') end return assert(load(t,"="..n))() end
infinifusion.null='NULL'
-- In place of yayoi-mcm. SET has the settings, SHOWN and NOTE what "Selected Demon" shows (the demon and the original navigator), ROWSET that item
MCM="makiyayoi.any-demon-navi" SET={enabled=true}
infinifusion.mod=function(id) assert(id=="makiyayoi.yayoi-mcm") return {changed={on=function(when,f) assert(when=="post") CHANGED=f end},adjusted={on=function(when,f) assert(when=="post") ADJUSTED=f end},
 show_value=function(i,n,t) assert(i==MCM and n=="list") SHOWN=t end,show_note=function(i,n,t) assert(i==MCM and n=="list") NOTE=t end,register=function(i,t) assert(i==MCM) REG=t TIMES=(TIMES or 0)+1 for _,x in ipairs(t.items) do if x.name=="list" then ROWSET=x SHOWN=x.value NOTE=x.note end end local c={} for k,v in pairs(SET) do c[k]=v end return c end} end
function set(k,v) SET[k]=v if REG then CHANGED({arguments={MCM,k,v}}) end end
function choose(id) SHOWN=id CHANGED({arguments={MCM,"list",id}}) end function adjust(id,v) ADJUSTED({arguments={MCM,"list",id,v}}) end
-- stopping the controls, cursor, full screen, mouse position
MOUSE=0 MX=0 MY=0
smtvv.show_mouse_cursor={PushShowMouseCursor=function() MOUSE=MOUSE+1 end,PopShowMouseCursor=function() MOUSE=MOUSE-1 end}
unreal.widget_layout={GetMousePositionScaledByDPI=function() return true,MX,MY end,GetViewportSize=function() return {X=2560,Y=1440} end,GetViewportScale=function() return 1440/1080 end}
local C=unreal.object.call unreal.object.call=function(p,f,k,r) if f=="SetProjectIgnoreAllInput" then assert(r=="MapPause") if k or STOP~=nil then STOP=k end return elseif f=="IsProjectActionInputIgnored" then return STOP==true end if f=="GetConnectedGamepadType_ForSteam" then return PADKIND end if f=="WasInputKeyJustReleased" then return k==UP end return C(p,f,k) end
smtvv.pad={CheckGamePadUI=function() return PADUI end} PADUI=false PADKIND="E_GAMEPAD_XBOX"
-- The table of assignments changes in the frame after a definition is added or removed. With STUCK it does not come back
PC="pc" ROWS=130 WAIT={} RELOADS=0 STUCK=false
smtvv.key_config={LoadActionAxisMapping=function(file) assert(file==false) RELOADS=RELOADS+1 ROWS=130 end,SaveActionAxisMapping=function() error("must not save") end}
local G2=unreal.object.get
unreal.object.get=function(p,k) if k=="ActionMappings" then assert(p=="/Script/Engine.Default__InputSettings") local t={} for i=1,ROWS do t[i]={} end return t end return G2(p,k) end
setmetatable(unreal.object,{__call=function(_,d)
 assert(d.object=="/Script/Engine.Default__InputSettings" and d.restore~=false)
 if d.set.ActionMappings then local old=ROWS assert(#d.set.ActionMappings==0 and old>0) WAIT[#WAIT+1]=function() ROWS=0 end
  return {remove=function() WAIT[#WAIT+1]=function() if not STUCK then ROWS=old end end end} end
 error("changes other settings") end})
CAMP=false MOVE=false PAUSED=false smtvv.camp={IsCampOpen=function() return CAMP end} smtvv.game_data={IsBootingIconHelp=function() return false end}
unreal.gameplay_statics.IsGamePaused=function() return PAUSED end
local C3=unreal.object.call unreal.object.call=function(p,f,...) if f=="IsProjectMoveInputIgnored" then return MOVE end if f=="IsProjectLookInputIgnored" then return false end return C3(p,f,...) end
function settle() local w=WAIT WAIT={} for _,f in ipairs(w) do f() end end
-- Added demons: 1042 is a copy of 58, 1043 of the official navigator 355, 1050 has its own figure (voice of 58), the voice of 1051 is unknown
READY=true ADD={[1042]={n=1042,lv=11,f=58},[1043]={n=1043,lv=60,f=355},[1050]={n=1050,lv=5,f=1050},[1051]={n=58,lv=9,f=1051}}
smtvv.devil_data.GetDevilBaseData=function(i) if not READY then return nil end local a=ADD[i]
 if a then return {m_CharacterNameIndex=a.n,m_Lv=a.lv} end if i==1200 then return {m_CharacterNameIndex=0,m_Lv=0} end if i==59 then return {m_CharacterNameIndex=59,m_Lv=2} end return {m_CharacterNameIndex=58,m_Lv=1} end
smtvv.devil_asset_table={GetDevilAssetClassData=function(i) local n=("Dev%03d"):format(ADD[i] and ADD[i].f or i) return "/Game/Blueprints/Character/Devil/"..n.."/"..n.."."..n.."_C" end}
unreal.system.LoadClassAsset_Blocking=function(p) return p end
local G=unreal.object.get unreal.object.get=function(p,k) if k=="CharacterId" then assert(p:find("%.Default__Dev%d+_C$"),p) return p:find("1050") and 58 or 1051 end if k:find("^DevilMap") then error("no entry") end return G(p,k) end
-- The unseen demon spawned for measuring. HIGH is the height of its figure, HALF half its width
PROBES=0 HIGH=170 HALF=60 LOGGED=""
do local log=infinifusion.log infinifusion.log=function(s,...) LOGGED=LOGGED..tostring(s).."\n" return log(s,...) end
 unreal.gameplay_statics.BeginDeferredActorSpawnFromClass=function(c,at,how) assert(how=="AlwaysSpawn" and at.Scale3D.X==1 and not PROBE) PROBES=PROBES+1 PROBE={} return "probe" end
 unreal.gameplay_statics.FinishSpawningActor=function(a) assert(PROBE.hidden and PROBE.free) return a end
 local get,call=unreal.object.get,unreal.object.call
 local function skeleton() return {{"root",0,0},{"b_pelvis",0,HIGH/2},{"b_spine",0,HIGH/2},{"b_l_hand",-HALF,HIGH/2},{"b_r_hand",HALF,HIGH/2},{"b_foot",0,0},{"b_head",0,HIGH},{"lookat_position",0,5000}} end
 unreal.object.get=function(p,k) if p=="probe" then assert(k=="Mesh") return "probe.mesh" end return get(p,k) end
 PROBING=function(p,f,v)
  if f=="GetActorScale3D" then return {X=1,Y=1,Z=1} elseif f=="GetActorForwardVector" then return {X=1,Y=0,Z=0} elseif f=="GetActorRightVector" then return {X=0,Y=1,Z=0}
  elseif f=="SetActorHiddenInGame" then PROBE.hidden=v return elseif f=="SetActorEnableCollision" then PROBE.free=not v return elseif f=="K2_DestroyActor" then PROBE=nil return
  elseif f=="K2_GetComponentLocation" then return {X=10,Y=20,Z=30} elseif f=="GetNumBones" then if NOBONES then error("no bones") end return 8 elseif f=="GetBoneName" then return skeleton()[v+1][1]
  elseif f=="GetSocketLocation" then for _,b in ipairs(skeleton()) do if b[1]==v then return {X=10,Y=20+b[2],Z=30+b[3]} end end end error(f) end
 unreal.object.call=function(p,...) if type(p)=="string" and p:find("^probe") then return PROBING(p,...) end return call(p,...) end end
'''


def source(name):
    return (MOD / name).read_text(encoding="utf-8")


L = LuaRuntime()
g = L.globals()
CUSTOM = {"custom.ja": """return {
    [1042] = { -- test
        find = "自作の発見\\n二行目",
        fnid = "綴りの間違い",
        after = 5,
    },
    [58] = { get = "自作の入手" },
    name = { get = "番号がない" },
}""", "custom.fr": 'return { [1042] = { find = "Ici" } }', "custom.ko": 'return "文"', "custom.de": "error('こわれた')"}


def lua_file(name):
    if name.startswith("custom."):
        return CUSTOM.get(name)
    return source(name.replace(".", "/") + ".lua")


g.R = lua_file
g.DEM = source("demons.lua")
L.execute(GAME)
L.execute(source("main.lua"))


def registers(game, lua, folder, ids):   # a mod made from template/ starts and gives its lines, as Infinifusion would hand them over
    mod = LuaRuntime()
    got = mod.eval("{}")
    mod.globals().R = lambda name: (folder / (name.replace(".", "/") + ".lua")).read_text(encoding="utf-8") if (folder / (name.replace(".", "/") + ".lua")).is_file() else None
    mod.globals().GOT = got
    mod.globals().IDS = mod.table_from(ids)
    mod.execute("""require=function(n) local t=R(n) if not t then error('require: this mod has no file "'..n..'"; it has main') end return assert(load(t,"="..n))() end
     infinifusion={log=function(s) LOGS=(LOGS or "")..s.." " end,tick={on=function(f) TICK=f end},mod=function(id) if id~="makiyayoi.any-demon-navi" then DEMONS=id return {demon_number=function(n) return IDS[n] or error("no label "..n) end} end return {add_lines=function(who,lines)
      for _,c in pairs(lines) do for k in pairs(c) do assert(type(k)=="string") end end GOT[#GOT+1]={who,lines} end} end}""")
    mod.execute((folder / "main.lua").read_text(encoding="utf-8"))
    mod.globals().TICK()
    mod.globals().TICK()
    needs = json.loads((folder / "mod.json").read_text(encoding="utf-8"))["needs"]
    assert len(got) == 1 and mod.globals().DEMONS in needs
    give(game, lua, got[1][1], py(got[1][2]))
    return got[1][1], mod.globals().LOGS or ""


def give(game, lua, who, lines):
    game.OFFER["add_lines"](who, lua.table_from(lines, recursive=True))


def py(t):
    return {k: py(v) for k, v in t.items()} if hasattr(t, "items") else t


ROOT = MOD.parent.parent
TEST = ROOT / "tools" / "test-demon-mod" / "any-demon-navi-test-lines"
NUMBERS = {"adn_test_frost": 1042, "adn_test_alice": 1043}
clean = registers(g, L, TEST, NUMBERS)[1] == ""
give(g, L, "x.other", {"ja": {"1042": {"get": "あとの人", "after": "あとの人の戦闘後"}, "58": {"get": "だめ"}, "1050": {"gett": "だめ"}, "名": {}}, "xx": {}, "de": {"1050": {"get": "Deutsch"}}})
PIXIE = "/G/NaviDevil_Dev059.NaviDevil_Dev059"


def press(key, dt=0.016):
    g.KEY = key
    g.TICK(L.table(seconds=dt))
    g.settle()
    g.KEY = None
    g.TICK(L.table(seconds=dt))
    g.settle()


def pick(demon):                    # choose in the list of yayoi-mcm
    g.choose(demon)
    press(None)
    press(None, 0.3)


def rows():
    return [dict(x) for x in g.ROWSET["rows"].values()]


def ok(label, value):
    print(("OK   " if value else "NG   ") + label)
    ok.failed += not value


ok.failed = 0
total = L.eval("#load(DEM)()")
ADDED = {1042, 1043, 1050, 1051}
total += len(ADDED)

# hand over the rows of the list and call every demon once
g.MAP = 1
press(None, 0.3)
ok("No rows are given before the hero is on the field", rows() == [] and g.TIMES == 1)
g.MAP = 62
press(None, 0.3)
press(None, 0.3)
press(None, 0.3)
ok("On the field, the rows of all demons are given once", len(rows()) == total and g.TIMES == 2 and g.ROWSET["type"] == "list" and g.ROWSET["preview"])
ok("The mod neither draws a screen nor stops the controls itself", g.count() == 0 and g.STOP is None and g.ROWS == 130 and g.MOUSE == 0)
called, voiced = set(), True
for x in rows():
    pick(x["value"])
    called.add(g.id)
    voiced = voiced and g.id == x["value"] and (g.id == 1051 or g.P["GoVoice"].endswith(("_14", "_23"))) and g.kind is not None
ok(f"Every demon can be called ({len(called)}/{total})", len(called) == total)
ok("Every demon has a voice and search skills", voiced)
ok("Race, name and size are given. Added demons have their number", rows()[0]["group"] == "jaR" and rows()[0]["amount"] == 100 and [x["title"] for x in rows()][-4:] == [f"jaN{i}  [{i}]" for i in sorted(ADDED)])

# size
size = lambda: g.SC[g.pw]
before = size()
g.adjust(g.id, 95)
press(None)
small = size()
g.adjust(g.id, 105)
press(None)
ok("Changing the size works at once", small < before < size())
g.adjust(g.id, 100)

# back to the original
g.S = L.table(last=86)
g.ONLOAD()
g.EVERY()
g.cur = "E_NAVI_DEVIL_DEV355_ALICE"
press(None, 0.3)
press(None, 0.3)
ok("The name of the original navigator is shown. After loading, the list starts at the last demon called", g.NOTE == "Original: jaN355" and g.SHOWN == "" and g.ROWSET["start"] == 86)
pick(60)
pick(251)
ok("The original navigator shown stays the same however often you change", g.NOTE == "Original: jaN355" and g.SHOWN == 251)
before = len(g.LOG)
pick(251)
ok("Choosing the same demon again calls it again", g.id == 251 and any(x.startswith("summon 251") for x in list(g.LOG.values())[before:]))
pick("")
ok("An empty text brings back the original navigator", g.cur == "E_NAVI_DEVIL_DEV355_ALICE")
pick("")
ok("Doing it again changes nothing", g.cur == "E_NAVI_DEVIL_DEV355_ALICE")
g.cur = "E_NAVI_DEVIL_NONE"
pick(60)
none = g.NOTE == "Original: None"
pick("")
ok("Without a navigator at first, there is none again", none and g.cur == "E_NAVI_DEVIL_NONE")
g.cur = "E_NAVI_DEVIL_DEV355_ALICE"
kept = g.S
g.S = L.eval("{last=86,chosen=86,percents={['80']=150}}")
g.ONLOAD()
press(None, 0.3)
loaded = {x["value"]: x["amount"] for x in rows()}
g.adjust(86, 95)
ok("Loading gives the sizes of that save. Sizes stay when another demon changes", loaded[80] == 150 and loaded[86] == 100 and L.eval("S.percents['80']==150 and S.percents['86']==95"))
g.S = kept
g.ONLOAD()
press(None, 0.3)
times = g.TIMES
g.LG = "en"
press(None, 0.3)
ok("When the language changes, the names are given again in that language", g.TIMES == times + 1 and rows()[0]["title"].startswith("enN") and rows()[-1]["group"] == "enR")


def tick(key=None, hold=None, up=None, dt=0.1):
    g.KEY, g.HOLD, g.UP = key, hold, up
    g.TICK(L.table(seconds=dt))
    g.settle()
    g.KEY = g.HOLD = g.UP = None


# dialogue
talks = collections.defaultdict(dict)
for m in g.M.values():
    m = py(m)
    talks[m["asset"].split("/")[-1]][m["label"]] = m["set"]["MessageTextPages"][1]["value"]
french = next((t["Navi_CheckGimmick"].pop("fr") for t in talks.values() if "fr" in t["Navi_CheckGimmick"]), None)      # languages with only own lines
german = next((t["Navi_Get"].pop("de") for t in talks.values() if "de" in t["Navi_Get"]), None)
broken = [(a, l, c) for a, v in talks.items() for l, t in v.items() for c, s in t.items()
          if len(t) != 6 or not s or re.search(r"\{[iu]\}", s)]
ok(f"The dialogue is complete ({len(talks)} demons x 9 entries)", all(len(v) == 9 for v in talks.values()) and not broken)


def talk(number):
    g.S = L.table(chosen=number)
    g.ONLOAD()
    call = L.table(NaviType="E_NAVI_DEVIL_DEV059_PIXIE", MsgAsset="orig")
    g.fire("m", call)
    return call.MsgAsset


rows = L.eval("load(DEM)()")
silent = [rows[i][3] for i in range(1, len(rows) + 1) if talk(rows[i][1]) == "orig"]
ok("Every demon speaks its own dialogue" + (f" (missing: {silent})" if silent else ""), not silent)

# demons added by other mods
files = {n: talk(n).split(".")[-1] for n in ADDED | {58}}
ok("The dialogue files of added demons differ from those of other demons", len(set(files.values())) == 5)
said = lambda n, label, lang="ja": talks[files[n]][label][lang]
ok("The dialogue is named after the number of the added demon", all(said(n, "Navi_Get").startswith(f"<chara {n}>") for n in ADDED))
ok("Lines written by the player are used, and shared lines where there are none", said(1042, "Navi_CheckGimmick").endswith("自作の発見\n二行目")
   and "自作" not in said(1042, "Navi_Get") and french and french.endswith("Ici"))
ok("Lines of the demons of the game can be changed too", said(58, "Navi_Get").endswith("自作の入手"))
log = "\n".join(g.LOG.values())
ok("Mistakes in the player's files are skipped and logged", all(t in log for t in (
    "skipped: [1042] fnid", "skipped: [1042] after", "ja.lua: skipped: name", "custom/ko.lua: must be", "こわれた")))

# lines given by other mods
shared = lambda code, style, scene: L.execute(source(f"lang/{code}.lua"))["styles"][style][scene]
ok("Registered lines are used in the language of the game", said(1042, "Navi_Get").endswith("【作者の日本語】入手だホ！") and said(1042, "Navi_Get", "en").endswith("[Author's English] Got it, ho!"))
ok("The player's own lines come before registered ones", said(1042, "Navi_CheckGimmick").endswith("自作の発見\n二行目") and "Author" in said(1042, "Navi_CheckGimmick", "en"))
ok("The mod that registered first comes first, later ones fill the gaps", said(1042, "Navi_EncountEnd").endswith("あとの人の戦闘後"))
ok("A language without lines by the author in it or in Japanese and English gets its shared lines", said(1042, "Navi_Get", "ko").endswith(shared("ko", "heeho", "get").replace("{i}", "オイラ").replace("{u}", "キミ")))
ok("A demon with English lines only gets the shared Japanese lines in Japanese", "Author" not in said(1043, "Navi_Get") and said(1043, "Navi_Get", "zh-Hans").endswith(shared("zh-Hans", "girl", "get")))
ok("A language without shared lines gets the author's English", said(1043, "Navi_Get", "default").endswith("[Author's English] Got it!") and german.endswith("Deutsch"))
ok("Without the author's English, it gets the shared English", said(1050, "Navi_Get", "default").endswith(shared("en", "heeho", "get")))
ok("Mistakes in registered lines are skipped and logged", "だめ" not in said(58, "Navi_Get") and all(t in log for t in (
    "x.other ja: skipped: 58 (not a demon added by a mod)", "x.other ja: skipped: [1050] gett", "x.other ja: skipped: 名", "x.other: skipped: xx")))
give(g, L, "x.other", {"ja": {"1042": {"get": "遅い"}}})
ok("For a demon already called, the log says to restart the game", "x.other: [1042] was called before" in "\n".join(g.LOG.values()))
try:
    g.OFFER["add_lines"]("x.other")
    ok("Wrong use is an error of the caller", False)
except Exception as e:
    ok("Wrong use is an error of the caller", "add_lines takes" in str(e))
template = ROOT / "template"
who, missing = registers(g, L, template, {})
ok("Numbers are looked up by name. A demon that is not found is logged, the rest goes on", clean and "no demon my_mod_mira in author.my-demons" in missing)
registers(g, L, template, {"my_mod_mira": 1050})
info = json.loads((template / "mod.json").read_text(encoding="utf-8"))
ok("The template works as it is, and its id is the same in both places", who == info["id"] and f"{who} ja: 1 demons" in "\n".join(g.LOG.values()))
ok("The test mod with lines has the same main.lua as the template", (TEST / "main.lua").read_text(encoding="utf-8") == (template / "main.lua").read_text(encoding="utf-8").replace(who, "makiyayoi.any-demon-navi-test-lines").replace('"author.my-demons"', '"makiyayoi.any-demon-navi-test"'))
for number in (1042, 1043):
    ok(f"Gives the dialogue of [{number}]", talk(number).endswith(files[number]))
call = L.table(NaviType="E_NAVI_DEVIL_DEV355_ALICE", MsgAsset="/Game/X/NaviDevil_Dev355.NaviDevil_Dev355")
g.fire("m", call)
ok("The dialogue of official navigators not chosen with this mod is left alone", call.MsgAsset == "/Game/X/NaviDevil_Dev355.NaviDevil_Dev355")

# Dialogue camera: the camera is at ROOT + REL, the navigator at NAVI, its head TALL x factor above. 90 degrees wide
g.S = L.table(chosen=251)
g.cur = "E_NAVI_DEVIL_DEV059_PIXIE"
g.ONLOAD()
g.EVERY()
L.execute("""VIEW="hero" NAVI={X=100,Y=0,Z=50} TALL=150 SWAY=0 SIZE=1 BONES={"root","J_HeadTop","J_Head"} ROOT={X=0,Y=0,Z=0} REL={cam={X=-200,Y=0,Z=200},cam2={X=-200,Y=50,Z=200}} LOOK={X=1,Y=0,Z=0} WALL=nil SETS=0
local function at(k) local r=REL[k] return {X=ROOT.X+r.X,Y=ROOT.Y+r.Y,Z=ROOT.Z+r.Z} end CAMAT=at
local C=unreal.object.call unreal.object.call=function(p,f,v,...) if type(p)=="string" and p:find("^probe") then return C(p,f,v,...) end
 if f=="GetViewTarget" then return VIEW elseif f=="K2_GetPawn" then return "hero" elseif f=="GetComponentByClass" then return p=="shot" and "cam" or p=="shot2" and "cam2" or nil
 elseif f=="K2_GetActorLocation" then return NAVI elseif f=="K2_GetComponentLocation" then return at(p) elseif f=="GetForwardVector" then return LOOK
 elseif f=="GetRightVector" then return {X=0,Y=1,Z=0} elseif f=="GetUpVector" then return {X=0,Y=0,Z=1} elseif f=="GetCameraLocation" then return at("cam")
 elseif f=="K2_GetComponentsByClass" then return {"mesh"} elseif f=="GetAllSocketNames" then return BONES
 elseif f=="GetSocketLocation" then BONE=v return {X=NAVI.X,Y=NAVI.Y,Z=NAVI.Z+TALL*SIZE+SWAY}
 elseif f=="GetActorBounds" then return {X=NAVI.X,Y=NAVI.Y,Z=NAVI.Z+100},{X=50,Y=50,Z=100}
 elseif f=="ProjectWorldLocationToScreen" then return true,{X=960,Y=540}
 elseif f=="K2_SetWorldLocation" then SETS=SETS+1 REL[p]={X=v.X-ROOT.X,Y=v.Y-ROOT.Y,Z=v.Z-ROOT.Z} return elseif f=="K2_SetRelativeLocation" then REL[p]=v return end
 return C(p,f,v,...) end
local G=unreal.object.get unreal.object.get=function(p,k) if k=="RelativeLocation" then return REL[p] elseif k=="FieldOfView" then return 90 end return G(p,k) end
unreal.gameplay_statics=unreal.gameplay_statics or {} unreal.gameplay_statics.GetPlayerCameraManager=function() return "manager" end
unreal.system.SphereTraceSingle=function(a,b) if WALL then return true,{Location=WALL} end return false,{} end""")


def camera(name="cam"):
    v = g.CAMAT(name)
    return tuple(round(v[k]) for k in "XYZ")


def screen(name="cam"):
    """Where the head appears. 0 is the middle, 1 and -1 the edges"""
    v = g.CAMAT(name)
    depth = g.NAVI["X"] - v["X"]
    return round((g.NAVI["Y"] - v["Y"]) / depth, 2), round((g.NAVI["Z"] + g.TALL * g.SIZE - v["Z"]) / (depth * 9 / 16), 2)


def resize_to(percent):
    g.S = L.eval("function(f) return {chosen=251,percents={['251']=f}} end")(percent)
    g.SIZE = percent / 100
    g.ONLOAD()
    tick()


def start(view="shot"):
    g.fire("m", L.table(NaviType="E_NAVI_DEVIL_DEV059_PIXIE", MsgAsset="orig"))
    g.VIEW = view
    tick()


def finish():
    g.VIEW = "hero"
    tick()
    held_at = camera()
    for _ in range(35):
        tick()
    return held_at


def wait(seconds):
    for _ in range(round(seconds * 10)):
        tick()


def put(height):
    """The game puts the camera at the height of the face at the moment of talking"""
    g.REL["cam"] = L.table(X=-200, Y=0, Z=height)


resize_to(100)
start()
wait(3)
ok("Talking in the usual pose leaves the talk camera alone", camera() == (-200, 0, 200) and g.SETS == 0)
ok("The head bone is the one with the shortest name", g.BONE == "J_Head")
finish()
g.SWAY = 300
put(500)
start()
ok("When a gesture lifts the face, the camera starts where the game put it", camera() == (-200, 0, 500))
g.SWAY = 0
path = []
for _ in range(40):
    tick()
    path.append(camera()[2])
ok("Back in the usual pose, it comes down to the face", abs(camera()[2] - 200) <= 12 and camera()[0] == -200)
ok("It comes down smoothly and not too far", all(0 <= a - b <= 100 for a, b in zip([500] + path, path)))
held = camera()
for i in range(40):
    g.SWAY = 15 if i % 2 else -15
    tick()
ok("Small movements while talking do not move the camera", camera() == held)
g.SWAY = 0
finish()
ok("It goes back to its place only after the view has fully changed", camera() == (-200, 0, 500))
for percent in (60, 30):
    resize_to(percent)
    g.SWAY = 300 * g.SIZE
    put(50 + 450 * g.SIZE)
    start()
    g.SWAY = 0
    wait(4)
    ok(f"At {percent}% too, the face fits the view after a gesture and the distance stays", abs(screen()[1]) < 0.1 and camera()[0] == -200)
    finish()
resize_to(60)
put(140)
g.VIEW = "shot"
g.SETS = 0
wait(35)
g.SWAY = 300
wait(3)
ok("The camera is left alone outside of talks", g.SETS == 0)
g.SWAY = 0
finish()
put(400)
start()
ok("A camera that misses the face from the start is moved to it", screen() == (0, 0))
g.ROOT = L.table(X=50, Y=0, Z=0)
tick()
ok("The shift does not add up when the camera itself moves", camera() == (-150, 0, 140))
g.ROOT = L.table(X=0, Y=0, Z=0)
tick()
put(150)
tick()
ok("When the game places the camera anew, it is adjusted from there", camera() == (-200, 0, 150))
g.REL["cam2"] = L.table(X=-200, Y=50, Z=600)
g.VIEW = "shot2"
tick()
ok("Another camera in between is adjusted too", screen("cam2")[1] == 0)
finish()
ok("That camera is put back too", camera("cam2") == (-200, 50, 600))
resize_to(200)
put(350)
start()
ok("At 200% the camera moves back to twice the distance", camera() == (-500, 0, 350) and screen() == (0, 0))
finish()
g.WALL = L.table(X=-300, Y=0, Z=350)
start()
ok("It stops in front of a wall behind it", camera() == (-300, 0, 350))
finish()
g.WALL = L.table(X=90, Y=0, Z=350)
start()
ok("A hit right beside the demon does not count as a wall", camera() == (-500, 0, 350))
finish()
g.WALL = None
resize_to(100)
put(200)
g.LOOK = L.table(X=-1, Y=0, Z=0)
start()
ok("A camera that does not look at the demon is left alone", camera() == (-200, 0, 200))
finish()
g.LOOK = L.table(X=1, Y=0, Z=0)
g.fire("gaze", L.table(Socket="J_HeadTop"))
start()
ok("If the bone the game looks at in talks is the head, it is used", g.BONE == "J_HeadTop")
finish()
g.BONES = L.table("root")
g.fire("gaze", L.table(Socket="none"))
start()
wait(2)
ok("A demon without a head bone can talk too", abs(screen()[1]) < 1)
g.fire("cam_move", L.table(Location=L.table(X=1, Y=2, Z=3), Time=0))
finish()
g.VIEW = "hero"
logs = [x for x in g.LOG.values() if "camera" in x]
ok("The values of the game and the view after one second are logged", any("MovePosition Location=(1, 2, 3)" in x for x in logs) and any("after 1 s" in x for x in logs))
ok("No errors in the camera code", not [x for x in logs if "main" in x or "cannot" in x or "attempt" in x])

# items on the settings screen
B, b = L, g
items = list(b.REG["items"].values())
ok("The name and the version are given", b.REG["title"] == "Any Demon Navi" and re.fullmatch(r"\d+\.\d+\.\d+", b.REG["version"]))
ok("The Enabled checkbox comes first and is off at first", (items[0]["name"], items[0]["type"], items[0]["default"], items[0]["title"]) == ("enabled", "toggle", False, "Enabled"))
ok("Selected Demon is a long list. After going back to the original nobody is chosen", (items[1]["name"], items[1]["type"], items[1]["title"], items[1]["default"], items[1]["reset_title"]) == ("list", "list", "Selected Demon", "", "Restore Original"))
ok("Item Type is the last item and starts with what Pixie finds", len(items) == 3 and (items[2]["name"], items[2]["type"], items[2]["title"], items[2]["default"]) == ("item_type", "choice", "Item Type", "supplies"))
ok("Item Type has 5 choices in English, short enough for the menu", len(items[2]["choices"]) == 5 and all(x["title"].isascii() and len(x["title"]) <= 34 for x in items[2]["choices"].values()))
ok("While Enabled is off, the other items cannot be selected", [x["enabled_by"] for x in items] == [None, "enabled", "enabled"])
ok("add_lines is the only function open to other mods", list(g.OFFER.keys()) == ["add_lines"])


def words(value):
    """Gives the translated texts of the settings panel as (language, text)."""
    for key, x in value.items():
        if key in ("title", "help") and hasattr(x, "items"):
            yield from x.items()
        elif hasattr(x, "items"):
            yield from words(x)


shown = list(words(b.REG["items"]))
CODE = {"ja": "cp932", "en": "ascii", "ko": "euc-kr", "zh-Hans": "gb2312", "zh-Hant": "big5"}
labels = [x["title"] for x in b.REG["items"].values()]
ok("Item names are in English only", len(labels) == 3 and all(isinstance(x, str) and x.isascii() for x in labels))
ok("Help texts use only characters of their language", len(shown) == 15 and all(x.count("\n") == 1 for _, x in shown) and not [x for code, x in shown if x.encode(CODE[code], "ignore").decode(CODE[code]) != x])


# farewells
def farewell():
    call = L.table(ScriptMessageAsset=PIXIE, Label="Navi_GoodBye")
    g.fire("IMsgCtrl_DrawCommonMsgTextLabel", call)
    return call.ScriptMessageAsset


g.S = L.table(chosen=58)
g.ONLOAD()
g.cur = "E_NAVI_DEVIL_DEV059_PIXIE"
g.EVERY()
g.EV1()
ok("The farewell is spoken by the demon you have", farewell() != PIXIE)
g.cur = "E_NAVI_DEVIL_DEV355_ALICE"
g.EV1()
g.AFTER()
ok("Nothing is replaced for the real Pixie", farewell() == PIXIE)

# saves
g.S = L.table(chosen=251)
g.cur = "E_NAVI_DEVIL_DEV059_PIXIE"
g.ONLOAD()
g.EVERY()
ok("The chosen demon comes back from the save", g.id == 251)


# added demons and saves
g.S = L.table(chosen=1050)
g.cur = "E_NAVI_DEVIL_DEV059_PIXIE"
g.ONLOAD()
g.EVERY()
ok("An added demon comes back from the save too, with the size of the demon it is based on", g.id == 1050 and abs(g.P["Scale"] - next(rows[i][5] for i in range(1, len(rows) + 1) if rows[i][1] == 58)) < 1e-9)


def fresh():                        # loads everything anew, as if the game was started again
    lua = LuaRuntime()
    lua.globals().R, lua.globals().DEM = lua_file, source("demons.lua")
    lua.execute(GAME)
    lua.execute(source("main.lua"))
    return lua.globals(), lua


f, lua = fresh()
f.READY, f.S, f.cur = False, lua.table(chosen=1042), "E_NAVI_DEVIL_DEV059_PIXIE"
f.ONLOAD()
f.READY = True
f.EVERY()
ok("An added demon comes back even when loading takes long", f.id == 1042)
f, lua = fresh()
f.ADD, f.S, f.cur = lua.table(), lua.table(chosen=1042, previous="E_NAVI_DEVIL_DEV355_ALICE"), "E_NAVI_DEVIL_DEV059_PIXIE"
f.ONLOAD()
f.EVERY()
f, lua = fresh()
f.ADD = lua.eval("(function() local t={} for i=1003,1100 do t[i]={n=i,lv=9,f=58} end for i=900,909 do t[i]={n=i,lv=9,f=58} end for i=1163,1199 do t[i]={n=i,lv=9,f=58} end for i=651,680 do t[i]={n=i,lv=9,f=58} end for i=981,1000 do t[i]={n=i,lv=9,f=58} end return t end)()")
f.TICK(lua.table(seconds=0.3))
used = set()
for number in f.ADD.keys():
    f.choose(number)
    f.TICK(lua.table(seconds=0.3))
    call = lua.table(NaviType="E_NAVI_DEVIL_DEV059_PIXIE", MsgAsset="orig")
    f.fire("m", call)
    used.add(call.MsgAsset)
ok(f"Up to 187 added demons can talk in one session ({len(used - {'orig'})})", len(used - {"orig"}) == 187 and "orig" in used)
f, lua = fresh()
f.ADD, f.S, f.cur = lua.table(), lua.table(chosen=1042, previous="E_NAVI_DEVIL_DEV355_ALICE"), "E_NAVI_DEVIL_DEV059_PIXIE"
f.ONLOAD()
f.EVERY()
ok("When the mod that added the demon is gone, the original navigator comes back", f.cur == "E_NAVI_DEVIL_DEV355_ALICE" and f.S["chosen"] is None)


# Enabled on / off
ALICE, SLOT = "E_NAVI_DEVIL_DEV355_ALICE", "E_NAVI_DEVIL_DEV059_PIXIE"


def begin(cur=SLOT, **kept):        # a save was loaded and the waiting time is over
    global f, lua, mcm
    f, lua = fresh()

    def mcm(on, frames=1):
        f.set("enabled", on)
        for _ in range(frames):
            f.TICK(lua.table(seconds=0.1))
            f.settle()
    load(cur, **kept)


def load(cur, **kept):
    f.S, f.cur = lua.table(**kept), cur
    f.ONLOAD()
    f.EVERY()


def saved():
    return {k: v for k, v in f.S.items()}


# Sizes belong to each save. The limit at 100%
def shown():
    return f.SC[f.pw] / f.P["Scale"]


begin(chosen=251)
mcm(True, 30)
ok("Without a saved size it is 100%", abs(shown() - 1) < 1e-6 and f.PROBES == 1)
f.S = lua.eval("{chosen=251,percents={['251']=160,['59']='x',['60']=9999}}")
f.ONLOAD()
mcm(True, 30)
ok("The saved size is used. It is measured only once", abs(shown() - 1.6) < 1e-6 and f.PROBES == 1)
load(SLOT, chosen=251)
mcm(True, 30)
ok("In another save it is 100% again", abs(shown() - 1) < 1e-6)
for name, high, half, want in (("tall", 520, 100, 0.5), ("wide", 200, 350, 0.5), ("small", 80, 30, 1), ("just at the limit", 260, 175, 1)):
    begin(chosen=251)
    f.HIGH, f.HALF = high, half
    mcm(True, 30)
    ok(f"100% of a {name} demon is {want} times. The measured demon does not stay", abs(shown() - want) < 1e-6 and f.PROBES == 1 and f.PROBE is None)
begin(chosen=251)
f.HIGH, f.S = 520, lua.eval("{chosen=251,percents={['251']=200}}")
f.ONLOAD()
mcm(True, 30)
ok("A higher % goes above the limit", abs(shown() - 1) < 1e-6)
begin(chosen=251)
f.NOBONES = True
mcm(True, 30)
ok("If it cannot be measured, the size stays as it is, without trying again", abs(shown() - 1) < 1e-6 and f.PROBES == 1 and f.PROBE is None and "cannot measure" in f.LOGGED)

TUNED = 'S.percents={["251"]=160}'
begin(chosen=251, previous=ALICE)
lua.execute(TUNED)
f.ONLOAD()
f.EVERY()
mcm(True, 30)
ok("While it stays on, nothing changes", f.id == 251 and f.cur == SLOT and f.S["resting"] is None)
f.STOP = True
mcm(False, 3)
ok("In menus and talks, turning it off changes nothing yet", f.cur == SLOT)
f.STOP, f.BATTLE = False, True
mcm(False, 3)
ok("Nor in a battle", f.cur == SLOT)
f.BATTLE = False
mcm(False, 2)
ok("Turning it off brings back the original navigator", f.cur == ALICE and f.id == 355 and f.P["GoVoice"] == "orig" and saved().get("chosen") is None and f.S["resting"] == 251)
f.choose(60)
mcm(False, 2)
ok("While it is off, choosing calls nobody", f.cur == ALICE and f.S["resting"] == 251)
f.cur = "E_NAVI_DEVIL_DEV038_AMANOZAKO"
mcm(True, 2)
ok("Turning it on brings back the chosen demon and its size", f.cur == SLOT and f.id == 251 and abs(f.SC[f.pw] / f.P["Scale"] - 1.6) < 1e-6 and f.S["resting"] is None)
ok("A navigator that changed while it was off is the new original one", f.S["previous"] == "E_NAVI_DEVIL_DEV038_AMANOZAKO")


def ask(on):                        # the demon shown in "Selected Demon"
    mcm(on, 3)
    return f.SHOWN


names = [ask(True)]
f.cur = ALICE
f.EV1()
names.append(ask(True))
ok("The chosen demon is given, and is empty after a change on the field", names == [251, ""])
f.LG = "en"
load(ALICE, resting=251, previous=ALICE)
names = [ask(False)]
load(SLOT, chosen=58, previous=ALICE)
names.append(ask(True))
load(ALICE)
ok("The demon of the save is given while it is off and after loading", names + [ask(True)] == [251, 58, ""])

begin(chosen=251, previous="E_NAVI_DEVIL_NONE")
mcm(True, 30)
mcm(False, 2)
ok("Without an original navigator, off means none", f.cur == "E_NAVI_DEVIL_NONE")
begin(chosen=251, previous=SLOT)
mcm(True, 30)
mcm(False, 2)
ok("If the original is Pixie, off brings back the real Pixie", f.cur == SLOT and f.id == 59 and f.P["GoVoice"] == "orig")
f.EVERY()
mcm(True, 2)
mcm(False, 2)
ok("On and off can be repeated with Pixie too", f.cur == SLOT and f.id == 59 and f.S["resting"] == 251)

begin(cur=ALICE, resting=251, previous=ALICE)
mcm(True, 3)                        # ON from the save before is still there
mcm(False, 40)
ok("Loading a save that is off brings out no demon", f.cur == ALICE and f.S["resting"] == 251)
load(SLOT, chosen=58, previous=ALICE)
mcm(False, 3)                       # OFF from the save before is still there
mcm(True, 40)
ok("Loading a save that is on while it is off gives the demon of that save", f.cur == SLOT and f.id == 58 and f.S["resting"] is None)
f, lua = fresh()
f.SET = lua.table(enabled=False)
load(ALICE, resting=251, previous=ALICE)
for _ in range(60):
    f.TICK(lua.table(seconds=0.1))
ok("If it was never set it is off, and the remembered demon does not appear", f.cur == ALICE and f.S["resting"] == 251)
begin(cur=ALICE, resting=9999, previous=ALICE)
mcm(True, 40)
ok("If the remembered demon no longer exists, nothing happens", f.cur == ALICE and f.S["resting"] is None)

# Item Type
def finds(number, own=0, kind=0):   # what the game gets when it asks about a navigator
    call = lua.table(DevilID=number, ReturnValue=lua.table(m_DevilID=own, m_ExcavateType=kind, m_AddItemRate=0))
    f.fire("d", call)
    return call.ReturnValue["m_ExcavateType"]


begin(cur=SLOT, chosen=251, previous=ALICE)
mcm(True, 40)
ok("Without a choice the navigator finds what Pixie finds", finds(251) == 2 and finds(59, 59, 2) == 2)
got = []
for value in [x["value"] for x in items[2]["choices"].values()]:
    f.set("item_type", value)
    got.append((finds(251), finds(59, 59, 2)))
ok("Each Item Type gives its own finds, at once", got == [(k, k) for k in (2, 1, 3, 5, 4)])
ok("Other navigators keep their own finds", finds(355, 355, 3) == 3)
f.set("item_type", "gems")
mcm(False, 40)
ok("While Enabled is off, the game's own finds are back", f.cur == ALICE and finds(355, 355, 1) == 1 and finds(59, 59, 2) == 2 and finds(251) == 0)
mcm(True, 40)
ok("Switched on again, the chosen Item Type is back", finds(f.id) == 3)
f.choose("")
f.TICK(lua.table(seconds=0.3))
ok("After Restore Original, the game's own finds are back", f.cur == ALICE and finds(59, 59, 2) == 2)

print("\n" + ("All fine" if not ok.failed else f"{ok.failed} problems"))
sys.exit(1 if ok.failed else 0)
