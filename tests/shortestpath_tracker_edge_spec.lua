-- Source-shaped anchor resolution: UI units scale with the native tracker, not physical screenshot pixels.
local rootPath=assert(os.getenv("EUI_TEST_ROOT"))
local H=dofile(rootPath.."/tests/shortestpath_tracker_layout_harness.lua")
local t=H.new("candidate",os.getenv("SPF_EDGE_SKIN")or rootPath.."/EUIAddonSkins/Skins/ShortestPathForeverTracker.lua")
local root,header=t.root,t.root.Header
local fill,stripe
for _,r in ipairs({root:GetRegions()})do if r.layer=="BACKGROUND"and r.sublevel==-8 then fill=r end end
for _,r in ipairs({header:GetRegions()})do if r.layer=="OVERLAY"then stripe=r end end
assert(fill and stripe)
local button=header.MinimizeButton
local function rect()
    local tl,tr,bottom=fill.points.TOPLEFT,fill.points.TOPRIGHT,fill.points.BOTTOM
    assert(tl[1]==header and tl[2]=="TOPLEFT"and tr[1]==header and tr[2]=="TOPRIGHT")
    assert(bottom[1]==root.scrollFrame and bottom[2]=="BOTTOM"and bottom[4]==-10,"approved bottom padding unchanged")
    local left,right=tl[3],header:GetWidth()+tr[3]
    assert(math.abs((left+right)/2-(root.scrollFrame:GetWidth()/2+bottom[3]))<.001,"three texture anchors remain geometrically consistent")
    local nativeTextInset=header.Text.points.LEFT[3]
    local nativeButtonRight=header:GetWidth()+button.points.RIGHT[3]
    assert(right-nativeButtonRight==nativeTextInset-left,"visual right padding matches native title inset")
    assert(stripe.points.TOPRIGHT[3]==tr[3]and stripe.points.TOPLEFT[3]==tl[3],"line and fill edges stay aligned")
    assert(button:GetWidth()==16 and button:GetHeight()==16,"native button size preserved")
    return left,right
end
rect()
local fp,sp=fill.points,stripe.points
local frames,textures,hooks=t.C.frames,t.C.textures,t.C.hooks
for _,width in ipairs({200,260,350})do
    t.resize(width)
    for _,scale in ipairs({.7,1,1.3})do
        t.scale(scale);local left,right=rect()
        assert(root:GetWidth()==width and root.ContentsFrame:GetWidth()==width-18,"native section and row width preserved")
        assert(right-left==width+8,"only noninteractive artwork extends")
        assert(fill.points==fp and stripe.points==sp,"native resize needs no cosmetic reanchoring")
    end
    for _,collapsed in ipairs({true,false})do t.collapse(collapsed);rect()end
end
for _,value in ipairs({0,25,75,100})do
    t.module.settingsAppearance.set("opacity",value)
    assert(fill.color[4]==value/100 and stripe.color[4]==1,"opacity still affects fill only")
end
for i=1,1000 do t.header(i);t.tick(2)end
for i=1,2000 do t.theme(i);t.opacity(i)end
assert(t.C.frames==frames and t.C.textures==textures and t.C.hooks==hooks,"no padding/state resource growth")
t.collapse(false);t.mixed();assert(not t.overlap(),"approved timestamp correction preserved")
print("PASS: source-derived right air, consistent texture anchors, native widths/scales, opacity, bottom padding and bounded resources")
