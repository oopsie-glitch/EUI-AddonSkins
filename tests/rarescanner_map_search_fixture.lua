-- Private map-template fixture; actual pinned mixins execute in source CI.
return function(T)
 local Object,S,app=T.Object,T.S,T.app
 local world=Object('Frame');world.protected=true
 WorldMapFrame=world
 local canvas=Object('Frame',world)
 function world:GetCanvasContainer() return canvas end
 local shared=Object('EditBox',world);shared:SetText('Blizzard search')
 local tip={shown=false}
 function tip:SetOwner(owner,anchor) self.owner,self.anchor=owner,anchor end
 function tip:Show() self.shown=true end
 function tip:Hide() self.shown=false end
 local state={provider=0,minimap=0,visible=true,clear=false}
 local libs={
  RareScannerGeneralDB={
   ClearWorldMapTextFilter=function() state.filter=nil end,
   SetWorldMapTextFilter=function(v) state.filter=v end},
  RareScannerConfigDB={
   IsShowingWorldMapSearcher=function() return state.visible end,
   IsClearingWorldMapSearcher=function() return state.clear end},
  RareScannerMinimap={RefreshAllData=function(force) assert(force);state.minimap=state.minimap+1 end},
  RareScannerProvider={RefreshAllDataProviders=function() state.provider=state.provider+1 end},
  RareScannerTooltip={Tooltip=tip}}
 local env=setmetatable({
  LibStub=function(id) assert(id=='AceLocale-3.0');return {GetLocale=function() return {MAP_SEARCHER_TOOLTIP_TITLE='RareScanner searcher',MAP_SEARCHER_TOOLTIP_DESC='Enter a name and press ENTER.'} end} end,
  GameTooltip_SetTitle=function(tooltip,text) tooltip.title=text end,
  GameTooltip_AddNormalLine=function(tooltip,text) tooltip.desc=text end
 },{__index=_G})
 local private={ImportLib=function(id) assert(libs[id],id);return libs[id] end}
 local source=os.getenv('RARESCANNER_SOURCE')
 if source then
  assert(loadfile(source..'/Forever/RSSearchMixin.lua','t',env))('RareScanner',private)
 else
  -- Shape-equivalent standalone regression; source CI runs the actual file.
  env.RSSearchMixin={}
  function env.RSSearchMixin:OnLoad()
   self.EditBox:SetAutoFocus(false)
   self.EditBox:SetScript('OnEscapePressed',function(self) self:ClearFocus() end)
   libs.RareScannerGeneralDB.ClearWorldMapTextFilter()
  end
  function env.RSSearchMixin:OnShow()
   if not state.visible then self.EditBox:SetText('');state.filter=nil;self.EditBox:Hide();return end
   self.EditBox:Show()
   if state.clear then self.EditBox:SetText('');state.filter=nil end
   self.EditBox:ClearFocus()
  end
  env.RSSearchBoxMixin={}
  function env.RSSearchBoxMixin:RefreshAll()
   self:ClearFocus();state.filter=self:GetText()
   libs.RareScannerProvider.RefreshAllDataProviders();libs.RareScannerMinimap.RefreshAllData(true)
  end
  function env.RSSearchBoxMixin:OnEnterPressed() self:RefreshAll() end
  function env.RSSearchBoxMixin:OnMouseDown() self:SetText('');self:RefreshAll() end
  function env.RSSearchBoxMixin:OnMouseEnter() tip:SetOwner(self,'ANCHOR_RIGHT');tip:Show() end
  function env.RSSearchBoxMixin:OnMouseLeave() tip:Hide() end
 end
 RSSearchMixin,RSSearchBoxMixin=env.RSSearchMixin,env.RSSearchBoxMixin
 local host,edit,point
 local nativeCreate=CreateFrame
 local function construct(kind,name,parent,template)
  assert(kind=='FRAME' and name==nil and parent==world and template=='WorldMapRSSearchTemplate')
  host=Object('Frame',parent);host:SetSize(175,32)
  for k,v in pairs(RSSearchMixin) do host[k]=v end
  edit=Object('EditBox',host);host.EditBox=edit;edit:SetSize(175,32);edit:SetPoint('CENTER',host)
  for k,v in pairs(RSSearchBoxMixin) do edit[k]=v end
  for _,side in ipairs({'Left','Mid','Right'}) do
   local t=edit:CreateTexture(nil,'BACKGROUND');t:SetTexture('Interface\\ChatFrame\\UI-ChatInputBorder-'..side)
  end
  edit:SetScript('OnEnterPressed',edit.OnEnterPressed)
  edit:SetScript('OnEnter',edit.OnMouseEnter);edit:SetScript('OnLeave',edit.OnMouseLeave)
  edit:SetScript('OnMouseDown',edit.OnMouseDown)
  host:SetScript('OnShow',host.OnShow);host:OnLoad()
  return host
 end
 local constructor='local searchFrame = CreateFrame("FRAME", nil, WorldMapFrame, "WorldMapRSSearchTemplate");\nsearchFrame:SetPoint("CENTER", WorldMapFrame:GetCanvasContainer(), "TOP", 0, 0);'
 if source then
  local f=assert(io.open(source..'/Forever/RareScanner.lua'));local text=f:read('*a');f:close()
  constructor=assert(text:match('(local searchFrame = CreateFrame%("FRAME", nil, WorldMapFrame, "WorldMapRSSearchTemplate"%);.-searchFrame:SetPoint%("CENTER", WorldMapFrame:GetCanvasContainer%(%), "TOP", 0, 0%);)'),'native constructor changed')
 end
 local create=assert(load(constructor,'native-map-constructor','t',setmetatable({CreateFrame=construct},{__index=_G})))
 app.OnInitialize=function() create();point=host.point;return 'native-map-created' end
 local order=os.getenv('RS_MAP_ORDER') or 'late'
 if order=='early' then app:OnInitialize() end
 local checks={}
 function checks.run()
  if order~='early' then
   if order=='combat' then T.combat(true) elseif order=='disabled' then T.enabled(false) end
   assert(app:OnInitialize()=='native-map-created')
   if order=='combat' or order=='disabled' then
    assert(not edit.input,'unsafe initialization styled map input')
    T.combat(false);T.enabled(true);T.recover()
   end
  end
  if not T.bench then
   assert(edit.input,'RareScanner private map search was not styled')
   for i=1,3 do assert(edit.regions[i].alpha==0,'native map input border remained visible') end
   assert(edit.mapFill and edit.mapFill.layer=='BACKGROUND' and edit.mapFill.anchor==edit)
   assert(edit.mapFill.surface=='panel','opaque generic EditBox slab must use EUI theme Panel surface')
   local r,g,b,a=S.GetPanelColor()
   assert(edit.mapFill.color[1]==r and edit.mapFill.color[2]==g and edit.mapFill.color[3]==b and edit.mapFill.color[4]==a,'map surface lost EUI theme color/opacity')
   local visible=0
   for _,region in ipairs(edit.regions) do if region.alpha>0 then visible=visible+1 end end
   assert(visible==1 and #edit.mapBorder.regions==4,'duplicate map fills or border layers')
   assert(edit:GetText()==nil and not edit.focused,'skin invented placeholder text or changed focus')
   assert(edit.width==175 and edit.height==32 and host.point==point and edit.point[1]=='CENTER','map input geometry changed')
   assert(edit.path=='Native' and edit.size==13 and edit.autoFocus==false,'native font/focus changed')
   assert(not shared.input and shared:GetText()=='Blizzard search','shared Blizzard map input modified')
  end
  edit:SetFocus();edit:SetText('Sandworm');edit.scripts.OnEnterPressed(edit)
  assert(state.filter=='Sandworm' and not edit.focused and state.provider==1 and state.minimap==1)
  edit.scripts.OnEnter(edit);assert(tip.shown and tip.owner==edit and tip.anchor=='ANCHOR_RIGHT')
  edit.scripts.OnLeave(edit);assert(not tip.shown)
  edit:SetFocus();edit.scripts.OnEscapePressed(edit);assert(not edit.focused)
  edit.scripts.OnMouseDown(edit);assert(state.filter=='' and state.provider==2 and state.minimap==2)
  state.visible=false;host:Show();assert(not edit.shown)
  state.visible=true;host:Show();assert(edit.shown)
  state.clear=true;edit:SetText('native');host:Show();assert(edit:GetText()=='' and state.filter==nil);state.clear=false
  local snapshot=T.counts()
  for i=1,100 do world:Hide();world:Show();host:Show();edit:SetText('Rare');edit:OnEnterPressed();edit:OnMouseEnter();edit:OnMouseLeave() end
  local after=T.counts()
  for key,value in pairs(snapshot) do assert(after[key]==value,'warm map work grew '..key) end
  print('PASS: private map input; native construction/input/Enter/Escape/tooltip/visibility; shared map untouched; order='..order)
 end
 function checks.cycle()
  world:Hide();world:Show();host:Show()
  edit:SetText('Rare');edit:OnEnterPressed();edit:OnMouseEnter();edit:OnMouseLeave()
 end
 return checks
end
