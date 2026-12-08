import BryantSymmetry.RoundSphereLowering
import BryantSymmetry.DirichletSpectralBound
import DifferentialGeometry.Analysis.Elliptic.LichnerowiczSpectral
import DifferentialGeometry.Analysis.Elliptic.HarmonicRigidity

/-!
# The spectral gap of the round two-sphere

On the round unit sphere the eigenvalues of the Laplacian below `6` are `0` (constants) and `2`
(the coordinate functions):

* `eigen_eq_zero_of_lt_two`: an eigenfunction with eigenvalue in `(0, 2)` vanishes (Lichnerowicz,
  `Ric = g₀`);
* `eigen_low_classification`: every eigenfunction with eigenvalue `λ ∈ [0, 6)` has the form
  `c + ⟪v, ·⟫`. For `λ = 0` it is harmonic, hence constant. For `λ ≥ 2` write `λ = a (a + 1)`
  with `a ≥ 1`; the lowered functions `L_i ψ` of Part 92 (module `RoundSphereLowering`) are
  eigenfunctions with eigenvalue `a (a - 1) ∈ [0, 2)`. If `λ = 2` they are harmonic, hence
  constants `c_i`, and `ψ = Σ_i x_i L_i ψ = ⟪Σ c_i e_i, ·⟫`; if `2 < λ < 6` they vanish, and
  `a ψ = Σ_i x_i L_i ψ = 0`;
* **`round_sphere_gap`**: for a smooth function `φ` orthogonal to the constants and to the
  coordinate functions, `∫ |∇φ|² ≥ 6 ∫ φ²`. In the eigenbasis of the Laplacian (Part 89) every
  coefficient of `φ` with eigenvalue below `6` is the integral of `φ` against a function
  `c + ⟪v, ·⟫`, hence zero.

This is the spectral input of Lemma 2.10 of
[Brendle, arXiv 1202.1264](https://arxiv.org/abs/1202.1264): on a round level the fourth
eigenvalue is three times the first.
-/

noncomputable section
open Bundle Manifold Set Metric MeasureTheory
open scoped Manifold ContDiff InnerProductSpace RealInnerProductSpace
set_option maxHeartbeats 1600000

namespace BryantVerification.RoundSphere
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Operator
open DifferentialGeometry.Geometry.Connection DifferentialGeometry.Geometry.Curvature
open DifferentialGeometry.Analysis.Laplacian DifferentialGeometry.Integral.Measure
open DifferentialGeometry.Analysis.HeatEquation BryantVerification.SpectralGap

local notation "g₀" => roundMetric (E := E3) (n := 2)
local notation "μ₀" => riemannianVolumeMeasure (I := 𝓡 2) (M := S2) g₀

private local instance : MeasurableSpace S2 := borel S2
private local instance : BorelSpace S2 := ⟨rfl⟩

instance compactSpaceS2 : CompactSpace S2 := Metric.sphere.compactSpace _ _

instance connectedSpaceS2 : ConnectedSpace S2 := by
  have h : IsConnected (sphere (0 : E3) 1) :=
    isConnected_sphere (by
      rw [← Module.finrank_eq_rank, finrank_euclideanSpace_fin]
      exact_mod_cast (by norm_num : 1 < 2 + 1)) 0 zero_le_one
  exact isConnected_iff_connectedSpace.mp h

/-- The squared integral of a smooth function which does not vanish identically is positive. -/
theorem integral_sq_pos_of_ne_zero (φ : C^∞⟮𝓡 2, S2; ℝ⟯) {y₀ : S2} (hy : φ y₀ ≠ 0) :
    0 < ∫ y, φ y * φ y ∂μ₀ := by
  have := riemannianVolumeMeasure_isFiniteMeasureOnCompacts (I := 𝓡 2) (M := S2) g₀
  have := riemannianVolumeMeasure_isOpenPosMeasure (I := 𝓡 2) (M := S2) g₀
  exact (φ.contMDiff.continuous.mul φ.contMDiff.continuous).integral_pos_of_hasCompactSupport_nonneg_nonzero
    (HasCompactSupport.of_compactSpace _) (fun y => mul_self_nonneg (φ y))
    (mul_self_ne_zero.mpr hy)

/-- **Lichnerowicz on the round sphere**: an eigenfunction with eigenvalue in `(0, 2)`
vanishes. -/
theorem eigen_eq_zero_of_lt_two {mu : ℝ} (hmu0 : 0 < mu) (hmu2 : mu < 2)
    (φ : C^∞⟮𝓡 2, S2; ℝ⟯) (hφ : ∀ y, ΔG g₀ φ y = -mu * φ y) (y : S2) : φ y = 0 := by
  by_contra hy
  have hric : ∀ (x : S2) (X : TangentSpace (𝓡 2) x),
      ((Module.finrank ℝ (EuclideanSpace ℝ (Fin 2)) : ℝ) - 1) * 1 * (g₀).inner x X X ≤
        ricciTensor g₀ x X X := by
    intro x X
    rw [ricciTensor_roundSphere, finrank_euclideanSpace_fin]
    norm_num
  have hL := lichnerowicz_eigenvalue_ge_dim_mul_curvature_of_closed g₀ (by simp) one_pos
    φ.contMDiff hmu0 hφ hric (integral_sq_pos_of_ne_zero φ hy)
  rw [finrank_euclideanSpace_fin] at hL
  norm_num at hL
  linarith

/-- The standard orthonormal basis of `ℝ³`. -/
abbrev e3 : OrthonormalBasis (Fin (2 + 1)) ℝ E3 := EuclideanSpace.basisFun (Fin (2 + 1)) ℝ

/-- **The eigenfunctions below `6`**: an eigenfunction `Δψ = -λψ` with `0 ≤ λ < 6` has the form
`c + ⟪v, ·⟫`. -/
theorem eigen_low_classification {lam : ℝ} (hlam0 : 0 ≤ lam) (hlam6 : lam < 6)
    (ψ : C^∞⟮𝓡 2, S2; ℝ⟯) (hψ : ∀ y, ΔG g₀ ψ y = -lam * ψ y) :
    ∃ (c : ℝ) (v : E3), ∀ y : S2, ψ y = c + ⟪v, (y : E3)⟫ := by
  rcases lt_trichotomy lam 2 with hlt | heq | hgt
  · rcases eq_or_lt_of_le hlam0 with h0 | hpos
    · obtain ⟨c, hc⟩ := exists_eq_const_of_laplacian_eq_zero g₀ ψ
        (fun y => by rw [hψ y, ← h0]; ring)
      exact ⟨c, 0, fun y => by rw [hc y, inner_zero_left, add_zero]⟩
    · exact ⟨0, 0, fun y => by
        rw [eigen_eq_zero_of_lt_two hpos hlt ψ hψ y, inner_zero_left, add_zero]⟩
  · have hL : ∀ i, ∃ c : ℝ, ∀ y, lowering 1 (e3 i) ψ y = c := fun i =>
      exists_eq_const_of_laplacian_eq_zero g₀ (lowering 1 (e3 i) ψ) (fun y => by
        rw [laplacian_lowering (by rw [heq]; norm_num) (e3 i) ψ hψ y]
        ring)
    choose c hc using hL
    refine ⟨0, ∑ i, c i • e3 i, fun y => ?_⟩
    have hs := sum_coord_lowering e3 1 ψ y
    simp only [hc, one_mul] at hs
    rw [zero_add, sum_inner]
    simp only [real_inner_smul_left]
    rw [← hs]
    exact Finset.sum_congr rfl fun i _ => mul_comm _ _
  · set s := Real.sqrt (1 + 4 * lam) with hsdef
    have hs2 : s ^ 2 = 1 + 4 * lam := Real.sq_sqrt (by linarith)
    have hs0 : 0 ≤ s := Real.sqrt_nonneg _
    have hs3 : 3 < s := by nlinarith
    have hs5 : s < 5 := by nlinarith
    set a := (s - 1) / 2 with hadef
    have ha1 : 1 < a := by rw [hadef]; linarith
    have ha2 : a < 2 := by rw [hadef]; linarith
    have hla : lam = a * (a + 1) := by
      rw [hadef]
      nlinarith
    have hmu0 : 0 < a * (a - 1) := mul_pos (by linarith) (by linarith)
    have hmu2 : a * (a - 1) < 2 := by nlinarith
    have hzero : ∀ i y, lowering a (e3 i) ψ y = 0 := fun i y =>
      eigen_eq_zero_of_lt_two hmu0 hmu2 (lowering a (e3 i) ψ)
        (laplacian_lowering hla (e3 i) ψ hψ) y
    refine ⟨0, 0, fun y => ?_⟩
    have hs := sum_coord_lowering e3 a ψ y
    simp only [hzero, mul_zero, Finset.sum_const_zero] at hs
    rw [inner_zero_left, add_zero]
    have ha0 : a ≠ 0 := by linarith
    have : a * ψ y = 0 := hs.symm
    rcases mul_eq_zero.mp this with h | h
    · exact absurd h ha0
    · exact h

/-- **The spectral gap of the round two-sphere**: for a smooth function `φ` orthogonal to the
constants and to the coordinate functions, `∫ |∇φ|² ≥ 6 ∫ φ²`. -/
theorem round_sphere_gap (φ : C^∞⟮𝓡 2, S2; ℝ⟯) (h0 : ∫ y, φ y ∂μ₀ = 0)
    (h1 : ∀ v : E3, ∫ y, ⟪v, (y : E3)⟫ * φ y ∂μ₀ = 0) :
    6 * ∫ y, φ y ^ 2 ∂μ₀ ≤ ∫ y, normGradSqFun g₀ φ y ∂μ₀ := by
  have := riemannianVolumeMeasure_isFiniteMeasure_of_compactSpace (I := 𝓡 2) (M := S2) g₀
  let u : SmoothScalar g₀ := ⟨φ, φ.contMDiff⟩
  have hD := hasSum_dirichlet g₀ u
  have hS := hasSum_sq_coeff g₀ u
  refine hasSum_le (fun i => ?_) (hS.mul_left 6) hD
  by_cases hi : 6 ≤ laplacianEigenvalueOf i.1.val
  · exact mul_le_mul_of_nonneg_right hi (sq_nonneg _)
  · have hi' : laplacianEigenvalueOf i.1.val < 6 := not_le.mp hi
    obtain ⟨s, hs_ae, hs_eig⟩ := laplacianEigenfunction_smooth_representative g₀ i
    obtain ⟨c, v, hcv⟩ := eigen_low_classification
      (laplacianEigenvalueOf_nonneg (I := 𝓡 2) (M := S2) i.1) hi' ⟨s.toFun, s.smooth⟩ hs_eig
    have hae : (⇑(resolventHilbertEigenbasisSigma (I := 𝓡 2) (M := S2) g₀ i) : S2 → ℝ)
        =ᵐ[μ₀] s.toFun := hs_ae
    have hbasis : resolventHilbertEigenbasisSigma (I := 𝓡 2) (M := S2) g₀ i =
        smoothToLp (I := 𝓡 2) (M := S2) g₀ s := by
      apply Lp.ext
      rw [smoothToLp_apply]
      exact hae.trans (MemLp.coeFn_toLp _).symm
    have hcoef : ⟪resolventHilbertEigenbasisSigma (I := 𝓡 2) (M := S2) g₀ i,
        smoothToLp (I := 𝓡 2) (M := S2) g₀ u⟫_ℝ = 0 := by
      rw [hbasis, smoothToLp_inner_eq_integral_mul]
      have hfun : (fun y => s.toFun y * u.toFun y) =
          fun y => c * φ y + ⟪v, (y : E3)⟫ * φ y := by
        funext y
        change s.toFun y * φ y = _
        rw [show s.toFun y = c + ⟪v, (y : E3)⟫ from hcv y]
        ring
      have hint1 : Integrable (fun y : S2 => c * φ y) μ₀ :=
        (continuous_const.mul φ.contMDiff.continuous).integrable_of_hasCompactSupport
          (HasCompactSupport.of_compactSpace _)
      have hint2 : Integrable (fun y : S2 => ⟪v, (y : E3)⟫ * φ y) μ₀ :=
        ((continuous_const.inner continuous_subtype_val).mul
          φ.contMDiff.continuous).integrable_of_hasCompactSupport
          (HasCompactSupport.of_compactSpace _)
      rw [hfun, integral_add hint1 hint2, integral_const_mul, h0, h1 v]
      ring
    rw [hcoef]
    norm_num

end BryantVerification.RoundSphere
