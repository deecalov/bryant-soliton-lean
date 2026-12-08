import BryantSymmetry.SolitonVectorEvolution

noncomputable section
open Bundle Manifold Set Filter
open scoped Manifold ContDiff Topology
namespace BryantVerification.VectorTransport
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Connection
open DifferentialGeometry.Geometry.Operator DifferentialGeometry.Geometry.Curvature
open DifferentialGeometry.Geometry.Riemannian.CovariantDerivativeAlong
open DifferentialGeometry.Geometry.Riemannian.AlongCurve
open DifferentialGeometry.Geometry.Riemannian.Variation
open BryantVerification.UpstreamAdapter BryantVerification.Symmetry
open BryantVerification.Killing BryantVerification.EternalFlow
set_option maxHeartbeats 2400000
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

omit [T2Space M] in
theorem soliton_covDerivAlong_time_shift (g : SmoothRiemannianMetric (model 3) M)
    (γ : ℝ → M) (V : ∀ s, TangentSpace (model 3) (γ s)) (c t : ℝ) :
    covDerivAlong g (fun s => γ (c+s)) (fun s => V (c+s)) t =
      covDerivAlong g γ V (c+t) := by
  have hrep : chartRepAt (I := model 3) (fun s => γ (c+s)) (fun s => V (c+s)) t =
      (fun s => chartRepAt (I := model 3) γ V (c+t) (c+s)) := rfl
  have hcurve : chartCurve (I := model 3) (γ (c+t)) (fun s => γ (c+s)) =
      (fun s => chartCurve (I := model 3) (γ (c+t)) γ (c+s)) := rfl
  rw [covDerivAlong_def, covDerivAlong_def]
  congr 1
  rw [chartCovDerivAlong_def, chartCovDerivAlong_def, hrep, hcurve,
    deriv_comp_const_add (chartRepAt (I := model 3) γ V (c+t)) c t,
    deriv_comp_const_add (chartCurve (I := model 3) (γ (c+t)) γ) c t]

theorem soliton_differential_variation_all_time (flow : EternalRicciFlow g f)
    (x : M) (v : TangentSpace (model 3) x) (t : ℝ) :
    covDerivAlong g (fun s => flow.phi s x)
      (fun s => mfderiv (model 3) (model 3) (flow.phi s) x v) t =
      -LeviCivita g (potentialGradientSection g f) (flow.phi t x)
        (mfderiv (model 3) (model 3) (flow.phi t) x v) := by
  let c := t-1
  let Φ : ℝ → (M ≃ₘ⟮model 3,model 3⟯ M) := fun s => flow.phi (c+s)
  have hc : c+1=t := by dsimp [c]; ring
  have hode : ∀ y : M, ∀ s ∈ Ioo (0:ℝ) 2,
      HasMFDerivWithinAt 𝓘(ℝ) (model 3) (fun u : ℝ => Φ u y) (Ici 0) s
        ((tangentSpaceModelContinuousLinearEquiv (I := 𝓘(ℝ)) s).toContinuousLinearMap.smulRight
          (-(potentialGradientSection g f (Φ s y)))) := by
    intro y s _hs
    have hn : -(potentialGradientSection g f (Φ s y))=gradFun g f (Φ s y) := by
      change -(gradFun g (paperPotential f) (Φ s y))=_
      rw [paperPotential_gradient,neg_neg]
    rw [hn]
    have hlin := HasFDerivAt.hasMFDerivAt_model (((hasDerivAt_id s).const_add c).hasFDerivAt)
    have hcomp := (flow.phi_generator (c+s) y).comp s hlin
    convert hcomp.hasMFDerivWithinAt using 1
    · rfl
    · apply ContinuousLinearMap.ext
      intro a
      change (tangentSpaceModelContinuousLinearEquiv (I := 𝓘(ℝ)) s a) •
          gradFun g f (flow.phi (c+s) y) =
        ((tangentSpaceModelContinuousLinearEquiv (I := 𝓘(ℝ)) s a)*1) •
          gradFun g f (flow.phi (c+s) y)
      rw [mul_one]
  have hjoint : ContMDiff (𝓘(ℝ).prod (model 3)) (model 3) ∞
      (fun q : ℝ × M => Φ q.1 q.2) := by
    exact flow.phi_smooth.comp
      ((contMDiff_const.add contMDiff_fst).prodMk contMDiff_snd)
  have hh := flow_cov_variation g (fun _ => potentialGradientSection g f) 2 Φ
    hode hjoint.contMDiffOn 1 (by constructor <;> norm_num) x v
  change covDerivAlong g (fun s => flow.phi (c+s) x)
      (fun s => mfderiv (model 3) (model 3) (flow.phi (c+s)) x v) 1 = _ at hh
  rw [soliton_covDerivAlong_time_shift g (fun s => flow.phi s x)
    (fun s => mfderiv (model 3) (model 3) (flow.phi s) x v) c 1, hc] at hh
  have hΦ : Φ 1 = flow.phi t := congrArg flow.phi hc
  rw [hΦ] at hh
  exact hh

end BryantVerification.VectorTransport
