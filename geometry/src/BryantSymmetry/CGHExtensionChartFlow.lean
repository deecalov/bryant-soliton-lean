import BryantSymmetry.SteadyCGHTensor
import BryantSymmetry.CGHMetricGerms
import BryantSymmetry.CGHChartWindow
import BryantSymmetry.CGHSourceSmoothness
import BryantSymmetry.SteadyCGHAxisLimit
import BryantSymmetry.RescaledGramConvergence

/-! The metric extensions of half-line Cheeger–Gromov–Hamilton data as a `ChartMetricFlow`.

The sequence statements of Parts 27–30 need metrics on one manifold forming a
`ChartMetricFlow` over an open set `U` of space-time. For half-line data
`co : HalfLineMetricConvergenceData Phi R bf hsrc htgt` these are the extensions
`supMetric (gSeqExt Phi R bf hsrc htgt (co.φ (N + n)) t)` on the limit manifold, for times
`t < 0`, over the charts with values in `Model 3`. The extensions are Ricci flows only on the
cores `bf.grow`, and their smoothness in time is known through the source metrics, so the
statement is over a *window*: an open set `U` whose points lie, for every index of the tail,
in the chart of the source domain and in the core.

* `cgh_metric_gram_eq_on_open`: the Gram matrices of the source metric and of the extension
  coincide on an open neighbourhood of a core point, for all times at once;
* `cgh_extension_gram_contDiffAt`: the Gram matrices and the inverse Gram matrices of the
  extensions are jointly smooth in time and coordinates at the core points, for regular
  times;
* `cgh_extension_flow`: the Ricci flow equation of the extensions at the core points for
  negative times, in the charts with values in `Model 3`;
* `CGHWindow`, `cgh_exists_window`: windows, and their existence over compact subsets of a
  chart;
* `cgh_extension_convergence`: the extensions of the tail converge to the limit metrics in the
  intrinsic norms, uniformly on compact sets of negative times;
* **`cgh_extension_chartMetricFlow`**: the extensions of the tail form a `ChartMetricFlow`
  over every window of negative times;
* **`cgh_rescaled_chartGram_jets_tendsto`**: for ratios `c n → c'` and factors `a n → a'`, the
  jets of the Gram matrices of the extensions at the times `c n s`, multiplied by `a n`,
  converge to those of the limit metric at the time `c' s`, multiplied by `a'` — the
  convergence of the parabolically rescaled metrics of the data (Part 33). -/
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
open BryantVerification.CGHCoordinates
set_option maxHeartbeats 2400000
set_option backward.isDefEq.respectTransparency false
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace
local notation "E3" => EuclideanSpace ℝ (Fin 3)
local notation "ST3" => WithLp 2 (ℝ × E3)
local notation "Idx" => Fin (Module.finrank ℝ (Model 3))
attribute [local instance] PointedRiemannianManifold.topology PointedRiemannianManifold.charted
  PointedRiemannianManifold.smooth PointedRiemannianManifold.t2 PointedRiemannianManifold.sigmaCompact
attribute [local instance] PointedFlowData.topology PointedFlowData.charted
  PointedFlowData.smooth PointedFlowData.t2 PointedFlowData.sigmaCompact
attribute [local instance] sourceDomTop sourceDomCharted sourceDomSmooth sourceDomT2
  cghSupCharted cghSup_isManifold
variable {X : PointedFlowSeq.{u,0,0} (I := I3)} {P : PointedRiemannianManifold.{u,0,0} I3}
  {phi : ℕ → ℕ} (Phi : PointedCGHMaps X P phi) (R : SmoothRiemannianMetric I3 P.M)
  (bf : BumpFamily Phi) (hsrc : SourceIsSigmaCompact Phi) (htgt : TargetIsSigmaCompact Phi)

/-- **The Gram matrices of the source metric and of its extension coincide on an open
neighbourhood of a core point, for all times.** -/
theorem cgh_metric_gram_eq_on_open (k : ℕ) (α : SourceDomain Phi k) {y : Model 3}
    (hy : y ∈ (extChartAt (model 3) α).target)
    (hgrow : (extChartAt (model 3) (α : P.M)).symm y ∈ bf.grow k) :
    ∃ V : Set (Model 3), IsOpen V ∧ y ∈ V ∧ ∀ z ∈ V, ∀ (t : ℝ) (i j : Idx),
      chartGramOnE (supMetric (sourceMetric Phi hsrc htgt k t)) α i j z =
        chartGramOnE (supMetric (gSeqExt Phi R bf hsrc htgt k t)) (α : P.M) i j z := by
  obtain ⟨W,hW,hyW,hWs,hinner⟩ := cgh_metric_inner_neighborhood Phi R bf hsrc htgt k hgrow
  have hyP := (cghSup_open_target (sourceOpen Phi k) α y).mp hy
  have hcont := continuousAt_extChartAt_symm'' (I := model 3) hyP.1
  have hnear : ∀ᶠ z in 𝓝 y, (extChartAt (model 3) (α : P.M)).symm z ∈ W :=
    hcont.preimage_mem_nhds (hW.mem_nhds hyW)
  have hev : ∀ᶠ z in 𝓝 y, ∀ (t : ℝ) (i j : Idx),
      chartGramOnE (supMetric (sourceMetric Phi hsrc htgt k t)) α i j z =
        chartGramOnE (supMetric (gSeqExt Phi R bf hsrc htgt k t)) (α : P.M) i j z := by
    filter_upwards [hnear,(isOpen_extChartAt_target (I := model 3) α).mem_nhds hy] with z hz hzα
    intro t i j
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
        congrArg₂ (fun v w : Model 3 =>
          (supMetric (sourceMetric Phi hsrc htgt k t)).inner s v w) hti htj
      _ = (supMetric (gSeqExt Phi R bf hsrc htgt k t)).inner (s : P.M)
          (trivFromE (model 3) (α : P.M) (s : P.M) (chartModelBasis (Model 3) i))
          (trivFromE (model 3) (α : P.M) (s : P.M) (chartModelBasis (Model 3) j)) :=
        hinner (s : P.M) (by rwa [he]) t _ _ s.property
      _ = _ := by
        rw [show (s : P.M) = _ from he]
        rfl
  obtain ⟨V, hV, hVo, hyV⟩ := eventually_nhds_iff.mp hev
  exact ⟨V, hVo, hyV, hV⟩

/-- **The Gram matrices and the inverse Gram matrices of the extensions are jointly smooth at
the core points, for regular times.** -/
theorem cgh_extension_gram_contDiffAt (k : ℕ) (α : SourceDomain Phi k) {t : ℝ} {y : Model 3}
    (ht : t ∈ X.D.regular) (hy : y ∈ (extChartAt (model 3) α).target)
    (hgrow : (extChartAt (model 3) (α : P.M)).symm y ∈ bf.grow k) (i j : Idx) :
    ContDiffAt ℝ ∞ (fun q : ℝ × Model 3 =>
        chartGramOnE (supMetric (gSeqExt Phi R bf hsrc htgt k q.1)) (α : P.M) i j q.2) (t, y) ∧
      ContDiffAt ℝ ∞ (fun q : ℝ × Model 3 =>
        chartInvGramOnE (supMetric (gSeqExt Phi R bf hsrc htgt k q.1)) (α : P.M) i j q.2)
        (t, y) := by
  obtain ⟨V, hVo, hyV, hV⟩ := cgh_metric_gram_eq_on_open Phi R bf hsrc htgt k α hy hgrow
  have hsm := metric_smooth_gram_joint (fun t => supMetric (sourceMetric Phi hsrc htgt k t))
    (cgh_source_metric_smooth Phi hsrc htgt k) α
  have hyi : y ∈ interior (extChartAt (model 3) α).target := by
    rw [(isOpen_extChartAt_target (I := model 3) α).interior_eq]
    exact hy
  have hnear : ∀ᶠ q : ℝ × Model 3 in 𝓝 (t, y), q.2 ∈ V :=
    (hVo.eventually_mem hyV).prod_inr_nhds t
  constructor
  · refine (hsm i j ht hyi).congr_of_eventuallyEq ?_
    filter_upwards [hnear] with q hq
    exact (hV q.2 hq q.1 i j).symm
  · refine (chartInvGramOnE_joint_contDiffAt _ α hsm i j ht hyi).congr_of_eventuallyEq ?_
    filter_upwards [hnear] with q hq
    have hgerm : ∀ a b : Idx,
        chartGramOnE (supMetric (gSeqExt Phi R bf hsrc htgt k q.1)) (α : P.M) a b =ᶠ[𝓝 q.2]
          chartGramOnE (supMetric (sourceMetric Phi hsrc htgt k q.1)) α a b := by
      intro a b
      filter_upwards [hVo.mem_nhds hq] with z hz
      exact (hV z hz q.1 a b).symm
    exact (inverseGram_germ _ _ (α : P.M) α hgerm i j).eq_of_nhds

/-- **The Ricci flow equation of the extensions at the core points, in the charts with values
in `Model 3`.** -/
theorem cgh_extension_flow (hD : X.D = ancientTimeInterval) (k : ℕ) {t : ℝ} (ht : t < 0)
    {x : P.M} (hx : x ∈ bf.grow k) (v w : TangentSpace (model 3) x) :
    HasDerivAt (fun s => (supMetric (gSeqExt Phi R bf hsrc htgt k s)).inner x v w)
      ((-2 : ℝ) * ricciTensor (supMetric (gSeqExt Phi R bf hsrc htgt k t)) x v w) t := by
  have hreg : Iio (0:ℝ) ⊆ X.D.regular := by rw [hD]; exact Subset.rfl
  have hwin : Icc (t-1) (t/2) ⊆ X.D.regular := fun s hs =>
    hreg (show s < 0 by linarith [hs.2])
  have hd := (gSeqExt_pde Phi R bf hsrc htgt k (t-1) (t/2) t hwin
    ⟨by linarith, by linarith⟩ x hx (r17EuclideanEquiv v) (r17EuclideanEquiv w)).hasDerivAt
    (Icc_mem_nhds (by linarith) (by linarith))
  simpa only [supMetric_inner, supMetric_ricci] using hd

/-- A window of the tail `ρ` over the chart at `α`: for every index, `α` lies in the source
domain, and the points of `U` lie in the chart of the source domain at `α` and in the
core. -/
def CGHWindow (ρ : ℕ → ℕ) (α : P.M) (U : Set ST3) : Prop :=
  ∀ n, ∃ hx : α ∈ Phi.source (ρ n), ∀ z ∈ U,
    (stCoord z).2 ∈ (extChartAt (model 3) (⟨α,hx⟩ : SourceDomain Phi (ρ n))).target ∧
      (extChartAt (model 3) α).symm (stCoord z).2 ∈ bf.grow (ρ n)

/-- The centre of the chart of the `n`-th source domain of a window. -/
def CGHWindow.centre {ρ : ℕ → ℕ} {α : P.M} {U : Set ST3} (hw : CGHWindow Phi bf ρ α U)
    (n : ℕ) : SourceDomain Phi (ρ n) := ⟨α, (hw n).choose⟩

theorem CGHWindow.target {ρ : ℕ → ℕ} {α : P.M} {U : Set ST3} (hw : CGHWindow Phi bf ρ α U)
    (n : ℕ) {z : ST3} (hz : z ∈ U) :
    (stCoord z).2 ∈ (extChartAt (model 3) (hw.centre Phi bf n)).target :=
  ((hw n).choose_spec z hz).1

theorem CGHWindow.core {ρ : ℕ → ℕ} {α : P.M} {U : Set ST3} (hw : CGHWindow Phi bf ρ α U)
    (n : ℕ) {z : ST3} (hz : z ∈ U) :
    (extChartAt (model 3) α).symm (stCoord z).2 ∈ bf.grow (ρ n) :=
  ((hw n).choose_spec z hz).2

/-- **Windows exist over compact subsets of a chart**: for a tail of a strictly monotone
sequence of indices, every set of space-time lying over a compact subset of the chart is a
window. -/
theorem cgh_exists_window {φ : ℕ → ℕ} (hφ : StrictMono φ) (α : P.M) {K : Set (Model 3)}
    (hK : IsCompact K) (hKt : K ⊆ (extChartAt (model 3) α).target) :
    ∃ N : ℕ, ∀ U : Set ST3, (∀ z ∈ U, (stCoord z).2 ∈ K) →
      CGHWindow Phi bf (fun n => φ (N + n)) α U := by
  obtain ⟨N, hN⟩ := eventually_atTop.mp (cgh_eventually_chart_window Phi bf φ hφ α hK hKt)
  refine ⟨N, fun U hU n => ?_⟩
  obtain ⟨hx, hall⟩ := hN (N + n) (Nat.le_add_right N n)
  exact ⟨hx, fun z hz => hall _ (hU z hz)⟩

variable (co : HalfLineMetricConvergenceData Phi R bf hsrc htgt)

/-- **The extensions of a tail converge to the limit metrics in the intrinsic norms,
uniformly on compact sets of negative times.** -/
theorem cgh_extension_convergence (N : ℕ) :
    ∀ T : Set ℝ, IsCompact T → T ⊆ Iio (0:ℝ) → ∀ K : Set P.M, IsCompact K →
      ∀ r : ℕ, ∀ ε : ℝ, 0 < ε → ∃ N' : ℕ, ∀ n ≥ N', ∀ t ∈ T,
        metricDerivNormSupOn K r (supMetric (gSeqExt Phi R bf hsrc htgt (co.φ (N + n)) t))
          (supMetric (co.gInf t)) (supMetric R) < ε := by
  intro T hT hTS
  obtain ⟨a, ha⟩ := hT.bddBelow
  obtain ⟨m, hm⟩ := exists_nat_ge (-a)
  refine supMetric_uniform_convergence R
    (fun n t => gSeqExt Phi R bf hsrc htgt (co.φ (N + n)) t) co.gInf T ?_
  intro K hK r ε hε
  obtain ⟨k₀, hk₀⟩ := (co.convergenceOn m).convergence K hK r ε hε
  exact ⟨k₀, fun n hn t ht => hk₀ (N + n) (by omega) t
    ⟨by linarith [ha ht], le_of_lt (hTS ht)⟩⟩

/-- **The extensions of a tail of half-line data form a `ChartMetricFlow` over every window
of negative times.** -/
theorem cgh_extension_chartMetricFlow (hD : X.D = ancientTimeInterval) (α : P.M)
    {U : Set ST3} (hUo : IsOpen U) (N : ℕ)
    (hU : ∀ z ∈ U, (stCoord z).1 ∈ Iio (0:ℝ) ∧ (stCoord z).2 ∈ (extChartAt (model 3) α).target)
    (hw : CGHWindow Phi bf (fun n => co.φ (N + n)) α U) :
    ChartMetricFlow U
      (fun n t => supMetric (gSeqExt Phi R bf hsrc htgt (co.φ (N + n)) t)) α := by
  have hreg : Iio (0:ℝ) ⊆ X.D.regular := by rw [hD]; exact Subset.rfl
  have hcarrier : X.D.carrier = Iic (0:ℝ) := by rw [hD]; rfl
  have hg := supMetric_smooth _ (co.metricSmooth Phi hcarrier hreg)
  have hconv := cgh_extension_convergence Phi R bf hsrc htgt co N
  have hj : ∀ T : Set ℝ, IsCompact T → T ⊆ Iio (0:ℝ) → ∀ K : Set (Model 3), IsCompact K →
      K ⊆ (extChartAt (model 3) α).target → ∀ r : ℕ, ∃ C : ℝ, ∀ᶠ n in atTop, ∀ i j : Idx,
        ∀ t ∈ T, ∀ y ∈ K, ‖iteratedFDeriv ℝ r (chartGramOnE
          (supMetric (gSeqExt Phi R bf hsrc htgt (co.φ (N + n)) t)) α i j) y‖ ≤ C := by
    intro T hT hTS K hK hKt r
    obtain ⟨C, -, hC⟩ := eventually_bounded_metric_spatial_jets (supMetric R)
      (fun n t => supMetric (gSeqExt Phi R bf hsrc htgt (co.φ (N + n)) t))
      (fun t => supMetric (co.gInf t)) hg (hTS.trans hreg) hT (hconv T hT hTS) α hK hKt r
    exact ⟨C, hC.mono fun n hn i j t ht y hy => hn r le_rfl i j t ht y hy⟩
  have hi : ∀ T : Set ℝ, IsCompact T → T ⊆ Iio (0:ℝ) → ∀ K : Set (Model 3), IsCompact K →
      K ⊆ (extChartAt (model 3) α).target → ∃ C : ℝ, ∀ᶠ n in atTop, ∀ i j : Idx,
        ∀ t ∈ T, ∀ y ∈ K, |chartInvGramOnE
          (supMetric (gSeqExt Phi R bf hsrc htgt (co.φ (N + n)) t)) α i j y| ≤ C := by
    intro T hT hTS K hK hKt
    obtain ⟨C, -, hC⟩ := normed_eventually_bounded_inverse_metric_entries (supMetric R)
      (fun n t => supMetric (gSeqExt Phi R bf hsrc htgt (co.φ (N + n)) t))
      (fun t => supMetric (co.gInf t)) hg (hTS.trans hreg) hT (hconv T hT hTS) α hK hKt
    exact ⟨C, hC⟩
  have hjoint : ∀ n (i j : Idx), ∀ z ∈ U,
      ContDiffAt ℝ ∞ (fun q : ℝ × Model 3 => chartGramOnE
          (supMetric (gSeqExt Phi R bf hsrc htgt (co.φ (N + n)) q.1)) α i j q.2) (stCoord z) ∧
        ContDiffAt ℝ ∞ (fun q : ℝ × Model 3 => chartInvGramOnE
          (supMetric (gSeqExt Phi R bf hsrc htgt (co.φ (N + n)) q.1)) α i j q.2) (stCoord z) :=
    fun n i j z hz => cgh_extension_gram_contDiffAt Phi R bf hsrc htgt (co.φ (N + n))
      (hw.centre Phi bf n) (hreg (hU z hz).1) (hw.target Phi bf n hz) (hw.core Phi bf n hz) i j
  have hgs : ∀ n (i j : Idx), ContDiffOn ℝ ∞ (gramL
      (fun n t => supMetric (gSeqExt Phi R bf hsrc htgt (co.φ (N + n)) t)) α n i j) U :=
    fun n i j => lift_contDiffOn_of_contDiffAt fun z hz => (hjoint n i j z hz).1
  exact
    { target := fun z hz => (hU z hz).2
      gram_smooth := hgs
      inv_smooth := fun n i j => lift_contDiffOn_of_contDiffAt fun z hz => (hjoint n i j z hz).2
      gram_bdd := fun i j σ => locBdd_sDl_of_sliceJetBdd hUo (fun n => hgs n i j)
        (gram_sliceJetBdd _ α isOpen_Iio hU hj i j) σ
      inv_bdd := fun i j => inv_locBdd _ α isOpen_Iio hU hi i j
      flow := fun n i j z hz => chartGram_flow _ α (hU z hz).2
        (fun v w => cgh_extension_flow Phi R bf hsrc htgt hD (co.φ (N + n)) (hU z hz).1
          (hw.core Phi bf n hz) v w) i j }

/-- **Convergence of the parabolically rescaled metrics of half-line data in a chart.** -/
theorem cgh_rescaled_chartGram_jets_tendsto (hD : X.D = ancientTimeInterval) (N : ℕ) (α : P.M)
    (i j : Idx) {K : Set (Model 3)} (hK : IsCompact K)
    (hKt : K ⊆ (extChartAt (model 3) α).target) (r : ℕ)
    {c : ℕ → ℝ} {c' : ℝ} (hc : Tendsto c atTop (𝓝 c')) {a : ℕ → ℝ} {a' : ℝ}
    (ha : Tendsto a atTop (𝓝 a')) {S : Set ℝ} (hS : IsCompact S)
    (hSneg : ∀ s ∈ S, c' * s < 0) {ε : ℝ} (hε : 0 < ε) :
    ∀ᶠ n in atTop, ∀ s ∈ S, ∀ y ∈ K,
      ‖a n • iteratedFDeriv ℝ r (chartGramOnE
          (supMetric (gSeqExt Phi R bf hsrc htgt (co.φ (N + n)) (c n * s))) α i j) y -
        a' • iteratedFDeriv ℝ r (chartGramOnE (supMetric (co.gInf (c' * s))) α i j) y‖ ≤ ε := by
  have hreg : Iio (0:ℝ) ⊆ X.D.regular := by rw [hD]; exact Subset.rfl
  have hreg' : X.D.regular ⊆ Iio (0:ℝ) := by rw [hD]; exact Subset.rfl
  have hcarrier : X.D.carrier = Iic (0:ℝ) := by rw [hD]; rfl
  have hg := supMetric_smooth _ (co.metricSmooth Phi hcarrier hreg)
  exact rescaled_chartGram_jets_tendsto (supMetric R)
    (fun n t => supMetric (gSeqExt Phi R bf hsrc htgt (co.φ (N + n)) t))
    (fun t => supMetric (co.gInf t)) hg
    (fun T hT hTS => cgh_extension_convergence Phi R bf hsrc htgt co N T hT (hTS.trans hreg'))
    α i j hK hKt r hc ha hS (fun s hs => hreg (hSneg s hs)) hε

end BryantVerification.TensorChart
