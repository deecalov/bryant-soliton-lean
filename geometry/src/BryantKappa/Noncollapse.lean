import BryantKappa.FarVolume
import BryantKappa.CapRadius
import BryantKappa.CompactVolume

/-! All spatial scales are noncollapsed, with no volume certificate in the inputs. -/
noncomputable section
open Bundle Manifold Set MeasureTheory
open scoped Manifold ContDiff ENNReal

namespace BryantVerification.Kappa
open DifferentialGeometry DifferentialGeometry.Tensor0SBundle
open DifferentialGeometry.Geometry.Curvature DifferentialGeometry.Integral.Measure
open BryantVerification.UpstreamAdapter CartesianChart

set_option backward.isDefEq.respectTransparency false
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace

theorem exists_static_noncollapsed {n : ℝ} (c : RadialSteadyRadiusData n)
    (g : SmoothRiemannianMetric (model 3) (Model 3)) (B : ℝ → ℝ)
    (ha : ∀ r, 0 < c.a r) (hg : coordinateMetric g = gCart c.A B)
    (hnorm : ∀ s, c.A s + s * B s = 1)
    (hn : 2 < n) (hbranch : deriv (deriv c.a) 0 < 0) :
    ∃ kappa : ℝ, 0 < kappa ∧ StaticNoncollapsed (euclideanPullbackMetric g) kappa := by
  obtain ⟨R, hR, hcap⟩ := cap_controlled_radius_bound c g B ha hg hnorm hn hbranch
  obtain ⟨kcap, hkcap, hvol⟩ := compact_volume_lower c g B ha hg hnorm hn hbranch hR
  let kfar := (orbitGap c / 100) ^ 3 / 8
  have hkfar : 0 < kfar := by
    have hd := (orbitGap_bounds c ha hn hbranch).1
    dsimp [kfar]
    positivity
  refine ⟨min kcap kfar, lt_min hkcap hkfar, ?_⟩
  intro x rho hrho hcontrol
  have hdim : Module.finrank ℝ (EuclideanModel 3) = 3 := by simp [EuclideanModel]
  rw [hdim]
  by_cases hx : 1 ≤ ‖x‖
  · have hc := hcontrol x (by
      change riemannianEDistOf (euclideanPullbackMetric g) x x < ENNReal.ofReal rho
      rw [riemannianEDistOf_self]
      exact ENNReal.ofReal_pos.mpr hrho)
    exact (mul_le_mul_of_nonneg_right (ENNReal.ofReal_le_ofReal (min_le_right kcap kfar))
      (bot_le)).trans (far_volume_lower c g B ha hg hnorm hn hbranch hx hrho hc)
  · have hx' : ‖x‖ ≤ 1 := (lt_of_not_ge hx).le
    exact (mul_le_mul_of_nonneg_right (ENNReal.ofReal_le_ofReal (min_le_left kcap kfar))
      (bot_le)).trans (hvol x hx' rho hrho (hcap x hx' rho hrho hcontrol))

end BryantVerification.Kappa
