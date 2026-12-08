import BryantSymmetry.CGHWeakHeatLimit

/-! Weak axial derivative zero implies constancy along the axis.

On space-time `ℝ × ℝ³`, a function continuous on an open set whose weak derivative along the
third spatial coordinate vanishes there (tested against `C¹` functions with compact support in
the set) is constant along every segment in that direction contained in the set. The test
functions are products of one-dimensional bumps in the transverse coordinates with a primitive
of the difference of two bumps along the axis; shrinking the bumps recovers the two endpoint
values by continuity. -/
noncomputable section
set_option autoImplicit false
open Set Filter MeasureTheory Metric
open scoped Topology ContDiff
namespace BryantVerification.ParabolicLp
open BryantVerification.UpstreamAdapter BryantVerification.VectorTransport
set_option maxHeartbeats 1600000

/-- The axial direction of space-time: the third spatial coordinate. -/
def axialDir : ℝ × Model 3 := (0, localModelBasis 2)

section Bump

/-- A one-dimensional normalized bump supported in `(-ε, ε)`. -/
def bump1 {ε : ℝ} (hε : 0 < ε) : ℝ → ℝ :=
  (⟨ε/2, ε, half_pos hε, half_lt_self hε⟩ : ContDiffBump (0:ℝ)).normed volume

theorem bump1_nonneg {ε : ℝ} (hε : 0 < ε) (x : ℝ) : 0 ≤ bump1 hε x :=
  ContDiffBump.nonneg_normed _ x

theorem bump1_contDiff {ε : ℝ} (hε : 0 < ε) : ContDiff ℝ 1 (bump1 hε) :=
  ContDiffBump.contDiff_normed _

theorem bump1_integral {ε : ℝ} (hε : 0 < ε) : ∫ x, bump1 hε x = 1 :=
  ContDiffBump.integral_normed _

theorem bump1_eq_zero {ε : ℝ} (hε : 0 < ε) {x : ℝ} (hx : ε ≤ |x|) : bump1 hε x = 0 := by
  have h := ContDiffBump.support_normed_eq
    (⟨ε/2, ε, half_pos hε, half_lt_self hε⟩ : ContDiffBump (0:ℝ)) (μ := volume)
  by_contra hne
  have hmem : x ∈ Function.support (bump1 hε) := hne
  unfold bump1 at hmem
  rw [h] at hmem
  simp only [Metric.mem_ball, Real.dist_eq, sub_zero] at hmem
  linarith

theorem bump1_ne_zero {ε : ℝ} (hε : 0 < ε) {x : ℝ} (hx : bump1 hε x ≠ 0) : |x| < ε :=
  lt_of_not_ge fun h => hx (bump1_eq_zero hε h)

/-- The product bump in space-time centred at `q`. -/
def bump4 {ε : ℝ} (hε : 0 < ε) (q : ℝ × Model 3) (x : ℝ × Model 3) : ℝ :=
  bump1 hε (x.1 - q.1) * ∏ i : Fin 3, bump1 hε (x.2 i - q.2 i)

theorem bump4_nonneg {ε : ℝ} (hε : 0 < ε) (q x : ℝ × Model 3) : 0 ≤ bump4 hε q x :=
  mul_nonneg (bump1_nonneg hε _) (Finset.prod_nonneg fun _ _ => bump1_nonneg hε _)

theorem bump4_contDiff {ε : ℝ} (hε : 0 < ε) (q : ℝ × Model 3) : ContDiff ℝ 1 (bump4 hε q) := by
  have hb := bump1_contDiff hε
  unfold bump4
  refine (hb.comp (contDiff_fst.sub contDiff_const)).mul ?_
  exact contDiff_prod fun i _ => hb.comp (((contDiff_apply ℝ ℝ i).comp contDiff_snd).sub contDiff_const)

theorem bump4_integral {ε : ℝ} (hε : 0 < ε) (q : ℝ × Model 3) : ∫ x, bump4 hε q x = 1 := by
  have h := integral_prod_mul (μ := (volume : Measure ℝ)) (ν := (volume : Measure (Model 3)))
    (fun t => bump1 hε (t - q.1)) (fun y => ∏ i : Fin 3, bump1 hε (y i - q.2 i))
  have h2 : ∫ y : Model 3, ∏ i : Fin 3, bump1 hε (y i - q.2 i) = 1 := by
    rw [integral_fin_nat_prod_volume_eq_prod (fun i (x : ℝ) => bump1 hε (x - q.2 i))]
    simp only [integral_sub_right_eq_self, bump1_integral, Finset.prod_const_one]
  have h1 : ∫ t : ℝ, bump1 hε (t - q.1) = 1 := by rw [integral_sub_right_eq_self, bump1_integral]
  rw [h1, h2, one_mul] at h
  exact h

theorem bump4_dist {ε : ℝ} (hε : 0 < ε) (q x : ℝ × Model 3) (hx : bump4 hε q x ≠ 0) :
    dist x q < ε := by
  unfold bump4 at hx
  have h1 : bump1 hε (x.1 - q.1) ≠ 0 := left_ne_zero_of_mul hx
  have h2 : ∀ i, bump1 hε (x.2 i - q.2 i) ≠ 0 := fun i =>
    (Finset.prod_ne_zero_iff.mp (right_ne_zero_of_mul hx)) i (Finset.mem_univ i)
  rw [Prod.dist_eq, max_lt_iff]
  refine ⟨?_, ?_⟩
  · rw [Real.dist_eq]
    exact bump1_ne_zero hε h1
  · rw [dist_pi_lt_iff hε]
    intro i
    rw [Real.dist_eq]
    exact bump1_ne_zero hε (h2 i)

theorem bump4_tsupport {ε : ℝ} (hε : 0 < ε) (q : ℝ × Model 3) :
    tsupport (bump4 hε q) ⊆ closedBall q ε :=
  closure_minimal (fun x hx => (mem_closedBall.mpr (bump4_dist hε q x hx).le)) isClosed_closedBall

theorem bump4_hasCompactSupport {ε : ℝ} (hε : 0 < ε) (q : ℝ × Model 3) :
    HasCompactSupport (bump4 hε q) :=
  HasCompactSupport.intro (isCompact_closedBall q ε) fun x hx => by
    by_contra hne
    exact hx (mem_closedBall.mpr (bump4_dist hε q x hne).le)

end Bump

/-- A function continuous on an open set, times a continuous function supported inside it, is
continuous. -/
theorem continuous_mul_of_tsupport {U : Set (ℝ × Model 3)} (hU : IsOpen U)
    {w : ℝ × Model 3 → ℝ} (hw : ContinuousOn w U) {β : ℝ × Model 3 → ℝ} (hβ : Continuous β)
    (hβU : tsupport β ⊆ U) : Continuous (fun x => w x * β x) := by
  refine continuous_iff_continuousAt.2 fun x => ?_
  by_cases hx : x ∈ tsupport β
  · exact ((hw x (hβU hx)).continuousAt (hU.mem_nhds (hβU hx))).mul hβ.continuousAt
  · have h0 : β =ᶠ[𝓝 x] 0 := notMem_tsupport_iff_eventuallyEq.mp hx
    have h1 : (fun _ => (0:ℝ)) =ᶠ[𝓝 x] fun x => w x * β x :=
      h0.mono fun y hy => by simp [hy]
    exact continuousAt_const.congr h1

/-- Averages against shrinking bumps converge to the value at the centre. -/
theorem bump4_approx {U : Set (ℝ × Model 3)} (hU : IsOpen U) {w : ℝ × Model 3 → ℝ}
    (hw : ContinuousOn w U) {q : ℝ × Model 3} (hq : q ∈ U) {ε' : ℝ} (hε' : 0 < ε') :
    ∃ δ, 0 < δ ∧ ∀ (ε : ℝ) (hε : 0 < ε), ε < δ →
      Integrable (fun x => w x * bump4 hε q x) ∧ |(∫ x, w x * bump4 hε q x) - w q| ≤ ε' := by
  obtain ⟨δ₁, hδ₁, hball⟩ := Metric.isOpen_iff.mp hU q hq
  have hc : ContinuousAt w q := (hw q hq).continuousAt (hU.mem_nhds hq)
  obtain ⟨δ₂, hδ₂, hcont⟩ := Metric.continuousAt_iff.mp hc ε' hε'
  refine ⟨min δ₁ δ₂, lt_min hδ₁ hδ₂, fun ε hε hεδ => ?_⟩
  have hβ : Continuous (bump4 hε q) := (bump4_contDiff hε q).continuous
  have hsub : tsupport (bump4 hε q) ⊆ U := fun x hx =>
    hball (lt_of_le_of_lt (mem_closedBall.mp (bump4_tsupport hε q hx))
      (lt_of_lt_of_le hεδ (min_le_left _ _)))
  have hint : Integrable (fun x => w x * bump4 hε q x) :=
    (continuous_mul_of_tsupport hU hw hβ hsub).integrable_of_hasCompactSupport
      ((bump4_hasCompactSupport hε q).mul_left)
  have hint2 : Integrable (bump4 hε q) :=
    hβ.integrable_of_hasCompactSupport (bump4_hasCompactSupport hε q)
  refine ⟨hint, ?_⟩
  have hsplit : (∫ x, w x * bump4 hε q x) - w q = ∫ x, (w x - w q) * bump4 hε q x := by
    have he : (fun x => (w x - w q) * bump4 hε q x) =
        fun x => w x * bump4 hε q x - w q * bump4 hε q x := by
      funext x
      ring
    rw [he, integral_sub hint (hint2.const_mul _), integral_const_mul, bump4_integral, mul_one]
  rw [hsplit]
  calc |∫ x, (w x - w q) * bump4 hε q x| ≤ ∫ x, ε' * bump4 hε q x := by
        rw [← Real.norm_eq_abs]
        refine norm_integral_le_of_norm_le (hint2.const_mul ε') (Eventually.of_forall fun x => ?_)
        rw [Real.norm_eq_abs, abs_mul, abs_of_nonneg (bump4_nonneg hε q x)]
        by_cases h0 : bump4 hε q x = 0
        · rw [h0]
          simp
        · have hd : dist x q < δ₂ :=
            lt_of_lt_of_le (bump4_dist hε q x h0) ((le_of_lt hεδ).trans (min_le_right _ _))
          have hw' := hcont hd
          rw [Real.dist_eq] at hw'
          exact mul_le_mul_of_nonneg_right hw'.le (bump4_nonneg hε q x)
    _ = ε' := by rw [integral_const_mul, bump4_integral, mul_one]

section Profile

/-- The axial profile: a primitive of the difference of two bumps at `a` and `b`. -/
def axialProfile {ε : ℝ} (hε : 0 < ε) (a b : ℝ) (r : ℝ) : ℝ :=
  ∫ u in (min a b - 1)..r, (bump1 hε (u - a) - bump1 hε (u - b))

theorem axialProfile_hasDerivAt {ε : ℝ} (hε : 0 < ε) (a b r : ℝ) :
    HasDerivAt (axialProfile hε a b) (bump1 hε (r - a) - bump1 hε (r - b)) r := by
  have hc : Continuous fun u => bump1 hε (u - a) - bump1 hε (u - b) :=
    ((bump1_contDiff hε).continuous.comp (continuous_id.sub continuous_const)).sub
      ((bump1_contDiff hε).continuous.comp (continuous_id.sub continuous_const))
  exact intervalIntegral.integral_hasDerivAt_right (hc.intervalIntegrable _ _)
    (hc.stronglyMeasurableAtFilter _ _) hc.continuousAt

theorem axialProfile_contDiff {ε : ℝ} (hε : 0 < ε) (a b : ℝ) :
    ContDiff ℝ 1 (axialProfile hε a b) := by
  have hc : Continuous fun u => bump1 hε (u - a) - bump1 hε (u - b) :=
    ((bump1_contDiff hε).continuous.comp (continuous_id.sub continuous_const)).sub
      ((bump1_contDiff hε).continuous.comp (continuous_id.sub continuous_const))
  rw [contDiff_one_iff_deriv]
  refine ⟨fun r => (axialProfile_hasDerivAt hε a b r).differentiableAt, ?_⟩
  have he : deriv (axialProfile hε a b) = fun u => bump1 hε (u - a) - bump1 hε (u - b) :=
    funext fun r => (axialProfile_hasDerivAt hε a b r).deriv
  rw [he]
  exact hc

theorem axialProfile_eq_zero_left {ε : ℝ} (hε : 0 < ε) (hε1 : ε < 1) (a b : ℝ) {r : ℝ}
    (hr : r ≤ min a b - ε) : axialProfile hε a b r = 0 := by
  unfold axialProfile
  have hz : EqOn (fun u => bump1 hε (u - a) - bump1 hε (u - b)) (fun _ => (0:ℝ))
      (uIcc (min a b - 1) r) := by
    intro u hu
    have hu' : u ≤ min a b - ε := by
      rcases le_total (min a b - 1) r with h | h
      · rw [uIcc_of_le h] at hu
        exact hu.2.trans hr
      · rw [uIcc_of_ge h] at hu
        linarith [hu.2]
    have ha : ε ≤ |u - a| := by
      rw [abs_sub_comm]
      exact le_abs.mpr (Or.inl (by linarith [min_le_left a b]))
    have hb : ε ≤ |u - b| := by
      rw [abs_sub_comm]
      exact le_abs.mpr (Or.inl (by linarith [min_le_right a b]))
    simp only [bump1_eq_zero hε ha, bump1_eq_zero hε hb, sub_self]
  rw [intervalIntegral.integral_congr hz, intervalIntegral.integral_zero]

/-- A bump integrates to one over any interval containing its support. -/
theorem integral_bump1_interval {ε : ℝ} (hε : 0 < ε) {c L r : ℝ} (hL : L ≤ c - ε)
    (hr : c + ε ≤ r) : ∫ u in L..r, bump1 hε (u - c) = 1 := by
  have hLr : L ≤ r := by linarith
  rw [intervalIntegral.integral_of_le hLr]
  have h0 : ∀ u ∉ Ioc L r, bump1 hε (u - c) = 0 := by
    intro u hu
    simp only [mem_Ioc, not_and_or, not_lt, not_le] at hu
    apply bump1_eq_zero hε
    rcases hu with h | h
    · rw [abs_sub_comm]
      exact le_abs.mpr (Or.inl (by linarith))
    · exact le_abs.mpr (Or.inl (by linarith))
  rw [setIntegral_eq_integral_of_forall_compl_eq_zero h0, integral_sub_right_eq_self,
    bump1_integral]

theorem axialProfile_eq_zero_right {ε : ℝ} (hε : 0 < ε) (hε1 : ε < 1) (a b : ℝ) {r : ℝ}
    (hr : max a b + ε ≤ r) : axialProfile hε a b r = 0 := by
  unfold axialProfile
  have hca : Continuous fun u => bump1 hε (u - a) :=
    (bump1_contDiff hε).continuous.comp (continuous_id.sub continuous_const)
  have hcb : Continuous fun u => bump1 hε (u - b) :=
    (bump1_contDiff hε).continuous.comp (continuous_id.sub continuous_const)
  rw [intervalIntegral.integral_sub (hca.intervalIntegrable _ _) (hcb.intervalIntegrable _ _)]
  rw [integral_bump1_interval hε (by linarith [min_le_left a b]) (by linarith [le_max_left a b]),
    integral_bump1_interval hε (by linarith [min_le_right a b]) (by linarith [le_max_right a b]),
    sub_self]

theorem axialProfile_ne_zero {ε : ℝ} (hε : 0 < ε) (hε1 : ε < 1) (a b : ℝ) {r : ℝ}
    (hr : axialProfile hε a b r ≠ 0) : min a b - ε < r ∧ r < max a b + ε := by
  constructor
  · by_contra h
    exact hr (axialProfile_eq_zero_left hε hε1 a b (not_lt.mp h))
  · by_contra h
    exact hr (axialProfile_eq_zero_right hε hε1 a b (not_lt.mp h))

end Profile

/-- The axial test function: transverse bumps times the axial profile. -/
def axialTest {ε : ℝ} (hε : 0 < ε) (p : ℝ × Model 3) (s : ℝ) (x : ℝ × Model 3) : ℝ :=
  bump1 hε (x.1 - p.1) * (bump1 hε (x.2 0 - p.2 0) * (bump1 hε (x.2 1 - p.2 1) *
    axialProfile hε (p.2 2) (p.2 2 + s) (x.2 2)))

theorem axialTest_contDiff {ε : ℝ} (hε : 0 < ε) (p : ℝ × Model 3) (s : ℝ) :
    ContDiff ℝ 1 (axialTest hε p s) := by
  have hb := bump1_contDiff hε
  have hη := axialProfile_contDiff hε (p.2 2) (p.2 2 + s)
  unfold axialTest
  refine (hb.comp (contDiff_fst.sub contDiff_const)).mul
    ((hb.comp (((contDiff_apply ℝ ℝ (0 : Fin 3)).comp contDiff_snd).sub contDiff_const)).mul
      ((hb.comp (((contDiff_apply ℝ ℝ (1 : Fin 3)).comp contDiff_snd).sub contDiff_const)).mul
        (hη.comp ((contDiff_apply ℝ ℝ (2 : Fin 3)).comp contDiff_snd))))

theorem axialTest_ne_zero {ε : ℝ} (hε : 0 < ε) (hε1 : ε < 1) (p : ℝ × Model 3) (s : ℝ)
    {x : ℝ × Model 3} (hx : axialTest hε p s x ≠ 0) :
    |x.1 - p.1| < ε ∧ |x.2 0 - p.2 0| < ε ∧ |x.2 1 - p.2 1| < ε ∧
      min (p.2 2) (p.2 2 + s) - ε < x.2 2 ∧ x.2 2 < max (p.2 2) (p.2 2 + s) + ε := by
  unfold axialTest at hx
  have h1 := left_ne_zero_of_mul hx
  have hx2 := right_ne_zero_of_mul hx
  have h2 := left_ne_zero_of_mul hx2
  have hx3 := right_ne_zero_of_mul hx2
  have h3 := left_ne_zero_of_mul hx3
  have h4 := right_ne_zero_of_mul hx3
  exact ⟨bump1_ne_zero hε h1, bump1_ne_zero hε h2, bump1_ne_zero hε h3,
    axialProfile_ne_zero hε hε1 _ _ h4⟩

/-- Points where the test function is nonzero are within `ε` of the axial segment. -/
theorem axialTest_near_segment {ε : ℝ} (hε : 0 < ε) (hε1 : ε < 1) (p : ℝ × Model 3) {s : ℝ}
    (hs : s ≠ 0) {x : ℝ × Model 3} (hx : axialTest hε p s x ≠ 0) :
    ∃ r ∈ Icc (0:ℝ) 1, dist x (p + (r*s) • axialDir) < ε := by
  obtain ⟨h1, h2, h3, h4, h5⟩ := axialTest_ne_zero hε hε1 p s hx
  set a := p.2 2
  set c := max (min a (a+s)) (min (max a (a+s)) (x.2 2)) with hc
  have hcmin : min a (a+s) ≤ c := le_max_left _ _
  have hcmax : c ≤ max a (a+s) := max_le min_le_max (min_le_left _ _)
  have hmM : min a (a+s) ≤ max a (a+s) := min_le_max
  have hcx : |x.2 2 - c| < ε := by
    rcases le_total (x.2 2) (min a (a+s)) with h | h
    · have hc' : c = min a (a+s) := by
        rw [hc, min_eq_right (h.trans hmM), max_eq_left h]
      rw [hc', abs_lt]
      constructor <;> linarith
    · rcases le_total (x.2 2) (max a (a+s)) with h' | h'
      · have hc' : c = x.2 2 := by rw [hc, min_eq_right h', max_eq_right h]
        rw [hc', sub_self, abs_zero]
        exact hε
      · have hc' : c = max a (a+s) := by rw [hc, min_eq_left h', max_eq_right hmM]
        rw [hc', abs_lt]
        constructor <;> linarith
  refine ⟨(c - a)/s, ?_, ?_⟩
  · rcases lt_or_gt_of_ne hs with hneg | hpos
    · have hmin : min a (a+s) = a+s := min_eq_right (by linarith)
      have hmax : max a (a+s) = a := max_eq_left (by linarith)
      rw [hmin] at hcmin
      rw [hmax] at hcmax
      constructor
      · exact div_nonneg_of_nonpos (by linarith) hneg.le
      · rw [div_le_one_of_neg hneg]
        linarith
    · have hmin : min a (a+s) = a := min_eq_left (by linarith)
      have hmax : max a (a+s) = a+s := max_eq_right (by linarith)
      rw [hmin] at hcmin
      rw [hmax] at hcmax
      constructor
      · exact div_nonneg (by linarith) hpos.le
      · rw [div_le_one hpos]
        linarith
  · have hrs : (c - a)/s * s = c - a := div_mul_cancel₀ _ hs
    rw [Prod.dist_eq, max_lt_iff]
    refine ⟨?_, ?_⟩
    · simp only [axialDir, Prod.fst_add, Prod.smul_fst, smul_zero, add_zero, Real.dist_eq]
      exact h1
    · rw [dist_pi_lt_iff hε]
      intro i
      have hyi : (p + ((c - a)/s * s) • axialDir).2 i = p.2 i + (c - a) * localModelBasis 2 i := by
        simp only [axialDir, Prod.snd_add, Prod.smul_snd, Pi.add_apply, Pi.smul_apply, smul_eq_mul,
          hrs]
      rw [hyi, Real.dist_eq]
      fin_cases i
      · show |x.2 0 - (p.2 0 + (c - a) * localModelBasis 2 0)| < ε
        rw [show localModelBasis 2 0 = (0:ℝ) from Pi.single_eq_of_ne (by decide) _, mul_zero,
          add_zero]
        exact h2
      · show |x.2 1 - (p.2 1 + (c - a) * localModelBasis 2 1)| < ε
        rw [show localModelBasis 2 1 = (0:ℝ) from Pi.single_eq_of_ne (by decide) _, mul_zero,
          add_zero]
        exact h3
      · show |x.2 2 - (a + (c - a) * localModelBasis 2 2)| < ε
        rw [show localModelBasis 2 2 = (1:ℝ) from Pi.single_eq_same _ _, mul_one,
          show a + (c - a) = c by ring]
        exact hcx

/-- The derivative of a function along a fixed direction, as the derivative along the line. -/
theorem fderiv_apply_eq_deriv_line {f : ℝ × Model 3 → ℝ} {x : ℝ × Model 3}
    (hf : DifferentiableAt ℝ f x) (d : ℝ × Model 3) :
    fderiv ℝ f x d = deriv (fun h : ℝ => f (x + h • d)) 0 := by
  have hl : HasDerivAt (fun h : ℝ => x + h • d) d 0 := by
    simpa using ((hasDerivAt_id (0:ℝ)).smul_const d).const_add x
  have hf0 : HasFDerivAt f (fderiv ℝ f x) (x + (0:ℝ) • d) := by
    rw [zero_smul, add_zero]
    exact hf.hasFDerivAt
  exact (hf0.comp_hasDerivAt (0:ℝ) hl).deriv.symm

theorem axialTest_fderiv {ε : ℝ} (hε : 0 < ε) (p : ℝ × Model 3) (s : ℝ) (x : ℝ × Model 3) :
    fderiv ℝ (axialTest hε p s) x axialDir =
      bump4 hε p x - bump4 hε (p + s • axialDir) x := by
  rw [fderiv_apply_eq_deriv_line ((axialTest_contDiff hε p s).differentiable (by norm_num) x)]
  have hline : (fun h : ℝ => axialTest hε p s (x + h • axialDir)) = fun h =>
      bump1 hε (x.1 - p.1) * (bump1 hε (x.2 0 - p.2 0) * (bump1 hε (x.2 1 - p.2 1) *
        axialProfile hε (p.2 2) (p.2 2 + s) (x.2 2 + h))) := by
    funext h
    simp [axialTest, axialDir, localModelBasis]
  rw [hline]
  have hd := ((axialProfile_hasDerivAt hε (p.2 2) (p.2 2 + s) (x.2 2 + 0)).comp_const_add
    (x.2 2) 0).const_mul (bump1 hε (x.2 1 - p.2 1)) |>.const_mul (bump1 hε (x.2 0 - p.2 0))
    |>.const_mul (bump1 hε (x.1 - p.1))
  rw [hd.deriv]
  simp only [add_zero, bump4, Fin.prod_univ_three, axialDir, localModelBasis, Prod.fst_add,
    Prod.snd_add, Prod.smul_fst, Prod.smul_snd, Pi.add_apply, Pi.smul_apply,
    smul_eq_mul, Pi.single_apply]
  simp
  ring

/-- **Weak axial derivative zero implies constancy along the axis.** -/
theorem eq_of_weak_axial_deriv_zero {U : Set (ℝ × Model 3)} (hU : IsOpen U)
    {w : ℝ × Model 3 → ℝ} (hw : ContinuousOn w U)
    (hweak : ∀ ψ : ℝ × Model 3 → ℝ, ContDiff ℝ 1 ψ → HasCompactSupport ψ → tsupport ψ ⊆ U →
      ∫ x, w x * fderiv ℝ ψ x axialDir = 0)
    {p : ℝ × Model 3} {s : ℝ} (hseg : ∀ r ∈ Icc (0:ℝ) 1, p + (r*s) • axialDir ∈ U) :
    w (p + s • axialDir) = w p := by
  rcases eq_or_ne s 0 with hs | hs
  · rw [hs, zero_smul, add_zero]
  set S := (fun r : ℝ => p + (r*s) • axialDir) '' Icc 0 1 with hS
  have hSc : IsCompact S := isCompact_Icc.image (by fun_prop)
  have hSU : S ⊆ U := by
    rintro _ ⟨r, hr, rfl⟩
    exact hseg r hr
  obtain ⟨δ, hδ, hthick⟩ := hSc.exists_thickening_subset_open hU hSU
  have hp : p ∈ U := by simpa using hseg 0 ⟨le_rfl, zero_le_one⟩
  have hq : p + s • axialDir ∈ U := by simpa using hseg 1 ⟨zero_le_one, le_rfl⟩
  refine eq_of_forall_dist_le fun ε' hε' => ?_
  rw [Real.dist_eq]
  obtain ⟨δ₀, hδ₀, H₀⟩ := bump4_approx hU hw hp (half_pos hε')
  obtain ⟨δ₁, hδ₁, H₁⟩ := bump4_approx hU hw hq (half_pos hε')
  set ε := min (min (δ/2) (δ₀/2)) (min (δ₁/2) (1/2)) with hεdef
  have hε : 0 < ε := lt_min (lt_min (half_pos hδ) (half_pos hδ₀)) (lt_min (half_pos hδ₁) (by norm_num))
  have hεδ : ε < δ := lt_of_le_of_lt ((min_le_left _ _).trans (min_le_left _ _)) (half_lt_self hδ)
  have hεδ₀ : ε < δ₀ := lt_of_le_of_lt ((min_le_left _ _).trans (min_le_right _ _)) (half_lt_self hδ₀)
  have hεδ₁ : ε < δ₁ := lt_of_le_of_lt ((min_le_right _ _).trans (min_le_left _ _)) (half_lt_self hδ₁)
  have hε1 : ε < 1 := lt_of_le_of_lt ((min_le_right _ _).trans (min_le_right _ _)) (by norm_num)
  -- the test function is admissible
  have hsupp : ∀ x, axialTest hε p s x ≠ 0 → x ∈ thickening ε S := by
    intro x hx
    obtain ⟨r, hr, hd⟩ := axialTest_near_segment hε hε1 p hs hx
    exact mem_thickening_iff.mpr ⟨_, ⟨r, hr, rfl⟩, hd⟩
  have htsupp : tsupport (axialTest hε p s) ⊆ cthickening ε S :=
    closure_minimal (fun x hx => thickening_subset_cthickening ε S (hsupp x hx))
      isClosed_cthickening
  have hcomp : HasCompactSupport (axialTest hε p s) :=
    (hSc.cthickening).of_isClosed_subset (isClosed_tsupport _) htsupp
  have htU : tsupport (axialTest hε p s) ⊆ U :=
    htsupp.trans ((cthickening_subset_thickening' hδ hεδ S).trans hthick)
  have h0 := hweak (axialTest hε p s) (axialTest_contDiff hε p s) hcomp htU
  obtain ⟨hi₀, hb₀⟩ := H₀ ε hε hεδ₀
  obtain ⟨hi₁, hb₁⟩ := H₁ ε hε hεδ₁
  have hsplit : ∫ x, w x * fderiv ℝ (axialTest hε p s) x axialDir =
      (∫ x, w x * bump4 hε p x) - ∫ x, w x * bump4 hε (p + s • axialDir) x := by
    rw [← integral_sub hi₀ hi₁]
    congr 1
    funext x
    rw [axialTest_fderiv]
    ring
  rw [hsplit] at h0
  have heq : (∫ x, w x * bump4 hε p x) = ∫ x, w x * bump4 hε (p + s • axialDir) x := by linarith
  rw [heq] at hb₀
  calc |w (p + s • axialDir) - w p|
      ≤ |w (p + s • axialDir) - ∫ x, w x * bump4 hε (p + s • axialDir) x| +
        |(∫ x, w x * bump4 hε (p + s • axialDir) x) - w p| := abs_sub_le _ _ _
    _ ≤ ε'/2 + ε'/2 := by
        rw [abs_sub_comm (w (p + s • axialDir))]
        exact add_le_add hb₁ hb₀
    _ = ε' := by ring

end BryantVerification.ParabolicLp
