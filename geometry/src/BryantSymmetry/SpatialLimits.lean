import BryantSymmetry.EuclideanTopology
import DifferentialGeometry.Geometry.Flow.RicciFlow.Perelman.KappaSolutions.TerminalNormalizedNeckLimit

/-! Pointed limits of the steady flow along sequences of points.

The steady flow, seen through the Euclidean charts of `ThreeModel`, is an ancient
kappa solution pointed at any point (`steady_three_kappa`). Rescaling it
parabolically by the scalar curvature at `xᵢ` and pointing it at `xᵢ` gives the
upstream sequence `terminalCurvatureNormalizedFlowSeq`.

1. `steady_normalized_subsequence_limit`: for an arbitrary sequence `xᵢ`, a
   subsequence converges smoothly (pointed Cheeger-Gromov-Hamilton maps, metric
   comparison on compact sets and time intervals `[a,b] ⊆ (-∞,0]`) to an ancient
   kappa solution with scalar curvature `1` at its base point.
2. `steady_conditional_cylinder_limit`: if `d(p,xᵢ) → ∞` and
   `√R(xᵢ) d(p,xᵢ) → ∞` (distances and curvature of the original metric `g`),
   the limit is the shrinking round cylinder of scalar curvature one at time zero,
   and the `xᵢ` are eventually centres of strong and spatial necks.

The second hypothesis is the condition of the conditional node; proving it for
every escaping sequence is a separate step. -/
noncomputable section
open Bundle Manifold Set Filter
open scoped Manifold ContDiff Topology

universe u

namespace BryantVerification.Symmetry
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Curvature
open DifferentialGeometry.CheegerGromovCompactness
open DifferentialGeometry.PDE.RicciFlow.Perelman.CanonicalNeighborhood
open DifferentialGeometry.PDE.RicciFlow.Perelman.CanonicalNeighborhood.FiniteHorn
open DifferentialGeometry.PDE.RicciFlow.Perelman.KappaSolutions
open DifferentialGeometry.PDE.RicciFlow.Surgery.Topology
open BryantVerification.UpstreamAdapter

attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace

variable {M : Type u} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M] [SigmaCompactSpace M]
  {g : SmoothRiemannianMetric (model 3) M} {f : C^∞⟮model 3, M; ℝ⟯} {kappa : ℝ}

attribute [local instance] r17ThreeCharted r17Three_isManifold r17ThreeTangentT2
attribute [local instance] PointedFlowData.topology PointedFlowData.charted
  PointedFlowData.smooth PointedFlowData.t2 PointedFlowData.sigmaCompact

/-- The steady flow on the Euclidean charts, pointed at `p`. -/
abbrev steadyPointed (h : SteadyNoncollapsed3 g f kappa) (p : M) :
    PointedFlowData.{u, 0, 0} (𝓡 3) ancientTimeInterval :=
  modelPointedFlow (r17ThreeFlow h) p

theorem steadyPointed_metric_zero (h : SteadyNoncollapsed3 g f kappa) (p : M) :
    (steadyPointed h p).S.base.metric 0 = r17ThreeMetric g :=
  (r17ThreeFlow h).initial

theorem steadyPointed_edist (h : SteadyNoncollapsed3 g f kappa) (p y z : M) :
    riemannianEDistOf ((steadyPointed h p).S.base.metric 0) y z = riemannianEDistOf g y z := by
  rw [steadyPointed_metric_zero]
  exact DifferentialGeometry.riemannianEDistOf_pullbackMetricCross g (r17ThreeEquiv M) y z

theorem steadyPointed_scalar (h : SteadyNoncollapsed3 g f kappa) (p z : M) :
    (steadyPointed h p).S.scalar 0 z = metricScalarAt g z := by
  change metricScalarAt ((steadyPointed h p).S.base.metric 0) z = _
  rw [steadyPointed_metric_zero]
  exact r17ThreeMetric_scalar z

theorem steadyPointed_scalar_pos (h : SteadyNoncollapsed3 g f kappa) (p z : M) :
    0 < (steadyPointed h p).S.scalar 0 z :=
  ancientKappa_scalar_pos _ (steady_three_kappa h p) le_rfl z

/-- The steady flow is an ancient kappa solution in the sense used by the upstream
fixed-kappa compactness theory. -/
theorem steadyPointed_klim (h : SteadyNoncollapsed3 g f kappa) (p : M) :
    KLim kappa (steadyPointed h p) :=
  ancientKappaThree_toKLim _ (steady_three_kappa h p) (by simp)

/-- The parabolic rescaling of the steady flow by `R(xᵢ)`, pointed at `xᵢ`. -/
abbrev steadyNormalizedSeq (h : SteadyNoncollapsed3 g f kappa) (p : M) (x : ℕ → M) :
    PointedFlowSeq.{u, 0, 0} (I := 𝓡 3) :=
  terminalCurvatureNormalizedFlowSeq (steadyPointed h p) (steadyPointed_klim h p) x
    (fun i => steadyPointed_scalar_pos h p (x i))

theorem steadyNormalizedSeq_basepoint (h : SteadyNoncollapsed3 g f kappa) (p : M) (x : ℕ → M)
    (i : ℕ) : ((steadyNormalizedSeq h p x).term i).basepoint = x i := rfl

theorem steadyNormalizedSeq_metric_zero (h : SteadyNoncollapsed3 g f kappa) (p : M)
    (x : ℕ → M) (i : ℕ) :
    (((steadyNormalizedSeq h p x).atZero (I := 𝓡 3)).obj i).metric =
      scaleMetric ((steadyPointed h p).S.scalar 0 (x i)) (steadyPointed_scalar_pos h p (x i))
        (r17ThreeMetric g) := by
  rw [terminalCurvatureNormalizedFlowSeq_metric, steadyPointed_metric_zero]

/-- Smooth pointed limits along an arbitrary sequence of points. -/
theorem steady_normalized_subsequence_limit (h : SteadyNoncollapsed3 g f kappa) (p : M)
    (x : ℕ → M) :
    let Y := steadyNormalizedSeq h p x
    ∃ (L : PointedFlowData.{u, 0, 0} (𝓡 3) ancientTimeInterval) (phi : ℕ → ℕ),
      StrictMono phi ∧
      ∃ Phi : PointedCGHMaps Y (L.atTime 0) phi,
        IsAncientKappaSolution kappa L ∧ PointedFlowScalarAtBase L 1 ∧ KLim kappa L ∧
        (∀ a b : ℝ, a ≤ b → b ≤ 0 → ∀ K : Set L.M, IsCompact K →
          ∀ order : ℕ, ∀ ε : ℝ, 0 < ε → ∀ᶠ i in atTop,
            Nonempty (MetricComparisonOn
              (fun t => L.S.base.metric t) (fun t => (Y.term (phi i)).S.base.metric t)
              (Phi.map i) K (Icc a b) order ε)) := by
  intro Y
  let F := steadyPointed h p
  have hF := steady_three_kappa h p
  have hQ : ∀ i, 0 < F.S.scalar 0 (x i) := fun i => steadyPointed_scalar_pos h p (x i)
  have hterms (i : ℕ) : IsAncientKappaSolution kappa (Y.term i) :=
    isAncientKappaSolution_curvatureNormalizedFlow F hF 0 (F.S.scalar 0 (x i))
      (hQ i) (by simp) (x i) rfl
  have hbase : ∀ i, PointedFlowScalarAtBase (Y.term i) 1 :=
    terminalCurvatureNormalizedFlowSeq_scalar_base F (steadyPointed_klim h p) x hQ
  obtain ⟨L, phi, hphi, Phi, hL, hLbase, hKL, _hconv, hcmp⟩ :=
    exists_ancientKappa_fixed_kappa_compactness (fun i => Y.term i) hterms hbase
  exact ⟨L, phi, hphi, Phi, hL, hLbase, hKL, hcmp⟩

/-- Conditional spatial limits: along a sequence with `d(p,xᵢ) → ∞` and
`√R(xᵢ) d(p,xᵢ) → ∞` the normalized steady flows subconverge to the shrinking round
cylinder, and the `xᵢ` are eventually strong and spatial neck centres. -/
theorem steady_conditional_cylinder_limit (h : SteadyNoncollapsed3 g f kappa) (p : M)
    (x : ℕ → M)
    (hescape : Tendsto (fun i => (riemannianEDistOf g p (x i)).toReal) atTop atTop)
    (hscaled : Tendsto (fun i => Real.sqrt (metricScalarAt g (x i)) *
      (riemannianEDistOf g p (x i)).toReal) atTop atTop) :
    let F := steadyPointed h p
    let Y := steadyNormalizedSeq h p x
    ∃ (L : PointedFlowData.{u, 0, 0} (𝓡 3) ancientTimeInterval) (phi : ℕ → ℕ),
      StrictMono phi ∧
      ∃ Phi : PointedCGHMaps Y (L.atTime 0) phi,
        IsAncientKappaSolution kappa L ∧ PointedFlowScalarAtBase L 1 ∧
        (∀ a b : ℝ, a ≤ b → b ≤ 0 → ∀ K : Set L.M, IsCompact K → ∀ order : ℕ,
          ∀ delta : ℝ, 0 < delta → ∀ᶠ i in atTop,
            Nonempty (MetricComparisonOn L.S.base.metric (Y.term (phi i)).S.base.metric
              (Phi.map i) K (Icc a b) order delta)) ∧
        ∃ (mark : SpatialNeckSphere)
          (e : SpatialNeckCylinder ≃ₘ⟮SpatialNeckCylinderModel, I3⟯ L.M),
          e (mark, 0) = L.basepoint ∧
          (∀ s : ℝ, ∀ hs : s ≤ 0, Diffeomorph.pullbackMetricCross (L.S.base.metric s) e =
            scalarOneShrinkingCylinderMetric s (hs.trans_lt (by norm_num))) ∧
          ∀ epsilon eta : ℝ, 0 < epsilon → epsilon < 1 → 0 < eta → ∀ᶠ i in atTop,
            ∃ W : StrongNeckWitness F.S mark (x (phi i)) 0 epsilon,
              ∃ V : SpatialNeckWitness (F.S.base.metric 0) mark (x (phi i)) eta,
                (∀ z : spatialNeckBuffer epsilon,
                  W.embedding z = Phi.map i (e (z : SpatialNeckCylinder))) ∧
                (∀ z : spatialNeckBuffer eta, V.embedding z = Phi.map i
                  (e (cylinderAxialScale (Real.sqrt 2) (by positivity) (z : SpatialNeckCylinder)))) ∧
                W.embedding '' spatialNeckCentralDomain epsilon = V.centralSphere := by
  intro F Y
  obtain ⟨_, e, _⟩ := steady_diffeomorph_euclidean h
  have hesc : Tendsto (fun i => (riemannianEDistOf (F.S.base.metric 0) p (x i)).toReal)
      atTop atTop :=
    hescape.congr fun i => (congrArg ENNReal.toReal (steadyPointed_edist h p p (x i))).symm
  have hsc : Tendsto (fun i => Real.sqrt (F.S.scalar 0 (x i)) *
      (riemannianEDistOf (F.S.base.metric 0) p (x i)).toReal) atTop atTop :=
    hscaled.congr fun i => congrArg₂ (· * ·)
      (congrArg Real.sqrt (steadyPointed_scalar h p (x i))).symm
      (congrArg ENNReal.toReal (steadyPointed_edist h p p (x i))).symm
  exact exists_terminalNormalized_neckWitnesses_limit_of_diffeomorph_euclidean F
    (steady_three_kappa h p) ⟨(r17ThreeEquiv M).trans e⟩ p x
    (fun i => steadyPointed_scalar_pos h p (x i)) hesc hsc

end BryantVerification.Symmetry
