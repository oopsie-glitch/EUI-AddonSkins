-- Owned UI fixture; the optional source run executes the actual private dropdown.
local nativeTextExpected = os.getenv('POSTY_EXPECT_NATIVE_TEXT') ~= '0'
local E = setmetatable({}, {__index = _G}); E._G = E
local enabled, combat, build, accent = true, false, 16001, {0.9, 0.6, 0.3}
local count = {frames=0,textures=0,fonts=0,hooks=0,events=0,writes=0,reads=0,geometry=0,paints=0,callbacks=0,fontWrites=0,textColorWrites=0,labelCalls=0}
local function put(t,k,v) count.writes=count.writes+1;t[k]=v end
local function points(o)
    function o:SetPoint(...) self.points={...};count.geometry=count.geometry+1 end
    function o:ClearAllPoints() self.points=nil;count.geometry=count.geometry+1 end
    function o:SetAllPoints(f) self.all=f or true end
    function o:SetSize(w,h) self.w=w;self.h=h;count.geometry=count.geometry+1 end
    function o:SetWidth(w) self.w=w;count.geometry=count.geometry+1 end
    function o:SetHeight(h) self.h=h;count.geometry=count.geometry+1 end
    function o:GetWidth() return self.w or 16 end
    function o:GetHeight() return self.h or 16 end
    function o:GetSize() return self:GetWidth(),self:GetHeight() end
    function o:SetAlpha(a) put(self,'alpha',a) end
    function o:GetAlpha() return self.alpha or 1 end
    function o:GetParent() return self.parent end
    function o:IsForbidden() return self.forbidden or false end
    function o:IsProtected() return self.protected or false end
    function o:Show() local was=self.shown; self.shown=true;if not was and self.scripts and self.scripts.OnShow then self.scripts.OnShow(self) end end
    function o:Hide() local was=self.shown;self.shown=false;if was and self.scripts and self.scripts.OnHide then self.scripts.OnHide(self) end end
    function o:SetShown(v) if v then self:Show() else self:Hide() end end
    function o:IsShown() return self.shown~=false end
    function o:IsVisible() return self:IsShown() end
    return o
end
local function texture(parent,name,layer)
    count.textures=count.textures+1
    local t=points({parent=parent,kind='Texture',name=name,layer=layer,shown=true})
    function t:GetObjectType() return self.kind end
    function t:IsObjectType(k) return k==self.kind end
    function t:SetTexture(v) put(self,'path',v) end
    function t:GetTexture() return self.path end
    function t:GetVertexColor() return table.unpack(self.vertex or {1,1,1,1}) end
    function t:GetTexCoord()
        local c=self.coords or {0,1,0,1}
        if #c==4 then return c[1],c[3],c[1],c[4],c[2],c[3],c[2],c[4] end
        return table.unpack(c)
    end
    function t:SetColorTexture(...) put(self,'color',{...});self.path='solid' end
    function t:SetVertexColor(...) put(self,'vertex',{...}) end
    function t:SetTexCoord(...) put(self,'coords',{...}) end
    function t:SetBlendMode(v) put(self,'blend',v) end
    function t:GetDrawLayer() return self.layer,self.sub or 0 end
    function t:SetDrawLayer(layer,sub)self.layer,self.sub=layer,sub or 0 end
    if name then E[name]=t end
    return t
end
local allText={}
local function text(parent,name)
    count.fonts=count.fonts+1
    local f=points({parent=parent,kind='FontString',face='native',size=12,color={1,1,1,1},text=''})
    allText[#allText+1]=f
    function f:GetObjectType() return self.kind end
    function f:GetFont() return self.face,self.size,self.flags end
    function f:SetFont(a,b,c) assert(type(b)=='number' and b>0);self.face=a;self.size=b;self.flags=c;count.writes=count.writes+1;count.fontWrites=count.fontWrites+1 end
    function f:SetText(v) self.text=v end
    function f:GetText() return self.text end
    function f:GetStringWidth() return #self.text*(self.face=='eui-font' and 7 or 6) end
    function f:SetTextColor(...) count.textColorWrites=count.textColorWrites+1;put(self,'color',{...}) end
    function f:GetTextColor() return table.unpack(self.color) end
    function f:SetJustifyH() end
    if name then E[name]=f end
    return f
end
local frames={}
local function frame(kind,name,parent)
    count.frames=count.frames+1
    local f=points({kind=kind or 'Frame',name=name,parent=parent,children={},regions={},scripts={},enabled=true,shown=false})
    frames[#frames+1]=f
    if parent then parent.children[#parent.children+1]=f end
    if name then E[name]=f end
    function f:GetObjectType() return self.kind end
    function f:GetName() return self.name end
    function f:GetChildren() count.reads=count.reads+1;return table.unpack(self.children) end
    function f:GetRegions() count.reads=count.reads+1;return table.unpack(self.regions) end
    function f:CreateTexture(n,l,template,sub) local t=texture(self,n,l);t.sub=sub or 0;self.regions[#self.regions+1]=t;return t end
    function f:CreateFontString(n) local t=text(self,n);self.regions[#self.regions+1]=t;return t end
    function f:SetScript(n,fn) self.scripts[n]=fn end
    function f:HasScript() return true end
    function f:HookScript(n,fn) count.hooks=count.hooks+1;local old=self.scripts[n];self.scripts[n]=function(...) count.callbacks=count.callbacks+1;if old then old(...) end;fn(...) end end
    function f:RegisterEvent(n) self.events=self.events or {};if not self.events[n] then count.events=count.events+1;self.events[n]=true end end
    function f:SetBackdrop(v) put(self,'backdrop',v) end
    function f:GetBackdrop() return self.backdrop end
    function f:SetBackdropColor(...) put(self,'bg',{...}) end
    function f:SetBackdropBorderColor(...) put(self,'edge',{...}) end
    function f:SetFrameStrata() end
    function f:SetToplevel() end
    function f:SetClampedToScreen() end
    function f:EnableMouse() end
    function f:GetFrameLevel()return self.level or(self.parent and self.parent:GetFrameLevel()+1)or 0 end
    function f:SetFrameLevel(v)self.level=v end
    function f:SetID(v) self.id=v end
    function f:GetID() return self.id end
    function f:SetHighlightTexture(t) if type(t)=='string' then t=self:CreateTexture(nil,'HIGHLIGHT');t:SetTexture('native') end;self.highlight=t end
    function f:GetHighlightTexture() return self.highlight end
    function f:SetNormalTexture(t) if type(t)=='string' then t=self:CreateTexture(nil,'ARTWORK');t:SetTexture('native') end;self.normal=t end
    function f:GetNormalTexture() return self.normal end
    function f:GetPushedTexture() return self.pushed end
    function f:GetDisabledTexture() return self.disabled end
    function f:GetCheckedTexture() return self.tick end
    function f:SetFontString(t) self.Text=t end
    function f:GetFontString() return self.Text end
    function f:SetText(t) self.Text:SetText(t) end
    function f:SetNormalFontObject() end
    function f:SetHighlightFontObject() end
    function f:SetDisabledFontObject() end
    function f:IsEnabled() return self.enabled end
    function f:Enable() local old=self.enabled;self.enabled=true;if self.Text and self.normalTextColor then self.Text:SetTextColor(table.unpack(self.normalTextColor)) end;if not old and self.scripts.OnEnable then self.scripts.OnEnable(self) end end
    function f:Disable() local old=self.enabled;self.enabled=false;if self.Text and self.disabledTextColor then self.Text:SetTextColor(table.unpack(self.disabledTextColor)) end;if old and self.scripts.OnDisable then self.scripts.OnDisable(self) end end
    function f:IsMouseOver() return self.mouseOver end
    return f
end
-- Native item setters are present in the client. The exact public EUI helper
-- may register its two existing owner-filtered dispatchers once.
E.SetItemButtonTexture=function(b,path)
 b.icon:SetTexture(path);b.icon:SetTexCoord(0,1,0,1)
 return 'native-texture',nil,path
end
E.SetItemButtonQuality=function(b,r,g,bl)
 if b.IconBorder then b.IconBorder:SetVertexColor(r,g,bl,1) end
 return 'native-quality',nil,b
end
E.CreateFrame=frame;E.InCombatLockdown=function() return combat end
E.issecretvalue=function(v) return type(v)=='table' and v.secret==true end
E.GetBuildInfo=function() return '', '', '', build end
E.hooksecurefunc=function(obj,key,fn)
    if type(obj)=='string' then fn,key,obj=key,obj,E end
    count.hooks=count.hooks+1
    local old=obj[key];obj[key]=function(...)
        local result=table.pack(old(...));count.callbacks=count.callbacks+1;fn(...);return table.unpack(result,1,result.n)
    end
end
E.geterrorhandler=function() return function(err) error(err) end end
E.C_Timer={After=function() error('Posty integration added a timer') end}
E.UISpecialFrames={};E.tinsert=table.insert
E.GameTooltip=setmetatable({}, {__index=function() return function() end end})
E.UIParent=frame('Frame','UIParent');E.MailFrame=frame('Frame','MailFrame',E.UIParent)
E.SendMailFrame=frame('Frame','SendMailFrame',E.MailFrame)
E.InboxFrame=frame('Frame','InboxFrame',E.MailFrame)
local modules={}
for _,name in ipairs({'OpenAll','Select','BlackBook','QuickAttach','QuickRecipients','CarbonCopy','Forward','Express','DoNotWant','Wire','Rake','TradeBlock'}) do
    modules[name]={OnEnable=function() return 'native',nil,'result' end}
end
local app={modules=modules,db={profile={untouched=true}}};E.PostyForever=app
function app:IterateModules() return pairs(self.modules) end
function app:GetModule(name) return self.modules[name] end
app.CreateAboutFrame=function()
    app.aboutFrame=frame('Frame','PostalAboutFrame',E.UIParent)
    app.aboutFrame.editBox=frame('EditBox',nil,app.aboutFrame)
    local close=frame('Button',nil,app.aboutFrame)
    app.CreateAboutFrame=nil
end
local function button(name,parent,icon)
    local b=frame('Button',name,parent);b.Text=b:CreateFontString();b.Text:SetText(name or 'Recipient')
    b:SetSize(120,25);b:SetPoint('LEFT',parent,'RIGHT',2,0)
    b.icon=icon and b:CreateTexture(nil,'ARTWORK');if b.icon then b.icon:SetTexture('native-item-icon') end
    b:SetNormalTexture('native-button');b:Show()
    b.scripts.OnClick=function() b.clicks=(b.clicks or 0)+1 end
    return b
end
for _,name in ipairs({'PostalOpenAllButton','PostalSelectOpenButton','PostalSelectReturnButton','OpenMailForwardButton',
    'Postal_ModuleMenuButton','Postal_OpenAllMenuButton','Postal_BlackBookButton'}) do button(name,E.MailFrame) end
-- Match the confirmed Forever ActionButtonTemplate regions and live layers:
-- normal 7948326 / Border 4615764 / SlotBackground 4613342 are NOT icons.
local qaGeometry={}
for i=1,17 do
 local b=button('Postal_QuickAttachButton'..i,E.SendMailFrame,true)
 b:SetSize(45,45);b.icon:SetDrawLayer('BACKGROUND',0)
 b.icon:SetTexCoord(0,1,0,1);b.icon:SetAllPoints(b)
 b.normal:SetTexture(7948326);b.normal:SetDrawLayer('OVERLAY',0)
 b.Border=b:CreateTexture(nil,'OVERLAY');b.Border:SetTexture(4615764)
 b.SlotBackground=b:CreateTexture(nil,'BACKGROUND');b.SlotBackground:SetTexture(4613342)
 b.pushed=b:CreateTexture(nil,'ARTWORK');b.pushed:SetTexture('native-pushed')
 b:SetHighlightTexture('native-highlight')
 qaGeometry[b]={b.w,b.h,b.points,b.icon.all,b.icon.points,b.scripts.OnClick}
end
for i=1,7 do
    local c=frame('CheckButton','PostalInboxCB'..i,E.InboxFrame);c:SetSize(24,24);c.tick=c:CreateTexture(nil,'ARTWORK');c.text=c:CreateFontString()
    local exp=frame('Frame','MailItem'..i..'ExpireTime',E.InboxFrame);exp.returnicon=button(nil,exp,true)
end
E.PostyQR_Frame=frame('Frame','PostyQR_Frame',E.SendMailFrame);E.PostyQR_Frame:Show()
button('PostyQR_AddButton',E.PostyQR_Frame,true)
local recipient=button(nil,E.PostyQR_Frame,true);recipient.entry={name='Class Name'};recipient.Text:SetText('|cff00ff00Class Name|r')
modules.QuickRecipients.Refresh=function() return 7,nil,9 end
local nativeRecipientRefresh=modules.QuickRecipients.Refresh
E.PostyQR_Frame:SetScript('OnShow',function() modules.QuickRecipients:Refresh() end)
modules.CarbonCopy.CreateButton=function(self) self.button=button(nil,E.MailFrame,true);self.CreateButton=nil end
E.Postal_DropDownMenu=frame('Frame','Postal_DropDownMenu')
local source=os.getenv('POSTY_SOURCE')
if source then assert(loadfile(source..'/core/DropDown.lua','t',E))()
else
    E.PostyDDM_Toggle=function() end
end
local S={}
local function paint(f) assert(not combat,'cosmetic write during combat');count.paints=count.paints+1;f.skinned=true end
S.GetFont=function() return 'eui-font','OUTLINE' end
S.Font=function(fs) fs:SetFont('eui-font',select(2,fs:GetFont()),'OUTLINE') end
S.GetPanelColor=function() return .08,.08,.08,.92 end
S.GetAccentColor=function() return table.unpack(accent) end
S.Panel=paint;S.Shell=paint;S.CloseButton=paint;S.ScrollBar=paint
S.Button=function(f,keys)
    paint(f);local keep={};for _,k in ipairs(keys or {}) do if f[k] then keep[f[k]]=true end end
    for _,r in ipairs(f.regions) do if r.kind=='Texture' and not keep[r] then r:SetAlpha(0) end end
end
S.Checkbox=function(f) paint(f);if f.tick then f.tick:SetVertexColor(table.unpack(accent)) end end
S.PageButton=paint
-- Ordinary suite fallback models the public item-slot contract. Source CI
-- replaces it with exact EUI ItemButton/SquareIcon/quality/crop functions.
S.ItemButton=function(f,opts)
 paint(f);f.itemSkinned=true
 local icon=opts.icon
 f.normal:SetAlpha(0)
 local plate=f:CreateTexture(nil,'BACKGROUND');plate:SetDrawLayer('BACKGROUND',-7)
 plate:SetColorTexture(.04,.04,.04,1);plate:SetAllPoints(icon)
 icon:SetTexCoord(.08,.92,.08,.92)
 for i=1,4 do local edge=f:CreateTexture(nil,'OVERLAY');edge:SetColorTexture(0,0,0,1);edge:SetSize(1,45) end
 if f.highlight then f.highlight:SetColorTexture(1,1,1,.08) end
end

-- Execute the current public EUI primitives when supplied by source CI.
-- Their owned raised border subtree is deliberately not a Posty control.
local euiPrimitiveSource=os.getenv('POSTY_EUI_BUTTON_SOURCE')
local decorations={}
if euiPrimitiveSource then
 local state=setmetatable({},{__mode='k'})
 local WSkin={}
 local function GetFFD(f)if not state[f]then state[f]={}end;return state[f]end
 local function make(kind,name,parent)
  local f=frame(kind,name,parent);f.euiDecoration=true;decorations[#decorations+1]=f;return f
 end
 local function FadeRegions(f,keep)
  for _,t in ipairs({f:GetRegions()})do
   if t:GetObjectType()=='Texture'and not(keep and keep[t])then t:SetAlpha(0)end
  end
 end
 local env=setmetatable({
  WSkin=WSkin,GetFFD=GetFFD,setupInProgress=setmetatable({},{__mode='k'}),
  Theme={bgR=.08,bgG=.08,bgB=.08,bgA=.92},BUTTON_BORDER={level=2},
  CreateFrame=make,FadeRegions=FadeRegions,Register=function()end,TrackControl=function()end,
  PAGE_ARROWS={v="Interface\\\\AddOns\\\\EllesmereUI\\\\media\\\\icons\\\\eui-arrow-down.png"},
  SolidTex=function(f,layer,...)local t=f:CreateTexture(nil,layer);t:SetColorTexture(...);return t end,
  EUI={RegisterPxReapply=function()end},
 },{__index=E})
 function WSkin.PixelSnap(f,target)f:SetAllPoints(target)end
 env.PaintButtonBorder=function(root)
  local b=make('Frame',nil,root);b:SetAllPoints(root);b:SetFrameLevel(root:GetFrameLevel());b:EnableMouse(false)
  b:SetBackdrop({bgFile='',edgeFile='EUI-pixels-square',edgeSize=14})
  b:SetBackdropBorderColor(.57,.57,.57,.25)
  -- A border-only BackdropTemplate does not have a solid filled center.
  for i=1,10 do local t=b:CreateTexture(nil,'BORDER');t:SetTexture('EUI-pixels-square')end
 end
 env.AddBorder=function(f)
  if GetFFD(f).border then return end
  GetFFD(f).border=true
  local border=make('Frame',nil,f);border:SetAllPoints(f);border:SetFrameLevel(f:GetFrameLevel())
  for i=1,4 do local t=border:CreateTexture(nil,'BORDER');t:SetSize(1,12);t:SetColorTexture(.2,.2,.2,1)end
 end
 assert(loadfile(euiPrimitiveSource,'t',env))()
 S.PageButton=function(f,...)paint(f);WSkin.PageButton(f,...)end
 S.Button=function(f,keep)
  assert(not f.euiDecoration,'POSTY_DECORATION: public EUI art treated as recipient')
  paint(f);WSkin.Button(f,keep)
 end
 S.Panel=function(f,options)
  assert(not f.euiDecoration,'POSTY_DECORATION: opaque panel added on public EUI decoration')
  paint(f);WSkin.Panel(f,options)
 end
end

-- Exact current public EUI item-button pipeline, with client frame/pixel APIs
-- supplied by the isolated fixture. It does not process any Blizzard bag slot.
if source then
 local state=setmetatable({}, {__mode='k'})
 local WSkin={}
 local PP={}
 function PP.CreateBorder(f,r,g,b,a)
  f.itemEdges={}
  for i=1,4 do local t=f:CreateTexture(nil,'OVERLAY');t:SetDrawLayer('OVERLAY',7);t:SetSize(1,45);t:SetColorTexture(r,g,b,a);f.itemEdges[i]=t end
 end
 function PP.SetBorderColor(f,...)
  for _,t in ipairs(f.itemEdges)do t:SetColorTexture(...)end
 end
 local env=setmetatable({WSkin=WSkin,GetFFD=function(f)if not state[f]then state[f]={}end;return state[f]end,
  Theme={insetR=.04,insetG=.04,insetB=.04},EUI={PP=PP},CreateFrame=frame},{__index=E})
 assert(loadfile(source..'/eui-item-button.lua','t',env))()
 S.ItemButton=function(f,opts)paint(f);WSkin.ItemButton(f,opts);f.itemSkinned=true end
end

-- Match the public helper's real enabled/disabled colour writes and hooks.
-- The exact EUI function is loaded when source CI supplies it.
local labelStates=setmetatable({}, {__mode='k'})
local euiLabelSource=os.getenv('POSTY_EUI_LABEL_SOURCE')
local actualLabel
if euiLabelSource then
 local engine={White=function(fs) fs:SetTextColor(1,1,1) end}
 local env=setmetatable({WSkin=engine,GetFFD=function(f) labelStates[f]=labelStates[f] or {};return labelStates[f] end},{__index=E})
 assert(loadfile(euiLabelSource,'t',env))()
 actualLabel=assert(engine.StateButtonLabel)
end
S.StateButtonLabel=function(f)
 count.labelCalls=count.labelCalls+1;f.stateLabel=true
 if actualLabel then return actualLabel(f) end
 if labelStates[f] then return end
 labelStates[f]=true
 local function reflect()
  if f:IsEnabled() then f.Text:SetTextColor(1,1,1) else f.Text:SetTextColor(.5,.5,.5) end
 end
 f:HookScript('OnEnable',reflect);f:HookScript('OnDisable',reflect);reflect()
end
local looks;S.OnLooksChanged=function(fn) assert(not looks);looks=fn end
local ns={IsEnabled=function() return enabled end,AccentBarColor=S.GetAccentColor,AccentBarShown=function() return true end}
assert(loadfile('EUIAddonSkins/Widgets.lua','t',E))('EUIAddonSkins',ns)
local registration
ns.RegisterSkinDefinition=function(id,fn) assert(id=='PostyForever');registration=fn end
app.OnInitialize=function()
    button('Postal_ModuleMenuButton',E.MailFrame)
    app.OnInitialize=nil
end
local module
ns.RegisterModule=function(id,label,available,install)
    module={id=id,skin=S,available=available,install=install};assert(label=='Posty Forever')
end
if source then
    E.Postal_DropDownMenu.initialize=function(_,level) E.PostyDDM_AddButton({text='Already open'},level) end
    E.PostyDDM_Toggle(1,nil,E.Postal_DropDownMenu,E.Postal_ModuleMenuButton)
end
local before=count.frames
assert(loadfile(os.getenv('POSTY_SKIN') or 'EUIAddonSkins/Skins/PostyForever.lua','t',E))('EUIAddonSkins',ns)
assert(count.frames==before,'definition allocated UI before activation')
registration()
E.PostyForever=nil;assert(not module.available());E.PostyForever=app
build=120105;assert(not module.available(),'Retail activated Forever skin');build=16001;assert(module.available())
collectgarbage('collect');local coldHeap=collectgarbage('count');local coldStart=os.clock()
local coldBefore={frames=count.frames,textures=count.textures,hooks=count.hooks}
local textBefore={}
for _,fs in ipairs(allText) do textBefore[fs]={fs.face,fs.size,fs.flags,table.unpack(fs.color)} end
local nativeAddButton=E.PostyDDM_AddButton
local initialFontWrites,initialColorWrites=count.fontWrites,count.textColorWrites
module.install(S,module)
if nativeTextExpected then
 assert(count.fontWrites==initialFontWrites and count.textColorWrites==initialColorWrites,
        'POSTY_NATIVE_TEXT: skin activation changed native font/text colour')
 assert(count.labelCalls==0,'POSTY_NATIVE_TEXT: native processing labels acquired colour-enforcement hooks')
 assert(E.PostyDDM_AddButton==nativeAddButton,'POSTY_NATIVE_TEXT: dropdown builder hooked for text styling')
 for fs,old in pairs(textBefore) do
  assert(fs.face==old[1] and fs.size==old[2] and fs.flags==old[3],'POSTY_NATIVE_TEXT: font tuple changed')
  for i=1,4 do assert(fs.color[i]==old[i+3],'POSTY_NATIVE_TEXT: native text colour changed') end
 end
end
if os.getenv('POSTY_BENCH') then
    print(string.format('POSTY_BENCH activation %.6f %.6f %d %d %d %d',(os.clock()-coldStart)*1000,collectgarbage('count')-coldHeap,
        count.frames-coldBefore.frames,count.textures-coldBefore.textures,count.hooks-coldBefore.hooks,0))
end

if os.getenv('POSTY_AUDIT') then
    -- Fresh-state first mailbox show with one lazily constructed recipient.
    -- Constructor/body are source-shaped; this is not a real client login.
    collectgarbage('collect')
    local before={};for k,v in pairs(count) do before[k]=v end
    local heap=collectgarbage('count');collectgarbage('stop');local start=os.clock()
    E.PostyQR_Frame:Hide()
    local firstRow=button(nil,E.PostyQR_Frame,true);firstRow.entry={name='First open'}
    E.PostyQR_Frame:Show()
    local ms=(os.clock()-start)*1000;local allocated=collectgarbage('count')-heap
    collectgarbage('restart');collectgarbage('collect')
    local out={'POSTY_AUDIT','cold-first-open',string.format('%.6f',ms),string.format('%.6f',allocated),string.format('%.6f',collectgarbage('count')-heap)}
    for _,k in ipairs({'frames','textures','fonts','hooks','events','writes','geometry','reads','callbacks','fontWrites'}) do out[#out+1]=tostring(count[k]-before[k]) end
    print(table.concat(out,' '))
    assert(firstRow.skinned,'first mailbox opening missed recipient')
end

if source then assert(E.PostyDDList1.skinned,'late skin activation missed existing menu');E.PostyDDM_Close() end
app:OnInitialize();assert(E.Postal_ModuleMenuButton.skinned,'late Ace initialization missed core menu')
assert(E.MailFrame.skinned==nil and E.InboxFrame.skinned==nil and E.SendMailFrame.skinned==nil,'borrowed mailbox changed')
assert(E.PostalInboxCB1.tick.vertex[1]==1 and E.PostalInboxCB1.tick.vertex[2]==1,'square check double-tinted by public checkbox helper')
assert(E.PostalOpenAllButton.skinned and E.Postal_BlackBookButton.skinned)
assert(E.Postal_QuickAttachButton17.icon:GetTexture()=='native-item-icon' and E.Postal_QuickAttachButton17.icon:GetAlpha()==1)

local function verifyQuickAttach()
 for i=1,17 do
  local b=E['Postal_QuickAttachButton'..i];local old=qaGeometry[b]
  assert(b.itemSkinned,'POSTY_QA_SLOT: category shortcut used generic text-button skin')
  assert(b:GetNormalTexture():GetAlpha()==0 and b.Border:GetAlpha()==0 and b.SlotBackground:GetAlpha()==0,
   'POSTY_QA_SLOT: retained template slot artwork')
  assert(b.icon:GetAlpha()==1 and b.icon:GetTexture()=='native-item-icon','POSTY_QA_SLOT: icon changed/hidden')
  assert(b.w==old[1]and b.h==old[2]and b.points==old[3]and b.icon.all==old[4]and b.icon.points==old[5],
   'POSTY_QA_SLOT: native slot/icon geometry changed')
  assert(b.scripts.OnClick==old[6],'POSTY_QA_SLOT: native action replaced')
  assert(b.icon.coords[1]==.08 and b.icon.coords[2]==.92,'POSTY_QA_SLOT: EUI square crop absent')
  for _,t in ipairs(b.regions)do
   if t~=b.icon and t.layer=='BACKGROUND' and t.color and t.color[4]>0 and t.all then
    assert((t.sub or 0)<0,'POSTY_QA_LAYER: later fill covers native BACKGROUND/0 icon')
   end
  end
 end
end
if os.getenv('POSTY_EXPECT_QA')~='0'then verifyQuickAttach()end

assert(recipient.Text:GetText()=='|cff00ff00Class Name|r')
assert(app.db.profile.untouched and next(app.db.profile)=='untouched')
local function native() E.MailFrame:Show();E.MailFrame:Hide() end
local function reopen() native();E.PostyQR_Frame:Show();E.PostyQR_Frame:Hide();modules.QuickRecipients:Refresh() end
local function menu()
    if not source then return end
    E.Postal_DropDownMenu.initialize=function(_,level)
        if level==1 then
            E.PostyDDM_AddButton({text='Check',isNotRadio=true,checked=true,keepShownOnClick=true},1)
            E.PostyDDM_AddButton({text='|cff00ff00Class Name|r',hasArrow=true,value='nested'},1)
        else
            E.PostyDDM_AddButton({text='Radio',checked=true},level)
            E.PostyDDM_AddButton({text='Disabled',disabled=true},level)
        end
    end
    E.PostyDDM_Toggle(1,nil,E.Postal_DropDownMenu,E.Postal_ModuleMenuButton)
end
menu()
if source then
    local l=E.PostyDDList1;local check=l.buttons[1]
    assert(l.skinned and check.Check:GetTexture()=='solid' and check.Check:IsShown())
    assert(l.buttons[2].Text:GetText()=='|cff00ff00Class Name|r')
    assert(l.buttons[2]:GetWidth()>=l.buttons[2].Text:GetStringWidth()+40,'native menu measured with its own font')
    check.scripts.OnClick(check);assert(not check.Check:IsShown() and check.UnCheck:IsShown())
    l.buttons[2].scripts.OnEnter(l.buttons[2]);assert(E.PostyDDList2:IsShown() and E.PostyDDList2.skinned)
    assert(not E.PostyDDList2.buttons[2]:IsEnabled(),'disabled native state lost')
    local pointsBefore=l.points;module.refresh();assert(l.points==pointsBefore,'menu layout changed')
    E.PostyDDM_Close();assert(not l:IsShown() and E.PostyDDM_OPEN_MENU==nil)
    menu();l:Hide();assert(E.PostyDDM_OPEN_MENU==nil,'Escape/OnHide lifecycle changed')
    menu();E.Postal_ModuleMenuButton.mouseOver=false
    for _,f in ipairs(frames) do if f.events and f.events.GLOBAL_MOUSE_DOWN then f.scripts.OnEvent() end end
    assert(not l:IsShown(),'outside dismissal broken')
end
local late=button(nil,E.PostyQR_Frame,true);late.entry={name='Late'}
local a,b,c=modules.QuickRecipients:Refresh();assert(a==7 and b==nil and c==9 and late.skinned)
modules.CarbonCopy:CreateButton();assert(modules.CarbonCopy.button.skinned and modules.CarbonCopy.button.icon:GetAlpha()==1)
app:CreateAboutFrame();assert(E.PostalAboutFrame.skinned,'first construction not styled')
app.aboutFrame:Show();app.aboutFrame:Hide()
local borrowed=frame('Frame','ChatterCopyFrame',E.UIParent)
app.aboutFrame=borrowed;module.refresh();assert(not borrowed.skinned,'borrowed Chatter frame styled')
app.aboutFrame=E.PostalAboutFrame
local f,cgeometry=E.PostalOpenAllButton,count.geometry
local w,h,p=f.w,f.h,f.points
f.scripts.OnClick(f);assert(f.clicks==1)
local r1,r2,r3=modules.OpenAll:OnEnable();assert(r1=='native' and r2==nil and r3=='result')
assert(f.w==w and f.h==h and f.points==p,'native button geometry changed')
-- Simulate native mail-processing font-object state changes on Open All.
-- Never send/delete mail in fixtures: only exercise the owned button states.
local batchButton=E.PostalOpenAllButton
local styleFace,styleSize,styleFlags=batchButton.Text:GetFont()
batchButton.Text:SetFont('native-custom-font',13,'MONOCHROME')
batchButton.normalTextColor={.2,.7,.35,1};batchButton.disabledTextColor={.65,.3,.2,1}
for i=1,1000 do
 batchButton:Disable()
 if nativeTextExpected then assert(batchButton.Text.color[1]==.65,'POSTY_NATIVE_TEXT: disabled native colour overwritten') end
 batchButton:Enable()
 if nativeTextExpected then assert(batchButton.Text.color[1]==.2,'POSTY_NATIVE_TEXT: bulk-mail enabled colour overwritten') end
end
local beforeTextFonts,beforeTextColours=count.fontWrites,count.textColorWrites
for i=1,20 do looks() end
if nativeTextExpected then
 assert(count.fontWrites==beforeTextFonts and count.textColorWrites==beforeTextColours,'POSTY_NATIVE_TEXT: theme repainted native text')
 assert(batchButton.Text.face=='native-custom-font' and batchButton.Text.size==13 and batchButton.Text.flags=='MONOCHROME','POSTY_NATIVE_TEXT: native font customization overwritten')
end
batchButton.Text:SetFont(styleFace,styleSize,styleFlags)
batchButton.normalTextColor=nil;batchButton.disabledTextColor=nil
local snapshots={frames=count.frames,textures=count.textures,fonts=count.fonts,hooks=count.hooks,events=count.events,paints=count.paints,writes=count.writes}
for i=1,1000 do reopen() end
for k,v in pairs(snapshots) do assert(count[k]==v,'warm path grew '..k..': '..count[k]..' vs '..v) end
E.PostyQR_Frame:Show()
combat=true
local oldWrites,oldHooks=count.writes,count.hooks
local pendingRow=button(nil,E.PostyQR_Frame,true);pendingRow.entry={name='Combat'}
oldWrites=count.writes
modules.QuickRecipients:Refresh()
if source then
    menu()
    E.PostyDDM_Toggle(3,'nested',nil,nil,nil,nil,nil,E.PostyDDList1.buttons[2])
    assert(not E.PostyDDList3.skinned,'first combat menu styled')
    oldWrites=count.writes
end
looks()
assert(not pendingRow.skinned and count.writes==oldWrites and count.hooks==oldHooks,'combat cosmetics not deferred')
combat=false
for _,f in ipairs(frames) do if f.events and f.events.PLAYER_REGEN_ENABLED then f.scripts.OnEvent(f,'PLAYER_REGEN_ENABLED') end end
assert(pendingRow.skinned,'combat recovery missed lazy control')
if source then assert(E.PostyDDList3.skinned,'combat recovery missed first-created menu');E.PostyDDM_Close() end
for i=1,50 do accent={i%2,.6,.3};looks() end
local objects=count.frames+count.textures+count.fonts;local hooks=count.hooks
for i=1,2000 do accent={i%2,.6,.3};looks() end
assert(count.frames+count.textures+count.fonts==objects and count.hooks==hooks,'theme resource growth')
enabled=false
local writes,reads=count.writes,count.reads
modules.OpenAll:OnEnable();modules.QuickRecipients:Refresh();looks()
assert(count.writes==writes and count.reads==reads,'disabled skin did work')
local beforeMenuPaints=count.paints;menu();assert(count.paints==beforeMenuPaints,'disabled menu styled')
if source then E.PostyDDM_Close() end
enabled=true
local function snapshot() local t={};for k,v in pairs(count) do t[k]=v end;return t end
local function trial(label,fn,n)
    collectgarbage('collect');local heap=collectgarbage('count');local s=snapshot();local start=os.clock()
    for i=1,n do fn() end
    local ms=(os.clock()-start)*1000;collectgarbage('collect')
    local growth=collectgarbage('count')-heap
    print(string.format('POSTY_BENCH %s %.6f %.6f %d %d %d %d',label,ms,growth,
        count.frames-s.frames,count.textures-s.textures,count.hooks-s.hooks,count.writes-s.writes))
end
if os.getenv('POSTY_BENCH') then
    trial('native-reopen',function()
        native();E.PostyQR_Frame:Show();E.PostyQR_Frame:Hide()
        nativeRecipientRefresh(modules.QuickRecipients)
    end,1000)
    trial('skin-reopen',reopen,1000)
    trial('theme',looks,1000)
    if source then
        enabled=false;trial('native-menus',function() menu();E.PostyDDM_Close() end,1000)
        enabled=true;trial('skin-menus',function() menu();E.PostyDDM_Close() end,1000)
    end
end

-- Hostile font tuples must be left alone, never compared arithmetically.
local fs=E.PostalOpenAllButton.Text
local oldFace,oldSize,oldFlags=fs:GetFont()
fs.face={secret=true};fs.size={secret=true};fs.flags={secret=true}
local fontWrites=count.fontWrites;looks()
assert(count.fontWrites==fontWrites,'unsafe secret font tuple used')
fs.face=oldFace;fs.size=oldSize;fs.flags=oldFlags;looks()
local optimized = os.getenv('POSTY_EXPECT_OPTIMIZED') ~= '0'
-- First-show visibility is native: Posty's OnShow refresh must skin children
-- constructed while hidden, without a second skin OnShow hook.
E.PostyQR_Frame:Hide()
local hiddenRow=button(nil,E.PostyQR_Frame,true);hiddenRow.entry={name='Hidden'}
local hiddenReads=count.reads
modules.QuickRecipients:Refresh()
if optimized then
    assert(not hiddenRow.skinned and count.reads==hiddenReads,'POSTY_OPT_HIDDEN: hidden recipient traversal')
end
E.PostyQR_Frame:Show()
assert(hiddenRow.skinned,'native OnShow failed to acquire hidden-created recipient')
if source then
    menu()
    local check=E.PostyDDList1.buttons[1].Check
    local oldPoints=check.points
    E.PostyDDM_Close();menu()
    if optimized then assert(check.points==oldPoints,'POSTY_OPT_GEOMETRY: repeated menu-art anchors') end
    assert(check:GetTexture()=='solid' and check:GetWidth()==8,'native reset not repaired')
    local row=E.PostyDDList1.buttons[1]
    row.Check=row:CreateTexture(nil,'ARTWORK')
    E.PostyDDM_Close();menu()
    assert(row.Check:GetTexture()=='solid' and row.Check:GetWidth()==8 and row.Check.points,
        'replacement check texture missed')
    local point=row.Check.points
    row.scripts.OnClick(row)
    if optimized then assert(row.Check.points==point,'POSTY_OPT_CLICK: redundant check geometry') end
    E.PostyDDM_Close()
end
local cycleObjects=count.frames+count.textures+count.fonts;local cycleHooks=count.hooks
for i=1,1000 do
    modules.QuickRecipients:OnEnable();E.PostyQR_Frame:Hide();E.PostyQR_Frame:Show()
end
assert(count.frames+count.textures+count.fonts==cycleObjects and count.hooks==cycleHooks,'module cycle resource growth')

if os.getenv('POSTY_AUDIT') then
    local function measured(label,fn,n)
        collectgarbage('collect')
        local before=snapshot();local heap=collectgarbage('count')
        collectgarbage('stop')
        local start=os.clock()
        for i=1,n do fn() end
        local ms=(os.clock()-start)*1000
        local allocated=collectgarbage('count')-heap
        collectgarbage('restart');collectgarbage('collect')
        local retained=collectgarbage('count')-heap
        local keys={'frames','textures','fonts','hooks','events','writes','geometry','reads','callbacks','fontWrites'}
        local out={'POSTY_AUDIT',label,string.format('%.6f',ms),string.format('%.6f',allocated),string.format('%.6f',retained)}
        for _,k in ipairs(keys) do out[#out+1]=tostring(count[k]-before[k]) end
        print(table.concat(out,' '))
    end
    E.PostyQR_Frame:Show()
    measured('recipient-visible',function() modules.QuickRecipients:Refresh() end,1000)
    measured('reopen',function() E.PostyQR_Frame:Hide();E.PostyQR_Frame:Show() end,1000)
    E.PostyQR_Frame:Hide()
    measured('recipient-hidden',function() modules.QuickRecipients:Refresh() end,1000)
    if source then
        measured('menus',function() menu();E.PostyDDM_Close() end,1000)
        measured('nested',function() menu();E.PostyDDList1.buttons[2].scripts.OnEnter(E.PostyDDList1.buttons[2]);E.PostyDDM_Close() end,1000)
    end
    measured('theme-hidden',function() accent={accent[1]==0 and 1 or 0,.6,.3};looks() end,1000)
    measured('qa-contents',function()local b=E.Postal_QuickAttachButton3;b.icon:SetTexture('native-item-icon');b.scripts.OnClick(b) end,1000)
    measured('module-enable',function() modules.OpenAll:OnEnable();modules.QuickAttach:OnEnable() end,1000)

    if source then
        menu()
        local row=E.PostyDDList1.buttons[1]
        local values={}
        local function add(v)
            if type(v)=='table' then for _,n in ipairs(v) do add(n) end
            else values[#values+1]=tostring(v) end
        end
        for _,tex in ipairs({row.Check,row.UnCheck,row:GetHighlightTexture(),E.PostalInboxCB1.tick}) do
            add(tex:GetSize());add(tex.h);add(tex.color or {});add(tex.vertex or {});add(tex.coords or {});add(tex.blend or '')
        end
        add(E.PostalOpenAllButton:GetSize());add(E.PostalOpenAllButton.h)
        add(E.PostyDDList1.buttons[2].Text:GetText());add(E.Postal_QuickAttachButton17.icon:GetTexture())
        print('POSTY_VISUAL '..table.concat(values,'|'))
        E.PostyDDM_Close()
    end

    measured('idle-closed',function() end,1000)
    if source then
        menu()
        measured('warm-check-click',function() local b=E.PostyDDList1.buttons[1];b.scripts.OnClick(b) end,1000)
        E.PostyDDM_Close()
    end
end

if nativeTextExpected then
 local fw,cw=count.fontWrites,count.textColorWrites
 for i=1,100 do modules.OpenAll:OnEnable();modules.QuickRecipients:Refresh();looks() end
 assert(count.fontWrites==fw and count.textColorWrites==cw,'POSTY_NATIVE_TEXT: refresh took text ownership')
 assert(count.labelCalls==0,'POSTY_NATIVE_TEXT: state label styling installed')
 print('PASS: native Posty font tuples/colours, bulk enable/disable, class text, theme and refresh text ownership')
end


if os.getenv('POSTY_EXPECT_QA')~='0'then
 verifyQuickAttach()
 -- Public EUI's registered crop/quality dispatch must leave foreign slots alone.
 local foreign=button('OtherMailboxSlot',E.MailFrame,true)
 local result=table.pack(E.SetItemButtonTexture(foreign,'foreign-icon'))
 assert(result.n==3 and result[1]=='native-texture'and result[2]==nil and result[3]=='foreign-icon')
 assert(foreign.icon.coords[1]==0 and foreign.icon.coords[2]==1 and not foreign.skinned)
 foreign.IconBorder=foreign:CreateTexture(nil,'OVERLAY')
 for _,rgb in ipairs({{.1,1,.1},{.2,.4,1},{.7,.2,1}})do
  local q=table.pack(E.SetItemButtonQuality(foreign,table.unpack(rgb)))
  assert(q.n==3 and q[1]=='native-quality'and q[2]==nil and q[3]==foreign)
  assert(foreign.IconBorder:GetAlpha()==1)
  local r,g,b=foreign.IconBorder:GetVertexColor()
  assert(r==rgb[1]and g==rgb[2]and b==rgb[3],'foreign attachment rarity changed')
 end
 -- A same-named foreign/partial/protected replacement must be left alone.
 local original=E.Postal_QuickAttachButton17
 local replacement=button(nil,E.MailFrame,true)
 E.Postal_QuickAttachButton17=replacement;modules.QuickAttach:OnEnable()
 assert(not replacement.skinned,'foreign parent acquired Quick Attach skin')
 replacement.parent=E.SendMailFrame;replacement.protected=true
 modules.QuickAttach:OnEnable();assert(not replacement.skinned,'protected shortcut changed')
 replacement.protected=false
 local itemAPI=S.ItemButton;S.ItemButton=nil
 modules.QuickAttach:OnEnable();assert(not replacement.skinned,'missing item API fell back to covering fill')
 S.ItemButton=itemAPI
 modules.QuickAttach:OnEnable()
 assert(replacement.itemSkinned,'late completed owned shortcut missed')
 E.Postal_QuickAttachButton17=original
 local b=E.Postal_QuickAttachButton3
 local clicks=b.clicks or 0
 b.icon:Hide();modules.QuickAttach:OnEnable();assert(not b.icon:IsShown())
 b.icon:Show();E.SetItemButtonTexture(b,'native-item-icon')
 if source then assert(b.icon.coords[1]==.08,'public crop lifecycle not retained')end
 local before=snapshot()
 for i=1,1000 do
  local b=E.Postal_QuickAttachButton3
  b:Hide();b:Show();b:Disable();b:Enable();b.scripts.OnClick(b)
  modules.QuickAttach:OnEnable()
 end
 assert(count.frames==before.frames and count.textures==before.textures and count.hooks==before.hooks,
  'POSTY_QA_SLOT: repeated shortcut use grew resources')
 print('PASS: Quick Attach live-layer icon, square border/crop, no covering fill, preserved geometry/actions and bounded warm resources')
end
if euiPrimitiveSource then
 assert(#decorations>0,'current public EUI decoration fixture did not run')
 for _,f in ipairs(decorations)do
  assert(not f.skinned,'POSTY_DECORATION: raised art processed by adapter')
  local backdrop=f:GetBackdrop()
  if backdrop then
   assert(backdrop.edgeFile=='EUI-pixels-square'and backdrop.bgFile=='','POSTY_DECORATION: native edge backdrop changed')
  end
  for _,r in ipairs(f.regions)do
   assert(not(r.layer=='BACKGROUND'and r.color and r.color[4]>0),'POSTY_DECORATION: raised covering fill')
  end
 end
 print('PASS: current EUI Button/CompleteSetup/ApplyButton/ButtonBorder Panel and PageButton; raised edge subtree untouched by Posty discovery')
end

print('PASS: Posty owned controls, exact-source private menus when supplied, native actions/geometry, dynamic rows, combat, disabled/Retail gates and bounded resources')
