-- LFG Forever 2.6.0 source-shaped UI; no target business logic is replaced.
do
local keys={"CreateFrame","InCombatLockdown","hooksecurefunc","geterrorhandler","LFGForeverFrame","LFGForever_ToggleWindow","LFGForever_OnAddonCompartmentClick","LFGForeverMinimapButton","LFGForeverSearchKeyButton","LFGForeverBlizzardTab","SlashCmdList","Menu","EventRegistry"}
local saved={};for _,k in ipairs(keys)do saved[k]=_G[k]end
local combat,enabled=false,true
local stats={frames=0,textures=0,hooks=0,fonts=0,colors=0,reads=0,popup=0}
local errors,looks,events={},{},{}
EventRegistry={callbacks={}}
function EventRegistry:RegisterCallback(event,fn,owner)
 self.callbacks[event]=self.callbacks[event]or{}
 self.callbacks[event][owner]=fn
end
function EventRegistry:TriggerEvent(event,...)
 for owner,fn in pairs(self.callbacks[event]or{})do fn(owner,...)end
end
local function texture()
    stats.textures=stats.textures+1
    local t={alpha=1,width=14,height=14}
    function t:GetObjectType()return "Texture"end
    function t:IsProtected()return false end
    function t:IsForbidden()return false end
    function t:GetAlpha()return self.alpha end
    function t:SetAlpha(v)self.alpha=v end
    function t:GetDrawLayer()return "ARTWORK"end
    function t:GetWidth()return self.width end
    function t:GetHeight()return self.height end
    function t:SetColorTexture(...)self.color={...}end
    function t:SetVertexColor(...)self.color={...}end
    function t:ClearAllPoints()end
    function t:SetPoint(...)self.point={...}end
    function t:SetSize(w,h)self.width,self.height=w,h end
    function t:SetHeight(h)self.height=h end
    function t:SetShown(value)self.shown=value end
    function t:SetAllPoints()end
    return t
end
local function font()
    local t={path="native",size=12,flags="",color={.1,.7,.3,.8}}
    function t:GetObjectType()return "FontString"end
    function t:IsProtected()return false end
    function t:IsForbidden()return false end
    function t:GetFont()return self.path,self.size,self.flags end
    function t:GetTextColor()return table.unpack(self.color)end
    function t:SetTextColor(...)stats.colors=stats.colors+1;self.color={...}end
    function t:SetFont(p,size,flags)assert(size>0);stats.fonts=stats.fonts+1;self.path,self.size,self.flags=p,size,flags end
    return t
end
local function frame(kind,parent)
    stats.frames=stats.frames+1
    local f={kind=kind or "Frame",parent=parent,children={},regions={},scripts={},callbacks={},shown=true,width=30,height=30}
    if parent then parent.children[#parent.children+1]=f end
    function f:GetObjectType()return self.kind end
    function f:IsProtected()return self.protected end
    function f:IsForbidden()return false end
    function f:GetParent()stats.parents=(stats.parents or 0)+1;return self.parent end
    function f:GetChildren()stats.reads=stats.reads+1;return table.unpack(self.children)end
    function f:GetRegions()stats.reads=stats.reads+1;return table.unpack(self.regions)end
    function f:GetFrameLevel()return 1 end
    function f:GetWidth()return self.width end
    function f:GetHeight()return self.height end
    function f:GetFontString()return self.Text end
    function f:RegisterEvent(e)self.callbacks[e]=true end
    function f:UnregisterEvent(e)self.callbacks[e]=nil end
    function f:SetScript(k,fn)self.scripts[k]=fn end
    function f:HasScript()return true end
    function f:HookScript(k,fn)
        stats.hooks=stats.hooks+1;local old=self.scripts[k]
        self.scripts[k]=function(...)if old then old(...)end;fn(...)end
    end
    function f:IsShown()return self.shown end
    function f:Show()self.shown=true;if self.scripts.OnShow then self.scripts.OnShow(self)end end
    function f:Hide()self.shown=false;if self.scripts.OnHide then self.scripts.OnHide(self)end end
    function f:SetBackdrop(v)assert(not combat);self.backdrop=v end
    function f:CreateTexture()local t=texture();self.regions[#self.regions+1]=t;return t end
    function f:GetCheckedTexture()return self.Checked end
    function f:GetDisabledCheckedTexture()return self.DisabledChecked end
    return f
end
local function label(parent)
    local t=font();parent.regions[#parent.regions+1]=t;return t
end
local function button(parent)
    local b=frame("Button",parent);b.Text=label(b);b.clicks=0
    b.scripts.OnClick=function(self)self.clicks=self.clicks+1;return "native-click"end
    return b
end
local function list(parent)
    local box=frame("Frame",parent);local view={callbacks={}};box.rows={}
    function view:RegisterCallback(k,fn,owner)
        assert(k=="OnInitializedFrame");assert(not self.callbacks[k],"duplicate view callback")
        self.callbacks[k]={fn,owner}
    end
    function box:GetView()return view end
    function box:ForEachFrame(fn)for _,r in ipairs(self.rows)do fn(r)end end
    function box:Initialize(r)
        r.Text=r.Text or label(r) -- Native constructor completed before event.
        local c=view.callbacks.OnInitializedFrame
        if c then c[1](c[2],r)end
    end
    parent.ScrollBox=box;parent.ScrollBar=frame("Frame",parent)
    return box,view
end
CreateFrame=function(kind)
    local f=frame(kind);events[#events+1]=f;return f
end
InCombatLockdown=function()return combat end
geterrorhandler=function()return function(e)errors[#errors+1]=e end end
hooksecurefunc=function(o,k,fn)
    stats.hooks=stats.hooks+1;local old=o[k]
    o[k]=function(...)local r=table.pack(old(...));fn(...);return table.unpack(r,1,r.n)end
end
local ns={IsEnabled=function()return enabled end,AttachAccent=function()end}
local installed,module,definition
ns.RegisterSkinDefinition=function(id,fn)assert(id=="LFGForever");definition=fn end
ns.RegisterModule=function(id,_,available,install)
    assert(id=="LFGForever");module={};installed={available=available,install=install}
end
local accent={.9,.5,.2}
local S={}
function S.GetFont()return "eui",""end
function S.GetAccentColor()return table.unpack(accent)end
function S.Font(t,r,g,b)local _,size=t:GetFont();t:SetFont("eui",size,"");if r then t:SetTextColor(r,g,b)end end
function S.OnLooksChanged(fn)looks[#looks+1]=fn end
local function art(f,field)assert(not combat);if not f[field]then f[field]=f:CreateTexture()end end
function S.Shell(f,opts)assert(opts.noAccent);art(f,"shell")end
function S.Panel(f,opts)
    f.panelStyled=true;f.panelOptions=opts
    if not (opts and opts.noBg)then art(f,"panel")end
end
function S.FadeNineSlice(f)f.faded=true end
function S.Button(f,keep)
    art(f,"button")
    if not f.registeredKeep then
        f.registeredKeep={}
        for _,key in ipairs(keep or {})do if f[key]then f.registeredKeep[f[key]]=true end end
    end
end
function S.Checkbox(f)art(f,"checkArt");if f.Icon then f.Icon:SetAlpha(0)end end
function S.Dropdown(f)art(f,"dropdown")end
function S.EditBox(f)art(f,"editArt")end
function S.ScrollBar(f)art(f,"scrollArt")end
function S.CloseButton(f)art(f,"closeArt")end
function S.Tab(f)art(f,"tabArt")end
function S.StateButtonLabel()end
ns.BindPopupList=function(_,m,owner,popup)
    assert(m==module and owner);stats.popup=stats.popup+1
    popup.owner=owner;popup.eui=true
end
ns.RefreshPopupMenusNow=function()
    local popup=Menu.GetManager():GetOpenMenu()
    if popup and popup.owner~=popup:GetOwnerRegion()then popup.eui=false end
end
local manager={}
function manager:GetOpenMenu()self.reads=(self.reads or 0)+1;return self.current end
function manager:OpenMenu(owner)
    local popup=frame("Frame");popup.openOwner=owner
    function popup:GetOwnerRegion()return self.openOwner end
    EventRegistry:TriggerEvent("MenuProxy.OnShow",popup)
    self.current=popup;return "native-menu"
end
manager.OpenContextMenu=manager.OpenMenu
Menu={GetManager=function()return manager end}
SlashCmdList={}
_G.LFGForever_ToggleWindow=nil;_G.LFGForeverFrame=nil
assert(loadfile("EUIAddonSkins/Widgets.lua"))("EUIAddonSkins",ns)
assert(loadfile("EUIAddonSkins/Skins/LFGForever.lua"))("EUIAddonSkins",ns)
assert(definition and not installed,"absent target activated implementation")
definition();assert(not installed.available(),"missing target reported available")
local function build()
    if _G.LFGForeverFrame then return _G.LFGForeverFrame end
    local root=frame();root.width=1600;root.height=900
    root.Content=frame("Frame",root);local c=root.Content
    root.CloseButton=button(root);root.ResizeButton=button(root);root.DragBar=button(root)
    c.TitleText=label(c);c.PortraitContainer=texture();c.ReportBug=button(c)
    c.FilterPanel=frame("Frame",c);c.ListPanel=frame("Frame",c)
    local p=c.FilterPanel
    root.side=frame("Frame",root);root.side.Icon=texture();root.side.chrome=root.side:CreateTexture()
    function root.side:SetChecked(value)self.checked=value;self.chrome:SetAlpha(1)end
    function root.side:GetChecked()return self.checked end
    root.side:SetChecked(true)
    p.TabSystem=frame("Frame",p)
    for _=1,3 do button(p.TabSystem)end
    p.SettingsGear=button(p);p.dropdown=frame("DropdownButton",p)
    p.dropdown.scripts.OnMouseDown=function(self)self.opened=true end
    p.check=frame("CheckButton",p);p.check.Checked=texture();p.check.DisabledChecked=texture()
    p.check.Icon=texture();p.check.checked=true;p.check.scripts.OnClick=function(self)self.checked=not self.checked end
    p.WhisperLog=frame("Frame",p);p.PlayerRatings=frame("Frame",p)
    p.WhisperLog.shown=false;p.PlayerRatings.shown=false
    function p:SetTab(which)self.selected=which end
    list(c.ListPanel);list(p.WhisperLog);list(p.PlayerRatings)
    local stars=frame("Frame",p.PlayerRatings)
    p.star=frame("Button",stars);p.star.Unearned=texture();p.star.Earned=texture()
    p.star.scripts.OnClick=function(self)self.rating=3 end
    _G.LFGForeverFrame=root
    return root
end
LFGForever_ToggleWindow=function()build():Show();return "native",nil,7 end
LFGForever_OnAddonCompartmentClick=function()build():Show()end
LFGForeverMinimapButton=button();LFGForeverMinimapButton.scripts.OnClick=function()build():Show()end
LFGForeverSearchKeyButton=button();LFGForeverSearchKeyButton.scripts.OnClick=function()build():Show()end
LFGForeverBlizzardTab=frame();LFGForeverBlizzardTab.scripts.OnMouseUp=function()build():Show()end
SlashCmdList.LFGFOREVER=function()build():Show()end
assert(installed.available());installed.install(S,module)
assert(not _G.LFGForeverFrame,"skin forced lazy target construction")
local a,b,c=LFGForever_ToggleWindow();assert(a=="native"and b==nil and c==7)
local r=LFGForeverFrame;local p=r.Content.FilterPanel
assert(r.Content.shell and p.panelStyled and r.Content.ListPanel.panelStyled and r.CloseButton.closeArt)
assert(p.dropdown.dropdown and p.check.checkArt and p.check.Icon.alpha==1)
assert(r.side.button and r.side.Icon.alpha==1 and r.side.chrome.alpha==0,"frame-based side tab not skinned")
r.side:SetChecked(false);assert(r.side.chrome.alpha==0 and r.side.Icon.alpha==1)
r.side:SetChecked(true);assert(r.side.chrome.alpha==0)
assert(p.check.Checked.width==10 and p.check.width==30 and p.check.checked)
assert(r.width==1600 and r.height==900 and r.ResizeButton.button==nil and r.DragBar.button==nil)
assert(r.Content.TitleText.color[1]==accent[1]and p.check.Icon.alpha==1)
assert(p.star.button==nil and p.star.Unearned.alpha==1)
-- Real public engine's Restrip must preserve the existing owned accent.
local sideArt=r.side.euiLFGSideAccent or r.side.regions[#r.side.regions]
local function fadeRegions(f,keep)
    for _,texture in ipairs(f.regions)do if not keep[texture]then texture:SetAlpha(0)end end
end
local registry={[r.side]=r.side.registeredKeep or {}}
local function restrip()
    local keep=registry[r.side];keep[r.side.button]=true;fadeRegions(r.side,keep)
end
local engineSource=os.getenv("LFG_EUI_ENGINE_SOURCE")
if engineSource then
    local file=assert(io.open(engineSource));local code=file:read("*a");file:close()
    code=code:gsub("\r","")
    local first=assert(code:find("local function Restrip(winKey)",1,true))
    local last=assert(code:find("\nend",first,true))
    restrip=assert(load("local _windowRestrips,_restrip,FFD,PROTECT_KEYS,FadeRegions=...;"..code:sub(first,last+3).."\nreturn Restrip"))(
        {},registry,{[r.side]={bg=r.side.button}},{"bg"},fadeRegions)
end
restrip()
assert(sideArt.alpha==1,"custom side accent was stripped by supported EUI refresh")
-- Both content insets share the existing shell; no opaque page-specific fill.
local function bodyBackground()
    for _,panel in ipairs({p,r.Content.ListPanel})do
        assert(panel.panelOptions.noBg and panel.panel==nil,"body inset obscures the EUI shell")
        assert(panel.panelOptions.noBorder and panel.backdrop==nil)
    end
    assert(r.Content.shell and not p.WhisperLog.panel and not p.PlayerRatings.panel)
end
bodyBackground()
if engineSource then
    local file=assert(io.open(engineSource));local code=file:read("*a");file:close()
    code=code:gsub("\r","")
    local first=assert(code:find("function WSkin.Panel(frame, opts)",1,true))
    local last=assert(code:find("\nend",first,true))
    local state={}
    local engine=assert(load("local WSkin,GetFFD,FadeRegions,Register,Theme,AddBorder=...;"..code:sub(first,last+3).."\nreturn WSkin"))(
        {},function(f)state[f]=state[f]or{};return state[f]end,
        function()end,function()end,{},function()error("unexpected panel border")end)
    for _,panel in ipairs({p,r.Content.ListPanel})do
        local count=stats.textures
        engine.Panel(panel,panel.panelOptions)
        assert(stats.textures==count and not state[panel].bg,"public noBg panel created an opaque fill")
    end
end


-- Updated 2.12.0: completed constructor precedes parent publication; page show discovers it.
do
 local raid=frame("Frame",p);p.RaidManager=raid;raid.shown=false
 local nativeGrid
 local function CompleteRaid(self)
  if not self.LootRules then
   self.AutoRespondButton=button(self);self.SendLootRulesButton=button(self)
   self.ScrollBar=frame("Frame",self)
   self.LootRules=frame("Frame",self)
   local config=self.LootRules
   config.SizeDropdown=frame("DropdownButton",config)
   config.NoteBox=frame("EditBox",config)
   function config.NoteBox:GetFont()return "native",12,""end
   function config.NoteBox:GetTextColor()return .1,.7,.3,1 end
   function config.NoteBox:SetTextColor()end
   function config.NoteBox:SetFont()end
   config.NoteCopy=button(config);config.NoteHelp=button(config)
   for _,key in ipairs({"MsOsCheck","SoftReserveCheck","HardReserveCheck","LootCouncilCheck"})do
    local check=frame("CheckButton",config);check.Checked=texture();check.value=false
    check.scripts.OnClick=function(self)self.value=not self.value end
    config[key]=check
   end
   self.Grid=frame("Frame",self)
   local slot=button(self.Grid)
   slot.Fill=texture();slot.Misfit=texture();slot.Role=texture();slot.Name=slot.Text
   slot.Fill:SetColorTexture(.3,.5,.9,1)
   slot.scripts.OnDragStart=function(self)self.dragging=true end
   nativeGrid=slot
  end
 end
 CompleteRaid(raid)
 function raid:ShowControls()return "raid-native",nil,43 end
 module.refresh()
 assert(raid.scripts.OnShow,"Raid manager page was not observed")
 raid:Show()
 local a,b,c=raid:ShowControls()
 assert(a=="raid-native" and b==nil and c==43)
 assert(raid.LootRules.NoteCopy.button and raid.LootRules.NoteBox.editArt and raid.LootRules.SizeDropdown.dropdown,
  "lazy raid controls missed completed ShowControls")
 assert(raid.LootRules.MsOsCheck.checkArt and raid.ScrollBar.scrollArt)
 assert(not nativeGrid.button and nativeGrid.Text.path=="native" and nativeGrid.Fill.color[3]==.9,
  "semantic raid grid was treated as ordinary controls")
 local fill=nativeGrid.Fill.color;nativeGrid.scripts.OnDragStart(nativeGrid);assert(nativeGrid.dragging)
 local frames,textures,hooks=stats.frames,stats.textures,stats.hooks
 local reads=stats.reads
 for _=1,1000 do raid:ShowControls()end
 assert(stats.frames==frames and stats.textures==textures and stats.hooks==hooks,"raid reopen grew resources")
 assert(nativeGrid.Fill.color==fill and not nativeGrid.button,"raid state art changed")
 print("LFG_RAID_WARM",stats.reads-reads,"getter traversals / 1000 completed page opens")
end

p.star.scripts.OnClick(p.star);assert(p.star.rating==3)
p.dropdown.scripts.OnMouseDown(p.dropdown);assert(p.dropdown.opened)
p.check.scripts.OnClick(p.check);assert(not p.check.checked)
for _,tab in ipairs({"Filters","Whispers","PlayerRatings"})do p:SetTab(tab);bodyBackground()end
p:SetTab("Whispers");assert(p.selected=="Whispers")
local boxes={r.Content.ListPanel.ScrollBox,p.WhisperLog.ScrollBox,p.PlayerRatings.ScrollBox}
for _,box in ipairs(boxes)do
    local row=frame("Button",box);row.Icon=texture()
    row.scripts.OnClick=function(self)self.selected=true end
    box.rows={row};box:Initialize(row)
    assert(row.Text.path=="eui"and row.Text.color[2]==.7,"new row not styled before visibility")
    row.scripts.OnClick(row);assert(row.selected and row.Icon.alpha==1 and not row.button,"data row was treated as an ordinary action button")
    local nested=button(row);box:Initialize(row);assert(nested.button,"late row child not styled")
    local replacement=button(row);row.children[#row.children-1]=replacement;box:Initialize(row)
    assert(replacement.button,"same-count replacement missed")
end
local callbacks=0;for _,box in ipairs(boxes)do for _ in pairs(box:GetView().callbacks)do callbacks=callbacks+1 end end
assert(callbacks==3)
-- Audit regressions: inactive pages must not become traversal triggers.
local pageReads=stats.reads
p.WhisperLog.scripts.OnShow(p.WhisperLog)
p.PlayerRatings.scripts.OnShow(p.PlayerRatings)
assert(stats.reads-pageReads<=14,"warm page show rescanned initialized rows")
local lateStatic=button(p.WhisperLog)
p.WhisperLog.scripts.OnShow(p.WhisperLog)
assert(lateStatic.button and lateStatic.Text.path=="eui","late static page control missed first show")
r:Hide()
local hiddenReads,hiddenFonts=stats.reads,stats.fonts
module.refresh()
assert(stats.reads==hiddenReads and stats.fonts==hiddenFonts,"hidden theme refresh traversed window")
local hidden=frame("Button",boxes[1]);hidden.Text=label(hidden);boxes[1].rows[#boxes[1].rows+1]=hidden
boxes[1]:Initialize(hidden)
assert(hidden.Text.path=="native" and stats.reads==hiddenReads,"hidden view notification performed cosmetic traversal")
r:Show()
assert(hidden.Text.path=="eui","deferred hidden row missed first show")
local ancestry=stats.parents
for _=1,100 do boxes[1]:Initialize(boxes[1].rows[1])end
assert(stats.parents-ancestry<=800,"descendant ancestry was rechecked at every node")
local foreignRow=frame("Button",frame());foreignRow.Text=label(foreignRow)
boxes[1]:Initialize(foreignRow);assert(foreignRow.Text.path=="native","foreign callback bypassed ownership boundary")
-- A stale GetChildren snapshot must not authorize a reparented child.
local reparented=button(frame());reparented.Text.path="native"
local ownedRow=boxes[1].rows[1]
ownedRow.children[#ownedRow.children+1]=reparented
boxes[1]:Initialize(ownedRow)
assert(reparented.Text.path=="native","reparented snapshot child escaped direct-edge ownership check")
ownedRow.children[#ownedRow.children]=nil
local sideBar=r.side.euiLFGSideAccent or r.side.regions[#r.side.regions]
local sideColor=sideBar.color;r.side:SetChecked(true)
assert(sideBar.color==sideColor,"unchanged side state rewrote accent color")
local markPoint=p.check.Checked.point
local platePoint=p.check.checkArt.point
for _,fn in ipairs(looks)do fn()end
assert(p.check.Checked.point==markPoint and p.check.checkArt.point==platePoint,"theme reanchored unchanged checkbox artwork")
local replacementMark=texture();p.check.Checked=replacementMark;module.refresh()
assert(replacementMark.width==10 and replacementMark.point[1]=="CENTER","replacement native checkmark missed cached geometry")
local fcount,tcount,hcount,wcount,ccount=stats.frames,stats.textures,stats.hooks,stats.fonts,stats.colors
collectgarbage("collect");collectgarbage("stop");local warmHeap=collectgarbage("count")
local warmStart=os.clock()
for _=1,100 do r:Hide();r:Show()end
local warmMS=(os.clock()-warmStart)*1000
local warmAllocated=collectgarbage("count")-warmHeap;collectgarbage("restart")
print(("LFG_WARM reopens=100 elapsed_ms=%.3f allocation_KiB=%.3f"):format(warmMS,warmAllocated))
assert(stats.frames==fcount and stats.textures==tcount and stats.hooks==hcount and stats.fonts==wcount and stats.colors==ccount,"warm reopen allocated or repainted")
r:Hide();local menuReads=manager.reads or 0;manager:OpenMenu(frame())
assert((manager.reads or 0)==menuReads,"closed window inspected foreign popup")
r:Show()
manager:OpenMenu(p.dropdown);assert(manager.current.eui)
local foreign=frame();manager:OpenMenu(foreign);assert(not manager.current.eui)
manager:OpenContextMenu(p.SettingsGear);assert(manager.current.eui)
local oldFont=stats.fonts
local samples={}
collectgarbage("collect");local heap=collectgarbage("count")
for trial=1,5 do local t=os.clock();for _=1,1000 do boxes[1]:Initialize(boxes[1].rows[1])end;samples[trial]=(os.clock()-t)*1000 end
table.sort(samples);collectgarbage("collect")
assert(stats.fonts==oldFont and stats.hooks==hcount and #errors==0,"warm row refresh wrote fonts or grew hooks")
print(("LFG_BENCH trials=5 row_initializations=1000 median_ms=%.3f retained_KiB=%.3f extra_font_writes=%d"):format(samples[3],collectgarbage("count")-heap,stats.fonts-oldFont))
combat=true
local pendingRow=frame("Button",boxes[1]);boxes[1].rows[#boxes[1].rows+1]=pendingRow
boxes[1]:Initialize(pendingRow);assert(pendingRow.Text.path=="native")
module.refresh();assert(pendingRow.Text.path=="native")
combat=false
for _,e in ipairs(events)do if e.callbacks.PLAYER_REGEN_ENABLED and e.scripts.OnEvent then e.scripts.OnEvent(e,"PLAYER_REGEN_ENABLED")end end
assert(pendingRow.Text.path=="eui","combat recovery missed active row")
accent={.2,.6,.9};for _,fn in ipairs(looks)do fn()end
bodyBackground()
assert(r.Content.TitleText.color[3]==.9 and p.check.Checked.color[3]==.9)
enabled=false;local current=stats.fonts;LFGForever_ToggleWindow();for _,fn in ipairs(looks)do fn()end
assert(stats.fonts==current)
enabled=true;module.refresh()
assert(#errors==0,table.concat(errors,"\n"))
for _,e in ipairs(events)do assert(not e.callbacks.LFG_LIST_ACTIVE_ENTRY_UPDATE,"idle listing listener was retained")end
print(("LFG_RESOURCES native_and_skin_frames=%d textures=%d hooks=%d view_callbacks=%d; 100 warm reopens: zero UI allocations/font/color writes; no polling"):format(stats.frames,stats.textures,stats.hooks,callbacks))
print("PASS: LFG Forever optional lazy activation, three tabs, native actions/returns, semantic stars/icons/colors, virtual rows/replacements, warm reuse, menu ownership, theme, disabled/combat recovery")

-- Live Forever controls expose Button, while retaining the public dropdown API.
do
 local dropdown=frame("Button",p);dropdown.Background=texture();dropdown.Arrow=texture()
 local desc={};local generated=0
 function dropdown:SetupMenu()end
 function dropdown:GenerateMenu()generated=generated+1;self:RegisterMenu(desc)end
 function dropdown:GetMenuDescription()return desc end
 function dropdown:RegisterMenu(description)desc=description;return "registered",nil,17 end
 local prepared=0
 ns.PreparePopupDescription=function(_,m,owner,description,options)
  assert(owner==dropdown and description==desc and options.modernChecks)
  prepared=prepared+1
 end
 module.refresh()
 assert(dropdown.dropdown and not dropdown.button,"Forever Button-typed dropdown took the generic button path")
 local value,empty,count=dropdown:RegisterMenu(desc)
 assert(value=="registered"and empty==nil and count==17 and prepared>=2)
 local oldCurrent=manager.current
 local result=manager:OpenMenu(dropdown)
 assert(result=="native-menu"and manager.current.eui,"owned menu missed completed first-show boundary")
 -- The native manager publishes its menu only AFTER OnShow. Styling must not
 -- depend on that list, an old menu, a delayed callback or a later interaction.
 manager.current=oldCurrent
 local first=frame("Frame");first.openOwner=dropdown
 function first:GetOwnerRegion()return self.openOwner end
 EventRegistry:TriggerEvent("MenuProxy.OnShow",first)
 assert(first.eui,"menu still native before first render/manager publication")
 local section=frame("Frame",p);section.Content=frame("Frame",section);section.Title=label(section)
 section.Header=button(section);section.Header.Icon=texture()
 local action=section.Header.scripts.OnClick
 module.refresh()
 assert(not section.Header.button,"section collapse header received a boxed button plate")
 assert(section.Header.scripts.OnClick==action and section.Header.Icon.alpha==1)
 local foreignListing=frame("Frame")
 local role=frame("CheckButton",foreignListing);role.Checked=texture()
 local nativeDropdown=frame("Button",foreignListing);nativeDropdown.SetupMenu=dropdown.SetupMenu
 nativeDropdown.GenerateMenu=dropdown.GenerateMenu;nativeDropdown.GetMenuDescription=dropdown.GetMenuDescription
 module.refresh()
 assert(not role.checkArt and not nativeDropdown.dropdown,"native Blizzard listing page was skinned")
 local nativeRegister=nativeDropdown.RegisterMenu
 local nativePopup=frame("Frame");nativePopup.openOwner=nativeDropdown
 function nativePopup:GetOwnerRegion()return self.openOwner end
 EventRegistry:TriggerEvent("MenuProxy.OnShow",nativePopup)
 assert(not nativePopup.eui and nativeDropdown.RegisterMenu==nativeRegister,
  "LFG Forever must not enroll a native finder menu or hook its registration")
 local counts={stats.frames,stats.textures,stats.hooks}
 for _=1,1000 do EventRegistry:TriggerEvent("MenuProxy.OnShow",first)end
 assert(stats.frames==counts[1]and stats.textures==counts[2]and stats.hooks==counts[3])
 ns.PreparePopupDescription=nil
end


-- LFG dropdown FIELD chrome: distinct from the popup and its checkbox pool.
-- Native source CI supplies real state/size mixins and public EUI Dropdown.
if not LFG_SKIP_FIELD_FLASH then
 local fields={}
 local compare=LFG_FIELD_BENCH==true
 local writes={atlas=0,clear=0,alpha=0}
 local sourceDropdown=LFG_FIELD_EUI_DROPDOWN and LFG_FIELD_EUI_DROPDOWN(frame,texture,S)
 local normalDropdown=S.Dropdown
 local function nativeArt(owner,atlas)
  local t=texture();t.parent=owner;t.atlas=atlas
  function t:GetParent()return self.parent end
  function t:GetAtlas()return self.atlas end
  function t:GetTexture()return self.path end
  function t:SetAtlas(value)
   writes.atlas=writes.atlas+1;self.atlas=value;self.path=value
   return "native-atlas",nil,31
  end
  function t:SetTexture(value)
   writes.clear=writes.clear+1;self.path=value;self.atlas=nil
  end
  function t:SetAlpha(value)writes.alpha=writes.alpha+1;self.alpha=value end
  return t
 end
 S.Dropdown=function(f)
  if not f.fieldTest then return normalDropdown(f)end
  if sourceDropdown then sourceDropdown(f);f.dropdown=true;return end
  if f.dropdown then return end
  f.dropdown=true;f.Background:SetAlpha(0);f.Arrow:SetAlpha(0)
  f.euiArrow=f:CreateTexture()
 end
 local function buildField(name,parent)
  local f=frame("Button",parent);f.fieldTest=true;f.fieldName=name;f.Text=label(f)
  f.width=210
  f.Background=nativeArt(f,"common-dropdown-classic-textholder")
  f.Arrow=nativeArt(f,"common-dropdown-classic-a-buttonDown")
  f.regions[#f.regions+1]=f.Background;f.regions[#f.regions+1]=f.Arrow
  f.description={};f.enabled=true
  function f:SetupMenu()end
  function f:GetMenuDescription()return self.description end
  function f:RegisterMenu(description)self.description=description;return "registered",nil,17 end
  function f:GenerateMenu()self:RegisterMenu(self.description);return "generated",nil,19 end
  function f:IsEnabled()return self.enabled end
  if LFG_FIELD_NATIVE then LFG_FIELD_NATIVE(f)
  else
   function f:OnButtonStateChanged()self.Arrow:SetAtlas("common-dropdown-classic-a-buttonDown")end
   function f:OnSizeChanged()self.Background:SetAtlas("common-dropdown-classic-textholder")end
   function f:OnEnter()self:OnButtonStateChanged()end
   f.OnMouseDown=f.OnEnter;f.OnMouseUp=f.OnEnter;f.OnLeave=f.OnEnter
  end
  f.originalBackgroundSetter=f.Background.SetAtlas;f.originalArrowSetter=f.Arrow.SetAtlas
  return f
 end
 local names={"No groups with","Show groups with","Playstyle","Languages",
  "Dungeons","Activity","Raid size","Saved filter"}
 for _,name in ipairs(names)do fields[#fields+1]=buildField(name,p)end
 -- A foreign lookalike is not a skin target.
 local foreign=buildField("Other addon",frame())
 local beforeHooks=stats.hooks
 local start=os.clock();module.refresh();local cold=(os.clock()-start)*1000
 local hooks=stats.hooks;local objects=stats.frames+stats.textures
 -- A retained atlas is not a visible defect when alpha is zero. The former
 -- asset-free invariant passed the experiment despite its confirmed live flash.
 local function noNative(f)
  assert(f.Background:GetAlpha()==0 and f.Arrow:GetAlpha()==0,"LFG_FIELD_ALPHA: stable field styling regressed")
  if not compare then
   assert(f.Background.SetAtlas==f.originalBackgroundSetter and f.Arrow.SetAtlas==f.originalArrowSetter,
    "INEFFECTIVE_FIELD_HOOK_RETAINED: native setter intercepted")
  end
  return f.Background:GetAtlas()==nil and f.Arrow:GetAtlas()==nil
 end
 local retainedAssetObservations=0
 for _,f in ipairs(fields)do if not noNative(f)then retainedAssetObservations=retainedAssetObservations+1 end end
 local function openField(f)
  f:OnEnter();f:OnMouseDown()
  local a,b,c=f:GenerateMenu();assert(a=="generated"and b==nil and c==19)
  f:OnSizeChanged(f.width,24)
  -- Verify stable field alpha before popup construction; no rendering claim.
  if not noNative(f)then retainedAssetObservations=retainedAssetObservations+1 end
  manager:OpenMenu(f)
  f:OnMouseUp();f:OnLeave()
  if not noNative(f)then retainedAssetObservations=retainedAssetObservations+1 end
 end
 local firstStart=os.clock();openField(fields[1]);local first=(os.clock()-firstStart)*1000
 for _,f in ipairs(fields)do openField(f)end
 if LFG_FIELD_NATIVE then
  fields[1].enabled=false;fields[1]:OnButtonStateChanged();noNative(fields[1])
  assert(fields[1].Text.color[1]==.5,"disabled native label color changed")
  fields[1].enabled=true;fields[1]:OnButtonStateChanged();noNative(fields[1])
 end
 local function measured(fn)
  collectgarbage("collect");local heap=collectgarbage("count");collectgarbage("stop")
  local start=os.clock()
  for i=1,1000 do fn(i)end
  local elapsed=(os.clock()-start)*1000;local allocated=collectgarbage("count")-heap
  collectgarbage("restart");collectgarbage("collect")
  return {ms=elapsed,churn=allocated,retained=collectgarbage("count")-heap}
 end
 local timings={}
 -- Pool the native popup here, as the real manager does. This fixture does not
 -- change shared menu helpers or emulate their compositor/font machinery.
 local originalOpen=manager.OpenMenu
 manager.OpenMenu=function(self,owner)
  local popup=self.fieldPool
  if not popup then
   popup=frame("Frame");self.fieldPool=popup
   function popup:GetOwnerRegion()return self.openOwner end
  end
  popup.openOwner=owner;EventRegistry:TriggerEvent("MenuProxy.OnShow",popup)
  self.current=popup;return "native-menu"
 end
 openField(fields[1])
 local warmObjects,warmHooks=stats.frames+stats.textures,stats.hooks
 timings.open=measured(function()openField(fields[1])end)
 timings.switch=measured(function(i)openField(fields[(i-1)%#fields+1])end)
 timings.selection=measured(function()fields[1]:OnButtonStateChanged()end)
 timings.hover=measured(function()local f=fields[1];f:OnEnter();f:OnMouseDown();f:OnMouseUp();f:OnLeave()end)
 timings.resize=measured(function(i)fields[1]:OnSizeChanged(i%2==0 and 90 or 210,24)end)
 enabled=false
 timings.disabled=measured(function()fields[1]:OnButtonStateChanged()end)
 enabled=true
 local geometry={fields[1].width,fields[1].height}
 timings.theme=measured(function()module.refresh()end)
 assert(stats.frames+stats.textures==warmObjects and stats.hooks==warmHooks,"LFG_FIELD_GROWTH: warm objects/hooks")
 assert(fields[1].width==geometry[1]and fields[1].height==geometry[2],"field geometry changed")
 foreign:OnSizeChanged(210,24);foreign:OnButtonStateChanged()
 assert(foreign.Background:GetAtlas()and foreign.Arrow:GetAtlas(),"foreign field artwork removed")
 local f=fields[1]
 enabled=false;f:OnSizeChanged(210,24);assert(f.Background:GetAtlas(),"disabled hook erased native field asset")
 enabled=true;combat=true;f:OnSizeChanged(210,24);assert(f.Background:GetAtlas(),"combat hook mutated artwork")
 combat=false;module.refresh();noNative(f)
 -- A recycled texture reparented to a foreign control must retain its asset.
 local old=f.Arrow;old.parent=foreign
 local a,b,c=old:SetAtlas("foreign-art")
 assert(a=="native-atlas"and b==nil and c==31 and old:GetAtlas()=="foreign-art")
 old.parent=f;f:OnButtonStateChanged();noNative(f)
 assert(stats.hooks==warmHooks,"state changes duplicated hooks")
 collectgarbage("collect");local warmHeap=collectgarbage("count")
 for i=1,2000 do openField(fields[(i-1)%#fields+1])end
 collectgarbage("collect");local warmRetained=collectgarbage("count")-warmHeap
 assert(stats.frames+stats.textures==warmObjects and stats.hooks==warmHooks,"extended field resource growth")
 assert(math.abs(warmRetained)<4,"extended field retained-memory growth")
 manager.OpenMenu=originalOpen;S.Dropdown=normalDropdown
 LFG_FIELD_RESULT={cold=cold,first=first,retainedAssetObservations=retainedAssetObservations,hooks=hooks-beforeHooks,
  warmRetained=warmRetained,extraWarmObjects=stats.frames+stats.textures-warmObjects,extraWarmHooks=stats.hooks-warmHooks,
  atlasWrites=writes.atlas,clears=writes.clear,alphaWrites=writes.alpha,objects=objects,
  open=timings.open,switch=timings.switch,selection=timings.selection,theme=timings.theme,
  hover=timings.hover,resize=timings.resize,disabled=timings.disabled}
 if LFG_FIELD_BENCH then
  local function json(v)
   if type(v)~="table"then return tostring(v)end
   local out={};for k,n in pairs(v)do out[#out+1]=string.format('"%s":%s',k,json(n))end
   return "{"..table.concat(out,",").."}"
  end
  LFG_FIELD_RESULT_JSON=json(LFG_FIELD_RESULT)
 end
 assert(#errors==0,table.concat(errors,"\n"))
 print("PASS: approved field alpha/artwork/state behavior, no setter hooks, foreign/combat/disable, geometry and bounded resources; no live flash claim")
end

for _,k in ipairs(keys)do _G[k]=saved[k]end
end
