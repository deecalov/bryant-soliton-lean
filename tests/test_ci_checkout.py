"""Windows integration controls: dirty trees and live gates block checkout."""
import ctypes
import os
from pathlib import Path
import subprocess
import tempfile
import unittest

ROOT = Path(__file__).resolve().parents[1]


@unittest.skipUnless(os.name == 'nt', 'Windows bundle lock semantics')
class CheckoutTests(unittest.TestCase):
    def setUp(self):
        scratch = ROOT / '.lake'
        scratch.mkdir(exist_ok=True)
        self.temp = tempfile.TemporaryDirectory(prefix='ci-checkout-', dir=scratch)
        self.addCleanup(self.temp.cleanup)
        self.source = Path(self.temp.name) / 'source'
        self.bundle = Path(self.temp.name) / 'bundle'
        self.source.mkdir()
        self.git(self.source, 'init', '-q')
        self.git(self.source, 'config', 'user.name', 'CI test')
        self.git(self.source, 'config', 'user.email', 'ci-test@example.invalid')
        (self.source / '.gitignore').write_bytes(b'.lake/\n')
        (self.source / 'value').write_bytes(b'one\n')
        self.commit('initial')
        subprocess.run(['git', 'clone', '-q', str(self.source), str(self.bundle)], check=True)
        (self.bundle / '.lake/gate').mkdir(parents=True)
        (self.bundle / '.lake/keep').write_bytes(b'cache')
        (self.source / 'value').write_bytes(b'two\n')
        self.commit('next')

    def git(self, root, *args):
        return subprocess.check_output(['git', '-C', str(root), *args], stderr=subprocess.STDOUT)

    def commit(self, message):
        self.git(self.source, 'add', '.')
        self.git(self.source, 'commit', '-qm', message)

    def select(self):
        return subprocess.run(['powershell.exe', '-NoProfile', '-ExecutionPolicy', 'Bypass',
            '-File', str(ROOT / 'ci/select_bundle_ref.ps1'), '-SourceRepository', str(self.source),
            '-BundleProject', str(self.bundle)], capture_output=True)

    def test_clean_checkout_preserves_cache(self):
        result = self.select()
        self.assertEqual(result.returncode, 0, result.stdout + result.stderr)
        self.assertEqual(self.git(self.bundle, 'rev-parse', 'HEAD'), self.git(self.source, 'rev-parse', 'HEAD'))
        self.assertEqual((self.bundle / '.lake/keep').read_bytes(), b'cache')

    def test_dirty_tree_is_preserved(self):
        original = self.git(self.bundle, 'rev-parse', 'HEAD')
        (self.bundle / 'value').write_bytes(b'user changes\n')
        result = self.select()
        self.assertNotEqual(result.returncode, 0)
        self.assertIn(b'bundle has local changes', result.stderr)
        self.assertEqual((self.bundle / 'value').read_bytes(), b'user changes\n')
        self.assertEqual(self.git(self.bundle, 'rev-parse', 'HEAD'), original)

    def test_running_gate_blocks_checkout(self):
        kernel = ctypes.WinDLL('kernel32', use_last_error=True)
        kernel.CreateFileW.argtypes = [ctypes.c_wchar_p, ctypes.c_ulong, ctypes.c_ulong,
                                     ctypes.c_void_p, ctypes.c_ulong, ctypes.c_ulong, ctypes.c_void_p]
        kernel.CreateFileW.restype = ctypes.c_void_p
        kernel.CloseHandle.argtypes = [ctypes.c_void_p]
        handle = kernel.CreateFileW(str(self.bundle / '.lake/gate/gate.lock'),
                                    0xC0000000, 0, None, 4, 0x80, None)
        self.assertNotEqual(handle, ctypes.c_void_p(-1).value)
        try:
            original = self.git(self.bundle, 'rev-parse', 'HEAD')
            result = self.select()
            self.assertNotEqual(result.returncode, 0)
            self.assertIn(b'gate.lock', result.stderr)
            self.assertNotIn(b'git failed', result.stderr)
            self.assertEqual(self.git(self.bundle, 'rev-parse', 'HEAD'), original)
        finally:
            kernel.CloseHandle(handle)


if __name__ == '__main__':
    unittest.main()
