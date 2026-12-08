import BryantSymmetry.ScalarHessianGradient
import BryantSymmetry.RicciNormRoundness

/-! Lemma 2.9 of Brendle's paper in extrinsic form, in the Euclidean charts.

For a level of the potential with unit normal `ν` and mean curvature `H` the Laplacian of
the level applied to `R` is `ΔR - D²R(ν, ν) - H ν(R)`. With `N = ∇φ` (so `∇F = -N`),
`s = |N|²`, `ρ = Ric(N, N)`, `q = dR(N)` and `L = tr(∇dR)` this is
`L - D²R(N, N)/s + (R - ρ/s) q/s`, and the expression `⟨∇F, ∇R⟩ + Δ_Σ R + R²` of the lemma,
multiplied by `s²`, is `s² (L - q + R²) - s D²R(N, N) + (s R - ρ) q`. It is `O(R² √R)`.
The identification of the extrinsic expression with the Laplacian of the level as a
Riemannian manifold is not part of this module. -/

noncomputable section
open Bundle Manifold Set Filter
open scoped Manifold ContDiff Topology BigOperators
set_option backward.isDefEq.respectTransparency false
set_option maxHeartbeats 1600000

namespace BryantVerification.Roundness
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Operator
open DifferentialGeometry.Geometry.Connection DifferentialGeometry.Geometry.Curvature
open DifferentialGeometry.Tensor0SBundle DifferentialGeometry.CheegerGromovCompactness
open DifferentialGeometry.PDE.RicciFlow DifferentialGeometry.PDE.RicciFlow.Perelman.KappaSolutions
open BryantVerification.UpstreamAdapter BryantVerification.Symmetry BryantVerification.Killing
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace

/-- The three terms of the extrinsic form of the lemma. -/
theorem level_equation_real {s L q R ρ H Nq K₁ KH σ n η C c : ℝ}
    (hq : q = 2 * ρ) (hEq : q - L = 2 * Nq) (h41 : s ^ 2 * |2 * Nq - R ^ 2| ≤ K₁ * R ^ 3)
    (hH : |H| ≤ KH * (R ^ 2 * σ) * n) (hρ0 : 0 ≤ ρ) (hρ : 2 * ρ ≤ η * R ^ 2)
    (hs0 : 0 ≤ s) (hsC : s ≤ C) (hσ0 : 0 ≤ σ) (hσσ : σ * σ = R) (hσc : σ ≤ c)
    (hnc : n ≤ c) (hR : 0 ≤ R) (hRC : R ≤ C) (hη : 0 ≤ η) (hK₁ : 0 ≤ K₁) (hKH : 0 ≤ KH)
    (hC : 0 ≤ C) :
    |s ^ 2 * (L - q + R ^ 2) - s * H + (s * R - ρ) * q| ≤
      (K₁ + C * KH + (C + η * C / 2) * η) * c * (R ^ 2 * σ) := by
  have hc0 : 0 ≤ c := hσ0.trans hσc
  have hq0 : 0 ≤ R ^ 2 * σ := mul_nonneg (sq_nonneg R) hσ0
  have hR3 : R ^ 3 ≤ c * (R ^ 2 * σ) := by
    have e : R ^ 3 = R ^ 2 * σ * σ := by rw [mul_assoc, hσσ]; ring
    rw [e]
    calc R ^ 2 * σ * σ ≤ R ^ 2 * σ * c := mul_le_mul_of_nonneg_left hσc hq0
      _ = c * (R ^ 2 * σ) := by ring
  have t1 : |s ^ 2 * (L - q + R ^ 2)| ≤ K₁ * c * (R ^ 2 * σ) := by
    have e1 : s ^ 2 * (L - q + R ^ 2) = -(s ^ 2 * (2 * Nq - R ^ 2)) := by
      have h0 : L - q + R ^ 2 = -(2 * Nq - R ^ 2) := by linarith
      rw [h0]
      ring
    rw [e1, abs_neg, abs_mul, abs_of_nonneg (sq_nonneg s)]
    calc s ^ 2 * |2 * Nq - R ^ 2| ≤ K₁ * R ^ 3 := h41
      _ ≤ K₁ * (c * (R ^ 2 * σ)) := mul_le_mul_of_nonneg_left hR3 hK₁
      _ = K₁ * c * (R ^ 2 * σ) := by ring
  have t2 : |s * H| ≤ C * KH * c * (R ^ 2 * σ) := by
    rw [abs_mul, abs_of_nonneg hs0]
    have hH' : |H| ≤ KH * (R ^ 2 * σ) * c :=
      hH.trans (mul_le_mul_of_nonneg_left hnc (mul_nonneg hKH hq0))
    calc s * |H| ≤ C * (KH * (R ^ 2 * σ) * c) := mul_le_mul hsC hH' (abs_nonneg _) hC
      _ = C * KH * c * (R ^ 2 * σ) := by ring
  have t3 : |(s * R - ρ) * q| ≤ (C + η * C / 2) * η * c * (R ^ 2 * σ) := by
    have hq0' : 0 ≤ q := by rw [hq]; linarith
    have hqle : q ≤ η * R ^ 2 := by rw [hq]; exact hρ
    have hRR : R ^ 2 ≤ C * R := by
      rw [pow_two]
      exact mul_le_mul_of_nonneg_right hRC hR
    have hCR : 0 ≤ C * R := mul_nonneg hC hR
    have hηCR : η * R ^ 2 ≤ η * (C * R) := mul_le_mul_of_nonneg_left hRR hη
    have habs : |s * R - ρ| ≤ (C + η * C / 2) * R := by
      have h1 : 0 ≤ s * R := mul_nonneg hs0 hR
      have h2 : s * R ≤ C * R := mul_le_mul_of_nonneg_right hsC hR
      have h3 : 0 ≤ η * (C * R) := mul_nonneg hη hCR
      have e : (C + η * C / 2) * R = C * R + η * (C * R) / 2 := by ring
      rw [e, abs_le]
      constructor <;> linarith
    rw [abs_mul, abs_of_nonneg hq0']
    have hcoef : 0 ≤ (C + η * C / 2) * R :=
      mul_nonneg (by have := mul_nonneg hη hC; linarith) hR
    have hcoef2 : 0 ≤ (C + η * C / 2) * η :=
      mul_nonneg (by have := mul_nonneg hη hC; linarith) hη
    calc |s * R - ρ| * q ≤ (C + η * C / 2) * R * (η * R ^ 2) :=
          mul_le_mul habs hqle hq0' hcoef
      _ = (C + η * C / 2) * η * R ^ 3 := by ring
      _ ≤ (C + η * C / 2) * η * (c * (R ^ 2 * σ)) := mul_le_mul_of_nonneg_left hR3 hcoef2
      _ = (C + η * C / 2) * η * c * (R ^ 2 * σ) := by ring
  have e : s ^ 2 * (L - q + R ^ 2) - s * H + (s * R - ρ) * q =
      s ^ 2 * (L - q + R ^ 2) + -(s * H) + (s * R - ρ) * q := by ring
  have tri := abs_add_three (s ^ 2 * (L - q + R ^ 2)) (-(s * H)) ((s * R - ρ) * q)
  rw [abs_neg] at tri
  rw [e]
  calc _ ≤ |s ^ 2 * (L - q + R ^ 2)| + |s * H| + |(s * R - ρ) * q| := tri
    _ ≤ K₁ * c * (R ^ 2 * σ) + C * KH * c * (R ^ 2 * σ) +
        (C + η * C / 2) * η * c * (R ^ 2 * σ) := by linarith
    _ = (K₁ + C * KH + (C + η * C / 2) * η) * c * (R ^ 2 * σ) := by ring

variable {M : Type*} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M] [SigmaCompactSpace M]
  {g : SmoothRiemannianMetric (model 3) M} {f : C^∞⟮model 3, M; ℝ⟯} {kappa : ℝ}
attribute [local instance] r17ThreeCharted r17Three_isManifold r17ThreeTangentT2

private local instance : NeZero (Module.finrank ℝ (EuclideanSpace ℝ (Fin 3))) := ⟨by simp⟩
private local instance : IsManifold (model 3) 1 M := IsManifold.of_le (n := ∞) (by decide)
private local instance : IsManifold (𝓡 3) 1 M := IsManifold.of_le (n := ∞) (by decide)
private local instance : IsManifold (𝓡 3) 2 M := IsManifold.of_le (n := ∞) (by decide)

omit [SigmaCompactSpace M] in
/-- The squared length of the gradient of the potential in the two chart structures. -/
theorem r17_gradient_normSq (x : M) :
    (r17ThreeMetric g).inner x (gradFun (r17ThreeMetric g) (r17ThreePotential f) x)
        (gradFun (r17ThreeMetric g) (r17ThreePotential f) x) =
      g.inner x (gradFun g (paperPotential f) x) (gradFun g (paperPotential f) x) := by
  rw [r17_gradient_equiv, r17_inner_equiv]
  simp only [map_neg, neg_apply, neg_neg]

omit [SigmaCompactSpace M] in
/-- The Ricci tensor on the gradient of the potential in the two chart structures. -/
theorem r17_ricci_gradient (x : M) :
    ricciTensor (r17ThreeMetric g) x (gradFun (r17ThreeMetric g) (r17ThreePotential f) x)
        (gradFun (r17ThreeMetric g) (r17ThreePotential f) x) =
      ricciTensor g x (gradFun g (paperPotential f) x) (gradFun g (paperPotential f) x) := by
  rw [r17_gradient_equiv, r17_ricci_equiv]
  simp only [map_neg, neg_apply, neg_neg]

/-- The square of the norm of the Ricci tensor in the two chart structures. -/
theorem r17_ricci_normSq (x : M) :
    normSq0S (r17ThreeMetric g) x 2 (metricRicciAt (r17ThreeMetric g) x) =
      normSq0S g x 2 (metricRicciAt g x) := by
  have hc := ricciNormSq_cross g (r17ThreeEquiv M) x
  rw [metricRicci_apply, metricRicci_apply] at hc
  exact hc

/-- Lemma 2.9 of the paper in extrinsic form, multiplied by `|N|⁴`, in terms of the scalar
curvature: `|s² (L - q + R²) - s D²R(N, N) + (s R - ρ) q| ≤ K R² √R`. -/
theorem steady_three_level_scalar_equation (h : SteadyNoncollapsed3 g f kappa) :
    ∃ K : ℝ, 0 < K ∧ ∀ x : M,
      |(r17ThreeMetric g).inner x (gradFun (r17ThreeMetric g) (r17ThreePotential f) x)
              (gradFun (r17ThreeMetric g) (r17ThreePotential f) x) ^ 2 *
            (scalarLapField (r17ThreeMetric g) x Fin.elim0 -
              scalarGradField (r17ThreeMetric g) (r17ThreePotential f) x Fin.elim0 +
              metricScalarAt g x ^ 2) -
          (r17ThreeMetric g).inner x (gradFun (r17ThreeMetric g) (r17ThreePotential f) x)
              (gradFun (r17ThreeMetric g) (r17ThreePotential f) x) *
            scalarHess (r17ThreeMetric g) x
              (vec2 (gradFun (r17ThreeMetric g) (r17ThreePotential f) x)
                (gradFun (r17ThreeMetric g) (r17ThreePotential f) x)) +
          ((r17ThreeMetric g).inner x (gradFun (r17ThreeMetric g) (r17ThreePotential f) x)
                (gradFun (r17ThreeMetric g) (r17ThreePotential f) x) * metricScalarAt g x -
              ricciTensor (r17ThreeMetric g) x
                (gradFun (r17ThreeMetric g) (r17ThreePotential f) x)
                (gradFun (r17ThreeMetric g) (r17ThreePotential f) x)) *
            scalarGradField (r17ThreeMetric g) (r17ThreePotential f) x Fin.elim0| ≤
        K * (metricScalarAt g x ^ 2 * Real.sqrt (metricScalarAt g x)) := by
  obtain ⟨C, hC, hid, _⟩ := steady_potential_gradient_energy h
  obtain ⟨η, hη, hRic⟩ := steady_scalar_time_control h
  obtain ⟨K₁, hK₁, h41⟩ := steady_ricci_normSq_scalar_bound h
  obtain ⟨KH, hKH, hH⟩ := steady_three_scalarHess_gradient_bound h
  refine ⟨(K₁ + C * KH + (C + η * C / 2) * η) * Real.sqrt C + 1, by positivity, fun x => ?_⟩
  have hR : 0 < metricScalarAt g x := steady_scalar_positive h x
  have hs0 := metric_self_nonneg g x (gradFun g (paperPotential f) x)
  have hsC : g.inner x (gradFun g (paperPotential f) x) (gradFun g (paperPotential f) x) ≤ C := by
    linarith [hid x]
  have hRC : metricScalarAt g x ≤ C := by linarith [hid x]
  have hq : scalarGradField (r17ThreeMetric g) (r17ThreePotential f) x Fin.elim0 =
      2 * ricciTensor (r17ThreeMetric g) x
        (gradFun (r17ThreeMetric g) (r17ThreePotential f) x)
        (gradFun (r17ThreeMetric g) (r17ThreePotential f) x) := by
    rw [scalarGradField_apply]
    exact gradientRicciSoliton_differential_scalar (steady_three_soliton h) x _
  have hEq := soliton_scalar_trace_equation (steady_three_soliton h) x
  have h41x := h41 x
  rw [← r17_gradient_normSq (g := g) (f := f) x, ← r17_ricci_normSq (g := g) x] at h41x
  have hρ := hRic x
  rw [← r17_ricci_gradient (g := g) (f := f) x] at hρ
  rw [← r17_gradient_normSq (g := g) (f := f) x] at hs0 hsC
  have hmain := level_equation_real hq hEq h41x
    (hH x (gradFun (r17ThreeMetric g) (r17ThreePotential f) x)) hρ.1 hρ.2 hs0 hsC
    (Real.sqrt_nonneg _) (Real.mul_self_sqrt hR.le) (Real.sqrt_le_sqrt hRC)
    (Real.sqrt_le_sqrt hsC) hR.le hRC (by linarith) hK₁.le hKH.le hC.le
  have hq0 : 0 ≤ metricScalarAt g x ^ 2 * Real.sqrt (metricScalarAt g x) := by positivity
  calc _ ≤ (K₁ + C * KH + (C + η * C / 2) * η) * Real.sqrt C *
        (metricScalarAt g x ^ 2 * Real.sqrt (metricScalarAt g x)) := hmain
    _ ≤ ((K₁ + C * KH + (C + η * C / 2) * η) * Real.sqrt C + 1) *
        (metricScalarAt g x ^ 2 * Real.sqrt (metricScalarAt g x)) :=
      mul_le_mul_of_nonneg_right (by linarith) hq0

end BryantVerification.Roundness
