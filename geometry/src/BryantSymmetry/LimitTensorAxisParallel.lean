import BryantSymmetry.LimitTensorAxis
import BryantSymmetry.SteadyCGHAxisLimit
import BryantSymmetry.CGHAxisBounds

/-! The limit tensor field is covariantly constant along the axis of the cylinder.

The hypothesis of `limit_tensor_axis_nabla` (Part 37) is discharged with the accepted facts
on the axis fields, which are stated in the chart framework of `CGHCommonCoefficients`:

* `axisCoord_congr`: the coordinates of the axis field in the chart of a source domain depend
  only on the index of the term and on the point of the limit manifold where the chart is
  centred;
* **`window_axis_limit`**: at every point of a window and along every subsequence of the
  indices of the data, a further subsequence of the coordinates of the axis fields converges
  (they are bounded by `steady_cgh_axis_common_C0`), and every limit `ζ` has the energy `C`
  and is Ricci-null in the limit metric (`steady_cgh_axis_limit_energy_Ricci`);
* **`limit_tensor_axis_parallel`**: for half-line data whose limit is identified with the
  scalar-one shrinking cylinder by a diffeomorphism `e`, and a family `A` whose components in
  a window are the `C^∞` limits of the components of the transported kernel tensors: at every
  point of the window there are a vector `ζ` and a sign `τ = ± 1` such that the vector with
  the coordinates `ζ` is the image under `e` of `τ √C` times the axial vector of the
  cylinder, and the covariant derivative of `A t` in the limit metric along it, on every pair
  of coordinate vectors, is zero. -/
noncomputable section
set_option autoImplicit false
open Bundle Manifold Set Filter
open scoped Manifold ContDiff Topology
universe u
namespace BryantVerification.TensorChart
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Connection
open DifferentialGeometry.Geometry.Curvature DifferentialGeometry.Geometry.Operator
open DifferentialGeometry.Geometry.Metric DifferentialGeometry.CheegerGromovCompactness
open DifferentialGeometry.Geometry.Riemannian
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
open BryantVerification.CylinderGradient
set_option maxHeartbeats 2400000
set_option backward.isDefEq.respectTransparency false
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace
local notation "E3" => EuclideanSpace ℝ (Fin 3)
local notation "ST3" => WithLp 2 (ℝ × E3)
local notation "J" => Fin 3 × Fin 3
local notation "e" => localModelBasis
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

/-- The coordinates of the axis field in the chart of a source domain depend only on the
index of the term and on the point of the limit manifold where the chart is centred. -/
theorem axisCoord_congr {k k' : ℕ} (hk : k = k') (c : SourceDomain Phi k)
    (c' : SourceDomain Phi k') (hval : (c : P.M) = (c' : P.M)) (t : ℝ) (yy : Model 3) :
    localVectorCoordinates c (steadyCGHAxis h p y Phi k t) yy =
      localVectorCoordinates c' (steadyCGHAxis h p y Phi k' t) yy := by
  subst hk
  have hc : c = c' := Subtype.ext hval
  subst hc
  rfl

/-- **Limits of the coordinates of the axis fields at the points of windows**: along every
subsequence a further subsequence converges, and every such limit has the energy `C` and is
Ricci-null in the limit metric. -/
theorem window_axis_limit
    (hescape : Tendsto (fun n => (riemannianEDistOf g p (y n)).toReal) atTop atTop)
    (hphi : StrictMono phi) :
    ∃ C : ℝ, 0 < C ∧ ∀ (W : CGHTensorWindow co lo) (z : ST3), z ∈ W.U →
      ∀ (s : ℕ → ℕ), StrictMono s → ∃ (σ : ℕ → ℕ) (ζ : Model 3), StrictMono σ ∧
        Tendsto (fun k => localVectorCoordinates (W.window.centre Phi bf (s (σ k) - W.N))
          (steadyCGHAxis h p y Phi (co.φ (W.N + (s (σ k) - W.N))) (stCoord z).1)
          (stCoord z).2) atTop (𝓝 ζ) ∧
        (supMetric (co.gInf (stCoord z).1)).inner
          ((extChartAt (model 3) W.α).symm (stCoord z).2)
          (trivFromE (model 3) W.α ((extChartAt (model 3) W.α).symm (stCoord z).2) ζ)
          (trivFromE (model 3) W.α ((extChartAt (model 3) W.α).symm (stCoord z).2) ζ) = C ∧
        ricciTensor (supMetric (co.gInf (stCoord z).1))
          ((extChartAt (model 3) W.α).symm (stCoord z).2)
          (trivFromE (model 3) W.α ((extChartAt (model 3) W.α).symm (stCoord z).2) ζ)
          (trivFromE (model 3) W.α ((extChartAt (model 3) W.α).symm (stCoord z).2) ζ) ≤ 0 := by
  obtain ⟨C, hC, hlim⟩ := steady_cgh_axis_limit_energy_Ricci h p y hescape hphi Phi R₀ bf hsrc
    htgt co
  obtain ⟨C₀, -, hbd⟩ := steady_cgh_axis_common_C0 h p y Phi R₀ bf hsrc htgt co
  refine ⟨C, hC, fun W z hz s hs => ?_⟩
  have ht : (stCoord z).1 < 0 := (W.mem z hz).1.2
  have hy := (W.mem z hz).2
  obtain ⟨b⟩ : Nonempty (OrthonormalBasis (Fin 3) ℝ (EuclideanSpace ℝ (Fin 3))) :=
    ⟨EuclideanSpace.basisFun (Fin 3) ℝ⟩
  obtain ⟨a⟩ := cgh_common_coefficients Phi R₀ bf hsrc htgt co rfl ht W.α (stCoord z).2 hy b
  have hr := a.radius_pos
  have h0 : (0 : ST3) ∈ parabolicCylinder a.radius := by
    constructor
    · have h1 : |(0 : ST3).fst| = 0 := by simp
      rw [h1]
      positivity
    · have h1 : ‖(0 : ST3).snd‖ = 0 := by simp
      rw [h1]
      exact hr
  have hsh : shiftedRealCoordinates b (stCoord z).1 (stCoord z).2 (0 : ST3) =
      ((stCoord z).1, (stCoord z).2) := by
    unfold shiftedRealCoordinates
    rw [map_zero, add_zero]
  have hbound : ∀ n (j : Fin 3), |localVectorCoordinates (a.center n)
      (steadyCGHAxis h p y Phi (co.φ (a.start + n)) (stCoord z).1) (stCoord z).2 j| ≤
        Real.sqrt (9*a.A*C₀) := by
    intro n j
    have h1 := hbd (stCoord z).1 W.α (stCoord z).2 b a n j 0 h0
    unfold vectorFamilyEuclidean complexCoordinateLift at h1
    simp only [hsh, complexModelComponent_apply, Complex.norm_real, Real.norm_eq_abs] at h1
    exact h1
  obtain ⟨K₀, hK₀⟩ : ∃ K₀ : ℕ, K₀ = max a.start W.N := ⟨_, rfl⟩
  have hsK : ∀ k, K₀ ≤ s (k + K₀) := fun k =>
    le_trans (Nat.le_add_left K₀ k) (hs.id_le (k + K₀))
  have hsa : ∀ k, a.start ≤ s (k + K₀) := fun k =>
    le_trans (hK₀ ▸ le_max_left a.start W.N) (hsK k)
  have hsW : ∀ k, W.N ≤ s (k + K₀) := fun k =>
    le_trans (hK₀ ▸ le_max_right a.start W.N) (hsK k)
  have hσa : StrictMono (fun k => s (k + K₀) - a.start) := fun i j hij =>
    Nat.sub_lt_sub_right (hsa i) (hs (Nat.add_lt_add_right hij K₀))
  have hmem : ∀ k, localVectorCoordinates (a.center (s (k + K₀) - a.start))
      (steadyCGHAxis h p y Phi (co.φ (a.start + (s (k + K₀) - a.start))) (stCoord z).1)
      (stCoord z).2 ∈ Metric.closedBall (0 : Model 3) (Real.sqrt (9*a.A*C₀)) := by
    intro k
    rw [mem_closedBall_zero_iff, pi_norm_le_iff_of_nonneg (Real.sqrt_nonneg _)]
    intro j
    rw [Real.norm_eq_abs]
    exact hbound _ j
  obtain ⟨ζ, -, φ₁, hφ₁, hconvζ⟩ := tendsto_subseq_of_bounded Metric.isBounded_closedBall hmem
  have hE := hlim (stCoord z).1 W.α (stCoord z).2 b a (fun k => s (φ₁ k + K₀) - a.start)
    (hσa.comp hφ₁) 0 h0 ζ
  rw [hsh] at hE
  obtain ⟨hE1, hE2⟩ := hE hconvζ
  refine ⟨fun k => φ₁ k + K₀, ζ, fun i j hij => Nat.add_lt_add_right (hφ₁ hij) K₀, ?_, hE1,
    hE2⟩
  refine hconvζ.congr fun k => ?_
  exact axisCoord_congr h p y Phi
    (by rw [Nat.add_sub_cancel' (hsa (φ₁ k)), Nat.add_sub_cancel' (hsW (φ₁ k))])
    (a.center (s (φ₁ k + K₀) - a.start)) (W.window.centre Phi bf (s (φ₁ k + K₀) - W.N))
    (a.center_val _) (stCoord z).1 (stCoord z).2

/-- **The limit tensor field is covariantly constant along the axis of the cylinder**: at
every point of a window the covariant derivative of the limit, in the limit metric, along
the image of `± √C` times the axial vector of the classified cylinder vanishes on all pairs
of coordinate vectors. -/
theorem limit_tensor_axis_parallel (hH0 : ∀ k, tensorDriftField g f (H k) = 0)
    (hescape : Tendsto (fun n => (riemannianEDistOf g p (y n)).toReal) atTop atTop)
    (hphi : StrictMono phi)
    (ec : SpatialNeckCylinder ≃ₘ⟮SpatialNeckCylinderModel, I3⟯ P.M)
    (hmodel : ∀ s : ℝ, ∀ hs : s ≤ 0, Diffeomorph.pullbackMetricCross (co.gInf s) ec =
      scalarOneShrinkingCylinderMetric s (hs.trans_lt (by norm_num))) :
    ∃ C : ℝ, 0 < C ∧ ∀ (W : CGHTensorWindow co lo) (s : ℕ → ℕ), StrictMono s →
      ∀ A : ℝ → Tensor0SField (I := model 3) (M := P.M) (n := ∞) 2,
      (∀ ab, ContDiffOn ℝ ∞ (tensorComponent W.α A ab) W.U) →
      (∀ ab, MapCInfConvergenceOnCompacts W.U
        (fun k => windowComponent h p y co W H (s k) ab) (tensorComponent W.α A ab)) →
      ∀ z ∈ W.U, ∃ (ζ : Model 3) (τ : ℝ), (τ = 1 ∨ τ = -1) ∧
        r17EuclideanEquiv (trivFromE (model 3) W.α
            ((extChartAt (model 3) W.α).symm (stCoord z).2) ζ) =
          mfderiv SpatialNeckCylinderModel I3 ec
            (ec.symm ((extChartAt (model 3) W.α).symm (stCoord z).2))
            ((0, τ * Real.sqrt C) : TangentSpace SpatialNeckCylinderModel
              (ec.symm ((extChartAt (model 3) W.α).symm (stCoord z).2))) ∧
        ∀ a b : Fin 3, covDerivOfField (supMetric (co.gInf (stCoord z).1)) (A (stCoord z).1) 1
          ((extChartAt (model 3) W.α).symm (stCoord z).2)
          (Fin.cons (trivFromE (model 3) W.α ((extChartAt (model 3) W.α).symm (stCoord z).2) ζ)
            (vec2 (trivFromE (model 3) W.α ((extChartAt (model 3) W.α).symm (stCoord z).2) (e a))
              (trivFromE (model 3) W.α ((extChartAt (model 3) W.α).symm (stCoord z).2)
                (e b))) :
            Fin 3 → TangentSpace (model 3) ((extChartAt (model 3) W.α).symm (stCoord z).2)) =
          0 := by
  obtain ⟨C, hC, hax⟩ := window_axis_limit h p y Phi co hescape hphi (lo := lo)
  refine ⟨C, hC, fun W s hs A hA hconv z hz => ?_⟩
  obtain ⟨σ, ζ, hσ, hT, hE, hRic⟩ := hax W z hz s hs
  have ht : (stCoord z).1 < 0 := (W.mem z hz).1.2
  have hE' : (co.gInf (stCoord z).1).inner ((extChartAt (model 3) W.α).symm (stCoord z).2)
      (r17EuclideanEquiv (trivFromE (model 3) W.α
        ((extChartAt (model 3) W.α).symm (stCoord z).2) ζ))
      (r17EuclideanEquiv (trivFromE (model 3) W.α
        ((extChartAt (model 3) W.α).symm (stCoord z).2) ζ)) = C :=
    (supMetric_inner (co.gInf (stCoord z).1) _ _ _).symm.trans hE
  have hR' : ricciTensor (co.gInf (stCoord z).1) ((extChartAt (model 3) W.α).symm (stCoord z).2)
      (r17EuclideanEquiv (trivFromE (model 3) W.α
        ((extChartAt (model 3) W.α).symm (stCoord z).2) ζ))
      (r17EuclideanEquiv (trivFromE (model 3) W.α
        ((extChartAt (model 3) W.α).symm (stCoord z).2) ζ)) ≤ 0 :=
    (supMetric_ricci (co.gInf (stCoord z).1) _ _ _).symm.trans_le hRic
  obtain ⟨τ, hτ, hW, -⟩ := classified_cylinder_axis_at (co.gInf (stCoord z).1) ec (stCoord z).1
    (ht.le.trans_lt (by norm_num)) (hmodel (stCoord z).1 ht.le) hC _ _ hE' hR'
  refine ⟨ζ, τ, hτ, hW, fun a b => ?_⟩
  exact limit_tensor_axis_nabla h p y Phi co H hH0 hphi
    (steady_scalar_tendsto_zero_of_escape h p y hescape) W (hs.comp hσ) A hA
    (fun ab => (hconv ab).comp_subseq hσ) hz hT a b

end BryantVerification.TensorChart
