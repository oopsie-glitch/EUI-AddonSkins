"""Minimal PUC Lua 5.4 ctypes bindings for repository validation.

Supports the standard Lua double-number ABI and cdecl exports. lua.h,
luaconf.h, lauxlib.h and lualib.h define these signatures; LUA_KCONTEXT is
intptr_t (or ptrdiff_t), including on Windows where C long is only 32 bits.
"""
from contextlib import contextmanager
import ctypes
import os
from pathlib import Path


DEFAULT_LIBRARY = 'liblua5.4.so.0'
LuaKContext = ctypes.c_ssize_t
LuaKFunction = ctypes.CFUNCTYPE(
    ctypes.c_int, ctypes.c_void_p, ctypes.c_int, LuaKContext)
NULL_CONTINUATION = LuaKFunction()

# Explicit return types matter: ctypes otherwise assumes C int, even for void
# functions and pointers. size_t * is not a generic void * in lua_tolstring.
_SIGNATURES = {
    'lua_version': ([ctypes.c_void_p], ctypes.c_double),
    'luaL_newstate': ([], ctypes.c_void_p),
    'luaL_openlibs': ([ctypes.c_void_p], None),
    'luaL_loadfilex': (
        [ctypes.c_void_p, ctypes.c_char_p, ctypes.c_char_p], ctypes.c_int),
    'luaL_loadstring': ([ctypes.c_void_p, ctypes.c_char_p], ctypes.c_int),
    'lua_pcallk': ([ctypes.c_void_p, ctypes.c_int, ctypes.c_int,
                    ctypes.c_int, LuaKContext, LuaKFunction], ctypes.c_int),
    'lua_tolstring': (
        [ctypes.c_void_p, ctypes.c_int, ctypes.POINTER(ctypes.c_size_t)],
        ctypes.c_char_p),
    'lua_close': ([ctypes.c_void_p], None),
}


def load_lua():
    """Load exactly Lua 5.4, using an absolute EUI_LUA_LIBRARY override.

    No search for alternate Lua versions or dependency installation occurs.
    Python and the library must have matching architectures. Custom Lua numeric
    ABIs (for example LUA_32BITS or long double) are unsupported.
    """
    library = os.environ.get('EUI_LUA_LIBRARY', DEFAULT_LIBRARY)
    if 'EUI_LUA_LIBRARY' in os.environ and not Path(library).is_absolute():
        raise RuntimeError('EUI_LUA_LIBRARY must be an absolute library path')
    try:
        lua = ctypes.CDLL(library)
    except OSError as exc:
        raise RuntimeError(
            f'Cannot load Lua 5.4 library {library!r}: {exc}. '
            'Set EUI_LUA_LIBRARY to an absolute path to a PUC Lua 5.4 '
            'shared library matching the Python architecture; ensure its '
            'dependencies are available.') from exc
    for name, (argtypes, restype) in _SIGNATURES.items():
        try:
            function = getattr(lua, name)
        except AttributeError as exc:
            raise RuntimeError(
                f'Lua library {library!r} is missing required symbol {name}; '
                'use a PUC Lua 5.4 shared library.') from exc
        function.argtypes = argtypes
        function.restype = restype
    version = lua.lua_version(None)
    if version != 504:
        raise RuntimeError(
            f'Lua library {library!r} reports API version {version!r}; '
            'expected 504 (PUC Lua 5.4 with the standard double-number ABI).')
    return lua


@contextmanager
def lua_state(lua):
    """Allocate/open one state and close it on every Python exit path."""
    state = lua.luaL_newstate()
    if not state:
        raise RuntimeError('Lua 5.4 state allocation failed (luaL_newstate returned NULL)')
    try:
        lua.luaL_openlibs(state)
        yield state
    finally:
        lua.lua_close(state)
