import BryantVerification.GlobalPhysicalContinuation
import BryantVerification.SemanticBridge
import BryantVerification.NewtonKantorovich

/-!
# Quantitative Newton and shadowing bridges for the frozen atlas

This file supplies the analytic implication that an MPFI residual bound does
not provide by itself.  There are three layers:

* a general Grönwall estimate for an exact and an approximate ODE trajectory;
* a genuine a-posteriori shadowing theorem for the clipped Bryant field, with
  explicit Lipschitz, defect, initial-error, and tube-radius witnesses;
* scalar and frozen-atlas interfaces which state exactly which derivative and
  residual-semantics facts must be proved for the frozen PPoly evaluator.

The PPoly hypotheses are deliberately interval-local.  At an internal knot a
caller must prove value compatibility and use the polynomial selected on the
right of the knot.  Merely bounding the six frozen observables does not imply
these calculus hypotheses.
-/

namespace BryantVerification

open Set Filter
open scoped NNReal Topology

/-! ## Generic quantitative stability -/

/-- A derivative supplied on a closed interval gives the right derivative
required by Mathlib's Grönwall theorem at every point before the right end. -/
theorem hasDerivWithinAt_Ici_of_Icc
    {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]
    {f : ℝ → E} {f' : E} {a b t : ℝ} (ht : t ∈ Ico a b)
    (hf : HasDerivWithinAt f f' (Icc a b) t) :
    HasDerivWithinAt f f' (Ici t) t := by
  apply (hf.mono inter_subset_left).congr_set
  filter_upwards [Iio_mem_nhds ht.2] with s hs
  apply propext
  constructor
  · intro hsInter
    exact hsInter.2
  · intro hsIci
    exact ⟨⟨ht.1.trans hsIci, hs.le⟩, hsIci⟩

/-- Quantitative stability of an exact trajectory against a differentiable
approximation with a uniformly bounded defect. -/
theorem dist_le_gronwall_of_exact_and_approx_on_Icc
    {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]
    {v : E → E} {K : ℝ≥0} {exact approx approx' : ℝ → E}
    {a b initialRadius defectRadius : ℝ}
    (hv : LipschitzWith K v)
    (hexact : ∀ t ∈ Icc a b,
      HasDerivWithinAt exact (v (exact t)) (Icc a b) t)
    (happrox : ∀ t ∈ Icc a b,
      HasDerivWithinAt approx (approx' t) (Icc a b) t)
    (hdefect : ∀ t ∈ Ico a b,
      dist (approx' t) (v (approx t)) ≤ defectRadius)
    (hinitial : dist (exact a) (approx a) ≤ initialRadius) :
    ∀ t ∈ Icc a b,
      dist (exact t) (approx t) ≤
        gronwallBound initialRadius K defectRadius (t - a) := by
  have hexactCont : ContinuousOn exact (Icc a b) := by
    intro t ht
    exact (hexact t ht).continuousWithinAt
  have happroxCont : ContinuousOn approx (Icc a b) := by
    intro t ht
    exact (happrox t ht).continuousWithinAt
  have hexactRight : ∀ t ∈ Ico a b,
      HasDerivWithinAt exact (v (exact t)) (Ici t) t := by
    intro t ht
    exact hasDerivWithinAt_Ici_of_Icc ht (hexact t ⟨ht.1, ht.2.le⟩)
  have happroxRight : ∀ t ∈ Ico a b,
      HasDerivWithinAt approx (approx' t) (Ici t) t := by
    intro t ht
    exact hasDerivWithinAt_Ici_of_Icc ht (happrox t ⟨ht.1, ht.2.le⟩)
  have hexactDefect : ∀ t ∈ Ico a b,
      dist (v (exact t)) (v (exact t)) ≤ 0 := by
    intro t ht
    exact (dist_self _).le
  have hbound := dist_le_of_approx_trajectories_ODE
    (v := fun _ => v) (K := K)
    (f := exact) (g := approx)
    (f' := fun t => v (exact t)) (g' := approx')
    (εf := 0) (εg := defectRadius) (δ := initialRadius)
    (fun _ => hv) hexactCont hexactRight hexactDefect
    happroxCont happroxRight hdefect hinitial
  simpa only [zero_add] using hbound

/-- Set-local version of the preceding stability estimate. -/
theorem dist_le_gronwall_of_exact_and_approx_on_Icc_of_mem
    {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]
    {v : E → E} {s : Set E} {K : ℝ≥0}
    {exact approx approx' : ℝ → E} {a b initialRadius defectRadius : ℝ}
    (hv : LipschitzOnWith K v s)
    (hexact : ∀ t ∈ Icc a b,
      HasDerivWithinAt exact (v (exact t)) (Icc a b) t)
    (happrox : ∀ t ∈ Icc a b,
      HasDerivWithinAt approx (approx' t) (Icc a b) t)
    (hdefect : ∀ t ∈ Ico a b,
      dist (approx' t) (v (approx t)) ≤ defectRadius)
    (hexactMem : ∀ t ∈ Ico a b, exact t ∈ s)
    (happroxMem : ∀ t ∈ Ico a b, approx t ∈ s)
    (hinitial : dist (exact a) (approx a) ≤ initialRadius) :
    ∀ t ∈ Icc a b,
      dist (exact t) (approx t) ≤
        gronwallBound initialRadius K defectRadius (t - a) := by
  have hexactCont : ContinuousOn exact (Icc a b) := by
    intro t ht
    exact (hexact t ht).continuousWithinAt
  have happroxCont : ContinuousOn approx (Icc a b) := by
    intro t ht
    exact (happrox t ht).continuousWithinAt
  have hexactRight : ∀ t ∈ Ico a b,
      HasDerivWithinAt exact (v (exact t)) (Ici t) t := by
    intro t ht
    exact hasDerivWithinAt_Ici_of_Icc ht (hexact t ⟨ht.1, ht.2.le⟩)
  have happroxRight : ∀ t ∈ Ico a b,
      HasDerivWithinAt approx (approx' t) (Ici t) t := by
    intro t ht
    exact hasDerivWithinAt_Ici_of_Icc ht (happrox t ⟨ht.1, ht.2.le⟩)
  have hexactDefect : ∀ t ∈ Ico a b,
      dist (v (exact t)) (v (exact t)) ≤ 0 := by
    intro t ht
    exact (dist_self _).le
  have hbound := dist_le_of_approx_trajectories_ODE_of_mem
    (v := fun _ => v) (s := fun _ => s) (K := K)
    (f := exact) (g := approx)
    (f' := fun t => v (exact t)) (g' := approx')
    (εf := 0) (εg := defectRadius) (δ := initialRadius)
    (fun _ _ => hv) hexactCont hexactRight hexactDefect hexactMem
    happroxCont happroxRight hdefect happroxMem hinitial
  simpa only [zero_add] using hbound

/-! ## A global Newton tube -/

/-- A globally contracting Newton operator, together with its a-posteriori
step bound, produces the unique residual zero inside the displayed tube. -/
theorem contractingNewton_existsUnique_zero_in_closedBall
    {E : Type*} [MetricSpace E] [CompleteSpace E] [Nonempty E]
    {N : E → E} {F : E → ℝ} {K : ℝ≥0} {center : E} {radius : ℝ}
    (hN : ContractingWith K N)
    (hbridge : ∀ x, Function.IsFixedPt N x ↔ F x = 0)
    (htube : dist center (N center) / (1 - K) ≤ radius) :
    ∃! x, F x = 0 ∧ dist center x ≤ radius := by
  let xstar := hN.fixedPoint N
  have hxstar : Function.IsFixedPt N xstar := hN.fixedPoint_isFixedPt
  have hzero : F xstar = 0 := (hbridge xstar).mp hxstar
  have hdist : dist center xstar ≤ radius :=
    (hN.dist_fixedPoint_le center).trans htube
  refine ⟨xstar, ⟨hzero, hdist⟩, ?_⟩
  intro y hy
  exact hN.fixedPoint_unique ((hbridge y).mpr hy.1)

/-! ## An explicit clipped-Bryant shadowing certificate -/

/-- All numerical witnesses required to turn an approximate phase curve into
an exact Bryant trajectory on one closed interval.  The approximation lies
in a shrunken box; the Grönwall budget must fit inside the shrink radius. -/
structure BryantShadowingCertificate
    (n δ T η H P : ℝ) (hδT : δ ≤ T) (hηH : η ≤ H) (hP : 0 ≤ P)
    (xδ : BryantPhaseSpace) (approx approx' : ℝ → BryantPhaseSpace) where
  K : ℝ≥0
  initialRadius : ℝ
  defectRadius : ℝ
  tubeRadius : ℝ
  initialRadius_nonneg : 0 ≤ initialRadius
  defectRadius_nonneg : 0 ≤ defectRadius
  tubeRadius_nonneg : 0 ≤ tubeRadius
  lipschitz : LipschitzWith K
    (clippedBryantVectorField n δ T η H P hδT hηH hP)
  initial_close : dist xδ (approx δ) ≤ initialRadius
  hasDeriv : ∀ t ∈ Icc δ T,
    HasDerivWithinAt approx (approx' t) (Icc δ T) t
  time_eq : ∀ t ∈ Icc δ T, (approx t).1 = t
  h_core : ∀ t ∈ Icc δ T,
    η + tubeRadius ≤ (approx t).2.1 ∧
      (approx t).2.1 ≤ H - tubeRadius
  p_core : ∀ t ∈ Icc δ T,
    -P + tubeRadius ≤ (approx t).2.2 ∧
      (approx t).2.2 ≤ P - tubeRadius
  defect : ∀ t ∈ Ico δ T,
    dist (approx' t) (bryantVectorField n (approx t)) ≤ defectRadius
  budget : gronwallBound initialRadius K defectRadius (T - δ) ≤ tubeRadius

namespace BryantShadowingCertificate

/-- The shrunken-box assumptions imply that the approximate curve lies in
the actual positive phase box. -/
theorem approx_mem_box
    {n δ T η H P : ℝ} {hδT : δ ≤ T} {hηH : η ≤ H} {hP : 0 ≤ P}
    {xδ : BryantPhaseSpace} {approx approx' : ℝ → BryantPhaseSpace}
    (cert : BryantShadowingCertificate n δ T η H P hδT hηH hP
      xδ approx approx') :
    ∀ t ∈ Icc δ T, approx t ∈ positiveBryantBox δ T η H P := by
  intro t ht
  have hh := cert.h_core t ht
  have hp := cert.p_core t ht
  exact ⟨by simpa only [cert.time_eq t ht] using ht,
    ⟨⟨by linarith [cert.tubeRadius_nonneg],
        by linarith [cert.tubeRadius_nonneg]⟩,
      ⟨by linarith [cert.tubeRadius_nonneg],
        by linarith [cert.tubeRadius_nonneg]⟩⟩⟩

/-- The defect bound is unchanged when the original Bryant field is replaced
by its clipped extension, because the approximate curve lies in the box. -/
theorem defect_clipped
    {n δ T η H P : ℝ} {hδT : δ ≤ T} {hηH : η ≤ H} {hP : 0 ≤ P}
    {xδ : BryantPhaseSpace} {approx approx' : ℝ → BryantPhaseSpace}
    (cert : BryantShadowingCertificate n δ T η H P hδT hηH hP
      xδ approx approx') :
    ∀ t ∈ Ico δ T,
      dist (approx' t)
        (clippedBryantVectorField n δ T η H P hδT hηH hP (approx t)) ≤
        cert.defectRadius := by
  intro t ht
  rw [clippedBryantVectorField_eq_of_mem hδT hηH hP
    (cert.approx_mem_box t ⟨ht.1, ht.2.le⟩)]
  exact cert.defect t ht

end BryantShadowingCertificate

/-- A phase-space distance controls each of the scalar Bryant coordinates. -/
theorem bryantPhase_coordinate_dist_le
    (x y : BryantPhaseSpace) :
    dist x.2.1 y.2.1 ≤ dist x y ∧ dist x.2.2 y.2.2 ≤ dist x y := by
  rw [Prod.dist_eq, Prod.dist_eq]
  exact ⟨le_max_of_le_right le_sup_left, le_max_of_le_right le_sup_right⟩

/-- **Validated shadowing theorem.**  A bounded-defect curve with a certified
Lipschitz constant and enough box margin shadows an exact, unique Bryant
trajectory throughout the interval.  The proof first solves the globally
Lipschitz clipped equation, applies Grönwall, and then uses the tube margin to
remove clipping. -/
theorem bryant_existsUnique_shadowing_of_certificate
    {n δ T η H P : ℝ} (hδ : 0 < δ) (hδT : δ < T)
    (hη : 0 < η) (hηH : η ≤ H) (hP : 0 ≤ P)
    {xδ : BryantPhaseSpace} (hxδtime : xδ.1 = δ)
    {approx approx' : ℝ → BryantPhaseSpace}
    (cert : BryantShadowingCertificate n δ T η H P hδT.le hηH hP
      xδ approx approx') :
    ∃ exact : ℝ → BryantPhaseSpace,
      exact δ = xδ ∧
      (∀ t ∈ Icc δ T, (exact t).1 = t) ∧
      (∀ t ∈ Icc δ T,
        dist (exact t) (approx t) ≤
          gronwallBound cert.initialRadius cert.K cert.defectRadius (t - δ)) ∧
      (∀ t ∈ Icc δ T, dist (exact t) (approx t) ≤ cert.tubeRadius) ∧
      (∀ t ∈ Icc δ T, exact t ∈ positiveBryantBox δ T η H P) ∧
      (∀ t ∈ Icc δ T,
        HasDerivWithinAt exact (bryantVectorField n (exact t)) (Icc δ T) t) ∧
      (∀ other : ℝ → BryantPhaseSpace,
        other δ = xδ →
        (∀ t ∈ Icc δ T, other t ∈ positiveBryantBox δ T η H P) →
        (∀ t ∈ Icc δ T,
          HasDerivWithinAt other (bryantVectorField n (other t)) (Icc δ T) t) →
        EqOn exact other (Icc δ T)) := by
  obtain ⟨exact, hexactδ, hexactClip⟩ := clippedBryantPhase_exists_on_Icc
    n δ T η H P hδ hδT.le hη hηH hP xδ
  have htime := clippedBryantPhase_time_eq hδT hηH hP
    hxδtime hexactδ hexactClip
  have hdistG : ∀ t ∈ Icc δ T,
      dist (exact t) (approx t) ≤
        gronwallBound cert.initialRadius cert.K cert.defectRadius (t - δ) := by
    apply dist_le_gronwall_of_exact_and_approx_on_Icc cert.lipschitz
      hexactClip cert.hasDeriv cert.defect_clipped
    simpa only [hexactδ] using cert.initial_close
  have hdistTube : ∀ t ∈ Icc δ T,
      dist (exact t) (approx t) ≤ cert.tubeRadius := by
    intro t ht
    have hmono := gronwallBound_mono cert.initialRadius_nonneg
      cert.defectRadius_nonneg (show 0 ≤ (cert.K : ℝ) from cert.K.coe_nonneg)
    exact (hdistG t ht).trans <| (hmono (by linarith [ht.2])).trans cert.budget
  have hexactBox : ∀ t ∈ Icc δ T,
      exact t ∈ positiveBryantBox δ T η H P := by
    intro t ht
    have hcoord := bryantPhase_coordinate_dist_le (exact t) (approx t)
    have hhDist := hcoord.1.trans (hdistTube t ht)
    have hpDist := hcoord.2.trans (hdistTube t ht)
    rw [Real.dist_eq] at hhDist hpDist
    have hhAbs := abs_le.mp hhDist
    have hpAbs := abs_le.mp hpDist
    have hh := cert.h_core t ht
    have hp := cert.p_core t ht
    exact ⟨by simpa only [htime t ht] using ht,
      ⟨⟨by linarith, by linarith⟩, ⟨by linarith, by linarith⟩⟩⟩
  have hexactOriginal : ∀ t ∈ Icc δ T,
      HasDerivWithinAt exact (bryantVectorField n (exact t)) (Icc δ T) t := by
    intro t ht
    simpa [clippedBryantVectorField_eq_of_mem hδT.le hηH hP
      (hexactBox t ht)] using hexactClip t ht
  refine ⟨exact, hexactδ, htime, hdistG, hdistTube, hexactBox,
    hexactOriginal, ?_⟩
  intro other hotherδ hotherBox hotherExact
  exact bryantPhase_unique_on_positiveBox_within hδ hδT hη
    hexactOriginal hotherExact hexactBox hotherBox
    (hexactδ.trans hotherδ.symm)

/-! ## Scalar residual and frozen-atlas interfaces -/

/-- Phase curve associated with scalar approximate data. -/
def scalarApproxBryantPhase (h p : ℝ → ℝ) (ξ : ℝ) : BryantPhaseSpace :=
  (ξ, h ξ, p ξ)

/-- Displayed derivative of a scalar approximate phase curve. -/
def scalarApproxBryantVelocity (p q : ℝ → ℝ) (ξ : ℝ) : BryantPhaseSpace :=
  (1, p ξ, q ξ)

theorem scalarApproxBryantPhase_hasDerivWithinAt
    {h p q : ℝ → ℝ} {D : Set ℝ} {ξ : ℝ}
    (hh : HasDerivWithinAt h (p ξ) D ξ)
    (hp : HasDerivWithinAt p (q ξ) D ξ) :
    HasDerivWithinAt (scalarApproxBryantPhase h p)
      (scalarApproxBryantVelocity p q ξ) D ξ := by
  exact (hasDerivAt_id ξ).hasDerivWithinAt.prodMk (hh.prodMk hp)

/-- A polynomial-residual bound becomes an acceleration-defect bound once
the interval is separated from both singular hypersurfaces. -/
theorem scalarApproxBryant_defect_le_of_residual_bound
    {n ξ h p q ξLower hLower residualRadius : ℝ}
    (hξLower : 0 < ξLower) (hξ : ξLower ≤ ξ)
    (hhLower : 0 < hLower) (hh : hLower ≤ h)
    (hres : |familyResidual n ξ h p q| ≤ residualRadius) :
    dist (1, p, q)
        (bryantVectorField n (ξ, h, p)) ≤
      residualRadius / (2 * ξLower ^ 2 * hLower) := by
  have hξ0 : ξ ≠ 0 := ne_of_gt (hξLower.trans_le hξ)
  have hh0 : h ≠ 0 := ne_of_gt (hhLower.trans_le hh)
  have hξpos : 0 < ξ := hξLower.trans_le hξ
  have hhpos : 0 < h := hhLower.trans_le hh
  have hdenLower : 0 < 2 * ξLower ^ 2 * hLower := by positivity
  have hden : 0 < 2 * ξ ^ 2 * h := by positivity
  have hsq : ξLower ^ 2 ≤ ξ ^ 2 := by nlinarith
  have hden_le : 2 * ξLower ^ 2 * hLower ≤ 2 * ξ ^ 2 * h := by
    have hmul₁ : ξLower ^ 2 * hLower ≤ ξ ^ 2 * hLower :=
      mul_le_mul_of_nonneg_right hsq hhLower.le
    have hmul₂ : ξ ^ 2 * hLower ≤ ξ ^ 2 * h :=
      mul_le_mul_of_nonneg_left hh (sq_nonneg ξ)
    nlinarith
  have hdefect := bryantAcceleration_defect_eq_residual_div
    (n := n) (ξ := ξ) (h := h) (hξ := p) (hξξ := q) hξ0 hh0
  change dist (1, p, q) (1, p, bryantAcceleration n ξ h p) ≤ _
  have hdist : dist ((1, p, q) : BryantPhaseSpace)
      ((1, p, bryantAcceleration n ξ h p) : BryantPhaseSpace) =
      |q - bryantAcceleration n ξ h p| := by
    rw [Prod.dist_eq, Prod.dist_eq]
    simp [Real.dist_eq]
  have hresnonneg : 0 ≤ residualRadius := (abs_nonneg _).trans hres
  calc
    dist ((1, p, q) : BryantPhaseSpace)
        ((1, p, bryantAcceleration n ξ h p) : BryantPhaseSpace) =
        |q - bryantAcceleration n ξ h p| := hdist
    _ = |familyResidual n ξ h p q| / (2 * ξ ^ 2 * h) := by
      rw [hdefect, abs_div, abs_of_pos hden]
    _ ≤ residualRadius / (2 * ξ ^ 2 * h) :=
      div_le_div_of_nonneg_right hres hden.le
    _ ≤ residualRadius / (2 * ξLower ^ 2 * hLower) :=
      div_le_div_of_nonneg_left hresnonneg hdenLower hden_le

/-- The missing calculus/semantic data for a frozen atlas curve.  This is
strictly stronger than `RowsSound`: it identifies the residual observable
with the residual of the displayed derivatives and proves the PPoly
derivative rules on the chosen interval. -/
structure FrozenAtlasDifferentialWitness
    (n : ℝ) (D : Set ℝ) (atlas : FrozenAtlas)
    (point : ℝ → FrozenAtlasPoint) where
  hXiXi : ℝ → ℝ
  hasDeriv_h : ∀ ξ ∈ D,
    HasDerivWithinAt (fun t => atlas.observables.h (point t))
      (atlas.observables.hXi (point ξ)) D ξ
  hasDeriv_hXi : ∀ ξ ∈ D,
    HasDerivWithinAt (fun t => atlas.observables.hXi (point t))
      (hXiXi ξ) D ξ
  residual_semantics : ∀ ξ ∈ D,
    atlas.observables.residual (point ξ) =
      familyResidual n ξ (atlas.observables.h (point ξ))
        (atlas.observables.hXi (point ξ)) (hXiXi ξ)

namespace FrozenAtlasDifferentialWitness

def phase {n : ℝ} {D : Set ℝ} {atlas : FrozenAtlas}
    {point : ℝ → FrozenAtlasPoint}
    (_w : FrozenAtlasDifferentialWitness n D atlas point) : ℝ → BryantPhaseSpace :=
  fun ξ => (ξ, atlas.observables.h (point ξ), atlas.observables.hXi (point ξ))

def velocity {n : ℝ} {D : Set ℝ} {atlas : FrozenAtlas}
    {point : ℝ → FrozenAtlasPoint}
    (w : FrozenAtlasDifferentialWitness n D atlas point) : ℝ → BryantPhaseSpace :=
  fun ξ => (1, atlas.observables.hXi (point ξ), w.hXiXi ξ)

theorem phase_hasDerivWithinAt
    {n : ℝ} {D : Set ℝ} {atlas : FrozenAtlas}
    {point : ℝ → FrozenAtlasPoint}
    (w : FrozenAtlasDifferentialWitness n D atlas point)
    {ξ : ℝ} (hξ : ξ ∈ D) :
    HasDerivWithinAt w.phase (w.velocity ξ) D ξ := by
  exact (hasDerivAt_id ξ).hasDerivWithinAt.prodMk
    ((w.hasDeriv_h ξ hξ).prodMk (w.hasDeriv_hXi ξ hξ))

/-- Exact conversion of a frozen-atlas residual enclosure into a phase-space
ODE defect enclosure, conditional on the differential semantics above and on
positive lower bounds for `ξ` and `h`. -/
theorem phase_defect_le_of_residual_bound
    {n ξLower hLower residualRadius : ℝ} {D : Set ℝ}
    {atlas : FrozenAtlas} {point : ℝ → FrozenAtlasPoint}
    (w : FrozenAtlasDifferentialWitness n D atlas point)
    (hξLower : 0 < ξLower)
    (hDLower : ∀ ξ ∈ D, ξLower ≤ ξ)
    (hhLower : 0 < hLower)
    (hatlasLower : ∀ ξ ∈ D, hLower ≤ atlas.observables.h (point ξ))
    (hresidual : ∀ ξ ∈ D,
      |atlas.observables.residual (point ξ)| ≤ residualRadius) :
    ∀ ξ ∈ D,
      dist (w.velocity ξ) (bryantVectorField n (w.phase ξ)) ≤
        residualRadius / (2 * ξLower ^ 2 * hLower) := by
  intro ξ hξ
  apply scalarApproxBryant_defect_le_of_residual_bound
    hξLower (hDLower ξ hξ) hhLower (hatlasLower ξ hξ)
  rw [← w.residual_semantics ξ hξ]
  exact hresidual ξ hξ

end FrozenAtlasDifferentialWitness

/-! ## Instantiation on the already constructed normalized trajectory -/

/-- The global normalized exact trajectory satisfies a fully quantitative
stability principle on every later finite horizon.  The theorem does not
claim that the present MPFI atlas discharges the approximation hypotheses;
it identifies exactly the bound obtained once derivative, membership, and
defect witnesses have been supplied. -/
theorem exists_normalizedTip_exact_with_quantitative_stability
    {n : ℝ} (hn3 : 3 ≤ n) (hn6 : n ≤ 6) :
    ∃ δ > 0, ∃ exact : ℝ → BryantPhaseSpace,
      exact δ = normalizedTipPhaseState n δ ∧
      (∀ t ∈ Ici δ, (exact t).1 = t) ∧
      (∀ t ∈ Ici δ,
        0 < (exact t).2.1 ∧ (exact t).2.1 ≤ 1 ∧ (exact t).2.2 ≤ 0 ∧
          bryantFirstIntegral n t (exact t).2.1 (exact t).2.2 = 1) ∧
      (∀ t ∈ Ici δ,
        HasDerivWithinAt exact (bryantVectorField n (exact t)) (Ici δ) t) ∧
      ∀ T, δ < T →
        ∀ (approx approx' : ℝ → BryantPhaseSpace)
          (initialRadius defectRadius : ℝ),
          (∀ t ∈ Icc δ T,
            HasDerivWithinAt approx (approx' t) (Icc δ T) t) →
          (∀ t ∈ Ico δ T,
            dist (approx' t) (bryantVectorField n (approx t)) ≤ defectRadius) →
          (∀ t ∈ Icc δ T,
            approx t ∈ positiveBryantBox δ T (1 / (T + 2)) 1
              ((n - 2) ^ 2 / (2 * (n - 1)))) →
          dist (exact δ) (approx δ) ≤ initialRadius →
          ∃ K : ℝ≥0, ∀ t ∈ Icc δ T,
            dist (exact t) (approx t) ≤
              gronwallBound initialRadius K defectRadius (t - δ) := by
  obtain ⟨δ, hδ, exact, hexactδ, _hgerm, htime, hphysical,
      hexactWithin, _hexactAt⟩ :=
    exists_normalizedTip_exact_physical_on_Ici hn3 hn6
  refine ⟨δ, hδ, exact, hexactδ, htime, hphysical, hexactWithin, ?_⟩
  intro T hδT approx approx' initialRadius defectRadius
    happrox hdefect happroxBox hinitial
  let η : ℝ := 1 / (T + 2)
  let P : ℝ := (n - 2) ^ 2 / (2 * (n - 1))
  have hη : 0 < η := by
    dsimp [η]
    have hT : 0 < T := hδ.trans hδT
    positivity
  obtain ⟨K, hLip⟩ :=
    bryantVectorField_lipschitzOn_positiveBox n δ T η 1 P hδ hη
  have hexactIcc : ∀ t ∈ Icc δ T,
      HasDerivWithinAt exact (bryantVectorField n (exact t)) (Icc δ T) t := by
    intro t ht
    exact (hexactWithin t ht.1).mono fun x hx => hx.1
  have hexactBox : ∀ t ∈ Icc δ T,
      exact t ∈ positiveBryantBox δ T η 1 P := by
    intro t ht
    obtain ⟨hh, hh1, hp, hI⟩ := hphysical t ht.1
    have hb := unitFirstIntegral_phase_mem_finiteHorizonBox hn3
      ht.1 ht.2 (hδ.trans_le ht.1) hh hh1 hp hI
    rw [positiveBryantBox] at hb ⊢
    exact ⟨by simpa only [htime t ht.1] using hb.1, hb.2⟩
  refine ⟨K, ?_⟩
  exact dist_le_gronwall_of_exact_and_approx_on_Icc_of_mem hLip
    hexactIcc happrox hdefect
    (fun t ht => hexactBox t ⟨ht.1, ht.2.le⟩)
    (fun t ht => happroxBox t ⟨ht.1, ht.2.le⟩) hinitial

end BryantVerification
