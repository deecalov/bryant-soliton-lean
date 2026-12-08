import Mathlib.MeasureTheory.Integral.Bochner.Set
import Mathlib.MeasureTheory.Constructions.BorelSpace.Order
import Mathlib.Topology.Order.Compact
import Mathlib.Analysis.Calculus.Deriv.Add
import BryantSymmetry.IncrementDerivative

/-!
The derivative in the level of an integral over sublevels, from a flux identity.

Let `F` be a continuous function with a compact sublevel `{F ≤ b}`, and let `N > 0` on
`{a ≤ F ≤ b}`. Suppose that for `a ≤ c ≤ c' ≤ b` the integral of `(F - c) L + Θ N` over
`{F ≤ c'}` minus the same integral over `{F ≤ c}` is `(c' - c)` times the integral of `L`
over `{F ≤ c'}`, for the pair `(Θ, L) = (1, L₁)` and for a pair `(Θ, LΘ)`. Then
`c ↦ ∫_{F ≤ c} Θ N` has the derivative `∫_{F ≤ c} LΘ` at every `c` in `(a, b)`.

In the application `N = |∇F|²` and `L = Θ ΔF + ⟨∇F, ∇Θ⟩`, and the hypothesis is the
divergence theorem for the field `(F - c) Θ ∇F` on the two sublevels.
-/

noncomputable section
open MeasureTheory Set Filter Topology

namespace BryantVerification.LevelGeometry

variable {X : Type*} [TopologicalSpace X] [MeasurableSpace X] [BorelSpace X]
  {μ : Measure X}

/-- The region between two levels. -/
def shell (F : X → ℝ) (c c' : ℝ) : Set X := {x | c < F x ∧ F x ≤ c'}

omit [TopologicalSpace X] [MeasurableSpace X] [BorelSpace X] in
theorem sublevel_union_shell {F : X → ℝ} {c c' : ℝ} (h : c ≤ c') :
    {x | F x ≤ c} ∪ shell F c c' = {x | F x ≤ c'} := by
  ext x
  constructor
  · rintro (h1 | h1)
    · exact le_trans h1 h
    · exact h1.2
  · intro h1
    by_cases h2 : F x ≤ c
    · exact Or.inl h2
    · exact Or.inr ⟨lt_of_not_ge h2, h1⟩

omit [TopologicalSpace X] [MeasurableSpace X] [BorelSpace X] in
theorem disjoint_sublevel_shell (F : X → ℝ) (c c' : ℝ) :
    Disjoint {x | F x ≤ c} (shell F c c') := by
  rw [Set.disjoint_left]
  intro x h1 h2
  exact absurd h1 (not_le.mpr h2.1)

theorem measurableSet_shell {F : X → ℝ} (hF : Continuous F) (c c' : ℝ) :
    MeasurableSet (shell F c c') :=
  (measurableSet_lt measurable_const hF.measurable).inter
    (measurableSet_le hF.measurable measurable_const)

variable [T2Space X] [IsFiniteMeasureOnCompacts μ]

/-- The increment of an integral over sublevels is the integral over the shell. -/
theorem sublevel_integral_sub {F h : X → ℝ} (hF : Continuous F) (hh : Continuous h)
    {c c' : ℝ} (hcc : c ≤ c') (hK : IsCompact {x | F x ≤ c'}) :
    (∫ x in {x | F x ≤ c'}, h x ∂μ) - ∫ x in {x | F x ≤ c}, h x ∂μ =
      ∫ x in shell F c c', h x ∂μ := by
  have hint : IntegrableOn h {x | F x ≤ c'} μ := hh.continuousOn.integrableOn_compact hK
  have hs : IntegrableOn h {x | F x ≤ c} μ := hint.mono_set (fun x hx => le_trans hx hcc)
  have ht : IntegrableOn h (shell F c c') μ := hint.mono_set (fun x hx => hx.2)
  have hu := setIntegral_union (disjoint_sublevel_shell F c c') (measurableSet_shell hF c c')
    hs ht
  rw [sublevel_union_shell hcc] at hu
  linarith

/-- Two integrands which agree between the levels `a'` and `b'` give integrals over sublevels
with the same derivative in the level. -/
theorem sublevel_integral_hasDerivAt_of_eq_on_band {F q p : X → ℝ} (hF : Continuous F)
    (hq : Continuous q) (hp : Continuous p) {a' b' : ℝ}
    (hcompact : IsCompact {x | F x ≤ b'})
    (heq : ∀ x, a' ≤ F x → F x ≤ b' → p x = q x) {c D : ℝ} (hac : a' < c) (hcb : c < b')
    (hd : HasDerivAt (fun c => ∫ x in {x | F x ≤ c}, p x ∂μ) D c) :
    HasDerivAt (fun c => ∫ x in {x | F x ≤ c}, q x ∂μ) D c := by
  have hKc (c₁ : ℝ) (hc₁ : c₁ ≤ b') : IsCompact {x | F x ≤ c₁} :=
    hcompact.of_isClosed_subset (isClosed_le hF continuous_const) (fun x hx => le_trans hx hc₁)
  set K : ℝ := (∫ x in {x | F x ≤ a'}, q x ∂μ) - ∫ x in {x | F x ≤ a'}, p x ∂μ with hK
  have hd' := hd.add_const K
  refine hd'.congr_of_eventuallyEq ?_
  filter_upwards [Ioo_mem_nhds hac hcb] with c₁ hc₁
  have h1 := sublevel_integral_sub (μ := μ) hF hq hc₁.1.le (hKc c₁ hc₁.2.le)
  have h2 := sublevel_integral_sub (μ := μ) hF hp hc₁.1.le (hKc c₁ hc₁.2.le)
  have h3 : ∫ x in shell F a' c₁, p x ∂μ = ∫ x in shell F a' c₁, q x ∂μ :=
    setIntegral_congr_fun (measurableSet_shell hF a' c₁)
      (fun x hx => heq x hx.1.le (le_trans hx.2 hc₁.2.le))
  change ∫ x in {x | F x ≤ c₁}, q x ∂μ = (∫ x in {x | F x ≤ c₁}, p x ∂μ) + K
  rw [hK]
  linarith

/-- The derivative in the level of an integral over sublevels, from a flux identity. -/
theorem sublevel_integral_hasDerivAt
    {F N Θ L₁ LΘ : X → ℝ} (hF : Continuous F) (hN : Continuous N) (hΘ : Continuous Θ)
    (hL₁ : Continuous L₁) (hLΘ : Continuous LΘ) {a b : ℝ}
    (hcompact : IsCompact {x | F x ≤ b})
    (hNpos : ∀ x, a ≤ F x → F x ≤ b → 0 < N x)
    (hflux₁ : ∀ c c', a ≤ c → c ≤ c' → c' ≤ b →
      (∫ x in {x | F x ≤ c'}, ((F x - c) * L₁ x + N x) ∂μ) -
        (∫ x in {x | F x ≤ c}, ((F x - c) * L₁ x + N x) ∂μ) =
        (c' - c) * ∫ x in {x | F x ≤ c'}, L₁ x ∂μ)
    (hfluxΘ : ∀ c c', a ≤ c → c ≤ c' → c' ≤ b →
      (∫ x in {x | F x ≤ c'}, ((F x - c) * LΘ x + Θ x * N x) ∂μ) -
        (∫ x in {x | F x ≤ c}, ((F x - c) * LΘ x + Θ x * N x) ∂μ) =
        (c' - c) * ∫ x in {x | F x ≤ c'}, LΘ x ∂μ)
    {c : ℝ} (hac : a < c) (hcb : c < b) :
    HasDerivAt (fun c => ∫ x in {x | F x ≤ c}, Θ x * N x ∂μ)
      (∫ x in {x | F x ≤ c}, LΘ x ∂μ) c := by
  classical
  -- compactness of the sublevels and finiteness of their measures
  have hKc (c' : ℝ) (hc' : c' ≤ b) : IsCompact {x | F x ≤ c'} :=
    hcompact.of_isClosed_subset (isClosed_le hF continuous_const) (fun x hx => le_trans hx hc')
  have hKfin : μ {x | F x ≤ b} < ⊤ := hcompact.measure_lt_top
  set V : ℝ := μ.real {x | F x ≤ b} with hV
  have hV0 : 0 ≤ V := measureReal_nonneg
  -- a positive lower bound of `N` between the levels
  have hKab : IsCompact {x | a ≤ F x ∧ F x ≤ b} :=
    hcompact.of_isClosed_subset
      ((isClosed_le continuous_const hF).inter (isClosed_le hF continuous_const))
      (fun x hx => hx.2)
  obtain ⟨δ, hδ, hNδ⟩ : ∃ δ : ℝ, 0 < δ ∧ ∀ x, a ≤ F x → F x ≤ b → δ ≤ N x := by
    by_cases hne : {x | a ≤ F x ∧ F x ≤ b}.Nonempty
    · obtain ⟨x₀, hx₀, hmin⟩ := hKab.exists_isMinOn hne hN.continuousOn
      exact ⟨N x₀, hNpos x₀ hx₀.1 hx₀.2, fun x h1 h2 => hmin ⟨h1, h2⟩⟩
    · refine ⟨1, one_pos, fun x h1 h2 => ?_⟩
      exact absurd ⟨x, h1, h2⟩ hne
  -- a common bound of `L₁` and `LΘ` on the sublevel
  obtain ⟨C₁, hC₁⟩ := hcompact.exists_bound_of_continuousOn hL₁.continuousOn
  obtain ⟨C₂, hC₂⟩ := hcompact.exists_bound_of_continuousOn hLΘ.continuousOn
  set S : ℝ := max (max C₁ C₂) 1 with hS
  have hS1 : 1 ≤ S := le_max_right _ _
  have hS0 : 0 < S := lt_of_lt_of_le one_pos hS1
  have hSL₁ (x : X) (hx : F x ≤ b) : |L₁ x| ≤ S :=
    (hC₁ x hx).trans ((le_max_left _ _).trans (le_max_left _ _))
  have hSLΘ (x : X) (hx : F x ≤ b) : |LΘ x| ≤ S :=
    (hC₂ x hx).trans ((le_max_right _ _).trans (le_max_left _ _))
  -- measures of shells
  have hshell_sub (c₁ c₂ : ℝ) (h2 : c₂ ≤ b) : shell F c₁ c₂ ⊆ {x | F x ≤ b} :=
    fun x hx => le_trans hx.2 h2
  have hshell_fin (c₁ c₂ : ℝ) (h2 : c₂ ≤ b) : μ (shell F c₁ c₂) < ⊤ :=
    lt_of_le_of_lt (measure_mono (hshell_sub c₁ c₂ h2)) hKfin
  have hshell_V (c₁ c₂ : ℝ) (h2 : c₂ ≤ b) : μ.real (shell F c₁ c₂) ≤ V :=
    measureReal_mono (hshell_sub c₁ c₂ h2) hKfin.ne
  have hint_shell {h : X → ℝ} (hh : Continuous h) (c₁ c₂ : ℝ) (h2 : c₂ ≤ b) :
      IntegrableOn h (shell F c₁ c₂) μ :=
    (hh.continuousOn.integrableOn_compact hcompact).mono_set (hshell_sub c₁ c₂ h2)
  -- the bound of `(F - c) L` on a shell
  have hprod {L : X → ℝ} (hL : ∀ x, F x ≤ b → |L x| ≤ S) (c₁ c₂ : ℝ) (h2 : c₂ ≤ b) (x : X)
      (hx : x ∈ shell F c₁ c₂) : |(F x - c₁) * L x| ≤ (c₂ - c₁) * S := by
    have h0 : 0 < F x - c₁ := sub_pos.mpr hx.1
    have h1 : F x - c₁ ≤ c₂ - c₁ := by linarith [hx.2]
    rw [abs_mul, abs_of_pos h0]
    exact mul_le_mul h1 (hL x (le_trans hx.2 h2)) (abs_nonneg _) (by linarith)
  -- the volume of a shell is at most a constant times its width
  have hvol (c₁ c₂ : ℝ) (h1 : a ≤ c₁) (h12 : c₁ ≤ c₂) (h2 : c₂ ≤ b) :
      μ.real (shell F c₁ c₂) ≤ 2 * S * V / δ * (c₂ - c₁) := by
    have hd : 0 ≤ c₂ - c₁ := sub_nonneg.mpr h12
    have hcont : Continuous fun x => (F x - c₁) * L₁ x + N x :=
      ((hF.sub continuous_const).mul hL₁).add hN
    have hflux := hflux₁ c₁ c₂ h1 h12 h2
    rw [sublevel_integral_sub hF hcont h12 (hKc c₂ h2)] at hflux
    have hlow : μ.real (shell F c₁ c₂) • (δ - (c₂ - c₁) * S) ≤
        ∫ x in shell F c₁ c₂, ((F x - c₁) * L₁ x + N x) ∂μ := by
      refine setIntegral_ge_of_const_le (measurableSet_shell hF c₁ c₂) (hshell_fin c₁ c₂ h2).ne
        (fun x hx => ?_) (hint_shell hcont c₁ c₂ h2)
      have hp := hprod hSL₁ c₁ c₂ h2 x hx
      have hNx := hNδ x (le_trans h1 hx.1.le) (le_trans hx.2 h2)
      have := (abs_le.mp hp).1
      linarith
    have hup : (c₂ - c₁) * ∫ x in {x | F x ≤ c₂}, L₁ x ∂μ ≤ (c₂ - c₁) * (S * V) := by
      refine mul_le_mul_of_nonneg_left ?_ hd
      have hb := norm_setIntegral_le_of_norm_le_const (μ := μ) (f := L₁) (C := S)
        (lt_of_le_of_lt (measure_mono (fun x hx => le_trans hx h2)) hKfin)
        (fun x hx => by rw [Real.norm_eq_abs]; exact hSL₁ x (le_trans hx h2))
      rw [Real.norm_eq_abs] at hb
      have hm : μ.real {x | F x ≤ c₂} ≤ V :=
        measureReal_mono (fun x hx => le_trans hx h2) hKfin.ne
      calc _ ≤ |∫ x in {x | F x ≤ c₂}, L₁ x ∂μ| := le_abs_self _
        _ ≤ S * μ.real {x | F x ≤ c₂} := hb
        _ ≤ S * V := mul_le_mul_of_nonneg_left hm hS0.le
    rw [smul_eq_mul] at hlow
    have hkey : μ.real (shell F c₁ c₂) * (δ - (c₂ - c₁) * S) ≤ (c₂ - c₁) * (S * V) := by
      rw [hflux] at hlow
      exact hlow.trans hup
    have hm0 : 0 ≤ μ.real (shell F c₁ c₂) := measureReal_nonneg
    have hmV := hshell_V c₁ c₂ h2
    rw [div_mul_eq_mul_div, le_div_iff₀ hδ]
    by_cases hsmall : (c₂ - c₁) * S ≤ δ / 2
    · nlinarith
    · have hbig : δ / 2 < (c₂ - c₁) * S := lt_of_not_ge hsmall
      nlinarith
  -- the increment bounds
  set L : ℝ := S * (2 * S * V / δ) with hLdef
  have hL0 : 0 ≤ L := by positivity
  refine hasDerivAt_of_increment_bound (B := fun c => ∫ x in {x | F x ≤ c}, Θ x * N x ∂μ)
    (J := fun c => ∫ x in {x | F x ≤ c}, LΘ x ∂μ) (a := a) (b := b) (L := L) hL0 ?_ ?_ hac hcb
  · intro c₁ c₂ h1 h12 h2
    have hd : 0 ≤ c₂ - c₁ := sub_nonneg.mpr h12
    have hcontΘ : Continuous fun x => Θ x * N x := hΘ.mul hN
    have hcont3 : Continuous fun x => (F x - c₁) * LΘ x := (hF.sub continuous_const).mul hLΘ
    have hcont : Continuous fun x => (F x - c₁) * LΘ x + Θ x * N x := hcont3.add hcontΘ
    have hflux := hfluxΘ c₁ c₂ h1.le h12 h2.le
    rw [sublevel_integral_sub hF hcont h12 (hKc c₂ h2.le)] at hflux
    have hB := sublevel_integral_sub (μ := μ) hF hcontΘ h12 (hKc c₂ h2.le)
    have hadd : ∫ x in shell F c₁ c₂, ((F x - c₁) * LΘ x + Θ x * N x) ∂μ =
        (∫ x in shell F c₁ c₂, (F x - c₁) * LΘ x ∂μ) + ∫ x in shell F c₁ c₂, Θ x * N x ∂μ :=
      integral_add (hint_shell hcont3 c₁ c₂ h2.le) (hint_shell hcontΘ c₁ c₂ h2.le)
    have hrem : (∫ x in {x | F x ≤ c₂}, Θ x * N x ∂μ) - (∫ x in {x | F x ≤ c₁}, Θ x * N x ∂μ) -
        (c₂ - c₁) * ∫ x in {x | F x ≤ c₂}, LΘ x ∂μ =
        -∫ x in shell F c₁ c₂, (F x - c₁) * LΘ x ∂μ := by
      rw [hB, ← hflux, hadd]
      ring
    have hb := norm_setIntegral_le_of_norm_le_const (μ := μ) (f := fun x => (F x - c₁) * LΘ x)
      (C := (c₂ - c₁) * S) (hshell_fin c₁ c₂ h2.le)
      (fun x hx => by rw [Real.norm_eq_abs]; exact hprod hSLΘ c₁ c₂ h2.le x hx)
    rw [Real.norm_eq_abs] at hb
    have hv := hvol c₁ c₂ h1.le h12 h2.le
    change |(∫ x in {x | F x ≤ c₂}, Θ x * N x ∂μ) - (∫ x in {x | F x ≤ c₁}, Θ x * N x ∂μ) -
      (c₂ - c₁) * ∫ x in {x | F x ≤ c₂}, LΘ x ∂μ| ≤ L * (c₂ - c₁) ^ 2
    rw [hrem, abs_neg]
    calc _ ≤ (c₂ - c₁) * S * μ.real (shell F c₁ c₂) := hb
      _ ≤ (c₂ - c₁) * S * (2 * S * V / δ * (c₂ - c₁)) :=
        mul_le_mul_of_nonneg_left hv (mul_nonneg hd hS0.le)
      _ = L * (c₂ - c₁) ^ 2 := by rw [hLdef]; ring
  · intro c₁ c₂ h1 h12 h2
    have hd : 0 ≤ c₂ - c₁ := sub_nonneg.mpr h12
    have hJ := sublevel_integral_sub (μ := μ) hF hLΘ h12 (hKc c₂ h2.le)
    have hb := norm_setIntegral_le_of_norm_le_const (μ := μ) (f := LΘ) (C := S)
      (hshell_fin c₁ c₂ h2.le)
      (fun x hx => by rw [Real.norm_eq_abs]; exact hSLΘ x (le_trans hx.2 h2.le))
    rw [Real.norm_eq_abs] at hb
    have hv := hvol c₁ c₂ h1.le h12 h2.le
    change |(∫ x in {x | F x ≤ c₂}, LΘ x ∂μ) - ∫ x in {x | F x ≤ c₁}, LΘ x ∂μ| ≤
      L * (c₂ - c₁)
    rw [hJ]
    calc _ ≤ S * μ.real (shell F c₁ c₂) := hb
      _ ≤ S * (2 * S * V / δ * (c₂ - c₁)) := mul_le_mul_of_nonneg_left hv hS0.le
      _ = L * (c₂ - c₁) := by rw [hLdef]; ring

end BryantVerification.LevelGeometry
