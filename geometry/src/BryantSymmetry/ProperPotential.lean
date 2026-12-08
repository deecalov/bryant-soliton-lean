import BryantSymmetry.ConvexPotential
import DifferentialGeometry.Geometry.Flow.RicciFlow.Perelman.KappaSolutions.ScalarDecayCompactControl
import Mathlib.Topology.Maps.Proper.Basic

noncomputable section
open Bundle Manifold Set Filter
open scoped Manifold ContDiff Topology
set_option backward.isDefEq.respectTransparency false
set_option maxHeartbeats 0

namespace BryantVerification.EternalFlow
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Operator
open DifferentialGeometry.Geometry.Riemannian
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace

variable {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]
  [FiniteDimensional ℝ E] [CompleteSpace E]
  {N : Type*} [TopologicalSpace N] [ChartedSpace E N] [IsManifold 𝓘(ℝ, E) ∞ N] [T2Space N]
  {g : SmoothRiemannianMetric 𝓘(ℝ, E) N} {f : C^∞⟮𝓘(ℝ, E), N; ℝ⟯}

theorem EternalRicciFlow.potential_hasDerivAt (F : EternalRicciFlow g f) (x : N) (t : ℝ) :
    HasDerivAt (fun s : ℝ => f (F.phi s x))
      (g.inner (F.phi t x) (gradFun g f (F.phi t x)) (gradFun g f (F.phi t x))) t := by
  let c := fun s : ℝ => F.phi s x
  have hc : ContMDiff 𝓘(ℝ, ℝ) 𝓘(ℝ, E) ∞ c :=
    F.phi_smooth.comp (contMDiff_id.prodMk contMDiff_const)
  have hfc : ContDiff ℝ ∞ ((f : N → ℝ) ∘ c) := contMDiff_iff_contDiff.mp (f.contMDiff.comp hc)
  have hd := (hfc.differentiable (by decide) t).hasDerivAt
  have hvelocity : mfderiv 𝓘(ℝ, ℝ) 𝓘(ℝ, E) c t 1 = gradFun g f (F.phi t x) := by
    rw [(F.phi_generator t x).mfderiv]
    change (1 : ℝ) • gradFun g f (F.phi t x) = _
    exact one_smul ℝ _
  have heq : deriv ((f : N → ℝ) ∘ c) t =
      g.inner (F.phi t x) (gradFun g f (F.phi t x)) (gradFun g f (F.phi t x)) := by
    rw [deriv_comp_eq_inner_grad_velocity g f.contMDiff hc]
    erw [hvelocity]
  rw [heq] at hd
  exact hd

end BryantVerification.EternalFlow

namespace BryantVerification.Symmetry
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Curvature
open DifferentialGeometry.Geometry.Operator
open DifferentialGeometry.PDE.RicciFlow.Perelman.KappaSolutions
open BryantVerification.UpstreamAdapter BryantVerification.EternalFlow
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace

variable {M : Type*} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M] [SigmaCompactSpace M]
  {g : SmoothRiemannianMetric (model 3) M} {f : C^∞⟮model 3, M; ℝ⟯} {kappa : ℝ}

theorem steady_potential_sublevel_compact (h : SteadyNoncollapsed3 g f kappa) (a : ℝ) :
    IsCompact {x : M | paperPotential f x ≤ a} := by
  classical
  let _ : ConnectedSpace M := h.connected
  let _ : NeZero (Module.finrank ℝ (Model 3)) := ⟨by simp [Model]⟩
  let _ : T2Space (TangentBundle (model 3) M) :=
    BryantVerification.GlobalRadialChart.tangentBundle_t2Space
  obtain ⟨p, _hpcrit, hpstrict, _hunique⟩ := steady_unique_potential_minimum h
  have hpmin (x : M) : paperPotential f p ≤ paperPotential f x := by
    by_cases hx : x = p
    · rw [hx]
    · exact (hpstrict x hx).le
  obtain ⟨C, hC, hid⟩ := hamilton_constant_positive h
  obtain ⟨D, _hD, hK, houtside⟩ := exists_compact_exceptional_ball_of_scalar_decay
    g h.complete p (steady_scalar_decay h p) (eps := C / 2) (by linarith)
  let K := riemannianClosedBallOf g p D
  let flow := steadyEternalRicciFlow g f h.complete h.steady
  let T := 2 * |a - paperPotential f p| / C + 1
  have hT : 0 < T := by dsimp [T]; positivity
  have hTalgebra : C / 2 * T = |a - paperPotential f p| + C / 2 := by
    dsimp [T]
    field_simp
  have hentry (x : M) (hx : paperPotential f x ≤ a) :
      ∃ t : ℝ, t ∈ Icc 0 T ∧ flow.phi t x ∈ K := by
    by_contra hnone
    have hout (t : ℝ) (ht : t ∈ Icc 0 T) : flow.phi t x ∉ K :=
      fun hy => hnone ⟨t, ht, hy⟩
    let P := fun t : ℝ => paperPotential f (flow.phi t x)
    have hc : ContMDiff 𝓘(ℝ, ℝ) (model 3) ∞ (fun t : ℝ => flow.phi t x) :=
      flow.phi_smooth.comp (contMDiff_id.prodMk contMDiff_const)
    have hP : ContDiff ℝ ∞ P :=
      contMDiff_iff_contDiff.mp ((paperPotential f).contMDiff.comp hc)
    have hderiv (t : ℝ) : HasDerivAt P
        (-g.inner (flow.phi t x) (gradFun g f (flow.phi t x)) (gradFun g f (flow.phi t x))) t :=
      (flow.potential_hasDerivAt x t).neg
    have hbound (t : ℝ) (ht : t ∈ interior (Icc 0 T)) : deriv P t ≤ -C / 2 := by
      rw [(hderiv t).deriv]
      have htime : t ∈ Icc 0 T := interior_subset ht
      have hR := houtside (flow.phi t x) (hout t htime)
      linarith [hid (flow.phi t x)]
    have hdrop := (convex_Icc (0 : ℝ) T).image_sub_le_mul_sub_of_deriv_le
      hP.continuous.continuousOn (hP.differentiable (by decide)).differentiableOn hbound
      0 (by simp [hT.le]) T (by simp [hT.le]) hT.le
    have hP0 : P 0 = paperPotential f x := by
      change paperPotential f (flow.phi 0 x) = _
      rw [flow.phi_zero]
      rfl
    have hlower := hpmin (flow.phi T x)
    change paperPotential f p ≤ P T at hlower
    rw [hP0] at hdrop
    have habs := le_abs_self (a - paperPotential f p)
    nlinarith
  let J := (Icc (0 : ℝ) T) ×ˢ K
  let A := fun z : ℝ × M => flow.phi (-z.1) z.2
  have hA : Continuous A :=
    flow.phi_smooth.continuous.comp (continuous_fst.neg.prodMk continuous_snd)
  have hcompact : IsCompact (A '' J) := (isCompact_Icc.prod hK).image hA
  have hsubset : {x : M | paperPotential f x ≤ a} ⊆ A '' J := by
    intro x hx
    obtain ⟨t, ht, hy⟩ := hentry x hx
    refine ⟨(t, flow.phi t x), ⟨ht, hy⟩, ?_⟩
    change flow.phi (-t) (flow.phi t x) = x
    rw [← flow.phi_symm t]
    exact (flow.phi t).symm_apply_apply x
  have hclosed : IsClosed {x : M | paperPotential f x ≤ a} :=
    isClosed_Iic.preimage (paperPotential f).contMDiff.continuous
  exact hcompact.of_isClosed_subset hclosed hsubset

theorem steady_potential_tendsto_cocompact_atTop (h : SteadyNoncollapsed3 g f kappa) :
    Tendsto (paperPotential f : M → ℝ) (cocompact M) atTop := by
  apply tendsto_atTop.mpr
  intro a
  apply Filter.mem_of_superset (steady_potential_sublevel_compact h a).compl_mem_cocompact
  intro x hx
  change ¬ paperPotential f x ≤ a at hx
  exact (lt_of_not_ge hx).le

theorem steady_potential_isProperMap (h : SteadyNoncollapsed3 g f kappa) :
    IsProperMap (paperPotential f : M → ℝ) := by
  rw [isProperMap_iff_tendsto_cocompact]
  exact ⟨(paperPotential f).contMDiff.continuous,
    (steady_potential_tendsto_cocompact_atTop h).trans atTop_le_cocompact⟩

end BryantVerification.Symmetry
