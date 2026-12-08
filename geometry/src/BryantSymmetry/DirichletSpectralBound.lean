import DifferentialGeometry.Analysis.Spectral.Scalar.EigenBasis
import DifferentialGeometry.Analysis.Heat.Smoothing.Scalar.SpectralIdentification
import DifferentialGeometry.Analysis.Integration.DivergenceTheorem.Green.Identities
import DifferentialGeometry.Analysis.Elliptic.Operator.VariationalLaplacian

/-!
# The Dirichlet energy in the eigenbasis of the Laplacian

On a compact Riemannian manifold let `e_i` be the Hilbert basis of `L²` of eigenvectors of the
Laplacian of the library (`resolventHilbertEigenbasisSigma`), with eigenvalues `λ_i ≥ 0`
(`laplacianEigenvalueOf`), and let `u` be a smooth function with coefficients
`c_i = ⟪e_i, u⟫`.  Then

  `∫ |∇u|² = Σ_i λ_i c_i²`  (`hasSum_dirichlet`),  `∫ u² = Σ_i c_i²`  (`hasSum_sq_coeff`),

and for a finite set `F` of indices which contains every index with `λ_i < Λ`,

  `∫ |∇u|² ≥ Λ (∫ u² - Σ_{i ∈ F} c_i²)`  (`dirichlet_ge_of_low_modes`).

The proof is Green's identity `∫ |∇u|² = -∫ u Δu`, the coefficient identity
`⟪e_i, Δu⟫ = -λ_i ⟪e_i, u⟫` of the library for functions in the domain of the Laplacian
(`inner_eigenbasis_laplacian`), and Parseval.  This is the spectral expansion in the proof of
Lemma 2.10 of [Brendle, arXiv 1202.1264](https://arxiv.org/abs/1202.1264): there `Λ` is close to
the fourth eigenvalue of the level surface and `F` consists of the constant and of the three
first eigenfunctions.
-/

set_option autoImplicit false
noncomputable section
open Bundle Manifold MeasureTheory Set Filter
open scoped Manifold Topology ContDiff ENNReal BigOperators RealInnerProductSpace InnerProductSpace

namespace BryantVerification.SpectralGap
open DifferentialGeometry DifferentialGeometry.Analysis.Laplacian
open DifferentialGeometry.Geometry.Operator DifferentialGeometry.Integral.DivergenceTheorem
open DifferentialGeometry.Integral.Measure DifferentialGeometry.Analysis.HeatEquation

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
  [FiniteDimensional ℝ E] [NeZero (Module.finrank ℝ E)]
variable {H : Type*} [TopologicalSpace H] {I : ModelWithCorners ℝ E H}
variable {M : Type*} [TopologicalSpace M] [ChartedSpace H M] [IsManifold I ∞ M]

private local instance : MeasurableSpace E := borel E
private local instance : BorelSpace E := ⟨rfl⟩
private local instance : MeasurableSpace M := borel M
private local instance : BorelSpace M := ⟨rfl⟩

variable [I.Boundaryless] [T2Space M] [CompactSpace M]

/-- The index set of the eigenbasis of the Laplacian. -/
abbrev SpecIdx (g : SmoothRiemannianMetric I M) : Type _ :=
  Σ μ : NonzeroResolventEigenvalue (I := I) (M := M) g,
    Fin (Module.finrank ℝ (resolventEigenspace (I := I) (M := M) g μ.val))

/-- **The coefficients of the Laplacian of a smooth function**: `⟪e_i, Δu⟫ = -λ_i ⟪e_i, u⟫`. -/
theorem inner_eigenbasis_laplacian (g : SmoothRiemannianMetric I M) (u : SmoothScalar g)
    (i : SpecIdx g) :
    ⟪resolventHilbertEigenbasisSigma (I := I) (M := M) g i,
        smoothToLp (I := I) (M := M) g u.laplacian⟫_ℝ =
      -(laplacianEigenvalueOf i.1.val) *
        ⟪resolventHilbertEigenbasisSigma (I := I) (M := M) g i,
          smoothToLp (I := I) (M := M) g u⟫_ℝ := by
  have h := laplacianOp_inner_eigenbasis (I := I) (M := M) g
    ⟨smoothToH1Compl (I := I) (M := M) g u,
      smoothToH1Compl_mem_laplacianDomain (I := I) (M := M) u⟩ i
  rw [laplacianOp_smoothToH1Compl_eq_smoothToLp_laplacian] at h
  change _ = _ * ⟪_, H1ComplToLp (I := I) (M := M) g
    (smoothToH1Compl (I := I) (M := M) g u)⟫_ℝ at h
  rw [H1ComplToLp_smoothToH1Compl] at h
  exact h

omit [NeZero (Module.finrank ℝ E)] in
/-- **Green's identity for the Dirichlet energy** of a smooth function. -/
theorem integral_normGradSq_eq (g : SmoothRiemannianMetric I M) (u : SmoothScalar g) :
    ∫ x, normGradSqFun (I := I) g u.toFun x ∂(riemannianVolumeMeasure (I := I) (M := M) g) =
      -⟪smoothToLp (I := I) (M := M) g u, smoothToLp (I := I) (M := M) g u.laplacian⟫_ℝ := by
  have hgreen : (∫ x, normGradSqFun (I := I) g u.toFun x
      ∂(riemannianVolumeMeasure (I := I) (M := M) g)) =
      -∫ x, u.toFun x * u.laplacian.toFun x
        ∂(riemannianVolumeMeasure (I := I) (M := M) g) :=
    green_first_integral_inner_grad_eq_neg_integral_smul_laplacian (I := I) g
      (f := u.toFun) (h := u.toFun) u.smooth u.smooth (HasCompactSupport.of_compactSpace _)
  rw [hgreen, smoothToLp_inner_eq_integral_mul]

/-- **The Dirichlet energy in the eigenbasis**: `∫ |∇u|² = Σ λ_i ⟪e_i, u⟫²`. -/
theorem hasSum_dirichlet (g : SmoothRiemannianMetric I M) (u : SmoothScalar g) :
    HasSum (fun i : SpecIdx g => laplacianEigenvalueOf i.1.val *
        ⟪resolventHilbertEigenbasisSigma (I := I) (M := M) g i,
          smoothToLp (I := I) (M := M) g u⟫_ℝ ^ 2)
      (∫ x, normGradSqFun (I := I) g u.toFun x
        ∂(riemannianVolumeMeasure (I := I) (M := M) g)) := by
  have hs := (resolventHilbertEigenbasisSigma (I := I) (M := M) g).hasSum_inner_mul_inner
    (smoothToLp (I := I) (M := M) g u) (smoothToLp (I := I) (M := M) g u.laplacian)
  rw [integral_normGradSq_eq]
  have heq : (fun i : SpecIdx g => laplacianEigenvalueOf i.1.val *
      ⟪resolventHilbertEigenbasisSigma (I := I) (M := M) g i,
        smoothToLp (I := I) (M := M) g u⟫_ℝ ^ 2) =
      fun i : SpecIdx g =>
        -(⟪smoothToLp (I := I) (M := M) g u,
            resolventHilbertEigenbasisSigma (I := I) (M := M) g i⟫_ℝ *
          ⟪resolventHilbertEigenbasisSigma (I := I) (M := M) g i,
            smoothToLp (I := I) (M := M) g u.laplacian⟫_ℝ) := by
    funext i
    have hc : ⟪smoothToLp (I := I) (M := M) g u,
        resolventHilbertEigenbasisSigma (I := I) (M := M) g i⟫_ℝ =
        ⟪resolventHilbertEigenbasisSigma (I := I) (M := M) g i,
          smoothToLp (I := I) (M := M) g u⟫_ℝ := real_inner_comm _ _
    rw [inner_eigenbasis_laplacian, hc]
    ring
  rw [heq]
  exact hs.neg

/-- **Parseval for a smooth function**: `∫ u² = Σ ⟪e_i, u⟫²`. -/
theorem hasSum_sq_coeff (g : SmoothRiemannianMetric I M) (u : SmoothScalar g) :
    HasSum (fun i : SpecIdx g =>
        ⟪resolventHilbertEigenbasisSigma (I := I) (M := M) g i,
          smoothToLp (I := I) (M := M) g u⟫_ℝ ^ 2)
      (∫ x, u.toFun x ^ 2 ∂(riemannianVolumeMeasure (I := I) (M := M) g)) := by
  have hs := (resolventHilbertEigenbasisSigma (I := I) (M := M) g).hasSum_inner_mul_inner
    (smoothToLp (I := I) (M := M) g u) (smoothToLp (I := I) (M := M) g u)
  rw [smoothToLp_inner_eq_integral_mul] at hs
  have hint : (∫ x, u.toFun x ^ 2 ∂(riemannianVolumeMeasure (I := I) (M := M) g)) =
      ∫ x, u.toFun x * u.toFun x ∂(riemannianVolumeMeasure (I := I) (M := M) g) := by
    refine integral_congr_ae (Eventually.of_forall fun x => ?_)
    exact pow_two _
  rw [hint]
  have heq : (fun i : SpecIdx g =>
      ⟪resolventHilbertEigenbasisSigma (I := I) (M := M) g i,
        smoothToLp (I := I) (M := M) g u⟫_ℝ ^ 2) =
      fun i : SpecIdx g =>
        ⟪smoothToLp (I := I) (M := M) g u,
            resolventHilbertEigenbasisSigma (I := I) (M := M) g i⟫_ℝ *
          ⟪resolventHilbertEigenbasisSigma (I := I) (M := M) g i,
            smoothToLp (I := I) (M := M) g u⟫_ℝ := by
    funext i
    have hc : ⟪smoothToLp (I := I) (M := M) g u,
        resolventHilbertEigenbasisSigma (I := I) (M := M) g i⟫_ℝ =
        ⟪resolventHilbertEigenbasisSigma (I := I) (M := M) g i,
          smoothToLp (I := I) (M := M) g u⟫_ℝ := real_inner_comm _ _
    rw [hc]
    ring
  rw [heq]
  exact hs

/-- **The spectral lower bound of the Dirichlet energy**: if every index outside the finite set
`F` has eigenvalue at least `Λ`, then `∫ |∇u|² ≥ Λ (∫ u² - Σ_{i ∈ F} ⟪e_i, u⟫²)`. -/
theorem dirichlet_ge_of_low_modes (g : SmoothRiemannianMetric I M) (u : SmoothScalar g)
    {Λ : ℝ} (F : Finset (SpecIdx g))
    (hF : ∀ i : SpecIdx g, i ∉ F → Λ ≤ laplacianEigenvalueOf i.1.val) :
    Λ * ((∫ x, u.toFun x ^ 2 ∂(riemannianVolumeMeasure (I := I) (M := M) g)) -
        ∑ i ∈ F, ⟪resolventHilbertEigenbasisSigma (I := I) (M := M) g i,
          smoothToLp (I := I) (M := M) g u⟫_ℝ ^ 2) ≤
      ∫ x, normGradSqFun (I := I) g u.toFun x
        ∂(riemannianVolumeMeasure (I := I) (M := M) g) := by
  classical
  have h1 := hasSum_dirichlet g u
  have h2 := hasSum_sq_coeff g u
  have h3 : HasSum (fun i : SpecIdx g => if i ∈ F then
      ⟪resolventHilbertEigenbasisSigma (I := I) (M := M) g i,
        smoothToLp (I := I) (M := M) g u⟫_ℝ ^ 2 else 0)
      (∑ i ∈ F, ⟪resolventHilbertEigenbasisSigma (I := I) (M := M) g i,
        smoothToLp (I := I) (M := M) g u⟫_ℝ ^ 2) := by
    have hsum : (∑ i ∈ F, (if i ∈ F then
        ⟪resolventHilbertEigenbasisSigma (I := I) (M := M) g i,
          smoothToLp (I := I) (M := M) g u⟫_ℝ ^ 2 else 0)) =
        ∑ i ∈ F, ⟪resolventHilbertEigenbasisSigma (I := I) (M := M) g i,
          smoothToLp (I := I) (M := M) g u⟫_ℝ ^ 2 :=
      Finset.sum_congr rfl fun i hi => if_pos hi
    rw [← hsum]
    exact hasSum_sum_of_ne_finset_zero (fun i hi => if_neg hi)
  have h4 := (h2.sub h3).mul_left Λ
  refine hasSum_le (fun i => ?_) h4 h1
  by_cases hi : i ∈ F
  · rw [if_pos hi, sub_self, mul_zero]
    exact mul_nonneg (laplacianEigenvalueOf_nonneg (I := I) (M := M) i.1) (sq_nonneg _)
  · rw [if_neg hi, sub_zero]
    exact mul_le_mul_of_nonneg_right (hF i hi) (sq_nonneg _)

end BryantVerification.SpectralGap
