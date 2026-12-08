import BryantVerification.RadialFlowLinearization
import Mathlib.Topology.ContinuousMap.Compact

/-! # Pointwise linear operators on the Banach space of continuous paths -/

namespace BryantVerification

open Set Filter Metric
open scoped Topology ContDiff

set_option backward.isDefEq.respectTransparency false

universe u v
variable {X : Type v} [TopologicalSpace X] [CompactSpace X]
  {E F : Type u} [NormedAddCommGroup E] [NormedSpace ℝ E]
  [NormedAddCommGroup F] [NormedSpace ℝ F]

noncomputable def pathPointwiseLinear (A : C(X, E →L[ℝ] F)) : C(X, E) →ₗ[ℝ] C(X, F) :=
    { toFun := fun h => ⟨fun x => A x (h x), A.continuous.clm_apply h.continuous⟩
      map_add' := by intro h k; ext x; exact map_add (A x) _ _
      map_smul' := by intro a h; ext x; exact map_smul (A x) _ _ }

theorem pathPointwiseLinear_norm_le (A : C(X, E →L[ℝ] F)) (h : C(X, E)) :
    ‖pathPointwiseLinear A h‖ ≤ ‖A‖ * ‖h‖ := by
  apply (ContinuousMap.norm_le (pathPointwiseLinear A h)
    (mul_nonneg (norm_nonneg A) (norm_nonneg h))).mpr
  intro x
  exact ((A x).le_opNorm (h x)).trans
    (mul_le_mul (A.norm_coe_le_norm x) (h.norm_coe_le_norm x)
      (norm_nonneg _) (norm_nonneg _))

noncomputable def pathPointwiseApply (A : C(X, E →L[ℝ] F)) : C(X, E) →L[ℝ] C(X, F) :=
  (pathPointwiseLinear A).mkContinuous ‖A‖ (pathPointwiseLinear_norm_le A)

theorem pathPointwiseApply_apply (A : C(X, E →L[ℝ] F)) (h : C(X, E)) (x : X) :
    pathPointwiseApply A h x = A x (h x) := rfl

theorem pathPointwiseApply_add (A B : C(X, E →L[ℝ] F)) :
    pathPointwiseApply (A + B) = pathPointwiseApply A + pathPointwiseApply B := by
  apply ContinuousLinearMap.ext
  intro h
  apply ContinuousMap.ext
  intro x
  rfl

theorem pathPointwiseApply_smul (a : ℝ) (A : C(X, E →L[ℝ] F)) :
    pathPointwiseApply (a • A) = a • pathPointwiseApply A := by
  apply ContinuousLinearMap.ext
  intro h
  apply ContinuousMap.ext
  intro x
  rfl

theorem pathPointwiseApply_norm_le (A : C(X, E →L[ℝ] F)) :
    ‖pathPointwiseApply A‖ ≤ ‖A‖ :=
  (pathPointwiseApply A).opNorm_le_bound (norm_nonneg A) (pathPointwiseLinear_norm_le A)

noncomputable def pathPointwiseOperatorLinear :
    C(X, E →L[ℝ] F) →ₗ[ℝ] (C(X, E) →L[ℝ] C(X, F)) where
  toFun := pathPointwiseApply
  map_add' := pathPointwiseApply_add
  map_smul' := pathPointwiseApply_smul

noncomputable def pathPointwiseOperator :
    C(X, E →L[ℝ] F) →L[ℝ] (C(X, E) →L[ℝ] C(X, F)) := by
  let L : C(X, E →L[ℝ] F) →ₗ[ℝ] (C(X, E) →L[ℝ] C(X, F)) :=
    pathPointwiseOperatorLinear
  refine LinearMap.mkContinuous (𝕜 := ℝ) (𝕜₂ := ℝ)
    (E := C(X, E →L[ℝ] F)) (F := C(X, E) →L[ℝ] C(X, F)) L 1 ?_
  intro A
  change ‖pathPointwiseApply A‖ ≤ 1 * ‖A‖
  simpa only [one_mul] using pathPointwiseApply_norm_le A

noncomputable def pathComposition (V : E → F) (hV : Continuous V) : C(X, E) → C(X, F) :=
  ContinuousMap.comp ⟨V, hV⟩

omit [CompactSpace X] [NormedSpace ℝ E] [NormedSpace ℝ F] in
theorem pathComposition_apply (V : E → F) (hV : Continuous V) (f : C(X, E)) (x : X) :
    pathComposition V hV f x = V (f x) := rfl

theorem pathComposition_hasFDerivAt {V : E → F} (hV : ContDiff ℝ 1 V) (f : C(X, E)) :
    HasFDerivAt (pathComposition V hV.continuous)
      (pathPointwiseApply ⟨fun x => fderiv ℝ V (f x),
        (hV.continuous_fderiv (by simp)).comp f.continuous⟩) f := by
  rw [hasFDerivAt_iff_isLittleO_nhds_zero, Asymptotics.isLittleO_iff]
  intro ε hε
  have ht := eventually_uniform_linearization_on_compact hV
    (isCompact_range f.continuous) hε
  obtain ⟨r, hr, hbound⟩ := Metric.mem_nhds_iff.mp ht
  filter_upwards [ball_mem_nhds (0 : C(X, E)) hr] with h hh
  apply (ContinuousMap.norm_le _ (mul_nonneg hε.le (norm_nonneg _))).mpr
  intro x
  have hn : ‖h‖ < r := by simpa only [mem_ball, dist_zero_right] using hh
  have hmem : h x ∈ ball (0 : E) r := by
    rw [mem_ball, dist_zero_right]
    exact (h.norm_coe_le_norm x).trans_lt hn
  exact (hbound hmem (f x) (mem_range_self x)).trans
    (mul_le_mul_of_nonneg_left (h.norm_coe_le_norm x) hε.le)

theorem pathComposition_contDiff_nat (n : ℕ) {V : E → F} (hV : ContDiff ℝ n V) :
    ContDiff ℝ n (pathComposition (X := X) V hV.continuous) := by
  induction n generalizing F with
  | zero =>
      simp only [Nat.cast_zero] at *
      rw [contDiff_zero]
      exact ContinuousMap.continuous_postcomp ⟨V, hV.continuous⟩
  | succ n ih =>
      simp only [Nat.cast_add, Nat.cast_one] at hV ⊢
      have h1 : ContDiff ℝ 1 V := hV.of_le (by norm_cast; omega)
      have hDV : ContDiff ℝ n (fderiv ℝ V) := hV.fderiv_right (by simp)
      rw [contDiff_succ_iff_hasFDerivAt]
      refine ⟨fun f => pathPointwiseOperator
        (pathComposition (fderiv ℝ V) hDV.continuous f), ?_, ?_⟩
      · exact pathPointwiseOperator.contDiff.comp (ih hDV)
      · intro f
        exact pathComposition_hasFDerivAt h1 f

theorem pathComposition_contDiff {V : E → F} (hV : ContDiff ℝ ∞ V) :
    ContDiff ℝ ∞ (pathComposition (X := X) V hV.continuous) := by
  rw [contDiff_infty]
  intro n
  have hn : ContDiff ℝ (n : ℕ) V := hV.of_le (by exact_mod_cast le_top)
  exact pathComposition_contDiff_nat n hn

end BryantVerification
