import BryantSymmetry.ProductSpaceDerivatives

noncomputable section
open MeasureTheory Set Filter Real
open scoped Topology ContDiff
namespace BryantVerification.ParabolicLp
set_option maxHeartbeats 1600000
set_option backward.isDefEq.respectTransparency false
variable {V : Type*} [NormedAddCommGroup V] [InnerProductSpace ℝ V]

def parabolicCylinder (r : ℝ) : Set (WithLp 2 (ℝ × V)) := {z | |z.fst| < r ^ 2 ∧ ‖z.snd‖ < r}

def closedParabolicCylinder (r : ℝ) : Set (WithLp 2 (ℝ × V)) :=
  (WithLp.homeomorphProd 2 ℝ V) ⁻¹' (Icc (-r ^ 2) (r ^ 2) ×ˢ Metric.closedBall 0 r)

theorem parabolicCylinder_open (r : ℝ) : IsOpen (parabolicCylinder (V := V) r) :=
  (isOpen_lt (heatFstMap (V := V)).continuous.abs continuous_const).inter
    (isOpen_lt (heatSndMap (V := V)).continuous.norm continuous_const)

omit [InnerProductSpace ℝ V] in
theorem closedParabolicCylinder_subset {r s : ℝ} (hr : 0 ≤ r) (hrs : r < s) :
    closedParabolicCylinder (V := V) r ⊆ parabolicCylinder s := by
  intro z hz
  obtain ⟨ht,hx⟩ := hz
  have ht' : |z.fst| ≤ r ^ 2 := abs_le.mpr ht
  change z.snd ∈ Metric.closedBall (0:V) r at hx
  have hx' : ‖z.snd‖ ≤ r := by simpa only [Metric.mem_closedBall, dist_zero_right] using hx
  exact ⟨ht'.trans_lt (by nlinarith), hx'.trans_lt hrs⟩

omit [InnerProductSpace ℝ V] in
theorem parabolicCylinder_mono {r s : ℝ} (hr : 0 ≤ r) (hrs : r ≤ s) :
    parabolicCylinder (V := V) r ⊆ parabolicCylinder s := by
  intro z hz
  exact ⟨hz.1.trans_le (by nlinarith), hz.2.trans_le hrs⟩

def parabolicCutoffFun (r s : ℝ) (z : WithLp 2 (ℝ × V)) : ℝ :=
  temporalCutoff r ((r + s) / 2) z.fst * spatialCutoff r ((r + s) / 2) z.snd

theorem parabolicCutoffFun_smooth (r s : ℝ) : ContDiff ℝ ∞ (parabolicCutoffFun (V := V) r s) :=
  ((temporalCutoff_smooth r ((r + s) / 2)).comp (heatFstMap (V := V)).contDiff).mul
    ((spatialCutoff_smooth r ((r + s) / 2)).comp (heatSndMap (V := V)).contDiff)

omit [InnerProductSpace ℝ V] in
theorem parabolicCutoffFun_bounds (r s : ℝ) (z : WithLp 2 (ℝ × V)) :
    0 ≤ parabolicCutoffFun r s z ∧ parabolicCutoffFun r s z ≤ 1 := by
  have ht := temporalCutoff_bounds r ((r + s) / 2) z.fst
  have hx := spatialCutoff_bounds r ((r + s) / 2) z.snd
  exact ⟨mul_nonneg ht.1 hx.1, (mul_le_mul ht.2 hx.2 hx.1 (by norm_num)).trans_eq (one_mul 1)⟩

omit [InnerProductSpace ℝ V] in
theorem parabolicCutoffFun_one {r s : ℝ} (hr : 0 ≤ r) (hrs : r < s)
    {z : WithLp 2 (ℝ × V)} (hz : z ∈ parabolicCylinder r) : parabolicCutoffFun r s z = 1 := by
  have hm : r < (r + s) / 2 := by linarith
  rw [parabolicCutoffFun, temporalCutoff_one hr hm hz.1.le, spatialCutoff_one hr hm hz.2.le, one_mul]

omit [InnerProductSpace ℝ V] in
theorem parabolicCutoffFun_tsupport {r s : ℝ} (hr : 0 ≤ r) (hrs : r < s) :
    tsupport (parabolicCutoffFun (V := V) r s) ⊆ closedParabolicCylinder ((r + s) / 2) := by
  have hm : r < (r + s) / 2 := by linarith
  have hK : IsClosed (closedParabolicCylinder (V := V) ((r + s) / 2)) :=
    (isClosed_Icc.prod Metric.isClosed_closedBall).preimage (WithLp.homeomorphProd 2 ℝ V).continuous
  apply closure_minimal _ hK
  intro z hz
  have ht : temporalCutoff r ((r + s) / 2) z.fst ≠ 0 := left_ne_zero_of_mul (Function.mem_support.mp hz)
  have hx : spatialCutoff r ((r + s) / 2) z.snd ≠ 0 := right_ne_zero_of_mul (Function.mem_support.mp hz)
  exact ⟨temporalCutoff_tsupport hr hm (subset_tsupport _ (Function.mem_support.2 ht)),
    spatialCutoff_tsupport hr hm (subset_tsupport _ (Function.mem_support.2 hx))⟩

variable [FiniteDimensional ℝ V]

theorem closedParabolicCylinder_compact (r : ℝ) : IsCompact (closedParabolicCylinder (V := V) r) :=
  (WithLp.homeomorphProd 2 ℝ V).isCompact_preimage.mpr (isCompact_Icc.prod (isCompact_closedBall (0:V) r))

theorem parabolicCutoffFun_compact {r s : ℝ} (hr : 0 ≤ r) (hrs : r < s) :
    HasCompactSupport (parabolicCutoffFun (V := V) r s) :=
  (closedParabolicCylinder_compact ((r + s) / 2)).of_isClosed_subset (isClosed_tsupport _)
    (parabolicCutoffFun_tsupport hr hrs)

def parabolicCutoff (r s : ℝ) (hr : 0 ≤ r) (hrs : r < s) : SchwartzMap (WithLp 2 (ℝ × V)) ℝ :=
  (parabolicCutoffFun_compact hr hrs).toSchwartzMap (parabolicCutoffFun_smooth r s)

@[simp] theorem parabolicCutoff_apply (r s : ℝ) (hr : 0 ≤ r) (hrs : r < s) (z : WithLp 2 (ℝ × V)) :
    parabolicCutoff r s hr hrs z = parabolicCutoffFun r s z := rfl

theorem parabolicCutoff_support {r s : ℝ} (hr : 0 ≤ r) (hrs : r < s) :
    tsupport (parabolicCutoff (V := V) r s hr hrs) ⊆ parabolicCylinder s :=
  (parabolicCutoffFun_tsupport hr hrs).trans
    (closedParabolicCylinder_subset (by linarith : 0 ≤ (r+s)/2) (by linarith : (r+s)/2 < s))

end BryantVerification.ParabolicLp
