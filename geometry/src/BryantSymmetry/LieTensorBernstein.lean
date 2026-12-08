import BryantSymmetry.CubicWeight
import BryantSymmetry.VectorSublevelEstimate
import BryantSymmetry.ScalarPotentialComparison
import BryantSymmetry.GradientNormalizationGauge

/-! Decay of the Lie derivative tensor of a corrected field.

Let `u` be the shifted potential of a steady noncollapsed soliton, `U` a smooth field and `V`
a smooth field with the same vector drift, so that `W = U - V` has zero drift and
`h = L_W g` is a symmetric tensor in the kernel of `T` (`steady_tensorDrift_lie`). If
`|P U| ≤ B u^(-9/16)`, `|V| ≤ K u^(15/32)` and `|L_U g| ≤ H u^(-1/32)`, then
`|h| ≤ C u^(-1/32)` (`steady_lie_defect_decay`).

The proof is a Bernstein estimate with the scalar maximum principle on the compact sublevels.
For `c = 2 u(y)` the function

    Φ = (c - u)² u |h|² + A c² |V|² + D' c² u^(15/16)

has nonnegative weighted Laplacian on `{u ≤ c}`: the Bochner formula for `|h|²` and the
Anderson--Chow inequality bound the first term below by `-C₃ c² |h|²`, the Bochner formula
for `|V|²` gives `2 |∇V|² ≥ |L_V g|² / 2 ≥ |h|²/4 - |L_U g|²/2`, and the power barrier absorbs
the remaining source terms. On the level `u = c` the first term vanishes, so `Φ` is bounded
there by the bound of `V`; at `y` the first term is `u(y)³ |h(y)|²`. No derivative of the
drift of `U` and no interior parabolic estimate is used. -/
noncomputable section
open Bundle Manifold Set
open scoped Manifold ContDiff BigOperators
set_option backward.isDefEq.respectTransparency false
set_option maxHeartbeats 1600000

namespace BryantVerification.Killing
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Operator
open DifferentialGeometry.Geometry.Connection DifferentialGeometry.Geometry.Curvature
open DifferentialGeometry.Tensor0SBundle
open DifferentialGeometry.PDE.RicciFlow
open DifferentialGeometry.PDE.DeTurck DifferentialGeometry.PDE.RicciFlow.Pullback
open BryantVerification.UpstreamAdapter BryantVerification.Symmetry
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace

/-- The mixed term of the Bernstein estimate is absorbed by the gradient term and the
zero order term. -/
theorem bernstein_cross_term {a t ψ G N C c : ℝ} (ha : a ^ 2 ≤ 4 * c ^ 2 * ψ)
    (ht : t ^ 2 ≤ 4 * C * N * G) (hψ : 0 ≤ ψ) (hG : 0 ≤ G) (hN : 0 ≤ N) (hC : 0 ≤ C) :
    -(2 * ψ * G + 16 * c ^ 2 * C * N) ≤ 2 * a * t := by
  have hS : 0 ≤ 2 * ψ * G + 16 * c ^ 2 * C * N := by positivity
  have hprod : a ^ 2 * t ^ 2 ≤ (4 * c ^ 2 * ψ) * (4 * C * N * G) :=
    mul_le_mul ha ht (sq_nonneg t) (by positivity)
  have hexp : (2 * a * t) ^ 2 = 4 * (a ^ 2 * t ^ 2) := by ring
  have hsq : (2 * a * t) ^ 2 ≤ (2 * ψ * G + 16 * c ^ 2 * C * N) ^ 2 := by
    rw [hexp]
    nlinarith [sq_nonneg (2 * ψ * G - 16 * c ^ 2 * C * N)]
  exact (abs_le_of_sq_le_sq' hsq hS).1

theorem rpow_neg_thirtysecond_sq {u : ℝ} (hu : 0 < u) :
    (u ^ (-(1 / 32 : ℝ))) ^ 2 = u ^ (-(1 / 16 : ℝ)) := by
  rw [← Real.rpow_natCast, ← Real.rpow_mul hu.le]
  norm_num

theorem rpow_fifteen_thirtysecond_sq {u : ℝ} (hu : 0 < u) :
    (u ^ (15 / 32 : ℝ)) ^ 2 = u ^ (15 / 16 : ℝ) := by
  rw [← Real.rpow_natCast, ← Real.rpow_mul hu.le]
  norm_num

theorem rpow_drift_field_product {u : ℝ} (hu : 1 ≤ u) :
    u ^ (-(9 / 16 : ℝ)) * u ^ (15 / 32 : ℝ) ≤ u ^ (-(1 / 16 : ℝ)) := by
  have hu0 : 0 < u := lt_of_lt_of_le zero_lt_one hu
  rw [← Real.rpow_add hu0]
  exact Real.rpow_le_rpow_of_exponent_le hu (by norm_num)

variable {M : Type*} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M] [SigmaCompactSpace M]
  {g : SmoothRiemannianMetric (model 3) M} {f : C^∞⟮model 3, M; ℝ⟯} {kappa : ℝ}
private local instance : NeZero (Module.finrank ℝ (Model 3)) := ⟨by simp [Model]⟩

/-- The differential inequality for the weighted squared norm of a symmetric tensor in the
kernel of `T`. -/
theorem kernel_weighted_norm_laplacian_lower (h : SteadyNoncollapsed3 g f kappa) (p : M)
    (A : Tensor0SField (I := model 3) (M := M) (n := ∞) 2)
    (hT : tensorDriftField g f A = 0)
    (hsym : ∀ x v w, A x (vec2 v w) = A x (vec2 w v))
    {C b : ℝ} (hC : 0 ≤ C)
    (hLu : ∀ x, weightedLaplacian g f (shiftedPotential f p) x = C)
    (hE : ∀ x, g.inner x (gradFun g (shiftedPotential f p) x)
      (gradFun g (shiftedPotential f p) x) ≤ C)
    (hR : ∀ x, metricScalarAt g x * shiftedPotential f p x ≤ b)
    {c : ℝ} (hc : 2 ≤ c) (x : M) (hu1 : 1 ≤ shiftedPotential f p x)
    (hux : shiftedPotential f p x ≤ c) :
    -(c ^ 2 * (4 * b + 20 * C) * tensorNormSquared g A x) ≤
      weightedLaplacian g f
        (cubicWeight (shiftedPotential f p) c * tensorNormSquared g A) x := by
  have hE0 : 0 ≤ g.inner x (gradFun g (shiftedPotential f p) x)
      (gradFun g (shiftedPotential f p) x) := metric_inner_self_nonneg g x _
  have hG0 : 0 ≤ normSq0S g x 3 (metricNabla0S g A x) := normSq0S_nonneg g x 3 _
  have hN0 : 0 ≤ tensorNormSquared g A x := normSq0S_nonneg g x 2 _
  have hRpos : 0 < metricScalarAt g x := steady_scalar_positive h x
  have hψx : cubicWeight (shiftedPotential f p) c x =
      (c - shiftedPotential f p x) ^ 2 * shiftedPotential f p x :=
    cubicWeight_apply _ c x
  have hψ0 : 0 ≤ cubicWeight (shiftedPotential f p) c x := by
    rw [hψx]
    positivity
  have hLN : weightedLaplacian g f (tensorNormSquared g A) x =
      2 * inner0S g x 2 (weightedRoughLaplacian0S g f A x) (A x) +
        2 * normSq0S g x 3 (metricNabla0S g A x) :=
    weightedLaplacian_normSq0S g f A x
  have hker := steady_kernel_inner_lower h A hT hsym x
  have hLψ := cubicWeight_weightedLaplacian g f (shiftedPotential f p) c x
  rw [hLu] at hLψ
  have hgrad := cubicWeight_gradient_inner g (shiftedPotential f p) c x
    (gradFun g (tensorNormSquared g A) x)
  have hK := tensor_normSq_gradient_bound g A x
  have hcs := DifferentialGeometry.Analysis.Laplacian.metric_inner_cauchy_schwarz_sq g x
    (gradFun g (shiftedPotential f p) x) (gradFun g (tensorNormSquared g A) x)
  have ht : (g.inner x (gradFun g (shiftedPotential f p) x)
      (gradFun g (tensorNormSquared g A) x)) ^ 2 ≤
      4 * C * tensorNormSquared g A x * normSq0S g x 3 (metricNabla0S g A x) := by
    refine hcs.trans ?_
    have hm := mul_le_mul (hE x) hK (metric_inner_self_nonneg g x _) hC
    linarith
  have ha : ((c - shiftedPotential f p x) * (c - 3 * shiftedPotential f p x)) ^ 2 ≤
      4 * c ^ 2 * cubicWeight (shiftedPotential f p) c x := by
    rw [hψx]
    have h1 : (c - 3 * shiftedPotential f p x) ^ 2 ≤ 4 * c ^ 2 * shiftedPotential f p x := by
      nlinarith
    have h2 := mul_le_mul_of_nonneg_left h1 (sq_nonneg (c - shiftedPotential f p x))
    nlinarith
  have hcross := bernstein_cross_term ha ht hψ0 hG0 hN0 hC
  have hψR : cubicWeight (shiftedPotential f p) c x * metricScalarAt g x ≤ c ^ 2 * b := by
    rw [hψx]
    have h1 : (c - shiftedPotential f p x) ^ 2 ≤ c ^ 2 := by nlinarith
    have h2 := mul_le_mul h1 (hR x) (by positivity) (by positivity)
    nlinarith
  have hLψlow : -(4 * c ^ 2 * C) ≤
      (c - shiftedPotential f p x) ^ 2 * C -
        2 * shiftedPotential f p x * (c - shiftedPotential f p x) * C +
          (2 * shiftedPotential f p x - 4 * (c - shiftedPotential f p x)) *
            g.inner x (gradFun g (shiftedPotential f p) x)
              (gradFun g (shiftedPotential f p) x) := by
    have h1 : 0 ≤ (c - shiftedPotential f p x) ^ 2 * C := by positivity
    have h2 : 2 * shiftedPotential f p x * (c - shiftedPotential f p x) * C ≤
        2 * c ^ 2 * C := by
      have h3 : shiftedPotential f p x * (c - shiftedPotential f p x) ≤ c ^ 2 := by nlinarith
      nlinarith
    have h4 : -(4 * c * C) ≤ (2 * shiftedPotential f p x -
        4 * (c - shiftedPotential f p x)) *
          g.inner x (gradFun g (shiftedPotential f p) x)
            (gradFun g (shiftedPotential f p) x) := by
      nlinarith [hE x]
    have h5 : 4 * c * C ≤ 2 * c ^ 2 * C := by
      nlinarith [mul_nonneg (by linarith : (0 : ℝ) ≤ c - 2)
        (mul_nonneg (by linarith : (0 : ℝ) ≤ c) hC)]
    linarith
  rw [weightedLaplacian_mul, hLN, hLψ, hgrad]
  have ht1 : 2 * cubicWeight (shiftedPotential f p) c x *
        normSq0S g x 3 (metricNabla0S g A x) -
      4 * c ^ 2 * b * tensorNormSquared g A x ≤
      cubicWeight (shiftedPotential f p) c x *
        (2 * inner0S g x 2 (weightedRoughLaplacian0S g f A x) (A x) +
          2 * normSq0S g x 3 (metricNabla0S g A x)) := by
    have h1 := mul_le_mul_of_nonneg_left hker hψ0
    have h2 := mul_le_mul_of_nonneg_right hψR hN0
    change _ ≤ cubicWeight (shiftedPotential f p) c x *
      (2 * inner0S g x 2 (weightedRoughLaplacian0S g f A x) (A x) +
        2 * normSq0S g x 3 (metricNabla0S g A x))
    have h3 : tensorNormSquared g A x = normSq0S g x 2 (A x) := rfl
    rw [h3] at h2 ⊢
    nlinarith
  have ht2 : -(4 * c ^ 2 * C) * tensorNormSquared g A x ≤
      tensorNormSquared g A x *
        ((c - shiftedPotential f p x) ^ 2 * C -
          2 * shiftedPotential f p x * (c - shiftedPotential f p x) * C +
            (2 * shiftedPotential f p x - 4 * (c - shiftedPotential f p x)) *
              g.inner x (gradFun g (shiftedPotential f p) x)
                (gradFun g (shiftedPotential f p) x)) := by
    have h1 := mul_le_mul_of_nonneg_left hLψlow hN0
    linarith
  linarith

/-- **Decay of the Lie derivative tensor of the corrected field.** -/
theorem steady_lie_defect_decay (h : SteadyNoncollapsed3 g f kappa) (p : M)
    (hu : ∀ x, 1 ≤ shiftedPotential f p x) (U V : SmoothVectorField M) (B K H : ℝ)
    (hPV : ∀ x, vectorDrift g f V x = vectorDrift g f U x)
    (hQ : ∀ x, Real.sqrt (g.inner x (vectorDrift g f U x) (vectorDrift g f U x)) ≤
      B * (shiftedPotential f p x) ^ (-(9 / 16 : ℝ)))
    (hV : ∀ x, metricFieldNorm g V x ≤ K * (shiftedPotential f p x) ^ (15 / 32 : ℝ))
    (hLU : ∀ x, metricTensorNorm g (metricLieTensor g U) x ≤
      H * (shiftedPotential f p x) ^ (-(1 / 32 : ℝ))) :
    TensorPowerDecay g (shiftedPotential f p) (1 / 32) (metricLieTensor g (U - V)) := by
  classical
  have hu0 : ∀ x, 0 < shiftedPotential f p x := fun x => lt_of_lt_of_le zero_lt_one (hu x)
  obtain ⟨C, hC, hid⟩ := hamilton_constant_positive h
  have hLu : ∀ x, weightedLaplacian g f (shiftedPotential f p) x = C :=
    shiftedPotential_weighted_laplacian h.steady hid p
  have hE : ∀ x, g.inner x (gradFun g (shiftedPotential f p) x)
      (gradFun g (shiftedPotential f p) x) ≤ C := by
    intro x
    rw [shiftedPotential_gradient, paperPotential_gradient]
    simp only [map_neg, neg_apply, neg_neg]
    linarith [hid x, steady_scalar_positive h x]
  obtain ⟨p', a', b, _, hb, hu', hRb⟩ := steady_scalar_potential_comparison h
  have hF : paperPotential f p' = paperPotential f p := by
    have h1 := hu' p
    have h2 := hu p'
    change 1 ≤ paperPotential f p + (1 - paperPotential f p') at h1
    change 1 ≤ paperPotential f p' + (1 - paperPotential f p) at h2
    linarith
  have hueq : ∀ x, shiftedPotential f p' x = shiftedPotential f p x := by
    intro x
    change paperPotential f x + (1 - paperPotential f p') =
      paperPotential f x + (1 - paperPotential f p)
    rw [hF]
  have hR : ∀ x, metricScalarAt g x * shiftedPotential f p x ≤ b := by
    intro x
    have hx := (hRb x).2
    rw [hueq x] at hx
    exact (le_div_iff₀ (hu0 x)).mp hx
  -- the tensor of the corrected field
  have hPW : ∀ x, vectorDrift g f (U - V) x = 0 := vector_correction_homogeneous g f U V hPV
  have hker : tensorDriftField g f (metricLieTensor g (U - V)) = 0 :=
    steady_tensorDrift_lie_eq_zero h.steady (U - V) hPW
  have hsym : ∀ x v w, metricLieTensor g (U - V) x (vec2 v w) =
      metricLieTensor g (U - V) x (vec2 w v) :=
    fun x v w => metricLieTensor_symm g (U - V) x v w
  have hsplit : ∀ x, metricLieTensor g (U - V) x =
      metricLieTensor g U x - metricLieTensor g V x := by
    intro x
    apply tensor0SSpace_ext 2
    intro slots
    have hv : slots = vec2 (slots 0) (slots 1) := by
      funext i
      fin_cases i <;> rfl
    rw [hv, Tensor0SSpace.sub_apply, metricLieTensor_apply, metricLieTensor_apply,
      metricLieTensor_apply]
    have hUV : U - V = U + (-1 : ℝ) • V := by
      rw [neg_one_smul, sub_eq_add_neg]
    rw [hUV, lieDerivMetric_add_vectorField, lieDerivMetric_smul_vectorField]
    ring
  -- pointwise bounds of the data
  have hNU : ∀ x, normSq0S g x 2 (metricLieTensor g U x) ≤
      H ^ 2 * (shiftedPotential f p x) ^ (-(1 / 16 : ℝ)) := by
    intro x
    have hn := normSq0S_nonneg g x 2 (metricLieTensor g U x)
    have hs : (Real.sqrt (normSq0S g x 2 (metricLieTensor g U x))) ^ 2 =
        normSq0S g x 2 (metricLieTensor g U x) := Real.sq_sqrt hn
    have hle := pow_le_pow_left₀ (Real.sqrt_nonneg _) (hLU x) 2
    change (Real.sqrt (normSq0S g x 2 (metricLieTensor g U x))) ^ 2 ≤ _ at hle
    rw [hs, mul_pow, rpow_neg_thirtysecond_sq (hu0 x)] at hle
    exact hle
  have hNsplit : ∀ x, tensorNormSquared g (metricLieTensor g (U - V)) x ≤
      2 * normSq0S g x 2 (metricLieTensor g U x) + 8 * frobeniusSqGradVector g V x := by
    intro x
    change normSq0S g x 2 (metricLieTensor g (U - V) x) ≤ _
    rw [hsplit x]
    have h1 := _root_.Tensor0SBundle.normSq0S_sub_le g x 2 (metricLieTensor g U x)
      (metricLieTensor g V x)
    have h2 := lie_tensor_normSq_le_frobenius g V x
    linarith
  have hVsq : ∀ x, vectorNormSquared g V x ≤
      K ^ 2 * (shiftedPotential f p x) ^ (15 / 16 : ℝ) := by
    intro x
    have hn : 0 ≤ g.inner x (V x) (V x) := metric_inner_self_nonneg g x _
    have hs : (Real.sqrt (g.inner x (V x) (V x))) ^ 2 = g.inner x (V x) (V x) :=
      Real.sq_sqrt hn
    have hle := pow_le_pow_left₀ (Real.sqrt_nonneg _) (hV x) 2
    change (Real.sqrt (g.inner x (V x) (V x))) ^ 2 ≤ _ at hle
    rw [hs, mul_pow, rpow_fifteen_thirtysecond_sq (hu0 x)] at hle
    exact hle
  have hprodle : ∀ x, Real.sqrt (g.inner x (vectorDrift g f U x) (vectorDrift g f U x)) *
      Real.sqrt (g.inner x (V x) (V x)) ≤
      B * K * (shiftedPotential f p x) ^ (-(9 / 16 : ℝ)) *
        (shiftedPotential f p x) ^ (15 / 32 : ℝ) := by
    intro x
    have h1 := mul_le_mul (hQ x) (hV x) (Real.sqrt_nonneg _)
      ((Real.sqrt_nonneg _).trans (hQ x))
    change _ * Real.sqrt (g.inner x (V x) (V x)) ≤ _ at h1
    linarith
  have hBK : 0 ≤ B * K := by
    have h1 := hprodle p
    have h2 : 0 ≤ Real.sqrt (g.inner p (vectorDrift g f U p) (vectorDrift g f U p)) *
        Real.sqrt (g.inner p (V p) (V p)) :=
      mul_nonneg (Real.sqrt_nonneg _) (Real.sqrt_nonneg _)
    have h3 : 0 < (shiftedPotential f p p) ^ (-(9 / 16 : ℝ)) *
        (shiftedPotential f p p) ^ (15 / 32 : ℝ) :=
      mul_pos (Real.rpow_pos_of_pos (hu0 p) _) (Real.rpow_pos_of_pos (hu0 p) _)
    by_contra hneg
    rw [not_le] at hneg
    have h4 := mul_neg_of_neg_of_pos hneg h3
    linarith
  have hpair : ∀ x, -(B * K * (shiftedPotential f p x) ^ (-(1 / 16 : ℝ))) ≤
      g.inner x (vectorDrift g f V x) (V x) := by
    intro x
    have hcs := DifferentialGeometry.Analysis.Laplacian.metric_inner_cauchy_schwarz_sq g x
      (vectorDrift g f V x) (V x)
    rw [hPV x] at hcs ⊢
    have hq : 0 ≤ g.inner x (vectorDrift g f U x) (vectorDrift g f U x) :=
      metric_inner_self_nonneg g x _
    have hv : 0 ≤ g.inner x (V x) (V x) := metric_inner_self_nonneg g x _
    have hsq : (g.inner x (vectorDrift g f U x) (V x)) ^ 2 ≤
        (Real.sqrt (g.inner x (vectorDrift g f U x) (vectorDrift g f U x)) *
          Real.sqrt (g.inner x (V x) (V x))) ^ 2 := by
      rw [mul_pow, Real.sq_sqrt hq, Real.sq_sqrt hv]
      exact hcs
    have habs := (abs_le_of_sq_le_sq' hsq
      (mul_nonneg (Real.sqrt_nonneg _) (Real.sqrt_nonneg _))).1
    have h1 := hprodle x
    have h2 := mul_le_mul_of_nonneg_left (rpow_drift_field_product (hu x)) hBK
    linarith
  -- the constants
  obtain ⟨C3, hC3def⟩ : ∃ C3 : ℝ, C3 = 4 * b + 20 * C := ⟨_, rfl⟩
  have hC3 : 0 < C3 := by
    rw [hC3def]
    positivity
  have hden : 0 < (15 / 16 : ℝ) ^ 2 * C := by positivity
  obtain ⟨D', hD'def⟩ : ∃ D' : ℝ, D' = (2 * C3 * H ^ 2 + 8 * C3 * (B * K)) /
    ((15 / 16 : ℝ) ^ 2 * C) := ⟨_, rfl⟩
  have hD : 0 ≤ 2 * C3 * H ^ 2 + 8 * C3 * (B * K) :=
    add_nonneg (by positivity) (mul_nonneg (by positivity) hBK)
  have hD' : 0 ≤ D' := by
    rw [hD'def]
    exact div_nonneg hD hden.le
  have hcancel : D' * ((15 / 16 : ℝ) ^ 2 * C) = 2 * C3 * H ^ 2 + 8 * C3 * (B * K) := by
    rw [hD'def]
    exact div_mul_cancel₀ _ hden.ne'
  have hLβ : ∀ x, (15 / 16 : ℝ) ^ 2 * C * (shiftedPotential f p x) ^ (-(1 / 16 : ℝ)) ≤
      weightedLaplacian g f (positivePower (shiftedPotential f p) (15 / 16 : ℝ) hu0) x := by
    intro x
    have hb := weighted_power_barrier (g := g) (f := f) (shiftedPotential f p) hu hC.le hLu hE
      (a := (15 / 16 : ℝ)) (by norm_num) (by norm_num) x
    have he : (15 / 16 : ℝ) - 1 = -(1 / 16 : ℝ) := by norm_num
    rw [he] at hb
    exact hb
  refine ⟨Real.sqrt (8 * (4 * C3 * K ^ 2 + D')), Real.sqrt_nonneg _, fun y => ?_⟩
  have hr : 1 ≤ shiftedPotential f p y := hu y
  have hr0 : 0 < shiftedPotential f p y := hu0 y
  obtain ⟨c, hcdef⟩ : ∃ c : ℝ, c = 2 * shiftedPotential f p y := ⟨_, rfl⟩
  have hc : 2 ≤ c := by rw [hcdef]; linarith
  have hc0 : 0 < c := by linarith
  let Φ : C^∞⟮model 3, M; ℝ⟯ :=
    cubicWeight (shiftedPotential f p) c * tensorNormSquared g (metricLieTensor g (U - V)) +
      (4 * C3 * c ^ 2) • vectorNormSquared g V +
        (D' * c ^ 2) • positivePower (shiftedPotential f p) (15 / 16 : ℝ) hu0
  have hΦ : ∀ x, Φ x =
      cubicWeight (shiftedPotential f p) c x *
          tensorNormSquared g (metricLieTensor g (U - V)) x +
        4 * C3 * c ^ 2 * vectorNormSquared g V x +
          D' * c ^ 2 * (shiftedPotential f p x) ^ (15 / 16 : ℝ) := fun x => rfl
  have hKc : IsCompact {x : M | shiftedPotential f p x ≤ c} :=
    shiftedPotential_sublevel_compact h p c
  have hLΦ : ∀ x ∈ interior {x : M | shiftedPotential f p x ≤ c},
      0 ≤ weightedLaplacian g f Φ x := by
    intro x hx
    have hxc : shiftedPotential f p x ≤ c :=
      (interior_subset hx : x ∈ {x : M | shiftedPotential f p x ≤ c})
    have hf1 := kernel_weighted_norm_laplacian_lower h p (metricLieTensor g (U - V)) hker hsym
      hC.le hLu hE hR hc x (hu x) hxc
    rw [← hC3def] at hf1
    have hf2 := vector_norm_weighted_laplacian g f V x
    have hf3 := hNsplit x
    have hf4 := hNU x
    have hf5 := hpair x
    have hf6 := hLβ x
    have hτ : 0 < (shiftedPotential f p x) ^ (-(1 / 16 : ℝ)) :=
      Real.rpow_pos_of_pos (hu0 x) _
    have hs1 : 0 ≤ C3 * c ^ 2 := by positivity
    have hF0 : 0 ≤ frobeniusSqGradVector g V x :=
      Finset.sum_nonneg (fun i _ => metric_inner_self_nonneg g x _)
    have hexpand : weightedLaplacian g f Φ x =
        weightedLaplacian g f (cubicWeight (shiftedPotential f p) c *
            tensorNormSquared g (metricLieTensor g (U - V))) x +
          4 * C3 * c ^ 2 * weightedLaplacian g f (vectorNormSquared g V) x +
            D' * c ^ 2 * weightedLaplacian g f
              (positivePower (shiftedPotential f p) (15 / 16 : ℝ) hu0) x := by
      change weightedLaplacian g f
        (cubicWeight (shiftedPotential f p) c *
              tensorNormSquared g (metricLieTensor g (U - V)) +
            (4 * C3 * c ^ 2) • vectorNormSquared g V +
          (D' * c ^ 2) • positivePower (shiftedPotential f p) (15 / 16 : ℝ) hu0) x = _
      rw [weightedLaplacian_add, weightedLaplacian_add, weightedLaplacian_const_smul,
        weightedLaplacian_const_smul]
    rw [hexpand, hf2]
    -- products of the pointwise facts with the nonnegative scalars
    have hp1 := mul_le_mul_of_nonneg_left hf5 hs1
    have hp2 := mul_le_mul_of_nonneg_left hf3 hs1
    have hp3 := mul_le_mul_of_nonneg_left hf4 hs1
    have hp4 := mul_le_mul_of_nonneg_left hf6 (by positivity : (0 : ℝ) ≤ D' * c ^ 2)
    have hp5 : D' * c ^ 2 * ((15 / 16 : ℝ) ^ 2 * C *
        (shiftedPotential f p x) ^ (-(1 / 16 : ℝ))) =
        c ^ 2 * (2 * C3 * H ^ 2 + 8 * C3 * (B * K)) *
          (shiftedPotential f p x) ^ (-(1 / 16 : ℝ)) := by
      rw [← hcancel]
      ring
    nlinarith
  have hbd : ∀ x ∈ frontier {x : M | shiftedPotential f p x ≤ c},
      Φ x ≤ (4 * C3 * K ^ 2 + D') * c ^ 2 * c ^ (15 / 16 : ℝ) := by
    intro x hx
    have hxc : shiftedPotential f p x = c :=
      frontier_le_subset_eq (shiftedPotential f p).contMDiff.continuous continuous_const hx
    rw [hΦ x, cubicWeight_apply, hxc]
    have h1 := hVsq x
    rw [hxc] at h1
    have h2 := mul_le_mul_of_nonneg_left h1 (by positivity : (0 : ℝ) ≤ 4 * C3 * c ^ 2)
    nlinarith
  have hmax := weighted_weak_maximum g f Φ (shiftedPotential f p) hKc (W := c) hc0.le
    (fun x hx => ⟨(hu0 x).le, hx⟩) hLΦ (fun x _ => by rw [hLu]; exact hC) hbd y
    (by change shiftedPotential f p y ≤ c; rw [hcdef]; linarith)
  -- evaluation at the point
  have hNy0 : 0 ≤ tensorNormSquared g (metricLieTensor g (U - V)) y :=
    normSq0S_nonneg g y 2 _
  have hlow : (shiftedPotential f p y) ^ 3 *
      tensorNormSquared g (metricLieTensor g (U - V)) y ≤ Φ y := by
    rw [hΦ y, cubicWeight_apply, hcdef]
    have h1 : 0 ≤ vectorNormSquared g V y := metric_inner_self_nonneg g y _
    have h2 : 0 ≤ (shiftedPotential f p y) ^ (15 / 16 : ℝ) :=
      Real.rpow_nonneg hr0.le _
    have h3 : 0 ≤ 4 * C3 * (2 * shiftedPotential f p y) ^ 2 * vectorNormSquared g V y := by
      positivity
    have h4 : 0 ≤ D' * (2 * shiftedPotential f p y) ^ 2 *
        (shiftedPotential f p y) ^ (15 / 16 : ℝ) := by positivity
    nlinarith
  have hcpow : c ^ (15 / 16 : ℝ) ≤
      2 * (shiftedPotential f p y * (shiftedPotential f p y) ^ (-(1 / 16 : ℝ))) := by
    rw [hcdef, Real.mul_rpow (by norm_num) hr0.le]
    have h1 : (2 : ℝ) ^ (15 / 16 : ℝ) ≤ 2 := by
      have := Real.rpow_le_rpow_of_exponent_le (by norm_num : (1 : ℝ) ≤ 2)
        (by norm_num : (15 / 16 : ℝ) ≤ 1)
      rwa [Real.rpow_one] at this
    have h2 : (shiftedPotential f p y) ^ (15 / 16 : ℝ) =
        shiftedPotential f p y * (shiftedPotential f p y) ^ (-(1 / 16 : ℝ)) := by
      have h3 := Real.rpow_add hr0 1 (-(1 / 16 : ℝ))
      rw [Real.rpow_one] at h3
      rw [← h3]
      norm_num
    rw [h2]
    exact mul_le_mul_of_nonneg_right h1 (by positivity)
  have hκ : 0 ≤ 4 * C3 * K ^ 2 + D' := by positivity
  have hτy : 0 < (shiftedPotential f p y) ^ (-(1 / 16 : ℝ)) := Real.rpow_pos_of_pos hr0 _
  have hNy : tensorNormSquared g (metricLieTensor g (U - V)) y ≤
      8 * (4 * C3 * K ^ 2 + D') * (shiftedPotential f p y) ^ (-(1 / 16 : ℝ)) := by
    have h1 := hlow.trans hmax
    have h2 := mul_le_mul_of_nonneg_left hcpow
      (by positivity : (0 : ℝ) ≤ (4 * C3 * K ^ 2 + D') * c ^ 2)
    have h3 : (shiftedPotential f p y) ^ 3 *
        tensorNormSquared g (metricLieTensor g (U - V)) y ≤
        (shiftedPotential f p y) ^ 3 *
          (8 * (4 * C3 * K ^ 2 + D') * (shiftedPotential f p y) ^ (-(1 / 16 : ℝ))) := by
      rw [hcdef] at h1 h2
      nlinarith
    exact le_of_mul_le_mul_left h3 (by positivity)
  change Real.sqrt (normSq0S g y 2 (metricLieTensor g (U - V) y)) ≤ _
  have hsqrt : Real.sqrt ((shiftedPotential f p y) ^ (-(1 / 16 : ℝ))) =
      (shiftedPotential f p y) ^ (-(1 / 32 : ℝ)) := by
    rw [← rpow_neg_thirtysecond_sq hr0, Real.sqrt_sq (Real.rpow_nonneg hr0.le _)]
  have hfin := Real.sqrt_le_sqrt hNy
  rw [Real.sqrt_mul (by positivity), hsqrt] at hfin
  exact hfin

end BryantVerification.Killing
