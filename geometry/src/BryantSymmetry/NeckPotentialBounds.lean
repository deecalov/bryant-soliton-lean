import BryantSymmetry.ScalarPotentialComparison
import BryantSymmetry.CylindricalGradient

noncomputable section
open Bundle Manifold Set Filter
open scoped Manifold ContDiff Topology
set_option backward.isDefEq.respectTransparency false
set_option maxHeartbeats 1200000

namespace BryantVerification.Symmetry
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Operator
open DifferentialGeometry.Geometry.Curvature DifferentialGeometry.Geometry.Metric
open DifferentialGeometry.CheegerGromovCompactness
open DifferentialGeometry.PDE.RicciFlow.Perelman.KappaSolutions
open BryantVerification.UpstreamAdapter BryantVerification.CylinderGradient BryantVerification.Killing
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace

variable {M : Type*} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M] [SigmaCompactSpace M]
  {g : SmoothRiemannianMetric (model 3) M} {f : C^∞⟮model 3, M; ℝ⟯} {kappa : ℝ}
attribute [local instance] r17ThreeCharted r17Three_isManifold r17ThreeTangentT2

/-- An explicit finite estimate in each actual cylindrical neck. The left side
is the squared norm in the reference cylinder metric. The neck parameter ε is
independent of u; no unproved polynomial rate for ε(u) is asserted. -/
theorem steady_cylindrical_gradient_potential_estimate (h : SteadyNoncollapsed3 g f kappa) :
    ∃ p₀ : M, (∀ x : M, 1 ≤ shiftedPotential f p₀ x) ∧
      ∃ C B : ℝ, 0 < C ∧ 0 < B ∧
      (∀ x : M, metricScalarAt g x +
        g.inner x (gradFun g (paperPotential f) x) (gradFun g (paperPotential f) x) = C) ∧
      ∀ ε : ℝ, 0 < ε → ε ≤ 1 / 10000 → ∃ A : ℝ, ∀ p : M,
        A ≤ paperPotential f p → ∃ mark : SpatialNeckSphere,
        ∃ V : SpatialNeckWitness (r17ThreeMetric g) mark p ε,
        ∃ σ : ℝ, (σ = 1 ∨ σ = -1) ∧ ∀ x ∈ spatialNeckClosedCore ε,
          (unitCylinderMetric.restrictOpen (spatialNeckBuffer ε)).inner x
            (neckPotentialGradient V (threePaperPotential f) C x -
              σ • restrictedCylinderAxis (spatialNeckBuffer ε) x)
            (neckPotentialGradient V (threePaperPotential f) C x -
              σ • restrictedCylinderAxis (spatialNeckBuffer ε) x) ≤
          B / shiftedPotential f p₀ p + 5186 * ε := by
  obtain ⟨p₀, a, b, _ha, hb, hu, hcomp⟩ := steady_scalar_potential_comparison h
  obtain ⟨C, η, hC, hη, hid, hneck⟩ := steady_cylindrical_gradient_estimate h
  let B := (2 + 8 * η) * b / C
  have hfactor : 0 ≤ 2 + 8 * η := by linarith
  refine ⟨p₀, hu, C, B, hC, by dsimp [B]; positivity, hid, fun ε hε hεsmall => ?_⟩
  obtain ⟨A, hA⟩ := hneck ε hε hεsmall
  refine ⟨A, fun p hp => ?_⟩
  obtain ⟨mark, V, σ, hσ, he⟩ := hA p hp
  refine ⟨mark, V, σ, hσ, fun x hx => (he x hx).trans ?_⟩
  have hm := div_le_div_of_nonneg_right
    (mul_le_mul_of_nonneg_left (hcomp p).2 hfactor) hC.le
  have hbnd : (2 + 8 * η) * metricScalarAt g p / C ≤ B / shiftedPotential f p₀ p :=
    hm.trans_eq (by dsimp [B]; ring)
  linarith

end BryantVerification.Symmetry
