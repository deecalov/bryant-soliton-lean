import BryantSymmetry.SphereVectorFamily
import DifferentialGeometry.Analysis.Spectral.Intrinsic.Garding.Pairing.FaithfulH1Embedding

noncomputable section
open Bundle Manifold Set Filter MeasureTheory
open scoped Manifold ContDiff Topology RealInnerProductSpace InnerProductSpace
namespace BryantVerification.Angular
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Tensor0SBundle
open DifferentialGeometry.Geometry.Connection DifferentialGeometry.Geometry.Operator
open DifferentialGeometry.Geometry.Curvature DifferentialGeometry.Analysis.Elliptic
open DifferentialGeometry.Integral.L2 DifferentialGeometry.Analysis.Spectral
open DifferentialGeometry.Analysis.Parabolic.TensorHeatEquation
open DifferentialGeometry.Analysis.Parabolic.TensorSpectral (eigenvectorSmooth eigenvectorSmooth_toL2 tensorResolventHilbertEigenbasisSigma_apply)
open DifferentialGeometry.Integral.DivergenceTheorem
open DifferentialGeometry.PDE.RicciFlow.Perelman.KappaSolutions
open BryantVerification.CylinderVector

set_option maxHeartbeats 2000000
set_option backward.isDefEq.respectTransparency false
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace
private local instance : Fact (Module.finrank ℝ (EuclideanSpace ℝ (Fin 3)) = 2+1) := ⟨by simp⟩
private local instance : MeasurableSpace SpatialNeckSphere := borel SpatialNeckSphere
private local instance : BorelSpace SpatialNeckSphere := ⟨rfl⟩
private local instance : ∀ y : SpatialNeckSphere, NormedAddCommGroup (TangentSpace (𝓡 2) y) :=
  fun _ => inferInstanceAs (NormedAddCommGroup (EuclideanSpace ℝ (Fin 2)))
private local instance : ∀ y : SpatialNeckSphere, NormedSpace ℝ (TangentSpace (𝓡 2) y) :=
  fun _ => inferInstanceAs (NormedSpace ℝ (EuclideanSpace ℝ (Fin 2)))

def vectorCoeff (g : SmoothRiemannianMetric (𝓡 2) SpatialNeckSphere)
    (W : SphereVector) (i : TensorEigenIdx g 0 1) : ℝ :=
  tensorL2Coeff (tensorResolventL2_isCompactOperator g 0 1) (vectorFlatCc g W) i

theorem smoothTensorCoeff_integral
    (g : SmoothRiemannianMetric (𝓡 2) SpatialNeckSphere)
    (S : SmoothCcTensor g 0 1) (i : TensorEigenIdx g 0 1) :
    tensorL2Coeff (tensorResolventL2_isCompactOperator g 0 1) (S : TensorL2 0 1 g) i =
      ∫ x, g.inner x (tensorSharp g S x) (tensorSharp g (eigenvectorSmooth g 0 1 i) x)
        ∂(DifferentialGeometry.Integral.Measure.riemannianVolumeMeasure (I := 𝓡 2) (M := SpatialNeckSphere) g) := by
  rw [tensorL2Coeff_eq_inner,tensorResolventHilbertEigenbasisSigma_apply,← eigenvectorSmooth_toL2,
    tensor_l2_sharp_pair]
  apply integral_congr_ae
  exact Filter.Eventually.of_forall (fun x => g.symm x _ _)

theorem vectorCoeff_integral
    (g : SmoothRiemannianMetric (𝓡 2) SpatialNeckSphere)
    (W : SphereVector) (i : TensorEigenIdx g 0 1) :
    vectorCoeff g W i =
      ∫ x, g.inner x (W x) (tensorSharp g (eigenvectorSmooth g 0 1 i) x)
        ∂(DifferentialGeometry.Integral.Measure.riemannianVolumeMeasure (I := 𝓡 2) (M := SpatialNeckSphere) g) := by
  rw [vectorCoeff,smoothTensorCoeff_integral,tensorSharp_flat]

theorem vector_roughLap_coefficient
    (g : SmoothRiemannianMetric (𝓡 2) SpatialNeckSphere)
    (W : SphereVector) (i : TensorEigenIdx g 0 1) :
    (∫ x, g.inner x (rawBundleConnLap g (LeviCivita g) W x)
      (tensorSharp g (eigenvectorSmooth g 0 1 i) x)
        ∂(DifferentialGeometry.Integral.Measure.riemannianVolumeMeasure (I := 𝓡 2) (M := SpatialNeckSphere) g)) =
      -TensorEigenIdx.lambda i*vectorCoeff g W i := by
  have hh := rawLap_coeff g 1 (tensorResolventL2_isCompactOperator g 0 1) (vectorFlatCc g W) i
  simp only [SmoothCcTensor.toL2_apply] at hh
  rw [smoothTensorCoeff_integral] at hh
  simp_rw [tensorSharp_laplacian,tensorSharp_flat] at hh
  exact hh

/-- The coefficient ODE is derived from the true smooth vector PDE and
differentiation of the actual Riemannian integral. -/
theorem vectorCoeff_hasDerivAt
    (g : SmoothRiemannianMetric (𝓡 2) SpatialNeckSphere)
    (W : ℝ → SphereVector) (hW : SphereFamilySmooth W) (t : ℝ)
    (hpde : ∀ y : SpatialNeckSphere, HasDerivAt (fun s => W s y)
      (rawBundleConnLap g (LeviCivita g) (W t) y+W t y) t)
    (i : TensorEigenIdx g 0 1) :
    HasDerivAt (fun s => vectorCoeff g (W s) i)
      (-(TensorEigenIdx.lambda i-1)*vectorCoeff g (W t) i) t := by
  let μ := DifferentialGeometry.Integral.Measure.riemannianVolumeMeasure (I := 𝓡 2) (M := SpatialNeckSphere) g
  let Y := tensorSharp g (eigenvectorSmooth g 0 1 i)
  have hμ : IsFiniteMeasure μ :=
    DifferentialGeometry.Integral.Measure.riemannianVolumeMeasure_isFiniteMeasure_of_compactSpace g
  let := hμ
  have hd := hasDerivAt_integral_of_jointContMDiff μ
    (fun x s => g.inner x (W s x) (Y x)) (sphere_family_pairing_smooth g W hW Y) t
  have hderiv (x : SpatialNeckSphere) :
      deriv (fun s => g.inner x (W s x) (Y x)) t =
        g.inner x (rawBundleConnLap g (LeviCivita g) (W t) x+W t x) (Y x) := by
    let L : TangentSpace (𝓡 2) x →L[ℝ] ℝ := (g.inner x).flip (Y x)
    exact (L.hasFDerivAt.comp_hasDerivAt t (hpde x)).deriv
  let Z := tensorSharp g (rawTensorConnLapSmooth g 0 1 (vectorFlatCc g (W t)))
  have hZ (x : SpatialNeckSphere) : Z x=rawBundleConnLap g (LeviCivita g) (W t) x := by
    dsimp only [Z]
    rw [tensorSharp_laplacian,tensorSharp_flat]
  have hL : Integrable (fun x => g.inner x (rawBundleConnLap g (LeviCivita g) (W t) x) (Y x)) μ := by
    simpa only [hZ] using (Metric.contMDiff_metric_inner g Z Y).continuous.integrable_of_hasCompactSupport_riemannianVolumeMeasure g (HasCompactSupport.of_compactSpace _)
  have hR : Integrable (fun x => g.inner x (W t x) (Y x)) μ :=
    (Metric.contMDiff_metric_inner g (W t) Y).continuous.integrable_of_hasCompactSupport_riemannianVolumeMeasure g (HasCompactSupport.of_compactSpace _)
  have hval : (∫ x, deriv (fun s => g.inner x (W s x) (Y x)) t ∂μ) =
      -(TensorEigenIdx.lambda i-1)*vectorCoeff g (W t) i := by
    simp_rw [hderiv,map_add,add_apply]
    rw [integral_add hL hR]
    change (∫ x, g.inner x (rawBundleConnLap g (LeviCivita g) (W t) x) (Y x) ∂μ)+
      (∫ x, g.inner x (W t x) (Y x) ∂μ)=_
    rw [vector_roughLap_coefficient,← vectorCoeff_integral]
    ring
  rw [hval] at hd
  have hfun : (fun s => vectorCoeff g (W s) i)=(fun s => ∫ x, g.inner x (W s x) (Y x) ∂μ) :=
    funext (fun s => vectorCoeff_integral g (W s) i)
  rw [← hfun] at hd
  exact hd

end BryantVerification.Angular
