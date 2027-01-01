-- Execute the production Gargul/Scoped/Widgets path in the existing UI fixture.
unpack=unpack or table.unpack
local file=assert(io.open('tests/legacy_controls_spec.lua','r'))
local original=file:read('*a');file:close()
local prefix=assert(original:find('-- Exercise the adapters, not just utility primitives.',1,true))
local start=assert(original:find('local fills = 0; S.ApplyBarFill',1,true))
local finish=assert(original:find("combat = true\nlocal late = frame('Button', 'Attune_Node_43'",start,true))
local code=original:sub(1,prefix-1)..[[
local modules={}
function ns.RegisterModule(id,_,available,install)modules[id]={available=available,install=install}end
assert(loadfile('EUIAddonSkins/Scoped.lua'))('EUIAddonSkins',ns)
local function flush()while #timers>0 do local batch=timers;timers={};for _,fn in ipairs(batch)do fn()end end end
]]..original:sub(start,finish-1)
local setup=[==[
-- Old AceGUI/Slider paths keep their original primitive. Only the new test
-- bars execute the actual pinned WindowEngine implementation in source runs.
local queueScope={}
Gargul.Interface.GDKP={BidderQueue=queueScope}
Gargul.UI.Widgets=setmetatable({},{__mode='k'})
local queuePrimitive=S.ScrollBar
local primitiveCalls=0
local enginePath=os.getenv('GARGUL_QUEUE_EUI')
local engine
if enginePath then engine=assert(loadfile(enginePath))()
else
    local function FadeRegions(f)
        if f:IsForbidden()then return end
        for _,t in ipairs({f:GetRegions()})do t:SetAlpha(0)end
    end
    engine=function(bar)FadeRegions(bar.Track)end
end
S.ScrollBar=function(bar,...)
    if bar.queueContract then primitiveCalls=primitiveCalls+1;if bar.queueProbe then return 'foreign-native',nil,17 end;return engine(bar,...)end
    return queuePrimitive(bar,...)
end
local ui={Widgets=Gargul.UI.Widgets}
function ui:theme()return {ScrollBar={width=5,edge=2,minThumb=8,track={.1,.1,.1,1},thumb={1,1,1,.3},thumbHover={1,1,1,.6}}}end
function ui:adopt(f,_,methods)
    for k,v in pairs(methods)do f[k]=v end
    self.Widgets[f]=true
    f.restyle=function(self)self:applyStyle(ui:theme())end
end
function ui:enableWidgetScripts()end
local nativePath=os.getenv('GARGUL_QUEUE_SCROLLBAR')
if nativePath then assert(loadfile(nativePath))('Gargul',{UI=ui})
else
    function ui.ScrollBar(parent)
        local f=CreateFrame('Frame',nil,parent);f.Track=f:CreateTexture();f.Thumb=f:CreateTexture()
        ui.Widgets[f]=true
        f.update=function(self,visible,total,position)self.position=position;self.fraction=visible/total;return self end
        f.onScroll=function(self,fn)self.onScrollHandler=fn;return self end
        return f
    end
end
local function NewQueue()
    local window=frame('Frame','GargulUI_BidderQueue_Window',UIParent)
    local list=frame('Frame',nil,window)
    local bar=ui.ScrollBar(list);list.ScrollBar=bar;bar.queueContract=true
    bar.Track.IsForbidden=function()return false end
    bar.Thumb.IsForbidden=function()return false end
    -- Textures deliberately have no GetRegions/CreateTexture: the defect.
    assert(bar.Track.GetRegions==nil and bar.Thumb.GetRegions==nil)
    queueScope.Window=window;queueScope.List=list
    queueScope.build=function(self)return self.Window end
    queueScope.refreshTable=function(self)self.List.ScrollBar:update(2,20,.25);return true end
    return window,list,bar
end
local openPath=os.getenv('GARGUL_QUEUE_OPEN')
if openPath then
    local methods=assert(loadfile(openPath))()({flush=function()end},{get=function()return true end})
    queueScope.open,queueScope.close=methods.open,methods.close
else
    queueScope.open=function(self)local w=self:build();if not self:refreshTable()then return end;w:Show();return w end
    queueScope.close=function(self)self.Window:Hide()end
end
local queueWindow,queueList,queueBar=NewQueue()
local trackAlpha,thumbAlpha=queueBar.Track:GetAlpha(),queueBar.Thumb:GetAlpha()
local queueFacade
local createHelper=ns.CreateSkinHelper
ns.CreateSkinHelper=function(s,...)queueFacade=s;return createHelper(s,...)end
]==]
local assertions=[==[
assert(queueScope:open()==queueWindow,'native open return changed');flush()
assert(primitiveCalls==0,'texture-backed Gargul bar reached the MinimalScrollBar primitive')
assert(queueBar.Track:GetAlpha()==trackAlpha and queueBar.Thumb:GetAlpha()==thumbAlpha,'native track/thumb changed')
local installedOpen=queueScope.open
local counts=function()
    local frames,textures,fonts=0,0,0
    local function walk(f)
        frames=frames+1
        for _,r in ipairs(f.regions)do if r.kind=='FontString'then fonts=fonts+1 else textures=textures+1 end end
        for _,c in ipairs(f.children)do walk(c)end
    end
    walk(queueWindow);return frames,textures,fonts,hooksCreated
end
local samples={}
local function sample(name,n,fn)
    collectgarbage('collect');local retained=collectgarbage('count');collectgarbage('stop')
    local a,b,c,d=counts();local began=os.clock()
    for i=1,n do fn(i)end
    local ms=(os.clock()-began)*1000;local churn=collectgarbage('count')-retained
    local aa,bb,cc,dd=counts()
    assert(a==aa and b==bb and c==cc and d==dd,'warm queue objects/hooks grew')
    collectgarbage('restart');collectgarbage('collect')
    samples[#samples+1]=string.format('"%s":{"operations":%d,"ms":%.6f,"churn_KiB":%.6f,"retained_KiB":%.6f}',name,n,ms,churn,collectgarbage('count')-retained)
end
sample('reopen',1000,function()queueScope:close();assert(queueScope:open()==queueWindow);flush()end)
local scans=auditScans[queueWindow]or 0
sample('queue_updates',10000,function(i)queueBar:update(2,20,(i%19)/18)end)
assert((auditScans[queueWindow]or 0)==scans,'native row/scroll updates gained traversal')
sample('refresh',1000,function()modules.Gargul.refresh();flush()end)
assert(queueScope.open==installedOpen and primitiveCalls==0,'hooks accumulated or primitive retried')
-- Ordinary MinimalScrollBars and old sliders still use the original API.
local nativeBar=frame('Frame',nil,queueWindow)
nativeBar.Track=frame('Frame',nil,nativeBar)
nativeBar.Track.Thumb=frame('Frame',nil,nativeBar.Track)
nativeBar.queueContract=true
queueList.ScrollBar=nativeBar;modules.Gargul.refresh();flush()
assert(primitiveCalls>0,'foreign/MinimalScrollBar contract was blanket-excluded')
queueList.ScrollBar=queueBar
queueBar.queueProbe=true;Gargul.UI.Widgets[queueBar]=nil
local a,b,c=queueFacade.ScrollBar(queueBar,'native-argument')
assert(a=='foreign-native' and b==nil and c==17,'forwarded primitive lost nil-containing returns')
Gargul.UI.Widgets[queueBar]=true;queueBar.queueProbe=nil
-- Foreign/reparented records must reach the original dispatch, not the exemption.
local registry=Gargul.UI.Widgets;queueBar.queueProbe=true
local calls=primitiveCalls
registry[queueBar]=nil;modules.Gargul.refresh();flush()
assert(primitiveCalls>calls,'non-owned texture bar was incorrectly exempted')
registry[queueBar]=true;calls=primitiveCalls
local parent=queueBar.Track.parent;queueBar.Track.parent=queueWindow
modules.Gargul.refresh();flush()
assert(primitiveCalls>calls,'reparented region retained stale ownership')
queueBar.Track.parent=parent;queueBar.queueProbe=nil;calls=primitiveCalls
-- Late replacement while enabled is discovered by the existing completion hook.
queueScope:close()
queueWindow,queueList,queueBar=NewQueue()
assert(queueScope:open()==queueWindow);flush();assert(queueWindow.shell,'late native window missed completion')
queueScope:close();enabled=false
local oldWindow=queueWindow
queueWindow,queueList,queueBar=NewQueue()
assert(queueScope:open()==queueWindow);assert(not queueWindow.shell,'disabled queue styled')
enabled=true;combat=true
queueScope:open();assert(not queueWindow.shell,'combat queue styled')
combat=false
for _,event in ipairs(events)do if event.events and event.events.PLAYER_REGEN_ENABLED then event.hooks.OnEvent(event,'PLAYER_REGEN_ENABLED')end end
flush();assert(queueWindow.shell,'combat recovery missed queue')
assert(primitiveCalls==calls,'native bar was repeatedly sent to the wrong primitive')
assert(S.ScrollBar~=queuePrimitive,'fixture lost primitive control')
GARGUL_QUEUE_RESULT='{'..table.concat(samples,',')..'}'
print('PASS Gargul texture-backed queue bars, source open returns, old/foreign bars, disabled/combat, warm resources and zero update scans')
]==]
local needle='modules.Gargul.install(S, modules.Gargul); flush()'
local at=assert(code:find(needle,1,true));code=code:sub(1,at-1)..setup..code:sub(at)
at=assert(code:find(needle,1,true));at=at+#needle
code=code:sub(1,at)..assertions
assert(load(code,'@gargul_queue_generated'))()
