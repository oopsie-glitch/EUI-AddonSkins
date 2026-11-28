"""Cloud-only pinned native tab tests; no source or media in the install ZIP."""
import ctypes,json,os,statistics,re
from pathlib import Path
from urllib.request import urlopen
ROOT=Path('/tmp/auctionator-audit');ROOT.mkdir(exist_ok=True)
def fetch(url):
    with urlopen(url,timeout=60) as r:return r.read().decode('utf-8-sig')
PIN='b94ea1d807a434761cf4c511b028b7b1635b1be2'
UI_PIN='ab5cb850a3f65e742959e379c4689353a2f4549f'
lib=fetch('https://raw.githubusercontent.com/fiote/AuctionatorForever/'+PIN+'/Libs_ModernAH/LibAHTab/LibAHTab.lua')
Path('/tmp/cheap-ahtab.lua').write_text(lib)
panels=fetch('https://raw.githubusercontent.com/Gethe/wow-ui-source/'+UI_PIN+'/Interface/AddOns/Blizzard_SharedXML/Mainline/SharedUIPanelTemplates.lua')
parts=[]
for name in ('PanelTemplates_SelectTab','PanelTemplates_DeselectTab'):
    start=panels.index('function '+name+'(');end=panels.index('\nend',start)+4
    parts.append(panels[start:end])
native=ROOT/'panels.lua';native.write_text('\n'.join(parts))
constructor=fetch('https://raw.githubusercontent.com/fiote/AuctionatorForever/'+PIN+'/Source_ModernAH/Tabs/Mixins/TabContainer.lua')
ctor=ROOT/'constructor.lua';ctor.write_text(constructor)
os.environ['AUCTION_CONSTRUCTOR_SOURCE']=str(ctor)
os.environ.update(CHEAP_AHTAB_SOURCE='/tmp/cheap-ahtab.lua',AUCTION_PANEL_SOURCE=str(native),AUCTION_POLISH_TEST='1')
lua=ctypes.CDLL('liblua5.4.so.0');lua.luaL_newstate.restype=ctypes.c_void_p
lua.luaL_openlibs.argtypes=[ctypes.c_void_p];lua.luaL_loadstring.argtypes=[ctypes.c_void_p,ctypes.c_char_p]
lua.lua_pcallk.argtypes=[ctypes.c_void_p,ctypes.c_int,ctypes.c_int,ctypes.c_int,ctypes.c_longlong,ctypes.c_void_p]
lua.lua_tolstring.argtypes=[ctypes.c_void_p,ctypes.c_int,ctypes.c_void_p];lua.lua_tolstring.restype=ctypes.c_char_p
lua.lua_close.argtypes=[ctypes.c_void_p]
def run(s):
    state=lua.luaL_newstate();lua.luaL_openlibs(state)
    try:
        rc=lua.luaL_loadstring(state,s.encode())
        if not rc:rc=lua.lua_pcallk(state,0,-1,0,0,None)
        value=lua.lua_tolstring(state,-1,None)
        return rc,value.decode() if value else ''
    finally:lua.lua_close(state)
fixture=Path('tests/auctionator_tabs_spec.lua').read_text()
baseline=fetch('https://raw.githubusercontent.com/oopsie-glitch/EUI-AddonSkins/0e388c8fc9fd635d5ec50d2a78d83a843005b7fd/EUIAddonSkins/Skins/Auctionator.lua')
old=ROOT/'baseline.lua';old.write_text(baseline)
os.environ['CHEAP_AUCTIONATOR_SOURCE']=str(old)
for case,marker in (('label','AUCTION_TAB_LABEL'),('art','AUCTION_TAB_ART')):
    os.environ['AUCTION_TAB_CASE']=case
    rc,value=run(fixture)
    assert rc and marker in value,(rc,value)
    print('EXPECTED_RELEASE_FAILURE',case,marker)
os.environ.pop('CHEAP_AUCTIONATOR_SOURCE')
for order in ('before','after','none'):
    os.environ['CHEAP_TAB_ORDER']=order
    for case in ('label','art'):
        os.environ['AUCTION_TAB_CASE']=case
        rc,value=run(fixture);assert not rc,value
os.environ['AUCTION_PRESTYLED']='1'
rc,value=run(fixture);assert not rc,value
os.environ.pop('AUCTION_PRESTYLED')
print('PASS: real native LibAHTab/PanelTemplates, both restoration cases, three load orders, pre-styled tabs, foreign tabs and red Scan Prices exclusion')
# Compare the actual completed constructor against release and the prior draft.
prior=ROOT/'prior.lua'
prior.write_text(fetch('https://raw.githubusercontent.com/oopsie-glitch/EUI-AddonSkins/fa1933eb4b86d73470c605e1cb09a63b914781e9/EUIAddonSkins/Skins/Auctionator.lua'))
for reference in (old,prior):
 os.environ['CHEAP_AUCTIONATOR_SOURCE']=str(reference)
 for mode in ('existing','cold'):
  os.environ['AUCTION_INIT_ORDER']=mode
  rc,value=run(fixture)
  assert rc and 'AUCTION_FIRST_PAINT' in value,(str(reference),mode,value)
 print('EXPECTED_FIRST_PAINT_FAILURE',reference.name)
os.environ.pop('CHEAP_AUCTIONATOR_SOURCE')
for client in ('retail','forever'):
 os.environ['AUCTION_CLIENT']=client
 for mode in ('existing','cold','combat'):
  os.environ['AUCTION_INIT_ORDER']=mode
  rc,value=run(fixture);assert not rc,value
os.environ.pop('AUCTION_INIT_ORDER')
print('PASS: actual container constructor, first-paint ordering, late activation, combat and native geometry for both API identities')
# Native full-row positional/selection tests above run 2,000 warm switches.
# Repeated whole fixture trials are not a live FPS measurement.
bench=fixture.replace("for i=1,1000 do", "local bench_start=os.clock();collectgarbage('collect');local bench_memory=collectgarbage('count')\n    for i=1,1000 do")
bench=bench.replace("assert(created==objects and hookCount==hooks,'shared tab lifecycle grew')",
    "do local elapsed=(os.clock()-bench_start)*1000;collectgarbage('collect');local retained=collectgarbage('count')-bench_memory;assert(created==objects and hookCount==hooks,'shared tab lifecycle grew');return string.format('{\\\"ms\\\":%.6f,\\\"retained_kib\\\":%.6f,\\\"object_growth\\\":%d,\\\"hook_growth\\\":%d}',elapsed,retained,created-objects,hookCount-hooks) end")
# Skip new assertions only for the before comparison; candidate checks ran above.
os.environ.pop('AUCTION_POLISH_TEST');os.environ['CHEAP_TAB_ORDER']='before'
results={}
for name,path in (('v1.6.8',str(old)),('PR106-before-first-paint',str(prior)),('candidate','EUIAddonSkins/Skins/Auctionator.lua')):
    os.environ['CHEAP_AUCTIONATOR_SOURCE']=path
    trials=[]
    for _ in range(5):
        rc,value=run(bench);assert not rc,value
        trials.append(json.loads(value))
    results[name]={k:statistics.median(t[k] for t in trials) for k in trials[0]}
print('HOSTED_TAB_MEDIANS',json.dumps(results,sort_keys=True))
os.environ.pop('CHEAP_AUCTIONATOR_SOURCE')
# Audit facts relevant to the unconfirmed first-login wrapping report.
font=fetch('https://raw.githubusercontent.com/fiote/AuctionatorForever/'+PIN+'/Source/Font.lua')
xml=fetch('https://raw.githubusercontent.com/fiote/AuctionatorForever/'+PIN+'/Source/Tabs/Shopping/Frames/Main.xml')
assert 'self:Hook' not in font
assert 'frame:HookScript("OnShow", ApplyToFrame)' in font
assert 'updater:SetScript("OnUpdate"' in font
assert 'UIPanelDynamicResizeButtonTemplate' in xml and '<Size x="224"/>' in xml
print('WRAPPING_STATUS: not reproduced in supported source-shaped fixtures; native font reapplication and skin font/column layout interaction remain possible, no wrapping runtime patch')
print('SOURCE_PINS',PIN,UI_PIN)
