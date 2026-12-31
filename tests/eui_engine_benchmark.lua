local UI=assert(loadfile('tests/helpers/eui_contract_ui.lua'))();UI.install()
local E=assert(loadfile(assert(os.getenv('EUI_CONTRACT_ENGINE'))))()(UI)
local f=UI.object('Frame');local b=UI.object('Frame')
b.Track=UI.object('Frame',b);b.Track.Thumb=UI.object('Frame',b.Track)
local started=os.clock();E.W.Shell('tp:Bench',f,{noTopBar=true});E.W.ScrollBar(b)
local cold=(os.clock()-started)*1000
local objects,hooks=UI.total(),UI.counts.HookScript or 0
collectgarbage('collect');local mem=collectgarbage('count');collectgarbage('stop')
started=os.clock()
for _=1,10000 do E.W.Shell('tp:Bench',f,{noTopBar=true});E.W.ScrollBar(b)end
local ms=(os.clock()-started)*1000;local churn=collectgarbage('count')-mem
collectgarbage('restart');collectgarbage('collect')
local retained=collectgarbage('count')-mem
assert(UI.total()==objects and (UI.counts.HookScript or 0)==hooks,'source warm object/hook growth')
ENGINE_BENCH=string.format('{"cold_ms":%.6f,"warm_10000_ms":%.6f,"churn_KiB":%.6f,"retained_KiB":%.6f,"objects":%d,"hooks":%d}',cold,ms,churn,retained,objects,hooks)
UI.restore()
