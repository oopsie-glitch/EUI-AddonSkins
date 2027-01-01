-- Source-backed UI contracts; real target constructors, isolated native APIs.
local savedGlobals={};for k,v in pairs(_G)do savedGlobals[k]=v end
local source=assert(os.getenv("LFGHISB_SOURCE"),"dedicated source runner required")
local skin=os.getenv("LFGHISB_NATIVE")~="1"
local harmonyCase=os.getenv("LFGHISB_HARMONY_CASE")
local precisionMode=os.getenv("LFGHISB_PRECISION")
local precise=precisionMode~=nil
local preciseSize=precise and precisionMode~="header"
local lateCreation=os.getenv("LFGHISB_CREATION_LATE")=="1"
local alphaRefusal=os.getenv("LFGHISB_ALPHA_REFUSAL")=="1"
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
SetClampedTextureRotation=function()end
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
function methods:GetNumChildren()return #self.children end
function methods:GetNumRegions()return #self.regions end
function methods:GetChildren()reads=reads+1;return table.unpack(self.children or{})end
function methods:GetRegions()reads=reads+1;return table.unpack(self.regions or{})end
function methods:SetPoint(...)
 local point=select(1,...)
 for i,p in ipairs(self.points)do if p[1]==point then self.points[i]={...};Changed();return end end
 self.points[#self.points+1]={...};Changed()
end
function methods:GetPoint(i)
 local p=self.points[i or 1]or{}
 local a,r,b,x,y=table.unpack(p)
 if type(r)=="number"then a,r,b,x,y=p[1],self.parent,p[1],p[2],p[3]
 elseif type(b)=="number"then a,r,b,x,y=p[1],p[2],p[1],p[3],p[4]end
 if precise then
  if precisionMode=="all"then
   if type(x)=="number"and x~=0 then x=x+0.000002 end
   if type(y)=="number"and y~=0 then y=y-0.000002 end
  elseif self.kind=="Frame"and self.parent==LFGBrowseFrame and a=="TOPLEFT"and x==4 and y==-21 and precisionMode~="refresh"then y=-21.000001907 end
 end
 return a,r,b,x,y
end
function methods:GetNumPoints()return #self.points end
function methods:ClearAllPoints()self.points={};Changed()end
function methods:SetAllPoints(f)
 self.anchor=f or self.parent
 self.points={{"TOPLEFT",self.anchor,"TOPLEFT",0,0},{"BOTTOMRIGHT",self.anchor,"BOTTOMRIGHT",0,0}}
 Changed()
end
function methods:SetSize(w,h)self.w,self.h=w,h;Changed()end
function methods:SetWidth(w)self.w=w;Changed()end
function methods:SetHeight(h)self.h=h;Changed()end
function methods:GetWidth()local v=self.w or 120;return preciseSize and self.kind=="Texture"and self.layer=="ARTWORK"and self.sublevel==5 and v==16 and 15.999987602 or v end
function methods:GetHeight()local v=self.h or 24;return preciseSize and self.kind=="Texture"and self.layer=="ARTWORK"and self.sublevel==5 and v==16 and 15.999916077 or v end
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
function methods:SetDesaturated(v)self.desaturated=v;Changed()end
function methods:IsDesaturated()return self.desaturated==true end
function methods:SetColorTexture(...)self.colorTexture={...};self.texture=nil;self.atlas=nil;Changed()end
function methods:SetTexture(v)self.texture=v;Changed()end
function methods:GetTexture()return self.texture end
function methods:SetAtlas(v)
 self.atlas=v;self.texture=nil;self.colorTexture=nil
 local info=C_Texture and C_Texture.GetAtlasInfo(v)
 self.coords=info and info.coords or {info and info.leftTexCoord or 0,info and info.rightTexCoord or 1,info and info.topTexCoord or 0,info and info.bottomTexCoord or 1}
 Changed()
end
function methods:GetAtlas()return self.atlas end
function methods:SetTexCoord(...)self.coords={...};Changed()end
function methods:GetTexCoord()return table.unpack(self.coords or{0,1,0,1})end
function methods:SetAlpha(v)
 -- Replay the observed live contract, without claiming its C-engine cause:
 -- a qualified source gradient can read back alpha 1 after SetAlpha(0).
 if not (alphaRefusal and (self.gradient or self.alphaWriteRefused) and v==0)then self.alpha=v end
 Changed()
end
function methods:GetAlpha()return self.alpha or 1 end
local function suppressed(t)return t:GetAlpha()==0 or not t:IsShown()end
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
function methods:CreateTexture(name,layer,template,sublevel)
 local o=Object("Texture",name);o.parent=self;o.layer=layer;o.sublevel=sublevel;o.alpha=1;self.regions[#self.regions+1]=o;textures=textures+1;return o
end
function methods:CreateFontString(name,layer,font)
 local o=Object("FontString",name);o.parent=self;o.layer=layer;o.fontobject=font;self.regions[#self.regions+1]=o;fonts=fonts+1;return o
end
function methods:CreateAnimationGroup()return Object("AnimationGroup")end
function methods:CreateAnimation(kind)return Object(kind)end
function methods:Play()self.playing=true end
function methods:Stop()self.playing=false end
function methods:IsPlaying()return self.playing==true end
for _,kind in ipairs({"Normal","Pushed","Disabled","Highlight","Checked","DisabledChecked"})do
 methods["Set"..kind.."Texture"]=function(self,v)if not self[kind]then self[kind]=self:CreateTexture()end;self[kind]:SetTexture(v)end
 methods["Get"..kind.."Texture"]=function(self)return self[kind]end
end
function methods:GetThumbTexture()return self.thumb end
local uid=0
New=function(kind,name,parent,template)
 uid=uid+1
 local f=Object(kind,name,parent)
 if template=="GlowBoxTemplate"then
  f.BG=f:CreateTexture(nil,"BACKGROUND")
  for _,p in ipairs({"TopLeft","TopRight","BottomLeft","BottomRight","Top","Bottom","Left","Right"})do
   f["Glow"..p]=f:CreateTexture(nil,"OVERLAY");f["Shadow"..p]=f:CreateTexture(nil,"BACKGROUND")
  end
 elseif template=="GlowBoxArrowTemplate"then
  f.Arrow=f:CreateTexture(nil,"ARTWORK");f.Glow=f:CreateTexture(nil,"ARTWORK")
 end
 if template=="UIPanelButtonTemplate"then
  f.label=f:CreateFontString()
  for _,k in ipairs({"Normal","Pushed","Disabled","Highlight"})do f["Set"..k.."Texture"](f,"native"..k)end
 elseif template=="UICheckButtonTemplate" then
  f:SetSize(24,24)
  for _,kind in ipairs({"Normal","Pushed","Highlight","Checked","DisabledChecked"})do
   f["Set"..kind.."Texture"](f,"Interface\\Buttons\\UI-CheckBox-"..(kind=="Checked"and"Check"or kind))
   f["Get"..kind.."Texture"](f):SetAllPoints(f)
  end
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
function methods:GetDrawLayer()return self.layer or "ARTWORK",self.sublevel or 0 end
function methods:DisableDrawLayer(layer)self.disabledLayers=self.disabledLayers or{};self.disabledLayers[layer]=true end
function methods:SetGradient(...)self.gradient={...}end
function methods:GetTextInsets()return 0,0,0,0 end
function methods:GetSpacing()return 0 end
function methods:UpdateScrollChildRect()end
function methods:DesaturateHierarchy(value)self.desaturation=value end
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
IsAltKeyDown=function()return false end
IsShiftKeyDown=function()return false end
IsControlKeyDown=function()return false end
GetCurrentRegion=function()return 1 end
UnitName=function()return "Fixture"end;UnitClass=function()return "Warrior","WARRIOR"end
UnitLevel=function()return 60 end;UnitSex=function()return 2 end;GetNumGroupMembers=function()return 0 end
UnitFactionGroup=function()return "Horde"end
GetClassInfo=function(i)return "Warrior","WARRIOR",i end
C_LFGList={GetAvailableLanguageSearchFilter=function()return {}end,GetLanguageSearchFilter=function()return {}end,
 GetPlaystyleString=function(v)return tostring(v)end,GetActivityInfoTable=function()return {fullName="Fixture dungeon",shortName="Fixture",categoryID=2,maxNumPlayers=5}end,
 GetActiveEntryInfo=function()end,HasActiveEntryInfo=function()return false end}
C_SpecializationInfo={GetAllClassIDs=function()return {}end}
C_Texture={GetAtlasInfo=function(atlas)
 if type(atlas)=="string"and atlas:match("^category%-")then
  local info={width=512,height=96,leftTexCoord=.1,rightTexCoord=.9,topTexCoord=.2,bottomTexCoord=.7}
  if atlas=="category-rotated"then info.coords={.1,.7,.9,.7,.1,.2,.9,.2}end
  return info
 end
 return {width=16,height=16,leftTexCoord=0,rightTexCoord=1,topTexCoord=0,bottomTexCoord=1}
end}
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
 return f
end
local function Load(name)return assert(loadfile(source.."/"..name))("LFG - How It Should Be")end
Load("Filters.lua");Load("Locale.lua");Load("Theme.lua");Load("Options.lua")
local app=LFGEnhanced
app.Theme:Initialize(os.getenv("LFGHISB_THEME")or"original")
LFGEnhancedCharacterDB={options={theme=os.getenv("LFGHISB_THEME")or"original"}}
app.GetTutorialContext=function()return {}end
Load("Gamepad.lua")
Load("Appearance.lua")
Load("RosterWho.lua");Load("WhoList.lua");Load("Details.lua")
Load("InviteContext.lua");Load("InviteLayout.lua");Load("InvitePopup.lua")
Load("RaidCompData.lua");Load("RaidCompPlan.lua");Load("RaidCompTooltip.lua");Load("RaidComp.lua");Load("Listings.lua")
Load("CreateListing.lua")
Load("AutoSearch.lua")
Load("WhatsNew.lua")
local whatsNewEvents=MOCK.frames[#MOCK.frames]
app.IsTutorialEnabled=function()return true end
Load("Tutorial.lua")
function app.CreateRoleBadge(parent,size,classRoleLayout)return app.Appearance:CreateRoleBadge(parent,size,true,classRoleLayout)end
local looks={}
local module
local ns={IsEnabled=function(m)return enabled end}
ns.RegisterModule=function(id,label,available,install)module={id=id,available=available,install=install}end
assert(loadfile("EUIAddonSkins/Widgets.lua"))("EUIAddonSkins",ns)
local accent,panelAlpha=.8,.92
local S={GetAccentColor=function()return accent,.3,.2,1 end,OnLooksChanged=function(fn)looks[#looks+1]=fn end,
 GetPanelColor=function()return .08,.08,.08,panelAlpha end,
 Shell=function(f)f.eui=true;f.testFill=f:CreateTexture(nil,"BACKGROUND");f.testFill:SetColorTexture(.06,.055,.05,1)end,
 Button=function(f,keep)f.euiButton=true;f.testKeepKeys=keep;f.testFill=f:CreateTexture(nil,"BACKGROUND");f.testFill:SetColorTexture(.06,.055,.05,1)end,
 CloseButton=function(f)f.euiClose=true end,
 Dropdown=function(f)
  f.euiDropdown=true;f.Background:SetAlpha(0);f.Arrow:SetAlpha(0)
  local a=f:CreateTexture(nil,"OVERLAY");a:SetAtlas("Azerite-PointingArrow");a:SetSize(14,10)
  f.testChevron=a
 end,
 Panel=function(f,opts)f.eui=true;f.testOptions=opts;f.testFill=f:CreateTexture(nil,"BACKGROUND");f.testFill:SetColorTexture(.06,.06,.06,1)end,
 EditBox=function(f)f.eui=true;f.testFill=f:CreateTexture(nil,"BACKGROUND");f.testFill:SetColorTexture(.03,.03,.03,1)end,
 Checkbox=function(f,opts)
  f.testCheckOptions=opts
  f.euiCheck=true
  local border=CreateFrame("Frame",nil,f);border.euiDecoration=true
  border:SetBackdrop({bgFile="",edgeFile="edge"})
  border:CreateTexture(nil,"BACKGROUND"):SetTexture("edge")
 end}
local menuPrepared,menuBound=0,0
if os.getenv("LFGHISB_EUI_PRIMITIVES")then
 local public=assert(loadfile(os.getenv("LFGHISB_EUI_PRIMITIVES")))()
 for _,name in ipairs({"Panel","EditBox","Checkbox","Dropdown","Button"})do
  S[name]=function(f,opts)
   if name~="Button"then f.eui=true end
   if name=="Button"then f.euiButton=true;f.testKeepKeys=opts end
   if name=="Checkbox"then f.testCheckOptions=opts end
   public[name](f,opts)
  end
 end
 S.TestRestrip=public.TestRestrip
end
ns.PreparePopupDescription=function(_,_,owner,desc)menuPrepared=menuPrepared+1 end
ns.BindPopupList=function(_,_,owner,list)menuBound=menuBound+1 end
if os.getenv("LFGHISB_REGISTER_ONLY")=="1"then
 assert(loadfile("EUIAddonSkins/Skins/LFGHowItShouldBe.lua"))("EUIAddonSkins",ns)
 assert(module.available())
end
if os.getenv("LFGHISB_NATIVE_CONTRACT")then
 assert(loadfile(os.getenv("LFGHISB_NATIVE_CONTRACT")))("prepare",ns,S,module,MOCK,Description,methods)
end
if skin then
 assert(loadfile(os.getenv("LFGHISB_ADAPTER")or"EUIAddonSkins/Skins/LFGHowItShouldBe.lua"))("EUIAddonSkins",ns)
 assert(module.available())
 if os.getenv("LFGHISB_LATE")=="1"then
  app.Options:Show("features");app.RaidComp:Build();app.RaidComp:Show()
 end
 local t=os.clock();if lateCreation then skin=false else module.install(S,module)end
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
local firstBrowse=os.clock()
LFGParentFrame=CreateFrame("Frame","LFGParentFrame",UIParent)
LFGBrowseFrame=CreateFrame("Frame","LFGBrowseFrame",LFGParentFrame)
LFGListingFrame=CreateFrame("Frame","LFGListingFrame",LFGParentFrame)
LFGWhoListFrame=CreateFrame("Frame","LFGWhoListFrame",LFGParentFrame)
LFGParentFrame.TitleContainer=CreateFrame("Frame",nil,LFGParentFrame)
LFGParentFrame.TitleContainer.Bg=LFGParentFrame.TitleContainer:CreateTexture(nil,"BACKGROUND")
LFGParentFrame.TitleContainer.Bg:SetAtlas("UI-Frame-Metal")
LFGParentFrame.CloseButton=CreateFrame("Button",nil,LFGParentFrame,"UIPanelButtonTemplate")
for _,key in ipairs({"ListingTab","BrowsingTab","WhoListingTab"})do
 local f=CreateFrame("Frame",nil,LFGParentFrame)
 f.Icon=f:CreateTexture(nil,"ARTWORK");f.Icon:SetTexture("native-navigation")
 f.SelectedTexture=f:CreateTexture(nil,"BACKGROUND");f.SelectedTexture:SetAtlas("native-gold-tab")
 LFGParentFrame[key]=f
end
LFGBrowseFrame.CategoryDropdown=CreateFrame("DropdownButton",nil,LFGBrowseFrame)
LFGBrowseFrame.ActivityDropdown=CreateFrame("DropdownButton",nil,LFGBrowseFrame)
LFGBrowseFrame.RefreshButton=CreateFrame("Button",nil,LFGBrowseFrame,"UIPanelButtonTemplate")
LFGBrowseFrame.OptionsButton=CreateFrame("Button",nil,LFGBrowseFrame,"UIPanelButtonTemplate")
LFGBrowseFrame.CategoryDropdown.value=2
LFGBrowseFrame.ActivityDropdown.selectedValues={}
LFGBrowseFrame.ActivityDropdown.ValueSetSelected=function()end
LFGBrowseFrame.ActivityDropdown.ValueReset=function()end
C_LFGList.Search=function()error("external searches forbidden in source fixture")end
LFGListingFrame.CategoryView=CreateFrame("Frame",nil,LFGListingFrame)
LFGListingFrame.CategoryView.CategoryButtons={}
LFGListingFrame.CategoryView:SetSize(800,500)
for i=1,5 do
 local b=CreateFrame("Button",nil,LFGListingFrame.CategoryView,"UIPanelButtonTemplate")
 local caption=b.label;caption:SetText(({"Dungeons","Raids","Quests & Zones","Battlegrounds","Custom"})[i])
 b.GetFontString=function()return caption end
 b.GetText=function()return caption:GetText()end
 b.SetText=function(_,t)caption:SetText(t)end
 b.Icon=b:CreateTexture(nil,"ARTWORK");b.Icon:SetAtlas("category-"..i)
 b.Cover=b:CreateTexture(nil,"BORDER");b.HighlightTexture=b:CreateTexture(nil,"HIGHLIGHT")
 b.categoryID=i;b:SetSize(700,64)
 b:SetScript("OnClick",function()LFGListingFrame.selectedCategory=i;return "category",nil,i end)
 LFGListingFrame.CategoryView.CategoryButtons[i]=b
end
LFGListingFrame.ActivityView=CreateFrame("Frame",nil,LFGListingFrame)
LFGListingFrame.LockedView=CreateFrame("Frame",nil,LFGListingFrame)
-- Pinned native XML slots: decoration only, including a raised divider.
LFGListingFrame.DividerFrame=CreateFrame("Frame",nil,LFGListingFrame)
LFGListingFrame.DividerFrame:SetFrameLevel(501)
LFGListingFrame.DividerFrame.Divider=LFGListingFrame.DividerFrame:CreateTexture(nil,"OVERLAY")
LFGListingFrame.DividerFrame.Divider:SetAtlas("common-framedivider")
LFGListingFrame.Inset=CreateFrame("Frame",nil,LFGListingFrame)
LFGListingFrame.Inset:SetPoint("TOPLEFT",LFGListingFrame,"TOPLEFT",4,-118)
LFGListingFrame.RolesSection=CreateFrame("Frame",nil,LFGListingFrame)
LFGListingFrame.RolesSection:SetPoint("TOPLEFT",LFGListingFrame,"TOPLEFT",2,-25)
local roleHeaderArt=LFGListingFrame.RolesSection:CreateTexture(nil,"BACKGROUND")
roleHeaderArt:SetAtlas("groupfinder-roles-background");roleHeaderArt:SetAllPoints(LFGListingFrame.RolesSection)
LFGListingFrame.Inset.Border=LFGListingFrame.Inset:CreateTexture(nil,"BORDER")
LFGListingFrame.Inset.Border:SetAtlas("common-insideframe")
for _,key in ipairs({"BarTop","BarMiddle"})do
 local creationBar=LFGListingFrame.ActivityView:CreateTexture(nil,"OVERLAY")
 creationBar:SetAtlas("groupfinder-ScrollLine");LFGListingFrame.ActivityView[key]=creationBar
end
LFGListingFrame.BackButton=CreateFrame("Button",nil,LFGListingFrame,"UIPanelButtonTemplate")
LFGListingFrame.PostButton=CreateFrame("Button",nil,LFGListingFrame,"UIPanelButtonTemplate")
for _,b in ipairs({LFGListingFrame.BackButton,LFGListingFrame.PostButton})do
 local caption=b.label;caption:SetText(b==LFGListingFrame.BackButton and "Back"or"List Self")
 b.GetFontString=function()return caption end;b.GetText=function()return caption:GetText()end
 b.SetText=function(_,t)caption:SetText(t)end
 b:SetScript("OnClick",function()return "native-action",nil,17 end)
end
LFGListingFrame.SoloRoleButtons={}
for _,key in ipairs({"Tank","Healer","DPS"})do
 local r=CreateFrame("Frame",nil,LFGListingFrame);r.Icon=r:CreateTexture(nil,"ARTWORK");r.Icon:SetAtlas("role-"..key)
 r.CheckButton=CreateFrame("CheckButton",nil,r,"UICheckButtonTemplate")
 r.CheckButton:SetScript("OnClick",function(self)self:SetChecked(not self:GetChecked());return true end)
 LFGListingFrame.SoloRoleButtons[key]=r
end
LFGListingFrame.GroupRoleButtons=CreateFrame("Frame",nil,LFGListingFrame)
LFGListingFrame.GroupRoleButtons.RoleDropdown=CreateFrame("DropdownButton",nil,LFGListingFrame.GroupRoleButtons)
LFGListingFrame.GroupRoleButtons.RoleIcon=CreateFrame("Frame",nil,LFGListingFrame.GroupRoleButtons)
LFGListingFrame.NewPlayerFriendlyButton=CreateFrame("Frame",nil,LFGListingFrame)
LFGListingFrame.NewPlayerFriendlyButton.CheckButton=CreateFrame("CheckButton",nil,LFGListingFrame.NewPlayerFriendlyButton,"UICheckButtonTemplate")
local creation=LFGListingFrame.ActivityView
creation.PlayStyleDropdown=CreateFrame("DropdownButton",nil,creation)
creation.VoiceChatDropdown=CreateFrame("DropdownButton",nil,creation)
creation.LevelRangesCheckbox=CreateFrame("Frame",nil,creation)
creation.LevelRangesCheckbox.Checkbox=CreateFrame("CheckButton",nil,creation.LevelRangesCheckbox,"UICheckButtonTemplate")
creation.Comment=CreateFrame("Frame",nil,creation)
creation.Comment.EditBox=CreateFrame("EditBox",nil,creation.Comment,"InputBoxTemplate")
creation.Comment.EditBox.Instructions=creation.Comment.EditBox:CreateFontString()
LFGWhoListFrame.EditBox=CreateFrame("EditBox",nil,LFGWhoListFrame,"InputBoxTemplate")
LFGWhoListFrame.FilterDropdown=CreateFrame("DropdownButton",nil,LFGWhoListFrame)
if os.getenv("LFGHISB_NATIVE_CONTRACT")then
 assert(loadfile(os.getenv("LFGHISB_NATIVE_CONTRACT")))("native-setup",ns,S,module,MOCK,Description,methods)
end
local panel=CreateFrame("Frame",nil,LFGBrowseFrame);panel:SetFrameLevel(12)
panel.tutorialFilterTray=CreateFrame("Frame",nil,panel)
panel.tutorialFilterTray:CreateTexture(nil,"BACKGROUND"):SetColorTexture(.24,.195,.14,1)
panel.whispersButton=app.CreateWhisperPanelButton(panel,Label)
local unreadGlow=panel.whispersButton:CreateTexture(nil,"BACKGROUND",nil,-1)
unreadGlow:SetTexture("Interface\\AddOns\\LFG - How It Should Be\\WhispersGlow.tga")
unreadGlow:SetAllPoints(panel.whispersButton)
panel.raidButton=CreateFrame("Frame",nil,LFGParentFrame)
panel.raidButton.Icon=panel.raidButton:CreateTexture(nil,"ARTWORK")
panel.raidButton.Icon:SetTexture("native-raid-icon")
-- Execute the actual upstream filter constructor/state painter (private only
-- in the target runtime; extraction here belongs solely to this fixture).
local browseText=assert(io.open(source.."/Browse.lua","rb")):read("*a")
assert(browseText:find('headerBackground:CreateTexture(nil, "OVERLAY", nil, 7)',1,true),"pinned upper-mask layer contract")
local filterCode="local theme=LFGEnhanced.Theme.colors;local addon=LFGEnhanced\n"
for _,name in ipairs({"ShowFilterSelection","MakeFilterButton"})do
 local body=assert(browseText:match("\nlocal function "..name.."(%b().-\nend)"),name)
 filterCode=filterCode.."local function "..name..body.."\n"
end
local nativeFilter=assert(load(filterCode.."return {make=MakeFilterButton,paint=ShowFilterSelection}"))()
local filterButtons={}
for i=1,5 do
 local b=nativeFilter.make(panel.tutorialFilterTray,34,34)
 if i<=3 then b.isClassFilter=true;b.classIcon=b:CreateTexture(nil,"ARTWORK");b.classIcon:SetAtlas("groupfinder-icon-class-warrior")
 else b.icon=b:CreateTexture(nil,"ARTWORK");b.icon:SetAtlas("tank");b.disabledSlash=b:CreateTexture(nil,"OVERLAY")end
 nativeFilter.paint(b,nil);filterButtons[#filterButtons+1]=b
end
local nativeBacking=panel:CreateTexture(nil,"BACKGROUND")
nativeBacking:SetColorTexture(.1,.081,.067,1)
local buriedNative=CreateFrame("Frame",nil,LFGBrowseFrame);buriedNative:SetFrameLevel(11)
buriedNative:CreateFontString():SetText("Native results behind owned panel")
local body=CreateFrame("Frame",nil,panel)
local function Pane(title)
 return app.CreateListingPane(body,{title=title,label=Label,classColor=function()return .2,.8,.4 end,
  createSortButtons=function(parent)local t={};for _,k in ipairs({"level","role","activity","memberCount"})do local b=CreateFrame("Button",nil,parent);b.label=Label(b,k);t[k]=b end;return t end,
  actionsAvailable=function()return false end,onSelect=function()return "selected" end,roles={{key="TANK",icon="tank"},{key="HEALER",icon="heal"},{key="DAMAGER",icon="dps"}}})
end
panel.groups=Pane("Groups");panel.players=Pane("Players")
for _,pane in ipairs({panel.groups,panel.players})do
 pane:SetSize(800,600)
 local fn=pane:GetScript("OnSizeChanged");if fn then fn(pane,800,600)end
end
app.GetTutorialContext=function()return {panel=panel,finder=LFGParentFrame,browse=LFGBrowseFrame,listing=LFGListingFrame}end
if skin then module.refresh()end
app.CreateListing:Attach()
if lateCreation then skin=true;module.install(S,module);module.refresh()end
if os.getenv("LFGHISB_CREATION_PROBE")=="1"then print("CREATION_SOURCE_ATTACHED")end
app.AttachAutoSearch(LFGBrowseFrame,function()end,function()return false end,function()return{}end)
assert(#errors==0,table.concat(errors,"\n"))
assert(#errors==0,table.concat(errors,"\n"))
print("PASS actual listing pane constructors")
-- Execute WhoList.Attach/Build/AddColumns, including the native-host sibling
-- and region paths omitted by the earlier fixture. Native data APIs are isolated.
local who=LFGWhoListFrame
who.WhoSearch=CreateFrame("Button",nil,who)
who.EditBox:SetSize(255,20)
who.WhoSearch:SetSize(36,36);who.WhoSearch:SetPoint("LEFT",who.EditBox,"RIGHT",-6,-1)
who.WhoSearch.GetRight=function()return who.EditBox:GetRight()+30 end
who.WhoSearch.Icon=who.WhoSearch:CreateTexture(nil,"OVERLAY");who.WhoSearch.Icon:SetAtlas("common-icon-search")
who.WhoSearch.Icon:SetPoint("CENTER",who.WhoSearch,"CENTER",0,1)
for key,atlas in pairs({NormalTexture="common-button-tertiary-square-normal",PushedTexture="common-button-tertiary-square-pressed",HighlightTexture="common-button-tertiary-square-normal"})do
 who.WhoSearch[key]=who.WhoSearch:CreateTexture(nil,"ARTWORK");who.WhoSearch[key]:SetAtlas(atlas)
end
local nativeWhoClick=function()return "native-who",nil,31 end
who.WhoSearch:SetScript("OnClick",nativeWhoClick)
for key,atlas in pairs({BackgroundArt="groupfinder-background",headerBackground="groupfinder-Stat-StoneBG",insideFrame="common-insideframe",BarTop="groupfinder-ScrollLine",BarMiddle="groupfinder-ScrollLine"})do
 who[key]=who:CreateTexture(nil,"BACKGROUND");who[key]:SetAtlas(atlas);who[key]:SetAllPoints(who)
end
who.ScrollBox=CreateFrame("Frame",nil,who)
who.ScrollBox.GetDataProviderSize=function()return 0 end
who.ScrollBox.ForEachFrame=function()end
who.ScrollBox.GetDataProvider=function()return nil end
who.ScrollBox.SetDataProvider=function()return true,nil,9 end
C_FriendList={SortWho=function()return true end,SendWho=function()error("external Who searches forbidden in fixture")end}
LFGWhoListFilterUtil={GetWhoFilters=function()return {classIDs={}}end,sortMode="name",sortOrder=1}
ScrollUtil={AddInitializedFrameCallback=function()end}
local function whoClasses()return {{key="WARRIOR",label="Warrior"},{key="MAGE",label="Mage"}}end
local function whoClassBar(tray,classes,onChange,clear,level,values)
 local result={}
 for _,class in ipairs(classes)do
  local b=nativeFilter.make(tray,32,32);b.isClassFilter=true;b.classIcon=b:CreateTexture(nil,"ARTWORK");b.classIcon:SetAtlas("groupfinder-icon-class-"..class.key:lower())
  b:SetScript("OnClick",function()values[class.key]=values[class.key]~=true and true or nil;onChange()end)
  result[class.key]=b
 end
 return result
end
local function whoLevels(tray,values,onChange)
 local f=CreateFrame("Frame",nil,tray);f.minLevel=CreateFrame("EditBox",nil,f);f.maxLevel=CreateFrame("EditBox",nil,f)
 return f
end
local function whoHeader(parent,text,width)
 local b=CreateFrame("Button",nil,parent);local label=Label(b,text);local arrow=CreateFrame("Frame",nil,b)
 arrow.SetDescending=function()end;return b,label,arrow
end
app.WhoList:Attach(who,whoClasses,whoClassBar,whoLevels,nativeFilter.paint,whoHeader)
if skin then module.refresh()end
assert(app.WhoList.view and app.WhoList.view.playersHeader,"actual Who first-build path executed")
assert(who.WhoSearch:GetScript("OnClick")==nativeWhoClick,"native Who responder untouched without filters")
if skin and os.getenv("LFGHISB_PRELIVE")~="1"and not os.getenv("LFGHISB_NATIVE_CONTRACT")and os.getenv("LFGHISB_PRECREATION")~="1"and os.getenv("LFGHISB_INITIAL")~="1"and os.getenv("LFGHISB_PREHARMONY")~="1"then
 assert(who.BackgroundArt:GetAlpha()==0,"Who native backing atlas must have matched replacement")
 assert(who.WhoSearch.NormalTexture:GetAlpha()==0 and who.WhoSearch.Icon:GetAlpha()==1,"Who search chrome suppressed without hiding glyph")
 local title=app.WhoList.view.playersHeader:GetParent();local fill
 for _,t in ipairs({title:GetRegions()})do if t.anchor==title and t.colorTexture and t.colorTexture[4]==1 then fill=t end end
 assert(fill and fill:IsShown(),"Who source sibling header requires matte surface")
 if os.getenv("LFGHISB_PRECOHESIVE")~="1"then
  assert(not app.WhoList.view.playersHeader.euiButton and not app.WhoList.view.levelHeader.euiButton,"Who columns are sort labels, not framed action buttons")
  local paint=who.WhoSearch.Icon:GetPoint(2) -- CENTER has only one point
  assert(paint==nil)
  local p,rect=who.WhoSearch.Icon:GetPoint(1)
  assert(p=="CENTER"and rect~=who.WhoSearch,"Who glyph centers on aligned cosmetic rect")
  local ap,ar,at=rect:GetPoint(1);local bp,br,bt,bx,by=rect:GetPoint(2)
  assert(ap=="TOPLEFT"and ar==who.EditBox and at=="TOPRIGHT"and bp=="BOTTOMRIGHT"and br==who.EditBox and bt=="BOTTOMRIGHT"and bx==30 and by==0,"Who paint joins input exactly without changing hit area")
  assert(who.WhoSearch:GetWidth()==36 and who.WhoSearch:GetHeight()==36,"native Who search dimensions unchanged")
 end
 local sourceGradient,replacement
 for _,t in ipairs({who:GetRegions()})do
  if t.gradient then sourceGradient=t end
  if t.anchor==sourceGradient then replacement=t end
 end
 assert(sourceGradient and suppressed(sourceGradient) and replacement and replacement:IsShown(),"Who native-host gradient must be suppressed at same layer")
end
assert(#errors==0,table.concat(errors,"\n"))
print("PASS actual Who lazy construction, sibling/header/gradient inventory and native action boundary")
local function creationMask(f)
 for _,t in ipairs({f:GetRegions()})do
  local layer,sub=t:GetDrawLayer();if layer=="BACKGROUND"and sub==7 and not t.gradient and t.colorTexture and t.colorTexture[4]==1 then return t end
 end
end
local function creationPlate(f)
 for _,t in ipairs({f:GetRegions()})do
  local layer,sub=t:GetDrawLayer();if layer=="BACKGROUND"and sub==0 and t.colorTexture and t.colorTexture[4]==1 and t.anchor then return t end
 end
end
local creationChecks=skin and not harmonyCase and not os.getenv("LFGHISB_NATIVE_CONTRACT")
 and os.getenv("LFGHISB_PRECREATION")~="1" and os.getenv("LFGHISB_PREHARMONY")~="1" and os.getenv("LFGHISB_INITIAL")~="1"
if creationChecks then
 assert(creationMask(LFGListingFrame),"creation source BACKGROUND/7 requires opaque EUI replacement")
 if alphaRefusal then
  for _,t in ipairs({LFGListingFrame:GetRegions()})do
   if t.gradient and t:GetDrawLayer()=="BACKGROUND"then
    assert(suppressed(t),"source creation background must be invisible when SetAlpha(0) does not take effect")
   end
  end
 end
 if os.getenv("LFGHISB_CREATION_DECOR")=="1"then
  assert(suppressed(LFGListingFrame.DividerFrame.Divider),"raised creation divider must not retain gold decoration")
  assert(suppressed(LFGListingFrame.Inset.Border),"creation native inset edge removed without native control styling")
  assert(suppressed(LFGListingFrame.ActivityView.BarTop)and suppressed(LFGListingFrame.ActivityView.BarMiddle),"subsequent activity-page separators covered")
  local edge=CreateFrame("Frame",nil,LFGListingFrame.CategoryView)
  edge:SetAllPoints(LFGListingFrame.CategoryView)
  edge:SetBackdrop({bgFile="",edgeFile="Interface\\Tooltips\\UI-Tooltip-Border",edgeSize=8})
  local content=CreateFrame("Frame",nil,LFGListingFrame.CategoryView)
  content:SetAllPoints(LFGListingFrame.CategoryView)
  content:SetBackdrop({bgFile="content",edgeFile="Interface\\Tooltips\\UI-Tooltip-Border",edgeSize=8})
  module.refresh()
  assert(edge:GetBackdrop()==nil,"verified edge-only decoration accepts empty bgFile")
  assert(content:GetBackdrop().bgFile=="content","real content backdrop not treated as source decoration")
 end
 for _,b in ipairs(LFGListingFrame.CategoryView.CategoryButtons)do
  local plate=creationPlate(b);assert(plate and plate:IsShown(),"all native categories require verified source-art styling")
  local icon
  for _,t in ipairs({b:GetRegions()})do local layer,sub=t:GetDrawLayer();if layer=="BACKGROUND"and sub==1 and t:GetAtlas()==b.Icon:GetAtlas()then icon=t end end
  assert(icon and icon:GetAlpha()==1 and b.Icon:GetAlpha()==0,"source category illustration preserved")
  local click=b:GetScript("OnClick");local width,height=b:GetSize()
  b:Disable();assert(icon:GetAlpha()==.35 and b.label:GetAlpha()==.45,"native disabled category feedback preserved")
  b:Enable();assert(icon:GetAlpha()==1 and b.label:GetAlpha()==1)
  local a,n,id=click();assert(a=="category"and n==nil and id==b.categoryID)
  assert(b:GetScript("OnClick")==click and b:GetWidth()==width and b:GetHeight()==height)
 end
 for _,b in ipairs({LFGListingFrame.BackButton,LFGListingFrame.PostButton})do
  assert(creationPlate(b),"source Back/Post papers styled without generic native-button enrollment")
  local a,n,v=b:GetScript("OnClick")();assert(a=="native-action"and n==nil and v==17)
 end
 assert(not LFGListingFrame.GroupRoleButtons.RoleDropdown.eui,"native group role dropdown excluded")
end
print("PASS source creation/category art, captions, disabled feedback, callbacks and native menu exclusion")

local polish=os.getenv("LFGHISB_CREATION_POLISH_CASE")
if creationChecks and polish then
 local function picture(b)
  for _,t in ipairs({b:GetRegions()})do local l,s=t:GetDrawLayer();if l=="BACKGROUND"and s==1 and t:GetAtlas()==b.Icon:GetAtlas()then return t end end
 end
 if polish=="all"or polish=="art"then
  local b=LFGListingFrame.CategoryView.CategoryButtons[1];local t=assert(picture(b))
  local p,r,to,x,y=t:GetPoint(1);local bp,br,bt,bx,by=t:GetPoint(2)
  assert(t:GetNumPoints()==2 and p=="TOPLEFT"and r==b and to=="TOPLEFT"and x>0 and y==-x
   and bp=="BOTTOMRIGHT"and br==b and bt=="BOTTOMRIGHT"and bx==-x and by==x,"category artwork must fill its inner button rectangle")
  local lp,lr,_,lx=b.label:GetPoint(1);assert(lp=="TOPLEFT"and lr==b and lx==20,"category labels use EUI native 20-unit padding")
  local uv={t:GetTexCoord()};assert(#uv==8,"atlas-aware crop retains all four UV corners")
  local visibleRatio=((uv[5]-uv[1])/.8*512)/((uv[4]-uv[2])/.5*96)
  assert(math.abs(visibleRatio-(b:GetWidth()-2*x)/(b:GetHeight()-2*x))<.001,"center crop preserves illustration proportions")
  local click=b:GetScript("OnClick");b:SetWidth(520);b.Icon:SetAtlas("category-rotated");app.CreateListing:Refresh()
  assert(picture(b)==t and t:GetAtlas()=="category-rotated"and b:GetScript("OnClick")==click,"reuse/resize/new rotated atlas preserves native sprite and action")
  local moved={t:GetTexCoord()};assert(#moved==8 and moved[1]>=.1 and moved[1]<=.9,"rotated atlas cropped within its original UV region")
  b.Icon:SetAtlas("category-1");b:SetWidth(700);app.CreateListing:Refresh()
 end
 if polish=="all"or polish=="header"then
  local header,line
  for _,t in ipairs({LFGListingFrame:GetRegions()})do
   if t:GetAtlas()=="groupfinder-roles-background"then header=t end
   local l,s=t:GetDrawLayer();if l=="BORDER"and s==0 and t:GetHeight()==1 then line=t end
  end
  assert(header and header:GetParent()==LFGListingFrame and header:IsDesaturated(),"EUI role header uses neutral native atlas below role controls")
  local p,r,to=header:GetPoint(3);assert(p=="BOTTOM"and r==LFGListingFrame.Inset and to=="TOP"and line,"header ends on native inset divider without a warm gradient")
 end
 if polish=="all"or polish=="footer"then
  for _,b in ipairs({LFGListingFrame.BackButton,LFGListingFrame.PostButton})do
   local click=b:GetScript("OnClick");b:Enable();local r,g,bb=b.label:GetTextColor()
   assert(r==1 and g==1 and bb==1 and b.label:GetAlpha()==1,"footer active text is EUI white")
   b:Disable();assert(b.label:GetAlpha()==.45 and b:GetScript("OnClick")==click,"native disabled opacity remains muted gray without callback changes")
   b:Enable()
  end
 end
 if polish=="all"or polish=="checks"then
  for _,role in pairs(LFGListingFrame.SoloRoleButtons)do
   local cb=role.CheckButton;local t=cb:GetCheckedTexture()
   assert(t:GetTexture()=="Interface\\Buttons\\UI-CheckBox-Check"and not t.colorTexture,"role checkboxes preserve native EUI checkmark artwork")
   assert(cb.testCheckOptions.stockCheck and cb:GetWidth()==24 and cb:GetHeight()==24,"role-only public stockCheck option preserves native hit bounds")
   cb:SetChecked(true);assert(cb:GetChecked());cb:SetChecked(false);assert(not cb:GetChecked())
   assert(t:GetPoint(1)=="TOPLEFT","native checkmark geometry remains unchanged")
  end
 end
 if polish=="all"then
  local borderShows,observed=0,{}
  for _,b in ipairs(LFGListingFrame.CategoryView.CategoryButtons)do for _,t in ipairs({b:GetRegions()})do
   if t:GetDrawLayer()=="BORDER"and t.colorTexture and t.colorTexture[1]==.2 then
    observed[#observed+1]={texture=t,raw=rawget(t,"Show")}
    local show=t.Show;t.Show=function(self)borderShows=borderShows+1;return show(self)end
   end
  end end
  app.CreateListing:Refresh()
  for _,v in ipairs(observed)do v.texture.Show=v.raw end
  assert(borderShows==0,"unchanged category outlines do not receive redundant visibility writes")
  local before=writes;combat=true;enabled=false;module.refresh()
  assert(writes==before,"Creation restoration performs no cosmetic writes in combat")
  combat=false
  for _,f in ipairs(MOCK.frames)do if f.events.PLAYER_REGEN_ENABLED and f.scripts.OnEvent then f.scripts.OnEvent(f,"PLAYER_REGEN_ENABLED")end end
  local b=LFGListingFrame.CategoryView.CategoryButtons[1];local t=assert(picture(b))
  assert(t:GetPoint(1)=="LEFT","disable restores source category illustration anchor")
  enabled=true;module.refresh();assert(t:GetPoint(1)=="TOPLEFT","reenable reapplies crop using existing art")
 end
 print("PASS Creation artwork/UV bounds, neutral header, native checkmarks and footer states: "..polish)
end

local hiddenFallback,foreignFallback
if skin and alphaRefusal then
 hiddenFallback=panel:CreateTexture(nil,"BACKGROUND")
 hiddenFallback:SetGradient("VERTICAL",CreateColor(1,1,1,1),CreateColor(1,1,1,1));hiddenFallback:Hide()
 foreignFallback=UIParent:CreateTexture(nil,"BACKGROUND")
 foreignFallback:SetGradient("VERTICAL",CreateColor(1,1,1,1),CreateColor(1,1,1,1))
 module.refresh()
 assert(not hiddenFallback:IsShown()and foreignFallback:IsShown()and foreignFallback:GetAlpha()==1,"fallback neither reveals originally hidden art nor touches foreign gradients")
end

if creationChecks and os.getenv("LFGHISB_OPACITY_RECOVERY")=="1" then
 -- Exact live condition: replacement exists/is shown, but region alpha is 0.
 -- Color-image alpha and region alpha are independently modelled above.
 local mask=assert(creationMask(LFGListingFrame))
 mask:SetAlpha(0)
 local plates={}
 for _,b in ipairs(LFGListingFrame.CategoryView.CategoryButtons)do
  local t=assert(creationPlate(b));plates[#plates+1]=t;t:SetAlpha(0)
 end
 module.refresh()
 assert(mask:GetAlpha()==1 and mask:IsShown(),"refresh must restore creation replacement region opacity, not only its color")
 for _,t in ipairs(plates)do assert(t:GetAlpha()==1,"refresh must restore owned category matte region opacity")end
 print("PASS live-zero-alpha replacement recovery on manual refresh")
end


local entries={}
for i=1,20 do entries[i]={id=i,name="Player "..i,level=60,class="WARRIOR",activity="Dungeon",isGroup=false,roles={TANK=true}}end
panel.groups:SetListings(entries,true);panel.players:SetListings(entries,true)
assert(#errors==0,table.concat(errors,"\n"))
print("PASS real list population and native role artwork")
print(string.format("METRIC first_browse_assembly_1 %.6f 0 0",(os.clock()-firstBrowse)*1000))

app.WhisperInbox={GetMessages=function()return {}end,GetRecipient=function()return "Fixture"end,ConversationID=function(_,name)return name end}
panel.details=app.CreateListingDetails(panel,{width=328,label=Label,classColor=function()return .2,.8,.4 end,memberDetails=app.GroupRosterMemberDetails,onClose=function()end,tooltip=GameTooltip})
if skin then module.refresh()end
assert(#errors==0,table.concat(errors,"\n"))
print("PASS real conversation/detail constructor")

app.Gamepad:ShowSettings()
assert(LFGHowItShouldBeControllerSettings:IsShown())
assert(#errors==0,table.concat(errors,"\n"))
print("PASS real controller settings constructor")
whatsNewEvents:GetScript("OnEvent")(whatsNewEvents,"PLAYER_ENTERING_WORLD")
assert(app.WhatsNew:GetFrame(),"actual What's New constructor")
app.Tutorial:Start(true)
assert(LFGHowItShouldBeTutorialBubble,"actual tutorial bubble constructor")
app.Tutorial:Skip()
print("PASS actual What's New and tutorial constructors; source tutorial overlays remain native")

-- Native hosts, semantic rows and assignment canvases never become skin roots.
local function descendants(f,fn)
 fn(f);for _,c in ipairs({f:GetChildren()})do descendants(c,fn)end
end
local function host(f)
 for _,c in ipairs({f:GetChildren()})do if c.eui then return c end end
end
local function cover(f,upper)
 for _,t in ipairs({f:GetRegions()})do
  local layer,sub=t:GetDrawLayer()
  if (layer=="BACKGROUND"and sub==-8 or upper and layer=="OVERLAY"and sub==7)and t.colorTexture and t.colorTexture[4]==1 then return t end
 end
end
local function revised(value,message)
 if not value and os.getenv("LFGHISB_INITIAL")=="1"then print("KNOWN_INITIAL_GAP "..message);return end
 assert(value,message)
end
if skin then
 revised(cover(panel)and cover(panel):GetAlpha()==1,"opaque cover must remain on raised panel, above native results")
 revised(LFGParentFrame.eui==true,"explicit source-verified host shell covered")
 assert(not LFGBrowseFrame.eui and not LFGWhoListFrame.eui,"no generic native-host traversal")
 for _,slot in ipairs(app.RaidComp.slots or{})do assert(not host(slot),"raid assignment canvas preserved")end
end
-- Exact CreateView ownership/completion contract, with native invite actions
-- isolated. No invitation is accepted, declined, transmitted or simulated.
LFGInvitePopup=CreateFrame("Frame","LFGInvitePopup",UIParent)
local inviteAccept=CreateFrame("Button",nil,LFGInvitePopup,"UIPanelButtonTemplate")
local privateInvite=CreateFrame("Frame",nil,LFGInvitePopup)
local privateBorder=CreateFrame("Frame",nil,privateInvite)
privateBorder:SetAllPoints(privateInvite)
privateBorder:SetBackdrop({edgeFile="Interface\\Tooltips\\UI-Tooltip-Border",edgeSize=12})
app.Gamepad:RegisterRoot(privateInvite,"Group invitation",75,function()end,inviteAccept)
if skin then
 revised(cover(privateInvite),"completed source-owned invitation child styled")
 assert(not LFGInvitePopup.eui and not inviteAccept.euiButton,"native invitation parent/actions untouched")
end
local foreignInvite=CreateFrame("Frame",nil,LFGInvitePopup)
app.Gamepad:RegisterRoot(foreignInvite,"Foreign invitation",75,function()end,inviteAccept)
assert(not cover(foreignInvite),"foreign registration not claimed")
local secureInvite=CreateFrame("Frame",nil,LFGInvitePopup);secureInvite.protected=true
app.Gamepad:RegisterRoot(secureInvite,"Group invitation",75,function()end,inviteAccept)
assert(not cover(secureInvite),"protected invitation child untouched")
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
if os.getenv("LFGHISB_NATIVE_CONTRACT")then
 assert(loadfile(os.getenv("LFGHISB_NATIVE_CONTRACT")))("verify",ns,S,module,MOCK,Description,methods)
 return
end
if skin then
 if os.getenv("LFGHISB_INITIAL")~="1" and os.getenv("LFGHISB_PREHARMONY")~="1"and(not harmonyCase or harmonyCase=="filter")then
  for _,f in ipairs(filterButtons)do
   assert(f.fill:GetAlpha()==0,"owned filter brown centre must be replaced")
   local replacement
   for _,t in ipairs({f:GetRegions()})do local layer,sub=t:GetDrawLayer();if layer=="BACKGROUND"and sub==2 then replacement=t end end
   assert(replacement and replacement:GetAlpha()==1,"matte filter surface below native icon")
   local w,h=f:GetSize();local icon=f.classIcon or f.icon;local atlas=icon:GetAtlas()
   for _,selected in ipairs({true,false,"neutral"})do
    local value=selected;if value=="neutral"then value=nil end
    nativeFilter.paint(f,value)
    assert(f.fill:GetAlpha()==0 and replacement:GetAlpha()==1,"native state repaint must not restore brown centre")
    if os.getenv("LFGHISB_PRELIVE")~="1"and not harmonyCase then assert(f.border:IsDesaturated()==(value==nil),"only neutral filter border loses warm hue")end
   end
   assert(icon:GetAtlas()==atlas and icon:GetAlpha()==1 and f:GetWidth()==w and f:GetHeight()==h,"filter semantics and geometry preserved")
  end
 end
 if os.getenv("LFGHISB_INITIAL")~="1" and os.getenv("LFGHISB_PRETAINT")~="1"then
  for _,f in ipairs({LFGBrowseFrame.CategoryDropdown,LFGBrowseFrame.ActivityDropdown,creation.PlayStyleDropdown,creation.VoiceChatDropdown,LFGWhoListFrame.FilterDropdown})do
   assert(f.Background:GetAlpha()==1 and f.Arrow:GetAlpha()==1,"native secure-data dropdown artwork untouched")
   assert(not f.eui and not f.euiDropdown,"native secure-data dropdown never passed to EUI primitive")
  end
 end
 revised(creation.LevelRangesCheckbox.Checkbox.euiCheck or creation.LevelRangesCheckbox.Checkbox.eui,"inner range check, not label frame, styled")
 revised(not creation.LevelRangesCheckbox.euiCheck,"range container is not a checkbox")
 revised(LFGParentFrame.TitleContainer.Bg:GetAlpha()==0,"native title strip removed without hiding title text")
 revised(unreadGlow:GetAlpha()==1,"native unread glow retained")
 local refresh=app.BrowseLanguageRefreshButton
 assert(refresh,"actual owned AutoSearch constructor")
 revised(refresh.euiButton,"source-owned refresh button styled")
 if os.getenv("LFGHISB_INITIAL")~="1"then
  assert(refresh.euiAddonSkinsRefreshIcon and refresh.euiAddonSkinsRefreshIcon:GetAlpha()==1,"owned refresh icon recognition must accept rendered 16px size")
  local keep=false;for _,key in ipairs(refresh.testKeepKeys or{})do if key=="euiAddonSkinsRefreshIcon"then keep=true end end
  assert(keep,"public button primitive explicitly preserves refresh icon")
  if os.getenv("LFGHISB_PREHARMONY")~="1"and(not harmonyCase or harmonyCase=="refresh")then
   local icon=refresh.euiAddonSkinsRefreshIcon;local path=icon:GetTexture();local click=refresh:GetScript("OnClick")
   icon:SetAlpha(0);module.refresh()
   assert(icon:GetAlpha()==1 and icon:GetTexture()==path,"completed owned refresh repairs initially hidden source icon")
   assert(refresh:GetScript("OnClick")==click,"refresh search callback unchanged")
   if S.TestRestrip then S.TestRestrip(refresh);assert(icon:GetAlpha()==1,"public keep registry protects restored refresh glyph")end
  end
 end
 if os.getenv("LFGHISB_INITIAL")~="1"then
  for _,key in ipairs({"ListingTab","BrowsingTab","WhoListingTab"})do
   local tab=LFGParentFrame[key];local icon=tab.Icon:GetTexture()
   for i=1,20 do tab.SelectedTexture:SetAlpha(1);tab:SetChecked(i%2==0);assert(tab.SelectedTexture:GetAlpha()==0)end
   assert(tab.Icon:GetTexture()==icon and tab.Icon:GetAlpha()==1,"navigation icon preserved")
  end
  local check=creation.LevelRangesCheckbox.Checkbox
  check:SetChecked(true);assert(check:GetChecked()==true)
  check:SetChecked(false);assert(check:GetChecked()==false)
 end
 local row
 descendants(panel.groups,function(f)if f.entry and f.entry.id==1 and f.ActivateListing then row=f end end)
 assert(row)
 local click=row:GetScript("OnClick");local r,g,b,a=row.name:GetTextColor()
 entries[1].isDelisted=true;panel.groups:SetListings(entries,true)
 assert(row:GetAlpha()<1,"native inactive/delisted dimming retained")
 entries[1].isDelisted=false;panel.groups:SetListings(entries,true)
 assert(row:GetAlpha()==1)
 module.refresh()
 local cr,cg,cb,ca=row.name:GetTextColor()
 assert(r==cr and g==cg and b==cb and a==ca and row:GetScript("OnClick")==click,"class text and native click script preserved")
 row:GetScript("OnClick")(row,"LeftButton")
 local width,height=panel:GetSize();panel:SetScale(.75);module.refresh()
 assert(panel:GetWidth()==width and panel:GetHeight()==height,"scale does not rewrite native dimensions")
 panel:SetScale(1)
end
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
local headerArt=header:CreateTexture(nil,"OVERLAY");headerArt:SetTexture("bronze");headerArt.alphaWriteRefused=alphaRefusal
local foreignSibling=CreateFrame("Frame",nil,LFGBrowseFrame)
foreignSibling:SetBackdrop({bgFile="foreign"});local foreignBG=foreignSibling:GetBackdrop()
if skin then
 module.refresh()
 revised(suppressed(headerArt) and cover(header,true),"source-verified owned header")
 if os.getenv("LFGHISB_INITIAL")~="1" and os.getenv("LFGHISB_PREHARMONY")~="1"and(not harmonyCase or harmonyCase=="header")then
  local layer,sub=cover(header,true):GetDrawLayer()
  assert(layer=="OVERLAY"and sub==7,"upper header cover preserves source masking layer")
  for _,pane in ipairs({panel.groups,panel.players})do
   local rule;for _,t in ipairs({pane.header:GetRegions()})do if t:GetHeight()==1 and t:GetDrawLayer()=="BORDER"then rule=t end end
   assert(rule and rule:IsShown(),"owned pane heading separator")
  end
 end
 assert(foreignSibling:GetBackdrop()==foreignBG and not host(foreignSibling),"unknown host sibling untouched")
 local late=CreateFrame("Button",nil,panel,"UIPanelButtonTemplate")
 late.label:SetText("Late owned control")
 local click=function()return "native",nil,7 end;late:SetScript("OnClick",click)
 app.Gamepad:RegisterControl(late,"Late")
 assert((host(late)or late.euiButton)and late:GetScript("OnClick")==click)
 local edge=CreateFrame("Frame",nil,panel)
 edge:SetBackdrop({bgFile="",edgeFile="edge",edgeSize=1})
 edge:CreateTexture(nil,"BACKGROUND"):SetTexture("edge")
 local legitimate=CreateFrame("Button",nil,edge,"UIPanelButtonTemplate")
 app.Gamepad:RegisterControl(edge,"Late owned edge container")
 revised(not cover(edge)and not host(edge),"edge-only container is not an opaque panel")
 assert(host(legitimate)or legitimate.euiButton,"legitimate child remains discoverable")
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
 assert(host(deferred)or deferred.euiButton,"combat recovery styles owned nonprotected child")
 panel.details:SetParent(UIParent);module.refresh()
 revised(cover(panel.details),"detached owned detail cover")
 local n=objects;enabled=false;module.refresh()
 if cover(panel)then assert(not cover(panel):IsShown(),"disabled matte cover hidden")end
 if hiddenFallback then assert(not hiddenFallback:IsShown()and foreignFallback:IsShown(),"disable preserves original hidden and foreign visibility")end
 if creationChecks then
  assert(not creationMask(LFGListingFrame):IsShown(),"disabled creation mask hidden")
  for _,b in ipairs(LFGListingFrame.CategoryView.CategoryButtons)do
   assert(not creationPlate(b):IsShown(),"disabled category matte hidden")
   for _,t in ipairs({b:GetRegions()})do
    if t.gradient and t:GetDrawLayer()=="BACKGROUND"then assert(t:GetAlpha()==1 and t:IsShown(),"source creation gradients restored")end
   end
  end
 end
 assert(headerArt:GetAlpha()==1 and headerArt:IsShown(),"disable restores tracked chrome and fallback visibility")
 enabled=true;module.refresh()
 assert((not cover(panel)or cover(panel):IsShown())and suppressed(headerArt) and objects==n,"reenable reuses cosmetics")
 if creationChecks then
  for _,b in ipairs(LFGListingFrame.CategoryView.CategoryButtons)do
   assert(creationPlate(b):IsShown())
   for _,t in ipairs({b:GetRegions()})do
    if t.gradient and t:GetDrawLayer()=="BACKGROUND"then assert(suppressed(t),"reenable suppresses source gradients again")end
   end
  end
 end
 for _,alpha in ipairs({0,.25,.5,.92,1})do
  panelAlpha=alpha;module.refresh()
  revised(cover(panel)and cover(panel).colorTexture[4]==1,"native mask opacity independent of translucent EUI token")
 end
 panelAlpha=.92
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
metric("who_open_1000",1000,function()who:Hide();who:Show()end)
metric("raid_open_1000",1000,function()app.RaidComp:Show()end)
metric("dropdown_open_1000",1000,function(i)dropdowns[(i-1)%#dropdowns+1]:GenerateMenu()end)
metric("list_refresh_1000",1000,function()panel.groups:SetListings(entries,true)end)
metric("player_refresh_1000",1000,function()panel.players:SetListings(entries,true)end)
local large={}
for i=1,1000 do large[i]={id=i,name="Large player "..i,level=i%60+1,class="WARRIOR",activity="Dungeon",isGroup=false,roles={TANK=true}}end
metric("large_refresh_1000",1000,function()panel.groups:SetListings(large,true)end)
panel.groups:SetListings(entries,true)
metric("filter_1000",1000,function(i)
 local settings={minLevel=1,maxLevel=i%2==0 and 60 or 30}
 local prepared=app.Filters.Prepare(settings);local filtered={}
 for _,entry in ipairs(entries)do if app.Filters.Matches(entry,settings,prepared)then filtered[#filtered+1]=entry end end
 assert(#filtered==(i%2==0 and 20 or 0),"native filtering contract unchanged")
 panel.players:SetListings(filtered,true)
end)
metric("filter_border_state_1000",1000,function(i)
 local selected=i%3==0 and true or (i%3==1 and false or nil)
 for _,f in ipairs(filterButtons)do nativeFilter.paint(f,selected)end
end)
panel.players:SetListings(entries,true)
metric("creation_refresh_1000",1000,function()app.CreateListing:Refresh()end)
metric("category_navigation_1000",1000,function(i)
 local b=LFGListingFrame.CategoryView.CategoryButtons[(i-1)%5+1];b:GetScript("OnClick")()
 LFGListingFrame.CategoryView:Hide();LFGListingFrame.CategoryView:Show()
end)
metric("navigation_1000",1000,function(i)LFGParentFrame.BrowsingTab:SetChecked(i%2==0)end)
metric("theme_100",100,function(i)
 accent=(i%2==0)and .8 or .4
 if skin then for _,fn in ipairs(looks)do fn()end end
end)
local function mixed(i)
 app.Options:Show(i%2==0 and "features"or"appearance")
 app.RaidComp:Show()
 panel.groups:SetListings(entries,true)
 dropdowns[(i-1)%#dropdowns+1]:GenerateMenu()
 if i%5==0 then who:Hide();who:Show()end
end
for i=1,20 do mixed(i)end
collectgarbage("collect")
local warm={objects,textures,fonts,hooks,collectgarbage("count")}
metric("mixed_5000",5000,mixed)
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
print("FRAMES "..#MOCK.frames)
assert(LFGEnhancedCharacterDB.options.theme==(os.getenv("LFGHISB_THEME")or"original"),"skin never changes native theme preference")
print("PASS actual source lifecycle stress and bounded resource usage")
-- Separate long creation/theme lifecycle, including a late pooled category.
local categories=LFGListingFrame.CategoryView.CategoryButtons
local lateCategory=CreateFrame("Button",nil,LFGListingFrame.CategoryView,"UIPanelButtonTemplate")
local lateCaption=lateCategory.label;lateCaption:SetText("Late category")
lateCategory.GetFontString=function()return lateCaption end
lateCategory.GetText=function()return lateCaption:GetText()end
lateCategory.SetText=function(_,t)lateCaption:SetText(t)end
lateCategory.Icon=lateCategory:CreateTexture(nil,"ARTWORK");lateCategory.Icon:SetAtlas("late-category")
lateCategory.Cover=lateCategory:CreateTexture(nil,"BORDER");lateCategory.HighlightTexture=lateCategory:CreateTexture(nil,"HIGHLIGHT")
categories[#categories+1]=lateCategory
app.CreateListing:Refresh()
if creationChecks then assert(creationPlate(lateCategory),"late category styles at completed refresh")end
for i=1,20 do app.CreateListing:Refresh()end
collectgarbage("collect");local settled=collectgarbage("count")
local counts={objects,textures,fonts,hooks}
for i=1,5000 do
 app.CreateListing:Refresh()
 if i%3==0 then LFGListingFrame.CategoryView:Hide();LFGListingFrame.CategoryView:Show()end
 if skin and i%100==0 then for _,fn in ipairs(looks)do fn()end end
end
collectgarbage("collect")
assert(objects==counts[1]and textures==counts[2]and fonts==counts[3]and hooks==counts[4],"creation mixed stress has no UI/hook growth")
assert(math.abs(collectgarbage("count")-settled)<4,"creation mixed settled memory bounded")
print(string.format("CREATION_STRESS cycles=5000 extra_objects=0 extra_hooks=0 settled_KiB=%.3f",collectgarbage("count")-settled))
if creationChecks then
 table.remove(categories,#categories)
 local foreignHost=CreateFrame("Frame",nil,UIParent);lateCategory:SetParent(foreignHost)
 app.CreateListing:Refresh()
 assert(not creationPlate(lateCategory):IsShown(),"retired/reparented category releases EUI art")
 local labelColor={lateCategory.label:GetTextColor()}
 for i=1,10 do app.CreateListing:Refresh()end
 local r,g,b=lateCategory.label:GetTextColor();assert(r==labelColor[1]and g==labelColor[2]and b==labelColor[3],"foreign category not repeatedly recolored")
 local guarded=CreateFrame("Frame",nil,categories[1]);local backdrop={edgeFile={secret=true},edgeSize=8}
 guarded:SetAllPoints(categories[1]);guarded:SetBackdrop(backdrop)
 app.CreateListing:Refresh();assert(guarded:GetBackdrop()==backdrop,"secret backdrop identity stays untouched")
end
assert(#errors==0,table.concat(errors,"\n"))
if skin then
 for _,f in ipairs(MOCK.frames)do
  if f.euiDecoration then assert(not host(f),"public primitive decoration never becomes a content panel")end
 end
end
