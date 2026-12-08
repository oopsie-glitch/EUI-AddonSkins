"""Fetch pinned official Plugin API code in Actions, never ship it."""
from pathlib import Path
from urllib.request import urlopen
import hashlib
pin = "3760057b3f3642df7827c0f821b9b097617cbc1a"
base = f"https://raw.githubusercontent.com/EllesmereGaming/EllesmereUI/{pin}/"
files = {}
for name in ("PLUGINS_API.md", "EllesmereUI_Panel.lua", "EllesmereUI.toc", "EllesmereUI_ClientGate.lua", "EllesmereUI_GlobalSearch.lua",
             "EllesmereUIOptions/EllesmereUI_Widgets.lua", "EllesmereUIOptions/EllesmereUI_Widgets_Rows.lua"):
    data = urlopen(base + name, timeout=60).read()
    files[name] = data.decode()
    print(name, hashlib.sha256(data).hexdigest())
Path("/tmp/eui-plugin-client.lua").write_text(files["EllesmereUI_ClientGate.lua"])
panel = files["EllesmereUI_Panel.lua"]
api = "EllesmereUI.PLUGIN_API_VERSION = 7" + panel.split("EllesmereUI.PLUGIN_API_VERSION = 7", 1)[1]
api = api.split("    --  Pages from addons written before this API", 1)[0] + "\nend\n"
Path("/tmp/eui-plugin-api.lua").write_text(api)
search = files["EllesmereUI_GlobalSearch.lua"]
search = "local AbsorberW = {}\n" + search.split("local AbsorberW = {}", 1)[1]
search = search.split("function AbsorberW:TripleRow", 1)[0] + "\nreturn AbsorberW\n"
Path("/tmp/eui-plugin-search.lua").write_text(search)
assert "16001" in files["EllesmereUI.toc"] and "120105" in files["EllesmereUI.toc"]
rows = files["EllesmereUIOptions/EllesmereUI_Widgets_Rows.lua"]
for text in ('function WidgetFactory:DualRow(parent, yOffset, leftCfg, rightCfg)',
             'cfg.disabled', 'cfg.itemDisabled', 't == "labeledButton"', 't == "colorpicker"'):
    assert text in rows, text
print("Verified official shared Retail/Forever API v7, row schema and hidden-search builders at", pin)
