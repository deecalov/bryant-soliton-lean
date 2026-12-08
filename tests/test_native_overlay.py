"""Regression: a populated dependency cache must still permit a cold build."""
from pathlib import Path
import hashlib
import sys
import tempfile
import unittest

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / 'geometry/ci'))
import verify_parabolic_weak_type as weak_type


class NativeOverlayTests(unittest.TestCase):
    def test_populated_cache_excludes_all_eight_cold_modules_and_companions(self):
        modules = [module for module, _ in weak_type.checkpoint.NATIVE_NEW]
        self.assertEqual(len(modules), 8)
        companions = ['.olean', '.olean.private', '.olean.server', '.ilean', '.ir', '.trace']
        with tempfile.TemporaryDirectory(prefix='bryant-native-overlay-') as directory:
            root = Path(directory).resolve()
            self.assertTrue(root.is_relative_to(Path(tempfile.gettempdir()).resolve()))
            cache = root / 'cache'
            out = root / 'overlay'
            cold_paths = []
            for module in modules:
                stem = Path(module.removeprefix('DifferentialGeometry.').replace('.', '/'))
                for suffix in companions:
                    relative = stem.parent / (stem.name + suffix)
                    p = cache / relative
                    p.parent.mkdir(parents=True, exist_ok=True)
                    p.write_bytes(('original ' + relative.as_posix()).encode())
                    cold_paths.append(relative)
            neighbors = [Path('Other.olean'), Path('Analysis/Parabolic/Euclidean/HeatKernel/Hessian/L2Extra.olean'),
                         Path('Analysis/Parabolic/Euclidean/HeatKernel/Hessian/L2/Child.olean')]
            for relative in neighbors:
                p = cache / relative
                p.parent.mkdir(parents=True, exist_ok=True)
                p.write_bytes(('keep ' + relative.as_posix()).encode())
            before = {p.relative_to(cache): hashlib.sha256(p.read_bytes()).hexdigest()
                      for p in cache.rglob('*') if p.is_file()}
            try:
                weak_type.checkpoint.populate_native_overlay(cache, out, modules)
            except OSError as error:
                if getattr(error, 'winerror', None) == 1314:
                    self.skipTest('Creating symbolic links needs the Windows symlink privilege')
                raise
            for relative in cold_paths:
                self.assertFalse((out / relative).exists())
                self.assertFalse((out / relative).is_symlink())
                (out / relative).parent.mkdir(parents=True, exist_ok=True)
                (out / relative).write_bytes(b'fresh cold artifact')
            for relative in neighbors:
                self.assertTrue((out / relative).is_symlink())
                self.assertEqual((out / relative).read_bytes(), (cache / relative).read_bytes())
            after = {p.relative_to(cache): hashlib.sha256(p.read_bytes()).hexdigest()
                     for p in cache.rglob('*') if p.is_file()}
            self.assertEqual(before, after)


if __name__ == '__main__':
    unittest.main()
