import BryantSymmetry.CovectorKorn
import DifferentialGeometry.Analysis.Spectral.Intrinsic.Garding.Pairing.FaithfulH1Embedding
import DifferentialGeometry.Analysis.Spectral.Intrinsic.MetricRealization.Counting.Diagonal
import DifferentialGeometry.Geometry.Connection.ChartTensorNabla.Agreement.Tensor0SRSCovariantDerivativeAgreement
import DifferentialGeometry.Geometry.Connection.ChartTensorNabla.Agreement.Nabla0SFunAgreement

noncomputable section
open Bundle Manifold Set MeasureTheory
open scoped Manifold ContDiff BigOperators RealInnerProductSpace InnerProductSpace
namespace BryantVerification.Angular
open DifferentialGeometry DifferentialGeometry.Geometry
open DifferentialGeometry.Geometry.Connection DifferentialGeometry.Tensor0SBundle
open DifferentialGeometry.Tensor.RSTensor DifferentialGeometry.PDE.RicciFlow
open DifferentialGeometry.Integral.L2 DifferentialGeometry.Analysis.Spectral
open DifferentialGeometry.Integral.DivergenceTheorem
open DifferentialGeometry.Analysis.Parabolic.TensorSpectral
open DifferentialGeometry.Analysis.Parabolic.TensorHeatEquation

set_option maxHeartbeats 2000000
set_option backward.isDefEq.respectTransparency false
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace
variable {E H M : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
  [FiniteDimensional ℝ E] [NeZero (Module.finrank ℝ E)]
  [TopologicalSpace H] {I : ModelWithCorners ℝ E H}
  [TopologicalSpace M] [ChartedSpace H M] [IsManifold I ∞ M]
  [T2Space M] [I.Boundaryless] [CompactSpace M] [SigmaCompactSpace M]

def unitCovectorField (g : SmoothRiemannianMetric I M) (s : ℕ)
    (T : SmoothCcTensor g 0 s) : Tensor0SField (I := I) (M := M) (n := ∞) s :=
  ⟨fun x => (T.toSection x) (unitZeroSec (I := I) (M := M) x),
    T.toSection.contMDiff.clm_bundle_apply (unitZeroSec (I := I) (M := M)).contMDiff⟩

omit [NeZero (Module.finrank ℝ E)] [CompactSpace M] [SigmaCompactSpace M] in
theorem unitCovectorField_covGrad (g : SmoothRiemannianMetric I M) (s : ℕ)
    (T : SmoothCcTensor g 0 s) :
    unitCovectorField g (s+1) (covGrad g 0 s T) =
      metricNabla0S g (unitCovectorField g s T) := by
  apply DFunLike.ext
  intro x
  apply tensor0SSpace_ext (s+1)
  intro v
  obtain ⟨X,hX⟩ := ContMDiffSection.exists_eq_at (I := I) (n := (⊤ : ℕ∞))
    (F := E) (p := x) (v 0)
  change ((covGrad g 0 s T).toSection x (unitZeroSec (I := I) (M := M) x)) v = _
  have hh := covGrad_toSection_apply_natural g 0 s T x (unitZeroSec (I := I) (M := M) x) v
  change ((covGrad g 0 s T).toSection x (unitZeroSec (I := I) (M := M) x)) v = _ at hh
  rw [hh, tensorCovDerivAt_def]
  simp only [ContinuousLinearEquiv.symm_apply_apply]
  rw [tensorRSCovariantDerivative_zeroS_unit_eval]
  rw [metricNabla0S_apply]
  have hv : v = Fin.cons (X x) (Matrix.vecTail v) := by
    rw [hX]
    exact (Fin.cons_self_tail v).symm
  conv_rhs => rw [hv, totalNabla0SFun_apply_section]
  change _ = (nabla0SFun s (LeviCivita g) X (unitCovectorField g s T) x) (Matrix.vecTail v)
  rw [nabla0SFun_eq_tensor0SCovariantDerivative]
  rw [hX]
  rfl

private local instance : MeasurableSpace M := borel M
private local instance : BorelSpace M := ⟨rfl⟩

omit [NeZero (Module.finrank ℝ E)] [I.Boundaryless] [CompactSpace M] in
theorem tensor_l2_unit_norm (g : SmoothRiemannianMetric I M) (s : ℕ)
    (T : SmoothCcTensor g 0 s) :
    tensorL2Inner g 0 s T.toFun T.toFun =
      ∫ x, normSq0S g x s (unitCovectorField g s T x)
        ∂(DifferentialGeometry.Integral.Measure.riemannianVolumeMeasure (I := I) (M := M) g) := by
  unfold tensorL2Inner
  apply integral_congr_ae
  exact Filter.Eventually.of_forall fun x => innerPt_eq_inner0S g s x _ _

omit [NeZero (Module.finrank ℝ E)] [CompactSpace M] in
theorem tensor_dirichlet_unit_norm (g : SmoothRiemannianMetric I M) (s : ℕ)
    (T : SmoothCcTensor g 0 s) :
    (∫ x, tensorCovDerivPointwiseInner g 0 s T T x
        ∂(DifferentialGeometry.Integral.Measure.riemannianVolumeMeasure (I := I) (M := M) g)) =
      ∫ x, normSq0S g x (s+1) (metricNabla0S g (unitCovectorField g s T) x)
        ∂(DifferentialGeometry.Integral.Measure.riemannianVolumeMeasure (I := I) (M := M) g) := by
  rw [← unitCovectorField_covGrad]
  rw [← tensor_l2_unit_norm]
  unfold tensorL2Inner
  apply integral_congr_ae
  exact Filter.Eventually.of_forall fun x =>
    tensorCovDerivPointwiseInner_eq_tensorInnerPointwise_grad g 0 s T T x

theorem angular_h1_coercivity
    (hdim : Module.finrank ℝ E = 2) (g : SmoothRiemannianMetric I M)
    (hRic : ∀ x v, DifferentialGeometry.Geometry.Curvature.ricciTensor g x v v = g.inner x v v)
    (T : SmoothCcTensor g 0 1) :
    2 * tensorL2Inner g 0 1 T.toFun T.toFun ≤ tensorH1Inner g 0 1 T T := by
  rw [tensorH1Inner_def, tensor_dirichlet_unit_norm, tensor_l2_unit_norm]
  have hh := covector_angular_energy_nonnegative hdim g hRic (unitCovectorField g 1 T)
  have hA := (normSq0S_cont g (unitCovectorField g 1 T)).integrable_of_hasCompactSupport_riemannianVolumeMeasure
    g (HasCompactSupport.of_compactSpace _)
  have hD := (normSq0S_cont g (metricNabla0S g (unitCovectorField g 1 T))).integrable_of_hasCompactSupport_riemannianVolumeMeasure
    g (HasCompactSupport.of_compactSpace _)
  rw [integral_sub hD hA] at hh
  linarith

theorem angular_connection_eigenvalue_ge_one
    (hdim : Module.finrank ℝ E = 2) (g : SmoothRiemannianMetric I M)
    (hRic : ∀ x v, DifferentialGeometry.Geometry.Curvature.ricciTensor g x v v = g.inner x v v)
    (i : DifferentialGeometry.Analysis.Parabolic.TensorHeatEquation.TensorEigenIdx (I := I) (M := M) g 0 1) :
    1 ≤ TensorEigenIdx.lambda i := by
  let T := eigenvectorSmooth g 0 1 i
  have hnorm : tensorL2Inner g 0 1 T.toFun T.toFun = 1 := by
    rw [← SmoothCcTensor.norm_sq_eq_inner_self,
      MetricRealization.eigenvectorSmooth_norm_eq_one]
    norm_num
  have hinner : tensorH1Inner g 0 1 T T = (i.fst.val)⁻¹ := by
    calc
      _ = ⟪smoothToTensorH1Compl g 0 1 ⟨T⟩,
        smoothToTensorH1Compl g 0 1 ⟨T⟩⟫_ℝ := by
          simp only [smoothToTensorH1Compl_apply, UniformSpace.Completion.inner_coe,
            SmoothCcTensorH1.inner_def]
      _ = (i.fst.val)⁻¹ * ⟪eigenvectorResolvent g 0 1 i,
        smoothToTensorH1Compl g 0 1 ⟨T⟩⟫_ℝ := by
          exact congrArg (fun Z => ⟪Z,smoothToTensorH1Compl g 0 1 ⟨T⟩⟫_ℝ)
            (smoothEigen_h1_eq g 1 i) |>.trans (real_inner_smul_left _ _ _)
      _ = (i.fst.val)⁻¹ := by
          rw [eigenvectorSmooth_weak_eigen]
          have hi : ⟪(T : TensorL2 0 1 g),(T : TensorL2 0 1 g)⟫_ℝ = 1 := by
            rw [UniformSpace.Completion.inner_coe]
            exact hnorm
          change (i.fst.val)⁻¹ * ⟪(T : TensorL2 0 1 g),(T : TensorL2 0 1 g)⟫_ℝ = _
          rw [hi, mul_one]
  have hh := angular_h1_coercivity hdim g hRic T
  rw [hnorm, hinner, ← one_add_lambda_eq_inv_val] at hh
  linarith

end BryantVerification.Angular
