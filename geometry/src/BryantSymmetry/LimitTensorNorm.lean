import BryantSymmetry.LimitTensorHeat
import BryantSymmetry.TensorNormCoordinates

/-! The norms of the kernel tensors converge to the norm of the limit tensor field.

For a window of half-line data and a family `A` of two-tensor fields on the limit manifold
whose components at a point of the window are the limits of the components of the
transported kernel tensors along a subsequence `s` of the indices of the data:

* **`window_norm_tendsto`**: the norms `|H|_g` of the kernel tensors at the flowed images of
  the point of the chart converge, along `s`, to the norm of `A` in the limit metric at this
  point. The norm of the transported tensor in the source metric is the norm of the kernel
  tensor on the soliton (`steady_cgh_tensor_norm`, Part 32); in the chart it is
  `g^{ik} g^{jl} T_{ij} T_{kl}` (`metricTensorNorm_sq_chart`), the inverse matrices of the
  source metrics are those of the extensions (equal Gram germs) and converge
  (`cgh_window_geo_tendsto`);
* `limit_tensor_norm_le`: an eventual bound for these norms of the kernel tensors is a bound
  for the norm of the limit. -/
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
local notation "Idx" => Fin (Module.finrank ℝ (Model 3))
attribute [local instance] PointedRiemannianManifold.topology PointedRiemannianManifold.charted
  PointedRiemannianManifold.smooth PointedRiemannianManifold.t2 PointedRiemannianManifold.sigmaCompact
attribute [local instance] PointedFlowData.topology PointedFlowData.charted
  PointedFlowData.smooth PointedFlowData.t2 PointedFlowData.sigmaCompact
attribute [local instance] sourceDomTop sourceDomCharted sourceDomSmooth sourceDomT2
  targetDomTop targetDomCharted targetDomSmooth targetDomT2 cghSupCharted cghSup_isManifold

variable {M : Type u} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M] [SigmaCompactSpace M]
  {g : SmoothRiemannianMetric (model 3) M} {f : C^∞⟮model 3,M;ℝ⟯} {κ : ℝ}
variable (h : SteadyNoncollapsed3 g f κ) (p : M) (y : ℕ → M)
  {P : PointedRiemannianManifold.{u,0,0} I3} {phi : ℕ → ℕ}
  (Phi : PointedCGHMaps (steadyNormalizedSeq h p y) P phi)
  {R₀ : SmoothRiemannianMetric I3 P.M} {bf : BumpFamily Phi}
  {hsrc : SourceIsSigmaCompact Phi} {htgt : TargetIsSigmaCompact Phi}
  (co : HalfLineMetricConvergenceData Phi R₀ bf hsrc htgt) {lo : ℝ}
  (H : ℕ → Tensor0SField (I := model 3) (M := M) (n := ∞) 2)

/-- **The norms of the kernel tensors at the flowed images of a point of a window converge
to the norm of the limit tensor field**, along a subsequence on which the components at the
point converge. -/
theorem window_norm_tendsto (W : CGHTensorWindow co lo) {s : ℕ → ℕ} (hs : StrictMono s)
    (A : ℝ → Tensor0SField (I := model 3) (M := P.M) (n := ∞) 2) {z : ST3} (hz : z ∈ W.U)
    (hcomp : ∀ ab, Tendsto (fun k => windowComponent h p y co W H (s k) ab z) atTop
      (𝓝 (tensorComponent W.α A ab z))) :
    Tendsto (fun k => metricTensorNorm g (H (phi (co.φ (s k))))
        ((tensorSequenceFlow h).phi
          ((metricScalarAt g (y (phi (co.φ (s k)))))⁻¹ * (stCoord z).1)
          (Phi.map (co.φ (s k)) ((extChartAt (model 3) W.α).symm (stCoord z).2))))
      atTop (𝓝 (metricTensorNorm (supMetric (co.gInf (stCoord z).1)) (A (stCoord z).1)
        ((extChartAt (model 3) W.α).symm (stCoord z).2))) := by
  have hsub : Tendsto (fun n => s n - W.N) atTop atTop :=
    (tendsto_sub_atTop_nat W.N).comp hs.tendsto_atTop
  have hgeo := (cgh_window_geo_tendsto h p y Phi co W hz).1.comp hsub
  have hinv : Tendsto (fun k => (localMetricMatrix
      (supMetric (sourceMetric Phi hsrc htgt (co.φ (W.N + (s k - W.N))) (stCoord z).1))
      (W.window.centre Phi bf (s k - W.N)) (stCoord z).2)⁻¹) atTop
      (𝓝 ((localMetricMatrix (supMetric (co.gInf (stCoord z).1)) W.α (stCoord z).2)⁻¹)) := by
    refine Tendsto.congr (fun k => ?_) hgeo
    exact (chart_geometry_eq_of_gram_germ
      (supMetric (gSeqExt Phi R₀ bf hsrc htgt (co.φ (W.N + (s k - W.N))) (stCoord z).1))
      (supMetric (sourceMetric Phi hsrc htgt (co.φ (W.N + (s k - W.N))) (stCoord z).1))
      W.α (W.window.centre Phi bf (s k - W.N)) (W.mem z hz).2
      (W.window.target Phi bf (s k - W.N) hz)
      (fun i j => cghWindow_germ Phi R₀ bf hsrc htgt W.window (s k - W.N) hz i j)).1
  have hcomp' : ∀ a b : Fin 3, Tendsto (fun k => chartMatrix (W.window.centre Phi bf (s k - W.N))
      (cghWindowTensor h p y Phi (fun n => co.φ (W.N + n)) H (s k - W.N) (stCoord z).1)
      (stCoord z).2 a b) atTop (𝓝 (chartMatrix W.α (A (stCoord z).1) (stCoord z).2 a b)) :=
    fun a b => (Complex.continuous_re.tendsto _).comp (hcomp (a, b))
  have hmain := metricTensorNorm_tendsto_chart (M := P.M)
    (Nf := fun k => SourceDomain Phi (co.φ (W.N + (s k - W.N))))
    (supMetric (co.gInf (stCoord z).1)) (A (stCoord z).1) W.α
    (fun k => supMetric (sourceMetric Phi hsrc htgt (co.φ (W.N + (s k - W.N))) (stCoord z).1))
    (fun k => cghWindowTensor h p y Phi (fun n => co.φ (W.N + n)) H (s k - W.N) (stCoord z).1)
    (fun k => W.window.centre Phi bf (s k - W.N))
    (W.mem z hz).2 (fun k => W.window.target Phi bf (s k - W.N) hz) hinv hcomp'
  have hnorm : ∀ k, metricTensorNorm
      (supMetric (sourceMetric Phi hsrc htgt (co.φ (W.N + (s k - W.N))) (stCoord z).1))
      (cghWindowTensor h p y Phi (fun n => co.φ (W.N + n)) H (s k - W.N) (stCoord z).1)
      ((extChartAt (model 3) (W.window.centre Phi bf (s k - W.N))).symm (stCoord z).2) =
      metricTensorNorm g (H (phi (co.φ (W.N + (s k - W.N)))))
        ((tensorSequenceFlow h).phi
          ((metricScalarAt g (y (phi (co.φ (W.N + (s k - W.N))))))⁻¹ * (stCoord z).1)
          (Phi.map (co.φ (W.N + (s k - W.N)))
            ((extChartAt (model 3) W.α).symm (stCoord z).2))) := by
    intro k
    have hval : (((extChartAt (model 3) (W.window.centre Phi bf (s k - W.N))).symm
        (stCoord z).2 : SourceDomain Phi (co.φ (W.N + (s k - W.N)))) : P.M) =
          (extChartAt (model 3) W.α).symm (stCoord z).2 :=
      cghSup_open_symm_val (sourceOpen Phi (co.φ (W.N + (s k - W.N))))
        (W.window.centre Phi bf (s k - W.N)) (W.window.target Phi bf (s k - W.N) hz)
    have hnm := steady_cgh_tensor_norm h p y Phi hsrc htgt
      (H (phi (co.φ (W.N + (s k - W.N))))) (co.φ (W.N + (s k - W.N))) (stCoord z).1
      ((extChartAt (model 3) (W.window.centre Phi bf (s k - W.N))).symm (stCoord z).2)
    dsimp only at hnm
    rw [hval] at hnm
    exact hnm
  refine hmain.congr' ?_
  filter_upwards [eventually_ge_atTop W.N] with k hk
  have hk' : W.N ≤ s k := le_trans hk (hs.id_le k)
  rw [hnorm k, Nat.add_sub_cancel' hk']

/-- An eventual bound for the norms of the kernel tensors at the flowed images of a point of
a window is a bound for the norm of the limit tensor field at the point. -/
theorem limit_tensor_norm_le (W : CGHTensorWindow co lo) {s : ℕ → ℕ} (hs : StrictMono s)
    (A : ℝ → Tensor0SField (I := model 3) (M := P.M) (n := ∞) 2) {z : ST3} (hz : z ∈ W.U)
    (hcomp : ∀ ab, Tendsto (fun k => windowComponent h p y co W H (s k) ab z) atTop
      (𝓝 (tensorComponent W.α A ab z))) {K : ℝ}
    (hK : ∀ᶠ k in atTop, metricTensorNorm g (H (phi (co.φ (s k))))
        ((tensorSequenceFlow h).phi
          ((metricScalarAt g (y (phi (co.φ (s k)))))⁻¹ * (stCoord z).1)
          (Phi.map (co.φ (s k)) ((extChartAt (model 3) W.α).symm (stCoord z).2))) ≤ K) :
    metricTensorNorm (supMetric (co.gInf (stCoord z).1)) (A (stCoord z).1)
      ((extChartAt (model 3) W.α).symm (stCoord z).2) ≤ K :=
  le_of_tendsto (window_norm_tendsto h p y Phi co H W hs A hz hcomp) hK

end BryantVerification.TensorChart
