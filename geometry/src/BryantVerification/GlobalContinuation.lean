import BryantVerification.TipUniqueness
import BryantVerification.BryantODE

/-!
# Unique continuation and the global continuation barrier

Away from `ξ = 0` and `h = 0`, the Bryant equation is an ordinary smooth
autonomous phase-space ODE.  This file proves uniform Lipschitz control on
every compact positive phase box, uniqueness on such boxes, uniqueness of a
global continuation covered by them, and local restart at every finite
nonsingular endpoint.

The last step needed for unconditional global existence is deliberately not
hidden: one must prove that the exact trajectory has a finite nonsingular
state at every finite endpoint (equivalently, rule out `h = 0` and finite-time
escape).  The current MPFI boxes do not yet provide that theorem inside Lean.
-/

namespace BryantVerification

open Set
open scoped NNReal

/-! ## Compact positive phase boxes -/

/-- A compact phase box bounded away from both singular hypersurfaces
`ξ = 0` and `h = 0`. -/
def positiveBryantBox (δ R η H P : ℝ) : Set BryantPhaseSpace :=
  Icc δ R ×ˢ (Icc η H ×ˢ Icc (-P) P)

theorem positiveBryantBox_compact (δ R η H P : ℝ) :
    IsCompact (positiveBryantBox δ R η H P) := by
  exact isCompact_Icc.prod (isCompact_Icc.prod isCompact_Icc)

theorem positiveBryantBox_convex (δ R η H P : ℝ) :
    Convex ℝ (positiveBryantBox δ R η H P) := by
  exact (convex_Icc δ R).prod ((convex_Icc η H).prod (convex_Icc (-P) P))

theorem positiveBryantBox_nonsingular
    {δ R η H P : ℝ} (hδ : 0 < δ) (hη : 0 < η)
    {x : BryantPhaseSpace} (hx : x ∈ positiveBryantBox δ R η H P) :
    x.1 ≠ 0 ∧ x.2.1 ≠ 0 := by
  exact ⟨ne_of_gt (hδ.trans_le hx.1.1), ne_of_gt (hη.trans_le hx.2.1.1)⟩

/-- The concrete Bryant vector field is `C¹` throughout every positive box. -/
theorem bryantVectorField_contDiffOn_positiveBox
    (n δ R η H P : ℝ) (hδ : 0 < δ) (hη : 0 < η) :
    ContDiffOn ℝ 1 (bryantVectorField n) (positiveBryantBox δ R η H P) := by
  intro x hx
  obtain ⟨hξ, hh⟩ := positiveBryantBox_nonsingular hδ hη hx
  exact (bryantVectorField_contDiffAt n x hξ hh).contDiffWithinAt

/-- Compactness upgrades pointwise smoothness to one uniform Lipschitz
constant on the whole positive phase box. -/
theorem bryantVectorField_lipschitzOn_positiveBox
    (n δ R η H P : ℝ) (hδ : 0 < δ) (hη : 0 < η) :
    ∃ K : ℝ≥0,
      LipschitzOnWith K (bryantVectorField n) (positiveBryantBox δ R η H P) := by
  exact (bryantVectorField_contDiffOn_positiveBox n δ R η H P hδ hη)
    |>.exists_lipschitzOnWith one_ne_zero
      (positiveBryantBox_convex δ R η H P)
      (positiveBryantBox_compact δ R η H P)

/-! ## Finite-interval and global uniqueness -/

/-- Two phase trajectories in one positive box that agree at the left
endpoint agree on the complete closed time interval. -/
theorem bryantPhase_unique_on_positiveBox
    {n δ R η H P : ℝ} (hδ : 0 < δ) (hη : 0 < η) (_hδR : δ ≤ R)
    {f g : ℝ → BryantPhaseSpace}
    (hf : ∀ t ∈ Icc δ R, HasDerivAt f (bryantVectorField n (f t)) t)
    (hg : ∀ t ∈ Icc δ R, HasDerivAt g (bryantVectorField n (g t)) t)
    (hfs : ∀ t ∈ Icc δ R, f t ∈ positiveBryantBox δ R η H P)
    (hgs : ∀ t ∈ Icc δ R, g t ∈ positiveBryantBox δ R η H P)
    (heq : f δ = g δ) :
    EqOn f g (Icc δ R) := by
  obtain ⟨K, hLip⟩ :=
    bryantVectorField_lipschitzOn_positiveBox n δ R η H P hδ hη
  apply ODE_solution_unique_of_mem_Icc_right
    (v := fun _ => bryantVectorField n)
    (s := fun _ => positiveBryantBox δ R η H P) (K := K)
    (fun _ _ => hLip)
  · exact HasDerivAt.continuousOn hf
  · intro t ht
    exact (hf t (Ico_subset_Icc_self ht)).hasDerivWithinAt
  · intro t ht
    exact hfs t (Ico_subset_Icc_self ht)
  · exact HasDerivAt.continuousOn hg
  · intro t ht
    exact (hg t (Ico_subset_Icc_self ht)).hasDerivWithinAt
  · intro t ht
    exact hgs t (Ico_subset_Icc_self ht)
  · exact heq

/-- A compact positive-box cover on every finite horizon makes a continuation
from a fixed positive time globally unique on the nonnegative ray. -/
theorem bryantPhase_global_unique_of_positiveBoxCover
    {n δ : ℝ} (hδ : 0 < δ)
    {f g : ℝ → BryantPhaseSpace}
    (hf : ∀ t, δ ≤ t → HasDerivAt f (bryantVectorField n (f t)) t)
    (hg : ∀ t, δ ≤ t → HasDerivAt g (bryantVectorField n (g t)) t)
    (hcover : ∀ R, δ ≤ R → ∃ η H P, 0 < η ∧
      (∀ t ∈ Icc δ R, f t ∈ positiveBryantBox δ R η H P) ∧
      (∀ t ∈ Icc δ R, g t ∈ positiveBryantBox δ R η H P))
    (heq : f δ = g δ) :
    ∀ t, δ ≤ t → f t = g t := by
  intro t ht
  obtain ⟨η, H, P, hη, hfs, hgs⟩ := hcover t ht
  exact bryantPhase_unique_on_positiveBox hδ hη ht
    (fun s hs => hf s hs.1) (fun s hs => hg s hs.1)
    hfs hgs heq ⟨ht, le_rfl⟩

/-! ## Scalar equation and restart criterion -/

/-- On the nonsingular set, vanishing of the scalar residual is equivalent
to the solved acceleration equation. -/
theorem familyResidual_eq_zero_iff_eq_bryantAcceleration
    {n ξ h hξ hξξ : ℝ} (hξ0 : ξ ≠ 0) (hh0 : h ≠ 0) :
    familyResidual n ξ h hξ hξξ = 0 ↔
      hξξ = bryantAcceleration n ξ h hξ := by
  constructor
  · intro hres
    have hden : 2 * ξ ^ 2 * h ≠ 0 :=
      mul_ne_zero (mul_ne_zero (by norm_num) (pow_ne_zero 2 hξ0)) hh0
    apply (eq_div_iff hden).2
    unfold familyResidual at hres
    linear_combination hres
  · rintro rfl
    exact familyResidual_bryantAcceleration hξ0 hh0

/-- A scalar `C²` solution of the residual equation gives an exact trajectory
of the autonomous phase-space system at every nonsingular point. -/
theorem scalarBryantSolution_hasDerivAt_phase
    {n ξ : ℝ} {h h₁ h₂ : ℝ → ℝ}
    (hξ0 : ξ ≠ 0) (hh0 : h ξ ≠ 0)
    (hh : HasDerivAt h (h₁ ξ) ξ)
    (hh₁ : HasDerivAt h₁ (h₂ ξ) ξ)
    (hres : familyResidual n ξ (h ξ) (h₁ ξ) (h₂ ξ) = 0) :
    HasDerivAt (fun t => (t, h t, h₁ t))
      (bryantVectorField n (ξ, h ξ, h₁ ξ)) ξ := by
  have hacc := (familyResidual_eq_zero_iff_eq_bryantAcceleration hξ0 hh0).1 hres
  have hphase := (hasDerivAt_id ξ).prodMk (hh.prodMk hh₁)
  simpa [bryantVectorField, hacc] using hphase

/-- Phase curve associated with regular tip coordinates. -/
def regularTipPhaseCurve (u u₁ : ℝ → ℝ) (x : ℝ) : BryantPhaseSpace :=
  (x, tipH x (u x), tipHXi x (u x) (u₁ x))

theorem tipH_hasDerivAt
    {x : ℝ} {u u₁ : ℝ → ℝ} (hu : HasDerivAt u (u₁ x) x) :
    HasDerivAt (fun t => tipH t (u t)) (tipHXi x (u x) (u₁ x)) x := by
  unfold tipH tipHXi
  convert (hasDerivAt_const x (1 : ℝ)).add ((hasDerivAt_id x).mul hu) using 1
  all_goals try rfl
  all_goals simp only [id_eq]
  all_goals ring

theorem tipHXi_hasDerivAt
    {x : ℝ} {u u₁ u₂ : ℝ → ℝ}
    (hu : HasDerivAt u (u₁ x) x) (hu₁ : HasDerivAt u₁ (u₂ x) x) :
    HasDerivAt (fun t => tipHXi t (u t) (u₁ t))
      (tipHXiXi x (u₁ x) (u₂ x)) x := by
  unfold tipHXi tipHXiXi
  convert hu.add ((hasDerivAt_id x).mul hu₁) using 1
  all_goals try rfl
  all_goals simp only [id_eq]
  all_goals ring

/-- A classical regular-tip solution becomes a phase trajectory at every
positive point where the restored value `h` is nonzero. -/
theorem regularTipSolution_hasDerivAt_phase
    {n x : ℝ} {u u₁ u₂ : ℝ → ℝ}
    (hx : x ≠ 0) (hh : tipH x (u x) ≠ 0)
    (hu : HasDerivAt u (u₁ x) x)
    (hu₁ : HasDerivAt u₁ (u₂ x) x)
    (hres : regularizedTipResidual n x (u x) (u₁ x) (u₂ x) = 0) :
    HasDerivAt (regularTipPhaseCurve u u₁)
      (bryantVectorField n (regularTipPhaseCurve u u₁ x)) x := by
  have hhDer := tipH_hasDerivAt hu
  have hh₁Der := tipHXi_hasDerivAt hu hu₁
  have hfamily : familyResidual n x (tipH x (u x))
      (tipHXi x (u x) (u₁ x)) (tipHXiXi x (u₁ x) (u₂ x)) = 0 := by
    rw [familyResidual_tip_factorization, hres, mul_zero]
  exact scalarBryantSolution_hasDerivAt_phase
    (h := fun t => tipH t (u t))
    (h₁ := fun t => tipHXi t (u t) (u₁ t))
    (h₂ := fun t => tipHXiXi t (u₁ t) (u₂ t))
    hx hh hhDer hh₁Der hfamily

/-- Two positive classical regular phase curves automatically fit in one
compact positive phase box on every nonempty finite interval. -/
theorem regularTipPhaseCurves_positiveBox
    {δ R : ℝ} (hδR : δ ≤ R)
    {u u₁ u₂ v v₁ v₂ : ℝ → ℝ}
    (hu : ∀ x ∈ Icc δ R,
      HasDerivAt u (u₁ x) x ∧ HasDerivAt u₁ (u₂ x) x)
    (hv : ∀ x ∈ Icc δ R,
      HasDerivAt v (v₁ x) x ∧ HasDerivAt v₁ (v₂ x) x)
    (hupos : ∀ x ∈ Icc δ R, 0 < tipH x (u x))
    (hvpos : ∀ x ∈ Icc δ R, 0 < tipH x (v x)) :
    ∃ η H P, 0 < η ∧
      (∀ x ∈ Icc δ R,
        regularTipPhaseCurve u u₁ x ∈ positiveBryantBox δ R η H P) ∧
      (∀ x ∈ Icc δ R,
        regularTipPhaseCurve v v₁ x ∈ positiveBryantBox δ R η H P) := by
  let hU : ℝ → ℝ := fun x => tipH x (u x)
  let hV : ℝ → ℝ := fun x => tipH x (v x)
  let pU : ℝ → ℝ := fun x => tipHXi x (u x) (u₁ x)
  let pV : ℝ → ℝ := fun x => tipHXi x (v x) (v₁ x)
  have hUCont : ContinuousOn hU (Icc δ R) :=
    HasDerivAt.continuousOn fun x hx => tipH_hasDerivAt (hu x hx).1
  have hVCont : ContinuousOn hV (Icc δ R) :=
    HasDerivAt.continuousOn fun x hx => tipH_hasDerivAt (hv x hx).1
  have pUCont : ContinuousOn pU (Icc δ R) :=
    HasDerivAt.continuousOn fun x hx => tipHXi_hasDerivAt (hu x hx).1 (hu x hx).2
  have pVCont : ContinuousOn pV (Icc δ R) :=
    HasDerivAt.continuousOn fun x hx => tipHXi_hasDerivAt (hv x hx).1 (hv x hx).2
  obtain ⟨ηU, hηU, hηUbound⟩ := isCompact_Icc.exists_forall_le'
    hUCont (fun x hx => by simpa only [hU] using hupos x hx)
  obtain ⟨ηV, hηV, hηVbound⟩ := isCompact_Icc.exists_forall_le'
    hVCont (fun x hx => by simpa only [hV] using hvpos x hx)
  let η := min ηU ηV
  have hη : 0 < η := by exact lt_min hηU hηV
  let m : ℝ → ℝ := fun x =>
    |hU x| + |hV x| + |pU x| + |pV x|
  have hmCont : ContinuousOn m (Icc δ R) := by
    dsimp [m]
    exact ((hUCont.abs.add hVCont.abs).add pUCont.abs).add pVCont.abs
  have hnonempty : (Icc δ R).Nonempty := ⟨δ, left_mem_Icc.mpr hδR⟩
  obtain ⟨xm, hxm, hmMax⟩ := isCompact_Icc.exists_isMaxOn hnonempty hmCont
  let M := m xm
  have componentBounds (x : ℝ) (hx : x ∈ Icc δ R) :
      |hU x| ≤ M ∧ |hV x| ≤ M ∧ |pU x| ≤ M ∧ |pV x| ≤ M := by
    have hm := hmMax hx
    change m x ≤ M at hm
    dsimp [m] at hm
    have h₁ := abs_nonneg (hU x)
    have h₂ := abs_nonneg (hV x)
    have h₃ := abs_nonneg (pU x)
    have h₄ := abs_nonneg (pV x)
    exact ⟨by linarith, by linarith, by linarith, by linarith⟩
  refine ⟨η, M, M, hη, ?_, ?_⟩
  · intro x hx
    have hb := componentBounds x hx
    have hηx : η ≤ hU x :=
      (min_le_left ηU ηV).trans (hηUbound x hx)
    have hp := (abs_le.mp hb.2.2.1)
    exact ⟨hx, ⟨⟨hηx, (le_abs_self _).trans hb.1⟩, hp⟩⟩
  · intro x hx
    have hb := componentBounds x hx
    have hηx : η ≤ hV x :=
      (min_le_right ηU ηV).trans (hηVbound x hx)
    have hp := (abs_le.mp hb.2.2.2)
    exact ⟨hx, ⟨⟨hηx, (le_abs_self _).trans hb.2.1⟩, hp⟩⟩

/-- **Global uniqueness of the tip continuation.**  Two classical
regular-tip solutions with the same tip value coincide on the whole
nonnegative ray if their restored positive phase trajectories have a common
compact positive-box cover on every finite horizon.  This combines the
singular maximum argument at `0` with ordinary ODE uniqueness away from `0`. -/
theorem regularTipSolution_global_unique_of_positiveBoxCover
    {n : ℝ} (hn3 : 3 ≤ n)
    {u u₁ u₂ v v₁ v₂ : ℝ → ℝ}
    (hu0 : u 0 = v 0)
    (hu : ∀ x, 0 ≤ x →
      HasDerivAt u (u₁ x) x ∧ HasDerivAt u₁ (u₂ x) x ∧
        regularizedTipResidual n x (u x) (u₁ x) (u₂ x) = 0)
    (hv : ∀ x, 0 ≤ x →
      HasDerivAt v (v₁ x) x ∧ HasDerivAt v₁ (v₂ x) x ∧
        regularizedTipResidual n x (v x) (v₁ x) (v₂ x) = 0)
    (hu₂ : ContinuousWithinAt u₂ (Ici (0 : ℝ)) 0)
    (hv₂ : ContinuousWithinAt v₂ (Ici (0 : ℝ)) 0)
    (hupos : ∀ x, 0 < x → tipH x (u x) ≠ 0)
    (hvpos : ∀ x, 0 < x → tipH x (v x) ≠ 0)
    (hcover : ∀ δ R, 0 < δ → δ ≤ R → ∃ η H P, 0 < η ∧
      (∀ x ∈ Icc δ R,
        regularTipPhaseCurve u u₁ x ∈ positiveBryantBox δ R η H P) ∧
      (∀ x ∈ Icc δ R,
        regularTipPhaseCurve v v₁ x ∈ positiveBryantBox δ R η H P)) :
    ∀ x, 0 ≤ x → u x = v x := by
  have hlocal := regularTipSolution_eventuallyEq_of_classical
    (n := n) (R := 1) hn3 (by norm_num) hu0
    (fun x hx => hu x hx.1) (fun x hx => hv x hx.1) hu₂ hv₂
  obtain ⟨r, hr, _hr1, heqLocal⟩ := hlocal
  let δ := r / 2
  have hδ : 0 < δ := half_pos hr
  have hδr : δ < r := by dsimp [δ]; linarith
  have hδmem : δ ∈ Icc (0 : ℝ) r := ⟨hδ.le, hδr.le⟩
  have hevent : u =ᶠ[nhds δ] v := by
    filter_upwards [Ioo_mem_nhds hδ hδr] with x hx
    exact heqLocal ⟨hx.1.le, hx.2.le⟩
  have huδ := (hu δ hδ.le).1
  have hvδ := (hv δ hδ.le).1
  have hu₁δ : u₁ δ = v₁ δ :=
    (huδ.congr_of_eventuallyEq hevent.symm).unique hvδ
  have hphaseδ : regularTipPhaseCurve u u₁ δ = regularTipPhaseCurve v v₁ δ := by
    unfold regularTipPhaseCurve tipH tipHXi
    rw [heqLocal hδmem, hu₁δ]
  have hphase : ∀ x, δ ≤ x →
      regularTipPhaseCurve u u₁ x = regularTipPhaseCurve v v₁ x :=
    bryantPhase_global_unique_of_positiveBoxCover hδ
      (fun x hx => regularTipSolution_hasDerivAt_phase
        (ne_of_gt (hδ.trans_le hx)) (hupos x (hδ.trans_le hx))
        (hu x (hδ.le.trans hx)).1 (hu x (hδ.le.trans hx)).2.1
        (hu x (hδ.le.trans hx)).2.2)
      (fun x hx => regularTipSolution_hasDerivAt_phase
        (ne_of_gt (hδ.trans_le hx)) (hvpos x (hδ.trans_le hx))
        (hv x (hδ.le.trans hx)).1 (hv x (hδ.le.trans hx)).2.1
        (hv x (hδ.le.trans hx)).2.2)
      (fun R hδR => hcover δ R hδ hδR) hphaseδ
  intro x hx
  by_cases hxδ : x < δ
  · exact heqLocal ⟨hx, (hxδ.trans hδr).le⟩
  · have hxδ' : δ ≤ x := le_of_not_gt hxδ
    have hp := congrArg (fun z : BryantPhaseSpace => z.2.1) (hphase x hxδ')
    change tipH x (u x) = tipH x (v x) at hp
    unfold tipH at hp
    have hx0 : x ≠ 0 := ne_of_gt (hδ.trans_le hxδ')
    apply (mul_left_cancel₀ hx0)
    linarith

/-- Box-cover-free global uniqueness.  Any two already existing positive
classical continuations of the same tip germ coincide on `ξ ≥ 0`; compactness
constructs the finite-horizon boxes internally. -/
theorem regularTipSolution_global_unique_of_positive
    {n : ℝ} (hn3 : 3 ≤ n)
    {u u₁ u₂ v v₁ v₂ : ℝ → ℝ}
    (hu0 : u 0 = v 0)
    (hu : ∀ x, 0 ≤ x →
      HasDerivAt u (u₁ x) x ∧ HasDerivAt u₁ (u₂ x) x ∧
        regularizedTipResidual n x (u x) (u₁ x) (u₂ x) = 0)
    (hv : ∀ x, 0 ≤ x →
      HasDerivAt v (v₁ x) x ∧ HasDerivAt v₁ (v₂ x) x ∧
        regularizedTipResidual n x (v x) (v₁ x) (v₂ x) = 0)
    (hu₂ : ContinuousWithinAt u₂ (Ici (0 : ℝ)) 0)
    (hv₂ : ContinuousWithinAt v₂ (Ici (0 : ℝ)) 0)
    (hupos : ∀ x, 0 < x → 0 < tipH x (u x))
    (hvpos : ∀ x, 0 < x → 0 < tipH x (v x)) :
    ∀ x, 0 ≤ x → u x = v x := by
  apply regularTipSolution_global_unique_of_positiveBoxCover hn3 hu0 hu hv hu₂ hv₂
    (fun x hx => ne_of_gt (hupos x hx)) (fun x hx => ne_of_gt (hvpos x hx))
  intro δ R hδ hδR
  exact regularTipPhaseCurves_positiveBox hδR
    (fun x hx => ⟨(hu x (hδ.le.trans hx.1)).1,
      (hu x (hδ.le.trans hx.1)).2.1⟩)
    (fun x hx => ⟨(hv x (hδ.le.trans hx.1)).1,
      (hv x (hδ.le.trans hx.1)).2.1⟩)
    (fun x hx => hupos x (hδ.trans_le hx.1))
    (fun x hx => hvpos x (hδ.trans_le hx.1))

/-- At every supplied finite state with `ξ ≠ 0` and `h ≠ 0`, Mathlib
constructs a local exact trajectory through that state.  The separate module
`EndpointContinuation` proves the endpoint-limit/gluing step for an incoming
exact trajectory that remains in a compact positive phase box. -/
theorem bryantODE_restart_at_finite_nonsingular_state
    (n T h hξ : ℝ) (hT : T ≠ 0) (hh : h ≠ 0) :
    ∃ α : ℝ → BryantPhaseSpace, α T = (T, h, hξ) ∧ ∃ ε > (0 : ℝ),
      ∀ t ∈ Ioo (T - ε) (T + ε),
        HasDerivAt α (bryantVectorField n (α t)) t :=
  bryantODE_local_exists n (T, h, hξ) hT hh T

end BryantVerification
