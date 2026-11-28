"""Inspect the exact CurseForge release without executing or redistributing it."""
import hashlib, io, json, urllib.request, zipfile, difflib
URL = "https://edge.forgecdn.net/files/9847/401/Posty_Foreverv1.0.15.zip"
data = urllib.request.urlopen(URL, timeout=60).read()
print("Posty release SHA256:", hashlib.sha256(data).hexdigest())
with zipfile.ZipFile(io.BytesIO(data)) as z:
    assert len(data) < 2_000_000 and sum(i.file_size for i in z.infolist()) < 5_000_000
    entries = {n.replace(chr(92), "/"): n for n in z.namelist()}
    names = list(entries)
    print("Archive files:", json.dumps(names))
    toc = next(n for n in names if n.endswith("/Posty_Forever.toc"))
    print("TOC:", z.read(entries[toc]).decode("utf-8-sig"))
    assert "## Version: 1.0.15" in z.read(entries[toc]).decode("utf-8-sig")
    for name in names:
        if not ("/core/" in name or "/modules/" in name) or not name.endswith(".lua"): continue
        text = z.read(entries[name]).decode("utf-8-sig")
        old = urllib.request.urlopen("https://raw.githubusercontent.com/EfkaBz/Posty-Forever/b47e356986d738feaf5a13158ac6b14705599da9/" + name, timeout=30).read().decode("utf-8-sig")
        diff = list(difflib.unified_diff(old.splitlines(), text.splitlines(), n=2))
        print(name, "identical" if not diff else "changed", hashlib.sha256(z.read(entries[name])).hexdigest())
        if diff:
            # Focused review of differences only; never output complete addon files.
            assert len(diff) < 500
            print("\n".join(diff))
