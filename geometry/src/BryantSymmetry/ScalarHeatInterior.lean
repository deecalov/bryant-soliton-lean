import BryantSymmetry.LocalSequenceBounds

/-! The interior `W^{2,1}_6` estimate for one scalar parabolic equation with a source.

Let `a` be a field of positive definite matrices on the parabolic cylinder of radius `R ≤ 1`
around the origin, continuous, with the ellipticity bounds `ell`, `upper` and with
oscillation small compared with `ell`. If `w` is smooth on a larger cylinder and

    ∂_t w - Σ a_ij ∂_i ∂_j w = q        on the cylinder of radius R,

then for every `r < R`

    (R-r)² (‖∂_t w‖ + ‖∂² w‖) + (R-r) ‖∂ w‖ + ‖w‖ ≤ C (‖w‖_R + (R-r)² ‖q‖_R),

the norms being the `L⁶` norms on the cylinders of radii `r` and `R` (`scalar_interior_Wsix`).
The constant `scalarBoundConstant ell upper` depends on the two ellipticity bounds only.

This is the accepted estimate `local_vector_interior_Wsix` for the system of three equal
components with no lower order terms. The coefficient structure is built here from the
local data: outside the cylinder the principal matrix is replaced by its value at the
centre, so that no measurability of `a` outside the cylinder is used. -/
noncomputable section
set_option autoImplicit false
open MeasureTheory Set Filter
open scoped Topology ContDiff
namespace BryantVerification.ParabolicJets
open BryantVerification.ParabolicLp
set_option maxHeartbeats 2000000
set_option backward.isDefEq.respectTransparency false
local notation "E3" => EuclideanSpace ℝ (Fin 3)
local notation "ST3" => WithLp 2 (ℝ × E3)
local notation "M3" => Matrix (Fin 3) (Fin 3) ℝ

/-- The `L⁶` norm of a function on a set. -/
def nV (w : ST3 → ℂ) (Ω : Set ST3) : ℝ := lpNorm (Ω.indicator w) 6 volume

/-- The `L⁶` norm of the time derivative on a set. -/
def nT (w : ST3 → ℂ) (Ω : Set ST3) : ℝ := nV (dv tdir w) Ω

/-- The sum of the `L⁶` norms of the first space derivatives on a set. -/
def nG (w : ST3 → ℂ) (Ω : Set ST3) : ℝ := ∑ i, nV (dv (sdir i) w) Ω

/-- The sum of the `L⁶` norms of the second space derivatives on a set. -/
def nH (w : ST3 → ℂ) (Ω : Set ST3) : ℝ := ∑ i, ∑ j, nV (dv (sdir i) (dv (sdir j) w)) Ω

theorem nV_nonneg (w : ST3 → ℂ) (Ω : Set ST3) : 0 ≤ nV w Ω := lpNorm_nonneg

theorem nT_nonneg (w : ST3 → ℂ) (Ω : Set ST3) : 0 ≤ nT w Ω := lpNorm_nonneg

theorem nG_nonneg (w : ST3 → ℂ) (Ω : Set ST3) : 0 ≤ nG w Ω :=
  Finset.sum_nonneg fun _ _ => lpNorm_nonneg

theorem nH_nonneg (w : ST3 → ℂ) (Ω : Set ST3) : 0 ≤ nH w Ω :=
  Finset.sum_nonneg fun _ _ => Finset.sum_nonneg fun _ _ => lpNorm_nonneg

/-- The interior constant of a scalar equation. -/
def scalarIC (ell upper : ℝ) : ℝ := heatUniformInteriorConstant ell upper * (1 + 3*0 + 3*0)

/-- The absorption constant of a scalar equation. -/
def scalarAC (ell upper : ℝ) : ℝ :=
  4*scalarIC ell upper + 480*(scalarIC ell upper)^2 + 576*scalarIC ell upper*smoothStepBound

/-- The constant of the interior estimate of a scalar equation. -/
def scalarBoundConstant (ell upper : ℝ) : ℝ :=
  (1 + (upper+1)*((8/7:ℝ)*scalarIC ell upper) + (3*0+1)*((8/7:ℝ)*scalarIC ell upper)) +
    ((upper+1)*(8*scalarAC ell upper) +
      (3*0+1)*(32*scalarAC ell upper + 15 + 288*smoothStepBound) + (3*0+1))

theorem scalarBoundConstant_pos {ell upper : ℝ} (hell : 0 < ell) (hupper : 0 ≤ upper) :
    0 < scalarBoundConstant ell upper := by
  have h1 := heatUniformInteriorConstant_pos stdFrame hell hupper
  have h2 := smoothStepBound_pos
  unfold scalarBoundConstant scalarAC scalarIC
  positivity

/-- The constant of a coefficient structure without lower order terms. -/
theorem boundConstant_eq_scalar (S : HeatSystemCoefficients) (h1 : S.firstBound = 0)
    (h0 : S.zeroBound = 0) : S.boundConstant = scalarBoundConstant S.ell S.upper := by
  simp only [HeatSystemCoefficients.boundConstant, HeatSystemCoefficients.absorptionConstant,
    HeatSystemCoefficients.interiorConstant, HeatSystemCoefficients.baseConstant,
    scalarBoundConstant, scalarAC, scalarIC, h1, h0]

/-- The origin lies in every parabolic cylinder of positive radius. -/
theorem zero_mem_cylinder {R : ℝ} (hR : 0 < R) : (0 : ST3) ∈ parabolicCylinder R := by
  constructor
  · simpa using sq_pos_of_pos hR
  · simpa using hR

/-- A real function continuous on a measurable set, cut off outside it, is measurable. -/
theorem indicator_real_coefficient_meas {Ω : Set ST3} (hΩ : MeasurableSet Ω) (f : ST3 → ℝ)
    (hf : ContinuousOn f Ω) :
    AEStronglyMeasurable (fun z => ((Ω.indicator f z : ℝ) : ℂ)) volume := by
  have hh := (aestronglyMeasurable_indicator_iff hΩ).mpr
    ((Complex.continuous_ofReal.comp_continuousOn hf).aestronglyMeasurable (μ := volume) hΩ)
  have he : (fun z => ((Ω.indicator f z : ℝ) : ℂ)) = Ω.indicator (Complex.ofReal ∘ f) := by
    funext z
    by_cases hz : z ∈ Ω <;> simp [hz]
  rw [he]
  exact hh

open Classical in
/-- The coefficient structure of a scalar equation on a small cylinder. -/
theorem exists_scalarCoefficients (a : ST3 → M3) {R ell upper osc : ℝ} (hR : 0 < R)
    (hR1 : R ≤ 1) (hell : 0 < ell) (hupper : 0 ≤ upper) (hosc0 : 0 ≤ osc)
    (hcont : ∀ i j, ContinuousOn (fun z => a z i j) (parabolicCylinder R))
    (hpos : ∀ z ∈ parabolicCylinder R, (a z).PosDef)
    (hlow : ∀ z ∈ parabolicCylinder R, HeatEllipticLower stdFrame (a z) ell)
    (hup : ∀ z ∈ parabolicCylinder R, HeatEllipticUpper stdFrame (a z) upper)
    (hosc : ∀ z ∈ parabolicCylinder R, ∀ i j, |a z i j - a 0 i j| ≤ osc)
    (hsmall : heatEllipticConstant ell * osc ≤ 1/2) :
    ∃ S : HeatSystemCoefficients, S.frame = stdFrame ∧ S.radius = R ∧ S.ell = ell ∧
      S.upper = upper ∧ S.firstBound = 0 ∧ S.zeroBound = 0 ∧
      (∀ z ∈ parabolicCylinder R, S.principal z = a z) ∧
      (∀ z i, S.first z i = 0) ∧ (∀ z, S.zeroth z = 0) := by
  have hΩ := (parabolicCylinder_open (V := E3) R).measurableSet
  have h0 := zero_mem_cylinder hR
  have hmeas : ∀ i j, AEStronglyMeasurable
      (fun z : ST3 => (((parabolicCylinder R).piecewise a (fun _ => a 0) z i j : ℝ) : ℂ))
      volume := by
    intro i j
    have he : (fun z : ST3 => (((parabolicCylinder R).piecewise a (fun _ => a 0) z i j : ℝ) : ℂ)) =
        fun z => (((parabolicCylinder R).indicator (fun z => a z i j - a 0 i j) z : ℝ) : ℂ) +
          ((a 0 i j : ℝ) : ℂ) := by
      funext z
      by_cases hz : z ∈ parabolicCylinder (V := E3) R
      · rw [Set.piecewise_eq_of_mem _ _ _ hz, Set.indicator_of_mem hz]
        push_cast
        ring
      · rw [Set.piecewise_eq_of_notMem _ _ _ hz, Set.indicator_of_notMem hz]
        simp
    rw [he]
    exact (indicator_real_coefficient_meas hΩ _ ((hcont i j).sub continuousOn_const)).add
      aestronglyMeasurable_const
  refine ⟨{
    frame := stdFrame
    principal := (parabolicCylinder R).piecewise a (fun _ => a 0)
    first := fun _ _ => 0
    zeroth := fun _ => 0
    frozen := a 0
    ell := ell, upper := upper, oscillation := osc, firstBound := 0, zeroBound := 0
    radius := R
    frozen_pos := hpos 0 h0
    ell_pos := hell, upper_nonneg := hupper, oscillation_nonneg := hosc0
    firstBound_nonneg := le_rfl, zeroBound_nonneg := le_rfl
    radius_pos := hR, radius_le_one := hR1
    frozen_lower := hlow 0 h0
    principal_meas := hmeas
    first_meas := fun i k l => by
      simp only [Matrix.zero_apply, Complex.ofReal_zero]
      exact aestronglyMeasurable_const
    zeroth_meas := fun k l => by
      simp only [Matrix.zero_apply, Complex.ofReal_zero]
      exact aestronglyMeasurable_const
    principal_symmetric := fun z hz => by
      rw [Set.piecewise_eq_of_mem _ _ _ hz]
      exact (hpos z hz).isHermitian
    principal_lower := fun z hz => by
      rw [Set.piecewise_eq_of_mem _ _ _ hz]
      exact hlow z hz
    principal_upper := fun z hz => by
      rw [Set.piecewise_eq_of_mem _ _ _ hz]
      exact hup z hz
    principal_oscillation := fun z hz i j => by
      rw [Set.piecewise_eq_of_mem _ _ _ hz]
      exact hosc z hz i j
    small_oscillation := hsmall
    first_bound := fun z _ i k l => by simp
    zeroth_bound := fun z _ k l => by simp }, rfl, rfl, rfl, rfl, rfl, rfl, ?_, ?_, ?_⟩
  · intro z hz
    change (parabolicCylinder R).piecewise a (fun _ => a 0) z = a z
    exact Set.piecewise_eq_of_mem _ _ _ hz
  · intro z i
    rfl
  · intro z
    rfl

/-- **The interior estimate for one scalar equation with a source.** -/
theorem scalar_interior_Wsix (a : ST3 → M3) {R ell upper osc s : ℝ} (hR : 0 < R)
    (hR1 : R ≤ 1) (hs : R < s) (hell : 0 < ell) (hupper : 0 ≤ upper) (hosc0 : 0 ≤ osc)
    (hcont : ∀ i j, ContinuousOn (fun z => a z i j) (parabolicCylinder R))
    (hpos : ∀ z ∈ parabolicCylinder R, (a z).PosDef)
    (hlow : ∀ z ∈ parabolicCylinder R, HeatEllipticLower stdFrame (a z) ell)
    (hup : ∀ z ∈ parabolicCylinder R, HeatEllipticUpper stdFrame (a z) upper)
    (hosc : ∀ z ∈ parabolicCylinder R, ∀ i j, |a z i j - a 0 i j| ≤ osc)
    (hsmall : heatEllipticConstant ell * osc ≤ 1/2)
    (w q : ST3 → ℂ) (hw : ContDiffOn ℝ ∞ w (parabolicCylinder s))
    (hq : MemLp ((parabolicCylinder R).indicator q) 6 volume)
    (hpde : ∀ z ∈ parabolicCylinder R,
      dv tdir w z - ∑ i, ∑ j, (a z i j : ℂ) * dv (sdir i) (dv (sdir j) w) z = q z)
    {r : ℝ} (hr : 0 ≤ r) (hrR : r < R) :
    (R-r)^2*(nT w (parabolicCylinder r) + nH w (parabolicCylinder r)) +
        (R-r)*nG w (parabolicCylinder r) + nV w (parabolicCylinder r) ≤
      scalarBoundConstant ell upper *
        (nV w (parabolicCylinder R) + (R-r)^2 * nV q (parabolicCylinder R)) := by
  obtain ⟨S, hfr, rfl, rfl, rfl, hfb, hzb, hprin, hfirst, hzeroth⟩ :=
    exists_scalarCoefficients a hR hR1 hell hupper hosc0 hcont hpos hlow hup hosc hsmall
  have hpde' : ∀ (k : Fin 3) z, z ∈ parabolicCylinder S.radius →
      rawHeatSystemOperator S.frame S.principal S.first S.zeroth (fun _ => w) k z =
        (fun _ : Fin 3 => q) k z := by
    intro k z hz
    simp only [rawHeatSystemOperator, hfr, hprin z hz, hfirst, hzeroth, Matrix.zero_apply,
      Complex.ofReal_zero, zero_mul, Finset.sum_const_zero, add_zero, sub_zero]
    exact hpde z hz
  have h := local_vector_interior_Wsix S (fun _ => w) (fun _ => q) hs (fun _ => hw)
    (fun _ => hq) hpde' hr hrR
  have e3 : ∀ c : ℝ, ∑ _k : Fin 3, c = 3*c := by
    intro c
    simp only [Finset.sum_const, Finset.card_univ, Fintype.card_fin, nsmul_eq_mul]
    push_cast
    ring
  have hT : ∀ Ω : Set ST3, rawSystemT (fun _ : Fin 3 => w) Ω = 3 * nT w Ω := fun Ω => e3 _
  have hH : ∀ Ω : Set ST3, rawSystemH S.frame (fun _ : Fin 3 => w) Ω = 3 * nH w Ω := by
    intro Ω
    rw [hfr]
    exact e3 _
  have hG : ∀ Ω : Set ST3, rawSystemG S.frame (fun _ : Fin 3 => w) Ω = 3 * nG w Ω := by
    intro Ω
    rw [hfr]
    exact e3 _
  have hV : ∀ (f : ST3 → ℂ) (Ω : Set ST3),
      heatSystemValueNorm (fun _ : Fin 3 => f) Ω = 3 * nV f Ω := fun f Ω => e3 _
  rw [hT, hH, hG, hV, hV, hV, boundConstant_eq_scalar S hfb hzb] at h
  have hK := (scalarBoundConstant_pos hell hupper).le
  nlinarith [h]

end BryantVerification.ParabolicJets
