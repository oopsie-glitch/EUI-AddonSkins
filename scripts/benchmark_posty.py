"""Paired source-backed Posty audit: identical fixtures, five fresh states per revision."""
import json, os, re, statistics, subprocess, sys, urllib.request
from pathlib import Path
BASE = "a947fd434578c9a07d34a23980e705f00d558ec0"
baseline = Path("/tmp/posty-approved.lua")
baseline.write_bytes(urllib.request.urlopen(
    f"https://raw.githubusercontent.com/oopsie-glitch/EUI-AddonSkins/{BASE}/EUIAddonSkins/Skins/PostyForever.lua", timeout=30).read())
runner = Path("tests/run_lua.py").read_text()
runner = re.sub(r"for test in \[.*?\]:", "for test in ['tests/posty_spec.lua']:", runner)
values = {}
visuals = {}
for trial in range(5):
    order = [("approved", str(baseline)), ("candidate", "EUIAddonSkins/Skins/PostyForever.lua")]
    if trial % 2: order.reverse()
    for name, skin in order:
        env = dict(os.environ, POSTY_SKIN=skin, POSTY_AUDIT="1", POSTY_BENCH="1", POSTY_EXPECT_OPTIMIZED="1" if name=="candidate" else "0")
        result = subprocess.run([sys.executable, "-c", runner], env=env, text=True, capture_output=True)
        if result.returncode:
            print(result.stdout); print(result.stderr); raise SystemExit(result.returncode)
        for line in result.stdout.splitlines():
            if line.startswith("POSTY_VISUAL "):
                visuals.setdefault(name, set()).add(line)
            if not line.startswith(("POSTY_AUDIT ", "POSTY_BENCH activation ")): continue
            _, label, *numbers = line.split()
            values.setdefault(name, {}).setdefault(label, []).append([float(n) for n in numbers])
assert visuals.get('approved') == visuals.get('candidate') and len(visuals.get('candidate', [])) == 1, 'visual-property snapshot changed'
print('PASS: native geometry, class text/icons and approved texture colour/size/tint/crop snapshots match baseline.')
summary={}
for name, workloads in values.items():
    summary[name]={}
    for label, rows in workloads.items():
        assert len(rows)==5
        summary[name][label]=[statistics.median(c) for c in zip(*rows)]
print("POSTY_AUDIT_JSON",json.dumps(summary,sort_keys=True))
print("Audit columns: ms, GC-stopped allocations KiB, post-GC retained delta KiB, frames, textures, FontStrings, hooks, events, writes, geometry writes, hierarchy reads, callbacks, font writes.")
print("Activation retains legacy columns: ms, pre-GC allocation KiB, frames, textures, hooks, zero placeholder.")
print("Ubuntu hosted Lua 5.4, five paired fresh-state trials. Private dropdown is actual 1.0.15 source; other UI and EUI rendering helpers are fixtures. Not live WoW taint/rendering/FPS proof.")

# Sensitivity: the approved implementation must fail the new hidden-work assertion.
env = dict(os.environ, POSTY_SKIN=str(baseline), POSTY_EXPECT_OPTIMIZED="1")
result = subprocess.run([sys.executable, "-c", runner], env=env, text=True, capture_output=True)
assert result.returncode and "POSTY_OPT_HIDDEN" in result.stderr, "baseline did not reproduce hidden-work defect"
print("PASS sensitivity: approved runtime fails POSTY_OPT_HIDDEN; candidate passes identical strict assertions.")
