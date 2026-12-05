-- EUI owns primitive-generated decoration; AtlasLoot owns its existing controls.
-- The optional cloud factory executes pinned EUI Button/ApplyButton/CompleteSetup.
return function(ctx)
 local previous=AtlasLoot
 local base=ctx.S
 local results={}
 local bench=ATLAS_DECOR_BENCH
 local function resources(created)
  local n,fonts,scripts=0,0,0
  local seen={}
  local function count(f)
   if seen[f]then return end;seen[f]=true
   for _,r in ipairs(f.regions)do if r:GetObjectType()=="FontString"then fonts=fonts+1 else n=n+1 end end
   for _ in pairs(f.hooks)do scripts=scripts+1 end
  end
  for _,f in ipairs(created)do count(f)end
  for _,f in ipairs(ctx.frames())do count(f)end
  return n,fonts,scripts
 end
 for _,shape in ipairs({"legacy","raised-empty","raised-nil"}) do
  local api=setmetatable({},{__index=base})
  local created={}
  local function make(kind,name,parent)
   local f=ctx.frame(kind,name,parent);created[#created+1]=f
   return f
  end
  local theme={.08,.08,.08,.92}
  api.GetPanelColor=function()return table.unpack(theme)end
  local panel=base.Panel
  api.Panel=function(f,opts)
   panel(f,opts)
   if not f.testPanelFill then
    local t=f:CreateTexture();t:SetDrawLayer("BACKGROUND",-6);t:SetAllPoints(f)
    t:SetColorTexture(opts and opts.inset and .04 or .08,.08,.08,.92);f.testPanelFill=t
   end
  end
  local helperStates=setmetatable({},{__mode="k"})
  local function border(owner)
   if shape=="legacy" then
    local f=make("Frame",nil,owner);f:SetFrameLevel(owner:GetFrameLevel())
    for i=1,4 do
     local t=f:CreateTexture();t:SetDrawLayer("BORDER");t:SetSize(i<=2 and 100 or 1,i<=2 and 1 or 24)
     t:SetColorTexture(.2,.2,.2,1)
    end
    owner.testDecoration=f
    return
   end
   local f=make("Frame",nil,owner);f:SetFrameLevel(owner:GetFrameLevel()+2);f:SetAllPoints(owner)
   local b=make("Frame",nil,f);b:SetFrameLevel(f:GetFrameLevel());b:SetAllPoints(f);b:EnableMouse(false)
   b:SetBackdrop({edgeFile="EUI-pixels-square",edgeSize=14,insets={left=0,right=0,top=0,bottom=0}})
   b:SetBackdropBorderColor(.57,.57,.57,.25)
   for i=1,10 do local t=b:CreateTexture();t:SetDrawLayer("BORDER");t:SetTexture("EUI-pixels-square")end
   if shape=="raised-empty" then
    local get=b.GetBackdrop
    function b:GetBackdrop()
     local original=get(self);if not original then return end
     local copy={};for k,v in pairs(original)do copy[k]=v end
     if copy.bgFile==nil then copy.bgFile="" end
     return copy
    end
   end
   owner.testDecoration,owner.testBackdrop=f,b
  end
  if ATLAS_SOURCE_BUTTON and shape~="legacy" then
   ATLAS_SOURCE_BUTTON(api,make,shape,helperStates)
  else
   api.Button=function(f,keys)
    base.Button(f,keys)
    if helperStates[f]then return end;helperStates[f]=true
    local t=f:CreateTexture();t:SetDrawLayer("BACKGROUND");t:SetAllPoints(f);t:SetColorTexture(table.unpack(theme))
    border(f)
    return "primitive",nil,37
   end
  end
  local root=make("Frame","AtlasLoot_GUI-Frame");root:SetFrameLevel(1)
  local gui={frame=root,Nav={active=false},Toggle=function()return "native",nil,31 end}
  AtlasLoot={GUI=gui,db={GUI={}}}
  local fields={}
  for i=1,2 do
   local f=make("Frame","AtlasLoot-DropDown-"..(200+i),root);f:SetFrameLevel(2);f:SetSize(260,24)
   f.label=f:CreateFontString(nil,"ARTWORK","GameFontNormalSmall");f.label:SetTextColor(1,1,1,1)
   f.label:SetText(i==1 and "Crafting"or"Leatherworking")
   f.title=f:CreateFontString(nil,"ARTWORK","GameFontNormalSmall");f.title:SetTextColor(1,.82,0,1)
   f.button=make("Button",f:GetName().."-button",f);f.button:SetFrameLevel(3);f.button:SetSize(24,24)
   f.par={frame=f,SetSelected=function()return "selected",nil,17 end,SetData=function()end,Toggle=function()end}
   fields[#fields+1]=f
  end
  root.contentFrame=make("Frame",nil,root)
  local search=make("EditBox","AtlasLoot_GUI-ItemFrame-SearchBox",root.contentFrame)
  root.contentFrame.searchBox=search
  search.font,search.fontSize="GameFontNormal",12
  function search:GetFont()return self.font,self.fontSize,""end
  function search:SetFont(f,n)self.font,self.fontSize=f,n end
  local clicked=0
  local items=make("Button","AtlasLoot_GUI-Items",root.contentFrame)
  items.label=items:CreateFontString(nil,"ARTWORK","GameFontNormal");items.label:SetText("Items")
  items:SetScript("OnClick",function()clicked=clicked+1 end)
  local nativeChild=make("Frame","AtlasLoot-native-child",fields[1])
  nativeChild:SetBackdrop({bgFile="native-panel",edgeFile="native-edge",edgeSize=8})
  local owner={}
  local hookStart=ctx.hooks()
  local coldStart=os.clock()
  ctx.module.install(api,owner);ctx.flush()
  local cold=(os.clock()-coldStart)*1000
  assert(nativeChild.panel,"Existing AtlasLoot child was wrongly excluded")
  local function assertDecorations()
   if bench then return end
   for _,f in ipairs({fields[1],fields[2],search,items})do
    assert(f.testDecoration,"button primitive did not execute")
    if shape~="legacy"then
     local b=assert(f.testBackdrop)
     assert(not b.panel and not b.testPanelFill,"EUI border decoration received an opaque AtlasLoot panel")
     assert(b:GetBackdrop()and b:GetBackdrop().edgeFile=="EUI-pixels-square","EUI border artwork was stripped")
     assert(ctx.scans(f.testDecoration)==0 and ctx.scans(b)==0,"EUI decoration subtree was recursively skinned")
     assert(b:GetFrameLevel()>f:GetFrameLevel(),"test must reproduce raised sibling layering")
    end
   end
  end
  assertDecorations()
  -- Exercise the adapter's separate synchronous category-menu scan too.
  local category=make("Frame","AtlasLoot-DropDown-CatFrame-ownership",fields[1])
  local pooled=make("Button","AtlasLoot-native-pooled-action",category)
  pooled.label=pooled:CreateFontString(nil,"ARTWORK","GameFontNormal")
  fields[1].par.Toggle();ctx.flush()
  assert(pooled.testDecoration,"Pooled native menu control was not styled")
  if shape~="legacy" and not bench then
   assert(not pooled.testBackdrop.panel and not pooled.testBackdrop.testPanelFill,
       "Synchronous menu scan painted EUI decoration")
  end
  assert(fields[1].label.text=="Crafting"and fields[1].label:GetTextColor()==1)
  assert(fields[1].title:GetTextColor()==1 and fields[1].button:GetParent()==fields[1])
  items.hooks.OnClick(items);ctx.flush();assert(clicked==1,"native button action lost")
  local r=table.pack(gui.Toggle());ctx.flush();assert(r.n==3 and r[1]=="native"and r[2]==nil and r[3]==31)
  local actionsStart=os.clock()
  for i=1,1000 do fields[1].par.SetSelected();ctx.flush();fields[1].par.Toggle();ctx.flush()end
  local actionsTime=(os.clock()-actionsStart)*1000
  local hookCount=ctx.hooks();local objectCount=#created
  local regionCount,fontCount,scriptCount=resources(created)
  local eventFrameCount=#ctx.frames()
  local function stable()
   local r,f,s=resources(created)
   assert(r==regionCount and f==fontCount and s==scriptCount and #ctx.frames()==eventFrameCount,"textures/fonts/scripts/event frames grew")
  end
  collectgarbage("collect");local memory=collectgarbage("count")
  collectgarbage("stop")
  local start=os.clock()
  for i=1,1000 do gui.Toggle();ctx.flush()end
  local reopen=(os.clock()-start)*1000
  local churn=collectgarbage("count")-memory
  collectgarbage("restart");collectgarbage("collect")
  local retained=collectgarbage("count")-memory
  stable()
  assert(#created==objectCount and ctx.hooks()==hookCount,"warm decoration objects/hooks grew")
  local themeStart=os.clock()
  for i=1,1000 do
   for _,f in ipairs(fields)do if f.testBackdrop then
    f.testBackdrop:SetBackdrop({edgeFile="EUI-pixels-square",edgeSize=14})
    f.testBackdrop:SetBackdropBorderColor(.57,.57,.57,.25)
   end end
   theme[1]=i%2==0 and .08 or .12
   owner.refresh();ctx.flush();assertDecorations()
  end
  local themeTime=(os.clock()-themeStart)*1000
  stable()
  assert(#created==objectCount and ctx.hooks()==hookCount,"theme resources grew")
  results[#results+1]=string.format('"%s":{"cold_ms":%.6f,"reopen1000_ms":%.6f,"theme1000_ms":%.6f,"selection_menu1000_ms":%.6f,"churn_kib":%.6f,"retained_kib":%.6f,"frames":%d,"textures_total":%d,"fonts_total":%d,"scripts_total":%d,"hooks_added":%d}',shape,cold,reopen,themeTime,actionsTime,churn,retained,objectCount,regionCount,fontCount,scriptCount,hookCount-hookStart)
  local later=make("Button","AtlasLoot-late-native",fields[1])
  later.label=later:CreateFontString(nil,"ARTWORK","GameFontNormal")
  owner.refresh();ctx.flush();assert(later.testDecoration,"Late native control was excluded with decoration")
  local before=ctx.hooks();local count=#created
  ctx.combat(true);owner.refresh();ctx.flush()
  ctx.combat(false);owner.refresh();ctx.flush()
  assert(#created==count and ctx.hooks()==before,"combat recovery duplicated decoration")
  gui.Nav.active=true
  local n=#created;local hooks=ctx.hooks()
  for i=1,100 do owner.refresh();ctx.flush()end
  assert(#created==n and ctx.hooks()==hooks,"navigation mode grew decoration")
  print(string.format("ATLAS_DECORATION shape=%s reopen1000_ms=%.6f objects=%d warm_hooks=%d",shape,reopen,objectCount,hookCount))
 end
 ATLAS_BENCH="{"..table.concat(results,",").."}"
 AtlasLoot=previous
 print("PASS AtlasLoot/EUI decoration ownership, raised border layers, blank/nil fills, native/lazy controls, theme resets, modes and stable resources")
end
