-- Run from a pinned ForeverCore checkout; actual host layout, client objects from its own harness.
local root=assert(os.getenv("EUI_TEST_ROOT"))
local harness=dofile("tests/tracker_host_harness.lua")
local t=harness.new()
local env=t.env
local m=t.scrollModule(-3,1,20,400)
m.lineTemplate="ShortestPathForeverTrackerLineTemplate"
m.Header:SetParent(m);m.Header:SetHeight(25)
-- The native harness records CreateFrame parent separately; real client GetParent includes it.
assert(m.scrollFrame.createdParent==m,"core constructs the viewport on this section")
m.scrollFrame:SetParent(m)
local text={face="native",size=14,flags="",parent=m.Header,text="Journey"}
function text:GetObjectType()return "FontString"end
function text:GetParent()return self.parent end
function text:IsProtected()return false end
function text:IsForbidden()return false end
function text:GetFont()return self.face,self.size,self.flags end
function text:SetFont(face,size,flags)self.face,self.size,self.flags=face,size,flags end
function text:GetText()return self.text end
m.Header.Text=text
for _,f in ipairs({m,m.Header,m.scrollFrame})do
    function f:GetObjectType()return "Frame"end
    function f:IsProtected()return false end
    function f:IsForbidden()return false end
end
env.ShortestPathForever={}
env.ShortestPathForeverObjectiveTracker=m
env.ForeverCore={TrackerHost=t.ns.TrackerHost}
env.GetBuildInfo=function()return "","","",16001 end
env.EUIAddonSkinsDB={}
local looks,module,colors,points={},nil,0,0
local paint={}
local function textureFactory(f)
    local original=f.CreateTexture
    f.CreateTexture=function(self,...)
        local texture=original(self,...)
        local setPoint=texture.SetPoint
        function texture:SetPoint(...)points=points+1;return setPoint(self,...)end
        function texture:SetColorTexture(...)self.color={...};colors=colors+1 end
        function texture:SetHeight(value)self.height=value end
        paint[#paint+1]=texture
        return texture
    end
end
textureFactory(m);textureFactory(m.Header)
local S={GetPanelColor=function()return .1,.12,.13,1 end,GetAccentColor=function()return .3,.7,.5 end,
    GetFont=function()return "eui","" end,OnLooksChanged=function(fn)looks[#looks+1]=fn end}
local ns={IsEnabled=function()return true end,IsValidFontHeight=function(size)return type(size)=="number" and size>0 end}
function ns.RegisterModule(_,_,available,install)
    assert(available());module={};install(S,module)
end
-- Core's shared column background is deliberately enabled first. Skin must never change it.
t.ns.TrackerHost.SetBackdropOpacity(.6)
for _=1,4 do t.drain();t.advanceUpdates(1) end
local nativeOpacity=t.ns.TrackerHost.GetBackdropOpacity()
local fn=assert(loadfile(root.."/EUIAddonSkins/Skins/ShortestPathForeverTracker.lua"))
setfenv(fn,env)("EUIAddonSkins",ns)
assert(#paint==2,"only two existing decorative textures")
local fill,stripe=paint[1],paint[2]
assert(fill.color[4]==0 and stripe.color[4]==1,"default transparent fill leaves accent visible")
assert(t.ns.TrackerHost.GetBackdropOpacity()==nativeOpacity and nativeOpacity==.6,"native opacity remains independent")
module.settingsAppearance.set("opacity",62)
assert(fill.color[4]==.62 and t.ns.TrackerHost.GetBackdropOpacity()==.6)
local anchorCount,colorCount=points,colors
local cases={{1,20,400},{6,36,400},{25,36,120},{3,84,400},{0,20,400},{2,48,400}}
for _,entry in ipairs(cases)do
    m.count,m.trackerMaxHeight=entry[1],entry[3]
    -- Native fixture models measured block heights (including multiline text); no skin row-size estimates.
    local previousUpdate=m.baseUpdate
    -- scrollModule captured block height at construction; its native block chain can be measured at any height.
    m.baseUpdate=function(self,available,dirty)
        previousUpdate(self,available,dirty)
        local block=self.firstBlock
        local contents=self.headerHeight
        while block do block.height=entry[2];contents=contents+block.height+10;block=block.nextBlock end
        self.contentsHeight=contents
        self:UpdateHeight()
    end
    m:MarkDirty();t.advanceUpdates(4)
    m.baseUpdate=previousUpdate
    local viewport=m.scrollFrame:GetHeight()
    assert(viewport==m.trackerViewport and viewport<=m.trackerBody,string.format("actual native visible boundary: rows=%d viewport=%s measured=%s body=%s",m.count,tostring(viewport),tostring(m.trackerViewport),tostring(m.trackerBody)))
    assert(viewport<=math.max(0,m.trackerCap-m.headerHeight),"padding never raises native cap")
    assert(fill.points[3][2]==m.scrollFrame and fill.points[3][5]==-10,"ten units below native viewport")
    local renderedBottom=m.Header:GetBottom()-viewport
    local fillBottom=renderedBottom+fill.points[3][5]
    assert(math.abs(renderedBottom-fillBottom-10)<.001,"visual tail follows changing rendered boundary")
    assert(points==anchorCount and colors==colorCount,"layout changes perform no cosmetic writes")
    assert(t.ns.TrackerHost.GetBackdropOpacity()==nativeOpacity,"native background setting unchanged")
end
for _,scale in ipairs({.7,1,1.3})do
    m:SetScale(scale)
    assert(fill.points[3][5]==-10 and points==anchorCount,"padding remains native UI units without new scale hook")
end
module.settingsAppearance.set("opacity",0)
assert(fill.color[4]==0 and stripe.color[4]==1 and t.ns.TrackerHost.GetBackdropOpacity()==.6)
assert(#paint==2,"dynamic layouts allocate no additional skin regions")
print("PASS: actual core viewport layout, variable/multiline/capped/zero-row geometry, visual-only 10-unit padding, native opacity independence and no repeated cosmetic writes")
