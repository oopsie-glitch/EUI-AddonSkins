local stats={frames=0,textures=0,fonts=0,children=0,regions=0,parents=0,writes=0,scripts=0}
-- Native-control fixtures: actions, geometry, status colours, redraws and reuse.
local enabled, combat, accent, timers, events = true, false, 0.4, {}, {}
local hooksCreated = 0
local ns = {IsEnabled = function(module)
    return enabled and (not module or not module.skin or not module.skin.IsEnabled or module.skin.IsEnabled())
end, AttachAccent = function(_, f) f.accent = true end,
    AccentBarColor = function(S) return S.GetAccentColor() end}
C_Timer = {After = function(_, fn) timers[#timers + 1] = fn end}
InCombatLockdown = function() return combat end
geterrorhandler = function() return function(e) error(e) end end
hooksecurefunc = function(object, name, callback)
    hooksCreated = hooksCreated + 1
    local original = object[name]
    object[name] = function(...)
        local values = table.pack(original(...)); callback(...); return table.unpack(values, 1, values.n)
    end
end
local function texture(kind, parent)
    if kind=='FontString'then stats.fonts=stats.fonts+1 else stats.textures=stats.textures+1 end
    local t = {kind = kind or 'Texture', alpha = 1, path = 'native', parent = parent, points = {}}
    function t:GetObjectType() return self.kind end
    function t:GetTexture() return self.path end
    function t:SetTexture(v) self.path = v end
    function t:GetAlpha() return self.alpha end
    function t:SetAlpha(v) stats.writes=stats.writes+1; self.alpha = v end
    function t:GetDrawLayer() return self.layer or 'ARTWORK' end
    function t:SetDrawLayer(layer,level) stats.writes=stats.writes+1; self.layer,self.sublevel=layer,level end
    function t:SetColorTexture(...) stats.writes=stats.writes+1; self.color = {...}; self.path = 'solid' end
    function t:SetVertexColor(...) stats.writes=stats.writes+1; self.color = {...} end
    function t:SetPoint(...) self.points[#self.points + 1] = {...} end
    function t:SetAllPoints() end
    function t:ClearAllPoints() self.points = {} end
    function t:SetShown(v) self.shown = v end
    function t:IsShown() return self.shown ~= false end
    function t:GetVertexColor() return table.unpack(self.color or {1, 1, 1, 1}) end
    function t:SetSize(w, h) self.width, self.height = w, h end
    function t:SetHeight(h) self.height = h end
    function t:SetWidth(w) self.width = w end
    function t:SetTexCoord(...) self.crop = {...} end
    function t:SetDesaturated(v) self.desaturated = v end
    function t:SetBlendMode(v) self.blendMode = v end
    function t:SetRotation(v) self.rotation = v end
    function t:SetGradientAlpha(...) self.gradient = {...} end
    function t:GetNumMaskTextures() return self.masked and 1 or 0 end
    function t:SetText(s) assert(self.font, "FontString:SetText(): Font not set"); self.text = s end
    function t:GetFont() return self.font, self.font and (self.fontSize or 12), '' end
    function t:SetFont(v, size) stats.writes=stats.writes+1; self.font, self.fontSize = v, size; self.fontWrites = (self.fontWrites or 0) + 1 end
    function t:SetFontObject(v) self.font = v end
    function t:SetTextColor(...) self.textColor = {...} end
    function t:GetTextColor() return table.unpack(self.textColor or {1, 1, 1, 1}) end
    function t:GetParent() return self.parent end
    return t
end
local function frame(kind, name, parent)
    stats.frames=stats.frames+1
    local f = {kind = kind or 'Frame', name = name, parent = parent, regions = {}, children = {}, hooks = {}}
    function f:GetObjectType() return self.kind end
    function f:SetPoint(...) self.points = self.points or {}; self.points[#self.points + 1] = {...} end
    function f:SetAllPoints(target) self.allPoints = target end
    function f:EnableMouse(value) self.mouseEnabled = value end
    function f:SetAlpha(value) self.alpha = value end
    function f:GetAlpha() return self.alpha or 1 end
    function f:GetFrameLevel() return self.frameLevel or 1 end
    function f:SetFrameLevel(value) self.frameLevel=value end
    function f:ClearAllPoints() self.points = {} end
    function f:SetSize(w, h) self.width, self.height = w, h end
    function f:SetWidth(w) self.width = w end
    function f:GetID() return self.id end
    function f:IsShown() return not self.hidden end
    function f:Show() self.hidden = false end
    function f:Hide() self.hidden = true end
    function f:IsEnabled() return not self.disabled end
    function f:Enable() self.disabled = false end
    function f:Disable() self.disabled = true end
    function f:SetChecked(v) self.checked = v end
    function f:GetChecked() return self.checked end
    function f:GetName() return self.name end
    function f:GetParent() stats.parents=stats.parents+1;return self.parent end
    function f:IsForbidden() return self.forbidden end
    function f:IsProtected() return self.protected end
    function f:GetChildren() stats.children=stats.children+1;return table.unpack(self.children) end
    function f:GetRegions() stats.regions=stats.regions+1;return table.unpack(self.regions) end
    function f:HookScript(event, fn) stats.scripts=stats.scripts+1; local old = self.hooks[event]; self.hooks[event] = function(...) if old then old(...) end; fn(...) end end
    function f:RegisterEvent(e) self.events = self.events or {}; self.events[e] = true end
    function f:SetScript(e, fn) self.hooks[e] = fn end
    function f:GetBackdrop() return self.backdrop end
    function f:SetBackdrop(b) assert(not combat); self.backdrop = b; self.color, self.border = {0, 0, 0, 1}, {0, 0, 0, 1} end
    function f:GetBackdropColor() return table.unpack(self.color) end
    function f:GetBackdropBorderColor() return table.unpack(self.border) end
    function f:SetBackdropColor(...) self.color = {...} end
    function f:SetBackdropBorderColor(...) self.border = {...} end
    function f:CreateTexture(_,layer,_,sub) local t = texture(nil,self);t:SetDrawLayer(layer or 'ARTWORK',sub or 0); self.regions[#self.regions + 1] = t; return t end
    function f:CreateFontString(_, _, template) local t = texture('FontString', self); t.font = template; self.regions[#self.regions + 1] = t; return t end
    function f:GetNormalTexture() return self.normal end
    function f:GetWidth() return 24 end
    function f:GetHeight() return 24 end
    function f:GetFontString() return self.label end
    if parent then parent.children[#parent.children + 1] = f end
    if name then _G[name] = f end
    return f
end
CreateFrame = function(kind, name, parent, template)
    local f = frame(kind, name, parent)
    if template == 'UIPanelButtonTemplate' then
        f.label = f:CreateFontString(nil, nil, 'GameFontNormal')
        function f:SetText(value) self.label:SetText(value) end
        function f:SetEnabled(value) self.disabled = not value end
    end
    events[#events + 1] = f; return f
end
local S = {GetAccentColor = function() return accent, 0.6, 0.7 end}
function S.Font(t, r, g, b) local _, size = t:GetFont(); t:SetFont('eui', size or 12); if r then t:SetTextColor(r, g, b) end end
function S.Button(f, keys)
    local keep = {}; for _, key in ipairs(keys or {}) do keep[f[key] or false] = true end
    for _, t in ipairs(f.regions) do if t.kind == 'Texture' and not keep[t] then t:SetAlpha(0) end end
    f.button = f.button or true
end
function S.SquareIcon(t, parent) if t:GetNumMaskTextures() > 0 then return end; t:SetTexCoord(0.08, 0.92, 0.08, 0.92); t.borderParent = parent end
function S.PageButton(f, label) f.glyph = label end
function S.ScrollBar(f) f.scroll = true end
function S.Panel(f, options) f.panel = true; f.panelOptions = options end
function S.Shell(f, options) f.shell = true; f.shellOptions = options end
function S.Tab(f) f.tab = true end
function S.SetTabSelection(f, selected) f.selected = selected end
function S.CloseButton(f) f.close = true end
function S.Checkbox(f) f.checkbox = true end
function S.EditBox(f, options) f.input = true; f.inputOptions = options end
function S.Dropdown(f) f.dropdown = true end
function S.FadeNineSlice() end
SetPortraitTexture = function(t) t:SetTexture('player-face') end
assert(loadfile('EUIAddonSkins/Widgets.lua'))('EUIAddonSkins', ns)


-- Native rendering/pixel services are isolated. Source CI loads the exact public
-- helpers, not a mock replacement of Scoped.Visit or PaintPanel.
local rawState=setmetatable({},{__mode='k'})
local function GetFFD(f)if not rawState[f]then rawState[f]={}end;return rawState[f]end
local decorations={}
local empty=os.getenv('EUI_DECOR_BG')~='nil'
local raised=os.getenv('EUI_DECOR_RAISED')~='0'
local WSkin={}
local function border(root)
 local edge=frame('Frame',nil,root);edge:SetFrameLevel(root:GetFrameLevel())
 edge:SetBackdrop({edgeFile='eui-edge',edgeSize=14,bgFile=empty and ''or nil})
 edge.nativeEdge=true;decorations[#decorations+1]=edge
end
local function oldBorder(f)
 local host=frame('Frame',nil,f);host:SetFrameLevel(f:GetFrameLevel())
 for i=1,4 do local t=host:CreateTexture(nil,'BORDER',nil,-7);t:SetSize(1,20);t:SetColorTexture(.2,.2,.2,1)end
end
local function FadeRegions(f,keep)
 for _,t in ipairs({f:GetRegions()})do if t:GetObjectType()=='Texture'and not(keep and keep[t])then t:SetAlpha(0)end end
end
local env=setmetatable({WSkin=WSkin,GetFFD=GetFFD,setupInProgress=setmetatable({},{__mode='k'}),
 Theme={bgR=.08,bgG=.08,bgB=.08,bgA=.92,insetR=.04,insetG=.04,insetB=.04,insetA=.85},
 BUTTON_BORDER={level=2},CreateFrame=frame,FadeRegions=FadeRegions,Register=function()end,TrackControl=function()end,
 PaintButtonBorder=border,EUI={RegisterPxReapply=function()end},AddBorder=oldBorder},{__index=_G})
function WSkin.PixelSnap(b,f)b:SetAllPoints(f)end
local source=os.getenv('EUI_DECOR_ENGINE')
if source then assert(loadfile(source,'t',env))()
else
 function WSkin.Button(f)
  if GetFFD(f).skinned then return end
  GetFFD(f).skinned=true
  local t=f:CreateTexture(nil,'BACKGROUND');t:SetAllPoints(f);t:SetColorTexture(.08,.08,.08,.92);GetFFD(f).bg=t
  if raised then
   local r=frame('Frame',nil,f);r:SetFrameLevel(f:GetFrameLevel()+2);border(r)
  else oldBorder(f)end
 end
 function WSkin.Panel(f,opts)
  if not GetFFD(f).bg and not(opts and opts.noBg)then
   local t=f:CreateTexture(nil,'BACKGROUND',nil,-6);t:SetAllPoints(f);t:SetColorTexture(.04,.04,.04,.85);GetFFD(f).bg=t
  end
 end
end
S.Button=WSkin.Button;S.Panel=WSkin.Panel
local roots,looks={},{}
S.OnLooksChanged=function(fn)looks[#looks+1]=fn end
local root=frame('Frame','DecorationAuditRoot')
root:SetFrameLevel(2)
local function textButton(parent,name)
 local f=frame('Button',name,parent)
 f.label=f:CreateFontString(nil,'ARTWORK','GameFontNormal');f.label:SetText('native action');f.label:SetTextColor(.2,.7,.3,1)
 return f
end
local button=textButton(root,'OwnedAction')
local native=frame('Frame','RaisedNativeContent',button);native:SetFrameLevel(7);native:SetBackdrop({bgFile='native-background',edgeFile='native-edge'})
local extra=textButton(button,'NativeChildControl')
local pre=textButton(root,'AlreadySkinnedControl');S.Button(pre)
local protected=textButton(root,'ProtectedNative');protected.protected=true
local module,C={}
ns.RegisterModule=function(id,label,available,install)install(S,module)end
assert(loadfile('EUIAddonSkins/Scoped.lua'))('EUIAddonSkins',ns)
local case=os.getenv('EUI_DECOR_REGISTRATION')or 'generic'
local start=os.clock()
if case=='generic'then
 ns.RegisterScopedSkin('Audit','Audit',{softBorders=true,roots=function()return{{frame=root,mode='controls'}}end,
  hooks=function(context)C=context end})
else
 _G.Attune={};_G.Attune_MainFrame=root;_G.WhatsTrainingFrame=root
 assert(loadfile('EUIAddonSkins/Skins/'..case..'.lua'))('EUIAddonSkins',ns)
end
local function flush()
 local guard=0
 while #timers>0 do guard=guard+1;assert(guard<100,'refresh loop');local batch=timers;timers={};for _,fn in ipairs(batch)do fn()end end
end
flush()
local cold=(os.clock()-start)*1000
local function valid()
 for _,edge in ipairs(decorations)do
  assert(not GetFFD(edge).bg,'SCOPED_DECORATION_FILL: EUI edge received an opaque content panel')
  assert(edge:GetBackdrop()and edge:GetBackdrop().edgeFile=='eui-edge','SCOPED_DECORATION_EDGE: EUI edge was stripped')
 end
 assert(GetFFD(native).bg,'genuine raised content panel lost')
 assert(GetFFD(extra).skinned,'native children of handled buttons were excluded')
 assert(not GetFFD(protected).skinned,'protected frame mutated')
 assert(button.label:GetTextColor()==.2,'native semantic color changed')
end
if os.getenv('EUI_DECOR_BENCH')~='1'then valid()end
local function warm(fn,n)
 collectgarbage('collect');local mem=collectgarbage('count');collectgarbage('stop')
 local before={};for k,v in pairs(stats)do before[k]=v end;local h=hooksCreated
 local at=os.clock();for i=1,n do fn(i)end;local ms=(os.clock()-at)*1000
 local churn=collectgarbage('count')-mem;collectgarbage('restart');collectgarbage('collect')
 local result={ms=ms,churn_KiB=churn,retained_KiB=collectgarbage('count')-mem,hooks=hooksCreated-h}
 for k,v in pairs(stats)do result[k]=v-before[k]end
 assert(result.frames==0 and result.textures==0 and result.fonts==0 and result.hooks==0 and result.scripts==0,'warm resource growth')
 return result
end
local firstButton=0
if C then
 local f=textButton(nil);local now=os.clock();C.S.Button(f);firstButton=(os.clock()-now)*1000
end
local styling=C and warm(function()C.S.Button(button)end,1000) or nil
local reopens=warm(function()module.refresh();flush()end,1000)
local themes=warm(function(i)accent=i%2==0 and .3 or .8;for _,fn in ipairs(looks)do fn()end;flush()end,1000)
local off=warm(function()enabled=false;module.refresh();flush();enabled=true end,1000)
assert(off.children==0 and off.regions==0 and off.writes==0,'disabled refresh work')
if os.getenv('EUI_DECOR_BENCH')~='1'then valid()end
local late=textButton(button,'LateNativeControl')
local lateStart=os.clock();module.refresh();flush();local lateMs=(os.clock()-lateStart)*1000;assert(GetFFD(late).skinned,'late native child not discovered')
if os.getenv('EUI_DECOR_BENCH')~='1'then valid()end
-- Current owned edge repaint must not gain content fills after theme/reopen.
for _,edge in ipairs(decorations)do edge:SetBackdrop({edgeFile='eui-edge',bgFile=empty and ''or nil})end
module.refresh();flush()
if os.getenv('EUI_DECOR_BENCH')~='1'then valid()end
combat=true
local deferred=textButton(root,'CombatLateControl');module.refresh();flush();assert(not GetFFD(deferred).skinned,'combat construction mutated')
combat=false
for _,f in ipairs(events)do if f.events and f.events.PLAYER_REGEN_ENABLED then f.hooks.OnEvent(f,'PLAYER_REGEN_ENABLED')end end
flush();assert(GetFFD(deferred).skinned,'combat recovery lost')
-- Shared/default menu callers and every independent adapter keep the old API;
-- no global method was changed by constructing this scoped facade.
assert(S.Button==WSkin.Button,'public/global primitive was replaced')
if case=='generic'and ns.CreateDecorationBoundary then
 local edge
 for _,candidate in ipairs(decorations)do
  if candidate:GetParent():GetParent()==button then edge=candidate end
 end
 if edge then
  local old=stats.children;C.RefreshControlsNow(edge);assert(stats.children==old,'owned decoration was scanned directly')
 end
end
if ns.HasPanelBackground then
 assert(ns.HasPanelBackground({bgFile='Interface/Tooltips/UI-Tooltip-Background'}))
 for _,value in ipairs({'',' ','Interface/Icons/INV_Bag_01',false,123})do assert(not ns.HasPanelBackground({bgFile=value}),'invalid/background icon classified')end
 local token=setmetatable({},{__tostring=function()error('secret converted')end})
 local previous=issecretvalue;issecretvalue=function(v)return rawequal(v,token)end
 assert(not ns.HasPanelBackground(token)and not ns.HasPanelBackground({bgFile=token}),'secret backdrop consumed')
 issecretvalue=previous
end
if ns.CreateDecorationBoundary and os.getenv('EUI_DECOR_BENCH')~='1'then
 -- Observe only new roots, never pre-existing native children. Preserve exact
 -- multiple returns, error propagation, coroutine capability and weak lifetime.
 local generated,throwFirst={},true
 local raw={Button=function(f)
  local r=frame('Frame',nil,f);generated[#generated+1]=r
  return 'native',nil,37
 end}
 local proxy,isArt=ns.CreateDecorationBoundary(raw)
 local f=frame('Button');local child=frame('Button',nil,f)
 local result=table.pack(proxy.Button(f));assert(result.n==3 and result[1]=='native'and result[2]==nil and result[3]==37)
 assert(isArt(generated[1])and not isArt(child))
 local count=#f.children;proxy.Button(f);assert(not isArt(f.children[count+1]),'late creation guessed as decoration')
 raw.Button=function(owner)local r=frame('Frame',nil,owner);generated[#generated+1]=r;return 'replacement',nil,41 end
 local values=table.pack(proxy.Button(f));assert(values.n==3 and values[1]=='replacement'and values[3]==41 and isArt(generated[#generated]),'late primitive replacement lost')
 -- Reparenting releases the former ownership decision.
 local r=generated[1];r.parent=child;assert(not isArt(r),'reparented root retained old owner')
 local failing={Button=function()error('native cosmetic error')end}
 local p=ns.CreateDecorationBoundary(failing);local ok,err=pcall(p.Button,f)
 assert(not ok and tostring(err):find('native cosmetic error',1,true),'native error swallowed')
 local yielding={Button=function(owner)coroutine.yield('native yield');return owner,nil,9 end}
 local y=ns.CreateDecorationBoundary(yielding);local co=coroutine.create(function()return y.Button(f)end)
 local ok,v=coroutine.resume(co);assert(ok and v=='native yield')
 local values=table.pack(coroutine.resume(co));assert(values.n==4 and values[1]and values[2]==f and values[3]==nil and values[4]==9)
 local weak=setmetatable({},{__mode='v'})
 local gcProxy=ns.CreateDecorationBoundary({Button=function(owner)frame('Frame',nil,owner)end})
 do local owner=frame('Button');gcProxy.Button(owner);weak[1],weak[2]=owner,owner.children[1]end
 collectgarbage('collect');collectgarbage('collect');assert(weak[1]==nil and weak[2]==nil,'ownership cache retained obsolete objects')
end
local function encode(r)
 local parts={};for k,v in pairs(r)do parts[#parts+1]=string.format('"%s":%.6f',k,v)end;table.sort(parts);return '{'..table.concat(parts,',')..'}'
end
local falsePanels=0;for _,e in ipairs(decorations)do if GetFFD(e).bg then falsePanels=falsePanels+1 end end
SCOPED_DECOR_RESULT='{"cold_ms":'..cold..',"first_button_ms":'..firstButton..',"late_ms":'..lateMs..',"style":'..(styling and encode(styling)or '{}')..',"false_panels":'..falsePanels..',"warm":'..encode(reopens)..',"themes":'..encode(themes)..',"disabled":'..encode(off)..',"frames":'..stats.frames..',"textures":'..stats.textures..',"fonts":'..stats.fonts..',"hooks":'..hooksCreated..',"scripts":'..stats.scripts..',"events":'..#events..'}'
print('PASS scoped decoration ownership/classification, native content/children, late/combat/disable, source='..(source or 'shape')..', registration='..case)
