import BryantSymmetry.CovectorKorn
import BryantSymmetry.ConformalKorn
import DifferentialGeometry.Analysis.Elliptic.ConnectionLaplacian.IntegrationByParts.WeightedDivergence
import DifferentialGeometry.Geometry.Metric.Conformal.VectorField

/-!
# The conformal Killing operator on a closed surface and its adjoint

On a Riemannian surface `(M, g)` the accepted module `ConformalKorn` defines the conformal strain
`S W = ½ (L_W g - (div W) g)` (`conformalStrain`, one half of the conformal Killing operator) and
proves the Korn identity `∫ |∇W|² - Ric(W, W) = 2 ∫ |S W|²`. This module adds:

* `IsTraceFreeSymm g T`: a trace-free symmetric covariant two-tensor field;
* `tensorDivField g T`: the divergence `(div T)_j = Σ_i ∇_i T_{ij}` as a smooth vector field
  (the library's `covDiv0SField`, raised with the accepted `sharpCovector`);
* `inner0S_two_ortho`: the fibre inner product of two-tensors in an orthonormal basis;
* `integral_inner_covDiv0SField`: integration by parts `∫ ⟨div V, T⟩ = -∫ ⟨∇T, V⟩` on a closed
  manifold (the library's weighted version with weight one);
* **`integral_inner_conformalStrain`**: for a trace-free symmetric `T`,
  `∫ ⟨S W, T⟩ = -∫ g(W, div T)`, i.e. `S* T = -div T`;
* `isConformalVectorField_of_conformalStrain_eq_zero`: `S W = 0` makes `W` a conformal vector field.
-/

noncomputable section
open Bundle Manifold Set MeasureTheory Filter
open scoped Manifold ContDiff BigOperators
namespace BryantVerification.ConformalFields
open DifferentialGeometry DifferentialGeometry.Geometry
open DifferentialGeometry.Geometry.Connection DifferentialGeometry.Geometry.Operator
open DifferentialGeometry.Geometry.Curvature DifferentialGeometry.Tensor0SBundle
open DifferentialGeometry.Tensor.RSTensor DifferentialGeometry.PDE.RicciFlow
open DifferentialGeometry.PDE.DeTurck DifferentialGeometry.PDE.RicciFlow.Pullback
open DifferentialGeometry.Integral.DivergenceTheorem DifferentialGeometry.Integral.Measure
open DifferentialGeometry.Analysis.Elliptic
open BryantVerification.Killing BryantVerification.Angular

set_option maxHeartbeats 2000000
set_option backward.isDefEq.respectTransparency false
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace
variable {E H M : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
  [FiniteDimensional ℝ E] [NeZero (Module.finrank ℝ E)]
  [TopologicalSpace H] {I : ModelWithCorners ℝ E H}
  [TopologicalSpace M] [ChartedSpace H M] [IsManifold I ∞ M] [T2Space M] [I.Boundaryless]

/-- A trace-free symmetric covariant two-tensor field. -/
def IsTraceFreeSymm (g : SmoothRiemannianMetric I M)
    (T : Tensor0SField (I := I) (M := M) (n := ∞) 2) : Prop :=
  (∀ (x : M) (v w : TangentSpace I x), T x (vec2 v w) = T x (vec2 w v)) ∧
    ∀ x : M, inner0S g x 2 (T x) (metricTensorField g x) = 0

/-- The divergence `(div T)_j = Σ_i ∇_i T_{ij}` of a covariant two-tensor field, as a smooth
vector field. -/
def tensorDivField (g : SmoothRiemannianMetric I M)
    (T : Tensor0SField (I := I) (M := M) (n := ∞) 2) : SmoothTangent (I := I) (M := M) :=
  sharpCovector g (covDiv0SField g T)

omit [NeZero (Module.finrank ℝ E)] [I.Boundaryless] in
theorem inner_tensorDivField (g : SmoothRiemannianMetric I M)
    (T : Tensor0SField (I := I) (M := M) (n := ∞) 2) (x : M) (v : TangentSpace I x) :
    g.inner x (tensorDivField g T x) v = covDiv0SField g T x (fun _ => v) := by
  have h := congrArg
    (fun A : Tensor0SField (I := I) (M := M) (n := ∞) 1 => A x (fun _ => v))
    (flat_sharpCovector g (covDiv0SField g T))
  simp only [metricFlatTensor_apply] at h
  exact h

omit [NeZero (Module.finrank ℝ E)] [T2Space M] [I.Boundaryless] in
/-- The fibre inner product of two covariant two-tensors in an orthonormal basis. -/
theorem inner0S_two_ortho (g : SmoothRiemannianMetric I M) (x : M)
    {Idx : Type*} [Fintype Idx] [DecidableEq Idx]
    (B : Module.Basis Idx ℝ (TangentSpace I x))
    (hB : ∀ i j, g.inner x (B i) (B j) = if i = j then 1 else 0)
    (A C : Tensor0SSpace 2 I x) :
    inner0S g x 2 A C = ∑ i, ∑ j, A (vec2 (B i) (B j)) * C (vec2 (B i) (B j)) := by
  have h1 := norm_sq_two_ortho g x B hB (A + C)
  have h2 := norm_sq_two_ortho g x B hB A
  have h3 := norm_sq_two_ortho g x B hB C
  have hexp : normSq0S g x 2 (A + C) =
      normSq0S g x 2 A + 2 * inner0S g x 2 A C + normSq0S g x 2 C := by
    simp only [normSq0S, inner0S_add_left, inner0S_add_right, inner0S_symm g x C A]
    ring
  have hsum : (∑ i, ∑ j, ((A + C) (vec2 (B i) (B j))) ^ 2) =
      (∑ i, ∑ j, (A (vec2 (B i) (B j))) ^ 2) +
        2 * (∑ i, ∑ j, A (vec2 (B i) (B j)) * C (vec2 (B i) (B j))) +
        ∑ i, ∑ j, (C (vec2 (B i) (B j))) ^ 2 := by
    simp only [Finset.mul_sum, ← Finset.sum_add_distrib]
    apply Finset.sum_congr rfl
    intro i _
    apply Finset.sum_congr rfl
    intro j _
    have hadd : (A + C) (vec2 (B i) (B j)) = A (vec2 (B i) (B j)) + C (vec2 (B i) (B j)) := rfl
    rw [hadd]
    ring
  linarith

/-- The orthonormal basis of the smooth orthonormal frame, indexed by `Fin 2`. -/
abbrev orthoBasis2 (hdim : Module.finrank ℝ E = 2) (g : SmoothRiemannianMetric I M) (x : M) :
    Module.Basis (Fin 2) ℝ (TangentSpace I x) :=
  (smoothOrthoFrameBasis g x).reindex (finCongr hdim)

omit [T2Space M] [I.Boundaryless] in
theorem orthoBasis2_orthonormal (hdim : Module.finrank ℝ E = 2)
    (g : SmoothRiemannianMetric I M) (x : M) (i j : Fin 2) :
    g.inner x (orthoBasis2 hdim g x i) (orthoBasis2 hdim g x j) = if i = j then 1 else 0 := by
  simp only [orthoBasis2, Module.Basis.reindex_apply, smoothOrthoFrameBasis_apply]
  rw [smoothOrthoFrame_orthonormal_at_center]
  simp

/-- Pointwise: for a trace-free symmetric `T`, `⟨∇W♭, T⟩ = ⟨S W, T⟩`. -/
theorem inner0S_flatNabla_eq_strain (hdim : Module.finrank ℝ E = 2)
    (g : SmoothRiemannianMetric I M) {T : Tensor0SField (I := I) (M := M) (n := ∞) 2}
    (hT : IsTraceFreeSymm g T) (W : SmoothTangent (I := I) (M := M)) (x : M) :
    inner0S g x 2 (metricNabla0S g (metricFlatTensor g W) x) (T x) =
      inner0S g x 2 (conformalStrain g W x) (T x) := by
  set B := orthoBasis2 hdim g x with hBdef
  have hB : ∀ i j, g.inner x (B i) (B j) = if i = j then 1 else 0 :=
    orthoBasis2_orthonormal hdim g x
  rw [inner0S_two_ortho g x B hB, inner0S_two_ortho g x B hB]
  simp_rw [metricNabla_flat_apply, conformalStrain_apply]
  have hd : divScalar g W x = ∑ i, g.inner x (LeviCivita g W x (B i)) (B i) :=
    (divergence_ortho_trace g W x B hB).trans (by simp only [metricNabla_flat_apply])
  have htr : T x (vec2 (B 0) (B 0)) + T x (vec2 (B 1) (B 1)) = 0 := by
    have h := hT.2 x
    rw [inner0S_two_ortho g x B hB] at h
    simp only [metricTensorField_apply] at h
    simpa [Fin.sum_univ_two, hB, vec2] using h
  have hsym : T x (vec2 (B 1) (B 0)) = T x (vec2 (B 0) (B 1)) := hT.1 x _ _
  have h11 : T x (vec2 (B 1) (B 1)) = -T x (vec2 (B 0) (B 0)) := by linarith
  rw [hd]
  simp only [Fin.sum_univ_two, hB]
  rw [hsym, h11]
  norm_num
  ring

private local instance : MeasurableSpace M := borel M
private local instance : BorelSpace M := ⟨rfl⟩

/-- Integration by parts on a closed manifold: `∫ ⟨div V, T⟩ = -∫ ⟨∇T, V⟩`. -/
theorem integral_inner_covDiv0SField [CompactSpace M] (g : SmoothRiemannianMetric I M) (s : ℕ)
    (T : Tensor0SField (𝕜 := ℝ) (I := I) (M := M) (n := ∞) s)
    (V : Tensor0SField (𝕜 := ℝ) (I := I) (M := M) (n := ∞) (s + 1)) :
    ∫ x, inner0S g x s (covDiv0SField g V x) (T x) ∂(riemannianVolumeMeasure (I := I) (M := M) g) =
      -∫ x, inner0S g x (s + 1) (metricNabla0S g T x) (V x)
        ∂(riemannianVolumeMeasure (I := I) (M := M) g) := by
  have h := integral_weighted_covDiv0SField_eq_neg_metricNabla0S_of_hasCompactSupport g s
    (1 : C^∞⟮I, M; ℝ⟯) (HasCompactSupport.of_compactSpace _) T V
  dsimp only at h
  have hone : ((1 : C^∞⟮I, M; ℝ⟯) : M → ℝ) = fun _ => 1 := rfl
  have hzero (x : M) : mvfderiv (I := I) ((1 : C^∞⟮I, M; ℝ⟯) : M → ℝ) x = 0 := by
    have hmfd : mfderiv I 𝓘(ℝ, ℝ) ((1 : C^∞⟮I, M; ℝ⟯) : M → ℝ) x = 0 := by
      rw [hone]
      exact mfderiv_const
    unfold mvfderiv
    rw [hmfd]
    simp
  have hz (x : M) (U : Tensor0SSpace (s + 1) I x) : inner0S g x (s + 1) 0 U = 0 := by
    have hh := _root_.Tensor0SBundle.inner0S_smul_left (I := I) g x (s + 1)
      (0 : ℝ) (0 : Tensor0SSpace (s + 1) I x) U
    simpa only [zero_smul, zero_mul] using hh
  simp only [hzero, ContinuousLinearMap.zero_smulRight, map_zero, TensorRSSpace.zero_apply, hz,
    integral_zero, sub_zero] at h
  have h1 (x : M) : ((1 : C^∞⟮I, M; ℝ⟯) : M → ℝ) x = 1 := rfl
  simpa only [h1, one_mul] using h

/-- **The adjoint of the conformal strain**: for a trace-free symmetric `T`,
`∫ ⟨S W, T⟩ = -∫ g(W, div T)`. -/
theorem integral_inner_conformalStrain [CompactSpace M] (hdim : Module.finrank ℝ E = 2)
    (g : SmoothRiemannianMetric I M) {T : Tensor0SField (I := I) (M := M) (n := ∞) 2}
    (hT : IsTraceFreeSymm g T) (W : SmoothTangent (I := I) (M := M)) :
    ∫ x, inner0S g x 2 (conformalStrain g W x) (T x)
        ∂(riemannianVolumeMeasure (I := I) (M := M) g) =
      -∫ x, g.inner x (W x) (tensorDivField g T x)
        ∂(riemannianVolumeMeasure (I := I) (M := M) g) := by
  have h := integral_inner_covDiv0SField g 1 (metricFlatTensor g W) T
  have h1 (x : M) : inner0S g x 1 (covDiv0SField g T x) (metricFlatTensor g W x) =
      g.inner x (W x) (tensorDivField g T x) := by
    rw [inner0S_one_eq_cotangent, cotangentInner_eq_sharp,
      g.symm x (cotangentSharp g x (covDiv0SField g T x)), cotangentSharp_inner_eval,
      metricFlatTensor_apply]
    rfl
  have h2 (x : M) : inner0S g x 2 (metricNabla0S g (metricFlatTensor g W) x) (T x) =
      inner0S g x 2 (conformalStrain g W x) (T x) :=
    inner0S_flatNabla_eq_strain hdim g hT W x
  rw [integral_congr_ae (Eventually.of_forall h1),
    integral_congr_ae (Eventually.of_forall h2)] at h
  linarith

omit [NeZero (Module.finrank ℝ E)] in
/-- A vector field with vanishing conformal strain is conformal. -/
theorem isConformalVectorField_of_conformalStrain_eq_zero
    (g : SmoothRiemannianMetric I M) (W : SmoothTangent (I := I) (M := M))
    (h : conformalStrain g W = 0) : IsConformalVectorField g W := by
  refine ⟨divScalar g W, fun x v w => ?_⟩
  have h1 : conformalStrain g W x (vec2 v w) = 0 := by rw [h]; rfl
  rw [conformalStrain_apply] at h1
  rw [g.symm x v (LeviCivita g W x w)]
  linarith

end BryantVerification.ConformalFields
