import BryantSymmetry.ScalarThirdJetBound
import DifferentialGeometry.Geometry.Operator.Laplacian.LeviCivitaIdentification

/-! The equation of the scalar curvature of a steady gradient soliton in trace form, in the
Euclidean charts.

With `N = ∇φ`: `dR(N) - tr(∇dR) = 2 |Ric|²`, as an identity of fields of tensors without
slots. Consequently `|Ric|²` is such a field, a smooth function, and the covariant
derivative of that field is the differential of the function. -/

noncomputable section
open Bundle Manifold Set Filter
open scoped Manifold ContDiff Topology BigOperators
set_option backward.isDefEq.respectTransparency false
set_option maxHeartbeats 1600000

namespace BryantVerification.Roundness
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Operator
open DifferentialGeometry.Geometry.Connection DifferentialGeometry.Geometry.Curvature
open DifferentialGeometry.Tensor0SBundle DifferentialGeometry.Tensor.RicciIdentity
open DifferentialGeometry.Tensor.RSTensor DifferentialGeometry.CheegerGromovCompactness
open DifferentialGeometry.PDE.DeTurck DifferentialGeometry.PDE.RicciFlow.Pullback
open DifferentialGeometry.PDE.RicciFlow DifferentialGeometry.PDE.RicciFlow.Perelman.KappaSolutions
open DifferentialGeometry.PDE.RicciFlow.Perelman.CanonicalNeighborhood
open BryantVerification.UpstreamAdapter BryantVerification.Symmetry BryantVerification.Killing
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace

variable {M : Type*} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M]
attribute [local instance] r17ThreeCharted r17Three_isManifold r17ThreeTangentT2

private local instance : NeZero (Module.finrank ℝ (EuclideanSpace ℝ (Fin 3))) := ⟨by simp⟩
private local instance : IsManifold (𝓡 3) 1 M := IsManifold.of_le (n := ∞) (by decide)
private local instance : IsManifold (𝓡 3) 2 M := IsManifold.of_le (n := ∞) (by decide)

/-- The derivative of the scalar curvature along the gradient of the potential, as a field
of tensors without slots. -/
def scalarGradField (G : SmoothRiemannianMetric (𝓡 3) M) (φ : C^∞⟮𝓡 3, M; ℝ⟯) :
    Tensor0SField (I := 𝓡 3) (M := M) (n := ∞) 0 :=
  partialEval0SField (scalarDu G) (gradSection G φ)

theorem scalarGradField_apply (G : SmoothRiemannianMetric (𝓡 3) M) (φ : C^∞⟮𝓡 3, M; ℝ⟯)
    (x : M) :
    scalarGradField G φ x Fin.elim0 =
      differential1FormFun (fun y : M => metricScalarAt G y) x
        (fun _ : Fin 1 => gradFun G φ x) := by
  rw [scalarGradField, partialEval0SField_apply, tensor0S_curry_apply_cons]
  have hcons : (Fin.cons (gradSection G φ x) (Fin.elim0 : Fin 0 → TangentSpace (𝓡 3) x) :
      Fin 1 → TangentSpace (𝓡 3) x) = fun _ : Fin 1 => gradFun G φ x := by
    funext i
    fin_cases i
    rfl
  rw [hcons]
  rfl

/-- The Hessian field of the scalar curvature is the Hessian section of the library. -/
theorem scalarHess_eq_hessianSec (G : SmoothRiemannianMetric (𝓡 3) M) :
    scalarHess G =
      hessianSec (leviCivitaConnectionOfMetric G)
        (leviCivitaConnectionOfMetric_contMDiffCovariantDerivativeLocally G)
        (fun y : M => metricScalarAt G y) (metricScalar_smooth G) := by
  have hA0 : ∀ y : M, metricTraceFirstTwoField G (metricRicci G) y Fin.elim0 =
      metricScalarAt G y := by
    intro y
    rw [metricTraceFirstTwoField_apply, metricTraceFirstTwo0STensor_apply,
      traceFirstTwo_elim0, metricRicci_apply, metricScalarAt_def]
  have h1 := iterCov_zeroTensor_one_eq_duSec G (metricTraceFirstTwoField G (metricRicci G))
    (fun y : M => metricScalarAt G y) (metricScalar_smooth G) hA0
  have h2 := iterCov_zeroTensor_two_eq_hessianSec G
    (metricTraceFirstTwoField G (metricRicci G))
    (fun y : M => metricScalarAt G y) (metricScalar_smooth G) hA0
  rw [← h2, iterCov_succ, h1]
  rfl

/-- The trace of the Hessian of the scalar curvature is the Laplacian of the library. -/
theorem scalarLapField_apply (G : SmoothRiemannianMetric (𝓡 3) M) (x : M) :
    scalarLapField G x Fin.elim0 =
      ΔG G ⟨(fun b : M => metricScalarAt G b), metricScalar_smooth G⟩ x := by
  have htr := scalarLap_smooth (leviCivitaConnectionOfMetric G)
    (leviCivitaConnectionOfMetric_contMDiffCovariantDerivativeLocally G) G
    (leviCivitaConnectionOfMetric_isMetricCompatible G)
    (fun y : M => metricScalarAt G y) (metricScalar_smooth G) (x := x)
  have htr' : laplacian (leviCivitaConnectionOfMetric G) G
      (fun y : M => metricScalarAt G y) x =
      metricTracePair0SAt G
        (hessianSec (leviCivitaConnectionOfMetric G)
          (leviCivitaConnectionOfMetric_contMDiffCovariantDerivativeLocally G)
          (fun y : M => metricScalarAt G y) (metricScalar_smooth G) x) := by
    simpa only [ScalarLaplacianRealizesTraceAt, traceFirstTwo_elim0] using htr
  rw [scalarLapField, metricTraceFirstTwoField_apply, metricTraceFirstTwo0STensor_apply,
    traceFirstTwo_elim0, scalarHess_eq_hessianSec, ← htr']
  exact laplacian_levi_eq G (metricScalar_smooth G) x

/-- The equation of the scalar curvature in trace form: `dR(N) - tr(∇dR) = 2 |Ric|²`. -/
theorem soliton_scalar_trace_equation {G : SmoothRiemannianMetric (𝓡 3) M}
    {φ : C^∞⟮𝓡 3, M; ℝ⟯} (hs : gradientRicciSoliton G φ 0) (x : M) :
    scalarGradField G φ x Fin.elim0 - scalarLapField G x Fin.elim0 =
      2 * normSq0S G x 2 (metricRicciAt G x) := by
  have hw := gradientRicciSoliton_weightedLaplacian_scalar hs x
  rw [weightedLaplacian_apply, zero_mul, zero_sub] at hw
  have hin : G.inner x (gradFun G φ x)
      (gradFun G (fun b : M => metricScalarAt G b) x) =
      differential1FormFun (fun y : M => metricScalarAt G y) x
        (fun _ : Fin 1 => gradFun G φ x) := by
    rw [G.symm, inner_gradFun, differential1FormFun_apply_eq_mvfderiv]
    rfl
  have hw' : ΔG G ⟨(fun b : M => metricScalarAt G b), metricScalar_smooth G⟩ x -
      G.inner x (gradFun G φ x) (gradFun G (fun b : M => metricScalarAt G b) x) =
      -(2 * normSq0S G x 2 (metricRicciAt G x)) := hw
  rw [scalarGradField_apply, scalarLapField_apply, ← hin]
  linarith

/-- The square of the norm of the Ricci tensor as a field of tensors without slots. -/
def ricciNormField (G : SmoothRiemannianMetric (𝓡 3) M) (φ : C^∞⟮𝓡 3, M; ℝ⟯) :
    Tensor0SField (I := 𝓡 3) (M := M) (n := ∞) 0 :=
  (1 / 2 : ℝ) • (scalarGradField G φ + (-1 : ℝ) • scalarLapField G)

theorem ricciNormField_apply {G : SmoothRiemannianMetric (𝓡 3) M}
    {φ : C^∞⟮𝓡 3, M; ℝ⟯} (hs : gradientRicciSoliton G φ 0) (x : M) :
    ricciNormField G φ x Fin.elim0 = normSq0S G x 2 (metricRicci G x) := by
  have h := soliton_scalar_trace_equation hs x
  rw [metricRicci_apply]
  change (1 / 2 : ℝ) * (scalarGradField G φ x Fin.elim0 +
    (-1 : ℝ) * scalarLapField G x Fin.elim0) = _
  linarith

/-- The square of the norm of the Ricci tensor of a steady gradient soliton is a smooth
function. -/
theorem ricciNorm_smooth {G : SmoothRiemannianMetric (𝓡 3) M}
    {φ : C^∞⟮𝓡 3, M; ℝ⟯} (hs : gradientRicciSoliton G φ 0) :
    ContMDiff (𝓡 3) 𝓘(ℝ, ℝ) ∞ (fun y : M => normSq0S G y 2 (metricRicci G y)) := by
  let V : Fin 0 → ContMDiffSection (𝓡 3) (EuclideanSpace ℝ (Fin 3)) ∞
    (TangentSpace (𝓡 3) : M → Type _) := fun i => i.elim0
  have heval : (fun p => ricciNormField G φ p (fun a => V a p)) =
      fun y : M => normSq0S G y 2 (metricRicci G y) := by
    funext p
    exact (congrArg (ricciNormField G φ p) (Subsingleton.elim _ _)).trans
      (ricciNormField_apply hs p)
  intro y
  rw [← heval]
  exact tensor0SField_eval_smooth_slots_contMDiffAt (I := 𝓡 3) (ricciNormField G φ) V y

/-- The covariant derivative of the field `|Ric|²` is the differential of the function. -/
theorem ricciNormField_nabla {G : SmoothRiemannianMetric (𝓡 3) M}
    {φ : C^∞⟮𝓡 3, M; ℝ⟯} (hs : gradientRicciSoliton G φ 0) :
    metricNabla0S G (ricciNormField G φ) =
      duSec (fun y : M => normSq0S G y 2 (metricRicci G y)) (ricciNorm_smooth hs) :=
  iterCov_zeroTensor_one_eq_duSec G (ricciNormField G φ)
    (fun y : M => normSq0S G y 2 (metricRicci G y)) (ricciNorm_smooth hs)
    (fun y => ricciNormField_apply hs y)

end BryantVerification.Roundness
