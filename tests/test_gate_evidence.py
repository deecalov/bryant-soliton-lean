"""Regression controls for false release claims, source drift and stale evidence."""
import contextlib
import copy
import io
import json
from pathlib import Path
import sys
import tempfile
import unittest
from unittest.mock import patch

PROJECT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(PROJECT / 'scripts'))
import gate_evidence as evidence
import summarize_gate_log as summary
import audit_axioms
import run_negative_controls as negatives
import generate_source_manifest as source_manifest


class GateEvidenceTests(unittest.TestCase):
    def test_worktree_gitfile_is_not_a_portable_source(self):
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            (root / 'Example.lean').write_text('example : True := True.intro\n')
            before = evidence.identity(root, evidence.files_under(root))
            (root / '.git').write_text('gitdir: C:/machine-specific/worktrees/r14\n')
            self.assertEqual(before, evidence.identity(root, evidence.files_under(root)))
            manifest = json.loads(source_manifest.generate(root, root / 'SOURCE_MANIFEST.json'))
            self.assertEqual([record['path'] for record in manifest['files']], ['Example.lean'])

    def setUp(self):
        scratch = PROJECT / '.lake'
        scratch.mkdir(exist_ok=True)
        self.temp = tempfile.TemporaryDirectory(prefix='gate-test-', dir=scratch)
        self.addCleanup(self.temp.cleanup)
        self.root = Path(self.temp.name).resolve()
        assert self.root.is_relative_to(scratch.resolve())
        (self.root / 'Example.lean').write_text('theorem example : True := True.intro\n')
        (self.root / 'lean-toolchain').write_text('leanprover/lean4:v4.34.0-rc1\n')
        evidence.write_json(self.root / 'lake-manifest.json', {'packages': []})
        evidence.write_json(self.root / 'SOURCE_MANIFEST.json', {'files': []})
        self.registry = {'allowlist': list(summary.ALLOWED_AXIOMS),
                         'claims': [{'name': 'Example.example', 'print_name': 'example',
                                     'check_file': 'Check.lean', 'tier': 'public'}],
                         'check_files': {'Check.lean': {}}}
        evidence.write_json(self.root / 'claims.json', self.registry)
        self.artifacts = self.root / '.lake' / 'gate' / 'test-run'
        self.artifacts.mkdir(parents=True)
        self.inputs = evidence.snapshot(self.root, False)

    def run_fixture(self, profile='full', negative=True, start='', skip=None):
        run = {'receipt_version': 2, 'run_id': 'test-id', 'profile': profile,
               'negative_controls': negative, 'from': start, 'skip': skip or [],
               'started': '2026-09-05T00:00:00+00:00',
               'finished': '2026-09-05T00:00:20+00:00', 'elapsed_seconds': 20,
               'inputs_before': self.inputs, 'inputs_after': copy.deepcopy(self.inputs),
               'inputs_unchanged': True, 'audit_receipts': {}, 'sections': []}
        lines = [f"-- gate evidence start test-id {self.inputs['project']['sha256']}"]
        expected = evidence.expected_sections(run)
        run['complete'] = all(v == 'passed' for v in expected.values())
        for index, (key, status) in enumerate(expected.items()):
            lines.append(f'== {key} ==')
            if status == 'passed':
                when = f'2026-09-05T00:00:{index + 1:02d}+00:00'
                record = {'key': key, 'status': status, 'started': when, 'seconds': 0.5}
                lines.extend([f'-- section {key} started {when}', f'-- section {key} finished in 0.5 s'])
                if key == 'axioms':
                    lines.insert(-1, "'Example.example' depends on axioms: [propext]")
            else:
                record = {'key': key, 'status': status, 'reason': 'selected skip'}
                lines.append(f'-- section {key} skipped (selected skip)')
            run['sections'].append(record)
        for section, name in [('axioms', 'AXIOM_AUDIT'), ('negative', 'NEGATIVE_CONTROLS_RECEIPT')]:
            if expected[section] == 'passed':
                path = self.artifacts / (name + '.json')
                evidence.write_json(path, {'pass': True, 'source_binding': self.inputs['proof_inputs'],
                                           'run_id': run['run_id']})
                run['audit_receipts'][name] = {'path': path.relative_to(self.root).as_posix(),
                                               'sha256': evidence.sha256(path)}
        lines.append(f"-- gate evidence finish test-id {self.inputs['project']['sha256']}")
        kind = ('partial' if start or skip else 'static' if profile == 'static' else
                'full' if run['complete'] else 'partial')
        markers = {'full': 'ALL MATHLIB BRYANT CHECKS PASSED',
                   'static': 'ALL STATIC BRYANT CHECKS PASSED (profile static; no Lean elaboration)',
                   'partial': 'PARTIAL GATE COMPLETED (selected sections)'}
        lines.append(markers[kind])
        return run, lines, kind

    def validate(self, run, lines, kind, current=False):
        return summary.validate_run(run, summary.parse_sections(lines), lines, kind, self.root, current)

    def invoke_summary(self, run, lines, release=False, exit_text='exit=0 elapsed_ms=20000'):
        log = self.artifacts / 'gate.log'
        log.write_text('\n'.join(lines) + '\n', encoding='utf-8')
        exit_file = self.artifacts / 'gate.exit'
        exit_file.write_text(exit_text)
        run_file = self.artifacts / 'GATE_RUN.json'
        evidence.write_json(run_file, run)
        output = self.artifacts / 'GATE_RECEIPT.json'
        argv = ['summary', '--project', str(self.root), '--log', str(log), '--exit-file',
                str(exit_file), '--run-json', str(run_file), '--output', str(output)]
        if release:
            argv.append('--require-release')
        with patch.object(sys, 'argv', argv), contextlib.redirect_stdout(io.StringIO()):
            code = summary.main()
        return code, evidence.read_json(output)

    def test_valid_full_release(self):
        run, lines, _ = self.run_fixture()
        with patch.object(summary, 'snapshot', return_value=self.inputs):
            code, receipt = self.invoke_summary(run, lines, release=True)
        self.assertEqual(code, 0, receipt['problems'])
        self.assertTrue(receipt['gate']['release_pass'])

    def test_error_line_defeats_success_marker_and_zero_exit(self):
        run, lines, _ = self.run_fixture()
        lines.insert(-1, 'Example.lean:1:1: error: deliberately broken')
        code, receipt = self.invoke_summary(run, lines)
        self.assertEqual(code, 1)
        self.assertEqual(receipt['error_lines'], 1)
        self.assertFalse(receipt['gate']['complete'])

    def test_nonzero_exit_defeats_success_marker(self):
        run, lines, _ = self.run_fixture()
        code, _ = self.invoke_summary(run, lines, exit_text='exit=1 elapsed_ms=20000')
        self.assertEqual(code, 1)

    def test_zero_elapsed_is_rejected(self):
        run, lines, _ = self.run_fixture()
        code, _ = self.invoke_summary(run, lines, exit_text='exit=0 elapsed_ms=0')
        self.assertEqual(code, 1)

    def test_static_and_partial_are_successful_but_never_releases(self):
        for args in [{'profile': 'static'}, {'start': 'negative'}, {'negative': False},
                     {'profile': 'static', 'skip': ['external']}]:
            with self.subTest(args=args):
                run, lines, kind = self.run_fixture(**args)
                self.assertEqual(self.validate(run, lines, kind), [])
                code, receipt = self.invoke_summary(run, lines)
                self.assertEqual(code, 0, receipt['problems'])
                self.assertFalse(receipt['gate']['complete'])
                self.assertFalse(receipt['gate']['release_pass'])
                with patch.object(summary, 'snapshot', return_value=self.inputs):
                    code, _ = self.invoke_summary(run, lines, release=True)
                self.assertEqual(code, 1)

    def test_forged_full_marker_on_partial(self):
        run, lines, _ = self.run_fixture(skip=['build'])
        lines[-1] = 'ALL MATHLIB BRYANT CHECKS PASSED'
        run['complete'] = True
        self.assertTrue(self.validate(run, lines, 'full'))

    def test_missing_duplicate_and_unfinished_section(self):
        for mode in ['missing', 'duplicate', 'unfinished']:
            with self.subTest(mode=mode):
                run, lines, kind = self.run_fixture()
                if mode == 'missing':
                    lines = [line for line in lines if 'section build ' not in line and line != '== build ==']
                elif mode == 'duplicate':
                    lines.insert(-1, '-- section build finished in 0.5 s')
                else:
                    lines.remove('-- section build finished in 0.5 s')
                self.assertTrue(self.validate(run, lines, kind))

    def test_receipt_log_disagreement_and_foreign_run(self):
        run, lines, kind = self.run_fixture()
        run['sections'][3]['seconds'] = 100
        self.assertTrue(self.validate(run, lines, kind))
        run, lines, kind = self.run_fixture()
        run['run_id'] = 'other-run'
        self.assertTrue(self.validate(run, lines, kind))

    def test_input_drift_and_stale_snapshot(self):
        run, lines, kind = self.run_fixture()
        run['inputs_after']['project']['sha256'] = 'changed'
        self.assertTrue(self.validate(run, lines, kind))
        run, lines, kind = self.run_fixture()
        changed = copy.deepcopy(self.inputs)
        changed['project']['sha256'] = 'later-edit'
        with patch.object(summary, 'snapshot', return_value=changed):
            self.assertTrue(self.validate(run, lines, kind, current=True))

    def test_tampered_and_foreign_audit_attachment(self):
        for mode in ['hash', 'binding', 'run']:
            with self.subTest(mode=mode):
                run, lines, kind = self.run_fixture()
                entry = run['audit_receipts']['AXIOM_AUDIT']
                path = self.root / entry['path']
                audit = evidence.read_json(path)
                if mode == 'binding':
                    audit['source_binding']['sha256'] = 'wrong'
                elif mode == 'run':
                    audit['run_id'] = 'another-run'
                else:
                    audit['pass'] = False
                evidence.write_json(path, audit)
                if mode != 'hash':
                    entry['sha256'] = evidence.sha256(path)
                self.assertTrue(self.validate(run, lines, kind))

    def test_exact_claim_count_is_required(self):
        for mode in ['missing', 'duplicate', 'extra']:
            with self.subTest(mode=mode):
                run, lines, _ = self.run_fixture()
                declaration = "'Example.example' depends on axioms: [propext]"
                if mode == 'missing':
                    lines.remove(declaration)
                else:
                    lines.insert(-1, declaration if mode == 'duplicate' else "'Other' does not depend on any axioms")
                code, _ = self.invoke_summary(run, lines)
                self.assertEqual(code, 1)

    def test_legacy_evidence_is_not_relabelled_as_fresh(self):
        run, lines, kind = self.run_fixture()
        run['receipt_version'] = 1
        self.assertTrue(self.validate(run, lines, kind))
        self.assertTrue(evidence.binding_problems({'pass': True}, self.inputs['proof_inputs']))

    def test_proof_binding_changes_with_source_but_not_documentation_or_receipts(self):
        original = evidence.proof_inputs(self.root)
        (self.root / 'README.md').write_text('new documentation')
        evidence.write_json(self.root / 'AXIOM_AUDIT.json', {'pass': True})
        self.assertEqual(original, evidence.proof_inputs(self.root))
        (self.root / 'Example.lean').write_text('theorem example : False := by sorry\n')
        self.assertNotEqual(original, evidence.proof_inputs(self.root))

    def test_real_legacy_log_still_has_no_errors(self):
        name = 'gate_20260905_stage6.log'
        path = PROJECT.parent / 'gate_logs' / name
        if not path.is_file():
            self.skipTest('historical log not shipped with the source tree')
        lines = summary.read_log_lines(path)
        self.assertEqual(sum(bool(summary.LEAN_ERROR_RE.search(s)) for s in lines), 0)
        self.assertEqual(len(summary.parse_axioms(lines)), 341)

    def test_parser_handles_first_event_without_title(self):
        parsed = summary.parse_sections(['-- section toolchain skipped (test)'])
        self.assertEqual(parsed[0]['status'], 'skipped')

    def test_axiom_receipt_rejects_source_edit_with_same_claim_name(self):
        path = self.artifacts / 'stored_axioms.json'
        receipt = {'pass': True, 'problems': [], 'allowlist': self.registry['allowlist'],
                   'source_binding': evidence.proof_inputs(self.root),
                   'claims': [dict(self.registry['claims'][0], axioms=['propext'])]}
        evidence.write_json(path, receipt)
        with patch.object(audit_axioms, 'PROJECT', self.root), contextlib.redirect_stdout(io.StringIO()):
            self.assertEqual(audit_axioms.receipt_only(self.registry, path), 0)
            (self.root / 'Example.lean').write_text('changed proof, same name')
            self.assertEqual(audit_axioms.receipt_only(self.registry, path), 1)

    def test_negative_receipt_requires_baselines_and_current_source(self):
        manifest = {'controls': [{'id': 'T1', 'module': 'Example.lean'}]}
        manifest_path = self.root / 'negative' / 'manifest.json'
        evidence.write_json(manifest_path, manifest)
        path = self.artifacts / 'stored_negative.json'
        receipt = {'pass': True, 'source_binding': evidence.proof_inputs(self.root),
                   'manifest_sha256': evidence.sha256(manifest_path),
                   'jobs': [{'id': 'T1', 'kind': 'control', 'verdict': 'pass'},
                            {'id': 'baseline.Example', 'kind': 'baseline', 'source': 'Example.lean', 'verdict': 'pass'}]}
        evidence.write_json(path, receipt)
        with patch.object(negatives, 'PROJECT', self.root), contextlib.redirect_stdout(io.StringIO()):
            self.assertEqual(negatives.receipt_only(manifest, manifest_path, path), 0)
            broken = copy.deepcopy(receipt)
            broken['jobs'].pop()
            evidence.write_json(path, broken)
            self.assertEqual(negatives.receipt_only(manifest, manifest_path, path), 1)
            evidence.write_json(path, receipt)
            (self.root / 'Example.lean').write_text('edited baseline')
            self.assertEqual(negatives.receipt_only(manifest, manifest_path, path), 1)

    def test_raw_axiom_output_requires_matching_source_metadata(self):
        output = self.artifacts / 'Check.lean.txt'
        output.write_text("'Example.example' depends on axioms: [propext]\n", encoding='utf-8')
        metadata = {'run_id': 'fresh', 'source_binding': evidence.proof_inputs(self.root),
                    'output_sha256': evidence.sha256(output)}
        metadata_path = output.with_suffix(output.suffix + '.json')
        evidence.write_json(metadata_path, metadata)
        argv = ['audit', '--claims', str(self.root / 'claims.json'), '--outputs-dir', str(self.artifacts),
                '--output', str(self.artifacts / 'audit.json'), '--run-id', 'fresh']
        with patch.object(audit_axioms, 'PROJECT', self.root), patch.object(sys, 'argv', argv), contextlib.redirect_stdout(io.StringIO()):
            self.assertEqual(audit_axioms.main(), 0)
            metadata['run_id'] = 'stale'
            evidence.write_json(metadata_path, metadata)
            self.assertEqual(audit_axioms.main(), 1)
            metadata['run_id'] = 'fresh'
            evidence.write_json(metadata_path, metadata)
            (self.root / 'Example.lean').write_text('another proof')
            self.assertEqual(audit_axioms.main(), 1)


if __name__ == '__main__':
    unittest.main(testRunner=unittest.TextTestRunner(stream=sys.stdout, verbosity=2))
