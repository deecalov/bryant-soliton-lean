import BryantSymmetry.KillingRigidity
import BryantSymmetry.ChartSolitonBridge
import BryantSymmetry.InvariantNormalChart

/-!
# The goal of the program from the approximate rotations

On a steady noncollapsed soliton in the setting of the goal (`RotationalSymmetryGoal`), the
hypothesis `ApproximateRotations` at the critical point (Part 56: the output of Proposition 3.2
of [Brendle, arXiv 1202.1264](https://arxiv.org/abs/1202.1264)) gives `RotationalConclusion`:

* the metric and the potential in normal coordinates at the critical point are invariant under
  the orthogonal group (Part 58);
* the potential satisfies the coordinate soliton equation of the accepted tree, and the
  coordinate Ricci tensor is the Ricci tensor of the library (Part 59), which is positive (it is
  the Hessian of the potential, positive by the accepted `steady_paperPotential_hessian_positive`);
* hence the global normal chart, the rotations and `RotationalConclusion` (Part 59,
  `rotationalConclusion_of_invariance`).
-/

noncomputable section
open Bundle Manifold Set Filter
open scoped Manifold Topology ContDiff
set_option backward.isDefEq.respectTransparency false
namespace BryantVerification.Symmetry
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Operator
open DifferentialGeometry.Geometry.Curvature
open BryantVerification.UpstreamAdapter BryantVerification.GlobalRadialChart
open BryantVerification.Killing
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace

variable {M : Type*} [MetricSpace M] [CompleteSpace M]
  [ChartedSpace (Model 3) M] [IsManifold (model 3) ∞ M]
  [RiemannianBundle (fun p : M => TangentSpace (model 3) p)]
  [IsContMDiffRiemannianBundle (model 3) ∞ (Model 3) (fun p : M => TangentSpace (model 3) p)]
  [IsRiemannianManifold (model 3) M] [SigmaCompactSpace M]

omit [CompleteSpace M] [IsRiemannianManifold (model 3) M] in
/-- The Ricci curvature at every point is positive in the coordinate form of the goal. -/
theorem steady_tip_ricci_positive {f : C^∞⟮model 3, M; ℝ⟯} {kappa : ℝ}
    (h : SteadyNoncollapsed3 (smoothMetric (N := 3) (M := M)) f kappa) (p : M) :
    0 < tensorEvaluation (riemannianRicciTensor (N := 3) p)
      (normalFrameEquiv p (Pi.single (0 : Fin 3) 1)) (normalFrameEquiv p (Pi.single (0 : Fin 3) 1)) := by
  rw [ChartBridge.riemannianRicciTensor_eval, ← paperPotential_hessian _ f h.steady]
  apply steady_paperPotential_hessian_positive h
  intro hv
  have h0 := (normalFrameEquiv (N := 3) p).injective
    (hv.trans (map_zero (normalFrameEquiv (N := 3) p)).symm)
  have h1 := congrFun h0 0
  simp at h1

/-- **`RotationalConclusion` from the approximate rotations at the critical point.** -/
theorem rotationalConclusion_of_approximate {f : C^∞⟮model 3, M; ℝ⟯} {kappa : ℝ}
    (h : SteadyNoncollapsed3 (smoothMetric (N := 3) (M := M)) f kappa) {p : M}
    (hp : mfderiv (model 3) 𝓘(ℝ, ℝ) (paperPotential f : M → ℝ) p = 0)
    (happ : ApproximateRotations (smoothMetric (N := 3) (M := M)) f p) :
    RotationalConclusion (f : M → ℝ) := by
  have : ConnectedSpace M := h.connected
  obtain ⟨hG, hV⟩ := normal_invariance_of_approximate h hp happ
  have hψ : IsOrthogonallyInvariantScalar (fun x => (f : M → ℝ) (framedNormalMap (N := 3) p x)) := by
    intro Q hQ x
    have h1 := hV Q hQ x
    change -f (framedNormalMap p (CartesianChart.orthoMap Q x)) = -f (framedNormalMap p x) at h1
    exact neg_inj.mp h1
  exact rotationalConclusion_of_invariance
    (ChartBridge.isSteadyGradientRicciSoliton_of_library h.steady) hG hψ
    (steady_tip_ricci_positive h p)

/-- **The goal of the program under the hypothesis `ApproximateRotations`** at the critical
point of every steady noncollapsed soliton. -/
theorem rotationalSymmetryGoal_of_approximate (f : C^∞⟮model 3, M; ℝ⟯) (kappa : ℝ)
    (happ : SteadyNoncollapsed3 (smoothMetric (N := 3) (M := M)) f kappa → ∀ p : M,
      mfderiv (model 3) 𝓘(ℝ, ℝ) (paperPotential f : M → ℝ) p = 0 →
        ApproximateRotations (smoothMetric (N := 3) (M := M)) f p) :
    RotationalSymmetryGoal f kappa := by
  intro h
  obtain ⟨p, hp, -, -⟩ := steady_unique_potential_minimum h
  exact rotationalConclusion_of_approximate h hp (happ h p hp)

end BryantVerification.Symmetry
