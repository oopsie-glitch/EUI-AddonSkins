"""Isolated proposals only: runtime files are never patched on disk."""
import hashlib
import json
import os
import statistics
import tempfile
import sys
from pathlib import Path
sys.path.insert(0, str(Path(__file__).resolve().parent))
from test_eui_source_contracts import fetch, function, run, MANIFEST

PIN = '289fe6841d5be41c9dab7200aa82f92d907d7e96'


def main():
    original = Path('EUIAddonSkins/Scoped.lua').read_text(encoding='utf-8-sig')
    before = hashlib.sha256(Path('EUIAddonSkins/Scoped.lua').read_bytes()).hexdigest()
    engine = fetch(PIN, 'EllesmereUIBlizzardSkin/Core/EUI_BlizzardSkin_WindowEngine.lua')
    shared = fetch(PIN, 'EllesmereUI.lua')
    results = {'method': 'five fresh Lua states per variant; alternating matched order; 1000 operations per warm workload; modeled native calls; no FPS inference',
               'scoped': {}, 'catalog': {}}
    with tempfile.TemporaryDirectory(prefix='eui-modernization-') as tmp:
        path = Path(tmp) / 'button.lua'
        path.write_text('\n'.join(function(engine, n) for n in
            ['WSkin.CompleteSetup', 'ButtonBorder', 'ApplyButton', 'WSkin.Button', 'WSkin.Panel']), encoding='utf-8')
        os.environ.update(EUI_DECOR_ENGINE=str(path), EUI_DECOR_REGISTRATION='generic', EUI_DECOR_BG='empty')
        fixture = Path(tmp) / 'scoped-measured.lua'
        measured = Path('tests/scoped_decoration_spec.lua').read_text()
        measured = measured.replace('scripts=0}', 'scripts=0,backdropWrites=0,backdropReads=0}')
        measured = measured.replace('function f:GetBackdrop() return self.backdrop end',
            'function f:GetBackdrop() stats.backdropReads=stats.backdropReads+1;return self.backdrop end')
        measured = measured.replace('function f:SetBackdrop(b) assert',
            'function f:SetBackdrop(b) stats.backdropWrites=stats.backdropWrites+1;assert')
        assert 'backdropWrites=stats.backdropWrites+1' in measured
        fixture.write_text(measured, encoding='utf-8')
        guarded = original.replace('if f.SetBackdrop then f:SetBackdrop(nil) end',
            'if f.SetBackdrop and f.GetBackdrop and f:GetBackdrop() then f:SetBackdrop(nil) end')
        assert guarded != original
        for trial in range(5):
            for name in (['baseline', 'guarded-read'] if trial % 2 == 0 else ['guarded-read', 'baseline']):
                # Only this Lua state's loadfile result changes. All existing
                # functional/resource assertions in the fixture remain enabled.
                source = original if name == 'baseline' else guarded
                prefix = 'local patch=' + json.dumps(source) + ';local old=loadfile;loadfile=function(p,...) if p=="EUIAddonSkins/Scoped.lua"then return load(patch,"@"..p)end;return old(p,...)end;'
                result = json.loads(run(str(fixture).replace('\\','/'), 'SCOPED_DECOR_RESULT', prefix))
                results['scoped'].setdefault(name, []).append(result)
        for key in ['EUI_DECOR_ENGINE', 'EUI_DECOR_REGISTRATION', 'EUI_DECOR_BG']:
            os.environ.pop(key, None)
        catalog = '\n'.join(__import__('re').findall(r'^EllesmereUI\.BAR_TEXTURE_(?:FILES|NAMES|ORDER) = \{.*?^\}', shared, __import__('re').M | __import__('re').S))
        prefix = "local EllesmereUI={};local MEDIA_PATH='media/';\n" + catalog + '\n' + function(shared, 'EllesmereUI.BuildBarTextureTables')
        # A cache deliberately violates the fresh-table ownership contract; it
        # is measured for scale, not proposed as a production replacement.
        for trial in range(5):
            for cached in ([False, True] if trial % 2 == 0 else [True, False]):
                body = prefix + "\nlocal cache;local function get()" + ('if not cache then cache=EllesmereUI.BuildBarTextureTables(true)end;return cache' if cached else 'return EllesmereUI.BuildBarTextureTables(true)') + " end\n"
                body += "get();collectgarbage('collect');local mem=collectgarbage('count');collectgarbage('stop');local t=os.clock();for i=1,1000 do get()end;local ms=(os.clock()-t)*1000;local churn=collectgarbage('count')-mem;collectgarbage('restart');collectgarbage('collect');CAT=string.format('{\"ms\":%.6f,\"churn_KiB\":%.6f,\"retained_KiB\":%.6f}',ms,churn,collectgarbage('count')-mem)"
                # run() appends an empty real fixture; no exported runtime API.
                empty = Path(tmp) / 'empty.lua';empty.write_text('-- isolated benchmark\n')
                results['catalog'].setdefault('cached-invalid-contract' if cached else 'fresh-source', []).append(json.loads(run(str(empty).replace('\\','/'), 'CAT', body)))
    assert before == hashlib.sha256(Path('EUIAddonSkins/Scoped.lua').read_bytes()).hexdigest()
    results['sources'] = MANIFEST
    Path('eui-modernization-results.json').write_text(json.dumps(results, indent=2))
    for name, samples in results['scoped'].items():
        for workload in ['warm', 'themes', 'disabled']:
            times=[s[workload]['ms'] for s in samples]
            print(name, workload, 'ms median/range', statistics.median(times), min(times), max(times),
                  'writes', samples[0][workload]['writes'], 'churn_KiB', samples[0][workload]['churn_KiB'])
    for name, samples in results['catalog'].items():
        times=[s['ms'] for s in samples]
        print(name, '1000 calls ms median/range', statistics.median(times), min(times), max(times), 'churn_KiB', samples[0]['churn_KiB'])


if __name__ == '__main__':
    main()
