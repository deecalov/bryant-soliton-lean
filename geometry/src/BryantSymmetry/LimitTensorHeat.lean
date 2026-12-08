import BryantSymmetry.LimitTensorField
import BryantSymmetry.ChartMatrixConvergence

/-! The tensor heat equation and the symmetry of the limit tensor field.

For a family `A` of two-tensor fields on the limit manifold whose components in the windows
are the `C^∞` limits of the components of the transported kernel tensors
(`exists_limit_tensor_field`):

* `cgh_window_geo_tendsto`: the inverse metric, connection, curvature and Ricci matrices of
  the extended metrics of the tail of a window converge to those of the limit metrics;
* **`limit_tensor_field_heat`**: at every point of every window and for all vectors,
  `∂_t A = Δ_L A` with the Lichnerowicz Laplacian of the limit metric `co.gInf t` (read in
  the charts with the model `Model 3`). The components of the transported tensors solve the
  systems written with the matrices of the extended metrics (`tensorComponent_heat_transfer`
  of Part 30, as in Part 33), these matrices converge to those of the limit metric
  (`geo_tendsto_of_convergence` with `cgh_extension_convergence`), and the limit equation is
  `limit_tensor_heat` of Part 30;
* `limit_tensor_symm`: the values of `A` are symmetric when the kernel tensors are (the
  limits of the readings are unique). -/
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

/-- **The matrix fields of the extended metrics of the tail of a window converge to those of
the limit metrics**, at every point of the window. -/
theorem cgh_window_geo_tendsto (W : CGHTensorWindow co lo) {z : ST3} (hz : z ∈ W.U) :
    Tendsto (fun n => geoInv (fun t => supMetric
        (gSeqExt Phi R₀ bf hsrc htgt (co.φ (W.N + n)) t)) W.α z) atTop
      (𝓝 (geoInv (fun t => supMetric (co.gInf t)) W.α z)) ∧
    Tendsto (fun n => geoGamma (fun t => supMetric
        (gSeqExt Phi R₀ bf hsrc htgt (co.φ (W.N + n)) t)) W.α z) atTop
      (𝓝 (geoGamma (fun t => supMetric (co.gInf t)) W.α z)) ∧
    Tendsto (fun n => geoGammaD1 (fun t => supMetric
        (gSeqExt Phi R₀ bf hsrc htgt (co.φ (W.N + n)) t)) W.α z) atTop
      (𝓝 (geoGammaD1 (fun t => supMetric (co.gInf t)) W.α z)) ∧
    Tendsto (fun n => geoRm (fun t => supMetric
        (gSeqExt Phi R₀ bf hsrc htgt (co.φ (W.N + n)) t)) W.α z) atTop
      (𝓝 (geoRm (fun t => supMetric (co.gInf t)) W.α z)) ∧
    Tendsto (fun n => geoRic (fun t => supMetric
        (gSeqExt Phi R₀ bf hsrc htgt (co.φ (W.N + n)) t)) W.α z) atTop
      (𝓝 (geoRic (fun t => supMetric (co.gInf t)) W.α z)) := by
  have hD : (steadyNormalizedSeq h p y).D = ancientTimeInterval := rfl
  have hreg : Iio (0:ℝ) ⊆ (steadyNormalizedSeq h p y).D.regular := by rw [hD]; exact Subset.rfl
  have hcarrier : (steadyNormalizedSeq h p y).D.carrier = Iic (0:ℝ) := by rw [hD]; rfl
  have hg := supMetric_smooth _ (co.metricSmooth Phi hcarrier hreg)
  exact geo_tendsto_of_convergence (supMetric R₀)
    (fun n t => supMetric (gSeqExt Phi R₀ bf hsrc htgt (co.φ (W.N + n)) t))
    (fun t => supMetric (co.gInf t)) hg
    (fun T hT hTS => cgh_extension_convergence Phi R₀ bf hsrc htgt co W.N T hT
      (by rw [hD] at hTS; exact hTS))
    W.α (hreg (W.mem z hz).1.2) (W.mem z hz).2

/-- **The limit tensor field solves the tensor heat equation of the limit metrics**, at
every point of a window whose components converge in `C^∞` to the components of the field. -/
theorem limit_tensor_field_heat (hH0 : ∀ k, tensorDriftField g f (H k) = 0)
    (W : CGHTensorWindow co lo) {s : ℕ → ℕ} (hs : StrictMono s)
    (A : ℝ → Tensor0SField (I := model 3) (M := P.M) (n := ∞) 2)
    (hA : ∀ ab, ContDiffOn ℝ ∞ (tensorComponent W.α A ab) W.U)
    (hconv : ∀ ab, MapCInfConvergenceOnCompacts W.U
      (fun k => windowComponent h p y co W H (s k) ab) (tensorComponent W.α A ab))
    {z : ST3} (hz : z ∈ W.U)
    (v w : TangentSpace (model 3) ((extChartAt (model 3) W.α).symm (stCoord z).2)) :
    HasDerivAt (fun τ => A τ ((extChartAt (model 3) W.α).symm (stCoord z).2) (vec2 v w))
      (tensorLichnerowiczAt (supMetric (co.gInf (stCoord z).1)) (A (stCoord z).1)
        ((extChartAt (model 3) W.α).symm (stCoord z).2) v w) (stCoord z).1 := by
  have hgeo := fun z' (hz' : z' ∈ W.U) => cgh_window_geo_tendsto h p y Phi co W hz'
  have hsub : Tendsto (fun n => s n - W.N) atTop atTop :=
    (tendsto_sub_atTop_nat W.N).comp hs.tendsto_atTop
  have hsmn : ∀ n ab, ContDiffOn ℝ ∞ (windowComponent h p y co W H n ab) W.U :=
    fun n ab => windowComponent_contDiffOn h p y co W H n ab
  exact limit_tensor_heat (fun t => supMetric (co.gInf t)) A W.α W.isOpen
    (fun z' hz' => (W.mem z' hz').2) hA
    (fun n ab => windowComponent h p y co W H (s n) ab) (fun n ab => hsmn (s n) ab) hconv
    (fun n z' => geoInv (fun t => supMetric
      (gSeqExt Phi R₀ bf hsrc htgt (co.φ (W.N + (s n - W.N))) t)) W.α z')
    (fun n z' => geoRic (fun t => supMetric
      (gSeqExt Phi R₀ bf hsrc htgt (co.φ (W.N + (s n - W.N))) t)) W.α z')
    (fun n z' => geoGamma (fun t => supMetric
      (gSeqExt Phi R₀ bf hsrc htgt (co.φ (W.N + (s n - W.N))) t)) W.α z')
    (fun n z' => geoGammaD1 (fun t => supMetric
      (gSeqExt Phi R₀ bf hsrc htgt (co.φ (W.N + (s n - W.N))) t)) W.α z')
    (fun n z' => geoRm (fun t => supMetric
      (gSeqExt Phi R₀ bf hsrc htgt (co.φ (W.N + (s n - W.N))) t)) W.α z')
    (fun n z' hz' ab => tensorComponent_heat_transfer
      (fun t => supMetric (gSeqExt Phi R₀ bf hsrc htgt (co.φ (W.N + (s n - W.N))) t)) W.α
      (fun t => supMetric (sourceMetric Phi hsrc htgt (co.φ (W.N + (s n - W.N))) t))
      (fun t => cghWindowTensor h p y Phi (fun n => co.φ (W.N + n)) H (s n - W.N) t)
      (W.window.centre Phi bf (s n - W.N)) W.isOpen (fun z'' hz'' => (W.mem z'' hz'').2)
      (fun z'' hz'' => W.window.target Phi bf (s n - W.N) hz'')
      (fun z'' hz'' a b => cghWindow_germ Phi R₀ bf hsrc htgt W.window (s n - W.N) hz'' a b)
      (hsmn (s n))
      (fun z'' _ v' w' => steady_cgh_tensor_PDE h p y Phi hsrc htgt (fun k => H (phi k))
        (fun k => hH0 (phi k)) (co.φ (W.N + (s n - W.N))) (stCoord z'').1 _ v' w') hz' ab)
    (fun z' hz' => (hgeo z' hz').1.comp hsub)
    (fun z' hz' => (hgeo z' hz').2.1.comp hsub)
    (fun z' hz' => (hgeo z' hz').2.2.1.comp hsub)
    (fun z' hz' => (hgeo z' hz').2.2.2.1.comp hsub)
    (fun z' hz' => (hgeo z' hz').2.2.2.2.comp hsub) hz v w

/-- The values of the limit tensor field are symmetric when the kernel tensors are. -/
theorem limit_tensor_symm
    (hsym : ∀ (n : ℕ) (z : M) (v w : TangentSpace (model 3) z),
      H n z (vec2 v w) = H n z (vec2 w v)) {s : ℕ → ℕ}
    (A : ℝ → Tensor0SField (I := model 3) (M := P.M) (n := ∞) 2) {t : ℝ} {x : P.M}
    (hpt : ∀ v w : Model 3, Tendsto (fun k => dataReading h p y Phi H (co.φ (s k)) t x v w)
      atTop (𝓝 (A t x (vec2 v w)))) (v w : Model 3) :
    A t x (vec2 v w) = A t x (vec2 w v) :=
  tendsto_nhds_unique (hpt v w)
    ((hpt w v).congr fun k => dataReading_symm h p y Phi H hsym (co.φ (s k)) t x w v)

end BryantVerification.TensorChart
