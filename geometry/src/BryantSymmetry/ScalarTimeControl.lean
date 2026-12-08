import BryantSymmetry.GradientAsymptotics
import DifferentialGeometry.Geometry.Flow.RicciFlow.Perelman.KappaSolutions.UniversalDerivativeConsequences
import DifferentialGeometry.Geometry.Operator.GradientPullback
import DifferentialGeometry.Geometry.Curvature.CurvatureOperator.Identities.ContractedBianchi

noncomputable section
open Bundle Manifold Set Filter
open scoped Manifold ContDiff Topology
set_option backward.isDefEq.respectTransparency false
set_option maxHeartbeats 0
namespace BryantVerification.EternalFlow
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Operator
open DifferentialGeometry.Geometry.Curvature
open DifferentialGeometry.Geometry.Riemannian
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace
variable {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]
  [FiniteDimensional ℝ E] [CompleteSpace E]
  {N : Type*} [TopologicalSpace N] [ChartedSpace E N] [IsManifold 𝓘(ℝ, E) ∞ N] [T2Space N]
  {g : SmoothRiemannianMetric 𝓘(ℝ, E) N} {f : C^∞⟮𝓘(ℝ, E), N; ℝ⟯}

theorem EternalRicciFlow.scalar_hasDerivAt_initial (F : EternalRicciFlow g f)
    (hs : gradientRicciSoliton g f 0) (x : N) :
    HasDerivAt (fun t : ℝ => F.solution.scalar t x)
      (2 * ricciTensor g x (gradFun g f x) (gradFun g f x)) 0 := by
  let R := fun y : N => metricScalarAt g y
  have hR : ContMDiff 𝓘(ℝ, E) 𝓘(ℝ, ℝ) ∞ R := by
    have hr := scalarCurv_contMDiff g
    have heq : R = scalarCurv g := funext (fun y => metricScalar_eq_scal g y)
    rwa [heq]
  let c := fun t : ℝ => F.phi t x
  have hc : ContMDiff 𝓘(ℝ, ℝ) 𝓘(ℝ, E) ∞ c :=
    F.phi_smooth.comp (contMDiff_id.prodMk contMDiff_const)
  have hrc : ContDiff ℝ ∞ (R ∘ c) := contMDiff_iff_contDiff.mp (hR.comp hc)
  have hd := (hrc.differentiable (by decide) 0).hasDerivAt
  have hv : mfderiv 𝓘(ℝ, ℝ) 𝓘(ℝ, E) c 0 1 = gradFun g f x := by
    rw [(F.phi_generator 0 x).mfderiv]
    change (1 : ℝ) • gradFun g f (F.phi 0 x) = _
    rw [F.phi_zero]
    exact one_smul ℝ _
  have hder : deriv (R ∘ c) 0 = 2 * ricciTensor g x (gradFun g f x) (gradFun g f x) := by
    rw [deriv_comp_eq_inner_grad_velocity g hR hc]
    erw [hv]
    change g.inner (F.phi 0 x) (gradFun g R (F.phi 0 x)) (gradFun g f x) = _
    rw [F.phi_zero, inner_gradFun]
    have hi := gradientRicciSoliton_differential_scalar hs x (gradFun g f x)
    rw [differential1FormFun_apply_eq_mvfderiv] at hi
    exact hi
  rw [hder] at hd
  have heq : (fun t : ℝ => F.solution.scalar t x) = R ∘ c := by
    funext t
    exact F.scalar_eq_initial_phi t x
  rwa [← heq] at hd
end BryantVerification.EternalFlow

namespace BryantVerification.Symmetry
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Curvature
open DifferentialGeometry.Geometry.Operator DifferentialGeometry.CheegerGromovCompactness
open DifferentialGeometry.PDE.RicciFlow.Perelman.KappaSolutions
open DifferentialGeometry.PDE.RicciFlow.Perelman.CanonicalNeighborhood
open BryantVerification.UpstreamAdapter BryantVerification.EternalFlow
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace
variable {M : Type*} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M] [SigmaCompactSpace M]
  {g : SmoothRiemannianMetric (model 3) M} {f : C^∞⟮model 3, M; ℝ⟯} {kappa : ℝ}
attribute [local instance] r17ThreeCharted r17Three_isManifold r17ThreeTangentT2

omit [SigmaCompactSpace M] in
theorem r17Three_gradient (x : M) :
    r17EuclideanEquiv.symm (gradFun (r17ThreeMetric g) (r17ThreePotential f) x) =
      gradFun g f x := by
  have hh := mfderiv_gradientFun_pullback g (r17ThreeEquiv M) (r17ThreeEquiv M).contMDiff
    (fun z => by
      rw [r17ThreeEquiv_mfderiv]
      exact r17EuclideanEquiv.symm.injective)
    f x (f.contMDiff.mdifferentiable (by simp) x) (by
      rw [r17ThreeEquiv_mfderiv]
      exact r17EuclideanEquiv.symm.surjective)
  rw [r17ThreeEquiv_mfderiv] at hh
  exact hh

theorem steady_scalar_time_control (h : SteadyNoncollapsed3 g f kappa) :
    ∃ η : ℝ, 1 ≤ η ∧ ∀ x : M,
      0 ≤ ricciTensor g x (gradFun g (paperPotential f) x) (gradFun g (paperPotential f) x) ∧
      2 * ricciTensor g x (gradFun g (paperPotential f) x) (gradFun g (paperPotential f) x) ≤
        η * metricScalarAt g x ^ 2 := by
  let _ : ConnectedSpace M := h.connected
  let p : M := Classical.choice inferInstance
  obtain ⟨η, hη, hbound⟩ := exists_universal_scalarDifferentialBounds_unconditional
  refine ⟨η, hη, ?_⟩
  intro x
  let P := steadyPointed h p
  have hb := (hbound kappa P (steady_three_kappa h p) 0 (by change (0 : ℝ) ≤ 0; exact le_rfl) x).2
  have hd := (r17ThreeFlow h).scalar_hasDerivAt_initial (steady_three_soliton h) x
  have heq : derivWithin (fun t : ℝ => P.S.scalar t x) ancientTimeInterval.carrier 0 =
      2 * ricciTensor (r17ThreeMetric g) x
        (gradFun (r17ThreeMetric g) (r17ThreePotential f) x)
        (gradFun (r17ThreeMetric g) (r17ThreePotential f) x) := by
    exact hd.hasDerivWithinAt.derivWithin (uniqueDiffWithinAt_Iic (0 : ℝ))
  rw [heq, steadyPointed_scalar] at hb
  have hric : ricciTensor (r17ThreeMetric g) x
        (gradFun (r17ThreeMetric g) (r17ThreePotential f) x)
        (gradFun (r17ThreeMetric g) (r17ThreePotential f) x) =
      ricciTensor g x (gradFun g (paperPotential f) x) (gradFun g (paperPotential f) x) := by
    rw [ricciTensor_cross, r17ThreeEquiv_mfderiv]
    change ricciTensor g x (r17EuclideanEquiv.symm _) (r17EuclideanEquiv.symm _) = _
    rw [r17Three_gradient, paperPotential_gradient]
    simp only [map_neg, neg_apply, neg_neg]
  rw [hric] at hb
  constructor
  · linarith [hb.1]
  · exact hb.2

end BryantVerification.Symmetry

