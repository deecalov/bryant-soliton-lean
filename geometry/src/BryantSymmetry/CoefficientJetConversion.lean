import BryantSymmetry.WeakHeatIdentity
import BryantSymmetry.GeometricCoefficientSmoothness

/-! Spatial derivatives in shifted space-time coordinates, and uniform convergence under
continuous maps.

For a function `F` of time and space, the derivative of `F ∘ crd` in a spatial direction
of space-time is the spatial partial derivative of `F` at fixed time, to first and to
second order. A uniformly convergent sequence with continuous limit on a compact set stays
uniformly convergent after composition with any continuous map, and is eventually
uniformly bounded. -/
noncomputable section
set_option autoImplicit false
open Set Filter MeasureTheory
open scoped ContDiff Topology
namespace BryantVerification.ParabolicLp
open BryantVerification.UpstreamAdapter BryantVerification.CGHCoordinates
open BryantVerification.VectorTransport
set_option maxHeartbeats 1600000
local notation "E3" => EuclideanSpace ℝ (Fin 3)
local notation "ST" => WithLp 2 (ℝ × E3)

section Conversion
variable {X : Type*} [NormedAddCommGroup X] [NormedSpace ℝ X]

/-- First order: the spatial derivative in space-time is the partial derivative in space. -/
theorem fderiv_comp_shifted_space (b : OrthonormalBasis (Fin 3) ℝ E3) (τ : ℝ) (y₀ : Model 3)
    (F : ℝ × Model 3 → X) (z : ST)
    (hF : DifferentiableAt ℝ F (shiftedRealCoordinates b τ y₀ z)) (i : Fin 3) :
    fderiv ℝ (F ∘ shiftedRealCoordinates b τ y₀) z (heatSpaceDirection (b i)) =
      fderiv ℝ (fun y => F ((shiftedRealCoordinates b τ y₀ z).1, y))
        (shiftedRealCoordinates b τ y₀ z).2 (localModelBasis i) := by
  have h1 : HasFDerivAt (F ∘ shiftedRealCoordinates b τ y₀)
      ((fderiv ℝ F (shiftedRealCoordinates b τ y₀ z)).comp
        (realSpaceTimeCoordinates b).toContinuousLinearMap) z :=
    hF.hasFDerivAt.comp z (shiftedRealCoordinates_hasFDerivAt b τ y₀ z)
  have h2 : HasFDerivAt (fun y => F ((shiftedRealCoordinates b τ y₀ z).1, y))
      ((fderiv ℝ F (shiftedRealCoordinates b τ y₀ z)).comp
        (ContinuousLinearMap.inr ℝ ℝ (Model 3))) (shiftedRealCoordinates b τ y₀ z).2 :=
    hF.hasFDerivAt.comp (shiftedRealCoordinates b τ y₀ z).2
      (hasFDerivAt_prodMk_right (shiftedRealCoordinates b τ y₀ z).1
        (shiftedRealCoordinates b τ y₀ z).2)
  rw [h1.fderiv, h2.fderiv]
  simp [realSpaceTimeCoordinates_space]

/-- Second order: two spatial derivatives in space-time are the second partial derivatives
in space. -/
theorem fderiv_fderiv_comp_shifted_space (b : OrthonormalBasis (Fin 3) ℝ E3) (τ : ℝ)
    (y₀ : Model 3) (F : ℝ × Model 3 → X) (z : ST)
    (hF : ContDiffAt ℝ ∞ F (shiftedRealCoordinates b τ y₀ z)) (i j : Fin 3) :
    fderiv ℝ (fun w => fderiv ℝ (F ∘ shiftedRealCoordinates b τ y₀) w (heatSpaceDirection (b i)))
        z (heatSpaceDirection (b j)) =
      fderiv ℝ (fun y => fderiv ℝ (fun y' => F ((shiftedRealCoordinates b τ y₀ z).1, y')) y
        (localModelBasis i)) (shiftedRealCoordinates b τ y₀ z).2 (localModelBasis j) := by
  let G : ℝ × Model 3 → X := fun p => fderiv ℝ (fun y => F (p.1, y)) p.2 (localModelBasis i)
  have hcrd : Continuous (shiftedRealCoordinates b τ y₀) :=
    continuous_iff_continuousAt.mpr fun w =>
      (shiftedRealCoordinates_hasFDerivAt b τ y₀ w).continuousAt
  have hG : ContDiffAt ℝ ∞ G (shiftedRealCoordinates b τ y₀ z) := by
    have h := joint_fderiv_snd_smooth (fun t y => F (t, y)) (shiftedRealCoordinates b τ y₀ z).1
      (shiftedRealCoordinates b τ y₀ z).2 hF
    exact h.clm_apply contDiffAt_const
  have hev : ∀ᶠ w in 𝓝 z, DifferentiableAt ℝ F (shiftedRealCoordinates b τ y₀ w) := by
    have h1 := (hF.of_le (by norm_num : (1 : WithTop ℕ∞) ≤ ∞)).eventually (by norm_num)
    filter_upwards [hcrd.continuousAt.preimage_mem_nhds h1] with w hw
    exact (show ContDiffAt ℝ 1 F (shiftedRealCoordinates b τ y₀ w) from hw).differentiableAt
      one_ne_zero
  have heq : (fun w => fderiv ℝ (F ∘ shiftedRealCoordinates b τ y₀) w (heatSpaceDirection (b i)))
      =ᶠ[𝓝 z] G ∘ shiftedRealCoordinates b τ y₀ := by
    filter_upwards [hev] with w hw
    exact fderiv_comp_shifted_space b τ y₀ F w hw i
  rw [heq.fderiv_eq]
  exact fderiv_comp_shifted_space b τ y₀ G z (hG.differentiableAt (by simp)) j

end Conversion

section Uniform
variable {α : Type*} [TopologicalSpace α]
  {V : Type*} [NormedAddCommGroup V] [NormedSpace ℝ V] [FiniteDimensional ℝ V]
  {W : Type*} [PseudoMetricSpace W]

/-- Composition with a continuous map preserves uniform convergence on a compact set, when
the limit is continuous there. -/
theorem tendstoUniformlyOn_comp_continuous {K : Set α} (hK : IsCompact K) {Ψ : V → W}
    (hΨ : Continuous Ψ) {D : ℕ → α → V} {D₀ : α → V} (hD₀ : ContinuousOn D₀ K)
    (hD : TendstoUniformlyOn D D₀ atTop K) :
    TendstoUniformlyOn (fun n z => Ψ (D n z)) (fun z => Ψ (D₀ z)) atTop K := by
  have hS : IsCompact (Metric.cthickening 1 (D₀ '' K)) := (hK.image_of_continuousOn hD₀).cthickening
  have hU := hS.uniformContinuousOn_of_continuous hΨ.continuousOn
  rw [Metric.tendstoUniformlyOn_iff]
  intro ε hε
  obtain ⟨δ, hδ, hδΨ⟩ := Metric.uniformContinuousOn_iff.mp hU ε hε
  filter_upwards [Metric.tendstoUniformlyOn_iff.mp hD (min δ 1) (lt_min hδ one_pos)] with n hn
  intro z hz
  have hd := hn z hz
  have hz₀ : D₀ z ∈ Metric.cthickening 1 (D₀ '' K) :=
    Metric.self_subset_cthickening _ (mem_image_of_mem D₀ hz)
  have hzn : D n z ∈ Metric.cthickening 1 (D₀ '' K) :=
    Metric.mem_cthickening_of_dist_le (D n z) (D₀ z) 1 _ (mem_image_of_mem D₀ hz)
      (by rw [dist_comm]; exact (lt_of_lt_of_le hd (min_le_right _ _)).le)
  exact hδΨ (D₀ z) hz₀ (D n z) hzn (lt_of_lt_of_le hd (min_le_left _ _))

/-- A uniformly convergent sequence with continuous limit on a compact set is eventually
uniformly bounded there. -/
theorem tendstoUniformlyOn_eventually_bounded {K : Set α} (hK : IsCompact K)
    {E : Type*} [SeminormedAddCommGroup E] {D : ℕ → α → E} {D₀ : α → E}
    (hD₀ : ContinuousOn D₀ K) (hD : TendstoUniformlyOn D D₀ atTop K) :
    ∃ M : ℝ, ∀ᶠ n in atTop, ∀ z ∈ K, ‖D n z‖ ≤ M := by
  obtain ⟨M, hM⟩ := hK.exists_bound_of_continuousOn hD₀
  refine ⟨M + 1, ?_⟩
  filter_upwards [Metric.tendstoUniformlyOn_iff.mp hD 1 one_pos] with n hn
  intro z hz
  have h1 := hn z hz
  rw [dist_eq_norm] at h1
  calc ‖D n z‖ = ‖D₀ z - (D₀ z - D n z)‖ := by rw [sub_sub_cancel]
    _ ≤ ‖D₀ z‖ + ‖D₀ z - D n z‖ := norm_sub_le _ _
    _ ≤ M + 1 := add_le_add (hM z hz) h1.le

end Uniform

end BryantVerification.ParabolicLp
