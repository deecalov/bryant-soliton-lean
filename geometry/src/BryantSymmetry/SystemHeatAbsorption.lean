import BryantSymmetry.ScalarHeatInterior

/-! The interior `W^{2,1}_6` estimate for a parabolic system with scalar principal part.

Consider functions `u_k`, `k` in a finite index type, on a parabolic cylinder of radius
`R₀ ≤ 1` around the origin, solving

    ∂_t u_k - Σ a_ij ∂_i ∂_j u_k = Σ b_i,kl ∂_i u_l + Σ c_kl u_l + f_k,

the principal matrix being the same for all components, with bounded continuous lower order
coefficients `|b| ≤ β`, `|c| ≤ γ` and sources `f_k` in `L⁶`. The number of components is
arbitrary, so the accepted estimate for three components cannot be applied directly; each
component is treated as a scalar equation whose source contains the first derivatives of all
components (`lowerTerms_bound`), and these are absorbed on nested cylinders: with
`Φ(r) = (R₀ - r) Σ ‖∂ u_l‖_{L⁶(Q_r)}` the scalar estimate between the radii `r` and
`(r + R₀)/2` gives `Φ(r) ≤ 2A + Φ((r + R₀)/2)/2` as soon as `K N β R₀ ≤ 1/2`, and the finite
a priori bound of `Φ` is removed by iteration.

`system_interior_Wsix`: under the smallness of the radius there is a constant depending only
on the ellipticity bounds, `β`, `γ`, the number of components and `R₀` such that the `L⁶`
norms of `∂_t u_k`, `∂² u_k`, `∂ u_k` on the cylinder of radius `R₀/4` are bounded by the
constant times the sum of the `L⁶` norms of all `u_l` and `f_l` on the cylinder of radius
`R₀`. -/
noncomputable section
set_option autoImplicit false
open MeasureTheory Set Filter
open scoped Topology ContDiff
namespace BryantVerification.ParabolicJets
open BryantVerification.ParabolicLp
set_option maxHeartbeats 2000000
set_option backward.isDefEq.respectTransparency false
local notation "E3" => EuclideanSpace ℝ (Fin 3)
local notation "ST3" => WithLp 2 (ℝ × E3)
local notation "M3" => Matrix (Fin 3) (Fin 3) ℝ

variable {ι : Type*} [Fintype ι]

/-- The lower order terms and the source of the system. -/
def lowerTerms (b : Fin 3 → ι → ι → ST3 → ℂ) (c : ι → ι → ST3 → ℂ) (f : ι → ST3 → ℂ)
    (u : ι → ST3 → ℂ) (k : ι) (z : ST3) : ℂ :=
  (∑ i, ∑ l, b i k l z * dv (sdir i) (u l) z) + (∑ l, c k l z * u l z) + f k z

/-- A coefficient continuous and bounded on a measurable set times an `L⁶` function. -/
theorem indicator_mul_bound {Ω : Set ST3} (hΩ : MeasurableSet Ω) {c₀ g : ST3 → ℂ} {K : ℝ}
    (hc₀ : ContinuousOn c₀ Ω) (hK : 0 ≤ K) (hb : ∀ z ∈ Ω, ‖c₀ z‖ ≤ K)
    (hg : MemLp (Ω.indicator g) 6 volume) :
    MemLp (Ω.indicator (fun z => c₀ z * g z)) 6 volume ∧
      lpNorm (Ω.indicator (fun z => c₀ z * g z)) 6 volume ≤
        K * lpNorm (Ω.indicator g) 6 volume := by
  have hm : AEStronglyMeasurable (Ω.indicator c₀) volume :=
    (aestronglyMeasurable_indicator_iff hΩ).mpr (hc₀.aestronglyMeasurable hΩ)
  have hi : Ω.indicator (fun z => c₀ z * g z) =
      Ω.indicator (fun z => Ω.indicator c₀ z * g z) := by
    apply indicator_congr
    intro z hz
    change c₀ z * g z = Ω.indicator c₀ z * g z
    rw [indicator_of_mem hz]
  rw [hi]
  exact restricted_bounded_mul _ _ _ hK hg hm (fun z hz => by
    rw [indicator_of_mem hz]
    exact hb z hz)

/-- The lower order terms and the source are in `L⁶` on a cylinder, with the bound by the
first derivatives, the values and the source. -/
theorem lowerTerms_bound {ρ s β γ : ℝ} (hρ : 0 < ρ) (hρs : ρ < s) (hβ : 0 ≤ β) (hγ : 0 ≤ γ)
    (u : ι → ST3 → ℂ) (hu : ∀ k, ContDiffOn ℝ ∞ (u k) (parabolicCylinder s))
    (b : Fin 3 → ι → ι → ST3 → ℂ) (c : ι → ι → ST3 → ℂ) (f : ι → ST3 → ℂ)
    (hbc : ∀ i k l, ContinuousOn (b i k l) (parabolicCylinder ρ))
    (hcc : ∀ k l, ContinuousOn (c k l) (parabolicCylinder ρ))
    (hbb : ∀ i k l, ∀ z ∈ parabolicCylinder ρ, ‖b i k l z‖ ≤ β)
    (hcb : ∀ k l, ∀ z ∈ parabolicCylinder ρ, ‖c k l z‖ ≤ γ)
    (hf : ∀ k, MemLp ((parabolicCylinder ρ).indicator (f k)) 6 volume) (k : ι) :
    MemLp ((parabolicCylinder ρ).indicator (lowerTerms b c f u k)) 6 volume ∧
      nV (lowerTerms b c f u k) (parabolicCylinder ρ) ≤
        β * (∑ l, nG (u l) (parabolicCylinder ρ)) +
          γ * (∑ l, nV (u l) (parabolicCylinder ρ)) + nV (f k) (parabolicCylinder ρ) := by
  classical
  have hΩ := (parabolicCylinder_open (V := E3) ρ).measurableSet
  have hmem := fun l => local_smooth_memLp hρ.le hρs (u l) (hu l)
  have h1 : ∀ i l, MemLp ((parabolicCylinder ρ).indicator
        (fun z => b i k l z * dv (sdir i) (u l) z)) 6 volume ∧
      lpNorm ((parabolicCylinder ρ).indicator
        (fun z => b i k l z * dv (sdir i) (u l) z)) 6 volume ≤
        β * nV (dv (sdir i) (u l)) (parabolicCylinder ρ) :=
    fun i l => indicator_mul_bound hΩ (hbc i k l) hβ (hbb i k l) ((hmem l).2.2.1 (stdFrame i))
  have h2 : ∀ l, MemLp ((parabolicCylinder ρ).indicator (fun z => c k l z * u l z)) 6 volume ∧
      lpNorm ((parabolicCylinder ρ).indicator (fun z => c k l z * u l z)) 6 volume ≤
        γ * nV (u l) (parabolicCylinder ρ) :=
    fun l => indicator_mul_bound hΩ (hcc k l) hγ (hcb k l) (hmem l).1
  have he : (parabolicCylinder ρ).indicator (lowerTerms b c f u k) =
      (∑ i, ∑ l, (parabolicCylinder ρ).indicator (fun z => b i k l z * dv (sdir i) (u l) z)) +
        (∑ l, (parabolicCylinder ρ).indicator (fun z => c k l z * u l z)) +
          (parabolicCylinder ρ).indicator (f k) := by
    funext z
    by_cases hz : z ∈ parabolicCylinder (V := E3) ρ
    · simp only [Pi.add_apply, Finset.sum_apply, indicator_of_mem hz, lowerTerms]
    · simp only [Pi.add_apply, Finset.sum_apply, indicator_of_notMem hz, Finset.sum_const_zero,
        add_zero]
  have hA : MemLp (∑ i, ∑ l, (parabolicCylinder ρ).indicator
      (fun z => b i k l z * dv (sdir i) (u l) z)) 6 volume :=
    memLp_finsetSum' _ fun i _ => memLp_finsetSum' _ fun l _ => (h1 i l).1
  have hB : MemLp (∑ l, (parabolicCylinder ρ).indicator (fun z => c k l z * u l z)) 6 volume :=
    memLp_finsetSum' _ fun l _ => (h2 l).1
  have hAn : lpNorm (∑ i, ∑ l, (parabolicCylinder ρ).indicator
      (fun z => b i k l z * dv (sdir i) (u l) z)) 6 volume ≤
        β * ∑ l, nG (u l) (parabolicCylinder ρ) := by
    calc _ ≤ ∑ i, lpNorm (∑ l, (parabolicCylinder ρ).indicator
          (fun z => b i k l z * dv (sdir i) (u l) z)) 6 volume :=
        lpNorm_sum_le (fun i _ => memLp_finsetSum' _ fun l _ => (h1 i l).1) (by norm_num)
      _ ≤ ∑ i, ∑ l, β * nV (dv (sdir i) (u l)) (parabolicCylinder ρ) :=
        Finset.sum_le_sum fun i _ =>
          (lpNorm_sum_le (fun l _ => (h1 i l).1) (by norm_num)).trans
            (Finset.sum_le_sum fun l _ => (h1 i l).2)
      _ = β * ∑ l, nG (u l) (parabolicCylinder ρ) := by
        rw [Finset.sum_comm, Finset.mul_sum]
        apply Finset.sum_congr rfl
        intro l _
        unfold nG
        rw [Finset.mul_sum]
  have hBn : lpNorm (∑ l, (parabolicCylinder ρ).indicator (fun z => c k l z * u l z)) 6 volume ≤
      γ * ∑ l, nV (u l) (parabolicCylinder ρ) := by
    rw [Finset.mul_sum]
    exact (lpNorm_sum_le (fun l _ => (h2 l).1) (by norm_num)).trans
      (Finset.sum_le_sum fun l _ => (h2 l).2)
  refine ⟨by rw [he]; exact (hA.add hB).add (hf k), ?_⟩
  change lpNorm ((parabolicCylinder ρ).indicator (lowerTerms b c f u k)) 6 volume ≤ _
  rw [he]
  calc _ ≤ lpNorm ((∑ i, ∑ l, (parabolicCylinder ρ).indicator
          (fun z => b i k l z * dv (sdir i) (u l) z)) +
          ∑ l, (parabolicCylinder ρ).indicator (fun z => c k l z * u l z)) 6 volume +
        lpNorm ((parabolicCylinder ρ).indicator (f k)) 6 volume :=
      lpNorm_add_le (hA.add hB) (by norm_num)
    _ ≤ _ := by
      have h3 := lpNorm_add_le (g := ∑ l, (parabolicCylinder ρ).indicator
        (fun z => c k l z * u l z)) hA (by norm_num : (1:ENNReal) ≤ 6)
      have h4 : nV (f k) (parabolicCylinder ρ) =
          lpNorm ((parabolicCylinder ρ).indicator (f k)) 6 volume := rfl
      linarith

/-- **The interior estimate for a system with scalar principal part.** -/
theorem system_interior_Wsix {ell upper β γ R₀ : ℝ} (hell : 0 < ell) (hupper : 0 ≤ upper)
    (hβ : 0 ≤ β) (hγ : 0 ≤ γ) (hR₀ : 0 < R₀) (hR₀1 : R₀ ≤ 1)
    (hsmallR : scalarBoundConstant ell upper * (Fintype.card ι : ℝ) * β * R₀ ≤ 1/2) :
    ∃ C : ℝ, 0 ≤ C ∧ ∀ (a : ST3 → M3) (osc s : ℝ) (u : ι → ST3 → ℂ)
      (b : Fin 3 → ι → ι → ST3 → ℂ) (c : ι → ι → ST3 → ℂ) (f : ι → ST3 → ℂ),
      R₀ < s → 0 ≤ osc →
      (∀ i j, ContinuousOn (fun z => a z i j) (parabolicCylinder R₀)) →
      (∀ z ∈ parabolicCylinder R₀, (a z).PosDef) →
      (∀ z ∈ parabolicCylinder R₀, HeatEllipticLower stdFrame (a z) ell) →
      (∀ z ∈ parabolicCylinder R₀, HeatEllipticUpper stdFrame (a z) upper) →
      (∀ z ∈ parabolicCylinder R₀, ∀ i j, |a z i j - a 0 i j| ≤ osc) →
      heatEllipticConstant ell * osc ≤ 1/2 →
      (∀ k, ContDiffOn ℝ ∞ (u k) (parabolicCylinder s)) →
      (∀ i k l, ContinuousOn (b i k l) (parabolicCylinder R₀)) →
      (∀ k l, ContinuousOn (c k l) (parabolicCylinder R₀)) →
      (∀ i k l, ∀ z ∈ parabolicCylinder R₀, ‖b i k l z‖ ≤ β) →
      (∀ k l, ∀ z ∈ parabolicCylinder R₀, ‖c k l z‖ ≤ γ) →
      (∀ k, MemLp ((parabolicCylinder R₀).indicator (f k)) 6 volume) →
      (∀ k, ∀ z ∈ parabolicCylinder R₀,
        dv tdir (u k) z - ∑ i, ∑ j, (a z i j : ℂ) * dv (sdir i) (dv (sdir j) (u k)) z =
          lowerTerms b c f u k z) →
      ∀ k, nT (u k) (parabolicCylinder (R₀/4)) + nH (u k) (parabolicCylinder (R₀/4)) +
          nG (u k) (parabolicCylinder (R₀/4)) ≤
        C * ((∑ l, nV (u l) (parabolicCylinder R₀)) + ∑ l, nV (f l) (parabolicCylinder R₀)) := by
  obtain ⟨K, hKdef⟩ : ∃ K : ℝ, K = scalarBoundConstant ell upper := ⟨_, rfl⟩
  have hK : 0 < K := by
    rw [hKdef]
    exact scalarBoundConstant_pos hell hupper
  obtain ⟨N, hNdef⟩ : ∃ N : ℝ, N = (Fintype.card ι : ℝ) := ⟨_, rfl⟩
  have hN : 0 ≤ N := by
    rw [hNdef]
    exact Nat.cast_nonneg _
  rw [← hKdef, ← hNdef] at hsmallR
  obtain ⟨d, hddef⟩ : ∃ d : ℝ, d = R₀/4 := ⟨_, rfl⟩
  have hd : 0 < d := by
    rw [hddef]
    positivity
  obtain ⟨C₁, hC₁def⟩ : ∃ C₁ : ℝ, C₁ = K*(1 + γ + 8*β*(K*(1+N*γ))/R₀) := ⟨_, rfl⟩
  have hC₁ : 0 ≤ C₁ := by
    rw [hC₁def]
    positivity
  refine ⟨C₁*(1/d^2 + 1/d), by positivity, ?_⟩
  intro a osc s u b c f hs hosc0 hcont hpos hlow hup hosc hsmall hu hbc hcc hbb hcb hf hpde k
  have hΩm : ∀ ρ : ℝ, MeasurableSet (parabolicCylinder (V := E3) ρ) :=
    fun ρ => (parabolicCylinder_open ρ).measurableSet
  have hmem := fun l => local_smooth_memLp hR₀.le hs (u l) (hu l)
  obtain ⟨Gt, hGt⟩ : ∃ Gt : ℝ → ℝ, ∀ ρ, Gt ρ = ∑ l, nG (u l) (parabolicCylinder ρ) :=
    ⟨_, fun _ => rfl⟩
  obtain ⟨Vt, hVt⟩ : ∃ Vt : ℝ → ℝ, ∀ ρ, Vt ρ = ∑ l, nV (u l) (parabolicCylinder ρ) :=
    ⟨_, fun _ => rfl⟩
  obtain ⟨Ft, hFt⟩ : ∃ Ft : ℝ → ℝ, ∀ ρ, Ft ρ = ∑ l, nV (f l) (parabolicCylinder ρ) :=
    ⟨_, fun _ => rfl⟩
  obtain ⟨V₀, hV₀def⟩ : ∃ V₀ : ℝ, V₀ = Vt R₀ := ⟨_, rfl⟩
  obtain ⟨F₀, hF₀def⟩ : ∃ F₀ : ℝ, F₀ = Ft R₀ := ⟨_, rfl⟩
  have hGt0 : ∀ ρ, 0 ≤ Gt ρ := fun ρ => by
    rw [hGt]
    exact Finset.sum_nonneg fun l _ => nG_nonneg _ _
  have hVt0 : ∀ ρ, 0 ≤ Vt ρ := fun ρ => by
    rw [hVt]
    exact Finset.sum_nonneg fun l _ => nV_nonneg _ _
  have hFt0 : ∀ ρ, 0 ≤ Ft ρ := fun ρ => by
    rw [hFt]
    exact Finset.sum_nonneg fun l _ => nV_nonneg _ _
  have hV₀ : 0 ≤ V₀ := by
    rw [hV₀def]
    exact hVt0 R₀
  have hF₀ : 0 ≤ F₀ := by
    rw [hF₀def]
    exact hFt0 R₀
  -- monotonicity in the radius
  have hVmono : ∀ ρ : ℝ, 0 ≤ ρ → ρ ≤ R₀ → ∀ l,
      nV (u l) (parabolicCylinder ρ) ≤ nV (u l) (parabolicCylinder R₀) :=
    fun ρ h0 h1 l => (restricted_lpNorm_mono (hmem l).1 (hΩm ρ)
      (parabolicCylinder_mono (V := E3) h0 h1)).2
  have hFmono : ∀ ρ : ℝ, 0 ≤ ρ → ρ ≤ R₀ → ∀ l,
      nV (f l) (parabolicCylinder ρ) ≤ nV (f l) (parabolicCylinder R₀) :=
    fun ρ h0 h1 l => (restricted_lpNorm_mono (hf l) (hΩm ρ)
      (parabolicCylinder_mono (V := E3) h0 h1)).2
  have hGmono : ∀ ρ : ℝ, 0 ≤ ρ → ρ ≤ R₀ → Gt ρ ≤ Gt R₀ := by
    intro ρ h0 h1
    rw [hGt, hGt]
    exact Finset.sum_le_sum fun l _ => Finset.sum_le_sum fun i _ =>
      (restricted_lpNorm_mono ((hmem l).2.2.1 (stdFrame i)) (hΩm ρ)
        (parabolicCylinder_mono (V := E3) h0 h1)).2
  have hVtmono : ∀ ρ : ℝ, 0 ≤ ρ → ρ ≤ R₀ → Vt ρ ≤ V₀ := by
    intro ρ h0 h1
    rw [hV₀def, hVt, hVt]
    exact Finset.sum_le_sum fun l _ => hVmono ρ h0 h1 l
  have hFtmono : ∀ ρ : ℝ, 0 ≤ ρ → ρ ≤ R₀ → Ft ρ ≤ F₀ := by
    intro ρ h0 h1
    rw [hF₀def, hFt, hFt]
    exact Finset.sum_le_sum fun l _ => hFmono ρ h0 h1 l
  -- the scalar estimate of one component between two radii
  have hstep : ∀ ρ r : ℝ, 0 ≤ r → r < ρ → ρ ≤ R₀ → ∀ k,
      (ρ-r)^2*(nT (u k) (parabolicCylinder r) + nH (u k) (parabolicCylinder r)) +
          (ρ-r)*nG (u k) (parabolicCylinder r) + nV (u k) (parabolicCylinder r) ≤
        K * (nV (u k) (parabolicCylinder ρ) +
          (ρ-r)^2 * (β * Gt ρ + γ * Vt ρ + nV (f k) (parabolicCylinder ρ))) := by
    intro ρ r hr hrρ hρR k
    have hρ : 0 < ρ := lt_of_le_of_lt hr hrρ
    have hsub := parabolicCylinder_mono (V := E3) hρ.le hρR
    have hq := lowerTerms_bound hρ (lt_of_le_of_lt hρR hs) hβ hγ u hu b c f
      (fun i k l => (hbc i k l).mono hsub) (fun k l => (hcc k l).mono hsub)
      (fun i k l z hz => hbb i k l z (hsub hz)) (fun k l z hz => hcb k l z (hsub hz))
      (fun k => (restricted_lpNorm_mono (hf k) (hΩm ρ) hsub).1) k
    have h := scalar_interior_Wsix a hρ (hρR.trans hR₀1) (lt_of_le_of_lt hρR hs) hell hupper
      hosc0 (fun i j => (hcont i j).mono hsub) (fun z hz => hpos z (hsub hz))
      (fun z hz => hlow z (hsub hz)) (fun z hz => hup z (hsub hz))
      (fun z hz i j => hosc z (hsub hz) i j) hsmall (u k) (lowerTerms b c f u k) (hu k) hq.1
      (fun z hz => hpde k z (hsub hz)) hr hrρ
    rw [← hKdef] at h
    refine h.trans (mul_le_mul_of_nonneg_left ?_ hK.le)
    rw [hGt, hVt]
    exact add_le_add le_rfl (mul_le_mul_of_nonneg_left hq.2 (sq_nonneg _))
  obtain ⟨A, hAdef⟩ : ∃ A : ℝ, A = K*(V₀ + F₀ + N*γ*V₀) := ⟨_, rfl⟩
  have hA0 : 0 ≤ A := by
    rw [hAdef]
    positivity
  -- the sum over the components
  have hGsum : ∀ ρ r : ℝ, 0 ≤ r → r < ρ → ρ ≤ R₀ →
      (ρ-r) * Gt r ≤ A + K*N*β*((ρ-r)^2 * Gt ρ) := by
    intro ρ r hr hrρ hρR
    have hρ0 : 0 ≤ ρ := hr.trans hrρ.le
    have hd0 : 0 ≤ ρ - r := by linarith
    have hdle : ρ - r ≤ 1 := by linarith
    have hd1 : (ρ-r)^2 ≤ 1 := by nlinarith
    have h1 : ∀ k, (ρ-r)*nG (u k) (parabolicCylinder r) ≤
        K * (nV (u k) (parabolicCylinder ρ) +
          (ρ-r)^2 * (β * Gt ρ + γ * Vt ρ + nV (f k) (parabolicCylinder ρ))) := by
      intro k
      have h := hstep ρ r hr hrρ hρR k
      have t1 : 0 ≤ (ρ-r)^2*(nT (u k) (parabolicCylinder r) + nH (u k) (parabolicCylinder r)) :=
        mul_nonneg (sq_nonneg _) (add_nonneg (nT_nonneg _ _) (nH_nonneg _ _))
      have t2 := nV_nonneg (u k) (parabolicCylinder r)
      linarith
    have h2 := Finset.sum_le_sum (s := Finset.univ) fun k _ => h1 k
    rw [← Finset.mul_sum, ← hGt] at h2
    have hR : ∑ k, K * (nV (u k) (parabolicCylinder ρ) +
        (ρ-r)^2 * (β * Gt ρ + γ * Vt ρ + nV (f k) (parabolicCylinder ρ))) =
          K * (Vt ρ + (ρ-r)^2 * (N*(β * Gt ρ + γ * Vt ρ) + Ft ρ)) := by
      calc _ = K * ∑ k, (nV (u k) (parabolicCylinder ρ) +
            (ρ-r)^2 * (β * Gt ρ + γ * Vt ρ + nV (f k) (parabolicCylinder ρ))) :=
          (Finset.mul_sum _ _ _).symm
        _ = K * ((∑ k, nV (u k) (parabolicCylinder ρ)) +
            ∑ k, (ρ-r)^2 * (β * Gt ρ + γ * Vt ρ + nV (f k) (parabolicCylinder ρ))) := by
          rw [Finset.sum_add_distrib]
        _ = K * ((∑ k, nV (u k) (parabolicCylinder ρ)) +
            (ρ-r)^2 * ∑ k, (β * Gt ρ + γ * Vt ρ + nV (f k) (parabolicCylinder ρ))) := by
          rw [← Finset.mul_sum]
        _ = _ := by
          rw [Finset.sum_add_distrib, Finset.sum_const, Finset.card_univ, nsmul_eq_mul,
            ← hVt, ← hFt, ← hNdef]
    rw [hR] at h2
    have hVρ := hVtmono ρ hρ0 hρR
    have hFρ := hFtmono ρ hρ0 hρR
    have e1 : (ρ-r)^2 * (N*γ*Vt ρ) ≤ N*γ*V₀ := by
      calc _ ≤ 1 * (N*γ*V₀) :=
          mul_le_mul hd1 (mul_le_mul_of_nonneg_left hVρ (mul_nonneg hN hγ))
            (mul_nonneg (mul_nonneg hN hγ) (hVt0 ρ)) zero_le_one
        _ = _ := one_mul _
    have e2 : (ρ-r)^2 * Ft ρ ≤ F₀ := by
      calc _ ≤ 1 * F₀ := mul_le_mul hd1 hFρ (hFt0 ρ) zero_le_one
        _ = _ := one_mul _
    have hin : Vt ρ + (ρ-r)^2 * (N*(β * Gt ρ + γ * Vt ρ) + Ft ρ) ≤
        (V₀ + F₀ + N*γ*V₀) + N*β*((ρ-r)^2 * Gt ρ) := by linarith
    have h3 := mul_le_mul_of_nonneg_left hin hK.le
    rw [hAdef]
    linarith
  -- one step of the absorption
  have hI : ∀ r : ℝ, 0 ≤ r → r < R₀ →
      (R₀ - r) * Gt r ≤ 2*A + (1/2) * ((R₀ - (r+R₀)/2) * Gt ((r+R₀)/2)) := by
    intro r hr hrR
    have hg := hGsum ((r+R₀)/2) r hr (by linarith) (by linarith)
    have he : (r+R₀)/2 - r = (R₀-r)/2 := by ring
    have he' : R₀ - (r+R₀)/2 = (R₀-r)/2 := by ring
    rw [he] at hg
    rw [he']
    have hΦ : 0 ≤ (R₀-r)/2 * Gt ((r+R₀)/2) := mul_nonneg (by linarith) (hGt0 _)
    have hcoef : K*N*β*(R₀ - r) ≤ 1/2 :=
      (mul_le_mul_of_nonneg_left (by linarith : R₀ - r ≤ R₀)
        (mul_nonneg (mul_nonneg hK.le hN) hβ)).trans hsmallR
    have key : (R₀-r) * Gt r ≤ 2*A + (K*N*β*(R₀-r)) * ((R₀-r)/2 * Gt ((r+R₀)/2)) := by
      linarith
    have h2 := mul_le_mul_of_nonneg_right hcoef hΦ
    linarith
  obtain ⟨M₀, hM₀def⟩ : ∃ M₀ : ℝ, M₀ = R₀ * Gt R₀ := ⟨_, rfl⟩
  have hII : ∀ r : ℝ, 0 ≤ r → r < R₀ → (R₀ - r) * Gt r ≤ M₀ := by
    intro r hr hrR
    rw [hM₀def]
    exact mul_le_mul (by linarith) (hGmono r hr hrR.le) (hGt0 r) hR₀.le
  have hIII : ∀ j : ℕ, ∀ r : ℝ, 0 ≤ r → r < R₀ → (R₀ - r) * Gt r ≤ 4*A + M₀/2^j := by
    intro j
    induction j with
    | zero =>
      intro r hr hrR
      have h := hII r hr hrR
      simp only [pow_zero, div_one]
      linarith
    | succ j ih =>
      intro r hr hrR
      have h1 := hI r hr hrR
      have h2 := ih ((r+R₀)/2) (by linarith) (by linarith)
      have e : M₀/2^(j+1) = (1/2)*(M₀/2^j) := by
        rw [pow_succ]
        field_simp
      rw [e]
      linarith
  have hIV : ∀ r : ℝ, 0 ≤ r → r < R₀ → (R₀ - r) * Gt r ≤ 4*A := by
    intro r hr hrR
    apply le_of_forall_pos_le_add
    intro ε hε
    obtain ⟨j, hj⟩ := pow_unbounded_of_one_lt (M₀/ε) (one_lt_two : (1:ℝ) < 2)
    have h := hIII j r hr hrR
    have hpow : (0:ℝ) < 2^j := by positivity
    have h2 : M₀/2^j ≤ ε := by
      rw [div_le_iff₀ hpow]
      have h3 := (div_lt_iff₀ hε).mp hj
      linarith
    linarith
  -- the first derivatives on the cylinder of half radius
  have hG2 : Gt (R₀/2) ≤ 8*A/R₀ := by
    have h := hIV (R₀/2) (by positivity) (by linarith)
    rw [le_div_iff₀ hR₀]
    linarith
  -- the estimate of the component `k` between the radii `R₀/4` and `R₀/2`
  have hk := hstep (R₀/2) (R₀/4) (by positivity) (by linarith) (by linarith) k
  have hdd : R₀/2 - R₀/4 = d := by
    rw [hddef]
    ring
  rw [hdd, ← hddef] at hk
  rw [← hddef, ← hVt, ← hFt, ← hV₀def, ← hF₀def]
  have hd1 : d^2 ≤ 1 := by
    rw [hddef]
    nlinarith
  have hVk : nV (u k) (parabolicCylinder (R₀/2)) ≤ V₀ := by
    rw [hV₀def, hVt]
    exact (hVmono (R₀/2) (by positivity) (by linarith) k).trans
      (Finset.single_le_sum (f := fun l => nV (u l) (parabolicCylinder R₀))
        (fun l _ => nV_nonneg _ _) (Finset.mem_univ k))
  have hFk : nV (f k) (parabolicCylinder (R₀/2)) ≤ F₀ := by
    rw [hF₀def, hFt]
    exact (hFmono (R₀/2) (by positivity) (by linarith) k).trans
      (Finset.single_le_sum (f := fun l => nV (f l) (parabolicCylinder R₀))
        (fun l _ => nV_nonneg _ _) (Finset.mem_univ k))
  have hVt2 := hVtmono (R₀/2) (by positivity) (by linarith)
  have hinner : β * Gt (R₀/2) + γ * Vt (R₀/2) + nV (f k) (parabolicCylinder (R₀/2)) ≤
      β*(8*A/R₀) + γ*V₀ + F₀ := by
    have h1 := mul_le_mul_of_nonneg_left hG2 hβ
    have h2 := mul_le_mul_of_nonneg_left hVt2 hγ
    linarith
  have hinner0 : 0 ≤ β * Gt (R₀/2) + γ * Vt (R₀/2) + nV (f k) (parabolicCylinder (R₀/2)) :=
    add_nonneg (add_nonneg (mul_nonneg hβ (hGt0 _)) (mul_nonneg hγ (hVt0 _))) (nV_nonneg _ _)
  have hRHS : K * (nV (u k) (parabolicCylinder (R₀/2)) +
      d^2 * (β * Gt (R₀/2) + γ * Vt (R₀/2) + nV (f k) (parabolicCylinder (R₀/2)))) ≤
        C₁ * (V₀ + F₀) := by
    have h1 : d^2 * (β * Gt (R₀/2) + γ * Vt (R₀/2) + nV (f k) (parabolicCylinder (R₀/2))) ≤
        β*(8*A/R₀) + γ*V₀ + F₀ := by
      calc _ ≤ 1 * (β*(8*A/R₀) + γ*V₀ + F₀) := mul_le_mul hd1 hinner hinner0 zero_le_one
        _ = _ := one_mul _
    have hAle : A ≤ K*(1+N*γ)*(V₀+F₀) := by
      rw [hAdef]
      nlinarith [mul_nonneg hK.le (mul_nonneg (mul_nonneg hN hγ) hF₀)]
    have h2 : β*(8*A/R₀) ≤ 8*β*(K*(1+N*γ))/R₀ * (V₀+F₀) := by
      rw [show β*(8*A/R₀) = 8*β/R₀ * A by ring,
        show 8*β*(K*(1+N*γ))/R₀ * (V₀+F₀) = 8*β/R₀ * (K*(1+N*γ)*(V₀+F₀)) by ring]
      exact mul_le_mul_of_nonneg_left hAle (by positivity)
    have h3 := mul_le_mul_of_nonneg_left (add_le_add hVk h1) hK.le
    refine h3.trans ?_
    rw [hC₁def]
    nlinarith [mul_nonneg hK.le (mul_nonneg hγ hF₀), mul_le_mul_of_nonneg_left h2 hK.le]
  have hX := hk.trans hRHS
  have hTH : nT (u k) (parabolicCylinder d) + nH (u k) (parabolicCylinder d) ≤
      C₁*(V₀+F₀)/d^2 := by
    rw [le_div_iff₀ (by positivity)]
    have t1 := mul_nonneg hd.le (nG_nonneg (u k) (parabolicCylinder d))
    have t2 := nV_nonneg (u k) (parabolicCylinder d)
    linarith
  have hGk : nG (u k) (parabolicCylinder d) ≤ C₁*(V₀+F₀)/d := by
    rw [le_div_iff₀ hd]
    have t1 := mul_nonneg (sq_nonneg d)
      (add_nonneg (nT_nonneg (u k) (parabolicCylinder d)) (nH_nonneg (u k) (parabolicCylinder d)))
    have t2 := nV_nonneg (u k) (parabolicCylinder d)
    linarith
  calc _ ≤ C₁*(V₀+F₀)/d^2 + C₁*(V₀+F₀)/d := add_le_add hTH hGk
    _ = C₁*(1/d^2 + 1/d) * (V₀+F₀) := by ring

end BryantVerification.ParabolicJets
