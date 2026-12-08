"""Prevent accidental mixing of the two incompatible Lean environments."""
import copy
import json
from pathlib import Path
import sys
import tempfile
import unittest
from unittest.mock import patch

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / 'scripts'))
import build_workspace as workspace
import check_offline_mathlib as offline
sys.path.insert(0, str(ROOT / 'geometry/ci'))
import verify as geometry_verify


class WorkspaceTests(unittest.TestCase):
    def test_geometry_audit_retries_preserve_previous_evidence(self):
        with tempfile.TemporaryDirectory() as temp, patch.object(geometry_verify, 'ROOT', Path(temp)):
            first = geometry_verify.audit_directory(None)
            receipt = first / 'RECEIPT.json'
            receipt.write_bytes(b'{}')
            second = geometry_verify.audit_directory(None)
            third = geometry_verify.audit_directory(None)
            self.assertEqual(second.parent, first)
            self.assertEqual(third.parent, first)
            self.assertNotEqual(second, third)
            self.assertEqual(receipt.read_bytes(), b'{}')

    def test_standalone_geometry_audit_builds_its_project_import(self):
        class BuildRequested(Exception):
            pass

        with tempfile.TemporaryDirectory() as temp:
            output = Path(temp) / 'audit'
            with patch.object(sys, 'argv', ['verify', '--output', str(output)]), \
                    patch.object(geometry_verify, 'available_memory', return_value=32 * 1024 ** 3), \
                    patch.object(geometry_verify.subprocess, 'check_output', return_value='Lean version 4.33.1,'), \
                    patch.object(geometry_verify.subprocess, 'run', side_effect=BuildRequested) as build:
                with self.assertRaises(BuildRequested):
                    geometry_verify.main()
            targets = build.call_args.args[0]
            self.assertIn('+BryantWorkspace:olean', targets)
            self.assertIn('+DifferentialGeometry.Topology.Morse.RegularSublevelBoundary:olean', targets)
            self.assertFalse((output / 'RECEIPT.json').exists())

    def test_geometry_source_digest_is_checked(self):
        read = workspace.read

        def altered_inventory(path):
            data = read(path)
            if path.name == 'SOURCES.json':
                data['modules'][0]['sha256'] = '0' * 64
            return data

        with patch.object(workspace, 'read', side_effect=altered_inventory):
            with self.assertRaisesRegex(AssertionError, 'Geometry source hash mismatch'):
                workspace.validate()

    def test_offline_sources_match_across_newline_formats_but_reject_changes(self):
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            source = root / 'Example.lean'
            source.write_bytes(b'theorem test : True := True.intro\r\n')
            windows = offline.identity(root)
            source.write_bytes(b'theorem test : True := True.intro\n')
            self.assertEqual(windows, offline.identity(root))
            source.write_bytes(b'theorem test : False := True.intro\n')
            self.assertNotEqual(windows, offline.identity(root))

    def test_current_source_coverage_and_pins(self):
        self.assertEqual(len(workspace.validate()['projects']), 2)

    def test_lock_with_wrong_mathlib_revision_is_rejected(self):
        original = workspace.read

        def changed(path):
            result = copy.deepcopy(original(path))
            if path == ROOT / 'geometry/lake-manifest.json':
                next(p for p in result['packages'] if p['name'] == 'mathlib')['rev'] = '0' * 40
            return result

        with patch.object(workspace, 'read', side_effect=changed):
            with self.assertRaisesRegex(AssertionError, 'mathlib lock mismatch'):
                workspace.validate()

    def test_unpinned_path_dependency_is_rejected(self):
        original = workspace.read

        def changed(path):
            result = copy.deepcopy(original(path))
            if path == ROOT / 'lake-manifest.json':
                result['packages'][0]['type'] = 'path'
            return result

        with patch.object(workspace, 'read', side_effect=changed):
            with self.assertRaisesRegex(AssertionError, 'Unpinned dependency'):
                workspace.validate()


if __name__ == '__main__':
    unittest.main()
