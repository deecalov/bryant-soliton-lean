import BryantSymmetry.VectorEnergyChartMap
import DifferentialGeometry.Analysis.Sobolev.Euclidean.WeakDerivative.Closedness
import DifferentialGeometry.Analysis.Sobolev.Euclidean.IteratedSobolevSpace.IteratedSobolev

/-! A genuine local W1,2 representative of every energy element on a steady
soliton, in particular of the variational Dirichlet solution. -/
noncomputable section
set_option autoImplicit false
set_option backward.isDefEq.respectTransparency false
open Bundle Manifold Set Filter MeasureTheory
open scoped Manifold ContDiff Topology BigOperators ENNReal RealInnerProductSpace InnerProductSpace

namespace BryantVerification.VectorTransport
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Connection
open DifferentialGeometry.Geometry.Curvature DifferentialGeometry.Geometry.Operator
open DifferentialGeometry.Analysis.Sobolev.Euclidean DeGiorgi
open BryantVerification.UpstreamAdapter BryantVerification.Symmetry BryantVerification.Killing
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace
set_option maxHeartbeats 600000

variable {M : Type*} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M] [SigmaCompactSpace M]
local notation "Base" => Model 3
local notation "dim" => Module.finrank ℝ Base
local notation "Euc" => EuclideanSpace ℝ (Fin dim)
private local instance : NeZero dim := ⟨by simp [Model]⟩

theorem vectorEnergy_approximants {g : SmoothRiemannianMetric (model 3) M}
    {f : C^∞⟮model 3, M; ℝ⟯} (V : VectorEnergySpace g f) :
    ∃ W : ℕ → VectorEnergyTest g f, Tendsto (fun n => (W n).toEnergy) atTop (𝓝 V) := by
  have hc : V ∈ closure (range (VectorEnergyTest.toEnergy (g := g) (f := f))) :=
    UniformSpace.Completion.denseRange_coe V
  obtain ⟨z, hz, hconv⟩ := mem_closure_iff_seq_limit.mp hc
  choose W hW using hz
  exact ⟨W, by simpa only [hW] using hconv⟩

/-- Every sequence converging in energy has the same local values and ordinary
derivatives as limits in L2.  This includes approximation independence. -/
theorem energyChartRealization_tendsto {g : SmoothRiemannianMetric (model 3) M}
    {f : C^∞⟮model 3, M; ℝ⟯} {κ : ℝ} (h : SteadyNoncollapsed3 g f κ)
    (α : M) {Ω : Set Euc} (hΩ : IsOpen Ω) (hc : IsCompact (closure Ω))
    (hs : closure Ω ⊆ toEuclidean (E := Base) '' (extChartAt (model 3) α).target)
    (V : VectorEnergySpace g f) (W : ℕ → VectorEnergyTest g f)
    (hW : Tendsto (fun n => (W n).toEnergy) atTop (𝓝 V)) (k : Fin 3) (i : Option (Fin dim)) :
    Tendsto (fun n => eLpNorm (fun z => energyChartJet α (W n).field k i z -
      energyChartRealization h α hΩ hc hs k i V z) 2 (volume.restrict Ω)) atTop (𝓝 0) := by
  have hR : Tendsto (fun n => energyChartJetLp α hΩ hc hs (W n) k i) atTop
      (𝓝 (energyChartRealization h α hΩ hc hs k i V)) := by
    simpa only [Function.comp_def, energyChartRealization_test] using
      ((energyChartRealization h α hΩ hc hs k i).continuous.tendsto V).comp hW
  apply (Lp.tendsto_Lp_iff_tendsto_eLpNorm''
    (fun n => energyChartJet α (W n).field k i)
    (fun n => energyChartJet_memLp α hΩ hc hs (W n) k i)
    (energyChartRealization h α hΩ hc hs k i V)
    (Lp.memLp (energyChartRealization h α hΩ hc hs k i V))).mp
  simpa only [Lp.toLp_coeFn, energyChartJetLp] using hR

/-- The derivative components of the extended map really are weak derivatives. -/
theorem energyChartRealization_isWeakPartial {g : SmoothRiemannianMetric (model 3) M}
    {f : C^∞⟮model 3, M; ℝ⟯} {κ : ℝ} (h : SteadyNoncollapsed3 g f κ)
    (α : M) {Ω : Set Euc} (hΩ : IsOpen Ω) (hc : IsCompact (closure Ω))
    (hs : closure Ω ⊆ toEuclidean (E := Base) '' (extChartAt (model 3) α).target)
    (V : VectorEnergySpace g f) (k : Fin 3) (j : Fin dim) :
    HasWeakPartialDeriv j (energyChartRealization h α hΩ hc hs k (some j) V)
      (energyChartRealization h α hΩ hc hs k none V) Ω := by
  obtain ⟨W, hW⟩ := vectorEnergy_approximants V
  exact hasWeakPartialDeriv_of_tendsto_eLpNorm (by norm_num) j
    (fun n => energyChartJet_memLp α hΩ hc hs (W n) k none)
    (fun n => energyChartJet_memLp α hΩ hc hs (W n) k (some j))
    (Lp.memLp _) (Lp.memLp _)
    (fun n => hasWeakPartialDeriv_of_contDiffOn hΩ
      (((energyChartComponent_smooth α (W n).field k).mono
        (subset_closure.trans hs)).of_le (by simp)) j)
    (energyChartRealization_tendsto h α hΩ hc hs V W hW k none)
    (energyChartRealization_tendsto h α hΩ hc hs V W hW k (some j))

/-- Actual scalar coordinate functions of the energy element, not an abstract
energy class or an assumed representative. -/
def energyChartRepresentative {g : SmoothRiemannianMetric (model 3) M}
    {f : C^∞⟮model 3, M; ℝ⟯} {κ : ℝ} (h : SteadyNoncollapsed3 g f κ)
    (α : M) {Ω : Set Euc} (hΩ : IsOpen Ω) (hc : IsCompact (closure Ω))
    (hs : closure Ω ⊆ toEuclidean (E := Base) '' (extChartAt (model 3) α).target)
    (V : VectorEnergySpace g f) (k : Fin 3) : Euc → ℝ :=
  energyChartRealization h α hΩ hc hs k none V

/-- Genuine W1,2 data: an L2 function, L2 partials, and all test-function identities. -/
def energyChartRepresentative_witness {g : SmoothRiemannianMetric (model 3) M}
    {f : C^∞⟮model 3, M; ℝ⟯} {κ : ℝ} (h : SteadyNoncollapsed3 g f κ)
    (α : M) {Ω : Set Euc} (hΩ : IsOpen Ω) (hc : IsCompact (closure Ω))
    (hs : closure Ω ⊆ toEuclidean (E := Base) '' (extChartAt (model 3) α).target)
    (V : VectorEnergySpace g f) (k : Fin 3) :
    MemW1pWitness 2 (energyChartRepresentative h α hΩ hc hs V k) Ω where
  memLp := Lp.memLp _
  weakGrad := fun z => WithLp.toLp 2 (fun j => energyChartRealization h α hΩ hc hs k (some j) V z)
  weakGrad_component_memLp := fun _j => Lp.memLp _
  isWeakGrad := energyChartRealization_isWeakPartial h α hΩ hc hs V k

theorem energyChartRepresentative_memWkp {g : SmoothRiemannianMetric (model 3) M}
    {f : C^∞⟮model 3, M; ℝ⟯} {κ : ℝ} (h : SteadyNoncollapsed3 g f κ)
    (α : M) {Ω : Set Euc} (hΩ : IsOpen Ω) (hc : IsCompact (closure Ω))
    (hs : closure Ω ⊆ toEuclidean (E := Base) '' (extChartAt (model 3) α).target)
    (V : VectorEnergySpace g f) (k : Fin 3) :
    MemWkp 1 2 (energyChartRepresentative h α hΩ hc hs V k) Ω :=
  MemWkp.one_iff_memW1p.mpr (energyChartRepresentative_witness h α hΩ hc hs V k).memW1p

/-- There is a nonempty coordinate ball carrying these W1,2 data around every
point of the chart target. -/
theorem energy_local_hone_ball {g : SmoothRiemannianMetric (model 3) M}
    {f : C^∞⟮model 3, M; ℝ⟯} {κ : ℝ} (h : SteadyNoncollapsed3 g f κ)
    (α : M) (V : VectorEnergySpace g f) {c : Euc}
    (hc : c ∈ toEuclidean (E := Base) '' (extChartAt (model 3) α).target) :
    ∃ r : ℝ, 0 < r ∧ ∃ (hcompact : IsCompact (closure (Metric.ball c r)))
      (hsub : closure (Metric.ball c r) ⊆
        toEuclidean (E := Base) '' (extChartAt (model 3) α).target),
      ∀ k : Fin 3, Nonempty (MemW1pWitness 2
        (energyChartRepresentative h α Metric.isOpen_ball hcompact hsub V k) (Metric.ball c r)) := by
  have hU : IsOpen (toEuclidean (E := Base) '' (extChartAt (model 3) α).target) :=
    (toEuclidean (E := Base)).isOpenMap _ (isOpen_extChartAt_target (I := model 3) α)
  obtain ⟨s, hs, hb⟩ := Metric.isOpen_iff.mp hU c hc
  let r := s / 2
  have hr : 0 < r := by dsimp [r]; positivity
  have hcb : Metric.closedBall c r ⊆ toEuclidean (E := Base) '' (extChartAt (model 3) α).target := by
    intro z hz
    apply hb
    exact Metric.mem_ball.mpr ((Metric.mem_closedBall.mp hz).trans_lt (by dsimp [r]; linarith))
  have hclosure : closure (Metric.ball c r) ⊆ Metric.closedBall c r :=
    closure_minimal Metric.ball_subset_closedBall Metric.isClosed_closedBall
  have hcompact : IsCompact (closure (Metric.ball c r)) :=
    (isCompact_closedBall c r).of_isClosed_subset isClosed_closure hclosure
  have hsub := hclosure.trans hcb
  exact ⟨r, hr, hcompact, hsub, fun k =>
    ⟨energyChartRepresentative_witness h α Metric.isOpen_ball hcompact hsub V k⟩⟩

/-- Coordinate functions and their weak partials are limits of every smooth
energy approximation, not just of the sequence used in the existence proof. -/
theorem energyChartRepresentative_approximation {g : SmoothRiemannianMetric (model 3) M}
    {f : C^∞⟮model 3, M; ℝ⟯} {κ : ℝ} (h : SteadyNoncollapsed3 g f κ)
    (α : M) {Ω : Set Euc} (hΩ : IsOpen Ω) (hc : IsCompact (closure Ω))
    (hs : closure Ω ⊆ toEuclidean (E := Base) '' (extChartAt (model 3) α).target)
    (V : VectorEnergySpace g f) (W : ℕ → VectorEnergyTest g f)
    (hW : Tendsto (fun n => (W n).toEnergy) atTop (𝓝 V)) (k : Fin 3) :
    Tendsto (fun n => eLpNorm (fun z => energyChartComponent α (W n).field k z -
      energyChartRepresentative h α hΩ hc hs V k z) 2 (volume.restrict Ω)) atTop (𝓝 0) ∧
    ∀ j, Tendsto (fun n => eLpNorm (fun z =>
      fderiv ℝ (energyChartComponent α (W n).field k) z (EuclideanSpace.single j 1) -
      (energyChartRepresentative_witness h α hΩ hc hs V k).weakGrad z j)
      2 (volume.restrict Ω)) atTop (𝓝 0) :=
  ⟨energyChartRealization_tendsto h α hΩ hc hs V W hW k none,
    fun j => energyChartRealization_tendsto h α hΩ hc hs V W hW k (some j)⟩

/-- A variational zero-Dirichlet solution with actual local W1,2 coordinates
on every relatively compact open chart domain. -/
theorem steady_sublevel_dirichlet_local_hone_solution
    {g : SmoothRiemannianMetric (model 3) M} {f : C^∞⟮model 3, M; ℝ⟯} {κ : ℝ}
    (h : SteadyNoncollapsed3 g f κ) (p : M) (U : SmoothVectorField M) (R : ℝ) :
    ∃ V : DirichletEnergySpace g f {x | shiftedPotential f p x < R},
      (∀ φ : VectorEnergyTest g f,
        tsupport (φ.field : ∀ x, TangentSpace (model 3) x) ⊆ {x | shiftedPotential f p x < R} →
        ⟪(V : VectorEnergySpace g f), φ.toEnergy⟫_ℝ = vectorEnergyPair g f U φ.field) ∧
      ∀ (α : M) (Ω : Set Euc) (hΩ : IsOpen Ω) (hc : IsCompact (closure Ω))
        (hs : closure Ω ⊆ toEuclidean (E := Base) '' (extChartAt (model 3) α).target) (k : Fin 3),
        Nonempty (MemW1pWitness 2
          (energyChartRepresentative h α hΩ hc hs (V : VectorEnergySpace g f) k) Ω) := by
  obtain ⟨V, hweak, _⟩ := steady_sublevel_dirichlet_energy_solution h p U R
  exact ⟨V, hweak, fun α Ω hΩ hc hs k =>
    ⟨energyChartRepresentative_witness h α hΩ hc hs (V : VectorEnergySpace g f) k⟩⟩

end BryantVerification.VectorTransport
