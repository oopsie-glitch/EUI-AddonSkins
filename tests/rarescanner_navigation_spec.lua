-- Development-only native navigation test; never loaded by a player TOC.
local root=assert(os.getenv('RARESCANNER_SOURCE'))..'/Forever/'
local function read(name)
 local f=assert(io.open(root..name));local s=f:read('*a'):gsub('\r\n','\n');f:close();return s
end
local function extract(s,signature)
 local a=assert(s:find(signature,1,true),signature)
 local b=s:find('\nlocal function ',a+1,true)
 local c=s:find('\nfunction ',a+1,true)
 if c and (not b or c<b) then b=c end
 return s:sub(a,b and b-1 or #s)
end
local combat,locked=false,false
local calls,waypoints=0,0
local button={shown=true,atlasName='testNpc',wantedOffer=nil}
local fail=function() error('navigation reached detection, persistence, telemetry or timer path') end
local config={
 IsDisplayingNavigationArrows=function() return true end,IsButtonDisplaying=function() return true end,
 IsNavigationLockEnabled=function() return locked end,IsShowingAutoGuidanceIcons=function() return false end}
local constants={NPCS_WITH_PRE_EVENT={},CONTAINERS_WITH_PRE_EVENT={},NPC_VIGNETTE='testNpc',
 CONTAINER_WITH_NPC_VIGNETTE={},NPCS_WITH_EVENT_VIGNETTE={},NPCS_WITH_CONTAINER_VIGNETTE={},
 EVENTS_WITH_NPC_VIGNETTE={},CONTAINERS_WITH_EVENT_VIGNETTE={},
 IsNpcAtlas=function(a) return a=='testNpc' end,IsContainerAtlas=function() return false end,
 IsEventAtlas=function() return false end,IsContainerPvpAtlas=function() return false end,
 IsScanneableAtlas=function() return true end,DEBUG_MODE=false}
local function split(_,s) local t={};for v in s:gmatch('[^-]+') do t[#t+1]=v end;return table.unpack(t) end
local env=setmetatable({
 RSButtonHandler={},RSRecentlySeenTracker={},RSConstants=constants,RSConfigDB=config,
 RSGeneralDB={GetBestMapForUnit=function() return nil end,GetCinematicPlaying=function() return false end},
 RSNpcDB={GetNpcName=function() return 'Sandworm' end,GetInternalNpcInfo=function() end},
 RSContainerDB={GetInternalContainerInfo=function() end},RSUtils={Contains=function() return false end},
 RSNotificationTracker={IsAlreadyNotificated=function(_,nav) assert(nav);return false end},
 RSTelemetry={OnEntityFound=fail},C_Timer={NewTimer=fail,NewTicker=fail},InitResetRecentlySeenTimer=fail,
 IsInInstance=function() return false end,UnitOnTaxi=function() return false end,
 C_PetBattles={IsInBattle=function() return false end},InCombatLockdown=function() return combat end,
 strsplit=split,tempVignettePos={},wipe=function(t) for k in pairs(t) do t[k]=nil end end,
 RSWantedPopup={OnButtonHidden=function(offer) assert(offer==nil) end}
 },{__index=_G})
local seen=read('RSRecentlySeenTracker.lua')
assert(load(extract(seen,'function RSRecentlySeenTracker.AddRecentlySeen('),'@native/recently-seen','t',env))()
local handler=read('RSButtonHandler.lua')
local code=extract(handler,'local function FixVignetteInfo(')..'\n'..
 extract(handler,'local function ShowAlert(')..'\n'..extract(handler,'function RSButtonHandler.AddAlert(')
assert(load(code,'@native/button-handler','t',env))()
local realAddAlert=env.RSButtonHandler.AddAlert
env.RSButtonHandler.AddAlert=function(b,info,nav)
 assert(nav==true and info.mapID==nil and info.x==nil and info.y==nil)
 calls=calls+1;return realAddAlert(b,info,nav)
end
local libs={
 RareScannerWaypoints={AddAutomaticWaypoint=function(map,x,y) assert(map==nil and x==nil and y==nil);waypoints=waypoints+1 end},
 RareScannerButtonHandler=env.RSButtonHandler,RareScannerTooltip={Tooltip={
 SetOwner=function(self,owner) self.owner=owner end,SetText=function(self,text) self.text=text end,
 Show=function(self) self.shown=true end,Hide=function(self) self.shown=false end}}}
local private={db={display={navigationLockEntity=false}},ImportLib=function(name) return assert(libs[name],name) end}
env.LibStub=function(name) assert(name=='AceLocale-3.0');return {GetLocale=function() return {} end} end
assert(load(read('RSNavigationMixin.lua'),'@native/navigation','t',env))('RareScanner',private)
local function navFrame()
 return setmetatable({ShowAnim={Play=function() end,Stop=function() end},GetParent=function() return button end,
  SetShown=function(self,v) self.shown=v end,Hide=function(self) self.shown=false end},{__index=env.RSNavigationMixin})
end
button.NextButton,button.PreviousButton=navFrame(),navFrame()
button.IsShown=function(self) return self.shown end
button.Hide=function(self)
 self.shown=false;self.entityID=nil;self.name=nil;self.NextButton:Reset();self.PreviousButton:Reset()
end
button.ModelView={ClearModel=function() end,Hide=function() end}
env.scanner_button=button;env.RARESCANNER_BUTTON=button
local alert=read('RareScanner.lua')
assert(load(extract(alert,'function scanner_button:HideButton()')..'\n'..
 extract(alert,'function scanner_button:UpdateNavigationArrows()'),'@native/hide-and-nav','t',env))()
button.ShowButton=function(self) self.shown=true;self:UpdateNavigationArrows() end
local f=assert(io.open('tests/manual/rarescanner-navigation-macro.txt'));local macro=f:read('*a'):gsub('%s+$','');f:close()
assert(#macro<=255 and macro:sub(1,5)=='/run ')
local run=assert(load(macro:sub(6),'@manual/navigation-macro','t',env))
for _,lock in ipairs({false,true}) do
 locked=lock;private.db.display.navigationLockEntity=lock;button.shown=true;button.atlasName='testNpc'
 run()
 assert(button.entityID==17075 and button.NextButton.shown and button.PreviousButton.shown,'middle must show both arrows')
 button.PreviousButton:OnPreviousMouseDown('LeftButton')
 assert(not button.PreviousButton.shown and button.NextButton.shown,'first entry')
 button.NextButton:OnNextMouseDown('LeftButton')
 assert(button.PreviousButton.shown and button.NextButton.shown,'middle entry')
 button.NextButton:OnNextMouseDown('LeftButton')
 assert(button.PreviousButton.shown and not button.NextButton.shown,'last entry')
 local old=calls;combat=true;run();button.PreviousButton:OnPreviousMouseDown('LeftButton');assert(calls==old)
 combat=false;button:HideButton()
 assert(not button.shown and not button.NextButton:EnableNextButton() and not button.PreviousButton:EnablePreviousButton())
end
button.NextButton:OnNextEnter()
assert(libs.RareScannerTooltip.Tooltip.shown and libs.RareScannerTooltip.Tooltip.owner==button.NextButton)
button.NextButton:OnNextLeave();assert(not libs.RareScannerTooltip.Tooltip.shown)
button.PreviousButton:OnPreviousEnter()
assert(libs.RareScannerTooltip.Tooltip.shown and libs.RareScannerTooltip.Tooltip.owner==button.PreviousButton)
button.PreviousButton:OnPreviousLeave();assert(not libs.RareScannerTooltip.Tooltip.shown)
assert(calls==8 and waypoints==14)
print('PASS: actual native navigation + AddAlert navigation-only path + recently-seen guard; 3 entries, both lock modes, native clicks, combat refusal and cleanup')
