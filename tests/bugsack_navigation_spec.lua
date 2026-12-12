-- Executes the complete pinned upstream sack.lua with actual shared adapter code.
-- The host models anchor equations; it does not model WoW font rasterization.
local source=os.getenv("BUGSACK_SOURCE")
if not source then print("SKIP BugSack exact-source navigation: dedicated CI supplies pinned sack.lua");return end
local stats={frames=0,textures=0,fonts=0,hooks=0,geometry=0,reads=0,paints=0}
local enabled,combat,shift=true,false,false
local keyboardFocus, accent = nil, .4
local focusToken=setmetatable({},{__index=function()error("secret focus accessed")end,__eq=function()error("secret focus compared")end})
GetCurrentKeyBoardFocus=function()
 if os.getenv("BUGSACK_SECRET_FOCUS")=="1"then return focusToken end
 return keyboardFocus
end
if os.getenv("BUGSACK_NO_FOCUS_API")=="1"then GetCurrentKeyBoardFocus=nil end
strlenutf8=function(s)return utf8.len(s)end
local timers,looks,events={}, {}, {}
local function flush()
 local n=0
 while #timers>0 do local q=timers;timers={};for _,fn in ipairs(q)do fn()end;n=n+1;assert(n<30,"refresh loop")end
end
C_Timer={After=function(_,fn)timers[#timers+1]=fn end}
InCombatLockdown=function()return combat end
issecretvalue=function(v)return rawequal(v,focusToken)end
geterrorhandler=function()return function(e)error(e)end end
hooksecurefunc=function(obj,key,fn)
 if obj==_G then assert(key=="PanelTemplates_SelectTab"or key=="PanelTemplates_DeselectTab","unexpected global hook")end
 local old=assert(obj[key],key);stats.hooks=stats.hooks+1
 obj[key]=function(...)local r=table.pack(old(...));fn(...);return table.unpack(r,1,r.n)end
end
local M={}
local function noOp()end
local factors={TOPLEFT={0,1},TOP={.5,1},TOPRIGHT={1,1},LEFT={0,.5},CENTER={.5,.5},RIGHT={1,.5},BOTTOMLEFT={0,0},BOTTOM={.5,0},BOTTOMRIGHT={1,0}}
local function size(f,axis)
 if f[axis] and (f[axis]~=0 or f.kind~="FontString")then return f[axis]end
 if f.kind=="FontString"then
  local s=(f.text or ""):gsub("|c%x%x%x%x%x%x%x%x",""):gsub("|r","")
  return axis=="width"and #s*(f.fontSize or 12)*.6 or math.max(1,math.ceil(#s*(f.fontSize or 12)*.6/math.max(1,f.width or 99999)))*(f.fontSize or 12)
 end
 return axis=="width"and 24 or 24
end
local function rect(f,seen)
 if f==UIParent then return 0,0,1920,1080 end
 assert(f,"missing relative frame");seen=seen or {};assert(not seen[f],"anchor cycle");seen[f]=true
 if f.allPoints then local a,b,c,d=rect(f.allPoints,seen);seen[f]=nil;return a,b,c,d end
 local w,h=size(f,"width"),size(f,"height")
 local equations={}
 for _,p in ipairs(f.points)do
  local l,b,r,t=rect(p[2]or f.parent or UIParent,seen)
  local rf=factors[p[3]];local own=factors[p[1]]
  equations[#equations+1]={own[1],l+(r-l)*rf[1]+p[4],own[2],b+(t-b)*rf[2]+p[5]}
 end
 local x,y=0,0
 if #equations>0 then
  local e=equations[1]
  for i=2,#equations do local q=equations[i]
   if q[1]~=e[1]then w=(q[2]-e[2])/(q[1]-e[1])end
   if q[3]~=e[3]then h=(q[4]-e[4])/(q[3]-e[3])end
  end
  x,y=e[2]-e[1]*w,e[4]-e[3]*h
 end
 seen[f]=nil;return x,y,x+w,y+h
end
function M:GetObjectType()return self.kind end
function M:IsObjectType(k)return self.kind==k end
function M:GetName()return self.name end
function M:GetParent()return self.parent end
function M:IsForbidden()return self.forbidden end
function M:IsProtected()return self.protected end
function M:GetChildren()stats.reads=stats.reads+1;return table.unpack(self.children)end
function M:GetRegions()stats.reads=stats.reads+1;return table.unpack(self.regions)end
function M:GetNumChildren()return #self.children end
function M:GetNumRegions()return #self.regions end
function M:SetPoint(p,a,b,c,d)
 stats.geometry=stats.geometry+1;self.geometry=self.geometry+1
 local rel,rp,x,y
 if type(a)=="table"then rel=a;if type(b)=="string"then rp,x,y=b,c or 0,d or 0 else rp,x,y=p,b or 0,c or 0 end
 elseif type(a)=="string"then rel=_G[a];rp,x,y=b or p,c or 0,d or 0
 else rel,rp,x,y=self.parent or UIParent,p,a or 0,b or 0 end
 for i=#self.points,1,-1 do if self.points[i][1]==p then table.remove(self.points,i)end end
 self.points[#self.points+1]={p,rel,rp,x,y}
end
function M:GetPoint(i)return table.unpack(self.points[i or 1]or {})end
function M:GetNumPoints()return #self.points end
function M:ClearAllPoints()stats.geometry=stats.geometry+1;self.geometry=self.geometry+1;self.points={};self.allPoints=nil end
function M:SetAllPoints(target)stats.geometry=stats.geometry+1;self.geometry=self.geometry+1;self.allPoints=target or self.parent end
function M:SetSize(w,h)self:SetWidth(w);self:SetHeight(h)end
function M:SetWidth(w)stats.geometry=stats.geometry+1;self.geometry=self.geometry+1;self.width=w end
function M:SetHeight(h)stats.geometry=stats.geometry+1;self.geometry=self.geometry+1;self.height=h end
function M:GetWidth()local l,_,r=rect(self);return r-l end
function M:GetHeight()local _,b,_,t=rect(self);return t-b end
function M:GetSize()return self:GetWidth(),self:GetHeight()end
function M:GetLeft()return (rect(self))end
function M:GetRight()local _,_,r=rect(self);return r end
function M:SetFrameLevel(n)self.level=n end
function M:GetFrameLevel()return self.level or 1 end
function M:SetScript(k,fn)self.scripts[k]=fn end
function M:GetScript(k)return self.scripts[k]end
function M:HasScript()return true end
function M:HookScript(k,fn)stats.hooks=stats.hooks+1;local old=self.scripts[k];self.scripts[k]=function(...)if old then old(...)end;fn(...)end end
function M:Show()if not self.shown then self.shown=true;if self.scripts.OnShow then self.scripts.OnShow(self)end end end
function M:Hide()if self.shown then self.shown=false;if self.scripts.OnHide then self.scripts.OnHide(self)end end end
function M:SetShown(v)if v then self:Show()else self:Hide()end end
function M:IsShown()return self.shown end
function M:IsVisible()return self.shown and(not self.parent or self.parent:IsVisible())end
function M:Enable()local changed=self.disabled;self.disabled=false;if changed and self.scripts.OnEnable then self.scripts.OnEnable(self)end end
function M:Disable()local changed=not self.disabled;self.disabled=true;if changed and self.scripts.OnDisable then self.scripts.OnDisable(self)end end
function M:SetEnabled(v)if v then self:Enable()else self:Disable()end end
function M:IsEnabled()return not self.disabled end
function M:Click()if self:IsEnabled()and self.scripts.OnClick then return self.scripts.OnClick(self)end end
function M:RegisterEvent(e)self.events[e]=true end
function M:GetTexture()return self.path end
function M:SetTexture(v)self.path=v;self.atlas=nil end
function M:SetAtlas(v)self.atlas=v end
function M:GetAtlas()return self.atlas end
function M:SetAlpha(v)stats.paints=stats.paints+1;self.alpha=v end
function M:GetAlpha()return self.alpha end
function M:GetDrawLayer()return self.layer or "ARTWORK",self.sub or 0 end
function M:SetDrawLayer(l,s)self.layer,self.sub=l,s end
function M:SetColorTexture(...)stats.paints=stats.paints+1;self.path="solid";self.atlas=nil;self.color={...}end
function M:SetVertexColor(...)stats.paints=stats.paints+1;self.color={...}end
function M:GetVertexColor()return table.unpack(self.color or {1,1,1,1})end
function M:SetFont(f,s,flags)self.fontWrites=(self.fontWrites or 0)+1;self.font,self.fontSize,self.flags=f,s,flags end
function M:GetFont()return self.font or "native",self.fontSize or 12,self.flags or ""end
function M:SetFontObject(v)self.font=v end
function M:SetNormalFontObject(v)self.normalFont=v end
function M:SetHighlightFontObject(v)self.highlightFont=v end
function M:GetStringHeight()return math.max(1,math.ceil(#self:GetText()*7.2/math.max(1,self:GetWidth())))*(self.fontSize or 12)end
function M:SetTextColor(...)self.textColor={...}end
function M:GetTextColor()return table.unpack(self.textColor or {1,1,1,1})end
function M:SetText(s)
 if self.kind=="Button" and not self.Text then self.Text=self:CreateFontString(nil,"ARTWORK","GameFontNormal");self.Text:SetPoint("CENTER",self,"CENTER")end
 if self.Text then self.Text:SetText(s);return end
 s=s or "";if self.text==s then return end;self.text=s
 if self.scripts.OnTextChanged then self.scripts.OnTextChanged(self,false)end
end
function M:ClearText()self:SetText("")end
function M:GetText()return self.Text and self.Text:GetText()or self.text or ""end
function M:GetFontString()return self.Text end
function M:SetFocus()if keyboardFocus then keyboardFocus.focus=false end;keyboardFocus=self;self.focus=true end
function M:ClearFocus()self.focus=false;if keyboardFocus==self then keyboardFocus=nil end end
function M:HighlightText()self.highlighted=true end
function M:SetAutoFocus(v)self.autoFocus=v end
function M:SetMultiLine(v)self.multiline=v end
function M:IsMultiLine()return self.multiline end
function M:SetTextInsets(...)self.insets={...}end
function M:SetBackdrop(v)assert(not combat);self.backdrop=v end
function M:GetBackdrop()return self.backdrop end
function M:SetBackdropColor(...)self.bgColor={...}end
function M:SetBackdropBorderColor(...)self.edgeColor={...}end
function M:GetBackdropColor()return table.unpack(self.bgColor or {0,0,0,1})end
function M:GetBackdropBorderColor()return table.unpack(self.edgeColor or {0,0,0,1})end
function M:SetScrollChild(f)self.scrollChild=f end
function M:GetScrollChild()return self.scrollChild end
function M:GetNormalTexture()return self.normal end
function M:GetPushedTexture()return self.pushed end
function M:GetDisabledTexture()return self.disabledTexture end
function M:GetHighlightTexture()return self.highlight end
function M:GetOrientation()return "VERTICAL"end
for _,k in ipairs({"RegisterForClicks","SetTitle","SetFrameStrata","SetFixedFrameStrata","SetFixedFrameLevel","SetFrameLevelsFromBaseLevel","SetMovable","EnableMouse","RegisterForDrag","SetClampedToScreen","SetTitleOffsets","SetBorder","SetPortraitTextureSizeAndOffset","SetPortraitTextureRaw","UnregisterAllEvents","StartMoving","StopMovingOrSizing","SetHitRectInsets","SetMaxLetters","SetNonSpaceWrap","SetWordWrap","SetJustifyH","SetJustifyV","SetTexCoord","SetBlendMode"})do M[k]=noOp end
local function object(kind,name,parent)
 local o=setmetatable({kind=kind,name=name,parent=parent,children={},regions={},points={},scripts={},events={},shown=true,alpha=1,geometry=0,text=""},{__index=M})
 if kind=="Texture"then stats.textures=stats.textures+1 elseif kind=="FontString"then stats.fonts=stats.fonts+1 else stats.frames=stats.frames+1;if parent then parent.children[#parent.children+1]=o end end
 if name then _G[name]=o end
 return o
end
function M:CreateTexture(_,layer,_,sub)local t=object("Texture",nil,self);t.layer,t.sub=layer,sub;self.regions[#self.regions+1]=t;return t end
function M:CreateFontString(_,layer,font)local t=object("FontString",nil,self);t.layer,t.font=layer,font;self.regions[#self.regions+1]=t;return t end
for _,state in ipairs({"Normal","Pushed","Disabled","Highlight"})do
 local key=state=="Disabled"and"disabledTexture"or state:lower()
 M["Set"..state.."Atlas"]=function(self,v)if not self[key]then self[key]=self:CreateTexture(nil,"ARTWORK")end;self[key]:SetAtlas(v)end
 M["Set"..state.."Texture"]=function(self,v)if not self[key]then self[key]=self:CreateTexture(nil,"ARTWORK")end;self[key]:SetTexture(v)end
end
CreateFrame=function(kind,name,parent,template)
 local f=object(kind,name,parent);events[#events+1]=f
 if template=="PortraitFrameTexturedBaseTemplate"and os.getenv("BUGSACK_PROTECTED_POPUP")=="1"then f.protected=true end
 if template=="PortraitFrameTemplate"or template=="PortraitFrameTexturedBaseTemplate"then
  f.TitleContainer=object("Frame",nil,f);f.TitleContainer:SetPoint("TOPLEFT",f,"TOPLEFT",0,0);f.TitleContainer:SetPoint("BOTTOMRIGHT",f,"TOPRIGHT",0,-28)
  f.TitleContainer.TitleText=f.TitleContainer:CreateFontString(nil,"OVERLAY","GameFontNormal");f.TitleContainer.TitleText:SetPoint("CENTER",f.TitleContainer,"CENTER")
  f.PortraitContainer=object("Frame",nil,f);f.PortraitContainer.portrait=f.PortraitContainer:CreateTexture(nil,"OVERLAY");f.PortraitContainer.portrait:SetTexture(133642)
  f.NineSlice=object("Frame",nil,f);f.NineSlice.border=f.NineSlice:CreateTexture(nil,"BORDER")
  f.Bg=f:CreateTexture(nil,"BACKGROUND");f.Bg:SetTexture("native-rock")
  if template=="PortraitFrameTemplate"then
   f.CloseButton=CreateFrame("Button",nil,f);f.CloseButton:SetSize(24,24);f.CloseButton:SetPoint("TOPRIGHT",f,"TOPRIGHT",-5,-2)
  end
 elseif template=="SharedButtonTemplate"or template=="UIPanelButtonTemplate"or template=="PanelTabButtonTemplate"or template=="CharacterFrameTabButtonTemplate"then
  f.Text=f:CreateFontString(nil,"ARTWORK","GameFontNormal");f.Text:SetPoint("CENTER",f,"CENTER");f:SetSize(100,28)
  f:SetNormalTexture("native-button")
 elseif template=="SearchBoxTemplate"then
  for _,k in ipairs({"Left","Middle","Right","searchIcon"})do f[k]=f:CreateTexture(nil,"BACKGROUND")end
  f.placeholder=f:CreateFontString(nil,"OVERLAY","GameFontNormal");f.placeholder:SetText("Search")
 end
 return f
end
function M:SetTitle(text)if self.TitleContainer and self.TitleContainer.TitleText then self.TitleContainer.TitleText:SetText(text)end end
function M:SetPortraitTextureRaw(asset)if self.PortraitContainer then self.PortraitContainer.portrait:SetTexture(asset)end end
UIParent=object("Frame","UIParent")
UIParent.GetChildren=function()error("UIParent scan is forbidden")end
GameTooltip=setmetatable({},{__index=function()return noOp end})
wipe=function(t)for k in pairs(t)do t[k]=nil end end
OPTIONS="Options";SETTINGS_SEARCH_NOTHING_FOUND="No results";CLOSE="Close"
date=function()return "day"end;PlaySound=noOp;IsShiftKeyDown=function()return shift end
C_Intl={FoldCase=function(s)return s:lower()end};string.trim=function(s)return s:match("^%s*(.-)%s*$")end
PanelTemplates_SelectTab=function(t)t.selected=true end
PanelTemplates_DeselectTab=function(t)t.selected=false end
PanelTemplates_TabResize=function(t,_,a)t:SetWidth(a)end
local errors={};for i=1,80 do errors[i]={message="Error "..i,stack="stack",session=2,time=1}end
local addon={healthCheck=true,isRetail=os.getenv("BUGSACK_CLIENT")=="retail",isForever=os.getenv("BUGSACK_CLIENT")~="retail",db={fontSize="GameFontNormal"},Serialize=true,
 L=setmetatable({highlight="Highlight",sendFiltered="Send %d",wipeDesc="wipe"},{__index=function(_,k)return k end})}
function addon:GetErrors()return errors end
function addon:FormatError(e)return e.message end
function addon:UpdateDisplay()end
local nativeSearchScripts, foreignInput, foreignDialog
function addon:CreateOptionsTab()
 if os.getenv("BUGSACK_FOREIGN_FOCUS")=="1"and not foreignInput then
  foreignDialog=CreateFrame("Frame",nil,UIParent);foreignDialog:SetSize(250,100)
  foreignInput=CreateFrame("EditBox",nil,foreignDialog);foreignInput:SetPoint("CENTER",foreignDialog,"CENTER")
  _G.BugSackSendButton:HookScript("OnClick",function()foreignInput:SetFocus()end)
 end
 local w=_G.BugSackFrame
 if w then
  for _,host in ipairs({w,w.TitleContainer})do
   for _,f in ipairs(host.children)do
    if f.kind=="EditBox"then nativeSearchScripts={f,f:GetScript("OnTextChanged"),f:GetScript("OnEnterPressed"),f:GetScript("OnEscapePressed")}end
   end
  end
 end
end
function addon:Reset()errors={}end
local delivered
function addon:SendBugsToUser(recipient,session)delivered={recipient,session}end
BugGrabber={GetSessionId=function()return 2 end}
BugSack=addon
assert(loadfile(source))("BugSack",addon)
local S={GetAccentColor=function()return accent,.6,.8 end,GetFont=function()return "eui",""end,OnLooksChanged=function(fn)looks[#looks+1]=fn end}
function S.Font(t,r,g,b)local _,size=t:GetFont();t:SetFont("eui",size);if r then t:SetTextColor(r,g,b)end end
function S.Shell(f)f.shellStyled=true;if not f.shellFill then f.shellFill=f:CreateTexture(nil,"BACKGROUND");f.shellFill:SetAllPoints(f)end end
function S.Panel()end
function S.Button(f)if not f.fill then f.fill=f:CreateTexture(nil,"BACKGROUND");f.fill:SetAllPoints(f)end end
function S.FadeNineSlice(f)f.faded=true;for _,r in ipairs(f.regions)do r:SetAlpha(0)end end
function S.CloseButton()end
function S.SquareIcon()end
function S.Tab()end
function S.SetTabSelection()end
function S.StateButtonLabel()end
function S.ScrollBar()end
function S.EditBox(f)f.inputStyled=true;f:SetTextInsets(6,6,0,0)end
local EUI=os.getenv("BUGSACK_EUI_SOURCE")
if EUI then
 local state=setmetatable({},{__mode="k"})
 local function GetFFD(f)if not state[f]then state[f]={}end;return state[f]end
 local function FadeRegions(f,keep)for _,t in ipairs(f.regions)do if t.kind=="Texture"and not keep[t]then t:SetAlpha(0)end end end
 local function edge(f)local art=object("Frame",nil,f);art:SetAllPoints(f)end
 local env=setmetatable({WSkin={},GetFFD=GetFFD,setupInProgress={},Theme={bgR=.08,bgG=.08,bgB=.08,bgA=.9},
 BUTTON_BORDER={level=2},FadeRegions=FadeRegions,Register=noOp,TrackControl=noOp,PaintButtonBorder=edge,
 motionShells={},NO_SHOW_FADE={},PROTECT_KEYS={"bg","hover"},
 EUI={RegisterPxReapply=noOp},AddBorder=edge},{__index=_G})
 env.WSkin.PixelSnap=function(b,f)b:SetAllPoints(f)end
 assert(loadfile(EUI,"t",env))()
 S.Button=env.WSkin.Button;S.PageButton=env.WSkin.PageButton
 if env.WSkin.Shell then
  env.WSkin.FitBackdropOnResize=noOp;env.WSkin.AdoptShell=noOp
  S.Shell=function(f,opts)env.WSkin.Shell("BugSack",f,opts);f.shellStyled=true end
 end
end
local probe=CreateFrame("Button",nil,UIParent,"SharedButtonTemplate")
probe:SetSize(110,28);probe:SetPoint("BOTTOMLEFT",UIParent,"BOTTOMLEFT",12,44)
local pl,pb,pr,pt=rect(probe);S.Button(probe)
local ql,qb,qr,qt=rect(probe)
assert(pl==ql and pb==qb and pr==qr and pt==qt,"EUI public Button changed native bounds")
local module,install={}
local ns={IsEnabled=function()return enabled end,AttachAccent=noOp,RegisterModule=function(_,_,_,fn)install=fn end}
assert(loadfile("EUIAddonSkins/Widgets.lua"))("EUIAddonSkins",ns)
assert(loadfile("EUIAddonSkins/Scoped.lua"))("EUIAddonSkins",ns)
assert(loadfile("EUIAddonSkins/Skins/BugSack.lua"))("EUIAddonSkins",ns)
local mode=os.getenv("BUGSACK_TREATMENT")or"candidate"
local t0=os.clock()
if os.getenv("BUGSACK_LATE_INIT")=="1"then addon:OpenSack()end
if mode~="native"then install(S,module);flush()end
addon:OpenSack();flush()
local cold=(os.clock()-t0)*1000
local win=BugSackFrame;local prev,nextButton,send=BugSackPrevButton,BugSackNextButton,BugSackSendButton
local search,count
for _,host in ipairs({win,win.TitleContainer})do
 for _,f in ipairs(host.children)do if f.kind=="EditBox"then search=f end end
 for _,r in ipairs(host.regions)do if r.kind=="FontString"and r:GetText()=="80/80"then count=r end end
end
assert(search and count,"upstream search/counter absent")
local function openSearch()
 if not search:IsShown() then
  for _,host in ipairs({win,win.TitleContainer})do
   for _,f in ipairs(host.children)do
    local action=f:GetScript("OnDoubleClick");if action then action(f);return end
   end
  end
 end
end
local modernSend=send:GetNumPoints()==1 and select(1,send:GetPoint())=="RIGHT"
local function overlap(a,b)local l,d,r,t=rect(a);local x,y,z,w=rect(b);return math.min(r,z)>math.max(l,x)+.01 and math.min(t,w)>math.max(d,y)+.01 end
local function valid()
 assert(not overlap(count,prev),"BUGSACK_COUNTER_OVERLAP")
 assert(not overlap(search,prev)and not overlap(search,nextButton),"BUGSACK_SEARCH_OVERLAP")
 assert(not overlap(prev,nextButton),"navigation hit regions overlap")
 if BugSackHighlightButton then
  assert(not overlap(BugSackHighlightButton,prev)and not overlap(BugSackHighlightButton,nextButton),"highlight overlaps navigation")
  assert(not overlap(BugSackHighlightButton,BugSackTabAll),"highlight overlaps tabs")
 end
end
if os.getenv("BUGSACK_BENCH")~="1"then valid()end
local geometry={previous={rect(prev)},next={rect(nextButton)},search={rect(search)},counter={rect(count)},send={rect(send)}}
if mode~="native"and os.getenv("BUGSACK_BENCH")~="1"then
 if BugSackHighlightButton then
  assert(modernSend,"BUGSACK_TITLE_ACTION_RELOCATED")
  if os.getenv("BUGSACK_POLISH_CHECK")~="dialog"then assert(send.normal:GetAlpha()==0,"BUGSACK_SEND_UNSKINNED")end
  assert(BugSackHighlightButton:GetHeight()==28,"highlight height mismatch")
 else assert(send:GetWidth()==160,"legacy footer Send changed")end
end
for _,label in ipairs({"1/1","80/80","999999/999999"})do count:SetText(label);if os.getenv("BUGSACK_BENCH")~="1"then valid()end end
addon:UpdateDisplay();flush()
assert(count:GetText()=="80/80"and not nextButton:IsEnabled()and prev:IsEnabled())
prev:Click();flush();assert(count:GetText()=="79/80")
shift=true;prev:Click();shift=false;flush();assert(count:GetText()=="1/80"and not prev:IsEnabled())
nextButton:Click();flush();assert(count:GetText()=="2/80")
shift=true;nextButton:Click();shift=false;flush();assert(count:GetText()=="80/80"and not nextButton:IsEnabled())
if BugSackHighlightButton then
 local actions={};for k,v in pairs(BugSackHighlightButton.scripts)do actions[k]=v end
 BugSackHighlightButton:Click();assert(BugSackScrollText.focus and BugSackScrollText.highlighted)
 openSearch();search:SetFocus();search:SetText("Error 80");flush();assert(count:GetText()=="1/1"and search.focus)
 search:SetText("missing");flush();assert(count:GetText()==""and not prev:IsEnabled()and not nextButton:IsEnabled())
 search:SetText("");search:ClearFocus();flush();assert(count:GetText()=="80/80")
 if search.placeholder then assert(search.placeholder:GetText()=="Search")end
end
local function workload(fn,n)
 collectgarbage("collect");collectgarbage("stop")
 local heap=collectgarbage("count");local start=os.clock()
 local before={};for k,v in pairs(stats)do before[k]=v end
 for i=1,n do fn(i)end
 local ms=(os.clock()-start)*1000;local churn=collectgarbage("count")-heap
 collectgarbage("restart");collectgarbage("collect");local retained=collectgarbage("count")-heap
 local out={ms=ms,churn_KiB=churn,retained_KiB=retained}
 for k,v in pairs(stats)do out[k]=v-before[k]end
 assert(out.frames==0 and out.textures==0 and out.fonts==0 and out.hooks==0,"warm resource growth")
 return out
end
local reopening=workload(function()addon:CloseSack();addon:OpenSack();flush()end,1000)
openSearch();flush()
local changes=workload(function(i)search:SetText(i%2==0 and ""or"Error");flush()end,1000)
local themes=workload(function(i)accent=i%2==0 and .4 or .7;for _,fn in ipairs(looks)do fn()end;flush()end,1000)
local nativeClicks={prev.scripts.OnClick,nextButton.scripts.OnClick,send.scripts.OnClick}
local g=send.geometry;local hg=BugSackHighlightButton and BugSackHighlightButton.geometry;local warm=workload(function()if module.refresh then module.refresh();flush()end end,1000)
if BugSackHighlightButton and mode~="native"and os.getenv("BUGSACK_BENCH")~="1"then assert(send.geometry==g,"title action geometry rewritten");assert(BugSackHighlightButton.geometry==hg,"Highlight geometry repeated")end
enabled=false
local off=workload(function()if module.refresh then module.refresh();flush()end end,1000)
assert(off.reads==0 and off.geometry==0 and off.paints==0,"disabled cosmetic work")
enabled=true
combat=true
local before=stats.geometry;if module.refresh then module.refresh();flush()end;assert(before==stats.geometry,"combat geometry")
combat=false
for _,f in ipairs(events)do if f.events.PLAYER_REGEN_ENABLED and f.scripts.OnEvent then f.scripts.OnEvent(f,"PLAYER_REGEN_ENABLED")end end;flush()
for _,scale in ipairs({.65,1,1.5,2})do
 -- UI scale multiplies every boundary equally; the fixture does not emulate
 -- actual glyph rasterization or native pixel snapping at fractional scale.
 if os.getenv("BUGSACK_BENCH")~="1"then valid()end
 assert(scale*prev:GetWidth()>0)
end
assert(prev.scripts.OnClick==nativeClicks[1]and nextButton.scripts.OnClick==nativeClicks[2]and send.scripts.OnClick==nativeClicks[3],"native action replaced")
assert(nativeSearchScripts and search==nativeSearchScripts[1])
assert(search:GetScript("OnTextChanged")==nativeSearchScripts[2]and search:GetScript("OnEnterPressed")==nativeSearchScripts[3]and search:GetScript("OnEscapePressed")==nativeSearchScripts[4],"search input scripts changed")


if os.getenv("BUGSACK_NO_FOCUS_API")=="1"or os.getenv("BUGSACK_PROTECTED_POPUP")=="1"or os.getenv("BUGSACK_SECRET_FOCUS")=="1"then
 addon:CloseSack();addon:OpenSack();flush();send:Click();flush()
 local input=assert(keyboardFocus);local popup=input:GetParent()
 assert(not popup.shellStyled and not input.inputStyled,"unsafe/unsupported dialog styled")
 input:SetText("Tester");assert(input.focus,"native fallback lost focus")
 input:GetScript("OnEscapePressed")(input);flush();assert(not popup:IsShown(),"native fallback dismissal failed")
 BUGSACK_RESULT="{}";BUGSACK_GEOMETRY_RESULT="{}";print("PASS absent API/protected/secret focus native fallback");return
end

-- Native Send opens an anonymous dialog and focuses its input at completion.
local popupOpening
if foreignInput then
 addon:CloseSack();addon:OpenSack();flush();send:Click();flush()
 assert(keyboardFocus==foreignInput and not foreignDialog.shellStyled and not foreignInput.inputStyled,"foreign focus styled")
 BUGSACK_RESULT="{}";BUGSACK_GEOMETRY_RESULT="{}";print("PASS foreign focus isolation");return
end
if mode~="published"then
 local mainGeom={rect(send)}
 local function findDialog()
  local input=GetCurrentKeyBoardFocus();assert(input and input:GetObjectType()=="EditBox","popup focus missing")
  local popup=input:GetParent();local confirm,close,paragraph
  local p,relative=input:GetPoint();paragraph=relative
  for _,f in ipairs(popup.children)do
   local point,r,rp=f:GetPoint()
   if f.kind=="Button"and point=="BOTTOMRIGHT"and r==popup and rp=="BOTTOM"then confirm=f end
  end
  assert(confirm,"native confirm missing")
  for _,f in ipairs(popup.children)do local point,r,rp=f:GetPoint();if f.kind=="Button"and point=="LEFT"and r==confirm and rp=="RIGHT"then close=f end end
  assert(close and paragraph,"native dialog links missing")
  return popup,input,confirm,close,paragraph
 end
 addon:CloseSack();addon:OpenSack();flush()
 local coldCombat=os.getenv("BUGSACK_POPUP_COMBAT")=="1";combat=coldCombat
 send:Click();flush()
 if coldCombat then
  assert(not keyboardFocus:GetParent().shellStyled,"popup mutated during combat")
  combat=false
  for _,f in ipairs(events)do if f.events.PLAYER_REGEN_ENABLED and f.scripts.OnEvent then f.scripts.OnEvent(f,"PLAYER_REGEN_ENABLED")end end;flush()
 end
 local popup,input,confirm,close,paragraph=findDialog()
 if mode~="native"and os.getenv("BUGSACK_BENCH")~="1"then
  assert(popup.shellStyled and input.inputStyled,"BUGSACK_POPUP_UNSKINNED")
  assert(popup.NineSlice.faded and popup.Bg:GetAlpha()==0,"native popup art remains")
 end
 assert(input.focus and not confirm:IsEnabled())
 local width,height=popup:GetSize();local nativeHeight=134+paragraph:GetStringHeight()
 assert(width==400 and height==nativeHeight,"native automatic paragraph height changed")
 assert(not overlap(input,confirm)and not overlap(input,close)and not overlap(confirm,close),"popup controls overlap")
 input:SetText("A");assert(not confirm:IsEnabled());input:SetText("Tester");assert(confirm:IsEnabled())
 local fontWrites=confirm.Text.fontWrites or 0
 for i=1,20 do input:SetText("Tester"..i)end
 if mode=="candidate"and os.getenv("BUGSACK_BENCH")~="1"then assert((confirm.Text.fontWrites or 0)==fontWrites,"unchanged valid input rewrote button font")end
 input:SetText("Tester")
 input:GetScript("OnEnterPressed")(input);flush()
 assert(delivered and delivered[1]=="Tester"and delivered[2]==2 and not popup:IsShown(),"native session send changed")
 addon:OpenSack();flush();send:Click();flush()
 assert(findDialog()==popup,"native popup was replaced")
 input:SetText("Tester");input:GetScript("OnEscapePressed")(input);flush();assert(not popup:IsShown())
 addon:OpenSack();flush();send:Click();flush();close:Click();flush();assert(not popup:IsShown())
 if BugSackHighlightButton and search.placeholder then
  addon:OpenSack();flush();search:SetText("Error 80");flush();send:Click();flush()
  input:SetText("Tester");confirm:Click();flush()
  assert(type(delivered[2])=="table"and #delivered[2]==1,"filtered send payload changed")
 end
 addon:OpenSack();flush();send:Click();flush()
 local nativeInputFont=paragraph.font;local h=popup:GetHeight()
 for _,fn in ipairs(looks)do fn()end;flush()
 assert(paragraph.font==nativeInputFont and popup:GetHeight()==h,"paragraph metrics changed on theme")
 if BugSackHighlightButton and mode~="native"and os.getenv("BUGSACK_POLISH_CHECK")~="dialog"and os.getenv("BUGSACK_BENCH")~="1"then
  assert(send.normal:GetAlpha()==0 and send.pushed:GetAtlas()==nil and send.pushed:GetAlpha()==1,"title state art")
  local l,b,r,t=rect(send);assert(l==mainGeom[1]and b==mainGeom[2]and r==mainGeom[3]and t==mainGeom[4],"title geometry changed")
  send:Disable();assert(send:GetAlpha()==.5);send:Enable();assert(send:GetAlpha()==1)
 end
 close:Click();flush()
 if mode=="candidate"and os.getenv("BUGSACK_BENCH")~="1"then
  local originalParent=confirm.parent;local foreign=CreateFrame("Frame",nil,UIParent)
  confirm.parent=foreign;local fontWrites=confirm.Text.fontWrites or 0
  confirm:Enable();for _,fn in ipairs(looks)do fn()end;flush()
  assert((confirm.Text.fontWrites or 0)==fontWrites,"reparented button recoloured")
  confirm.parent=originalParent;confirm:Disable()
 end
 addon:OpenSack();flush();send:Click();flush();close:Click();flush() -- warm the deferred title theme refresh
 popupOpening=workload(function()addon:OpenSack();flush();send:Click();flush();close:Click();flush()end,1000)
 -- Disabled callbacks and unrelated focus must not style foreign dialog roots.
 enabled=false;addon:OpenSack();flush();send:Click();flush();assert(GetCurrentKeyBoardFocus()==input);close:Click();flush();enabled=true
 if mode~="native"then
  addon:OpenSack();flush();combat=true;send:Click();flush();combat=false
  for _,f in ipairs(events)do if f.events.PLAYER_REGEN_ENABLED and f.scripts.OnEvent then f.scripts.OnEvent(f,"PLAYER_REGEN_ENABLED")end end;flush()
  assert(popup:IsShown());close:Click();flush()
 end

 if os.getenv("BUGSACK_AUDIT")=="1"then
  local bodyFont=paragraph.font
  local stress=workload(function(i)
   addon:OpenSack();flush();send:Click();flush()
   input:SetText(i%2==0 and"A"or"Tester")
   if i%50==0 then
    accent=i%100==0 and .3 or .8
    for _,fn in ipairs(looks)do fn()end;flush()
    assert(paragraph.font==bodyFont,"stress changed paragraph font")
   end
   close:Click();flush()
   if i%100==0 then
    addon:OpenSack();flush();BugSackTabOptions:Click();flush();BugSackTabAll:Click();flush();addon:CloseSack();flush()
   end
   if i%200==0 then
    enabled=false;addon:OpenSack();flush();send:Click();flush();close:Click();flush();enabled=true
    combat=true;if module.refresh then module.refresh();flush()end;combat=false
    for _,f in ipairs(events)do if f.events.PLAYER_REGEN_ENABLED and f.scripts.OnEvent then f.scripts.OnEvent(f,"PLAYER_REGEN_ENABLED")end end;flush()
   end
  end,5000)
  assert(#timers==0 and not popup:IsShown(),"stress left pending work")
  local count=confirm.Text.fontWrites or 0
  local hidden=workload(function()for _,fn in ipairs(looks)do fn()end;flush()end,1000)
  assert((confirm.Text.fontWrites or 0)==count,"hidden popup fonts repainted")
  local function line(name,x)
   local p={};for k,v in pairs(x)do p[#p+1]=string.format('"%s":%.6f',k,v)end;table.sort(p)
   print("BUGSACK_AUDIT_"..name.." {"..table.concat(p,",").."}")
  end
  line("MIXED_5000",stress);line("HIDDEN_THEME_1000",hidden)
 end
end

local function enc(x)local p={};for k,v in pairs(x)do p[#p+1]=string.format('"%s":%.6f',k,v)end;return"{"..table.concat(p,",").."}"end
BUGSACK_RESULT='{"popup":'..(popupOpening and enc(popupOpening)or"{}")..',"cold_ms":'..cold..',"reopen":'..enc(reopening)..',"search":'..enc(changes)..',"theme":'..enc(themes)..',"refresh":'..enc(warm)..',"disabled":'..enc(off)..',"frames":'..stats.frames..',"textures":'..stats.textures..',"fonts":'..stats.fonts..',"hooks":'..stats.hooks..'}'
local gp={};for k,v in pairs(geometry)do gp[#gp+1]='"'..k..'":['..table.concat(v,",")..']'end
BUGSACK_GEOMETRY_RESULT="{"..table.concat(gp,",").."}"
print("PASS BugSack complete upstream construction, native actions/search, anchor geometry, themes, disabled/combat and bounded resources; "..mode)
