import BryantVerification.RadialOrdinaryRadiusData
import BryantVerification.RadialLocalRicciProfile
import BryantVerification.RadialNormalRicciRegularity
import BryantVerification.RadialRicciIsotropy

/-! # Actual Ricci positivity on the original negative initial branch

The profile signs are derived from the original tensor equation. Tip
positivity follows by continuity of the actual Ricci tensor and isotropy.
No global Ricci sign is assumed.
-/

namespace BryantVerification

open CartesianChart

theorem ricciQuadratic_eq_tensorEvaluation {N : ℕ}
    (g gi : (Fin N → ℝ) → Matrix (Fin N) (Fin N) ℝ) (x v : Fin N → ℝ) :
    ricciQuadratic g gi x v = tensorEvaluation (fun i j => ricci g gi x i j) v v := by
  simp only [ricciQuadratic, metricPair, cartDot, tensorEvaluation, Finset.sum_mul]
  exact Finset.sum_congr rfl fun i _ => Finset.sum_congr rfl fun j _ => by ring

namespace GlobalRadialChart

open Set Filter Bundle Manifold
open scoped Topology Manifold ContDiff Bundle

set_option backward.isDefEq.respectTransparency false

variable {N : ℕ} [Nonempty (Fin N)] {M : Type*} [MetricSpace M] [CompleteSpace M]
  [ChartedSpace (Fin N → ℝ) M] [IsManifold 𝓘(ℝ, Fin N → ℝ) ∞ M]
  [RiemannianBundle (fun p : M => TangentSpace 𝓘(ℝ, Fin N → ℝ) p)]
  [IsContMDiffRiemannianBundle 𝓘(ℝ, Fin N → ℝ) ∞ (Fin N → ℝ)
    (fun p : M => TangentSpace 𝓘(ℝ, Fin N → ℝ) p)]
  [IsRiemannianManifold 𝓘(ℝ, Fin N → ℝ) M]

theorem normalLongitudinalCoefficient_smooth_positive (p : M) (z a : Fin N) :
    ContDiffOn ℝ ∞ (radialLongitudinalCoefficient (normalPullbackMetric (framedNormalMap (N := N) p)) z a)
      (Ioi 0) := by
  intro s hs
  have hA := normalAngularCoefficient_contDiffAt (N := N) p z a hs
  exact ((contDiffAt_const.sub hA).div contDiffAt_id hs.ne').contDiffWithinAt

namespace RotationalIsometryFamily

variable {p : M} (R : RotationalIsometryFamily (N := N) p) {f : M → ℝ}
  (hsol : IsSteadyGradientRicciSoliton (N := N) f)
  (hinv : ∀ Q, (∀ i j, ∑ c, Q c i * Q c j = if i = j then 1 else 0) →
    ∀ q, f (R.rotation Q q) = f q) (hN : 3 ≤ N) (z a : Fin N) (haz : a ≠ z)

include R hsol hinv hN haz

theorem normal_ricci_radial_profile {s : ℝ} (hs : 0 < s) :
    cartesianRicciTensor (normalPullbackMetric (framedNormalMap (N := N) p)) (axisPt z (Real.sqrt s)) z z =
      -((N : ℝ) - 1) * (R.radiusData hsol hinv hN z a haz).K s := by
  let c := R.radiusData hsol hinv hN z a haz
  have hmetric : normalPullbackMetric (framedNormalMap (N := N) p) =
      gCart c.A (radialLongitudinalCoefficient (normalPullbackMetric (framedNormalMap p)) z a) :=
    funext fun y => framedNormalPullback_cartesian p R.normal_metric_invariant z a haz y
  unfold cartesianRicciTensor
  rw [hmetric]
  have h := ricci_local_axis_radial_profile (normalLongitudinalCoefficient_smooth_positive p z a)
    c.positive (normalAngularCoefficient_gauge p z a) hs z
  exact h.trans (congrArg (fun k : ℝ => -((N : ℝ) - 1) * k) (c.K_germ hs).eq_of_nhds.symm)

theorem normal_ricci_tip_profile :
    cartesianRicciTensor (normalPullbackMetric (framedNormalMap (N := N) p)) 0 z z =
      -((N : ℝ) - 1) * (3 / 2 * deriv (deriv (normalAngularRadiusProfile (N := N) p z a)) 0) := by
  let c := R.radiusData hsol hinv hN z a haz
  let G := normalPullbackMetric (framedNormalMap (N := N) p)
  have hR : Continuous (fun x => cartesianRicciTensor G x z z) :=
    (normalPullbackRicci_contDiff (framedNormalMap_contMDiff p)
      (fun x => (R.normal_differential_bijective hsol hinv hN z a haz x).1) z z).continuous
  have haxis : Continuous (fun s : ℝ => axisPt z (Real.sqrt s)) := by unfold axisPt; fun_prop
  have hl := (hR.comp haxis).continuousAt (x := (0 : ℝ)) |>.tendsto.mono_left
    (nhdsWithin_le_nhds (s := Ioi (0 : ℝ)))
  have hr : Tendsto (fun s : ℝ => -((N : ℝ) - 1) * c.K s) (𝓝[>] 0)
      (𝓝 (-((N : ℝ) - 1) * c.K 0)) :=
    (continuous_const.mul c.K_continuous).continuousAt.tendsto.mono_left nhdsWithin_le_nhds
  have heq : (fun s => cartesianRicciTensor G (axisPt z (Real.sqrt s)) z z) =ᶠ[𝓝[>] 0]
      fun s => -((N : ℝ) - 1) * c.K s := by
    filter_upwards [self_mem_nhdsWithin] with s hs
    exact R.normal_ricci_radial_profile hsol hinv hN z a haz hs
  have h := tendsto_nhds_unique_of_eventuallyEq hl hr heq
  have hzero : axisPt z 0 = (0 : Fin N → ℝ) := by ext i; simp [axisPt]
  simpa only [Function.comp_def, Real.sqrt_zero, hzero, c.K_zero] using! h

theorem normal_ricci_positive
    (hbranch : deriv (deriv (normalAngularRadiusProfile (N := N) p z a)) 0 < 0)
    (x v : Fin N → ℝ) (hv : v ≠ 0) :
    0 < tensorEvaluation (cartesianRicciTensor (normalPullbackMetric (framedNormalMap (N := N) p)) x) v v := by
  let c := R.radiusData hsol hinv hN z a haz
  let G := normalPullbackMetric (framedNormalMap (N := N) p)
  by_cases hx : x = 0
  · subst x
    have hd (x : Fin N → ℝ) := (R.normal_differential_bijective hsol hinv hN z a haz x).1
    have hrot := cartesianRicciTensor_invariant (normalPullbackMetric_contDiff (framedNormalMap_contMDiff p))
      (fun x => normalPullbackMetric_posDef _ x (hd x)) R.normal_metric_invariant
    rw [hrot.zero_quadratic z v, R.normal_ricci_tip_profile hsol hinv hN z a haz]
    have hNr : (2 : ℝ) < N := by exact_mod_cast (show 2 < N by omega)
    exact mul_pos (mul_pos_of_neg_of_neg (by linarith) (by linarith)) (sq_pos_of_ne_zero hv)
  · have hs := sq_pos_of_ne_zero hx
    have hsign := R.radiusData_curvature_signs hsol hinv hN z a haz hbranch
    have hH : radialProfile c.A (deriv c.A) (CartesianChart.sq x) < 1 := by
      rw [← (c.H_germ hs).eq_of_nhds]
      exact hsign.2 _ hs
    have hK : radialProfileSlope c.A (deriv c.A) (deriv (deriv c.A)) (CartesianChart.sq x) < 0 := by
      rw [← (c.K_germ hs).eq_of_nhds]
      exact hsign.1 _ hs.le
    have h := ricci_positive_of_local_profile (normalLongitudinalCoefficient_smooth_positive p z a)
      c.positive (normalAngularCoefficient_gauge p z a) (by omega) hx hH hK v hv
    rw [ricciQuadratic_eq_tensorEvaluation] at h
    have hmetric : normalPullbackMetric (framedNormalMap (N := N) p) =
        gCart c.A (radialLongitudinalCoefficient (normalPullbackMetric (framedNormalMap p)) z a) :=
      funext fun y => framedNormalPullback_cartesian p R.normal_metric_invariant z a haz y
    change 0 < tensorEvaluation (fun i j => ricci (normalPullbackMetric (framedNormalMap (N := N) p))
      (fun y => (normalPullbackMetric (framedNormalMap p) y)⁻¹) x i j) v v
    rw [hmetric]
    exact h

theorem intrinsic_ricci_positive_on_normal_image
    (hbranch : deriv (deriv (normalAngularRadiusProfile (N := N) p z a)) 0 < 0)
    (x v : Fin N → ℝ) (hv : v ≠ 0) :
    0 < tensorEvaluation (riemannianRicciTensor (framedNormalMap (N := N) p x)) v v := by
  have hd := R.normal_differential_bijective hsol hinv hN z a haz x
  obtain ⟨w, hw⟩ := hd.2 v
  have hwne : w ≠ 0 := by
    intro hz
    rw [hz, map_zero] at hw
    exact hv hw.symm
  have h := R.normal_ricci_positive hsol hinv hN z a haz hbranch x w hwne
  change 0 < tensorEvaluation (fun i j => ricci (normalPullbackMetric (framedNormalMap (N := N) p))
    (fun y => (normalPullbackMetric (framedNormalMap p) y)⁻¹) x i j) w w at h
  rw [normalPullbackRicci_form (framedNormalMap_contMDiff p) hd.1, hw] at h
  exact h

end RotationalIsometryFamily
end GlobalRadialChart
end BryantVerification
