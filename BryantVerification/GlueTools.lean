import Mathlib

/-!
# Gluing tools for piecewise `C²` functions

The coefficient package of the Cartesian chart requires functions on all of
`ℝ` that are twice differentiable, while the reconstruction produces them
piecewise: an analytic germ near the tip, an explicit formula away from it,
and a free extension on the negative axis.  This module collects the small
general facts used to glue such pieces:

* a threshold function `fun x => if x ≤ a then f x else g x` has the
  derivative of the relevant piece away from the threshold, and at the
  threshold whenever the two pieces agree in value and derivative;
* the same for continuity;
* an **exponential glue** `w₀·exp(a₁(s−c) + a₂(s−c)²/2)`: positive, smooth,
  with prescribed value, first and second derivative at `c`.  It extends a
  positive `C²` function to the left of `c` without leaving `C²` and without
  ever vanishing — a quadratic Taylor polynomial could not promise the
  latter.
-/

namespace BryantVerification

open Set Filter

/-! ## `if` without deprecation warnings -/

lemma ite_of_pos {α : Type*} {c : Prop} [Decidable c] {a b : α} (h : c) :
    (if c then a else b) = a := by simp [h]

lemma ite_of_neg {α : Type*} {c : Prop} [Decidable c] {a b : α} (h : ¬c) :
    (if c then a else b) = b := by simp [h]

/-! ## Threshold functions -/

lemma ite_le_eventuallyEq_left {f g : ℝ → ℝ} {a s : ℝ} (hs : s < a) :
    (fun x => if x ≤ a then f x else g x) =ᶠ[nhds s] f := by
  filter_upwards [Iio_mem_nhds hs] with x hx
  exact ite_of_pos (le_of_lt (mem_Iio.mp hx))

lemma ite_le_eventuallyEq_right {f g : ℝ → ℝ} {a s : ℝ} (hs : a < s) :
    (fun x => if x ≤ a then f x else g x) =ᶠ[nhds s] g := by
  filter_upwards [Ioi_mem_nhds hs] with x hx
  exact ite_of_neg (not_le.mpr (mem_Ioi.mp hx))

lemma hasDerivAt_ite_le_of_lt {f g : ℝ → ℝ} {a s d : ℝ} (hs : s < a)
    (hf : HasDerivAt f d s) :
    HasDerivAt (fun x => if x ≤ a then f x else g x) d s :=
  hf.congr_of_eventuallyEq (ite_le_eventuallyEq_left hs)

lemma hasDerivAt_ite_le_of_gt {f g : ℝ → ℝ} {a s d : ℝ} (hs : a < s)
    (hg : HasDerivAt g d s) :
    HasDerivAt (fun x => if x ≤ a then f x else g x) d s :=
  hg.congr_of_eventuallyEq (ite_le_eventuallyEq_right hs)

/-- At the threshold: matching values and matching derivatives glue. -/
lemma hasDerivAt_ite_le_junction {f g : ℝ → ℝ} {a d : ℝ}
    (hf : HasDerivAt f d a) (hg : HasDerivAt g d a) (heq : f a = g a) :
    HasDerivAt (fun x => if x ≤ a then f x else g x) d a := by
  have h1 : HasDerivWithinAt (fun x => if x ≤ a then f x else g x) d (Iic a) a := by
    refine hf.hasDerivWithinAt.congr (fun x hx => ?_) ?_
    · simp [mem_Iic.mp hx]
    · simp
  have h2 : HasDerivWithinAt (fun x => if x ≤ a then f x else g x) d (Ici a) a := by
    refine hg.hasDerivWithinAt.congr (fun x hx => ?_) ?_
    · rcases eq_or_lt_of_le (mem_Ici.mp hx) with h | h
      · subst h
        simp [heq]
      · simp [not_le.mpr h]
    · simp [heq]
  have h3 := h1.union h2
  rw [Iic_union_Ici] at h3
  exact hasDerivWithinAt_univ.mp h3

lemma continuousAt_ite_le_of_lt {f g : ℝ → ℝ} {a s : ℝ} (hs : s < a)
    (hf : ContinuousAt f s) :
    ContinuousAt (fun x => if x ≤ a then f x else g x) s :=
  hf.congr_of_eventuallyEq (ite_le_eventuallyEq_left hs)

lemma continuousAt_ite_le_of_gt {f g : ℝ → ℝ} {a s : ℝ} (hs : a < s)
    (hg : ContinuousAt g s) :
    ContinuousAt (fun x => if x ≤ a then f x else g x) s :=
  hg.congr_of_eventuallyEq (ite_le_eventuallyEq_right hs)

lemma continuousAt_ite_le_junction {f g : ℝ → ℝ} {a : ℝ}
    (hf : ContinuousAt f a) (hg : ContinuousAt g a) (heq : f a = g a) :
    ContinuousAt (fun x => if x ≤ a then f x else g x) a := by
  rw [continuousAt_iff_continuous_left_right]
  constructor
  · refine hf.continuousWithinAt.congr (fun x hx => ?_) ?_
    · simp [mem_Iic.mp hx]
    · simp
  · refine hg.continuousWithinAt.congr (fun x hx => ?_) ?_
    · rcases eq_or_lt_of_le (mem_Ici.mp hx) with h | h
      · subst h
        simp [heq]
      · simp [not_le.mpr h]
    · simp [heq]

/-! ## The exponential glue -/

/-- The exponent: a quadratic with prescribed first and second derivative at `c`. -/
noncomputable def glueLin (a₁ a₂ c s : ℝ) : ℝ := a₁ * (s - c) + a₂ / 2 * (s - c) ^ 2

/-- Its derivative. -/
noncomputable def glueLin1 (a₁ a₂ c s : ℝ) : ℝ := a₁ + a₂ * (s - c)

/-- The exponential glue `w₀·exp(L(s))`. -/
noncomputable def expGlue (w₀ a₁ a₂ c s : ℝ) : ℝ := w₀ * Real.exp (glueLin a₁ a₂ c s)

/-- Its derivative. -/
noncomputable def expGlue1 (w₀ a₁ a₂ c s : ℝ) : ℝ :=
  expGlue w₀ a₁ a₂ c s * glueLin1 a₁ a₂ c s

/-- Its second derivative. -/
noncomputable def expGlue2 (w₀ a₁ a₂ c s : ℝ) : ℝ :=
  expGlue1 w₀ a₁ a₂ c s * glueLin1 a₁ a₂ c s + expGlue w₀ a₁ a₂ c s * a₂

lemma glueLin_hasDerivAt (a₁ a₂ c s : ℝ) :
    HasDerivAt (glueLin a₁ a₂ c) (glueLin1 a₁ a₂ c s) s := by
  have h1 : HasDerivAt (fun s : ℝ => a₁ * (s - c)) a₁ s :=
    (((hasDerivAt_id' (x := s)).sub_const c).const_mul a₁).congr_deriv (mul_one a₁)
  have h2 : HasDerivAt (fun s : ℝ => a₂ / 2 * (s - c) ^ 2) (a₂ * (s - c)) s := by
    refine ((((hasDerivAt_id' (x := s)).sub_const c).pow 2).const_mul (a₂ / 2)).congr_deriv ?_
    have e1 : ((2:ℕ):ℝ) * (s - c) ^ (2 - 1) * 1 = 2 * (s - c) := by norm_num
    rw [e1]
    ring
  unfold glueLin glueLin1
  exact h1.add h2

lemma glueLin1_hasDerivAt (a₁ a₂ c s : ℝ) :
    HasDerivAt (glueLin1 a₁ a₂ c) a₂ s := by
  have h : HasDerivAt (fun y : ℝ => a₂ * (y - c)) a₂ s :=
    (((hasDerivAt_id' (x := s)).sub_const c).const_mul a₂).congr_deriv (mul_one a₂)
  unfold glueLin1
  exact h.const_add a₁

lemma expGlue_hasDerivAt (w₀ a₁ a₂ c s : ℝ) :
    HasDerivAt (expGlue w₀ a₁ a₂ c) (expGlue1 w₀ a₁ a₂ c s) s := by
  have h := ((glueLin_hasDerivAt a₁ a₂ c s).exp).const_mul w₀
  unfold expGlue1 expGlue
  refine h.congr_deriv ?_
  ring

lemma expGlue1_hasDerivAt (w₀ a₁ a₂ c s : ℝ) :
    HasDerivAt (expGlue1 w₀ a₁ a₂ c) (expGlue2 w₀ a₁ a₂ c s) s := by
  have h := (expGlue_hasDerivAt w₀ a₁ a₂ c s).mul (glueLin1_hasDerivAt a₁ a₂ c s)
  unfold expGlue2
  exact h

lemma expGlue_continuous (w₀ a₁ a₂ c : ℝ) : Continuous (expGlue w₀ a₁ a₂ c) := by
  unfold expGlue glueLin
  fun_prop

lemma expGlue1_continuous (w₀ a₁ a₂ c : ℝ) : Continuous (expGlue1 w₀ a₁ a₂ c) := by
  unfold expGlue1 expGlue glueLin glueLin1
  fun_prop

lemma expGlue2_continuous (w₀ a₁ a₂ c : ℝ) : Continuous (expGlue2 w₀ a₁ a₂ c) := by
  unfold expGlue2 expGlue1 expGlue glueLin glueLin1
  fun_prop

lemma expGlue_pos {w₀ : ℝ} (hw : 0 < w₀) (a₁ a₂ c s : ℝ) : 0 < expGlue w₀ a₁ a₂ c s := by
  unfold expGlue
  exact mul_pos hw (Real.exp_pos _)

@[simp] lemma glueLin_apply_self (a₁ a₂ c : ℝ) : glueLin a₁ a₂ c c = 0 := by
  simp [glueLin]

@[simp] lemma glueLin1_apply_self (a₁ a₂ c : ℝ) : glueLin1 a₁ a₂ c c = a₁ := by
  simp [glueLin1]

lemma expGlue_apply_self (w₀ a₁ a₂ c : ℝ) : expGlue w₀ a₁ a₂ c c = w₀ := by
  simp [expGlue]

lemma expGlue1_apply_self (w₀ a₁ a₂ c : ℝ) : expGlue1 w₀ a₁ a₂ c c = w₀ * a₁ := by
  simp [expGlue1, expGlue]

lemma expGlue2_apply_self (w₀ a₁ a₂ c : ℝ) :
    expGlue2 w₀ a₁ a₂ c c = w₀ * (a₁ ^ 2 + a₂) := by
  simp [expGlue2, expGlue1, expGlue]
  ring

/-- **The matching coefficients.**  With `a₁ = w₁/w₀` and
`a₂ = (w₂w₀ − w₁²)/w₀²` the glue has value `w₀`, derivative `w₁` and second
derivative `w₂` at `c`. -/
lemma expGlue_match {w₀ w₁ w₂ : ℝ} (hw : w₀ ≠ 0) (c : ℝ) :
    expGlue w₀ (w₁ / w₀) ((w₂ * w₀ - w₁ ^ 2) / w₀ ^ 2) c c = w₀
    ∧ expGlue1 w₀ (w₁ / w₀) ((w₂ * w₀ - w₁ ^ 2) / w₀ ^ 2) c c = w₁
    ∧ expGlue2 w₀ (w₁ / w₀) ((w₂ * w₀ - w₁ ^ 2) / w₀ ^ 2) c c = w₂ := by
  refine ⟨expGlue_apply_self _ _ _ _, ?_, ?_⟩
  · rw [expGlue1_apply_self]
    field_simp
  · rw [expGlue2_apply_self]
    field_simp
    ring

end BryantVerification
