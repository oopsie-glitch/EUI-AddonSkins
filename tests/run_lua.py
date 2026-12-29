"""Run Lua using the system library; no downloaded test dependencies."""
import ctypes
from pathlib import Path

lua = ctypes.CDLL('liblua5.4.so.0')
lua.luaL_newstate.restype = ctypes.c_void_p
lua.luaL_openlibs.argtypes = [ctypes.c_void_p]
lua.luaL_loadfilex.argtypes = [ctypes.c_void_p, ctypes.c_char_p, ctypes.c_char_p]
lua.lua_pcallk.argtypes = [ctypes.c_void_p, ctypes.c_int, ctypes.c_int, ctypes.c_int, ctypes.c_longlong, ctypes.c_void_p]
lua.lua_tolstring.argtypes = [ctypes.c_void_p, ctypes.c_int, ctypes.c_void_p]
lua.lua_tolstring.restype = ctypes.c_char_p
lua.lua_close.argtypes = [ctypes.c_void_p]
state = lua.luaL_newstate()
lua.luaL_openlibs(state)
try:
    for path in Path('EUIAddonSkins').rglob('*.lua'):
        rc = lua.luaL_loadfilex(state, str(path).encode(), None)
        if rc:
            raise RuntimeError(lua.lua_tolstring(state, -1, None).decode())
    for test in ['tests/package_spec.lua', 'tests/loader_spec.lua', 'tests/loader_modules_spec.lua', 'tests/skin_spec.lua', 'tests/collection_spec.lua', 'tests/toggles_spec.lua', 'tests/accent_spec.lua', 'tests/features_spec.lua', 'tests/new_addons_spec.lua', 'tests/batch_spec.lua', 'tests/scoped_decoration_spec.lua', 'tests/bugsack_navigation_spec.lua', 'tests/menus_spec.lua', 'tests/performance_spec.lua', 'tests/legacy_controls_spec.lua', 'tests/gargul_contrast_spec.lua', 'tests/gargul_queue_spec.lua', 'tests/details_spec.lua', 'tests/threat_spec.lua', 'tests/pallypower_spec.lua', 'tests/auctionator_modern_spec.lua', 'tests/btwquests_spec.lua', 'tests/dbm_hud_spec.lua', 'tests/rxp_options_spec.lua', 'tests/settings_spec.lua', 'tests/settings_ui_spec.lua', 'tests/plugin_settings_spec.lua', 'tests/spy_spec.lua', 'tests/spy_sharedmedia_spec.lua', 'tests/kiwifarm_settings_spec.lua', 'tests/myslot_spec.lua', 'tests/allthethings_spec.lua', 'tests/grm_spec.lua', 'tests/manargl_spec.lua', 'tests/guildy_spec.lua', 'tests/simulationcraft_spec.lua', 'tests/rclootcouncil_spec.lua', 'tests/premadegroupsfilter_spec.lua', 'tests/pawn_spec.lua', 'tests/rarescanner_spec.lua', 'tests/hekilight_spec.lua', 'tests/scrap_spec.lua', 'tests/questcompletist_spec.lua', 'tests/worldquestslist_spec.lua', 'tests/angrierworldquests_spec.lua', 'tests/litemount_spec.lua', 'tests/handynotes_spec.lua', 'tests/craftsim_spec.lua', 'tests/talentloadoutmanager_spec.lua', 'tests/homebound_spec.lua', 'tests/decorvendor_spec.lua', 'tests/novainstancetracker_spec.lua', 'tests/atlas_spec.lua', 'tests/oneforall_spec.lua', 'tests/oneforall_forever_spec.lua', 'tests/huntersfieldguide_spec.lua', 'tests/itemtree_spec.lua', 'tests/details_native_spec.lua', 'tests/details_native_layout_spec.lua', 'tests/details_native_persistence_spec.lua', 'tests/font_height_spec.lua', 'tests/lfgforever_spec.lua', 'tests/cheapupgrades_spec.lua', 'tests/auctionator_tabs_spec.lua', 'tests/posty_spec.lua', 'tests/shortestpath_source_spec.lua', 'tests/shortestpath_tracker_spec.lua', 'tests/shortestpath_compass_spec.lua', 'tests/shortestpath_utilities_spec.lua', 'tests/shortestpath_mixed_audit.lua']:
        rc = lua.luaL_loadfilex(state, test.encode(), None)
        if not rc:
            rc = lua.lua_pcallk(state, 0, 0, 0, 0, None)
        if rc:
            raise RuntimeError(lua.lua_tolstring(state, -1, None).decode())
finally:
    lua.lua_close(state)
