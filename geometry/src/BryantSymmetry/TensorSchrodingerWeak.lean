import BryantSymmetry.TensorMultiplication
import DifferentialGeometry.Analysis.Spectral.Tensor.Variational.Defs
import DifferentialGeometry.Analysis.Spectral.Tensor.Spectrum.CompactInclusion
import DifferentialGeometry.Analysis.Spectral.Intrinsic.Garding.Pairing.FaithfulH1Embedding

/-!
# A smooth weak solution of `∇*∇T + V T = F` for a smooth positive potential

On a compact boundaryless Riemannian manifold, for covariant two-tensors, a smooth potential `V`
with `V > 0` and a smooth tensor `F`:

* `potentialForm g ζ (u, v) = ⟨u, v⟩_{H¹} - ⟨ζ ι u, ι v⟩_{L²}` on the library's `H¹` completion
  `TensorH1Compl g 0 2` (`ι` the inclusion into `L²`); with `ζ = 1 - V ≤ 1 - m`, `m = min V > 0`,
  it is coercive with constant `min m 1` (`potentialForm_coercive`, from `inner_mulL2_le` of
  Part 111 and `‖ι u‖ ≤ ‖u‖`);
* `exists_potentialForm_solution`: Lax–Milgram (Mathlib `IsCoercive.continuousLinearEquivOfBilin`)
  gives `u` with `potentialForm g ζ (u, v) = ⟨ι v, f⟩` for every `v`, the right-hand side being the
  library's resolvent `tensorResolvent`;
* `resolvent_identity`: such a `u` satisfies `ι u = K (f + ζ ι u)`, `K = (1 + ∇*∇)⁻¹`;
* **`exists_smooth_weak_solution`**: the solution is smooth (Part 110 with `A = ζ ·`, Part 111) and
  satisfies `∫ ⟨∇S, ∇S'⟩ + ⟨V S, S'⟩_{L²} = ⟨F, S'⟩_{L²}` for every smooth `S'`.
-/

noncomputable section
open Bundle Manifold MeasureTheory Set Filter
open scoped Manifold Topology ContDiff ENNReal BigOperators RealInnerProductSpace InnerProductSpace
namespace BryantVerification.TensorSchrodinger
open DifferentialGeometry DifferentialGeometry.Analysis.Spectral
open DifferentialGeometry.Analysis.Parabolic.TensorHeatEquation
open DifferentialGeometry.Analysis.Parabolic.TensorSpectral
open DifferentialGeometry.Integral.Measure DifferentialGeometry.Integral.L2

variable {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]
  [FiniteDimensional ℝ E] [NeZero (Module.finrank ℝ E)]
variable {H : Type*} [TopologicalSpace H] {I : ModelWithCorners ℝ E H}
variable {M : Type*} [TopologicalSpace M] [ChartedSpace H M] [IsManifold I ∞ M]
  [CompactSpace M] [I.Boundaryless] [BoundarylessManifold I M] [T2Space M] [SigmaCompactSpace M]

private local instance : MeasurableSpace M := borel M
private local instance : BorelSpace M := ⟨rfl⟩

/-- The bilinear form `⟨u, v⟩_{H¹} - ⟨ζ ι u, ι v⟩_{L²}`. -/
def potentialForm (g : SmoothRiemannianMetric I M) (ζ : C^∞⟮I, M; ℝ⟯) :
    TensorH1Compl (I := I) (M := M) g 0 2 →L[ℝ] TensorH1Compl (I := I) (M := M) g 0 2 →L[ℝ] ℝ :=
  let B : TensorL2 0 2 g →L[ℝ] TensorL2 0 2 g →L[ℝ] ℝ := innerSL ℝ
  let B1 : TensorH1Compl (I := I) (M := M) g 0 2 →L[ℝ] TensorH1Compl (I := I) (M := M) g 0 2 →L[ℝ] ℝ :=
    innerSL ℝ
  B1 - B.bilinearComp ((mulL2 g ζ).comp (TensorH1ComplToTensorL2 (I := I) (M := M) g 0 2))
    (TensorH1ComplToTensorL2 (I := I) (M := M) g 0 2)

omit [NeZero (Module.finrank ℝ E)] [BoundarylessManifold I M] in
theorem potentialForm_apply (g : SmoothRiemannianMetric I M) (ζ : C^∞⟮I, M; ℝ⟯)
    (u v : TensorH1Compl (I := I) (M := M) g 0 2) :
    potentialForm g ζ u v = ⟪u, v⟫_ℝ -
      ⟪mulL2 g ζ (TensorH1ComplToTensorL2 (I := I) (M := M) g 0 2 u),
        TensorH1ComplToTensorL2 (I := I) (M := M) g 0 2 v⟫_ℝ := rfl

omit [NeZero (Module.finrank ℝ E)] [BoundarylessManifold I M] in
/-- **Coercivity of the potential form.** -/
theorem potentialForm_coercive (g : SmoothRiemannianMetric I M) (ζ : C^∞⟮I, M; ℝ⟯) {m : ℝ}
    (hm : 0 < m) (hζ : ∀ x, (ζ : M → ℝ) x ≤ 1 - m) : IsCoercive (potentialForm g ζ) := by
  refine ⟨min m 1, lt_min hm one_pos, fun u => ?_⟩
  rw [potentialForm_apply, real_inner_self_eq_norm_sq]
  have h1 := inner_mulL2_le g ζ hζ (TensorH1ComplToTensorL2 (I := I) (M := M) g 0 2 u)
  have h2 := norm_TensorH1ComplToTensorL2_apply_le (I := I) (M := M) g 0 2 u
  have h3 : ‖TensorH1ComplToTensorL2 (I := I) (M := M) g 0 2 u‖ ^ 2 ≤ ‖u‖ ^ 2 :=
    pow_le_pow_left₀ (norm_nonneg _) h2 2
  have h4 := sq_nonneg ‖TensorH1ComplToTensorL2 (I := I) (M := M) g 0 2 u‖
  rcases le_total m 1 with hm1 | hm1
  · rw [min_eq_left hm1]
    nlinarith [mul_le_mul_of_nonneg_left h3 (by linarith : (0 : ℝ) ≤ 1 - m)]
  · rw [min_eq_right hm1]
    nlinarith [mul_nonneg (by linarith : (0 : ℝ) ≤ m - 1) h4]

omit [NeZero (Module.finrank ℝ E)] [BoundarylessManifold I M] in
/-- **Lax–Milgram**: the potential form has a solution for every right-hand side in `L²`. -/
theorem exists_potentialForm_solution (g : SmoothRiemannianMetric I M) (ζ : C^∞⟮I, M; ℝ⟯)
    (hcoer : IsCoercive (potentialForm g ζ)) (f : TensorL2 0 2 g) :
    ∃ u : TensorH1Compl (I := I) (M := M) g 0 2, ∀ v, potentialForm g ζ u v =
      ⟪TensorH1ComplToTensorL2 (I := I) (M := M) g 0 2 v, f⟫_ℝ := by
  refine ⟨hcoer.continuousLinearEquivOfBilin.symm (tensorResolvent (I := I) (M := M) g 0 2 f),
    fun v => ?_⟩
  rw [← IsCoercive.continuousLinearEquivOfBilin_apply hcoer,
    ContinuousLinearEquiv.apply_symm_apply, tensorResolvent_inner_eq_lpFunctional]

omit [NeZero (Module.finrank ℝ E)] [BoundarylessManifold I M] in
/-- **The resolvent identity** `ι u = K (f + ζ ι u)` for a solution of the potential form. -/
theorem resolvent_identity (g : SmoothRiemannianMetric I M) (ζ : C^∞⟮I, M; ℝ⟯)
    (f : TensorL2 0 2 g) (u : TensorH1Compl (I := I) (M := M) g 0 2)
    (hu : ∀ v, potentialForm g ζ u v =
      ⟪TensorH1ComplToTensorL2 (I := I) (M := M) g 0 2 v, f⟫_ℝ) :
    TensorH1ComplToTensorL2 (I := I) (M := M) g 0 2 u =
      tensorResolventL2 (I := I) (M := M) g 0 2
        (f + mulL2 g ζ (TensorH1ComplToTensorL2 (I := I) (M := M) g 0 2 u)) := by
  have hK : tensorResolvent (I := I) (M := M) g 0 2
      (f + mulL2 g ζ (TensorH1ComplToTensorL2 (I := I) (M := M) g 0 2 u)) = u := by
    apply ext_inner_right ℝ
    intro v
    rw [tensorResolvent_inner_eq_lpFunctional, inner_add_right]
    have h := hu v
    rw [potentialForm_apply] at h
    rw [real_inner_comm (mulL2 g ζ (TensorH1ComplToTensorL2 (I := I) (M := M) g 0 2 u))
      (TensorH1ComplToTensorL2 (I := I) (M := M) g 0 2 v)]
    linarith
  conv_lhs => rw [← hK]
  rfl

/-- **A smooth weak solution of `∇*∇T + V T = F`** for a smooth positive potential `V`. -/
theorem exists_smooth_weak_solution (g : SmoothRiemannianMetric I M) (V : C^∞⟮I, M; ℝ⟯)
    (hV : ∀ x, 0 < (V : M → ℝ) x) (F : SmoothCcTensor g 0 2) :
    ∃ S : SmoothCcTensor g 0 2, ∀ S' : SmoothCcTensor g 0 2,
      ∫ x, tensorCovDerivPointwiseInner (I := I) (M := M) g 0 2 S S' x
          ∂(riemannianVolumeMeasure (I := I) (M := M) g) +
        ⟪SmoothCcTensor.toL2 (scalarSmul (I := I) (M := M) g 0 2 V S),
          SmoothCcTensor.toL2 S'⟫_ℝ =
        ⟪SmoothCcTensor.toL2 F, SmoothCcTensor.toL2 S'⟫_ℝ := by
  -- the minimum of the potential
  obtain ⟨m, hm, hVm⟩ : ∃ m : ℝ, 0 < m ∧ ∀ x, m ≤ (V : M → ℝ) x := by
    rcases isEmpty_or_nonempty M with hM | hM
    · exact ⟨1, one_pos, fun x => (IsEmpty.false x).elim⟩
    · obtain ⟨x₀, -, hx₀⟩ := isCompact_univ.exists_isMinOn univ_nonempty
        V.contMDiff.continuous.continuousOn
      exact ⟨(V : M → ℝ) x₀, hV x₀, fun x => hx₀ (mem_univ x)⟩
  let ζ : C^∞⟮I, M; ℝ⟯ := ⟨fun x => 1 - (V : M → ℝ) x, contMDiff_const.sub V.contMDiff⟩
  have hζ (x : M) : (ζ : M → ℝ) x ≤ 1 - m := by
    change 1 - (V : M → ℝ) x ≤ 1 - m
    linarith [hVm x]
  have hcoer := potentialForm_coercive g ζ hm hζ
  obtain ⟨u, hu⟩ := exists_potentialForm_solution g ζ hcoer (SmoothCcTensor.toL2 F)
  have hres := resolvent_identity g ζ _ u hu
  -- smoothness
  obtain ⟨S, hS⟩ := smooth_of_resolvent_fixed_point (mulL2 g ζ)
    (fun n w hw => hsSummable_mulL2 g ζ n hw) F _ hres
  refine ⟨S, fun S' => ?_⟩
  have huS : u = smoothToTensorH1Compl (I := I) (M := M) g 0 2 ⟨S⟩ := by
    apply TensorH1ComplToTensorL2_injective_two (I := I) (M := M) g
    rw [TensorH1ComplToTensorL2_smoothToTensorH1Compl_eq_coe, ← hS, SmoothCcTensor.toL2_apply]
  have h := hu (smoothToTensorH1Compl (I := I) (M := M) g 0 2 ⟨S'⟩)
  rw [potentialForm_apply, huS, TensorH1ComplToTensorL2_smoothToTensorH1Compl_eq_coe,
    TensorH1ComplToTensorL2_smoothToTensorH1Compl_eq_coe] at h
  rw [smoothToTensorH1Compl_apply, smoothToTensorH1Compl_apply, UniformSpace.Completion.inner_coe,
    SmoothCcTensorH1.inner_def] at h
  rw [← SmoothCcTensor.toL2_apply, ← SmoothCcTensor.toL2_apply, mulL2_toL2] at h
  -- `⟨S, S'⟩ - ⟨ζ S, S'⟩ = ⟨V S, S'⟩`
  have hsplit : SmoothCcTensor.toL2 (scalarSmul (I := I) (M := M) g 0 2 V S) =
      SmoothCcTensor.toL2 S - SmoothCcTensor.toL2 (scalarSmul (I := I) (M := M) g 0 2 ζ S) := by
    rw [← map_sub]
    congr 1
    apply SmoothCcTensor.ext
    apply ContMDiffSection.ext
    intro x
    change (V : M → ℝ) x • S.toSection x = S.toSection x - (1 - (V : M → ℝ) x) • S.toSection x
    rw [sub_smul, one_smul]
    abel
  have hH1 : tensorH1Inner (I := I) (M := M) g 0 2 S S' =
      ⟪SmoothCcTensor.toL2 S, SmoothCcTensor.toL2 S'⟫_ℝ +
        ∫ x, tensorCovDerivPointwiseInner (I := I) (M := M) g 0 2 S S' x
          ∂(riemannianVolumeMeasure (I := I) (M := M) g) := by
    rw [SmoothCcTensor.inner_toL2, SmoothCcTensor.inner_def]
    rfl
  rw [hsplit, inner_sub_left]
  dsimp only at h
  rw [hH1, real_inner_comm (SmoothCcTensor.toL2 F)] at h
  linarith

end BryantVerification.TensorSchrodinger
