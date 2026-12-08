import BryantVerification.RadialPathIntegral
import BryantVerification.RadialSmoothImplicit
import Mathlib.Analysis.Calculus.ImplicitContDiff

/-! # A smooth integral equation for the local flow

Rescaling time to [-1,1] makes the path derivative at zero time exactly the
identity. Thus the implicit function theorem constructs a smooth germ of
solution paths without assuming smooth dependence of an ODE family.
-/

namespace BryantVerification

open Set Filter Metric
open scoped Topology ContDiff

set_option backward.isDefEq.respectTransparency false

variable {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E] [CompleteSpace E]

noncomputable def smoothPicardResidual (V : E → E) (hV : Continuous V)
    (q : (E × ℝ) × C(FlowPathDomain, E)) : C(FlowPathDomain, E) :=
  q.2 - ContinuousMap.const FlowPathDomain q.1.1 -
    q.1.2 • flowPathIntegral (pathComposition V hV q.2)

theorem smoothPicardResidual_contDiff {V : E → E} (hV : ContDiff ℝ ∞ V) :
    ContDiff ℝ ∞ (smoothPicardResidual V hV.continuous) := by
  have hconst : ContDiff ℝ ∞ (fun q : (E × ℝ) × C(FlowPathDomain, E) =>
      ContinuousMap.const FlowPathDomain q.1.1) := by
    have hproj : ContDiff ℝ ∞ (fun q : (E × ℝ) × C(FlowPathDomain, E) => q.1.1) :=
      contDiff_fst.fst
    simpa only [Function.comp_def] using!
      (ContinuousLinearMap.const ℝ (M := E) FlowPathDomain).contDiff.comp hproj
  have htime : ContDiff ℝ ∞ (fun q : (E × ℝ) × C(FlowPathDomain, E) => q.1.2) :=
    contDiff_fst.snd
  have hint : ContDiff ℝ ∞ (fun q : (E × ℝ) × C(FlowPathDomain, E) =>
      flowPathIntegral (pathComposition V hV.continuous q.2)) :=
    (flowPathIntegral (E := E)).contDiff.comp ((pathComposition_contDiff hV).comp contDiff_snd)
  exact (contDiff_snd.sub hconst).sub (htime.smul hint)

theorem smoothPicardResidual_at_zero {V : E → E} (hV : Continuous V) (x : E)
    (f : C(FlowPathDomain, E)) :
    smoothPicardResidual V hV ((x, 0), f) = f - ContinuousMap.const FlowPathDomain x := by
  simp only [smoothPicardResidual, zero_smul, sub_zero]

theorem smoothPicardResidual_path_derivative {V : E → E} (hV : ContDiff ℝ ∞ V) (x : E) :
    (fderiv ℝ (smoothPicardResidual V hV.continuous)
      ((x, 0), ContinuousMap.const FlowPathDomain x)).comp
      (ContinuousLinearMap.inr ℝ (E × ℝ) C(FlowPathDomain, E)) =
        ContinuousLinearMap.id ℝ C(FlowPathDomain, E) := by
  have hR := (smoothPicardResidual_contDiff hV).differentiable (by simp)
    ((x, 0), ContinuousMap.const FlowPathDomain x)
  have hcomp := hR.hasFDerivAt.comp (ContinuousMap.const FlowPathDomain x)
    ((hasFDerivAt_const (x, (0 : ℝ)) (ContinuousMap.const FlowPathDomain x)).prodMk
      (hasFDerivAt_id (ContinuousMap.const FlowPathDomain x)))
  have hsimple : HasFDerivAt
      (fun f : C(FlowPathDomain, E) => smoothPicardResidual V hV.continuous ((x, 0), f))
      (ContinuousLinearMap.id ℝ C(FlowPathDomain, E)) (ContinuousMap.const FlowPathDomain x) := by
    simpa only [smoothPicardResidual_at_zero, id_eq] using!
      (hasFDerivAt_id (ContinuousMap.const FlowPathDomain x)).sub_const
        (ContinuousMap.const FlowPathDomain x)
  exact hcomp.unique hsimple

theorem exists_smoothPicard_solution_germ {V : E → E} (hV : ContDiff ℝ ∞ V) (x : E) :
    ∃ Ψ : E × ℝ → C(FlowPathDomain, E),
      ContDiffAt ℝ ∞ Ψ (x, 0) ∧ Ψ (x, 0) = ContinuousMap.const FlowPathDomain x ∧
      ∀ᶠ q in 𝓝 (x, (0 : ℝ)), Ψ q = ContinuousMap.const FlowPathDomain q.1 +
        q.2 • flowPathIntegral (pathComposition V hV.continuous (Ψ q)) := by
  have hR := (smoothPicardResidual_contDiff hV).contDiffAt
    (x := ((x, (0 : ℝ)), ContinuousMap.const FlowPathDomain x))
  have hinv : ((fderiv ℝ (smoothPicardResidual V hV.continuous)
      ((x, 0), ContinuousMap.const FlowPathDomain x)).comp
      (ContinuousLinearMap.inr ℝ (E × ℝ) C(FlowPathDomain, E))).IsInvertible := by
    rw [smoothPicardResidual_path_derivative hV x]
    exact ContinuousLinearMap.IsInvertible.of_inverse
      (g := ContinuousLinearMap.id ℝ _) (by simp) (by simp)
  refine ⟨hR.implicitFunction (by simp) hinv,
    hR.contDiffAt_implicitFunction (by simp) hinv,
    hR.implicitFunction_apply_self (by simp) hinv, ?_⟩
  filter_upwards [hR.eventually_apply_implicitFunction (by simp) hinv] with q hq
  simp only [smoothPicardResidual, zero_smul, sub_self] at hq
  exact (sub_eq_iff_eq_add.mp (sub_eq_zero.mp hq)).trans (add_comm _ _)

theorem exists_smoothPicard_solution_neighborhood {V : E → E}
    (hV : ContDiff ℝ ∞ V) (x : E) :
    ∃ U : Set (E × ℝ), IsOpen U ∧ (x, 0) ∈ U ∧
      ∃ Ψ : E × ℝ → C(FlowPathDomain, E), ContDiffOn ℝ ∞ Ψ U ∧
        Ψ (x, 0) = ContinuousMap.const FlowPathDomain x ∧
        ∀ q ∈ U, Ψ q = ContinuousMap.const FlowPathDomain q.1 +
          q.2 • flowPathIntegral (pathComposition V hV.continuous (Ψ q)) := by
  have hinv : ((fderiv ℝ (smoothPicardResidual V hV.continuous)
      ((x, 0), ContinuousMap.const FlowPathDomain x)).comp
      (ContinuousLinearMap.inr ℝ (E × ℝ) C(FlowPathDomain, E))).IsInvertible := by
    rw [smoothPicardResidual_path_derivative hV x]
    exact ContinuousLinearMap.IsInvertible.of_inverse
      (g := ContinuousLinearMap.id ℝ _) (by simp) (by simp)
  obtain ⟨U, hU, hu, Ψ, hΨ, hzero, heq⟩ := exists_contDiffOn_implicit_solution
    (smoothPicardResidual_contDiff hV) ((x, 0), ContinuousMap.const FlowPathDomain x) hinv
  refine ⟨U, hU, hu, Ψ, hΨ, hzero, ?_⟩
  intro q hq
  have h := heq q hq
  simp only [smoothPicardResidual, zero_smul, sub_self] at h
  exact (sub_eq_iff_eq_add.mp (sub_eq_zero.mp h)).trans (add_comm _ _)

theorem smoothPicard_path_initial {V : E → E} (hV : Continuous V)
    {x : E} {τ : ℝ} {f : C(FlowPathDomain, E)}
    (heq : f = ContinuousMap.const FlowPathDomain x +
      τ • flowPathIntegral (pathComposition V hV f)) :
    flowPathExtend f 0 = x := by
  have h := congrArg (fun g : C(FlowPathDomain, E) => g ⟨0, by norm_num⟩) heq
  simpa only [ContinuousMap.add_apply, ContinuousMap.const_apply, ContinuousMap.smul_apply,
    flowPathIntegral_zero, smul_zero, add_zero, flowPathExtend, projIcc_of_mem (by norm_num)
      (show (0 : ℝ) ∈ Icc (-1) 1 by norm_num)] using h

theorem smoothPicard_path_hasDerivAt {V : E → E} (hV : Continuous V)
    {x : E} {τ : ℝ} {f : C(FlowPathDomain, E)}
    (heq : f = ContinuousMap.const FlowPathDomain x +
      τ • flowPathIntegral (pathComposition V hV f)) {s : ℝ}
    (hs : s ∈ Ioo (-1 : ℝ) 1) :
    HasDerivAt (flowPathExtend f) (τ • V (flowPathExtend f s)) s := by
  have hd := ((flowPathIntegral_hasDerivAt (pathComposition V hV f) s).const_smul τ).const_add x
  have hsame : flowPathExtend f =ᶠ[𝓝 s]
      (fun r => x + τ • ∫ t in (0 : ℝ)..r, flowPathExtend (pathComposition V hV f) t) := by
    filter_upwards [isOpen_Ioo.mem_nhds hs] with r hr
    have hr' : r ∈ Icc (-1 : ℝ) 1 := ⟨hr.1.le, hr.2.le⟩
    have h := congrArg (fun g : C(FlowPathDomain, E) => g ⟨r, hr'⟩) heq
    simpa only [ContinuousMap.add_apply, ContinuousMap.const_apply, ContinuousMap.smul_apply,
      flowPathIntegral_apply, flowPathExtend, projIcc_of_mem (by norm_num) hr'] using h
  exact hd.congr_of_eventuallyEq hsame

end BryantVerification
