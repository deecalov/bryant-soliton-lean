import BryantSymmetry.SpatialNeckGradient
import DifferentialGeometry.Geometry.Metric.Convergence.Curvature.Scalar

noncomputable section
open Bundle Manifold Set Filter
open scoped Manifold Topology ContDiff BigOperators
set_option backward.isDefEq.respectTransparency false
set_option maxHeartbeats 600000
namespace BryantVerification.CylinderGradient
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Operator
open DifferentialGeometry.Geometry.Curvature DifferentialGeometry.Geometry.Metric
open DifferentialGeometry.CheegerGromovCompactness DifferentialGeometry.Tensor0SBundle
open DifferentialGeometry.PDE.RicciFlow.Perelman.KappaSolutions
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace

theorem restrictedUnitCylinder_ricci_le (U : TopologicalSpace.Opens SpatialNeckCylinder)
    (x : U) (v : TangentSpace SpatialNeckCylinderModel x) :
    |ricciTensor (unitCylinderMetric.restrictOpen U) x v v| ≤
      (unitCylinderMetric.restrictOpen U).inner x v v := by
  rw [abs_of_nonneg (restrictedUnitCylinder_ricci_nonneg U x v), restrictedUnitCylinder_ricci_quad]
  nlinarith [sq_nonneg v.2]

theorem restrictedUnitCylinder_scalar_le (U : TopologicalSpace.Opens SpatialNeckCylinder) (x : U) :
    metricScalarAt (unitCylinderMetric.restrictOpen U) x ≤ 3 := by
  let G := unitCylinderMetric.restrictOpen U
  obtain ⟨b, hb⟩ := exists_orthonormal_basis G x
  have ht := scalarCurv_eq_orthonormal_trace G x b hb
  rw [← metricScalar_eq_scal] at ht
  have hr (i) : ricciTensor G x (b i) (b i) ≤ 1 := by
    have hh := (le_abs_self (ricciTensor G x (b i) (b i))).trans
      (restrictedUnitCylinder_ricci_le U x (b i))
    simpa [G, hb i i] using hh
  rw [ht]
  calc
    _ ≤ ∑ _ : Fin (Module.finrank ℝ (EuclideanSpace ℝ (Fin 2) × ℝ)), (1 : ℝ) :=
      Finset.sum_le_sum (fun i _ => hr i)
    _ = 3 := by simp [Module.finrank_prod]

variable {E H N : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]
  [FiniteDimensional ℝ E] [CompleteSpace E] [TopologicalSpace H]
  {I : ModelWithCorners ℝ E H} [I.Boundaryless]
  [TopologicalSpace N] [ChartedSpace H N] [IsManifold I ∞ N]
  [T2Space N] [SigmaCompactSpace N]
  {g : SmoothRiemannianMetric I N} {mark : SpatialNeckSphere} {p : N} {ε : ℝ}

theorem neck_scalar_upper (W : SpatialNeckWitness g mark p ε) (hε : ε ≤ 1 / 10000)
    (x : spatialNeckBuffer ε) (hx : x ∈ spatialNeckClosedCore ε) :
    metricScalarAt g (W.embedding x) ≤ 2 * metricScalarAt g p := by
  let G := unitCylinderMetric.restrictOpen (spatialNeckBuffer ε)
  have hceil : 2 ≤ Nat.ceil ε⁻¹ := by
    have hi : (2 : ℝ) ≤ ε⁻¹ := by
      rw [inv_eq_one_div, le_div_iff₀ W.epsilon_pos]
      linarith
    exact_mod_cast hi.trans (Nat.le_ceil ε⁻¹)
  have hjet : ∀ a : ℕ, a ≤ 2 → metricDerivNorm a W.normalizedMetric G G x ≤ ε :=
    fun a ha => (W.metricDerivNorm_lt a (ha.trans hceil) x hx).le
  have hn : (Module.finrank ℝ (EuclideanSpace ℝ (Fin 2) × ℝ) : ℝ) = 3 := by
    simp [Module.finrank_prod]
  have hh := metricScalar_difference_le_relative_two_jets G W.normalizedMetric x (Kb := 1)
    W.epsilon_pos.le (show ε ≤ 1 by linarith)
    (by rw [hn]; linarith)
    hjet (fun v => by simpa only [one_mul] using restrictedUnitCylinder_ricci_le (spatialNeckBuffer ε) x v)
  have hsc := restrictedUnitCylinder_scalar_le (spatialNeckBuffer ε) x
  rw [hn] at hh
  have hupper : metricScalarAt W.normalizedMetric x ≤ 4 := by
    have hp := (abs_le.mp hh).2
    change metricScalarAt G x ≤ 3 at hsc
    linarith
  rw [neck_scalar W x] at hupper
  have hscale : 0 < metricScalarAt g p / 2 := by have := W.scalar_pos; positivity
  rw [← div_eq_inv_mul] at hupper
  have ht := (div_le_iff₀ hscale).mp hupper
  linarith

/-- Quantitative convergence to the axial line, in the actual neck chart. -/
theorem neck_gradient_axis_estimate (W : SpatialNeckWitness g mark p ε)
    (hε : ε ≤ 1 / 10000) (F : N → ℝ) (hF : ContMDiff I 𝓘(ℝ, ℝ) ∞ F)
    {C η : ℝ} (hC : 0 < C) (hη : 1 ≤ η)
    (hid : ∀ y, metricScalarAt g y + g.inner y (gradFun g F y) (gradFun g F y) = C)
    (hR : ∀ y, 0 ≤ metricScalarAt g y)
    (hRic : ∀ y, 2 * ricciTensor g y (gradFun g F y) (gradFun g F y) ≤ η * metricScalarAt g y ^ 2)
    (x : spatialNeckBuffer ε) (hx : x ∈ spatialNeckClosedCore ε) :
    ∃ σ : ℝ, (σ = 1 ∨ σ = -1) ∧
      (unitCylinderMetric.restrictOpen (spatialNeckBuffer ε)).inner x
        (neckPotentialGradient W F C x - σ • restrictedCylinderAxis (spatialNeckBuffer ε) x)
        (neckPotentialGradient W F C x - σ • restrictedCylinderAxis (spatialNeckBuffer ε) x) ≤
      (2 + 8 * η) * metricScalarAt g p / C + 5186 * ε := by
  let G := unitCylinderMetric.restrictOpen (spatialNeckBuffer ε)
  let Z := neckPotentialGradient W F C x
  let q := G.inner x Z Z
  have hq : 0 ≤ q := metric_inner_self_nonneg G x Z
  have henergy := neckPotentialGradient_energy W F hF hC hid x
  change W.normalizedMetric.inner x Z Z = 1 - metricScalarAt g (W.embedding x) / C at henergy
  have hsc := neck_scalar_upper W hε x hx
  have hceil : 2 ≤ Nat.ceil ε⁻¹ := by
    have hi : (2 : ℝ) ≤ ε⁻¹ := by
      rw [inv_eq_one_div, le_div_iff₀ W.epsilon_pos]
      linarith
    exact_mod_cast hi.trans (Nat.le_ceil ε⁻¹)
  have hjet : ∀ a : ℕ, a ≤ 2 → metricDerivNorm a W.normalizedMetric G G x ≤ ε :=
    fun a ha => (W.metricDerivNorm_lt a (ha.trans hceil) x hx).le
  have hd := metricDifference_abs_le W.normalizedMetric G G x Z Z
  rw [mul_assoc, ← sq, Real.sq_sqrt hq] at hd
  have hd' : |W.normalizedMetric.inner x Z Z - q| ≤ ε * q :=
    hd.trans (mul_le_mul_of_nonneg_right (hjet 0 (by norm_num)) hq)
  have hsmall : ε ≤ 1 / 2 := by linarith
  have hq2 : q ≤ 2 := by
    have hab := (abs_le.mp hd').2
    have hab' := (abs_le.mp hd').1
    have hrc : 0 ≤ metricScalarAt g (W.embedding x) / C := div_nonneg (hR _) hC.le
    nlinarith
  have hnorm : |q - 1| ≤ 2 * metricScalarAt g p / C + 2 * ε := by
    have hd2 : |W.normalizedMetric.inner x Z Z - q| ≤ 2 * ε :=
      hd'.trans (by nlinarith [W.epsilon_pos])
    have hbound := (div_le_div_iff_of_pos_right hC).mpr hsc
    have hrc : 0 ≤ metricScalarAt g (W.embedding x) / C := div_nonneg (hR _) hC.le
    have h1 : |W.normalizedMetric.inner x Z Z - 1| = metricScalarAt g (W.embedding x) / C := by
      rw [henergy]
      have heq : 1 - metricScalarAt g (W.embedding x) / C - 1 =
          -(metricScalarAt g (W.embedding x) / C) := by ring
      rw [heq, abs_neg, abs_of_nonneg hrc]
    calc
      |q - 1| ≤ |q - W.normalizedMetric.inner x Z Z| + |W.normalizedMetric.inner x Z Z - 1| :=
        abs_sub_le _ _ _
      _ ≤ 2 * ε + 2 * metricScalarAt g p / C := by
        rw [abs_sub_comm q, h1]
        exact add_le_add hd2 hbound
      _ = _ := by ring
  have hrd := metricRicci_difference_le_relative_two_jets G W.normalizedMetric x
    W.epsilon_pos.le (show ε ≤ 1 by linarith)
    (by simp [Module.finrank_prod]; linarith) hjet Z
  have hn : (Module.finrank ℝ (EuclideanSpace ℝ (Fin 2) × ℝ) : ℝ) = 3 := by
    simp [Module.finrank_prod]
  rw [hn] at hrd
  have hrd' : |ricciTensor W.normalizedMetric x Z Z - ricciTensor G x Z Z| ≤ 2592 * ε := by
    change |ricciTensor W.normalizedMetric x Z Z - ricciTensor G x Z Z| ≤ 3 * (432 * ε) * q at hrd
    exact hrd.trans (by nlinarith [W.epsilon_pos])
  have hric := neckPotentialGradient_ricci W F hF hC x
  change ricciTensor W.normalizedMetric x Z Z = _ at hric
  have hscale : 0 < C * (metricScalarAt g p / 2) := by have := W.scalar_pos; positivity
  have hsource : ricciTensor W.normalizedMetric x Z Z ≤ 4 * η * metricScalarAt g p / C := by
    rw [hric]
    apply (div_le_iff₀ hscale).mpr
    have hh := hRic (W.embedding x)
    have hs2 : metricScalarAt g (W.embedding x) ^ 2 ≤ (2 * metricScalarAt g p) ^ 2 :=
      pow_le_pow_left₀ (hR _) hsc 2
    have hm := mul_le_mul_of_nonneg_left hs2 (show 0 ≤ η by linarith)
    have heq : (4 * η * metricScalarAt g p / C) * (C * (metricScalarAt g p / 2)) =
        2 * η * metricScalarAt g p ^ 2 := by field_simp; ring
    rw [heq]
    linarith
  have hr0 := restrictedUnitCylinder_ricci_nonneg (spatialNeckBuffer ε) x Z
  have hrb : ricciTensor G x Z Z ≤ 4 * η * metricScalarAt g p / C + 2592 * ε := by
    have ht := (abs_le.mp hrd').1
    linarith
  rw [restrictedUnitCylinder_ricci_quad] at hr0 hrb
  obtain ⟨σ, hσ, he⟩ := signed_axis_algebra hnorm hr0 hrb
  refine ⟨σ, hσ, ?_⟩
  rw [restrictedUnitCylinder_axis_distance]
  change q + σ ^ 2 - 2 * σ * Z.2 ≤ _
  exact he.trans_eq (by ring)

end BryantVerification.CylinderGradient
