import BryantSymmetry.HeatHessianLsix

noncomputable section
open MeasureTheory
open scoped ENNReal SchwartzMap
namespace BryantVerification.ParabolicLp

set_option maxHeartbeats 1600000
set_option backward.isDefEq.respectTransparency false
variable {X : Type*} [MeasurableSpace X] {mu : Measure X}

/-- The dense intersection domain retains the given Lp class and its actual
L2 integrability, so extension agrees with every original L2-Lp source. -/
abbrev lpLtwoDomain (p : ℝ≥0∞) [Fact (1 ≤ p)] : Submodule ℂ (Lp ℂ p mu) where
  carrier := {f | MemLp (fun x => f x) 2 mu}
  zero_mem' := (MemLp.zero : MemLp (0 : X → ℂ) 2 mu).ae_eq (Lp.coeFn_zero ℂ p mu).symm
  add_mem' hf hg := (hf.add hg).ae_eq (Lp.coeFn_add _ _).symm
  smul_mem' c f hf := (hf.const_smul c).ae_eq (Lp.coeFn_smul c f).symm

def lpLtwoMap (p : ℝ≥0∞) [Fact (1 ≤ p)] : lpLtwoDomain (mu := mu) p →ₗ[ℂ] Lp ℂ 2 mu where
  toFun f := f.property.toLp (fun x => f.val x)
  map_add' f g := by
    apply Lp.ext
    filter_upwards [(f + g).property.coeFn_toLp, f.property.coeFn_toLp, g.property.coeFn_toLp,
      Lp.coeFn_add f.val g.val, Lp.coeFn_add (f.property.toLp (fun x => f.val x))
        (g.property.toLp (fun x => g.val x))] with x hfg hf hg hin hout
    rw [hfg, hout]
    change (f.val + g.val) x = _
    rw [hin]
    change f.val x + g.val x =
      f.property.toLp (fun x => f.val x) x + g.property.toLp (fun x => g.val x) x
    rw [hf, hg]
  map_smul' c f := by
    apply Lp.ext
    filter_upwards [(c • f).property.coeFn_toLp, f.property.coeFn_toLp,
      Lp.coeFn_smul c f.val, Lp.coeFn_smul c (f.property.toLp (fun x => f.val x))]
      with x hcf hf hin hout
    simp only [RingHom.id_apply]
    rw [hcf, hout]
    change (c • f.val) x = _
    rw [hin]
    change c * f.val x = c * _
    rw [hf]

theorem lpLtwoMap_ae (p : ℝ≥0∞) [Fact (1 ≤ p)] (f : lpLtwoDomain (mu := mu) p) :
    lpLtwoMap p f =ᵐ[mu] fun x => f.val x := f.property.coeFn_toLp

theorem lpLtwoMap_Lp (p : ℝ≥0∞) [Fact (1 ≤ p)] (f : lpLtwoDomain (mu := mu) p) :
    eLpNorm (fun x => lpLtwoMap p f x) p mu = eLpNorm (fun x => f.val x) p mu :=
  eLpNorm_congr_ae (lpLtwoMap_ae p f)

section Euclidean
variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
  [FiniteDimensional ℝ E] [MeasurableSpace E] [BorelSpace E]

theorem lpLtwoDomain_dense (p : ℝ≥0∞) [Fact (1 ≤ p)] (hp : p ≠ ⊤) :
    DenseRange (lpLtwoDomain (mu := (volume : Measure E)) p).subtype := by
  have hd : Dense (Set.range (SchwartzMap.toLpCLM ℝ (E := E) ℂ p volume)) :=
    SchwartzMap.denseRange_toLpCLM hp
  apply hd.mono
  rintro _ ⟨g, rfl⟩
  have h2 : MemLp (fun x => (g.toLp p volume) x) 2 volume :=
    (g.memLp 2 volume).ae_eq (g.coeFn_toLp p volume).symm
  exact ⟨⟨g.toLp p volume, h2⟩, rfl⟩

end Euclidean
end BryantVerification.ParabolicLp
