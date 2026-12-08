import BryantSymmetry.RatioLimitTensorJets

/-! One subsequence for countably many chart windows.

The subsequence of `steady_cgh_tensor_smooth_subsequence` depends on the window. Here the
windows are bundled and the components of the transported tensors are indexed by the index
`m` of the half-line data (and not by the index of the tail of a window), so that one
sequence of indices can serve several windows:

* `cInf_common_subsequence`: sequences of smooth maps on open sets, indexed by a countable
  type, with all derivatives eventually bounded on compact sets, have one subsequence
  converging in `C^∞` on the compact subsets of every set of the family (the extraction
  `tensorChart_smooth_subsequence` of Part 23 after an enumeration);
* `CGHTensorWindow co lo`: a chart point `α` of the limit manifold, an open set `U` of
  space-time over the chart with times in `(lo, 0)`, and a tail `N` of the data over which `U`
  is a window (`CGHWindow`, Part 33);
* `exists_covering_windows`: countably many such windows cover the limit manifold, each of
  them over the whole interval of times `(lo, 0)`;
* `windowComponent h p y co W H m ab`: the component of the transported tensor of the index
  `m` of the data in the window `W` (for `m` below the tail of the window, the component of
  the first index of the tail);
* `windowComponent_contDiffOn`, **`windowComponent_jet_bounds`**: smoothness, and the
  interior estimates of Part 35 in this indexing, for windows with times in `(lo, 0)`,
  `-c (1 - σ) ≤ lo`;
* **`steady_cgh_tensor_common_subsequence`**: for a countable family of such windows one
  subsequence of the indices of the data along which the components converge in `C^∞` on the
  compact subsets of every window of the family, to smooth functions. -/
noncomputable section
set_option autoImplicit false
open Bundle Manifold Set Filter
open scoped Manifold ContDiff Topology
universe u
namespace BryantVerification.TensorChart
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Connection
open DifferentialGeometry.Geometry.Curvature DifferentialGeometry.Geometry.Operator
open DifferentialGeometry.Geometry.Metric DifferentialGeometry.CheegerGromovCompactness
open DifferentialGeometry.Tensor0SBundle DifferentialGeometry.Tensor.RSTensor
open DifferentialGeometry.Tensor.Coordinates
open DifferentialGeometry.PDE.RicciFlow DifferentialGeometry.PDE.RicciFlow.Perelman.KappaSolutions
open DifferentialGeometry.PDE.RicciFlow.Perelman.CanonicalNeighborhood
open DifferentialGeometry.PDE.RicciFlow.Perelman.CanonicalNeighborhood.FiniteHorn
open DifferentialGeometry.PDE.RicciFlow.Surgery.Topology
open BryantVerification.UpstreamAdapter BryantVerification.Symmetry BryantVerification.EternalFlow
open BryantVerification.VectorTransport BryantVerification.Killing
open BryantVerification.ParabolicJets BryantVerification.ParabolicLp
open BryantVerification.CGHCoordinates BryantVerification.CylinderTensor
set_option maxHeartbeats 2400000
set_option backward.isDefEq.respectTransparency false
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace
local notation "E3" => EuclideanSpace ℝ (Fin 3)
local notation "ST3" => WithLp 2 (ℝ × E3)
local notation "J" => Fin 3 × Fin 3
attribute [local instance] PointedRiemannianManifold.topology PointedRiemannianManifold.charted
  PointedRiemannianManifold.smooth PointedRiemannianManifold.t2 PointedRiemannianManifold.sigmaCompact
attribute [local instance] PointedFlowData.topology PointedFlowData.charted
  PointedFlowData.smooth PointedFlowData.t2 PointedFlowData.sigmaCompact
attribute [local instance] sourceDomTop sourceDomCharted sourceDomSmooth sourceDomT2
  targetDomTop targetDomCharted targetDomSmooth targetDomT2 cghSupCharted cghSup_isManifold

section Abstract
variable {V F : Type*} [NormedAddCommGroup V] [NormedSpace ℝ V] [FiniteDimensional ℝ V]
  [NormedAddCommGroup F] [NormedSpace ℝ F] [FiniteDimensional ℝ F]

/-- **One subsequence for a countable family of sequences of smooth maps with eventually
bounded derivatives.** -/
theorem cInf_common_subsequence {ι : Type*} [Countable ι] (U : ι → Set V)
    (ho : ∀ i, IsOpen (U i)) (A : ι → ℕ → V → F)
    (hs : ∀ i n, ContDiffOn ℝ ∞ (A i n) (U i))
    (hb : ∀ i k, ∀ K : Set V, IsCompact K → K ⊆ U i →
      ∃ B : ℝ, ∀ᶠ n in atTop, ∀ x ∈ K, ‖iteratedFDeriv ℝ k (A i n) x‖ ≤ B) :
    ∃ (s : ℕ → ℕ) (a : ι → V → F), StrictMono s ∧
      ∀ i, ContDiffOn ℝ ∞ (a i) (U i) ∧
        MapCInfConvergenceOnCompacts (U i) (fun n => A i (s n)) (a i) := by
  rcases isEmpty_or_nonempty ι with hι | hι
  · exact ⟨id, fun i => (hι.false i).elim, strictMono_id, fun i => (hι.false i).elim⟩
  obtain ⟨en, hen⟩ := exists_surjective_nat ι
  obtain ⟨s, a', hs', ha'⟩ := tensorChart_smooth_subsequence (fun j => U (en j))
    (fun j => ho (en j)) (fun j n => A (en j) n) (fun j n => hs (en j) n)
    (fun j k K hK hKU => hb (en j) k K hK hKU)
  choose j hj using hen
  refine ⟨s, fun i => a' (j i), hs', fun i => ?_⟩
  have h1 := ha' (j i)
  rw [hj i] at h1
  exact h1

end Abstract

section Windows
variable {X : PointedFlowSeq.{u,0,0} (I := I3)} {P : PointedRiemannianManifold.{u,0,0} I3}
  {phi : ℕ → ℕ} {Phi : PointedCGHMaps X P phi} {R : SmoothRiemannianMetric I3 P.M}
  {bf : BumpFamily Phi} {hsrc : SourceIsSigmaCompact Phi} {htgt : TargetIsSigmaCompact Phi}

/-- A chart window of half-line data with times in `(lo, 0)`: a chart point `α` of the limit
manifold, an open set `U` of space-time over the chart at `α`, and a tail `N` of the data over
which `U` is a window. -/
structure CGHTensorWindow (co : HalfLineMetricConvergenceData Phi R bf hsrc htgt) (lo : ℝ) where
  /-- The point of the limit manifold whose chart is used. -/
  α : P.M
  /-- The open set of space-time. -/
  U : Set ST3
  /-- The first index of the tail of the data. -/
  N : ℕ
  isOpen : IsOpen U
  mem : ∀ z ∈ U, (stCoord z).1 ∈ Ioo lo (0:ℝ) ∧ (stCoord z).2 ∈ (extChartAt (model 3) α).target
  window : CGHWindow Phi bf (fun n => co.φ (N + n)) α U

/-- **Countably many windows over the whole interval of times cover the limit manifold.** -/
theorem exists_covering_windows (co : HalfLineMetricConvergenceData Phi R bf hsrc htgt)
    (lo : ℝ) :
    ∃ W : ℕ → CGHTensorWindow co lo, ∀ x : P.M, ∃ i,
      x ∈ (extChartAt (model 3) (W i).α).source ∧
        ∀ z : ST3, (stCoord z).1 ∈ Ioo lo (0:ℝ) →
          (stCoord z).2 = extChartAt (model 3) (W i).α x → z ∈ (W i).U := by
  have hloc : ∀ x : P.M, ∃ W : CGHTensorWindow co lo, ∃ O ∈ 𝓝 x, ∀ x' ∈ O,
      x' ∈ (extChartAt (model 3) W.α).source ∧
        ∀ z : ST3, (stCoord z).1 ∈ Ioo lo (0:ℝ) →
          (stCoord z).2 = extChartAt (model 3) W.α x' → z ∈ W.U := by
    intro x
    obtain ⟨ε, hε, hball⟩ := Metric.nhds_basis_closedBall.mem_iff.mp
      ((isOpen_extChartAt_target (I := model 3) x).mem_nhds
        (mem_extChartAt_target (I := model 3) x))
    obtain ⟨N, hN⟩ := cgh_exists_window Phi bf co.strictMono x
      (isCompact_closedBall (extChartAt (model 3) x x) ε) hball
    have hmemU : ∀ z ∈ (stCoord ⁻¹'
        (Ioo lo (0:ℝ) ×ˢ Metric.ball (extChartAt (model 3) x x) ε) : Set ST3),
        (stCoord z).2 ∈ Metric.closedBall (extChartAt (model 3) x x) ε :=
      fun z hz => Metric.ball_subset_closedBall hz.2
    refine ⟨⟨x, stCoord ⁻¹' (Ioo lo (0:ℝ) ×ˢ Metric.ball (extChartAt (model 3) x x) ε), N,
      (isOpen_Ioo.prod Metric.isOpen_ball).preimage stCoord.continuous,
      fun z hz => ⟨hz.1, hball (hmemU z hz)⟩, hN _ hmemU⟩,
      (extChartAt (model 3) x).source ∩
        extChartAt (model 3) x ⁻¹' Metric.ball (extChartAt (model 3) x x) ε, ?_, ?_⟩
    · exact inter_mem (extChartAt_source_mem_nhds (I := model 3) x)
        ((continuousAt_extChartAt (I := model 3) x).preimage_mem_nhds
          (Metric.ball_mem_nhds _ hε))
    · intro x' hx'
      refine ⟨hx'.1, fun z hzt hzs => ⟨hzt, ?_⟩⟩
      rw [hzs]
      exact hx'.2
  choose Wx O hO hcov using hloc
  obtain ⟨S, hS, hSU⟩ := countable_cover_nhds_of_sigmaCompact hO
  have hne : S.Nonempty := by
    have h1 : P.basepoint ∈ ⋃ x ∈ S, O x := by
      rw [hSU]
      exact mem_univ _
    obtain ⟨x, hx, -⟩ := mem_iUnion₂.mp h1
    exact ⟨x, hx⟩
  obtain ⟨en, hen⟩ := hS.exists_eq_range hne
  refine ⟨fun i => Wx (en i), fun x => ?_⟩
  have h1 : x ∈ ⋃ x' ∈ S, O x' := by
    rw [hSU]
    exact mem_univ _
  obtain ⟨x', hx'S, hxO⟩ := mem_iUnion₂.mp h1
  rw [hen] at hx'S
  obtain ⟨i, rfl⟩ := hx'S
  exact ⟨i, hcov (en i) x hxO⟩

end Windows

variable {M : Type u} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M] [SigmaCompactSpace M]
  {g : SmoothRiemannianMetric (model 3) M} {f : C^∞⟮model 3,M;ℝ⟯} {κ : ℝ}

section Component
variable (h : SteadyNoncollapsed3 g f κ) (p : M) (y : ℕ → M)
  {P : PointedRiemannianManifold.{u,0,0} I3} {phi : ℕ → ℕ}
  {Phi : PointedCGHMaps (steadyNormalizedSeq h p y) P phi} {R₀ : SmoothRiemannianMetric I3 P.M}
  {bf : BumpFamily Phi} {hsrc : SourceIsSigmaCompact Phi} {htgt : TargetIsSigmaCompact Phi}
  (co : HalfLineMetricConvergenceData Phi R₀ bf hsrc htgt) {lo : ℝ}

/-- The component of the transported tensor of the index `m` of the data in a window. For
`m` below the tail of the window this is the component of the first index of the tail. -/
def windowComponent (W : CGHTensorWindow co lo)
    (H : ℕ → Tensor0SField (I := model 3) (M := M) (n := ∞) 2) (m : ℕ) (ab : J) : ST3 → ℂ :=
  tensorComponent (W.window.centre Phi bf (m - W.N))
    (cghWindowTensor h p y Phi (fun n => co.φ (W.N + n)) H (m - W.N)) ab

/-- The components in a window are smooth on the window. -/
theorem windowComponent_contDiffOn (W : CGHTensorWindow co lo)
    (H : ℕ → Tensor0SField (I := model 3) (M := M) (n := ∞) 2) (m : ℕ) (ab : J) :
    ContDiffOn ℝ ∞ (windowComponent h p y co W H m ab) W.U :=
  steady_cgh_tensor_component_smooth h p y Phi (co.φ (W.N + (m - W.N))) _ _
    (W.window.centre Phi bf (m - W.N)) (fun _ hz => W.window.target Phi bf (m - W.N) hz) ab

end Component

section Common
variable (h : SteadyNoncollapsed3 g f κ) (p : M)
  {b B C σ k₀ c : ℝ} (hb : 0≤b) (hB : 0≤B) (hC : 0<C) (hσ : σ ∈ Ioo (0:ℝ) 1)
  (hid : ∀ z, metricScalarAt g z + g.inner z (gradFun g f z) (gradFun g f z) = C)
  (hR : ∀ z, 0 ≤ metricScalarAt g z ∧ metricScalarAt g z ≤ b/shiftedPotential f p z)
  {r : ℕ → ℝ} (hr : Tendsto r atTop atTop) (hp : ∀ n, 0 < r n) (y : ℕ → M)
  (hlev : ∀ n, |shiftedPotential f p (y n) - σ*r n| ≤ k₀)
  (hratio : Tendsto (fun n => r n/C*metricScalarAt g (y n)) atTop (𝓝 c))
  (H : ℕ → Tensor0SField (I := model 3) (M := M) (n := ∞) 2)
  (hH : ∀ n z, shiftedPotential f p z ≤ r n →
    metricTensorNorm g (H n) z ≤ B*r n/shiftedPotential f p z)
  (hH0 : ∀ k, tensorDriftField g f (H k) = 0)
  {P : PointedRiemannianManifold.{u,0,0} I3} {phi : ℕ → ℕ} (hphi : StrictMono phi)
  {Phi : PointedCGHMaps (steadyNormalizedSeq h p y) P phi}
  {R₀ : SmoothRiemannianMetric I3 P.M} (hR₀ : RiemannianMetricComplete R₀)
  {bf : BumpFamily Phi} {hsrc : SourceIsSigmaCompact Phi} {htgt : TargetIsSigmaCompact Phi}
  (co : HalfLineMetricConvergenceData Phi R₀ bf hsrc htgt) (hconn : ConnectedSpace P.M)
  {lo : ℝ} (hlo : -(c*(1-σ)) ≤ lo)
include hb hB hC hσ hid hR hr hp hlev hratio hH hH0 hphi hR₀ hconn hlo

/-- **Interior estimates of all orders in a window, in the index of the data.** -/
theorem windowComponent_jet_bounds (W : CGHTensorWindow co lo) (ab : J) (j : ℕ)
    {K : Set ST3} (hK : IsCompact K) (hKU : K ⊆ W.U) :
    ∃ Cb : ℝ, ∀ᶠ m in atTop, ∀ z ∈ K,
      ‖iteratedFDeriv ℝ j (windowComponent h p y co W H m ab) z‖ ≤ Cb := by
  obtain ⟨Cb, hCb⟩ := steady_cgh_tensor_jet_bounds_of_ratio_tendsto h p hb hB hC hσ hid hR hr hp
    y hlev hratio H hH hphi Phi R₀ hR₀ bf hsrc htgt co hconn hH0 W.α W.isOpen W.N
    (fun z hz => ⟨⟨hlo.trans_lt (W.mem z hz).1.1, (W.mem z hz).1.2⟩, (W.mem z hz).2⟩)
    W.window ab j hK hKU
  exact ⟨Cb, (tendsto_sub_atTop_nat W.N).eventually hCb⟩

/-- **One subsequence of the indices of the data for a countable family of windows**: along
it the components of the transported kernel tensors converge in `C^∞` on the compact subsets
of every window of the family, to smooth functions. -/
theorem steady_cgh_tensor_common_subsequence {ι : Type*} [Countable ι]
    (W : ι → CGHTensorWindow co lo) :
    ∃ (s : ℕ → ℕ) (v : ι → J → ST3 → ℂ), StrictMono s ∧ ∀ i ab,
      ContDiffOn ℝ ∞ (v i ab) (W i).U ∧
        MapCInfConvergenceOnCompacts (W i).U
          (fun k => windowComponent h p y co (W i) H (s k) ab) (v i ab) := by
  obtain ⟨s, a, hs, ha⟩ := cInf_common_subsequence (ι := ι × J) (fun q => (W q.1).U)
    (fun q => (W q.1).isOpen) (fun q m => windowComponent h p y co (W q.1) H m q.2)
    (fun q m => windowComponent_contDiffOn h p y co (W q.1) H m q.2)
    (fun q k K hK hKU => windowComponent_jet_bounds h p hb hB hC hσ hid hR hr hp y hlev hratio
      H hH hH0 hphi hR₀ co hconn hlo (W q.1) q.2 k hK hKU)
  exact ⟨s, fun i ab => a (i, ab), hs, fun i ab => ha (i, ab)⟩

end Common

end BryantVerification.TensorChart
