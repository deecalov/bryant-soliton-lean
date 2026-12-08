import BryantSymmetry.StaticSmoothCompactness
import BryantSymmetry.HeatEntryEllipticity
import BryantSymmetry.LocalCoefficientExtension

/-! Smooth positive scalar principal coefficients near the origin automatically give
the coefficient structure required by the static estimates on one sufficiently small ball. -/
noncomputable section
set_option autoImplicit false
set_option backward.isDefEq.respectTransparency false
open MeasureTheory Set Filter
open DifferentialGeometry.Analysis
open DifferentialGeometry.Analysis.Sobolev.NirenbergEuclidean
open scoped Topology ContDiff

namespace BryantVerification.ParabolicLp
open BryantVerification.VectorTransport
local notation "E3" => EuclideanSpace ℝ (Fin 3)
local notation "ST3" => WithLp 2 (ℝ × E3)
local notation "M3" => Matrix (Fin 3) (Fin 3) ℝ
set_option maxHeartbeats 1600000

theorem heatPrincipalLinear_standard (A : M3) (x : E3) :
    heatPrincipalLinear (EuclideanSpace.basisFun (Fin 3) ℝ) A x = DeGiorgi.matMulE A x := by
  ext k
  simp [heatPrincipalLinear, Matrix.toLin_apply, EuclideanSpace.basisFun_apply,
    EuclideanSpace.basisFun_repr, DeGiorgi.matMulE_apply, Matrix.mulVec, dotProduct,
    Pi.single_apply]

/-- **Local smooth coefficients construct the quantitative static coefficient data.**
The structure and its radius are outputs, independent of any solution sequence. -/
theorem exists_static_coefficients {U : Set E3} (hU : IsOpen U) (h0 : (0 : E3) ∈ U)
    (a : E3 → M3) (B : Fin 3 → Fin 3 → Fin 3 → E3 → ℝ)
    (C : Fin 3 → Fin 3 → E3 → ℝ)
    (ha : ∀ i j, ContDiffOn ℝ ∞ (fun x => a x i j) U)
    (hpos : ∀ x ∈ U, (a x).PosDef)
    (hB : ∀ k l i, ContinuousOn (B k l i) U) (hC : ∀ k l, ContinuousOn (C k l) U) :
    ∃ (s : ℝ) (S : HeatSystemCoefficients), 0 < s ∧ Metric.closedBall (0 : E3) s ⊆ U ∧
      S.radius < s ∧ S.frame = EuclideanSpace.basisFun (Fin 3) ℝ ∧
      (∀ z ∈ parabolicCylinder S.radius, S.principal z = a (heatSndMap z)) ∧
      (∀ z ∈ parabolicCylinder S.radius, ∀ i k l, S.first z i k l = B k l i (heatSndMap z)) ∧
      ∀ z ∈ parabolicCylinder S.radius, ∀ k l, S.zeroth z k l = C k l (heatSndMap z) := by
  classical
  let b := EuclideanSpace.basisFun (Fin 3) ℝ
  obtain ⟨r, hr, hball⟩ := Metric.isOpen_iff.mp hU 0 h0
  let s := r/2
  have hs : 0 < s := by dsimp [s]; positivity
  have hKU : Metric.closedBall (0 : E3) s ⊆ U :=
    (Metric.closedBall_subset_ball (by dsimp [s]; linarith)).trans hball
  obtain ⟨D, hDa, -, -⟩ := exists_smoothEllipticBilinearForm_extension hU
    (isCompact_closedBall (0 : E3) s) hKU a ha hpos
  have hac : ContinuousOn (fun x (i j : Fin 3) => a x i j) U :=
    continuousOn_pi.mpr fun i => continuousOn_pi.mpr fun j =>
    (ha i j).continuousOn
  have hBc : ContinuousOn (fun x i k l => B k l i x) U :=
    continuousOn_pi.mpr fun i => continuousOn_pi.mpr fun k => continuousOn_pi.mpr fun l => hB k l i
  have hCc : ContinuousOn (fun x k l => C k l x) U :=
    continuousOn_pi.mpr fun k => continuousOn_pi.mpr fun l => hC k l
  obtain ⟨A₀, hA₀⟩ := (isCompact_closedBall (0 : E3) s).exists_bound_of_continuousOn (hac.mono hKU)
  obtain ⟨B₀, hB₀⟩ := (isCompact_closedBall (0 : E3) s).exists_bound_of_continuousOn (hBc.mono hKU)
  obtain ⟨C₀, hC₀⟩ := (isCompact_closedBall (0 : E3) s).exists_bound_of_continuousOn (hCc.mono hKU)
  let Amax := max A₀ 0
  let Bmax := max B₀ 0
  let Cmax := max C₀ 0
  have hAb : ∀ x ∈ Metric.closedBall (0 : E3) s, ∀ i j, |a x i j| ≤ Amax := by
    intro x hx i j
    exact (norm_le_pi_norm (a x i) j).trans
      ((norm_le_pi_norm (a x) i).trans ((hA₀ x hx).trans (le_max_left _ _)))
  have hBb : ∀ x ∈ Metric.closedBall (0 : E3) s, ∀ i k l, |B k l i x| ≤ Bmax := by
    intro x hx i k l
    exact (norm_le_pi_norm (fun l => B k l i x) l).trans
      ((norm_le_pi_norm (fun k l => B k l i x) k).trans
        ((norm_le_pi_norm (fun i k l => B k l i x) i).trans ((hB₀ x hx).trans (le_max_left _ _))))
  have hCb : ∀ x ∈ Metric.closedBall (0 : E3) s, ∀ k l, |C k l x| ≤ Cmax := by
    intro x hx k l
    exact (norm_le_pi_norm (fun l => C k l x) l).trans
      ((norm_le_pi_norm (fun k l => C k l x) k).trans ((hC₀ x hx).trans (le_max_left _ _)))
  have hlo : ∀ x ∈ Metric.closedBall (0 : E3) s, HeatEllipticLower b (a x) D.lam := by
    intro x hx v
    rw [heatPrincipalLinear_standard, ← hDa x hx]
    exact D.coercive x (mem_univ x) v
  let ε := 1 / (2 * heatEllipticConstant D.lam)
  have hheat : 0 < heatEllipticConstant D.lam := heatEllipticConstant_pos b D.ellipticity_pos
  have hε : 0 < ε := by dsimp [ε]; positivity
  have hsmall : heatEllipticConstant D.lam * ε ≤ 1/2 := by
    dsimp [ε]
    field_simp
    nlinarith
  obtain ⟨δ, hδ, hosc⟩ := Metric.continuousAt_iff.mp (hac.continuousAt (hU.mem_nhds h0)) ε hε
  let ρ := min 1 (min (s/2) (δ/2))
  have hρ : 0 < ρ := lt_min zero_lt_one (lt_min (by positivity) (by positivity))
  have hρ1 : ρ ≤ 1 := min_le_left _ _
  have hρs : ρ < s := (min_le_right _ _).trans (min_le_left _ _) |>.trans_lt (by linarith)
  have hρδ : ρ < δ := (min_le_right _ _).trans (min_le_right _ _) |>.trans_lt (by linarith)
  have hxK : ∀ z ∈ parabolicCylinder ρ, heatSndMap z ∈ Metric.closedBall (0 : E3) s :=
    fun z hz => mem_closedBall_zero_iff.mpr (hz.2.trans hρs).le
  let ap : ST3 → M3 := fun z => if z ∈ parabolicCylinder ρ then a (heatSndMap z) else 0
  let bp : ST3 → Fin 3 → M3 := fun z =>
    if z ∈ parabolicCylinder ρ then fun i k l => B k l i (heatSndMap z) else 0
  let cp : ST3 → M3 := fun z =>
    if z ∈ parabolicCylinder ρ then fun k l => C k l (heatSndMap z) else 0
  have hEqA : ∀ z ∈ parabolicCylinder ρ, ap z = a (heatSndMap z) := fun z hz => if_pos hz
  have hEqB : ∀ z ∈ parabolicCylinder ρ, bp z = fun i k l => B k l i (heatSndMap z) :=
    fun z hz => if_pos hz
  have hEqC : ∀ z ∈ parabolicCylinder ρ, cp z = fun k l => C k l (heatSndMap z) :=
    fun z hz => if_pos hz
  have hmaps : MapsTo (heatSndMap (V := E3)) (parabolicCylinder ρ) U :=
    fun z hz => hKU (hxK z hz)
  have hmeas (f : ST3 → ℝ) (hf : ContinuousOn f (parabolicCylinder ρ)) :=
    local_real_coefficient_meas (parabolicCylinder_open ρ).measurableSet f hf
  let S : HeatSystemCoefficients := {
    frame := b, principal := ap, first := bp, zeroth := cp, frozen := a 0,
    ell := D.lam, upper := 9*Amax, oscillation := ε,
    firstBound := Bmax, zeroBound := Cmax, radius := ρ,
    frozen_pos := hpos 0 h0, ell_pos := D.ellipticity_pos,
    upper_nonneg := mul_nonneg (by norm_num) (le_max_right _ _),
    oscillation_nonneg := hε.le, firstBound_nonneg := le_max_right _ _,
    zeroBound_nonneg := le_max_right _ _, radius_pos := hρ, radius_le_one := hρ1,
    frozen_lower := hlo 0 (Metric.mem_closedBall_self hs.le),
    principal_meas := by
      intro i j
      convert hmeas _ (((ha i j).continuousOn).comp (heatSndMap (V := E3)).continuous.continuousOn hmaps) using 1
      ext z; by_cases hz : z ∈ parabolicCylinder ρ <;> simp [ap, hz],
    first_meas := by
      intro i k l
      convert hmeas _ ((hB k l i).comp (heatSndMap (V := E3)).continuous.continuousOn hmaps) using 1
      ext z; by_cases hz : z ∈ parabolicCylinder ρ <;> simp [bp, hz],
    zeroth_meas := by
      intro k l
      convert hmeas _ ((hC k l).comp (heatSndMap (V := E3)).continuous.continuousOn hmaps) using 1
      ext z; by_cases hz : z ∈ parabolicCylinder ρ <;> simp [cp, hz],
    principal_symmetric := fun z hz => by rw [hEqA z hz]; exact (hpos _ (hmaps hz)).isHermitian,
    principal_lower := fun z hz => by rw [hEqA z hz]; exact hlo _ (hxK z hz),
    principal_upper := fun z hz => by
      rw [hEqA z hz]
      exact heat_entry_upper b _ (le_max_right _ _) (hAb _ (hxK z hz)),
    principal_oscillation := by
      intro z hz i j
      rw [hEqA z hz]
      have ho := hosc (by simpa only [dist_zero_right] using hz.2.trans hρδ)
      rw [dist_eq_norm] at ho
      exact ((norm_le_pi_norm ((a (heatSndMap z) - a 0) i) j).trans
        (norm_le_pi_norm (a (heatSndMap z) - a 0) i)).trans ho.le,
    small_oscillation := hsmall,
    first_bound := fun z hz i k l => by rw [hEqB z hz]; exact hBb _ (hxK z hz) i k l,
    zeroth_bound := fun z hz k l => by rw [hEqC z hz]; exact hCb _ (hxK z hz) k l }
  exact ⟨s, S, hs, hKU, hρs, rfl, hEqA,
    fun z hz _ _ _ => congrFun (congrFun (congrFun (hEqB z hz) _) _) _,
    fun z hz _ _ => congrFun (congrFun (hEqC z hz) _) _⟩

end BryantVerification.ParabolicLp
