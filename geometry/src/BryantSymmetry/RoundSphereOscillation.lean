import BryantSymmetry.HeatBernsteinGradient
import DifferentialGeometry.Geometry.Flow.RicciFlow.Perelman.KappaSolutions.SphereShortConnector
import DifferentialGeometry.Geometry.Curvature.RoundSphere
import DifferentialGeometry.Analysis.Calculus.Derivative.Curve

noncomputable section
open Bundle Manifold Set
open scoped Manifold ContDiff Topology

namespace BryantVerification.CylinderHeat
open DifferentialGeometry DifferentialGeometry.Geometry
open DifferentialGeometry.Geometry.Operator DifferentialGeometry.Geometry.Curvature
open DifferentialGeometry.Geometry.Connection DifferentialGeometry.Integral.DivergenceTheorem
open DifferentialGeometry.Geometry.Riemannian
open DifferentialGeometry.PDE.RicciFlow.Perelman.KappaSolutions

set_option maxHeartbeats 1400000
set_option backward.isDefEq.respectTransparency false
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace
private local instance : Fact (Module.finrank ℝ (EuclideanSpace ℝ (Fin 3)) = 2 + 1) := ⟨by simp⟩

/-- The diameter factor is proved using an actual great-circle connector,
including antipodal endpoints. No distance or oscillation bound is assumed. -/
theorem roundSphere_oscillation_of_gradient_bound
    (f : SpatialNeckSphere → ℝ) (hf : ContMDiff (𝓡 2) 𝓘(ℝ, ℝ) ∞ f)
    {A : ℝ} (hA : 0 ≤ A)
    (hgrad : ∀ x, Real.sqrt (normGradSqFun
      (roundMetric (E := EuclideanSpace ℝ (Fin 3)) (n := 2)) f x) ≤ A)
    (p q : SpatialNeckSphere) : |f q - f p| ≤ Real.pi * A := by
  let g := roundMetric (E := EuclideanSpace ℝ (Fin 3)) (n := 2)
  obtain ⟨L, c, hL, hc, hc0, hc1, hspeed⟩ := sphere2_exists_short_constant_speed_curve p q
  have hd (t : ℝ) : HasDerivAt (fun s => f (c s))
      (NormedSpace.fromTangentSpace (f (c t))
        (mfderiv (𝓡 2) 𝓘(ℝ, ℝ) f (c t)
          (mfderiv 𝓘(ℝ, ℝ) (𝓡 2) c t
            (DifferentialGeometry.Analysis.Calculus.realTangentOne t)))) t :=
    DifferentialGeometry.Analysis.Calculus.hasDerivAt_comp_mfderiv_along
      (𝓡 2) f c t (hf.mdifferentiable (by decide) (c t))
        (hc.mdifferentiable (by decide) t)
  have hb (t : ℝ) :
      ‖NormedSpace.fromTangentSpace (f (c t))
        (mfderiv (𝓡 2) 𝓘(ℝ, ℝ) f (c t)
          (mfderiv 𝓘(ℝ, ℝ) (𝓡 2) c t
            (DifferentialGeometry.Analysis.Calculus.realTangentOne t)))‖ ≤ A * L := by
    let v := mfderiv 𝓘(ℝ, ℝ) (𝓡 2) c t (1 : ℝ)
    have hv : Real.sqrt (g.inner (c t) v v) = L := by
      rw [hspeed, Real.sqrt_sq hL.1]
    have hg := abs_inner_le_sqrt_mul_sqrt g (c t) (gradFun g f (c t)) v
    have he : mfderiv (𝓡 2) 𝓘(ℝ, ℝ) f (c t) v =
        g.inner (c t) (gradFun g f (c t)) v := (inner_gradFun g f (c t) v).symm
    change |(show ℝ from mfderiv (𝓡 2) 𝓘(ℝ, ℝ) f (c t) v)| ≤ A * L
    rw [he]
    exact hg.trans (by rw [hv]; exact mul_le_mul_of_nonneg_right (hgrad (c t)) hL.1)
  have hh := norm_image_sub_le_of_norm_deriv_le_segment_01'
    (fun t _ => (hd t).hasDerivWithinAt) (fun t _ => hb t)
  rw [hc0, hc1, Real.norm_eq_abs] at hh
  exact hh.trans (by nlinarith [hL.2])

/-- A sufficient axial oscillation estimate on the actual unit round sphere.
The constant may depend on the initial scalar bound, but not on time. -/
theorem roundSphere_shrinking_heat_oscillation
    (u : ℝ → SpatialNeckSphere → ℝ) (hu : SmoothScalarFamily (I := 𝓡 2) u)
    {T B : ℝ} (hT : T < 1) (hB : 0 ≤ B)
    (hpde : ∀ s ∈ Icc 0 T, 0 < s → ∀ y, HasDerivAt (fun t => u t y)
      (ΔG (roundMetric (E := EuclideanSpace ℝ (Fin 3)) (n := 2))
        ⟨u s, scalarFamily_slice hu s⟩ y / (2 * (1-s))) s)
    (hinit : ∀ y, (u 0 y)^2 ≤ B) :
    ∀ t ∈ Icc (1/2 : ℝ) T, ∀ p q,
      |u t q - u t p| ≤ 2 * Real.pi * Real.sqrt B * Real.sqrt (1-t) := by
  let g := roundMetric (E := EuclideanSpace ℝ (Fin 3)) (n := 2)
  have hRic : ∀ x v, g.inner x v v ≤ ricciTensor g x v v := by
    intro x v
    dsimp only [g]
    rw [ricciTensor_roundSphere]
    norm_num only [Nat.cast_ofNat, show (2 : ℝ)-1=1 by norm_num, one_mul]
    exact le_rfl
  intro t ht p q
  have hgrad := shrinking_heat_late_gradient_norm_bound g u hu hT hB hRic hpde hinit t ht
  have hh := roundSphere_oscillation_of_gradient_bound (u t) (scalarFamily_slice hu t)
    (by positivity : 0 ≤ 2 * Real.sqrt B * Real.sqrt (1-t)) hgrad p q
  nlinarith

/-- A single spatially constant axial representative works simultaneously
at all sphere points; the representative is allowed to depend on time. -/
theorem roundSphere_shrinking_heat_mod_constants
    (u : ℝ → SpatialNeckSphere → ℝ) (hu : SmoothScalarFamily (I := 𝓡 2) u)
    {T B : ℝ} (hT : T < 1) (hB : 0 ≤ B)
    (hpde : ∀ s ∈ Icc 0 T, 0 < s → ∀ y, HasDerivAt (fun t => u t y)
      (ΔG (roundMetric (E := EuclideanSpace ℝ (Fin 3)) (n := 2))
        ⟨u s, scalarFamily_slice hu s⟩ y / (2 * (1-s))) s)
    (hinit : ∀ y, (u 0 y)^2 ≤ B) (p : SpatialNeckSphere) :
    ∀ t ∈ Icc (1/2 : ℝ) T, ∃ c : ℝ, ∀ q,
      |u t q - c| ≤ 2 * Real.pi * Real.sqrt B * Real.sqrt (1-t) := by
  intro t ht
  exact ⟨u t p, roundSphere_shrinking_heat_oscillation u hu hT hB hpde hinit t ht p⟩

end BryantVerification.CylinderHeat
