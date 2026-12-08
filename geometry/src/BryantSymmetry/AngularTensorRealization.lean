import BryantSymmetry.RoundAngularHeat
import DifferentialGeometry.Geometry.Connection.Laplacian.Musical
import DifferentialGeometry.Geometry.Metric.TensorInner.FiberNorm.SlotCurry.Parseval

noncomputable section
open Bundle Manifold Set
open scoped Manifold ContDiff BigOperators
namespace BryantVerification.Angular
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Tensor0SBundle
open DifferentialGeometry.Geometry.Connection DifferentialGeometry.Geometry.Operator
open DifferentialGeometry.Geometry.Curvature DifferentialGeometry.Analysis.Elliptic
open DifferentialGeometry.Geometry.Connection.Realization
open DifferentialGeometry.PDE.DeTurck DifferentialGeometry.PDE.RicciFlow
open BryantVerification.Killing
open DifferentialGeometry.Integral.L2 DifferentialGeometry.Tensor0SNabla
open DifferentialGeometry.PDE.RicciFlow.Perelman.KappaSolutions

set_option maxHeartbeats 2000000
set_option backward.isDefEq.respectTransparency false
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace
private local instance : Fact (Module.finrank ℝ (EuclideanSpace ℝ (Fin 3)) = 2+1) := ⟨by simp⟩

/-- A true smooth covector field, realized in the native mixed-tensor L2 space. -/
def covectorToCcTensor (g : SmoothRiemannianMetric (𝓡 2) SpatialNeckSphere)
    (A : Tensor0SField (I := 𝓡 2) (M := SpatialNeckSphere) (n := ∞) 1) : SmoothCcTensor g 0 1 where
  toSection := ⟨fun x => tensor0SToTensorRS x (A x), by
    apply contMDiff_clm_section_of_pointwise (I := 𝓡 2) (M := SpatialNeckSphere)
      (F₁ := Tensor0SModel 0 ℝ (EuclideanSpace ℝ (Fin 2)))
      (V₁ := fun x : SpatialNeckSphere => Tensor0SSpace 0 (𝓡 2) x)
      (F₂ := Tensor0SModel 1 ℝ (EuclideanSpace ℝ (Fin 2)))
      (V₂ := fun x : SpatialNeckSphere => Tensor0SSpace 1 (𝓡 2) x)
    intro Y
    have hs : ContMDiff (𝓡 2) 𝓘(ℝ,ℝ) ∞
        (fun x : SpatialNeckSphere => tensor00Scalar x (Y x)) :=
      (contMDiff_scalarFn_iff_section (𝓡 2) SpatialNeckSphere (fun x => Y x)).mpr Y.contMDiff
    have hh := hs.smul_section A.contMDiff
    apply hh.congr
    intro x
    congr 1⟩
  hasCompactSupport := HasCompactSupport.of_compactSpace _

theorem covectorToCcTensor_unit (g : SmoothRiemannianMetric (𝓡 2) SpatialNeckSphere)
    (A : Tensor0SField (I := 𝓡 2) (M := SpatialNeckSphere) (n := ∞) 1) :
    unitCovectorField g 1 (covectorToCcTensor g A)=A := by
  apply DFunLike.ext
  intro x
  change (tensor0SToTensorRS x (A x)) (unitZeroSec (I := 𝓡 2) (M := SpatialNeckSphere) x)=A x
  rw [tensor0SAsRS_apply]
  have he : tensor00Scalar (I := 𝓡 2) (M := SpatialNeckSphere) x
      (unitZeroSec (I := 𝓡 2) (M := SpatialNeckSphere) x)=(1:ℝ) := by
    rfl
  rw [he,one_smul]

def vectorFlatCc (g : SmoothRiemannianMetric (𝓡 2) SpatialNeckSphere)
    (W : SmoothTangent (I := 𝓡 2) (M := SpatialNeckSphere)) : SmoothCcTensor g 0 1 :=
  covectorToCcTensor g (metricFlatTensor g W)

theorem vectorFlatCc_unit (g : SmoothRiemannianMetric (𝓡 2) SpatialNeckSphere)
    (W : SmoothTangent (I := 𝓡 2) (M := SpatialNeckSphere)) :
    unitCovectorField g 1 (vectorFlatCc g W)=metricFlatTensor g W :=
  covectorToCcTensor_unit g _

def tensorSharp (g : SmoothRiemannianMetric (𝓡 2) SpatialNeckSphere)
    (S : SmoothCcTensor g 0 1) : SmoothTangent (I := 𝓡 2) (M := SpatialNeckSphere) :=
  sharpCovector g (unitCovectorField g 1 S)

theorem tensorSharp_inverse (g : SmoothRiemannianMetric (𝓡 2) SpatialNeckSphere)
    (S : SmoothCcTensor g 0 1) (x : SpatialNeckSphere) :
    tensorSharp g S x=inverseMetricSharpFib g x (unitCovectorField g 1 S x) := by
  apply SmoothRiemannianMetric.eq_of_inner_eq g
  intro w
  change g.inner x (cotangentSharp g x (unitCovectorField g 1 S x)) w = _
  rw [cotangentSharp_inner,inverseMetricSharpFib_inner,cotangentToDualLinear_apply]

theorem tensorSharp_flat (g : SmoothRiemannianMetric (𝓡 2) SpatialNeckSphere)
    (W : SmoothTangent (I := 𝓡 2) (M := SpatialNeckSphere)) :
    tensorSharp g (vectorFlatCc g W)=W := by
  apply DFunLike.ext
  intro x
  rw [tensorSharp_inverse,vectorFlatCc_unit]
  apply SmoothRiemannianMetric.eq_of_inner_eq g
  intro w
  rw [inverseMetricSharpFib_inner,cotangentToDualLinear_apply,cotangentToDual_apply,
    metricFlatTensor_apply]

theorem tensorSharp_laplacian (g : SmoothRiemannianMetric (𝓡 2) SpatialNeckSphere)
    (S : SmoothCcTensor g 0 1) (x : SpatialNeckSphere) :
    tensorSharp g (rawTensorConnLapSmooth g 0 1 S) x =
      rawBundleConnLap g (LeviCivita g) (tensorSharp g S) x := by
  have hh := sharp_connLap g S x
  change rawBundleConnLap g (LeviCivita g)
      (fun y => inverseMetricSharpFib g y (unitCovectorField g 1 S y)) x =
    inverseMetricSharpFib g x (unitCovectorField g 1 (rawTensorConnLapSmooth g 0 1 S) x) at hh
  have he : (fun y => inverseMetricSharpFib g y (unitCovectorField g 1 S y)) = tensorSharp g S :=
    funext (fun y => (tensorSharp_inverse g S y).symm)
  rw [he,← tensorSharp_inverse] at hh
  exact hh.symm

theorem tensor_pointwise_sharp_pair (g : SmoothRiemannianMetric (𝓡 2) SpatialNeckSphere)
    (S T : SmoothCcTensor g 0 1) (x : SpatialNeckSphere) :
    tensorInnerPointwise g 0 1 x (S.toFun x) (T.toFun x) =
      g.inner x (tensorSharp g S x) (tensorSharp g T x) := by
  unfold SmoothCcTensor.toFun
  rw [innerPt_eq_inner0S g 1 x (S.toSection x) (T.toSection x)]
  change inner0S g x 1 (unitCovectorField g 1 S x) (unitCovectorField g 1 T x) = _
  rw [inner0S_one_eq_cotangent,cotangentInner_eq_sharp]
  rfl

private local instance : MeasurableSpace SpatialNeckSphere := borel SpatialNeckSphere
private local instance : BorelSpace SpatialNeckSphere := ⟨rfl⟩

theorem tensor_l2_sharp_pair (g : SmoothRiemannianMetric (𝓡 2) SpatialNeckSphere)
    (S T : SmoothCcTensor g 0 1) :
    inner ℝ (S : TensorL2 0 1 g) (T : TensorL2 0 1 g) =
      ∫ x, g.inner x (tensorSharp g S x) (tensorSharp g T x)
        ∂(DifferentialGeometry.Integral.Measure.riemannianVolumeMeasure (I := 𝓡 2) (M := SpatialNeckSphere) g) := by
  rw [UniformSpace.Completion.inner_coe]
  change tensorL2Inner g 0 1 S.toFun T.toFun = _
  unfold tensorL2Inner
  apply MeasureTheory.integral_congr_ae
  exact Filter.Eventually.of_forall (tensor_pointwise_sharp_pair g S T)

end BryantVerification.Angular
