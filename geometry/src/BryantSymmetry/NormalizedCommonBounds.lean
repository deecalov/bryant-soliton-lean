import BryantSymmetry.CommonPrincipalTime
import DifferentialGeometry.Geometry.Flow.RicciFlow.Compactness.Fields.PointedPullbackExtensions

noncomputable section
set_option autoImplicit false
open Set Filter
open scoped Manifold ContDiff Topology
universe u
namespace BryantVerification.Symmetry
open DifferentialGeometry DifferentialGeometry.Geometry.Curvature DifferentialGeometry.Geometry.Operator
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
attribute [local instance] PointedRiemannianManifold.topology PointedRiemannianManifold.charted
  PointedRiemannianManifold.smooth PointedRiemannianManifold.t2 PointedRiemannianManifold.sigmaCompact
attribute [local instance] PointedFlowData.topology PointedFlowData.charted
  PointedFlowData.smooth PointedFlowData.t2 PointedFlowData.sigmaCompact

/-- The common bounds refer to metrics which agree, on open neighbourhoods
of every compact set, with pullbacks of the original normalized sequence. -/
def HasNormalizedCommonBounds (X : PointedFlowSeq.{u,0,0} (I := I3)) : Prop :=
  ∃ (P : PointedRiemannianManifold.{u,0,0} I3) (phi : ℕ → ℕ), StrictMono phi ∧
    ∃ (Phi : PointedCGHMaps X P phi) (R : SmoothRiemannianMetric I3 P.M)
      (bf : BumpFamily Phi) (hsrc : SourceIsSigmaCompact Phi) (htgt : TargetIsSigmaCompact Phi)
      (co : HalfLineMetricConvergenceData Phi R bf hsrc htgt),
      (∀ (α : P.M) (K : Set ThreeSpace), IsCompact K → K ⊆ (extChartAt I3 α).target →
        ∀ a b : ℝ, a < b → b < 0 →
          CommonChartBounds (fun n => gSeqExt Phi R bf hsrc htgt (co.φ n)) α K a b ∧
          CommonPrincipalTimeBounds (fun n => gSeqExt Phi R bf hsrc htgt (co.φ n)) α K a b) ∧
      (∀ K : Set P.M, IsCompact K → ∀ᶠ n in atTop,
        ∃ U : Set P.M, IsOpen U ∧ K ⊆ U ∧ U ⊆ Phi.source (co.φ n) ∧
          ∀ t : ℝ, ∀ x ∈ U, ∀ v w : TangentSpace I3 x,
            (gSeqExt Phi R bf hsrc htgt (co.φ n) t).inner x v w =
              ((X.term (phi (co.φ n))).S.base.metric t).inner (Phi.map (co.φ n) x)
                (mfderiv I3 I3 (Phi.map (co.φ n)) x v) (mfderiv I3 I3 (Phi.map (co.φ n)) x w))

theorem normalized_extensions_common_bounds {X : PointedFlowSeq.{u,0,0} (I := I3)}
    (hD : X.D = ancientTimeInterval) (h : HasNormalizedMetricExtensions X) :
    HasNormalizedCommonBounds X := by
  obtain ⟨P,phi,hphi,Phi,R,_hR,_hcomplete,bf,hsrc,htgt,co,_hconn,_hcomp⟩ := h
  refine ⟨P,phi,hphi,Phi,R,bf,hsrc,htgt,co,?_,?_⟩
  · intro α K hK hKt a b hab hb
    have hh := halfLine_common_chart_bounds Phi R bf hsrc htgt co hD α hK hKt hab hb
    exact ⟨hh,common_bounds_principal_time _ α hKt hh⟩
  · intro K hK
    exact co.strictMono.tendsto_atTop.eventually
      (eventually_gSeqExt_eq_pullback Phi R bf hsrc htgt K hK)

variable {M : Type u} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M] [SigmaCompactSpace M]
  {g : SmoothRiemannianMetric (model 3) M} {f : C^∞⟮model 3,M;ℝ⟯} {κ : ℝ}
attribute [local instance] r17ThreeCharted r17Three_isManifold r17ThreeTangentT2

/-- No coordinate regularity or uniform coefficient certificate is an input:
the bounds and the common subsequence are derived from the soliton data. -/
theorem steady_normalized_common_bounds (h : SteadyNoncollapsed3 g f κ) (p : M) (x : ℕ → M) :
    HasNormalizedCommonBounds (steadyNormalizedSeq h p x) :=
  normalized_extensions_common_bounds rfl (steady_normalized_metric_extensions h p x)

end BryantVerification.Symmetry
