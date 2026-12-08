import BryantSymmetry.DirectionalJets

/-! Sequences of functions on space-time which are eventually bounded near every point.

`LocBdd U w` says that every point of `U` is the centre of a parabolic cylinder on which the
functions `w n` are bounded by one constant for all large `n`; `LocL6 U w` is the same with
the `L⁶` norm on the cylinder (and membership in `L⁶` for every `n`). The index from which
the bound holds may depend on the point. Both classes are closed under sums; the product of
a locally bounded sequence of continuous functions with a locally `L⁶`-bounded sequence is
locally `L⁶`-bounded, and a locally bounded sequence of continuous functions is locally
`L⁶`-bounded. Both depend only on the restrictions of the functions to the open set.

These are the classes in which the interior estimates of all orders are stated. -/
noncomputable section
set_option autoImplicit false
open MeasureTheory Set Filter
open scoped Topology ContDiff
namespace BryantVerification.ParabolicJets
open BryantVerification.ParabolicLp
set_option maxHeartbeats 1000000
set_option backward.isDefEq.respectTransparency false
local notation "E3" => EuclideanSpace ℝ (Fin 3)
local notation "ST3" => WithLp 2 (ℝ × E3)

/-- Eventually bounded by `B` on the cylinder of radius `ρ` around `z₀`. -/
def BddAt (z₀ : ST3) (ρ B : ℝ) (w : ℕ → ST3 → ℂ) : Prop :=
  ∀ᶠ n in atTop, ∀ z ∈ parabolicCylinder ρ, ‖w n (z₀ + z)‖ ≤ B

/-- In `L⁶` on the cylinder of radius `ρ` around `z₀`, with norm eventually at most `B`. -/
def L6At (z₀ : ST3) (ρ B : ℝ) (w : ℕ → ST3 → ℂ) : Prop :=
  (∀ n, MemLp ((parabolicCylinder ρ).indicator (shift z₀ (w n))) 6 volume) ∧
    ∀ᶠ n in atTop, lpNorm ((parabolicCylinder ρ).indicator (shift z₀ (w n))) 6 volume ≤ B

/-- Eventually bounded near every point of the set. -/
def LocBdd (U : Set ST3) (w : ℕ → ST3 → ℂ) : Prop :=
  ∀ z₀ ∈ U, ∃ ρ : ℝ, 0 < ρ ∧ ∃ B : ℝ, BddAt z₀ ρ B w

/-- Eventually bounded in `L⁶` near every point of the set. -/
def LocL6 (U : Set ST3) (w : ℕ → ST3 → ℂ) : Prop :=
  ∀ z₀ ∈ U, ∃ ρ : ℝ, 0 < ρ ∧ ∃ B : ℝ, L6At z₀ ρ B w

section At
variable {z₀ : ST3} {ρ ρ' B B' : ℝ} {f g : ℕ → ST3 → ℂ}

theorem BddAt.mono (h : BddAt z₀ ρ B f) (hρ' : 0 ≤ ρ') (hρ : ρ' ≤ ρ) (hB : B ≤ B') :
    BddAt z₀ ρ' B' f := by
  filter_upwards [h] with n hn z hz
  exact (hn z (parabolicCylinder_mono (V := E3) hρ' hρ hz)).trans hB

theorem L6At.mono (h : L6At z₀ ρ B f) (hρ' : 0 ≤ ρ') (hρ : ρ' ≤ ρ) (hB : B ≤ B') :
    L6At z₀ ρ' B' f := by
  have hm := fun n => restricted_lpNorm_mono (h.1 n) (parabolicCylinder_open ρ').measurableSet
    (parabolicCylinder_mono (V := E3) hρ' hρ)
  refine ⟨fun n => (hm n).1, ?_⟩
  filter_upwards [h.2] with n hn
  exact ((hm n).2.trans hn).trans hB

theorem BddAt.add (h₁ : BddAt z₀ ρ B f) (h₂ : BddAt z₀ ρ B' g) :
    BddAt z₀ ρ (B + B') (fun n z => f n z + g n z) := by
  filter_upwards [h₁, h₂] with n a b z hz
  exact (norm_add_le _ _).trans (add_le_add (a z hz) (b z hz))

theorem BddAt.mul (h₁ : BddAt z₀ ρ B f) (h₂ : BddAt z₀ ρ B' g) (hB : 0 ≤ B) :
    BddAt z₀ ρ (B * B') (fun n z => f n z * g n z) := by
  filter_upwards [h₁, h₂] with n a b z hz
  rw [norm_mul]
  exact mul_le_mul (a z hz) (b z hz) (norm_nonneg _) hB

theorem L6At.add (h₁ : L6At z₀ ρ B f) (h₂ : L6At z₀ ρ B' g) :
    L6At z₀ ρ (B + B') (fun n z => f n z + g n z) := by
  have he : ∀ n, (parabolicCylinder ρ).indicator (shift z₀ (fun z => f n z + g n z)) =
      (parabolicCylinder ρ).indicator (shift z₀ (f n)) +
        (parabolicCylinder ρ).indicator (shift z₀ (g n)) := by
    intro n
    funext z
    by_cases hz : z ∈ parabolicCylinder (V := E3) ρ <;> simp [hz, shift]
  refine ⟨fun n => by rw [he n]; exact (h₁.1 n).add (h₂.1 n), ?_⟩
  filter_upwards [h₁.2, h₂.2] with n a b
  rw [he n]
  exact (lpNorm_add_le (h₁.1 n) (by norm_num)).trans (add_le_add a b)

theorem L6At.zero : L6At z₀ ρ 0 (fun _ _ => (0:ℂ)) := by
  have he : (parabolicCylinder ρ).indicator (shift z₀ (fun _ => (0:ℂ))) = (0 : ST3 → ℂ) := by
    funext z
    by_cases hz : z ∈ parabolicCylinder (V := E3) ρ <;> simp [hz, shift]
  refine ⟨fun _ => by rw [he]; exact MemLp.zero, Eventually.of_forall fun _ => ?_⟩
  rw [he, lpNorm_zero]

end At

section Cylinder
variable {U : Set ST3}

/-- The translate of a function continuous on an open set is continuous on a small cylinder. -/
theorem shift_continuousOn {c : ST3 → ℂ} (hc : ContinuousOn c U) {z₀ : ST3} {V : Set ST3}
    (hV : ∀ z ∈ V, z₀ + z ∈ U) : ContinuousOn (shift z₀ c) V :=
  hc.comp (continuous_const.add continuous_id).continuousOn hV

/-- A continuous function is bounded on a small cylinder around a point. -/
theorem exists_bound_on_cylinder {c : ST3 → ℂ} (hc : ContinuousOn c U) {z₀ : ST3} {ρ : ℝ}
    (hsub : ∀ z : ST3, |z.fst| ≤ ρ^2 → ‖z.snd‖ ≤ ρ → z₀ + z ∈ U) :
    ∃ K : ℝ, 0 ≤ K ∧ ∀ z ∈ parabolicCylinder ρ, ‖c (z₀ + z)‖ ≤ K := by
  have hmem : ∀ z ∈ closedParabolicCylinder (V := E3) ρ, z₀ + z ∈ U := by
    intro z hz
    obtain ⟨ht, hx⟩ := hz
    have hx' : z.snd ∈ Metric.closedBall (0:E3) ρ := hx
    exact hsub z (abs_le.mpr ht)
      (by simpa only [Metric.mem_closedBall, dist_zero_right] using hx')
  obtain ⟨C, hC⟩ := (closedParabolicCylinder_compact (V := E3) ρ).exists_bound_of_continuousOn
    (shift_continuousOn hc hmem)
  refine ⟨max C 0, le_max_right _ _, fun z hz => ?_⟩
  have hzc : z ∈ closedParabolicCylinder (V := E3) ρ := by
    refine ⟨abs_le.mp hz.1.le, ?_⟩
    change z.snd ∈ Metric.closedBall (0:E3) ρ
    simpa only [Metric.mem_closedBall, dist_zero_right] using hz.2.le
  exact (hC z hzc).trans (le_max_left _ _)

/-- The indicator of a small cylinder times a translated continuous function is measurable. -/
theorem aesm_indicator_shift {c : ST3 → ℂ} (hc : ContinuousOn c U) {z₀ : ST3} {ρ : ℝ}
    (hsub : ∀ z : ST3, |z.fst| ≤ ρ^2 → ‖z.snd‖ ≤ ρ → z₀ + z ∈ U) :
    AEStronglyMeasurable ((parabolicCylinder ρ).indicator (shift z₀ c)) volume := by
  have hΩ := (parabolicCylinder_open (V := E3) ρ).measurableSet
  refine (aestronglyMeasurable_indicator_iff hΩ).mpr ?_
  exact (shift_continuousOn hc (fun z hz => hsub z hz.1.le hz.2.le)).aestronglyMeasurable hΩ

/-- A translated continuous function is in `L⁶` on a small cylinder. -/
theorem memLp_indicator_shift {c : ST3 → ℂ} (hc : ContinuousOn c U) {z₀ : ST3} {ρ : ℝ}
    (hsub : ∀ z : ST3, |z.fst| ≤ ρ^2 → ‖z.snd‖ ≤ ρ → z₀ + z ∈ U) :
    MemLp ((parabolicCylinder ρ).indicator (shift z₀ c)) 6 volume := by
  obtain ⟨K, hK, hb⟩ := exists_bound_on_cylinder hc hsub
  exact (cylinder_czero_Lsix (shift z₀ c) ρ hK (aesm_indicator_shift hc hsub) hb).1

end Cylinder

section Classes
variable {U : Set ST3} {f g : ℕ → ST3 → ℂ}

theorem LocBdd.zero : LocBdd U (fun _ _ => (0:ℂ)) := fun _ _ =>
  ⟨1, one_pos, 0, Eventually.of_forall fun _ _ _ => by simp⟩

theorem LocBdd.add (hf : LocBdd U f) (hg : LocBdd U g) : LocBdd U (fun n z => f n z + g n z) := by
  intro z₀ hz
  obtain ⟨ρ₁, hρ₁, B₁, h₁⟩ := hf z₀ hz
  obtain ⟨ρ₂, hρ₂, B₂, h₂⟩ := hg z₀ hz
  exact ⟨min ρ₁ ρ₂, lt_min hρ₁ hρ₂, B₁ + B₂,
    (h₁.mono (lt_min hρ₁ hρ₂).le (min_le_left _ _) le_rfl).add
      (h₂.mono (lt_min hρ₁ hρ₂).le (min_le_right _ _) le_rfl)⟩

theorem LocBdd.mul (hf : LocBdd U f) (hg : LocBdd U g) : LocBdd U (fun n z => f n z * g n z) := by
  intro z₀ hz
  obtain ⟨ρ₁, hρ₁, B₁, h₁⟩ := hf z₀ hz
  obtain ⟨ρ₂, hρ₂, B₂, h₂⟩ := hg z₀ hz
  exact ⟨min ρ₁ ρ₂, lt_min hρ₁ hρ₂, max B₁ 0 * B₂,
    (h₁.mono (lt_min hρ₁ hρ₂).le (min_le_left _ _) (le_max_left _ _)).mul
      (h₂.mono (lt_min hρ₁ hρ₂).le (min_le_right _ _) le_rfl) (le_max_right _ _)⟩

theorem LocBdd.sum {κ : Type*} (s : Finset κ) {F : κ → ℕ → ST3 → ℂ}
    (h : ∀ i ∈ s, LocBdd U (F i)) : LocBdd U (fun n z => ∑ i ∈ s, F i n z) := by
  classical
  induction s using Finset.induction_on with
  | empty => simpa only [Finset.sum_empty] using (LocBdd.zero (U := U))
  | insert a s ha ih =>
    have he : (fun n z => ∑ i ∈ insert a s, F i n z) =
        fun n z => F a n z + ∑ i ∈ s, F i n z := by
      funext n z
      rw [Finset.sum_insert ha]
    rw [he]
    exact (h a (Finset.mem_insert_self a s)).add
      (ih fun i hi => h i (Finset.mem_insert_of_mem hi))

theorem LocBdd.congr (hU : IsOpen U) (hf : LocBdd U f) (he : ∀ n, ∀ z ∈ U, g n z = f n z) :
    LocBdd U g := by
  intro z₀ hz
  obtain ⟨ρ₀, hρ₀, -, hsub⟩ := exists_cylinder_subset hU hz
  obtain ⟨ρ₁, hρ₁, B₁, h₁⟩ := hf z₀ hz
  refine ⟨min ρ₀ ρ₁, lt_min hρ₀ hρ₁, B₁, ?_⟩
  filter_upwards [h₁.mono (lt_min hρ₀ hρ₁).le (min_le_right _ _) le_rfl] with n hn z hzc
  have hz0 := parabolicCylinder_mono (V := E3) (lt_min hρ₀ hρ₁).le (min_le_left _ _) hzc
  rw [he n _ (hsub z hz0.1.le hz0.2.le)]
  exact hn z hzc

theorem LocL6.zero : LocL6 U (fun _ _ => (0:ℂ)) := fun _ _ => ⟨1, one_pos, 0, L6At.zero⟩

theorem LocL6.add (hf : LocL6 U f) (hg : LocL6 U g) : LocL6 U (fun n z => f n z + g n z) := by
  intro z₀ hz
  obtain ⟨ρ₁, hρ₁, B₁, h₁⟩ := hf z₀ hz
  obtain ⟨ρ₂, hρ₂, B₂, h₂⟩ := hg z₀ hz
  exact ⟨min ρ₁ ρ₂, lt_min hρ₁ hρ₂, B₁ + B₂,
    (h₁.mono (lt_min hρ₁ hρ₂).le (min_le_left _ _) le_rfl).add
      (h₂.mono (lt_min hρ₁ hρ₂).le (min_le_right _ _) le_rfl)⟩

theorem LocL6.sum {κ : Type*} (s : Finset κ) {F : κ → ℕ → ST3 → ℂ}
    (h : ∀ i ∈ s, LocL6 U (F i)) : LocL6 U (fun n z => ∑ i ∈ s, F i n z) := by
  classical
  induction s using Finset.induction_on with
  | empty => simpa only [Finset.sum_empty] using (LocL6.zero (U := U))
  | insert a s ha ih =>
    have he : (fun n z => ∑ i ∈ insert a s, F i n z) =
        fun n z => F a n z + ∑ i ∈ s, F i n z := by
      funext n z
      rw [Finset.sum_insert ha]
    rw [he]
    exact (h a (Finset.mem_insert_self a s)).add
      (ih fun i hi => h i (Finset.mem_insert_of_mem hi))

theorem LocL6.congr (hU : IsOpen U) (hf : LocL6 U f) (he : ∀ n, ∀ z ∈ U, g n z = f n z) :
    LocL6 U g := by
  intro z₀ hz
  obtain ⟨ρ₀, hρ₀, -, hsub⟩ := exists_cylinder_subset hU hz
  obtain ⟨ρ₁, hρ₁, B₁, h₁⟩ := hf z₀ hz
  refine ⟨min ρ₀ ρ₁, lt_min hρ₀ hρ₁, B₁, ?_⟩
  have h := h₁.mono (lt_min hρ₀ hρ₁).le (min_le_right _ _) le_rfl
  have hi : ∀ n, (parabolicCylinder (min ρ₀ ρ₁)).indicator (shift z₀ (g n)) =
      (parabolicCylinder (min ρ₀ ρ₁)).indicator (shift z₀ (f n)) := by
    intro n
    apply indicator_congr
    intro z hzc
    have hz0 := parabolicCylinder_mono (V := E3) (lt_min hρ₀ hρ₁).le (min_le_left _ _) hzc
    exact he n _ (hsub z hz0.1.le hz0.2.le)
  refine ⟨fun n => by rw [hi n]; exact h.1 n, ?_⟩
  filter_upwards [h.2] with n hn
  rw [hi n]
  exact hn

/-- A locally bounded sequence of continuous functions is locally bounded in `L⁶`. -/
theorem LocBdd.locL6 (hU : IsOpen U) (hf : LocBdd U f) (hc : ∀ n, ContinuousOn (f n) U) :
    LocL6 U f := by
  intro z₀ hz
  obtain ⟨ρ₀, hρ₀, -, hsub⟩ := exists_cylinder_subset hU hz
  obtain ⟨ρ₁, hρ₁, B₁, h₁⟩ := hf z₀ hz
  have hρ : 0 < min ρ₀ ρ₁ := lt_min hρ₀ hρ₁
  have hsub' : ∀ z : ST3, |z.fst| ≤ (min ρ₀ ρ₁)^2 → ‖z.snd‖ ≤ min ρ₀ ρ₁ → z₀ + z ∈ U :=
    fun z ht hx => hsub z (ht.trans (pow_le_pow_left₀ hρ.le (min_le_left _ _) 2))
      (hx.trans (min_le_left _ _))
  refine ⟨min ρ₀ ρ₁, hρ, max B₁ 0 * heatCylinderVolumeFactor (min ρ₀ ρ₁),
    fun n => memLp_indicator_shift (hc n) hsub', ?_⟩
  filter_upwards [h₁.mono hρ.le (min_le_right _ _) (le_max_left _ _)] with n hn
  exact (cylinder_czero_Lsix (shift z₀ (f n)) (min ρ₀ ρ₁) (le_max_right _ _)
    (aesm_indicator_shift (hc n) hsub') hn).2

/-- A locally bounded sequence of continuous functions times a locally `L⁶`-bounded
sequence is locally `L⁶`-bounded. -/
theorem LocL6.bdd_mul (hU : IsOpen U) {c : ℕ → ST3 → ℂ} (hc : LocBdd U c)
    (hcc : ∀ n, ContinuousOn (c n) U) (hf : LocL6 U f) :
    LocL6 U (fun n z => c n z * f n z) := by
  intro z₀ hz
  obtain ⟨ρ₀, hρ₀, -, hsub⟩ := exists_cylinder_subset hU hz
  obtain ⟨ρ₁, hρ₁, B₁, h₁⟩ := hc z₀ hz
  obtain ⟨ρ₂, hρ₂, B₂, h₂⟩ := hf z₀ hz
  obtain ⟨ρ, hρdef⟩ : ∃ ρ : ℝ, ρ = min ρ₀ (min ρ₁ ρ₂) := ⟨_, rfl⟩
  have hρ : 0 < ρ := by
    rw [hρdef]
    exact lt_min hρ₀ (lt_min hρ₁ hρ₂)
  have hρ0 : ρ ≤ ρ₀ := by
    rw [hρdef]
    exact min_le_left _ _
  have hρ1 : ρ ≤ ρ₁ := by
    rw [hρdef]
    exact (min_le_right _ _).trans (min_le_left _ _)
  have hρ2 : ρ ≤ ρ₂ := by
    rw [hρdef]
    exact (min_le_right _ _).trans (min_le_right _ _)
  have hsub' : ∀ z : ST3, |z.fst| ≤ ρ^2 → ‖z.snd‖ ≤ ρ → z₀ + z ∈ U :=
    fun z ht hx => hsub z (ht.trans (pow_le_pow_left₀ hρ.le hρ0 2)) (hx.trans hρ0)
  have hc' := h₁.mono hρ.le hρ1 (le_max_left B₁ 0)
  have hf' := h₂.mono hρ.le hρ2 le_rfl
  have hi : ∀ n, (parabolicCylinder ρ).indicator (shift z₀ (fun z => c n z * f n z)) =
      (parabolicCylinder ρ).indicator (fun z =>
        (parabolicCylinder ρ).indicator (shift z₀ (c n)) z * shift z₀ (f n) z) := by
    intro n
    apply indicator_congr
    intro z hzc
    change shift z₀ (fun z => c n z * f n z) z =
      (parabolicCylinder ρ).indicator (shift z₀ (c n)) z * shift z₀ (f n) z
    rw [indicator_of_mem hzc]
    rfl
  have hprod : ∀ n (K : ℝ), 0 ≤ K → (∀ z ∈ parabolicCylinder ρ, ‖c n (z₀ + z)‖ ≤ K) →
      MemLp ((parabolicCylinder ρ).indicator (shift z₀ (fun z => c n z * f n z))) 6 volume ∧
        lpNorm ((parabolicCylinder ρ).indicator (shift z₀ (fun z => c n z * f n z))) 6 volume ≤
          K * lpNorm ((parabolicCylinder ρ).indicator (shift z₀ (f n))) 6 volume := by
    intro n K hK hb
    rw [hi n]
    exact restricted_bounded_mul _ _ _ hK (hf'.1 n) (aesm_indicator_shift (hcc n) hsub')
      (fun z hzc => by
        rw [indicator_of_mem hzc]
        exact hb z hzc)
  refine ⟨ρ, hρ, max B₁ 0 * B₂, fun n => ?_, ?_⟩
  · obtain ⟨K, hK, hb⟩ := exists_bound_on_cylinder (hcc n) hsub'
    exact (hprod n K hK hb).1
  · filter_upwards [hc', hf'.2] with n hcn hfn
    exact ((hprod n _ (le_max_right _ _) hcn).2).trans
      (mul_le_mul_of_nonneg_left hfn (le_max_right _ _))

end Classes

end BryantVerification.ParabolicJets
