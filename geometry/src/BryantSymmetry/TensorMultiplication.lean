import BryantSymmetry.TensorResolventBootstrap
import DifferentialGeometry.Analysis.Spectral.Tensor.CovGrad.Product.Scalar
import DifferentialGeometry.Analysis.Integration.L2.SmoothSections.ScalarMultiplication
import DifferentialGeometry.Analysis.Integration.L2.Hilbert.Operators
import DifferentialGeometry.Analysis.Spectral.Tensor.SobolevScale.Parametric.Application
import DifferentialGeometry.Analysis.Spectral.Tensor.SobolevScale.Embedding.SmoothCompactSupportDense
import DifferentialGeometry.Analysis.Spectral.Tensor.SobolevScale.Embedding.SmoothCoreL2
import DifferentialGeometry.Geometry.Connection.Realization.SmoothSections

/-!
# Multiplication of two-tensors by a smooth function

On a compact boundaryless Riemannian manifold, for a smooth function `ζ`:

* `mulCc g ζ` (on smooth compactly supported two-tensors) and its extension `mulL2 g ζ` to the
  `L²` completion (`mulL2_toL2`);
* `inner_toL2_scalarSmul`: `⟨ζ S, S'⟩ = ∫ ζ ⟨S, S'⟩` for smooth tensors;
* **`inner_mulL2_le`**: if `ζ ≤ C` pointwise then `⟨ζ u, u⟩ ≤ C ‖u‖²` for every `u ∈ L²`;
* `scalarEndField g ζ`: the endomorphism field `ζ · Id` of two-tensors, a smooth `(2,2)`-field
  (library `contMDiff_clm_section_of_pointwise`), with `operatorFieldApply` equal to multiplication
  by `ζ`;
* **`hsSummable_mulL2`**: multiplication by `ζ` preserves every integer level of the spectral
  Sobolev scale (library `appHs` and the density of smooth tensors in each level).
-/

noncomputable section
open Bundle Manifold MeasureTheory Set Filter
open scoped Manifold Topology ContDiff ENNReal BigOperators RealInnerProductSpace InnerProductSpace
namespace BryantVerification.TensorSchrodinger
open DifferentialGeometry DifferentialGeometry.Analysis.Spectral
open DifferentialGeometry.Analysis.Parabolic.TensorHeatEquation
open DifferentialGeometry.Analysis.Parabolic.TensorSpectral
open DifferentialGeometry.Integral.Measure DifferentialGeometry.Integral.L2
open DifferentialGeometry.Tensor0SBundle DifferentialGeometry.Geometry.Connection.Realization

variable {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]
  [FiniteDimensional ℝ E] [NeZero (Module.finrank ℝ E)]
variable {H : Type*} [TopologicalSpace H] {I : ModelWithCorners ℝ E H}
variable {M : Type*} [TopologicalSpace M] [ChartedSpace H M] [IsManifold I ∞ M]
  [CompactSpace M] [I.Boundaryless] [BoundarylessManifold I M] [T2Space M] [SigmaCompactSpace M]

private local instance : MeasurableSpace M := borel M
private local instance : BorelSpace M := ⟨rfl⟩

omit [FiniteDimensional ℝ E] [NeZero (Module.finrank ℝ E)] [IsManifold I ∞ M] [I.Boundaryless]
  [BoundarylessManifold I M] [T2Space M] [SigmaCompactSpace M] in
/-- A uniform bound of a smooth function on a compact manifold. -/
theorem exists_abs_le (ζ : C^∞⟮I, M; ℝ⟯) : ∃ C : ℝ, 0 ≤ C ∧ ∀ x, |ζ x| ≤ C := by
  obtain ⟨C, hC⟩ := isCompact_univ.exists_bound_of_continuousOn ζ.contMDiff.continuous.continuousOn
  refine ⟨max C 0, le_max_right _ _, fun x => ?_⟩
  have h := hC x (mem_univ x)
  rw [Real.norm_eq_abs] at h
  exact h.trans (le_max_left _ _)

/-- Multiplication by `ζ` on smooth compactly supported two-tensors. -/
def mulCc (g : SmoothRiemannianMetric I M) (ζ : C^∞⟮I, M; ℝ⟯) :
    SmoothCcTensor g 0 2 →L[ℝ] SmoothCcTensor g 0 2 :=
  LinearMap.mkContinuous
    { toFun := scalarSmul (I := I) (M := M) g 0 2 ζ
      map_add' := by
        intro S T
        apply SmoothCcTensor.ext
        apply ContMDiffSection.ext
        intro x
        change (ζ : M → ℝ) x • (S.toSection x + T.toSection x) =
          (ζ : M → ℝ) x • S.toSection x + (ζ : M → ℝ) x • T.toSection x
        exact smul_add _ _ _
      map_smul' := by
        intro c S
        apply SmoothCcTensor.ext
        apply ContMDiffSection.ext
        intro x
        change (ζ : M → ℝ) x • (c • S.toSection x) = c • ((ζ : M → ℝ) x • S.toSection x)
        rw [smul_smul, smul_smul, mul_comm] }
    (Classical.choose (exists_abs_le ζ))
    (fun S => norm_scalarSmul_le g 0 2 ζ (Classical.choose_spec (exists_abs_le ζ)).1
      (Classical.choose_spec (exists_abs_le ζ)).2 S)

omit [NeZero (Module.finrank ℝ E)] [I.Boundaryless] [BoundarylessManifold I M] in
theorem mulCc_apply (g : SmoothRiemannianMetric I M) (ζ : C^∞⟮I, M; ℝ⟯)
    (S : SmoothCcTensor g 0 2) : mulCc g ζ S = scalarSmul (I := I) (M := M) g 0 2 ζ S := rfl

/-- Multiplication by `ζ` on the `L²` completion. -/
def mulL2 (g : SmoothRiemannianMetric I M) (ζ : C^∞⟮I, M; ℝ⟯) :
    TensorL2 0 2 g →L[ℝ] TensorL2 0 2 g :=
  SmoothCcTensor.mapL2 (mulCc g ζ)

omit [NeZero (Module.finrank ℝ E)] [I.Boundaryless] [BoundarylessManifold I M] in
theorem mulL2_toL2 (g : SmoothRiemannianMetric I M) (ζ : C^∞⟮I, M; ℝ⟯)
    (S : SmoothCcTensor g 0 2) :
    mulL2 g ζ (SmoothCcTensor.toL2 S) =
      SmoothCcTensor.toL2 (scalarSmul (I := I) (M := M) g 0 2 ζ S) :=
  SmoothCcTensor.mapL2_apply_toL2 _ S

omit [NeZero (Module.finrank ℝ E)] [I.Boundaryless] [BoundarylessManifold I M] [CompactSpace M] in
/-- `⟨ζ S, S'⟩ = ∫ ζ ⟨S, S'⟩` for smooth tensors. -/
theorem inner_toL2_scalarSmul (g : SmoothRiemannianMetric I M) (ζ : C^∞⟮I, M; ℝ⟯)
    (S S' : SmoothCcTensor g 0 2) :
    ⟪SmoothCcTensor.toL2 (scalarSmul (I := I) (M := M) g 0 2 ζ S), SmoothCcTensor.toL2 S'⟫_ℝ =
      ∫ x, (ζ : M → ℝ) x * tensorInnerPointwise (I := I) (M := M) g 0 2 x (S.toFun x) (S'.toFun x)
        ∂(riemannianVolumeMeasure (I := I) (M := M) g) := by
  rw [SmoothCcTensor.inner_toL2, SmoothCcTensor.inner_def]
  unfold tensorL2Inner
  refine integral_congr_ae (Eventually.of_forall fun x => ?_)
  beta_reduce
  rw [scalarSmul_toFun_apply, tensorInnerPointwise_smul_left]

omit [NeZero (Module.finrank ℝ E)] [I.Boundaryless] [BoundarylessManifold I M] in
/-- **The upper bound of the multiplication form**: if `ζ ≤ C`, then `⟨ζ u, u⟩ ≤ C ‖u‖²`. -/
theorem inner_mulL2_le (g : SmoothRiemannianMetric I M) (ζ : C^∞⟮I, M; ℝ⟯) {C : ℝ}
    (hC : ∀ x, (ζ : M → ℝ) x ≤ C) (u : TensorL2 0 2 g) :
    ⟪mulL2 g ζ u, u⟫_ℝ ≤ C * ‖u‖ ^ 2 := by
  induction u using UniformSpace.Completion.induction_on with
  | hp =>
    exact isClosed_le ((mulL2 g ζ).continuous.inner continuous_id)
      (continuous_const.mul (continuous_norm.pow 2))
  | ih S =>
    rw [← SmoothCcTensor.toL2_apply, mulL2_toL2]
    let ψ : C^∞⟮I, M; ℝ⟯ := ⟨fun x => C - (ζ : M → ℝ) x, contMDiff_const.sub ζ.contMDiff⟩
    have hsplit : SmoothCcTensor.toL2 (scalarSmul (I := I) (M := M) g 0 2 ζ S) =
        C • SmoothCcTensor.toL2 S - SmoothCcTensor.toL2 (scalarSmul (I := I) (M := M) g 0 2 ψ S) := by
      rw [← map_smul, ← map_sub]
      congr 1
      apply SmoothCcTensor.ext
      apply ContMDiffSection.ext
      intro x
      change (ζ : M → ℝ) x • S.toSection x = C • S.toSection x - (C - (ζ : M → ℝ) x) • S.toSection x
      rw [sub_smul]
      abel
    have hnn : 0 ≤ ⟪SmoothCcTensor.toL2 (scalarSmul (I := I) (M := M) g 0 2 ψ S),
        SmoothCcTensor.toL2 S⟫_ℝ := by
      rw [inner_toL2_scalarSmul]
      exact integral_nonneg fun x => mul_nonneg (sub_nonneg.mpr (hC x))
        (tensorInnerPointwise_nonneg (I := I) (M := M) g 0 2 x (S.toFun x))
    rw [hsplit, inner_sub_left, real_inner_smul_left, real_inner_self_eq_norm_sq]
    linarith

/-- The endomorphism field `ζ · Id` of covariant two-tensors. -/
def scalarEndField (g : SmoothRiemannianMetric I M) (ζ : C^∞⟮I, M; ℝ⟯) : SmoothCcTensor g 2 2 where
  toSection :=
    { toFun := fun x : M => (show TensorRSSpace 2 2 I x from
        (ζ : M → ℝ) x • ContinuousLinearMap.id ℝ (Tensor0SSpace 2 I x))
      contMDiff_toFun :=
        contMDiff_clm_section_of_pointwise (I := I) (M := M)
          (V₁ := fun x : M => Tensor0SSpace 2 I x) (V₂ := fun x : M => Tensor0SSpace 2 I x)
          (φ := fun x : M => (ζ : M → ℝ) x • ContinuousLinearMap.id ℝ (Tensor0SSpace 2 I x))
          (fun Y => ζ.contMDiff.smul_section Y.contMDiff) }
  hasCompactSupport := HasCompactSupport.of_compactSpace _

omit [NeZero (Module.finrank ℝ E)] [I.Boundaryless] [BoundarylessManifold I M] [SigmaCompactSpace M] in
theorem operatorFieldApply_scalarEndField (g : SmoothRiemannianMetric I M) (ζ : C^∞⟮I, M; ℝ⟯)
    (W : SmoothCcTensor g 0 2) :
    operatorFieldApply (I := I) (M := M) g 2 2 (scalarEndField g ζ) W =
      scalarSmul (I := I) (M := M) g 0 2 ζ W := by
  apply SmoothCcTensor.ext
  apply ContMDiffSection.ext
  intro x
  change ((ζ : M → ℝ) x • ContinuousLinearMap.id ℝ (Tensor0SSpace 2 I x)).comp
      (show Tensor0SSpace 0 I x →L[ℝ] Tensor0SSpace 2 I x from W.toSection x) =
    (ζ : M → ℝ) x • W.toSection x
  rw [ContinuousLinearMap.smul_comp, ContinuousLinearMap.id_comp]

/-- **`appHs` of `ζ · Id` is multiplication by `ζ`** on each integer level. -/
theorem tensorHsToL2_appHs_scalarEndField (g : SmoothRiemannianMetric I M) (ζ : C^∞⟮I, M; ℝ⟯)
    (n : ℕ) (v : TensorHs (I := I) (M := M) g 0 2 (n : ℝ)) :
    tensorHsToL2 (tensorResolventL2_isCompactOperator (I := I) (M := M) g 0 2) (Nat.cast_nonneg n)
        (appHs g 2 2 n (scalarEndField g ζ) v) =
      mulL2 g ζ (tensorHsToL2 (tensorResolventL2_isCompactOperator (I := I) (M := M) g 0 2)
        (Nat.cast_nonneg n) v) := by
  have hdense := ccToHsLin_dense (I := I) (M := M) g 2 (Nat.cast_nonneg n)
  have heq := hdense.equalizer
    ((tensorHsToL2 (tensorResolventL2_isCompactOperator (I := I) (M := M) g 0 2)
      (Nat.cast_nonneg n)).comp (appHs g 2 2 n (scalarEndField g ζ))).continuous
    ((mulL2 g ζ).comp (tensorHsToL2 (tensorResolventL2_isCompactOperator (I := I) (M := M) g 0 2)
      (Nat.cast_nonneg n))).continuous
    (funext fun S => by
      simp only [Function.comp_apply, ContinuousLinearMap.coe_comp, ccToHsLin_apply]
      rw [appHs_apply_ccTensorToHs, operatorFieldApply_scalarEndField, tensorHsToL2_ccTensorToHs,
        tensorHsToL2_ccTensorToHs, mulL2_toL2])
  exact congrFun heq v

/-- **Multiplication by a smooth function preserves every integer level.** -/
theorem hsSummable_mulL2 (g : SmoothRiemannianMetric I M) (ζ : C^∞⟮I, M; ℝ⟯) (n : ℕ)
    {u : TensorL2 0 2 g} (hu : HsSummable g n u) : HsSummable g n (mulL2 g ζ u) := by
  set hc := tensorResolventL2_isCompactOperator (I := I) (M := M) g 0 2 with hhc
  let v : TensorHs (I := I) (M := M) g 0 2 (n : ℝ) :=
    ⟨fun i => tensorL2Coeff (I := I) (M := M) hc u i, hu⟩
  have hv : tensorHsToL2 hc (Nat.cast_nonneg n) v = u := by
    apply (tensorResolventHilbertEigenbasisSigma (I := I) (M := M) hc).repr.injective
    ext i
    change tensorL2Coeff hc (tensorHsToL2 hc (Nat.cast_nonneg n) v) i = tensorL2Coeff hc u i
    rw [tensorHsToL2_tensorL2Coeff]
  unfold HsSummable
  rw [← hv, ← tensorHsToL2_appHs_scalarEndField]
  simp_rw [tensorHsToL2_tensorL2Coeff]
  exact (appHs g 2 2 n (scalarEndField g ζ) v).weighted_summable

end BryantVerification.TensorSchrodinger
