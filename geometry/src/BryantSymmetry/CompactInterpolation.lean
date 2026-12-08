import BryantSymmetry.BallInterpolation
import BryantSymmetry.PullbackNorm
import DifferentialGeometry.Geometry.Metric.Completeness

/-!
# Interpolation of the covariant derivatives on a compact manifold

On a compact Riemannian manifold `(N, γ)` every geodesic is defined for all times, so the
interpolation inequality on metric balls of Part 65 holds on the whole manifold with radius one:
for a smooth covariant tensor field `α` with `|α| ≤ K₀` and `|∇²α| ≤ K₂` (operator bounds),

  `|∇α| ≤ 3 √(K₀ K₂) + 3 K₀`  (`interpolation_compact`).

For a `(0, 2)` tensor field `h` and the norms of the covariant derivatives of the library,

  `|∇^(j+1) h| ≤ n^((j+3)/2) (3 √(B_j B_(j+2)) + 3 B_j)`

when `|∇^j h| ≤ B_j` and `|∇^(j+2) h| ≤ B_(j+2)` on `N` (`tensor02CovDerivNorm_interpolation`,
`n = dim N`).  No bound of the curvature enters.  This is the "standard interpolation" of the
proof of Proposition 3.1 of [Brendle, arXiv 1202.1264](https://arxiv.org/abs/1202.1264), applied
there on the levels with the rescaled level metrics.
-/

set_option autoImplicit false
noncomputable section
open Bundle Manifold Set Filter
open scoped Manifold ContDiff Topology BigOperators ENNReal
set_option backward.isDefEq.respectTransparency false
set_option maxHeartbeats 1600000

namespace BryantVerification.Interpolation
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Operator
open DifferentialGeometry.Geometry.Connection DifferentialGeometry.Geometry.Curvature
open DifferentialGeometry.Tensor0SBundle DifferentialGeometry.Tensor.RSTensor
open DifferentialGeometry.Geometry.Riemannian DifferentialGeometry.Geometry.Riemannian.Exponential
open DifferentialGeometry.Geometry.Riemannian.CovariantDerivativeAlong
open DifferentialGeometry.CheegerGromovCompactness
open DifferentialGeometry.PDE.DeTurck DifferentialGeometry.PDE.RicciFlow.Pullback
open DifferentialGeometry.PDE.RicciFlow
open BryantVerification.TensorPullback
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace

variable {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E] [FiniteDimensional ℝ E]
  [CompleteSpace E] [NeZero (Module.finrank ℝ E)]
  {H : Type*} [TopologicalSpace H] {I : ModelWithCorners ℝ E H} [I.Boundaryless]
  {N : Type*} [TopologicalSpace N] [ChartedSpace H N] [IsManifold I ∞ N] [T2Space N]
  [CompactSpace N]

omit [CompleteSpace E] in
/-- **Interpolation on a compact manifold**: `|∇α| ≤ 3 √(K₀ K₂) + 3 K₀` when `|α| ≤ K₀` and
`|∇²α| ≤ K₂` everywhere. -/
theorem interpolation_compact (γ : SmoothRiemannianMetric I N) {k : ℕ}
    (α : Tensor0SField (I := I) (M := N) (n := ∞) k) {K₀ K₂ : ℝ} (hK₀0 : 0 ≤ K₀)
    (hK₂0 : 0 ≤ K₂)
    (hK₀ : ∀ (y : N) (v : Fin k → TangentSpace I y),
      |α y v| ≤ K₀ * ∏ a, Real.sqrt (γ.inner y (v a) (v a)))
    (hK₂ : ∀ (y : N) (u u' : TangentSpace I y) (v : Fin k → TangentSpace I y),
      |metricNabla0S γ (metricNabla0S γ α) y (Fin.cons u (Fin.cons u' v))| ≤
        K₂ * (Real.sqrt (γ.inner y u u) * Real.sqrt (γ.inner y u' u') *
          ∏ a, Real.sqrt (γ.inner y (v a) (v a))))
    (x : N) (e : TangentSpace I x) (v : Fin k → TangentSpace I x) :
    |metricNabla0S γ α x (Fin.cons e v)| ≤
      (3 * Real.sqrt (K₀ * K₂) + 3 * K₀) *
        (Real.sqrt (γ.inner x e e) * ∏ a, Real.sqrt (γ.inner x (v a) (v a))) := by
  have hcomplete := RiemannianMetricComplete.of_compact (I := I) γ
  let _ : IsManifold I 1 N := IsManifold.of_le (n := ∞) (by decide)
  let _ : TopologicalSpace.MetrizableSpace N := Manifold.metrizableSpace I N
  let _ : T3Space N := inferInstance
  let _ : RiemannianBundle (fun x : N => TangentSpace I x) := ⟨γ.toRiemannianMetric⟩
  let _ : IsContinuousRiemannianBundle E (fun x : N => TangentSpace I x) :=
    ⟨⟨γ.inner, γ.contMDiff.continuous, by intro x v w; rfl⟩⟩
  let _ : EMetricSpace N := EMetricSpace.ofRiemannianMetric I N
  let _ : PseudoEMetricSpace N := (EMetricSpace.ofRiemannianMetric I N).toPseudoEMetricSpace
  let _ : IsRiemannianManifold I N := ⟨fun _ _ => rfl⟩
  let _ : CompleteSpace N := hcomplete.complete
  have hEnorm : IsMetricNorm γ := fun x v => tensor0SBundle_enorm_eq_riemannianBundle_enorm γ x v
  have h := interpolation_on_ball_opt γ hEnorm α x (L₀ := 1) one_pos hK₀0 hK₂0
    (fun y _ => hK₀ y) (fun y _ => hK₂ y) e v
  rwa [div_one] at h

omit [CompleteSpace E] [NeZero (Module.finrank ℝ E)] [I.Boundaryless] [T2Space N] [CompactSpace N] in
/-- The norm of a tensor which is bounded by `K` on unit vectors is at most `n^(k/2) K`. -/
theorem sqrt_normSq0S_le_of_unit_bound (γ : SmoothRiemannianMetric I N) (x : N) {k : ℕ}
    (A : Tensor0SSpace k I x) {K : ℝ} (hK : 0 ≤ K)
    (h : ∀ v : Fin k → TangentSpace I x, (∀ a, γ.inner x (v a) (v a) = 1) → |A v| ≤ K) :
    Real.sqrt (normSq0S (I := I) γ x k A) ≤ Real.sqrt ((Module.finrank ℝ E : ℝ) ^ k) * K := by
  classical
  obtain ⟨b, hON⟩ := exists_orthonormal_basis (I := I) γ x
  have hinv := metricInverseInBasis_identity_of_orthonormal (I := I) γ b hON
  rw [normSq0S_identity_eq_sum_sq (I := I) γ x k b hinv]
  have hterm : ∀ slots : Fin k → Fin (Module.finrank ℝ (TangentSpace I x)),
      component0S (I := I) b A slots ^ 2 ≤ K ^ 2 := by
    intro slots
    rw [component0S_apply]
    have h1 := h (fun a => b (slots a)) (fun a => by rw [hON, if_pos rfl])
    calc A (fun a => b (slots a)) ^ 2 = |A (fun a => b (slots a))| ^ 2 := (sq_abs _).symm
      _ ≤ K ^ 2 := pow_le_pow_left₀ (abs_nonneg _) h1 2
  have hcard : (∑ _slots : Fin k → Fin (Module.finrank ℝ (TangentSpace I x)), K ^ 2) =
      (Module.finrank ℝ E : ℝ) ^ k * K ^ 2 := by
    rw [Finset.sum_const, Finset.card_univ, Fintype.card_fun, Fintype.card_fin, Fintype.card_fin,
      nsmul_eq_mul]
    push_cast
    rfl
  calc Real.sqrt (∑ slots : Fin k → Fin (Module.finrank ℝ (TangentSpace I x)),
        component0S (I := I) b A slots ^ 2)
      ≤ Real.sqrt ((Module.finrank ℝ E : ℝ) ^ k * K ^ 2) :=
        Real.sqrt_le_sqrt ((Finset.sum_le_sum fun slots _ => hterm slots).trans_eq hcard)
    _ = Real.sqrt ((Module.finrank ℝ E : ℝ) ^ k) * K := by
        rw [Real.sqrt_mul (by positivity), Real.sqrt_sq hK]

/-- **Interpolation of the covariant derivatives of a `(0, 2)` tensor field on a compact
manifold**: `|∇^(j+1) h| ≤ n^((j+3)/2) (3 √(B₀ B₂) + 3 B₀)` when `|∇^j h| ≤ B₀` and
`|∇^(j+2) h| ≤ B₂` everywhere. -/
theorem tensor02CovDerivNorm_interpolation (γ : SmoothRiemannianMetric I N)
    (h : Tensor0SField (I := I) (M := N) (n := ∞) 2) (j : ℕ) {B₀ B₂ : ℝ} (hB₀ : 0 ≤ B₀)
    (hB₂ : 0 ≤ B₂)
    (h0 : ∀ y : N, tensor02CovDerivNormWith (I := I) j h γ γ y ≤ B₀)
    (h2 : ∀ y : N, tensor02CovDerivNormWith (I := I) (j + 2) h γ γ y ≤ B₂) (x : N) :
    tensor02CovDerivNormWith (I := I) (j + 1) h γ γ x ≤
      Real.sqrt ((Module.finrank ℝ E : ℝ) ^ (j + 1 + 2)) *
        (3 * Real.sqrt (B₀ * B₂) + 3 * B₀) := by
  classical
  have hnorm : ∀ (a : ℕ) (y : N), tensor02CovDerivNormWith (I := I) a h γ γ y =
      Real.sqrt (normSq0S (I := I) γ y (a + 2) (covDerivOfField (I := I) γ h a y)) := by
    intro a y
    unfold tensor02CovDerivNormWith
    rw [tensor02_cov_deriv_eq_cov_deriv_of_field]
  have hstep : ∀ a : ℕ, metricNabla0S γ (covDerivOfField (I := I) γ h a) =
      covDerivOfField (I := I) γ h (a + 1) := by
    intro a
    rw [covDerivOfField_succ]
    exact DFunLike.ext _ _ fun y => rfl
  -- operator bounds from the norms
  have hop : ∀ (a : ℕ) {B : ℝ}, (∀ y : N, tensor02CovDerivNormWith (I := I) a h γ γ y ≤ B) →
      ∀ (y : N) (v : Fin (a + 2) → TangentSpace I y),
        |covDerivOfField (I := I) γ h a y v| ≤ B * ∏ i, Real.sqrt (γ.inner y (v i) (v i)) := by
    intro a B hB y v
    obtain ⟨b, hON⟩ := exists_orthonormal_basis (I := I) γ y
    have habs := abs_apply_le_sqrt_normSq0S (I := I) γ y (a + 2) b hON
      (covDerivOfField (I := I) γ h a y) v
    rw [← hnorm a y] at habs
    exact habs.trans (mul_le_mul_of_nonneg_right (hB y)
      (Finset.prod_nonneg fun _ _ => Real.sqrt_nonneg _))
  have hK₂ : ∀ (y : N) (u u' : TangentSpace I y) (v : Fin (j + 2) → TangentSpace I y),
      |metricNabla0S γ (metricNabla0S γ (covDerivOfField (I := I) γ h j)) y
          (Fin.cons u (Fin.cons u' v))| ≤
        B₂ * (Real.sqrt (γ.inner y u u) * Real.sqrt (γ.inner y u' u') *
          ∏ a, Real.sqrt (γ.inner y (v a) (v a))) := by
    intro y u u' v
    rw [hstep j, hstep (j + 1)]
    have h1 := hop (j + 2) h2 y (Fin.cons u (Fin.cons u' v))
    rw [Fin.prod_univ_succ, Fin.prod_univ_succ] at h1
    simp only [Fin.cons_zero, Fin.cons_succ] at h1
    exact h1.trans_eq (by ring)
  have hint := interpolation_compact γ (covDerivOfField (I := I) γ h j) hB₀ hB₂ (hop j h0) hK₂
  rw [hnorm (j + 1) x]
  refine sqrt_normSq0S_le_of_unit_bound γ x _ (by positivity) (fun m hm => ?_)
  have h3 := hint x (m 0) (Fin.tail m)
  rw [hstep j, Fin.cons_self_tail, hm 0, Real.sqrt_one, one_mul,
    Finset.prod_eq_one (fun a _ => by
      rw [show Fin.tail m a = m a.succ from rfl, hm, Real.sqrt_one]), mul_one] at h3
  exact h3

end BryantVerification.Interpolation
