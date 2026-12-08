import BryantSymmetry.WeakBracketIdentity

/-! Passage to the limit in the weak bracket identity.

If the coordinates of the fields and of the axes converge pointwise on a set containing
the support of the test function, the connection forms converge, all of them are
uniformly bounded there, the Ricci endomorphisms are uniformly bounded and their factor
c tends to zero, and the integrals of the bracket tend to zero, then the limit satisfies
the weak identity with the Ricci part removed. Dominated convergence is used; no
convergence of derivatives is assumed. -/
noncomputable section
set_option autoImplicit false
open Bundle Manifold Set Filter MeasureTheory Function
open scoped Manifold ContDiff Topology
namespace BryantVerification.ParabolicLp
open BryantVerification.UpstreamAdapter BryantVerification.VectorTransport
set_option maxHeartbeats 1600000
local notation "E3" => EuclideanSpace ℝ (Fin 3)
local notation "ST" => WithLp 2 (ℝ × E3)

theorem tendsto_clm_eval {ι : Type*} {l : Filter ι} {X Y : Type*} [NormedAddCommGroup X]
    [NormedSpace ℝ X] [NormedAddCommGroup Y] [NormedSpace ℝ Y] {L : ι → X →L[ℝ] Y} {x : ι → X}
    {L₀ : X →L[ℝ] Y} {x₀ : X} (hL : Tendsto L l (𝓝 L₀)) (hx : Tendsto x l (𝓝 x₀)) :
    Tendsto (fun n => L n (x n)) l (𝓝 (L₀ x₀)) :=
  ((continuous_fst.clm_apply continuous_snd).tendsto (L₀, x₀)).comp (hL.prodMk_nhds hx)

theorem weakBracketMain_tendsto {ι : Type*} {l : Filter ι} {u w : ι → Model 3}
    {cf : ι → Model 3 →L[ℝ] Model 3 →L[ℝ] Model 3} {u₀ w₀ : Model 3}
    {cf₀ : Model 3 →L[ℝ] Model 3 →L[ℝ] Model 3} (hu : Tendsto u l (𝓝 u₀))
    (hw : Tendsto w l (𝓝 w₀)) (hcf : Tendsto cf l (𝓝 cf₀)) (φ : ℝ) (dφ : Fin 3 → ℝ) (k : Fin 3) :
    Tendsto (fun n => weakBracketMain (u n) (w n) (cf n) φ dφ k) l
      (𝓝 (weakBracketMain u₀ w₀ cf₀ φ dφ k)) := by
  unfold weakBracketMain
  have huk : Tendsto (fun n => u n k) l (𝓝 (u₀ k)) :=
    (continuous_apply k).continuousAt.tendsto.comp hu
  have hwj (j : Fin 3) : Tendsto (fun n => w n j) l (𝓝 (w₀ j)) :=
    (continuous_apply j).continuousAt.tendsto.comp hw
  have hcfe (j : Fin 3) : Tendsto (fun n => cf n (localModelBasis j) (w n) j) l
      (𝓝 (cf₀ (localModelBasis j) w₀ j)) :=
    (continuous_apply j).continuousAt.tendsto.comp
      (tendsto_clm_eval (tendsto_clm_eval hcf tendsto_const_nhds) hw)
  have hcfw : Tendsto (fun n => cf n (w n) (u n) k) l (𝓝 (cf₀ w₀ u₀ k)) :=
    (continuous_apply k).continuousAt.tendsto.comp (tendsto_clm_eval (tendsto_clm_eval hcf hw) hu)
  exact (((huk.mul (tendsto_finsetSum _ fun j _ => hcfe j)).mul_const φ).sub
    (huk.mul (tendsto_finsetSum _ fun j _ => (hwj j).mul_const (dφ j)))).add (hcfw.mul_const φ)

theorem abs_component_le (u : Model 3) (k : Fin 3) : |u k| ≤ ‖u‖ := by
  simpa [Real.norm_eq_abs] using norm_le_pi_norm u k

theorem norm_localModelBasis (j : Fin 3) : ‖localModelBasis j‖ = 1 := by
  rw [localModelBasis, Pi.norm_single, norm_one]

theorem abs_weakBracketMain_le (u w : Model 3) (cf : Model 3 →L[ℝ] Model 3 →L[ℝ] Model 3)
    (φ : ℝ) (dφ : Fin 3 → ℝ) (k : Fin 3) {Au Aw Gc : ℝ} (hAu : 0 ≤ Au) (hAw : 0 ≤ Aw)
    (hGc : 0 ≤ Gc) (hu : ‖u‖ ≤ Au) (hw : ‖w‖ ≤ Aw) (hcf : ‖cf‖ ≤ Gc) :
    |weakBracketMain u w cf φ dφ k| ≤ 4 * Au * Gc * Aw * |φ| + Au * Aw * ∑ j, |dφ j| := by
  have h1 : |u k| ≤ Au := (abs_component_le u k).trans hu
  have h2 (j : Fin 3) : |cf (localModelBasis j) w j| ≤ Gc * Aw := by
    calc |cf (localModelBasis j) w j| ≤ ‖cf (localModelBasis j) w‖ := abs_component_le _ j
      _ ≤ ‖cf (localModelBasis j)‖ * ‖w‖ := (cf (localModelBasis j)).le_opNorm w
      _ ≤ ‖cf‖ * ‖localModelBasis j‖ * ‖w‖ :=
          mul_le_mul_of_nonneg_right (cf.le_opNorm _) (norm_nonneg _)
      _ ≤ Gc * Aw := by
          rw [norm_localModelBasis, mul_one]
          exact mul_le_mul hcf hw (norm_nonneg _) hGc
  have h3 (j : Fin 3) : |w j| ≤ Aw := (abs_component_le w j).trans hw
  have h4 : |cf w u k| ≤ Gc * Aw * Au := by
    calc |cf w u k| ≤ ‖cf w u‖ := abs_component_le _ k
      _ ≤ ‖cf w‖ * ‖u‖ := (cf w).le_opNorm u
      _ ≤ ‖cf‖ * ‖w‖ * ‖u‖ := mul_le_mul_of_nonneg_right (cf.le_opNorm _) (norm_nonneg _)
      _ ≤ Gc * Aw * Au := by gcongr
  have hS : |∑ j, cf (localModelBasis j) w j| ≤ 3 * (Gc * Aw) := by
    calc |∑ j, cf (localModelBasis j) w j| ≤ ∑ j, |cf (localModelBasis j) w j| :=
          Finset.abs_sum_le_sum_abs _ _
      _ ≤ ∑ _j : Fin 3, Gc * Aw := Finset.sum_le_sum fun j _ => h2 j
      _ = 3 * (Gc * Aw) := by simp
  have hT : |∑ j, w j * dφ j| ≤ Aw * ∑ j, |dφ j| := by
    calc |∑ j, w j * dφ j| ≤ ∑ j, |w j * dφ j| := Finset.abs_sum_le_sum_abs _ _
      _ ≤ ∑ j, Aw * |dφ j| := Finset.sum_le_sum fun j _ => by
          rw [abs_mul]
          exact mul_le_mul_of_nonneg_right (h3 j) (abs_nonneg _)
      _ = Aw * ∑ j, |dφ j| := by rw [Finset.mul_sum]
  unfold weakBracketMain
  calc |u k * (∑ j, cf (localModelBasis j) w j) * φ - u k * (∑ j, w j * dφ j) + cf w u k * φ|
      ≤ |u k * (∑ j, cf (localModelBasis j) w j) * φ| + |u k * (∑ j, w j * dφ j)| +
          |cf w u k * φ| := by
        refine (abs_add_le _ _).trans ?_
        gcongr
        exact abs_sub _ _
    _ ≤ Au * (3 * (Gc * Aw)) * |φ| + Au * (Aw * ∑ j, |dφ j|) + Gc * Aw * Au * |φ| := by
        rw [abs_mul, abs_mul, abs_mul, abs_mul]
        gcongr
    _ = 4 * Au * Gc * Aw * |φ| + Au * Aw * ∑ j, |dφ j| := by ring

theorem abs_weakBracketRicci_le (u : Model 3) (rc : Model 3 →L[ℝ] Model 3) (φ : ℝ) (k : Fin 3)
    {Au S : ℝ} (hAu : 0 ≤ Au) (hS : 0 ≤ S) (hu : ‖u‖ ≤ Au) (hrc : ‖rc‖ ≤ S) :
    |weakBracketRicci u rc φ k| ≤ 4 * Au * S * |φ| := by
  have h1 : |u k| ≤ Au := (abs_component_le u k).trans hu
  have h2 (j : Fin 3) : |rc (localModelBasis j) j| ≤ S := by
    calc |rc (localModelBasis j) j| ≤ ‖rc (localModelBasis j)‖ := abs_component_le _ j
      _ ≤ ‖rc‖ * ‖localModelBasis j‖ := rc.le_opNorm _
      _ ≤ S := by rw [norm_localModelBasis, mul_one]; exact hrc
  have h3 : |rc u k| ≤ S * Au := by
    calc |rc u k| ≤ ‖rc u‖ := abs_component_le _ k
      _ ≤ ‖rc‖ * ‖u‖ := rc.le_opNorm u
      _ ≤ S * Au := by gcongr
  have hS3 : |∑ j, rc (localModelBasis j) j| ≤ 3 * S := by
    calc |∑ j, rc (localModelBasis j) j| ≤ ∑ j, |rc (localModelBasis j) j| :=
          Finset.abs_sum_le_sum_abs _ _
      _ ≤ ∑ _j : Fin 3, S := Finset.sum_le_sum fun j _ => h2 j
      _ = 3 * S := by simp
  unfold weakBracketRicci
  calc |u k * (∑ j, rc (localModelBasis j) j) * φ + rc u k * φ|
      ≤ |u k * (∑ j, rc (localModelBasis j) j) * φ| + |rc u k * φ| := abs_add_le _ _
    _ ≤ Au * (3 * S) * |φ| + S * Au * |φ| := by
        rw [abs_mul, abs_mul, abs_mul]
        gcongr
    _ = 4 * Au * S * |φ| := by ring

/-- The limit of the weak bracket identity. -/
theorem weak_bracket_limit {K : Set ST} {φ : ST → ℝ} (hφ : ContDiff ℝ 1 φ) (hφc : HasCompactSupport φ)
    (hφK : tsupport φ ⊆ K) (b : OrthonormalBasis (Fin 3) ℝ E3) (k : Fin 3)
    (u w : ℕ → ST → Model 3) (rc : ℕ → ST → Model 3 →L[ℝ] Model 3)
    (cf : ℕ → ST → Model 3 →L[ℝ] Model 3 →L[ℝ] Model 3) (c : ℕ → ℝ)
    (v W : ST → Model 3) (cfl : ST → Model 3 →L[ℝ] Model 3 →L[ℝ] Model 3)
    (hc : Tendsto c atTop (𝓝 0))
    (hu : ∀ z ∈ K, Tendsto (fun n => u n z) atTop (𝓝 (v z)))
    (hw : ∀ z ∈ K, Tendsto (fun n => w n z) atTop (𝓝 (W z)))
    (hcf : ∀ z ∈ K, Tendsto (fun n => cf n z) atTop (𝓝 (cfl z)))
    {Au Aw S Gc : ℝ} (hAu : 0 ≤ Au) (hAw : 0 ≤ Aw) (hS : 0 ≤ S) (hGc : 0 ≤ Gc)
    (hub : ∀ n, ∀ z ∈ K, ‖u n z‖ ≤ Au) (hwb : ∀ n, ∀ z ∈ K, ‖w n z‖ ≤ Aw)
    (hrcb : ∀ n, ∀ z ∈ K, ‖rc n z‖ ≤ S) (hcfb : ∀ n, ∀ z ∈ K, ‖cf n z‖ ≤ Gc)
    (hmain : ∀ n, Integrable (fun z => weakBracketMain (u n z) (w n z) (cf n z) (φ z)
      (fun j => fderiv ℝ φ z (heatSpaceDirection (b j))) k))
    (hricci : ∀ n, Integrable (fun z => weakBracketRicci (u n z) (rc n z) (φ z) k))
    (hlim : Tendsto (fun n => ∫ z, (weakBracketMain (u n z) (w n z) (cf n z) (φ z)
      (fun j => fderiv ℝ φ z (heatSpaceDirection (b j))) k -
        c n * weakBracketRicci (u n z) (rc n z) (φ z) k)) atTop (𝓝 0)) :
    ∫ z, weakBracketMain (v z) (W z) (cfl z) (φ z)
      (fun j => fderiv ℝ φ z (heatSpaceDirection (b j))) k = 0 := by
  have hφ0 : ∀ z, z ∉ K → φ z = 0 := fun z hz => image_eq_zero_of_notMem_tsupport (fun h => hz (hφK h))
  have hdφ0 : ∀ z, z ∉ K → fderiv ℝ φ z = 0 :=
    fun z hz => fderiv_eq_zero_off_tsupport (fun h => hz (hφK h))
  have hφint : Integrable (fun z => |φ z|) := (hφ.continuous.integrable_of_hasCompactSupport hφc).abs
  have hdφint : Integrable (fun z => ∑ j, |fderiv ℝ φ z (heatSpaceDirection (b j))|) := by
    refine integrable_finsetSum _ fun j _ => ?_
    have hcont : Continuous (fun z => fderiv ℝ φ z (heatSpaceDirection (b j))) :=
      (hφ.continuous_fderiv one_ne_zero).clm_apply continuous_const
    refine (hcont.integrable_of_hasCompactSupport ?_).abs
    exact hφc.mono' (fun z hz => by
      by_contra h
      exact hz (by simp [fderiv_eq_zero_off_tsupport h]))
  -- the Ricci part vanishes in the limit
  have hR : Tendsto (fun n => ∫ z, c n * weakBracketRicci (u n z) (rc n z) (φ z) k) atTop (𝓝 0) := by
    have hbd (n : ℕ) : ‖∫ z, c n * weakBracketRicci (u n z) (rc n z) (φ z) k‖ ≤
        |c n| * ∫ z, 4 * Au * S * |φ z| := by
      rw [integral_const_mul, norm_mul, Real.norm_eq_abs]
      gcongr
      refine (norm_integral_le_integral_norm _).trans (integral_mono_of_nonneg
        (Eventually.of_forall fun z => norm_nonneg _) (hφint.const_mul _) (Eventually.of_forall ?_))
      intro z
      by_cases hz : z ∈ K
      · simpa [Real.norm_eq_abs] using
          abs_weakBracketRicci_le (u n z) (rc n z) (φ z) k hAu hS (hub n z hz) (hrcb n z hz)
      · simp [weakBracketRicci, hφ0 z hz]
    refine squeeze_zero_norm hbd ?_
    simpa using (hc.abs.mul_const (∫ z, 4 * Au * S * |φ z|))
  -- hence the main part tends to zero
  have hM0 : Tendsto (fun n => ∫ z, weakBracketMain (u n z) (w n z) (cf n z) (φ z)
      (fun j => fderiv ℝ φ z (heatSpaceDirection (b j))) k) atTop (𝓝 0) := by
    have hsum := hlim.add hR
    rw [zero_add] at hsum
    refine Tendsto.congr (fun n => ?_) hsum
    have h := integral_sub (hmain n) ((hricci n).const_mul (c n))
    linarith
  -- dominated convergence for the main part
  have hDCT : Tendsto (fun n => ∫ z, weakBracketMain (u n z) (w n z) (cf n z) (φ z)
      (fun j => fderiv ℝ φ z (heatSpaceDirection (b j))) k) atTop
      (𝓝 (∫ z, weakBracketMain (v z) (W z) (cfl z) (φ z)
        (fun j => fderiv ℝ φ z (heatSpaceDirection (b j))) k)) := by
    refine tendsto_integral_of_dominated_convergence
      (fun z => 4 * Au * Gc * Aw * |φ z| + Au * Aw * ∑ j, |fderiv ℝ φ z (heatSpaceDirection (b j))|)
      (fun n => (hmain n).aestronglyMeasurable)
      ((hφint.const_mul _).add (hdφint.const_mul _)) (fun n => Eventually.of_forall fun z => ?_)
      (Eventually.of_forall fun z => ?_)
    · by_cases hz : z ∈ K
      · simpa [Real.norm_eq_abs] using abs_weakBracketMain_le (u n z) (w n z) (cf n z) (φ z)
          (fun j => fderiv ℝ φ z (heatSpaceDirection (b j))) k hAu hAw hGc
          (hub n z hz) (hwb n z hz) (hcfb n z hz)
      · simp [weakBracketMain, hφ0 z hz, hdφ0 z hz]
    · by_cases hz : z ∈ K
      · exact weakBracketMain_tendsto (hu z hz) (hw z hz) (hcf z hz) _ _ k
      · simp [weakBracketMain, hφ0 z hz, hdφ0 z hz]
  exact tendsto_nhds_unique hDCT hM0

/-- The main part of the integrand depends continuously on its data. -/
theorem continuousOn_weakBracketMain {s : Set ST} {u w : ST → Model 3}
    {cf : ST → Model 3 →L[ℝ] Model 3 →L[ℝ] Model 3} {φ : ST → ℝ} {dφ : ST → Fin 3 → ℝ}
    (hu : ContinuousOn u s) (hw : ContinuousOn w s) (hcf : ContinuousOn cf s)
    (hφ : ContinuousOn φ s) (hdφ : ContinuousOn dφ s) (k : Fin 3) :
    ContinuousOn (fun z => weakBracketMain (u z) (w z) (cf z) (φ z) (dφ z) k) s := by
  have hcomp (F : ST → Model 3) (hF : ContinuousOn F s) (j : Fin 3) :
      ContinuousOn (fun z => F z j) s :=
    (continuous_apply j).comp_continuousOn hF
  have h1 : ContinuousOn (fun z => ∑ j, cf z (localModelBasis j) (w z) j) s :=
    continuousOn_finsetSum _ fun j _ =>
      hcomp _ ((hcf.clm_apply continuousOn_const).clm_apply hw) j
  have h2 : ContinuousOn (fun z => ∑ j, w z j * dφ z j) s :=
    continuousOn_finsetSum _ fun j _ =>
      (hcomp w hw j).mul ((continuous_apply j).comp_continuousOn hdφ)
  have h3 : ContinuousOn (fun z => cf z (w z) (u z) k) s :=
    hcomp _ ((hcf.clm_apply hw).clm_apply hu) k
  unfold weakBracketMain
  exact ((((hcomp u hu k).mul h1).mul hφ).sub ((hcomp u hu k).mul h2)).add (h3.mul hφ)

/-- The Ricci part of the integrand depends continuously on its data. -/
theorem continuousOn_weakBracketRicci {s : Set ST} {u : ST → Model 3}
    {rc : ST → Model 3 →L[ℝ] Model 3} {φ : ST → ℝ}
    (hu : ContinuousOn u s) (hrc : ContinuousOn rc s) (hφ : ContinuousOn φ s) (k : Fin 3) :
    ContinuousOn (fun z => weakBracketRicci (u z) (rc z) (φ z) k) s := by
  have hcomp (F : ST → Model 3) (hF : ContinuousOn F s) (j : Fin 3) :
      ContinuousOn (fun z => F z j) s :=
    (continuous_apply j).comp_continuousOn hF
  have h1 : ContinuousOn (fun z => ∑ j, rc z (localModelBasis j) j) s :=
    continuousOn_finsetSum _ fun j _ => hcomp _ (hrc.clm_apply continuousOn_const) j
  have h2 : ContinuousOn (fun z => rc z (u z) k) s := hcomp _ (hrc.clm_apply hu) k
  unfold weakBracketRicci
  exact (((hcomp u hu k).mul h1).mul hφ).add (h2.mul hφ)

/-- The time defect c·∫u ∂ₜφ tends to zero when c tends to zero and u is bounded on a set
containing the support of the test function. -/
theorem tendsto_time_defect_zero {K : Set ST} {φ : ST → ℝ} (hφ : ContDiff ℝ 1 φ)
    (hφc : HasCompactSupport φ) (hφK : tsupport φ ⊆ K) (u : ℕ → ST → Model 3) (c : ℕ → ℝ)
    (hc : Tendsto c atTop (𝓝 0)) {Au : ℝ} (hub : ∀ n, ∀ z ∈ K, ‖u n z‖ ≤ Au)
    (k : Fin 3) :
    Tendsto (fun n => c n * ∫ z, u n z k * fderiv ℝ φ z (heatTimeDirection (V := E3)))
      atTop (𝓝 0) := by
  have hdt : Continuous (fun z => fderiv ℝ φ z (heatTimeDirection (V := E3))) :=
    (hφ.continuous_fderiv one_ne_zero).clm_apply continuous_const
  have hdt0 : ∀ z, z ∉ K → fderiv ℝ φ z (heatTimeDirection (V := E3)) = 0 := by
    intro z hz
    simp [fderiv_eq_zero_off_tsupport (fun h => hz (hφK h))]
  have hint : Integrable (fun z => Au * |fderiv ℝ φ z (heatTimeDirection (V := E3))|) := by
    refine ((hdt.integrable_of_hasCompactSupport ?_).abs).const_mul Au
    exact hφc.mono' (fun z hz => by
      by_contra h
      exact hz (by simp [fderiv_eq_zero_off_tsupport h]))
  have hbd (n : ℕ) : ‖c n * ∫ z, u n z k * fderiv ℝ φ z (heatTimeDirection (V := E3))‖ ≤
      |c n| * ∫ z, Au * |fderiv ℝ φ z (heatTimeDirection (V := E3))| := by
    rw [norm_mul, Real.norm_eq_abs]
    gcongr
    refine norm_integral_le_of_norm_le hint (Eventually.of_forall fun z => ?_)
    by_cases hz : z ∈ K
    · simp only [norm_mul, Real.norm_eq_abs]
      gcongr
      exact (abs_component_le (u n z) k).trans (hub n z hz)
    · simp [hdt0 z hz]
  refine squeeze_zero_norm hbd ?_
  simpa using hc.abs.mul_const (∫ z, Au * |fderiv ℝ φ z (heatTimeDirection (V := E3))|)

end BryantVerification.ParabolicLp
