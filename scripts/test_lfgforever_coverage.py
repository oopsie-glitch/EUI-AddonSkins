"""Exact-source lifecycle execution with isolated UI/service adapters; no live group actions."""
import ctypes,runpy,re,json,os,urllib.request
from pathlib import Path
runpy.run_path("scripts/inspect_lfgforever_coverage.py")
lua=ctypes.CDLL("liblua5.4.so.0")
lua.luaL_newstate.restype=ctypes.c_void_p
lua.luaL_openlibs.argtypes=[ctypes.c_void_p]
lua.luaL_loadbufferx.argtypes=[ctypes.c_void_p,ctypes.c_char_p,ctypes.c_size_t,ctypes.c_char_p,ctypes.c_char_p]
lua.lua_pcallk.argtypes=[ctypes.c_void_p,ctypes.c_int,ctypes.c_int,ctypes.c_int,ctypes.c_longlong,ctypes.c_void_p]
lua.lua_tolstring.argtypes=[ctypes.c_void_p,ctypes.c_int,ctypes.c_void_p];lua.lua_tolstring.restype=ctypes.c_char_p
lua.lua_close.argtypes=[ctypes.c_void_p]
lua.lua_getglobal.argtypes=[ctypes.c_void_p,ctypes.c_char_p]
def run(code,result=None):
 state=lua.luaL_newstate();lua.luaL_openlibs(state)
 try:
  raw=code.encode()
  rc=lua.luaL_loadbufferx(state,raw,len(raw),b"@lfg-source-lifecycle",None)
  if not rc:rc=lua.lua_pcallk(state,0,0,0,0,None)
  if rc:raise RuntimeError(lua.lua_tolstring(state,-1,None).decode())
  if result:
   lua.lua_getglobal(state,result.encode());return json.loads(lua.lua_tolstring(state,-1,None).decode())
 finally:lua.lua_close(state)
fixture=Path("tests/lfgforever_spec.lua").read_text()
for version in ("original","updated"):
 folder=Path("/tmp/lfg-coverage-"+version+"/LFGForever")
 def source(name):return(folder/"core"/name).read_text(encoding="utf-8-sig")
 for name,patterns in {
  "window.lua":["frame.Content = content","content.FilterPanel = filter","content.ListPanel = list","function LFGF.OpenForListing"],
  "main.lua":['"WowScrollBoxList"','"MinimalScrollBar"',"function LFGF.CreateScrollList"],
  "listpanel.lua":["view:SetElementFactory"],
  "whisperlog.lua":["view:SetElementInitializer"],
  "playerratings.lua":["view:SetElementInitializer","star.Unearned","star.Earned"],
 }.items():
  for pattern in patterns:assert pattern in source(name),(version,name,pattern)
 print("SOURCE_COMMON_PASS",version)
 if version=="original":
  legacy=fixture[:fixture.index("-- Updated 2.12.0:")]+fixture[fixture.index("p.star.scripts.OnClick(p.star);assert(p.star.rating==3)"):]
  run(legacy);continue
 raid=source("raidmanager.lua")
 start=raid.index("function LFGF.CreateRaidManager(panel)")
 end=re.search(r"^end\b",raid[start:],re.M).end()+start
 constructor=raid[start:end]
 assert constructor.rstrip().endswith("end")
 assert constructor.index("LFGF.BuildRaidConfig")<constructor.index("return manager")
 assert constructor.index("LFGF.BuildRaidGrid")<constructor.index("return manager")
 assert 'panel.RaidManager = raidManager' in source("filterpanel.lua")
 assert 'box.Fill = fill' in source("raidmanager_grid.lua") and 'box.Misfit = misfit' in source("raidmanager_grid.lua")
 assert 'rootDescription:CreateCheckbox' in source("filterpanel_groupclasses.lua")
 # Numeric/string constants are read from their original declarations.
 constants=[]
 for name,value in re.findall(r"^local ([A-Z][A-Z0-9_]*)\s*=\s*([^\n]+)",raid,re.M):
  value=value.split("--")[0].strip()
  if re.fullmatch(r"[-.\d]+|\"[^\"]*\"|'[^']*'",value):constants.append("local "+name+"="+value)
 factory=r'''
 LFG_SOURCE_CREATE_RAID=function(panel,make,button,label,texture)
  panel.Layout=setmetatable({},{__index=function()return 600 end})
  local function frame(kind,_,parent)
   local f=make(kind,parent)
   function f:SetPoint()end
   function f:ClearAllPoints()end
   function f:SetHeight(v)self.height=v end
   function f:SetSize(w,h)self.width,self.height=w,h end
   function f:SetScrollChild(c)self.scrollChild=c end
   function f:SetVerticalScroll(v)self.scroll=v end
   function f:SetHideIfUnscrollable()end
   function f:SetShown(v)self.shown=v end
   return f
  end
  local CreateFrame=frame
  local function notice(parent)
   local f=frame("Frame",nil,parent);f.Text=label(f);return f
  end
  local BuildNotice=notice
  local function FitNotice()end
  local Shared={}
  function Shared.BuildSection(parent)
   local f=frame("Frame",nil,parent);f.Content=frame("Frame",nil,f)
   f.Title=label(f);f.Header=button(f);return f
  end
  function Shared.SetSectionCollapsed(section,value)section.collapsed=value end
  local L=setmetatable({},{__index=function(_,k)return k end})
  local LFGF={CollapsedFilterSections=function()return{}end,SetFilterSectionCollapsed=function()end}
  local function BuildTemplateControls(manager,section)
   manager.SaveNewTemplateLink=button(section.Content)
   manager.ResetRaidLink=button(section.Content)
  end
  local function BuildAutoRespond(manager,section)manager.AutoRespondButton=button(section.Content)end
  local function BuildSendLootRules(manager,section)manager.SendLootRulesButton=button(section.Content)end
  function LFGF.BuildRaidConfig(manager,section)
   local f=frame("Frame",nil,section.Content);manager.LootRules=f
   f.SizeDropdown=frame("DropdownButton",nil,f)
   f.NoteBox=frame("EditBox",nil,f)
   function f.NoteBox:GetFont()return "native",12,""end
   function f.NoteBox:GetTextColor()return .1,.7,.3,1 end
   function f.NoteBox:SetTextColor()end
   function f.NoteBox:SetFont()end
   f.NoteCopy=button(f);f.NoteHelp=button(f)
   for _,key in ipairs({"MsOsCheck","SoftReserveCheck","HardReserveCheck","LootCouncilCheck"})do
    local check=frame("CheckButton",nil,f);check.Checked=texture();check.value=false
    check.scripts.OnClick=function(self)self.value=not self.value end
    f[key]=check
   end
  end
  function LFGF.BuildRaidGrid(manager,section)
   local f=frame("Frame",nil,section.Content)
   local b=button(f);b.Fill=texture();b.Fill:SetColorTexture(.3,.5,.9,1)
   b.Misfit=texture();b.Role=texture();b.Name=b.Text
   b.scripts.OnDragStart=function(self)self.dragging=true end
   f.CellBoxes={b};return f
  end
  local ScrollUtil={InitScrollFrameWithScrollBar=function()end}
  local EventRegistry={RegisterCallback=function()end}
 '''
 factory+="\n".join(constants)+"\n"+constructor+"\nreturn LFGF.CreateRaidManager(panel)\nend\n"
 run(factory+fixture)
 print("SOURCE_CONSTRUCTOR_PASS updated: actual completed raid constructor; native group/data/network services excluded")

# Baseline sensitivity: the released adapter misses the newly published page.
runtime=Path("EUIAddonSkins/Skins/LFGForever.lua");candidate=runtime.read_bytes()
baseline=urllib.request.urlopen("https://raw.githubusercontent.com/oopsie-glitch/EUI-AddonSkins/5648e521a89d4715128aaf7fa3c7427790203b5e/EUIAddonSkins/Skins/LFGForever.lua").read()
try:
 runtime.write_bytes(baseline)
 try:run(factory+fixture)
 except RuntimeError as err:
  assert "Raid manager page was not observed" in str(err),str(err)
  print("EXPECTED_RELEASED_RAID_FAILURE",str(err))
 else:raise AssertionError("Released adapter unexpectedly passed the raid page assertion")
finally:runtime.write_bytes(candidate)
# Public menu compositor helper comparison; known missing baseline cosmetics
# are deliberately permitted only in the explicitly labelled benchmark mode.
import statistics
menu=Path("EUIAddonSkins/Menus.lua");fixed=menu.read_bytes()
released=urllib.request.urlopen("https://raw.githubusercontent.com/oopsie-glitch/EUI-AddonSkins/5648e521a89d4715128aaf7fa3c7427790203b5e/EUIAddonSkins/Menus.lua").read()
menu_fixture=Path("tests/menus_spec.lua").read_text()
try:
 for name,data,prefix in (("released",released,"LFG_CHECK_COMPARE=true;"),("candidate",fixed,"")):
  menu.write_bytes(data)
  trials=[run("C_Timer={};"+prefix+menu_fixture,"LFG_CHECK_RESULT")for _ in range(5)]
  print("MENU_FIVE_TRIAL",name,json.dumps({key:{"median":statistics.median(t[key]for t in trials),"min":min(t[key]for t in trials),"max":max(t[key]for t in trials)}for key in trials[0]}))
finally:menu.write_bytes(fixed)


# Matched helper workload against the reviewed PR head. Exclude only the new
# follow-up assertions which intentionally fail that head; run them above/below
# against the corrected helper, including actual Vanilla construction.
old_menu=urllib.request.urlopen("https://raw.githubusercontent.com/oopsie-glitch/EUI-AddonSkins/1d59436205e9b13f94bcf404c83b90a18ac34e09/EUIAddonSkins/Menus.lua").read()
begin=menu_fixture.index("-- The Forever/Vanilla renderer creates one texture")
end=menu_fixture.index("-- KiwiFarm's Appearance submenu",begin)
matched_fixture=menu_fixture[:begin]+menu_fixture[end:]
try:
 for name,data in (("previous_pr",old_menu),("corrected",fixed)):
  menu.write_bytes(data)
  trials=[run("C_Timer={};"+matched_fixture,"LFG_CHECK_RESULT")for _ in range(5)]
  print("MENU_FOLLOWUP_FIVE_TRIAL",name,json.dumps({key:{"median":statistics.median(t[key]for t in trials),"min":min(t[key]for t in trials),"max":max(t[key]for t in trials)}for key in trials[0]}))
finally:menu.write_bytes(fixed)

# Public client menu contracts used by the narrowly opted-in extension.
client_ref="440c243e015489ff216f2f57a92530ee10643c2d"
for name,patterns in {
 "Menu.lua":["function BaseMenuDescriptionMixin:AddResetter","securecallfunction(SecureCallResetters, frame)","compositor:Detach()"],
 "MenuTemplates.lua":["frame.leftTexture1 = leftTexture1","frame.leftTexture2 = leftTexture2","function MenuTemplates.CreateCheckbox"],
 "Compositor.lua":["function CompositorMixin:AttachTexture","function CompositorMixin:Detach"],
}.items():
 code=urllib.request.urlopen("https://raw.githubusercontent.com/Gethe/wow-ui-source/"+client_ref+"/Interface/AddOns/Blizzard_Menu/"+name).read().decode()
 for pattern in patterns:assert pattern in code,(name,pattern)
 print("PUBLIC_COMPOSITOR_CONTRACT",client_ref,name)

# Follow-up: execute the exact client Vanilla checkbox constructor, rather than
# assuming Mainline's two-texture implementation.
vanilla=urllib.request.urlopen("https://raw.githubusercontent.com/Gethe/wow-ui-source/"+client_ref+"/Interface/AddOns/Blizzard_Menu/Vanilla/MenuVariants.lua").read().decode()
assert "frame.leftTexture1 = leftTexture1" in vanilla
assert "frame.leftTexture2 =" not in vanilla
run("local MenuVariants={};"+vanilla+"\nLFG_NATIVE_VANILLA_CHECKBOX=MenuVariants.CreateCheckbox; C_Timer={};"+menu_fixture)
print("SOURCE_VANILLA_CHECKBOX_PASS",client_ref)
# The previous PR head passes earlier coverage but fails the new runtime and
# preconstruction ownership regressions. Restore files even on unexpected errors.
prior_ref="1d59436205e9b13f94bcf404c83b90a18ac34e09"
for path,code,expected in (
 (runtime,factory+fixture,"Forever Button-typed dropdown"),
 (menu,"C_Timer={};"+menu_fixture,"missing pre-construction")):
 saved=path.read_bytes()
 try:
  path.write_bytes(urllib.request.urlopen("https://raw.githubusercontent.com/oopsie-glitch/EUI-AddonSkins/"+prior_ref+"/"+path.as_posix()).read())
  try:run(code)
  except RuntimeError as err:
   assert expected in str(err),str(err)
   print("EXPECTED_PREVIOUS_PR_FAILURE",path.as_posix(),str(err))
  else:raise AssertionError("Previous PR unexpectedly passed follow-up regression")
 finally:path.write_bytes(saved)
# Source ordering evidence: descriptions registered before OpenMenu, public
# OnShow emitted before first draw, only then added to manager open-menu list.
drop=urllib.request.urlopen("https://raw.githubusercontent.com/Gethe/wow-ui-source/"+client_ref+"/Interface/AddOns/Blizzard_Menu/DropdownButton.lua").read().decode()
assert "function DropdownButtonMixin:RegisterMenu" in drop
assert "function DropdownButtonMixin:GetMenuDescription" in drop
native_menu=urllib.request.urlopen("https://raw.githubusercontent.com/Gethe/wow-ui-source/"+client_ref+"/Interface/AddOns/Blizzard_Menu/Menu.lua").read().decode()
assert 'MenuProxy.OnShow' in native_menu
assert native_menu.index("securecallfunction(menu.Open,")<native_menu.index("proxy:Show()")
assert native_menu.index("proxy:Show()")<native_menu.index("self.menus:Insert(menu)")
listing=urllib.request.urlopen("https://raw.githubusercontent.com/Gethe/wow-ui-source/"+client_ref+"/Interface/AddOns/Blizzard_GroupFinder_VanillaStyle/Classic/Blizzard_LFGVanilla_Listing.xml").read().decode()
assert 'name="LFGListingFrame"' in listing
assert "LFGListingRoleButtonTemplate" in listing
print("PUBLIC_FIRST_DRAW_AND_NATIVE_LISTING_OWNERSHIP_PASS",client_ref)

# Current approved head must fail the paint-order regression without bypassing
# native selection assertions. The candidate must pass the complete fixture.
current=menu.read_bytes()
try:
 menu.write_bytes(urllib.request.urlopen("https://raw.githubusercontent.com/oopsie-glitch/EUI-AddonSkins/3ade39cda3a16b95a7ff6ba1ece1fd79a1ece220/EUIAddonSkins/Menus.lua").read())
 try:run("C_Timer={};"+menu_fixture)
 except RuntimeError as err:
  assert "initial selected indicator occluded" in str(err),str(err)
  print("EXPECTED_INITIAL_STATE_FAILURE",str(err))
 else:raise AssertionError("Approved head unexpectedly passed pooled initial paint")
finally:menu.write_bytes(current)
run("C_Timer={};"+menu_fixture)
print("CORRECTED_INITIAL_STATE_PASS")
