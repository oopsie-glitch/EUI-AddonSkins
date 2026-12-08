-- Runs the pinned upstream's complete Nearby panel spec, preserving its assertions.
local sourceRoot=os.getenv("SPF_SOURCE")
if not sourceRoot then print("SKIP: Shortest Path pinned source test (dedicated CI)"); return end
local ours=assert(os.getenv("EUI_TEST_ROOT"))
local file=assert(io.open(sourceRoot.."/tests/services_panel_spec.lua")); local source=file:read("*a"); file:close()
source=source:gsub('local frame, region, created, fontStrings = assert%(loadfile%("tests/services_panel_frames.lua"%)%)%(%)',
    'local frame, region, created, fontStrings = assert(loadfile("tests/services_panel_frames.lua"))()\n'
    ..'local context = dofile(os.getenv("EUI_TEST_ROOT").."/tests/shortestpath_harness.lua")\n'
    ..'context.baseline=os.getenv("SPF_BASELINE")=="1"; context.late=os.getenv("SPF_ORDER")=="late"; context.explicit=os.getenv("SPF_ORDER")=="explicit"\n'
    ..'context.case=os.getenv("SPF_CASE"); context.delay=os.getenv("SPF_ORDER")=="delayed"; frame, region = context.Decorate(frame, region)',1)
source=source:gsub("env.ForeverCore = { QuestLogTabs = QuestLogTabs }","env.ForeverCore = { QuestLogTabs = QuestLogTabs }\ncontext.Install(env, ns)",1)
if os.getenv("SPF_ORDER")=="embedded" then
    local needle='setfenv(assert(loadfile("UI/ServicesPanel.lua")), env)("ShortestPathForever", ns)'
    local at=assert(source:find(needle,1,true),"native load boundary")
    local wrapped='ns.ForeverCoreHostChunks={}\n'..needle
        ..'\nassert(ns.registered==nil and #ns.ForeverCoreHostChunks==1,"published chunk waits for native host readiness")'
        ..'\nlocal chunks=ns.ForeverCoreHostChunks; ns.ForeverCoreHostChunks=nil; chunks[1]("ShortestPathForever",ns)\n'
    source=source:sub(1,at-1)..wrapped..source:sub(at+#needle)
end
local extra=[==[
local C=context
if os.getenv("SPF_AUDIT_CAPTURE")=="1" then
 local function settle()
  pump();C.Flush()
  for i=#tickers,1,-1 do if tickers[i].cancelled then table.remove(tickers,i) end end
 end
 ns.NearbyServices.State=function() return "ready" end
 env.ForeverCore.QuestLogTabs.Select("services");settle()
 return {env=env,C=C,module=C.module,
 open=function() env.ForeverCore.QuestLogTabs.Select("services");settle() end,
 close=function() ns.registered.spec.shown(false);panel:Hide();settle() end,
 refresh=function() ns.RefreshServiceFilters();settle() end,
 theme=function(i) C.accent[2]=i%2==0 and .6 or .7;C.looks();settle() end,
 combat=function(v) C.combat=v;if not v then C.Fire("PLAYER_REGEN_ENABLED");C.Flush() end end,
 disable=function(v) C.enabled=not v;C.looks();settle() end,
 profile=function()
 local points=0
 for _,f in ipairs(created) do points=points+#(f.points or {});for _,r in ipairs(f.regions or {}) do points=points+#(r.points or {}) end end
 return {shortlistHistory=#shortlisted,tabShownCalls=#ns.tabShownCalls,points=points,tickers=#tickers,queue=#C.queue}
 end,
 -- Native test spy, not addon state: Shortlist appends a record on every ranked reopen.
 clean=function() shortlisted={} end,
 counts=function()
 local events=0;for _,f in ipairs(C.namedEvents or {})do for _ in pairs(f.events)do events=events+1 end end
 return {objects=#created+(C.textureObjects or 0)+(C.fontObjects or 0),hooks=C.hooks,events=events,writes=C.colorWrites+C.fontWrites}
 end}
end
if os.getenv("SPF_FINAL_AUDIT")=="1" then
    dofile(os.getenv("EUI_TEST_ROOT").."/tests/shortestpath_final_audit.lua")(
        C,env,ns,created,groups,places,pump,panel,search,scroll,tickers)
    return
end
ns.NearbyServices.State=function() return "ready" end
env.ForeverCore.QuestLogTabs.Select("services")
search:SetText(""); ns.RefreshServiceFilters(); pump()
if C.combat then C.combat=false; C.Fire("PLAYER_REGEN_ENABLED"); C.Flush() end
if C.inactive then assert(C.hooks==0,"unsupported/disabled/secret/protected cases remain native"); C.baseline=true end
if C.explicit and not C.baseline then
    assert(C.hooks==0,"no recurring retry after missed bootstrap")
    C.module.refresh(); C.Flush()
end
if C.case=="searchchanged" or C.case=="barchanged" or C.case=="listchanged" then
    assert(panel.regions[1].file=="solid","compatible surface remains styled")
    assert(C.hooks==(C.case=="listchanged" and 1 or 2),"only verified completion/background hooks")
    if C.case=="searchchanged" then
        assert(search.Instructions.face=="native-font" and search.Left:GetAlpha()==1,"unknown search remains native")
        assert(C.helperCalls==1,"compatible scrollbar still styled")
    elseif C.case=="barchanged" then
        assert(C.scrollBar.Back.regions[1]:GetAlpha()==1,"unknown scrollbar remains native")
        assert(search.Instructions.face=="eui-font" and C.helperCalls==1,"compatible search still styled")
    else
        local nativeRows=0
        for _,row in ipairs(created) do if row.Filter then
            nativeRows=nativeRows+1
            assert(row.Label.face=="native-font" and row.Filter:GetNormalTexture().vertex[1]==1,"unknown list stays native")
        end end
        assert(nativeRows>0 and search.Instructions.face=="eui-font","list degradation preserves native results and compatible search")
    end
    local hooks,frames,writes=C.hooks,#created,C.colorWrites
    for _=1,1000 do ns.RefreshServiceFilters() end
    assert(C.hooks==hooks and #created==frames and C.colorWrites==writes,"partial compatibility has no hook/object/write growth")
    print("PASS: component-level native fallback "..C.case)
    return
end
if not C.baseline then
    assert(C.hooks==2,"only owned content height and background atlas hooks; got "..C.hooks)
    assert(search.Instructions.face=="eui-font","owned placeholder font")
    assert(search.searchIcon.atlas=="common-search-magnifyingglass" and search.clearButton.Icon.atlas=="common-search-clearbutton","native search and clear glyphs preserved")
    search:SetText("bank"); search.clearButton.scripts.OnClick(search.clearButton)
    assert(search:GetText()=="" and scroll:GetVerticalScroll()==0,"native clear action and query reset preserved")
    panel.regions[1]:SetAtlas("QuestLog-main-background")
    assert(panel.regions[1].file=="solid","native resize atlas reset is repaired without map scripts")
    assert(panel.scripts.OnShow==nil and panel.scripts.OnHide==nil)
    local function VerifyCheckboxes()
        if os.getenv("SPF_COMPARE_PREVIOUS")=="1" then return end -- timing-only previous implementation
        local count=0
        for _,row in ipairs(created) do
            local cb=row.Filter
            if cb then
                count=count+1
                assert(cb:GetWidth()==32 and cb:GetHeight()==32 and #cb.points==1 and cb.points[1][1]=="LEFT","native checkbox geometry unchanged")
                local normal=cb:GetNormalTexture()
                assert(normal.file==normal.nativeFile and normal.file~="solid","checkbox normal mask preserved")
                local pr,pg,pb=unpack(C.panel)
                assert(normal.vertex[1]==pr+(1-pr)*0.5 and normal.vertex[2]==pg+(1-pg)*0.5
                    and normal.vertex[3]==pb+(1-pb)*0.5 and normal.vertex[4]==1,"checkbox unchecked contrast independent of panel opacity")
                for _,key in ipairs({"Pushed","Highlight","Checked","DisabledChecked"}) do
                    local t=cb["Get"..key.."Texture"](cb)
                    assert(t.file==t.nativeFile and t.file~="solid","checkbox "..key.." native state mask preserved")
                    local alpha=key=="Highlight" and 0.5 or key=="DisabledChecked" and 0.45 or 1
                    assert(t.vertex[1]==C.accent[1] and t.vertex[2]==C.accent[2]
                        and t.vertex[3]==C.accent[3] and t.vertex[4]==alpha,"checkbox "..key.." current theme tint")
                end
                -- Native state selection needs no cosmetic hooks or scripts.
                local checked=cb:GetChecked()
                cb:SetChecked(true); assert(cb:GetChecked()==true)
                cb:SetChecked(false); assert(cb:GetChecked()==false)
                cb:SetChecked(checked)
                assert(cb.scripts.OnClick and cb.scripts.OnEnter and cb.scripts.OnLeave,"native filter interaction scripts preserved")
            end
        end
        assert(count>0,"source created native service filters")
    end
    local function VerifyChrome()
        if os.getenv("SPF_COMPARE_PREVIOUS")=="1" then return end
        assert(C.ornament.Border:GetAlpha()==0 and C.ornament.TopDetail:GetAlpha()==0,"owned ornament art removed")
        assert(C.hostArt:GetAlpha()==1 and C.hostArt:GetAtlas()==C.hostOriginalAtlas,"shared host art stays native")
        if C.case=="helpersmissing" then
            assert(search.Left:GetAlpha()==1 and search.searchIcon:GetAlpha()==1,"missing helper retains native search art")
            assert(C.scrollBar:GetThumb().Begin:GetAlpha()==1,"missing helper retains native thumb art")
            return
        end
        for _,key in ipairs({"Left","Middle","Right"}) do
            local region=search[key]
            assert(region:GetAlpha()==0 and region:GetAtlas()=="common-search-border-"..key:lower(),"native search border hidden")
        end
        if C.searchNativeExtra then
            assert(C.searchNativeExtra:GetAlpha()==C.searchNativeExtraAlpha
                and C.searchNativeExtra:GetTexture()=="test-native-editbox-region"
                and C.searchNativeExtra:GetAtlas()==nil,"unknown native EditBox region preserved")
        end
        assert(C.ornament.Border:GetAtlas()==(os.getenv("SPF_ART_CASE")=="search" and "questlog-frame" or "QuestLog-frame")
            and C.ornament.Border:GetDrawLayer()=="BORDER"
            and C.ornament.TopDetail:GetDrawLayer()=="ARTWORK","native ornament identity and layers preserved")
        local searchArt=C.helperData[search]
        assert(searchArt and searchArt.bg.color[1]==0.02 and searchArt.bg.color[4]==1,"actual EUI edit-box fill")
        assert(search.Instructions.color[1]==0.55 and search.Instructions.color[2]==0.55,"EUI Quest Log placeholder")
        local l,r,b,top=search:GetTextInsets()
        assert(l==16 and r==20 and b==0 and top==0 and search:GetHeight()==20,"native search geometry/padding")
        for key,fn in pairs(C.nativeInput) do assert(search.scripts[key]==fn,"native input script "..key) end
        assert(search.searchIcon:GetAlpha()==0,"EUI EditBox suppresses original magnifier art")
        local bar=C.scrollBar; local thumb=bar:GetThumb()
        local oribos=os.getenv("SPF_BAR")=="oribos"
        assert(bar:GetWidth()==(oribos and 10 or 8) and thumb:GetWidth()==(oribos and 16 or 8) and thumb:GetHeight()==100,"native scroll hit areas")
        assert(bar.Back:IsShown() and bar.Forward:IsShown(),"native stepper buttons remain")
        for _,host in ipairs({bar.Back,bar.Forward,bar.Track}) do
            for _,region in ipairs({host:GetRegions()}) do assert(region:GetAlpha()==0,"native track/arrow art hidden") end
        end
        local strip=assert(C.helperData[thumb].bg)
        assert(strip.width==4 and strip.color[1]==1 and strip.color[4]==0.3,"EUI Quest Log thumb treatment")
        assert(C.helperCalls==2,"public helpers called once per owned control")
    end
    VerifyCheckboxes()
    VerifyChrome()
    search:SetText("bank"); search:SetFocus(); VerifyChrome()
    assert(search:HasFocus() and search.clearButton:IsShown(),"native focus and clear button")
    search.scripts.OnEnterPressed(search); VerifyChrome()
    assert(not search:HasFocus() and search:GetText()=="bank","Enter clears focus without changing search")
    search:SetFocus(); search.scripts.OnEscapePressed(search); VerifyChrome()
    assert(not search:HasFocus() and search:GetText()=="bank","Escape retains native search contents")
    search.clearButton.scripts.OnClick(search.clearButton)
    assert(search:GetText()=="" and not search:HasFocus(),"native clear input"); VerifyChrome()
    local bar=C.scrollBar
    bar:SetScrollPercentage(0.3); bar:ScrollWheelInDirection(1)
    assert(C.scrollFrame:GetVerticalScroll()==400,"source-native wheel changes range")
    bar.Forward.scripts.OnMouseDown(); bar.Back.scripts.OnMouseDown()
    assert(math.abs(C.scrollFrame:GetVerticalScroll()-400)<0.001,"hidden arrows retain native actions")
    C.cursor=100
    bar:OnThumbMouseDown(bar:GetThumb(),"LeftButton")
    C.cursor=150; assert(bar.scripts.OnUpdate); bar.scripts.OnUpdate()
    assert(C.scrollFrame:GetVerticalScroll()~=400,"source-native thumb drag remains active")
    bar:GetThumb().callbacks.OnMouseUp()
    assert(not bar.scripts.OnUpdate,"native drag loop stops on release")
    C.scrollFrame:SetVerticalScroll(0)
    local actionRow
    for _,row in ipairs(created) do if row.Filter and row.group and row.group.key~="flight" then actionRow=row; break end end
    assert(actionRow,"native service filter")
    local filter=actionRow.Filter
    filter.scripts.OnEnter(filter)
    assert(tooltip.shown and tooltip.owner==filter and tooltip.text=="Show on map","native checkbox tooltip")
    filter.scripts.OnLeave(filter); assert(not tooltip.shown,"native tooltip dismissal")
    local setter=ns.SetTownServiceGroupShown
    local actionGroup,actionValue,actionCalls
    actionCalls=0
    ns.SetTownServiceGroupShown=function(group,value) actionGroup,actionValue=group,value; actionCalls=actionCalls+1 end
    local checked=filter:GetChecked()
    for _,value in ipairs({false,true}) do
        filter:SetChecked(value); filter.scripts.OnClick(filter)
        assert(actionGroup==actionRow.group and actionValue==value,"native filter action receives current checkbox state")
    end
    assert(actionCalls==2,"no duplicate checkbox actions")
    ns.SetTownServiceGroupShown=setter; filter:SetChecked(checked)
    if os.getenv("SPF_CHECKBOX_REGRESSION_ONLY")=="1" then
        print("PASS: native checkbox masks, contrast, states, actions and theme ownership")
        return
    end
    -- Reapply the source-declared atlases after initialization, retaining alpha as the
    -- native Texture:SetAtlas API does. No extra setter/show/focus hook is needed.
    for _,key in ipairs({"Left","Middle","Right"}) do search[key]:SetAtlas("common-search-border-"..key:lower()) end
    C.ornament.Border:SetAtlas("questlog-frame"); C.ornament.TopDetail:SetAtlas("questlog-frame-filigree")
    if C.case~="helpersmissing" and C.searchNativeExtra then
        C.searchNativeExtraAlpha=0.4; C.searchNativeExtra:SetAlpha(0.4)
    end
    VerifyChrome()
    -- Explicit refresh restores owned art suppression after an external alpha reset.
    -- No verified native writer performs this reset, so do not install speculative hooks.
    if C.case~="helpersmissing" then
        search.Left:SetAlpha(1); C.ornament.Border:SetAlpha(1); C.ornament.TopDetail:SetAlpha(1)
        C.module.refresh(); C.Flush(); VerifyChrome()
        C.combat=true; search.Right:SetAlpha(1); C.ornament.Border:SetAlpha(1)
        C.module.refresh(); C.Flush()
        assert(search.Right:GetAlpha()==1 and C.ornament.Border:GetAlpha()==1,"combat defers artwork repair")
        C.combat=false; C.Fire("PLAYER_REGEN_ENABLED"); C.Flush(); VerifyChrome()
    end
    local sourceHooks=C.hooks
    local beforeFrames,reads,writes=#created,C.childReads,C.colorWrites
    local vertexWrites,textureWrites=C.vertexWrites,C.textureWrites
    local alphaWrites,helperCalls=C.alphaWrites,C.helperCalls
    for _=1,1000 do ns.RefreshServiceFilters() end
    assert(#created==beforeFrames and C.hooks==sourceHooks,"no pool or hook growth")
    assert(C.childReads==reads and C.colorWrites==writes,"warm native refresh: no skin traversal/writes")
    assert(C.vertexWrites==vertexWrites and C.textureWrites==textureWrites,"warm refresh: no checkbox tint/texture rewrites")
    assert(C.alphaWrites==alphaWrites and C.helperCalls==helperCalls,"warm refresh: no chrome writes/helper calls")
    local nativeRow
    for _,f in ipairs(created) do if f.Label and f.Filter then nativeRow=f; break end end
    assert(nativeRow and nativeRow.Label.face=="eui-font")
    assert(nativeRow.Icon.icon and nativeRow.Icon.file~="solid","native item/service art preserved")
    local existing=ns.NearbyServices.Sections
    ns.NearbyServices.Sections=function(...)
        local sections=existing(...)
        for i=1,250 do
            sections[#sections+1]={section="extra"..i,label="Extra",count=1,rows={
                {id="extra"..i,group=groups[2],npc=places.bank[1]}}}
        end
        return sections
    end
    local largeStart=os.clock()
    ns.RefreshServiceFilters()
    C.largeMs=(os.clock()-largeStart)*1000
    local expanded=#created
    ns.RefreshServiceFilters()
    assert(#created==expanded and C.hooks==sourceHooks,"expanded pool is reused")
    local active=0
    for _,f in ipairs(created) do
        if f.Label and f.Item and f:IsShown() then
            assert(f.Label.face=="eui-font","late rows styled"); active=active+1
        end
    end
    assert(active>250,"large current result set")
    VerifyCheckboxes()
    ns.NearbyServices.Sections=existing
    ns.RefreshServiceFilters()
    local cacheWrites=C.colorWrites
    C.looks(); C.Flush()
    assert(C.colorWrites==cacheWrites,"unchanged theme is a no-op")
    for i=1,(os.getenv("SPF_PERF")=="1" and 0 or 2000) do
        C.accent={0.1,i%2==0 and 0.6 or 0.7,0.8}; C.looks(); C.Flush()
    end
    assert(C.hooks==sourceHooks and #created==expanded,"theme cycles add no native UI objects/hooks")
    VerifyCheckboxes(); VerifyChrome()
    local opacity=C.panel[4]
    for _,alpha in ipairs({0,1}) do C.panel[4]=alpha; C.looks(); C.Flush(); VerifyCheckboxes(); VerifyChrome() end
    C.panel[4]=opacity; C.looks(); C.Flush()
    -- Simulate native shared tab host hiding its panel, not just its callback.
    ns.registered.spec.shown(false); panel:Hide()
    local closedReads,closedWrites=C.childReads,C.colorWrites
    C.accent={0.2,0.5,0.7}; C.looks(); C.Flush()
    panel.scripts.OnEvent(panel,"ZONE_CHANGED")
    assert(C.childReads==closedReads and C.colorWrites==closedWrites,"closed theme/data do no traversal or cosmetic writes")
    env.ForeverCore.QuestLogTabs.Select("services")
    C.combat=true
    C.accent={0.3,0.5,0.7}; C.looks(); C.Flush()
    C.combat=false; C.Fire("PLAYER_REGEN_ENABLED"); C.Flush()
    assert(C.hooks==sourceHooks,"recovery reuses hooks")
    C.enabled=false; C.looks(); C.Flush()
    assert(search.Instructions.face=="native-font","disabled restores owned native font")
    for _,row in ipairs(created) do if row.Filter then
        local t=row.Filter:GetNormalTexture()
        assert(t.file==t.nativeFile and t.vertex[1]==1 and t.vertex[4]==1,"disabled restores native checkbox art/tint")
    end end
    if os.getenv("SPF_COMPARE_PREVIOUS")~="1" then
        assert(C.ornament.Border:GetAlpha()==1 and search.searchIcon:GetAlpha()==1,"native ornament/search art restored")
        if C.case~="helpersmissing" then
            assert(C.helperData[search].bg:GetAlpha()==0 and C.helperData[C.scrollBar:GetThumb()].bg:GetAlpha()==0,"helper art hidden on disable")
        end
    end
    C.enabled=true; C.module.refresh(); C.Flush()
    assert(search.Instructions.face=="eui-font","reenable reuses owned art")
    VerifyCheckboxes(); VerifyChrome()
end
if C.baseline then
    local existing=ns.NearbyServices.Sections
    ns.NearbyServices.Sections=function(...)
        local sections=existing(...)
        for i=1,250 do sections[#sections+1]={section="extra"..i,label="Extra",count=1,rows={{id="extra"..i,group=groups[2],npc=places.bank[1]}}} end
        return sections
    end
    local largeStart=os.clock(); ns.RefreshServiceFilters(); C.largeMs=(os.clock()-largeStart)*1000
    ns.NearbyServices.Sections=existing; ns.RefreshServiceFilters()
end
if os.getenv("SPF_VISUAL_ONLY")=="1" then
    -- Resource check only: no CPU benchmarks or final performance comparison.
    local frames,hooks,reads,writes=#created,C.hooks,C.childReads,C.colorWrites
    collectgarbage("collect"); local start=collectgarbage("count")
    local samples={}
    for batch=1,5 do
        for _=1,1000 do ns.RefreshServiceFilters() end
        collectgarbage("collect"); samples[batch]=collectgarbage("count")-start
    end
    assert(#created==frames and C.hooks==hooks,"visual stress keeps UI objects and hooks bounded")
    if not C.baseline then assert(C.childReads==reads and C.colorWrites==writes,"resource-only warm stress does no extra skin scans/writes") end
    print(string.format("SPF_VISUAL_RESOURCES frames=%d textures=%d fontstrings=%d hooks=%d separate_event_frames=%d retained_KiB=%s",
        #created,C.textureObjects or 0,C.fontObjects or 0,C.hooks,C.skinFrames or 0,table.concat(samples,",")))
    print("PASS: visual/state regressions and resource stability; final performance audit deferred")
    return
end
local function measure(fn)
    collectgarbage("collect"); local start=os.clock()
    for _=1,1000 do fn(); pump() end
    return (os.clock()-start)*1000
end
local warm=measure(function() ns.RefreshServiceFilters() end)
local open=measure(function()
    ns.registered.spec.shown(false); panel:Hide()
    env.ForeverCore.QuestLogTabs.Select("services")
end)
local queryTime=measure(function()
    search:SetText(search:GetText()=="" and "bank" or "")
end)
local themeTime=measure(function()
    if C.looks then C.accent={0.1,C.accent[2]==0.6 and 0.7 or 0.6,0.8}; C.looks(); C.Flush() end
end)
for i=#tickers,1,-1 do if tickers[i].cancelled then table.remove(tickers,i) end end
local framesBefore,hooksBefore=#created,C.hooks
collectgarbage("collect"); local mem=collectgarbage("count")
for _=1,1000 do ns.RefreshServiceFilters() end
collectgarbage("collect"); local retained=collectgarbage("count")-mem
local settled=collectgarbage("count")
for _=1,4 do for _=1,1000 do ns.RefreshServiceFilters() end; collectgarbage("collect") end
local sustained=collectgarbage("count")-settled
assert(#created==framesBefore and C.hooks==hooksBefore,"stable warmed resource counts")
print(string.format("SPF_BENCH baseline=%s order=%s activation_ms=%.4f first_open_ms=%.4f refresh_1000_ms=%.4f reopen_1000_ms=%.4f query_1000_ms=%.4f theme_1000_ms=%.4f retained_KiB=%.4f frames=%d hooks=%d extra_skin_frames=%d textures=%d fontstrings=%d large_ms=%.4f bootstrap_ms=%.4f sustained_KiB=%.4f",
    tostring(C.baseline),os.getenv("SPF_ORDER") or "early",C.activation or 0,C.firstOpen or 0,warm,open,queryTime,themeTime,retained,#created,C.hooks,C.skinFrames or 0,C.textureObjects or 0,C.fontObjects or 0,C.largeMs or 0,C.bootstrapMs or 0,sustained))
]==]
local captured=assert(loadstring(source.."\n"..extra,"@source-backed-nearby-panel"))()
if os.getenv("SPF_AUDIT_CAPTURE")=="1" then return captured end
