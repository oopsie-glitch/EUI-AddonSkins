local UI=assert(loadfile('tests/helpers/eui_contract_ui.lua'))();UI.install()
local previousEUI,previousDB,previousTextures=EllesmereUI,_EDM_DB,_EDM_BarTextures
local ns={IsEnabled=function()return true end,AttachAccent=function()end}
assert(loadfile('EUIAddonSkins/Widgets.lua'))('EUIAddonSkins',ns)
local S={GetFont=function()return 'public-font','OUTLINE' end,GetAccentColor=function()return .1,.2,.3 end}
local H=ns.CreateSkinHelper(S,{})
local tab=UI.object('Button')
assert(H.Tab(tab,true)==false,'missing optional Tab method was consumed as success')
local calls=0
S.Tab=function(f)calls=calls+1;f.nativeTabPaint=true end
S.SetTabSelection=function(f,value)f.nativeSelection=value end
H.Tab(tab,true);H.Tab(tab,false)
assert(calls==1 and tab.nativeTabPaint and tab.nativeSelection==false,'late optional Tab capability did not recover')
local f=UI.object('Frame');f.protected=true
assert(H.Tab(f,true)==false and calls==1,'protected optional control was styled')
-- Missing optional callback methods must not be cached as installed hooks.
local owner={}
H.Hook(owner,'Refresh',function()calls=calls+1 end)
owner.Refresh=function()return 'native',nil,17 end
H.Hook(owner,'Refresh',function()calls=calls+1 end)
local a,b,c=owner.Refresh();assert(a=='native'and b==nil and c==17 and calls==2)
H.Hook(owner,'Refresh',function()error('duplicate hook')end);owner.Refresh();assert(calls==3)
-- Real MeterStyle fallback semantics, not an EUI profile mock implementation.
assert(loadfile('EUIAddonSkins/MeterStyle.lua'))('EUIAddonSkins',ns)
EllesmereUI=nil;_EDM_DB=nil;_EDM_BarTextures=nil
local style=ns.GetMeterStyle(S)
assert(style.font=='public-font'and style.texture=='Interface\\Buttons\\WHITE8X8'and style.height==18)
local profile={barHeight=23,barSpacing=4,barTexture='selected',hdrTextUseAccent=false,hdrTextColor={r=.7,g=.6,b=.5}}
_EDM_DB={profile={dm=profile}}
local textureCalls=0
EllesmereUI={GetFontPath=function(key)assert(key=='damageMeters');return nil end,
    GetFontOutlineFlag=function()return nil end,
    BuildBarTextureTables=function()textureCalls=textureCalls+1;return nil end}
style=ns.GetMeterStyle(S)
assert(style.font=='public-font'and style.height==23 and style.texture=='Interface\\Buttons\\WHITE8X8')
assert(style.titleColor[1]==.7 and profile.barTexture=='selected','native header preference changed')
_EDM_BarTextures={selected='selected-texture'}
EllesmereUI.GetFontPath=function()return 'module-font' end
EllesmereUI.ResolveTexturePath=function(t,name,fallback)assert(t==_EDM_BarTextures and name=='selected');return t[name]or fallback end
style=ns.GetMeterStyle(S)
assert(style.font=='module-font'and style.texture=='selected-texture'and textureCalls==1)
-- A failed optional resolver does not create a success cache; the next valid
-- getter invocation re-evaluates it without resetting any saved preferences.
EllesmereUI.ResolveTexturePath=function()error('controlled optional resolver failure')end
assert(not pcall(ns.GetMeterStyle,S))
EllesmereUI.ResolveTexturePath=function(t,name)return t[name]end
assert(ns.GetMeterStyle(S).texture=='selected-texture')
EllesmereUI,_EDM_DB,_EDM_BarTextures=previousEUI,previousDB,previousTextures
UI.restore()
print('PASS optional API late arrival, native returns, protected controls and real meter/profile fallbacks')
