"""Loader failures, ABI declarations and execution against the selected Lua 5.4."""
import ctypes
import os
from pathlib import Path
import subprocess
import sys
import tempfile
import unittest
from unittest.mock import Mock, patch

from lua_runtime import load_lua, lua_state, LuaKContext, LuaKFunction, NULL_CONTINUATION


class LoaderTests(unittest.TestCase):
    def library(self, version=504):
        lua = Mock()
        lua.lua_version.return_value = version
        return lua

    def test_linux_default(self):
        with patch.dict(os.environ, {}, clear=True), patch(
                'lua_runtime.ctypes.CDLL', return_value=self.library()) as cdll:
            load_lua()
        cdll.assert_called_once_with('liblua5.4.so.0')

    def test_absolute_override(self):
        path = str(Path('selected-lua-library').resolve())
        with patch.dict(os.environ, {'EUI_LUA_LIBRARY': path}), patch(
                'lua_runtime.ctypes.CDLL', return_value=self.library()) as cdll:
            load_lua()
        cdll.assert_called_once_with(path)

    def test_relative_or_empty_override_rejected(self):
        for path in ('', 'lua54.dll', '../lua54.dll'):
            with self.subTest(path=path), patch.dict(
                    os.environ, {'EUI_LUA_LIBRARY': path}), patch(
                    'lua_runtime.ctypes.CDLL') as cdll:
                with self.assertRaisesRegex(RuntimeError, 'absolute library path'):
                    load_lua()
                cdll.assert_not_called()

    def test_loading_error_is_actionable_without_fallback(self):
        failure = OSError('wrong architecture or missing dependency')
        with patch('lua_runtime.ctypes.CDLL', side_effect=failure) as cdll:
            with self.assertRaisesRegex(RuntimeError, 'EUI_LUA_LIBRARY.*architecture') as caught:
                load_lua()
        self.assertIs(caught.exception.__cause__, failure)
        self.assertEqual(cdll.call_count, 1)

    def test_missing_library(self):
        with tempfile.TemporaryDirectory() as directory:
            path = str(Path(directory) / 'nonexistent-lua-library')
            with patch.dict(os.environ, {'EUI_LUA_LIBRARY': path}):
                with self.assertRaisesRegex(RuntimeError, 'Cannot load Lua 5.4 library'):
                    load_lua()

    def test_required_symbols(self):
        names = ('lua_version', 'luaL_newstate', 'luaL_openlibs',
                 'luaL_loadfilex', 'luaL_loadstring', 'lua_pcallk',
                 'lua_tolstring', 'lua_close')
        for name in names:
            lua = self.library()
            delattr(lua, name)
            with self.subTest(symbol=name), patch(
                    'lua_runtime.ctypes.CDLL', return_value=lua):
                with self.assertRaisesRegex(RuntimeError, f'missing required symbol {name}'):
                    load_lua()

    def test_wrong_version_rejected(self):
        for version in (503, 505, float('nan')):
            lua = self.library(version)
            with self.subTest(version=version), patch(
                    'lua_runtime.ctypes.CDLL', return_value=lua):
                with self.assertRaisesRegex(RuntimeError, 'expected 504'):
                    load_lua()
                lua.luaL_newstate.assert_not_called()

    def test_allocation_failure(self):
        lua = self.library()
        lua.luaL_newstate.return_value = None
        with self.assertRaisesRegex(RuntimeError, 'state allocation failed'):
            with lua_state(lua):
                self.fail('NULL state was used')
        lua.luaL_openlibs.assert_not_called()
        lua.lua_close.assert_not_called()

    def test_state_closed_after_success(self):
        lua = self.library()
        with lua_state(lua) as state:
            self.assertIs(state, lua.luaL_newstate.return_value)
            lua.luaL_openlibs.assert_called_once_with(state)
            lua.lua_close.assert_not_called()
        lua.lua_close.assert_called_once_with(state)

    def test_state_closed_after_initialization_or_body_error(self):
        for during_open in (True, False):
            lua = self.library()
            failure = RuntimeError('sentinel')
            if during_open:
                lua.luaL_openlibs.side_effect = failure
            with self.subTest(during_open=during_open):
                with self.assertRaises(RuntimeError) as caught:
                    with lua_state(lua):
                        raise failure
                self.assertIs(caught.exception, failure)
                lua.lua_close.assert_called_once_with(lua.luaL_newstate.return_value)


class RuntimeTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.lua = load_lua()

    def test_header_signatures(self):
        # Lua 5.4 lua.h/lauxlib.h/lualib.h; no platform-dependent C long.
        lua = self.lua
        self.assertEqual(lua.lua_version.argtypes, [ctypes.c_void_p])
        self.assertIs(lua.lua_version.restype, ctypes.c_double)
        self.assertEqual(lua.lua_version(None), 504)
        self.assertEqual(lua.luaL_newstate.argtypes, [])
        self.assertIs(lua.luaL_newstate.restype, ctypes.c_void_p)
        for function in (lua.luaL_openlibs, lua.lua_close):
            self.assertEqual(function.argtypes, [ctypes.c_void_p])
            self.assertIsNone(function.restype)
        self.assertEqual(lua.luaL_loadfilex.argtypes,
                         [ctypes.c_void_p, ctypes.c_char_p, ctypes.c_char_p])
        self.assertEqual(lua.luaL_loadstring.argtypes, [ctypes.c_void_p, ctypes.c_char_p])
        self.assertEqual(lua.lua_pcallk.argtypes,
                         [ctypes.c_void_p, ctypes.c_int, ctypes.c_int,
                          ctypes.c_int, LuaKContext, LuaKFunction])
        for function in (lua.luaL_loadfilex, lua.luaL_loadstring, lua.lua_pcallk):
            self.assertIs(function.restype, ctypes.c_int)
        self.assertEqual(lua.lua_tolstring.argtypes,
                         [ctypes.c_void_p, ctypes.c_int, ctypes.POINTER(ctypes.c_size_t)])
        self.assertIs(lua.lua_tolstring.restype, ctypes.c_char_p)

    def test_pointer_sized_signed_context_and_callback(self):
        self.assertEqual(ctypes.sizeof(LuaKContext), ctypes.sizeof(ctypes.c_void_p))
        self.assertEqual(LuaKContext(-1).value, -1)
        seen = []

        @LuaKFunction
        def continuation(state, status, context):
            seen.append((state, status, context))
            return 7

        # Cross the ctypes callback boundary with values wider than Windows long.
        context = (1 << (ctypes.sizeof(LuaKContext) * 8 - 2)) + 123
        for value in (context, -context):
            self.assertEqual(continuation(None, 42, value), 7)
            self.assertEqual(seen[-1], (None, 42, value))
        self.assertFalse(NULL_CONTINUATION)

    def test_lua_execution(self):
        with lua_state(self.lua) as state:
            self.assertEqual(self.lua.luaL_loadstring(
                state, b'assert(_VERSION == "Lua 5.4"); assert(math.sqrt(81) == 9)'), 0)
            self.assertEqual(self.lua.lua_pcallk(state, 0, 0, 0, 0, NULL_CONTINUATION), 0)

    def test_lua_file_execution(self):
        with tempfile.TemporaryDirectory() as directory:
            path = Path(directory) / 'fixture.lua'
            path.write_text('assert(6 * 7 == 42)', encoding='utf-8')
            with lua_state(self.lua) as state:
                self.assertEqual(self.lua.luaL_loadfilex(state, str(path).encode(), None), 0)
                self.assertEqual(self.lua.lua_pcallk(state, 0, 0, 0, 0, NULL_CONTINUATION), 0)

    def test_lua_syntax_error(self):
        with lua_state(self.lua) as state:
            self.assertNotEqual(self.lua.luaL_loadstring(state, b'local ='), 0)
            self.assertIn(b'<name> expected', self.lua.lua_tolstring(state, -1, None))

    def test_lua_error_propagation_and_length(self):
        with lua_state(self.lua) as state:
            self.assertEqual(self.lua.luaL_loadstring(state, b'error("loader sentinel")'), 0)
            self.assertNotEqual(self.lua.lua_pcallk(state, 0, 0, 0, 0, NULL_CONTINUATION), 0)
            length = ctypes.c_size_t()
            message = self.lua.lua_tolstring(state, -1, ctypes.byref(length))
            self.assertIn(b'loader sentinel', message)
            self.assertEqual(length.value, len(message))


class RunnerTests(unittest.TestCase):
    def run_fixture(self, directory):
        runner = Path(__file__).with_name('run_lua.py').resolve()
        return subprocess.run([sys.executable, str(runner)], cwd=directory,
                              capture_output=True, text=True, check=False)

    def test_runtime_compilation_error_reaches_python(self):
        with tempfile.TemporaryDirectory() as directory:
            addon = Path(directory) / 'EUIAddonSkins'
            addon.mkdir()
            (addon / 'broken.lua').write_text('local =', encoding='utf-8')
            result = self.run_fixture(directory)
        self.assertNotEqual(result.returncode, 0)
        self.assertIn('RuntimeError:', result.stderr)
        self.assertIn('broken.lua', result.stderr)
        self.assertIn('<name> expected', result.stderr)

    def test_test_error_reaches_python(self):
        with tempfile.TemporaryDirectory() as directory:
            tests = Path(directory) / 'tests'
            tests.mkdir()
            (tests / 'package_spec.lua').write_text(
                'error("runner sentinel")', encoding='utf-8')
            result = self.run_fixture(directory)
        self.assertNotEqual(result.returncode, 0)
        self.assertIn('RuntimeError:', result.stderr)
        self.assertIn('runner sentinel', result.stderr)


if __name__ == '__main__':
    unittest.main()
