import BryantSymmetry.DriftCoefficientRegularity
import BryantSymmetry.SmoothStaticCoefficients
import BryantSymmetry.CoordinateMetricEnergy

/-! Local compactness of actual zero-drift vector fields, from their intrinsic norm bound. -/
noncomputable section
set_option autoImplicit false
set_option backward.isDefEq.respectTransparency false
open Set Filter Bundle Manifold
open scoped Topology ContDiff Manifold

namespace BryantVerification.VectorTransport
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Connection
open DifferentialGeometry.Geometry.Curvature DifferentialGeometry.Geometry.Operator
open BryantVerification.UpstreamAdapter BryantVerification.Killing BryantVerification.ParabolicLp
open BryantVerification.EllipticSystem
local notation "E" => Model 3
local notation "E3" => EuclideanSpace ℝ (Fin 3)
set_option maxHeartbeats 1600000
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace

variable {M : Type*} [TopologicalSpace M] [ChartedSpace E M]
  [IsManifold (model 3) ∞ M] [T2Space M]

omit [T2Space M] in
/-- A bound on the inverse metric alone suffices for the component estimate. -/
theorem localVectorCoordinates_bound_of_inverse (g : SmoothRiemannianMetric (model 3) M) (α : M)
    (W : SmoothVectorField M) {y : E} (hy : y ∈ (extChartAt (model 3) α).target)
    {A D : ℝ} (hA : 0 < A) (hD : 0 ≤ D)
    (hi : ∀ i j, |(localMetricMatrix g α y)⁻¹ i j| ≤ A)
    (hn : metricFieldNorm g W ((extChartAt (model 3) α).symm y) ≤ D) (k : Fin 3) :
    |localVectorCoordinates α W y k| ≤ Real.sqrt (9*A*D^2) := by
  let G := localMetricMatrix g α y
  have hG := localMetricMatrix_posDef g α hy
  have hl := heat_inverse_lower_from_upper (EuclideanSpace.basisFun (Fin 3) ℝ) G⁻¹ hG.inv
    (by positivity : 0 < 9*A) (heat_entry_upper _ G⁻¹ hA.le hi)
  rw [Matrix.nonsing_inv_nonsing_inv G (isUnit_iff_ne_zero.mpr (ne_of_gt hG.det_pos))] at hl
  let v := localVectorCoordinates α W y
  let w : E3 := WithLp.toLp 2 v
  have hquad : inner ℝ w (heatPrincipalLinear (EuclideanSpace.basisFun (Fin 3) ℝ) G w) =
      g.inner ((extChartAt (model 3) α).symm y)
        (W ((extChartAt (model 3) α).symm y)) (W ((extChartAt (model 3) α).symm y)) := by
    rw [heatPrincipalLinear_standard]
    have hb := chartLeviCivitaGoodSet_mem_baseSet
      ((mem_chartLeviCivitaGoodSet_iff_mem_extChartAt_source (I := model 3) α _).mpr
        ((extChartAt (model 3) α).map_target hy))
    have he := localMetricMatrix_quadratic g α y v
    rw [show trivFromE (model 3) α ((extChartAt (model 3) α).symm y) v =
      W ((extChartAt (model 3) α).symm y) from trivFromE_trivToE (model 3) α hb _] at he
    convert he using 1
    simp [w, G, PiLp.inner_apply, DeGiorgi.matMulE_apply,
      Matrix.mulVec, dotProduct, mul_comm]
  have hlow := hl w
  rw [hquad] at hlow
  have hnon := metric_inner_self_nonneg g ((extChartAt (model 3) α).symm y)
    (W ((extChartAt (model 3) α).symm y))
  have he : g.inner ((extChartAt (model 3) α).symm y)
      (W ((extChartAt (model 3) α).symm y)) (W ((extChartAt (model 3) α).symm y)) ≤ D^2 := by
    change Real.sqrt _ ≤ D at hn
    nlinarith [Real.sq_sqrt hnon, Real.sqrt_nonneg (g.inner ((extChartAt (model 3) α).symm y)
      (W ((extChartAt (model 3) α).symm y)) (W ((extChartAt (model 3) α).symm y)))]
  have hw : ‖w‖^2 ≤ 9*A*D^2 := by
    have h := hlow.trans he
    have hp : 0 < 9*A := by positivity
    have hh := (div_le_iff₀ hp).mp (show ‖w‖^2/(9*A) ≤ D^2 by
      simpa only [one_div, div_eq_mul_inv, mul_comm, one_mul] using h)
    nlinarith
  have hk : |v k| ≤ ‖w‖ := PiLp.norm_apply_le w k
  have hsqrt : ‖w‖ ≤ Real.sqrt (9*A*D^2) := by
    nlinarith [Real.sq_sqrt (show 0 ≤ 9*A*D^2 by positivity), Real.sqrt_nonneg (9*A*D^2), norm_nonneg w]
  exact hk.trans hsqrt

/-- **A fixed chart has one smaller ball on which bounded zero-drift sequences have smooth
elliptic limits.** The radii and coefficient structure are derived from `g` and `f`. -/
theorem local_drift_compactness (g : SmoothRiemannianMetric (model 3) M)
    (f : C^∞⟮model 3,M;ℝ⟯) (α : M) (c : E) (hc : c ∈ (extChartAt (model 3) α).target) :
    ∃ s r : ℝ, 0 < r ∧ r < s ∧
      (∀ x ∈ Metric.closedBall (0 : E3) s, centeredModelCoordinates c x ∈ (extChartAt (model 3) α).target) ∧
      ∀ (W : ℕ → SmoothVectorField M) (D : ℝ), 0 ≤ D →
        (∀ n x, x ∈ Metric.ball (0 : E3) s →
          metricFieldNorm g (W n) ((extChartAt (model 3) α).symm (centeredModelCoordinates c x)) ≤ D) →
        (∀ n x, x ∈ Metric.ball (0 : E3) s →
          vectorDrift g f (W n) ((extChartAt (model 3) α).symm (centeredModelCoordinates c x)) = 0) →
        ∃ (σ : ℕ → ℕ) (w : Fin 3 → E3 → ℝ), StrictMono σ ∧
          (∀ k, ContDiffOn ℝ ∞ (w k) (Metric.ball 0 r)) ∧
          (∀ k x, x ∈ Metric.ball 0 r → nondivergenceSystem (driftEuclideanPrincipal g α c)
            (driftEuclideanFirst g f α c) (driftEuclideanZero g f α c) w k x = 0) ∧
          ∀ k x, x ∈ Metric.ball 0 r → Tendsto
            (fun n => centeredComponent c (localVectorCoordinates α (W (σ n))) k x) atTop (𝓝 (w k x)) := by
  let U := (centeredModelCoordinates c) ⁻¹' (extChartAt (model 3) α).target
  have hU : IsOpen U := (isOpen_extChartAt_target (I := model 3) α).preimage
    (centeredModelCoordinates_contDiff c).continuous
  have h0 : (0 : E3) ∈ U := by simpa [U, centeredModelCoordinates] using hc
  obtain ⟨ha, hp, hB, hC⟩ := driftEuclideanCoefficients_regular g f α c
  obtain ⟨s, S, hs, hsub, hSs, hframe, haS, hBS, hCS⟩ := exists_static_coefficients hU h0
    (driftEuclideanPrincipal g α c) (driftEuclideanFirst g f α c) (driftEuclideanZero g f α c)
    ha hp (fun k l i => (hB k l i).continuousOn) (fun k l => (hC k l).continuousOn)
  let r := (S.radius/2)^2/16
  have hr : 0 < r := by have h := S.radius_pos; dsimp [r]; positivity
  have hrS : r < S.radius := by
    have h := S.radius_pos
    have h1 := S.radius_le_one
    dsimp [r]
    nlinarith
  refine ⟨s, r, hr, hrS.trans hSs, hsub, ?_⟩
  intro W D hD hn hzero
  have hsu : Metric.ball (0 : E3) s ⊆ U := Metric.ball_subset_closedBall.trans hsub
  have hac : ContinuousOn (fun x (i j : Fin 3) => driftEuclideanPrincipal g α c x i j)
      (Metric.closedBall 0 s) := continuousOn_pi.mpr fun i => continuousOn_pi.mpr fun j =>
    (ha i j).continuousOn.mono hsub
  obtain ⟨A₀, hA₀⟩ := (isCompact_closedBall (0 : E3) s).exists_bound_of_continuousOn hac
  let A := max A₀ 0 + 1
  have hA : 0 < A := by dsimp [A]; positivity
  have hAb : ∀ x ∈ Metric.closedBall (0 : E3) s, ∀ i j,
      |driftEuclideanPrincipal g α c x i j| ≤ A := fun x hx i j =>
    (norm_le_pi_norm (fun j => driftEuclideanPrincipal g α c x i j) j).trans
      ((norm_le_pi_norm (fun i j => driftEuclideanPrincipal g α c x i j) i).trans
        ((hA₀ x hx).trans (by dsimp [A]; linarith [le_max_left A₀ 0])))
  obtain ⟨σ, w, hσ, hw, hweq, hlim, -⟩ := static_smooth_compactness S hframe
    (driftEuclideanPrincipal g α c) (driftEuclideanFirst g f α c) (driftEuclideanZero g f α c)
    haS hBS hCS hSs (Real.sqrt_nonneg (9*A*D^2))
    (fun i j => (ha i j).mono hsu) (fun x hx => hp x (hsu hx))
    (fun k l i => (hB k l i).mono hsu) (fun k l => (hC k l).mono hsu)
    (fun n => centeredComponent c (localVectorCoordinates α (W n)))
    (fun n k x hx => ((contDiffAt_pi.mp
      (localVectorCoordinates_smoothAt α (W n) (W n).contMDiff (hsu hx)) k).comp x
        (centeredModelCoordinates_contDiff c).contDiffAt).contDiffWithinAt)
    (fun n k x hx => localVectorCoordinates_bound_of_inverse g α (W n)
      (hsu (mem_ball_zero_iff.mpr (hx.trans hSs))) hA hD
      (hAb x (mem_closedBall_zero_iff.mpr (hx.trans hSs).le))
      (hn n x (mem_ball_zero_iff.mpr (hx.trans hSs))) k)
    (fun n k x hx => by
      rw [driftEuclideanSystem_eq g f α c (W n) k x (hsu (Metric.ball_subset_ball hSs.le hx))]
      change trivToE (model 3) α _ (vectorDrift g f (W n) _) k = 0
      rw [hzero n x (Metric.ball_subset_ball hSs.le hx), map_zero]
      rfl)
  exact ⟨σ, w, hσ, hw, hweq, fun k x hx => (hlim k).tendsto_at (Metric.ball_subset_closedBall hx)⟩

end BryantVerification.VectorTransport
