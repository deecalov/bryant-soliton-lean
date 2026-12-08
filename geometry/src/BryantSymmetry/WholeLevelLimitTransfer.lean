import BryantSymmetry.SteadyWholeLevel
import DifferentialGeometry.Topology.Compactness.ProductNeighborhood
import Mathlib.Topology.UniformSpace.UniformConvergence

noncomputable section
open Set Filter
open scoped Topology
namespace BryantVerification.LevelTransfer

/-- Uniform convergence on one compact cylinder and actual coverage of whole
levels transfer a single limit bound to every point of every large level. -/
theorem whole_level_bound_of_uniform_neck_limit
    {X Y : Type*} [TopologicalSpace X] [CompactSpace X]
    (levels : ℕ → Set Y) (error : ℕ → Y → ℝ) (v : ℕ → X × ℝ → ℝ)
    (vLim : X × ℝ → ℝ) (hvLim : Continuous vLim) {B : ℝ}
    (hzero : ∀ x, vLim (x,0) ≤ B)
    (hconv : TendstoUniformlyOn v vLim atTop (univ ×ˢ Icc (-1:ℝ) 1))
    (hcover : ∀ δ : ℝ, 0 < δ → ∀ᶠ m in atTop, ∀ y ∈ levels m,
      ∃ x : X × ℝ, |x.2| < δ ∧ error m y = v m x) :
    ∀ ε : ℝ, 0 < ε → ∀ᶠ m in atTop, ∀ y ∈ levels m, error m y ≤ B+ε := by
  intro ε hε
  have hopen : IsOpen {z : ℝ | ∀ x : X, vLim (x,z) < B+ε/2} :=
    hvLim.upperSemicontinuous.isOpen_setOf_forall_lt (B+ε/2)
  have hmem : (0:ℝ) ∈ {z : ℝ | ∀ x : X, vLim (x,z) < B+ε/2} :=
    fun x => (hzero x).trans_lt (by linarith)
  obtain ⟨r,hr,hrange⟩ := Metric.mem_nhds_iff.mp (hopen.mem_nhds hmem)
  have hc := hcover (min 1 r) (lt_min zero_lt_one hr)
  have hu := (Metric.tendstoUniformlyOn_iff.mp hconv) (ε/2) (by positivity)
  filter_upwards [hc,hu] with m hm hu
  intro y hy
  obtain ⟨x,hx,heq⟩ := hm y hy
  have hxK : x ∈ (univ : Set X) ×ˢ Icc (-1:ℝ) 1 :=
    ⟨mem_univ _,abs_le.mp ((hx.trans_le (min_le_left _ _)).le)⟩
  have hxR : x.2 ∈ Metric.ball (0:ℝ) r := by
    simpa only [Metric.mem_ball,Real.dist_eq,sub_zero] using hx.trans_le (min_le_right _ _)
  have hbound := hrange hxR x.1
  change vLim x < B+ε/2 at hbound
  have hdist := hu x hxK
  rw [Real.dist_eq] at hdist
  rw [heq]
  linarith [(abs_lt.mp hdist).1]

end BryantVerification.LevelTransfer

namespace BryantVerification.Symmetry
open Bundle Manifold DifferentialGeometry DifferentialGeometry.Geometry
open DifferentialGeometry.PDE.RicciFlow.Perelman.KappaSolutions
open BryantVerification.UpstreamAdapter BryantVerification.LevelTransfer
open scoped Manifold ContDiff
set_option backward.isDefEq.respectTransparency false
variable {M : Type*} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M] [SigmaCompactSpace M]
  {g : SmoothRiemannianMetric (model 3) M} {f : C^∞⟮model 3, M; ℝ⟯} {kappa : ℝ}
attribute [local instance] r17ThreeCharted r17Three_isManifold r17ThreeTangentT2

theorem steady_neck_sequence_captures_whole_levels (h : SteadyNoncollapsed3 g f kappa)
    (ε : ℕ → ℝ) (p : ℕ → M) (mark : ℕ → SpatialNeckSphere)
    (W : ∀ m, SpatialNeckWitness (r17ThreeMetric g) (mark m) (p m) (ε m))
    (hε : Tendsto ε atTop (𝓝 0))
    (hp : Tendsto (fun m => paperPotential f (p m)) atTop atTop) :
    ∀ L : ℝ, 0 < L → ∀ᶠ m in atTop,
      {q | paperPotential f q=paperPotential f (p m)} ⊆
        (W m).embedding '' {x : spatialNeckBuffer (ε m) | |x.val.2| < L} := by
  intro L hL
  obtain ⟨ε₀,a,hε₀,hcapture⟩ := steady_any_neck_whole_level_in_slab h hL
  filter_upwards [hε.eventually (Iio_mem_nhds hε₀),
    hp.eventually (eventually_ge_atTop a)] with m hmε hmp
  exact hcapture (ε m) (W m).epsilon_pos hmε.le (p m) hmp (mark m) (W m)

/-- The functions v are actual pulled error scalars, as expressed by heval.
No pointwise error bound on the original levels is assumed. -/
theorem steady_whole_level_bound_of_uniform_neck_limit (h : SteadyNoncollapsed3 g f kappa)
    (ε : ℕ → ℝ) (p : ℕ → M) (mark : ℕ → SpatialNeckSphere)
    (W : ∀ m, SpatialNeckWitness (r17ThreeMetric g) (mark m) (p m) (ε m))
    (hε : Tendsto ε atTop (𝓝 0))
    (hp : Tendsto (fun m => paperPotential f (p m)) atTop atTop)
    (error : ℕ → M → ℝ) (v : ℕ → SpatialNeckCylinder → ℝ)
    (heval : ∀ m x, error m ((W m).embedding x) = v m x.val)
    (vLim : SpatialNeckCylinder → ℝ) (hvLim : Continuous vLim) {B : ℝ}
    (hzero : ∀ x, vLim (x,0) ≤ B)
    (hconv : TendstoUniformlyOn v vLim atTop (univ ×ˢ Icc (-1:ℝ) 1)) :
    ∀ δ : ℝ, 0 < δ → ∀ᶠ m in atTop,
      ∀ q, paperPotential f q=paperPotential f (p m) → error m q ≤ B+δ := by
  apply whole_level_bound_of_uniform_neck_limit
    (fun m => {q | paperPotential f q=paperPotential f (p m)}) error v vLim hvLim hzero hconv
  intro L hL
  filter_upwards [steady_neck_sequence_captures_whole_levels h ε p mark W hε hp L hL] with m hm
  intro q hq
  obtain ⟨x,hx,rfl⟩ := hm hq
  exact ⟨x.val,hx,heval m x⟩

end BryantVerification.Symmetry
