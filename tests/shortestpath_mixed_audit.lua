if os.getenv("SPF_INTEGRATION_AUDIT")~="1" then print("SKIP coordinated SPF source audit: dedicated integration CI supplies pins");return end
-- Coordinated real-builder fixtures in one Lua VM. Client hosts remain component-specific doubles.
local root=assert(os.getenv("EUI_TEST_ROOT"))
local original=os.getenv
local values={SPF_AUDIT_CAPTURE="1",SPF_UTILITIES_CASE="early",SPF_COMPASS_CASE="early"}
os.getenv=function(k) if values[k]~=nil then return values[k] end;return original(k) end
local H=dofile(root.."/tests/shortestpath_tracker_layout_harness.lua")
local tracker=H.new("candidate",root.."/EUIAddonSkins/Skins/ShortestPathForeverTracker.lua")
local compass=dofile(root.."/tests/shortestpath_compass_spec.lua")
local nearby=dofile(root.."/tests/shortestpath_source_spec.lua")
values.SPF_UTILITIES_KIND="stops";local stops=dofile(root.."/tests/shortestpath_utilities_spec.lua")
values.SPF_UTILITIES_KIND="farm";local farming=dofile(root.."/tests/shortestpath_utilities_spec.lua")
os.getenv=original
assert(compass and nearby and stops and farming,"all real-builder fixtures captured")
local saved={}
for _,ctx in ipairs({tracker,compass,nearby,stops,farming})do ctx.env.EUIAddonSkinsDB=saved end
local modules={tracker,compass,nearby,stops,farming}
local function normalize(ctx)
 if ctx==tracker then return {objects=ctx.C.frames+ctx.C.textures+ctx.C.fontstrings,hooks=ctx.C.hooks,events=ctx.C.events} end
 if type(ctx.counts)=="function" then return ctx.counts() end
 return {objects=ctx.counts.objects,hooks=ctx.counts.hooks+ctx.counts.scriptHooks,events=0}
end
local function snap()
 local total={objects=0,hooks=0,events=0}
 for _,ctx in ipairs(modules)do local s=normalize(ctx);for _,key in ipairs({"objects","hooks","events"})do total[key]=total[key]+s[key] end end
 return total
end
local function cycle(i)
 tracker.replace(i%2==0 and 8 or 12,true);tracker.tick(i);assert(not tracker.overlap(),"mixed wrapped geometry")
 compass.tick(i)
 nearby.refresh()
 stops.refresh();farming.refresh()
 if i%10==0 then
  tracker.theme(i/10);compass.theme(i/10);nearby.theme(i/10);stops.theme(i/10);farming.theme(i/10)
  tracker.opacity(i);compass.module.settingsAppearance.set("opacity",i%101)
  stops.opacity(i);farming.opacity(i)
 end
 if i%25==0 then
  stops.close();farming.close();nearby.close()
  stops.open();farming.open();nearby.open()
  tracker.collapse(true);tracker.collapse(false)
 end
 if i%100==0 then
  tracker.combat(true);compass.combat(true);nearby.combat(true);stops.combat(true);farming.combat(true)
  tracker.theme(i);compass.theme(i);nearby.theme(i);stops.theme(i);farming.theme(i)
  tracker.combat(false);compass.combat(false);nearby.combat(false);stops.combat(false);farming.combat(false)
 end
 if stops.clean then stops.clean() end;if farming.clean then farming.clean() end
end
for i=1,200 do cycle(i)end
local before=snap()
if jit then jit.off();jit.flush()end
collectgarbage("collect");local mem=collectgarbage("count")
local samples={0,0,0,0,0}
for batch=1,5 do
 for i=1,500 do cycle(i)end
 collectgarbage("collect");samples[batch]=collectgarbage("count")-mem
 for index,ctx in ipairs(modules) do if ctx.profile then for key,n in pairs(ctx.profile()) do print("MIXED_CONTAINER",batch,index,key,n) end end end
 local after=snap()
 for _,key in ipairs({"objects","hooks","events"})do assert(after[key]==before[key],"mixed resource growth: "..key)end
end
print("MIXED_MEMORY_SAMPLES",table.concat(samples,","))
if samples[5]-samples[1]>=16 then
 local actions={function(i)tracker.replace(i%2==0 and 8 or 12,true);tracker.tick(i);tracker.overlap()end,function(i)compass.tick(i);if i%10==0 then compass.theme(i/10)end end,function(i)nearby.refresh();if i%10==0 then nearby.theme(i/10)end end,function(i)stops.refresh();if i%10==0 then stops.theme(i/10)end;if stops.clean then stops.clean()end end,function(i)farming.refresh();if i%10==0 then farming.theme(i/10)end;if farming.clean then farming.clean()end end}
 actions[6]=function(i)stops.close();stops.open()end
 actions[9]=function(i)farming.close();farming.open()end
 actions[10]=function(i)nearby.close();nearby.open()end
 actions[11]=function(i)tracker.collapse(true);tracker.collapse(false)end
 actions[7]=function(i)tracker.opacity(i);compass.module.settingsAppearance.set("opacity",i%101);stops.opacity(i);farming.opacity(i)end
 actions[8]=function(i)for _,ctx in ipairs(modules)do ctx.combat(true);ctx.theme(i);ctx.combat(false)end end
 for index,fn in ipairs(actions)do collectgarbage("collect");local a=collectgarbage("count");for i=1,1000 do fn(i);if stops.clean then stops.clean()end;if farming.clean then farming.clean()end end;collectgarbage("collect");print("MIXED_ISOLATED",index,collectgarbage("count")-a)end
end
assert(samples[5]-samples[1]<16,"mixed retained-state growth: "..(samples[5]-samples[1]))
tracker.module.settingsAppearance.set("opacity",25)
compass.module.settingsAppearance.set("opacity",50)
stops.module.settingsAppearance.set("opacity",75)
assert(tracker.module.settingsAppearance.get("opacity")==25 and compass.module.settingsAppearance.get("opacity")==50)
assert(stops.module.settingsAppearance.get("opacity")==75 and farming.module.settingsAppearance.get("opacity")==75,
 "utility windows share only their own documented outer opacity")
assert(saved.shortestPathTracker.opacity==25 and saved.shortestPathCompass.opacity==50 and saved.shortestPathUtilities.opacity==75,
 "independent preference namespaces in one shared SavedVariables table")
for i=1,100 do
 tracker.disable(true);compass.disable(true);nearby.disable(true);stops.disable(true);farming.disable(true)
 tracker.disable(false);compass.disable(false);nearby.disable(false);stops.disable(false);farming.disable(false)
end
local after=snap();assert(after.objects==before.objects and after.hooks==before.hooks,"toggle cycles add no objects/hooks")
print(string.format("MIXED_AUDIT cycles=2500 objects=%d hooks=%d events=%d retained_first_KiB=%.6f retained_last_KiB=%.6f growth_KiB=%.6f",
 after.objects,after.hooks,after.events,samples[1],samples[5],samples[5]-samples[1]))
print("PASS coordinated five-module real-builder fixtures; not full client boot, rendering or live taint proof")
