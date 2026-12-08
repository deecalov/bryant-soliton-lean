import BryantSymmetry.FlowedTensorNormBound
import BryantSymmetry.SteadyCGHTensorJets

/-! Interior estimates for the transported kernel tensors without a hypothesis on the norms.

The hypothesis on the norms of `steady_cgh_tensor_jet_bounds` (Part 33) is derived from the
bound on compact sets of `FlowedTensorNormBound` (Part 34), for windows whose accepted times
lie in `(-clo (1 - σ), 0)`: `σ r n` are the levels of the base points `y n` and `clo` is an
eventual lower bound of the ratios `(r n/C) R(y n)` of the two normalizations.

* **`steady_cgh_tensor_hnorm_of_levels`**: the norms of the tensors at the flowed image
  points are eventually bounded by `2B/σ` near every point of such a window;
* **`steady_cgh_tensor_jet_bounds_of_levels`**,
  **`steady_cgh_tensor_smooth_subsequence_of_levels`**: the estimates of all orders and the
  `C^∞` convergent subsequence of the components of the transported tensors, for tensors `H n`
  in the kernel of the drift operator with `|H n| ≤ B r n/u` on `{u ≤ r n}`;
* **`flowed_cgh_tensor_jet_bounds`**, **`flowed_cgh_tensor_smooth_subsequence`**: the same at
  the flowed marked points `y n = flow.phi ((r n/C) (Tend - (1 - τ))) (q n)` of the sequence
  of Part 20, `σ = 1 - Tend`, `clo = 2a/(3C(1 - Tend))`: the windows have accepted times in
  `(-clo Tend, 0)`, which are the level times `(Tend (1 - clo/c n), Tend)`. -/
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

section Levels
variable (h : SteadyNoncollapsed3 g f κ) (p : M)
  {b B C σ k₀ clo : ℝ} (hb : 0≤b) (hB : 0≤B) (hC : 0<C) (hσ : σ ∈ Ioo (0:ℝ) 1)
  (hclo : 0 < clo)
  (hid : ∀ z, metricScalarAt g z + g.inner z (gradFun g f z) (gradFun g f z) = C)
  (hR : ∀ z, 0 ≤ metricScalarAt g z ∧ metricScalarAt g z ≤ b/shiftedPotential f p z)
  {r : ℕ → ℝ} (hr : Tendsto r atTop atTop) (hp : ∀ n, 0 < r n) (y : ℕ → M)
  (hlev : ∀ n, |shiftedPotential f p (y n) - σ*r n| ≤ k₀)
  (hratio : ∀ᶠ n in atTop, clo ≤ r n/C*metricScalarAt g (y n))
  (H : ℕ → Tensor0SField (I := model 3) (M := M) (n := ∞) 2)
  (hH : ∀ n z, shiftedPotential f p z ≤ r n →
    metricTensorNorm g (H n) z ≤ B*r n/shiftedPotential f p z)
  {P : PointedRiemannianManifold.{u,0,0} I3} {phi : ℕ → ℕ} (hphi : StrictMono phi)
  (Phi : PointedCGHMaps (steadyNormalizedSeq h p y) P phi)
  (R₀ : SmoothRiemannianMetric I3 P.M) (hR₀ : RiemannianMetricComplete R₀)
  (bf : BumpFamily Phi) (hsrc : SourceIsSigmaCompact Phi) (htgt : TargetIsSigmaCompact Phi)
  (co : HalfLineMetricConvergenceData Phi R₀ bf hsrc htgt) (hconn : ConnectedSpace P.M)
include hb hB hC hσ hclo hid hR hr hp hlev hratio hH hphi hR₀ hconn

/-- **The hypothesis on the norms of `steady_cgh_tensor_jet_bounds`**, over a window with
accepted times in `(-clo (1 - σ), 0)`. -/
theorem steady_cgh_tensor_hnorm_of_levels (α : P.M) {U : Set ST3} (N : ℕ)
    (hU : ∀ z ∈ U, (stCoord z).1 ∈ Ioo (-(clo*(1-σ))) (0:ℝ) ∧
      (stCoord z).2 ∈ (extChartAt (model 3) α).target) :
    ∀ z₀ ∈ U, ∃ ρ : ℝ, 0 < ρ ∧ ∃ K : ℝ, ∀ᶠ n in atTop, ∀ z ∈ parabolicCylinder ρ,
      metricTensorNorm g (H (phi (co.φ (N + n))))
        ((tensorSequenceFlow h).phi
          ((metricScalarAt g (y (phi (co.φ (N + n)))))⁻¹ * (stCoord (z₀ + z)).1)
          (Phi.map (co.φ (N + n)) ((extChartAt (model 3) α).symm (stCoord (z₀ + z)).2))) ≤ K := by
  intro z₀ hz₀
  obtain ⟨ρ, hρ, Jt, hJt, hJS, Kc, hKc, hKt, hbox⟩ := exists_cylinder_box isOpen_Ioo
    (isOpen_extChartAt_target (I := model 3) α) (hU z₀ hz₀).1 (hU z₀ hz₀).2
  refine ⟨ρ, hρ, 2*B/σ, ?_⟩
  rcases Jt.eq_empty_or_nonempty with hJe | hJne
  · refine Eventually.of_forall fun n z hz => ?_
    have h1 := (hbox z hz).1
    rw [hJe] at h1
    exact absurd h1 (notMem_empty _)
  obtain ⟨m, hmJ, hmin⟩ := hJt.exists_isLeast hJne
  have hm := hJS hmJ
  have hδ : 0 < (1-σ) + m/clo := by
    have h1 : -(1-σ) < m/clo := by
      rw [lt_div_iff₀ hclo]
      linarith [hm.1]
    linarith
  have hKc' : IsCompact ((extChartAt (model 3) α).symm '' Kc) :=
    hKc.image_of_continuousOn ((continuousOn_extChartAt_symm (I := model 3) α).mono hKt)
  obtain ⟨M₀, hM₀⟩ := eventually_atTop.mp
    (steady_cgh_tensor_norm_bound_of_levels h p hb hB hC hσ hclo hδ hid hR hr hp y hlev hratio
      H hH hphi Phi R₀ hR₀ bf hsrc htgt co hconn hKc')
  refine eventually_atTop.mpr ⟨M₀, fun n hn z hz => ?_⟩
  have hb' := hbox z hz
  refine hM₀ (N + n) (by omega) _ ⟨?_, (hJS hb'.1).2.le⟩ _ ⟨_, hb'.2, rfl⟩
  have h1 : -(clo*((1-σ)-((1-σ)+m/clo))) = m := by
    rw [sub_add_cancel_left, mul_neg, neg_neg, mul_div_assoc', mul_div_cancel_left₀ _ hclo.ne']
  rw [h1]
  exact hmin hb'.1

/-- **Interior estimates of all orders for the components of the transported kernel tensors**,
with the norms bounded by the decay of the tensors on the soliton. -/
theorem steady_cgh_tensor_jet_bounds_of_levels (hH0 : ∀ k, tensorDriftField g f (H k) = 0)
    (α : P.M) {U : Set ST3} (hUo : IsOpen U) (N : ℕ)
    (hU : ∀ z ∈ U, (stCoord z).1 ∈ Ioo (-(clo*(1-σ))) (0:ℝ) ∧
      (stCoord z).2 ∈ (extChartAt (model 3) α).target)
    (hw : CGHWindow Phi bf (fun n => co.φ (N + n)) α U)
    (ab : J) (j : ℕ) {K : Set ST3} (hK : IsCompact K) (hKU : K ⊆ U) :
    ∃ Cb : ℝ, ∀ᶠ n in atTop, ∀ z ∈ K,
      ‖iteratedFDeriv ℝ j (tensorComponent (hw.centre Phi bf n)
        (cghWindowTensor h p y Phi (fun n => co.φ (N + n)) H n) ab) z‖ ≤ Cb :=
  steady_cgh_tensor_jet_bounds h p y Phi R₀ bf hsrc htgt co α hUo N
    (fun z hz => ⟨(hU z hz).1.2, (hU z hz).2⟩) hw H hH0
    (steady_cgh_tensor_hnorm_of_levels h p hb hB hC hσ hclo hid hR hr hp y hlev hratio H hH hphi
      Phi R₀ hR₀ bf hsrc htgt co hconn α N hU) ab j hK hKU

/-- **A `C^∞` convergent subsequence of the components of the transported kernel tensors.** -/
theorem steady_cgh_tensor_smooth_subsequence_of_levels
    (hH0 : ∀ k, tensorDriftField g f (H k) = 0)
    (α : P.M) {U : Set ST3} (hUo : IsOpen U) (N : ℕ)
    (hU : ∀ z ∈ U, (stCoord z).1 ∈ Ioo (-(clo*(1-σ))) (0:ℝ) ∧
      (stCoord z).2 ∈ (extChartAt (model 3) α).target)
    (hw : CGHWindow Phi bf (fun n => co.φ (N + n)) α U) :
    ∃ (s : ℕ → ℕ) (v : J → ST3 → ℂ), StrictMono s ∧ ∀ ab, ContDiffOn ℝ ∞ (v ab) U ∧
      MapCInfConvergenceOnCompacts U
        (fun n => tensorComponent (hw.centre Phi bf (s n))
          (cghWindowTensor h p y Phi (fun n => co.φ (N + n)) H (s n)) ab) (v ab) :=
  steady_cgh_tensor_smooth_subsequence h p y Phi R₀ bf hsrc htgt co α hUo N
    (fun z hz => ⟨(hU z hz).1.2, (hU z hz).2⟩) hw H hH0
    (steady_cgh_tensor_hnorm_of_levels h p hb hB hC hσ hclo hid hR hr hp y hlev hratio H hH hphi
      Phi R₀ hR₀ bf hsrc htgt co hconn α N hU)

end Levels

section Flowed
variable (h : SteadyNoncollapsed3 g f κ) (p : M)
  {a b B C τ Tend : ℝ} (ha : 0<a) (hb : 0≤b) (hB : 0≤B) (hC : 0<C) (hτ : τ ∈ Ioo (0:ℝ) 1)
  (hT : Tend ∈ Ioo (0:ℝ) 1)
  (hid : ∀ z, metricScalarAt g z + g.inner z (gradFun g f z) (gradFun g f z) = C)
  (hRl : ∀ z, a/shiftedPotential f p z ≤ metricScalarAt g z)
  (hR : ∀ z, 0 ≤ metricScalarAt g z ∧ metricScalarAt g z ≤ b/shiftedPotential f p z)
  {r : ℕ → ℝ} (hr : Tendsto r atTop atTop) (hp : ∀ n, 0 < r n) (q : ℕ → M)
  (hq : ∀ n, shiftedPotential f p (q n) = τ*r n)
  (H : ℕ → Tensor0SField (I := model 3) (M := M) (n := ∞) 2)
  (hH : ∀ n z, shiftedPotential f p z ≤ r n →
    metricTensorNorm g (H n) z ≤ B*r n/shiftedPotential f p z)
  (hH0 : ∀ k, tensorDriftField g f (H k) = 0)
  {P : PointedRiemannianManifold.{u,0,0} I3} {phi : ℕ → ℕ} (hphi : StrictMono phi)
  (Phi : PointedCGHMaps (steadyNormalizedSeq h p
    (fun n => (tensorSequenceFlow h).phi ((r n/C)*(Tend-(1-τ))) (q n))) P phi)
  (R₀ : SmoothRiemannianMetric I3 P.M) (hR₀ : RiemannianMetricComplete R₀)
  (bf : BumpFamily Phi) (hsrc : SourceIsSigmaCompact Phi) (htgt : TargetIsSigmaCompact Phi)
  (co : HalfLineMetricConvergenceData Phi R₀ bf hsrc htgt) (hconn : ConnectedSpace P.M)
include ha hb hB hC hτ hT hid hRl hR hr hp hq hH hH0 hphi hR₀ hconn

/-- **Interior estimates of all orders at the flowed marked points of the sequence of
Part 20.** -/
theorem flowed_cgh_tensor_jet_bounds (α : P.M) {U : Set ST3} (hUo : IsOpen U) (N : ℕ)
    (hU : ∀ z ∈ U, (stCoord z).1 ∈ Ioo (-(2*a/(3*C*(1-Tend))*Tend)) (0:ℝ) ∧
      (stCoord z).2 ∈ (extChartAt (model 3) α).target)
    (hw : CGHWindow Phi bf (fun n => co.φ (N + n)) α U)
    (ab : J) (j : ℕ) {K : Set ST3} (hK : IsCompact K) (hKU : K ⊆ U) :
    ∃ Cb : ℝ, ∀ᶠ n in atTop, ∀ z ∈ K,
      ‖iteratedFDeriv ℝ j (tensorComponent (hw.centre Phi bf n)
        (cghWindowTensor h p (fun n => (tensorSequenceFlow h).phi ((r n/C)*(Tend-(1-τ))) (q n))
          Phi (fun n => co.φ (N + n)) H n) ab) z‖ ≤ Cb :=
  steady_cgh_tensor_jet_bounds_of_levels h p hb hB hC
    (show (1-Tend) ∈ Ioo (0:ℝ) 1 from ⟨by linarith [hT.2], by linarith [hT.1]⟩)
    (show 0 < 2*a/(3*C*(1-Tend)) by have := hT.2; positivity) hid hR hr hp _
    (fun n => flowed_point_level (tensorSequenceFlow h) p (q n) (hp n) hC hb hτ
      ⟨hT.1.le, hT.2⟩ (hq n) hid hR)
    ((flowed_points_ratio_bounds (tensorSequenceFlow h) p ha.le hC hb hτ ⟨hT.1.le, hT.2⟩ hid
      hRl hR hr hp q hq).mono fun _ hn => hn.1)
    H hH hphi Phi R₀ hR₀ bf hsrc htgt co hconn hH0 α hUo N
    (fun z hz => by simpa only [sub_sub_cancel] using hU z hz) hw ab j hK hKU

/-- **A `C^∞` convergent subsequence of the components at the flowed marked points of the
sequence of Part 20.** -/
theorem flowed_cgh_tensor_smooth_subsequence (α : P.M) {U : Set ST3} (hUo : IsOpen U) (N : ℕ)
    (hU : ∀ z ∈ U, (stCoord z).1 ∈ Ioo (-(2*a/(3*C*(1-Tend))*Tend)) (0:ℝ) ∧
      (stCoord z).2 ∈ (extChartAt (model 3) α).target)
    (hw : CGHWindow Phi bf (fun n => co.φ (N + n)) α U) :
    ∃ (s : ℕ → ℕ) (v : J → ST3 → ℂ), StrictMono s ∧ ∀ ab, ContDiffOn ℝ ∞ (v ab) U ∧
      MapCInfConvergenceOnCompacts U
        (fun n => tensorComponent (hw.centre Phi bf (s n))
          (cghWindowTensor h p
            (fun n => (tensorSequenceFlow h).phi ((r n/C)*(Tend-(1-τ))) (q n))
            Phi (fun n => co.φ (N + n)) H (s n)) ab) (v ab) :=
  steady_cgh_tensor_smooth_subsequence_of_levels h p hb hB hC
    (show (1-Tend) ∈ Ioo (0:ℝ) 1 from ⟨by linarith [hT.2], by linarith [hT.1]⟩)
    (show 0 < 2*a/(3*C*(1-Tend)) by have := hT.2; positivity) hid hR hr hp _
    (fun n => flowed_point_level (tensorSequenceFlow h) p (q n) (hp n) hC hb hτ
      ⟨hT.1.le, hT.2⟩ (hq n) hid hR)
    ((flowed_points_ratio_bounds (tensorSequenceFlow h) p ha.le hC hb hτ ⟨hT.1.le, hT.2⟩ hid
      hRl hR hr hp q hq).mono fun _ hn => hn.1)
    H hH hphi Phi R₀ hR₀ bf hsrc htgt co hconn hH0 α hUo N
    (fun z hz => by simpa only [sub_sub_cancel] using hU z hz) hw

end Flowed

end BryantVerification.TensorChart
