import Mathlib.Geometry.Manifold.Riemannian.Basic
import Mathlib.Topology.UniformSpace.Cauchy

/-! # Finite-time position limits in a complete Riemannian manifold

Bounded metric speed implies a Lipschitz estimate and, by metric completeness,
a position limit at every finite endpoint. This is one part of geodesic
continuation; continuation of the tangent vector is not asserted here.
-/

namespace BryantVerification
namespace GlobalRadialChart

open Set Filter MeasureTheory Manifold Bundle
open scoped Manifold ENNReal NNReal Topology

variable {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]
  {M : Type*} [MetricSpace M] [ChartedSpace E M]
  [RiemannianBundle (fun p : M => TangentSpace 𝓘(ℝ, E) p)]
  [IsRiemannianManifold 𝓘(ℝ, E) M]

private theorem edist_le_speed_mul_time
    {γ : ℝ → M} {T a b : ℝ} {C : ℝ≥0}
    (hγ : ContMDiffOn 𝓘(ℝ, ℝ) 𝓘(ℝ, E) 1 γ (Iio T))
    (hspeed : ∀ t < T, ‖mfderiv 𝓘(ℝ, ℝ) 𝓘(ℝ, E) γ t 1‖ₑ ≤ (C : ℝ≥0∞))
    (hab : a ≤ b) (hb : b < T) :
    edist (γ a) (γ b) ≤ (C : ℝ≥0∞) * ENNReal.ofReal (b - a) := by
  rw [IsRiemannianManifold.out (I := 𝓘(ℝ, E))]
  apply (Manifold.riemannianEDist_le_pathELength
    (hγ.mono (fun _ ht => ht.2.trans_lt hb)) rfl rfl hab).trans
  rw [Manifold.pathELength_eq_lintegral_mfderiv_Icc]
  calc
    _ ≤ ∫⁻ _t in Icc a b, (C : ℝ≥0∞) :=
      setLIntegral_mono' measurableSet_Icc (fun t ht => hspeed t (ht.2.trans_lt hb))
    _ = _ := by simp [Real.volume_Icc]

theorem lipschitzOnWith_of_bounded_riemannian_speed
    {γ : ℝ → M} {T : ℝ} {C : ℝ≥0}
    (hγ : ContMDiffOn 𝓘(ℝ, ℝ) 𝓘(ℝ, E) 1 γ (Iio T))
    (hspeed : ∀ t < T, ‖mfderiv 𝓘(ℝ, ℝ) 𝓘(ℝ, E) γ t 1‖ₑ ≤ (C : ℝ≥0∞)) :
    LipschitzOnWith C γ (Iio T) := by
  intro a ha b hb
  rcases le_total a b with hab | hba
  · have hdist : edist a b = ENNReal.ofReal (b - a) := by
      rw [edist_dist, Real.dist_eq, abs_of_nonpos (sub_nonpos.mpr hab), neg_sub]
    rw [hdist]
    exact edist_le_speed_mul_time hγ hspeed hab hb
  · have hdist : edist a b = ENNReal.ofReal (a - b) := by
      rw [edist_dist, Real.dist_eq, abs_of_nonneg (sub_nonneg.mpr hba)]
    rw [hdist, edist_comm (γ a)]
    exact edist_le_speed_mul_time hγ hspeed hba ha

/-- Metric completeness is used to obtain an actual endpoint in M, not
merely a Cauchy estimate or a postulated endpoint certificate. -/
theorem exists_position_limit_of_complete_bounded_speed [CompleteSpace M]
    {γ : ℝ → M} {T : ℝ} {C : ℝ≥0}
    (hγ : ContMDiffOn 𝓘(ℝ, ℝ) 𝓘(ℝ, E) 1 γ (Iio T))
    (hspeed : ∀ t < T, ‖mfderiv 𝓘(ℝ, ℝ) 𝓘(ℝ, E) γ t 1‖ₑ ≤ (C : ℝ≥0∞)) :
    ∃ p : M, Tendsto γ (𝓝[<] T) (𝓝 p) := by
  have hid : Tendsto (id : ℝ → ℝ) (𝓝[<] T) (𝓝 T) := nhdsWithin_le_nhds
  have hc : Cauchy (𝓝[<] T) := by simpa using hid.cauchy_map
  exact cauchy_map_iff_exists_tendsto.mp
    (hc.map_of_le (lipschitzOnWith_of_bounded_riemannian_speed hγ hspeed).uniformContinuousOn
      inf_le_right)

end GlobalRadialChart
end BryantVerification
