import BryantSymmetry.FullCylinderVectorEstimate
import BryantSymmetry.LevelVectorDeviation

noncomputable section
open Bundle Manifold Set Filter
open scoped Manifold ContDiff Topology
namespace BryantVerification.CylinderVector
open DifferentialGeometry DifferentialGeometry.Geometry
open DifferentialGeometry.PDE.RicciFlow.Perelman.KappaSolutions
open BryantVerification.Angular

set_option backward.isDefEq.respectTransparency false

/-- The strict exponent gap 1/2-15/32=1/32 absorbs every fixed cylinder
constant at one sufficiently small scale. -/
theorem exists_vector_contraction_scale (M : ℝ) :
    ∃ tau : ℝ, tau ∈ Ioo (0:ℝ) (1/2) ∧
      M*Real.sqrt tau < (1/4:ℝ)*tau^(15/32:ℝ) := by
  have hdec : Tendsto (fun s : ℝ => M*s^(-(1/32:ℝ))) atTop (𝓝 0) := by
    simpa using (tendsto_rpow_neg_atTop (by norm_num : 0<(1/32:ℝ))).const_mul M
  obtain ⟨R,hR,hsmall⟩ := ((eventually_gt_atTop (2:ℝ)).and
    (hdec.eventually (Iio_mem_nhds (by norm_num : (0:ℝ)<1/4)))).exists
  have hR0 : 0<R := by linarith
  let tau : ℝ := R⁻¹
  have ht : 0<tau := inv_pos.mpr hR0
  have ht1 : tau<(1/2:ℝ) := by
    dsimp only [tau]
    exact (inv_lt_comm₀ hR0 (by norm_num : (0:ℝ)<1/2)).mpr (by norm_num; exact hR)
  have hgap : tau^(1/32:ℝ)=R^(-(1/32:ℝ)) := by
    dsimp only [tau]
    rw [Real.inv_rpow hR0.le,Real.rpow_neg hR0.le]
  have hs : Real.sqrt tau=tau^(15/32:ℝ)*tau^(1/32:ℝ) := by
    rw [← Real.rpow_add ht,Real.sqrt_eq_rpow]
    norm_num
  refine ⟨tau,⟨ht,ht1⟩,?_⟩
  rw [hs,hgap]
  have hh := mul_lt_mul_of_pos_right hsmall (Real.rpow_pos_of_pos ht (15/32:ℝ))
  nlinarith

/-- A strict contraction on the exact cylinder. Extraction of an actual
soliton limit and matching this late time to its potential level are separate
obligations; neither is encoded as a certificate in this result. -/
theorem full_cylinder_vector_contraction (B : ℝ) (hB : 0≤B) :
    ∃ tau : ℝ, ∃ htau : tau ∈ Ioo (0:ℝ) (1/2),
      ∀ (W : ℝ → SphereVector) (u : ℝ → C^∞⟮𝓡 2,SpatialNeckSphere;ℝ⟯),
      SphereFamilySmoothOn W (Ioo 0 1) →
      ContMDiffOn (𝓘(ℝ).prod (𝓡 2)) 𝓘(ℝ) ∞
        (fun p : ℝ × SpatialNeckSphere => u p.1 p.2) (Ioo 0 1 ×ˢ univ) →
      ShrinkingVectorPDE W u →
      (∀ s (hs : s ∈ Ioc (0:ℝ) (1/2)), ∀ x : SpatialNeckCylinder,
        (shrinkingCylinderMetric s (by linarith [hs.2])).inner x
          (splitField (W s) (u s) x) (splitField (W s) (u s) x)≤B) →
      ∃ c : ℝ, ∀ x : SpatialNeckCylinder,
        Real.sqrt ((shrinkingCylinderMetric (1-tau) (by linarith [htau.1])).inner x
          (splitField (W (1-tau)) (u (1-tau)) x-c • axisSection x)
          (splitField (W (1-tau)) (u (1-tau)) x-c • axisSection x))≤
          (1/4:ℝ)*tau^(15/32:ℝ) := by
  obtain ⟨L,hL,hest⟩ := full_cylinder_vector_estimate
  obtain ⟨tau,htau,hsmall⟩ := exists_vector_contraction_scale (L*Real.sqrt B)
  refine ⟨tau,htau,?_⟩
  intro W u hW hu hpde hearly
  obtain ⟨c,hc⟩ := hest W u hW hu hpde hB hearly (1-tau) ⟨by linarith [htau.2],by linarith [htau.1]⟩
  refine ⟨c,fun x => (hc x).trans ?_⟩
  simpa only [sub_sub_cancel] using hsmall.le

end BryantVerification.CylinderVector
