import BryantSymmetry.NormalizedMetricExtensions
import DifferentialGeometry.Geometry.Flow.RicciFlow.Compactness.Fields.Open.AncientHalfLineLimit
import DifferentialGeometry.Geometry.Flow.RicciFlow.Perelman.KappaSolutions.NormalizedKLimHarnackLimit
import DifferentialGeometry.Geometry.Flow.RicciFlow.Perelman.KappaSolutions.KLimThreeDimensionalBounded

/-! The half-line metric limit of a normalized sequence is itself a limit flow.

`HalfLineMetricConvergenceData` is the object on which the common chart bounds,
the W6 estimates and the axis compactness are proved. Here the same data, with
the same Cheeger-Gromov-Hamilton maps, is shown to be a kappa-limit flow: no new
maps, no new subsequence beyond `co.φ`, and no curvature bound on the limit is
assumed. -/
noncomputable section
set_option autoImplicit false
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
set_option maxHeartbeats 2400000
set_option backward.isDefEq.respectTransparency false
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace
attribute [local instance] PointedFlowData.topology PointedFlowData.charted
  PointedFlowData.smooth PointedFlowData.t2 PointedFlowData.sigmaCompact
  PointedFlowData.t2TangentBundle
  PointedRiemannianManifold.topology PointedRiemannianManifold.charted
  PointedRiemannianManifold.smooth PointedRiemannianManifold.t2 PointedRiemannianManifold.sigmaCompact
  PointedRiemannianManifold.t2TangentBundle

variable {X : PointedFlowSeq.{u,0,0} (I := I3)} {P : PointedRiemannianManifold.{u,0,0} I3}
  {phi : ℕ → ℕ} (Phi : PointedCGHMaps X P phi)
  {R : SmoothRiemannianMetric I3 P.M} {bf : BumpFamily Phi}
  {hsrc : SourceIsSigmaCompact Phi} {htgt : TargetIsSigmaCompact Phi}
  (co : HalfLineMetricConvergenceData Phi R bf hsrc htgt)

/-- The limit flow carried by the half-line data: its metric at time `t` is `co.gInf t`. -/
abbrev halfLineLimitFlow (hD : X.D = ancientTimeInterval) : PointedFlowData.{u,0,0} I3 X.D :=
  co.pointedFlow Phi (hD ▸ rfl) (hD ▸ Subset.rfl)

theorem halfLineLimitFlow_metric (hD : X.D = ancientTimeInterval) (t : ℝ) :
    (halfLineLimitFlow Phi co hD).S.base.metric t = co.gInf t := rfl

/-- The given CGH maps, along the half-line subsequence, as maps into the limit flow. -/
def halfLineLimitMaps (hD : X.D = ancientTimeInterval) :
    PointedCGHMaps X ((halfLineLimitFlow Phi co hD).atTime 0) (phi ∘ co.φ) where
  partialDiffeomorph i := Phi.partialDiffeomorph (co.φ i)
  source_exhausts := (Phi.compSubseq co.φ co.strictMono).source_exhausts
  base_mem i := Phi.base_mem (co.φ i)
  basepoint_map i := Phi.basepoint_map (co.φ i)

theorem halfLineLimitMaps_map (hD : X.D = ancientTimeInterval) (k : ℕ) :
    (halfLineLimitMaps Phi co hD).map k = Phi.map (co.φ k) := rfl

/-- Canonical metric convergence at every ancient time, for the same maps. -/
theorem halfLine_canonical_convergence (hD : X.D = ancientTimeInterval) :
    ∀ t ∈ X.D.carrier, ∃ C : MetricConvergenceData
        ((halfLineLimitMaps Phi co hD).atTime (X := X) (L := halfLineLimitFlow Phi co hD)
          (phi := phi ∘ co.φ) t),
      ∀ k, C.domain k = CanonicalMetricCompactness.canonicalSourceData
        ((halfLineLimitMaps Phi co hD).atTime (X := X) (L := halfLineLimitFlow Phi co hD)
          (phi := phi ∘ co.φ) t) k := by
  intro t ht
  obtain ⟨C, hC, _href⟩ := co.exists_canonicalMetricConvergenceData Phi
    (show t ≤ 0 by simpa only [hD, ancientTimeInterval_carrier, mem_Iic] using ht)
  exact ⟨C, hC⟩

/-- The half-line limit of kappa-limit flows with unit scalar curvature at the base points
is a kappa-limit flow with unit scalar curvature at its base point. -/
theorem halfLineLimitFlow_klim (hD : X.D = ancientTimeInterval) {κ : ℝ}
    (hsource : ∀ i, KLim κ (X.term i)) (hbase : ∀ i, PointedFlowScalarAtBase (X.term i) 1)
    (hconnected : ConnectedSpace P.M)
    (hcomplete : ∀ s ≤ (0 : ℝ), MetricComplete
      ({ P with metric := co.gInf s } : PointedRiemannianManifold I3)) :
    KLim κ (halfLineLimitFlow Phi co hD) ∧
      PointedFlowScalarAtBase (halfLineLimitFlow Phi co hD) 1 := by
  have hdim : Module.finrank ℝ ThreeSpace = 3 := by simp [ThreeSpace]
  let _ : NeZero (Module.finrank ℝ ThreeSpace) := ⟨by rw [hdim]; norm_num⟩
  let G := halfLineLimitFlow Phi co hD
  let Psi : PointedCGHMaps X (G.atTime 0) (phi ∘ co.φ) := halfLineLimitMaps Phi co hD
  have hmem (t : ℝ) (ht : t ∈ X.D.carrier) : t ≤ 0 := by
    simpa only [hD, ancientTimeInterval_carrier, mem_Iic] using ht
  have hcompleteG : ∀ t ∈ X.D.carrier, MetricComplete (G.atTime t) :=
    fun t ht => hcomplete t (hmem t ht)
  have hconv := halfLine_canonical_convergence Phi co hD
  have ht0 : (0 : ℝ) ∈ X.D.carrier := by simp [hD]
  obtain ⟨C0, hc0⟩ := hconv 0 ht0
  have hscalarBase : PointedFlowScalarAtBase G 1 := by
    apply pointedScalar_base_eq_of_metricCG_canonical_domains C0 hc0
    intro k
    exact hbase ((phi ∘ co.φ) k)
  have hnotflat : PointedFlowNotFlat G :=
    pointedFlowNotFlat_of_scalar_ne_zero G ht0 G.basepoint
      (by rw [hscalarBase]; norm_num)
  have hoperator : ∀ t ∈ X.D.carrier, PointedFlowNonnegativeCurvatureOperator G t := by
    intro t ht
    obtain ⟨Ct, hct⟩ := hconv t ht
    have hcone : ∀ y : G.M,
        metricAlgebraicCurvatureTensorAt (G.S.base.metric t) y ∈
          algebraicCurvatureOperatorNonnegativeCone (I := I3) := by
      apply curvatureOperator_nonnegative_of_canonical_metricCGConvergence Ct hct
      intro K _hK
      refine Filter.Eventually.of_forall ?_
      intro k y _hy _hs
      change metricAlgebraicCurvatureTensorAt
          ((X.term ((phi ∘ co.φ) k)).S.base.metric t) (Psi.map k y) ∈
        algebraicCurvatureOperatorNonnegativeCone (I := I3)
      apply mem_algebraicCurvatureOperatorNonnegativeCone.mpr
      intro n c v w
      have h := (hsource ((phi ∘ co.φ) k)).nonnegativeCurvatureOperator t ht
        (Psi.map k y) n c v w
      simpa only [algebraicCurvatureOperatorQuadraticEval,
        metricAlgebraicCurvatureTensorAt, tensor04StandardAt,
        DifferentialGeometry.PDE.RicciFlow.SolutionFamily.rm04, metricRm04_apply] using h
    intro y n c v w
    have h := (mem_algebraicCurvatureOperatorNonnegativeCone.mp (hcone y)) n c v w
    simpa only [algebraicCurvatureOperatorQuadraticEval,
      metricAlgebraicCurvatureTensorAt, tensor04StandardAt,
      DifferentialGeometry.PDE.RicciFlow.SolutionFamily.rm04, metricRm04_apply] using h
  have hnoncollapsed : PointedFlowNoncollapsedAllScales G κ := by
    intro time B hcurvature
    obtain ⟨Ct, hct⟩ := hconv time time.property
    have hnc := tensor_noncollapsed_of_pointed_canonical_convergence Ct hct
      (hcompleteG time time.property) κ (fun i q r hr hcurv => by
        let b : DifferentialGeometry.PDE.RicciFlow.Perelman.FlowMetricBall (X.term i).S time := ⟨q, r, hr⟩
        have hb : b.IsSpatiallyRmControlled := by
          intro z hz
          exact hcurv z hz
        exact ((hsource i).noncollapsed time b hb).2)
    exact ⟨(hsource 0).kappa_pos, hnc B.center B.radius B.radius_pos hcurvature⟩
  refine ⟨?_, hscalarBase⟩
  exact
    { dimension_ge_two := by rw [hdim]; norm_num
      kappa_pos := (hsource 0).kappa_pos
      carrier_eq := (hsource 0).carrier_eq
      regular_eq := (hsource 0).regular_eq
      connected := hconnected
      complete := hcompleteG
      nonnegativeCurvatureOperator := hoperator
      noncollapsed := hnoncollapsed
      notFlat := hnotflat
      traceHarnack := fun t ht y V =>
        pointed_limit_traceHarnack Psi hsource hconv ht (hcompleteG t ht) y V }

/-- In dimension three the limit is an ancient kappa solution. -/
theorem halfLineLimitFlow_ancient (hD : X.D = ancientTimeInterval) {κ : ℝ}
    (hsource : ∀ i, KLim κ (X.term i)) (hbase : ∀ i, PointedFlowScalarAtBase (X.term i) 1)
    (hconnected : ConnectedSpace P.M)
    (hcomplete : ∀ s ≤ (0 : ℝ), MetricComplete
      ({ P with metric := co.gInf s } : PointedRiemannianManifold I3)) :
    IsAncientKappaSolution κ (halfLineLimitFlow Phi co hD) :=
  KLim.isAncientKappaSolution _
    (halfLineLimitFlow_klim Phi co hD hsource hbase hconnected hcomplete).1
    (by simp [ThreeSpace])

end BryantVerification.Symmetry
