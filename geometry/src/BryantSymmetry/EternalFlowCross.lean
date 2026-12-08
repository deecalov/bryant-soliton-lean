import BryantEternalFlow.Defs
import DifferentialGeometry.Geometry.Flow.RicciFlow.Compactness.Solutions.Pullback
import DifferentialGeometry.Geometry.Operator.GradientPullback

noncomputable section
set_option autoImplicit false
open Bundle Manifold Set
open scoped Manifold ContDiff
namespace BryantVerification.EternalFlow
open DifferentialGeometry DifferentialGeometry.Geometry.Operator
open DifferentialGeometry.Geometry.Curvature DifferentialGeometry.CheegerGromovCompactness
open DifferentialGeometry.PDE.RicciFlow
set_option maxHeartbeats 2400000
set_option backward.isDefEq.respectTransparency false
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace
variable {E F : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]
  [FiniteDimensional ℝ E] [CompleteSpace E]
  [NormedAddCommGroup F] [NormedSpace ℝ F] [FiniteDimensional ℝ F] [CompleteSpace F]
  {H G : Type*} [TopologicalSpace H] [TopologicalSpace G]
  {I : ModelWithCorners ℝ E H} {J : ModelWithCorners ℝ F G} [I.Boundaryless] [J.Boundaryless]
  {M N : Type*} [TopologicalSpace M] [ChartedSpace H M] [IsManifold I ∞ M] [T2Space M]
  [TopologicalSpace N] [ChartedSpace G N] [IsManifold J ∞ N] [T2Space N]
  [SigmaCompactSpace M]

/-- Change the model of one and the same eternal flow. The flow is conjugated,
rather than selected again by an existence theorem. -/
def EternalRicciFlow.pullbackCross {g : SmoothRiemannianMetric J N} {f : C^∞⟮J,N;ℝ⟯}
    (flow : EternalRicciFlow g f) (D : M ≃ₘ⟮I,J⟯ N) :
    EternalRicciFlow (Diffeomorph.pullbackMetricCross g D) (f.comp D.toContMDiffMap) where
  solution := flow.solution.pullback D
  isSolution := flow.isSolution.pullback flow.solution D
  initial := by change Diffeomorph.pullbackMetricCross _ D = _; rw [flow.initial]
  phi := fun t => (D.trans (flow.phi t)).trans D.symm
  phi_zero := by ext x; simp [flow.phi_zero]
  phi_add := by intro s t; ext x; simp [flow.phi_add]
  phi_symm := by intro t; ext x; simp [flow.phi_symm]; rfl
  phi_smooth := D.symm.contMDiff.comp
    (flow.phi_smooth.comp (contMDiff_fst.prodMk (D.contMDiff.comp contMDiff_snd)))
  phi_generator := by
    intro t x
    have hd := (D.symm.contMDiff.mdifferentiableAt (by simp)).hasMFDerivAt.comp t (flow.phi_generator t (D x))
    have hg := mfderiv_gradientFun_eq_of_pullback_inner (Diffeomorph.pullbackMetricCross g D) g
      D (D.symm (flow.phi t (D x))) (D.contMDiff.mdifferentiableAt (by simp))
      (Diffeomorph.pullbackMetricCross_inner g D _) 
      (D.mfderivToContinuousLinearEquiv (by simp : (∞ : WithTop ℕ∞) ≠ 0) _).surjective f
      (f.contMDiff.mdifferentiable (by simp) _)
    convert hd using 1
    · rfl
    · apply ContinuousLinearMap.ext
      intro a
      change a • gradFun (Diffeomorph.pullbackMetricCross g D) (f.comp D.toContMDiffMap)
        (D.symm (flow.phi t (D x))) =
        mfderiv J I D.symm (flow.phi t (D x)) (a • gradFun g f (flow.phi t (D x)))
      rw [map_smul]
      apply (D.mfderivToContinuousLinearEquiv (by simp : (∞ : WithTop ℕ∞) ≠ 0) _).injective
      change mfderiv I J D _ _ = mfderiv I J D _ _
      rw [map_smul,map_smul]
      change a • mfderiv I J D _ (gradientFun _ (f ∘ D) _) = _
      rw [hg]
      have hid : (D : M → N) ∘ D.symm = id := funext D.apply_symm_apply
      have hchain := mfderiv_comp (flow.phi t (D x))
        (D.contMDiff.mdifferentiableAt (by simp))
        (D.symm.contMDiff.mdifferentiableAt (by simp))
      rw [hid,mfderiv_id] at hchain
      have hc : mfderiv I J D (D.symm (flow.phi t (D x)))
          (mfderiv J I D.symm (flow.phi t (D x)) (gradFun g f (flow.phi t (D x)))) =
          gradFun g f (flow.phi t (D x)) :=
        (congrArg (fun L : TangentSpace J (flow.phi t (D x)) →L[ℝ] _ =>
          L (gradFun g f (flow.phi t (D x)))) hchain).symm
      rw [hc]
      exact congrArg (fun y => a • gradientFun g f y) (D.apply_symm_apply _)
  metric_pullback := by
    intro t
    change Diffeomorph.pullbackMetricCross (flow.solution.base.metric t) D = _
    rw [flow.metric_pullback,← Diffeomorph.pullbackMetricCross_eq_pullbackMetric,
      ← Diffeomorph.pullbackMetricCross_eq_pullbackMetric,
      Diffeomorph.pullbackMetricCross_trans,Diffeomorph.pullbackMetricCross_trans]
    congr 1
    ext x
    simp
  equation := by
    intro t x v w
    change HasDerivAt (fun s => (Diffeomorph.pullbackMetricCross (flow.solution.base.metric s) D).inner x v w)
      (-2*ricciTensor (Diffeomorph.pullbackMetricCross (flow.solution.base.metric t) D) x v w) t
    simp only [Diffeomorph.pullbackMetricCross_inner,ricciTensor_cross]
    exact flow.equation t (D x) _ _
  sigmaCompact := inferInstance
  complete := by
    let : SigmaCompactSpace N := flow.sigmaCompact
    intro t
    exact RiemannianMetricComplete.pullbackCross _ D (flow.complete t)

end BryantVerification.EternalFlow
