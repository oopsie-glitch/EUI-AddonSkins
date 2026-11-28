"""Five equivalent fresh-state hosted Lua trials, never a WoW FPS benchmark."""
import os, re, statistics, subprocess, sys
from pathlib import Path
# Reuse the trusted runtime setup and fresh-state error handling from the full runner.
runner = Path("tests/run_lua.py").read_text()
runner = re.sub(r"for test in \[.*?\]:", "for test in ['tests/posty_spec.lua']:", runner)
values = {}
for trial in range(5):
    result = subprocess.run([sys.executable, "-c", runner], text=True, capture_output=True, check=True)
    for line in result.stdout.splitlines():
        if not line.startswith("POSTY_BENCH "): continue
        _, label, *numbers = line.split()
        values.setdefault(label, []).append([float(x) for x in numbers])
for label, rows in values.items():
    assert len(rows) == 5, label
    medians = [statistics.median(column) for column in zip(*rows)]
    print(label, "five-trial medians: ms, Lua KiB delta, frames, textures, hooks, writes", medians)
print("Hosted Lua fixtures; includes native private dropdown source. Not live WoW CPU, rendering, FPS or taint proof.")
