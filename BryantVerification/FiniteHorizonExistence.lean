import BryantVerification.BryantFirstIntegral
import BryantVerification.GlobalContinuation

/-!
# Finite-horizon existence through a bounded clipped Bryant field

The original Bryant vector field is singular at `ξ = 0` and `h = 0`.  On a
positive compact phase box it is uniformly Lipschitz.  Here we retract the
whole phase space coordinatewise onto such a box.  The resulting vector field
is globally Lipschitz and bounded, so Mathlib's Picard--Lindelöf theorem gives
a solution on any prescribed finite interval.

The final theorem deliberately isolates the remaining viability statement:
if clipped solutions do not leave the box, the constructed curve is an exact
solution of the original Bryant equation on the complete interval.
-/

namespace BryantVerification

open Set
open scoped NNReal

/-- The real-valued form of the metric projection onto a closed interval. -/
noncomputable def clipReal (a b : ℝ) (hab : a ≤ b) (x : ℝ) : ℝ :=
  (Set.projIcc a b hab x : ℝ)

theorem clipReal_mem (a b : ℝ) (hab : a ≤ b) (x : ℝ) :
    clipReal a b hab x ∈ Icc a b := by
  exact (Set.projIcc a b hab x).property

theorem clipReal_of_mem {a b x : ℝ} (hab : a ≤ b) (hx : x ∈ Icc a b) :
    clipReal a b hab x = x := by
  exact congrArg Subtype.val (Set.projIcc_of_mem hab hx)

theorem clipReal_lipschitz (a b : ℝ) (hab : a ≤ b) :
    LipschitzWith 1 (clipReal a b hab) := by
  unfold clipReal
  simpa [Function.comp_def] using
    (LipschitzWith.subtype_val (Icc a b)).comp
      (LipschitzWith.projIcc hab)

/-- Coordinatewise retraction of phase space onto a positive Bryant box. -/
noncomputable def clipBryantPhase
    (δ T η H P : ℝ) (hδT : δ ≤ T) (hηH : η ≤ H) (hP : 0 ≤ P) :
    BryantPhaseSpace → BryantPhaseSpace :=
  fun x ↦
    (clipReal δ T hδT x.1,
      clipReal η H hηH x.2.1,
      clipReal (-P) P (by linarith) x.2.2)

theorem clipBryantPhase_mem
    (δ T η H P : ℝ) (hδT : δ ≤ T) (hηH : η ≤ H) (hP : 0 ≤ P)
    (x : BryantPhaseSpace) :
    clipBryantPhase δ T η H P hδT hηH hP x ∈
      positiveBryantBox δ T η H P := by
  exact ⟨clipReal_mem δ T hδT x.1,
    ⟨clipReal_mem η H hηH x.2.1,
      clipReal_mem (-P) P (by linarith) x.2.2⟩⟩

theorem clipBryantPhase_of_mem
    {δ T η H P : ℝ} (hδT : δ ≤ T) (hηH : η ≤ H) (hP : 0 ≤ P)
    {x : BryantPhaseSpace} (hx : x ∈ positiveBryantBox δ T η H P) :
    clipBryantPhase δ T η H P hδT hηH hP x = x := by
  apply Prod.ext
  · exact clipReal_of_mem hδT hx.1
  · apply Prod.ext
    · exact clipReal_of_mem hηH hx.2.1
    · exact clipReal_of_mem (by linarith) hx.2.2

theorem clipBryantPhase_lipschitz
    (δ T η H P : ℝ) (hδT : δ ≤ T) (hηH : η ≤ H) (hP : 0 ≤ P) :
    LipschitzWith 1 (clipBryantPhase δ T η H P hδT hηH hP) := by
  have hfst : LipschitzWith 1 (fun x : BryantPhaseSpace ↦ x.1) :=
    LipschitzWith.prod_fst
  have hsndfst : LipschitzWith 1 (fun x : BryantPhaseSpace ↦ x.2.1) := by
    simpa [Function.comp_def] using
      (LipschitzWith.prod_fst.comp LipschitzWith.prod_snd :
        LipschitzWith (1 * 1) (Prod.fst ∘ Prod.snd))
  have hsndsnd : LipschitzWith 1 (fun x : BryantPhaseSpace ↦ x.2.2) := by
    simpa [Function.comp_def] using
      (LipschitzWith.prod_snd.comp LipschitzWith.prod_snd :
        LipschitzWith (1 * 1) (Prod.snd ∘ Prod.snd))
  have hξ : LipschitzWith 1
      (fun x : BryantPhaseSpace ↦ clipReal δ T hδT x.1) := by
    simpa [Function.comp_def] using (clipReal_lipschitz δ T hδT).comp hfst
  have hh : LipschitzWith 1
      (fun x : BryantPhaseSpace ↦ clipReal η H hηH x.2.1) := by
    simpa [Function.comp_def] using (clipReal_lipschitz η H hηH).comp hsndfst
  have hp : LipschitzWith 1
      (fun x : BryantPhaseSpace ↦ clipReal (-P) P (by linarith) x.2.2) := by
    simpa [Function.comp_def] using
      (clipReal_lipschitz (-P) P (by linarith)).comp hsndsnd
  unfold clipBryantPhase
  simpa using hξ.prodMk (hh.prodMk hp)

/-- The globally defined field obtained by evaluating the Bryant field at the
coordinatewise clipped phase point. -/
noncomputable def clippedBryantVectorField
    (n δ T η H P : ℝ) (hδT : δ ≤ T) (hηH : η ≤ H) (hP : 0 ≤ P) :
    BryantPhaseSpace → BryantPhaseSpace :=
  fun x ↦ bryantVectorField n
    (clipBryantPhase δ T η H P hδT hηH hP x)

@[simp] theorem clippedBryantVectorField_fst
    (n δ T η H P : ℝ) (hδT : δ ≤ T) (hηH : η ≤ H) (hP : 0 ≤ P)
    (x : BryantPhaseSpace) :
    (clippedBryantVectorField n δ T η H P hδT hηH hP x).1 = 1 := by
  rfl

theorem clippedBryantVectorField_eq_of_mem
    {n δ T η H P : ℝ} (hδT : δ ≤ T) (hηH : η ≤ H) (hP : 0 ≤ P)
    {x : BryantPhaseSpace} (hx : x ∈ positiveBryantBox δ T η H P) :
    clippedBryantVectorField n δ T η H P hδT hηH hP x =
      bryantVectorField n x := by
  simp [clippedBryantVectorField,
    clipBryantPhase_of_mem hδT hηH hP hx]

/-- The clipped field is globally Lipschitz and globally bounded. -/
theorem clippedBryantVectorField_exists_lipschitz_bound
    (n δ T η H P : ℝ)
    (hδ : 0 < δ) (hδT : δ ≤ T) (hη : 0 < η) (hηH : η ≤ H) (hP : 0 ≤ P) :
    ∃ K L : ℝ≥0,
      LipschitzWith K
        (clippedBryantVectorField n δ T η H P hδT hηH hP) ∧
      ∀ x, ‖clippedBryantVectorField n δ T η H P hδT hηH hP x‖₊ ≤ L := by
  let S := positiveBryantBox δ T η H P
  let v := bryantVectorField n
  let c := clipBryantPhase δ T η H P hδT hηH hP
  obtain ⟨K, hvLip⟩ :=
    bryantVectorField_lipschitzOn_positiveBox n δ T η H P hδ hη
  have hcLip : LipschitzWith 1 c :=
    clipBryantPhase_lipschitz δ T η H P hδT hηH hP
  have hcMaps : MapsTo c Set.univ S := by
    intro x _
    exact clipBryantPhase_mem δ T η H P hδT hηH hP x
  have hglobalLip : LipschitzWith K (v ∘ c) := by
    rw [← lipschitzOnWith_univ]
    simpa using hvLip.comp hcLip.lipschitzOnWith hcMaps
  have hSnonempty : S.Nonempty := by
    refine ⟨(δ, η, -P), ?_⟩
    exact ⟨⟨le_rfl, hδT⟩, ⟨⟨le_rfl, hηH⟩, ⟨le_rfl, by linarith⟩⟩⟩
  have hvCont : ContinuousOn v S :=
    (bryantVectorField_contDiffOn_positiveBox n δ T η H P hδ hη).continuousOn
  have hvNormCont : ContinuousOn (fun x ↦ ‖v x‖₊) S := hvCont.nnnorm
  obtain ⟨xm, hxm, hmax⟩ :=
    (positiveBryantBox_compact δ T η H P).exists_isMaxOn hSnonempty hvNormCont
  let L : ℝ≥0 := ‖v xm‖₊
  refine ⟨K, L, ?_, ?_⟩
  · unfold clippedBryantVectorField
    simpa [v, c, Function.comp_def] using hglobalLip
  · intro x
    change ‖v (c x)‖₊ ≤ L
    exact hmax (hcMaps trivial)

/-- Mathlib constructs a clipped solution on every prescribed finite
interval.  No local-time iteration or maximal-solution API is needed. -/
theorem clippedBryantPhase_exists_on_Icc
    (n δ T η H P : ℝ)
    (hδ : 0 < δ) (hδT : δ ≤ T) (hη : 0 < η) (hηH : η ≤ H) (hP : 0 ≤ P)
    (xδ : BryantPhaseSpace) :
    ∃ α : ℝ → BryantPhaseSpace,
      α δ = xδ ∧
      ∀ t ∈ Icc δ T,
        HasDerivWithinAt α
          (clippedBryantVectorField n δ T η H P hδT hηH hP (α t))
          (Icc δ T) t := by
  obtain ⟨K, L, hLip, hBound⟩ :=
    clippedBryantVectorField_exists_lipschitz_bound
      n δ T η H P hδ hδT hη hηH hP
  let t₀ : Icc δ T := ⟨δ, left_mem_Icc.mpr hδT⟩
  let D : ℝ≥0 := ⟨T - δ, sub_nonneg.mpr hδT⟩
  let a : ℝ≥0 := L * D
  have hPL : IsPicardLindelof
      (fun _ : ℝ ↦ clippedBryantVectorField n δ T η H P hδT hηH hP)
      t₀ xδ a 0 L K := by
    refine
      { lipschitzOnWith := ?_
        continuousOn := ?_
        norm_le := ?_
        mul_max_le := ?_ }
    · intro _ _
      exact hLip.lipschitzOnWith
    · intro _ _
      exact continuousOn_const
    · intro _ _ x _
      exact_mod_cast hBound x
    · simp [t₀, a, D, max_eq_left (sub_nonneg.mpr hδT)]
      rfl
  simpa [t₀] using hPL.exists_eq_forall_mem_Icc_hasDerivWithinAt₀

/-- The first phase coordinate of every clipped solution is the independent
variable itself, provided it is initialized by `ξ(δ)=δ`. -/
theorem clippedBryantPhase_time_eq
    {n δ T η H P : ℝ}
    (hδT : δ < T) (hηH : η ≤ H) (hP : 0 ≤ P)
    {xδ : BryantPhaseSpace} {α : ℝ → BryantPhaseSpace}
    (hxδ : xδ.1 = δ) (hαδ : α δ = xδ)
    (hα : ∀ t ∈ Icc δ T,
      HasDerivWithinAt α
        (clippedBryantVectorField n δ T η H P hδT.le hηH hP (α t))
        (Icc δ T) t) :
    ∀ t ∈ Icc δ T, (α t).1 = t := by
  let ξα : ℝ → ℝ := fun t ↦ (α t).1
  have hξDeriv : ∀ t ∈ Icc δ T, HasDerivWithinAt ξα 1 (Icc δ T) t := by
    intro t ht
    have hf := (hα t ht).hasFDerivWithinAt.fst.hasDerivWithinAt
    simpa [ξα] using hf
  have hξDiff : DifferentiableOn ℝ ξα (Icc δ T) := by
    intro t ht
    exact (hξDeriv t ht).differentiableWithinAt
  have hIdDiff : DifferentiableOn ℝ id (Icc δ T) :=
    differentiable_id.differentiableOn
  have hud : UniqueDiffOn ℝ (Icc δ T) := uniqueDiffOn_Icc hδT
  have hFDerivEq : Set.EqOn
      (fderivWithin ℝ ξα (Icc δ T))
      (fderivWithin ℝ id (Icc δ T)) (Icc δ T) := by
    intro t ht
    have hut := hud t ht
    rw [(hξDeriv t ht).hasFDerivWithinAt.fderivWithin hut,
      (hasDerivAt_id t).hasDerivWithinAt.hasFDerivWithinAt.fderivWithin hut]
  have hinitial : ξα δ = id δ := by
    simp [ξα, hαδ, hxδ]
  exact (convex_Icc δ T).eqOn_of_fderivWithin_eq
    hξDiff hIdDiff hud hFDerivEq (left_mem_Icc.mpr hδT.le) hinitial

/-- A physical point on the unit first-integral level lies in the canonical
finite-horizon box.  This is the algebraic input to the no-exit argument. -/
theorem unitFirstIntegral_phase_mem_finiteHorizonBox
    {n δ t T h p : ℝ}
    (hn : 3 ≤ n) (hδt : δ ≤ t) (htT : t ≤ T) (ht : 0 < t)
    (hh : 0 < h) (hh1 : h ≤ 1) (hp : p ≤ 0)
    (hI : bryantFirstIntegral n t h p = 1) :
    (t, h, p) ∈ positiveBryantBox δ T (1 / (T + 2)) 1
      ((n - 2) ^ 2 / (2 * (n - 1))) := by
  have hbox := bryantFirstIntegral_one_finiteHorizonBox
    hn ht htT hh hh1 hp hI
  exact ⟨⟨hδt, htT⟩, ⟨⟨hbox.1, hbox.2.1⟩, abs_le.mp hbox.2.2⟩⟩

theorem unitFirstIntegral_slopeBound_nonneg {n : ℝ} (hn : 3 ≤ n) :
    0 ≤ (n - 2) ^ 2 / (2 * (n - 1)) := by
  exact div_nonneg (sq_nonneg _) (by linarith)

/-- The single remaining premise in the clipped construction: every clipped
solution starting from the chosen state stays in the retraction box. -/
def BryantClippedNoExit
    (n δ T η H P : ℝ) (hδT : δ ≤ T) (hηH : η ≤ H) (hP : 0 ≤ P)
    (xδ : BryantPhaseSpace) : Prop :=
  ∀ α : ℝ → BryantPhaseSpace,
    α δ = xδ →
    (∀ t ∈ Icc δ T,
      HasDerivWithinAt α
        (clippedBryantVectorField n δ T η H P hδT hηH hP (α t))
        (Icc δ T) t) →
    ∀ t ∈ Icc δ T, α t ∈ positiveBryantBox δ T η H P

/-- A more analytic formulation of the missing viability step for the
canonical box: the physical signs persist and the normalized first integral
stays equal to one.  Time synchronization is already a theorem above.  The
first-integral bounds then turn this premise into `BryantClippedNoExit`. -/
def BryantClippedPreservesUnitPhase
    (n δ T : ℝ)
    (hδT : δ ≤ T) (hη1 : 1 / (T + 2) ≤ 1)
    (hP : 0 ≤ (n - 2) ^ 2 / (2 * (n - 1)))
    (xδ : BryantPhaseSpace) : Prop :=
  ∀ α : ℝ → BryantPhaseSpace,
    α δ = xδ →
    (∀ t ∈ Icc δ T,
      HasDerivWithinAt α
        (clippedBryantVectorField n δ T (1 / (T + 2)) 1
          ((n - 2) ^ 2 / (2 * (n - 1))) hδT hη1 hP (α t))
        (Icc δ T) t) →
    ∀ t ∈ Icc δ T,
      0 < (α t).2.1 ∧ (α t).2.1 ≤ 1 ∧
      (α t).2.2 ≤ 0 ∧
      bryantFirstIntegral n t (α t).2.1 (α t).2.2 = 1

/-- Finite-horizon exact existence, conditional only on the explicit no-exit
property for the bounded clipped problem. -/
theorem bryantPhase_exists_on_Icc_of_clipped_noExit
    (n δ T η H P : ℝ)
    (hδ : 0 < δ) (hδT : δ ≤ T) (hη : 0 < η) (hηH : η ≤ H) (hP : 0 ≤ P)
    (xδ : BryantPhaseSpace)
    (hnoExit : BryantClippedNoExit n δ T η H P hδT hηH hP xδ) :
    ∃ α : ℝ → BryantPhaseSpace,
      α δ = xδ ∧
      (∀ t ∈ Icc δ T, α t ∈ positiveBryantBox δ T η H P) ∧
      ∀ t ∈ Icc δ T,
        HasDerivWithinAt α (bryantVectorField n (α t)) (Icc δ T) t := by
  obtain ⟨α, hαδ, hα⟩ :=
    clippedBryantPhase_exists_on_Icc n δ T η H P hδ hδT hη hηH hP xδ
  have hstay := hnoExit α hαδ hα
  refine ⟨α, hαδ, hstay, ?_⟩
  intro t ht
  simpa [clippedBryantVectorField_eq_of_mem hδT hηH hP (hstay t ht)] using
    hα t ht

/-- The canonical unit-first-integral specialization.  The only unproved
input is viability of this explicit box for the clipped flow. -/
theorem bryantPhase_exists_on_unitFirstIntegralBox_of_noExit
    {n δ T : ℝ} (hn : 3 ≤ n) (hδ : 0 < δ) (hδT : δ ≤ T)
    (xδ : BryantPhaseSpace)
    (hnoExit : BryantClippedNoExit n δ T (1 / (T + 2)) 1
      ((n - 2) ^ 2 / (2 * (n - 1))) hδT
      (by
        apply (div_le_iff₀ (by linarith : 0 < T + 2)).2
        linarith)
      (unitFirstIntegral_slopeBound_nonneg hn) xδ) :
    ∃ α : ℝ → BryantPhaseSpace,
      α δ = xδ ∧
      (∀ t ∈ Icc δ T,
        α t ∈ positiveBryantBox δ T (1 / (T + 2)) 1
          ((n - 2) ^ 2 / (2 * (n - 1)))) ∧
      ∀ t ∈ Icc δ T,
        HasDerivWithinAt α (bryantVectorField n (α t)) (Icc δ T) t := by
  have hT : 0 < T := hδ.trans_le hδT
  have hη : 0 < 1 / (T + 2) := by positivity
  have hη1 : 1 / (T + 2) ≤ 1 := by
    apply (div_le_iff₀ (by linarith : 0 < T + 2)).2
    linarith
  have hP : 0 ≤ (n - 2) ^ 2 / (2 * (n - 1)) :=
    unitFirstIntegral_slopeBound_nonneg hn
  exact bryantPhase_exists_on_Icc_of_clipped_noExit
    n δ T (1 / (T + 2)) 1 ((n - 2) ^ 2 / (2 * (n - 1)))
      hδ hδT hη hη1 hP xδ hnoExit

/-- Finite-horizon exact existence from the precise first-crossing invariant.
This replaces the geometric no-exit premise by the physical signs and the
unit first-integral statement from which box membership follows algebraically.
-/
theorem bryantPhase_exists_on_unitFirstIntegralBox_of_physicalInvariant
    {n δ T : ℝ} (hn : 3 ≤ n) (hδ : 0 < δ) (hδT : δ < T)
    (xδ : BryantPhaseSpace)
    (hxδ : xδ.1 = δ)
    (hphysical : BryantClippedPreservesUnitPhase n δ T hδT.le
      (by
        apply (div_le_iff₀ (by linarith : 0 < T + 2)).2
        linarith)
      (unitFirstIntegral_slopeBound_nonneg hn) xδ) :
    ∃ α : ℝ → BryantPhaseSpace,
      α δ = xδ ∧
      (∀ t ∈ Icc δ T,
        α t ∈ positiveBryantBox δ T (1 / (T + 2)) 1
          ((n - 2) ^ 2 / (2 * (n - 1)))) ∧
      ∀ t ∈ Icc δ T,
        HasDerivWithinAt α (bryantVectorField n (α t)) (Icc δ T) t := by
  have hT : 0 < T := hδ.trans hδT
  have hη : 0 < 1 / (T + 2) := by positivity
  have hη1 : 1 / (T + 2) ≤ 1 := by
    apply (div_le_iff₀ (by linarith : 0 < T + 2)).2
    linarith
  have hP : 0 ≤ (n - 2) ^ 2 / (2 * (n - 1)) :=
    unitFirstIntegral_slopeBound_nonneg hn
  obtain ⟨α, hαδ, hα⟩ := clippedBryantPhase_exists_on_Icc
    n δ T (1 / (T + 2)) 1 ((n - 2) ^ 2 / (2 * (n - 1)))
      hδ hδT.le hη hη1 hP xδ
  have hphase := hphysical α hαδ hα
  have htime := clippedBryantPhase_time_eq hδT hη1 hP hxδ hαδ hα
  have hstay : ∀ t ∈ Icc δ T,
      α t ∈ positiveBryantBox δ T (1 / (T + 2)) 1
        ((n - 2) ^ 2 / (2 * (n - 1))) := by
    intro t ht
    obtain ⟨hh, hh1, hp, hI⟩ := hphase t ht
    have htime' := htime t ht
    have hb := unitFirstIntegral_phase_mem_finiteHorizonBox
      hn ht.1 ht.2 (hδ.trans_le ht.1) hh hh1 hp hI
    rw [positiveBryantBox] at hb ⊢
    exact ⟨by simpa only [htime'] using hb.1, hb.2⟩
  refine ⟨α, hαδ, hstay, ?_⟩
  intro t ht
  have hderiv := hα t ht
  rw [clippedBryantVectorField_eq_of_mem hδT.le hη1 hP (hstay t ht)] at hderiv
  exact hderiv

end BryantVerification
