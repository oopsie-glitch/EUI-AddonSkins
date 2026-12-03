local root=assert(os.getenv("EUI_TEST_ROOT"))
local H=dofile(root.."/tests/shortestpath_tracker_layout_harness.lua")
local mode=os.getenv("SPF_LAYOUT_MODE") or "native"
local skin=os.getenv("SPF_LAYOUT_SKIN") or root.."/EUIAddonSkins/Skins/ShortestPathForeverTracker.lua"
local t=H.new(mode,skin)
local found=false
for width=200,300,2 do
    t.seedDash();t.resize(width)
    local bad,index=t.overlap()
    if bad then found=true;print("REPRO native ordering overlap width="..width.." line="..index);break end
end
assert(found,"source ordering must reproduce stale height under at least one wrap boundary")
local rows=t.rows()
local first=rows[1]
print(string.format("REPRO_GEOMETRY frame_height=%.1f text_height=%.1f next_top=%.1f text_bottom=%.1f",
    first:GetHeight(),first.Text:GetStringHeight(),rows[2]:GetTop(),first.Text:GetBottom()))
print("PASS: actual SPF marker-after-measurement reproduces native overlap without a row-font override")
