import BryantSymmetry.DriftBochner
import BryantSymmetry.DriftHeatBracket
import BryantSymmetry.ConformalKorn
import BryantSymmetry.TensorDecayClass

/-!
# The Lie derivative of the metric along fields tangent to the levels

Let `X = ∇F` on the steady soliton (`potentialGradientSection`, `D X = Ric`) and let `U` be a
smooth vector field which is tangent to the levels of `F` near a point `x` and whose bracket with
`X` at `x` is parallel to `X`: `[U, X]_x = φ X_x`.  This is the situation of the fields `U_a` of
Section 3 of [Brendle, arXiv 1202.1264](https://arxiv.org/abs/1202.1264) (they are tangent to
the levels and `[U_a, X / |X|²] = 0`, hence (13): `[U_a, X] = U_a(|X|²) X / |X|²`).  With
`h = L_U g`:

* `g(D_v U, X) = -Ric(v, U)` (differentiate `g(U, X) = 0`);
* `h(X, X) = -2 Ric(X, U)` and `h(X, T) = 0` for `T ⊥ X` (steps 2 and 3 of the proof of
  Proposition 3.2);
* `φ |X|² = 2 Ric(U, X) = -dR(U)` and `|[U, X]|² |X|² = dR(U)²`;
* hence the full norm of `h` is controlled by its tangential part and `|dR(U)| / |X|²`
  (step 4), and, by the Bochner identity of Part 60, `|P U| ≤ 9/2 K + |dR(U)| / |X|` when
  `|∇h| ≤ K` (steps 6 and 7).
-/

noncomputable section
open Bundle Manifold Set Filter
open scoped Manifold ContDiff Topology BigOperators
set_option backward.isDefEq.respectTransparency false
set_option maxHeartbeats 1600000

namespace BryantVerification.Killing
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Operator
open DifferentialGeometry.Geometry.Connection DifferentialGeometry.Geometry.Curvature
open DifferentialGeometry.Tensor0SBundle DifferentialGeometry.Tensor.RicciIdentity
open DifferentialGeometry.Tensor.RSTensor
open DifferentialGeometry.PDE.DeTurck DifferentialGeometry.PDE.RicciFlow.Pullback
open DifferentialGeometry.PDE.RicciFlow
open BryantVerification.UpstreamAdapter BryantVerification.Symmetry
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace

variable {M : Type*} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M]
private local instance : NeZero (Module.finrank ℝ (Model 3)) := ⟨by simp [Model]⟩

/-- `g(D_v ∇F, w) = Ric(v, w)`. -/
theorem cov_gradient_inner (g : SmoothRiemannianMetric (model 3) M) (f : C^∞⟮model 3, M; ℝ⟯)
    (hs : gradientRicciSoliton g f 0) (x : M) (v w : TangentSpace (model 3) x) :
    g.inner x (LeviCivita g (potentialGradientSection g f) x v) w = ricciTensor g x v w := by
  rw [potentialGradient_cov_eq_ricciSharp g f hs, inner_ricciSharp]

/-- For a field tangent to the levels near `x`: `g(D_v U, ∇F) = -Ric(v, U)`. -/
theorem tangent_cov_gradient (g : SmoothRiemannianMetric (model 3) M) (f : C^∞⟮model 3, M; ℝ⟯)
    (hs : gradientRicciSoliton g f 0) (U : SmoothVectorField M) {x : M}
    (hU : (fun y => g.inner y (U y) (potentialGradientSection g f y)) =ᶠ[𝓝 x]
      fun _ => (0 : ℝ))
    (v : TangentSpace (model 3) x) :
    g.inner x (LeviCivita g U x v) (potentialGradientSection g f x) =
      -ricciTensor g x v (U x) := by
  have hm := (LeviCivita_isMetricCompatible g).apply
    (x := x) U.mdifferentiableAt (potentialGradientSection g f).mdifferentiableAt v
  have h0 : mfderiv (model 3) 𝓘(ℝ, ℝ)
      (fun y => g.inner y (U y) (potentialGradientSection g f y)) x v = 0 := by
    rw [hU.mfderiv_eq, mfderiv_const]
    rfl
  have h1 : g.inner x (LeviCivita g U x v) (potentialGradientSection g f x) +
      g.inner x (U x) (LeviCivita g (potentialGradientSection g f) x v) = 0 := by
    rw [← h0, hm]
  have hr : g.inner x (U x) (LeviCivita g (potentialGradientSection g f) x v) =
      ricciTensor g x v (U x) := by
    rw [g.symm]
    exact cov_gradient_inner g f hs x v (U x)
  rw [hr] at h1
  linarith

/-- `g(D_{∇F} U, w) = Ric(U, w) - g([U, ∇F], w)` (torsion freeness and `D ∇F = Ric`). -/
theorem cov_along_gradient (g : SmoothRiemannianMetric (model 3) M) (f : C^∞⟮model 3, M; ℝ⟯)
    (hs : gradientRicciSoliton g f 0) (U : SmoothVectorField M) (x : M)
    (w : TangentSpace (model 3) x) :
    g.inner x (LeviCivita g U x (potentialGradientSection g f x)) w =
      ricciTensor g x (U x) w -
        g.inner x (VectorField.mlieBracket (model 3) U (potentialGradientSection g f) x) w := by
  set X := potentialGradientSection g f with hXdef
  have ht := (CovariantDerivative.torsion_eq_zero_iff (LeviCivita g)).mp
    (LeviCivita_torsion_eq_zero g) (x := x) U.mdifferentiableAt X.mdifferentiableAt
  rw [← ht]
  simp only [map_sub, sub_apply]
  rw [cov_gradient_inner g f hs]
  ring

/-- The Lie derivative of the metric is symmetric. -/
theorem lieDerivMetric_symm (g : SmoothRiemannianMetric (model 3) M) (U : SmoothVectorField M)
    (x : M) (v w : TangentSpace (model 3) x) :
    lieDerivMetric g U x v w = lieDerivMetric g U x w v := by
  rw [cartan_formula_for_lie_deriv_metric, cartan_formula_for_lie_deriv_metric,
    g.symm x v (LeviCivita g U x w), g.symm x w (LeviCivita g U x v)]
  ring

/-- **The normal-normal component:** `h(∇F, ∇F) = -2 Ric(∇F, U)`. -/
theorem lie_normal_normal (g : SmoothRiemannianMetric (model 3) M) (f : C^∞⟮model 3, M; ℝ⟯)
    (hs : gradientRicciSoliton g f 0) (U : SmoothVectorField M) {x : M}
    (hU : (fun y => g.inner y (U y) (potentialGradientSection g f y)) =ᶠ[𝓝 x]
      fun _ => (0 : ℝ)) :
    lieDerivMetric g U x (potentialGradientSection g f x) (potentialGradientSection g f x) =
      -2 * ricciTensor g x (potentialGradientSection g f x) (U x) := by
  rw [cartan_formula_for_lie_deriv_metric,
    g.symm x (potentialGradientSection g f x)
      (LeviCivita g U x (potentialGradientSection g f x)),
    tangent_cov_gradient g f hs U hU]
  ring

/-- **The mixed components vanish:** `h(∇F, T) = 0` for `T ⊥ ∇F` when `[U, ∇F] ∥ ∇F`. -/
theorem lie_normal_tangent (g : SmoothRiemannianMetric (model 3) M) (f : C^∞⟮model 3, M; ℝ⟯)
    (hs : gradientRicciSoliton g f 0) (U : SmoothVectorField M) {x : M}
    (hU : (fun y => g.inner y (U y) (potentialGradientSection g f y)) =ᶠ[𝓝 x]
      fun _ => (0 : ℝ))
    {φ : ℝ} (hbr : VectorField.mlieBracket (model 3) U (potentialGradientSection g f) x =
      φ • potentialGradientSection g f x)
    (T : TangentSpace (model 3) x) (hT : g.inner x T (potentialGradientSection g f x) = 0) :
    lieDerivMetric g U x (potentialGradientSection g f x) T = 0 := by
  rw [cartan_formula_for_lie_deriv_metric, cov_along_gradient g f hs U x T, hbr,
    g.symm x (potentialGradientSection g f x) (LeviCivita g U x T),
    tangent_cov_gradient g f hs U hU T]
  simp only [map_smul, smul_apply, smul_eq_mul]
  rw [g.symm x (potentialGradientSection g f x) T, hT, ricciTensor_symm g x T (U x)]
  ring

/-- `g([U, ∇F], ∇F) = 2 Ric(U, ∇F)`. -/
theorem bracket_inner_gradient (g : SmoothRiemannianMetric (model 3) M)
    (f : C^∞⟮model 3, M; ℝ⟯) (hs : gradientRicciSoliton g f 0) (U : SmoothVectorField M)
    {x : M}
    (hU : (fun y => g.inner y (U y) (potentialGradientSection g f y)) =ᶠ[𝓝 x]
      fun _ => (0 : ℝ)) :
    g.inner x (VectorField.mlieBracket (model 3) U (potentialGradientSection g f) x)
        (potentialGradientSection g f x) =
      2 * ricciTensor g x (U x) (potentialGradientSection g f x) := by
  have h := cov_along_gradient g f hs U x (potentialGradientSection g f x)
  rw [tangent_cov_gradient g f hs U hU (potentialGradientSection g f x),
    ricciTensor_symm g x (potentialGradientSection g f x) (U x)] at h
  linarith

/-- The steady soliton identity `2 Ric(∇F, v) = -dR(v)`. -/
theorem ricci_gradient_scalar (g : SmoothRiemannianMetric (model 3) M) (f : C^∞⟮model 3, M; ℝ⟯)
    (hs : gradientRicciSoliton g f 0) (x : M) (v : TangentSpace (model 3) x) :
    2 * ricciTensor g x (potentialGradientSection g f x) v =
      -(show ℝ from mfderiv (model 3) 𝓘(ℝ) (fun y : M => metricScalarAt g y) x v) := by
  have hd := gradientRicciSoliton_differential_scalar hs x v
  rw [differential1FormFun_apply_eq_mvfderiv] at hd
  have hf : gradFun g f x = -gradFun g (paperPotential f) x := by
    rw [paperPotential_gradient, neg_neg]
  rw [hf] at hd
  simp only [map_neg, neg_apply] at hd
  have hval : (show ℝ from mfderiv (model 3) 𝓘(ℝ) (fun y : M => metricScalarAt g y) x v) =
      -(2 * ricciTensor g x (gradFun g (paperPotential f) x) v) := by
    refine Eq.trans ?_ (hd.trans (by ring))
    rfl
  rw [hval]
  change 2 * ricciTensor g x (gradFun g (paperPotential f) x) v = _
  ring

/-- **The bracket through the scalar curvature:** `|[U, ∇F]|² |∇F|² = dR(U)²`. -/
theorem bracket_normSq (g : SmoothRiemannianMetric (model 3) M) (f : C^∞⟮model 3, M; ℝ⟯)
    (hs : gradientRicciSoliton g f 0) (U : SmoothVectorField M) {x : M}
    (hU : (fun y => g.inner y (U y) (potentialGradientSection g f y)) =ᶠ[𝓝 x]
      fun _ => (0 : ℝ))
    {φ : ℝ} (hbr : VectorField.mlieBracket (model 3) U (potentialGradientSection g f) x =
      φ • potentialGradientSection g f x) :
    g.inner x (VectorField.mlieBracket (model 3) U (potentialGradientSection g f) x)
        (VectorField.mlieBracket (model 3) U (potentialGradientSection g f) x) *
      g.inner x (potentialGradientSection g f x) (potentialGradientSection g f x) =
      (show ℝ from mfderiv (model 3) 𝓘(ℝ) (fun y : M => metricScalarAt g y) x (U x)) ^ 2 := by
  have h1 := bracket_inner_gradient g f hs U hU
  have h2 := ricci_gradient_scalar g f hs x (U x)
  rw [ricciTensor_symm] at h2
  rw [hbr] at h1 ⊢
  simp only [map_smul, smul_apply, smul_eq_mul] at h1 ⊢
  have h3 : φ * g.inner x (potentialGradientSection g f x) (potentialGradientSection g f x) =
      -(show ℝ from mfderiv (model 3) 𝓘(ℝ) (fun y : M => metricScalarAt g y) x (U x)) :=
    h1.trans h2
  calc φ * (φ * g.inner x (potentialGradientSection g f x) (potentialGradientSection g f x)) *
        g.inner x (potentialGradientSection g f x) (potentialGradientSection g f x) =
      (φ * g.inner x (potentialGradientSection g f x) (potentialGradientSection g f x)) ^ 2 := by
        ring
    _ = _ := by rw [h3]; ring

/-- `|[U, ∇F]| = |dR(U)| / |∇F|`. -/
theorem bracket_norm_eq (g : SmoothRiemannianMetric (model 3) M) (f : C^∞⟮model 3, M; ℝ⟯)
    (hs : gradientRicciSoliton g f 0) (U : SmoothVectorField M) {x : M}
    (hU : (fun y => g.inner y (U y) (potentialGradientSection g f y)) =ᶠ[𝓝 x]
      fun _ => (0 : ℝ))
    {φ : ℝ} (hbr : VectorField.mlieBracket (model 3) U (potentialGradientSection g f) x =
      φ • potentialGradientSection g f x)
    (hX : 0 < g.inner x (potentialGradientSection g f x) (potentialGradientSection g f x)) :
    Real.sqrt (g.inner x (VectorField.mlieBracket (model 3) U (potentialGradientSection g f) x)
        (VectorField.mlieBracket (model 3) U (potentialGradientSection g f) x)) =
      |(show ℝ from mfderiv (model 3) 𝓘(ℝ) (fun y : M => metricScalarAt g y) x (U x))| /
        Real.sqrt (g.inner x (potentialGradientSection g f x) (potentialGradientSection g f x)) := by
  have h := bracket_normSq g f hs U hU hbr
  rw [← Real.sqrt_sq_eq_abs, ← h, Real.sqrt_mul (Roundness.metric_self_nonneg g x _),
    mul_div_assoc, div_self (Real.sqrt_pos.mpr hX).ne', mul_one]

omit [T2Space M] in
/-- A bilinear form which splits along a vector `N` (no mixed terms) is bounded by the sum of
the bounds of its two diagonal blocks. -/
theorem bilinear_bound_of_normal_split (g : SmoothRiemannianMetric (model 3) M) (x : M)
    (B : TangentSpace (model 3) x →ₗ[ℝ] TangentSpace (model 3) x →ₗ[ℝ] ℝ)
    (N : TangentSpace (model 3) x) (hN : 0 < g.inner x N N) {K L : ℝ} (hK : 0 ≤ K)
    (hL : 0 ≤ L)
    (hNT : ∀ T, g.inner x N T = 0 → B N T = 0) (hTN : ∀ T, g.inner x N T = 0 → B T N = 0)
    (hTT : ∀ T T', g.inner x N T = 0 → g.inner x N T' = 0 →
      |B T T'| ≤ K * (Real.sqrt (g.inner x T T) * Real.sqrt (g.inner x T' T')))
    (hNN : |B N N| ≤ L * g.inner x N N) (v w : TangentSpace (model 3) x) :
    |B v w| ≤ (K + L) * (Real.sqrt (g.inner x v v) * Real.sqrt (g.inner x w w)) := by
  set a := g.inner x N v / g.inner x N N with ha
  set b := g.inner x N w / g.inner x N N with hb
  set Tv := v - a • N with hTv
  set Tw := w - b • N with hTw
  have hNne := hN.ne'
  have hTv0 : g.inner x N Tv = 0 := by
    simp only [hTv, map_sub, map_smul, smul_eq_mul, ha]
    field_simp
    ring
  have hTw0 : g.inner x N Tw = 0 := by
    simp only [hTw, map_sub, map_smul, smul_eq_mul, hb]
    field_simp
    ring
  have hsplit : B v w = B Tv Tw + (a * b) * B N N := by
    have hv : v = Tv + a • N := by simp [hTv]
    have hw : w = Tw + b • N := by simp [hTw]
    rw [hv, hw]
    simp only [map_add, map_smul, LinearMap.add_apply, LinearMap.smul_apply, smul_eq_mul,
      hNT Tw hTw0, hTN Tv hTv0]
    ring
  -- the tangential parts are not longer than the vectors
  have hTvle : Real.sqrt (g.inner x Tv Tv) ≤ Real.sqrt (g.inner x v v) :=
    Real.sqrt_le_sqrt (Roundness.metric_tangential_part_le g x N v hN)
  have hTwle : Real.sqrt (g.inner x Tw Tw) ≤ Real.sqrt (g.inner x w w) :=
    Real.sqrt_le_sqrt (Roundness.metric_tangential_part_le g x N w hN)
  -- the normal coefficients
  have hcoef (z : TangentSpace (model 3) x) :
      |g.inner x N z / g.inner x N N| * g.inner x N N ≤
        Real.sqrt (g.inner x N N) * Real.sqrt (g.inner x z z) := by
    rw [abs_div, abs_of_pos hN, div_mul_cancel₀ _ hNne]
    exact Roundness.abs_metric_inner_le g x N z
  have hsN := Real.sqrt_pos.mpr hN
  have hNsq : Real.sqrt (g.inner x N N) * Real.sqrt (g.inner x N N) = g.inner x N N :=
    Real.mul_self_sqrt hN.le
  have hab : |a| * |b| * g.inner x N N ≤
      Real.sqrt (g.inner x v v) * Real.sqrt (g.inner x w w) := by
    have h1 := hcoef v
    have h2 := hcoef w
    rw [← ha] at h1
    rw [← hb] at h2
    have h1' : |a| * Real.sqrt (g.inner x N N) ≤ Real.sqrt (g.inner x v v) := by
      have : |a| * Real.sqrt (g.inner x N N) * Real.sqrt (g.inner x N N) ≤
          Real.sqrt (g.inner x v v) * Real.sqrt (g.inner x N N) := by
        rw [mul_assoc, hNsq]; linarith
      exact le_of_mul_le_mul_right this hsN
    have h2' : |b| * Real.sqrt (g.inner x N N) ≤ Real.sqrt (g.inner x w w) := by
      have : |b| * Real.sqrt (g.inner x N N) * Real.sqrt (g.inner x N N) ≤
          Real.sqrt (g.inner x w w) * Real.sqrt (g.inner x N N) := by
        rw [mul_assoc, hNsq]; linarith
      exact le_of_mul_le_mul_right this hsN
    calc |a| * |b| * g.inner x N N =
        (|a| * Real.sqrt (g.inner x N N)) * (|b| * Real.sqrt (g.inner x N N)) := by
          rw [mul_mul_mul_comm, hNsq]
      _ ≤ Real.sqrt (g.inner x v v) * Real.sqrt (g.inner x w w) :=
          mul_le_mul h1' h2' (by positivity) (Real.sqrt_nonneg _)
  have hT := hTT Tv Tw hTv0 hTw0
  rw [hsplit]
  calc |B Tv Tw + a * b * B N N| ≤ |B Tv Tw| + |a| * |b| * |B N N| := by
        rw [← abs_mul, ← abs_mul]
        exact abs_add_le _ _
    _ ≤ K * (Real.sqrt (g.inner x Tv Tv) * Real.sqrt (g.inner x Tw Tw)) +
        |a| * |b| * (L * g.inner x N N) :=
        add_le_add hT (mul_le_mul_of_nonneg_left hNN (by positivity))
    _ ≤ K * (Real.sqrt (g.inner x v v) * Real.sqrt (g.inner x w w)) +
        L * (Real.sqrt (g.inner x v v) * Real.sqrt (g.inner x w w)) := by
        apply add_le_add
        · exact mul_le_mul_of_nonneg_left
            (mul_le_mul hTvle hTwle (Real.sqrt_nonneg _) (Real.sqrt_nonneg _)) hK
        · calc |a| * |b| * (L * g.inner x N N) = L * (|a| * |b| * g.inner x N N) := by ring
            _ ≤ L * (Real.sqrt (g.inner x v v) * Real.sqrt (g.inner x w w)) :=
              mul_le_mul_of_nonneg_left hab hL
    _ = (K + L) * (Real.sqrt (g.inner x v v) * Real.sqrt (g.inner x w w)) := by ring

omit [T2Space M] in
/-- A bilinear bound by `K` gives the tensor norm bound `3 K` (orthonormal basis). -/
theorem metricTensorNorm_le_of_bilinear (g : SmoothRiemannianMetric (model 3) M)
    (A : Tensor0SField (I := model 3) (M := M) (n := ∞) 2) (x : M) {K : ℝ} (hK : 0 ≤ K)
    (hA : ∀ v w : TangentSpace (model 3) x,
      |A x (vec2 v w)| ≤ K * (Real.sqrt (g.inner x v v) * Real.sqrt (g.inner x w w))) :
    metricTensorNorm g A x ≤ 3 * K := by
  unfold metricTensorNorm
  set B := smoothOrthoFrameBasis g x
  have hB : ∀ i j, g.inner x (B i) (B j) = if i = j then 1 else 0 := by
    intro i j
    simp only [B, smoothOrthoFrameBasis_apply]
    exact smoothOrthoFrame_orthonormal_at_center g x i j
  rw [Angular.norm_sq_two_ortho g x B hB]
  have hb : ∀ i j, (A x (vec2 (B i) (B j))) ^ 2 ≤ K ^ 2 := by
    intro i j
    have h := hA (B i) (B j)
    rw [hB i i, hB j j] at h
    simp only [if_true, Real.sqrt_one, mul_one] at h
    have h0 := abs_nonneg (A x (vec2 (B i) (B j)))
    rw [← sq_abs]
    exact pow_le_pow_left₀ h0 h 2
  calc Real.sqrt (∑ i, ∑ j, (A x (vec2 (B i) (B j))) ^ 2) ≤
      Real.sqrt (∑ _i : Fin (Module.finrank ℝ (Model 3)), ∑ _j : Fin (Module.finrank ℝ (Model 3)),
        K ^ 2) :=
        Real.sqrt_le_sqrt (Finset.sum_le_sum fun i _ => Finset.sum_le_sum fun j _ => hb i j)
    _ = 3 * K := by
        simp only [Finset.sum_const, Finset.card_univ, Fintype.card_fin, nsmul_eq_mul]
        have h3 : (Module.finrank ℝ (Model 3) : ℝ) = 3 := by simp [Model]
        rw [h3, show (3 : ℝ) * (3 * K ^ 2) = (3 * K) ^ 2 by ring]
        exact Real.sqrt_sq (by positivity)

/-- **Step 4 of the proof of Proposition 3.2:** for a field tangent to the levels near `x`
with `[U, ∇F]_x ∥ ∇F_x`, the norm of `L_U g` at `x` is bounded by its tangential part and
`|dR(U)| / |∇F|²`. -/
theorem lieTensor_norm_le_of_level_tangent (g : SmoothRiemannianMetric (model 3) M)
    (f : C^∞⟮model 3, M; ℝ⟯) (hs : gradientRicciSoliton g f 0) (U : SmoothVectorField M)
    {x : M}
    (hU : (fun y => g.inner y (U y) (potentialGradientSection g f y)) =ᶠ[𝓝 x]
      fun _ => (0 : ℝ))
    {φ : ℝ} (hbr : VectorField.mlieBracket (model 3) U (potentialGradientSection g f) x =
      φ • potentialGradientSection g f x)
    (hX : 0 < g.inner x (potentialGradientSection g f x) (potentialGradientSection g f x))
    {K L : ℝ} (hK : 0 ≤ K) (hL : 0 ≤ L)
    (hTT : ∀ T T' : TangentSpace (model 3) x,
      g.inner x (potentialGradientSection g f x) T = 0 →
      g.inner x (potentialGradientSection g f x) T' = 0 →
      |lieDerivMetric g U x T T'| ≤
        K * (Real.sqrt (g.inner x T T) * Real.sqrt (g.inner x T' T')))
    (hR : |(show ℝ from mfderiv (model 3) 𝓘(ℝ) (fun y : M => metricScalarAt g y) x (U x))| ≤
      L * g.inner x (potentialGradientSection g f x) (potentialGradientSection g f x)) :
    metricTensorNorm g (metricLieTensor g U) x ≤ 3 * (K + L) := by
  set X := potentialGradientSection g f with hXdef
  apply metricTensorNorm_le_of_bilinear g _ x (add_nonneg hK hL)
  intro v w
  rw [metricLieTensor_apply]
  refine bilinear_bound_of_normal_split g x (lieDerivMetric g U x) (X x) hX hK hL ?_ ?_ hTT ?_ v w
  · intro T hT
    rw [g.symm] at hT
    exact lie_normal_tangent g f hs U hU hbr T hT
  · intro T hT
    rw [g.symm] at hT
    rw [lieDerivMetric_symm]
    exact lie_normal_tangent g f hs U hU hbr T hT
  · rw [lie_normal_normal g f hs U hU]
    have h2 := ricci_gradient_scalar g f hs x (U x)
    have he : -2 * ricciTensor g x (X x) (U x) =
        (show ℝ from mfderiv (model 3) 𝓘(ℝ) (fun y : M => metricScalarAt g y) x (U x)) := by
      linarith
    rw [he]
    exact hR

/-- **Steps 6 and 7 of the proof of Proposition 3.2:** for a field tangent to the levels near
`x` with `[U, ∇F]_x ∥ ∇F_x` and a trilinear bound `|∇ L_U g| ≤ K` at `x`,
`|P U| ≤ 9/2 K + |dR(U)| / |∇F|`. -/
theorem drift_norm_le_of_level_tangent (g : SmoothRiemannianMetric (model 3) M)
    (f : C^∞⟮model 3, M; ℝ⟯) (hs : gradientRicciSoliton g f 0) (U : SmoothVectorField M)
    {x : M}
    (hU : (fun y => g.inner y (U y) (potentialGradientSection g f y)) =ᶠ[𝓝 x]
      fun _ => (0 : ℝ))
    {φ : ℝ} (hbr : VectorField.mlieBracket (model 3) U (potentialGradientSection g f) x =
      φ • potentialGradientSection g f x)
    (hX : 0 < g.inner x (potentialGradientSection g f x) (potentialGradientSection g f x))
    {K : ℝ}
    (hK : ∀ a b c : TangentSpace (model 3) x,
      |metricNabla0S g (metricLieTensor g U) x (vec3 a b c)| ≤
        K * (Real.sqrt (g.inner x a a) * Real.sqrt (g.inner x b b) *
          Real.sqrt (g.inner x c c))) :
    Real.sqrt (g.inner x (vectorDrift g f U x) (vectorDrift g f U x)) ≤
      9 / 2 * K +
        |(show ℝ from mfderiv (model 3) 𝓘(ℝ) (fun y : M => metricScalarAt g y) x (U x))| /
          Real.sqrt (g.inner x (potentialGradientSection g f x)
            (potentialGradientSection g f x)) := by
  rw [← bracket_norm_eq g f hs U hU hbr hX]
  exact drift_norm_le g f hs U x hK

end BryantVerification.Killing
