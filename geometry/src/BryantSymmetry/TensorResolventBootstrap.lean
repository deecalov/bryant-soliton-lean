import DifferentialGeometry.Analysis.Spectral.Intrinsic.HeatSemigroup.SpectralEigenSeriesJointGram.JointSmoothness
import DifferentialGeometry.Analysis.Spectral.Intrinsic.HeatSemigroup.Spectral.SmoothRepresentativeRealization
import DifferentialGeometry.Analysis.Spectral.Intrinsic.Garding.Pairing.FaithfulH1Embedding
import DifferentialGeometry.Analysis.Spectral.Tensor.SobolevScale.Jet.Bounds.IteratedCovariantDerivative

/-!
# The spectral bootstrap for the resolvent of the connection Laplacian on two-tensors

On a compact boundaryless Riemannian manifold, let `K = (1 + ∇*∇)⁻¹` be the resolvent of the
connection Laplacian on covariant two-tensors (`tensorResolventL2`, compact and self-adjoint, with
the eigenbasis of the library), `λ_i` the eigenvalues of `∇*∇` and `μ_i = (1 + λ_i)⁻¹` those of
`K`.

* `HsSummable g σ u`: `Σ (1 + λ_i)^σ ⟨e_i, u⟩² < ∞` (the spectral Sobolev space of order `σ`);
* `coeff_tensorResolventL2`: `⟨e_i, K f⟩ = μ_i ⟨e_i, f⟩`;
* `hsSummable_zero`, `hsSummable_mono`, `hsSummable_add`, `hsSummable_toL2` (smooth tensors lie in
  every level), **`hsSummable_resolvent`**: `K` raises the level by two;
* **`smooth_of_resolvent_fixed_point`**: if `u = K (F + A u)` with `F` smooth and `A` a bounded
  operator preserving every integer level, then `u` lies in every level and is a smooth tensor
  (library `allHs_of_weighted_summable` and `spectralSmoothRealizesAsSmooth_holds`).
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

/-- The coefficients of `u` in the eigenbasis are square-summable with the weight `(1 + λ)^σ`. -/
def HsSummable (g : SmoothRiemannianMetric I M) (σ : ℝ) (u : TensorL2 0 2 g) : Prop :=
  Summable fun i : Analysis.Parabolic.TensorHeatEquation.TensorEigenIdx (I := I) (M := M) g 0 2 =>
    tensorSobolevWeight (I := I) (M := M) i σ *
      (tensorL2Coeff (I := I) (M := M)
        (tensorResolventL2_isCompactOperator (I := I) (M := M) g 0 2) u i) ^ 2

omit [BoundarylessManifold I M] in
/-- The coefficients of the resolvent: `⟨e_i, K f⟩ = μ_i ⟨e_i, f⟩`. -/
theorem coeff_tensorResolventL2 (g : SmoothRiemannianMetric I M) (f : TensorL2 0 2 g)
    (i : Analysis.Parabolic.TensorHeatEquation.TensorEigenIdx (I := I) (M := M) g 0 2) :
    tensorL2Coeff (I := I) (M := M) (tensorResolventL2_isCompactOperator (I := I) (M := M) g 0 2)
        (tensorResolventL2 (I := I) (M := M) g 0 2 f) i =
      i.fst.val * tensorL2Coeff (I := I) (M := M)
        (tensorResolventL2_isCompactOperator (I := I) (M := M) g 0 2) f i := by
  rw [tensorL2Coeff_eq_inner, tensorL2Coeff_eq_inner, ← tensorResolventL2_symm,
    tensorResolventHilbertEigenbasisSigma_ofCompact_isEigenvector, real_inner_smul_left]

omit [BoundarylessManifold I M] in
theorem hsSummable_zero (g : SmoothRiemannianMetric I M) (u : TensorL2 0 2 g) :
    HsSummable g 0 u := by
  unfold HsSummable
  simp only [tensorSobolevWeight, Real.rpow_zero, one_mul]
  exact tensorL2Coeff_summable_sq _ u

omit [BoundarylessManifold I M] in
theorem hsSummable_mono {g : SmoothRiemannianMetric I M} {σ τ : ℝ} (hστ : σ ≤ τ)
    {u : TensorL2 0 2 g} (hu : HsSummable g τ u) : HsSummable g σ u := by
  unfold HsSummable at hu ⊢
  refine Summable.of_nonneg_of_le (fun i => mul_nonneg (tensorSobolevWeight_nonneg (I := I) (M := M) i σ)
    (sq_nonneg _)) (fun i => ?_) hu
  refine mul_le_mul_of_nonneg_right ?_ (sq_nonneg _)
  unfold tensorSobolevWeight
  exact Real.rpow_le_rpow_of_exponent_le (one_le_one_add_lambda i) hστ

omit [BoundarylessManifold I M] in
theorem hsSummable_add {g : SmoothRiemannianMetric I M} {σ : ℝ} {u v : TensorL2 0 2 g}
    (hu : HsSummable g σ u) (hv : HsSummable g σ v) : HsSummable g σ (u + v) := by
  unfold HsSummable at *
  refine Summable.of_nonneg_of_le (fun i => mul_nonneg (tensorSobolevWeight_nonneg (I := I) (M := M) i σ)
    (sq_nonneg _)) (fun i => ?_) ((hu.mul_left 2).add (hv.mul_left 2))
  rw [tensorL2Coeff_add]
  have hw := tensorSobolevWeight_nonneg (I := I) (M := M) i σ
  nlinarith [mul_nonneg hw (sq_nonneg
    (tensorL2Coeff (tensorResolventL2_isCompactOperator (I := I) (M := M) g 0 2) u i -
      tensorL2Coeff (tensorResolventL2_isCompactOperator (I := I) (M := M) g 0 2) v i))]

omit [BoundarylessManifold I M] in
/-- **The resolvent raises the level by two.** -/
theorem hsSummable_resolvent {g : SmoothRiemannianMetric I M} {σ : ℝ} {f : TensorL2 0 2 g}
    (hf : HsSummable g σ f) :
    HsSummable g (σ + 2) (tensorResolventL2 (I := I) (M := M) g 0 2 f) := by
  unfold HsSummable at *
  refine hf.congr (fun i => ?_)
  rw [coeff_tensorResolventL2]
  have hlam := one_add_lambda_eq_inv_val (I := I) (M := M) i
  have hpos := tensorEigenIdx_val_pos (I := I) (M := M) i
  have hge := one_le_one_add_lambda (I := I) (M := M) i
  unfold tensorSobolevWeight
  rw [Real.rpow_add (by linarith), Real.rpow_two, hlam]
  have hμ : (i.fst.val)⁻¹ ^ 2 * (i.fst.val *
      tensorL2Coeff (tensorResolventL2_isCompactOperator (I := I) (M := M) g 0 2) f i) ^ 2 =
      tensorL2Coeff (tensorResolventL2_isCompactOperator (I := I) (M := M) g 0 2) f i ^ 2 := by
    field_simp
  rw [mul_assoc, hμ]

/-- Smooth tensors lie in every level. -/
theorem hsSummable_toL2 {g : SmoothRiemannianMetric I M} (S : SmoothCcTensor g 0 2) (σ : ℝ) :
    HsSummable g σ (SmoothCcTensor.toL2 S) :=
  (ccTensorToHs (I := I) (M := M) g 2 σ S).weighted_summable

/-- **The spectral bootstrap.** If `u = K (F + A u)` with `F` smooth and `A` a bounded operator
preserving every integer level, then `u` is (the class of) a smooth tensor. -/
theorem smooth_of_resolvent_fixed_point {g : SmoothRiemannianMetric I M}
    (A : TensorL2 0 2 g →L[ℝ] TensorL2 0 2 g)
    (hA : ∀ n : ℕ, ∀ u : TensorL2 0 2 g, HsSummable g n u → HsSummable g n (A u))
    (F : SmoothCcTensor g 0 2) (u : TensorL2 0 2 g)
    (hu : u = tensorResolventL2 (I := I) (M := M) g 0 2 (SmoothCcTensor.toL2 F + A u)) :
    ∃ S : SmoothCcTensor g 0 2, SmoothCcTensor.toL2 S = u := by
  have hn : ∀ n : ℕ, HsSummable g ((2 * n : ℕ) : ℝ) u := by
    intro n
    induction n with
    | zero => simpa using hsSummable_zero g u
    | succ n ih =>
      have h1 := hsSummable_add (hsSummable_toL2 F _) (hA (2 * n) u ih)
      have h2 := hsSummable_resolvent h1
      rw [hu]
      convert h2 using 2
      push_cast
      ring
  have hall : ∀ σ : ℝ, 0 ≤ σ → HsSummable g σ u := by
    intro σ _hσ
    obtain ⟨n, hn'⟩ := exists_nat_ge (σ / 2)
    exact hsSummable_mono (by push_cast; linarith) (hn n)
  obtain ⟨S, hS⟩ := spectralSmoothRealizesAsSmooth_holds (I := I) (M := M) g u
    (allHs_of_weighted_summable g u hall)
  exact ⟨S, by rw [SmoothCcTensor.toL2_apply]; exact hS⟩

end BryantVerification.TensorSchrodinger
