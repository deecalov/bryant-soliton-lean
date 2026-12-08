import Mathlib.Topology.IsLocalHomeomorph
import Mathlib.Topology.Connected.Clopen
import Mathlib.Topology.Separation.Hausdorff

/-! # Global inversion from local regularity and a single distinguished fiber

No global inverse, injectivity or surjectivity is an input.  Closedness is
later obtained from growth of a geometric potential along the normal rays.
-/

namespace BryantVerification
namespace GlobalRadialChart

open Set Function Filter
open scoped Topology

variable {E M : Type*} [TopologicalSpace E] [TopologicalSpace M] [T2Space E]
variable {f : E → M}

omit [T2Space E] in
/-- The values having exactly one preimage form an open set for a closed
local homeomorphism. -/
theorem isOpen_singletonFiber (hl : IsLocalHomeomorph f) (hc : IsClosedMap f) :
    IsOpen {y : M | ∃! x : E, f x = y} := by
  classical
  apply isOpen_iff_mem_nhds.mpr
  rintro y ⟨x, hx, huniq⟩
  obtain ⟨e, he, hfe⟩ := hl x
  have hinj : InjOn f e.source := by simpa only [hfe] using e.injOn
  let V := f '' e.source ∩ (f '' e.sourceᶜ)ᶜ
  have hVo : IsOpen V :=
    (hl.isOpenMap _ e.open_source).inter (hc _ e.open_source.isClosed_compl).isOpen_compl
  have hy : y ∈ V := by
    refine ⟨⟨x, he, hx⟩, ?_⟩
    rintro ⟨z, hz, hzy⟩
    exact hz ((huniq z hzy) ▸ he)
  apply Filter.mem_of_superset (hVo.mem_nhds hy)
  rintro q ⟨⟨z, hz, hzq⟩, hq⟩
  refine ⟨z, hzq, fun w hw => hinj ?_ hz (hw.trans hzq.symm)⟩
  by_contra hws
  exact hq ⟨w, hws, hw⟩

/-- The values having two distinct preimages form an open set for any open
map with Hausdorff source. -/
theorem isOpen_multipleFiber (ho : IsOpenMap f) :
    IsOpen {y : M | ∃ x z : E, x ≠ z ∧ f x = y ∧ f z = y} := by
  apply isOpen_iff_mem_nhds.mpr
  rintro y ⟨x, z, hxz, hx, hz⟩
  obtain ⟨U, V, hU, hV, hxU, hzV, hUV⟩ := t2_separation hxz
  have hW : IsOpen (f '' U ∩ f '' V) := (ho _ hU).inter (ho _ hV)
  apply Filter.mem_of_superset (hW.mem_nhds ⟨⟨x, hxU, hx⟩, ⟨z, hzV, hz⟩⟩)
  rintro q ⟨⟨a, ha, haq⟩, ⟨b, hb, hbq⟩⟩
  refine ⟨a, b, ?_, haq, hbq⟩
  intro hab
  exact Set.disjoint_left.mp hUV ha (hab ▸ hb)

theorem isClosed_singletonFiber (hl : IsLocalHomeomorph f) (hc : IsClosedMap f) :
    IsClosed {y : M | ∃! x : E, f x = y} := by
  classical
  have heq : {y : M | ∃! x : E, f x = y}ᶜ =
      (range f)ᶜ ∪ {y : M | ∃ x z : E, x ≠ z ∧ f x = y ∧ f z = y} := by
    ext y
    constructor
    · intro h
      by_cases hy : y ∈ range f
      · right
        obtain ⟨x, hx⟩ := hy
        have hz : ∃ z, f z = y ∧ z ≠ x := by
          by_contra! hnone
          exact h ⟨x, hx, hnone⟩
        obtain ⟨z, hz, hzx⟩ := hz
        exact ⟨x, z, hzx.symm, hx, hz⟩
      · exact Or.inl hy
    · rintro (hy | ⟨x, z, hxz, hx, hz⟩) ⟨w, hw, huniq⟩
      · exact hy ⟨w, hw⟩
      · exact hxz ((huniq x hx).trans (huniq z hz).symm)
  rw [← isOpen_compl_iff, heq]
  exact (hc.isClosed_range.isOpen_compl).union (isOpen_multipleFiber hl.isOpenMap)

/-- A closed local homeomorphism onto a connected target has degree one
everywhere if just one fiber has one point. -/
theorem bijective_of_closed_localHomeomorph_singletonFiber [PreconnectedSpace M]
    (hl : IsLocalHomeomorph f) (hc : IsClosedMap f) {p : M}
    (hp : ∃! x : E, f x = p) : Bijective f := by
  have hall : ∀ y : M, ∃! x : E, f x = y := by
    have hs : IsClopen {y : M | ∃! x : E, f x = y} :=
      ⟨isClosed_singletonFiber hl hc, isOpen_singletonFiber hl hc⟩
    have heq := hs.eq_univ ⟨p, hp⟩
    intro y
    have hy : y ∈ {y : M | ∃! x : E, f x = y} := by rw [heq]; trivial
    exact hy
  constructor
  · intro x z hxz
    obtain ⟨w, _, hw⟩ := hall (f z)
    exact (hw x hxz).trans (hw z rfl).symm
  · intro y
    obtain ⟨x, hx, _⟩ := hall y
    exact ⟨x, hx⟩

noncomputable def homeomorphOfClosedLocalHomeomorph [PreconnectedSpace M]
    (hl : IsLocalHomeomorph f) (hc : IsClosedMap f) {p : M}
    (hp : ∃! x : E, f x = p) : E ≃ₜ M :=
  hl.toHomeomorphOfBijective (bijective_of_closed_localHomeomorph_singletonFiber hl hc hp)

end GlobalRadialChart
end BryantVerification
