import BryantSymmetry.CommonWindowSubsequence
import BryantSymmetry.TensorFromComponents

/-! The values of the transported tensors at the points of the limit manifold.

The components of the transported tensors in different windows are components of the same
tensors on the source domains, which are open subsets of the limit manifold with the
restricted charts. To compare the limits of different windows, the tensors are read at the
points of the limit manifold on vectors of the model space:

* `dataTensor h p y Phi H k t`: the transported tensor of the `k`-th term on its source
  domain (`cghWindowTensor` of Part 33 is this tensor for the index of a tail);
* `dataReading h p y Phi H k t x v w`: its value at the point `x` of the limit manifold on
  the vectors `v`, `w` of the model space, zero when `x` is outside the source domain;
* `dataReading_eq`, `dataReading_expand` (bilinearity, as an expansion in a family of
  vectors), `dataReading_symm`;
* `windowTail_eq_reading`, **`windowComponent_eq_reading`**: the component of a window at a
  point of space-time is the reading at the point of the chart on the coordinate vectors of
  the chart of the limit manifold, and the point lies in the source domain. -/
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

/-- The transported tensor of the `k`-th term of the sequence on its source domain. -/
def dataTensor (H : ℕ → Tensor0SField (I := model 3) (M := M) (n := ∞) 2) (k : ℕ) (t : ℝ) :
    Tensor0SField (I := model 3) (M := SourceDomain Phi k) (n := ∞) 2 :=
  cghSupTensor Phi k
    (steadyNativeTensor (M := M) h (metricScalarAt g (y (phi k)))⁻¹ (H (phi k)) t)

open Classical in
/-- The value of the transported tensor of the `k`-th term at a point of the limit manifold
on two vectors of the model space; zero outside the source domain. -/
def dataReading (H : ℕ → Tensor0SField (I := model 3) (M := M) (n := ∞) 2) (k : ℕ) (t : ℝ)
    (x : P.M) (v w : Model 3) : ℝ :=
  if hx : x ∈ Phi.source k then
    dataTensor h p y Phi H k t (⟨x, hx⟩ : SourceDomain Phi k)
      (vec2 (v : TangentSpace (model 3) (⟨x, hx⟩ : SourceDomain Phi k)) w)
  else 0

/-- The reading at a point of the source domain. -/
theorem dataReading_eq (H : ℕ → Tensor0SField (I := model 3) (M := M) (n := ∞) 2) (k : ℕ)
    (t : ℝ) (x' : SourceDomain Phi k) (v w : TangentSpace (model 3) x') :
    dataReading h p y Phi H k t (x' : P.M) v w = dataTensor h p y Phi H k t x' (vec2 v w) := by
  have hx : (x' : P.M) ∈ Phi.source k := x'.2
  unfold dataReading
  rw [dif_pos hx]

/-- **The reading is bilinear**: its value on two linear combinations of a family of
vectors. -/
theorem dataReading_expand (H : ℕ → Tensor0SField (I := model 3) (M := M) (n := ∞) 2) (k : ℕ)
    (t : ℝ) {x : P.M} (hx : x ∈ Phi.source k) (F : Fin 3 → Model 3) (a a' : Fin 3 → ℝ)
    (v w : Model 3) (hv : v = ∑ i, a i • F i) (hw : w = ∑ j, a' j • F j) :
    dataReading h p y Phi H k t x v w =
      ∑ ij : J, dataReading h p y Phi H k t x (F ij.1) (F ij.2) * (a ij.1 * a' ij.2) := by
  have h2 : ∀ u u' : Model 3, dataReading h p y Phi H k t x u u' =
      dataTensor h p y Phi H k t (⟨x, hx⟩ : SourceDomain Phi k) (vec2 u u') :=
    fun u u' => dataReading_eq h p y Phi H k t ⟨x, hx⟩ u u'
  simp only [h2]
  exact tensor_eq_sum_of_expansion (I := model 3)
    (dataTensor h p y Phi H k t (⟨x, hx⟩ : SourceDomain Phi k)) F a a' v w hv hw

/-- The readings of symmetric tensors are symmetric. -/
theorem dataReading_symm (H : ℕ → Tensor0SField (I := model 3) (M := M) (n := ∞) 2)
    (hH : ∀ (n : ℕ) (z : M) (v w : TangentSpace (model 3) z),
      H n z (vec2 v w) = H n z (vec2 w v)) (k : ℕ) (t : ℝ) (x : P.M) (v w : Model 3) :
    dataReading h p y Phi H k t x v w = dataReading h p y Phi H k t x w v := by
  unfold dataReading
  by_cases hx : x ∈ Phi.source k
  · rw [dif_pos hx, dif_pos hx]
    exact steady_cgh_tensor_symm h p y Phi (H (phi k)) (hH (phi k)) _ k t _ _ _
  · rw [dif_neg hx, dif_neg hx]

variable {R₀ : SmoothRiemannianMetric I3 P.M} {bf : BumpFamily Phi}
  {hsrc : SourceIsSigmaCompact Phi} {htgt : TargetIsSigmaCompact Phi}
  (co : HalfLineMetricConvergenceData Phi R₀ bf hsrc htgt) {lo : ℝ}

/-- The component of the `n`-th term of the tail of a window is the reading on the coordinate
vectors of the chart of the limit manifold, and the point of the chart lies in the source
domain. -/
theorem windowTail_eq_reading (W : CGHTensorWindow co lo)
    (H : ℕ → Tensor0SField (I := model 3) (M := M) (n := ∞) 2) (n : ℕ) (ab : J) {z : ST3}
    (hz : z ∈ W.U) :
    (extChartAt (model 3) W.α).symm (stCoord z).2 ∈ Phi.source (co.φ (W.N + n)) ∧
      tensorComponent (W.window.centre Phi bf n)
          (cghWindowTensor h p y Phi (fun n => co.φ (W.N + n)) H n) ab z =
        ((dataReading h p y Phi H (co.φ (W.N + n)) (stCoord z).1
          ((extChartAt (model 3) W.α).symm (stCoord z).2)
          (trivFromE (model 3) W.α ((extChartAt (model 3) W.α).symm (stCoord z).2) (e ab.1))
          (trivFromE (model 3) W.α ((extChartAt (model 3) W.α).symm (stCoord z).2) (e ab.2)) :
            ℝ) : ℂ) := by
  have htar := W.window.target Phi bf n hz
  obtain ⟨x', hx'⟩ : ∃ x' : SourceDomain Phi (co.φ (W.N + n)),
      x' = (extChartAt (model 3) (W.window.centre Phi bf n)).symm (stCoord z).2 := ⟨_, rfl⟩
  have hval : (x' : P.M) = (extChartAt (model 3) W.α).symm (stCoord z).2 := by
    rw [hx']
    exact cghSup_open_symm_val (sourceOpen Phi (co.φ (W.N + n))) (W.window.centre Phi bf n) htar
  have hsrcx : (x' : P.M) ∈ (extChartAt (model 3) W.α).source := by
    rw [hval]
    exact (extChartAt (model 3) W.α).map_target (W.mem z hz).2
  have hF : ∀ c : Fin 3,
      (trivFromE (model 3) (W.window.centre Phi bf n) x' (e c) : Model 3) =
        trivFromE (model 3) W.α (x' : P.M) (e c) := fun c =>
    cghSup_open_trivFromE (sourceOpen Phi (co.φ (W.N + n))) (W.window.centre Phi bf n) x' hsrcx
      (e c)
  have hc : tensorComponent (W.window.centre Phi bf n)
      (cghWindowTensor h p y Phi (fun n => co.φ (W.N + n)) H n) ab z =
      ((dataTensor h p y Phi H (co.φ (W.N + n)) (stCoord z).1 x'
        (vec2 (trivFromE (model 3) (W.window.centre Phi bf n) x' (e ab.1))
          (trivFromE (model 3) (W.window.centre Phi bf n) x' (e ab.2))) : ℝ) : ℂ) := by
    rw [hx']
    unfold tensorComponent lift
    dsimp only
    rw [chartMatrix_eq_vec2]
    rfl
  have hx's : (x' : P.M) ∈ Phi.source (co.φ (W.N + n)) := x'.2
  refine ⟨hval ▸ hx's, ?_⟩
  rw [hc, ← hval, dataReading_eq, ← hF, ← hF]

/-- **The component of a window is the reading on the coordinate vectors of the chart**, for
the indices of the data in the tail of the window. -/
theorem windowComponent_eq_reading (W : CGHTensorWindow co lo)
    (H : ℕ → Tensor0SField (I := model 3) (M := M) (n := ∞) 2) {m : ℕ} (hm : W.N ≤ m) (ab : J)
    {z : ST3} (hz : z ∈ W.U) :
    (extChartAt (model 3) W.α).symm (stCoord z).2 ∈ Phi.source (co.φ m) ∧
      windowComponent h p y co W H m ab z =
        ((dataReading h p y Phi H (co.φ m) (stCoord z).1
          ((extChartAt (model 3) W.α).symm (stCoord z).2)
          (trivFromE (model 3) W.α ((extChartAt (model 3) W.α).symm (stCoord z).2) (e ab.1))
          (trivFromE (model 3) W.α ((extChartAt (model 3) W.α).symm (stCoord z).2) (e ab.2)) :
            ℝ) : ℂ) := by
  obtain ⟨hmem, hcomp⟩ := windowTail_eq_reading h p y Phi co W H (m - W.N) ab hz
  have hidx : W.N + (m - W.N) = m := Nat.add_sub_cancel' hm
  refine ⟨hidx ▸ hmem, ?_⟩
  refine hcomp.trans ?_
  rw [hidx]

end BryantVerification.TensorChart
