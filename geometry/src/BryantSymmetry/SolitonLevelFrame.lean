import BryantSymmetry.LevelLiftMetric
import BryantSymmetry.SolitonLevelLift
import BryantSymmetry.ApproximateRotationsFromLevels

/-!
# The frame bound and the tangential Lie derivative of the lifted Killing fields

On the soliton, let `Ū_1, Ū_2, Ū_3` be fields on a level `Σ = {F = r}` with the frame identity
`Σ_k γ̄(Ū_k, a) γ̄(Ū_k, b) = γ̄(a, b)` for a metric `γ̄` on `Σ` (Part 63 for a metric of curvature
one), and let `U_k` be their lifts by the flow of `X / |X|²` (Parts 67-68).  In terms of the
transported level metrics `G_s = ι_s^* g` (Part 70):

* if `|G_s(a, b) - c u γ̄(a, b)| ≤ C u^(7/8) |a|_γ̄ |b|_γ̄` (the convergence (10) of Section 3 of
  [Brendle, arXiv 1202.1264](https://arxiv.org/abs/1202.1264), with `u` the shifted potential on
  the level `r + s`), then `|Σ_k g(U_k, v)² - c u |v|²| ≤ 17 C u^(7/8) |v|²` for `v` tangent to
  the levels (`steady_lift_frame_bound`);
* if `|L_{Ū_k} G_s(a, b)| ≤ C u^(-1/8) |a|_{G_s} |b|_{G_s}` (equation (12)), then
  `|L_{U_k} g(v, w)| ≤ C u^(-1/8) |v| |w|` for `v, w` tangent to the levels
  (`steady_lift_lie_bound`), by the naturality of Part 69; the lifted fields are complete since
  they are tangent to the levels of the proper potential (`steady_lift_complete`).

Together with the tangency and equation (13) of Part 68 this gives four of the five clauses of the
hypothesis `LevelRotationFields` of Part 62; with the derivative bound of step 5 for the lifted
fields as the remaining hypothesis, `levelRotationFields_of_level_data` concludes
`LevelRotationFields`.
-/

noncomputable section
open Bundle Manifold Set Filter
open scoped Manifold ContDiff Topology BigOperators
set_option backward.isDefEq.respectTransparency false
set_option maxHeartbeats 1600000

namespace BryantVerification.LevelLift

/-- The real inequality of the frame bound. -/
theorem frame_real_bound (x d : Fin 3 → ℝ) {A lam η e : ℝ} (hA : 0 ≤ A) (hlam : 0 < lam)
    (hη : 0 ≤ η) (hηlam : η ≤ lam / 2) (hx : ∑ k, x k ^ 2 = A) (hd : ∀ k, |d k| ≤ η * Real.sqrt A)
    (he : |e| ≤ η * A) :
    |∑ k, (lam * x k + d k) ^ 2 - lam * (lam * A + e)| ≤ 17 * η * (lam * A + e) := by
  have hsA := Real.sq_sqrt hA
  have hsA0 := Real.sqrt_nonneg A
  have hxk : ∀ k, |x k| ≤ Real.sqrt A := by
    intro k
    rw [← Real.sqrt_sq_eq_abs]
    apply Real.sqrt_le_sqrt
    rw [← hx]
    exact Finset.single_le_sum (f := fun j => x j ^ 2) (fun j _ => sq_nonneg _) (Finset.mem_univ k)
  have hcross : ∀ k, |x k * d k| ≤ η * A := by
    intro k
    rw [abs_mul]
    calc |x k| * |d k| ≤ Real.sqrt A * (η * Real.sqrt A) :=
          mul_le_mul (hxk k) (hd k) (abs_nonneg _) hsA0
      _ = η * Real.sqrt A ^ 2 := by ring
      _ = η * A := by rw [hsA]
  have hdd : ∀ k, d k ^ 2 ≤ η ^ 2 * A := by
    intro k
    have h1 := hd k
    have h2 : d k ^ 2 = |d k| ^ 2 := (sq_abs _).symm
    rw [h2]
    calc |d k| ^ 2 ≤ (η * Real.sqrt A) ^ 2 := pow_le_pow_left₀ (abs_nonneg _) h1 2
      _ = η ^ 2 * A := by rw [mul_pow, hsA]
  have hexp : ∑ k, (lam * x k + d k) ^ 2 - lam * (lam * A + e) =
      2 * lam * ∑ k, x k * d k + ∑ k, d k ^ 2 - lam * e := by
    have : ∑ k, (lam * x k + d k) ^ 2 = lam ^ 2 * ∑ k, x k ^ 2 + 2 * lam * ∑ k, x k * d k +
        ∑ k, d k ^ 2 := by
      simp only [Fin.sum_univ_three]
      ring
    rw [this, hx]
    ring
  rw [hexp]
  have hs1 : |∑ k, x k * d k| ≤ 3 * (η * A) := by
    calc |∑ k, x k * d k| ≤ ∑ k, |x k * d k| := Finset.abs_sum_le_sum_abs _ _
      _ ≤ ∑ _k : Fin 3, η * A := Finset.sum_le_sum fun k _ => hcross k
      _ = 3 * (η * A) := by simp
  have hs2 : ∑ k, d k ^ 2 ≤ 3 * (η ^ 2 * A) := by
    calc ∑ k, d k ^ 2 ≤ ∑ _k : Fin 3, η ^ 2 * A := Finset.sum_le_sum fun k _ => hdd k
      _ = 3 * (η ^ 2 * A) := by simp
  have hs20 : 0 ≤ ∑ k, d k ^ 2 := Finset.sum_nonneg fun k _ => sq_nonneg _
  have hle1 : |2 * lam * ∑ k, x k * d k + ∑ k, d k ^ 2 - lam * e| ≤ 7 * lam * η * A + 3 * η ^ 2 * A := by
    have h1 : |2 * lam * ∑ k, x k * d k| ≤ 6 * lam * η * A := by
      rw [abs_mul, abs_of_pos (by positivity : (0 : ℝ) < 2 * lam)]
      nlinarith
    have h2 : |lam * e| ≤ lam * η * A := by
      rw [abs_mul, abs_of_pos hlam]
      have := mul_le_mul_of_nonneg_left he hlam.le
      linarith
    calc |2 * lam * ∑ k, x k * d k + ∑ k, d k ^ 2 - lam * e|
        ≤ |2 * lam * ∑ k, x k * d k| + |∑ k, d k ^ 2| + |lam * e| := by
          have := abs_add_three (2 * lam * ∑ k, x k * d k) (∑ k, d k ^ 2) (-(lam * e))
          rw [abs_neg] at this
          calc _ = |2 * lam * ∑ k, x k * d k + ∑ k, d k ^ 2 + -(lam * e)| := by ring_nf
            _ ≤ _ := this
      _ ≤ 6 * lam * η * A + 3 * (η ^ 2 * A) + lam * η * A := by
          rw [abs_of_nonneg hs20]
          linarith
      _ = 7 * lam * η * A + 3 * η ^ 2 * A := by ring
  -- `A ≤ 2 (lam A + e) / lam`
  have hG : lam * A / 2 ≤ lam * A + e := by
    have := (abs_le.mp he).1
    have := mul_le_mul_of_nonneg_right hηlam hA
    nlinarith
  calc |2 * lam * ∑ k, x k * d k + ∑ k, d k ^ 2 - lam * e| ≤ 7 * lam * η * A + 3 * η ^ 2 * A := hle1
    _ ≤ 17 * η * (lam * A / 2) := by
        nlinarith [mul_nonneg (sub_nonneg.mpr hηlam) (mul_nonneg hη hA)]
    _ ≤ 17 * η * (lam * A + e) := by
        apply mul_le_mul_of_nonneg_left hG
        positivity

/-- The frame bound in terms of the values `y k = λ x k + d k` and `B = λ A + e`. -/
theorem frame_real_bound' (x y : Fin 3 → ℝ) {A B lam η : ℝ} (hA : 0 ≤ A) (hlam : 0 < lam)
    (hη : 0 ≤ η) (hηlam : η ≤ lam / 2) (hx : ∑ k, x k ^ 2 = A)
    (hy : ∀ k, |y k - lam * x k| ≤ η * Real.sqrt A) (hB : |B - lam * A| ≤ η * A) :
    |∑ k, y k ^ 2 - lam * B| ≤ 17 * η * B := by
  have h := frame_real_bound x (fun k ↦ y k - lam * x k) hA hlam hη hηlam hx hy hB
  have e1 : ∀ k, lam * x k + (y k - lam * x k) = y k := fun k ↦ by ring
  have e2 : lam * A + (B - lam * A) = B := by ring
  simp only [e1, e2] at h
  exact h

/-- The vectors of a frame `Σ_k ⟨U_k, a⟩² = |a|²` have length at most one. -/
theorem frame_diag_le_one (q : Fin 3 → ℝ) (j : Fin 3) (hsum : ∑ k, q k ^ 2 = q j) : q j ≤ 1 := by
  have h : q j ^ 2 ≤ ∑ k, q k ^ 2 :=
    Finset.single_le_sum (f := fun k => q k ^ 2) (fun k _ => sq_nonneg (q k)) (Finset.mem_univ j)
  rw [hsum] at h
  nlinarith

/-- A bound with the constant `C` is a bound with the constant `17 C`. -/
theorem le_seventeen_mul {B C a b : ℝ} (hC : 0 ≤ C) (ha : 0 ≤ a) (hb : 0 ≤ b)
    (h : B ≤ C * a * b) : B ≤ 17 * C * a * b := by
  nlinarith [mul_nonneg (mul_nonneg hC ha) hb]

open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Operator
open DifferentialGeometry.Geometry.Connection DifferentialGeometry.Geometry.Curvature
open DifferentialGeometry.Tensor0SBundle DifferentialGeometry.Tensor.RicciIdentity
open DifferentialGeometry.Tensor.RSTensor
open DifferentialGeometry.Analysis.ODE DifferentialGeometry.Topology.Morse
open DifferentialGeometry.PDE.DeTurck DifferentialGeometry.PDE.RicciFlow.Pullback
open DifferentialGeometry.PDE.RicciFlow
open BryantVerification.UpstreamAdapter BryantVerification.Symmetry BryantVerification.Killing
open BryantVerification.Roundness BryantVerification.LevelGeometry
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace

variable {M : Type*} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M] [SigmaCompactSpace M]
  {g : SmoothRiemannianMetric (model 3) M} {f : C^∞⟮model 3, M; ℝ⟯}

omit [SigmaCompactSpace M] in
/-- **The lifted fields are complete**: they are tangent to the levels of a proper potential. -/
theorem steady_lift_complete {p : M}
    (hcrit : ∀ q : M, mfderiv (model 3) 𝓘(ℝ, ℝ) (paperPotential f : M → ℝ) q = 0 → q = p)
    {a₀ a₁ r : ℝ} (hp : paperPotential f p < a₀) (h01 : a₀ < a₁) (har : a₁ < r)
    (hc : ∀ x : M, ∃ γ : ℝ → M, γ 0 = x ∧
      IsMIntegralCurve γ (fun y : M ↦ transportSection (g := g) hcrit hp h01 y))
    (hreg : ∀ x : M, paperPotential f x = r →
      ¬ IsCriticalPointAt (model 3) (paperPotential f) x)
    {a₂ a₃ : ℝ} (h2 : a₁ < a₂) (h23 : a₂ < a₃)
    (hproper : IsProperMap (paperPotential f : M → ℝ)) :
    letI := manifoldLevelSetChartedSpace (model 3) (paperPotential f) r
      (paperPotential f).contMDiff hreg
    letI := manifoldLevelSetIsManifold (model 3) (paperPotential f) r
      (paperPotential f).contMDiff hreg
    ∀ (Ub : Cₛ^∞⟮𝓘(ℝ, MorseModel 2); MorseModel 2,
      (TangentSpace 𝓘(ℝ, MorseModel 2) : LevelSetSpace (paperPotential f) r → Type _)⟯) (x : M),
    ∃ γ : ℝ → M, γ 0 = x ∧ IsMIntegralCurve γ (fun z : M ↦
      liftField (transportSection (g := g) hcrit hp h01) hc har (paperPotential f).contMDiff hreg
        (transport_flow_shift hcrit hp h01 hc) h2 h23 Ub z) := by
  let := manifoldLevelSetChartedSpace (model 3) (paperPotential f) r
    (paperPotential f).contMDiff hreg
  let := manifoldLevelSetIsManifold (model 3) (paperPotential f) r
    (paperPotential f).contMDiff hreg
  intro Ub x
  exact complete_of_proper_firstIntegral (paperPotential f) hproper
    ⟨fun z ↦ liftField (transportSection (g := g) hcrit hp h01) hc har
      (paperPotential f).contMDiff hreg (transport_flow_shift hcrit hp h01 hc) h2 h23 Ub z,
      (liftField (transportSection (g := g) hcrit hp h01) hc har
      (paperPotential f).contMDiff hreg (transport_flow_shift hcrit hp h01 hc) h2 h23 Ub).contMDiff⟩
    (fun z ↦ liftField_tangent (transportSection (g := g) hcrit hp h01) hc har
      (paperPotential f).contMDiff hreg (transport_flow_shift hcrit hp h01 hc) h2 h23 Ub z) x

omit [SigmaCompactSpace M] in
/-- The frame bound at a point of the level `r + s`, from the convergence (10) on the level. -/
theorem steady_lift_frame_at {p : M}
    (hcrit : ∀ q : M, mfderiv (model 3) 𝓘(ℝ, ℝ) (paperPotential f : M → ℝ) q = 0 → q = p)
    {a₀ a₁ r : ℝ} (hp : paperPotential f p < a₀) (h01 : a₀ < a₁) (har : a₁ < r)
    (hc : ∀ x : M, ∃ γ : ℝ → M, γ 0 = x ∧
      IsMIntegralCurve γ (fun y : M ↦ transportSection (g := g) hcrit hp h01 y))
    (hreg : ∀ x : M, paperPotential f x = r →
      ¬ IsCriticalPointAt (model 3) (paperPotential f) x)
    {a₂ a₃ : ℝ} (h2 : a₁ < a₂) (h23 : a₂ < a₃) :
    letI := manifoldLevelSetChartedSpace (model 3) (paperPotential f) r
      (paperPotential f).contMDiff hreg
    letI := manifoldLevelSetIsManifold (model 3) (paperPotential f) r
      (paperPotential f).contMDiff hreg
    ∀ (Ub : Fin 3 → Cₛ^∞⟮𝓘(ℝ, MorseModel 2); MorseModel 2,
      (TangentSpace 𝓘(ℝ, MorseModel 2) : LevelSetSpace (paperPotential f) r → Type _)⟯)
      (γb : SmoothRiemannianMetric 𝓘(ℝ, MorseModel 2) (LevelSetSpace (paperPotential f) r)),
    (∀ y (a b : TangentSpace 𝓘(ℝ, MorseModel 2) y),
      ∑ k, γb.inner y (Ub k y) a * γb.inner y (Ub k y) b = γb.inner y a b) →
    ∀ {c C s : ℝ}, 0 < c → 0 ≤ C → a₃ ≤ r + s →
    ∀ (y : LevelSetSpace (paperPotential f) r) (x : M),
    iota (transportSection (g := g) hcrit hp h01) hc (paperPotential f) r s y = x →
    0 < shiftedPotential f p x →
    C * shiftedPotential f p x ^ (7 / 8 : ℝ) ≤ c * shiftedPotential f p x / 2 →
    (∀ a b : TangentSpace 𝓘(ℝ, MorseModel 2) y,
      |(levelMetric g (transportSection (g := g) hcrit hp h01) hc (paperPotential f) r
          (paperPotential f).contMDiff hreg s).inner y a b -
        c * shiftedPotential f p x * γb.inner y a b| ≤
        C * shiftedPotential f p x ^ (7 / 8 : ℝ) *
          (Real.sqrt (γb.inner y a a) * Real.sqrt (γb.inner y b b))) →
    ∀ v : TangentSpace (model 3) x, g.inner x (potentialGradientSection g f x) v = 0 →
    |∑ k, (g.inner x (liftField (transportSection (g := g) hcrit hp h01) hc har
        (paperPotential f).contMDiff hreg (transport_flow_shift hcrit hp h01 hc) h2 h23 (Ub k) x)
        v) ^ 2 - c * shiftedPotential f p x * g.inner x v v| ≤
      17 * C * shiftedPotential f p x ^ (7 / 8 : ℝ) * g.inner x v v := by
  let := manifoldLevelSetChartedSpace (model 3) (paperPotential f) r
    (paperPotential f).contMDiff hreg
  let := manifoldLevelSetIsManifold (model 3) (paperPotential f) r
    (paperPotential f).contMDiff hreg
  intro Ub γb hframe c C s hc0 hC hs y x hxy hu0 hlarge h10 v hv
  subst hxy
  have hflow := transport_flow_shift (g := g) hcrit hp h01 hc
  have hy : paperPotential f y.1 = r := y.2
  have hFx : paperPotential f
      (iota (transportSection (g := g) hcrit hp h01) hc (paperPotential f) r s y) = r + s := by
    change paperPotential f (flow (transportSection (g := g) hcrit hp h01) hc s y.1) = r + s
    rw [hflow y.1 s (by rw [hy]; exact har) (by rw [hy]; linarith), hy]
  have hdF : mfderiv (model 3) 𝓘(ℝ, ℝ) (paperPotential f)
      (iota (transportSection (g := g) hcrit hp h01) hc (paperPotential f) r s y) ≠ 0 := by
    intro h0
    have h := hcrit _ h0
    rw [h] at hFx
    linarith
  have hv' : mfderiv (model 3) 𝓘(ℝ, ℝ) (paperPotential f)
      (iota (transportSection (g := g) hcrit hp h01) hc (paperPotential f) r s y) v = 0 := by
    have h := hv
    change g.inner _ (gradFun g (paperPotential f) _) v = 0 at h
    rwa [inner_gradFun] at h
  obtain ⟨a, rfl⟩ := iota_surjective (transportSection (g := g) hcrit hp h01) hc har
    (paperPotential f).contMDiff hreg hflow (s := s) (by linarith) y hdF v hv'
  have hA : 0 ≤ γb.inner y a a := by
    rcases eq_or_ne a 0 with h | h
    · subst h
      simp
    · exact (γb.pos y a h).le
  have hη : 0 ≤ C * shiftedPotential f p
      (iota (transportSection (g := g) hcrit hp h01) hc (paperPotential f) r s y) ^ (7 / 8 : ℝ) :=
    mul_nonneg hC (Real.rpow_nonneg hu0.le _)
  refine le_trans (frame_real_bound' (fun k ↦ γb.inner y (Ub k y) a) _ hA (mul_pos hc0 hu0) hη
    hlarge (by simpa only [sq] using hframe y a a) (fun k ↦ ?_) ?_) (le_of_eq (by ring))
  · show |g.inner _ (liftField (transportSection (g := g) hcrit hp h01) hc har
        (paperPotential f).contMDiff hreg (transport_flow_shift hcrit hp h01 hc) h2 h23 (Ub k) _) _ -
      _| ≤ _
    rw [liftField_inner g (transportSection (g := g) hcrit hp h01) hc har
      (paperPotential f).contMDiff hreg hflow h2 h23 hs (Ub k) y a]
    have hkk : γb.inner y (Ub k y) (Ub k y) ≤ 1 :=
      frame_diag_le_one (fun j ↦ γb.inner y (Ub j y) (Ub k y)) k
        (by simpa only [sq] using hframe y (Ub k y) (Ub k y))
    have hsk : Real.sqrt (γb.inner y (Ub k y) (Ub k y)) ≤ 1 :=
      (Real.sqrt_le_sqrt hkk).trans_eq Real.sqrt_one
    calc _ ≤ C * shiftedPotential f p
          (iota (transportSection (g := g) hcrit hp h01) hc (paperPotential f) r s y) ^ (7 / 8 : ℝ) *
          (Real.sqrt (γb.inner y (Ub k y) (Ub k y)) * Real.sqrt (γb.inner y a a)) := h10 (Ub k y) a
      _ ≤ C * shiftedPotential f p
          (iota (transportSection (g := g) hcrit hp h01) hc (paperPotential f) r s y) ^ (7 / 8 : ℝ) *
          (1 * Real.sqrt (γb.inner y a a)) := by
        apply mul_le_mul_of_nonneg_left _ hη
        exact mul_le_mul_of_nonneg_right hsk (Real.sqrt_nonneg _)
      _ = _ := by ring
  · have h := h10 a a
    rw [Real.mul_self_sqrt hA] at h
    exact h

omit [SigmaCompactSpace M] in
/-- **The frame bound for the lifted fields** on the soliton, from the convergence (10) of the
transported level metrics. -/
theorem steady_lift_frame_bound {p : M}
    (hcrit : ∀ q : M, mfderiv (model 3) 𝓘(ℝ, ℝ) (paperPotential f : M → ℝ) q = 0 → q = p)
    {a₀ a₁ r : ℝ} (hp : paperPotential f p < a₀) (h01 : a₀ < a₁) (har : a₁ < r)
    (hc : ∀ x : M, ∃ γ : ℝ → M, γ 0 = x ∧
      IsMIntegralCurve γ (fun y : M ↦ transportSection (g := g) hcrit hp h01 y))
    (hreg : ∀ x : M, paperPotential f x = r →
      ¬ IsCriticalPointAt (model 3) (paperPotential f) x)
    {a₂ a₃ : ℝ} (h2 : a₁ < a₂) (h23 : a₂ < a₃) :
    letI := manifoldLevelSetChartedSpace (model 3) (paperPotential f) r
      (paperPotential f).contMDiff hreg
    letI := manifoldLevelSetIsManifold (model 3) (paperPotential f) r
      (paperPotential f).contMDiff hreg
    ∀ (Ub : Fin 3 → Cₛ^∞⟮𝓘(ℝ, MorseModel 2); MorseModel 2,
      (TangentSpace 𝓘(ℝ, MorseModel 2) : LevelSetSpace (paperPotential f) r → Type _)⟯)
      (γb : SmoothRiemannianMetric 𝓘(ℝ, MorseModel 2) (LevelSetSpace (paperPotential f) r)),
    (∀ y (a b : TangentSpace 𝓘(ℝ, MorseModel 2) y),
      ∑ k, γb.inner y (Ub k y) a * γb.inner y (Ub k y) b = γb.inner y a b) →
    ∀ {c C : ℝ}, 0 < c → 0 ≤ C →
    (∀ s, a₃ ≤ r + s → ∀ (y : LevelSetSpace (paperPotential f) r)
      (a b : TangentSpace 𝓘(ℝ, MorseModel 2) y),
      |(levelMetric g (transportSection (g := g) hcrit hp h01) hc (paperPotential f) r
          (paperPotential f).contMDiff hreg s).inner y a b -
        c * shiftedPotential f p
          (iota (transportSection (g := g) hcrit hp h01) hc (paperPotential f) r s y) *
          γb.inner y a b| ≤
        C * shiftedPotential f p
          (iota (transportSection (g := g) hcrit hp h01) hc (paperPotential f) r s y) ^
            (7 / 8 : ℝ) * (Real.sqrt (γb.inner y a a) * Real.sqrt (γb.inner y b b))) →
    ∀ x : M, max a₃ (paperPotential f p + (2 * C / c + 1) ^ (8 : ℝ)) < paperPotential f x →
    ∀ v : TangentSpace (model 3) x, g.inner x (potentialGradientSection g f x) v = 0 →
    |∑ k, (g.inner x (liftField (transportSection (g := g) hcrit hp h01) hc har
        (paperPotential f).contMDiff hreg (transport_flow_shift hcrit hp h01 hc) h2 h23 (Ub k) x)
        v) ^ 2 - c * shiftedPotential f p x * g.inner x v v| ≤
      17 * C * shiftedPotential f p x ^ (7 / 8 : ℝ) * g.inner x v v := by
  let := manifoldLevelSetChartedSpace (model 3) (paperPotential f) r
    (paperPotential f).contMDiff hreg
  let := manifoldLevelSetIsManifold (model 3) (paperPotential f) r
    (paperPotential f).contMDiff hreg
  intro Ub γb hframe c C hc0 hC h10 x hx v hv
  have hflow := transport_flow_shift (g := g) hcrit hp h01 hc
  have hx3 : a₃ < paperPotential f x := lt_of_le_of_lt (le_max_left _ _) hx
  have hxu : paperPotential f p + (2 * C / c + 1) ^ (8 : ℝ) < paperPotential f x :=
    lt_of_le_of_lt (le_max_right _ _) hx
  have hx1 : a₁ < paperPotential f x := by linarith
  have hs : a₃ ≤ r + (paperPotential f x - r) := by linarith
  have hxy : iota (transportSection (g := g) hcrit hp h01) hc (paperPotential f) r
      (paperPotential f x - r)
      ⟨proj (transportSection (g := g) hcrit hp h01) hc (paperPotential f) r x,
        proj_level _ hc har hflow hx1⟩ = x := by
    change flow _ hc (paperPotential f x - r) (flow _ hc (r - paperPotential f x) x) = x
    rw [← flow_add, show r - paperPotential f x + (paperPotential f x - r) = 0 by ring, flow_zero]
  have hu : shiftedPotential f p x = paperPotential f x + (1 - paperPotential f p) := rfl
  have hT : 1 ≤ (2 * C / c + 1) ^ (8 : ℝ) :=
    Real.one_le_rpow (by have : 0 ≤ 2 * C / c := by positivity
                         linarith) (by norm_num)
  have hu1 : 1 ≤ shiftedPotential f p x := by rw [hu]; linarith
  have hu8 : (2 * C / c + 1) ^ (8 : ℝ) ≤ shiftedPotential f p x := by rw [hu]; linarith
  have hlarge := frame_real hc0 hC hu1 hu8
  have h10y := h10 _ hs ⟨proj (transportSection (g := g) hcrit hp h01) hc (paperPotential f) r x,
    proj_level _ hc har hflow hx1⟩
  rw [hxy] at h10y
  exact steady_lift_frame_at hcrit hp h01 har hc hreg h2 h23 Ub γb hframe hc0 hC hs _ x hxy
    (by linarith) (le_of_le_of_eq hlarge (by ring)) h10y v hv

omit [SigmaCompactSpace M] in
/-- The tangential Lie derivative at a point of the level `r + s`, from its bound on the level. -/
theorem steady_lift_lie_at {p : M}
    (hcrit : ∀ q : M, mfderiv (model 3) 𝓘(ℝ, ℝ) (paperPotential f : M → ℝ) q = 0 → q = p)
    {a₀ a₁ r : ℝ} (hp : paperPotential f p < a₀) (h01 : a₀ < a₁) (har : a₁ < r)
    (hc : ∀ x : M, ∃ γ : ℝ → M, γ 0 = x ∧
      IsMIntegralCurve γ (fun y : M ↦ transportSection (g := g) hcrit hp h01 y))
    (hreg : ∀ x : M, paperPotential f x = r →
      ¬ IsCriticalPointAt (model 3) (paperPotential f) x)
    {a₂ a₃ : ℝ} (h2 : a₁ < a₂) (h23 : a₂ < a₃)
    (hproper : IsProperMap (paperPotential f : M → ℝ))
    [CompactSpace (LevelSetSpace (paperPotential f) r)] :
    letI := manifoldLevelSetChartedSpace (model 3) (paperPotential f) r
      (paperPotential f).contMDiff hreg
    letI := manifoldLevelSetIsManifold (model 3) (paperPotential f) r
      (paperPotential f).contMDiff hreg
    ∀ (Ub : Cₛ^∞⟮𝓘(ℝ, MorseModel 2); MorseModel 2,
      (TangentSpace 𝓘(ℝ, MorseModel 2) : LevelSetSpace (paperPotential f) r → Type _)⟯)
      {s K : ℝ}, a₃ ≤ r + s →
    ∀ (y : LevelSetSpace (paperPotential f) r) (x : M),
    iota (transportSection (g := g) hcrit hp h01) hc (paperPotential f) r s y = x →
    (∀ a b : TangentSpace 𝓘(ℝ, MorseModel 2) y,
      |lieDerivMetric (levelMetric g (transportSection (g := g) hcrit hp h01) hc (paperPotential f)
          r (paperPotential f).contMDiff hreg s) Ub y a b| ≤
        K * (Real.sqrt ((levelMetric g (transportSection (g := g) hcrit hp h01) hc
            (paperPotential f) r (paperPotential f).contMDiff hreg s).inner y a a) *
          Real.sqrt ((levelMetric g (transportSection (g := g) hcrit hp h01) hc
            (paperPotential f) r (paperPotential f).contMDiff hreg s).inner y b b))) →
    ∀ v w : TangentSpace (model 3) x,
    g.inner x (potentialGradientSection g f x) v = 0 →
    g.inner x (potentialGradientSection g f x) w = 0 →
    |lieDerivMetric g (liftField (transportSection (g := g) hcrit hp h01) hc har
        (paperPotential f).contMDiff hreg (transport_flow_shift hcrit hp h01 hc) h2 h23 Ub) x v w| ≤
      K * (Real.sqrt (g.inner x v v) * Real.sqrt (g.inner x w w)) := by
  let := manifoldLevelSetChartedSpace (model 3) (paperPotential f) r
    (paperPotential f).contMDiff hreg
  let := manifoldLevelSetIsManifold (model 3) (paperPotential f) r
    (paperPotential f).contMDiff hreg
  intro Ub s K hs y x hxy h12 v w hv hw
  subst hxy
  have hflow := transport_flow_shift (g := g) hcrit hp h01 hc
  have hy : paperPotential f y.1 = r := y.2
  have hFx : paperPotential f
      (iota (transportSection (g := g) hcrit hp h01) hc (paperPotential f) r s y) = r + s := by
    change paperPotential f (flow (transportSection (g := g) hcrit hp h01) hc s y.1) = r + s
    rw [hflow y.1 s (by rw [hy]; exact har) (by rw [hy]; linarith), hy]
  have hdF : mfderiv (model 3) 𝓘(ℝ, ℝ) (paperPotential f)
      (iota (transportSection (g := g) hcrit hp h01) hc (paperPotential f) r s y) ≠ 0 := by
    intro h0
    have h := hcrit _ h0
    rw [h] at hFx
    linarith
  have htan : ∀ u : TangentSpace (model 3)
      (iota (transportSection (g := g) hcrit hp h01) hc (paperPotential f) r s y),
      g.inner _ (potentialGradientSection g f _) u = 0 →
      mfderiv (model 3) 𝓘(ℝ, ℝ) (paperPotential f)
        (iota (transportSection (g := g) hcrit hp h01) hc (paperPotential f) r s y) u = 0 := by
    intro u hu
    change g.inner _ (gradFun g (paperPotential f) _) u = 0 at hu
    rwa [inner_gradFun] at hu
  obtain ⟨a, rfl⟩ := iota_surjective (transportSection (g := g) hcrit hp h01) hc har
    (paperPotential f).contMDiff hreg hflow (s := s) (by linarith) y hdF v (htan v hv)
  obtain ⟨b, rfl⟩ := iota_surjective (transportSection (g := g) hcrit hp h01) hc har
    (paperPotential f).contMDiff hreg hflow (s := s) (by linarith) y hdF w (htan w hw)
  rw [liftField_lie g (transportSection (g := g) hcrit hp h01) hc har
    (paperPotential f).contMDiff hreg hflow h2 h23 hs Ub
    (steady_lift_complete hcrit hp h01 har hc hreg h2 h23 hproper Ub) y a b]
  exact h12 a b

omit [SigmaCompactSpace M] in
/-- **The tangential Lie derivative (12) for the lifted fields** on the soliton, from its bound
for the transported level metrics. -/
theorem steady_lift_lie_bound {p : M}
    (hcrit : ∀ q : M, mfderiv (model 3) 𝓘(ℝ, ℝ) (paperPotential f : M → ℝ) q = 0 → q = p)
    {a₀ a₁ r : ℝ} (hp : paperPotential f p < a₀) (h01 : a₀ < a₁) (har : a₁ < r)
    (hc : ∀ x : M, ∃ γ : ℝ → M, γ 0 = x ∧
      IsMIntegralCurve γ (fun y : M ↦ transportSection (g := g) hcrit hp h01 y))
    (hreg : ∀ x : M, paperPotential f x = r →
      ¬ IsCriticalPointAt (model 3) (paperPotential f) x)
    {a₂ a₃ : ℝ} (h2 : a₁ < a₂) (h23 : a₂ < a₃)
    (hproper : IsProperMap (paperPotential f : M → ℝ))
    [CompactSpace (LevelSetSpace (paperPotential f) r)] :
    letI := manifoldLevelSetChartedSpace (model 3) (paperPotential f) r
      (paperPotential f).contMDiff hreg
    letI := manifoldLevelSetIsManifold (model 3) (paperPotential f) r
      (paperPotential f).contMDiff hreg
    ∀ (Ub : Cₛ^∞⟮𝓘(ℝ, MorseModel 2); MorseModel 2,
      (TangentSpace 𝓘(ℝ, MorseModel 2) : LevelSetSpace (paperPotential f) r → Type _)⟯) {C : ℝ},
    (∀ s, a₃ ≤ r + s → ∀ (y : LevelSetSpace (paperPotential f) r)
      (a b : TangentSpace 𝓘(ℝ, MorseModel 2) y),
      |lieDerivMetric (levelMetric g (transportSection (g := g) hcrit hp h01) hc (paperPotential f)
          r (paperPotential f).contMDiff hreg s) Ub y a b| ≤
        C * shiftedPotential f p
          (iota (transportSection (g := g) hcrit hp h01) hc (paperPotential f) r s y) ^
            (-(1 / 8 : ℝ)) *
        (Real.sqrt ((levelMetric g (transportSection (g := g) hcrit hp h01) hc
            (paperPotential f) r (paperPotential f).contMDiff hreg s).inner y a a) *
          Real.sqrt ((levelMetric g (transportSection (g := g) hcrit hp h01) hc
            (paperPotential f) r (paperPotential f).contMDiff hreg s).inner y b b))) →
    ∀ x : M, a₃ < paperPotential f x → ∀ v w : TangentSpace (model 3) x,
    g.inner x (potentialGradientSection g f x) v = 0 →
    g.inner x (potentialGradientSection g f x) w = 0 →
    |lieDerivMetric g (liftField (transportSection (g := g) hcrit hp h01) hc har
        (paperPotential f).contMDiff hreg (transport_flow_shift hcrit hp h01 hc) h2 h23 Ub) x v w| ≤
      C * shiftedPotential f p x ^ (-(1 / 8 : ℝ)) *
        (Real.sqrt (g.inner x v v) * Real.sqrt (g.inner x w w)) := by
  let := manifoldLevelSetChartedSpace (model 3) (paperPotential f) r
    (paperPotential f).contMDiff hreg
  let := manifoldLevelSetIsManifold (model 3) (paperPotential f) r
    (paperPotential f).contMDiff hreg
  intro Ub C h12 x hx v w hv hw
  have hflow := transport_flow_shift (g := g) hcrit hp h01 hc
  have hx1 : a₁ < paperPotential f x := by linarith
  have hs : a₃ ≤ r + (paperPotential f x - r) := by linarith
  have hxy : iota (transportSection (g := g) hcrit hp h01) hc (paperPotential f) r
      (paperPotential f x - r)
      ⟨proj (transportSection (g := g) hcrit hp h01) hc (paperPotential f) r x,
        proj_level _ hc har hflow hx1⟩ = x := by
    change flow _ hc (paperPotential f x - r) (flow _ hc (r - paperPotential f x) x) = x
    rw [← flow_add, show r - paperPotential f x + (paperPotential f x - r) = 0 by ring, flow_zero]
  have h12y := h12 _ hs ⟨proj (transportSection (g := g) hcrit hp h01) hc (paperPotential f) r x,
    proj_level _ hc har hflow hx1⟩
  rw [hxy] at h12y
  exact steady_lift_lie_at hcrit hp h01 har hc hreg h2 h23 hproper Ub hs _ x hxy h12y v w hv hw

omit [SigmaCompactSpace M] in
/-- **Four of the five clauses of `LevelRotationFields` from the level data.**  The lifts of a
frame `Ū_1, Ū_2, Ū_3` of a metric `γ̄` on a compact regular level `{F = r}` satisfy the
hypothesis `LevelRotationFields` of Part 62 once the transported level metrics `G_s` converge as
in (10), the Lie derivatives `L_{Ū_k} G_s` decay as in (12), and the lifted fields satisfy the
derivative bound of step 5. -/
theorem levelRotationFields_of_level_data {p : M}
    (hcrit : ∀ q : M, mfderiv (model 3) 𝓘(ℝ, ℝ) (paperPotential f : M → ℝ) q = 0 → q = p)
    {a₀ a₁ r : ℝ} (hp : paperPotential f p < a₀) (h01 : a₀ < a₁) (har : a₁ < r)
    (hc : ∀ x : M, ∃ γ : ℝ → M, γ 0 = x ∧
      IsMIntegralCurve γ (fun y : M ↦ transportSection (g := g) hcrit hp h01 y))
    (hreg : ∀ x : M, paperPotential f x = r →
      ¬ IsCriticalPointAt (model 3) (paperPotential f) x)
    {a₂ a₃ : ℝ} (h2 : a₁ < a₂) (h23 : a₂ < a₃)
    (hproper : IsProperMap (paperPotential f : M → ℝ))
    [CompactSpace (LevelSetSpace (paperPotential f) r)] :
    letI := manifoldLevelSetChartedSpace (model 3) (paperPotential f) r
      (paperPotential f).contMDiff hreg
    letI := manifoldLevelSetIsManifold (model 3) (paperPotential f) r
      (paperPotential f).contMDiff hreg
    ∀ (Ub : Fin 3 → Cₛ^∞⟮𝓘(ℝ, MorseModel 2); MorseModel 2,
      (TangentSpace 𝓘(ℝ, MorseModel 2) : LevelSetSpace (paperPotential f) r → Type _)⟯)
      (γb : SmoothRiemannianMetric 𝓘(ℝ, MorseModel 2) (LevelSetSpace (paperPotential f) r)),
    (∀ y (a b : TangentSpace 𝓘(ℝ, MorseModel 2) y),
      ∑ k, γb.inner y (Ub k y) a * γb.inner y (Ub k y) b = γb.inner y a b) →
    ∀ {c C : ℝ}, 0 < c → 0 ≤ C →
    (∀ s, a₃ ≤ r + s → ∀ (y : LevelSetSpace (paperPotential f) r)
      (a b : TangentSpace 𝓘(ℝ, MorseModel 2) y),
      |(levelMetric g (transportSection (g := g) hcrit hp h01) hc (paperPotential f) r
          (paperPotential f).contMDiff hreg s).inner y a b -
        c * shiftedPotential f p
          (iota (transportSection (g := g) hcrit hp h01) hc (paperPotential f) r s y) *
          γb.inner y a b| ≤
        C * shiftedPotential f p
          (iota (transportSection (g := g) hcrit hp h01) hc (paperPotential f) r s y) ^
            (7 / 8 : ℝ) * (Real.sqrt (γb.inner y a a) * Real.sqrt (γb.inner y b b))) →
    (∀ k s, a₃ ≤ r + s → ∀ (y : LevelSetSpace (paperPotential f) r)
      (a b : TangentSpace 𝓘(ℝ, MorseModel 2) y),
      |lieDerivMetric (levelMetric g (transportSection (g := g) hcrit hp h01) hc (paperPotential f)
          r (paperPotential f).contMDiff hreg s) (Ub k) y a b| ≤
        C * shiftedPotential f p
          (iota (transportSection (g := g) hcrit hp h01) hc (paperPotential f) r s y) ^
            (-(1 / 8 : ℝ)) *
        (Real.sqrt ((levelMetric g (transportSection (g := g) hcrit hp h01) hc
            (paperPotential f) r (paperPotential f).contMDiff hreg s).inner y a a) *
          Real.sqrt ((levelMetric g (transportSection (g := g) hcrit hp h01) hc
            (paperPotential f) r (paperPotential f).contMDiff hreg s).inner y b b))) →
    (∀ k x, a₃ < paperPotential f x → ∀ a b e,
      |metricNabla0S g (metricLieTensor g (liftField (transportSection (g := g) hcrit hp h01) hc
          har (paperPotential f).contMDiff hreg (transport_flow_shift hcrit hp h01 hc) h2 h23
          (Ub k))) x (vec3 a b e)| ≤
        C * shiftedPotential f p x ^ (-(9 / 16 : ℝ)) *
          (Real.sqrt (g.inner x a a) * Real.sqrt (g.inner x b b) * Real.sqrt (g.inner x e e))) →
    LevelRotationFields g f p := by
  let := manifoldLevelSetChartedSpace (model 3) (paperPotential f) r
    (paperPotential f).contMDiff hreg
  let := manifoldLevelSetIsManifold (model 3) (paperPotential f) r
    (paperPotential f).contMDiff hreg
  intro Ub γb hframe c C hc0 hC h10 h12 h5
  have hT : 1 ≤ (2 * C / c + 1) ^ (8 : ℝ) :=
    Real.one_le_rpow (by have : 0 ≤ 2 * C / c := by positivity
                         linarith) (by norm_num)
  have hpos : ∀ x : M, max a₃ (paperPotential f p + (2 * C / c + 1) ^ (8 : ℝ)) <
      paperPotential f x → 0 ≤ shiftedPotential f p x := by
    intro x hx
    have hxu : paperPotential f p + (2 * C / c + 1) ^ (8 : ℝ) < paperPotential f x :=
      lt_of_le_of_lt (le_max_right _ _) hx
    change 0 ≤ paperPotential f x + (1 - paperPotential f p)
    linarith
  refine ⟨fun k ↦ liftField (transportSection (g := g) hcrit hp h01) hc har
      (paperPotential f).contMDiff hreg (transport_flow_shift hcrit hp h01 hc) h2 h23 (Ub k),
    max a₃ (paperPotential f p + (2 * C / c + 1) ^ (8 : ℝ)), c, 17 * C, hc0, by positivity,
    fun i x _ ↦ steady_lift_tangent hcrit hp h01 har hc hreg h2 h23 (Ub i) x,
    fun i x hx ↦ steady_lift_bracket hcrit hp h01 har hc hreg h2 h23 (Ub i)
      (lt_of_le_of_lt (le_max_left _ _) hx),
    fun x hx v hv ↦ steady_lift_frame_bound hcrit hp h01 har hc hreg h2 h23 Ub γb hframe hc0 hC
      h10 x hx v hv, fun i x hx v w hv hw ↦ ?_, fun i x hx a b e ↦ ?_⟩
  · exact le_seventeen_mul hC (Real.rpow_nonneg (hpos x hx) _)
      (mul_nonneg (Real.sqrt_nonneg _) (Real.sqrt_nonneg _))
      (steady_lift_lie_bound hcrit hp h01 har hc hreg h2 h23 hproper (Ub i) (h12 i) x
        (lt_of_le_of_lt (le_max_left _ _) hx) v w hv hw)
  · exact le_seventeen_mul hC (Real.rpow_nonneg (hpos x hx) _)
      (mul_nonneg (mul_nonneg (Real.sqrt_nonneg _) (Real.sqrt_nonneg _)) (Real.sqrt_nonneg _))
      (h5 i x (lt_of_le_of_lt (le_max_left _ _) hx) a b e)

end BryantVerification.LevelLift
