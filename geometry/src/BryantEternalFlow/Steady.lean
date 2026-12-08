import BryantEternalFlow.Defs
import DifferentialGeometry.Analysis.ODE.Flow.Complete

/-! # Every complete steady soliton gives an actual eternal Ricci flow -/

noncomputable section
open Bundle Manifold Set
open scoped Manifold ContDiff Topology

namespace BryantVerification.EternalFlow

open DifferentialGeometry
open DifferentialGeometry.Geometry
open DifferentialGeometry.Geometry.Connection
open DifferentialGeometry.Geometry.Curvature
open DifferentialGeometry.Geometry.Operator
open DifferentialGeometry.PDE.RicciFlow
open DifferentialGeometry.PDE.RicciFlow.Soliton
open DifferentialGeometry.Analysis.ODE

set_option backward.isDefEq.respectTransparency false

attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace

variable {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]
  [FiniteDimensional ℝ E]
  {H : Type*} [TopologicalSpace H] {I : ModelWithCorners ℝ E H} [I.Boundaryless]
  {M : Type*} [TopologicalSpace M] [ChartedSpace H M] [IsManifold I ∞ M]
  [T2Space M] [T2Space (TangentBundle I M)] [SigmaCompactSpace M] [ConnectedSpace M]

theorem steady_time (t : ℝ) : t ∈ canonicalTimeDomain 0 := by
  simp [canonicalTimeDomain]

variable (g : SmoothRiemannianMetric I M) (f : C^∞⟮I, M; ℝ⟯)
  (hc : RiemannianMetricComplete (I := I) g)
  (hs : gradientRicciSoliton (I := I) g f 0)

def steadyPhi (t : ℝ) : M ≃ₘ⟮I, I⟯ M :=
  canonicalFlowDiffeomorph g f 0 hc hs t

def steadyMetric (t : ℝ) : SmoothRiemannianMetric I M :=
  canonicalMetricFamily g f 0 hc hs t

theorem steadyPhi_apply (t : ℝ) (x : M) :
    steadyPhi g f hc hs t x = canonicalFlowMap g f 0 hc hs t x :=
  canonicalFlowDiffeomorph_apply g f 0 hc hs t x

theorem steadyPhi_zero : steadyPhi g f hc hs 0 = _root_.Diffeomorph.refl I M ∞ :=
  canonicalFlowDiffeomorph_zero g f 0 hc hs

theorem steadyPhi_symm (t : ℝ) : (steadyPhi g f hc hs t).symm = steadyPhi g f hc hs (-t) := by
  apply _root_.Diffeomorph.ext
  intro x
  exact (canonicalFlowDiffeomorph_symm_apply g f 0 hc hs t x).trans
    (canonicalFlowDiffeomorph_apply g f 0 hc hs (-t) x).symm

theorem steadyPhi_add (s t : ℝ) :
    steadyPhi g f hc hs (s + t) = (steadyPhi g f hc hs s).trans (steadyPhi g f hc hs t) := by
  apply _root_.Diffeomorph.ext
  intro x
  change steadyPhi g f hc hs (s + t) x = steadyPhi g f hc hs t (steadyPhi g f hc hs s x)
  rw [steadyPhi_apply, steadyPhi_apply, steadyPhi_apply]
  unfold canonicalFlowMap
  exact curveAt_add _ ((gradFun_contMDiff_total_section g f.contMDiff).of_le
    (by norm_num : (1 : ℕ∞ω) ≤ ∞)) _ x s t

theorem steadyPhi_smooth :
    ContMDiff (𝓘(ℝ, ℝ).prod I) I ∞ (fun q : ℝ × M => steadyPhi g f hc hs q.1 q.2) := by
  have hphi : (fun q : ℝ × M => steadyPhi g f hc hs q.1 q.2) =
      fun q => canonicalFlowMap g f 0 hc hs q.1 q.2 := by
    funext q
    exact steadyPhi_apply g f hc hs q.1 q.2
  rw [hphi]
  rintro ⟨t, x⟩
  have hparam : canonicalFlowParameter 0 = id := by funext s; simp [canonicalFlowParameter]
  simpa only [hparam, id_eq] using
    canonicalFlowMap_contMDiffAt g f 0 hc hs (steady_time t) x

theorem steadyPhi_generator (t : ℝ) (x : M) :
    HasMFDerivAt 𝓘(ℝ, ℝ) I (fun s : ℝ => steadyPhi g f hc hs s x) t
      ((1 : ℝ →L[ℝ] ℝ).smulRight (gradFun (I := I) g f (steadyPhi g f hc hs t x))) := by
  have hphi : (fun s : ℝ => steadyPhi g f hc hs s x) =
      fun s => canonicalFlowMap g f 0 hc hs s x := by
    funext s
    exact steadyPhi_apply g f hc hs s x
  rw [hphi, steadyPhi_apply]
  unfold canonicalFlowMap
  exact curveAt_integralCurve _ _ x t

theorem steadyMetric_pullback (t : ℝ) :
    steadyMetric g f hc hs t = DifferentialGeometry.Diffeomorph.pullbackMetric g (steadyPhi g f hc hs t) := by
  have hscale (h : (0 : ℝ) < 1) : scaleMetric (I := I) 1 h g = g := by
    apply SmoothRiemannianMetric.ext_inner
    intro x v w
    simp only [scaleMetric_inner, one_mul]
  rw [steadyMetric, canonicalMetricFamily_eq g f 0 hc hs (steady_time t)]
  simp only [canonicalMetric, zero_mul, sub_zero, canonicalFlowParameter_of_zero, hscale, steadyPhi]

theorem steadyMetric_equation (t : ℝ) (x : M) (v w : TangentSpace I x) :
    HasDerivAt (fun s => (steadyMetric g f hc hs s).inner x v w)
      ((-2 : ℝ) * ricciTensor (I := I) (steadyMetric g f hc hs t) x v w) t :=
  canonicalMetricFamily_ricciFlow g f 0 hc hs (steady_time t) x v w

theorem steadyMetric_zero : steadyMetric g f hc hs 0 = g :=
  canonicalMetricFamily_zero g f 0 hc hs

variable [CompleteSpace E]

def steadyEternalRicciFlow : EternalRicciFlow g f where
  solution := canonicalSolutionOn g f 0 hc hs eternalTime
  isSolution := canonicalSolutionOn_isSolutionOn g f 0 hc hs eternalTime
    (fun t _ => steady_time t)
  initial := steadyMetric_zero g f hc hs
  phi := steadyPhi g f hc hs
  phi_zero := steadyPhi_zero g f hc hs
  phi_add := steadyPhi_add g f hc hs
  phi_symm := steadyPhi_symm g f hc hs
  phi_smooth := steadyPhi_smooth g f hc hs
  phi_generator := steadyPhi_generator g f hc hs
  metric_pullback := steadyMetric_pullback g f hc hs
  equation := steadyMetric_equation g f hc hs
  sigmaCompact := inferInstance
  complete := fun t => canonicalSolutionOn_complete g f 0 hc hs eternalTime
    (fun s _ => steady_time s) (mem_univ t)

end BryantVerification.EternalFlow
