local root=assert(os.getenv("EUI_TEST_ROOT"))
local H=dofile(root.."/tests/shortestpath_tracker_layout_harness.lua")
local mode=os.getenv("SPF_LAYOUT_MODE") or "native"
local skin=os.getenv("SPF_LAYOUT_SKIN") or root.."/EUIAddonSkins/Skins/ShortestPathForeverTracker.lua"
local t=H.new(mode,skin)
local corrected=mode=="candidate"or mode=="late"
local found=false
for width=200,300,2 do
    t.seedDash();t.resize(width)
    local bad,index=t.overlap()
    if corrected then
        assert(not bad,"corrected completed layout reserves final text height")
        local rows=t.rows()
        for i,line in ipairs(rows)do
            assert(math.abs(line:GetHeight()-line.Text:GetStringHeight())<.5,"no extra height on unaffected or shrinking rows")
            if rows[i+1]then assert(math.abs(line.Text:GetBottom()-rows[i+1]:GetTop()-t.root.lineSpacing)<.5,"native row spacing is unchanged")end
        end
    elseif bad and index==1 then
        found=true
        local rows=t.rows();local line=rows[index]
        print(string.format("REPRO %s ordering overlap width=%d frame_height=%.1f text_height=%.1f next_top=%.1f text_bottom=%.1f",
            mode,width,line:GetHeight(),line.Text:GetStringHeight(),rows[index+1]:GetTop(),line.Text:GetBottom()))
        break
    end
end
if not corrected then
    assert(found,"source ordering must reproduce walk timestamp overlap under at least one wrap boundary")
    print("PASS: actual SPF marker-after-measurement reproduces native overlap without a row-font override")
    return
end
t.mixed();assert(not t.overlap(),"mixed hearth/walk/flight/transport/note rows")
for _,scale in ipairs({.75,1,1.5})do
    t.scale(scale);assert(not t.overlap(),"native logical layout stays correct under scaling")
end
local ownedRows,ownedBlock=t.rows();local first=ownedRows[1]
local writes=t.C.lineHeightWrites
local measure=first.Text.GetStringHeight;first.Text.GetStringHeight=function()return "secret"end
t.repair(ownedBlock);assert(t.C.lineHeightWrites==writes,"secret measurements skipped before arithmetic");first.Text.GetStringHeight=measure
first.protected=true;t.repair(ownedBlock);assert(t.C.lineHeightWrites==writes,"protected line is not mutated");first.protected=false
local contentHeight=t.root.contentsHeight;t.root.contentsHeight="secret";t.repair(ownedBlock);assert(t.C.lineHeightWrites==writes);t.root.contentsHeight=contentHeight
local owner=ownedBlock.parentModule;ownedBlock.parentModule={};t.repair(ownedBlock);assert(t.C.lineHeightWrites==writes,"foreign block excluded");ownedBlock.parentModule=owner
t.repair(ownedBlock,{});assert(t.C.lineHeightWrites==writes,"foreign section excluded")
for _,count in ipairs({1,4,40,4,0,12,120,4})do
    t.replace(count,true);assert(not t.overlap(),"journey replacement and pooled row reuse")
end
t.resize(260)
local before=t.C.callbacks
for i=1,1000 do t.tick(i)end
assert(not t.overlap(),"countdown layout remains correct")
-- Stable countdowns may need one native wrap relayout when the first row's formatted width changes.
t.tick(2)
local callbacks,fonts,writes=t.C.callbacks,t.C.fontWrites,t.C.textureWrites
for i=1,1000 do t.tick(2);t.header(i)end
assert(t.C.callbacks==callbacks and t.C.fontWrites==fonts and t.C.textureWrites==writes,"stable native updates add no skin callback or cosmetic writes")
for i=1,20 do t.collapse(i%2==0);assert(not t.overlap())end
t.collapse(false)
for _,size in ipairs({12,14,16,12})do t.font(size);assert(not t.overlap(),"native row font changes use measured geometry")end
for _,line in ipairs(t.rows())do assert(line.Text.face=="native","row fonts remain native")end
local originalClick=t.rows()[1].scripts.OnMouseUp
t.tick(2);assert(t.rows()[1].scripts.OnMouseUp==originalClick,"warm data retains native click scripts")
t.combat(true);local fixed=t.C.lineHeightWrites;t.dirty();assert(t.C.lineHeightWrites==fixed,"combat does no layout repair");t.combat(false);assert(not t.overlap())
local frames,textures,hooks=t.C.frames,t.C.textures,t.C.hooks
for i=1,2000 do t.theme(i);t.opacity(i)end
assert(t.C.frames==frames and t.C.textures==textures and t.C.hooks==hooks,"looks grow no UI or hooks")
for _,percent in ipairs({0,25,75,100})do
    t.module.settingsAppearance.set("opacity",percent)
    assert(t.env.EUIAddonSkinsDB.shortestPathTracker.opacity==percent)
end
print("PASS: corrected source layout, short/long/empty/reused rows, 1000 native ticks, 2000 looks, stable hooks and independent opacity")
