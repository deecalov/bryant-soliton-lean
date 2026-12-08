import BryantSymmetry.GradientAsymptotics
import DifferentialGeometry.Geometry.Metric.Distance.Finiteness

noncomputable section
open Bundle Manifold Set Filter
open scoped Manifold ContDiff Topology ENNReal
set_option backward.isDefEq.respectTransparency false
set_option maxHeartbeats 0
namespace BryantVerification.Symmetry
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Curvature
open DifferentialGeometry.CheegerGromovCompactness
open DifferentialGeometry.PDE.RicciFlow.Perelman.CanonicalNeighborhood
open DifferentialGeometry.PDE.RicciFlow.Perelman.KappaSolutions
open BryantVerification.UpstreamAdapter BryantVerification.EternalFlow
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace
universe u
variable {M : Type u} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M] [SigmaCompactSpace M]
  {g : SmoothRiemannianMetric (model 3) M} {f : C^∞⟮model 3, M; ℝ⟯} {kappa : ℝ}

theorem steady_escape_of_potential_tendsto (h : SteadyNoncollapsed3 g f kappa)
    (p : M) (x : ℕ → M) (hx : Tendsto (fun i => paperPotential f (x i)) atTop atTop) :
    Tendsto (fun i => (riemannianEDistOf g p (x i)).toReal) atTop atTop := by
  let _ : ConnectedSpace M := h.connected
  let _ : NeZero (Module.finrank ℝ (Model 3)) := ⟨by simp [Model]⟩
  let _ : T2Space (TangentBundle (model 3) M) :=
    BryantVerification.GlobalRadialChart.tangentBundle_t2Space
  apply tendsto_atTop.mpr
  intro D
  let B := max D 0 + 1
  have hB : 0 < B := by dsimp [B]; positivity
  have hK := h.complete.closedEBall_isCompact p B
  obtain ⟨A, hA⟩ := hK.bddAbove_image (paperPotential f).contMDiff.continuous.continuousOn
  filter_upwards [hx.eventually_gt_atTop A] with i hi
  by_contra hd
  have hinside : x i ∈ riemannianClosedBallOf g p B := by
    change riemannianEDistOf g p (x i) ≤ ENNReal.ofReal B
    rw [← ENNReal.ofReal_toReal (riemannianEDistOf_ne_top g p (x i))]
    exact ENNReal.ofReal_le_ofReal (by dsimp [B]; linarith [le_max_left D 0])
  exact (not_le_of_gt hi) (hA ⟨x i, hinside, rfl⟩)

attribute [local instance] r17ThreeCharted r17Three_isManifold r17ThreeTangentT2

theorem steady_uniform_necks_on_high_potential (h : SteadyNoncollapsed3 g f kappa)
    {ε η : ℝ} (hε : 0 < ε) (hε1 : ε < 1) (hη : 0 < η) :
    ∃ a : ℝ, ∀ x : M, a ≤ paperPotential f x →
      ∃ mark : SpatialNeckSphere,
        ∃ W : StrongNeckWitness (steadyPointed h x).S mark x 0 ε,
        ∃ V : SpatialNeckWitness ((steadyPointed h x).S.base.metric 0) mark x η,
          W.embedding '' spatialNeckCentralDomain ε = V.centralSphere := by
  classical
  let _ : ConnectedSpace M := h.connected
  by_contra hn
  have hbad (i : ℕ) : ∃ x : M, (i : ℝ) + 1 ≤ paperPotential f x ∧
      ¬ ∃ mark : SpatialNeckSphere,
        ∃ W : StrongNeckWitness (steadyPointed h x).S mark x 0 ε,
        ∃ V : SpatialNeckWitness ((steadyPointed h x).S.base.metric 0) mark x η,
          W.embedding '' spatialNeckCentralDomain ε = V.centralSphere := by
    have hh := not_forall.mp (fun ha => hn ⟨(i : ℝ) + 1, ha⟩)
    obtain ⟨x, hx⟩ := hh
    exact ⟨x, Classical.not_imp.mp hx⟩
  choose x hxF hxBad using hbad
  have hxInf : Tendsto (fun i => paperPotential f (x i)) atTop atTop := by
    apply tendsto_atTop.mpr
    intro A
    obtain ⟨n, hn⟩ := exists_nat_gt A
    filter_upwards [eventually_ge_atTop n] with i hi
    have hni : (n : ℝ) ≤ (i : ℝ) := by exact_mod_cast hi
    linarith [hxF i]
  let p : M := Classical.choice inferInstance
  obtain ⟨L, phi, hphi, Phi, _hL, _hbase, _hconv, mark, _e, _hebase, _hmetric, hneck⟩ :=
    steady_cylinder_limit h p x (steady_escape_of_potential_tendsto h p x hxInf)
  obtain ⟨i, hi⟩ := (hneck ε η hε hε1 hη).exists
  obtain ⟨W, V, _hW, _hV, hmatch⟩ := hi
  exact hxBad (phi i) ⟨mark, W, V, hmatch⟩

end BryantVerification.Symmetry

