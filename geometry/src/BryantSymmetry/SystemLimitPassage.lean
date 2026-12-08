import BryantSymmetry.SystemSmoothSubsequence

/-! Passage to the limit in a sequence of parabolic systems.

`Dl_tendsto_of_cInf`: if a sequence of smooth functions on an open set of space-time
converges with all derivatives on compact sets (`MapCInfConvergenceOnCompacts`, the mode of
convergence of the subsequence of `SystemSeq.smooth_subsequence`), then all iterated
derivatives along fixed directions converge pointwise.

`system_limit_equation`: if the functions `u n k` solve at a point the systems

    ∂_t u_k = Σ a_ij ∂_i ∂_j u_k + Σ b_i,kl ∂_i u_l + Σ c_kl u_l

with coefficients `a n`, `b n`, `c n` whose values at the point converge, and `u n k`
converge to `v k` with all derivatives on compact sets, then `v` solves at the point the
system with the limit coefficients. Nothing is assumed about the coefficients besides the
convergence of their values at the point. -/
noncomputable section
set_option autoImplicit false
open MeasureTheory Set Filter
open scoped Topology ContDiff BigOperators
set_option maxHeartbeats 2000000
set_option backward.isDefEq.respectTransparency false

namespace BryantVerification.ParabolicJets
open BryantVerification.ParabolicLp DifferentialGeometry.CheegerGromovCompactness
local notation "E3" => EuclideanSpace ℝ (Fin 3)
local notation "ST3" => WithLp 2 (ℝ × E3)
local notation "M3" => Matrix (Fin 3) (Fin 3) ℝ
variable {U : Set ST3}

/-- The iterated derivatives of a difference of functions smooth on an open set. -/
theorem Dl_sub (hU : IsOpen U) {f g : ST3 → ℂ} (hf : ContDiffOn ℝ ∞ f U)
    (hg : ContDiffOn ℝ ∞ g U) (ℓ : List ST3) :
    ∀ z ∈ U, Dl ℓ (fun y => f y - g y) z = Dl ℓ f z - Dl ℓ g z := by
  induction ℓ with
  | nil => exact fun z _ => rfl
  | cons v ℓ ih =>
    intro z hz
    rw [Dl_cons, dv_congr hU ih v z hz]
    exact dv_sub (differentiableAt_of_contDiffOn hU (Dl_contDiffOn hU hf ℓ) hz)
      (differentiableAt_of_contDiffOn hU (Dl_contDiffOn hU hg ℓ) hz) v

/-- **Convergence with all derivatives on compact sets gives pointwise convergence of the
iterated derivatives along fixed directions.** -/
theorem Dl_tendsto_of_cInf (hU : IsOpen U) {F : ℕ → ST3 → ℂ} {a : ST3 → ℂ}
    (hF : ∀ n, ContDiffOn ℝ ∞ (F n) U) (ha : ContDiffOn ℝ ∞ a U)
    (hc : MapCInfConvergenceOnCompacts U F a) (ℓ : List ST3) {z : ST3} (hz : z ∈ U) :
    Tendsto (fun n => Dl ℓ (F n) z) atTop (𝓝 (Dl ℓ a z)) := by
  rw [Metric.tendsto_atTop]
  intro ε hε
  obtain ⟨c, hcdef⟩ : ∃ c : ℝ, c = ∏ i, ‖ℓ.get i‖ := ⟨_, rfl⟩
  have hc0 : 0 ≤ c := by
    rw [hcdef]
    exact Finset.prod_nonneg fun _ _ => norm_nonneg _
  obtain ⟨N, hN⟩ := hc {z} isCompact_singleton (Set.singleton_subset_iff.mpr hz) ℓ.length
    (ε / (2 * (c + 1))) (by positivity)
  refine ⟨N, fun n hn => ?_⟩
  have hd : ContDiffAt ℝ ∞ (fun y => F n y - a y) z :=
    ((hF n).sub ha).contDiffAt (hU.mem_nhds hz)
  have h1 := iteratedFDeriv_apply_eq_Dl ℓ.length hd ℓ.get
  rw [List.ofFn_get, Dl_sub hU (hF n) ha ℓ z hz] at h1
  rw [dist_eq_norm, ← h1]
  have h2 : ‖iteratedFDeriv ℝ ℓ.length (fun y => F n y - a y) z‖ ≤ ε / (2 * (c + 1)) :=
    hN n hn ℓ.length le_rfl z (Set.mem_singleton z)
  have hlt : c / (2 * (c + 1)) < 1 := by
    rw [div_lt_one (by positivity)]
    linarith
  calc ‖iteratedFDeriv ℝ ℓ.length (fun y => F n y - a y) z ℓ.get‖
      ≤ ‖iteratedFDeriv ℝ ℓ.length (fun y => F n y - a y) z‖ * ∏ i, ‖ℓ.get i‖ :=
        ContinuousMultilinearMap.le_opNorm _ _
    _ ≤ ε / (2 * (c + 1)) * c := by
        rw [← hcdef]
        exact mul_le_mul_of_nonneg_right h2 hc0
    _ = ε * (c / (2 * (c + 1))) := by ring
    _ < ε := mul_lt_of_lt_one_right hε hlt

variable {ι : Type*} [Fintype ι]

/-- **The limit of solutions of a sequence of systems solves the limit system.** -/
theorem system_limit_equation (hU : IsOpen U) (u : ℕ → ι → ST3 → ℂ) (v : ι → ST3 → ℂ)
    (hu : ∀ n k, ContDiffOn ℝ ∞ (u n k) U) (hv : ∀ k, ContDiffOn ℝ ∞ (v k) U)
    (hc : ∀ k, MapCInfConvergenceOnCompacts U (fun n => u n k) (v k))
    (a : ℕ → ST3 → M3) (b : ℕ → Fin 3 → ι → ι → ST3 → ℂ) (c : ℕ → ι → ι → ST3 → ℂ)
    (a' : ST3 → M3) (b' : Fin 3 → ι → ι → ST3 → ℂ) (c' : ι → ι → ST3 → ℂ)
    {z : ST3} (hz : z ∈ U)
    (ha : ∀ i j, Tendsto (fun n => a n z i j) atTop (𝓝 (a' z i j)))
    (hb : ∀ i k l, Tendsto (fun n => b n i k l z) atTop (𝓝 (b' i k l z)))
    (hcc : ∀ k l, Tendsto (fun n => c n k l z) atTop (𝓝 (c' k l z)))
    (heq : ∀ n k, dv tdir (u n k) z =
      (∑ i : Fin 3, ∑ j : Fin 3, ((a n z i j : ℝ) : ℂ) * dv (sdir i) (dv (sdir j) (u n k)) z) +
        (∑ i : Fin 3, ∑ l : ι, b n i k l z * dv (sdir i) (u n l) z) +
        ∑ l : ι, c n k l z * u n l z)
    (k : ι) :
    dv tdir (v k) z =
      (∑ i : Fin 3, ∑ j : Fin 3, ((a' z i j : ℝ) : ℂ) * dv (sdir i) (dv (sdir j) (v k)) z) +
        (∑ i : Fin 3, ∑ l : ι, b' i k l z * dv (sdir i) (v l) z) +
        ∑ l : ι, c' k l z * v l z := by
  have hT : Tendsto (fun n => dv tdir (u n k) z) atTop (𝓝 (dv tdir (v k) z)) :=
    Dl_tendsto_of_cInf hU (fun n => hu n k) (hv k) (hc k) [tdir] hz
  have h2 : ∀ i j : Fin 3, Tendsto (fun n => dv (sdir i) (dv (sdir j) (u n k)) z) atTop
      (𝓝 (dv (sdir i) (dv (sdir j) (v k)) z)) := fun i j =>
    Dl_tendsto_of_cInf hU (fun n => hu n k) (hv k) (hc k) [sdir i, sdir j] hz
  have h1 : ∀ (i : Fin 3) (l : ι), Tendsto (fun n => dv (sdir i) (u n l) z) atTop
      (𝓝 (dv (sdir i) (v l) z)) := fun i l =>
    Dl_tendsto_of_cInf hU (fun n => hu n l) (hv l) (hc l) [sdir i] hz
  have h0 : ∀ l : ι, Tendsto (fun n => u n l z) atTop (𝓝 (v l z)) := fun l =>
    Dl_tendsto_of_cInf hU (fun n => hu n l) (hv l) (hc l) [] hz
  have hA : ∀ i j : Fin 3, Tendsto (fun n => ((a n z i j : ℝ) : ℂ)) atTop
      (𝓝 ((a' z i j : ℝ) : ℂ)) := fun i j =>
    (Complex.continuous_ofReal.tendsto _).comp (ha i j)
  have hR : Tendsto (fun n =>
      (∑ i : Fin 3, ∑ j : Fin 3, ((a n z i j : ℝ) : ℂ) * dv (sdir i) (dv (sdir j) (u n k)) z) +
        (∑ i : Fin 3, ∑ l : ι, b n i k l z * dv (sdir i) (u n l) z) +
        ∑ l : ι, c n k l z * u n l z) atTop
      (𝓝 ((∑ i : Fin 3, ∑ j : Fin 3, ((a' z i j : ℝ) : ℂ) *
          dv (sdir i) (dv (sdir j) (v k)) z) +
        (∑ i : Fin 3, ∑ l : ι, b' i k l z * dv (sdir i) (v l) z) +
        ∑ l : ι, c' k l z * v l z)) :=
    ((tendsto_finsetSum _ fun i _ => tendsto_finsetSum _ fun j _ =>
        (hA i j).mul (h2 i j)).add
      (tendsto_finsetSum _ fun i _ => tendsto_finsetSum _ fun l _ =>
        (hb i k l).mul (h1 i l))).add
      (tendsto_finsetSum _ fun l _ => (hcc k l).mul (h0 l))
  exact tendsto_nhds_unique hT (hR.congr fun n => (heq n k).symm)

end BryantVerification.ParabolicJets
