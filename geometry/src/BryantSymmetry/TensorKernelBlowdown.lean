import BryantSymmetry.RicciLevelDeviation
import BryantSymmetry.TensorDeviationScales

/-! Normalized tensor solutions on pairs of high potential levels. -/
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
  [IsManifold (model 3) ∞ M] [T2Space M] [SigmaCompactSpace M]
  {g : SmoothRiemannianMetric (model 3) M} {f : C^∞⟮model 3, M; ℝ⟯} {κ : ℝ}
local notation "T2" => Tensor0SField (I := model 3) (M := M) (n := ∞) 2

/-- Uniform sublevel bound for a symmetric solution with unit boundary norm. Both
scalar comparison constants are fixed by the soliton before choosing the field or radius. -/
theorem steady_kernel_sublevel_norm_bound (h : SteadyNoncollapsed3 g f κ) (p : M)
    (hu : ∀ x, 1 ≤ shiftedPotential f p x) :
    ∃ B > 0, ∀ (r : ℝ), 1 ≤ r → ∀ (H : T2), tensorDriftField g f H = 0 →
      (∀ x v w, H x (vec2 v w) = H x (vec2 w v)) →
      (∀ x, shiftedPotential f p x = r → metricTensorNorm g H x ≤ 1) →
      ∀ x, shiftedPotential f p x ≤ r → metricTensorNorm g H x ≤ B*r/shiftedPotential f p x := by
  let u := shiftedPotential f p
  obtain ⟨a, b, ha, hb, hR⟩ := steady_scalar_comparison_at_minimum h p hu
  refine ⟨b/a, div_pos hb ha, fun r hr H hT hsym hbd x hx => ?_⟩
  have hrp : 0 < r := zero_lt_one.trans_le hr
  have hra : 0 ≤ r/a := (div_pos hrp ha).le
  have hi := steady_kernel_scalar_comparison h H hT hsym (shiftedPotential_sublevel_compact h p r)
    hra (fun y hy => ?_) x hx
  · calc _ ≤ _ := hi
         _ ≤ (r/a)*(b/u x) := mul_le_mul_of_nonneg_left (hR x).2 hra
         _ = _ := by change _ = b/a*r/u x; ring
  have hyr : u y = r := frontier_le_subset_eq u.contMDiff.continuous continuous_const hy
  have hs := (hR y).1
  change a/u y ≤ _ at hs
  rw [hyr] at hs
  calc metricTensorNorm g H y ≤ 1 := hbd y hyr
       _ = (r/a)*(a/r) := by field_simp
       _ ≤ _ := mul_le_mul_of_nonneg_left hs hra

/-- A non-Ricci solution of rate `ε ≤ 1` produces an actual sequence in the same
decaying kernel. Its outer error is exactly one. Its inner error against every Ricci
multiple has the lower bound needed for comparison with a cylinder limit. -/
theorem steady_nonricci_normalized_tensor_sequence (h : SteadyNoncollapsed3 g f κ) (p : M)
    (hu : ∀ x, 1 ≤ shiftedPotential f p x) :
    ∃ B > 0, ∀ {ε : ℝ}, ε ≤ 1 → ∀ (A : T2),
      A ∈ decayingSymmetricTensorKernel g f (shiftedPotential f p) ε →
      (¬ ∃ a : ℝ, A = a • metricRicci g) → ∀ {τ : ℝ}, 0 < τ → τ < 1 →
      ∃ (r a : ℕ → ℝ) (q : ℕ → M), Tendsto r atTop atTop ∧
        ∀ n, 1 ≤ τ*r n ∧ shiftedPotential f p (q n) = τ*r n ∧
          let d := levelRicciDeviation g (shiftedPotential f p) A (r n)
          let H := d⁻¹ • (A - a n • metricRicci g)
          0 < d ∧ H ∈ decayingSymmetricTensorKernel g f (shiftedPotential f p) ε ∧
          (∀ x, shiftedPotential f p x = r n → metricTensorNorm g H x ≤ 1) ∧
          levelRicciDeviation g (shiftedPotential f p) H (r n) = 1 ∧
          (∀ x, shiftedPotential f p x ≤ r n →
            metricTensorNorm g H x ≤ B*r n/shiftedPotential f p x) ∧
          (2 * τ^ε)⁻¹ ≤ levelRicciDeviation g (shiftedPotential f p) H (τ*r n) := by
  classical
  let u := shiftedPotential f p
  obtain ⟨B, hB, hcmp⟩ := steady_kernel_sublevel_norm_bound h p hu
  refine ⟨B, hB, fun {ε} hε A hA hn {τ} hτ hτ1 => ?_⟩
  let K := decayingSymmetricTensorKernel g f u ε
  let D := levelRicciDeviation g u A
  obtain ⟨hT, hs, C, hC, hpow⟩ := (mem_decayingSymmetricTensorKernel_iff g f u ε A).mp hA
  have hnot : ¬ CofinalRicciApproximation g u A := fun hco =>
    hn (steady_ricci_multiple_of_cofinal_level_approximation h p A hT hs hco).exists
  obtain ⟨k, hk, r₀, h₀, hlow⟩ := steady_levelRicciDeviation_lower_of_not_cofinal h p hu A hnot
  have hpos (r : ℝ) (hr : r₀ ≤ r) : 0 < D r :=
    pos_of_mul_pos_right (hk.trans_le (hlow r hr)) (zero_le_one.trans (h₀.trans hr))
  have hupper (r : ℝ) (hr : r₀ ≤ r) : D r ≤ C * r^(-ε) := by
    have hrp := zero_lt_one.trans_le (h₀.trans hr)
    apply levelRicciDeviation_le u A (a := 0) (mul_nonneg hC (Real.rpow_nonneg hrp.le _))
    intro x hx
    rw [zero_smul, sub_zero, ← hx]
    exact hpow x
  have hchoose (n : ℕ) := exists_ricci_deviation_scales hτ hτ1 hpos hupper (max r₀ (n:ℝ))
  choose r hr hinner hd hstep using hchoose
  have hr1 (n : ℕ) : 1 ≤ r n := (h₀.trans (le_max_left _ _)).trans (hr n)
  choose a ha using (fun n => steady_levelRicciDeviation_attained h p A (hr1 n))
  choose q hq using (fun n => VectorTransport.steady_exists_level h p (h₀.trans (hinner n)))
  refine ⟨r, a, q, tendsto_atTop_mono (fun n => (le_max_right _ _).trans (hr n))
    tendsto_natCast_atTop_atTop, fun n => ?_⟩
  let d := D (r n)
  let H := d⁻¹ • (A - a n • metricRicci g)
  have hRic : metricRicci g ∈ K := steady_ricci_mem_decaying_kernel h p hu hε
  have hH : H ∈ K := K.smul_mem _ (K.sub_mem hA (K.smul_mem _ hRic))
  obtain ⟨hTH, hSymH, _⟩ := (mem_decayingSymmetricTensorKernel_iff g f u ε H).mp hH
  have hbd (x : M) (hx : u x = r n) : metricTensorNorm g H x ≤ 1 := by
    change metricTensorNorm g (d⁻¹ • _) x ≤ 1
    rw [metricTensorNorm_smul, abs_of_pos (inv_pos.mpr (hd n)), ← div_eq_inv_mul]
    exact (div_le_one (hd n)).mpr (ha n x hx)
  refine ⟨h₀.trans (hinner n), hq n, hd n, hH, hbd, ?_,
    hcmp (r n) (hr1 n) H hTH hSymH hbd, ?_⟩
  · rw [steady_levelRicciDeviation_normalize h p A _ (hd n) (hr1 n)]
    exact div_self (hd n).ne'
  · rw [steady_levelRicciDeviation_normalize h p A _ (hd n) (h₀.trans (hinner n))]
    have hτε : 0 < 2 * τ^ε := mul_pos (by norm_num) (Real.rpow_pos_of_pos hτ _)
    rw [← one_div, div_le_div_iff₀ hτε (hd n), one_mul]
    simpa only [mul_comm (2 * τ^ε)] using hstep n

end BryantVerification.Killing
