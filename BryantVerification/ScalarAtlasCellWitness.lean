import BryantVerification.ScalarTubeBootstrap
import BryantVerification.MPFICenteredTaylorReplay

/-!
# Pointwise atlas witnesses for one invariant-tube cell

`ScalarAtlasCellData` asks for four semantic facts about the atlas along one
cell: differentiability, the two height bounds, and the slope-defect bound.
This module reduces those obligations to the exact shape a certificate
generator can discharge:

* `scalar_centered_enclosure` — the one-dimensional second-order centered
  enclosure.  An external fixed-`n` audit shows this is the coarsest form that
  works: on the 1 281 tube rows the natural interval form fits the printed
  bounds on 2 rows and the first-order centered form on 27, while the
  second-order form fits on all 1 281.  The lemma turns midpoint value and
  derivative intervals plus a full-cell second-derivative interval into a
  pointwise enclosure, reusing the project's segment Taylor theorem.
* `abs_sub_unitSlope_le_of_invariant_bound` — the exact conversion of a
  pointwise first-integral error bound into the scalar slope defect, by the
  same square-root rationalization the external audit uses.
* `ScalarAtlasCellData.ofPointwiseBounds` — the constructor assembling the
  final witness from pointwise enclosures, so a generated certificate never
  has to mention `Real.sqrt` or the slope branch at all.

No concrete cell is certified here; this is the generic layer only.
-/

namespace BryantVerification

open Set
open MPFIKernel.MPFIEvaluator

/-! ## Interval helpers -/

/-- A symmetric rational radius bound read off one enclosure interval. -/
theorem RatInterval.abs_le_of_contains {I : RatInterval} {x : ℝ} {r : ℚ}
    (hx : I.Contains x) (hlo : -r ≤ I.lower) (hhi : I.upper ≤ r) :
    |x| ≤ (r : ℝ) := by
  obtain ⟨h1, h2⟩ := hx
  have hlo' : ((-r : ℚ) : ℝ) ≤ (I.lower : ℝ) := by exact_mod_cast hlo
  have hhi' : ((I.upper : ℚ) : ℝ) ≤ (r : ℝ) := by exact_mod_cast hhi
  push_cast at hlo'
  rw [abs_le]
  constructor <;> linarith

/-- Exact rational delta interval of a cell around a chosen center. -/
def cellDelta (a b c : ℚ) : RatInterval := ⟨a - c, b - c⟩

/-- Dependency-aware square of the delta interval: the lower endpoint is
zero because the center lies inside the cell. -/
def cellDeltaSq (a b c : ℚ) : RatInterval :=
  ⟨0, max ((a - c) ^ 2) ((b - c) ^ 2)⟩

theorem cellDelta_contains {a b c : ℚ} {x : ℝ}
    (hx : x ∈ Icc (a : ℝ) (b : ℝ)) :
    (cellDelta a b c).Contains (x - (c : ℝ)) := by
  obtain ⟨h1, h2⟩ := hx
  simp only [cellDelta, RatInterval.Contains]
  push_cast
  constructor <;> linarith

theorem cellDeltaSq_contains {a b c : ℚ} {x : ℝ}
    (hx : x ∈ Icc (a : ℝ) (b : ℝ)) :
    (cellDeltaSq a b c).Contains ((x - (c : ℝ)) * (x - (c : ℝ))) := by
  obtain ⟨h1, h2⟩ := hx
  simp only [cellDeltaSq, RatInterval.Contains]
  push_cast
  refine ⟨mul_self_nonneg _, ?_⟩
  rcases le_total x (c : ℝ) with hxc | hcx
  · have hbound : (x - (c : ℝ)) * (x - (c : ℝ)) ≤ ((a : ℝ) - c) ^ 2 := by
      nlinarith
    exact hbound.trans (le_max_left _ _)
  · have hbound : (x - (c : ℝ)) * (x - (c : ℝ)) ≤ ((b : ℝ) - c) ^ 2 := by
      nlinarith
    exact hbound.trans (le_max_right _ _)

/-! ## One-dimensional second-order centered enclosure -/

/-- Interval counterpart of `v + v' δ + ½ v'' δ²` at a fixed dimension. -/
def scalarCenteredRange
    (value first second delta deltaSq : RatInterval) : RatInterval :=
  ExactInterval.add value <|
    ExactInterval.add (ExactInterval.mul first delta)
      (ExactInterval.mul ⟨1 / 2, 1 / 2⟩
        (ExactInterval.mul second deltaSq))

theorem scalarCenteredRange_contains
    {value first second delta deltaSq : RatInterval}
    {v d1 d2 δ δsq : ℝ}
    (hv : value.Contains v) (hd1 : first.Contains d1)
    (hd2 : second.Contains d2) (hδ : delta.Contains δ)
    (hδsq : deltaSq.Contains δsq) :
    (scalarCenteredRange value first second delta deltaSq).Contains
      (v + d1 * δ + (1 / 2 : ℝ) * (d2 * δsq)) := by
  have hhalf : (RatInterval.mk (1 / 2) (1 / 2)).Contains ((1 : ℝ) / 2) := by
    norm_num [RatInterval.Contains]
  have hcomposed := ExactInterval.add_contains hv <|
    ExactInterval.add_contains (ExactInterval.mul_contains hd1 hδ)
      (ExactInterval.mul_contains hhalf
        (ExactInterval.mul_contains hd2 hδsq))
  unfold scalarCenteredRange
  convert hcomposed using 1
  ring

/-- **Second-order centered expansion with a cell-interior Lagrange point.**
This is the analytic core shared by the exact-rational and the fixed-point
certificate evaluators. -/
theorem exists_centered_expansion
    {f f' f'' : ℝ → ℝ} {a b c : ℝ} (hac : a ≤ c) (hcb : c ≤ b)
    (hf' : ∀ x ∈ Icc a b, HasDerivAt f (f' x) x)
    (hf'' : ∀ x ∈ Icc a b, HasDerivAt f' (f'' x) x) :
    ∀ t ∈ Icc a b, ∃ u ∈ Icc a b,
      f t = f c + f' c * (t - c) +
        (1 / 2 : ℝ) * (f'' u * ((t - c) * (t - c))) := by
  intro t ht
  set line : ℝ → ℝ := fun s => c + s * (t - c) with hline
  have hmem : ∀ s ∈ Icc (0 : ℝ) 1, line s ∈ Icc a b := by
    intro s hs
    obtain ⟨hs0, hs1⟩ := hs
    constructor
    · rcases le_total c t with hct | htc
      · nlinarith [mul_nonneg hs0 (sub_nonneg.mpr hct)]
      · nlinarith [mul_nonneg (sub_nonneg.mpr hs1) (sub_nonneg.mpr htc),
          ht.1]
    · rcases le_total c t with hct | htc
      · nlinarith [mul_nonneg (sub_nonneg.mpr hs1) (sub_nonneg.mpr hct),
          ht.2]
      · nlinarith [mul_nonneg hs0 (sub_nonneg.mpr htc)]
  have hlineDeriv : ∀ s : ℝ, HasDerivAt line (t - c) s := by
    intro s
    rw [hline]
    simpa using ((hasDerivAt_id s).mul_const (t - c)).const_add c
  have hgCont : ContinuousOn (fun s => f (line s)) (Icc 0 1) := by
    intro s hs
    exact ((hf' (line s) (hmem s hs)).continuousAt.comp
      (hlineDeriv s).continuousAt).continuousWithinAt
  have hg1Cont :
      ContinuousOn (fun s => f' (line s) * (t - c)) (Icc 0 1) := by
    intro s hs
    exact (((hf'' (line s) (hmem s hs)).continuousAt.comp
      (hlineDeriv s).continuousAt).mul continuousAt_const).continuousWithinAt
  have hgDeriv : ∀ s ∈ Ioo (0 : ℝ) 1,
      HasDerivAt (fun s => f (line s)) (f' (line s) * (t - c)) s := by
    intro s hs
    exact (hf' (line s) (hmem s ⟨hs.1.le, hs.2.le⟩)).comp s (hlineDeriv s)
  have hg1Deriv : ∀ s ∈ Ioo (0 : ℝ) 1,
      HasDerivAt (fun s => f' (line s) * (t - c))
        (f'' (line s) * ((t - c) * (t - c))) s := by
    intro s hs
    have hbase := ((hf'' (line s)
      (hmem s ⟨hs.1.le, hs.2.le⟩)).comp s (hlineDeriv s)).mul_const (t - c)
    exact hbase.congr_deriv (by ring)
  obtain ⟨u, hu, htaylor⟩ := exists_secondOrderTaylor_on_segment
    (fun s => f (line s)) (fun s => f' (line s) * (t - c))
    (fun s => f'' (line s) * ((t - c) * (t - c)))
    hgCont hg1Cont hgDeriv hg1Deriv
  have hline0 : line 0 = c := by simp [hline]
  have hline1 : line 1 = t := by simp [hline]
  rw [hline0, hline1] at htaylor
  exact ⟨line u, hmem u ⟨hu.1.le, hu.2.le⟩, htaylor⟩

/-- **One-dimensional centered enclosure.**  Exact midpoint value and
derivative intervals plus a full-cell second-derivative interval enclose the
function everywhere on the cell.  This is the fixed-dimension form of the
centered replay: the dimension direction is degenerate, so only the
coordinate column of the AD2 jet survives. -/
theorem scalar_centered_enclosure
    {f f' f'' : ℝ → ℝ} {a b c : ℝ} (hac : a ≤ c) (hcb : c ≤ b)
    (hf' : ∀ x ∈ Icc a b, HasDerivAt f (f' x) x)
    (hf'' : ∀ x ∈ Icc a b, HasDerivAt f' (f'' x) x)
    {value first second delta deltaSq : RatInterval}
    (hvalue : value.Contains (f c))
    (hfirst : first.Contains (f' c))
    (hsecond : ∀ x ∈ Icc a b, second.Contains (f'' x))
    (hdelta : ∀ x ∈ Icc a b, delta.Contains (x - c))
    (hdeltaSq : ∀ x ∈ Icc a b, deltaSq.Contains ((x - c) * (x - c))) :
    ∀ t ∈ Icc a b,
      (scalarCenteredRange value first second delta deltaSq).Contains
        (f t) := by
  intro t ht
  obtain ⟨u, hu, hexpansion⟩ :=
    exists_centered_expansion hac hcb hf' hf'' t ht
  rw [hexpansion]
  exact scalarCenteredRange_contains hvalue hfirst (hsecond u hu)
    (hdelta t ht) (hdeltaSq t ht)

/-! ## From a first-integral error bound to the slope defect -/

/-- **Exact defect conversion.**  On the positive branch, a pointwise bound
on `I - 1` bounds the distance of the atlas slope from the exact scalar
branch, after rationalizing the square root against the certified positive
branch denominator.  This is the kernel form of the external audit line
`defect = h_hi * m^2 * invariant_radius / s_lower`. -/
theorem abs_sub_unitSlope_le_of_invariant_bound
    {n t h p hUpper branchLower invRad defect : ℝ}
    (hn : 3 ≤ n) (ht : 0 < t) (hh : 0 < h) (hhU : h ≤ hUpper)
    (hbranch : branchLower ≤ (n - 2) + h - t * p)
    (hbranchPos : 0 < branchLower)
    (hinv : |bryantFirstIntegral n t h p - 1| ≤ invRad)
    (hdefect : defect * branchLower = hUpper * (n - 2) ^ 2 * invRad) :
    |p - unitFirstIntegralSlope n t h| ≤ defect := by
  have hm : 0 < n - 2 := by linarith
  set R := unitFirstIntegralRadicand n t h with hRdef
  have hR : 0 < R := InvariantContractionCell.radicand_pos hn ht hh
  set s := Real.sqrt R with hsdef
  have hs0 : 0 ≤ s := Real.sqrt_nonneg R
  have hssq : s ^ 2 = R := Real.sq_sqrt hR.le
  set S := (n - 2) + h - t * p with hSdef
  have hSpos : 0 < S := lt_of_lt_of_le hbranchPos hbranch
  have hidentity := bryantFirstIntegral_square_error_identity
    (n := n) (ξ := t) (h := h) (p := p)
    (by linarith) (ne_of_gt ht) (ne_of_gt hh)
  have hSsq : S ^ 2 - R =
      h * (n - 2) ^ 2 * t * (bryantFirstIntegral n t h p - 1) := by
    have hexpand : S ^ 2 = (-t * p + (n - 2) + h) ^ 2 := by
      rw [hSdef]; ring
    rw [hexpand, hidentity, ← hRdef]; ring
  have hinvRad0 : 0 ≤ invRad := le_trans (abs_nonneg _) hinv
  have hcoeffPos : 0 < h * (n - 2) ^ 2 * t :=
    mul_pos (mul_pos hh (pow_pos hm 2)) ht
  have habs : |s - S| * (s + S) = |S ^ 2 - R| := by
    have hfactor : (s - S) * (s + S) = R - S ^ 2 := by nlinarith [hssq]
    calc |s - S| * (s + S) = |s - S| * |s + S| := by
          rw [abs_of_pos (by linarith : (0 : ℝ) < s + S)]
      _ = |(s - S) * (s + S)| := (abs_mul _ _).symm
      _ = |R - S ^ 2| := by rw [hfactor]
      _ = |S ^ 2 - R| := abs_sub_comm _ _
  have hSabs : |S ^ 2 - R| ≤ h * (n - 2) ^ 2 * t * invRad := by
    rw [hSsq, abs_mul, abs_of_pos hcoeffPos]
    exact mul_le_mul_of_nonneg_left hinv hcoeffPos.le
  have hstep : |s - S| * branchLower ≤
      hUpper * (n - 2) ^ 2 * invRad * t := by
    have h1 : |s - S| * branchLower ≤ |s - S| * (s + S) :=
      mul_le_mul_of_nonneg_left (by linarith) (abs_nonneg _)
    have h2 : h * (n - 2) ^ 2 * t * invRad ≤
        hUpper * (n - 2) ^ 2 * invRad * t := by
      nlinarith [mul_nonneg (mul_nonneg (sub_nonneg.mpr hhU)
        (sq_nonneg (n - 2))) (mul_nonneg ht.le hinvRad0)]
    calc |s - S| * branchLower ≤ |s - S| * (s + S) := h1
      _ = |S ^ 2 - R| := habs
      _ ≤ h * (n - 2) ^ 2 * t * invRad := hSabs
      _ ≤ hUpper * (n - 2) ^ 2 * invRad * t := h2
  have hsS : |s - S| ≤ defect * t := by
    have hfin : |s - S| * branchLower ≤ (defect * t) * branchLower := by
      calc |s - S| * branchLower ≤
          hUpper * (n - 2) ^ 2 * invRad * t := hstep
        _ = (defect * t) * branchLower := by rw [← hdefect]; ring
    exact le_of_mul_le_mul_right hfin hbranchPos
  have hdiff : p - unitFirstIntegralSlope n t h = (s - S) / t := by
    unfold unitFirstIntegralSlope
    rw [← hRdef, ← hsdef, hSdef]
    field_simp
    ring
  rw [hdiff, abs_div, abs_of_pos ht]
  exact (div_le_iff₀ ht).mpr hsS

/-! ## Assembling the cell witness -/

/-- **Pointwise-bounds constructor for `ScalarAtlasCellData`.**

The generator's obligations per cell are exactly the arguments here: the two
atlas functions with their derivative facts, the three pointwise enclosures
against the certified rational budgets, and a pointwise first-integral error
bound.  The branch-denominator equation is the payload-attachment fact
already kernel-checked for every cell by `PhysicalTubePayloadAttached`.
Everything involving `Real.sqrt` or the slope branch is discharged here once.
-/
def ScalarAtlasCellData.ofPointwiseBounds
    {n : ℚ} {cell : InvariantTubeRecurrenceCellQ}
    (hvalid : cell.Valid n) (hxi : 0 < cell.xiLower)
    (hbranchEq : cell.branchLower =
      (n - 2) + cell.atlasHLower - cell.xiLower * cell.atlasPUpper)
    (atlasH atlasP : ℝ → ℝ)
    (hcont : ContinuousOn atlasH
      (Icc (cell.xiLower : ℝ) (cell.xiUpper : ℝ)))
    (hderiv : ∀ t ∈ Ico (cell.xiLower : ℝ) (cell.xiUpper : ℝ),
      HasDerivWithinAt atlasH (atlasP t) (Ici t) t)
    (hlower : ∀ t ∈ Icc (cell.xiLower : ℝ) (cell.xiUpper : ℝ),
      (cell.atlasHLower : ℝ) ≤ atlasH t)
    (hupper : ∀ t ∈ Icc (cell.xiLower : ℝ) (cell.xiUpper : ℝ),
      atlasH t ≤ (cell.atlasHUpper : ℝ))
    (hpupper : ∀ t ∈ Icc (cell.xiLower : ℝ) (cell.xiUpper : ℝ),
      atlasP t ≤ (cell.atlasPUpper : ℝ))
    (hinv : ∀ t ∈ Icc (cell.xiLower : ℝ) (cell.xiUpper : ℝ),
      |bryantFirstIntegral (n : ℝ) t (atlasH t) (atlasP t) - 1| ≤
        (cell.invariantRadius : ℝ)) :
    ScalarAtlasCellData (n : ℝ) cell := by
  unfold InvariantTubeRecurrenceCellQ.Valid at hvalid
  obtain ⟨hn3Q, -, -, -, -, hHLo0Q, -, hPUp0Q, hbl0Q, -, hdefectEqQ, -⟩ :=
    hvalid
  refine
    { atlasH := atlasH
      atlasP := atlasP
      contAtlasH := hcont
      derivAtlasH := hderiv
      atlasH_lower := hlower
      atlasH_upper := hupper
      atlasP_upper := hpupper
      defect_le := ?_ }
  intro t ht
  have htIcc : t ∈ Icc (cell.xiLower : ℝ) (cell.xiUpper : ℝ) :=
    ⟨ht.1, ht.2.le⟩
  have hn3 : (3 : ℝ) ≤ (n : ℝ) := by exact_mod_cast hn3Q
  have hxiR : (0 : ℝ) < (cell.xiLower : ℝ) := by exact_mod_cast hxi
  have htpos : (0 : ℝ) < t := hxiR.trans_le ht.1
  have hHLo0 : (0 : ℝ) < (cell.atlasHLower : ℝ) := by exact_mod_cast hHLo0Q
  have hPUp0 : (cell.atlasPUpper : ℝ) < 0 := by exact_mod_cast hPUp0Q
  have hbl0 : (0 : ℝ) < (cell.branchLower : ℝ) := by exact_mod_cast hbl0Q
  have hhpos : 0 < atlasH t := hHLo0.trans_le (hlower t htIcc)
  have hbranchEqR : (cell.branchLower : ℝ) =
      ((n : ℝ) - 2) + (cell.atlasHLower : ℝ) -
        (cell.xiLower : ℝ) * (cell.atlasPUpper : ℝ) := by
    exact_mod_cast congrArg (fun q : ℚ => (q : ℝ)) hbranchEq
  have hdefectEqR : (cell.defect : ℝ) * (cell.branchLower : ℝ) =
      (cell.atlasHUpper : ℝ) * ((n : ℝ) - 2) ^ 2 *
        (cell.invariantRadius : ℝ) := by
    exact_mod_cast congrArg (fun q : ℚ => (q : ℝ)) hdefectEqQ
  have hbranch : (cell.branchLower : ℝ) ≤
      ((n : ℝ) - 2) + atlasH t - t * atlasP t := by
    have hplarger : t * atlasP t ≤ (cell.xiLower : ℝ) * (cell.atlasPUpper : ℝ) := by
      have h1 : t * atlasP t ≤ t * (cell.atlasPUpper : ℝ) :=
        mul_le_mul_of_nonneg_left (hpupper t htIcc) htpos.le
      have h2 : (t - (cell.xiLower : ℝ)) * (-(cell.atlasPUpper : ℝ)) ≥ 0 :=
        mul_nonneg (sub_nonneg.mpr ht.1) (by linarith)
      nlinarith
    rw [hbranchEqR]
    have hlo := hlower t htIcc
    linarith
  exact abs_sub_unitSlope_le_of_invariant_bound hn3 htpos hhpos
    (hupper t htIcc) hbranch hbl0 (hinv t htIcc) hdefectEqR

end BryantVerification
