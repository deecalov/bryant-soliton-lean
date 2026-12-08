import BryantSymmetry.SystemMorreyBound

/-! All mixed derivatives of the solutions of a sequence of parabolic systems are
eventually bounded near every point.

The space derivatives are bounded by `SystemSeq.spatial_bounds`. The time derivatives are
obtained from the equation itself: on `U`

    ∂_t u_k = Σ a ∂² u_k + Σ b ∂ u + Σ c u,

so a derivative of `u_k` along a list of frame directions containing `j + 1` times the time
direction is, after a permutation of the directions (`Dl_perm`), a derivative of the right
hand side along a list containing the time direction `j` times.

`TB U j f` is the class of sequences of smooth functions whose derivatives along lists with
at most `j` time directions are eventually locally bounded. It is closed under sums, under
space derivatives, under products with coefficient sequences (`TB.coef_mul`, an induction on
the list which replaces the general Leibniz formula), and a time derivative maps the class
`j + 1` to the class `j`. `SystemSeq.mixed_bounds` is the induction on `j`. -/
noncomputable section
set_option autoImplicit false
open MeasureTheory Set Filter
open scoped Topology ContDiff
namespace BryantVerification.ParabolicJets
open BryantVerification.ParabolicLp
set_option maxHeartbeats 2000000
set_option backward.isDefEq.respectTransparency false
local notation "E3" => EuclideanSpace ℝ (Fin 3)
local notation "ST3" => WithLp 2 (ℝ × E3)

variable {U : Set ST3}

/-- The iterated derivatives of the zero function vanish. -/
theorem Dl_zero (ℓ : List ST3) : Dl ℓ (fun _ => (0:ℂ)) = fun _ => 0 := by
  induction ℓ with
  | nil => rfl
  | cons v ℓ ih =>
    rw [Dl_cons, ih]
    funext z
    exact dv_zero v

/-- The iterated derivatives of a sum of functions smooth on an open set. -/
theorem Dl_add (hU : IsOpen U) {f g : ST3 → ℂ} (hf : ContDiffOn ℝ ∞ f U)
    (hg : ContDiffOn ℝ ∞ g U) (ℓ : List ST3) :
    ∀ z ∈ U, Dl ℓ (fun y => f y + g y) z = Dl ℓ f z + Dl ℓ g z := by
  induction ℓ with
  | nil => exact fun z _ => rfl
  | cons v ℓ ih =>
    intro z hz
    rw [Dl_cons, dv_congr hU ih v z hz]
    exact dv_add (differentiableAt_of_contDiffOn hU (Dl_contDiffOn hU hf ℓ) hz)
      (differentiableAt_of_contDiffOn hU (Dl_contDiffOn hU hg ℓ) hz) v

/-- The iterated derivatives of a function smooth on an open set do not depend on the order
of the directions. -/
theorem Dl_perm (hU : IsOpen U) {f : ST3 → ℂ} (hf : ContDiffOn ℝ ∞ f U) {ℓ₁ ℓ₂ : List ST3}
    (h : ℓ₁.Perm ℓ₂) : ∀ z ∈ U, Dl ℓ₁ f z = Dl ℓ₂ f z := by
  induction h with
  | nil => exact fun z _ => rfl
  | cons x _ ih => exact fun z hz => dv_congr hU ih x z hz
  | swap x y l => exact fun z hz => dv_comm hU (Dl_contDiffOn hU hf l) y x hz
  | trans _ _ ih₁ ih₂ => exact fun z hz => (ih₁ z hz).trans (ih₂ z hz)

/-- A list of frame directions without the time direction is a list of space directions. -/
theorem exists_spatial_of_count_zero (ℓ : List (Option (Fin 3))) (h : ℓ.count none = 0) :
    ∃ α : List (Fin 3), ℓ.map dir = α.map sdir := by
  induction ℓ with
  | nil => exact ⟨[], rfl⟩
  | cons d ℓ ih =>
    cases d with
    | none =>
      rw [List.count_cons_self] at h
      omega
    | some i =>
      rw [List.count_cons_of_ne (by simp)] at h
      obtain ⟨α, hα⟩ := ih h
      refine ⟨i :: α, ?_⟩
      rw [List.map_cons, List.map_cons, hα]
      rfl

/-- Sequences of smooth functions whose derivatives along lists of frame directions with at
most `j` time directions are eventually bounded near every point. -/
def TB (U : Set ST3) (j : ℕ) (f : ℕ → ST3 → ℂ) : Prop :=
  (∀ n, ContDiffOn ℝ ∞ (f n) U) ∧ ∀ ℓ : List (Option (Fin 3)), ℓ.count none ≤ j →
    LocBdd U (fun n => Dl (ℓ.map dir) (f n))

section TBLemmas
variable {j : ℕ} {f g : ℕ → ST3 → ℂ}

theorem CoefClass.tb {c : ℕ → ST3 → ℂ} (h : CoefClass U c) (j : ℕ) : TB U j c :=
  ⟨h.1, fun ℓ _ => h.2 ℓ⟩

theorem TB.zero (j : ℕ) : TB U j (fun _ _ => (0:ℂ)) := by
  refine ⟨fun _ => contDiffOn_const, fun ℓ _ => ?_⟩
  have he : (fun _ : ℕ => Dl (ℓ.map dir) (fun _ => (0:ℂ))) = fun _ _ => 0 := by
    funext n
    exact Dl_zero _
  rw [he]
  exact LocBdd.zero

theorem TB.add (hU : IsOpen U) (hf : TB U j f) (hg : TB U j g) :
    TB U j (fun n z => f n z + g n z) :=
  ⟨fun n => (hf.1 n).add (hg.1 n), fun ℓ hℓ =>
    ((hf.2 ℓ hℓ).add (hg.2 ℓ hℓ)).congr hU fun n z hz => Dl_add hU (hf.1 n) (hg.1 n) _ z hz⟩

theorem TB.sum (hU : IsOpen U) {κ : Type*} (s : Finset κ) {F : κ → ℕ → ST3 → ℂ}
    (h : ∀ i ∈ s, TB U j (F i)) : TB U j (fun n z => ∑ i ∈ s, F i n z) := by
  classical
  induction s using Finset.induction_on with
  | empty => simpa only [Finset.sum_empty] using (TB.zero (U := U) j)
  | insert a s ha ih =>
    have he : (fun n z => ∑ i ∈ insert a s, F i n z) =
        fun n z => F a n z + ∑ i ∈ s, F i n z := by
      funext n z
      rw [Finset.sum_insert ha]
    rw [he]
    exact TB.add hU (h a (Finset.mem_insert_self a s))
      (ih fun i hi => h i (Finset.mem_insert_of_mem hi))

theorem TB.congr (hU : IsOpen U) (hf : TB U j f) (he : ∀ n, ∀ z ∈ U, g n z = f n z) :
    TB U j g :=
  ⟨fun n => (hf.1 n).congr (he n), fun ℓ hℓ =>
    (hf.2 ℓ hℓ).congr hU fun n => Dl_congr hU (he n) _⟩

/-- A space derivative keeps the class. -/
theorem TB.sdiff (hU : IsOpen U) (hf : TB U j f) (i : Fin 3) :
    TB U j (fun n => dv (sdir i) (f n)) := by
  refine ⟨fun n => dv_contDiffOn hU (hf.1 n) _, fun ℓ hℓ => ?_⟩
  have he : (fun n => Dl (ℓ.map dir) (dv (sdir i) (f n))) =
      fun n => Dl ((ℓ ++ [some i]).map dir) (f n) := by
    funext n
    rw [List.map_append, Dl_append]
    rfl
  rw [he]
  refine hf.2 _ ?_
  rw [List.count_append, List.count_singleton]
  simpa using hℓ

/-- A time derivative lowers the class by one. -/
theorem TB.tdiff (hU : IsOpen U) (hf : TB U (j+1) f) : TB U j (fun n => dv tdir (f n)) := by
  refine ⟨fun n => dv_contDiffOn hU (hf.1 n) _, fun ℓ hℓ => ?_⟩
  have he : (fun n => Dl (ℓ.map dir) (dv tdir (f n))) =
      fun n => Dl ((ℓ ++ [none]).map dir) (f n) := by
    funext n
    rw [List.map_append, Dl_append]
    rfl
  rw [he]
  refine hf.2 _ ?_
  rw [List.count_append, List.count_singleton]
  simpa using hℓ

/-- The derivatives of the product of a coefficient sequence with a sequence of the class. -/
theorem TB.coef_mul_aux (hU : IsOpen U) : ∀ (ℓ : List (Option (Fin 3))) (j : ℕ)
    (c f : ℕ → ST3 → ℂ), CoefClass U c → TB U j f → ℓ.count none ≤ j →
    LocBdd U (fun n => Dl (ℓ.map dir) (fun z => c n z * f n z)) := by
  intro ℓ
  induction ℓ using List.reverseRecOn with
  | nil =>
    intro j c f hc hf _
    exact hc.locBdd.mul (hf.2 [] (Nat.zero_le _))
  | append_singleton ℓ₀ d ih =>
    intro j c f hc hf hcount
    rw [List.count_append, List.count_singleton] at hcount
    have hdc := hc.diff hU d
    -- the two terms of the product rule
    have h1 : LocBdd U (fun n => Dl (ℓ₀.map dir) (fun z => dv (dir d) (c n) z * f n z)) :=
      ih j (fun n => dv (dir d) (c n)) f hdc hf (by omega)
    have h2 : LocBdd U (fun n => Dl (ℓ₀.map dir) (fun z => c n z * dv (dir d) (f n) z)) := by
      cases d with
      | none =>
        obtain ⟨j', rfl⟩ : ∃ j', j = j' + 1 := ⟨j - 1, by simp at hcount; omega⟩
        exact ih j' c (fun n => dv tdir (f n)) hc (hf.tdiff hU) (by simp at hcount; omega)
      | some i =>
        exact ih j c (fun n => dv (sdir i) (f n)) hc (hf.sdiff hU i) (by simp at hcount; omega)
    refine (h1.add h2).congr hU fun n z hz => ?_
    have s1 : ContDiffOn ℝ ∞ (fun y => dv (dir d) (c n) y * f n y) U :=
      (dv_contDiffOn hU (hc.1 n) _).mul (hf.1 n)
    have s2 : ContDiffOn ℝ ∞ (fun y => c n y * dv (dir d) (f n) y) U :=
      (hc.1 n).mul (dv_contDiffOn hU (hf.1 n) _)
    have e1 : Dl ((ℓ₀ ++ [d]).map dir) (fun y => c n y * f n y) z =
        Dl (ℓ₀.map dir) (dv (dir d) (fun y => c n y * f n y)) z := by
      rw [List.map_append, Dl_append]
      rfl
    have e2 : ∀ y ∈ U, dv (dir d) (fun y => c n y * f n y) y =
        dv (dir d) (c n) y * f n y + c n y * dv (dir d) (f n) y := fun y hy =>
      dv_mul (differentiableAt_of_contDiffOn hU (hc.1 n) hy)
        (differentiableAt_of_contDiffOn hU (hf.1 n) hy) (dir d)
    rw [e1, Dl_congr hU e2 _ z hz]
    exact Dl_add hU s1 s2 _ z hz

/-- The product of a coefficient sequence with a sequence of the class is in the class. -/
theorem TB.coef_mul (hU : IsOpen U) {c : ℕ → ST3 → ℂ} (hc : CoefClass U c) (hf : TB U j f) :
    TB U j (fun n z => c n z * f n z) :=
  ⟨fun n => (hc.1 n).mul (hf.1 n), fun ℓ hℓ => TB.coef_mul_aux hU ℓ j c f hc hf hℓ⟩

end TBLemmas

variable {ι : Type*} [Fintype ι]

/-- The right hand side of the homogeneous system solved for the time derivative. -/
def SystemSeq.rhs (S : SystemSeq U ι) (u : ℕ → ι → ST3 → ℂ) (k : ι) (n : ℕ) (z : ST3) : ℂ :=
  (∑ i : Fin 3, ∑ j : Fin 3,
      ((S.a n z i j : ℝ) : ℂ) * dv (sdir i) (dv (sdir j) (u n k)) z) +
    ((∑ i : Fin 3, ∑ l : ι, S.b n i k l z * dv (sdir i) (u n l) z) +
      ∑ l : ι, S.c n k l z * u n l z)

/-- **All mixed derivatives of the solutions of a sequence of parabolic systems are
eventually bounded near every point.** -/
theorem SystemSeq.mixed_bounds (hU : IsOpen U) (S : SystemSeq U ι) (u : ℕ → ι → ST3 → ℂ)
    (hu : ∀ n k, ContDiffOn ℝ ∞ (u n k) U) (hsol : S.Solves u (fun _ _ _ => 0))
    (hub : ∀ k, LocBdd U (fun n => u n k)) (ℓ : List (Option (Fin 3))) (k : ι) :
    LocBdd U (fun n => Dl (ℓ.map dir) (u n k)) := by
  have heq : ∀ n k, ∀ z ∈ U, dv tdir (u n k) z = S.rhs u k n z := by
    intro n k z hz
    have h := hsol n k z hz
    unfold lowerTerms at h
    unfold SystemSeq.rhs
    linear_combination h
  have hTB : ∀ j : ℕ, ∀ k, TB U j (fun n => u n k) := by
    intro j
    induction j with
    | zero =>
      intro k
      refine ⟨fun n => hu n k, fun ℓ hℓ => ?_⟩
      obtain ⟨α, hα⟩ := exists_spatial_of_count_zero ℓ (Nat.le_zero.mp hℓ)
      rw [hα]
      exact S.spatial_bounds hU u hu hsol hub α k
    | succ j ih =>
      intro k
      have hrhs : TB U j (S.rhs u k) :=
        TB.add hU
          (TB.sum hU _ fun i _ => TB.sum hU _ fun j' _ =>
            TB.coef_mul hU (S.a_coef i j') (((ih k).sdiff hU j').sdiff hU i))
          (TB.add hU
            (TB.sum hU _ fun i _ => TB.sum hU _ fun l _ =>
              TB.coef_mul hU (S.b_coef i k l) ((ih l).sdiff hU i))
            (TB.sum hU _ fun l _ => TB.coef_mul hU (S.c_coef k l) (ih l)))
      refine ⟨fun n => hu n k, fun ℓ hℓ => ?_⟩
      by_cases hc : ℓ.count none ≤ j
      · exact (ih k).2 ℓ hc
      · have hpos : 0 < ℓ.count none := by omega
        have hmem : none ∈ ℓ := List.count_pos_iff.mp hpos
        have hperm : ℓ.Perm (ℓ.erase none ++ [none]) :=
          (List.perm_cons_erase hmem).trans (List.perm_append_singleton none _).symm
        have hcount : (ℓ.erase none).count none ≤ j := by
          rw [List.count_erase_self]
          omega
        refine (hrhs.2 (ℓ.erase none) hcount).congr hU fun n z hz => ?_
        rw [Dl_perm hU (hu n k) (hperm.map dir) z hz, List.map_append, Dl_append]
        exact Dl_congr hU (heq n k) _ z hz
  exact (hTB (ℓ.count none) k).2 ℓ le_rfl

end BryantVerification.ParabolicJets
