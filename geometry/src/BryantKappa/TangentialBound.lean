import BryantKappa.QuadraticBounds
import DifferentialGeometry.Geometry.Curvature.Bounds.RiemannTensorOperator

/-! In three dimensions a tangential two-plane controls the orbit radius. -/
noncomputable section
open Bundle Manifold Set NormedSpace
open scoped Manifold ContDiff InnerProductSpace

namespace BryantVerification.Kappa

open DifferentialGeometry DifferentialGeometry.Geometry.Curvature
open DifferentialGeometry.Geometry.Riemannian DifferentialGeometry.Tensor0SBundle
open BryantVerification.UpstreamAdapter CartesianChart

set_option backward.isDefEq.respectTransparency false
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace

theorem tangent_orthonormal_pair (x : EuclideanModel 3) (hx : x ≠ 0) :
    ∃ u v : EuclideanModel 3, ‖u‖ = 1 ∧ ‖v‖ = 1 ∧
      ⟪x, u⟫_ℝ = 0 ∧ ⟪x, v⟫_ℝ = 0 ∧ ⟪u, v⟫_ℝ = 0 := by
  let w : Fin 3 → EuclideanModel 3 := fun _ => normalize x
  have hON : Orthonormal ℝ (({0} : Set (Fin 3)).domRestrict w) := by
    apply orthonormal_subsingleton_iff.mpr
    intro i
    exact norm_normalize hx
  obtain ⟨b, hb⟩ := hON.exists_orthonormalBasis_extension_of_card_eq (by simp [EuclideanModel])
  have hb0 : b 0 = normalize x := hb 0 (by simp)
  have hxrep : x = ‖x‖ • b 0 := by
    rw [hb0, norm_smul_normalize]
  refine ⟨b 1, b 2, b.orthonormal.norm_eq_one 1, b.orthonormal.norm_eq_one 2, ?_, ?_, ?_⟩
  · rw [hxrep, real_inner_smul_left, b.inner_eq_ite]; simp
  · rw [hxrep, real_inner_smul_left, b.inner_eq_ite]; simp
  · rw [b.inner_eq_ite]; simp

variable {n : ℝ} (c : RadialSteadyRadiusData n)
  (g : SmoothRiemannianMetric (model 3) (Model 3)) (B : ℝ → ℝ)
  (ha : ∀ r, 0 < c.a r) (hg : coordinateMetric g = gCart c.A B)
  (hnorm : ∀ s, c.A s + s * B s = 1)

include ha hg hnorm

theorem tangential_curvature_norm_bound {x : EuclideanModel 3} (hx : x ≠ 0) :
    1 - deriv (warping c) ‖x‖ ^ 2 ≤
      Real.sqrt (normSq0S (euclideanPullbackMetric g) x 4
        (metricRm04At (euclideanPullbackMetric g) x)) * warping c ‖x‖ ^ 2 := by
  let h := euclideanPullbackMetric g
  obtain ⟨u, v, hu, hv, hxu, hxv, huv⟩ := tangent_orthonormal_pair x hx
  have hform := metricRm04StdAt_radialBilinearField_tangential h
    (euclideanPullbackMetric_radial_germ c g B ha hg hnorm hx)
    (warping_smooth c ha) hx (warping_positive c ha (norm_pos_iff.mpr hx)).ne' hxu hxv
  simp only [hu, hv, huv, one_pow, mul_one, zero_pow (by decide : 2 ≠ 0), sub_zero] at hform
  have hgu : h.inner x u u = c.a ‖x‖ := by
    rw [euclideanPullbackMetric_cartesian g c.A B hg]
    simp [RadialSteadyRadiusData.A, squaredRadiusCoefficient,
      hu, hxu]
  have hgv : h.inner x v v = c.a ‖x‖ := by
    rw [euclideanPullbackMetric_cartesian g c.A B hg]
    simp [RadialSteadyRadiusData.A, squaredRadiusCoefficient,
      hv, hxv]
  obtain ⟨basis, hb⟩ := exists_orthonormal_basis h x
  have hCS := abs_apply_le_sqrt_normSq0S h x 4 basis hb (metricRm04At h x) (vec4 u v v u)
  have hprod : (∏ i : Fin 4, Real.sqrt (h.inner x (vec4 u v v u i) (vec4 u v v u i))) =
      (c.a ‖x‖) ^ 2 := by
    rw [Fin.prod_univ_four]
    change Real.sqrt (h.inner x u u) * Real.sqrt (h.inner x v v) *
      Real.sqrt (h.inner x v v) * Real.sqrt (h.inner x u u) = _
    rw [hgu, hgv]
    nlinarith [Real.sq_sqrt (ha ‖x‖).le]
  rw [hprod] at hCS
  have hupper := (le_abs_self _).trans hCS
  change metricRm04StandardAt h x u v v u ≤ _ at hupper
  have hf : metricRm04StandardAt h x u v v u =
      warping c ‖x‖ ^ 2 * (1 - deriv (warping c) ‖x‖ ^ 2) / ‖x‖ ^ 4 := hform
  rw [hf] at hupper
  have hr : 0 < ‖x‖ := norm_pos_iff.mpr hx
  have hp : 0 < warping c ‖x‖ := warping_positive c ha hr
  have hcoef : warping c ‖x‖ ^ 2 = ‖x‖ ^ 2 * c.a ‖x‖ := by
    dsimp [warping]
    rw [mul_pow, Real.sq_sqrt (ha _).le]
  have ht := (div_le_iff₀ (pow_pos hr 4)).mp hupper
  have heq : c.a ‖x‖ ^ 2 * ‖x‖ ^ 4 = warping c ‖x‖ ^ 4 := by
    rw [show warping c ‖x‖ ^ 4 = (warping c ‖x‖ ^ 2) ^ 2 by ring, hcoef]
    ring
  rw [mul_assoc, heq] at ht
  apply (mul_le_mul_iff_right₀ (sq_pos_of_pos hp)).mp
  calc
    warping c ‖x‖ ^ 2 * (1 - deriv (warping c) ‖x‖ ^ 2) ≤
      Real.sqrt (normSq0S h x 4 (metricRm04At h x)) * warping c ‖x‖ ^ 4 := ht
    _ = _ := by ring

theorem controlled_radius_le_twice_warping {x : EuclideanModel 3} (hx : x ≠ 0)
    {rho : ℝ} (hrho : 0 < rho)
    (hslope : deriv (warping c) ‖x‖ ≤ 1 / 2)
    (hslopenonneg : 0 ≤ deriv (warping c) ‖x‖)
    (hcontrol : rho ^ 4 * normSq0S (euclideanPullbackMetric g) x 4
      (metricRm04At (euclideanPullbackMetric g) x) ≤ 1) :
    rho ≤ 2 * warping c ‖x‖ := by
  let K := Real.sqrt (normSq0S (euclideanPullbackMetric g) x 4
    (metricRm04At (euclideanPullbackMetric g) x))
  have hK : 0 ≤ K := Real.sqrt_nonneg _
  have hKsq : K ^ 2 = normSq0S (euclideanPullbackMetric g) x 4
      (metricRm04At (euclideanPullbackMetric g) x) := Real.sq_sqrt (normSq0S_nonneg ..)
  have hsmall : rho ^ 2 * K ≤ 1 := by
    have hs : (rho ^ 2 * K) ^ 2 ≤ 1 := by
      calc
        _ = rho ^ 4 * K ^ 2 := by ring
        _ ≤ 1 := by rw [hKsq]; exact hcontrol
    nlinarith [sq_nonneg (rho ^ 2 * K - 1)]
  have ht := tangential_curvature_norm_bound c g B ha hg hnorm hx
  have hmul := mul_le_mul_of_nonneg_left ht (sq_nonneg rho)
  have hmul' := mul_le_mul_of_nonneg_right hsmall (sq_nonneg (warping c ‖x‖))
  have hs : deriv (warping c) ‖x‖ ^ 2 ≤ 1 / 4 := by nlinarith
  have hp := (warping_positive c ha (norm_pos_iff.mpr hx)).le
  nlinarith [sq_nonneg (rho - 2 * warping c ‖x‖)]

end BryantVerification.Kappa
