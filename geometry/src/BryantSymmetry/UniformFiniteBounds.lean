import Mathlib.Analysis.Calculus.ContDiff.Basic
import Mathlib.Topology.MetricSpace.Bounded

noncomputable section
set_option autoImplicit false
open Filter Set
open scoped Topology BigOperators
namespace BryantVerification.ParabolicLp

theorem eventually_uniform_finite_bound {ι Z F : Type*} [Finite ι] [TopologicalSpace Z]
    [NormedAddCommGroup F] {Q : Set Z} (hQ : IsCompact Q)
    (f : ι → ℕ → Z → F) (g : ι → Z → F) (hg : ∀ i, ContinuousOn (g i) Q)
    (hconv : ∀ i, ∀ ε : ℝ, 0 < ε → ∀ᶠ n in atTop, ∀ z ∈ Q, ‖f i n z-g i z‖ ≤ ε) :
    ∃ C : ℝ, 0 < C ∧ ∀ᶠ n in atTop, ∀ i z, z ∈ Q → ‖f i n z‖ ≤ C := by
  classical
  let : Fintype ι := Fintype.ofFinite ι
  have hb (i : ι) : ∃ C : ℝ, 0 < C ∧ ∀ z ∈ Q, ‖g i z‖ ≤ C := by
    obtain ⟨C,hC⟩ := hQ.exists_bound_of_continuousOn (hg i)
    exact ⟨max 0 C+1, by positivity, fun z hz => (hC z hz).trans (by linarith [le_max_right 0 C])⟩
  choose C hC hB using hb
  have hsum : 0 ≤ ∑ i, C i := Finset.sum_nonneg (fun i _ => (hC i).le)
  refine ⟨2+∑ i, C i, by linarith, ?_⟩
  filter_upwards [eventually_all.mpr (fun i => hconv i 1 zero_lt_one)] with n hn
  intro i z hz
  have hs : C i ≤ ∑ i, C i := Finset.single_le_sum (fun i _ => (hC i).le) (Finset.mem_univ i)
  exact (norm_le_norm_sub_add _ _).trans ((add_le_add (hn i z hz) (hB i z hz)).trans (by linarith))

end BryantVerification.ParabolicLp
