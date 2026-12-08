import BryantSymmetry.FlowComparison
import BryantSymmetry.PowerBarrier
import BryantSymmetry.ScalarTimeControl
import DifferentialGeometry.Geometry.Flow.RicciFlow.Perelman.CanonicalNeighborhood.StrongNeckModel
import DifferentialGeometry.Geometry.Flow.RicciFlow.Perelman.CanonicalNeighborhood.StrongNeckScalarTime

noncomputable section
open Bundle Manifold Set Filter
open scoped Manifold ContDiff Topology
set_option backward.isDefEq.respectTransparency false
set_option maxHeartbeats 1200000

namespace BryantVerification.EternalFlow
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Operator
open DifferentialGeometry.Geometry.Curvature DifferentialGeometry.Geometry.Riemannian
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace

variable {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]
  [FiniteDimensional ℝ E] [CompleteSpace E]
  {N : Type*} [TopologicalSpace N] [ChartedSpace E N] [IsManifold 𝓘(ℝ, E) ∞ N] [T2Space N]
  {g : SmoothRiemannianMetric 𝓘(ℝ, E) N} {f : C^∞⟮𝓘(ℝ, E), N; ℝ⟯}

theorem EternalRicciFlow.initialScalar_along_flow_hasDerivAt (flow : EternalRicciFlow g f)
    (hs : gradientRicciSoliton g f 0) (x : N) (t : ℝ) :
    HasDerivAt (fun s : ℝ => metricScalarAt g (flow.phi s x))
      (2 * ricciTensor g (flow.phi t x) (gradFun g f (flow.phi t x))
        (gradFun g f (flow.phi t x))) t := by
  let R := fun y : N => metricScalarAt g y
  have hR : ContMDiff 𝓘(ℝ, E) 𝓘(ℝ, ℝ) ∞ R := by
    have hr := scalarCurv_contMDiff g
    have heq : R = scalarCurv g := funext (fun y => metricScalar_eq_scal g y)
    rwa [heq]
  let c := fun s : ℝ => flow.phi s x
  have hc : ContMDiff 𝓘(ℝ, ℝ) 𝓘(ℝ, E) ∞ c :=
    flow.phi_smooth.comp (contMDiff_id.prodMk contMDiff_const)
  have hrc : ContDiff ℝ ∞ (R ∘ c) := contMDiff_iff_contDiff.mp (hR.comp hc)
  have hd := (hrc.differentiable (by decide) t).hasDerivAt
  have hv : mfderiv 𝓘(ℝ, ℝ) 𝓘(ℝ, E) c t 1 = gradFun g f (flow.phi t x) := by
    rw [(flow.phi_generator t x).mfderiv]
    exact one_smul ℝ _
  have heq : deriv (R ∘ c) t =
      2 * ricciTensor g (flow.phi t x) (gradFun g f (flow.phi t x))
        (gradFun g f (flow.phi t x)) := by
    rw [deriv_comp_eq_inner_grad_velocity g hR hc]
    erw [hv]
    rw [inner_gradFun]
    have hi := gradientRicciSoliton_differential_scalar hs (flow.phi t x)
      (gradFun g f (flow.phi t x))
    rw [differential1FormFun_apply_eq_mvfderiv] at hi
    exact hi
  rw [heq] at hd
  exact hd

end BryantVerification.EternalFlow

namespace BryantVerification.Symmetry
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Operator
open DifferentialGeometry.Geometry.Curvature DifferentialGeometry.Geometry.Connection
open DifferentialGeometry.CheegerGromovCompactness DifferentialGeometry.Geometry.Riemannian
open DifferentialGeometry.PDE.RicciFlow DifferentialGeometry.PDE.RicciFlow.Perelman
open DifferentialGeometry.PDE.RicciFlow.Surgery.Topology
open DifferentialGeometry.PDE.RicciFlow.Perelman.CanonicalNeighborhood
open DifferentialGeometry.PDE.RicciFlow.Perelman.CanonicalNeighborhood.FiniteHorn
open DifferentialGeometry.PDE.RicciFlow.Perelman.KappaSolutions
open BryantVerification.UpstreamAdapter BryantVerification.EternalFlow BryantVerification.Killing
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace

variable {M : Type*} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M] [SigmaCompactSpace M]
  {g : SmoothRiemannianMetric (model 3) M} {f : C^∞⟮model 3, M; ℝ⟯} {kappa : ℝ}
attribute [local instance] r17ThreeCharted r17Three_isManifold r17ThreeTangentT2

/-- A positive scalar time slope on every sufficiently high potential level,
derived from the actual strong-neck witnesses. -/
theorem steady_scalar_time_lower_bound (h : SteadyNoncollapsed3 g f kappa) :
    ∃ A : ℝ, ∀ x : M, A ≤ paperPotential f x →
      metricScalarAt g x ^ 2 / 3 ≤
        2 * ricciTensor g x (gradFun g f x) (gradFun g f x) := by
  obtain ⟨A, hA⟩ := steady_uniform_necks_on_high_potential h
    (ε := 1 / 10000) (η := 1 / 10000) (by norm_num) (by norm_num) (by norm_num)
  refine ⟨A, fun x hx => ?_⟩
  obtain ⟨mark, W, _V, _hmatch⟩ := hA x hx
  obtain ⟨nk, _⟩ := W.exists_strongNeck (by norm_num)
  have hreg : ∀ s ∈ Ioo (-1 : ℝ) 0,
      parabolicTime 0 ((steadyPointed h x).S.scalar 0 x) s ∈ ancientTimeInterval.regular := by
    intro s hs
    change parabolicTime 0 ((steadyPointed h x).S.scalar 0 x) s < 0
    simpa only [parabolicTime, zero_add] using div_neg_of_neg_of_pos hs.2 W.scalar_pos
  have hb := nk.scalar_sq_mul_third_lt_derivWithin W.isSolution hreg
  have hd := (r17ThreeFlow h).scalar_hasDerivAt_initial (steady_three_soliton h) x
  have heq : derivWithin (fun t : ℝ => (steadyPointed h x).S.scalar t x) (Iic 0) 0 =
      2 * ricciTensor (r17ThreeMetric g) x
        (gradFun (r17ThreeMetric g) (r17ThreePotential f) x)
        (gradFun (r17ThreeMetric g) (r17ThreePotential f) x) :=
    hd.hasDerivWithinAt.derivWithin (uniqueDiffWithinAt_Iic (0 : ℝ))
  rw [heq, steadyPointed_scalar] at hb
  have hric : ricciTensor (r17ThreeMetric g) x
      (gradFun (r17ThreeMetric g) (r17ThreePotential f) x)
      (gradFun (r17ThreeMetric g) (r17ThreePotential f) x) =
      ricciTensor g x (gradFun g f x) (gradFun g f x) := by
    rw [ricciTensor_cross, r17ThreeEquiv_mfderiv]
    change ricciTensor g x (r17EuclideanEquiv.symm _) (r17EuclideanEquiv.symm _) = _
    rw [r17Three_gradient]
  rw [hric] at hb
  linarith

/-- Actual two-sided scalar decay in the positive exhaustion u=F-Fmin+1.
No power decay or derivative estimate is added to the soliton input. -/
theorem steady_scalar_potential_comparison (h : SteadyNoncollapsed3 g f kappa) :
    ∃ p : M, ∃ a b : ℝ, 0 < a ∧ 0 < b ∧
      (∀ x : M, 1 ≤ shiftedPotential f p x) ∧
      ∀ x : M, a / shiftedPotential f p x ≤ metricScalarAt g x ∧
        metricScalarAt g x ≤ b / shiftedPotential f p x := by
  let _ : ConnectedSpace M := h.connected
  obtain ⟨p, _hp, hmin, _huniq⟩ := steady_unique_potential_minimum h
  obtain ⟨C, hC, hid⟩ := hamilton_constant_positive h
  obtain ⟨eta, heta, hupper⟩ := steady_scalar_time_control h
  obtain ⟨aR, haR⟩ := steady_scalar_small_on_high_potential h
    (show 0 < C / 2 by positivity)
  obtain ⟨aSlope, haSlope⟩ := steady_scalar_time_lower_bound h
  let u := shiftedPotential f p
  let R := fun x : M => metricScalarAt g x
  let e := fun x : M => g.inner x (gradFun g f x) (gradFun g f x)
  let rho := fun x : M => 2 * ricciTensor g x (gradFun g f x) (gradFun g f x)
  let flow := steadyEternalRicciFlow g f h.complete h.steady
  let phi := fun t : ℝ => (flow.phi t : M → M)
  have hu (x : M) : 1 ≤ u x := by
    change 1 ≤ paperPotential f x + (1 - paperPotential f p)
    by_cases hxp : x = p
    · subst x
      linarith
    · linarith [hmin x hxp]
  have he (x : M) : 0 ≤ e x := by
    by_cases hz : gradFun g f x = 0
    · change 0 ≤ g.inner x (gradFun g f x) (gradFun g f x)
      rw [hz]
      simp only [map_zero, le_refl]
    · exact (g.pos x _ hz).le
  have hRpos (x : M) : 0 < R x := steady_scalar_positive h x
  have hRC (x : M) : R x ≤ C := by
    have hh := hid x
    change R x + e x = C at hh
    linarith [he x]
  have hRsm : ContMDiff (model 3) 𝓘(ℝ, ℝ) ∞ R := by
    have hr := scalarCurv_contMDiff g
    have heq : R = scalarCurv g := funext (fun x => metricScalar_eq_scal g x)
    rwa [heq]
  have hproper (r : ℝ) : IsCompact {x : M | u x ≤ r} := by
    convert steady_potential_sublevel_compact h (r - (1 - paperPotential f p)) using 1
    ext x
    change paperPotential f x + (1 - paperPotential f p) ≤ r ↔
      paperPotential f x ≤ r - (1 - paperPotential f p)
    constructor <;> intro hx <;> linarith
  have hzero (x : M) : phi 0 x = x := by
    change flow.phi 0 x = x
    rw [flow.phi_zero]
    rfl
  have hphi (x : M) : Continuous (fun t : ℝ => phi t x) :=
    flow.phi_smooth.continuous.comp (continuous_id.prodMk continuous_const)
  have hdu (x : M) (t : ℝ) :
      HasDerivAt (fun s : ℝ => u (phi s x)) (-e (phi t x)) t := by
    change HasDerivAt
      (fun s : ℝ => -f (flow.phi s x) + (1 - paperPotential f p))
      (-g.inner (flow.phi t x) (gradFun g f (flow.phi t x)) (gradFun g f (flow.phi t x))) t
    exact ((flow.potential_hasDerivAt x t).neg).add_const _
  have hdR (x : M) (t : ℝ) :
      HasDerivAt (fun s : ℝ => R (phi s x)) (rho (phi t x)) t :=
    flow.initialScalar_along_flow_hasDerivAt h.steady x t
  let A := max aR aSlope + (1 - paperPotential f p)
  have hhigh (x : M) (hx : A < u x) : max aR aSlope ≤ paperPotential f x := by
    change max aR aSlope + (1 - paperPotential f p) <
      paperPotential f x + (1 - paperPotential f p) at hx
    linarith
  have hsmall (x : M) (hx : A < u x) : R x ≤ C / 2 :=
    haR x ((le_max_left _ _).trans (hhigh x hx))
  have hslope (x : M) (hx : A < u x) :
      (R x)^2 / 3 ≤ rho x ∧ rho x ≤ eta * (R x)^2 := by
    refine ⟨haSlope x ((le_max_right _ _).trans (hhigh x hx)), ?_⟩
    have hh := (hupper x).2
    simpa only [paperPotential_gradient, map_neg, neg_apply, neg_neg] using hh
  obtain ⟨B1, B2, hB1, hB2, hb⟩ := reciprocal_comparison_from_flow
    (u : M → ℝ) R e rho phi u.contMDiff.continuous hRsm.continuous hRpos
    hproper hu hzero hphi hdu hdR hC (by linarith : 0 < eta) he hid hsmall hslope
  obtain ⟨a, b, ha, hbpos, hbound⟩ := two_sided_scalar_bounds_of_reciprocal_bounds
    (u : M → ℝ) R hC (by linarith : 0 < eta) hB1 hB2 hu hRpos hRC hb
  exact ⟨p, a, b, ha, hbpos, hu, hbound⟩

end BryantVerification.Symmetry
