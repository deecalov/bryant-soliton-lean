import BryantSymmetry.FlowedCylinderLimit
import BryantSymmetry.CompactRicciNormBound
import BryantSymmetry.NeckPointCapture
import BryantSymmetry.CylinderSliceErrorLimit

/-! The bound on the necks for the limit of the kernel tensors (item (g)), and the rigidity of
the decaying kernel without hypotheses.

`NeckTensorCylinderBoundBefore g f p` (Part 38) is the compactness input of the rigidity with
an eventual upper bound for the norms of the Ricci-subtracted tensors near the central
spheres of the necks. It is proved here for the limit of Parts 33-38:

* **`neck_bound_data`**: for the sequence of Part 20 with symmetric kernel tensors, spatial
  necks `W n` at the marked points with `δ n → 0`, and a base time `Tend ∈ (1 - τ, 1)`, there
  are a subsequence `σ`, coefficients `L`, and a family on the model cylinder with the
  properties of `flowed_cgh_cylinder_limit` such that: whenever the slice error of the family
  at the level time `1 - τ` with the coefficient `a` is at most `M₀` on the central sphere,
  for every `ε > 0` eventually `|H (σ n) - (L n a) Ric g|_g ≤ M₀ + ε` at all points of the
  neck `W (σ n)` of height less than one. Here `σ n` is the index of the `n`-th term of the
  convergent subsequence and `L n = c/R(y)`, `c = 1/(1 - Tend)`, `y` the flowed marked point.

  The points of the neck of height less than one, moved by the flow to the base points, are
  images of points of one compact set `K` of the limit manifold (`neck_points_captured`; the
  ratio `R(y)/R(q)` is bounded because `(r/C) R(y) → c` and `R(q) ≥ a/(τ r)`); the tensor
  norm at the point of the neck is the norm at the flowed image at the accepted time
  `-R(y) T`, which tends to `c ((1 - τ) - Tend)`; on `K` these norms are eventually at most
  `M₀ + ε` (`ricci_norm_eventually_le_on_compact`), because the norm of the limit minus
  `c a Ric` at that time is at most `M₀` everywhere (`limit_ricci_norm_le_of_sliceError`).
* **`steady_neckTensorCylinderBoundBefore`**: `NeckTensorCylinderBoundBefore g f p` for every
  steady noncollapsed soliton and every `p` with `u ≥ 1` (`Tend = 1 - τ/2`, `K₀ = 2B`).
* **`steady_decaying_kernel_rigidity`**, `steady_decaying_kernel_eq_ricci_span`: the decaying
  symmetric kernel of the drift operator is the line of the Ricci tensor.
* **`steady_corrected_rotation_isKilling`**: the corrected rotations are Killing fields. -/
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
open BryantVerification.CylinderGradient BryantVerification.CylinderVector
set_option maxHeartbeats 2400000
set_option backward.isDefEq.respectTransparency false
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace
private local instance : Fact (Module.finrank ℝ (EuclideanSpace ℝ (Fin 3)) = 2+1) := ⟨by simp⟩
local notation "E3" => EuclideanSpace ℝ (Fin 3)
local notation "ST3" => WithLp 2 (ℝ × E3)
local notation "Cyl" => SpatialNeckCylinder
local notation "Ic" => SpatialNeckCylinderModel
attribute [local instance] PointedRiemannianManifold.topology PointedRiemannianManifold.charted
  PointedRiemannianManifold.smooth PointedRiemannianManifold.t2 PointedRiemannianManifold.sigmaCompact
attribute [local instance] PointedFlowData.topology PointedFlowData.charted
  PointedFlowData.smooth PointedFlowData.t2 PointedFlowData.sigmaCompact
attribute [local instance] sourceDomTop sourceDomCharted sourceDomSmooth sourceDomT2
  targetDomTop targetDomCharted targetDomSmooth targetDomT2 cghSupCharted cghSup_isManifold

variable {M : Type u} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M] [SigmaCompactSpace M]
  {g : SmoothRiemannianMetric (model 3) M} {f : C^∞⟮model 3,M;ℝ⟯} {κ : ℝ}

section Witness
attribute [local instance] r17ThreeCharted r17Three_isManifold r17ThreeTangentT2

/-- A spatial neck of the soliton metric in the Euclidean charts, as in the statements of
Parts 24-38. -/
abbrev SteadyNeckWitness (g : SmoothRiemannianMetric (model 3) M) (mark : SpatialNeckSphere)
    (q : M) (δ : ℝ) :=
  SpatialNeckWitness (r17ThreeMetric g) mark q δ

/-- The point of the soliton with the coordinates `x` of the neck. -/
abbrev SteadyNeckWitness.point {mark : SpatialNeckSphere} {q : M} {δ : ℝ}
    (W : SteadyNeckWitness g mark q δ) (x : spatialNeckBuffer δ) : M :=
  W.embedding x

end Witness

/-- **The limit on the model cylinder with the bound on the necks.** -/
theorem neck_bound_data (h : SteadyNoncollapsed3 g f κ) (p : M)
    {a b B C τ Tend : ℝ} (ha : 0<a) (hb : 0≤b) (hB : 0≤B) (hC : 0<C) (hτ : τ ∈ Ioo (0:ℝ) 1)
    (hT : Tend ∈ Ioo (1-τ) 1)
    (hid : ∀ z, metricScalarAt g z + g.inner z (gradFun g f z) (gradFun g f z) = C)
    (hRl : ∀ z, a/shiftedPotential f p z ≤ metricScalarAt g z)
    (hR : ∀ z, 0 ≤ metricScalarAt g z ∧ metricScalarAt g z ≤ b/shiftedPotential f p z)
    {r : ℕ → ℝ} (hr : Tendsto r atTop atTop) (hp : ∀ n, 0 < r n) (q : ℕ → M)
    (hq : ∀ n, shiftedPotential f p (q n) = τ*r n)
    (H : ℕ → Tensor0SField (I := model 3) (M := M) (n := ∞) 2)
    (hH : ∀ n z, shiftedPotential f p z ≤ r n →
      metricTensorNorm g (H n) z ≤ B*r n/shiftedPotential f p z)
    (hH0 : ∀ k, tensorDriftField g f (H k) = 0)
    (hsym : ∀ (n : ℕ) (z : M) (v w : TangentSpace (model 3) z),
      H n z (vec2 v w) = H n z (vec2 w v))
    {δ : ℕ → ℝ} (hδ : Tendsto δ atTop (𝓝 0)) (mark : ℕ → SpatialNeckSphere)
    (W : ∀ n, SteadyNeckWitness g (mark n) (q n) (δ n)) :
    ∃ (σ : ℕ → ℕ) (L : ℕ → ℝ) (Ac : ℝ → CylinderTwoTensor), StrictMono σ ∧
      CylinderJointSmoothBefore Tend Ac ∧
      (∀ s, ∀ hs : s ∈ Ioo (0:ℝ) Tend,
        HeightInvariant (Ac s) ∧ SymmetricSlice (Ac s) ∧
          CylinderHeatAt Ac s (hs.2.trans hT.2)) ∧
      (∀ s, ∀ hs : s ∈ Ioo (0:ℝ) Tend, ∀ x : Cyl,
        Real.sqrt (normSq0S (shrinkingCylinderMetric s (hs.2.trans hT.2)) x 2 (Ac s x)) ≤
          2*B/(1-s)) ∧
      ∀ a' M₀ : ℝ, (∀ θ : SpatialNeckSphere,
          cylinderSliceError Ac (1-τ) (by linarith [hτ.1]) a' θ ≤ M₀) →
        ∀ ε : ℝ, 0 < ε → ∀ᶠ n in atTop, ∀ x : spatialNeckBuffer (δ (σ n)), |x.val.2| < 1 →
          metricTensorNorm g (H (σ n) - (L n*a') • metricRicci g) ((W (σ n)).point x) ≤
            M₀ + ε := by
  have hT' : Tend ∈ Ioo (0:ℝ) 1 := ⟨by linarith [hT.1, hτ.2], hT.2⟩
  obtain ⟨ν, hν, hratio, P, phi, hphi, Phi, R₀, -, bf, hsrc, htgt, co, -, hcomplete,
      ⟨-, e, -, hcyl⟩, W', s, A, hs, hcover, hcomp, hsmooth, hvals, hnorm⟩ :=
    flowed_cgh_limit_tensor_level h p ha hb hB hC hτ hT' hid hRl hR hr hp q hq H hH hH0 hsym
  have hσ : 0 < 1-Tend := sub_pos.mpr hT.2
  have hc : (0:ℝ) < 1/(1-Tend) := one_div_pos.mpr hσ
  have hescape : Tendsto (fun n => (riemannianEDistOf g p
      (flowedMarkedPoints h r q C τ Tend ν n)).toReal) atTop atTop :=
    flowed_points_escape h (tensorSequenceFlow h) p hC hb hτ ⟨hT'.1.le, hT'.2⟩ hid hR
      (hr.comp hν.tendsto_atTop) (fun n => hp (ν n)) (fun n => q (ν n)) (fun n => hq (ν n))
  have htime : ∀ s' ∈ Ioo (0:ℝ) Tend,
      1/(1-Tend)*(s'-Tend) ∈ Ioo (-(1/(1-Tend)*Tend)) (0:ℝ) := by
    intro s' hs'
    constructor
    · have h1 := mul_pos hc hs'.1
      linarith [mul_sub (1/(1-Tend)) s' Tend]
    · exact mul_neg_of_pos_of_neg hc (by linarith [hs'.2])
  have hmetric : ∀ s' (hs' : s' ∈ Ioo (0:ℝ) Tend),
      Diffeomorph.pullbackMetricCross
        (scaleMetric (1/(1-Tend))⁻¹ (inv_pos.mpr hc)
          (supMetric (co.gInf (1/(1-Tend)*(s'-Tend)))))
        (levelCylinderMap e (1/(1-Tend)) hc) = shrinkingCylinderMetric s' (hs'.2.trans hT.2) := by
    intro s' hs'
    have ht0 : 1/(1-Tend)*(s'-Tend) ≤ 0 := (htime s' hs').2.le
    refine levelCylinderMap_metric (co.gInf _) e hc (hs'.2.trans hT.2) (ht0.trans_lt one_pos)
      (hcyl _ ht0) ?_
    field_simp
    ring
  have hprop : ∀ s', ∀ hs' : s' ∈ Ioo (0:ℝ) Tend,
      HeightInvariant (cylinderLevelFamily (levelCylinderMap e (1/(1-Tend)) hc)
          (1/(1-Tend)) Tend A s') ∧
        SymmetricSlice (cylinderLevelFamily (levelCylinderMap e (1/(1-Tend)) hc)
          (1/(1-Tend)) Tend A s') ∧
        CylinderHeatAt (cylinderLevelFamily (levelCylinderMap e (1/(1-Tend)) hc)
          (1/(1-Tend)) Tend A) s' (hs'.2.trans hT.2) := by
    intro s' hs'
    refine ⟨?_, ?_, ?_⟩
    · refine cylinderLevelFamily_heightInvariant _ (fun t => supMetric (co.gInf t)) A hc
        (hs'.2.trans hT.2) (hmetric s' hs') fun x v w => ?_
      exact limit_tensor_cylinder_axis_parallel h p (flowedMarkedPoints h r q C τ Tend ν) Phi co
        (fun n => H (ν n)) (fun k => hH0 (ν k)) hescape hphi e hcyl W' s hs A hcover hcomp
        (htime s' hs') (x.1, Real.sqrt (1/(1-Tend)) * x.2) (Real.sqrt (1/(1-Tend)))
        (mfderiv Ic (model 3) (levelCylinderMap e (1/(1-Tend)) hc) x (axisSection x))
        (levelCylinderMap_axis e (1/(1-Tend)) hc x) v w
    · exact cylinderLevelFamily_symm _ _ Tend A s' fun y v w =>
        (hvals _ (htime s' hs') y v w).2.1
    · exact cylinderLevelFamily_heat _ (fun t => supMetric (co.gInf t)) A hc (hs'.2.trans hT.2)
        (hmetric s' hs') fun y v w => (hvals _ (htime s' hs') y v w).2.2
  refine ⟨fun n => ν (phi (co.φ (s n))),
    fun n => 1/(1-Tend) *
      (metricScalarAt g (flowedMarkedPoints h r q C τ Tend ν (phi (co.φ (s n)))))⁻¹,
    cylinderLevelFamily (levelCylinderMap e (1/(1-Tend)) hc) (1/(1-Tend)) Tend A,
    hν.comp (hphi.comp (co.strictMono.comp hs)),
    cylinderLevelFamily_jointSmooth _ A hsmooth htime, hprop, fun s' hs' x => ?_,
    fun a' M₀ hM ε hε => ?_⟩
  · rw [cylinderLevelFamily_norm _ (fun t => supMetric (co.gInf t)) A hc (hs'.2.trans hT.2)
      (hmetric s' hs') x]
    have hbound := (hnorm _ (htime s' hs') (levelCylinderMap e (1/(1-Tend)) hc x)).2
    have hlevel : Tend + 1/(1-Tend)*(s'-Tend)/(1/(1-Tend)) = s' := by
      field_simp
      ring
    rw [hlevel] at hbound
    exact hbound
  · -- the bound for the limit at the accepted time of the level `1 - τ`
    have hsI : (1-τ) ∈ Ioo (0:ℝ) Tend := ⟨by linarith [hτ.2], hT.1⟩
    have htI := htime (1-τ) hsI
    obtain ⟨hinv, hsymc, -⟩ := hprop (1-τ) hsI
    have hlimit : ∀ X : P.M,
        metricTensorNorm (supMetric (co.gInf (1/(1-Tend)*((1-τ)-Tend))))
          (A (1/(1-Tend)*((1-τ)-Tend)) - (1/(1-Tend)*a') •
            metricRicci (supMetric (co.gInf (1/(1-Tend)*((1-τ)-Tend))))) X ≤ M₀ :=
      fun X => limit_ricci_norm_le_of_sliceError (levelCylinderMap e (1/(1-Tend)) hc)
        (fun t => supMetric (co.gInf t)) A hc (hsI.2.trans hT.2) (hmetric (1-τ) hsI) hinv hsymc
        hM X
    -- the accepted times of the marked points
    have hidx : Tendsto (fun k => phi (co.φ (s k))) atTop atTop :=
      hphi.tendsto_atTop.comp (co.strictMono.tendsto_atTop.comp hs.tendsto_atTop)
    have hτk : Tendsto (fun k => (r (ν (phi (co.φ (s k))))/C *
        metricScalarAt g (flowedMarkedPoints h r q C τ Tend ν (phi (co.φ (s k))))) *
        ((1-τ)-Tend)) atTop (𝓝 (1/(1-Tend)*((1-τ)-Tend))) :=
      (hratio.comp hidx).mul_const _
    -- the ratio of the scalar curvatures at the flowed and at the marked points
    have hΛ0 : 0 ≤ (1/(1-Tend)+1)*C*τ/a :=
      div_nonneg (mul_nonneg (mul_nonneg (by linarith) hC.le) hτ.1.le) ha.le
    have hΛ : ∀ᶠ n in atTop, metricScalarAt g (flowedMarkedPoints h r q C τ Tend ν n) ≤
        ((1/(1-Tend)+1)*C*τ/a) * metricScalarAt g (q (ν n)) := by
      filter_upwards [hratio.eventually (ge_mem_nhds (lt_add_one (1/(1-Tend))))] with n hn
      have hrp := hp (ν n)
      have hne1 := hrp.ne'
      have hne2 := ha.ne'
      have hne3 := hτ.1.ne'
      have hne4 := hC.ne'
      have hRq := hRl (q (ν n))
      rw [hq (ν n)] at hRq
      have hRy : metricScalarAt g (flowedMarkedPoints h r q C τ Tend ν n) ≤
          (1/(1-Tend)+1)*C/r (ν n) := by
        rw [le_div_iff₀ hrp]
        calc metricScalarAt g (flowedMarkedPoints h r q C τ Tend ν n) * r (ν n)
            = r (ν n)/C * metricScalarAt g (flowedMarkedPoints h r q C τ Tend ν n) * C := by
              field_simp
          _ ≤ (1/(1-Tend)+1)*C := mul_le_mul_of_nonneg_right hn hC.le
      calc metricScalarAt g (flowedMarkedPoints h r q C τ Tend ν n)
          ≤ (1/(1-Tend)+1)*C/r (ν n) := hRy
        _ = ((1/(1-Tend)+1)*C*τ/a) * (a/(τ*r (ν n))) := by field_simp
        _ ≤ ((1/(1-Tend)+1)*C*τ/a) * metricScalarAt g (q (ν n)) :=
          mul_le_mul_of_nonneg_left hRq hΛ0
    -- the capture of the points of the necks
    have hTnn : ∀ n, 0 ≤ r (ν n)/C*(Tend-(1-τ)) := fun n =>
      mul_nonneg (div_pos (hp _) hC).le (by linarith [hT.1])
    obtain ⟨K, hK, hcap⟩ := neck_points_captured h p (flowedMarkedPoints h r q C τ Tend ν) Phi co
      hphi (hcomplete 0 le_rfl) (fun n => q (ν n)) (fun n => r (ν n)/C*(Tend-(1-τ))) hTnn
      (fun n => rfl) hΛ0 hΛ (hδ.comp hν.tendsto_atTop) (fun n => mark (ν n)) (fun n => W (ν n))
    have hbd := ricci_norm_eventually_le_on_compact h p (flowedMarkedPoints h r q C τ Tend ν)
      Phi co (fun n => H (ν n)) W' s A hcover hcomp hs hK (1/(1-Tend)*a') htI hτk
      (fun X _ => hlimit X) hε
    filter_upwards [hs.tendsto_atTop.eventually hcap, hbd] with k hcapk hbdk x hx
    obtain ⟨X, hXK, hXeq⟩ := hcapk x hx
    have hb := hbdk X hXK
    have hρ : 0 < metricScalarAt g (flowedMarkedPoints h r q C τ Tend ν (phi (co.φ (s k)))) :=
      steady_scalar_positive h _
    have htk : (metricScalarAt g (flowedMarkedPoints h r q C τ Tend ν (phi (co.φ (s k)))))⁻¹ *
        (r (ν (phi (co.φ (s k))))/C *
          metricScalarAt g (flowedMarkedPoints h r q C τ Tend ν (phi (co.φ (s k)))) *
          ((1-τ)-Tend)) = -(r (ν (phi (co.φ (s k))))/C*(Tend-(1-τ))) := by
      field_simp
      ring
    rw [htk, hXeq, ← (tensorSequenceFlow h).phi_symm, Diffeomorph.symm_apply_apply] at hb
    have hcoef : (metricScalarAt g (flowedMarkedPoints h r q C τ Tend ν (phi (co.φ (s k)))))⁻¹ *
        (1/(1-Tend)*a') = 1/(1-Tend) *
        (metricScalarAt g (flowedMarkedPoints h r q C τ Tend ν (phi (co.φ (s k)))))⁻¹ * a' := by
      ring
    rw [hcoef] at hb
    exact hb

/-- **The compactness input of the kernel rigidity with the bound on the necks holds for
every steady noncollapsed soliton.** -/
theorem steady_neckTensorCylinderBoundBefore (h : SteadyNoncollapsed3 g f κ) (p : M)
    (hu : ∀ x, 1 ≤ shiftedPotential f p x) : NeckTensorCylinderBoundBefore g f p := by
  obtain ⟨C, hC, hid⟩ := hamilton_constant_positive h
  obtain ⟨a₀, b, ha₀, hb, hcmp⟩ := steady_scalar_comparison_at_minimum h p hu
  intro B hB
  refine ⟨2*B, by positivity, fun τ hτ r q H δ mark W hr hδ hH => ?_⟩
  have hq : ∀ n, shiftedPotential f p (q n) = τ*r n := fun n => (hH n).1
  have hp : ∀ n, 0 < r n := fun n =>
    pos_of_mul_pos_right (by linarith [hu (q n), hq n] : 0 < τ*r n) hτ.1.le
  have hker := fun n => (mem_decayingSymmetricTensorKernel_iff g f (shiftedPotential f p)
    (1/32) (H n)).mp (hH n).2.1
  obtain ⟨σ, L, Ac, hσ, hsm, hprop, hbd, hneck⟩ := neck_bound_data h p ha₀ hb.le hB.le hC hτ
    (Tend := 1 - τ/2) ⟨by linarith [hτ.1], by linarith [hτ.1]⟩ hid (fun z => (hcmp z).1)
    (fun z => ⟨(steady_scalar_positive h z).le, (hcmp z).2⟩) hr hp q hq H
    (fun n => (hH n).2.2.2) (fun k => (hker k).1) (fun n => (hker n).2.1) hδ mark W
  refine ⟨1 - τ/2, ⟨by linarith [hτ.1], by linarith [hτ.1]⟩, σ, L, Ac, hσ, hsm,
    fun s hs => hprop s hs, fun s hs x => ?_,
    fun a' M₀ hM ε hε => ⟨1, one_pos, hneck a' M₀ hM ε hε⟩⟩
  exact hbd s ⟨hs.1, lt_of_lt_of_le hs.2 (min_le_right _ _)⟩ x

/-- **Rigidity of the decaying kernel.** On a steady noncollapsed soliton every symmetric
two-tensor field in the kernel of the drift operator with the decay `u^{-1/32}` is a multiple
of the Ricci tensor. -/
theorem steady_decaying_kernel_rigidity (h : SteadyNoncollapsed3 g f κ) (p : M)
    (hu : ∀ x, 1 ≤ shiftedPotential f p x)
    (A : Tensor0SField (I := model 3) (M := M) (n := ∞) 2)
    (hA : A ∈ decayingSymmetricTensorKernel g f (shiftedPotential f p) (1/32:ℝ)) :
    ∃ a : ℝ, A = a • metricRicci g :=
  steady_decaying_kernel_rigidity_of_neck_bound_before h p hu
    (steady_neckTensorCylinderBoundBefore h p hu) A hA

/-- **The decaying kernel is the line of the Ricci tensor.** -/
theorem steady_decaying_kernel_eq_ricci_span (h : SteadyNoncollapsed3 g f κ) (p : M)
    (hu : ∀ x, 1 ≤ shiftedPotential f p x) :
    decayingSymmetricTensorKernel g f (shiftedPotential f p) (1/32:ℝ) =
      Submodule.span ℝ {metricRicci g} :=
  steady_decaying_kernel_eq_ricci_span_of_neck_bound_before h p hu
    (steady_neckTensorCylinderBoundBefore h p hu)

/-- **The corrected rotations are Killing fields.** -/
theorem steady_corrected_rotation_isKilling (h : SteadyNoncollapsed3 g f κ) :
    ∃ p : M, (∀ x : M, 1 ≤ shiftedPotential f p x) ∧
      ∀ (U : SmoothVectorField M) (B : ℝ), 0 ≤ B →
        (∀ x : M, Real.sqrt (g.inner x (vectorDrift g f U x) (vectorDrift g f U x)) ≤
          B * (shiftedPotential f p x) ^ (-(9 / 16 : ℝ))) →
        TensorPowerDecay g (shiftedPotential f p) (1 / 32) (metricLieTensor g U) →
        ∃ (V : SmoothVectorField M) (K a : ℝ),
          (∀ x : M, metricFieldNorm g V x ≤ K * (shiftedPotential f p x) ^ (15 / 32 : ℝ)) ∧
          correctedRotation g f U V a ∈ killingFields g := by
  obtain ⟨p, hu, himp⟩ := steady_corrected_rotation_isKilling_of_neck_bound_before h
  exact ⟨p, hu, himp (steady_neckTensorCylinderBoundBefore h p hu)⟩

end BryantVerification.TensorChart
