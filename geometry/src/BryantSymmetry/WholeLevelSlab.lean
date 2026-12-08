import Mathlib.Topology.Order.Compact
import Mathlib.Topology.Connected.Clopen
import Mathlib.Topology.Instances.Real.Lemmas
import Mathlib.Topology.Sets.Opens

noncomputable section
open Set
namespace BryantVerification.LevelTransfer

/-- A compact cross-section with no level points on its two boundary faces
captures the entire connected level, not merely one local piece. -/
theorem whole_level_in_slab
    {X Y : Type*} [TopologicalSpace X] [CompactSpace X]
    [TopologicalSpace Y] [T2Space Y]
    (O : TopologicalSpace.Opens (X × ℝ)) (e : O → Y)
    (he : Topology.IsOpenEmbedding e) (F : Y → ℝ) (hF : Continuous F)
    {a b c : ℝ} (hab : a < b)
    (hslab : ∀ x t, t ∈ Icc a b → (x,t) ∈ O)
    (ha : ∀ x, F (e ⟨(x,a),hslab x a ⟨le_rfl,hab.le⟩⟩) ≠ c)
    (hb : ∀ x, F (e ⟨(x,b),hslab x b ⟨hab.le,le_rfl⟩⟩) ≠ c)
    (hconn : IsPreconnected {y | F y = c})
    (hne : ∃ p : O, p.1.2 ∈ Ioo a b ∧ F (e p) = c) :
    {y | F y = c} ⊆ e '' {p : O | p.1.2 ∈ Ioo a b} := by
  let K : Set O := {p | p.1.2 ∈ Icc a b ∧ F (e p) = c}
  let incl : X × Icc a b → O := fun p => ⟨(p.1,p.2),hslab p.1 p.2 p.2.property⟩
  have hincl : Continuous incl :=
    (continuous_fst.prodMk (continuous_subtype_val.comp continuous_snd)).subtype_mk _
  have hcomp : IsCompact K := by
    have hr : range incl = {p : O | p.1.2 ∈ Icc a b} := by
      ext p
      constructor
      · rintro ⟨q,rfl⟩; exact q.2.property
      · intro hp; exact ⟨(p.1.1,⟨p.1.2,hp⟩),Subtype.ext rfl⟩
    have hh := isCompact_range hincl
    rw [hr] at hh
    exact hh.inter_right (isClosed_eq (hF.comp he.continuous) continuous_const)
  have hK : K = {p : O | p.1.2 ∈ Ioo a b ∧ F (e p) = c} := by
    ext p
    constructor
    · rintro ⟨hp,hpc⟩
      have hpA : p.1.2 ≠ a := by
        intro ht
        have heq : p = ⟨(p.1.1,a),hslab p.1.1 a ⟨le_rfl,hab.le⟩⟩ :=
          Subtype.ext (Prod.ext rfl ht)
        exact ha p.1.1 (by rw [← heq]; exact hpc)
      have hpB : p.1.2 ≠ b := by
        intro ht
        have heq : p = ⟨(p.1.1,b),hslab p.1.1 b ⟨hab.le,le_rfl⟩⟩ :=
          Subtype.ext (Prod.ext rfl ht)
        exact hb p.1.1 (by rw [← heq]; exact hpc)
      exact ⟨⟨lt_of_le_of_ne hp.1 hpA.symm,lt_of_le_of_ne hp.2 hpB⟩,hpc⟩
    · rintro ⟨hp,hpc⟩; exact ⟨⟨hp.1.le,hp.2.le⟩,hpc⟩
  let U : Set Y := e '' {p : O | p.1.2 ∈ Ioo a b}
  have hopen : IsOpen U := he.isOpenMap _
    (isOpen_Ioo.preimage (continuous_snd.comp continuous_subtype_val))
  have himage : e '' K = {y | F y = c} ∩ U := by
    rw [hK]
    ext y
    constructor
    · rintro ⟨p,⟨hp,hpc⟩,rfl⟩; exact ⟨hpc,⟨p,hp,rfl⟩⟩
    · rintro ⟨hy,p,hp,rfl⟩; exact ⟨p,⟨hp,hy⟩,rfl⟩
  have hclosed : IsClosed ({y | F y = c} ∩ U) := by
    rw [← himage]; exact (hcomp.image he.continuous).isClosed
  have hne' : ({y | F y = c} ∩ U).Nonempty := by
    obtain ⟨p,hp,hpc⟩ := hne
    exact ⟨e p,hpc,p,hp,rfl⟩
  intro y hy
  change y ∈ U
  by_contra hyn
  have hcover : {y | F y = c} ⊆ U ∪ ({y | F y = c} ∩ U)ᶜ := by
    intro z _
    by_cases hz : z ∈ U
    · exact Or.inl hz
    · exact Or.inr (fun hk => hz hk.2)
  obtain ⟨z,hzL,hzU,hzn⟩ := hconn U ({y | F y = c} ∩ U)ᶜ
    hopen hclosed.isOpen_compl hcover hne' ⟨y,hy,fun hk => hyn hk.2⟩
  exact hzn ⟨hzL,hzU⟩

end BryantVerification.LevelTransfer
