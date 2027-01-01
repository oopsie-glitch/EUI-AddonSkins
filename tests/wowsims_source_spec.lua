-- Hosted UI only: real upstream AceGUI core/constructors and exporter source,
-- with deterministic WoW rendering/input mocks. Not live font/FPS/taint proof.
local source=assert(os.getenv("WSE_SOURCE_DIR"))
local aceSource=assert(os.getenv("ACE_SOURCE_DIR"))
local mockSource=assert(os.getenv("WSE_MOCK_DIR"))
local skin=os.getenv("WSE_SKIN") ~= "0"
local mode=os.getenv("WSE_MODE") or (skin and "skin" or "native")
local iterations=tonumber(os.getenv("WSE_ITERATIONS")) or 1000
FLAVOR="forever"
assert(loadfile(source.."/first-talents.lua"))()
assert(loadfile(mockSource.."/tools/test/wow_mock.lua"))()
local oldLibStub=LibStub
local libs={}
for _,name in ipairs({"AceAddon-3.0","AceDB-3.0","AceDBOptions-3.0","AceConfig-3.0","AceConfigDialog-3.0"}) do libs[name]=oldLibStub(name) end
libs["AceAddon-3.0"].GetAddon=function(_,name) return MOCK.addons[name] end
local optionTables={}
libs["AceConfig-3.0"].RegisterOptionsTable=function(_,name,options) optionTables[name]=options end
LibStub=setmetatable({NewLibrary=function(_,name) local l={};libs[name]=l;return l end},
 {__call=function(_,name,silent) if not silent then assert(libs[name],name) end;return libs[name] end})
local objects,textures,fonts,hooks,writes,reads=0,0,0,0,0,0
local enabled,combat,focus=true,false,nil
local errors={}
unpack=table.unpack
function string.trim(v)return v:match("^%s*(.-)%s*$")end
table.wipe=wipe
geterrorhandler=function() return function(err) errors[#errors+1]=tostring(err) end end
issecretvalue=function(v) return type(v)=="table" and v.secret end
InCombatLockdown=function()return combat end
GetCurrentKeyBoardFocus=function()return focus end
PlaySound=function()end
CLOSE,ACCEPT,OKAY="Close","Accept","Okay"
GameFontNormal,GameFontHighlight,GameFontNormalLarge,GameFontNormalSmall,GameFontHighlightSmall,GameFontDisableSmall,ChatFontNormal="normal","highlight","large","small","highlightSmall","disabled","chat"
local function MethodHook(obj,key,fn)
 local old=assert(obj[key],key)
 obj[key]=function(...) local result=table.pack(old(...));fn(...);return table.unpack(result,1,result.n) end
 hooks=hooks+1
end
hooksecurefunc=MethodHook
local methods={}
local function Changed() writes=writes+1 end
function methods:GetObjectType()return self.kind end
function methods:IsObjectType(k)return self.kind==k end
function methods:IsForbidden()return self.forbidden or false end
function methods:IsProtected()return self.protected or false end
function methods:GetParent()return self.parent end
function methods:GetName()return self.name end
function methods:GetFrameLevel()return self.level or 1 end
function methods:SetFrameLevel(v)
 local delta=v-self:GetFrameLevel();self.level=v
 for _,c in ipairs(self.children or{})do c:SetFrameLevel(c:GetFrameLevel()+delta)end
 Changed()
end
function methods:SetParent(p)
 if self.parent then for i,c in ipairs(self.parent.children or{})do if c==self then table.remove(self.parent.children,i);break end end end
 self.parent=p
 if p then p.children[#p.children+1]=self;self:SetFrameLevel(p:GetFrameLevel()+1) end
end
function methods:GetChildren()reads=reads+1;return table.unpack(self.children or{})end
function methods:GetRegions()reads=reads+1;return table.unpack(self.regions or{})end
function methods:SetPoint(...)
 local point=select(1,...)
 for i,p in ipairs(self.points)do if p[1]==point then self.points[i]={...};Changed();return end end
 self.points[#self.points+1]={...};Changed()
end
function methods:GetPoint(i)return table.unpack(self.points[i or 1]or{})end
function methods:GetNumPoints()return #self.points end
function methods:ClearAllPoints()self.points={};Changed()end
function methods:SetAllPoints(f)self.anchor=f;Changed()end
function methods:SetSize(w,h)self.w,self.h=w,h;Changed()end
function methods:SetWidth(w)self.w=w;Changed()end
function methods:SetHeight(h)self.h=h;Changed()end
function methods:GetWidth()return self.w or 120 end
function methods:GetHeight()return self.h or 24 end
function methods:GetTop()return 500 end
function methods:GetLeft()return 200 end
function methods:GetRight()return self:GetLeft()+self:GetWidth() end
function methods:GetBottom()return self:GetTop()-self:GetHeight() end
function methods:GetEffectiveScale()return self.scale or 1 end
function methods:SetResizeBounds(w,h)self.minw,self.minh=w,h end
function methods:GetResizeBounds()return self.minw,self.minh end
function methods:StartSizing(direction)self.sizing=direction end
function methods:StopMovingOrSizing()self.sizing=nil end
function methods:SetMovable(v)self.movable=v end
function methods:SetResizable(v)self.resizable=v end
function methods:GetTextWidth()return #self:GetText()*6 end
function methods:GetStringWidth()return self:GetTextWidth()end
function methods:GetTextHeight()return 12 end
function methods:GetStringHeight()return 12 end
function methods:GetFont()return "native",12,"" end
function methods:GetFontObject()return self.fontobject end
function methods:SetFontObject(v)self.fontobject=v end
function methods:SetFont()error("skin must preserve native fonts")end
function methods:SetText(v)
 if self.label then self.label:SetText(v)else self.text=v or""end
 return "native",nil,7
end
function methods:GetText()
 if self.label then return self.label:GetText()end
 return type(self.text)=="string"and self.text or""
end
function methods:GetNumLetters()return #self:GetText()end
function methods:SetTextColor(...)self.color={...};Changed()end
function methods:GetTextColor()return table.unpack(self.color or{1,.82,0,1})end
function methods:SetVertexColor(...)self.vertex={...};Changed()end
function methods:GetVertexColor()return table.unpack(self.vertex or{1,1,1,1})end
function methods:SetColorTexture(...)self.colorTexture={...};Changed()end
function methods:SetTexture(v)self.texture=v;Changed()end
function methods:GetTexture()return self.texture end
function methods:SetAtlas(v)self.atlas=v;Changed()end
function methods:GetAtlas()return self.atlas end
function methods:SetTexCoord(...)self.coords={...};Changed()end
function methods:GetTexCoord()return table.unpack(self.coords or{0,1,0,1})end
function methods:SetAlpha(v)self.alpha=v;Changed()end
function methods:GetAlpha()return self.alpha or 1 end
function methods:SetBackdrop(v)self.backdrop=v;Changed()end
function methods:GetBackdrop()return self.backdrop end
function methods:SetBackdropColor(...)self.bgcolor={...};Changed()end
function methods:GetBackdropColor()return table.unpack(self.bgcolor or{0,0,0,1})end
function methods:SetBackdropBorderColor(...)self.edgecolor={...};Changed()end
function methods:GetBackdropBorderColor()return table.unpack(self.edgecolor or{.4,.4,.4,1})end
function methods:SetScript(event,fn)self.scripts[event]=fn end
function methods:GetScript(event)return self.scripts[event]end
function methods:HasScript()return true end
function methods:HookScript(event,fn)
 local old=self.scripts[event];self.scripts[event]=function(...)if old then old(...)end;fn(...)end;hooks=hooks+1
end
function methods:Show()if not self.shown then self.shown=true;if self.scripts.OnShow then self.scripts.OnShow(self)end end end
function methods:Hide()if self.shown then self.shown=false;if self.scripts.OnHide then self.scripts.OnHide(self)end end end
function methods:SetShown(v)if v then self:Show()else self:Hide()end end
function methods:IsShown()return self.shown==true end
function methods:IsVisible()return self:IsShown() and (not self.parent or self.parent:IsVisible())end
function methods:Enable()
 local changed=self.enabled==false;self.enabled=true
 if changed and self.scripts.OnEnable then self.scripts.OnEnable(self)end
end
function methods:Disable()
 local changed=self.enabled~=false;self.enabled=false
 if changed and self.scripts.OnDisable then self.scripts.OnDisable(self)end
end
function methods:IsEnabled()return self.enabled~=false end
function methods:SetEnabled(v)if v then self:Enable()else self:Disable()end end
function methods:SetButtonState(value)self.buttonState=value end
function methods:GetButtonState()return self.buttonState or "NORMAL" end
function methods:GetFontString()return self.label end
function methods:SetFontString(v)self.label=v end
function methods:SetNormalFontObject(v)if self.label then self.label:SetFontObject(v)end end
methods.SetHighlightFontObject=methods.SetNormalFontObject
methods.SetDisabledFontObject=methods.SetNormalFontObject
function methods:SetFocus()
 if focus==self then return end
 if focus then focus:ClearFocus()end
 focus=self
 if self.scripts.OnEditFocusGained then self.scripts.OnEditFocusGained(self)end
end
function methods:ClearFocus()
 if focus==self then
  focus=nil
  if self.scripts.OnEditFocusLost then self.scripts.OnEditFocusLost(self)end
 end
end
function methods:HasFocus()return focus==self end
function methods:HighlightText(a,b)self.highlight={a,b};self.highlighted=true end
function methods:SetCursorPosition(v)self.cursor=v end
function methods:GetCursorPosition()return self.cursor or 0 end
function methods:GetVerticalScroll()return self.scroll or 0 end
function methods:SetVerticalScroll(v)self.scroll=v end
function methods:SetMinMaxValues(a,b)self.min,self.max=a,b end
function methods:GetMinMaxValues()return self.min or 0,self.max or 1000 end
function methods:SetValue(v)self.value=v end
function methods:GetValue()return self.value or 0 end
function methods:RegisterEvent(e)self.events[e]=true end
function methods:UnregisterEvent(e)self.events[e]=nil end
function methods:IsOwned(f)return self.owner==f end
local New
local function Object(kind,name,parent)
 objects=objects+1
 local o=setmetatable({kind=kind,name=name,children={},regions={},points={},scripts={},events={},shown=true,level=1},
 {__index=function(_,k)
    if (k:match("^Get.*Texture$") or k:match("^Set.*Texture$")) and
      (k:find("Normal") or k:find("Pushed") or k:find("Disabled") or k:find("Highlight") or k:find("Checked")) and
      kind~="Button" and kind~="CheckButton" then return nil end
    if methods[k]then return methods[k]end
    if k:match("^Set")or k:match("^Enable")or k:match("^Register")or k:match("^Stop")or k:match("^Start")or k=="ClearLines"or k=="AddLine"or k=="AddDoubleLine" then return function()end end
 end})
 if name then _G[name]=o end
 if parent then o:SetParent(parent)end
 return o
end
function methods:CreateTexture(name,layer)
 local o=Object("Texture",name);o.parent=self;o.layer=layer;o.alpha=1;self.regions[#self.regions+1]=o;textures=textures+1;return o
end
function methods:CreateFontString(name,layer,font)
 local o=Object("FontString",name);o.parent=self;o.layer=layer;o.fontobject=font;self.regions[#self.regions+1]=o;fonts=fonts+1;return o
end
for _,kind in ipairs({"Normal","Pushed","Disabled","Highlight","Checked"})do
 methods["Set"..kind.."Texture"]=function(self,v)if not self[kind]then self[kind]=self:CreateTexture()end;self[kind]:SetTexture(v)end
 methods["Get"..kind.."Texture"]=function(self)return self[kind]end
end
function methods:GetThumbTexture()return self.thumb end
local uid=0
New=function(kind,name,parent,template)
 uid=uid+1
 local f=Object(kind,name,parent)
 if template=="UIPanelButtonTemplate"then
  f.label=f:CreateFontString()
  for _,k in ipairs({"Normal","Pushed","Disabled","Highlight"})do f["Set"..k.."Texture"](f,"native"..k)end
 elseif template=="InputBoxTemplate" then
  for _,k in ipairs({"Left","Middle","Right"})do f[k]=f:CreateTexture();f[k]:SetTexture(k)end
 elseif template=="UIPanelScrollBarTemplate"then
  f.thumb=f:CreateTexture();f.thumb:SetTexture("native-thumb");f.thumb:SetSize(16,24)
  f.ScrollUpButton=New("Button",name and name.."ScrollUpButton",f,"UIPanelButtonTemplate")
  f.ScrollDownButton=New("Button",name and name.."ScrollDownButton",f,"UIPanelButtonTemplate")
 elseif template=="UIPanelScrollFrameTemplate"then
  f.ScrollBar=New("Slider",name and name.."ScrollBar",f,"UIPanelScrollBarTemplate")
 end
 MOCK.frames[#MOCK.frames+1]=f
 return f
end
CreateFrame=New
UIParent=New("Frame","UIParent");UIParent:SetSize(1920,1080)
GameTooltip=New("GameTooltip","GameTooltip")
CharacterFrame=New("Frame","CharacterFrame")
CharacterFrameTab5=New("Button","CharacterFrameTab5")
Minimap=New("Frame","Minimap");Minimap:SetWidth(140)
InterfaceOptionsFramePanelContainer=New("Frame")
assert(loadfile(aceSource.."/AceGUI-3.0/AceGUI-3.0.lua"))()
local GUI=LibStub("AceGUI-3.0")
for _,name in ipairs({"Frame","TabGroup","ScrollFrame","InlineGroup","BlizOptionsGroup"})do
 assert(loadfile(aceSource.."/AceGUI-3.0/widgets/AceGUIContainer-"..name..".lua"))()
end
for _,name in ipairs({"Button","Label","InteractiveLabel","Icon","CheckBox","EditBox","MultiLineEditBox"})do
 assert(loadfile(aceSource.."/AceGUI-3.0/widgets/AceGUIWidget-"..name..".lua"))()
end
local Env={}
for file in io.lines(source.."/forever-files.txt")do assert(loadfile(source.."/"..file))("WowSimsExporter",Env)end
MOCK.FireFrameEvent("SPELLS_CHANGED")
local app=MOCK.addons.WowSimsExporter
local early=os.getenv("WSE_EARLY_INIT")=="1"
if not early then app:OnInitialize()end
local looks={}
local module
local ns={IsEnabled=function()return enabled end}
ns.RegisterModule=function(id,label,available,install)module={id=id,available=available,install=install}end
assert(loadfile("EUIAddonSkins/Widgets.lua"))("EUIAddonSkins",ns)
local accentR=.8
local S={GetAccentColor=function()return accentR,.3,.2,1 end,OnLooksChanged=function(fn)looks[#looks+1]=fn end}
-- Execute the actual pinned public Panel/EditBox functions, with their engine
-- services isolated to this fixture. No pooled native object may be registered.
local ff=setmetatable({},{__mode="k"})
FFD=ff;_restrip={};_windowRestrips={}
GetFFD=function(f)ff[f]=ff[f]or{};return ff[f]end
Theme={bgR=.06,bgG=.06,bgB=.06,bgA=1}
FadeRegions=function(f,keep)for _,r in ipairs({f:GetRegions()})do if r.kind=="Texture"and not(keep and keep[r])then r:SetAlpha(0)end end end
Register=function(f)assert(not f.obj,"EUI primitive registered native pooled widget");f.eui=true;_restrip[f]=true end
AddBorder=function(f)f.edge=f.edge or f:CreateTexture(nil,"BORDER");f.edge:SetColorTexture(.2,.2,.2,1)end
SolidTex=function(f,layer,...)local t=f:CreateTexture(nil,layer);t:SetColorTexture(...);return t end
WSkin=S;EllesmereUI={RESIZE_ICON="Interface\\AddOns\\EllesmereUI\\media\\icons\\eui-resize-5.png"}
TrackControl=function(f)assert(not f.obj);f.eui=true end
assert(loadfile(source.."/public-primitives.lua"))()

libs["AceConfigDialog-3.0"].FeedGroup=function(_,_,_,container)container:Fire("OnShow");return "feed-native"end
local late=os.getenv("WSE_LATE")=="1"
if late and not early then app:OpenWindow() end
if skin then
 assert(loadfile(os.getenv("WSE_ADAPTER_PATH") or "EUIAddonSkins/Skins/WowSimsExporter.lua"))("EUIAddonSkins",ns)
 assert(module.available())
 module.install(S,module)
 if late and not early then assert(WowSimsExporter:GetBackdrop()~=nil,"adopted unobserved pooled global")end
end
if early then app:OnInitialize()end
local onWorld=app.events.PLAYER_ENTERING_WORLD
onWorld("PLAYER_ENTERING_WORLD",true,false)
local function CheckErrors()
 assert(#errors==0,table.concat(errors,"\n"))
end
local function Main()app:OpenWindow();return WowSimsExporter.obj end
local function Tab(value)
 local w=Main();local tab=w.children[1];tab:SelectTab(value);return tab
end
local function All(w,kind,out)
 out=out or{}
 if w.type==kind then out[#out+1]=w end
 for _,c in ipairs(w.children or{})do All(c,kind,out)end
 return out
end
local function Close()
 local root=WowSimsExporter and WowSimsExporter.obj
 if root and not GUI.objPools.Frame[root]then root:Hide()end
end
local function Foreign(theme)
 local frame=GUI:Create("Frame");local b=GUI:Create("Button")
 b:SetText("foreign");frame:AddChild(b)
 assert(b.frame:GetNormalTexture():GetAlpha()==1,"native button art leaked")
 assert(frame.frame:GetBackdrop()~=nil,"native frame backdrop leaked")
 if theme and skin then S.Restrip();for _,fn in ipairs(looks)do fn()end end
 assert(b.frame:GetNormalTexture():GetAlpha()==1 and frame.frame:GetBackdrop()~=nil,"theme contaminated foreign reuse")
 local before=writes
 b:Fire("OnEnter");b:Fire("OnClick")
 assert(writes==before,"foreign callbacks repainted")
 GUI:Release(frame)
end
-- Focused geometry/art assertions execute the actual AceGUI constructors.
local function Geometry(frame)
 local value={width=frame:GetWidth(),height=frame:GetHeight(),points={}}
 for i=1,frame:GetNumPoints()do value.points[i]=table.pack(frame:GetPoint(i))end
 return value
end
local function SameGeometry(frame,old)
 assert(frame:GetWidth()==old.width and frame:GetHeight()==old.height,"native dimensions changed")
 assert(frame:GetNumPoints()==#old.points,"native anchors changed")
 for i,p in ipairs(old.points)do
  local current=table.pack(frame:GetPoint(i))
  assert(current.n==p.n,"native point arity changed")
  for j=1,p.n do assert(current[j]==p[j],"native point changed")end
 end
end
local function SurfaceOf(frame)
 for _,child in ipairs({frame:GetChildren()})do if child.eui then return child end end
end
local function ArtOf(frame,layer)
 for _,r in ipairs({frame:GetRegions()})do
  if r.kind=="Texture" and r.layer==layer and r.colorTexture then return r end
 end
end
local function VisualTabs()
 local group=Main().children[1]
 local reference=GUI:Create("TabGroup")
 reference:SetTabs({{text=Env.L.Main,value="main"},{text=Env.L["Saved Data"],value="saveddata"},{text=Env.L.About,value="about"}})
 for _,width in ipairs({344,640,1100,160})do
  reference:SetWidth(width)
  group:SetWidth(width) -- Real native BuildTabs and its existing resize completion hook.
  for _,scale in ipairs({.64,.85,1,1.3})do
   group.frame.scale=scale
   local positions={}
   local prior
   for i,tab in ipairs(group.tabs)do
    local native=reference.tabs[i]
    assert(tab:GetWidth()==native:GetWidth() and tab:GetHeight()==native:GetHeight())
    local p,relative,to,x,y=tab:GetPoint()
    local np,nrel,nto,nx,ny=native:GetPoint()
    assert(p==np and to==nto and x==nx and y==ny,"tab layout changed")
    if p=="LEFT"then
     assert(relative==group.tabs[i-1] and nrel==reference.tabs[i-1])
     positions[i]=positions[i-1]+group.tabs[i-1]:GetWidth()+x
    else positions[i]=0 end
    local host=assert(SurfaceOf(tab),"tab surface absent")
    assert(not host.edge,"tab surface still has an outer border")
    local a,owner,at,l,top=host:GetPoint(1)
    local b,bowner,bt,r,bottom=host:GetPoint(2)
    assert(a=="TOPLEFT" and owner==tab and at=="TOPLEFT" and top==0)
    assert(b=="BOTTOMRIGHT" and bowner==tab and bt=="BOTTOMRIGHT" and bottom==0)
    if p=="LEFT"then
     local prev=group.tabs[i-1];local phost=SurfaceOf(prev)
     local _,_,_,pr=phost:GetPoint(2)
     assert(math.abs((positions[i]+l-(positions[i-1]+prev:GetWidth()+pr))*scale)<.00001,"painted tabs overlap/gap")
     local separator=ArtOf(prev,"BORDER")
     assert(separator and separator:IsShown() and separator:GetWidth()==1,"missing single tab separator")
    end
    -- Hover is restricted to the same painted cell, not the overlapping click cap.
    assert(ArtOf(tab,"HIGHLIGHT").anchor==host,"tab hover extends into adjacent cell")
    prior=tab
   end
  end
 end
 group:SetWidth(640)
 for _,value in ipairs({"main","saveddata","about"})do
  group:SelectTab(value)
  for _,tab in ipairs(group.tabs)do
   local r=tab.Text:GetTextColor()
   assert(r==(tab.value==value and accentR or .9),"tab selection color stale")
  end
 end
 group:SelectTab("saveddata")
 local tab=group.tabs[2]
 tab:SetDisabled(true);group:BuildTabs()
 -- BuildTabs uses its tablist: mark that native data disabled for this state.
 group.tablist[2].disabled=true;group:BuildTabs()
 assert(select(1,tab.Text:GetTextColor())==.5)
 group.tablist[2].disabled=nil;group:BuildTabs()
 GUI:Release(reference);Close()
end
local function VisualGrip()
 local root=Main();local sizer=root.sizer_se
 local input=sizer:GetScript("OnMouseDown")
 local output=sizer:GetScript("OnMouseUp")
 assert(sizer:GetWidth()==25 and sizer:GetHeight()==25)
 local r={sizer:GetRegions()};assert(#r==2,"grip allocated decorative regions")
 assert(r[1]:GetTexture()==EllesmereUI.RESIZE_ICON,"native grip asset still visible")
 assert(r[2]:GetAlpha()==0,"second native grip still visible")
 assert(r[1]:GetWidth()==14 and r[1]:GetHeight()==14)
 local p,relative,to,x,y=r[1]:GetPoint()
 assert(p=="BOTTOMRIGHT" and relative==sizer and to=="BOTTOMRIGHT" and x==-2 and y==2)
 local _,_,_,alpha=r[1]:GetVertexColor();assert(alpha==.65)
 local minw,minh=root.frame:GetResizeBounds()
 assert(minw==400 and minh==200,"native resize bounds changed")
 input(sizer);assert(root.frame.sizing=="BOTTOMRIGHT","native drag handler lost")
 root:SetWidth(math.max(100,minw));root:SetHeight(math.max(100,minh))
 output(sizer)
 assert(not root.frame.sizing and root.localstatus.width==400 and root.localstatus.height==200)
 root:EnableResize(false);assert(not sizer:IsShown())
 root:EnableResize(true);assert(sizer:IsShown())
 assert(input==sizer:GetScript("OnMouseDown") and output==sizer:GetScript("OnMouseUp"))
 local oldPoint={"BOTTOMRIGHT",-8,8}
 local used=root
 Close()
 assert(r[1]:GetTexture()==137057 and r[2]:GetTexture()==137057,"foreign grip art leaked")
 assert(r[1]:GetWidth()==14 and r[1]:GetHeight()==14 and r[2]:GetWidth()==8)
 assert(r[2]:GetAlpha()==1)
 local uv={r[1]:GetTexCoord()};assert(#uv==8,"native diagonal UVs not restored")
 local foreign=GUI:Create("Frame")
 assert(foreign.sizer_se:GetRegions():GetTexture()==137057)
 GUI:Release(foreign)
end
local function VisualCharacter()
 local b=assert(WSECharacterFrameButton)
 local geometry=Geometry(b)
 local click=b:GetScript("OnClick")
 local enter=b:GetScript("OnEnter")
 assert(b:GetNormalTexture():GetAlpha()==0,"character launcher still native")
 assert(SurfaceOf(b) and SurfaceOf(b).edge,"launcher matte/border absent")
 assert(select(1,b:GetFontString():GetTextColor())==accentR)
 assert(b:GetParent()==CharacterFrame and b:GetWidth()>0)
 b:SetButtonState("PUSHED");module.refresh();assert(b:GetButtonState()=="PUSHED");b:SetButtonState("NORMAL")
 enter(b);assert(GameTooltip:IsShown());b:GetScript("OnLeave")(b);assert(not GameTooltip:IsShown())
 b:Disable();assert(select(1,b:GetFontString():GetTextColor())==.5)
 b:Enable();assert(select(1,b:GetFontString():GetTextColor())==accentR)
 accentR=.21;module.refresh();assert(select(1,b:GetFontString():GetTextColor())==.21)
 accentR=.8;module.refresh()
 local count={objects,hooks};local prior=writes
 for i=1,1000 do
  CharacterFrame:Hide();CharacterFrame:Show()
  if b:GetScript("OnShow")then b:GetScript("OnShow")(b)end
 end
 assert(objects==count[1] and hooks==count[2] and writes==prior,"launcher warm reopens repaint or grow")
 SameGeometry(b,geometry)
 assert(b:GetScript("OnClick")==click and b:GetScript("OnEnter")==enter)
 click(b);assert(WowSimsExporter and WowSimsExporter:IsShown(),"launcher click broken")
 Close()
 enabled=false;module.refresh();assert(b:GetNormalTexture():GetAlpha()==1,"launcher disable restore")
 enabled=true;combat=true
 b:Hide();b:Show();assert(b:GetNormalTexture():GetAlpha()==1,"launcher combat mutation")
 combat=false
 for _,f in ipairs(MOCK.frames)do if f.events.PLAYER_REGEN_ENABLED and f.scripts.OnEvent then f.scripts.OnEvent(f,"PLAYER_REGEN_ENABLED")end end
 assert(b:GetNormalTexture():GetAlpha()==0,"launcher recovery failed")
 local parent=b:GetParent();local level=b:GetFrameLevel()
 b:SetParent(UIParent);module.refresh();assert(b:GetNormalTexture():GetAlpha()==1,"foreign launcher parent styled")
 b:SetParent(parent);b:SetFrameLevel(level);module.refresh()
 SameGeometry(b,geometry)
end
local visual=os.getenv("WSE_VISUAL_CASE")
if visual then
 if visual=="tabs"then VisualTabs()
 elseif visual=="grip"then VisualGrip()
 elseif visual=="character"then VisualCharacter()
 else error("unknown visual case")end
 CheckErrors()
 print("PASS WSE_VISUAL "..visual)
 return
end

local trace={}
local function Cycle()
 local w=Main()
 local tab=Tab("main")
 local boxes=All(tab,"MultiLineEditBox")
 assert(#boxes==1)
 if skin then
  for _,kind in ipairs({"Label","Icon"})do for _,leaf in ipairs(All(tab,kind))do
   assert(leaf.Fire==GUI.WidgetBase.Fire,"untouched leaf acquired a skin hook")
  end end
 end
 app:OpenWindow("export")
 local exported=boxes[1]:GetText()
 assert(exported:sub(1,1)=="{")
 trace.equipped=trace.equipped or exported
 local buttons=All(tab,"Button")
 buttons[2]:Fire("OnClick")
 assert(boxes[1]:GetText():sub(1,1)=="{","bag export")
 trace.bags=trace.bags or boxes[1]:GetText()
 tab:SelectTab("saveddata")
 local checks=All(tab,"CheckBox")
 assert(#checks==2)
 checks[1]:SetValue(true);checks[1]:Fire("OnValueChanged",true)
 assert(app.db.profile.autoSaveEnabled)
 checks[2]:SetValue(false);checks[2]:Fire("OnValueChanged",false)
 assert(not app.db.profile.showAutoSaveMessages)
 tab:SelectTab("about")
 local links=All(tab,"InteractiveLabel");assert(#links==3)
 links[2]:Fire("OnClick")
 assert(focus and focus:GetText()=="https://github.com/wowsims/exporter" and focus.highlighted)
 local copy=focus.obj.parent
 assert(copy.type=="Frame")
 local input=focus
 input.scripts.OnEscapePressed(input)
 assert(focus==nil and copy.frame:IsShown(),"copy Escape changed")
 copy:Hide()
 tab:SelectTab("main")
 local linksMain=All(tab,"InteractiveLabel");assert(#linksMain>=1)
 linksMain[1]:Fire("OnClick");assert(focus and focus.highlighted)
 focus.obj.parent:Hide()
 Close();Foreign()
 CheckErrors()
 wipe(MOCK.prints)
 return exported
end
local firstStart=os.clock()
Main()
local firstOpen=(os.clock()-firstStart)*1000
Close()
local initial=Cycle()
if skin then
 local page=Tab("saveddata")
 local cb=All(page,"CheckBox")[1];cb:SetValue(true)
 S.Restrip()
 local visible=false
 for _,host in ipairs({cb.frame:GetChildren()})do
  if host.eui then
   for _,region in ipairs({host:GetRegions()})do
    if region.colorTexture and region.colorTexture[1]==.8 and region:GetAlpha()==1 then visible=true end
   end
  end
 end
 assert(visible,"native EUI restrip hid checkbox mark")
 Close()
end
-- Source-constructed saved characters and native callbacks, not synthetic clicks.
Env.SavedDataManager.db.profile.savedCharacters={
 {name="Fixture",data='{"fixture":true}',dateString="fixture",timestamp=1700000000}}
local tab=Tab("saveddata")
local savedButtons=All(tab,"Button")
assert(#savedButtons>=2,"saved export/delete controls")
savedButtons[1]:Fire("OnClick")
assert(All(Main(),"MultiLineEditBox")[1]:GetText()=='{"fixture":true}')
trace.saved=All(Main(),"MultiLineEditBox")[1]:GetText()
tab=Tab("saveddata");All(tab,"Button")[2]:Fire("OnClick")
assert(#Env.SavedDataManager:GetSavedCharacters()==0)
Close()
assert(app:ExportGear({[1]={id=1001}},{})==true,"Gear Sync public export return changed")
assert(All(WowSimsExporter.obj,"MultiLineEditBox")[1]:GetText():find('"id":1001',1,true))
trace.gear_sync=All(WowSimsExporter.obj,"MultiLineEditBox")[1]:GetText()
Env.inspectUnit="target";app:CreateWindow(true,true)
trace.inspected=All(WowSimsExporter.obj,"MultiLineEditBox")[1]:GetText()
Close()
if skin then
 local root=Main();local initialBackdrop=root.frame:GetBackdrop()
 assert(initialBackdrop==nil,"root not styled")
 enabled=false;module.refresh()
 assert(root.frame:GetBackdrop()~=nil,"disable did not restore")
 Close();enabled=true
 combat=true;Main()
 assert(WowSimsExporter:GetBackdrop()~=nil,"combat mutation")
 combat=false
 for _,f in ipairs(MOCK.frames)do if f.events.PLAYER_REGEN_ENABLED and f.scripts.OnEvent then f.scripts.OnEvent(f,"PLAYER_REGEN_ENABLED")end end
 assert(WowSimsExporter:GetBackdrop()==nil,"combat recovery")
 Close()
 combat=true
 local combatTab=Tab("about")
 All(combatTab,"InteractiveLabel")[1]:Fire("OnClick")
 local combatCopy=focus.obj.parent
 assert(combatCopy.frame:GetBackdrop()~=nil)
 combat=false
 for _,f in ipairs(MOCK.frames)do if f.events.PLAYER_REGEN_ENABLED and f.scripts.OnEvent then f.scripts.OnEvent(f,"PLAYER_REGEN_ENABLED")end end
 assert(combatCopy.frame:GetBackdrop()==nil,"copy combat recovery")
 combatCopy:Hide();Close()
 local appRoot=Main();local checkTab=Tab("saveddata")
 local check=All(checkTab,"CheckBox")[1]
 check.frame:SetParent(UIParent)
 check:SetValue(true) -- owner transfer must restore instead of paint.
 assert(check.checkbg:GetAlpha()==1)
 Close()
 -- Foreign AceConfig feed never registers or repaints its widgets.
 local panel=GUI:Create("BlizOptionsGroup");local btn=GUI:Create("Button")
 panel:AddChild(btn)
 local before=writes
 libs["AceConfigDialog-3.0"]:FeedGroup("Foreign",{},panel,panel,{})
 assert(writes==before)
 libs["AceConfigDialog-3.0"]:FeedGroup("WowSimsExporter",{},panel,panel,{})
 assert(btn.frame:GetNormalTexture():GetAlpha()==0)
 GUI:Release(panel)
 Foreign(true)
 -- The named global survives native release. A foreign Frame/TabGroup must
 -- never be rediscovered by a theme refresh, even with matching structure.
 local foreign=GUI:Create("Frame");local foreignTabs=GUI:Create("TabGroup")
 foreign:AddChild(foreignTabs);WowSimsExporter=foreign.frame
 for _,fn in ipairs(looks)do fn()end
 assert(foreign.frame:GetBackdrop()~=nil,"stale global captured foreign owner")
 GUI:Release(foreign)
end
-- Optional About action opens a foreign addon; only the exporter button is owned.
local gearCalls,gearFrame=0
WowSimsGearSync={Open=function()gearCalls=gearCalls+1;gearFrame=GUI:Create("Frame");return "gear-native"end}
local about=Tab("about")
local gearButtons=All(about,"Button");assert(#gearButtons==1)
gearButtons[1]:Fire("OnClick")
assert(gearCalls==1 and gearFrame.frame:GetBackdrop()~=nil,"separate Gear Sync UI changed")
GUI:Release(gearFrame);WowSimsGearSync=nil
about=Tab("about");assert(#All(about,"Button")==0);Close()
-- Exercise the exact option get/set closures from WowSimsExporter.lua.
local panel=GUI:Create("BlizOptionsGroup")
for key,option in pairs(optionTables.WowSimsExporter.args)do
 if option.type=="toggle"then
  local cb=GUI:Create("CheckBox");cb:SetLabel(option.name)
  cb:SetValue(option.get({}));cb:SetCallback("OnValueChanged",function(_,_,v)option.set({},v)end)
  panel:AddChild(cb)
  local old=option.get({})
  cb:SetValue(not old);cb:Fire("OnValueChanged",not old)
  assert(option.get({})==not old,"option callback lost "..key)
  option.set({},old)
 end
end
libs["AceConfigDialog-3.0"]:FeedGroup("WowSimsExporter",{},panel,panel,{})
GUI:Release(panel);Close()
if skin then
 local page=Tab("saveddata")
 local cb=All(page,"CheckBox")[1];cb:SetValue(true)
 local nativeTab=WowSimsExporter.obj.children[1].tabs[2]
 nativeTab:SetDisabled(true);nativeTab:SetDisabled(false)
 assert(type(nativeTab.text)=="string","native disabled-tab alias case not reproduced")
 accentR=.2;for _,fn in ipairs(looks)do fn()end
 assert(select(1,WowSimsExporter.obj.titletext:GetTextColor())==.2,"header accent stale")
 assert(select(1,WowSimsExporter.obj.children[1].tabs[2].Text:GetTextColor())==.2,"tab accent stale")
 local mark=false
 for _,host in ipairs({cb.frame:GetChildren()})do
  if host.eui then for _,r in ipairs({host:GetRegions()})do
   if r.colorTexture and r.colorTexture[1]==.2 then mark=true end
  end end
 end
 assert(mark,"checkbox accent stale")
 accentR=.8;for _,fn in ipairs(looks)do fn()end
 Close()
end
-- Match native widget-type warmup even for candidate-only ownership assertions.
local opts=GUI:Create("BlizOptionsGroup");local action=GUI:Create("Button")
opts:AddChild(action);GUI:Release(opts)
local savedBefore=app.db.profile.savedCharacters
local function LargeList()
 app.db.profile.savedCharacters={}
 for i=1,20 do Env.SavedDataManager:SaveCharacterData('{"fixture":'..i..'}',"Character-"..i,true)end
end
LargeList();Tab("saveddata");Close()
app.db.profile.savedCharacters=savedBefore
for i=1,20 do Cycle()end
UISpecialFrames={"WowSimsExporter"} -- Exclude upstream duplicate escape-history growth.
wipe(MOCK.prints)
collectgarbage("collect")
local warm={objects=objects,textures=textures,fonts=fonts,hooks=hooks,kb=collectgarbage("count")}
local function Bench(fn,n)
 collectgarbage("collect");collectgarbage("stop")
 local heap=collectgarbage("count")
 local t=os.clock();for i=1,n do fn()end
 local ms=(os.clock()-t)*1000
 local churn=collectgarbage("count")-heap
 collectgarbage("restart");collectgarbage("collect")
 return {ms=ms,churn_kb=churn}
end
local measures={}
measures.character=Bench(function()
 CharacterFrame:Hide();CharacterFrame:Show()
 local show=WSECharacterFrameButton:GetScript("OnShow");if show then show(WSECharacterFrameButton)end
end,iterations)
measures.reopen=Bench(function()Main();Close()end,iterations)
Main()
measures.export=Bench(function()app:OpenWindow("export");wipe(MOCK.prints)end,iterations)
local tabs=Main().children[1]
measures.tabs=Bench(function()tabs:SelectTab("saveddata");tabs:SelectTab("main")end,iterations)
local saved=app.db.profile.savedCharacters
LargeList()
measures.saved20=Bench(function()tabs:SelectTab("saveddata")end,iterations)
measures.theme_saved20=Bench(function()for _,fn in ipairs(looks)do fn()end end,iterations)
app.db.profile.savedCharacters=saved
tabs:SelectTab("main")
measures.theme=Bench(function()for _,fn in ipairs(looks)do fn()end end,iterations)
Close()
measures.closed_theme=Bench(function()for _,fn in ipairs(looks)do fn()end end,iterations)
local start=os.clock()
for i=1,iterations do Cycle()end
local elapsed=(os.clock()-start)*1000
local nativeHistory=#UISpecialFrames
UISpecialFrames={"WowSimsExporter"}
wipe(MOCK.prints)
collectgarbage("collect")
collectgarbage("collect");collectgarbage("collect")
local final={objects=objects,textures=textures,fonts=fonts,hooks=hooks,kb=collectgarbage("count")}
for i=1,iterations do Cycle()end
UISpecialFrames={"WowSimsExporter"};wipe(MOCK.prints)
collectgarbage("collect");collectgarbage("collect");collectgarbage("collect")
local steady=collectgarbage("count")
assert(steady-final.kb<2,"retained memory did not settle: "..(steady-final.kb))
assert(objects==final.objects and textures==final.textures and fonts==final.fonts and hooks==final.hooks,"extended resource growth")
assert(final.objects==warm.objects and final.textures==warm.textures and final.fonts==warm.fonts and final.hooks==warm.hooks,"resource growth after warmup")
-- UISpecialFrames grows in unmodified upstream on reopen; exclude that native
-- string-array growth from adapter leak claims and expose the count.
local report={skin=skin,iterations=iterations,elapsed_ms=elapsed,first_open_ms=firstOpen,measures=measures,warm=warm,final=final,steady_kb=steady,native_special_frames=nativeHistory}
print("WSE_RESULT "..MOCK.Serialize(report))
local output=assert(io.open(source.."/result-"..mode..".json","w"));output:write(Env.JSONEncode(report));output:close()
local exp=assert(io.open(source.."/export-"..mode..".txt","w"));exp:write(Env.JSONEncode(trace));exp:close()
CheckErrors()
print("PASS real AceGUI pooling + actual exporter UI, native exports/copy/save/delete, foreign reuse and 1000 mixed cycles")
