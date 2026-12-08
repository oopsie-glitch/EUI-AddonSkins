-- Current Core's own Subscribe creates one native frame per acquisition.
-- Compare the same native and skinned sources; do not waive skin growth checks.
local root=assert(os.getenv("EUI_TEST_ROOT"))
local getenv=os.getenv
local values={SPF_AUDIT_CAPTURE="1",SPF_UTILITIES_CASE="early"}
os.getenv=function(k)if values[k]~=nil then return values[k]end;return getenv(k)end
local all={}
for _,mode in ipairs({"native","skin"})do
 values.SPF_UTILITIES_MODE=mode
 values.SPF_UTILITIES_KIND="stops"
 local c=dofile(root.."/tests/shortestpath_utilities_spec.lua")
 if mode=="skin"then
  assert(loadfile(root.."/tests/spf_settings_bridge.lua"))()(c.env,c.module,root,"ShortestPathForeverUtilities")
 end
 local api=c.env.ShortestPathForever.API
 local subscribe=api.Subscribe
 local nativeFrames=0
 api.Subscribe=function(...)
  local before=c.counts.objects
  local remove=subscribe(...)
  nativeFrames=nativeFrames+c.counts.objects-before
  return remove
 end -- instrumentation only; does not ship
 local function cycle()
  c.close();c.open();c.refresh()
  if c.clean then c.clean()end
 end
 for i=1,100 do cycle()end
 if jit then jit.off();jit.flush()end
 collectgarbage("collect")
 local before,baseHooks,baseScripts=c.counts.objects,c.counts.hooks,c.counts.scriptHooks
 local nativeBefore,mem=nativeFrames,collectgarbage("count")
 local times={}
 for trial=1,5 do
  local start=os.clock()
  for i=1,200 do cycle()end
  times[trial]=(os.clock()-start)*1000
 end
 collectgarbage("collect")
 local result={objects=c.counts.objects-before,nativeFrames=nativeFrames-nativeBefore,
  retainedKiB=collectgarbage("count")-mem,times=times}
 assert(c.counts.hooks==baseHooks and c.counts.scriptHooks==baseScripts,"latest utility hook growth")
 assert(result.objects==result.nativeFrames,"non-native object growth in latest utility")
 all[mode]=result
 print("LATEST_NATIVE_RESOURCE",mode,"objects",result.objects,"native_api_frames",result.nativeFrames,
  "retained_KiB",result.retainedKiB,"times200_ms",table.concat(times,","))
end
os.getenv=getenv
assert(all.skin.objects==all.native.objects and all.skin.nativeFrames==all.native.nativeFrames,
 "skin adds growth beyond current Core native API")
assert(all.skin.retainedKiB-all.native.retainedKiB<16,"skin retained memory beyond matched native baseline")
print("PASS latest Journey Stops matched native/skinned growth attribution; native Core frames are not EUI objects")
