import BryantSymmetry.AngularVectorCoefficients
import BryantSymmetry.AngularPointwiseSmoothing

noncomputable section
open Bundle Manifold Set Filter MeasureTheory
open scoped Manifold ContDiff Topology RealInnerProductSpace InnerProductSpace
namespace BryantVerification.Angular
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Tensor0SBundle
open DifferentialGeometry.Geometry.Connection DifferentialGeometry.Analysis.Elliptic
open DifferentialGeometry.Integral.L2 DifferentialGeometry.Analysis.Spectral
open DifferentialGeometry.Analysis.Parabolic.TensorHeatEquation
open DifferentialGeometry.Analysis.Parabolic.TensorSpectral (tensorResolventHilbertEigenbasisSigma)
open DifferentialGeometry.PDE.RicciFlow.Perelman.KappaSolutions
open BryantVerification.CylinderVector

set_option maxHeartbeats 2000000
set_option backward.isDefEq.respectTransparency false
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace
private local instance : Fact (Module.finrank ℝ (EuclideanSpace ℝ (Fin 3)) = 2+1) := ⟨by simp⟩
private local instance : ∀ y : SpatialNeckSphere, NormedAddCommGroup (TangentSpace (𝓡 2) y) :=
  fun _ => inferInstanceAs (NormedAddCommGroup (EuclideanSpace ℝ (Fin 2)))
private local instance : ∀ y : SpatialNeckSphere, NormedSpace ℝ (TangentSpace (𝓡 2) y) :=
  fun _ => inferInstanceAs (NormedSpace ℝ (EuclideanSpace ℝ (Fin 2)))

/-- Integrating factors do not divide by the eigenvalue; the zero mode is retained. -/
theorem coefficient_evolution {a b k : ℝ} {f : ℝ → ℝ}
    (hd : ∀ s ∈ Icc a b, HasDerivAt f (-k*f s) s)
    {t : ℝ} (ht : t ∈ Icc a b) :
    f t = Real.exp (-k*(t-a))*f a := by
  let H : ℝ → ℝ := fun s => Real.exp (k*(s-a))*f s
  have hH (s : ℝ) (hs : s ∈ Icc a b) : HasDerivAt H 0 s := by
    have hh := ((((hasDerivAt_id s).sub_const a).const_mul k).exp).mul (hd s hs)
    have hz : Real.exp (k*(id s-a))*(k*1)*f s+Real.exp (k*(id s-a))*(-k*f s)=0 := by ring
    rw [hz] at hh
    exact hh
  have hc : ContinuousOn H (Icc a b) := fun s hs => (hH s hs).continuousAt.continuousWithinAt
  have he := constant_of_has_deriv_right_zero hc
    (fun s hs => (hH s ⟨hs.1,hs.2.le⟩).hasDerivWithinAt) t ht
  change Real.exp (k*(t-a))*f t=Real.exp (k*(a-a))*f a at he
  simp only [sub_self,mul_zero,Real.exp_zero,one_mul] at he
  calc
    f t = Real.exp (-k*(t-a))*(Real.exp (k*(t-a))*f t) := by
      rw [← mul_assoc,← Real.exp_add]
      simp
    _ = _ := by rw [he]

/-- The actual classical vector PDE determines the native tensor heat semigroup.
No spectral evolution or heat representation is an input. -/
theorem vector_pde_semigroup
    (g : SmoothRiemannianMetric (𝓡 2) SpatialNeckSphere)
    (W : ℝ → SphereVector) (hW : SphereFamilySmooth W) {a b : ℝ}
    (hpde : ∀ s ∈ Icc a b, ∀ y : SpatialNeckSphere,
      HasDerivAt (fun r => W r y)
        (rawBundleConnLap g (LeviCivita g) (W s) y+W s y) s)
    {t : ℝ} (ht : t ∈ Icc a b) :
    (vectorFlatCc g (W t) : TensorL2 0 1 g) = Real.exp (t-a) •
      tensorHeatSemigroup g 0 1 (t-a) (vectorFlatCc g (W a)) := by
  apply (tensorResolventHilbertEigenbasisSigma (tensorResolventL2_isCompactOperator g 0 1)).repr.injective
  ext i
  simp only [HilbertBasis.repr_apply_apply]
  rw [real_inner_smul_right,tensorHeatSemigroup_inner_eigenbasis g 0 1 (sub_nonneg.mpr ht.1)]
  rw [← tensorL2Coeff_eq_inner,← tensorL2Coeff_eq_inner]
  change vectorCoeff g (W t) i = Real.exp (t-a)*(Real.exp (-TensorEigenIdx.lambda i*(t-a))*vectorCoeff g (W a) i)
  rw [← mul_assoc,← Real.exp_add]
  have he := coefficient_evolution (fun s hs => vectorCoeff_hasDerivAt g W hW s (hpde s hs) i) ht
  rw [show (t-a)+ -TensorEigenIdx.lambda i*(t-a)=-(TensorEigenIdx.lambda i-1)*(t-a) by ring]
  exact he

theorem vector_pde_zero_mode
    (g : SmoothRiemannianMetric (𝓡 2) SpatialNeckSphere)
    (W : ℝ → SphereVector) (hW : SphereFamilySmooth W) {a b : ℝ}
    (hpde : ∀ s ∈ Icc a b, ∀ y : SpatialNeckSphere,
      HasDerivAt (fun r => W r y)
        (rawBundleConnLap g (LeviCivita g) (W s) y+W s y) s)
    {t : ℝ} (ht : t ∈ Icc a b) (i : TensorEigenIdx g 0 1)
    (hi : TensorEigenIdx.lambda i=1) : vectorCoeff g (W t) i=vectorCoeff g (W a) i := by
  have he := coefficient_evolution (fun s hs => vectorCoeff_hasDerivAt g W hW s (hpde s hs) i) ht
  simpa only [hi,sub_self,neg_zero,zero_mul,Real.exp_zero,one_mul] using he

end BryantVerification.Angular
