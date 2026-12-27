-- Source-backed UI contracts; real target constructors, isolated native APIs.
local savedGlobals={};for k,v in pairs(_G)do savedGlobals[k]=v end
local source=assert(os.getenv("LFGHISB_SOURCE"),"dedicated source runner required")
local skin=os.getenv("LFGHISB_NATIVE")~="1"
local MOCK={frames={}}
local unpack=table.unpack
_G.unpack=table.unpack
wipe=function(t)for k in pairs(t)do t[k]=nil end;return t end
table.wipe=wipe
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
function methods:GetFrameLevel()return self.frameLevel or 1 end
function methods:SetFrameLevel(v)
 local delta=v-self:GetFrameLevel();self.frameLevel=v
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
function methods:SetFont(p,h,flags)self.fontPath=p;self.fontHeight=h;self.fontFlags=flags end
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
 self.scriptHooks=self.scriptHooks or{};self.scriptHooks[event]=self.scriptHooks[event]or{}
 table.insert(self.scriptHooks[event],fn)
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
 local o=setmetatable({kind=kind,name=name,children={},regions={},points={},scripts={},events={},shown=true,frameLevel=1},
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

function methods:CopyFontObject(f)self.fontobject=f end
function methods:GetFontHeight()return self.fontHeight or 12 end
function methods:SetFontHeight(h)self.fontHeight=h end
function methods:GetFont()return self.fontPath or "native",self.fontHeight or 12,self.fontFlags or "" end
function methods:GetUnboundedStringWidth()return self:GetTextWidth()end
function methods:GetWrappedWidth()return self:GetWidth()end
function methods:GetStringHeight()return 12 end
function methods:GetSize()return self:GetWidth(),self:GetHeight()end
function methods:SetScale(v)self.scale=v end
function methods:GetScale()return self.scale or 1 end
function methods:SetChecked(v)self.checked=v end
function methods:GetChecked()return self.checked or false end
function methods:GetNormalFontObject()return GameFontNormal end
function methods:SetDrawLayer(v)self.layer=v end
function methods:GetDrawLayer()return self.layer or "ARTWORK",0 end
function methods:SetGradient(...)self.gradient={...}end
function methods:GetTextInsets()return 0,0,0,0 end
function methods:GetSpacing()return 0 end
function methods:UpdateScrollChildRect()end
function methods:IsMultiLine()return self.multiline or false end
function methods:IsNumeric()return false end
function methods:SetMultiLine(v)self.multiline=v end
function methods:GetThumbTexture()return self.thumb end
function methods:SetThumbTexture(t)self.thumb=t end
function methods:CreateLine(n,l)return self:CreateTexture(n,l)end
function methods:CreateMaskTexture(n,l)return self:CreateTexture(n,l)end
function methods:GetEffectiveAlpha()return self:GetAlpha()end
CreateFont=function(n)return Object("Font",n)end
for _,n in ipairs({"GameFontNormal","GameFontHighlight","GameFontNormalLarge","GameFontNormalSmall","GameFontHighlightSmall","GameFontDisableSmall","ChatFontNormal","GameFontHighlightLarge","GameFontNormalHuge"})do _G[n]=CreateFont(n)end
CreateColor=function(r,g,b,a)
 return {r=r,g=g,b=b,a=a or 1,GetRGB=function(s)return s.r,s.g,s.b end,GetRGBA=function(s)return s.r,s.g,s.b,s.a end,GenerateHexColor=function()return "ffffffff"end,GenerateHexColorMarkup=function()return "|cffffffff"end,WrapTextInColorCode=function(_,s)return s end}
end
WHITE_FONT_COLOR=CreateColor(1,1,1);NORMAL_FONT_COLOR=CreateColor(1,.82,0);HIGHLIGHT_FONT_COLOR=WHITE_FONT_COLOR
RAID_CLASS_COLORS=setmetatable({},{__index=function(t,k)local c=CreateColor(.2,.8,.4);t[k]=c;return c end})
C_ClassColor={GetClassColor=function()return CreateColor(.2,.8,.4)end}
GetLocale=function()return "enUS"end
GetAvailableLocales=function()return "enUS","deDE","frFR"end
GetCVar=function()return "0"end;GetCVarBool=function()return false end;SetCVar=function()end
GetTime=function()return 100 end
GetCurrentRegion=function()return 1 end
UnitName=function()return "Fixture"end;UnitClass=function()return "Warrior","WARRIOR"end
UnitLevel=function()return 60 end;UnitSex=function()return 2 end;GetNumGroupMembers=function()return 0 end
UnitFactionGroup=function()return "Horde"end
GetClassInfo=function(i)return "Warrior","WARRIOR",i end
C_LFGList={GetAvailableLanguageSearchFilter=function()return {}end,GetLanguageSearchFilter=function()return {}end,
 GetPlaystyleString=function(v)return tostring(v)end,GetActivityInfoTable=function()return {fullName="Fixture dungeon",shortName="Fixture",categoryID=2,maxNumPlayers=5}end,
 GetActiveEntryInfo=function()end,HasActiveEntryInfo=function()return false end}
C_SpecializationInfo={GetAllClassIDs=function()return {}end}
C_Texture={GetAtlasInfo=function()return {width=16,height=16,leftTexCoord=0,rightTexCoord=1,topTexCoord=0,bottomTexCoord=1}end}
C_Timer={After=function()end,NewTimer=function()return {Cancel=function()end}end,NewTicker=function()return {Cancel=function()end}end}
PixelUtil={GetNearestPixelSize=function(v,scale,minimum)return math.max(v,minimum or 0)end,GetPixelToUIUnitFactor=function()return 1 end,SetPoint=function(f,...)f:SetPoint(...)end}
SlashCmdList={};UISpecialFrames={};StaticPopupDialogs={}
SOUNDKIT={IG_MAINMENU_OPTION_CHECKBOX_ON=1}
EventRegistry={callbacks={}}
function EventRegistry:RegisterCallback(key,fn,owner)self.callbacks[key]=self.callbacks[key]or{};self.callbacks[key][owner]=fn end
function EventRegistry:TriggerEvent(key,...)for owner,fn in pairs(self.callbacks[key]or{})do fn(owner,...)end end
WOW_PROJECT_CAMELOT=14;WOW_PROJECT_ID=14
function methods:SetupMenu(fn)self.generator=fn end
function methods:RegisterMenu(d)self.description=d end
local Description={}
Description.__index=Description
function Description:CreateRadio(label,predicate,action,data)
 local e=setmetatable({label=label,predicate=predicate,action=action,data=data,children={}},Description)
 self.children[#self.children+1]=e;return e
end
Description.CreateCheckbox=Description.CreateRadio
function Description:CreateButton(label,action,data)return self:CreateRadio(label,nil,action,data)end
function Description:CreateTitle(label)return self:CreateRadio(label)end
function Description:CreateDivider()return self:CreateRadio("")end
function Description:CreateSpacer()return self:CreateRadio("")end
function Description:SetEnabled(v)self.enabled=v end
function Description:IsEnabled()return self.enabled~=false end
function Description:IsSelected()return self.predicate and self.predicate(self.data)or false end
for _,k in ipairs({"AddInitializer","AddResetter","SetData","SetTag","SetTooltip","SetResponse","SetScrollMode","SetRadio","SetSelectionIgnored","SetFontObject","SetOnEnter","SetOnLeave"})do
 Description[k]=function()end
end
function methods:GenerateMenu()
 local d=setmetatable({children={}},Description)
 if self.generator then self.generator(self,d)end
 self:RegisterMenu(d);return d
end
function methods:GetMenuDescription()return self.description end
function methods:OverrideText(t)self.Text:SetText(t)end
function methods:SetDefaultText(t)self.Text:SetText(t)end
function methods:SetSelectionText(t)self.Text:SetText(t)end
function methods:SetSelectionTranslator(fn)self.translator=fn end
function methods:SetSelectionPredicate(fn)self.selectionPredicate=fn end
-- Native DropdownButton capability methods exist only on that control class.
local originalNew=CreateFrame
CreateFrame=function(kind,name,parent,template)
 local f=originalNew(kind,name,parent,template)
 if kind=="DropdownButton"then
  f.Text=f:CreateFontString();f.Background=f:CreateTexture(nil,"BACKGROUND");f.Background:SetAtlas("common-dropdown-copper")
  f.Arrow=f:CreateTexture(nil,"ARTWORK");f.Arrow:SetAtlas("common-dropdown-arrow")
 else
  f.SetupMenu=false;f.GetMenuDescription=false
 end
 if template=="UICheckButtonTemplate"then f:SetNormalTexture("native-check");f:SetCheckedTexture("native-mark")end
 return f
end
local function Load(name)return assert(loadfile(source.."/"..name))("LFG - How It Should Be")end
Load("Filters.lua");Load("Locale.lua");Load("Theme.lua");Load("Options.lua")
local app=LFGEnhanced
app.Theme:Initialize(os.getenv("LFGHISB_THEME")or"original")
app.GetTutorialContext=function()return {}end
Load("Gamepad.lua")
Load("Appearance.lua")
Load("RosterWho.lua");Load("Details.lua")
Load("RaidCompData.lua");Load("RaidCompPlan.lua");Load("RaidCompTooltip.lua");Load("RaidComp.lua");Load("Listings.lua")
function app.CreateRoleBadge(parent,size,classRoleLayout)return app.Appearance:CreateRoleBadge(parent,size,true,classRoleLayout)end
local looks={}
local module
local ns={IsEnabled=function(m)return enabled end}
ns.RegisterModule=function(id,label,available,install)module={id=id,available=available,install=install}end
assert(loadfile("EUIAddonSkins/Widgets.lua"))("EUIAddonSkins",ns)
local accent=.8
local S={GetAccentColor=function()return accent,.3,.2,1 end,OnLooksChanged=function(fn)looks[#looks+1]=fn end,
 Panel=function(f,opts)f.eui=true;f.testOptions=opts;f.testFill=f:CreateTexture(nil,"BACKGROUND");f.testFill:SetColorTexture(.06,.06,.06,1)end,
 EditBox=function(f)f.eui=true;f.testFill=f:CreateTexture(nil,"BACKGROUND");f.testFill:SetColorTexture(.03,.03,.03,1)end,
 Checkbox=function(f)
  f.euiCheck=true
  local border=CreateFrame("Frame",nil,f);border.euiDecoration=true
  border:SetBackdrop({bgFile="",edgeFile="edge"})
  border:CreateTexture(nil,"BACKGROUND"):SetTexture("edge")
 end}
local menuPrepared,menuBound=0,0
if os.getenv("LFGHISB_EUI_PRIMITIVES")then
 local public=assert(loadfile(os.getenv("LFGHISB_EUI_PRIMITIVES")))()
 for _,name in ipairs({"Panel","EditBox","Checkbox"})do
  S[name]=function(f,opts)f.eui=true;public[name](f,opts)end
 end
end
ns.PreparePopupDescription=function(_,_,owner,desc)menuPrepared=menuPrepared+1 end
ns.BindPopupList=function(_,_,owner,list)menuBound=menuBound+1 end
if skin then
 assert(loadfile("EUIAddonSkins/Skins/LFGHowItShouldBe.lua"))("EUIAddonSkins",ns)
 assert(module.available())
 if os.getenv("LFGHISB_LATE")=="1"then
  app.Options:Show("features");app.RaidComp:Build();app.RaidComp:Show()
 end
 local t=os.clock();module.install(S,module)
 print(string.format("METRIC activation_1 %.6f 0 0",(os.clock()-t)*1000))
end
local firstOpen=os.clock()
app.Options:Show("features")
print(string.format("METRIC first_options_1 %.6f 0 0",(os.clock()-firstOpen)*1000))
assert(LFGEnhancedOptionsFrame and LFGEnhancedOptionsFrame:IsShown())
if skin then assert(module and module.refresh)end
assert(#errors==0,table.concat(errors,"\n"))
print("PASS actual Options constructor")
if skin then module.refresh()end
app.RaidComp:Build();app.RaidComp:Show()
assert(app.RaidComp.frame and app.RaidComp.frame:IsShown())
if skin then module.refresh()end
print("PASS actual Raid Composition constructor")


local function Label(parent,text,font)local t=parent:CreateFontString(nil,"ARTWORK",font);t:SetText(text or "");return t end
LFGParentFrame=CreateFrame("Frame","LFGParentFrame",UIParent)
LFGBrowseFrame=CreateFrame("Frame","LFGBrowseFrame",LFGParentFrame)
LFGListingFrame=CreateFrame("Frame","LFGListingFrame",LFGParentFrame)
LFGWhoListFrame=CreateFrame("Frame","LFGWhoListFrame",LFGParentFrame)
local panel=CreateFrame("Frame",nil,LFGBrowseFrame);panel:SetFrameLevel(12)
local body=CreateFrame("Frame",nil,panel)
local function Pane(title)
 return app.CreateListingPane(body,{title=title,label=Label,classColor=function()return .2,.8,.4 end,
  createSortButtons=function(parent)local t={};for _,k in ipairs({"level","role","activity","memberCount"})do local b=CreateFrame("Button",nil,parent);b.label=Label(b,k);t[k]=b end;return t end,
  actionsAvailable=function()return false end,onSelect=function()return "selected" end,roles={{key="TANK",icon="tank"},{key="HEALER",icon="heal"},{key="DAMAGER",icon="dps"}}})
end
panel.groups=Pane("Groups");panel.players=Pane("Players")
app.GetTutorialContext=function()return {panel=panel}end
if skin then module.refresh()end
assert(#errors==0,table.concat(errors,"\n"))
print("PASS actual listing pane constructors")

local entries={}
for i=1,20 do entries[i]={id=i,name="Player "..i,level=60,class="WARRIOR",activity="Dungeon",roles={TANK=true}}end
panel.groups:SetListings(entries,true);panel.players:SetListings(entries,true)
assert(#errors==0,table.concat(errors,"\n"))
print("PASS real list population and native role artwork")

app.WhisperInbox={GetMessages=function()return {}end,GetRecipient=function()return "Fixture"end,ConversationID=function(_,name)return name end}
panel.details=app.CreateListingDetails(panel,{width=328,label=Label,classColor=function()return .2,.8,.4 end,memberDetails=app.GroupRosterMemberDetails,onClose=function()end,tooltip=GameTooltip})
if skin then module.refresh()end
assert(#errors==0,table.concat(errors,"\n"))
print("PASS real conversation/detail constructor")

app.Gamepad:ShowSettings()
assert(LFGHowItShouldBeControllerSettings:IsShown())
assert(#errors==0,table.concat(errors,"\n"))
print("PASS real controller settings constructor")

-- Native hosts, semantic rows and assignment canvases never become skin roots.
local function descendants(f,fn)
 fn(f);for _,c in ipairs({f:GetChildren()})do descendants(c,fn)end
end
local function host(f)
 for _,c in ipairs({f:GetChildren()})do if c.eui then return c end end
end
if skin then
 assert(host(panel),"owned panel has matte surface")
 assert(not host(LFGParentFrame)and not host(LFGBrowseFrame)and not host(LFGWhoListFrame),"native hosts untouched")
 for _,slot in ipairs(app.RaidComp.slots or{})do assert(not host(slot),"raid assignment canvas preserved")end
end
local rowCount=0
descendants(panel.groups,function(f)
 if type(f.ActivateListing)=="function"and type(f.OpenContextMenu)=="function"then
  rowCount=rowCount+1;assert(not host(f),"semantic listing row remains native")
 end
end)
assert(rowCount>0,"real listing row constructors exercised")
panel.groups:SetListings({},true)
panel.groups:SetListings({entries[1]},true)
panel.groups:SetListings(entries,true)
local dropdowns={}
descendants(LFGEnhancedOptionsFrame,function(f)if f.generator then dropdowns[#dropdowns+1]=f end end)
assert(#dropdowns>=4,"real options dropdown coverage")
local selectedTotal=0
for _,f in ipairs(dropdowns)do
 local w,h=f:GetSize();local d=f:GenerateMenu()
 assert(#d.children>0,"native generator creates menu entries")
 local function selected(d)
  for _,e in ipairs(d.children)do
   if e.predicate then assert(type(e:IsSelected())=="boolean");if e:IsSelected()then selectedTotal=selectedTotal+1 end end
   selected(e)
  end
 end
 selected(d)
 assert(f:GetWidth()==w and f:GetHeight()==h,"field geometry unchanged")
 if skin then assert(f.Background:GetAlpha()==0 and f.Arrow:GetAlpha()==0,"owned native field chrome suppressed")end
end
assert(selectedTotal>0,"real native selected predicates exercised")
if skin then
 assert(menuPrepared>=#dropdowns,"owned descriptions prepared synchronously")
 local foreign=CreateFrame("DropdownButton",nil,UIParent)
 LFGForeverFrame=CreateFrame("Frame","LFGForeverFrame",UIParent)
 foreign:SetParent(LFGForeverFrame)
 local list={GetOwnerRegion=function()return foreign end}
 local n=menuBound;EventRegistry:TriggerEvent("MenuProxy.OnShow",list)
 assert(menuBound==n and foreign.Background:GetAlpha()==1,"foreign menu untouched")
 list.GetOwnerRegion=function()return dropdowns[1]end
 EventRegistry:TriggerEvent("MenuProxy.OnShow",list);assert(menuBound==n+1)
end
print("PASS native predicates, owned menus, geometry and foreign isolation")

-- Exact sibling boundary from Browse.lua; a merely adjacent frame is not owned.
local header=CreateFrame("Frame",nil,LFGBrowseFrame)
header:SetPoint("TOPLEFT",LFGBrowseFrame,"TOPLEFT",4,-21)
header:SetPoint("BOTTOMRIGHT",panel,"TOPRIGHT",0,0)
local headerArt=header:CreateTexture(nil,"OVERLAY");headerArt:SetTexture("bronze")
local foreignSibling=CreateFrame("Frame",nil,LFGBrowseFrame)
foreignSibling:SetBackdrop({bgFile="foreign"});local foreignBG=foreignSibling:GetBackdrop()
if skin then
 module.refresh()
 assert(headerArt:GetAlpha()==0 and host(header),"source-verified owned header")
 assert(foreignSibling:GetBackdrop()==foreignBG and not host(foreignSibling),"unknown host sibling untouched")
 local late=CreateFrame("Button",nil,panel,"UIPanelButtonTemplate")
 late.label:SetText("Late owned control")
 local click=function()return "native",nil,7 end;late:SetScript("OnClick",click)
 app.Gamepad:RegisterControl(late,"Late")
 assert(host(late)and late:GetScript("OnClick")==click)
 local a,b,c=late:GetScript("OnClick")();assert(a=="native"and b==nil and c==7)
 local nativeChild=CreateFrame("Button",nil,LFGListingFrame,"UIPanelButtonTemplate")
 app.Gamepad:RegisterControl(nativeChild,"Native")
 assert(not host(nativeChild))
 local protected=CreateFrame("Button",nil,panel,"UIPanelButtonTemplate");protected.protected=true
 app.Gamepad:RegisterControl(protected,"Protected");assert(not host(protected))
 combat=true
 local deferred=CreateFrame("Button",nil,panel,"UIPanelButtonTemplate")
 app.Gamepad:RegisterControl(deferred,"Deferred");assert(not host(deferred))
 combat=false
 for _,f in ipairs(MOCK.frames)do if f.events.PLAYER_REGEN_ENABLED and f.scripts.OnEvent then f.scripts.OnEvent(f,"PLAYER_REGEN_ENABLED")end end
 assert(host(deferred),"combat recovery styles owned nonprotected child")
 panel.details:SetParent(UIParent);module.refresh();assert(host(panel.details))
 local n=objects;enabled=false;module.refresh()
 assert(not host(panel):IsShown()and headerArt:GetAlpha()==1,"disable restores tracked chrome")
 enabled=true;module.refresh()
 assert(host(panel):IsShown()and headerArt:GetAlpha()==0 and objects==n,"reenable reuses cosmetics")
end
assert(#errors==0,table.concat(errors,"\n"))
print("PASS completed/lazy ownership, native callbacks, combat and disable/re-enable")

-- Actual target methods plus production adapter; hosted CPU, never live FPS.
local function metric(name,count,fn)
 collectgarbage("collect");local mem=collectgarbage("count")
 collectgarbage("stop")
 local t=os.clock();for i=1,count do fn(i)end;local elapsed=(os.clock()-t)*1000
 local churn=collectgarbage("count")-mem;collectgarbage("restart");collectgarbage("collect")
 print(string.format("METRIC %s %.6f %.3f %.3f",name,elapsed,churn,collectgarbage("count")-mem))
end
metric("options_open_1000",1000,function()app.Options:Show("features")end)
metric("raid_open_1000",1000,function()app.RaidComp:Show()end)
metric("dropdown_open_1000",1000,function(i)dropdowns[(i-1)%#dropdowns+1]:GenerateMenu()end)
metric("list_refresh_1000",1000,function()panel.groups:SetListings(entries,true)end)
metric("theme_100",100,function(i)
 accent=(i%2==0)and .8 or .4
 if skin then for _,fn in ipairs(looks)do fn()end end
end)
local function mixed(i)
 app.Options:Show(i%2==0 and "features"or"appearance")
 app.RaidComp:Show()
 panel.groups:SetListings(entries,true)
 dropdowns[(i-1)%#dropdowns+1]:GenerateMenu()
end
for i=1,20 do mixed(i)end
collectgarbage("collect")
local warm={objects,textures,fonts,hooks,collectgarbage("count")}
metric("mixed_1000",1000,mixed)
collectgarbage("collect")
assert(objects==warm[1]and textures==warm[2]and fonts==warm[3]and hooks==warm[4],"no objects or hooks grow after warmup")
assert(collectgarbage("count")-warm[5]<32,"settled memory remains bounded")
if skin then
 local r,w=reads,writes
 local list=assert(LFGEnhancedOptionsFrame.scriptHooks.OnShow)
 local callback=list[#list]
 for i=1,1000 do callback(LFGEnhancedOptionsFrame)end
 assert(reads==r and writes==w,"warm OnShow performs no tree traversal or cosmetic writes")
end
assert(#errors==0,table.concat(errors,"\n"))
print(string.format("RESOURCES %d %d %d %d %.3f",objects,textures,fonts,hooks,collectgarbage("count")-warm[5]))
print("PASS actual source lifecycle stress and bounded resource usage")
if skin then
 for _,f in ipairs(MOCK.frames)do
  if f.euiDecoration then assert(not host(f),"public primitive decoration never becomes a content panel")end
 end
end
