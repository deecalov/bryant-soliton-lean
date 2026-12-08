import Mathlib.Analysis.Calculus.Deriv.MeanValue
import Mathlib.Analysis.Calculus.Deriv.Inv
import Mathlib.Topology.Order.Compact

noncomputable section
open Set Filter
open scoped Topology

namespace BryantVerification.Symmetry

/-- A proper exhaustion decreasing along a complete forward flow transports
upper bounds from a compact sublevel. The comparison is non-strict; a small
multiple of the exhaustion supplies the strict inequality at a maximum. -/
theorem upper_bound_of_inward_flow
    {N : Type*} [TopologicalSpace N]
    (u H e d : N → ℝ) (phi : ℝ → N → N)
    (hu : Continuous u) (hH : Continuous H)
    (hproper : ∀ r : ℝ, IsCompact {x : N | u x ≤ r})
    (hu1 : ∀ x : N, 1 ≤ u x)
    (hzero : ∀ x : N, phi 0 x = x)
    (hphi : ∀ x : N, Continuous (fun t : ℝ => phi t x))
    (hdu : ∀ x t, HasDerivAt (fun s : ℝ => u (phi s x)) (-e (phi t x)) t)
    (hdH : ∀ x t, HasDerivAt (fun s : ℝ => H (phi s x)) (d (phi t x)) t)
    (he : ∀ x, 0 ≤ e x) {A c : ℝ} (hc : 0 < c)
    (hgap : ∀ x, A < u x → c ≤ e x)
    (hinward : ∀ x, A < u x → 0 ≤ d x) :
    ∃ B : ℝ, 0 ≤ B ∧ ∀ x : N, H x ≤ B := by
  obtain ⟨B0, hB0⟩ := (hproper A).bddAbove_image hH.continuousOn
  let B := max B0 0
  refine ⟨B, le_max_right _ _, ?_⟩
  intro x
  by_contra hbad
  have hBx : B < H x := lt_of_not_ge hbad
  have hux : 0 < u x := lt_of_lt_of_le zero_lt_one (hu1 x)
  let eps := (H x - B) / (2 * u x)
  have heps : 0 < eps := by dsimp [eps]; positivity
  let G : N → ℝ := fun y => H y - eps * u y
  have hG : Continuous G := hH.sub (continuous_const.mul hu)
  have hGx : B < G x := by
    have hcancel : eps * u x = (H x - B) / 2 := by dsimp [eps]; field_simp
    dsimp only [G]
    rw [hcancel]
    linarith
  obtain ⟨q, hq, hmax⟩ := (hproper (u x)).exists_isMaxOn
    (show ({y : N | u y ≤ u x}).Nonempty from ⟨x, by change u x ≤ u x; rfl⟩)
    hG.continuousOn
  have hGq : B < G q := hGx.trans_le (hmax (show x ∈ {y : N | u y ≤ u x} by
    change u x ≤ u x; rfl))
  have hqhigh : A < u q := by
    by_contra hn
    have hqA : u q ≤ A := le_of_not_gt hn
    have hbound : H q ≤ B := (hB0 ⟨q, hqA, rfl⟩).trans (le_max_left _ _)
    have hsub : G q ≤ H q := by
      dsimp only [G]
      nlinarith [hu1 q]
    exact (not_le_of_gt hGq) (hsub.trans hbound)
  have hanti : Antitone (fun t : ℝ => u (phi t q)) := by
    apply antitone_of_deriv_nonpos (fun t => (hdu q t).differentiableAt)
    intro t
    rw [(hdu q t).deriv]
    exact neg_nonpos.mpr (he _)
  have hnhds : {t : ℝ | A < u (phi t q)} ∈ 𝓝 (0 : ℝ) :=
    (isOpen_Ioi.preimage (hu.comp (hphi q))).mem_nhds (by simpa [hzero] using hqhigh)
  obtain ⟨rho, hrho, hball⟩ := Metric.mem_nhds_iff.mp hnhds
  let t := rho / 2
  have ht : 0 < t := half_pos hrho
  have hhigh (s : ℝ) (hs : s ∈ Icc 0 t) : A < u (phi s q) := by
    apply hball
    change dist s 0 < rho
    rw [Real.dist_eq, sub_zero, abs_of_nonneg hs.1]
    dsimp only [t] at hs
    linarith [hs.2]
  have hdiff (s : ℝ) : HasDerivAt (fun r : ℝ => -G (phi r q))
      (-(d (phi s q) + eps * e (phi s q))) s := by
    convert ((hdH q s).sub ((hdu q s).const_mul eps)).neg using 1 <;>
      first | rfl | ring
  have hderiv (s : ℝ) (hs : s ∈ interior (Icc 0 t)) :
      deriv (fun r : ℝ => -G (phi r q)) s ≤ -(eps * c) := by
    rw [(hdiff s).deriv]
    have hs' := interior_subset hs
    have h1 := hinward _ (hhigh s hs')
    have h2 := hgap _ (hhigh s hs')
    nlinarith
  have hdrop := (convex_Icc (0 : ℝ) t).image_sub_le_mul_sub_of_deriv_le
    (fun s _ => (hdiff s).continuousAt.continuousWithinAt)
    (fun s _ => (hdiff s).differentiableAt.differentiableWithinAt)
    hderiv 0 (by simp [ht.le]) t (by simp [ht.le]) ht.le
  have hinside : phi t q ∈ {y : N | u y ≤ u x} := by
    change u (phi t q) ≤ u x
    have hle := hanti ht.le
    change u (phi t q) ≤ u (phi 0 q) at hle
    rw [hzero] at hle
    exact hle.trans hq
  have hupper := hmax hinside
  change G (phi t q) ≤ G q at hupper
  rw [hzero] at hdrop
  have hpos := mul_pos (mul_pos heps hc) ht
  linarith

/-- Reciprocal curvature has two affine comparison bounds along a decreasing
potential flow. All differential hypotheses will be supplied by the soliton. -/
theorem reciprocal_comparison_from_flow
    {N : Type*} [TopologicalSpace N]
    (u R e rho : N → ℝ) (phi : ℝ → N → N)
    (hu : Continuous u) (hR : Continuous R) (hRpos : ∀ x, 0 < R x)
    (hproper : ∀ r : ℝ, IsCompact {x : N | u x ≤ r}) (hu1 : ∀ x, 1 ≤ u x)
    (hzero : ∀ x, phi 0 x = x) (hphi : ∀ x, Continuous (fun t : ℝ => phi t x))
    (hdu : ∀ x t, HasDerivAt (fun s : ℝ => u (phi s x)) (-e (phi t x)) t)
    (hdR : ∀ x t, HasDerivAt (fun s : ℝ => R (phi s x)) (rho (phi t x)) t)
    {C eta A : ℝ} (hC : 0 < C) (heta : 0 < eta)
    (he : ∀ x, 0 ≤ e x) (hham : ∀ x, R x + e x = C)
    (hsmall : ∀ x, A < u x → R x ≤ C / 2)
    (hslope : ∀ x, A < u x → (R x)^2 / 3 ≤ rho x ∧ rho x ≤ eta * (R x)^2) :
    ∃ B1 B2 : ℝ, 0 ≤ B1 ∧ 0 ≤ B2 ∧ ∀ x,
      (R x)⁻¹ ≤ B1 + (2 * eta / C) * u x ∧
      u x / (3 * C) ≤ (R x)⁻¹ + B2 := by
  let K := 2 * eta / C
  let L := 1 / (3 * C)
  have hK : 0 < K := by dsimp [K]; positivity
  have hL : 0 < L := by dsimp [L]; positivity
  have hKC : K * (C / 2) = eta := by dsimp [K]; field_simp
  have hLC : L * C = 1 / 3 := by dsimp [L]; field_simp
  have heC (x : N) : e x ≤ C := by linarith [hham x, hRpos x]
  have hgap (x : N) (hx : A < u x) : C / 2 ≤ e x := by
    linarith [hsmall x hx, hham x]
  have hinv : Continuous (fun x => (R x)⁻¹) := hR.inv₀ (fun x => (hRpos x).ne')
  let H1 := fun x : N => (R x)⁻¹ - K * u x
  let H2 := fun x : N => L * u x - (R x)⁻¹
  let d1 := fun x : N => -(rho x / (R x)^2) + K * e x
  let d2 := fun x : N => -(L * e x) + rho x / (R x)^2
  have hd1 (x : N) (t : ℝ) : HasDerivAt (fun s : ℝ => H1 (phi s x))
      (d1 (phi t x)) t := by
    convert ((hdR x t).inv (hRpos _).ne').sub ((hdu x t).const_mul K) using 1 <;>
      first | rfl | ring
  have hd2 (x : N) (t : ℝ) : HasDerivAt (fun s : ℝ => H2 (phi s x))
      (d2 (phi t x)) t := by
    convert ((hdu x t).const_mul L).sub ((hdR x t).inv (hRpos _).ne') using 1 <;>
      first | rfl | ring
  have hpos1 (x : N) (hx : A < u x) : 0 ≤ d1 x := by
    have hratio : rho x / (R x)^2 ≤ eta :=
      (div_le_iff₀ (sq_pos_of_pos (hRpos x))).mpr (hslope x hx).2
    have hmul := mul_le_mul_of_nonneg_left (hgap x hx) hK.le
    rw [hKC] at hmul
    dsimp only [d1]
    linarith
  have hpos2 (x : N) (hx : A < u x) : 0 ≤ d2 x := by
    have hratio : 1 / 3 ≤ rho x / (R x)^2 := by
      apply (le_div_iff₀ (sq_pos_of_pos (hRpos x))).mpr
      linarith [(hslope x hx).1]
    have hmul := mul_le_mul_of_nonneg_left (heC x) hL.le
    rw [hLC] at hmul
    dsimp only [d2]
    linarith
  obtain ⟨B1, hB1, hb1⟩ := upper_bound_of_inward_flow u H1 e d1 phi hu
    (hinv.sub (continuous_const.mul hu)) hproper hu1 hzero hphi hdu hd1 he
    (by positivity : 0 < C / 2) hgap hpos1
  obtain ⟨B2, hB2, hb2⟩ := upper_bound_of_inward_flow u H2 e d2 phi hu
    ((continuous_const.mul hu).sub hinv) hproper hu1 hzero hphi hdu hd2 he
    (by positivity : 0 < C / 2) hgap hpos2
  refine ⟨B1, B2, hB1, hB2, fun x => ?_⟩
  have h1 := hb1 x
  have h2 := hb2 x
  change (R x)⁻¹ - K * u x ≤ B1 at h1
  change L * u x - (R x)⁻¹ ≤ B2 at h2
  constructor
  · change (R x)⁻¹ ≤ B1 + K * u x
    linarith
  · simpa [L, div_eq_mul_inv, mul_comm] using
      (show L * u x ≤ (R x)⁻¹ + B2 by linarith)

theorem two_sided_scalar_bounds_of_reciprocal_bounds
    {N : Type*} (u R : N → ℝ) {C eta B1 B2 : ℝ}
    (hC : 0 < C) (heta : 0 < eta) (hB1 : 0 ≤ B1) (hB2 : 0 ≤ B2)
    (hu : ∀ x, 1 ≤ u x) (hR : ∀ x, 0 < R x) (hRC : ∀ x, R x ≤ C)
    (hb : ∀ x, (R x)⁻¹ ≤ B1 + (2 * eta / C) * u x ∧
      u x / (3 * C) ≤ (R x)⁻¹ + B2) :
    ∃ a b : ℝ, 0 < a ∧ 0 < b ∧ ∀ x, a / u x ≤ R x ∧ R x ≤ b / u x := by
  let D := B1 + 2 * eta / C
  have hD : 0 < D := by dsimp [D]; positivity
  refine ⟨1 / D, (1 + B2 * C) * (3 * C), by positivity, by positivity, fun x => ?_⟩
  have hux : 0 < u x := lt_of_lt_of_le zero_lt_one (hu x)
  have hid : (R x)⁻¹ * R x = 1 := inv_mul_cancel₀ (hR x).ne'
  have hbound : (R x)⁻¹ ≤ D * u x := by
    have hh := mul_le_mul_of_nonneg_left (hu x) hB1
    dsimp only [D]
    nlinarith [(hb x).1]
  have hmul := mul_le_mul_of_nonneg_right hbound (hR x).le
  rw [hid] at hmul
  have hlower : 1 / D ≤ R x * u x := (div_le_iff₀ hD).mpr (by nlinarith)
  have hupper1 := mul_le_mul_of_nonneg_right (hb x).2 (hR x).le
  have hupper2 := mul_le_mul_of_nonneg_left (hRC x) hB2
  have hupp : u x * R x ≤ (1 + B2 * C) * (3 * C) := by
    have heq : u x / (3 * C) * R x = (u x * R x) / (3 * C) := by ring
    rw [add_mul, hid, heq] at hupper1
    exact (div_le_iff₀ (by positivity : 0 < 3 * C)).mp (by linarith)
  exact ⟨(div_le_iff₀ hux).mpr hlower, (le_div_iff₀ hux).mpr (by nlinarith)⟩

end BryantVerification.Symmetry
