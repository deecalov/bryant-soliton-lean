import BryantSymmetry.FlowDifferentialRegularity
import DifferentialGeometry.Geometry.Comparison.Variation.Flow
import DifferentialGeometry.Geometry.Connection.AlongCurveHom
import DifferentialGeometry.Geometry.Connection.Trivial.AlongCurve
import DifferentialGeometry.Geometry.Connection.LeviCivita.AlongCurve
import BryantSymmetry.DriftHeatBracket

noncomputable section
open Bundle Manifold Set Filter
open scoped Manifold ContDiff Topology
namespace BryantVerification.VectorTransport
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Connection
open DifferentialGeometry.Geometry.Operator DifferentialGeometry.Geometry.Curvature
open DifferentialGeometry.Geometry.Riemannian.CovariantDerivativeAlong
open DifferentialGeometry.Geometry.Riemannian.Variation
open BryantVerification.UpstreamAdapter BryantVerification.Symmetry
open BryantVerification.Killing BryantVerification.EternalFlow

set_option maxHeartbeats 2000000
set_option backward.isDefEq.respectTransparency false
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace
variable {M : Type*} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M]
  {g : SmoothRiemannianMetric (model 3) M} {f : C^∞⟮model 3,M;ℝ⟯}
private local instance : ∀ x : M, NormedAddCommGroup (TangentSpace (model 3) x) :=
  fun _ => inferInstanceAs (NormedAddCommGroup (Model 3))
private local instance : ∀ x : M, NormedSpace ℝ (TangentSpace (model 3) x) :=
  fun _ => inferInstanceAs (NormedSpace ℝ (Model 3))

theorem soliton_differential_variation (flow : EternalRicciFlow g f)
    (x : M) (v : TangentSpace (model 3) x) {t : ℝ} (ht : 0<t) :
    covDerivAlong g (fun s => flow.phi s x)
      (fun s => mfderiv (model 3) (model 3) (flow.phi s) x v) t=
      -LeviCivita g (potentialGradientSection g f) (flow.phi t x)
        (mfderiv (model 3) (model 3) (flow.phi t) x v) := by
  have hode : ∀ y : M, ∀ s ∈ Ioo (0:ℝ) (t+1),
      HasMFDerivWithinAt 𝓘(ℝ) (model 3) (fun r : ℝ => flow.phi r y) (Ici 0) s
        ((tangentSpaceModelContinuousLinearEquiv (I := 𝓘(ℝ)) s).toContinuousLinearMap.smulRight
          (-(potentialGradientSection g f (flow.phi s y)))) := by
    intro y s _hs
    have hn : -(potentialGradientSection g f (flow.phi s y))=gradFun g f (flow.phi s y) := by
      change -(gradFun g (paperPotential f) (flow.phi s y))=_
      rw [paperPotential_gradient,neg_neg]
    rw [hn]
    convert (flow.phi_generator s y).hasMFDerivWithinAt using 1
    rfl
  exact flow_cov_variation g (fun _ => potentialGradientSection g f) (t+1) flow.phi
    hode flow.phi_smooth.contMDiffOn t ⟨ht,by linarith⟩ x v

/-- Differentiation of the actual inverse-differential transport. -/
theorem soliton_pullbackVector_derivative_transport (flow : EternalRicciFlow g f)
    (V : SmoothVectorField M) (x : M) {t : ℝ} (ht : 0<t) :
    mfderiv (model 3) (model 3) (flow.phi t) x
      (deriv (fun s => pullbackVector (flow.phi s) V x) t)=
      -VectorField.mlieBracket (model 3) (potentialGradientSection g f) V (flow.phi t x) := by
  let γ : ℝ → M := fun s => flow.phi s x
  let A : ∀ s, TangentSpace (model 3) x →L[ℝ] TangentSpace (model 3) (γ s) :=
    fun s => mfderiv (model 3) (model 3) (flow.phi s) x
  let U : ℝ → TangentSpace (model 3) x := fun s => pullbackVector (flow.phi s) V x
  have hγ : ContMDiff 𝓘(ℝ) (model 3) ∞ γ :=
    flow.phi_smooth.comp (contMDiff_id.prodMk (contMDiff_const (c := x)))
  have hA := (differentialFamily_hom_smooth (fun s y => flow.phi s y)
    flow.phi_smooth x t).mdifferentiableAt (by simp)
  have hU : ContDiff ℝ ∞ U := soliton_pullbackVector_contDiff_time flow V x
  have hZ : MDifferentiableAt 𝓘(ℝ) ((model 3).prod 𝓘(ℝ,TangentSpace (model 3) x))
      (fun s => (TotalSpace.mk' (TangentSpace (model 3) x) (γ s) (U s) :
        TotalSpace (TangentSpace (model 3) x) (Bundle.Trivial M (TangentSpace (model 3) x)))) t := by
    apply (mdifferentiableAt_totalSpace (model 3) _).mpr
    refine ⟨hγ.mdifferentiable (by simp) t,?_⟩
    simpa using (contMDiffAt_iff_contDiffAt.mpr hU.contDiffAt).mdifferentiableAt (by simp)
  have hC : MDifferentiableAt 𝓘(ℝ) ((model 3).prod 𝓘(ℝ,TangentSpace (model 3) x))
      (fun s => (TotalSpace.mk' (TangentSpace (model 3) x) (γ s) (U t) :
        TotalSpace (TangentSpace (model 3) x) (Bundle.Trivial M (TangentSpace (model 3) x)))) t := by
    apply (mdifferentiableAt_totalSpace (model 3) _).mpr
    exact ⟨hγ.mdifferentiable (by simp) t,by simpa using mdifferentiableAt_const⟩
  have hp := CovariantDerivative.derivAlongWithin_clm_apply
    (CovariantDerivative.trivial (model 3) M (TangentSpace (model 3) x))
    (LeviCivita g) γ A U (J := univ) hA.mdifferentiableWithinAt hZ.mdifferentiableWithinAt
  have hc := CovariantDerivative.derivAlongWithin_clm_apply
    (CovariantDerivative.trivial (model 3) M (TangentSpace (model 3) x))
    (LeviCivita g) γ A (fun _ => U t) (J := univ)
    hA.mdifferentiableWithinAt hC.mdifferentiableWithinAt
  rw [CovariantDerivative.derivAlongWithin_trivial,derivWithin_univ] at hp hc
  simp only [deriv_const,map_zero,add_zero] at hc
  rw [derivAlongWithin_leviCivita_eq_covDerivAlong g γ _ (by simp)
    (hγ.mdifferentiable (by simp) t) BoundarylessManifold.isInteriorPoint] at hp hc
  have he : (fun s => A s (U s))=(fun s => V (γ s)) :=
    funext (fun s => pullbackVector_transport (flow.phi s) V x)
  rw [he,covDerivAlong_restrict_eq_leviCivita g γ V t hγ
    (V.contMDiff.mdifferentiable (by simp) (γ t)),← hc] at hp
  rw [soliton_differential_variation flow x (U t) ht] at hp
  have hv : (mfderiv 𝓘(ℝ) (model 3) γ t : ℝ →L[ℝ] _) 1=
      -potentialGradientSection g f (γ t) := by
    change (mfderiv 𝓘(ℝ) (model 3) (fun s => flow.phi s x) t : ℝ →L[ℝ] _) 1=_
    rw [(flow.phi_generator t x).mfderiv]
    change (1 : ℝ) • gradFun g f (γ t)=-gradFun g (paperPotential f) (γ t)
    rw [one_smul,paperPotential_gradient,neg_neg]
  rw [hv,map_neg] at hp
  have hbr := (CovariantDerivative.torsion_eq_zero_iff (cov := LeviCivita g)).mp
    (LeviCivita_torsion_eq_zero g)
    ((potentialGradientSection g f).contMDiff.mdifferentiable (by simp) (γ t))
    (V.contMDiff.mdifferentiable (by simp) (γ t))
  have hAv : A t (U t)=V (γ t) := pullbackVector_transport (flow.phi t) V x
  change A t (deriv U t)=_
  change -LeviCivita g V (γ t) (potentialGradientSection g f (γ t))=
    -LeviCivita g (potentialGradientSection g f) (γ t) (A t (U t))+A t (deriv U t) at hp
  rw [hAv] at hp
  rw [← hbr]
  calc
    A t (deriv U t) = -LeviCivita g V (γ t) (potentialGradientSection g f (γ t)) -
        (-LeviCivita g (potentialGradientSection g f) (γ t) (V (γ t))) :=
      eq_sub_iff_add_eq.mpr (by rw [add_comm]; exact hp.symm)
    _ = _ := by abel

/-- The transported elliptic field solves the actual inhomogeneous vector
heat equation; its right hand side is its elliptic drift, not extra data. -/
theorem soliton_pullbackVector_hasDerivAt (flow : EternalRicciFlow g f)
    (hs : gradientRicciSoliton g f 0) (V : SmoothVectorField M)
    (x : M) {t : ℝ} (ht : 0<t) :
    HasDerivAt (fun s => pullbackVector (flow.phi s) V x)
      (heatVector (flow.solution.base.metric t) (pullbackVector (flow.phi t) V) x-
        pullbackVector (flow.phi t) (vectorDriftField g f V) x) t := by
  have hd := (soliton_pullbackVector_contDiff_time flow V x).differentiable (by simp) t
  let : NeZero (Module.finrank ℝ (Model 3)) := ⟨by simp [Model]⟩
  apply hd.hasDerivAt.congr_deriv
  obtain ⟨L,hL⟩ := diffeomorph_derivative_isInvertible (flow.phi t) x
  apply L.injective
  change L.toContinuousLinearMap _=L.toContinuousLinearMap _
  rw [hL]
  change mfderiv (model 3) (model 3) (flow.phi t) x (deriv _ t)=_
  rw [map_sub,soliton_pullbackVector_derivative_transport flow V x ht,
    flow.metric_pullback,← Diffeomorph.pullbackMetricCross_eq_pullbackMetric,
    pullbackVector_heatVector,pullbackVector_transport,vectorDriftField_apply,
    vectorDrift_eq_heat_add_bracket g f hs]
  change -VectorField.mlieBracket (model 3) (potentialGradientSection g f) V (flow.phi t x)=
    vectorHeat g V (flow.phi t x)-
      (vectorHeat g V (flow.phi t x)+
        VectorField.mlieBracket (model 3) (potentialGradientSection g f) V (flow.phi t x))
  abel

theorem normalizedSolitonVector_hasDerivAt (flow : EternalRicciFlow g f)
    (hs : gradientRicciSoliton g f 0) (V : SmoothVectorField M)
    {r : ℝ} (hr : 0<r) (d : ℝ) (x : M) {t : ℝ} (ht : 0<t) :
    HasDerivAt (fun s => normalizedSolitonVector flow r d V s x)
      (heatVector (normalizedSolitonMetric flow r hr t)
        (normalizedSolitonVector flow r d V t) x-
          normalizedSolitonSource flow r d V t x) t := by
  have hd := ((soliton_pullbackVector_hasDerivAt flow hs V x (mul_pos hr ht)).scomp t
    ((hasDerivAt_id t).const_mul r)).const_smul ((d*Real.sqrt r⁻¹)⁻¹)
  apply hd.congr_deriv
  unfold normalizedSolitonMetric normalizedSolitonVector normalizedSolitonSource
    normalizedPullbackVector
  rw [heatVector_smul,heatVector_scaleMetric,inv_inv]
  symm
  change (d*Real.sqrt r⁻¹)⁻¹ • (r • heatVector (flow.solution.base.metric (r*t))
      (pullbackVector (flow.phi (r*t)) V) x)-
      r • ((d*Real.sqrt r⁻¹)⁻¹ • pullbackVector (flow.phi (r*t)) (vectorDriftField g f V) x)=_
  simp only [smul_sub,smul_smul,mul_one,mul_comm]

end BryantVerification.VectorTransport
