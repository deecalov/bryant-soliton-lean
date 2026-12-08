"""Reject omitted, injected and changed replay inputs before running the kernel."""
from pathlib import Path
import sys
import tempfile
import unittest

ROOT = Path(__file__).resolve().parents[1]
sys.path[:0] = [str(ROOT/'ci'), str(ROOT/'scripts')]
import run_linux_check
import gate_evidence as evidence


class ReplayInputTests(unittest.TestCase):
    def setUp(self):
        scratch = ROOT/'.lake'
        scratch.mkdir(exist_ok=True)
        self.temp = tempfile.TemporaryDirectory(prefix='linux-input-', dir=scratch)
        self.addCleanup(self.temp.cleanup)
        self.root = Path(self.temp.name)
        (self.root/'packages').mkdir()
        (self.root/'mathlib4').mkdir()
        self.source = self.root/'project/Example.lean'
        self.source.parent.mkdir()
        self.source.write_bytes(b'theorem example : True := True.intro\n')
        self.olean = self.root/'project/.lake/build/lib/lean/Example.olean'
        self.olean.parent.mkdir(parents=True)
        self.olean.write_bytes(b'fixture')
        self.manifest = {'files':[{'path':p.relative_to(self.root).as_posix(),
            'bytes':p.stat().st_size, 'sha256':evidence.sha256(p)} for p in [self.source,self.olean]]}

    def test_changed_cache_is_rejected(self):
        self.assertEqual(run_linux_check.artifact_identity(self.root,self.manifest)['files'],2)
        self.olean.write_bytes(b'altered')
        with self.assertRaisesRegex(ValueError,'Changed replay input'):
            run_linux_check.artifact_identity(self.root,self.manifest)

    def test_manifest_cannot_omit_an_existing_cache(self):
        self.manifest['files'].pop()
        with self.assertRaisesRegex(ValueError,'exact artifact/source inventory'):
            run_linux_check.artifact_identity(self.root,self.manifest)

    def test_additional_importable_cache_is_rejected(self):
        self.olean.with_name('Injected.olean').write_bytes(b'injected')
        with self.assertRaisesRegex(ValueError,'exact artifact/source inventory'):
            run_linux_check.artifact_identity(self.root,self.manifest)


if __name__ == '__main__':
    unittest.main()
