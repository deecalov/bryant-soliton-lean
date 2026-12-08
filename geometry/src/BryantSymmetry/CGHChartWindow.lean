import BryantSymmetry.CGHCoefficientCompatibility

noncomputable section
set_option autoImplicit false
open Bundle Manifold Set Filter
open scoped Manifold ContDiff Topology
universe u
namespace BryantVerification.CGHCoordinates
open DifferentialGeometry DifferentialGeometry.Geometry.Curvature DifferentialGeometry.CheegerGromovCompactness
open DifferentialGeometry.PDE.RicciFlow.Perelman.CanonicalNeighborhood.FiniteHorn
open BryantVerification.UpstreamAdapter
set_option maxHeartbeats 600000
set_option backward.isDefEq.respectTransparency false
attribute [local instance] PointedRiemannianManifold.topology PointedRiemannianManifold.charted
  PointedRiemannianManifold.smooth PointedRiemannianManifold.t2 PointedRiemannianManifold.sigmaCompact
attribute [local instance] sourceDomTop sourceDomCharted sourceDomSmooth sourceDomT2
  cghSupCharted cghSup_isManifold
variable {X : PointedFlowSeq.{u,0,0} (I := I3)} {P : PointedRiemannianManifold.{u,0,0} I3}
  {phi : ℕ → ℕ} (Phi : PointedCGHMaps X P phi) (bf : BumpFamily Phi)

/-- One index tail places the entire compact chart set in the source and
in the bump core, with the same ambient chart center. -/
theorem cgh_eventually_chart_window (ρ : ℕ → ℕ) (hρ : StrictMono ρ)
    (α : P.M) {K : Set (Model 3)} (hK : IsCompact K)
    (hKt : K ⊆ (extChartAt (model 3) α).target) :
    ∀ᶠ n in atTop, ∃ hx : α ∈ Phi.source (ρ n),
      ∀ y ∈ K, y ∈ (extChartAt (model 3) (⟨α,hx⟩ : SourceDomain Phi (ρ n))).target ∧
        (extChartAt (model 3) α).symm y ∈ bf.grow (ρ n) := by
  have hc : IsCompact ((extChartAt (model 3) α).symm '' K) :=
    hK.image_of_continuousOn ((continuousOn_extChartAt_symm (I := model 3) α).mono hKt)
  obtain ⟨N,hN⟩ := bf.grow_cover (insert α ((extChartAt (model 3) α).symm '' K)) (hc.insert α)
  refine eventually_atTop.mpr ⟨N,fun n hn => ?_⟩
  have hcore := hN (ρ n) (hn.trans (hρ.id_le n))
  have hα := bf.grow_subset (ρ n) (hcore (mem_insert α _))
  refine ⟨hα,fun y hy => ?_⟩
  have hg := hcore (mem_insert_of_mem α (mem_image_of_mem _ hy))
  exact ⟨(cghSup_open_target (sourceOpen Phi (ρ n)) ⟨α,hα⟩ y).mpr
    ⟨hKt hy,bf.grow_subset (ρ n) hg⟩,hg⟩

end BryantVerification.CGHCoordinates
