-- Actual SPF/Core section + native header/state methods; client/font/host services remain doubles.
local path=assert(os.getenv("EUI_TEST_ROOT"))
local H=dofile(path.."/tests/shortestpath_tracker_layout_harness.lua")
local t=H.new("candidate",os.getenv("SPF_CHROME_SKIN")or path.."/EUIAddonSkins/Skins/ShortestPathForeverTracker.lua")
local root, C=t.root,t.C
local text,button,bar=root.Header.Text,root.Header.MinimizeButton,root.scrollBar
local function rgb(region,r,g,b,vertex)
    local cr,cg,cb
    if vertex then cr,cg,cb=region:GetVertexColor()else cr,cg,cb=region:GetTextColor()end
    assert(math.abs(cr-r)<.000001 and math.abs(cg-g)<.000001 and math.abs(cb-b)<.000001,"current EUI accent on header/owned icon")
end
rgb(text,.3,.7,.5)
local case=os.getenv("SPF_CHROME_CASE")
if case then
    if case=="buttonart"then
        assert(C.scrollHelperCalls==1 and not button.normal:IsDesaturated(),"incompatible icon stays native independently")
        rgb(button.normal,1,1,1,true)
    else
        assert(C.scrollHelperCalls==0,"foreign/protected/unrecognized scrollbar is left native")
        assert(bar.Track.Begin:GetAlpha()==1 and bar.Back.Texture:GetAlpha()==1,"no partial suppression on rejected component")
    end
    print("PASS: optional cosmetic ownership guard "..case)
    return
end
local function buttons(r,g,b)
    for _,region in ipairs({button:GetNormalTexture(),button:GetPushedTexture(),button:GetHighlightTexture()})do
        rgb(region,r,g,b,true);assert(region:IsDesaturated(),"native coloured atlas desaturated before accent tint")
    end
end
buttons(.3,.7,.5)
assert(C.scrollHelperCalls==1,"one native EUI scrollbar helper call")
local thumb=bar.Track.Thumb;local art
for _,region in ipairs({thumb:GetRegions()})do
    if not region:GetAtlas()then art=region else assert(region:GetAlpha()==0,"native thumb art suppressed")end
end
assert(art and art.width==4 and art.color[1]==1 and art.color[4]==.3,"same EUI/Nearby four-unit white/.3 thumb")
assert(bar:GetWidth()==8,"native hit width remains eight")
for _,host in ipairs({bar.Track,bar.Back,bar.Forward})do
    for _,region in ipairs({host:GetRegions()})do assert(region:GetAlpha()==0,"track and arrow artwork hidden")end
    assert(host:IsShown(),"native arrow/track controls remain available")
end
local click=button.scripts.OnClick
t.collapse(false);click();t.flush();assert(root:IsCollapsed(),"native header click collapses")
click();t.flush();assert(not root:IsCollapsed(),"native header click expands")
local warmWrites=C.textureWrites
t.module.refresh();t.module.refresh();assert(C.textureWrites==warmWrites,"unchanged explicit refresh adds no cosmetic writes")
local callbacks,fonts,paints,headerColors,iconColors,helper=C.callbacks,C.fontWrites,C.textureWrites,C.headerColors,C.buttonColors,C.scrollHelperCalls
for i=1,1000 do t.header(i);t.tick(2)end
assert(C.callbacks==callbacks and C.fontWrites==fonts and C.textureWrites==paints
    and C.headerColors==headerColors and C.buttonColors==iconColors and C.scrollHelperCalls==helper,
    "ordinary header/countdown writes do not recolour, restyle or call helper")
local count=C.buttonColors
for i=1,1000 do
    t.collapse(i%2==0)
    local expected=i%2==0 and "expand"or"collapse"
    assert(button.normal:GetAtlas():lower()=="ui-questtrackerbutton-secondary-"..expected)
    assert(button.pushed:GetAtlas():lower()=="ui-questtrackerbutton-secondary-"..expected.."-pressed")
    buttons(.3,.7,.5)
end
assert(C.buttonColors==count and button.scripts.OnClick==click,"native atlas transitions preserve tint and click handler without styling hook")
for _,state in ipairs({"up","over","down","disabled"})do
    for _,control in ipairs({thumb,bar.Back,bar.Forward})do
        if control.OnButtonStateChanged then
            control.down=state=="down";control.over=state=="over";control.disabled=state=="disabled"
            control:OnButtonStateChanged()
            for _,region in ipairs({control:GetRegions()})do
                if region:GetAtlas()then assert(region:GetAlpha()==0,"native hover/pressed/disabled atlas cannot reveal old art")end
            end
        end
    end
    assert(art:GetAlpha()==1 and art.color[4]==.3,"helper grip remains native-state-independent as in Nearby Services")
end
local resources={C.frames,C.textures,C.fontstrings,C.hooks}
t.theme(1);rgb(text,.3,.7,.5)
t.theme(2);rgb(text,.7,.3,.2);buttons(.7,.3,.2)
local stateText=text:GetText()
t.disable(true)
rgb(text,1,.8,0)
for _,region in ipairs({button.normal,button.pushed,button.highlight})do
    rgb(region,1,1,1,true);assert(not region:IsDesaturated(),"native saturation restored")
end
for _,region in ipairs({thumb:GetRegions()})do assert(region:GetAlpha()==(region==art and 0 or 1),"scrollbar native art restored")end
assert(text:GetText()==stateText,"disable never edits native header contents")
t.disable(false);rgb(text,.7,.3,.2);buttons(.7,.3,.2)
t.combat(true);local writes=C.textureWrites;t.theme(1);assert(C.textureWrites==writes,"theme writes defer in combat")
t.combat(false);rgb(text,.3,.7,.5);buttons(.3,.7,.5)
for i=1,2000 do t.theme(i);t.collapse(i%2==0);t.opacity(i)end
assert(C.frames==resources[1]and C.textures==resources[2]and C.fontstrings==resources[3]and C.hooks==resources[4],"no UI or hook growth")
assert(C.scrollHelperCalls==1,"no repeated helper calls across themes/toggles/combat")
t.collapse(false);t.mixed();assert(not t.overlap(),"wrapped-row correction unchanged")
print("PASS: actual EUI scrollbar helper, native header and scrollbar state transitions, accent, restoration, combat, 2000 themes and zero recurring styling")
