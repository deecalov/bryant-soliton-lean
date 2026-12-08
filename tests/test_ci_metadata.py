"""Controls for portable identities and omitted/tampered execution artifacts."""
import hashlib
import json
from pathlib import Path, PureWindowsPath
import sys
import tempfile
import unittest

ROOT = Path(__file__).resolve().parents[1]
sys.path[:0] = [str(ROOT / 'scripts'), str(ROOT / 'ci')]
import check_metadata
import gate_evidence as evidence
import generate_source_manifest as manifest
import generate_claims


class MetadataTests(unittest.TestCase):
    def setUp(self):
        scratch = ROOT / '.lake'
        scratch.mkdir(exist_ok=True)
        self.temp = tempfile.TemporaryDirectory(prefix='metadata-test-', dir=scratch)
        self.addCleanup(self.temp.cleanup)
        self.root = Path(self.temp.name)

    def test_rebuilding_registry_preserves_curated_claims(self):
        registry = json.loads(generate_claims.CLAIMS.read_bytes())
        self.assertEqual(generate_claims.bootstrap(), registry)

    def test_portable_identity_preserves_original_windows_order(self):
        names = ['z.lean', 'A/z.lean', 'a.lean', 'B.lean', 'A/A.lean']
        for name in names:
            path = self.root / name
            path.parent.mkdir(parents=True, exist_ok=True)
            path.write_bytes(name.encode())
        expected_order = sorted(names, key=PureWindowsPath)
        digest = hashlib.sha256()
        for name in expected_order:
            record = [name, evidence.sha256(self.root / name)]
            digest.update((json.dumps(record, separators=(',', ':')) + '\n').encode())
        self.assertEqual(evidence.identity(self.root, reversed([self.root/n for n in names])),
                         {'sha256': digest.hexdigest(), 'files': len(names)})
        generated = json.loads(manifest.generate(self.root, self.root / 'SOURCE_MANIFEST.json'))
        self.assertEqual([entry['path'] for entry in generated['files']], expected_order)

    def execution_fixture(self):
        artifacts = {}
        for name, relative in check_metadata.EXECUTION_FILES.items():
            path = self.root / 'external/mpfi_reproducer/output/precision_256' / relative
            path.parent.mkdir(parents=True, exist_ok=True)
            path.write_bytes(b'valid')
            artifacts[name] = {'bytes': 5, 'sha256': evidence.sha256(path)}
        evidence.write_json(self.root / 'external/MPFI_EXECUTION_20260821.json', {
            'result': {'pass': True, 'exact_audit_checks_all_true': True,
                       'deterministic_reference_match': True}, 'artifacts': artifacts})

    def test_missing_and_same_length_tampered_execution_artifact_fail(self):
        self.execution_fixture()
        self.assertEqual(check_metadata.execution_problems(self.root), [])
        path = self.root / 'external/mpfi_reproducer/output/precision_256/results/atlas_data.bin'
        path.write_bytes(b'wrong')
        self.assertEqual(len(check_metadata.execution_problems(self.root)), 1)
        path.unlink()
        self.assertEqual(len(check_metadata.execution_problems(self.root)), 1)

    def test_uncompiled_lean_file_cannot_hide_proof_bypass(self):
        (self.root / 'Extra.lean').write_text('theorem forged : False := by sorry\n')
        self.assertEqual(check_metadata.source_problems(self.root), ['Forbidden proof token in Extra.lean'])


if __name__ == '__main__':
    unittest.main()
