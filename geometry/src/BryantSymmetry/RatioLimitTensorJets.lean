import BryantSymmetry.FlowedCGHTensorJets

/-! Interior estimates for the transported kernel tensors on the whole window of accepted
times, for base points whose ratios of the two normalizations converge.

`steady_cgh_tensor_hnorm_of_levels` (Part 34) gives the bound for the norms over windows with
accepted times in `(-clo (1 - σ), 0)`, for an eventual lower bound `clo` of the ratios
`(r n/C) R(y n)`. When the ratios converge to `c`, every `clo < c` is an eventual lower bound,
and the hypothesis on the norms of `steady_cgh_tensor_jet_bounds` is local, so it holds over
every window with accepted times in `(-c (1 - σ), 0)`:

* **`steady_cgh_tensor_hnorm_of_ratio_tendsto`**: the bound for the norms near every point of
  such a window (at a point with the time `t₀` the lower bound
  `clo = (c - t₀/(1 - σ))/2` is used);
* **`steady_cgh_tensor_jet_bounds_of_ratio_tendsto`**,
  **`steady_cgh_tensor_smooth_subsequence_of_ratio_tendsto`**: the estimates of all orders and
  the `C^∞` convergent subsequence over such windows.

The level time `t = (1 - σ) + t'/c n` of an accepted time `t' ∈ (-c (1 - σ), 0)` tends to
`(1 - σ) + t'/c ∈ (0, 1 - σ)`: these windows correspond to the whole interval of the level
times before the base time. -/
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
local notation "J" => Fin 3 × Fin 3
attribute [local instance] PointedRiemannianManifold.topology PointedRiemannianManifold.charted
  PointedRiemannianManifold.smooth PointedRiemannianManifold.t2 PointedRiemannianManifold.sigmaCompact
attribute [local instance] PointedFlowData.topology PointedFlowData.charted
  PointedFlowData.smooth PointedFlowData.t2 PointedFlowData.sigmaCompact
attribute [local instance] sourceDomTop sourceDomCharted sourceDomSmooth sourceDomT2
  targetDomTop targetDomCharted targetDomSmooth targetDomT2 cghSupCharted cghSup_isManifold
variable {M : Type u} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M] [SigmaCompactSpace M]
  {g : SmoothRiemannianMetric (model 3) M} {f : C^∞⟮model 3,M;ℝ⟯} {κ : ℝ}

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
  {P : PointedRiemannianManifold.{u,0,0} I3} {phi : ℕ → ℕ} (hphi : StrictMono phi)
  (Phi : PointedCGHMaps (steadyNormalizedSeq h p y) P phi)
  (R₀ : SmoothRiemannianMetric I3 P.M) (hR₀ : RiemannianMetricComplete R₀)
  (bf : BumpFamily Phi) (hsrc : SourceIsSigmaCompact Phi) (htgt : TargetIsSigmaCompact Phi)
  (co : HalfLineMetricConvergenceData Phi R₀ bf hsrc htgt) (hconn : ConnectedSpace P.M)
include hb hB hC hσ hid hR hr hp hlev hratio hH hphi hR₀ hconn

/-- **The hypothesis on the norms of `steady_cgh_tensor_jet_bounds`, over a window with
accepted times in `(-c (1 - σ), 0)`**, for base points whose ratios of the normalizations
converge to `c`. -/
theorem steady_cgh_tensor_hnorm_of_ratio_tendsto (α : P.M) {U : Set ST3} (N : ℕ)
    (hU : ∀ z ∈ U, (stCoord z).1 ∈ Ioo (-(c*(1-σ))) (0:ℝ) ∧
      (stCoord z).2 ∈ (extChartAt (model 3) α).target) :
    ∀ z₀ ∈ U, ∃ ρ : ℝ, 0 < ρ ∧ ∃ K : ℝ, ∀ᶠ n in atTop, ∀ z ∈ parabolicCylinder ρ,
      metricTensorNorm g (H (phi (co.φ (N + n))))
        ((tensorSequenceFlow h).phi
          ((metricScalarAt g (y (phi (co.φ (N + n)))))⁻¹ * (stCoord (z₀ + z)).1)
          (Phi.map (co.φ (N + n)) ((extChartAt (model 3) α).symm (stCoord (z₀ + z)).2))) ≤ K := by
  intro z₀ hz₀
  have ht := (hU z₀ hz₀).1
  have hσ' : 0 < 1-σ := by linarith [hσ.2]
  obtain ⟨clo, hclodef⟩ : ∃ clo : ℝ, clo = (c + -(stCoord z₀).1/(1-σ))/2 := ⟨_, rfl⟩
  have hq : -(stCoord z₀).1/(1-σ) < c := by
    rw [div_lt_iff₀ hσ']
    linarith [ht.1]
  have hq0 : 0 < -(stCoord z₀).1/(1-σ) := div_pos (by linarith [ht.2]) hσ'
  have hclo : 0 < clo := by
    rw [hclodef]
    linarith
  have hcloc : clo < c := by
    rw [hclodef]
    linarith
  have hlo : -(clo*(1-σ)) < (stCoord z₀).1 := by
    have h1 : -(stCoord z₀).1/(1-σ) < clo := by
      rw [hclodef]
      linarith
    have h2 := (div_lt_iff₀ hσ').mp h1
    linarith
  have hrat : ∀ᶠ n in atTop, clo ≤ r n/C*metricScalarAt g (y n) :=
    (hratio.eventually (lt_mem_nhds hcloc)).mono fun n hn => hn.le
  exact steady_cgh_tensor_hnorm_of_levels h p hb hB hC hσ hclo hid hR hr hp y hlev hrat H hH hphi
    Phi R₀ hR₀ bf hsrc htgt co hconn α
    (U := U ∩ {z | (stCoord z).1 ∈ Ioo (-(clo*(1-σ))) (0:ℝ)}) N
    (fun z hz => ⟨hz.2, (hU z hz.1).2⟩) z₀ ⟨hz₀, hlo, ht.2⟩

/-- **Interior estimates of all orders over a window with accepted times in
`(-c (1 - σ), 0)`**, for base points whose ratios of the normalizations converge to `c`. -/
theorem steady_cgh_tensor_jet_bounds_of_ratio_tendsto
    (hH0 : ∀ k, tensorDriftField g f (H k) = 0)
    (α : P.M) {U : Set ST3} (hUo : IsOpen U) (N : ℕ)
    (hU : ∀ z ∈ U, (stCoord z).1 ∈ Ioo (-(c*(1-σ))) (0:ℝ) ∧
      (stCoord z).2 ∈ (extChartAt (model 3) α).target)
    (hw : CGHWindow Phi bf (fun n => co.φ (N + n)) α U)
    (ab : J) (j : ℕ) {K : Set ST3} (hK : IsCompact K) (hKU : K ⊆ U) :
    ∃ Cb : ℝ, ∀ᶠ n in atTop, ∀ z ∈ K,
      ‖iteratedFDeriv ℝ j (tensorComponent (hw.centre Phi bf n)
        (cghWindowTensor h p y Phi (fun n => co.φ (N + n)) H n) ab) z‖ ≤ Cb :=
  steady_cgh_tensor_jet_bounds h p y Phi R₀ bf hsrc htgt co α hUo N
    (fun z hz => ⟨(hU z hz).1.2, (hU z hz).2⟩) hw H hH0
    (steady_cgh_tensor_hnorm_of_ratio_tendsto h p hb hB hC hσ hid hR hr hp y hlev hratio H hH
      hphi Phi R₀ hR₀ bf hsrc htgt co hconn α N hU) ab j hK hKU

/-- **A `C^∞` convergent subsequence of the components over a window with accepted times in
`(-c (1 - σ), 0)`.** -/
theorem steady_cgh_tensor_smooth_subsequence_of_ratio_tendsto
    (hH0 : ∀ k, tensorDriftField g f (H k) = 0)
    (α : P.M) {U : Set ST3} (hUo : IsOpen U) (N : ℕ)
    (hU : ∀ z ∈ U, (stCoord z).1 ∈ Ioo (-(c*(1-σ))) (0:ℝ) ∧
      (stCoord z).2 ∈ (extChartAt (model 3) α).target)
    (hw : CGHWindow Phi bf (fun n => co.φ (N + n)) α U) :
    ∃ (s : ℕ → ℕ) (v : J → ST3 → ℂ), StrictMono s ∧ ∀ ab, ContDiffOn ℝ ∞ (v ab) U ∧
      MapCInfConvergenceOnCompacts U
        (fun n => tensorComponent (hw.centre Phi bf (s n))
          (cghWindowTensor h p y Phi (fun n => co.φ (N + n)) H (s n)) ab) (v ab) :=
  steady_cgh_tensor_smooth_subsequence h p y Phi R₀ bf hsrc htgt co α hUo N
    (fun z hz => ⟨(hU z hz).1.2, (hU z hz).2⟩) hw H hH0
    (steady_cgh_tensor_hnorm_of_ratio_tendsto h p hb hB hC hσ hid hR hr hp y hlev hratio H hH
      hphi Phi R₀ hR₀ bf hsrc htgt co hconn α N hU)

end BryantVerification.TensorChart
