import BryantSymmetry.WeakBracketLimit

/-! The weak form of the coordinate heat system and its limit.

For a real solution `u` of
`∂ₜu^k = Σ a^{ij} ∂_i∂_j u^k + Σ B^{ik}_l ∂_i u^l + Σ C^k_l u^l - q^k`
on an open set of space-time, integrated against a test function `φ` supported in it, all
derivatives of `u` are moved onto `φ` and the coefficients by integration by parts:

`∫ (u^k ∂ₜφ + u^k Σ ∂_j∂_i(a^{ij}φ) - Σ u^l ∂_i(B^{ik}_l φ) + Σ (C^k_l φ) u^l) = ∫ q^k φ`.

If the solutions converge pointwise and boundedly on a compact set containing the support,
the adjoint data converge pointwise and boundedly there, and the source integrals tend to
zero, the limit satisfies the homogeneous identity. Only C⁰ convergence of the solutions is
used. -/
noncomputable section
set_option autoImplicit false
open Set Filter MeasureTheory
open scoped ContDiff Topology
namespace BryantVerification.ParabolicLp
open BryantVerification.UpstreamAdapter
set_option maxHeartbeats 1600000
local notation "E3" => EuclideanSpace ℝ (Fin 3)
local notation "ST" => WithLp 2 (ℝ × E3)

/-- Integration by parts for functions that are C¹ on an open set, one of them with compact
support inside it. -/
theorem integral_mul_fderiv_of_support {Ω : Set ST} (hΩ : IsOpen Ω) {F G : ST → ℝ}
    (hFc : HasCompactSupport F) (hFΩ : tsupport F ⊆ Ω) (hF : ContDiffOn ℝ 1 F Ω)
    (hG : ContDiffOn ℝ 1 G Ω) (v : ST) :
    ∫ z, F z * fderiv ℝ G z v = -∫ z, fderiv ℝ F z v * G z := by
  have hGd : ∀ z ∈ Ω, DifferentiableAt ℝ G z := fun z hz =>
    (hG.differentiableOn one_ne_zero z hz).differentiableAt (hΩ.mem_nhds hz)
  have hFdiff : ∀ z, DifferentiableAt ℝ F z := by
    intro z
    by_cases hz : z ∈ Ω
    · exact (hF.differentiableOn one_ne_zero z hz).differentiableAt (hΩ.mem_nhds hz)
    · have hz' : z ∉ tsupport F := fun h => hz (hFΩ h)
      have hev : F =ᶠ[𝓝 z] fun _ => (0 : ℝ) := by
        filter_upwards [(isClosed_tsupport F).isOpen_compl.mem_nhds hz'] with w hw
        exact image_eq_zero_of_notMem_tsupport hw
      exact (differentiableAt_const (0 : ℝ)).congr_of_eventuallyEq hev
  have hF0 : ∀ z, z ∉ tsupport F → F z = 0 := fun z hz => image_eq_zero_of_notMem_tsupport hz
  have hdF0 : ∀ z, z ∉ tsupport F → fderiv ℝ F z = 0 := fun z hz =>
    fderiv_eq_zero_off_tsupport hz
  have hFv : ContinuousOn (fun z => fderiv ℝ F z v) Ω :=
    (hF.continuousOn_fderiv_of_isOpen hΩ le_rfl).clm_apply continuousOn_const
  have hGv : ContinuousOn (fun z => fderiv ℝ G z v) Ω :=
    (hG.continuousOn_fderiv_of_isOpen hΩ le_rfl).clm_apply continuousOn_const
  refine integral_mul_fderiv_eq_neg_fderiv_mul_of_integrable ?_ ?_ ?_
    (fun z _ => hFdiff z) (fun z hz => hGd z (hFΩ hz))
  · exact integrable_of_vanishing_off hΩ hFc hFΩ (hFv.mul hG.continuousOn)
      (fun z hz => by simp [hdF0 z hz])
  · exact integrable_of_vanishing_off hΩ hFc hFΩ (hF.continuousOn.mul hGv)
      (fun z hz => by simp [hF0 z hz])
  · exact integrable_of_vanishing_off hΩ hFc hFΩ (hF.continuousOn.mul hG.continuousOn)
      (fun z hz => by simp [hF0 z hz])

/-- The integrand of the weak heat identity at one point: `u` the values of the solution,
`dtφ` the time derivative of the test function, `d2 i j = ∂_j∂_i(a^{ij}φ)`,
`d1 i l = ∂_i(B^{ik}_l φ)` and `cφ l = C^k_l φ`. -/
def weakHeatIntegrand (u : Fin 3 → ℝ) (dtφ : ℝ) (d2 : Fin 3 → Fin 3 → ℝ)
    (d1 : Fin 3 → Fin 3 → ℝ) (cφ : Fin 3 → ℝ) (k : Fin 3) : ℝ :=
  u k * dtφ + u k * (∑ i, ∑ j, d2 i j) - (∑ i, ∑ l, u l * d1 i l) + ∑ l, cφ l * u l

/-- The weak heat identity for one solution: every derivative of the solution is moved
onto the test function and the coefficients. -/
theorem weak_heat_identity (b : OrthonormalBasis (Fin 3) ℝ E3) {Ω : Set ST} (hΩ : IsOpen Ω)
    (u : Fin 3 → ST → ℝ) (a : ST → Matrix (Fin 3) (Fin 3) ℝ)
    (B : ST → Fin 3 → Matrix (Fin 3) (Fin 3) ℝ) (C : ST → Matrix (Fin 3) (Fin 3) ℝ)
    (q : Fin 3 → ST → ℝ)
    (hu : ∀ k, ContDiffOn ℝ 2 (u k) Ω) (ha : ∀ i j, ContDiffOn ℝ 2 (fun z => a z i j) Ω)
    (hB : ∀ i k l, ContDiffOn ℝ 1 (fun z => B z i k l) Ω)
    (hC : ∀ k l, ContinuousOn (fun z => C z k l) Ω) (hq : ∀ k, ContinuousOn (q k) Ω)
    (hpde : ∀ z ∈ Ω, ∀ k, fderiv ℝ (u k) z (heatTimeDirection (V := E3)) =
      (∑ i, ∑ j, a z i j * fderiv ℝ (fun w => fderiv ℝ (u k) w (heatSpaceDirection (b j))) z
        (heatSpaceDirection (b i))) +
      (∑ i, ∑ l, B z i k l * fderiv ℝ (u l) z (heatSpaceDirection (b i))) +
      (∑ l, C z k l * u l z) - q k z)
    {φ : ST → ℝ} (hφ : ContDiff ℝ 2 φ) (hφc : HasCompactSupport φ) (hφΩ : tsupport φ ⊆ Ω)
    (k : Fin 3) :
    Integrable (fun z => weakHeatIntegrand (fun l => u l z)
      (fderiv ℝ φ z (heatTimeDirection (V := E3)))
      (fun i j => fderiv ℝ (fun w => fderiv ℝ (fun w' => a w' i j * φ w') w
        (heatSpaceDirection (b i))) z (heatSpaceDirection (b j)))
      (fun i l => fderiv ℝ (fun w => B w i k l * φ w) z (heatSpaceDirection (b i)))
      (fun l => C z k l * φ z) k) ∧
    ∫ z, weakHeatIntegrand (fun l => u l z) (fderiv ℝ φ z (heatTimeDirection (V := E3)))
      (fun i j => fderiv ℝ (fun w => fderiv ℝ (fun w' => a w' i j * φ w') w
        (heatSpaceDirection (b i))) z (heatSpaceDirection (b j)))
      (fun i l => fderiv ℝ (fun w => B w i k l * φ w) z (heatSpaceDirection (b i)))
      (fun l => C z k l * φ z) k = ∫ z, q k z * φ z := by
  -- regularity of the pieces
  have hφ1 : ContDiffOn ℝ 1 φ Ω := (hφ.contDiffOn).of_le (by norm_num)
  have hu1 : ∀ l, ContDiffOn ℝ 1 (u l) Ω := fun l => (hu l).of_le (by norm_num)
  have huc : ∀ l, ContinuousOn (u l) Ω := fun l => (hu l).continuousOn
  have hGu : ∀ j, ContDiffOn ℝ 1 (fun w => fderiv ℝ (u k) w (heatSpaceDirection (b j))) Ω :=
    fun j => ((hu k).fderiv_of_isOpen hΩ (by norm_num)).clm_apply contDiffOn_const
  have hFa : ∀ i j, ContDiffOn ℝ 2 (fun w => a w i j * φ w) Ω := fun i j =>
    (ha i j).mul hφ.contDiffOn
  have hFac : ∀ i j, HasCompactSupport (fun w => a w i j * φ w) := fun i j => hφc.mul_left
  have hFaΩ : ∀ i j, tsupport (fun w => a w i j * φ w) ⊆ tsupport φ := fun i j =>
    tsupport_mul_right_subset _ φ
  have hDFa : ∀ i j, ContDiffOn ℝ 1
      (fun w => fderiv ℝ (fun w' => a w' i j * φ w') w (heatSpaceDirection (b i))) Ω :=
    fun i j => ((hFa i j).fderiv_of_isOpen hΩ (by norm_num)).clm_apply contDiffOn_const
  have hDFac : ∀ i j, HasCompactSupport
      (fun w => fderiv ℝ (fun w' => a w' i j * φ w') w (heatSpaceDirection (b i))) :=
    fun i j => (hFac i j).fderiv_apply ℝ (heatSpaceDirection (b i))
  have hDFaΩ : ∀ i j,
      tsupport (fun w => fderiv ℝ (fun w' => a w' i j * φ w') w (heatSpaceDirection (b i))) ⊆
      tsupport φ := fun i j =>
    (tsupport_fderiv_apply_subset ℝ (heatSpaceDirection (b i))).trans (hFaΩ i j)
  have hFb : ∀ i l, ContDiffOn ℝ 1 (fun w => B w i k l * φ w) Ω := fun i l =>
    (hB i k l).mul hφ1
  have hFbc : ∀ i l, HasCompactSupport (fun w => B w i k l * φ w) := fun i l => hφc.mul_left
  have hFbΩ : ∀ i l, tsupport (fun w => B w i k l * φ w) ⊆ tsupport φ := fun i l =>
    tsupport_mul_right_subset _ φ
  have hφ0 : ∀ z, z ∉ tsupport φ → φ z = 0 := fun z hz => image_eq_zero_of_notMem_tsupport hz
  have hdφ0 : ∀ z, z ∉ tsupport φ → fderiv ℝ φ z = 0 := fun z hz =>
    fderiv_eq_zero_off_tsupport hz
  have hint : ∀ {F : ST → ℝ}, ContinuousOn F Ω → (∀ z, z ∉ tsupport φ → F z = 0) →
      Integrable F := fun hF h0 => integrable_of_vanishing_off hΩ hφc hφΩ hF h0
  -- continuity of derivatives on Ω
  have hdtφ : Continuous (fun z => fderiv ℝ φ z (heatTimeDirection (V := E3))) :=
    (hφ.continuous_fderiv (by norm_num)).clm_apply continuous_const
  have hdtu : ContinuousOn (fun z => fderiv ℝ (u k) z (heatTimeDirection (V := E3))) Ω :=
    ((hu k).continuousOn_fderiv_of_isOpen hΩ (by norm_num)).clm_apply continuousOn_const
  have hdu : ∀ i l, ContinuousOn (fun z => fderiv ℝ (u l) z (heatSpaceDirection (b i))) Ω :=
    fun i l => ((hu l).continuousOn_fderiv_of_isOpen hΩ (by norm_num)).clm_apply
      continuousOn_const
  have hddu : ∀ i j, ContinuousOn (fun z => fderiv ℝ (fun w => fderiv ℝ (u k) w
      (heatSpaceDirection (b j))) z (heatSpaceDirection (b i))) Ω :=
    fun i j => ((hGu j).continuousOn_fderiv_of_isOpen hΩ le_rfl).clm_apply continuousOn_const
  have hd2c : ∀ i j, ContinuousOn (fun z => fderiv ℝ (fun w => fderiv ℝ
      (fun w' => a w' i j * φ w') w (heatSpaceDirection (b i))) z (heatSpaceDirection (b j))) Ω :=
    fun i j => ((hDFa i j).continuousOn_fderiv_of_isOpen hΩ le_rfl).clm_apply continuousOn_const
  have hd1c : ∀ i l, ContinuousOn
      (fun z => fderiv ℝ (fun w => B w i k l * φ w) z (heatSpaceDirection (b i))) Ω :=
    fun i l => ((hFb i l).continuousOn_fderiv_of_isOpen hΩ le_rfl).clm_apply continuousOn_const
  have hd20 : ∀ i j z, z ∉ tsupport φ → fderiv ℝ (fun w => fderiv ℝ
      (fun w' => a w' i j * φ w') w (heatSpaceDirection (b i))) z = 0 :=
    fun i j z hz => fderiv_eq_zero_off_tsupport (fun h' => hz (hDFaΩ i j h'))
  have hd10 : ∀ i l z, z ∉ tsupport φ → fderiv ℝ (fun w => B w i k l * φ w) z = 0 :=
    fun i l z hz => fderiv_eq_zero_off_tsupport (fun h' => hz (hFbΩ i l h'))
  -- integration by parts, term by term
  have ibp_t : ∫ z, fderiv ℝ φ z (heatTimeDirection (V := E3)) * u k z =
      -∫ z, φ z * fderiv ℝ (u k) z (heatTimeDirection (V := E3)) := by
    rw [integral_mul_fderiv_of_support hΩ hφc hφΩ hφ1 (hu1 k) (heatTimeDirection (V := E3)),
      neg_neg]
  have ibp_2 : ∀ i j, ∫ z, fderiv ℝ (fun w => fderiv ℝ (fun w' => a w' i j * φ w') w
      (heatSpaceDirection (b i))) z (heatSpaceDirection (b j)) * u k z =
      ∫ z, a z i j * φ z * fderiv ℝ (fun w => fderiv ℝ (u k) w (heatSpaceDirection (b j))) z
        (heatSpaceDirection (b i)) := by
    intro i j
    have e1 := integral_mul_fderiv_of_support hΩ (hFac i j) ((hFaΩ i j).trans hφΩ)
      ((hFa i j).of_le (by norm_num)) (hGu j) (heatSpaceDirection (b i))
    have e2 := integral_mul_fderiv_of_support hΩ (hDFac i j) ((hDFaΩ i j).trans hφΩ)
      (hDFa i j) (hu1 k) (heatSpaceDirection (b j))
    rw [e1, e2, neg_neg]
  have ibp_1 : ∀ i l, ∫ z, fderiv ℝ (fun w => B w i k l * φ w) z (heatSpaceDirection (b i)) *
      u l z = -∫ z, B z i k l * φ z * fderiv ℝ (u l) z (heatSpaceDirection (b i)) := by
    intro i l
    rw [integral_mul_fderiv_of_support hΩ (hFbc i l) ((hFbΩ i l).trans hφΩ) (hFb i l) (hu1 l)
      (heatSpaceDirection (b i)), neg_neg]
  -- the equation multiplied by φ, at every point
  have hpt : ∀ z, φ z * fderiv ℝ (u k) z (heatTimeDirection (V := E3)) =
      (∑ i, ∑ j, a z i j * φ z * fderiv ℝ (fun w => fderiv ℝ (u k) w
        (heatSpaceDirection (b j))) z (heatSpaceDirection (b i))) +
      (∑ i, ∑ l, B z i k l * φ z * fderiv ℝ (u l) z (heatSpaceDirection (b i))) +
      (∑ l, C z k l * φ z * u l z) - q k z * φ z := by
    intro z
    by_cases hz : z ∈ tsupport φ
    · rw [hpde z (hφΩ hz) k]
      have e2 : φ z * (∑ i, ∑ j, a z i j * fderiv ℝ (fun w => fderiv ℝ (u k) w
          (heatSpaceDirection (b j))) z (heatSpaceDirection (b i))) =
          ∑ i, ∑ j, a z i j * φ z * fderiv ℝ (fun w => fderiv ℝ (u k) w
            (heatSpaceDirection (b j))) z (heatSpaceDirection (b i)) := by
        rw [Finset.mul_sum]
        exact Finset.sum_congr rfl fun i _ => by
          rw [Finset.mul_sum]
          exact Finset.sum_congr rfl fun j _ => by ring
      have e1 : φ z * (∑ i, ∑ l, B z i k l * fderiv ℝ (u l) z (heatSpaceDirection (b i))) =
          ∑ i, ∑ l, B z i k l * φ z * fderiv ℝ (u l) z (heatSpaceDirection (b i)) := by
        rw [Finset.mul_sum]
        exact Finset.sum_congr rfl fun i _ => by
          rw [Finset.mul_sum]
          exact Finset.sum_congr rfl fun l _ => by ring
      have e0 : φ z * (∑ l, C z k l * u l z) = ∑ l, C z k l * φ z * u l z := by
        rw [Finset.mul_sum]
        exact Finset.sum_congr rfl fun l _ => by ring
      rw [mul_sub, mul_add, mul_add, e2, e1, e0]
      ring
    · simp [hφ0 z hz]
  -- integrability of every piece
  have iP2 : ∀ i j, Integrable (fun z => a z i j * φ z * fderiv ℝ (fun w => fderiv ℝ (u k) w
      (heatSpaceDirection (b j))) z (heatSpaceDirection (b i))) := fun i j =>
    hint (((ha i j).continuousOn.mul hφ.continuous.continuousOn).mul (hddu i j))
      (fun z hz => by simp [hφ0 z hz])
  have iP1 : ∀ i l, Integrable (fun z => B z i k l * φ z *
      fderiv ℝ (u l) z (heatSpaceDirection (b i))) := fun i l =>
    hint (((hB i k l).continuousOn.mul hφ.continuous.continuousOn).mul (hdu i l))
      (fun z hz => by simp [hφ0 z hz])
  have iP0 : Integrable (fun z => ∑ l, C z k l * φ z * u l z) :=
    integrable_finsetSum _ fun l _ =>
      hint (((hC k l).mul hφ.continuous.continuousOn).mul (huc l))
        (fun z hz => by simp [hφ0 z hz])
  have iPq : Integrable (fun z => q k z * φ z) :=
    hint ((hq k).mul hφ.continuous.continuousOn) (fun z hz => by simp [hφ0 z hz])
  have iWt : Integrable (fun z => fderiv ℝ φ z (heatTimeDirection (V := E3)) * u k z) :=
    hint (hdtφ.continuousOn.mul (huc k)) (fun z hz => by simp [hdφ0 z hz])
  have iW2 : ∀ i j, Integrable (fun z => fderiv ℝ (fun w => fderiv ℝ (fun w' => a w' i j * φ w')
      w (heatSpaceDirection (b i))) z (heatSpaceDirection (b j)) * u k z) :=
    fun i j => hint ((hd2c i j).mul (huc k)) (fun z hz => by simp [hd20 i j z hz])
  have iW1 : ∀ i l, Integrable (fun z =>
      fderiv ℝ (fun w => B w i k l * φ w) z (heatSpaceDirection (b i)) * u l z) :=
    fun i l => hint ((hd1c i l).mul (huc l)) (fun z hz => by simp [hd10 i l z hz])
  have iS2 : Integrable (fun z => ∑ i, ∑ j, a z i j * φ z * fderiv ℝ (fun w => fderiv ℝ (u k) w
      (heatSpaceDirection (b j))) z (heatSpaceDirection (b i))) :=
    integrable_finsetSum _ fun i _ => integrable_finsetSum _ fun j _ => iP2 i j
  have iS1 : Integrable (fun z => ∑ i, ∑ l, B z i k l * φ z *
      fderiv ℝ (u l) z (heatSpaceDirection (b i))) :=
    integrable_finsetSum _ fun i _ => integrable_finsetSum _ fun l _ => iP1 i l
  have iT2 : Integrable (fun z => ∑ i, ∑ j, fderiv ℝ (fun w => fderiv ℝ
      (fun w' => a w' i j * φ w') w (heatSpaceDirection (b i))) z (heatSpaceDirection (b j)) *
      u k z) :=
    integrable_finsetSum _ fun i _ => integrable_finsetSum _ fun j _ => iW2 i j
  have iT1 : Integrable (fun z => ∑ i, ∑ l,
      fderiv ℝ (fun w => B w i k l * φ w) z (heatSpaceDirection (b i)) * u l z) :=
    integrable_finsetSum _ fun i _ => integrable_finsetSum _ fun l _ => iW1 i l
  -- integrated sums
  have hS2 : ∫ z, (∑ i, ∑ j, a z i j * φ z * fderiv ℝ (fun w => fderiv ℝ (u k) w
      (heatSpaceDirection (b j))) z (heatSpaceDirection (b i))) =
      ∑ i, ∑ j, ∫ z, a z i j * φ z * fderiv ℝ (fun w => fderiv ℝ (u k) w
        (heatSpaceDirection (b j))) z (heatSpaceDirection (b i)) := by
    rw [integral_finsetSum _ fun i _ => integrable_finsetSum _ fun j _ => iP2 i j]
    exact Finset.sum_congr rfl fun i _ => integral_finsetSum _ fun j _ => iP2 i j
  have hS1 : ∫ z, (∑ i, ∑ l, B z i k l * φ z * fderiv ℝ (u l) z (heatSpaceDirection (b i))) =
      ∑ i, ∑ l, ∫ z, B z i k l * φ z * fderiv ℝ (u l) z (heatSpaceDirection (b i)) := by
    rw [integral_finsetSum _ fun i _ => integrable_finsetSum _ fun l _ => iP1 i l]
    exact Finset.sum_congr rfl fun i _ => integral_finsetSum _ fun l _ => iP1 i l
  have hT2 : ∫ z, (∑ i, ∑ j, fderiv ℝ (fun w => fderiv ℝ (fun w' => a w' i j * φ w') w
      (heatSpaceDirection (b i))) z (heatSpaceDirection (b j)) * u k z) =
      ∑ i, ∑ j, ∫ z, a z i j * φ z * fderiv ℝ (fun w => fderiv ℝ (u k) w
        (heatSpaceDirection (b j))) z (heatSpaceDirection (b i)) := by
    rw [integral_finsetSum _ fun i _ => integrable_finsetSum _ fun j _ => iW2 i j]
    refine Finset.sum_congr rfl fun i _ => ?_
    rw [integral_finsetSum _ fun j _ => iW2 i j]
    exact Finset.sum_congr rfl fun j _ => ibp_2 i j
  have hT1 : ∫ z, (∑ i, ∑ l, fderiv ℝ (fun w => B w i k l * φ w) z (heatSpaceDirection (b i)) *
      u l z) = -∑ i, ∑ l, ∫ z, B z i k l * φ z * fderiv ℝ (u l) z (heatSpaceDirection (b i)) := by
    rw [integral_finsetSum _ fun i _ => integrable_finsetSum _ fun l _ => iW1 i l,
      ← Finset.sum_neg_distrib]
    refine Finset.sum_congr rfl fun i _ => ?_
    rw [integral_finsetSum _ fun l _ => iW1 i l, ← Finset.sum_neg_distrib]
    exact Finset.sum_congr rfl fun l _ => ibp_1 i l
  -- integrate the equation
  have heq : ∫ z, φ z * fderiv ℝ (u k) z (heatTimeDirection (V := E3)) =
      (∫ z, (∑ i, ∑ j, a z i j * φ z * fderiv ℝ (fun w => fderiv ℝ (u k) w
        (heatSpaceDirection (b j))) z (heatSpaceDirection (b i)))) +
      (∫ z, (∑ i, ∑ l, B z i k l * φ z * fderiv ℝ (u l) z (heatSpaceDirection (b i)))) +
      (∫ z, ∑ l, C z k l * φ z * u l z) - ∫ z, q k z * φ z := by
    have h1 := integral_sub ((iS2.add iS1).add iP0) iPq
    have h2 := integral_add (iS2.add iS1) iP0
    have h3 := integral_add iS2 iS1
    simp only [Pi.add_apply] at h1 h2 h3
    rw [integral_congr_ae (Eventually.of_forall hpt)]
    linarith
  -- the weak integrand as a sum of the integrated pieces
  have hW : ∀ z, weakHeatIntegrand (fun l => u l z) (fderiv ℝ φ z (heatTimeDirection (V := E3)))
      (fun i j => fderiv ℝ (fun w => fderiv ℝ (fun w' => a w' i j * φ w') w
        (heatSpaceDirection (b i))) z (heatSpaceDirection (b j)))
      (fun i l => fderiv ℝ (fun w => B w i k l * φ w) z (heatSpaceDirection (b i)))
      (fun l => C z k l * φ z) k =
      fderiv ℝ φ z (heatTimeDirection (V := E3)) * u k z +
      (∑ i, ∑ j, fderiv ℝ (fun w => fderiv ℝ (fun w' => a w' i j * φ w') w
        (heatSpaceDirection (b i))) z (heatSpaceDirection (b j)) * u k z) -
      (∑ i, ∑ l, fderiv ℝ (fun w => B w i k l * φ w) z (heatSpaceDirection (b i)) * u l z) +
      ∑ l, C z k l * φ z * u l z := by
    intro z
    simp only [weakHeatIntegrand]
    have e2 : u k z * (∑ i, ∑ j, fderiv ℝ (fun w => fderiv ℝ (fun w' => a w' i j * φ w') w
        (heatSpaceDirection (b i))) z (heatSpaceDirection (b j))) =
        ∑ i, ∑ j, fderiv ℝ (fun w => fderiv ℝ (fun w' => a w' i j * φ w') w
          (heatSpaceDirection (b i))) z (heatSpaceDirection (b j)) * u k z := by
      rw [Finset.mul_sum]
      exact Finset.sum_congr rfl fun i _ => by
        rw [Finset.mul_sum]
        exact Finset.sum_congr rfl fun j _ => by ring
    have e1 : (∑ i, ∑ l, u l z *
        fderiv ℝ (fun w => B w i k l * φ w) z (heatSpaceDirection (b i))) =
        ∑ i, ∑ l, fderiv ℝ (fun w => B w i k l * φ w) z (heatSpaceDirection (b i)) * u l z :=
      Finset.sum_congr rfl fun i _ => Finset.sum_congr rfl fun l _ => by ring
    rw [e2, e1]
    ring
  have iW : Integrable (fun z => fderiv ℝ φ z (heatTimeDirection (V := E3)) * u k z +
      (∑ i, ∑ j, fderiv ℝ (fun w => fderiv ℝ (fun w' => a w' i j * φ w') w
        (heatSpaceDirection (b i))) z (heatSpaceDirection (b j)) * u k z) -
      (∑ i, ∑ l, fderiv ℝ (fun w => B w i k l * φ w) z (heatSpaceDirection (b i)) * u l z) +
      ∑ l, C z k l * φ z * u l z) :=
    ((iWt.add iT2).sub iT1).add iP0
  refine ⟨iW.congr (Eventually.of_forall fun z => (hW z).symm), ?_⟩
  have g1 := integral_add ((iWt.add iT2).sub iT1) iP0
  have g2 := integral_sub (iWt.add iT2) iT1
  have g3 := integral_add iWt iT2
  simp only [Pi.add_apply, Pi.sub_apply] at g1 g2 g3
  rw [integral_congr_ae (Eventually.of_forall hW)]
  rw [hT2] at g3
  rw [hT1] at g2
  rw [hS2, hS1] at heq
  linarith

/-- Passage to the limit in the weak heat identity: C⁰ convergence of the solutions and
pointwise bounded convergence of the adjoint data on a compact set containing the support,
with source integrals tending to zero, give the homogeneous identity for the limit. -/
theorem weak_heat_limit {K : Set ST} (hK : IsCompact K) {φ : ST → ℝ} (hφ : ContDiff ℝ 1 φ)
    (hφK : tsupport φ ⊆ K) (k : Fin 3)
    (u : ℕ → Fin 3 → ST → ℝ) (d2 : ℕ → ST → Fin 3 → Fin 3 → ℝ)
    (d1 : ℕ → ST → Fin 3 → Fin 3 → ℝ) (cφ : ℕ → ST → Fin 3 → ℝ) (s : ℕ → ℝ)
    (v : Fin 3 → ST → ℝ) (d2l : ST → Fin 3 → Fin 3 → ℝ) (d1l : ST → Fin 3 → Fin 3 → ℝ)
    (cφl : ST → Fin 3 → ℝ)
    (hu : ∀ z ∈ K, ∀ l, Tendsto (fun n => u n l z) atTop (𝓝 (v l z)))
    (hd2 : ∀ z ∈ K, ∀ i j, Tendsto (fun n => d2 n z i j) atTop (𝓝 (d2l z i j)))
    (hd1 : ∀ z ∈ K, ∀ i l, Tendsto (fun n => d1 n z i l) atTop (𝓝 (d1l z i l)))
    (hc : ∀ z ∈ K, ∀ l, Tendsto (fun n => cφ n z l) atTop (𝓝 (cφl z l)))
    {Au M2 M1 M0 : ℝ} (hub : ∀ n, ∀ z ∈ K, ∀ l, |u n l z| ≤ Au)
    (hd2b : ∀ n, ∀ z ∈ K, ∀ i j, |d2 n z i j| ≤ M2)
    (hd1b : ∀ n, ∀ z ∈ K, ∀ i l, |d1 n z i l| ≤ M1)
    (hcb : ∀ n, ∀ z ∈ K, ∀ l, |cφ n z l| ≤ M0)
    (h0 : ∀ n z, z ∉ K → d2 n z = 0 ∧ d1 n z = 0 ∧ cφ n z = 0)
    (h0l : ∀ z, z ∉ K → d2l z = 0 ∧ d1l z = 0 ∧ cφl z = 0)
    (hint : ∀ n, Integrable (fun z => weakHeatIntegrand (fun l => u n l z)
      (fderiv ℝ φ z (heatTimeDirection (V := E3))) (d2 n z) (d1 n z) (cφ n z) k))
    (hid : ∀ n, ∫ z, weakHeatIntegrand (fun l => u n l z)
      (fderiv ℝ φ z (heatTimeDirection (V := E3))) (d2 n z) (d1 n z) (cφ n z) k = s n)
    (hs : Tendsto s atTop (𝓝 0)) :
    ∫ z, weakHeatIntegrand (fun l => v l z) (fderiv ℝ φ z (heatTimeDirection (V := E3)))
      (d2l z) (d1l z) (cφl z) k = 0 := by
  have hdt0 : ∀ z, z ∉ K → fderiv ℝ φ z (heatTimeDirection (V := E3)) = 0 := by
    intro z hz
    simp [fderiv_eq_zero_off_tsupport (fun h => hz (hφK h))]
  have hdtc : Continuous (fun z => fderiv ℝ φ z (heatTimeDirection (V := E3))) :=
    (hφ.continuous_fderiv one_ne_zero).clm_apply continuous_const
  obtain ⟨Mt, hMt⟩ := hK.exists_bound_of_continuousOn hdtc.continuousOn
  have hzero : ∀ (w : Fin 3 → ℝ) (dt : ℝ) (e2 : Fin 3 → Fin 3 → ℝ) (e1 : Fin 3 → Fin 3 → ℝ)
      (c : Fin 3 → ℝ), dt = 0 → e2 = 0 → e1 = 0 → c = 0 →
      weakHeatIntegrand w dt e2 e1 c k = 0 := by
    intro w dt e2 e1 c hdt he2 he1 hc0
    subst hdt he2 he1 hc0
    simp [weakHeatIntegrand]
  have hsum9 : ∀ M : ℝ, ∑ i : Fin 3, ∑ j : Fin 3, M = 9 * M := fun M => by
    simp only [Finset.sum_const, Finset.card_univ, Fintype.card_fin, nsmul_eq_mul,
      Nat.cast_ofNat]
    ring
  have hsum3 : ∀ M : ℝ, ∑ l : Fin 3, M = 3 * M := fun M => by
    simp only [Finset.sum_const, Finset.card_univ, Fintype.card_fin, nsmul_eq_mul,
      Nat.cast_ofNat]
  have hbound : ∀ n z, z ∈ K → |weakHeatIntegrand (fun l => u n l z)
      (fderiv ℝ φ z (heatTimeDirection (V := E3))) (d2 n z) (d1 n z) (cφ n z) k| ≤
      Au * Mt + Au * (9 * M2) + 9 * (Au * M1) + 3 * (M0 * Au) := by
    intro n z hz
    have hA : 0 ≤ Au := le_trans (abs_nonneg _) (hub n z hz k)
    have hdt : |fderiv ℝ φ z (heatTimeDirection (V := E3))| ≤ Mt := by
      simpa [Real.norm_eq_abs] using hMt z hz
    have h2 : |∑ i, ∑ j, d2 n z i j| ≤ 9 * M2 := by
      calc |∑ i, ∑ j, d2 n z i j| ≤ ∑ i, |∑ j, d2 n z i j| := Finset.abs_sum_le_sum_abs _ _
        _ ≤ ∑ i : Fin 3, ∑ j : Fin 3, |d2 n z i j| :=
            Finset.sum_le_sum fun i _ => Finset.abs_sum_le_sum_abs _ _
        _ ≤ ∑ i : Fin 3, ∑ j : Fin 3, M2 :=
            Finset.sum_le_sum fun i _ => Finset.sum_le_sum fun j _ => hd2b n z hz i j
        _ = 9 * M2 := hsum9 M2
    have h1 : |∑ i, ∑ l, u n l z * d1 n z i l| ≤ 9 * (Au * M1) := by
      calc |∑ i, ∑ l, u n l z * d1 n z i l| ≤ ∑ i, |∑ l, u n l z * d1 n z i l| :=
            Finset.abs_sum_le_sum_abs _ _
        _ ≤ ∑ i : Fin 3, ∑ l : Fin 3, |u n l z * d1 n z i l| :=
            Finset.sum_le_sum fun i _ => Finset.abs_sum_le_sum_abs _ _
        _ ≤ ∑ i : Fin 3, ∑ l : Fin 3, Au * M1 :=
            Finset.sum_le_sum fun i _ => Finset.sum_le_sum fun l _ => by
              rw [abs_mul]
              exact mul_le_mul (hub n z hz l) (hd1b n z hz i l) (abs_nonneg _) hA
        _ = 9 * (Au * M1) := hsum9 _
    have h00 : |∑ l, cφ n z l * u n l z| ≤ 3 * (M0 * Au) := by
      calc |∑ l, cφ n z l * u n l z| ≤ ∑ l, |cφ n z l * u n l z| :=
            Finset.abs_sum_le_sum_abs _ _
        _ ≤ ∑ l : Fin 3, M0 * Au := Finset.sum_le_sum fun l _ => by
              rw [abs_mul]
              exact mul_le_mul (hcb n z hz l) (hub n z hz l) (abs_nonneg _)
                (le_trans (abs_nonneg _) (hcb n z hz l))
        _ = 3 * (M0 * Au) := hsum3 _
    have ht1 : |u n k z * fderiv ℝ φ z (heatTimeDirection (V := E3))| ≤ Au * Mt := by
      rw [abs_mul]
      exact mul_le_mul (hub n z hz k) hdt (abs_nonneg _) hA
    have ht2 : |u n k z * ∑ i, ∑ j, d2 n z i j| ≤ Au * (9 * M2) := by
      rw [abs_mul]
      exact mul_le_mul (hub n z hz k) h2 (abs_nonneg _) hA
    simp only [weakHeatIntegrand]
    have t1 := abs_add_le (u n k z * fderiv ℝ φ z (heatTimeDirection (V := E3)) +
      u n k z * (∑ i, ∑ j, d2 n z i j) - ∑ i, ∑ l, u n l z * d1 n z i l)
      (∑ l, cφ n z l * u n l z)
    have t2 : |u n k z * fderiv ℝ φ z (heatTimeDirection (V := E3)) +
        u n k z * (∑ i, ∑ j, d2 n z i j) - ∑ i, ∑ l, u n l z * d1 n z i l| ≤
        |u n k z * fderiv ℝ φ z (heatTimeDirection (V := E3)) +
          u n k z * (∑ i, ∑ j, d2 n z i j)| + |∑ i, ∑ l, u n l z * d1 n z i l| := by
      simpa [sub_eq_add_neg, abs_neg] using abs_add_le
        (u n k z * fderiv ℝ φ z (heatTimeDirection (V := E3)) +
          u n k z * (∑ i, ∑ j, d2 n z i j)) (-(∑ i, ∑ l, u n l z * d1 n z i l))
    have t3 := abs_add_le (u n k z * fderiv ℝ φ z (heatTimeDirection (V := E3)))
      (u n k z * (∑ i, ∑ j, d2 n z i j))
    linarith
  have hKm : MeasurableSet K := hK.isClosed.measurableSet
  have hbint : Integrable (K.indicator fun _ =>
      Au * Mt + Au * (9 * M2) + 9 * (Au * M1) + 3 * (M0 * Au)) :=
    (integrable_indicator_iff hKm).mpr (integrableOn_const hK.measure_lt_top.ne)
  have hlim := tendsto_integral_filter_of_dominated_convergence
    (f := fun z => weakHeatIntegrand (fun l => v l z)
      (fderiv ℝ φ z (heatTimeDirection (V := E3))) (d2l z) (d1l z) (cφl z) k)
    (K.indicator fun _ => Au * Mt + Au * (9 * M2) + 9 * (Au * M1) + 3 * (M0 * Au))
    (Eventually.of_forall fun n => (hint n).aestronglyMeasurable)
    (Eventually.of_forall fun n => Eventually.of_forall fun z => by
      by_cases hz : z ∈ K
      · rw [indicator_of_mem hz, Real.norm_eq_abs]
        exact hbound n z hz
      · rw [indicator_of_notMem hz, norm_le_zero_iff]
        obtain ⟨e2, e1, ec⟩ := h0 n z hz
        exact hzero _ _ _ _ _ (hdt0 z hz) e2 e1 ec)
    hbint (Eventually.of_forall fun z => by
      by_cases hz : z ∈ K
      · simp only [weakHeatIntegrand]
        exact (((hu z hz k).mul tendsto_const_nhds).add ((hu z hz k).mul
          (tendsto_finsetSum _ fun i _ => tendsto_finsetSum _ fun j _ => hd2 z hz i j))).sub
          (tendsto_finsetSum _ fun i _ => tendsto_finsetSum _ fun l _ =>
            (hu z hz l).mul (hd1 z hz i l)) |>.add
          (tendsto_finsetSum _ fun l _ => (hc z hz l).mul (hu z hz l))
      · obtain ⟨e2l, e1l, ecl⟩ := h0l z hz
        rw [hzero _ _ _ _ _ (hdt0 z hz) e2l e1l ecl]
        refine tendsto_const_nhds.congr fun n => ?_
        obtain ⟨e2, e1, ec⟩ := h0 n z hz
        exact (hzero _ _ _ _ _ (hdt0 z hz) e2 e1 ec).symm)
  exact tendsto_nhds_unique (hlim.congr hid) hs

end BryantVerification.ParabolicLp
