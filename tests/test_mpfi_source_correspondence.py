"""Regression checks for the association of source lists and their Lean proofs."""
from pathlib import Path
import sys
import unittest

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "scripts"))
from generate_lean_mpfi_source_correspondence import append_expression, correspondence_expression


class SourceCorrespondenceTests(unittest.TestCase):
    def test_uneven_chunk_tree_preserves_order_in_both_expressions(self):
        chunks = ["a", "b", "c", "d", "e"]
        lists = " ".join(append_expression(chunks).split())
        proof = " ".join(correspondence_expression(chunks).split())
        self.assertEqual(lists, "((a ++ b) ++ (c ++ (d ++ e)))")
        self.assertEqual(
            proof,
            "(SourceRowsMatch.append (SourceRowsMatch.append a b) "
            "(SourceRowsMatch.append c (SourceRowsMatch.append d e)))",
        )

    def test_record_byte_count_uses_every_chunk_certificate(self):
        root = Path(__file__).resolve().parents[1]
        source = (root / "BryantVerification/Generated/MPFISourceChunks.lean").read_text(encoding="utf-8")
        theorem = source.split("theorem source_record_bytes :", 1)[1].split("set_option", 1)[0]
        self.assertIn("recordBytes sourceLines = chunkByteCounts.sum", theorem)
        imported = [line.rsplit(".", 1)[-1] for line in source.splitlines()
                    if line.startswith("import BryantVerification.Generated.MPFISourceChunks.Chunk")]
        self.assertTrue(imported)
        for chunk in imported:
            self.assertEqual(theorem.count(f"MPFISourceChunks.{chunk}.byte_count"), 1)

    def test_empty_and_single_chunk(self):
        self.assertEqual(append_expression([]), "[]")
        self.assertEqual(correspondence_expression([]), "SourceRowsMatch.nil")
        self.assertEqual(append_expression(["lines"]), "lines")
        self.assertEqual(correspondence_expression(["matched"]), "matched")


if __name__ == "__main__":
    unittest.main()
