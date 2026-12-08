import BryantSymmetry.RoundSphereOscillation
import DifferentialGeometry.Geometry.Metric.RestrictedCylinderAxis

noncomputable section
open Bundle Manifold Set
open scoped Manifold ContDiff Topology
namespace BryantVerification.LevelTransfer
open DifferentialGeometry DifferentialGeometry.Geometry
open DifferentialGeometry.Geometry.Operator DifferentialGeometry.Geometry.Curvature
open DifferentialGeometry.Geometry.Connection DifferentialGeometry.Geometry.Metric
open DifferentialGeometry.PDE.RicciFlow.Perelman.KappaSolutions
open BryantVerification.CylinderHeat

set_option maxHeartbeats 1400000
set_option backward.isDefEq.respectTransparency false
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace
private local instance : Fact (Module.finrank ℝ (EuclideanSpace ℝ (Fin 3)) = 2+1) := ⟨by simp⟩

theorem sphere_oscillation_of_differential_bound
    (f : SpatialNeckSphere → ℝ) (hf : ContMDiff (𝓡 2) 𝓘(ℝ,ℝ) ∞ f)
    {A : ℝ} (hA : 0 ≤ A)
    (hd : ∀ x v, |mvfderiv (𝓡 2) f x v| ≤ A * Real.sqrt
      ((roundMetric (E := EuclideanSpace ℝ (Fin 3)) (n := 2)).inner x v v))
    (p q : SpatialNeckSphere) : |f q-f p| ≤ Real.pi*A := by
  apply roundSphere_oscillation_of_gradient_bound f hf hA
  intro x
  let g := roundMetric (E := EuclideanSpace ℝ (Fin 3)) (n := 2)
  have hh := hd x (gradFun g f x)
  change |(show ℝ from mfderiv (𝓡 2) 𝓘(ℝ,ℝ) f x (gradFun g f x))| ≤ _ at hh
  rw [← inner_gradFun g f x] at hh
  have hn := metric_inner_self_nonneg g x (gradFun g f x)
  rw [abs_of_nonneg hn] at hh
  change Real.sqrt (g.inner x (gradFun g f x) (gradFun g f x)) ≤ A
  nlinarith [Real.sq_sqrt hn,Real.sqrt_nonneg (g.inner x (gradFun g f x) (gradFun g f x))]

/-- A true differential bound on the cylinder controls the potential on a
whole spherical slab, with one common reference point. -/
theorem cylinder_potential_height_control
    (ψ : SpatialNeckCylinder → ℝ)
    (hψ : ContMDiff SpatialNeckCylinderModel 𝓘(ℝ,ℝ) ∞ ψ)
    {H A σ : ℝ} (hH : 0 ≤ H) (hA : 0 ≤ A)
    (hd : ∀ x : SpatialNeckCylinder, |x.2| ≤ H →
      ∀ v : TangentSpace SpatialNeckCylinderModel x,
      |mvfderiv SpatialNeckCylinderModel ψ x v - σ*v.2| ≤
        A * Real.sqrt (unitCylinderMetric.inner x v v))
    (p y : SpatialNeckSphere) {z : ℝ} (hz : |z| ≤ H) :
    |ψ (y,z)-ψ (p,0)-σ*z| ≤ A*(Real.pi+|z|) := by
  let f : SpatialNeckSphere → ℝ := fun y => ψ (y,0)
  have hf : ContMDiff (𝓡 2) 𝓘(ℝ,ℝ) ∞ f :=
    hψ.comp (contMDiff_id.prodMk contMDiff_const)
  have hdf (x : SpatialNeckSphere) (v : TangentSpace (𝓡 2) x) :
      |mvfderiv (𝓡 2) f x v| ≤ A * Real.sqrt
        ((roundMetric (E := EuclideanSpace ℝ (Fin 3)) (n := 2)).inner x v v) := by
    have hh := hd (x,0) (by simpa using hH) (v,0)
    have hlift : ContMDiff (𝓡 2) SpatialNeckCylinderModel ∞
        (fun y : SpatialNeckSphere => (y,(0:ℝ))) := contMDiff_id.prodMk contMDiff_const
    have hc := mvfderiv_comp_apply (I := SpatialNeckCylinderModel) (I' := 𝓡 2)
      (f := fun y : SpatialNeckSphere => ((y,(0:ℝ)) : SpatialNeckCylinder)) (g := ψ) x
      (hψ.mdifferentiableAt (by decide))
      (hlift.mdifferentiable (by decide) x) v
    have hm : mfderiv (𝓡 2) SpatialNeckCylinderModel
        (fun y : SpatialNeckSphere => ((y,(0:ℝ)) : SpatialNeckCylinder)) x v = (v,0) := by
      have hI : MDifferentiableAt (𝓡 2) (𝓡 2) (id : SpatialNeckSphere → SpatialNeckSphere) x := mdifferentiableAt_id
      have hC : MDifferentiableAt (𝓡 2) 𝓘(ℝ,ℝ) (fun _ : SpatialNeckSphere => (0:ℝ)) x := mdifferentiableAt_const
      have hp := congrArg (fun D : TangentSpace (𝓡 2) x →L[ℝ]
        (EuclideanSpace ℝ (Fin 2) × ℝ) => D v) (mfderiv_prodMk hI hC)
      rw [mfderiv_id,mfderiv_const] at hp
      change mfderiv (𝓡 2) SpatialNeckCylinderModel
        (fun y : SpatialNeckSphere => ((y,(0:ℝ)) : SpatialNeckCylinder)) x v = (v,0) at hp
      exact hp
    rw [hm] at hc
    change mvfderiv (𝓡 2) f x v = mvfderiv SpatialNeckCylinderModel ψ (x,0) (v,0) at hc
    rw [hc]
    simpa only [unitCylinderMetric_inner,mul_zero,sub_zero,add_zero] using hh
  have hs := sphere_oscillation_of_differential_bound f hf hA hdf p y
  let γ : ℝ → SpatialNeckCylinder := fun t => (y,t*z)
  have hγ : ContMDiff 𝓘(ℝ,ℝ) SpatialNeckCylinderModel ∞ γ :=
    contMDiff_const.prodMk (contMDiff_id.mul contMDiff_const)
  have hm (t : ℝ) : mfderiv 𝓘(ℝ,ℝ) SpatialNeckCylinderModel γ t (1:ℝ) = (0,z) := by
    have hlin : ContMDiff 𝓘(ℝ,ℝ) 𝓘(ℝ,ℝ) ∞ (fun s : ℝ => s*z) :=
      contMDiff_id.mul contMDiff_const
    have hconst : MDifferentiableAt 𝓘(ℝ,ℝ) (𝓡 2) (fun _ : ℝ => y) t := mdifferentiableAt_const
    have hp := congrArg (fun D : ℝ →L[ℝ] (EuclideanSpace ℝ (Fin 2) × ℝ) => D 1)
      (mfderiv_prodMk hconst (hlin.mdifferentiable (by decide) t))
    have hdlin : mfderiv 𝓘(ℝ,ℝ) 𝓘(ℝ,ℝ) (fun s : ℝ => s*z) t 1 = z := by
      have hd : HasDerivAt (fun s : ℝ => s*z) z t := by
        convert (hasDerivAt_id t).mul_const z using 1 <;> first | rfl | norm_num
      rw [mfderiv_eq_fderiv]
      change (fderiv ℝ (fun s : ℝ => s*z) t) (1:ℝ) = z
      rw [hd.hasFDerivAt.fderiv]
      simp
    change mfderiv 𝓘(ℝ,ℝ) SpatialNeckCylinderModel γ t (1:ℝ) =
      (mfderiv 𝓘(ℝ,ℝ) (𝓡 2) (fun _ : ℝ => y) t 1,
        mfderiv 𝓘(ℝ,ℝ) 𝓘(ℝ,ℝ) (fun s : ℝ => s*z) t 1) at hp
    simpa only [hdlin,mfderiv_const,zero_apply] using hp
  have hder (t : ℝ) : HasDerivAt (fun s => ψ (γ s)-σ*(s*z))
      (mvfderiv SpatialNeckCylinderModel ψ (γ t) (0,z)-σ*z) t := by
    have hh := DifferentialGeometry.Analysis.Calculus.hasDerivAt_comp_mfderiv_along
      SpatialNeckCylinderModel ψ γ t (hψ.mdifferentiable (by decide) (γ t))
      (hγ.mdifferentiable (by decide) t)
    change HasDerivAt (fun s => ψ (γ s))
      (show ℝ from mfderiv SpatialNeckCylinderModel 𝓘(ℝ,ℝ) ψ (γ t)
        (mfderiv 𝓘(ℝ,ℝ) SpatialNeckCylinderModel γ t (1:ℝ))) t at hh
    rw [hm] at hh
    convert hh.sub (((hasDerivAt_id t).mul_const z).const_mul σ) using 1 <;>
      first | rfl | norm_num
    change (show ℝ from mfderiv SpatialNeckCylinderModel 𝓘(ℝ,ℝ) ψ (γ t) (0,z)) = _
    rfl
  have hb (t : ℝ) (ht : t ∈ Icc (0:ℝ) 1) :
      ‖mvfderiv SpatialNeckCylinderModel ψ (γ t) (0,z)-σ*z‖ ≤ A*|z| := by
    have hh := hd (γ t) (by
      change |t*z| ≤ H
      rw [abs_mul,abs_of_nonneg ht.1]
      exact (mul_le_of_le_one_left (abs_nonneg z) ht.2).trans hz) (0,z)
    have he : unitCylinderMetric.inner (γ t) (0,z) (0,z) = z^2 := by
      change unitCylinderMetric.inner (y,t*z) (0,z) (0,z) = _
      rw [unitCylinderMetric_inner]
      simp [pow_two]
    simpa only [he,Real.sqrt_sq_eq_abs,Real.norm_eq_abs] using hh
  have hv := norm_image_sub_le_of_norm_deriv_le_segment_01'
    (fun t _ => (hder t).hasDerivWithinAt) (fun t ht => hb t ⟨ht.1,ht.2.le⟩)
  change ‖(ψ (y,1*z)-σ*(1*z))-(ψ (y,0*z)-σ*(0*z))‖ ≤ A*|z| at hv
  simp only [one_mul,zero_mul,mul_zero,sub_zero,Real.norm_eq_abs] at hv
  have heq : ψ (y,z)-ψ (p,0)-σ*z =
      (ψ (y,z)-σ*z-ψ (y,0))+(f y-f p) := by dsimp [f]; ring
  rw [heq]
  exact (abs_add_le _ _).trans ((add_le_add hv hs).trans_eq (by ring))

end BryantVerification.LevelTransfer
