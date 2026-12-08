import BryantSymmetry.SupOpenCoordinates
import BryantSymmetry.OpenMetricCoordinates
import BryantSymmetry.NativeCoefficientGerms
import BryantSymmetry.CGHGeometricBounds

noncomputable section
set_option autoImplicit false
open Bundle Manifold Set Filter
open scoped Manifold ContDiff Topology
universe u
namespace BryantVerification.CGHCoordinates
open DifferentialGeometry DifferentialGeometry.Geometry.Connection DifferentialGeometry.Geometry.Curvature
open DifferentialGeometry.CheegerGromovCompactness DifferentialGeometry.Tensor.Coordinates
open DifferentialGeometry.PDE.RicciFlow.Perelman.KappaSolutions
open DifferentialGeometry.PDE.RicciFlow.Surgery.Topology
open DifferentialGeometry.PDE.RicciFlow.Perelman.CanonicalNeighborhood.FiniteHorn
open DifferentialGeometry.Integral.Measure DifferentialGeometry.Geometry.Operator
open BryantVerification.UpstreamAdapter BryantVerification.Symmetry BryantVerification.VectorTransport
set_option maxHeartbeats 800000
set_option backward.isDefEq.respectTransparency false
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace
attribute [local instance] PointedRiemannianManifold.topology PointedRiemannianManifold.charted
  PointedRiemannianManifold.smooth PointedRiemannianManifold.t2 PointedRiemannianManifold.sigmaCompact
attribute [local instance] sourceDomTop sourceDomCharted sourceDomSmooth sourceDomT2
  cghSupCharted cghSup_isManifold

theorem supMetric_inner {M : Type*} [TopologicalSpace M]
    [ChartedSpace (EuclideanSpace ℝ (Fin 3)) M] [IsManifold (𝓡 3) ∞ M] [T2Space M]
    (g : SmoothRiemannianMetric (𝓡 3) M) (x : M) (v w : Model 3) :
    (supMetric g).inner x v w = g.inner x (r17EuclideanEquiv v) (r17EuclideanEquiv w) := by
  change g.inner x (mfderiv (model 3) (𝓡 3) (cghSupEquiv M) x v)
    (mfderiv (model 3) (𝓡 3) (cghSupEquiv M) x w) = _
  rw [cghSupEquiv_mfderiv]
  rfl

variable {X : PointedFlowSeq.{u,0,0} (I := I3)} {P : PointedRiemannianManifold.{u,0,0} I3}
  {phi : ℕ → ℕ} (Phi : PointedCGHMaps X P phi) (R : SmoothRiemannianMetric I3 P.M)
  (bf : BumpFamily Phi) (hsrc : SourceIsSigmaCompact Phi) (htgt : TargetIsSigmaCompact Phi)

/-- The extension and the actual source metric agree on a spatial neighborhood,
uniformly for all times. This is stronger than equality at the center. -/
theorem cgh_metric_inner_neighborhood (k : ℕ) {x : P.M} (hx : x ∈ bf.grow k) :
    ∃ W : Set P.M, IsOpen W ∧ x ∈ W ∧ W ⊆ Phi.source k ∧
      ∀ z ∈ W, ∀ t : ℝ, ∀ v w : Model 3, ∀ hz : z ∈ Phi.source k,
        (supMetric (sourceMetric Phi hsrc htgt k t)).inner ⟨z,hz⟩ v w =
          (supMetric (gSeqExt Phi R bf hsrc htgt k t)).inner z v w := by
  obtain ⟨W,hW,hgrow,hχ⟩ := bf.chi_one k
  refine ⟨W ∩ Phi.source k,hW.inter (Phi.source_open k),⟨hgrow hx,bf.grow_subset k hx⟩,
    inter_subset_right,?_⟩
  intro z hz t v w hzs
  rw [supMetric_inner,supMetric_inner,gSeqExt_inner_of_mem Phi R bf hsrc htgt k t z hzs]
  simp only [hχ z hz.1,one_smul,sub_self,zero_smul,add_zero]

/-- Actual source and extension charts have equal metric germs. -/
theorem cgh_metric_coordinate_germ (k : ℕ) (α : SourceDomain Phi k) {y : Model 3}
    (hy : y ∈ (extChartAt (model 3) α).target)
    (hgrow : (extChartAt (model 3) (α : P.M)).symm y ∈ bf.grow k) (t : ℝ) :
    ∀ i j : Fin (Module.finrank ℝ (Model 3)),
      chartGramOnE (supMetric (sourceMetric Phi hsrc htgt k t)) α i j =ᶠ[𝓝 y]
        chartGramOnE (supMetric (gSeqExt Phi R bf hsrc htgt k t)) (α : P.M) i j := by
  obtain ⟨W,hW,hyW,hWs,hinner⟩ := cgh_metric_inner_neighborhood Phi R bf hsrc htgt k hgrow
  have hyP := (cghSup_open_target (sourceOpen Phi k) α y).mp hy
  have hcont := continuousAt_extChartAt_symm'' (I := model 3) hyP.1
  have hnear : ∀ᶠ z in 𝓝 y, (extChartAt (model 3) (α : P.M)).symm z ∈ W :=
    hcont.preimage_mem_nhds (hW.mem_nhds hyW)
  intro i j
  filter_upwards [hnear,(isOpen_extChartAt_target (I := model 3) α).mem_nhds hy] with z hz hzα
  have he := cghSup_open_symm_val (sourceOpen Phi k) α hzα
  let s := (extChartAt (model 3) α).symm z
  have hs : (s : P.M) ∈ (extChartAt (model 3) (α : P.M)).source := by
    rw [he]
    exact (extChartAt (model 3) (α : P.M)).map_target
      ((cghSup_open_target (sourceOpen Phi k) α z).mp hzα).1
  have hti := cghSup_open_trivFromE (sourceOpen Phi k) α s hs (chartModelBasis (Model 3) i)
  have htj := cghSup_open_trivFromE (sourceOpen Phi k) α s hs (chartModelBasis (Model 3) j)
  change (supMetric (sourceMetric Phi hsrc htgt k t)).inner s
    (trivFromE (model 3) α s (chartModelBasis (Model 3) i))
    (trivFromE (model 3) α s (chartModelBasis (Model 3) j)) = _
  calc
    _ = (supMetric (sourceMetric Phi hsrc htgt k t)).inner s
        (trivFromE (model 3) (α : P.M) (s : P.M) (chartModelBasis (Model 3) i))
        (trivFromE (model 3) (α : P.M) (s : P.M) (chartModelBasis (Model 3) j)) :=
      congrArg₂ (fun v w : Model 3 => (supMetric (sourceMetric Phi hsrc htgt k t)).inner s v w) hti htj
    _ = (supMetric (gSeqExt Phi R bf hsrc htgt k t)).inner (s : P.M)
        (trivFromE (model 3) (α : P.M) (s : P.M) (chartModelBasis (Model 3) i))
        (trivFromE (model 3) (α : P.M) (s : P.M) (chartModelBasis (Model 3) j)) :=
      hinner (s : P.M) (by rwa [he]) t _ _ s.property
    _ = _ := by
      rw [show (s : P.M) = _ from he]
      rfl

end BryantVerification.CGHCoordinates
