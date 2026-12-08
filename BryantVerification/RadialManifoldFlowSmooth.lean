import Mathlib.Geometry.Manifold.ContMDiff.NormedSpace
import Mathlib.Topology.Connected.Clopen

/-! # Global smoothness of a manifold flow from common local smoothness

Only the flow law, time continuity, and locally constructed smooth maps near
time zero are used. No continuity in initial data is an additional hypothesis.
-/

namespace BryantVerification

open Set Filter Manifold
open scoped Topology Manifold ContDiff

set_option backward.isDefEq.respectTransparency false

variable {E H P : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]
  [TopologicalSpace H] {I : ModelWithCorners ℝ E H}
  [TopologicalSpace P] [ChartedSpace H P]

private theorem manifold_flow_propagate_smooth_endpoint
    {F : P → ℝ → P}
    (hadd : ∀ x s t, F x (t + s) = F (F x s) t)
    {x₀ : P} {s u ε : ℝ} {U : Set P} (hU : IsOpen U)
    (hloc : ContMDiffOn (I.prod 𝓘(ℝ, ℝ)) I ∞
      (fun z : P × ℝ => F z.1 z.2) (U ×ˢ Ioo (-ε) ε))
    (hs : ContMDiffAt I I ∞ (fun x => F x s) x₀)
    (hx : F x₀ s ∈ U) (ht : u - s ∈ Ioo (-ε) ε) :
    ContMDiffAt I I ∞ (fun x => F x u) x₀ := by
  have hlocal : ContMDiffAt (I.prod 𝓘(ℝ, ℝ)) I ∞
      (fun z : P × ℝ => F z.1 z.2) (F x₀ s, u - s) :=
    hloc.contMDiffAt ((hU.prod isOpen_Ioo).mem_nhds ⟨hx, ht⟩)
  have hc : ContMDiffAt I I ∞ (fun x => F (F x s) (u - s)) x₀ :=
    hlocal.comp x₀ (hs.prodMk contMDiffAt_const)
  apply hc.congr_of_eventuallyEq
  exact Eventually.of_forall fun x => by simpa only [sub_add_cancel] using hadd x s (u - s)

theorem manifold_flow_endpoint_contMDiffAt
    {F : P → ℝ → P} (hzero : ∀ x, F x 0 = x)
    (hadd : ∀ x s t, F x (t + s) = F (F x s) t)
    (hcont : ∀ x, Continuous (F x))
    (hlocal : ∀ p : P, ∃ U : Set P, IsOpen U ∧ p ∈ U ∧ ∃ ε > (0 : ℝ),
      ContMDiffOn (I.prod 𝓘(ℝ, ℝ)) I ∞
        (fun z : P × ℝ => F z.1 z.2) (U ×ˢ Ioo (-ε) ε))
    (x₀ : P) (T : ℝ) : ContMDiffAt I I ∞ (fun x => F x T) x₀ := by
  let S := {t : ℝ | ContMDiffAt I I ∞ (fun x => F x t) x₀}
  have hS0 : (0 : ℝ) ∈ S := by
    have heq : (fun x => F x 0) = id := funext hzero
    change ContMDiffAt I I ∞ (fun x => F x 0) x₀
    rw [heq]
    exact contMDiffAt_id
  have hopen : IsOpen S := by
    apply isOpen_iff_mem_nhds.mpr
    intro s hs
    obtain ⟨U, hU, hxU, ε, hε, hloc⟩ := hlocal (F x₀ s)
    filter_upwards [Ioo_mem_nhds (show s - ε < s by linarith)
      (show s < s + ε by linarith)] with u hu
    exact manifold_flow_propagate_smooth_endpoint hadd hU hloc hs hxU
      ⟨by linarith [hu.1], by linarith [hu.2]⟩
  have hclosed : IsClosed S := by
    apply isClosed_of_closure_subset
    intro t ht
    obtain ⟨U, hU, hxU, ε, hε, hloc⟩ := hlocal (F x₀ t)
    have htime : ∀ᶠ s in 𝓝 t, t - s ∈ Ioo (-ε) ε := by
      have hc : ContinuousAt (fun s : ℝ => t - s) t := continuousAt_const.sub continuousAt_id
      exact hc.eventually (Ioo_mem_nhds (by simpa only [sub_self] using neg_lt_zero.mpr hε)
        (by simpa only [sub_self] using hε))
    have hgood : ∀ᶠ s in 𝓝 t, F x₀ s ∈ U ∧ t - s ∈ Ioo (-ε) ε :=
      ((hcont x₀).continuousAt.eventually (hU.mem_nhds hxU)).and htime
    obtain ⟨s, hs, hxs, hst⟩ := ((mem_closure_iff_frequently.mp ht).and_eventually hgood).exists
    exact manifold_flow_propagate_smooth_endpoint hadd hU hloc hs hxs hst
  have hall := (show IsClopen S from ⟨hclosed, hopen⟩).eq_univ ⟨0, hS0⟩
  change T ∈ S
  rw [hall]
  trivial

theorem manifold_flow_contMDiff
    {F : P → ℝ → P} (hzero : ∀ x, F x 0 = x)
    (hadd : ∀ x s t, F x (t + s) = F (F x s) t)
    (hcont : ∀ x, Continuous (F x))
    (hlocal : ∀ p : P, ∃ U : Set P, IsOpen U ∧ p ∈ U ∧ ∃ ε > (0 : ℝ),
      ContMDiffOn (I.prod 𝓘(ℝ, ℝ)) I ∞
        (fun z : P × ℝ => F z.1 z.2) (U ×ˢ Ioo (-ε) ε)) :
    ContMDiff (I.prod 𝓘(ℝ, ℝ)) I ∞ (fun z : P × ℝ => F z.1 z.2) := by
  rintro ⟨x₀, T⟩
  have he := manifold_flow_endpoint_contMDiffAt hzero hadd hcont hlocal x₀ T
  obtain ⟨U, hU, hxU, ε, hε, hloc⟩ := hlocal (F x₀ T)
  have hlocalAt : ContMDiffAt (I.prod 𝓘(ℝ, ℝ)) I ∞
      (fun z : P × ℝ => F z.1 z.2) (F x₀ T, T - T) :=
    hloc.contMDiffAt ((hU.prod isOpen_Ioo).mem_nhds
      ⟨hxU, by simp only [sub_self, mem_Ioo]; constructor <;> linarith⟩)
  have hendpoint : ContMDiffAt (I.prod 𝓘(ℝ, ℝ)) I ∞
      (fun z : P × ℝ => F z.1 T) (x₀, T) :=
    ContMDiffAt.comp (f := Prod.fst) (g := fun x => F x T) (x₀, T) he contMDiffAt_fst
  have htime : ContMDiffAt (I.prod 𝓘(ℝ, ℝ)) 𝓘(ℝ, ℝ) ∞
      (fun z : P × ℝ => z.2 - T) (x₀, T) :=
    (contDiff_id.sub contDiff_const).contMDiff.contMDiffAt.comp (x₀, T) contMDiffAt_snd
  have hc : ContMDiffAt (I.prod 𝓘(ℝ, ℝ)) I ∞
      (fun z : P × ℝ => F (F z.1 T) (z.2 - T)) (x₀, T) :=
    hlocalAt.comp (x₀, T) (hendpoint.prodMk htime)
  apply hc.congr_of_eventuallyEq
  exact Eventually.of_forall fun z => by simpa only [sub_add_cancel] using hadd z.1 T (z.2 - T)

end BryantVerification
