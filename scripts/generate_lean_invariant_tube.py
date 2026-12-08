#!/usr/bin/env python3
"""Generate compact Lean certificates for invariant-contraction cells.

Only the endpoint fields consumed by
``RationalizedInvariantContractionCell.Valid`` are emitted.  The source JSON
is first replayed with ``Fraction`` for these inequalities.  Lean then checks
the same inequalities over ``Rat`` and uses one generic cast theorem to obtain
the semantic real-valued contraction cells.

The companion recurrence payload checks the exact rational jump/radius
chain, energy recurrence, and positive h/p margins.  File provenance remains
explicitly separate: embedded SHA-256 strings are audit labels, not kernel
proofs of file I/O.
"""

from __future__ import annotations

import argparse
import hashlib
import json
from fractions import Fraction
from pathlib import Path


DIMENSIONS = (3, 4, 5, 6)
REQUIRED_SCHEMA = 1
RADIUS_BITS = 120


def frac(value: str) -> Fraction:
    return Fraction(value)


def radicand(n: Fraction, x: Fraction, h: Fraction) -> Fraction:
    return (n - 2) ** 2 * x * h + (n - 1) * h * (h + (n - 2))


def radicand_dh(n: Fraction, x: Fraction, h: Fraction) -> Fraction:
    return (n - 2) ** 2 * x + (n - 1) * (2 * h + (n - 2))


def contraction_gap(n: Fraction, x: Fraction, h: Fraction) -> Fraction:
    m = n - 2
    return m * (
        4 * h**2 * m + 4 * h**2 + 4 * h * m**2 * x
        + 4 * h * m**2 + 4 * h * m + m**3 * x**2
        + 2 * m**3 * x + m**3 + 2 * m**2 * x + 2 * m**2 + m
    )


def fields(record: dict[str, object]) -> tuple[Fraction, ...]:
    return (
        frac(str(record["x_lo"])),
        frac(str(record["x_hi"])),
        frac(str(record["h_lower"])),
        frac(str(record["h_upper"])),
        frac(str(record["sqrt_r_upper"])),
        frac(str(record["a_upper"])),
        frac(str(record["contraction_numerator_lower"])),
        frac(str(record["contraction"])),
    )


def validate_cell(n_raw: int, values: tuple[Fraction, ...]) -> None:
    n = Fraction(n_raw)
    x_lo, x_hi, h_lo, h_hi, sqrt_hi, dh_hi, gap_lo, lam = values
    checks = (
        n >= 3,
        x_lo >= 0,
        x_lo < x_hi,
        h_lo > 0,
        h_lo <= h_hi,
        sqrt_hi > 0,
        dh_hi > 0,
        gap_lo > 0,
        lam > 0,
        radicand(n, x_hi, h_hi) <= sqrt_hi**2,
        radicand_dh(n, x_hi, h_hi) <= dh_hi,
        gap_lo <= contraction_gap(n, x_lo, h_lo),
        lam * (2 * sqrt_hi * (dh_hi + 2 * sqrt_hi) * x_hi) <= gap_lo,
    )
    if not all(checks):
        failed = [index for index, check in enumerate(checks) if not check]
        raise ValueError(f"n={n_raw}: invalid contraction cell checks {failed}")


def lean_rat(value: Fraction) -> str:
    if value.denominator == 1:
        return f"({value.numerator} : ℚ)"
    return f"({value.numerator} : ℚ) / {value.denominator}"


def render_cell(values: tuple[Fraction, ...]) -> str:
    names = (
        "xiLower",
        "xiUpper",
        "hLower",
        "hUpper",
        "sqrtRadicandUpper",
        "radicandDhUpper",
        "contractionNumeratorLower",
        "lambda",
    )
    body = "\n".join(
        f"    {name} := {lean_rat(value)}"
        for name, value in zip(names, values, strict=True)
    )
    return "  {\n" + body + "\n  }"


def record_fraction(record: dict[str, object], name: str,
                    *, nullable: bool = False) -> Fraction:
    value = record[name]
    if value is None:
        if nullable:
            return Fraction(0)
        raise ValueError(f"unexpected null field: {name}")
    return frac(str(value))


def recurrence_values(record: dict[str, object]) -> dict[str, object]:
    piece_raw = record["piece"]
    if not isinstance(piece_raw, list) or len(piece_raw) != 4:
        raise ValueError("invalid recurrence piece")
    return {
        "index": int(record["index"]),
        "rootId": int(record["root_id"]),
        "piece": tuple(int(value) for value in piece_raw),
        "xiLower": record_fraction(record, "x_lo"),
        "xiUpper": record_fraction(record, "x_hi"),
        "enteringJump": record_fraction(record, "entering_jump"),
        "invariantRadius": record_fraction(record, "invariant_radius"),
        "atlasHLower": record_fraction(record, "h_lo"),
        "atlasHUpper": record_fraction(record, "h_hi"),
        "atlasPUpper": record_fraction(record, "hp_hi"),
        "branchLower": record_fraction(record, "branch_lower"),
        "defect": record_fraction(record, "defect"),
        "radiusBeforeJump": record_fraction(record, "radius_before_jump"),
        "radiusAtEntry": record_fraction(record, "radius_at_cell_entry"),
        "bootstrapRadius": record_fraction(record, "bootstrap_radius"),
        "expandedHLower": record_fraction(record, "h_lower"),
        "expandedHUpper": record_fraction(record, "h_upper"),
        "contraction": record_fraction(record, "contraction"),
        "initialEnergy": record_fraction(record, "initial_energy"),
        "forcingEnergy": record_fraction(record, "forcing_energy"),
        "equilibriumEnergy": record_fraction(record, "equilibrium_energy"),
        "belowEquilibrium": record["recurrence_case"] == "below_equilibrium",
        "energyAfterRaw": record_fraction(record, "energy_after_raw"),
        "radiusAfter": record_fraction(record, "radius_after"),
        "cellRadius": record_fraction(record, "cell_radius"),
        "hMargin": record_fraction(record, "h_margin"),
        "rLower": record_fraction(record, "r_lower", nullable=True),
        "sqrtRLower": record_fraction(record, "sqrt_r_lower", nullable=True),
        "aUpper": record_fraction(record, "a_upper"),
        "slopeLipschitz": record_fraction(
            record, "slope_lipschitz", nullable=True),
        "pError": record_fraction(record, "p_error", nullable=True),
        "pMargin": record_fraction(record, "p_margin", nullable=True),
    }


def validate_recurrence_cell(n_raw: int, c: dict[str, object]) -> None:
    n = Fraction(n_raw)
    q = lambda name: c[name]  # noqa: E731
    dt = q("xiUpper") - q("xiLower")
    lower_radicand = (
        (n - 2) ** 2 * q("xiLower") * q("expandedHLower")
        + (n - 1) * q("expandedHLower")
        * (q("expandedHLower") + (n - 2)))
    below = q("initialEnergy") <= q("equilibriumEnergy")
    if below:
        energy = min(
            q("initialEnergy") + q("forcingEnergy") * dt,
            q("equilibriumEnergy"))
    else:
        energy = q("equilibriumEnergy") + (
            q("initialEnergy") - q("equilibriumEnergy")) / (
                1 + q("contraction") * dt)
    base_checks = (
        n >= 3,
        q("xiLower") >= 0,
        dt > 0,
        q("enteringJump") >= 0,
        q("invariantRadius") >= 0,
        q("atlasHLower") > 0,
        q("atlasHLower") <= q("atlasHUpper"),
        q("atlasPUpper") < 0,
        q("branchLower") > 0,
        q("defect") >= 0,
        q("defect") * q("branchLower")
        == q("atlasHUpper") * (n - 2) ** 2 * q("invariantRadius"),
        q("radiusBeforeJump") >= 0,
        q("radiusAtEntry") >= 0,
        q("radiusBeforeJump") + q("enteringJump")
        <= q("radiusAtEntry"),
        q("radiusAtEntry") <= q("radiusBeforeJump")
        + q("enteringJump") + Fraction(1, 1 << RADIUS_BITS),
        q("bootstrapRadius") >= 0,
        q("expandedHLower")
        == q("atlasHLower") - q("bootstrapRadius"),
        q("expandedHUpper")
        == q("atlasHUpper") + q("bootstrapRadius"),
        q("expandedHLower") > 0,
        q("contraction") > 0,
        q("initialEnergy") == q("radiusAtEntry") ** 2,
        q("contraction") * q("forcingEnergy") == q("defect") ** 2,
        q("contraction") ** 2 * q("equilibriumEnergy")
        == q("defect") ** 2,
        q("belowEquilibrium") is below,
        q("energyAfterRaw") == energy,
        q("energyAfterRaw") >= 0,
        q("radiusAfter") >= 0,
        q("energyAfterRaw") <= q("radiusAfter") ** 2,
        q("cellRadius") == max(q("radiusAtEntry"), q("radiusAfter")),
        q("cellRadius") <= q("bootstrapRadius"),
        q("hMargin") == q("atlasHLower") - q("cellRadius"),
        q("hMargin") > 0,
    )
    if q("xiLower") == 0:
        p_checks = (
            q("rLower") == 0,
            q("sqrtRLower") == 0,
            q("slopeLipschitz") == 0,
            q("pError") == 0,
            q("pMargin") == 0,
        )
    else:
        p_checks = (
            q("xiLower") > 0,
            q("rLower") == lower_radicand,
            q("sqrtRLower") > 0,
            q("sqrtRLower") ** 2 <= q("rLower"),
            q("slopeLipschitz")
            * (2 * q("sqrtRLower") * q("xiLower")) == q("aUpper"),
            q("pError")
            == q("defect") + q("slopeLipschitz") * q("cellRadius"),
            q("pMargin") == -q("atlasPUpper") - q("pError"),
            q("pMargin") > 0,
        )
    checks = base_checks + p_checks
    if not all(checks):
        failed = [index for index, check in enumerate(checks) if not check]
        raise ValueError(
            f"n={n_raw}, index={c['index']}: invalid recurrence checks {failed}")


def validate_recurrence_path(n: int,
                             cells: list[dict[str, object]]) -> None:
    if not cells:
        raise ValueError(f"n={n}: empty recurrence path")
    first = cells[0]
    if not (
        first["index"] == 0
        and first["xiLower"] == 0
        and first["radiusBeforeJump"] == 0
        and first["radiusAtEntry"] == 0
    ):
        raise ValueError(f"n={n}: invalid recurrence start")
    for previous, current in zip(cells, cells[1:]):
        checks = (
            current["index"] == previous["index"] + 1,
            current["xiLower"] == previous["xiUpper"],
            current["radiusBeforeJump"] == previous["radiusAfter"],
            previous["piece"] != current["piece"]
            or current["enteringJump"] == 0,
        )
        if not all(checks):
            raise ValueError(
                f"n={n}, index={current['index']}: broken recurrence chain")
    if cells[-1]["xiUpper"] != 400:
        raise ValueError(f"n={n}: recurrence path does not reach 400")


def validate_endpoint_attachment(
        n: int, endpoint: tuple[Fraction, ...],
        recurrence: dict[str, object]) -> None:
    """Replay the exact common-field attachment before emitting Lean.

    This is a consistency check between two payload views of the same JSON
    record.  The generated Lean theorem below independently checks the same
    equalities; neither check is a proof of physical-file provenance.
    """
    x_lo, x_hi, h_lo, h_hi, _sqrt_hi, dh_hi, _gap_lo, lam = endpoint
    checks = (
        x_lo == recurrence["xiLower"],
        x_hi == recurrence["xiUpper"],
        h_lo == recurrence["expandedHLower"],
        h_hi == recurrence["expandedHUpper"],
        dh_hi == recurrence["aUpper"],
        lam == recurrence["contraction"],
    )
    if not all(checks):
        failed = [index for index, check in enumerate(checks) if not check]
        raise ValueError(
            f"n={n}, index={recurrence['index']}: "
            f"endpoint attachment mismatch {failed}")


def render_recurrence_cell(values: dict[str, object], indent: str = "  ") -> str:
    lines = [f"{indent}{{"]
    for name, value in values.items():
        if name in {"index", "rootId"}:
            rendered = str(value)
        elif name == "piece":
            rendered = "(" + ", ".join(
                f"({item} : ℤ)" for item in value) + ")"
        elif name == "belowEquilibrium":
            rendered = "true" if value else "false"
        else:
            if not isinstance(value, Fraction):
                raise TypeError(f"unexpected recurrence value {name}: {value!r}")
            rendered = lean_rat(value)
        lines.append(f"{indent}  {name} := {rendered}")
    lines.append(f"{indent}}}")
    return "\n".join(lines)


def render_chunk(n: int, chunk_index: int,
                 cells: list[tuple[Fraction, ...]]) -> str:
    namespace = f"N{n}.Chunk{chunk_index:03d}"
    entries = ",\n".join(render_cell(cell) for cell in cells)
    return f"""import BryantVerification.InvariantShadowingConcrete

/-! Generated exact-rational contraction cells for dimension {n}, chunk
{chunk_index:03d}.  Source provenance and the radius recurrence are not
asserted by this module. -/

namespace BryantVerification.Generated.InvariantTubeChunks.{namespace}

open BryantVerification
open RationalizedInvariantContractionCellQ

abbrev cells : List RationalizedInvariantContractionCellQ := [
{entries}
]

def allValidB : Bool := cells.all (validB {n})

set_option maxRecDepth 100000 in
set_option maxHeartbeats 0 in
theorem all_validB : cells.all (validB {n}) = true := by
  norm_num [allValidB, cells, validB, radicand, radicandDh, contractionGap]

theorem valid_of_mem {{cell : RationalizedInvariantContractionCellQ}}
    (hcell : cell ∈ cells) : cell.toReal.Valid {n} := by
  exact valid_of_mem_of_all_validB all_validB hcell

end BryantVerification.Generated.InvariantTubeChunks.{namespace}
"""


def render_recurrence_chunk(n: int, chunk_index: int,
                            cells: list[dict[str, object]]) -> str:
    namespace = f"N{n}.Chunk{chunk_index:03d}"
    entries = ",\n".join(render_recurrence_cell(cell) for cell in cells)
    first = render_recurrence_cell(cells[0], indent="")
    last = render_recurrence_cell(cells[-1], indent="")
    return f"""import BryantVerification.InvariantTubeRecurrence

/-! Generated exact-rational radius, energy, and margin certificates for
dimension {n}, chunk {chunk_index:03d}.  The source digest is maintained in a
separate label module and is not asserted here as a theorem of file I/O. -/

namespace BryantVerification.Generated.InvariantTubeRecurrenceChunks.{namespace}

open BryantVerification
open InvariantTubeRecurrenceCellQ

abbrev cells : List InvariantTubeRecurrenceCellQ := [
{entries}
]

abbrev firstCell : InvariantTubeRecurrenceCellQ :=
{first}

abbrev lastCell : InvariantTubeRecurrenceCellQ :=
{last}

set_option maxRecDepth 100000 in
set_option maxHeartbeats 0 in
theorem all_validB : cells.all (validB {n}) = true := by
  norm_num [cells, validB, Valid, energyRecurrence, dt, lowerRadicand,
    min_def]

set_option maxRecDepth 100000 in
set_option maxHeartbeats 0 in
theorem chain_validB : chainB cells = true := by
  norm_num [cells, chainB, adjacentB, Adjacent]

theorem chain_valid : cells.IsChain Adjacent :=
  chain_of_chainB chain_validB

theorem head_eq : cells.head? = some firstCell := by rfl

theorem getLast_eq : cells.getLast? = some lastCell := by rfl

theorem count : cells.length = {len(cells)} := by rfl

end BryantVerification.Generated.InvariantTubeRecurrenceChunks.{namespace}
"""


def render_attachment_chunk(n: int, chunk_index: int) -> str:
    namespace = f"N{n}.Chunk{chunk_index:03d}"
    recurrence = f"InvariantTubeRecurrenceChunks.{namespace}"
    endpoint = f"InvariantTubeChunks.{namespace}"
    return f"""import BryantVerification.InvariantTubeEndpointAttachment
import BryantVerification.Generated.{recurrence}
import BryantVerification.Generated.{endpoint}

/-! Generated per-index attachment of recurrence records to endpoint
contraction records for dimension {n}, chunk {chunk_index:03d}.  This proves
only exact common-field equality; it does not prove physical-source I/O. -/

namespace BryantVerification.Generated.InvariantTubeAttachmentChunks.{namespace}

open BryantVerification

set_option maxRecDepth 100000 in
set_option maxHeartbeats 0 in
theorem aligned : List.Forall₂ EndpointAligned
    {recurrence}.cells {endpoint}.cells := by
  simp [{recurrence}.cells, {endpoint}.cells, EndpointAligned]

end BryantVerification.Generated.InvariantTubeAttachmentChunks.{namespace}
"""


def render_attachment_aggregate(
        chunks: dict[int, list[tuple[str, int]]]) -> str:
    imports = [
        "import BryantVerification.Generated.InvariantTubeRecurrence",
        "import BryantVerification.Generated.InvariantTube",
    ]
    for n in DIMENSIONS:
        imports.extend(
            "import BryantVerification.Generated."
            f"InvariantTubeAttachmentChunks.N{n}.Chunk{i:03d}"
            for _path, i in chunks[n]
        )
    sections: list[str] = []
    for n in DIMENSIONS:
        refs = [
            f"InvariantTubeAttachmentChunks.N{n}.Chunk{i:03d}"
            for _path, i in chunks[n]
        ]
        proof_lines = [f"  have h{len(refs) - 1:03d} := {refs[-1]}.aligned"]
        next_fact = f"h{len(refs) - 1:03d}"
        for position in range(len(refs) - 2, -1, -1):
            current = f"h{position:03d}"
            proof_lines.append(
                f"  have {current} := List.rel_append "
                f"{refs[position]}.aligned {next_fact}")
            next_fact = current
        proof_lines.append(
            f"  simpa only [InvariantTubeRecurrence.cellsN{n}, "
            f"InvariantTube.cellsN{n}, List.append_assoc] using h000")
        proof = "\n".join(proof_lines)
        sections.append(f"""
theorem cellsN{n}_endpointAligned : List.Forall₂ EndpointAligned
    InvariantTubeRecurrence.cellsN{n} InvariantTube.cellsN{n} := by
{proof}

theorem cellsN{n}_endpointAligned_at {{i : ℕ}}
    (hrec : i < InvariantTubeRecurrence.cellsN{n}.length)
    (hend : i < InvariantTube.cellsN{n}.length) :
    EndpointAligned
      (InvariantTubeRecurrence.cellsN{n}.get ⟨i, hrec⟩)
      (InvariantTube.cellsN{n}.get ⟨i, hend⟩) :=
  cellsN{n}_endpointAligned.get hrec hend
""")
    return f"""{chr(10).join(imports)}

/-! Aggregate per-index attachment of all 1,281 recurrence records to the
already kernel-checked endpoint-contraction records.  The attachment is exact
rational common-field equality.  Physical JSON/CSV/NPZ provenance remains an
external audit boundary. -/

namespace BryantVerification.Generated.InvariantTubeAttachment

open BryantVerification

{''.join(sections)}
end BryantVerification.Generated.InvariantTubeAttachment
"""


def render_recurrence_aggregate(
        chunks: dict[int, list[tuple[str, int]]],
        counts: dict[int, int], payload: dict[str, object],
        source_sha256: str) -> str:
    imports = []
    for n in DIMENSIONS:
        imports.extend(
            "import BryantVerification.Generated."
            f"InvariantTubeRecurrenceChunks.N{n}.Chunk{i:03d}"
            for _path, i in chunks[n]
        )
    sections: list[str] = []
    for n in DIMENSIONS:
        refs = [
            f"InvariantTubeRecurrenceChunks.N{n}.Chunk{i:03d}"
            for _path, i in chunks[n]
        ]
        joined = " ++\n  ".join(f"{ref}.cells" for ref in refs)
        facts = ",\n    ".join(f"{ref}.all_validB" for ref in refs)
        counts_facts = ", ".join(f"{ref}.count" for ref in refs)
        last = refs[-1]

        chain_lines = [
            f"  have hchain_{len(refs) - 1:03d} := {last}.chain_valid"
        ]
        next_chain = f"hchain_{len(refs) - 1:03d}"
        for position in range(len(refs) - 2, -1, -1):
            left = refs[position]
            right = refs[position + 1]
            boundary = f"hboundary_{position:03d}_{position + 1:03d}"
            current = f"hchain_{position:03d}"
            chain_lines.extend([
                f"  have {boundary} : Adjacent {left}.lastCell "
                f"{right}.firstCell := by",
                f"    norm_num [Adjacent, {left}.lastCell, {right}.firstCell]",
                f"  have {current} := isChain_append_of_endpoints",
                f"    {left}.chain_valid {next_chain} {left}.getLast_eq "
                f"(by rfl) {boundary}",
            ])
            next_chain = current
        chain_lines.append(
            f"  simpa only [cellsN{n}, List.append_assoc] using hchain_000")
        chain_proof = "\n".join(chain_lines)

        first = refs[0]
        sections.append(f"""
abbrev cellsN{n} : List InvariantTubeRecurrenceCellQ :=
  {joined}

theorem cellsN{n}_all_validB : cellsN{n}.all (validB {n}) = true := by
  simp only [cellsN{n}, List.all_append,
    {facts}, Bool.and_true]

theorem cellsN{n}_valid_of_mem
    {{cell : InvariantTubeRecurrenceCellQ}} (hcell : cell ∈ cellsN{n}) :
    cell.Valid {n} :=
  valid_of_mem_of_all_validB cellsN{n}_all_validB hcell

theorem cellsN{n}_chain : cellsN{n}.IsChain Adjacent := by
{chain_proof}

theorem cellsN{n}_head : cellsN{n}.head? = some {first}.firstCell := by rfl

theorem cellsN{n}_getLast : cellsN{n}.getLast? = some {last}.lastCell := by rfl

theorem cellsN{n}_pathValid : PathValid {n} cellsN{n} := by
  refine ⟨fun cell hcell ↦ cellsN{n}_valid_of_mem hcell,
    cellsN{n}_chain, ?_, ?_⟩
  · exact ⟨{first}.firstCell, cellsN{n}_head, by
      norm_num [{first}.firstCell]⟩
  · exact ⟨{last}.lastCell, cellsN{n}_getLast, by
      norm_num [{last}.lastCell]⟩

theorem cellsN{n}_margins
    {{cell : InvariantTubeRecurrenceCellQ}} (hcell : cell ∈ cellsN{n}) :
    0 < cell.hMargin ∧ (cell.xiLower = 0 ∨ 0 < cell.pMargin) :=
  (cellsN{n}_valid_of_mem hcell).margins

theorem cellsN{n}_count : cellsN{n}.length = {counts[n]} := by
  simp only [cellsN{n}, List.length_append, {counts_facts}]
""")

    return f"""{chr(10).join(imports)}

/-! Aggregate kernel-checked invariant-tube recurrence.

Every one of the 1,281 cells satisfies the exact rational energy recurrence
and h/p margin schema, and consecutive records form complete paths from the
tip to coordinate 400.  Source/file provenance is intentionally only a
separate data label below. -/

namespace BryantVerification.Generated.InvariantTubeRecurrence

open BryantVerification
open InvariantTubeRecurrenceCellQ

set_option maxRecDepth 100000

{''.join(sections)}
theorem total_cell_count :
    cellsN3.length + cellsN4.length + cellsN5.length + cellsN6.length = 1281 := by
  rw [cellsN3_count, cellsN4_count, cellsN5_count, cellsN6_count]

end BryantVerification.Generated.InvariantTubeRecurrence

/-! Audit labels only.  None of the definitions in this namespace proves
that Lean opened, hashed, or parsed the named physical source files. -/
namespace BryantVerification.Generated.InvariantTubeSourceLabels

def auditJsonSha256 : String := "{source_sha256.upper()}"
def csvSha256 : String := "{str(payload['csv_sha256']).upper()}"
def atlasNpzSha256 : String := "{str(payload['atlas_npz_sha256']).upper()}"
def jumpAuditSha256 : String := "{str(payload['jump_audit_sha256']).upper()}"
def method : String := "{payload['method']}"
def decisionArithmetic : String := "{payload['decision_arithmetic']}"
def sqrtBits : Nat := {payload['sqrt_bits']}
def radiusBits : Nat := {payload['radius_bits']}

end BryantVerification.Generated.InvariantTubeSourceLabels
"""


def render_aggregate(chunks: dict[int, list[tuple[str, int]]],
                     counts: dict[int, int], source_sha256: str) -> str:
    imports = []
    for n in DIMENSIONS:
        imports.extend(
            f"import BryantVerification.Generated.InvariantTubeChunks.N{n}.Chunk{i:03d}"
            for _path, i in chunks[n]
        )
    sections = []
    for n in DIMENSIONS:
        aliases = [
            f"InvariantTubeChunks.N{n}.Chunk{i:03d}.cells"
            for _path, i in chunks[n]
        ]
        joined = " ++\n  ".join(aliases) if aliases else "[]"
        facts = ",\n    ".join(
            f"InvariantTubeChunks.N{n}.Chunk{i:03d}.all_validB"
            for _path, i in chunks[n]
        )
        sections.append(f"""
abbrev cellsN{n} : List RationalizedInvariantContractionCellQ :=
  {joined}

theorem cellsN{n}_all_validB : cellsN{n}.all (validB {n}) = true := by
  simp only [cellsN{n}, List.all_append,
    {facts}, Bool.and_true]

theorem cellsN{n}_valid_of_mem
    {{cell : RationalizedInvariantContractionCellQ}} (hcell : cell ∈ cellsN{n}) :
    cell.toReal.Valid {n} :=
  valid_of_mem_of_all_validB cellsN{n}_all_validB hcell

theorem cellsN{n}_count : cellsN{n}.length = {counts[n]} := by rfl
""")
    return f"""{chr(10).join(imports)}

/-! Aggregate kernel-checked endpoint contraction payload.

The embedded source digest is an audit label, not a kernel proof of file I/O
or SHA-256.  Every mathematical endpoint inequality for all 1,281 cells is
checked by the `all_validB` theorems imported above.
-/

namespace BryantVerification.Generated.InvariantTube

open BryantVerification
open RationalizedInvariantContractionCellQ

set_option maxRecDepth 100000

def sourceAuditSha256 : String := "{source_sha256.upper()}"

{''.join(sections)}
theorem total_cell_count :
    cellsN3.length + cellsN4.length + cellsN5.length + cellsN6.length = 1281 := by
  rw [cellsN3_count, cellsN4_count, cellsN5_count, cellsN6_count]

end BryantVerification.Generated.InvariantTube
"""


def generated_files(source: Path, output: Path, recurrence_output: Path,
                    attachment_output: Path, chunk_size: int,
                    recurrence_chunk_size: int) -> dict[Path, str]:
    if chunk_size != recurrence_chunk_size:
        raise ValueError(
            "endpoint and recurrence chunk sizes must match for attachment")
    raw = source.read_bytes()
    payload = json.loads(raw.decode("utf-8"))
    if payload.get("schema") != REQUIRED_SCHEMA:
        raise ValueError("unexpected invariant-tube schema")
    if payload.get("all_tubes_positive") is not True:
        raise ValueError("source audit is not marked PASS")
    dimensions = payload.get("dimensions")
    if not isinstance(dimensions, list):
        raise ValueError("missing dimensions")
    by_dimension = {int(item["n"]): item for item in dimensions}
    if set(by_dimension) != set(DIMENSIONS):
        raise ValueError("unexpected dimension set")

    result: dict[Path, str] = {}
    chunks: dict[int, list[tuple[str, int]]] = {n: [] for n in DIMENSIONS}
    recurrence_chunks: dict[int, list[tuple[str, int]]] = {
        n: [] for n in DIMENSIONS}
    counts: dict[int, int] = {}
    for n in DIMENSIONS:
        item = by_dimension[n]
        records = item.get("records")
        if item.get("pass") is not True or not isinstance(records, list):
            raise ValueError(f"n={n}: source audit is not PASS")
        values = [fields(record) for record in records]
        recurrence = [recurrence_values(record) for record in records]
        for cell in values:
            validate_cell(n, cell)
        for cell in recurrence:
            validate_recurrence_cell(n, cell)
        for endpoint, recurrence_cell in zip(values, recurrence, strict=True):
            validate_endpoint_attachment(n, endpoint, recurrence_cell)
        validate_recurrence_path(n, recurrence)
        counts[n] = len(values)
        if int(item.get("segments", -1)) != counts[n]:
            raise ValueError(f"n={n}: segment count mismatch")
        for chunk_index, start in enumerate(range(0, len(values), chunk_size)):
            relative = Path(f"N{n}") / f"Chunk{chunk_index:03d}.lean"
            result[output / relative] = render_chunk(
                n, chunk_index, values[start:start + chunk_size])
            chunks[n].append((str(relative), chunk_index))
        for chunk_index, start in enumerate(
                range(0, len(recurrence), recurrence_chunk_size)):
            relative = Path(f"N{n}") / f"Chunk{chunk_index:03d}.lean"
            result[recurrence_output / relative] = render_recurrence_chunk(
                n, chunk_index,
                recurrence[start:start + recurrence_chunk_size])
            result[attachment_output / relative] = render_attachment_chunk(
                n, chunk_index)
            recurrence_chunks[n].append((str(relative), chunk_index))
    if sum(counts.values()) != 1281:
        raise ValueError("unexpected total cell count")
    digest = hashlib.sha256(raw).hexdigest()
    result[output.parent / "InvariantTube.lean"] = render_aggregate(
        chunks, counts, digest)
    result[recurrence_output.parent / "InvariantTubeRecurrence.lean"] = \
        render_recurrence_aggregate(
            recurrence_chunks, counts, payload, digest)
    result[attachment_output.parent / "InvariantTubeAttachment.lean"] = \
        render_attachment_aggregate(recurrence_chunks)
    return result


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--source", type=Path,
                        default=Path("external/INVARIANT_SHADOWING_TUBE_AUDIT.json"))
    parser.add_argument("--output", type=Path,
                        default=Path("BryantVerification/Generated/InvariantTubeChunks"))
    parser.add_argument("--recurrence-output", type=Path,
                        default=Path(
                            "BryantVerification/Generated/InvariantTubeRecurrenceChunks"))
    parser.add_argument("--attachment-output", type=Path,
                        default=Path(
                            "BryantVerification/Generated/InvariantTubeAttachmentChunks"))
    parser.add_argument("--chunk-size", type=int, default=16)
    parser.add_argument("--recurrence-chunk-size", type=int, default=16)
    parser.add_argument("--check", action="store_true")
    args = parser.parse_args()
    if args.chunk_size <= 0:
        raise SystemExit("--chunk-size must be positive")
    if args.recurrence_chunk_size <= 0:
        raise SystemExit("--recurrence-chunk-size must be positive")
    rendered = generated_files(
        args.source, args.output, args.recurrence_output,
        args.attachment_output,
        args.chunk_size, args.recurrence_chunk_size)
    if args.check:
        for path, content in rendered.items():
            if not path.is_file() or path.read_text(encoding="utf-8") != content:
                raise SystemExit(f"generated output differs: {path}")
        print(f"PASS: {len(rendered)} invariant-tube Lean files are current")
        return
    written = 0
    unchanged = 0
    for path, content in rendered.items():
        if path.is_file() and path.read_text(encoding="utf-8") == content:
            unchanged += 1
            continue
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_text(content, encoding="utf-8", newline="\n")
        written += 1
    print(
        f"wrote {written} invariant-tube Lean files "
        f"({unchanged} unchanged)")


if __name__ == "__main__":
    main()
