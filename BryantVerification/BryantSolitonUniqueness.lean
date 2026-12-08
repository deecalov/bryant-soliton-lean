import BryantVerification.BryantSolitonComplete

/-!
# Uniqueness of the certified Bryant geometry

Two `BryantSolitonData N` have the same metric and distance on `ℝⁿ`, and
their potentials differ by a constant. The scalar profiles determine the
arclength radius and its inverse, hence the coefficients on `[0, ∞)`.
Continuity supplies the endpoint values; no claim is made about unused
extensions to negative squared radii.

This compares certified objects. Reducing an arbitrary geometric soliton
to a `NormalizedBryantProfile` is a separate theorem.
-/

namespace BryantVerification

open Set Filter CartesianChart
open scoped ENNReal Topology

/-- Reconstruction of the radius only uses the profile on the closed ray. -/
lemma reconRadius_eqOn {h₁ h₂ : ℝ → ℝ} (hh : EqOn h₁ h₂ (Ici 0)) :
    EqOn (reconRadius h₁) (reconRadius h₂) (Ici 0) := by
  intro ξ hξ
  apply intervalIntegral.integral_congr
  intro η hη
  rw [uIcc_of_le hξ] at hη
  simp only [reconIntegrand, hh hη.1]

private lemma profile_pos {n : ℝ} {h p : ℝ → ℝ}
    (hp : NormalizedBryantProfile n h p) : ∀ ξ, 0 ≤ ξ → 0 < h ξ := by
  obtain ⟨h0, -, -, -, -, -, -, hsign, -⟩ := hp
  intro ξ hξ
  rcases eq_or_lt_of_le hξ with rfl | hξ
  · rw [h0]; norm_num
  · exact (hsign ξ hξ).1

private lemma profile_cont {n : ℝ} {h p : ℝ → ℝ}
    (hp : NormalizedBryantProfile n h p) : ContinuousOn h (Ici 0) := hp.2.2.2.2.1

private lemma profile_tail {n : ℝ} {h p : ℝ → ℝ}
    (hp : NormalizedBryantProfile n h p) :
    Tendsto (fun ξ => ξ * h ξ) atTop (nhds 1) := hp.2.2.2.2.2.2.2.2.2.2.1

namespace BryantSolitonData

variable {N : ℕ} (d₁ d₂ : BryantSolitonData N)

/-- Both profiles and their slopes agree, including the normalized tip. -/
theorem profile_eq :
    EqOn d₁.h d₂.h (Ici 0) ∧ EqOn d₁.p d₂.p (Ici 0) := by
  obtain ⟨h0, hp0, -, -, hc, hd, hq, hsign, -⟩ := d₁.profile
  obtain ⟨hh, hp⟩ := d₂.profile_unique hc hd hq hsign h0
  refine ⟨fun ξ hξ => hh ξ hξ, ?_⟩
  intro ξ hξ
  change 0 ≤ ξ at hξ
  rcases eq_or_lt_of_le hξ with rfl | hξ
  · exact hp0.trans d₂.profile.2.1.symm
  · exact hp ξ hξ

/-- The two arclength radii coincide on the closed ray. -/
theorem radius_eqOn : EqOn (reconRadius d₁.h) (reconRadius d₂.h) (Ici 0) :=
  reconRadius_eqOn (d₁.profile_eq d₂).1

/-- The inverse radii coincide by injectivity on the closed ray. -/
theorem inverse_eqOn : EqOn (reconInv d₁.h) (reconInv d₂.h) (Ici 0) := by
  intro r hr
  have hξ₁ := reconInv_nonneg (profile_cont d₁.profile) (profile_pos d₁.profile)
    (profile_tail d₁.profile) hr
  have hξ₂ := reconInv_nonneg (profile_cont d₂.profile) (profile_pos d₂.profile)
    (profile_tail d₂.profile) hr
  apply (reconRadius_strictMonoOn (profile_cont d₂.profile)
    (profile_pos d₂.profile)).injOn hξ₁ hξ₂
  rw [← d₁.radius_eqOn d₂ hξ₁,
    reconRadius_reconInv (profile_cont d₁.profile) (profile_pos d₁.profile)
      (profile_tail d₁.profile) hr,
    reconRadius_reconInv (profile_cont d₂.profile) (profile_pos d₂.profile)
      (profile_tail d₂.profile) hr]

/-- The tangential coefficient is unique at every squared radius used by the metric. -/
theorem A_eqOn : EqOn d₁.A d₂.A (Ici 0) := by
  intro s hs
  change 0 ≤ s at hs
  rcases eq_or_lt_of_le hs with rfl | hs
  · exact d₁.metric.1.trans d₂.metric.1.symm
  · have hr := Real.sqrt_pos.mpr hs
    have heq := d₁.inverse_eqOn d₂ (le_of_lt hr)
    rw [d₁.radius _ hr, d₂.radius _ hr, Real.sq_sqrt hs.le] at heq
    exact mul_left_cancel₀ (ne_of_gt hs) heq

/-- Arclength normalization determines the radial correction, with its tip
value supplied by continuity. -/
theorem B_eqOn : EqOn d₁.B d₂.B (Ici 0) := by
  have hpos : EqOn d₁.B d₂.B (Ioi 0) := by
    intro s hs
    change 0 < s at hs
    have h₁ := d₁.metric.2.2.1 s
    have h₂ := d₂.metric.2.2.1 s
    have hA := d₁.A_eqOn d₂ (le_of_lt hs)
    have heq : s * d₁.B s = s * d₂.B s := by linarith
    exact mul_left_cancel₀ (ne_of_gt hs) heq
  simpa only [closure_Ioi] using hpos.closure d₁.contB d₂.contB

/-- The reconstructed radial potential slopes agree away from the tip. -/
theorem reconSlope_eqOn :
    EqOn (reconSlope (N : ℝ) d₁.h d₁.p) (reconSlope (N : ℝ) d₂.h d₂.p) (Ioi 0) := by
  intro r hr
  change 0 < r at hr
  have hξ := reconInv_pos (profile_cont d₂.profile) (profile_pos d₂.profile)
    (profile_tail d₂.profile) hr
  simp only [reconSlope, reconXd, d₁.inverse_eqOn d₂ hr.le,
    (d₁.profile_eq d₂).1 hξ.le, (d₁.profile_eq d₂).2 hξ.le]

/-- The potential derivatives coincide at positive squared radii. -/
theorem F1_eqOn : EqOn d₁.F1 d₂.F1 (Ioi 0) := by
  intro s hs
  change 0 < s at hs
  have hr := Real.sqrt_pos.mpr hs
  have heq := d₁.reconSlope_eqOn d₂ hr
  rw [← d₁.slope _ hr, ← d₂.slope _ hr, Real.mul_self_sqrt hs.le] at heq
  exact mul_left_cancel₀ (mul_ne_zero two_ne_zero (ne_of_gt hr)) heq

/-- The additive constant is exactly the difference of the tip values. -/
theorem potential_sub_eq {s : ℝ} (hs : 0 ≤ s) :
    d₁.Fp s - d₂.Fp s = d₁.Fp 0 - d₂.Fp 0 := by
  rcases eq_or_lt_of_le hs with rfl | hs
  · rfl
  · have hd : ∀ t ∈ Ioo (0 : ℝ) s,
        HasDerivAt (fun u => d₁.Fp u - d₂.Fp u) 0 t := by
      intro t ht
      have hsub := (d₁.potential t).sub (d₂.potential t)
      rw [d₁.F1_eqOn d₂ ht.1, sub_self] at hsub
      exact hsub
    have hc : ContinuousOn (fun u => d₁.Fp u - d₂.Fp u) (Icc (0 : ℝ) s) :=
      fun t _ => ((d₁.potential t).sub (d₂.potential t)).continuousAt.continuousWithinAt
    obtain ⟨t, ht, heq⟩ := exists_hasDerivAt_eq_slope
      (fun u => d₁.Fp u - d₂.Fp u) (fun _ => (0 : ℝ)) hs hc hd
    have hz : (d₁.Fp s - d₂.Fp s) - (d₁.Fp 0 - d₂.Fp 0) = 0 :=
      (div_eq_zero_iff.mp heq.symm).resolve_right (by linarith)
    exact sub_eq_zero.mp hz

/-- The chart metrics are equal at every point, including the origin. -/
theorem metric_eq : gCart (N := N) d₁.A d₁.B = gCart d₂.A d₂.B := by
  funext x i j
  have hs : 0 ≤ CartesianChart.sq x := Finset.sum_nonneg fun k _ => mul_self_nonneg (x k)
  simp only [gCart, Matrix.of_apply, d₁.A_eqOn d₂ hs, d₁.B_eqOn d₂ hs]

/-- The coordinate inverse metrics agree as well. -/
theorem inverse_metric_eq : ginvCart (N := N) d₁.A d₁.B = ginvCart d₂.A d₂.B := by
  funext x i j
  have hs : 0 ≤ CartesianChart.sq x := Finset.sum_nonneg fun k _ => mul_self_nonneg (x k)
  simp only [ginvCart, Matrix.of_apply, d₁.A_eqOn d₂ hs, d₁.B_eqOn d₂ hs]

/-- Equal metrics give equal speeds for every parametrized curve. -/
theorem speed_eq (γ V : ℝ → (Fin N → ℝ)) :
    cartSpeed d₁.A d₁.B γ V = cartSpeed d₂.A d₂.B γ V := by
  funext t
  simp only [cartSpeed, d₁.metric_eq d₂]

/-- The infima use exactly the same curves and equal lengths. -/
theorem distance_eq : cartPathInf (N := N) d₁.A d₁.B = cartPathInf d₂.A d₂.B := by
  funext x y
  simp only [cartPathInf, d₁.speed_eq d₂]

/-- The geometric potentials differ by their tip constant on all of `ℝⁿ`. -/
theorem potential_eq (x : Fin N → ℝ) :
    d₁.Fp (CartesianChart.sq x) =
      d₂.Fp (CartesianChart.sq x) + (d₁.Fp 0 - d₂.Fp 0) := by
  have hs : 0 ≤ CartesianChart.sq x := Finset.sum_nonneg fun k _ => mul_self_nonneg (x k)
  have heq := d₁.potential_sub_eq d₂ hs
  linarith

/-- **Uniqueness of the certified geometry**, with precisely the unavoidable
additive freedom in the potential. -/
theorem unique :
    gCart (N := N) d₁.A d₁.B = gCart d₂.A d₂.B ∧
    cartPathInf (N := N) d₁.A d₁.B = cartPathInf d₂.A d₂.B ∧
    ∃ c : ℝ, ∀ x : Fin N → ℝ, d₁.Fp (CartesianChart.sq x) = d₂.Fp (CartesianChart.sq x) + c :=
  ⟨d₁.metric_eq d₂, d₁.distance_eq d₂, d₁.Fp 0 - d₂.Fp 0, d₁.potential_eq d₂⟩

end BryantSolitonData

/-- The identity on coordinates is an isometry between any two certified
soliton spaces in the same dimension. -/
def BryantSpace.isometryEquiv {N : ℕ} (d₁ d₂ : BryantSolitonData N) :
    BryantSpace N d₁ ≃ᵢ BryantSpace N d₂ where
  toFun x := BryantSpace.ofPoint x.toPoint
  invFun x := BryantSpace.ofPoint x.toPoint
  left_inv _ := rfl
  right_inv _ := rfl
  isometry_toFun := by
    intro x y
    change cartPathInf d₂.A d₂.B x.toPoint y.toPoint = cartPathInf d₁.A d₁.B x.toPoint y.toPoint
    rw [d₁.distance_eq d₂]

end BryantVerification
