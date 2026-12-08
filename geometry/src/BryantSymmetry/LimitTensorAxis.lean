import BryantSymmetry.LimitTensorNorm
import BryantSymmetry.SteadyCGHTensorAxis
import BryantSymmetry.TensorAxisChart

/-! The covariant derivative of the limit tensor field along a limit of the axis vanishes.

On the source domains the transported kernel tensors satisfy the axis equation
(`steady_cgh_tensor_axisDefect`): their covariant derivative along the transported axis is
`-√R(y i)` times the Lichnerowicz Laplacian plus the Ricci terms. In a chart all terms are
explicit (`tensorAxisDefect_chart`); the components and their first derivatives converge
(Part 35), the connection and Ricci matrices of the source metrics are those of the extended
metrics and converge (`cgh_window_geo_tendsto`), and `R(y i) → 0`. Hence:

* `axis_limit_algebra`: the passage to the limit in the chart identity, for real sequences;
* **`limit_tensor_axis_nabla`**: if at a point of a window the coordinates of the axis fields
  in the charts of the source domains converge, along the subsequence `s` on which the
  components converge to those of `A`, to a vector `ζ`, then the covariant derivative of
  `A t` in the limit metric along the vector with the coordinates `ζ`, on every pair of
  coordinate vectors, is zero. -/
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
local notation "M3" => Matrix (Fin 3) (Fin 3) ℝ
local notation "J" => Fin 3 × Fin 3
local notation "Idx" => Fin (Module.finrank ℝ (Model 3))
local notation "e" => localModelBasis
attribute [local instance] PointedRiemannianManifold.topology PointedRiemannianManifold.charted
  PointedRiemannianManifold.smooth PointedRiemannianManifold.t2 PointedRiemannianManifold.sigmaCompact
attribute [local instance] PointedFlowData.topology PointedFlowData.charted
  PointedFlowData.smooth PointedFlowData.t2 PointedFlowData.sigmaCompact
attribute [local instance] sourceDomTop sourceDomCharted sourceDomSmooth sourceDomT2
  targetDomTop targetDomCharted targetDomSmooth targetDomT2 cghSupCharted cghSup_isManifold

/-- The passage to the limit in the axis identity of a chart: if the coordinates of the
axis, the derivatives and the values of the components, the connection matrices and the
bracket of the right-hand side converge and the factor of the bracket tends to zero, the
limit of the covariant derivative along the axis is zero. -/
theorem axis_limit_algebra (a b : Fin 3) {ζk : ℕ → Fin 3 → ℝ} {ζ : Fin 3 → ℝ}
    (hζ : ∀ l, Tendsto (fun k => ζk k l) atTop (𝓝 (ζ l)))
    {Dk : ℕ → Fin 3 → ℝ} {D : Fin 3 → ℝ} (hD : ∀ l, Tendsto (fun k => Dk k l) atTop (𝓝 (D l)))
    {Γk : ℕ → Fin 3 → M3} {Γ : Fin 3 → M3}
    (hΓ : ∀ l i m, Tendsto (fun k => Γk k l i m) atTop (𝓝 (Γ l i m)))
    {Ck : ℕ → M3} {C : M3} (hC : ∀ i j, Tendsto (fun k => Ck k i j) atTop (𝓝 (C i j)))
    {ck Bk : ℕ → ℝ} {B : ℝ} (hc : Tendsto ck atTop (𝓝 0)) (hB : Tendsto Bk atTop (𝓝 B))
    (heq : ∀ k, (∑ l, ζk k l * (Dk k l - ∑ m, Γk k l a m * Ck k m b -
      ∑ m, Γk k l b m * Ck k a m)) + ck k * Bk k = 0) :
    (∑ l, ζ l * (D l - ∑ m, Γ l a m * C m b - ∑ m, Γ l b m * C a m)) = 0 := by
  have h1 : Tendsto (fun k => (∑ l, ζk k l * (Dk k l - ∑ m, Γk k l a m * Ck k m b -
      ∑ m, Γk k l b m * Ck k a m)) + ck k * Bk k) atTop
      (𝓝 ((∑ l, ζ l * (D l - ∑ m, Γ l a m * C m b - ∑ m, Γ l b m * C a m)) + 0 * B)) :=
    (tendsto_finsetSum _ fun l _ => (hζ l).mul (((hD l).sub
      (tendsto_finsetSum _ fun m _ => (hΓ l a m).mul (hC m b))).sub
      (tendsto_finsetSum _ fun m _ => (hΓ l b m).mul (hC a m)))).add (hc.mul hB)
  have h2 := tendsto_nhds_unique h1 (tendsto_const_nhds.congr fun k => (heq k).symm)
  linarith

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

/-- **The covariant derivative of the limit tensor field along a limit of the axis fields
vanishes.** -/
theorem limit_tensor_axis_nabla (hH0 : ∀ k, tensorDriftField g f (H k) = 0)
    (hphi : StrictMono phi)
    (hscale : Tendsto (fun n => metricScalarAt g (y n)) atTop (𝓝 0))
    (W : CGHTensorWindow co lo) {s : ℕ → ℕ} (hs : StrictMono s)
    (A : ℝ → Tensor0SField (I := model 3) (M := P.M) (n := ∞) 2)
    (hA : ∀ ab, ContDiffOn ℝ ∞ (tensorComponent W.α A ab) W.U)
    (hconv : ∀ ab, MapCInfConvergenceOnCompacts W.U
      (fun k => windowComponent h p y co W H (s k) ab) (tensorComponent W.α A ab))
    {z : ST3} (hz : z ∈ W.U) {ζ : Model 3}
    (hζ : Tendsto (fun k => localVectorCoordinates (W.window.centre Phi bf (s k - W.N))
      (steadyCGHAxis h p y Phi (co.φ (W.N + (s k - W.N))) (stCoord z).1) (stCoord z).2) atTop
      (𝓝 ζ)) (a b : Fin 3) :
    covDerivOfField (supMetric (co.gInf (stCoord z).1)) (A (stCoord z).1) 1
        ((extChartAt (model 3) W.α).symm (stCoord z).2)
        (Fin.cons (trivFromE (model 3) W.α ((extChartAt (model 3) W.α).symm (stCoord z).2) ζ)
          (vec2 (trivFromE (model 3) W.α ((extChartAt (model 3) W.α).symm (stCoord z).2) (e a))
            (trivFromE (model 3) W.α ((extChartAt (model 3) W.α).symm (stCoord z).2) (e b))) :
          Fin 3 → TangentSpace (model 3) ((extChartAt (model 3) W.α).symm (stCoord z).2)) =
      0 := by
  have hyα := (W.mem z hz).2
  rw [covDeriv_one_chart (supMetric (co.gInf (stCoord z).1)) (A (stCoord z).1) W.α hyα ζ a b]
  have hsub : Tendsto (fun n => s n - W.N) atTop atTop :=
    (tendsto_sub_atTop_nat W.N).comp hs.tendsto_atTop
  have hsmn : ∀ n ab, ContDiffOn ℝ ∞ (windowComponent h p y co W H n ab) W.U :=
    fun n ab => windowComponent_contDiffOn h p y co W H n ab
  -- derivatives of the components as derivatives of the lifts
  have hspace : ∀ {N : Type u} [TopologicalSpace N] [ChartedSpace (Model 3) N]
      [IsManifold (model 3) ∞ N] (B : ℝ → Tensor0SField (I := model 3) (M := N) (n := ∞) 2)
      (β : N) (c d : Fin 3), ContDiffOn ℝ ∞ (tensorComponent β B (c, d)) W.U → ∀ l : Fin 3,
      fderiv ℝ (fun y' => chartMatrix β (B (stCoord z).1) y' c d) (stCoord z).2 (e l) =
        (dv (sdir l) (tensorComponent β B (c, d)) z).re := by
    intro N _ _ _ B β c d hsm l
    have h1 := lift_dv_space W.isOpen hsm hz l
    rw [show dv (sdir l) (tensorComponent β B (c, d)) z =
      dv (sdir l) (lift (fun p => chartMatrix β (B p.1) p.2 c d)) z from rfl, h1]
    rfl
  have htime : ∀ {N : Type u} [TopologicalSpace N] [ChartedSpace (Model 3) N]
      [IsManifold (model 3) ∞ N] (B : ℝ → Tensor0SField (I := model 3) (M := N) (n := ∞) 2)
      (β : N) (c d : Fin 3), ContDiffOn ℝ ∞ (tensorComponent β B (c, d)) W.U →
      deriv (fun τ => chartMatrix β (B τ) (stCoord z).2 c d) (stCoord z).1 =
        (dv tdir (tensorComponent β B (c, d)) z).re := by
    intro N _ _ _ B β c d hsm
    have h1 := lift_dv_time W.isOpen hsm hz
    rw [show dv tdir (tensorComponent β B (c, d)) z =
      dv tdir (lift (fun p => chartMatrix β (B p.1) p.2 c d)) z from rfl, h1]
    rfl
  -- the limits of the pieces
  have hC : ∀ i j : Fin 3, Tendsto (fun k => chartMatrix (W.window.centre Phi bf (s k - W.N))
      (cghWindowTensor h p y Phi (fun n => co.φ (W.N + n)) H (s k - W.N) (stCoord z).1)
      (stCoord z).2 i j) atTop (𝓝 (chartMatrix W.α (A (stCoord z).1) (stCoord z).2 i j)) :=
    fun i j => (Complex.continuous_re.tendsto _).comp (tendsto_of_cInf (hconv (i, j)) hz)
  have hDl : ∀ (v : ST3) (ab : J), Tendsto
      (fun k => (dv v (windowComponent h p y co W H (s k) ab) z).re) atTop
      (𝓝 (dv v (tensorComponent W.α A ab) z).re) := fun v ab =>
    (Complex.continuous_re.tendsto _).comp
      (Dl_tendsto_of_cInf W.isOpen (fun k => hsmn (s k) ab) (hA ab) (hconv ab) [v] hz)
  have hgeo := cgh_window_geo_tendsto h p y Phi co W hz
  have hgerm : ∀ k, _ := fun k => chart_geometry_eq_of_gram_germ
    (supMetric (gSeqExt Phi R₀ bf hsrc htgt (co.φ (W.N + (s k - W.N))) (stCoord z).1))
    (supMetric (sourceMetric Phi hsrc htgt (co.φ (W.N + (s k - W.N))) (stCoord z).1))
    W.α (W.window.centre Phi bf (s k - W.N)) hyα (W.window.target Phi bf (s k - W.N) hz)
    (fun i j => cghWindow_germ Phi R₀ bf hsrc htgt W.window (s k - W.N) hz i j)
  have hΓ : ∀ l i m : Fin 3, Tendsto (fun k => chartGamma
      (supMetric (sourceMetric Phi hsrc htgt (co.φ (W.N + (s k - W.N))) (stCoord z).1))
      (W.window.centre Phi bf (s k - W.N)) (stCoord z).2 l i m) atTop
      (𝓝 (chartGamma (supMetric (co.gInf (stCoord z).1)) W.α (stCoord z).2 l i m)) := by
    intro l i m
    have h1 := ((continuous_id.matrix_elem i m).tendsto _).comp
      (((continuous_apply l).tendsto _).comp (hgeo.2.1.comp hsub))
    refine Tendsto.congr (fun k => ?_) h1
    exact congrFun (congrFun (congrFun (hgerm k).2.1 l) i) m
  have hRic : ∀ i m : Fin 3, Tendsto (fun k => chartRic
      (supMetric (sourceMetric Phi hsrc htgt (co.φ (W.N + (s k - W.N))) (stCoord z).1))
      (W.window.centre Phi bf (s k - W.N)) (stCoord z).2 i m) atTop
      (𝓝 (chartRic (supMetric (co.gInf (stCoord z).1)) W.α (stCoord z).2 i m)) := by
    intro i m
    have h1 := ((continuous_id.matrix_elem i m).tendsto _).comp (hgeo.2.2.2.2.comp hsub)
    refine Tendsto.congr (fun k => ?_) h1
    exact congrFun (congrFun (hgerm k).2.2.2.2 i) m
  have hidx : Tendsto (fun k => phi (co.φ (W.N + (s k - W.N)))) atTop atTop :=
    hphi.tendsto_atTop.comp (co.strictMono.tendsto_atTop.comp
      (tendsto_atTop_mono (fun k => Nat.le_add_left _ _) hsub))
  have hck : Tendsto (fun k => (Real.sqrt
      (metricScalarAt g (y (phi (co.φ (W.N + (s k - W.N))))))⁻¹)⁻¹) atTop (𝓝 0) := by
    have h1 : Tendsto (fun k => Real.sqrt
        (metricScalarAt g (y (phi (co.φ (W.N + (s k - W.N))))))) atTop (𝓝 0) := by
      have h2 := (Real.continuous_sqrt.tendsto 0).comp (hscale.comp hidx)
      rw [Real.sqrt_zero] at h2
      exact h2
    refine h1.congr fun k => ?_
    rw [Real.sqrt_inv, inv_inv]
  -- the bracket of the right-hand side
  have hB := ((hDl tdir (a, b)).add (tendsto_finsetSum Finset.univ fun m _ =>
    (hRic a m).mul (hC m b))).add (tendsto_finsetSum Finset.univ fun m _ =>
    (hRic b m).mul (hC a m))
  refine axis_limit_algebra a b (ζk := fun k => localVectorCoordinates
      (W.window.centre Phi bf (s k - W.N))
      (steadyCGHAxis h p y Phi (co.φ (W.N + (s k - W.N))) (stCoord z).1) (stCoord z).2)
    (fun l => ((continuous_apply l).tendsto _).comp hζ)
    (Dk := fun k l => (dv (sdir l) (windowComponent h p y co W H (s k) (a, b)) z).re)
    (fun l => by
      rw [hspace A W.α a b (hA (a, b)) l]
      exact hDl (sdir l) (a, b))
    hΓ hC hck hB (fun k => ?_)
  -- the identity of the term `k`
  have hyk := W.window.target Phi bf (s k - W.N) hz
  have hxk : (extChartAt (model 3) (W.window.centre Phi bf (s k - W.N))).symm (stCoord z).2 ∈
      (trivializationAt (Model 3) (TangentSpace (model 3))
        (W.window.centre Phi bf (s k - W.N))).baseSet := by
    have h1 := (extChartAt (model 3) (W.window.centre Phi bf (s k - W.N))).map_target hyk
    rwa [extChartAt_source] at h1
  have hdef := steady_cgh_tensor_axisDefect h p y Phi hsrc htgt
    (H (phi (co.φ (W.N + (s k - W.N))))) (hH0 _) (co.φ (W.N + (s k - W.N))) (stCoord z).1
    ((extChartAt (model 3) (W.window.centre Phi bf (s k - W.N))).symm (stCoord z).2)
    (trivFromE (model 3) (W.window.centre Phi bf (s k - W.N)) _ (e a))
    (trivFromE (model 3) (W.window.centre Phi bf (s k - W.N)) _ (e b))
  dsimp only at hdef
  have haxis : steadyCGHAxis h p y Phi (co.φ (W.N + (s k - W.N))) (stCoord z).1
      ((extChartAt (model 3) (W.window.centre Phi bf (s k - W.N))).symm (stCoord z).2) =
      trivFromE (model 3) (W.window.centre Phi bf (s k - W.N))
        ((extChartAt (model 3) (W.window.centre Phi bf (s k - W.N))).symm (stCoord z).2)
        (localVectorCoordinates (W.window.centre Phi bf (s k - W.N))
          (steadyCGHAxis h p y Phi (co.φ (W.N + (s k - W.N))) (stCoord z).1) (stCoord z).2) :=
    (trivFromE_trivToE (model 3) _ hxk _).symm
  have hT : cghSupTensor Phi (co.φ (W.N + (s k - W.N)))
      (steadyNativeTensor (M := M) h (metricScalarAt g (y (phi (co.φ (W.N + (s k - W.N))))))⁻¹
        (H (phi (co.φ (W.N + (s k - W.N))))) (stCoord z).1) =
      cghWindowTensor h p y Phi (fun n => co.φ (W.N + n)) H (s k - W.N) (stCoord z).1 := rfl
  rw [haxis, tensorAxisDefect_chart _ _ _ _ hyk, hT] at hdef
  have hL : tensorLichnerowiczAt
      (supMetric (sourceMetric Phi hsrc htgt (co.φ (W.N + (s k - W.N))) (stCoord z).1))
      (cghWindowTensor h p y Phi (fun n => co.φ (W.N + n)) H (s k - W.N) (stCoord z).1)
      ((extChartAt (model 3) (W.window.centre Phi bf (s k - W.N))).symm (stCoord z).2)
      (trivFromE (model 3) (W.window.centre Phi bf (s k - W.N)) _ (e a))
      (trivFromE (model 3) (W.window.centre Phi bf (s k - W.N)) _ (e b)) =
      (dv tdir (windowComponent h p y co W H (s k) (a, b)) z).re := by
    have hpde := steady_cgh_tensor_PDE h p y Phi hsrc htgt (fun k => H (phi k))
      (fun k => hH0 (phi k)) (co.φ (W.N + (s k - W.N))) (stCoord z).1
      ((extChartAt (model 3) (W.window.centre Phi bf (s k - W.N))).symm (stCoord z).2)
      (trivFromE (model 3) (W.window.centre Phi bf (s k - W.N)) _ (e a))
      (trivFromE (model 3) (W.window.centre Phi bf (s k - W.N)) _ (e b))
    dsimp only at hpde
    have h1 := htime (cghWindowTensor h p y Phi (fun n => co.φ (W.N + n)) H (s k - W.N))
      (W.window.centre Phi bf (s k - W.N)) a b (hsmn (s k) (a, b))
    rw [show windowComponent h p y co W H (s k) (a, b) = tensorComponent
      (W.window.centre Phi bf (s k - W.N))
      (cghWindowTensor h p y Phi (fun n => co.φ (W.N + n)) H (s k - W.N)) (a, b) from rfl,
      ← h1]
    refine (HasDerivAt.deriv ?_).symm
    refine hpde.congr_of_eventuallyEq (Filter.Eventually.of_forall fun τ => ?_)
    exact chartMatrix_eq_vec2 _ _ _ a b
  rw [hL] at hdef
  simp only [hspace (cghWindowTensor h p y Phi (fun n => co.φ (W.N + n)) H (s k - W.N))
    (W.window.centre Phi bf (s k - W.N)) a b (hsmn (s k) (a, b))] at hdef
  exact hdef

end BryantVerification.TensorChart
