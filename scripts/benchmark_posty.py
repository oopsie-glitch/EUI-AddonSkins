"""Paired source-backed Posty audit: identical fixtures, five fresh states per revision."""
import json, os, re, statistics, subprocess, sys, urllib.request
from pathlib import Path
BASE = "c5ce6fc516f174111e1c711426a795f008b27ef7"
baseline = Path("/tmp/posty-approved.lua")
baseline.write_bytes(urllib.request.urlopen(
    f"https://raw.githubusercontent.com/oopsie-glitch/EUI-AddonSkins/{BASE}/EUIAddonSkins/Skins/PostyForever.lua", timeout=30).read())
published = Path("/tmp/posty-published-169.lua")
published.write_bytes(urllib.request.urlopen(
    "https://raw.githubusercontent.com/oopsie-glitch/EUI-AddonSkins/5648e521a89d4715128aaf7fa3c7427790203b5e/EUIAddonSkins/Skins/PostyForever.lua",timeout=30).read())
runner = Path("tests/run_lua.py").read_text()
runner = re.sub(r"for test in \[.*?\]:", "for test in ['tests/posty_spec.lua']:", runner)
values = {}
visuals = {}
for trial in range(5):
    order = [("approved", str(baseline)), ("candidate", "EUIAddonSkins/Skins/PostyForever.lua")]
    order.append(("published_v1.6.9",str(published)))
    if trial % 2: order.reverse()
    for name, skin in order:
        env = dict(os.environ, POSTY_SKIN=skin, POSTY_AUDIT="1", POSTY_BENCH="1", POSTY_EXPECT_OPTIMIZED="1", POSTY_EXPECT_NATIVE_TEXT="0" if name=="published_v1.6.9" else "1", POSTY_EXPECT_QA="1" if name=="candidate" else "0")
        result = subprocess.run([sys.executable, "-c", runner], env=env, text=True, capture_output=True)
        if result.returncode:
            known = (name=="published_v1.6.9" and "POSTY_DECORATION:" in result.stderr
                     and "POSTY_AUDIT warm-check-click " in result.stdout)
            if not known:
                print(result.stdout); print(result.stderr); raise SystemExit(result.returncode)
            print("EXPECTED_PUBLISHED_DECORATION_FAILURE: timings collected before the verified final artwork assertion; baseline is not counted as a functional pass")
        for line in result.stdout.splitlines():
            if line.startswith("POSTY_VISUAL "):
                visuals.setdefault(name, set()).add(line)
            if not line.startswith(("POSTY_AUDIT ", "POSTY_BENCH activation ")): continue
            _, label, *numbers = line.split()
            values.setdefault(name, {}).setdefault(label, []).append([float(n) for n in numbers])
assert visuals.get('approved') == visuals.get('candidate') and len(visuals.get('candidate', [])) == 1, 'visual-property snapshot changed'
print('PASS: surfaces/artwork/native geometry/class text/icons remain unchanged outside the intentional Quick Attach EUI item-slot treatment; native text ownership retained.')
ranges={}
summary={}
for name, workloads in values.items():
    summary[name]={};ranges[name]={}
    for label, rows in workloads.items():
        assert len(rows)==5
        summary[name][label]=[statistics.median(c) for c in zip(*rows)]
        ranges[name][label]=[min(r[0] for r in rows),max(r[0] for r in rows)]
print("POSTY_AUDIT_JSON",json.dumps(summary,sort_keys=True))
print("POSTY_TIME_RANGES_JSON",json.dumps(ranges,sort_keys=True))
print("Audit columns: ms, GC-stopped allocations KiB, post-GC retained delta KiB, frames, textures, FontStrings, hooks, events, writes, geometry writes, hierarchy reads, callbacks, font writes.")
print("Activation retains legacy columns: ms, pre-GC allocation KiB, frames, textures, hooks, zero placeholder.")
print("Ubuntu hosted Lua 5.4, five paired fresh-state trials. Private dropdown is actual 1.0.15 source; other UI and EUI rendering helpers are fixtures. Not live WoW taint/rendering/FPS proof.")


# Baseline fails the exact same Quick Attach layer/type assertions.
env=dict(os.environ,POSTY_SKIN=str(baseline),POSTY_EXPECT_NATIVE_TEXT="1",POSTY_EXPECT_QA="1")
result=subprocess.run([sys.executable,"-c",runner],env=env,text=True,capture_output=True)
assert result.returncode and "POSTY_QA_LAYER" in result.stderr, result.stdout+result.stderr
print("PASS sensitivity: c5ce6fc5 fails POSTY_QA layer/slot regression; candidate passes.")
# Retain the independent historical native-text failure proof.
published=Path("/tmp/posty-published.lua")
published.write_bytes(urllib.request.urlopen("https://raw.githubusercontent.com/oopsie-glitch/EUI-AddonSkins/5648e521a89d4715128aaf7fa3c7427790203b5e/EUIAddonSkins/Skins/PostyForever.lua",timeout=30).read())
env=dict(os.environ,POSTY_SKIN=str(published),POSTY_EXPECT_NATIVE_TEXT="1",POSTY_EXPECT_QA="0")
result=subprocess.run([sys.executable,"-c",runner],env=env,text=True,capture_output=True)
assert result.returncode and "POSTY_NATIVE_TEXT" in result.stderr
print("PASS sensitivity: published runtime still fails POSTY_NATIVE_TEXT; candidate passes.")
# The runtime diff is restricted to the QuickAttach helper and its callsite.
candidate=Path("EUIAddonSkins/Skins/PostyForever.lua").read_text()
start=candidate.index("        -- Quick Attach's ActionButtonTemplate")
stop=candidate.index("        local function InboxCheck(cb)",start)
rest=candidate[:start]+candidate[stop:]
rest=rest.replace('for i = 1, 17 do QuickAttach(_G["Postal_QuickAttachButton" .. i]) end',
 'for i = 1, 17 do Button(_G["Postal_QuickAttachButton" .. i], "icon") end')
assert rest==baseline.read_text(),"runtime changed outside Quick Attach"
print("PASS: native text/status fix and all non-Quick-Attach adapter code byte-for-byte unchanged.")
