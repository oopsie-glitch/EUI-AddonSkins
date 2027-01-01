-- Execute the pinned public dispatcher with controlled native services.
local UI=assert(loadfile('tests/helpers/eui_contract_ui.lua'))();UI.install()
local oldEUI,oldDB=EllesmereUI,EllesmereUIDB
local E={_skinRegistry={},ELLESMERE_GREEN={r=.1,g=.2,b=.3}}
EllesmereUI=E;EllesmereUIDB={thirdPartySkinAddons={Disabled=false}}
local calls,facades={},{}
local W={Theme={fontPath='font',fontFlag='',bgR=.08,bgG=.08,bgB=.08,bgA=1}}
W.Shell=function(key,frame,opts)calls[#calls+1]={key,frame,opts};return 'native',nil,17 end
W.OnLooksChanged=function(fn)calls.look=fn end
local ns={WSkin=W}
local function entry(name)
    local v={name=name,apply=function(S)facades[name]=S end}
    E._skinRegistry[#E._skinRegistry+1]=v;return v
end
entry('Owned');entry('Disabled')
assert(loadfile(assert(os.getenv('EUI_CONTRACT_API'))))('PinnedEUI',ns)
assert(not facades.Owned and not ns.TryDispatchThirdPartySkins())
local boot=UI.objects[#UI.objects];assert(boot.scripts.OnEvent)
boot.scripts.OnEvent(boot,'PLAYER_LOGIN')
local S=assert(facades.Owned);assert(not facades.Disabled and S.apiVersion==4)
local f=UI.object('Frame');local a,b,c=S.Shell(f,{})
assert(a=='native' and b==nil and c==17 and calls[1][1]=='tp:Owned' and calls[1][2]==f)
assert(S.Tab(f)==nil,'absent engine method should be harmless')
local helperNS={IsEnabled=function()return true end}
assert(loadfile('EUIAddonSkins/Widgets.lua'))('EUIAddonSkins',helperNS)
local H=helperNS.CreateSkinHelper(S,{})
local pending=UI.object('Button');H.Tab(pending,false)
local applied=0
W.Tab=function()applied=applied+1 end
H.Tab(pending,false)
assert(applied==0,'facade readiness ambiguity changed; reassess documented completion precondition')
-- The public facade exposes a function even while its engine method is absent.
-- Its nil result cannot distinguish a no-op from successful void styling.
W.Tab=function(target)return target,nil,23 end
a,b,c=S.Tab(f);assert(a==f and b==nil and c==23,'late-bound dispatch lost native returns')
assert(S.BorderRegion==nil and S.RemovePortrait==nil,'optional/private methods unexpectedly became facade exports')
local look=function()end;S.OnLooksChanged(look);assert(calls.look==look)
EllesmereUIDB.thirdPartySkinAddons.Owned=false;assert(not S.IsEnabled())
EllesmereUIDB.thirdPartySkinAddons.Disabled=true;assert(ns.TryDispatchThirdPartySkins())
assert(facades.Disabled and not ns.TryDispatchThirdPartySkins(),'dispatcher repeated registration')
local late=entry('Late');E._DispatchSkinRegistration(late);assert(facades.Late)
local broken={name='Broken',apply=function()error('expected callback fault')end}
E._DispatchSkinRegistration(broken);assert(#UI.errors==1)
local later=entry('AfterError');E._DispatchSkinRegistration(later);assert(facades.AfterError)
EllesmereUIDB.thirdPartySkinsOff=true;assert(not S.IsEnabled())
EUI_FACADE_CONTRACT_RESULT='late binding; nil returns; toggles; error isolation; optional exports; looks callback'
EllesmereUI,EllesmereUIDB=oldEUI,oldDB;UI.restore()
print('PASS pinned public facade contracts')
