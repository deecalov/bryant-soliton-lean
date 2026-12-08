import BryantVerification.RadialNormalMetricRepresentation
import BryantVerification.RadialSquaredRadiusRegularity

/-! # The actual angular profile supplies its own tip regularity and no-collapse jets -/

namespace BryantVerification

open Set

noncomputable def sphericalSteadyResidual (n : ℝ) (A F1 : ℝ → ℝ) (s : ℝ) : ℝ :=
  2 * s * A s * radialAreaSlope A (deriv A) s * F1 s -
    s * (2 * A s * (2 * deriv A s + s * deriv (deriv A) s) -
      radialAreaSlope A (deriv A) s * deriv A s) -
    (n - 2) * (radialAreaSlope A (deriv A) s ^ 2 - A s)

namespace GlobalRadialChart

open Filter Bundle Manifold CartesianChart
open scoped Topology Manifold ContDiff Bundle

set_option backward.isDefEq.respectTransparency false

variable {N : ℕ} [Nonempty (Fin N)] {M : Type*} [MetricSpace M] [CompleteSpace M]
  [ChartedSpace (Fin N → ℝ) M] [IsManifold 𝓘(ℝ, Fin N → ℝ) ∞ M]
  [RiemannianBundle (fun p : M => TangentSpace 𝓘(ℝ, Fin N → ℝ) p)]
  [IsContMDiffRiemannianBundle 𝓘(ℝ, Fin N → ℝ) ∞ (Fin N → ℝ)
    (fun p : M => TangentSpace 𝓘(ℝ, Fin N → ℝ) p)]
  [IsRiemannianManifold 𝓘(ℝ, Fin N → ℝ) M]

noncomputable def normalAngularRadiusProfile (p : M) (z a : Fin N) (r : ℝ) : ℝ :=
  normalPullbackMetric (framedNormalMap (N := N) p) (axisPt z r) a a

noncomputable def normalAngularCoefficient (p : M) (z a : Fin N) (s : ℝ) : ℝ :=
  radialAngularCoefficient (normalPullbackMetric (framedNormalMap (N := N) p)) z a s

theorem normalAngularRadiusProfile_contDiff (p : M) (z a : Fin N) :
    ContDiff ℝ ∞ (normalAngularRadiusProfile (N := N) p z a) := by
  apply (normalPullbackMetric_contDiff (framedNormalMap_contMDiff (N := N) p) a a).comp
  unfold axisPt
  fun_prop

theorem normalAngularRadiusProfile_zero (p : M) (z a : Fin N) :
    normalAngularRadiusProfile (N := N) p z a 0 = 1 := by
  have haxis : axisPt z 0 = (0 : Fin N → ℝ) := by ext i; simp [axisPt]
  simp only [normalAngularRadiusProfile, haxis, framedNormalPullback_zero, ite_true]

theorem normalAngularCoefficient_areaSlope_continuous (p : M) (z a : Fin N) :
    ContinuousOn (radialAreaSlope (normalAngularCoefficient (N := N) p z a)
      (deriv (normalAngularCoefficient p z a))) (Ici 0) :=
  squaredRadiusCoefficient_areaSlope_continuousOn (normalAngularRadiusProfile_contDiff p z a)

theorem normalAngularCoefficient_contDiffAt (p : M) (z a : Fin N) {s : ℝ} (hs : 0 < s) :
    ContDiffAt ℝ ∞ (normalAngularCoefficient (N := N) p z a) s :=
  squaredRadiusCoefficient_contDiffAt (normalAngularRadiusProfile_contDiff p z a) hs

theorem normalAngularCoefficient_positive_of_spherical_equation (p : M) (z a : Fin N)
    {n : ℝ} (hn : 2 < n) (F1 : ℝ → ℝ)
    (hsol : ∀ s, 0 < s → 0 < normalAngularCoefficient (N := N) p z a s →
      sphericalSteadyResidual n (normalAngularCoefficient p z a) F1 s = 0) :
    ∀ s, 0 < normalAngularCoefficient (N := N) p z a s := by
  intro s
  by_cases hs : 0 ≤ s
  · have hT : 0 < s + 1 := by linarith
    have h := squaredRadiusCoefficient_no_finite_angular_collapse
      (normalAngularRadiusProfile_contDiff p z a)
      (by rw [normalAngularRadiusProfile_zero]; norm_num) hT hn
      (fun r hr hAr => hsol r hr.1 hAr)
    exact h s ⟨hs, by linarith⟩
  · have hsqrt : Real.sqrt s = 0 := Real.sqrt_eq_zero_of_nonpos (le_of_not_ge hs)
    have haxis : axisPt z 0 = (0 : Fin N → ℝ) := by ext i; simp [axisPt]
    simp only [normalAngularCoefficient, radialAngularCoefficient, hsqrt, haxis,
      framedNormalPullback_zero, ite_true]
    norm_num

theorem normalAngularCoefficient_gauge (p : M) (z a : Fin N) (s : ℝ) :
    normalAngularCoefficient (N := N) p z a s +
      s * radialLongitudinalCoefficient (normalPullbackMetric (framedNormalMap p)) z a s = 1 := by
  by_cases hs : s = 0
  · subst s
    simp only [normalAngularCoefficient, framedNormal_angular_coefficient_zero, zero_mul, add_zero]
  · unfold radialLongitudinalCoefficient normalAngularCoefficient
    field_simp
    ring

end GlobalRadialChart
end BryantVerification
