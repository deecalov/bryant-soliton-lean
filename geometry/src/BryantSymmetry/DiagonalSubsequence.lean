import BryantSymmetry.CGHChartGluing

/-! A diagonal subsequence for countably many properties.

`exists_common_subseq` gives one subsequence for finitely many properties. For countably many
the same hypotheses give a diagonal sequence: every property holds along a tail of it
(`exists_diagonal_subseq`, `exists_diagonal_subseq_countable`). `tendsto_reindex` transports a
limit along a sequence of indices to a reindexed sequence. -/
noncomputable section
set_option autoImplicit false
open Set Filter
open scoped Topology
namespace BryantVerification.VectorTransport

/-- Nested subsequences: the `j`-th one is a subsequence of the previous one chosen by `σ j`. -/
def nestedSeq (σ : ∀ (_ : ℕ) (μ : ℕ → ℕ), StrictMono μ → ℕ → ℕ)
    (hσ : ∀ j μ hμ, StrictMono (σ j μ hμ)) (j : ℕ) : {μ : ℕ → ℕ // StrictMono μ} :=
  Nat.rec (motive := fun _ => {μ : ℕ → ℕ // StrictMono μ})
    ⟨σ 0 id strictMono_id, hσ 0 id strictMono_id⟩
    (fun j s => ⟨s.1 ∘ σ (j+1) s.1 s.2, s.2.comp (hσ (j+1) s.1 s.2)⟩) j

/-- **A diagonal subsequence for a sequence of properties**, each stable under passing to a
further subsequence and attainable along a further subsequence of any increasing sequence:
there is one increasing sequence a tail of which has every property. -/
theorem exists_diagonal_subseq (P : ℕ → (ℕ → ℕ) → Prop)
    (hsub : ∀ j μ σ, StrictMono σ → P j μ → P j (μ ∘ σ))
    (hex : ∀ j, ∀ μ : ℕ → ℕ, StrictMono μ → ∃ σ : ℕ → ℕ, StrictMono σ ∧ P j (μ ∘ σ)) :
    ∃ μ : ℕ → ℕ, StrictMono μ ∧ ∀ j, ∃ m, P j (fun n => μ (n + m)) := by
  classical
  choose σ hσ hPσ using hex
  have hsucc : ∀ j n, (nestedSeq σ hσ (j+1)).1 n =
      (nestedSeq σ hσ j).1 (σ (j+1) (nestedSeq σ hσ j).1 (nestedSeq σ hσ j).2 n) :=
    fun j n => rfl
  have hP : ∀ j, P j (nestedSeq σ hσ j).1 := by
    intro j
    cases j with
    | zero => exact hPσ 0 id strictMono_id
    | succ j => exact hPσ (j+1) (nestedSeq σ hσ j).1 (nestedSeq σ hσ j).2
  have hA : ∀ j d, ∃ ρ : ℕ → ℕ, StrictMono ρ ∧
      ∀ n, (nestedSeq σ hσ (j+d)).1 n = (nestedSeq σ hσ j).1 (ρ n) := by
    intro j d
    induction d with
    | zero => exact ⟨id, strictMono_id, fun n => rfl⟩
    | succ d ih =>
      obtain ⟨ρ, hρ, he⟩ := ih
      refine ⟨ρ ∘ σ (j+d+1) (nestedSeq σ hσ (j+d)).1 (nestedSeq σ hσ (j+d)).2,
        hρ.comp (hσ _ _ _), fun n => ?_⟩
      exact (hsucc (j+d) n).trans (he _)
  have hμ : StrictMono (fun n => (nestedSeq σ hσ n).1 n) := by
    refine strictMono_nat_of_lt_succ fun n => ?_
    change (nestedSeq σ hσ n).1 n < (nestedSeq σ hσ (n+1)).1 (n+1)
    rw [hsucc]
    refine (nestedSeq σ hσ n).2 ?_
    exact lt_of_lt_of_le (Nat.lt_succ_self n)
      ((hσ (n+1) (nestedSeq σ hσ n).1 (nestedSeq σ hσ n).2).id_le (n+1))
  refine ⟨fun n => (nestedSeq σ hσ n).1 n, hμ, fun j => ⟨j, ?_⟩⟩
  choose ρ hρ hρe using hA j
  have hval : ∀ n, (nestedSeq σ hσ (n + j)).1 (n + j) = (nestedSeq σ hσ j).1 (ρ n (j + n)) := by
    intro n
    have h1 : n + j = j + n := Nat.add_comm n j
    rw [h1]
    exact hρe n (j + n)
  have heq : (fun n => (nestedSeq σ hσ (n + j)).1 (n + j)) =
      (nestedSeq σ hσ j).1 ∘ (fun n => ρ n (j + n)) := funext hval
  have hρ' : StrictMono (fun n => ρ n (j + n)) := by
    intro n n' hlt
    have h2 : (nestedSeq σ hσ (n + j)).1 (n + j) < (nestedSeq σ hσ (n' + j)).1 (n' + j) :=
      hμ (Nat.add_lt_add_right hlt j)
    rw [hval n, hval n'] at h2
    exact (nestedSeq σ hσ j).2.lt_iff_lt.mp h2
  change P j (fun n => (nestedSeq σ hσ (n + j)).1 (n + j))
  rw [heq]
  exact hsub j _ _ hρ' (hP j)

/-- **A diagonal subsequence for a countable family of properties.** -/
theorem exists_diagonal_subseq_countable {ι : Type*} {s : Set ι} (hs : s.Countable)
    (P : ι → (ℕ → ℕ) → Prop)
    (hsub : ∀ i μ σ, StrictMono σ → P i μ → P i (μ ∘ σ))
    (hex : ∀ i ∈ s, ∀ μ : ℕ → ℕ, StrictMono μ → ∃ σ : ℕ → ℕ, StrictMono σ ∧ P i (μ ∘ σ)) :
    ∃ μ : ℕ → ℕ, StrictMono μ ∧ ∀ i ∈ s, ∃ m, P i (fun n => μ (n + m)) := by
  rcases s.eq_empty_or_nonempty with rfl | hne
  · exact ⟨id, strictMono_id, fun i hi => by simp at hi⟩
  obtain ⟨en, he⟩ := hs.exists_eq_range hne
  have hmem : ∀ j, en j ∈ s := fun j => by
    rw [he]
    exact mem_range_self j
  obtain ⟨μ, hμ, H⟩ := exists_diagonal_subseq (fun j => P (en j)) (fun j => hsub (en j))
    (fun j => hex (en j) (hmem j))
  refine ⟨μ, hμ, fun i hi => ?_⟩
  rw [he] at hi
  obtain ⟨j, rfl⟩ := hi
  exact H j

/-- A limit along a sequence of indices passes to a reindexed sequence. -/
theorem tendsto_reindex {β : Type*} [TopologicalSpace β] (F : ℕ → β) {l : β}
    {σ σ' ρ : ℕ → ℕ} (hρ : Tendsto ρ atTop atTop) (h : ∀ n, σ' n = σ (ρ n))
    (hF : Tendsto (fun n => F (σ n)) atTop (𝓝 l)) :
    Tendsto (fun n => F (σ' n)) atTop (𝓝 l) :=
  (hF.comp hρ).congr fun n => (congrArg F (h n)).symm

/-- A tail of an increasing sequence of indices, read from a given index on, is increasing. -/
theorem strictMono_tail_sub {μ : ℕ → ℕ} (hμ : StrictMono μ) {m s : ℕ} (hs : s ≤ μ m) :
    StrictMono (fun n => μ (n + m) - s) := by
  intro n n' hlt
  have h1 : μ (n + m) < μ (n' + m) := hμ (Nat.add_lt_add_right hlt m)
  have h2 : μ m ≤ μ (n + m) := hμ.monotone (Nat.le_add_left m n)
  show μ (n + m) - s < μ (n' + m) - s
  omega

end BryantVerification.VectorTransport
