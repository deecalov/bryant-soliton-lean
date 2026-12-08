import BryantSymmetry.ParabolicBoxAverages

noncomputable section
open MeasureTheory Set Filter Real BoxIntegral
namespace BryantVerification.ParabolicLp

set_option maxHeartbeats 2400000
set_option backward.isDefEq.respectTransparency false

def ParabolicStoppingCell (f : (Fin 4 → ℝ) → ℝ) (lam : ℝ) (J : Box (Fin 4)) : Prop :=
  ∃ r : ℝ, 0<r ∧ ParabolicBoxScale J r ∧ boxAbsAverage f J≤32*lam ∧
    (lam<boxAbsAverage f J ∨ ∀ x ∈ Box.Icc J, ‖f x‖≤2*lam)

theorem continuous_box_small_oscillation (f : (Fin 4 → ℝ) → ℝ) (hf : Continuous f)
    (I : Box (Fin 4)) {lam : ℝ} (hlam : 0<lam) :
    ∃ delta : ℝ, 0<delta ∧ ∀ J : Box (Fin 4), J≤I →
      (∀ i, J.upper i-J.lower i≤delta) →
      ∀ x ∈ Box.Icc J, ∀ y ∈ Box.Icc J, ‖f x-f y‖≤lam := by
  have hu := I.isCompact_Icc.uniformContinuousOn_of_continuous hf.continuousOn
  obtain ⟨d,hd,hcont⟩ := Metric.uniformContinuousOn_iff.mp hu lam hlam
  refine ⟨d/2,by linarith,?_⟩
  intro J hJ hw x hx y hy
  have hdist : dist x y≤d/2 := by
    rw [dist_eq_norm]
    apply (pi_norm_le_iff_of_nonneg (by linarith : (0 : ℝ)≤d/2)).mpr
    intro i
    change |x i-y i|≤d/2
    rw [abs_le]
    constructor <;> linarith [hx.1 i,hx.2 i,hy.1 i,hy.2 i,hw i]
  have hh := hcont x ((Box.le_iff_Icc.mp hJ) hx) y ((Box.le_iff_Icc.mp hJ) hy)
    (hdist.trans_lt (by linarith))
  simpa only [dist_eq_norm] using hh.le

theorem finite_depth_parabolic_stopping (f : (Fin 4 → ℝ) → ℝ) (hf : Continuous f)
    (root : Box (Fin 4)) {lam delta : ℝ} (hlam : 0<lam)
    (hosc : ∀ J : Box (Fin 4), J≤root → (∀ i, J.upper i-J.lower i≤delta) →
      ∀ x ∈ Box.Icc J, ∀ y ∈ Box.Icc J, ‖f x-f y‖≤lam) :
    ∀ N : ℕ, ∀ I : Box (Fin 4), ∀ {r : ℝ}, 0<r → ParabolicBoxScale I r → I≤root →
      (∀ i, I.upper i-I.lower i≤delta*(2 : ℝ)^N) → boxAbsAverage f I≤lam →
      ∃ pi : Prepartition I, pi.IsPartition ∧ ∀ J ∈ pi, ParabolicStoppingCell f lam J := by
  intro N
  induction N with
  | zero =>
    intro I r hr hshape hI hw havg
    refine ⟨⊤,Prepartition.isPartitionTop I,?_⟩
    intro J hJ
    have he : J=I := Prepartition.mem_top.mp hJ
    subst J
    refine ⟨r,hr,hshape,by nlinarith,Or.inr ?_⟩
    apply box_point_bound_of_oscillation f hf I havg
    apply hosc I hI
    intro i
    simpa only [pow_zero,mul_one] using hw i
  | succ N ih =>
    intro I r hr hshape hI hw havg
    classical
    have hex : ∀ K ∈ parabolicBoxRefinement I,
        ∃ pi : Prepartition K, pi.IsPartition ∧ ∀ J ∈ pi, ParabolicStoppingCell f lam J := by
      intro K hK
      have hKr : ParabolicBoxScale K (r/2) := parabolicBoxRefinement_shape hshape hK
      have hKroot : K≤root := ((parabolicBoxRefinement I).le_of_mem hK).trans hI
      by_cases hbad : lam<boxAbsAverage f K
      · refine ⟨⊤,Prepartition.isPartitionTop K,?_⟩
        intro J hJ
        have he : J=K := Prepartition.mem_top.mp hJ
        subst J
        exact ⟨r/2,by positivity,hKr,parabolic_child_average_bound f hf hshape hK havg,Or.inl hbad⟩
      · apply ih K (by positivity : 0<r/2) hKr hKroot
        · intro i
          calc
            K.upper i-K.lower i≤(I.upper i-I.lower i)/2 := parabolicBoxRefinement_width_le_half hK i
            _ ≤ (delta*(2 : ℝ)^(N+1))/2 := div_le_div_of_nonneg_right (hw i) (by norm_num)
            _ = delta*(2 : ℝ)^N := by rw [pow_succ]; ring
        · exact le_of_not_gt hbad
    let parts (K : Box (Fin 4)) : Prepartition K :=
      if hK : K ∈ parabolicBoxRefinement I then (hex K hK).choose else ⊤
    have hparts (K : Box (Fin 4)) (hK : K ∈ parabolicBoxRefinement I) :
        (parts K).IsPartition ∧ ∀ J ∈ parts K, ParabolicStoppingCell f lam J := by
      dsimp only [parts]
      rw [dif_pos hK]
      exact (hex K hK).choose_spec
    refine ⟨(parabolicBoxRefinement I).biUnion parts,
      (parabolicBoxRefinement_isPartition I).biUnion (fun K hK => (hparts K hK).1),?_⟩
    intro J hJ
    obtain ⟨K,hK,hJK⟩ := (Prepartition.mem_biUnion (parabolicBoxRefinement I)).mp hJ
    exact (hparts K hK).2 J hJK

/-- An actual finite stopping partition of any parabolic root with small
average. The construction uses continuity and the proved refinement, with
no assumed CZ decomposition and no differentiation theorem. -/
theorem exists_parabolic_stopping_partition (f : (Fin 4 → ℝ) → ℝ) (hf : Continuous f)
    (I : Box (Fin 4)) {r lam : ℝ} (hr : 0<r) (hshape : ParabolicBoxScale I r)
    (hlam : 0<lam) (havg : boxAbsAverage f I≤lam) :
    ∃ pi : Prepartition I, pi.IsPartition ∧ ∀ J ∈ pi, ParabolicStoppingCell f lam J := by
  obtain ⟨delta,hdelta,hosc⟩ := continuous_box_small_oscillation f hf I hlam
  obtain ⟨N,hN⟩ := exists_nat_ge (‖I.upper-I.lower‖/delta)
  have hscale : ‖I.upper-I.lower‖≤delta*(N : ℝ) := by
    have hh := (div_le_iff₀ hdelta).mp hN
    nlinarith
  have hpow : (N : ℝ)≤(2 : ℝ)^N := by exact_mod_cast (show N<2^N from Nat.lt_two_pow_self).le
  apply finite_depth_parabolic_stopping f hf I hlam hosc N I hr hshape le_rfl _ havg
  intro i
  have hcomp := norm_le_pi_norm (I.upper-I.lower) i
  have hc : I.upper i-I.lower i≤‖I.upper-I.lower‖ := by
    simpa only [Pi.sub_apply,Real.norm_eq_abs,abs_of_pos (sub_pos.mpr (I.lower_lt_upper i))] using hcomp
  exact hc.trans (hscale.trans (mul_le_mul_of_nonneg_left hpow hdelta.le))

end BryantVerification.ParabolicLp
