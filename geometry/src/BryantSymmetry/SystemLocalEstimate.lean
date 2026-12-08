import BryantSymmetry.SystemHeatAbsorption
import BryantSymmetry.HeatEntryEllipticity

/-! The local `W^{2,1}_6` estimate for a sequence of parabolic systems.

`SystemSeq U ι` is a sequence of coefficient fields on an open set `U` of space-time for
systems with scalar principal part,

    ∂_t w_k - Σ a_ij ∂_i ∂_j w_k = Σ b_i,kl ∂_i w_l + Σ c_kl w_l + f_k,   k ∈ ι,

whose coefficients are smooth, have all derivatives along the frame directions eventually
bounded near every point (`LocBdd`), and whose principal matrices are positive definite with
an eventual local lower ellipticity bound. The index from which a bound holds may depend on
the point; nothing is assumed about convergence.

`SystemSeq.local_Wsix`: if the solutions `w n k` and the sources `f n k` are locally bounded
in `L⁶`, then so are `∂_t w`, `∂_i w` and `∂_i ∂_j w`. Around a point the radius is chosen
so small that the cylinder lies in `U`, the oscillation of the principal coefficients (which
is controlled by their first derivatives, `oscillation_of_derivative_bounds`) is below the
threshold of the accepted estimate, and the absorption condition of `system_interior_Wsix`
holds. -/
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

/-- The directions of the standard frame of space-time. -/
def dir : Option (Fin 3) → ST3
  | none => tdir
  | some i => sdir i

/-- A sequence of coefficient fields of parabolic systems with scalar principal part on an
open set of space-time, with eventually locally bounded derivatives of all orders and
eventually locally uniform ellipticity. -/
structure SystemSeq (U : Set ST3) (ι : Type*) [Fintype ι] where
  a : ℕ → ST3 → M3
  b : ℕ → Fin 3 → ι → ι → ST3 → ℂ
  c : ℕ → ι → ι → ST3 → ℂ
  a_smooth : ∀ n i j, ContDiffOn ℝ ∞ (fun z => ((a n z i j : ℝ) : ℂ)) U
  b_smooth : ∀ n i k l, ContDiffOn ℝ ∞ (b n i k l) U
  c_smooth : ∀ n k l, ContDiffOn ℝ ∞ (c n k l) U
  a_bdd : ∀ i j (ℓ : List (Option (Fin 3))),
    LocBdd U (fun n => Dl (ℓ.map dir) (fun z => ((a n z i j : ℝ) : ℂ)))
  b_bdd : ∀ i k l (ℓ : List (Option (Fin 3))), LocBdd U (fun n => Dl (ℓ.map dir) (b n i k l))
  c_bdd : ∀ k l (ℓ : List (Option (Fin 3))), LocBdd U (fun n => Dl (ℓ.map dir) (c n k l))
  elliptic : ∀ z₀ ∈ U, ∃ ρ : ℝ, 0 < ρ ∧ ∃ ell : ℝ, 0 < ell ∧ ∀ᶠ n in atTop,
    ∀ z ∈ parabolicCylinder ρ, (a n (z₀ + z)).PosDef ∧
      HeatEllipticLower stdFrame (a n (z₀ + z)) ell

variable {ι : Type*} [Fintype ι] {U : Set ST3}

/-- The functions `w n k` solve the systems of the sequence with the sources `f n k`. -/
def SystemSeq.Solves (S : SystemSeq U ι) (w f : ℕ → ι → ST3 → ℂ) : Prop :=
  ∀ n k, ∀ z ∈ U,
    dv tdir (w n k) z - ∑ i, ∑ j, ((S.a n z i j : ℝ) : ℂ) * dv (sdir i) (dv (sdir j) (w n k)) z =
      lowerTerms (S.b n) (S.c n) (f n) (w n) k z

/-- The entries of the principal matrices are continuous. -/
theorem SystemSeq.a_continuousOn (S : SystemSeq U ι) (n : ℕ) (i j : Fin 3) :
    ContinuousOn (fun z => S.a n z i j) U := by
  have h := Complex.continuous_re.comp_continuousOn (S.a_smooth n i j).continuousOn
  exact h.congr fun z _ => by simp

theorem exists_min_radius {x y : ℝ} (hx : 0 < x) (hy : 0 < y) :
    ∃ R : ℝ, 0 < R ∧ R ≤ x ∧ R ≤ y :=
  ⟨min x y, lt_min hx hy, min_le_left _ _, min_le_right _ _⟩

/-- Finitely many locally bounded sequences have a common cylinder and bound at a point. -/
theorem LocBdd.finite_at {κ : Type*} [Finite κ] {F : κ → ℕ → ST3 → ℂ}
    (h : ∀ i, LocBdd U (F i)) {z₀ : ST3} (hz : z₀ ∈ U) :
    ∃ ρ : ℝ, 0 < ρ ∧ ∃ B : ℝ, 0 ≤ B ∧ ∀ᶠ n in atTop, ∀ i,
      ∀ z ∈ parabolicCylinder ρ, ‖F i n (z₀ + z)‖ ≤ B := by
  classical
  cases nonempty_fintype κ
  have hs : ∀ s : Finset κ, ∃ ρ : ℝ, 0 < ρ ∧ ∃ B : ℝ, 0 ≤ B ∧
      ∀ i ∈ s, BddAt z₀ ρ B (F i) := by
    intro s
    induction s using Finset.induction_on with
    | empty => exact ⟨1, one_pos, 0, le_rfl, fun i hi => by simp at hi⟩
    | insert a s ha ih =>
      obtain ⟨ρ₁, hρ₁, B₁, hB₁, h₁⟩ := ih
      obtain ⟨ρ₂, hρ₂, B₂, h₂⟩ := h a z₀ hz
      refine ⟨min ρ₁ ρ₂, lt_min hρ₁ hρ₂, max B₁ B₂, le_max_of_le_left hB₁, fun i hi => ?_⟩
      rcases Finset.mem_insert.mp hi with hia | hi
      · rw [hia]
        exact h₂.mono (lt_min hρ₁ hρ₂).le (min_le_right _ _) (le_max_right _ _)
      · exact (h₁ i hi).mono (lt_min hρ₁ hρ₂).le (min_le_left _ _) (le_max_left _ _)
  obtain ⟨ρ, hρ, B, hB, hall⟩ := hs Finset.univ
  exact ⟨ρ, hρ, B, hB, eventually_all.mpr fun i => hall i (Finset.mem_univ i)⟩

/-- Finitely many locally `L⁶`-bounded sequences have a common cylinder and bound. -/
theorem LocL6.finite_at {κ : Type*} [Finite κ] {F : κ → ℕ → ST3 → ℂ}
    (h : ∀ i, LocL6 U (F i)) {z₀ : ST3} (hz : z₀ ∈ U) :
    ∃ ρ : ℝ, 0 < ρ ∧ ∃ B : ℝ, 0 ≤ B ∧
      (∀ i n, MemLp ((parabolicCylinder ρ).indicator (shift z₀ (F i n))) 6 volume) ∧
      ∀ᶠ n in atTop, ∀ i,
        lpNorm ((parabolicCylinder ρ).indicator (shift z₀ (F i n))) 6 volume ≤ B := by
  classical
  cases nonempty_fintype κ
  have hs : ∀ s : Finset κ, ∃ ρ : ℝ, 0 < ρ ∧ ∃ B : ℝ, 0 ≤ B ∧
      ∀ i ∈ s, L6At z₀ ρ B (F i) := by
    intro s
    induction s using Finset.induction_on with
    | empty => exact ⟨1, one_pos, 0, le_rfl, fun i hi => by simp at hi⟩
    | insert a s ha ih =>
      obtain ⟨ρ₁, hρ₁, B₁, hB₁, h₁⟩ := ih
      obtain ⟨ρ₂, hρ₂, B₂, h₂⟩ := h a z₀ hz
      refine ⟨min ρ₁ ρ₂, lt_min hρ₁ hρ₂, max B₁ B₂, le_max_of_le_left hB₁, fun i hi => ?_⟩
      rcases Finset.mem_insert.mp hi with hia | hi
      · rw [hia]
        exact h₂.mono (lt_min hρ₁ hρ₂).le (min_le_right _ _) (le_max_right _ _)
      · exact (h₁ i hi).mono (lt_min hρ₁ hρ₂).le (min_le_left _ _) (le_max_left _ _)
  obtain ⟨ρ, hρ, B, hB, hall⟩ := hs Finset.univ
  exact ⟨ρ, hρ, B, hB, fun i n => (hall i (Finset.mem_univ i)).1 n,
    eventually_all.mpr fun i => (hall i (Finset.mem_univ i)).2⟩

/-- Parabolic cylinders are convex. -/
theorem convex_parabolicCylinder (ρ : ℝ) : Convex ℝ (parabolicCylinder (V := E3) ρ) := by
  have h1 : Convex ℝ ((heatFstMap (V := E3)) ⁻¹' Metric.ball (0:ℝ) (ρ^2)) :=
    (convex_ball (0:ℝ) (ρ^2)).linear_preimage (heatFstMap (V := E3)).toLinearMap
  have h2 : Convex ℝ ((heatSndMap (V := E3)) ⁻¹' Metric.ball (0:E3) ρ) :=
    (convex_ball (0:E3) ρ).linear_preimage (heatSndMap (V := E3)).toLinearMap
  have he : parabolicCylinder (V := E3) ρ =
      ((heatFstMap (V := E3)) ⁻¹' Metric.ball (0:ℝ) (ρ^2)) ∩
        ((heatSndMap (V := E3)) ⁻¹' Metric.ball (0:E3) ρ) := by
    ext z
    simp only [mem_inter_iff, mem_preimage, Metric.mem_ball, dist_zero_right, Real.norm_eq_abs]
    rfl
  rw [he]
  exact h1.inter h2

/-- The oscillation of a smooth function on a small cylinder is controlled by the bounds of
its derivatives in the frame directions. -/
theorem oscillation_of_derivative_bounds (hU : IsOpen U) {g : ST3 → ℂ}
    (hg : ContDiffOn ℝ ∞ g U) {z₀ : ST3} {ρ L : ℝ} (hρ : 0 ≤ ρ) (hρ1 : ρ ≤ 1)
    (hsub : ∀ z ∈ parabolicCylinder ρ, z₀ + z ∈ U)
    (hd : ∀ d : Option (Fin 3), ∀ z ∈ parabolicCylinder ρ, ‖dv (dir d) g (z₀ + z)‖ ≤ L) :
    ∀ z ∈ parabolicCylinder ρ, ‖g (z₀ + z) - g z₀‖ ≤ 4*L*(2*ρ) := by
  intro z hz
  by_cases hρ0 : ρ = 0
  · exfalso
    rw [hρ0] at hz
    have := hz.2
    exact absurd (norm_nonneg z.snd) (not_le.mpr this)
  have hρpos : 0 < ρ := lt_of_le_of_ne hρ (Ne.symm hρ0)
  have hdiff : ∀ y ∈ parabolicCylinder ρ, DifferentiableAt ℝ (shift z₀ g) y := fun y hy =>
    (differentiableAt_of_contDiffOn hU hg (hsub y hy)).comp y
      ((differentiableAt_const z₀).add differentiableAt_id)
  have hbound : ∀ y ∈ parabolicCylinder ρ, ‖fderiv ℝ (shift z₀ g) y‖ ≤ 4*L := by
    intro y hy
    have he : fderiv ℝ (shift z₀ g) y = fderiv ℝ g (z₀ + y) := fderiv_comp_add_left z₀
    rw [he]
    have h0 := spacetime_opNorm_bound stdFrame (fderiv ℝ g (z₀ + y))
    have ht : ‖fderiv ℝ g (z₀ + y) heatTimeDirection‖ ≤ L := hd none y hy
    have hs : ∑ i, ‖fderiv ℝ g (z₀ + y) (heatSpaceDirection (stdFrame i))‖ ≤ 3*L := by
      calc _ ≤ ∑ _i : Fin 3, L := Finset.sum_le_sum fun i _ => hd (some i) y hy
        _ = 3*L := by
          simp only [Finset.sum_const, Finset.card_univ, Fintype.card_fin, nsmul_eq_mul]
          push_cast
          ring
    linarith
  have h := (convex_parabolicCylinder ρ).norm_image_sub_le_of_norm_fderiv_le hdiff hbound
    (zero_mem_cylinder hρpos) hz
  have hL : 0 ≤ 4*L := (norm_nonneg _).trans (hbound 0 (zero_mem_cylinder hρpos))
  have hn := norm_le_of_cylinder hρ hρ1 hz.1.le hz.2.le
  have e0 : shift z₀ g 0 = g z₀ := by
    unfold shift
    rw [add_zero]
  rw [sub_zero, e0] at h
  exact h.trans (mul_le_mul_of_nonneg_left hn hL)

/-- **The local `W^{2,1}_6` estimate for a sequence of systems.** -/
theorem SystemSeq.local_Wsix (hU : IsOpen U) (S : SystemSeq U ι) (w f : ℕ → ι → ST3 → ℂ)
    (hw : ∀ n k, ContDiffOn ℝ ∞ (w n k) U) (hsol : S.Solves w f)
    (hwL : ∀ k, LocL6 U (fun n => w n k)) (hfL : ∀ k, LocL6 U (fun n => f n k)) (k : ι) :
    LocL6 U (fun n => dv tdir (w n k)) ∧ (∀ i, LocL6 U (fun n => dv (sdir i) (w n k))) ∧
      ∀ i j, LocL6 U (fun n => dv (sdir i) (dv (sdir j) (w n k))) := by
  have key : ∀ z₀ ∈ U, ∃ ρ : ℝ, 0 < ρ ∧
      (∀ z : ST3, |z.fst| ≤ ρ^2 → ‖z.snd‖ ≤ ρ → z₀ + z ∈ U) ∧ ∃ B : ℝ, ∀ᶠ n in atTop, ∀ k,
        nT (shift z₀ (w n k)) (parabolicCylinder ρ) +
          nH (shift z₀ (w n k)) (parabolicCylinder ρ) +
            nG (shift z₀ (w n k)) (parabolicCylinder ρ) ≤ B := by
    intro z₀ hz
    obtain ⟨ρ₀, hρ₀, hρ₀1, hsub⟩ := exists_cylinder_subset hU hz
    obtain ⟨ρe, hρe, ell, hell, hEll⟩ := S.elliptic z₀ hz
    obtain ⟨ρΛ, hρΛ, Λ, hΛ, hΛb⟩ := LocBdd.finite_at (κ := Fin 3 × Fin 3)
      (F := fun p n z => ((S.a n z p.1 p.2 : ℝ) : ℂ)) (fun p => S.a_bdd p.1 p.2 []) hz
    obtain ⟨ρd, hρd, L, hL, hLb⟩ := LocBdd.finite_at (κ := (Fin 3 × Fin 3) × Option (Fin 3))
      (F := fun p n => dv (dir p.2) (fun z => ((S.a n z p.1.1 p.1.2 : ℝ) : ℂ)))
      (fun p => S.a_bdd p.1.1 p.1.2 [p.2]) hz
    obtain ⟨ρb, hρb, β, hβ, hβb⟩ := LocBdd.finite_at (κ := Fin 3 × ι × ι)
      (F := fun p n => S.b n p.1 p.2.1 p.2.2) (fun p => S.b_bdd p.1 p.2.1 p.2.2 []) hz
    obtain ⟨ρc, hρc, γ, hγ, hγb⟩ := LocBdd.finite_at (κ := ι × ι)
      (F := fun p n => S.c n p.1 p.2) (fun p => S.c_bdd p.1 p.2 []) hz
    obtain ⟨ρw, hρw, Bw, hBw, hwmem, hwb⟩ := LocL6.finite_at (F := fun k n => w n k) hwL hz
    obtain ⟨ρf, hρf, Bf, hBf, hfmem, hfb⟩ := LocL6.finite_at (F := fun k n => f n k) hfL hz
    obtain ⟨upper, hupdef⟩ : ∃ upper : ℝ, upper = 9*Λ := ⟨_, rfl⟩
    have hupper : 0 ≤ upper := by
      rw [hupdef]
      positivity
    obtain ⟨K, hKdef⟩ : ∃ K : ℝ, K = scalarBoundConstant ell upper := ⟨_, rfl⟩
    have hK : 0 < K := by
      rw [hKdef]
      exact scalarBoundConstant_pos hell hupper
    obtain ⟨N, hNdef⟩ : ∃ N : ℝ, N = (Fintype.card ι : ℝ) := ⟨_, rfl⟩
    have hN : 0 ≤ N := by
      rw [hNdef]
      exact Nat.cast_nonneg _
    have hHC := heatEllipticConstant_pos stdFrame hell
    obtain ⟨ε, hεdef⟩ : ∃ ε : ℝ, ε = (1/2)/heatEllipticConstant ell := ⟨_, rfl⟩
    have hε : 0 < ε := by
      rw [hεdef]
      positivity
    have hsmall : heatEllipticConstant ell * ε ≤ 1/2 := by
      rw [hεdef]
      exact (mul_div_cancel₀ (1/2) hHC.ne').le
    obtain ⟨Rs, hRsdef⟩ : ∃ Rs : ℝ, Rs = 1/(2*(K*N*β+1)) := ⟨_, rfl⟩
    have hRs : 0 < Rs := by
      rw [hRsdef]
      positivity
    obtain ⟨Ro, hRodef⟩ : ∃ Ro : ℝ, Ro = ε/(8*L+1) := ⟨_, rfl⟩
    have hRo : 0 < Ro := by
      rw [hRodef]
      positivity
    obtain ⟨r1, hr1, h1a, h1b⟩ := exists_min_radius (half_pos hρ₀) hρe
    obtain ⟨r2, hr2, h2a, h2b⟩ := exists_min_radius hr1 hρΛ
    obtain ⟨r3, hr3, h3a, h3b⟩ := exists_min_radius hr2 hρd
    obtain ⟨r4, hr4, h4a, h4b⟩ := exists_min_radius hr3 hRo
    obtain ⟨r5, hr5, h5a, h5b⟩ := exists_min_radius hr4 hρb
    obtain ⟨r6, hr6, h6a, h6b⟩ := exists_min_radius hr5 hρc
    obtain ⟨r7, hr7, h7a, h7b⟩ := exists_min_radius hr6 hρw
    obtain ⟨r8, hr8, h8a, h8b⟩ := exists_min_radius hr7 hρf
    obtain ⟨R₀, hR₀, h9a, h9b⟩ := exists_min_radius hr8 hRs
    have hR₀half : R₀ ≤ ρ₀/2 := by linarith
    have hR₀e : R₀ ≤ ρe := by linarith
    have hR₀Λ : R₀ ≤ ρΛ := by linarith
    have hR₀d : R₀ ≤ ρd := by linarith
    have hR₀o : R₀ ≤ Ro := by linarith
    have hR₀b : R₀ ≤ ρb := by linarith
    have hR₀c : R₀ ≤ ρc := by linarith
    have hR₀w : R₀ ≤ ρw := by linarith
    have hR₀f : R₀ ≤ ρf := by linarith
    have hR₀1 : R₀ ≤ 1 := by linarith
    have hsmallR : scalarBoundConstant ell upper * (Fintype.card ι : ℝ) * β * R₀ ≤ 1/2 := by
      rw [← hKdef, ← hNdef]
      have hc : 0 ≤ K*N*β := mul_nonneg (mul_nonneg hK.le hN) hβ
      calc K*N*β*R₀ ≤ K*N*β*Rs := mul_le_mul_of_nonneg_left h9b hc
        _ ≤ 1/2 := by
          rw [hRsdef, mul_one_div, div_le_iff₀ (by positivity)]
          linarith
    obtain ⟨C, hC, hest⟩ := system_interior_Wsix (ι := ι) hell hupper hβ hγ hR₀ hR₀1 hsmallR
    have hmono : ∀ {ρ' : ℝ}, R₀ ≤ ρ' → parabolicCylinder (V := E3) R₀ ⊆ parabolicCylinder ρ' :=
      fun h => parabolicCylinder_mono (V := E3) hR₀.le h
    have hcyl : ∀ z ∈ parabolicCylinder R₀, z₀ + z ∈ U := fun z hz' =>
      hsub z (hz'.1.le.trans (pow_le_pow_left₀ hR₀.le (by linarith) 2))
        (hz'.2.le.trans (by linarith))
    refine ⟨R₀/4, by positivity, fun z ht hx => hsub z
      (ht.trans (pow_le_pow_left₀ (by positivity) (by linarith) 2)) (hx.trans (by linarith)),
      C*(N*Bw + N*Bf), ?_⟩
    filter_upwards [hEll, hΛb, hLb, hβb, hγb, hwb, hfb] with n hE hΛn hLn hβn hγn hwn hfn
    intro k
    have hΩm : MeasurableSet (parabolicCylinder (V := E3) R₀) :=
      (parabolicCylinder_open R₀).measurableSet
    have hup : ∀ z ∈ parabolicCylinder R₀,
        HeatEllipticUpper stdFrame (S.a n (z₀ + z)) upper := by
      intro z hz'
      rw [hupdef]
      refine heat_entry_upper stdFrame _ hΛ fun i j => ?_
      have h := hΛn (i, j) z (hmono hR₀Λ hz')
      rwa [Complex.norm_real, Real.norm_eq_abs] at h
    have hosc : ∀ z ∈ parabolicCylinder R₀, ∀ i j,
        |S.a n (z₀ + z) i j - S.a n (z₀ + 0) i j| ≤ ε := by
      intro z hz' i j
      have h := oscillation_of_derivative_bounds hU (S.a_smooth n i j) hR₀.le hR₀1 hcyl
        (fun d y hy => hLn ((i, j), d) y (hmono hR₀d hy)) z hz'
      rw [← Complex.ofReal_sub, Complex.norm_real, Real.norm_eq_abs] at h
      rw [add_zero]
      refine h.trans ?_
      have h1 : (8*L+1)*R₀ ≤ (8*L+1)*Ro := mul_le_mul_of_nonneg_left hR₀o (by positivity)
      have h2 : (8*L+1)*Ro = ε := by
        rw [hRodef]
        field_simp
      nlinarith
    have hpde : ∀ k, ∀ z ∈ parabolicCylinder R₀,
        dv tdir (shift z₀ (w n k)) z - ∑ i, ∑ j, ((S.a n (z₀ + z) i j : ℝ) : ℂ) *
          dv (sdir i) (dv (sdir j) (shift z₀ (w n k))) z =
          lowerTerms (fun i k l => shift z₀ (S.b n i k l)) (fun k l => shift z₀ (S.c n k l))
            (fun k => shift z₀ (f n k)) (fun k => shift z₀ (w n k)) k z := by
      intro k z hz'
      have h := hsol n k (z₀ + z) (hcyl z hz')
      simp only [lowerTerms, dv_shift]
      exact h
    have h := hest (fun z => S.a n (z₀ + z)) ε ρ₀ (fun k => shift z₀ (w n k))
      (fun i k l => shift z₀ (S.b n i k l)) (fun k l => shift z₀ (S.c n k l))
      (fun k => shift z₀ (f n k)) (by linarith) hε.le
      (fun i j => (S.a_continuousOn n i j).comp
        (continuous_const.add continuous_id).continuousOn hcyl)
      (fun z hz' => (hE z (hmono hR₀e hz')).1) (fun z hz' => (hE z (hmono hR₀e hz')).2)
      hup hosc hsmall
      (fun k => shift_contDiffOn (hw n k) z₀ (fun z hz' => hsub z hz'.1.le hz'.2.le))
      (fun i k l => shift_continuousOn (S.b_smooth n i k l).continuousOn hcyl)
      (fun k l => shift_continuousOn (S.c_smooth n k l).continuousOn hcyl)
      (fun i k l z hz' => hβn (i, k, l) z (hmono hR₀b hz'))
      (fun k l z hz' => hγn (k, l) z (hmono hR₀c hz'))
      (fun k => (restricted_lpNorm_mono (hfmem k n) hΩm (hmono hR₀f)).1) hpde k
    refine h.trans (mul_le_mul_of_nonneg_left (add_le_add ?_ ?_) hC)
    · calc _ ≤ ∑ _l : ι, Bw := Finset.sum_le_sum fun l _ =>
            (restricted_lpNorm_mono (hwmem l n) hΩm (hmono hR₀w)).2.trans (hwn l)
        _ = N*Bw := by
          rw [Finset.sum_const, Finset.card_univ, nsmul_eq_mul, hNdef]
    · calc _ ≤ ∑ _l : ι, Bf := Finset.sum_le_sum fun l _ =>
            (restricted_lpNorm_mono (hfmem l n) hΩm (hmono hR₀f)).2.trans (hfn l)
        _ = N*Bf := by
          rw [Finset.sum_const, Finset.card_univ, nsmul_eq_mul, hNdef]
  refine ⟨?_, ?_, ?_⟩
  · intro z₀ hz
    obtain ⟨ρ, hρ, hsub, B, hB⟩ := key z₀ hz
    refine ⟨ρ, hρ, B, fun n =>
      memLp_indicator_shift (dv_contDiffOn hU (hw n k) tdir).continuousOn hsub, ?_⟩
    filter_upwards [hB] with n hn
    have h := hn k
    have e : lpNorm ((parabolicCylinder ρ).indicator (shift z₀ (dv tdir (w n k)))) 6 volume =
        nT (shift z₀ (w n k)) (parabolicCylinder ρ) := by
      unfold nT nV
      rw [dv_shift]
    rw [e]
    linarith [nH_nonneg (shift z₀ (w n k)) (parabolicCylinder ρ),
      nG_nonneg (shift z₀ (w n k)) (parabolicCylinder ρ)]
  · intro i z₀ hz
    obtain ⟨ρ, hρ, hsub, B, hB⟩ := key z₀ hz
    refine ⟨ρ, hρ, B, fun n =>
      memLp_indicator_shift (dv_contDiffOn hU (hw n k) (sdir i)).continuousOn hsub, ?_⟩
    filter_upwards [hB] with n hn
    have h := hn k
    have e : lpNorm ((parabolicCylinder ρ).indicator (shift z₀ (dv (sdir i) (w n k)))) 6
        volume = nV (dv (sdir i) (shift z₀ (w n k))) (parabolicCylinder ρ) := by
      unfold nV
      rw [dv_shift]
    have h1 : nV (dv (sdir i) (shift z₀ (w n k))) (parabolicCylinder ρ) ≤
        nG (shift z₀ (w n k)) (parabolicCylinder ρ) :=
      Finset.single_le_sum (f := fun i => nV (dv (sdir i) (shift z₀ (w n k)))
        (parabolicCylinder ρ)) (fun _ _ => nV_nonneg _ _) (Finset.mem_univ i)
    rw [e]
    linarith [nH_nonneg (shift z₀ (w n k)) (parabolicCylinder ρ),
      nT_nonneg (shift z₀ (w n k)) (parabolicCylinder ρ)]
  · intro i j z₀ hz
    obtain ⟨ρ, hρ, hsub, B, hB⟩ := key z₀ hz
    refine ⟨ρ, hρ, B, fun n => memLp_indicator_shift
      (dv_contDiffOn hU (dv_contDiffOn hU (hw n k) (sdir j)) (sdir i)).continuousOn hsub, ?_⟩
    filter_upwards [hB] with n hn
    have h := hn k
    have e : lpNorm ((parabolicCylinder ρ).indicator
        (shift z₀ (dv (sdir i) (dv (sdir j) (w n k))))) 6 volume =
          nV (dv (sdir i) (dv (sdir j) (shift z₀ (w n k)))) (parabolicCylinder ρ) := by
      unfold nV
      rw [dv_shift, dv_shift]
    have h1 : nV (dv (sdir i) (dv (sdir j) (shift z₀ (w n k)))) (parabolicCylinder ρ) ≤
        nH (shift z₀ (w n k)) (parabolicCylinder ρ) :=
      (Finset.single_le_sum (f := fun j => nV (dv (sdir i) (dv (sdir j) (shift z₀ (w n k))))
          (parabolicCylinder ρ)) (fun _ _ => nV_nonneg _ _) (Finset.mem_univ j)).trans
        (Finset.single_le_sum (f := fun i => ∑ j, nV (dv (sdir i) (dv (sdir j)
          (shift z₀ (w n k)))) (parabolicCylinder ρ))
          (fun _ _ => Finset.sum_nonneg fun _ _ => nV_nonneg _ _) (Finset.mem_univ i))
    rw [e]
    linarith [nG_nonneg (shift z₀ (w n k)) (parabolicCylinder ρ),
      nT_nonneg (shift z₀ (w n k)) (parabolicCylinder ρ)]

end BryantVerification.ParabolicJets
