"""Regression checks for complete and partially filled replay chunks."""
import json
from pathlib import Path
import re
import sys
import tempfile
import unittest
from unittest.mock import patch

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "scripts"))
import build_frozen_rows as frozen
import generate_shared_ssa_mass_primary as mass


class FrozenRowsTests(unittest.TestCase):
    def test_last_chunk_partitions_all_three_input_lists(self):
        count = json.loads((ROOT / "external/fixed_centered_audit_p96.json").read_bytes())["expected_rows"]
        self.assertEqual(frozen.TOTAL, count)
        chunk, last_offset = divmod(count - 1, frozen.ROW_CHUNK_SIZE)
        with tempfile.TemporaryDirectory() as temp, patch.object(frozen, "OUT", Path(temp)):
            parts, aggregate = frozen.chunk_modules(chunk)
            covered = []
            for name in parts:
                src = frozen.OUT / Path(*name.split(".")).with_suffix(".lean")
                slices = re.findall(r"\.drop (\d+)\)\.take (\d+)\)", src.read_text(encoding="utf-8"))
                self.assertEqual(len(slices), 3)
                self.assertEqual(len(set(slices)), 1)
                start, size = map(int, slices[0])
                covered.extend(range(start, start + size))
            self.assertEqual(covered, list(range(last_offset + 1)))
            file = frozen.OUT / Path(*aggregate.split(".")).with_suffix(".lean")
            source = file.read_text(encoding="utf-8")
            self.assertEqual(re.findall(r"^import (\S+)$", source, re.M), parts)
            self.assertEqual(re.findall(r"(FrozenAtlasChecks\.[\w.]+)\.checked", source), parts)

    def test_mass_conjunction_handles_the_full_atlas_in_source_order(self):
        terms = [f"row{i}" for i in range(frozen.TOTAL)]
        for expression, branch in [(mass.conjunction(terms), "∧"), (mass.conjunction_proof(terms), "⟨")]:
            self.assertEqual(expression.count(branch), len(terms) - 1)
            self.assertEqual(re.findall(r"row\d+", expression), terms)
        self.assertEqual(mass.conjunction(["A", "B", "C"]), "A ∧\n    B ∧\n    C")
        self.assertEqual(mass.conjunction_proof(["A", "B", "C"]), "⟨A, ⟨B, C⟩⟩")


if __name__ == "__main__":
    unittest.main()
