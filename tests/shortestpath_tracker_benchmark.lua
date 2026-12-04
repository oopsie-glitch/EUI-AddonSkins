local root=assert(os.getenv("EUI_TEST_ROOT"))
local H=dofile(root.."/tests/shortestpath_tracker_layout_harness.lua")
local mode=assert(os.getenv("SPF_BENCH_MODE"))
local t=H.new(mode,assert(os.getenv("SPF_LAYOUT_SKIN")))
local function emit(name,values)
    local keys={};for k in pairs(values)do keys[#keys+1]=k end;table.sort(keys)
    local out={"TRACKER_BENCH",name};for _,k in ipairs(keys)do out[#out+1]=k.."="..string.format("%.6f",values[k])end
    print(table.concat(out," "))
end
local function snap()local s={};for k,v in pairs(t.C)do s[k]=v end;return s end
local function measure(name,n,fn)
    fn(0);collectgarbage("collect");local before=snap();local start=os.clock()
    for i=1,n do fn(i)end
    local ms=(os.clock()-start)*1000;local after=snap();local out={ms=ms,iterations=n}
    for _,k in ipairs({"headerColors","buttonColors","scrollHelperCalls","callbacks","layoutCalls","fontWrites","textureWrites","metrics","lineHeightWrites","blockHeightWrites","frames","textures","fontstrings","hooks"})do out[k]=after[k]-before[k]end
    emit(name,out)
end
emit("cold",{activation_ms=t.activation,first_ms=t.first})
t.replace(4,false);t.tick(2)
measure("title1000",1000,t.header)
measure("time_distance1000",1000,t.tick)
measure("steps_short1000",1000,function(i)t.replace(i%2==0 and 4 or 5,false)end)
measure("steps_long1000",1000,function(i)t.replace(i%2==0 and 40 or 41,true)end)
t.replace(120,true)
measure("steps_large1000",1000,function(i)t.replace(i%2==0 and 120 or 119,true)end)
t.replace(40,true);t.resize(262)
measure("marker_wrap1000",1000,t.marks)
measure("collapse1000",1000,function(i)t.collapse(i%2==0)end)
t.collapse(false)
measure("replace1000",1000,function(i)t.replace(i%2==0 and 8 or 12,true)end)
measure("opacity1000",1000,t.opacity)
measure("theme1000",1000,t.theme)
measure("resize1000",1000,function(i)t.resize(i%2==0 and 260 or 262)end)
t.hidden(true)
measure("hidden_ticks1000",1000,t.tick)
measure("hidden_theme1000",1000,t.theme)
t.hidden(false);t.disable(true)
measure("disabled_steps1000",1000,function(i)t.replace(i%2==0 and 4 or 5,true)end)
t.disable(false);t.replace(4,false);t.tick(2)
local function churn(name,n,fn)
    fn(0);collectgarbage("collect");collectgarbage("stop");local before=collectgarbage("count")
    for i=1,n do fn(i)end
    local delta=collectgarbage("count")-before;collectgarbage("restart");collectgarbage("collect")
    emit(name,{iterations=n,allocation_KiB=delta})
end
churn("tick_churn",1000,t.tick)
churn("layout_churn",100,function(i)t.replace(i%2==0 and 40 or 41,true)end)
churn("theme_churn",1000,t.theme)
t.replace(120,true);t.replace(4,false);t.tick(2)
local samples={0,0,0,0,0};local resources=snap()
collectgarbage("collect");local memory=collectgarbage("count")
for batch=1,5 do
    for i=1,1000 do t.replace(i%2==0 and 8 or 12,true);t.theme(i);t.opacity(i);t.tick(i)end
    collectgarbage("collect");samples[batch]=collectgarbage("count")-memory
end
local final=snap()
assert(final.frames==resources.frames and final.textures==resources.textures and final.fontstrings==resources.fontstrings and final.hooks==resources.hooks,"stress resource growth")
emit("retained",{heap_KiB=memory,first_delta_KiB=samples[1],last_delta_KiB=samples[5],growth_KiB=samples[5]-samples[1]})
emit("resources",final)
