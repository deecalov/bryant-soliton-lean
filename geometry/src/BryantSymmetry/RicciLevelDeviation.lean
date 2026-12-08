import BryantSymmetry.TensorKernelLevelRigidity
import BryantSymmetry.SteadyScaleImprovement

/-! Uniform approximation by one Ricci multiple on an entire potential level. -/
noncomputable section
set_option autoImplicit false
set_option backward.isDefEq.respectTransparency false
open Bundle Manifold Set Filter
open scoped Manifold ContDiff Topology

namespace BryantVerification.Killing
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Curvature
open DifferentialGeometry.Tensor0SBundle
open BryantVerification.UpstreamAdapter BryantVerification.Symmetry
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace

variable {M : Type*} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M]
  {g : SmoothRiemannianMetric (model 3) M} {f : C^∞⟮model 3, M; ℝ⟯} {κ : ℝ}
local notation "T2" => Tensor0SField (I := model 3) (M := M) (n := ∞) 2

def levelRicciDeviation (g : SmoothRiemannianMetric (model 3) M) (u : M → ℝ)
    (A : T2) (r : ℝ) : ℝ :=
  sInf {d : ℝ | 0 ≤ d ∧ ∃ a : ℝ, ∀ x, u x = r → metricTensorNorm g (A - a • metricRicci g) x ≤ d}

theorem levelRicciDeviation_nonneg (u : M → ℝ) (A : T2) (r : ℝ) :
    0 ≤ levelRicciDeviation g u A r := Real.sInf_nonneg (fun _ hd => hd.1)

theorem levelRicciDeviation_le (u : M → ℝ) (A : T2) {r a d : ℝ} (hd : 0 ≤ d)
    (ha : ∀ x, u x = r → metricTensorNorm g (A - a • metricRicci g) x ≤ d) :
    levelRicciDeviation g u A r ≤ d :=
  csInf_le ⟨0, fun _ hx => hx.1⟩ ⟨hd, a, ha⟩

private theorem continuous_ricci_error (A : T2) (x : M) :
    Continuous (fun a : ℝ => metricTensorNorm g (A - a • metricRicci g) x) := by
  change Continuous (fun a : ℝ => Real.sqrt (normSq0S g x 2 (A x - a • metricRicci g x)))
  simp only [_root_.Tensor0SBundle.normSq0S_sub, _root_.Tensor0SBundle.inner0S_smul_right,
    normSq0S_smul]
  fun_prop

variable [SigmaCompactSpace M]

/-- The best uniform error is attained by one scalar. A point on the level with nonzero
Ricci bounds every competing coefficient in a compact interval. -/
theorem steady_levelRicciDeviation_attained (h : SteadyNoncollapsed3 g f κ) (p : M)
    (A : T2) {r : ℝ} (hr : 1 ≤ r) :
    ∃ a : ℝ, ∀ x, shiftedPotential f p x = r →
      metricTensorNorm g (A - a • metricRicci g) x ≤ levelRicciDeviation g (shiftedPotential f p) A r := by
  let u := shiftedPotential f p
  obtain ⟨y, hy⟩ := VectorTransport.steady_exists_level h p hr
  let n := metricTensorNorm g (metricRicci g) y
  have hn : 0 < n := Real.sqrt_pos.mpr (lt_of_le_of_ne (normSq0S_nonneg g y 2 _)
    (Ne.symm (fun he => steady_ricci_ne_zero_at h y ((normSq0S_eq_zero_iff g y 2 _).mp he))))
  have hcA : Continuous (metricTensorNorm g A) :=
    Real.continuous_sqrt.comp (tensorNormSquared g A).contMDiff.continuous
  obtain ⟨z, _, hz⟩ := (shiftedPotential_sublevel_compact h p r).exists_isMaxOn
    ⟨y, hy.le⟩ hcA.continuousOn
  let B := metricTensorNorm g A z
  let L := (metricTensorNorm g A y + B) / n
  have hB : 0 ≤ B := Real.sqrt_nonneg _
  have hL : 0 ≤ L := div_nonneg (add_nonneg (Real.sqrt_nonneg _) hB) hn.le
  let K := (Icc 0 B ×ˢ Icc (-L) L) ∩
    (⋂ x : {x : M // u x = r}, {w : ℝ × ℝ | metricTensorNorm g (A - w.2 • metricRicci g) x ≤ w.1})
  have hK : IsCompact K := (isCompact_Icc.prod isCompact_Icc).inter_right
    (isClosed_iInter (fun x => isClosed_le ((continuous_ricci_error A x.val).comp continuous_snd)
      continuous_fst))
  have hstart : (B, (0 : ℝ)) ∈ K := by
    refine ⟨⟨⟨hB, le_rfl⟩, ⟨neg_nonpos.mpr hL, hL⟩⟩, mem_iInter.mpr (fun x => ?_)⟩
    change metricTensorNorm g (A - (0 : ℝ) • metricRicci g) x.val ≤ B
    rw [zero_smul, sub_zero]
    exact hz x.property.le
  obtain ⟨w, hw, hmin⟩ := hK.exists_isMinOn ⟨_, hstart⟩ continuous_fst.continuousOn
  have hbest : w.1 ≤ levelRicciDeviation g u A r := by
    unfold levelRicciDeviation
    apply le_csInf
    · exact ⟨B, hB, 0, fun x hx => by rw [zero_smul, sub_zero]; exact hz hx.le⟩
    rintro d ⟨hd, a, ha⟩
    by_cases hdB : d ≤ B
    · have hnorm := metricTensorNorm_add_le g (A - a • metricRicci g) ((-1 : ℝ) • A) y
      have he : A - a • metricRicci g + (-1 : ℝ) • A = (-1 : ℝ) • (a • metricRicci g) := by
        simp only [neg_one_smul]; abel
      rw [he, metricTensorNorm_smul, metricTensorNorm_smul, metricTensorNorm_smul] at hnorm
      simp only [abs_neg, abs_one, one_mul] at hnorm
      have haL : |a| ≤ L := (le_div_iff₀ hn).mpr (by linarith [ha y hy])
      apply hmin (a := (d,a))
      exact ⟨⟨⟨hd, hdB⟩, abs_le.mp haL⟩, mem_iInter.mpr (fun x => ha x x.property)⟩
    · exact hw.1.1.2.trans (le_of_not_ge hdB)
  exact ⟨w.2, fun x hx => (mem_iInter.mp hw.2 ⟨x,hx⟩).trans hbest⟩

/-- Subtracting a Ricci multiple and dividing by a positive constant transforms the
whole-level minimax error by exactly the same factor. -/
theorem steady_levelRicciDeviation_normalize (h : SteadyNoncollapsed3 g f κ) (p : M)
    (A : T2) (a : ℝ) {d r : ℝ} (hd : 0 < d) (hr : 1 ≤ r) :
    levelRicciDeviation g (shiftedPotential f p) (d⁻¹ • (A - a • metricRicci g)) r =
      levelRicciDeviation g (shiftedPotential f p) A r / d := by
  let u := shiftedPotential f p
  let H := d⁻¹ • (A - a • metricRicci g)
  have he (b : ℝ) : H - b • metricRicci g = d⁻¹ • (A - (a+d*b) • metricRicci g) := by
    dsimp only [H]
    rw [add_smul, smul_sub, smul_sub, smul_add, smul_smul d⁻¹ (d*b),
      ← mul_assoc, inv_mul_cancel₀ hd.ne', one_mul]
    abel
  have hnorm (b : ℝ) (x : M) : metricTensorNorm g (H - b • metricRicci g) x =
      metricTensorNorm g (A - (a+d*b) • metricRicci g) x / d := by
    rw [he, metricTensorNorm_smul, abs_of_pos (inv_pos.mpr hd), div_eq_inv_mul]
  apply le_antisymm
  · obtain ⟨c, hc⟩ := steady_levelRicciDeviation_attained h p A hr
    apply levelRicciDeviation_le u H (a := (c-a)/d)
      (div_nonneg (levelRicciDeviation_nonneg u A r) hd.le)
    intro x hx
    rw [hnorm, show a+d*((c-a)/d)=c by field_simp; ring]
    exact div_le_div_of_nonneg_right (hc x hx) hd.le
  · obtain ⟨b, hb⟩ := steady_levelRicciDeviation_attained h p H hr
    apply (div_le_iff₀ hd).mpr
    apply levelRicciDeviation_le u A (a := a+d*b) (mul_nonneg (levelRicciDeviation_nonneg u H r) hd.le)
    intro x hx
    exact (div_le_iff₀ hd).mp ((hnorm b x) ▸ hb x hx)

/-- Failure of cofinal approximation forces the best absolute error to be bounded
below by a fixed positive multiple of the inverse radius on every sufficiently high level. -/
theorem steady_levelRicciDeviation_lower_of_not_cofinal (h : SteadyNoncollapsed3 g f κ)
    (p : M) (hu : ∀ x, 1 ≤ shiftedPotential f p x) (A : T2)
    (hn : ¬ CofinalRicciApproximation g (shiftedPotential f p) A) :
    ∃ c > 0, ∃ r₀ ≥ (1:ℝ), ∀ r ≥ r₀, c ≤ r * levelRicciDeviation g (shiftedPotential f p) A r := by
  unfold CofinalRicciApproximation at hn
  push Not at hn
  obtain ⟨η, hη, s, hs⟩ := hn
  obtain ⟨a, _, ha, _, hR⟩ := steady_scalar_comparison_at_minimum h p hu
  refine ⟨η*a, mul_pos hη ha, max 1 s, le_max_left _ _, fun r hr => ?_⟩
  have hr1 := (le_max_left _ _).trans hr
  have hrp := zero_lt_one.trans_le hr1
  obtain ⟨b, hb⟩ := steady_levelRicciDeviation_attained h p A hr1
  obtain ⟨y, hy, herr⟩ := hs r ((le_max_right _ _).trans hr) b
  have hscalar := (hR y).1
  rw [hy] at hscalar
  have hlow := (mul_le_mul_of_nonneg_left hscalar hη.le).trans (herr.le.trans (hb y hy))
  rw [← mul_div_assoc] at hlow
  simpa only [mul_comm r] using (div_le_iff₀ hrp).mp hlow

end BryantVerification.Killing
