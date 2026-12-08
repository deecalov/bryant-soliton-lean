import BryantSymmetry.SystemLocalEstimate

/-! All space derivatives of the solutions of a sequence of parabolic systems are locally
bounded in `L⁶`.

Let `u n k` be smooth solutions of the homogeneous systems of a sequence `S : SystemSeq U ι`
which are eventually bounded near every point. For a list `β` of space directions the family
`D_β u` solves the same systems with the source

    R^β_k = ∂_t D_β u_k - Σ a ∂² D_β u_k - Σ b ∂ D_β u - Σ c D_β u     (`SystemSeq.residual`),

and differentiating once more in the direction `i` gives (`residual_dv`)

    R^{iβ}_k = ∂_i R^β_k + Σ (∂_i a) ∂² D_β u_k + Σ (∂_i b) ∂ D_β u + Σ (∂_i c) D_β u.

So `R^β` is a finite sum of products of derivatives of the coefficients with space
derivatives of the solutions of order at most `|β| + 1` — the class `Gen U u (|β| + 1)`,
closed under one differentiation (`Gen.diff`) without any general Leibniz formula
(`residual_gen`). By induction on the order, the local estimate `SystemSeq.local_Wsix`
applied to `D_β u` bounds `∂_t D_β u`, `∂ D_β u`, `∂² D_β u` in `L⁶`, the source being
controlled by the previous orders (`SystemSeq.spatial_ladder`). -/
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
local notation "M3" => Matrix (Fin 3) (Fin 3) ℝ

variable {ι : Type*} [Fintype ι] {U : Set ST3}

/-- Sequences of smooth functions all of whose derivatives along the frame directions are
eventually bounded near every point. -/
def CoefClass (U : Set ST3) (c : ℕ → ST3 → ℂ) : Prop :=
  (∀ n, ContDiffOn ℝ ∞ (c n) U) ∧
    ∀ ℓ : List (Option (Fin 3)), LocBdd U (fun n => Dl (ℓ.map dir) (c n))

theorem CoefClass.locBdd {c : ℕ → ST3 → ℂ} (h : CoefClass U c) : LocBdd U c := h.2 []

theorem CoefClass.diff {c : ℕ → ST3 → ℂ} (h : CoefClass U c) (hU : IsOpen U)
    (d : Option (Fin 3)) : CoefClass U (fun n => dv (dir d) (c n)) := by
  refine ⟨fun n => dv_contDiffOn hU (h.1 n) _, fun ℓ => ?_⟩
  have he : (fun n => Dl (ℓ.map dir) (dv (dir d) (c n))) =
      fun n => Dl ((ℓ ++ [d]).map dir) (c n) := by
    funext n
    rw [List.map_append, Dl_append]
    rfl
  rw [he]
  exact h.2 _

theorem SystemSeq.a_coef (S : SystemSeq U ι) (i j : Fin 3) :
    CoefClass U (fun n z => ((S.a n z i j : ℝ) : ℂ)) := ⟨fun n => S.a_smooth n i j, S.a_bdd i j⟩

theorem SystemSeq.b_coef (S : SystemSeq U ι) (i : Fin 3) (k l : ι) :
    CoefClass U (fun n => S.b n i k l) := ⟨fun n => S.b_smooth n i k l, S.b_bdd i k l⟩

theorem SystemSeq.c_coef (S : SystemSeq U ι) (k l : ι) :
    CoefClass U (fun n => S.c n k l) := ⟨fun n => S.c_smooth n k l, S.c_bdd k l⟩

/-- Finite sums of products of coefficient sequences with space derivatives of order at most
`m` of the functions `u n l`, up to equality on `U`. -/
inductive Gen (U : Set ST3) (u : ℕ → ι → ST3 → ℂ) (m : ℕ) : (ℕ → ST3 → ℂ) → Prop
  | term (c : ℕ → ST3 → ℂ) (α : List (Fin 3)) (l : ι) : CoefClass U c → α.length ≤ m →
      Gen U u m (fun n z => c n z * Dl (α.map sdir) (u n l) z)
  | zero : Gen U u m (fun _ _ => 0)
  | add {f g : ℕ → ST3 → ℂ} : Gen U u m f → Gen U u m g → Gen U u m (fun n z => f n z + g n z)
  | congr {f g : ℕ → ST3 → ℂ} : Gen U u m f → (∀ n, ∀ z ∈ U, g n z = f n z) → Gen U u m g

section GenLemmas
variable {u : ℕ → ι → ST3 → ℂ} {m : ℕ} {f : ℕ → ST3 → ℂ}

omit [Fintype ι] in
theorem Gen.smooth (hU : IsOpen U) (hu : ∀ n k, ContDiffOn ℝ ∞ (u n k) U)
    (h : Gen U u m f) : ∀ n, ContDiffOn ℝ ∞ (f n) U := by
  induction h with
  | term c α l hc hα => exact fun n => (hc.1 n).mul (Dl_contDiffOn hU (hu n l) _)
  | zero => exact fun n => contDiffOn_const
  | add hf hg ihf ihg => exact fun n => (ihf n).add (ihg n)
  | congr hf he ih => exact fun n => (ih n).congr (he n)

omit [Fintype ι] in
theorem Gen.mono {m' : ℕ} (hm : m ≤ m') (h : Gen U u m f) : Gen U u m' f := by
  induction h with
  | term c α l hc hα => exact Gen.term c α l hc (hα.trans hm)
  | zero => exact Gen.zero
  | add hf hg ihf ihg => exact Gen.add ihf ihg
  | congr hf he ih => exact Gen.congr ih he

omit [Fintype ι] in
theorem Gen.sum {κ : Type*} (s : Finset κ) {F : κ → ℕ → ST3 → ℂ}
    (h : ∀ i ∈ s, Gen U u m (F i)) : Gen U u m (fun n z => ∑ i ∈ s, F i n z) := by
  classical
  induction s using Finset.induction_on with
  | empty => simpa only [Finset.sum_empty] using (Gen.zero (U := U) (u := u) (m := m))
  | insert a s ha ih =>
    have he : (fun n z => ∑ i ∈ insert a s, F i n z) =
        fun n z => F a n z + ∑ i ∈ s, F i n z := by
      funext n z
      rw [Finset.sum_insert ha]
    rw [he]
    exact Gen.add (h a (Finset.mem_insert_self a s))
      (ih fun i hi => h i (Finset.mem_insert_of_mem hi))

omit [Fintype ι] in
/-- One space derivative of an element of the class of order `m` is in the class of
order `m + 1`. -/
theorem Gen.diff (hU : IsOpen U) (hu : ∀ n k, ContDiffOn ℝ ∞ (u n k) U) (i : Fin 3)
    (h : Gen U u m f) : Gen U u (m+1) (fun n => dv (sdir i) (f n)) := by
  induction h with
  | term c α l hc hα =>
    have h1 : Gen U u (m+1) (fun n z => dv (sdir i) (c n) z * Dl (α.map sdir) (u n l) z) :=
      Gen.term (fun n => dv (sdir i) (c n)) α l (hc.diff hU (some i)) (hα.trans (Nat.le_succ m))
    have h2 : Gen U u (m+1) (fun n z => c n z * Dl ((i :: α).map sdir) (u n l) z) :=
      Gen.term c (i :: α) l hc (Nat.succ_le_succ hα)
    refine Gen.congr (Gen.add h1 h2) fun n z hz => ?_
    exact dv_mul (differentiableAt_of_contDiffOn hU (hc.1 n) hz)
      (differentiableAt_of_contDiffOn hU (Dl_contDiffOn hU (hu n l) _) hz) (sdir i)
  | zero => exact Gen.congr Gen.zero fun n z _ => dv_zero (sdir i)
  | add hf hg ihf ihg =>
    refine Gen.congr (Gen.add ihf ihg) fun n z hz => ?_
    exact dv_add (differentiableAt_of_contDiffOn hU (hf.smooth hU hu n) hz)
      (differentiableAt_of_contDiffOn hU (hg.smooth hU hu n) hz) (sdir i)
  | congr hf he ih => exact Gen.congr ih fun n => dv_congr hU (he n) (sdir i)

omit [Fintype ι] in
/-- The class of order `m` is locally bounded in `L⁶` once the space derivatives of order at
most `m` are. -/
theorem Gen.locL6 (hU : IsOpen U)
    (hD : ∀ (α : List (Fin 3)) (l : ι), α.length ≤ m →
      LocL6 U (fun n => Dl (α.map sdir) (u n l)))
    (h : Gen U u m f) : LocL6 U f := by
  induction h with
  | term c α l hc hα =>
    exact LocL6.bdd_mul hU hc.locBdd (fun n => (hc.1 n).continuousOn) (hD α l hα)
  | zero => exact LocL6.zero
  | add hf hg ihf ihg => exact ihf.add ihg
  | congr hf he ih => exact ih.congr hU he

end GenLemmas

/-- The residual of the systems of the sequence on a family of functions. -/
def SystemSeq.residual (S : SystemSeq U ι) (w : ℕ → ι → ST3 → ℂ) (k : ι) (n : ℕ) (z : ST3) : ℂ :=
  dv tdir (w n k) z - (∑ i, ∑ j, ((S.a n z i j : ℝ) : ℂ) * dv (sdir i) (dv (sdir j) (w n k)) z) -
    ((∑ i, ∑ l, S.b n i k l z * dv (sdir i) (w n l) z) + ∑ l, S.c n k l z * w n l z)

/-- Every family solves the systems with its residual as the source. -/
theorem SystemSeq.solves_residual (S : SystemSeq U ι) (w : ℕ → ι → ST3 → ℂ) :
    S.Solves w (fun n k => S.residual w k n) := by
  intro n k z _
  unfold lowerTerms SystemSeq.residual
  ring

/-- The residual of the family differentiated once in a space direction. -/
theorem SystemSeq.residual_dv (hU : IsOpen U) (S : SystemSeq U ι) (W : ℕ → ι → ST3 → ℂ)
    (hW : ∀ n k, ContDiffOn ℝ ∞ (W n k) U) (i : Fin 3) (k : ι) (n : ℕ) {z : ST3} (hz : z ∈ U) :
    S.residual (fun n k => dv (sdir i) (W n k)) k n z =
      dv (sdir i) (S.residual W k n) z +
        (∑ j, ∑ l, dv (sdir i) (fun y => ((S.a n y j l : ℝ) : ℂ)) z *
          dv (sdir j) (dv (sdir l) (W n k)) z) +
        (∑ j, ∑ l, dv (sdir i) (S.b n j k l) z * dv (sdir j) (W n l) z) +
        ∑ l, dv (sdir i) (S.c n k l) z * W n l z := by
  have hWn := hW n
  have dW : ∀ l, DifferentiableAt ℝ (W n l) z :=
    fun l => differentiableAt_of_contDiffOn hU (hWn l) hz
  have dG : ∀ j l, DifferentiableAt ℝ (dv (sdir j) (W n l)) z :=
    fun j l => differentiableAt_of_contDiffOn hU (dv_contDiffOn hU (hWn l) _) hz
  have dP : ∀ j l, DifferentiableAt ℝ (dv (sdir j) (dv (sdir l) (W n k))) z :=
    fun j l => differentiableAt_of_contDiffOn hU
      (dv_contDiffOn hU (dv_contDiffOn hU (hWn k) _) _) hz
  have da : ∀ j l, DifferentiableAt ℝ (fun y => ((S.a n y j l : ℝ) : ℂ)) z :=
    fun j l => differentiableAt_of_contDiffOn hU (S.a_smooth n j l) hz
  have db : ∀ j l, DifferentiableAt ℝ (S.b n j k l) z :=
    fun j l => differentiableAt_of_contDiffOn hU (S.b_smooth n j k l) hz
  have dc : ∀ l, DifferentiableAt ℝ (S.c n k l) z :=
    fun l => differentiableAt_of_contDiffOn hU (S.c_smooth n k l) hz
  have dA : DifferentiableAt ℝ (dv tdir (W n k)) z :=
    differentiableAt_of_contDiffOn hU (dv_contDiffOn hU (hWn k) _) hz
  -- the four blocks of the residual
  have sB : ContDiffOn ℝ ∞ (fun y => ∑ j, ∑ l, ((S.a n y j l : ℝ) : ℂ) *
      dv (sdir j) (dv (sdir l) (W n k)) y) U :=
    ContDiffOn.sum fun j _ => ContDiffOn.sum fun l _ =>
      (S.a_smooth n j l).mul (dv_contDiffOn hU (dv_contDiffOn hU (hWn k) _) _)
  have sC : ContDiffOn ℝ ∞ (fun y => ∑ j, ∑ l, S.b n j k l y * dv (sdir j) (W n l) y) U :=
    ContDiffOn.sum fun j _ => ContDiffOn.sum fun l _ =>
      (S.b_smooth n j k l).mul (dv_contDiffOn hU (hWn l) _)
  have sD : ContDiffOn ℝ ∞ (fun y => ∑ l, S.c n k l y * W n l y) U :=
    ContDiffOn.sum fun l _ => (S.c_smooth n k l).mul (hWn l)
  have dB := differentiableAt_of_contDiffOn hU sB hz
  have dC := differentiableAt_of_contDiffOn hU sC hz
  have dD := differentiableAt_of_contDiffOn hU sD hz
  have eB : dv (sdir i) (fun y => ∑ j, ∑ l, ((S.a n y j l : ℝ) : ℂ) *
      dv (sdir j) (dv (sdir l) (W n k)) y) z =
      ∑ j, ∑ l, (dv (sdir i) (fun y => ((S.a n y j l : ℝ) : ℂ)) z *
        dv (sdir j) (dv (sdir l) (W n k)) z +
        ((S.a n z j l : ℝ) : ℂ) * dv (sdir i) (dv (sdir j) (dv (sdir l) (W n k))) z) := by
    refine (dv_sum Finset.univ (F := fun j y => ∑ l, ((S.a n y j l : ℝ) : ℂ) *
      dv (sdir j) (dv (sdir l) (W n k)) y) (fun j _ => ?_) (sdir i)).trans ?_
    · exact DifferentiableAt.fun_sum fun l _ => (da j l).mul (dP j l)
    · refine Finset.sum_congr rfl fun j _ => ?_
      refine (dv_sum Finset.univ (F := fun l y => ((S.a n y j l : ℝ) : ℂ) *
        dv (sdir j) (dv (sdir l) (W n k)) y) (fun l _ => (da j l).mul (dP j l))
        (sdir i)).trans ?_
      exact Finset.sum_congr rfl fun l _ => dv_mul (da j l) (dP j l) (sdir i)
  have eC : dv (sdir i) (fun y => ∑ j, ∑ l, S.b n j k l y * dv (sdir j) (W n l) y) z =
      ∑ j, ∑ l, (dv (sdir i) (S.b n j k l) z * dv (sdir j) (W n l) z +
        S.b n j k l z * dv (sdir i) (dv (sdir j) (W n l)) z) := by
    refine (dv_sum Finset.univ (F := fun j y => ∑ l, S.b n j k l y * dv (sdir j) (W n l) y)
      (fun j _ => ?_) (sdir i)).trans ?_
    · exact DifferentiableAt.fun_sum fun l _ => (db j l).mul (dG j l)
    · refine Finset.sum_congr rfl fun j _ => ?_
      refine (dv_sum Finset.univ (F := fun l y => S.b n j k l y * dv (sdir j) (W n l) y)
        (fun l _ => (db j l).mul (dG j l)) (sdir i)).trans ?_
      exact Finset.sum_congr rfl fun l _ => dv_mul (db j l) (dG j l) (sdir i)
  have eD : dv (sdir i) (fun y => ∑ l, S.c n k l y * W n l y) z =
      ∑ l, (dv (sdir i) (S.c n k l) z * W n l z + S.c n k l z * dv (sdir i) (W n l) z) := by
    refine (dv_sum Finset.univ (F := fun l y => S.c n k l y * W n l y)
      (fun l _ => (dc l).mul (dW l)) (sdir i)).trans ?_
    exact Finset.sum_congr rfl fun l _ => dv_mul (dc l) (dW l) (sdir i)
  have eR : dv (sdir i) (S.residual W k n) z =
      dv (sdir i) (dv tdir (W n k)) z -
        dv (sdir i) (fun y => ∑ j, ∑ l, ((S.a n y j l : ℝ) : ℂ) *
          dv (sdir j) (dv (sdir l) (W n k)) y) z -
        (dv (sdir i) (fun y => ∑ j, ∑ l, S.b n j k l y * dv (sdir j) (W n l) y) z +
          dv (sdir i) (fun y => ∑ l, S.c n k l y * W n l y) z) := by
    obtain ⟨A, hA⟩ : ∃ A : ST3 → ℂ, A = dv tdir (W n k) := ⟨_, rfl⟩
    obtain ⟨B, hB⟩ : ∃ B : ST3 → ℂ, B = fun y => ∑ j, ∑ l, ((S.a n y j l : ℝ) : ℂ) *
      dv (sdir j) (dv (sdir l) (W n k)) y := ⟨_, rfl⟩
    obtain ⟨C, hC⟩ : ∃ C : ST3 → ℂ, C = fun y => ∑ j, ∑ l, S.b n j k l y *
      dv (sdir j) (W n l) y := ⟨_, rfl⟩
    obtain ⟨D, hD⟩ : ∃ D : ST3 → ℂ, D = fun y => ∑ l, S.c n k l y * W n l y := ⟨_, rfl⟩
    have hres : S.residual W k n = fun y => A y - B y - (C y + D y) := by
      rw [hA, hB, hC, hD]
      rfl
    rw [← hA] at dA
    rw [← hB] at dB
    rw [← hC] at dC
    rw [← hD] at dD
    rw [← hA, ← hB, ← hC, ← hD]
    have dAB : DifferentiableAt ℝ (fun y => A y - B y) z := dA.sub dB
    have dCD : DifferentiableAt ℝ (fun y => C y + D y) z := dC.add dD
    rw [hres, dv_sub dAB dCD, dv_sub dA dB, dv_add dC dD]
  -- commutation of the derivatives
  have c1 : dv (sdir i) (dv tdir (W n k)) z = dv tdir (dv (sdir i) (W n k)) z :=
    dv_comm hU (hWn k) (sdir i) tdir hz
  have c2 : ∀ j l, dv (sdir i) (dv (sdir j) (dv (sdir l) (W n k))) z =
      dv (sdir j) (dv (sdir l) (dv (sdir i) (W n k))) z := fun j l =>
    (dv_comm hU (dv_contDiffOn hU (hWn k) (sdir l)) (sdir i) (sdir j) hz).trans
      (dv_congr hU (fun y hy => dv_comm hU (hWn k) (sdir i) (sdir l) hy) (sdir j) z hz)
  have c3 : ∀ j l, dv (sdir i) (dv (sdir j) (W n l)) z =
      dv (sdir j) (dv (sdir i) (W n l)) z := fun j l =>
    dv_comm hU (hWn l) (sdir i) (sdir j) hz
  rw [eR, eB, eC, eD]
  unfold SystemSeq.residual
  simp only [c1, c2, c3, Finset.sum_add_distrib]
  ring

/-- The family of the space derivatives of the functions along a list of directions. -/
def Dfam (β : List (Fin 3)) (u : ℕ → ι → ST3 → ℂ) : ℕ → ι → ST3 → ℂ :=
  fun n k => Dl (β.map sdir) (u n k)

/-- The residual of solutions of the homogeneous systems vanishes. -/
theorem SystemSeq.residual_nil (S : SystemSeq U ι) (u : ℕ → ι → ST3 → ℂ)
    (hsol : S.Solves u (fun _ _ _ => 0)) (k : ι) (n : ℕ) {z : ST3} (hz : z ∈ U) :
    S.residual (Dfam [] u) k n z = 0 := by
  have h := hsol n k z hz
  unfold lowerTerms at h
  change dv tdir (u n k) z - (∑ i, ∑ j, ((S.a n z i j : ℝ) : ℂ) *
      dv (sdir i) (dv (sdir j) (u n k)) z) -
    ((∑ i, ∑ l, S.b n i k l z * dv (sdir i) (u n l) z) + ∑ l, S.c n k l z * u n l z) = 0
  rw [h]
  ring

/-- The residual of the derivatives of order `|β|` of solutions of the homogeneous systems
lies in the class of order `|β| + 1`. -/
theorem SystemSeq.residual_gen (hU : IsOpen U) (S : SystemSeq U ι) (u : ℕ → ι → ST3 → ℂ)
    (hu : ∀ n k, ContDiffOn ℝ ∞ (u n k) U) (hsol : S.Solves u (fun _ _ _ => 0))
    (β : List (Fin 3)) : ∀ k, Gen U u (β.length + 1) (S.residual (Dfam β u) k) := by
  induction β with
  | nil =>
    intro k
    exact Gen.congr Gen.zero fun n z hz => S.residual_nil u hsol k n hz
  | cons i β ih =>
    intro k
    have hW : ∀ n k, ContDiffOn ℝ ∞ (Dfam β u n k) U := fun n k => Dl_contDiffOn hU (hu n k) _
    have g1 : Gen U u (β.length + 1 + 1) (fun n => dv (sdir i) (S.residual (Dfam β u) k n)) :=
      Gen.diff hU hu i (ih k)
    have g2 : Gen U u (β.length + 1 + 1) (fun n z => ∑ j : Fin 3, ∑ l : Fin 3,
        dv (sdir i) (fun y => ((S.a n y j l : ℝ) : ℂ)) z *
          Dl ((j :: l :: β).map sdir) (u n k) z) :=
      Gen.sum _ fun j _ => Gen.sum _ fun l _ =>
        Gen.term (fun n => dv (sdir i) (fun y => ((S.a n y j l : ℝ) : ℂ))) (j :: l :: β) k
          ((S.a_coef j l).diff hU (some i)) le_rfl
    have g3 : Gen U u (β.length + 1 + 1) (fun n z => ∑ j : Fin 3, ∑ l : ι,
        dv (sdir i) (S.b n j k l) z * Dl ((j :: β).map sdir) (u n l) z) :=
      Gen.sum _ fun j _ => Gen.sum _ fun l _ =>
        Gen.term (fun n => dv (sdir i) (S.b n j k l)) (j :: β) l
          ((S.b_coef j k l).diff hU (some i)) (Nat.le_succ _)
    have g4 : Gen U u (β.length + 1 + 1) (fun n z => ∑ l : ι,
        dv (sdir i) (S.c n k l) z * Dl (β.map sdir) (u n l) z) :=
      Gen.sum _ fun l _ =>
        Gen.term (fun n => dv (sdir i) (S.c n k l)) β l
          ((S.c_coef k l).diff hU (some i)) ((Nat.le_succ _).trans (Nat.le_succ _))
    refine Gen.congr (Gen.add (Gen.add (Gen.add g1 g2) g3) g4) fun n z hz => ?_
    exact S.residual_dv hU (Dfam β u) hW i k n hz

/-- One step of the ladder: the local estimate for the derivatives along `β`. -/
theorem SystemSeq.ladder_step (hU : IsOpen U) (S : SystemSeq U ι) (u : ℕ → ι → ST3 → ℂ)
    (hu : ∀ n k, ContDiffOn ℝ ∞ (u n k) U) (β : List (Fin 3))
    (h1 : ∀ k, LocL6 U (fun n => Dl (β.map sdir) (u n k)))
    (h2 : ∀ k, LocL6 U (S.residual (Dfam β u) k)) (k : ι) :
    LocL6 U (fun n => dv tdir (Dl (β.map sdir) (u n k))) ∧
      (∀ i, LocL6 U (fun n => Dl ((i :: β).map sdir) (u n k))) ∧
      ∀ i j, LocL6 U (fun n => Dl ((i :: j :: β).map sdir) (u n k)) :=
  S.local_Wsix hU (Dfam β u) (fun n k => S.residual (Dfam β u) k n)
    (fun n k => Dl_contDiffOn hU (hu n k) _) (S.solves_residual (Dfam β u)) h1 h2 k

/-- **All space derivatives of the solutions, and their time derivatives, are locally
bounded in `L⁶`.** -/
theorem SystemSeq.spatial_ladder (hU : IsOpen U) (S : SystemSeq U ι) (u : ℕ → ι → ST3 → ℂ)
    (hu : ∀ n k, ContDiffOn ℝ ∞ (u n k) U) (hsol : S.Solves u (fun _ _ _ => 0))
    (hub : ∀ k, LocBdd U (fun n => u n k)) (β : List (Fin 3)) (k : ι) :
    LocL6 U (fun n => Dl (β.map sdir) (u n k)) ∧
      LocL6 U (fun n => dv tdir (Dl (β.map sdir) (u n k))) := by
  have hP : ∀ m : ℕ,
      (∀ β : List (Fin 3), β.length ≤ m + 2 → ∀ k, LocL6 U (fun n => Dl (β.map sdir) (u n k))) ∧
      (∀ β : List (Fin 3), β.length ≤ m → ∀ k,
        LocL6 U (fun n => dv tdir (Dl (β.map sdir) (u n k)))) := by
    intro m
    induction m with
    | zero =>
      have h1 : ∀ k, LocL6 U (fun n => Dl (([] : List (Fin 3)).map sdir) (u n k)) :=
        fun k => (hub k).locL6 hU fun n => (hu n k).continuousOn
      have h2 : ∀ k, LocL6 U (S.residual (Dfam [] u) k) := fun k =>
        LocL6.zero.congr hU fun n z hz => S.residual_nil u hsol k n hz
      have hstep := fun k => S.ladder_step hU u hu [] h1 h2 k
      constructor
      · intro β hβ k
        match β, hβ with
        | [], _ => exact h1 k
        | [i], _ => exact (hstep k).2.1 i
        | [i, j], _ => exact (hstep k).2.2 i j
        | (_ :: _ :: _ :: _), h => simp at h
      · intro β hβ k
        have hβ0 : β = [] := List.length_eq_zero_iff.mp (by omega)
        rw [hβ0]
        exact (hstep k).1
    | succ m ih =>
      have hstep : ∀ β : List (Fin 3), β.length ≤ m + 1 → ∀ k,
          LocL6 U (fun n => dv tdir (Dl (β.map sdir) (u n k))) ∧
            (∀ i, LocL6 U (fun n => Dl ((i :: β).map sdir) (u n k))) ∧
            ∀ i j, LocL6 U (fun n => Dl ((i :: j :: β).map sdir) (u n k)) := by
        intro β hβ k
        refine S.ladder_step hU u hu β (fun k => ih.1 β (by omega) k) (fun k => ?_) k
        exact ((S.residual_gen hU u hu hsol β k).mono (by omega : β.length + 1 ≤ m + 2)).locL6 hU
          fun α l hα => ih.1 α hα l
      constructor
      · intro β hβ k
        match β, hβ with
        | [], _ => exact ih.1 [] (by simp) k
        | [i], _ => exact ih.1 [i] (by simp) k
        | (i :: j :: β'), h =>
          exact (hstep β' (by simp only [List.length_cons] at h; omega) k).2.2 i j
      · intro β hβ k
        exact (hstep β hβ k).1
  exact ⟨(hP β.length).1 β (by omega) k, (hP β.length).2 β le_rfl k⟩

end BryantVerification.ParabolicJets
