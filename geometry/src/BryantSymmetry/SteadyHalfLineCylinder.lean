import BryantSymmetry.HalfLineLimitFlow
import BryantSymmetry.CylindricalLimits
import DifferentialGeometry.Geometry.Flow.RicciFlow.Perelman.KappaSolutions.TerminalNormalizedNeckLimit

/-! The classified cylinder on the selected half-line CGH data.

`steady_cylinder_limit` (R21) produces its own limit flow, subsequence and CGH maps.
The parabolic estimates, the transported axial defect and the axis compactness of R24
live on a `HalfLineMetricConvergenceData` over possibly different maps. Here the
classification is carried out on that very data: for every complete connected
half-line limit of the normalized steady flows along an escaping sequence, the limit
metrics `co.gInf s`, `s ≤ 0`, are the scalar-one shrinking round cylinder. -/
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
  PointedRiemannianManifold.topology PointedRiemannianManifold.charted
  PointedRiemannianManifold.smooth PointedRiemannianManifold.t2 PointedRiemannianManifold.sigmaCompact

variable {M : Type u} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M] [SigmaCompactSpace M]
  {g : SmoothRiemannianMetric (model 3) M} {f : C^∞⟮model 3, M; ℝ⟯} {κ : ℝ}
attribute [local instance] r17ThreeCharted r17Three_isManifold r17ThreeTangentT2

/-- The normalized steady flows are kappa-limit flows with unit scalar curvature at their
base points. -/
theorem steadyNormalizedSeq_klim (h : SteadyNoncollapsed3 g f κ) (p : M) (x : ℕ → M) :
    (∀ i, KLim κ ((steadyNormalizedSeq h p x).term i)) ∧
      ∀ i, PointedFlowScalarAtBase ((steadyNormalizedSeq h p x).term i) 1 := by
  let F := steadyPointed h p
  have hQ : ∀ i, 0 < F.S.scalar 0 (x i) := fun i => steadyPointed_scalar_pos h p (x i)
  have hterms (i : ℕ) : IsAncientKappaSolution κ ((steadyNormalizedSeq h p x).term i) :=
    isAncientKappaSolution_curvatureNormalizedFlow F (steady_three_kappa h p) 0
      (F.S.scalar 0 (x i)) (hQ i) (by simp) (x i) rfl
  exact ⟨fun i => ancientKappaThree_toKLim _ (hterms i) (by simp),
    terminalCurvatureNormalizedFlowSeq_scalar_base F (steadyPointed_klim h p) x hQ⟩

/-- Every complete connected half-line limit of the normalized steady flows, in whatever
CGH maps it was produced, is an ancient kappa solution. -/
theorem steady_halfLine_limit_ancient (h : SteadyNoncollapsed3 g f κ) (p : M) (x : ℕ → M)
    {P : PointedRiemannianManifold.{u,0,0} I3} {phi : ℕ → ℕ}
    (Phi : PointedCGHMaps (steadyNormalizedSeq h p x) P phi)
    {R : SmoothRiemannianMetric I3 P.M} {bf : BumpFamily Phi}
    {hsrc : SourceIsSigmaCompact Phi} {htgt : TargetIsSigmaCompact Phi}
    (co : HalfLineMetricConvergenceData Phi R bf hsrc htgt)
    (hconnected : ConnectedSpace P.M)
    (hcomplete : ∀ s ≤ (0 : ℝ), MetricComplete
      ({ P with metric := co.gInf s } : PointedRiemannianManifold I3)) :
    IsAncientKappaSolution κ (halfLineLimitFlow Phi co rfl) ∧
      PointedFlowScalarAtBase (halfLineLimitFlow Phi co rfl) 1 := by
  obtain ⟨hsource, hbase⟩ := steadyNormalizedSeq_klim h p x
  exact ⟨halfLineLimitFlow_ancient Phi co rfl hsource hbase hconnected hcomplete,
    (halfLineLimitFlow_klim Phi co rfl hsource hbase hconnected hcomplete).2⟩

/-- The cylinder on the selected data. Along an escaping sequence, the half-line limit
metrics in the given CGH maps are the scalar-one shrinking round cylinder, marked at the
base point. No second family of maps and no second limit flow appears. -/
theorem steady_halfLine_limit_cylinder (h : SteadyNoncollapsed3 g f κ) (p : M) (x : ℕ → M)
    (hescape : Tendsto (fun i => (riemannianEDistOf g p (x i)).toReal) atTop atTop)
    {P : PointedRiemannianManifold.{u,0,0} I3} {phi : ℕ → ℕ} (hphi : StrictMono phi)
    (Phi : PointedCGHMaps (steadyNormalizedSeq h p x) P phi)
    {R : SmoothRiemannianMetric I3 P.M} {bf : BumpFamily Phi}
    {hsrc : SourceIsSigmaCompact Phi} {htgt : TargetIsSigmaCompact Phi}
    (co : HalfLineMetricConvergenceData Phi R bf hsrc htgt)
    (hconnected : ConnectedSpace P.M)
    (hcomplete : ∀ s ≤ (0 : ℝ), MetricComplete
      ({ P with metric := co.gInf s } : PointedRiemannianManifold I3)) :
    ∃ (mark : SpatialNeckSphere)
      (e : SpatialNeckCylinder ≃ₘ⟮SpatialNeckCylinderModel, I3⟯ P.M),
      e (mark, 0) = P.basepoint ∧
      ∀ s : ℝ, ∀ hs : s ≤ 0, Diffeomorph.pullbackMetricCross (co.gInf s) e =
        scalarOneShrinkingCylinderMetric s (hs.trans_lt (by norm_num)) := by
  let F := steadyPointed h p
  let Y := steadyNormalizedSeq h p x
  have hQ : ∀ i, 0 < F.S.scalar 0 (x i) := fun i => steadyPointed_scalar_pos h p (x i)
  let G : PointedFlowData.{u, 0, 0} I3 ancientTimeInterval := halfLineLimitFlow Phi co rfl
  obtain ⟨hG, hGbase⟩ := steady_halfLine_limit_ancient h p x Phi co hconnected hcomplete
  obtain ⟨C0, hC0⟩ := halfLine_canonical_convergence Phi co rfl 0
    (show (0 : ℝ) ≤ 0 from le_rfl)
  obtain ⟨_, eE, _⟩ := steady_diffeomorph_euclidean h
  have hesc : Tendsto (fun i => (riemannianEDistOf (F.S.base.metric 0) p (x i)).toReal)
      atTop atTop :=
    hescape.congr fun i => (congrArg ENNReal.toReal (steadyPointed_edist h p p (x i))).symm
  have hsc : Tendsto (fun i => Real.sqrt (F.S.scalar 0 (x i)) *
      (riemannianEDistOf (F.S.base.metric 0) p (x i)).toReal) atTop atTop :=
    (steady_scaled_distance_tendsto h p x hescape).congr fun i => congrArg₂ (· * ·)
      (congrArg Real.sqrt (steadyPointed_scalar h p (x i))).symm
      (congrArg ENNReal.toReal (steadyPointed_edist h p p (x i))).symm
  obtain ⟨T, hT, d, hmetric⟩ := exists_cylinder_of_terminalCurvatureNormalizedFlowSeq_limit
    F G (steadyPointed_klim h p) hG (by simp) p x hQ hesc hsc
      (hphi.comp co.strictMono)
      ((halfLineLimitMaps Phi co rfl).atTime (X := Y) (L := G) (phi := phi ∘ co.φ) 0)
      C0 hC0 ⟨(r17ThreeEquiv M).trans eE⟩
  obtain ⟨mark, e, hmarked, _hzero, hflow⟩ := exists_marked_normalized_cylinder
    G.S.base.metric T hT d hmetric G.basepoint hGbase
  refine ⟨mark, e, hmarked, fun s hs => ?_⟩
  apply SmoothRiemannianMetric.ext_inner
  intro z V W
  have hpull := Diffeomorph.pullbackMetricCross_inner (G.S.base.metric s) e z V W
  have hh := hflow s hs z.1 z.2 V.1 W.1 V.2 W.2
  have hm := scalarOneShrinkingCylinderMetric_inner s (hs.trans_lt (by norm_num))
    z.1 z.2 V.1 W.1 V.2 W.2
  exact hpull.trans (hh.trans hm.symm)

/-- The same statement for the data actually selected from the soliton: one family of
CGH maps and one half-line limit carry the common metric extensions and the cylinder. -/
theorem steady_normalized_cylindrical_extensions (h : SteadyNoncollapsed3 g f κ) (p : M)
    (x : ℕ → M)
    (hescape : Tendsto (fun i => (riemannianEDistOf g p (x i)).toReal) atTop atTop) :
    ∃ (P : PointedRiemannianManifold.{u,0,0} I3) (phi : ℕ → ℕ), StrictMono phi ∧
      ∃ (Phi : PointedCGHMaps (steadyNormalizedSeq h p x) P phi)
        (R : SmoothRiemannianMetric I3 P.M) (bf : BumpFamily Phi)
        (hsrc : SourceIsSigmaCompact Phi) (htgt : TargetIsSigmaCompact Phi)
        (co : HalfLineMetricConvergenceData Phi R bf hsrc htgt),
        ConnectedSpace P.M ∧
        (∀ t : ℝ, t ≤ 0 → MetricComplete
          ({ P with metric := co.gInf t } : PointedRiemannianManifold I3)) ∧
        ∃ (mark : SpatialNeckSphere)
          (e : SpatialNeckCylinder ≃ₘ⟮SpatialNeckCylinderModel, I3⟯ P.M),
          e (mark, 0) = P.basepoint ∧
          ∀ s : ℝ, ∀ hs : s ≤ 0, Diffeomorph.pullbackMetricCross (co.gInf s) e =
            scalarOneShrinkingCylinderMetric s (hs.trans_lt (by norm_num)) := by
  obtain ⟨P, phi, hphi, Phi, R, _hR, _hcompleteR, bf, hsrc, htgt, co, hconn, hcomp⟩ :=
    steady_normalized_metric_extensions h p x
  exact ⟨P, phi, hphi, Phi, R, bf, hsrc, htgt, co, hconn, hcomp,
    steady_halfLine_limit_cylinder h p x hescape hphi Phi co hconn hcomp⟩

end BryantVerification.Symmetry
