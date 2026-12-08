import BryantSymmetry.TensorAlongCurve
import DifferentialGeometry.Geometry.Exponential.Intrinsic.Geodesic.Smoothness
import DifferentialGeometry.Geometry.Comparison.Convexity.Geodesic

/-!
# The interpolation inequality on metric balls

On a complete Riemannian manifold, a smooth covariant tensor `α` with
`|α| ≤ K₀` and `|∇²α| ≤ K₂` (operator bounds) on the closed metric ball of radius `L` around
`x` satisfies

  `|∇α(x)| ≤ 2 K₀ / L + K₂ L`  (`interpolation_on_ball`),

hence `|∇α(x)| ≤ 3 √(K₀ K₂) + 3 K₀ / L₀` when the bounds hold on the ball of radius `L₀`
(`interpolation_on_ball_opt`).  The proof follows the geodesic `t ↦ exp_x(t e)` (library
`intrinsicGeodesic`, which stays in the ball for `t ≤ L`) and applies the Landau inequality along
geodesics of Part 64.  This is the interpolation of step 5 of the proof of Proposition 3.2 of
[Brendle, arXiv 1202.1264](https://arxiv.org/abs/1202.1264) (with `|h| ≤ O(r^(-1/8))`,
`|D²h| ≤ O(r^(-1))` on balls of radius `~ √r` it gives `|Dh| ≤ O(r^(-9/16))`), and the tool for
the interpolation in the proof of Proposition 3.1.
-/

noncomputable section
open Bundle Manifold Set Filter
open scoped Manifold ContDiff Topology BigOperators ENNReal
set_option backward.isDefEq.respectTransparency false
set_option maxHeartbeats 1600000

namespace BryantVerification.Interpolation
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Operator
open DifferentialGeometry.Geometry.Connection DifferentialGeometry.Geometry.Curvature
open DifferentialGeometry.Tensor0SBundle DifferentialGeometry.Tensor.RSTensor
open DifferentialGeometry.Geometry.Riemannian DifferentialGeometry.Geometry.Riemannian.Exponential
open DifferentialGeometry.Geometry.Riemannian.CovariantDerivativeAlong
open DifferentialGeometry.PDE.DeTurck DifferentialGeometry.PDE.RicciFlow.Pullback
open DifferentialGeometry.PDE.RicciFlow
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace

variable {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E] [FiniteDimensional ℝ E]
  [NeZero (Module.finrank ℝ E)]
  {H : Type*} [TopologicalSpace H] {I : ModelWithCorners ℝ E H} [I.Boundaryless]
  {M : Type*} [TopologicalSpace M] [ChartedSpace H M] [IsManifold I ∞ M] [T2Space M]
  [SigmaCompactSpace M] [RiemannianBundle (fun x : M => TangentSpace I x)]
  [PseudoEMetricSpace M] [IsRiemannianManifold I M] [CompleteSpace M]
  [IsContinuousRiemannianBundle E (fun x : M => TangentSpace I x)]

/-- **Interpolation on a metric ball, unit direction.** -/
theorem interpolation_on_ball_unit (g : SmoothRiemannianMetric I M)
    (hEnorm : IsMetricNorm (I := I) (M := M) g) {s : ℕ}
    (α : Tensor0SField (I := I) (M := M) (n := ∞) s) (x : M) {L K₀ K₂ : ℝ} (hL : 0 < L)
    (hK₀ : ∀ y, riemannianEDist I x y ≤ ENNReal.ofReal L → ∀ v : Fin s → TangentSpace I y,
      |α y v| ≤ K₀ * ∏ a, Real.sqrt (g.inner y (v a) (v a)))
    (hK₂ : ∀ y, riemannianEDist I x y ≤ ENNReal.ofReal L →
      ∀ (u u' : TangentSpace I y) (v : Fin s → TangentSpace I y),
        |metricNabla0S g (metricNabla0S g α) y (Fin.cons u (Fin.cons u' v))| ≤
          K₂ * (Real.sqrt (g.inner y u u) * Real.sqrt (g.inner y u' u') *
            ∏ a, Real.sqrt (g.inner y (v a) (v a))))
    (e : TangentSpace I x) (he : g.inner x e e = 1) (v : Fin s → TangentSpace I x) :
    |metricNabla0S g α x (Fin.cons e v)| ≤
      (2 * K₀ / L + K₂ * L) * ∏ a, Real.sqrt (g.inner x (v a) (v a)) := by
  set γ := intrinsicGeodesic (I := I) g hEnorm x e with hγdef
  have hγ : ContMDiff 𝓘(ℝ, ℝ) I ∞ γ := intrinsicGeodesic_contMDiff g hEnorm x e
  have hγ0 : γ 0 = x := intrinsicGeodesic_zero g hEnorm x e
  have hv0 : velocity (I := I) γ 0 = e := intrinsicGeodesic_mfderiv_zero g hEnorm x e
  have hgeo : ∀ t ∈ Icc 0 L, covDerivAlong (I := I) g γ (velocity γ) t = 0 := by
    intro t _
    exact covDerivAlong_velocity_eq_zero_of_hasGeodesicEquationAt_C2 g γ t
      ((hγ.contMDiffAt).of_le (by decide))
      ((intrinsicGeodesic_isGeodesic g hEnorm x e).hasGeodesicEquationAt t)
  have hball : ∀ t ∈ Icc 0 L, riemannianEDist I x (γ t) ≤ ENNReal.ofReal L := by
    intro t ht
    have h := intrinsicGeodesic_riemannianEDist_le_radius g hEnorm x e ht.1
    rw [he, Real.sqrt_one, one_mul] at h
    exact h.trans (ENNReal.ofReal_le_ofReal ht.2)
  have h := landau_geodesic_bound g α γ hγ hL hgeo (K₀ := K₀) (K₂ := K₂)
    (fun t ht => hK₀ (γ t) (hball t ht)) (fun t ht => hK₂ (γ t) (hball t ht)) v
  rw [hv0] at h
  have hx : ∀ (z : M) (hz : z = x), |metricNabla0S g α z (Fin.cons e v)| ≤
      (2 * K₀ / L + K₂ * g.inner z e e * L) * ∏ a, Real.sqrt (g.inner z (v a) (v a)) →
      |metricNabla0S g α x (Fin.cons e v)| ≤
        (2 * K₀ / L + K₂ * L) * ∏ a, Real.sqrt (g.inner x (v a) (v a)) := by
    intro z hz hb
    subst hz
    rw [he, mul_one] at hb
    exact hb
  exact hx (γ 0) hγ0 h

/-- **Interpolation on a metric ball**: `|∇α(x)(e, v)| ≤ (2 K₀ / L + K₂ L) |e| Π |v_a|`. -/
theorem interpolation_on_ball (g : SmoothRiemannianMetric I M)
    (hEnorm : IsMetricNorm (I := I) (M := M) g) {s : ℕ}
    (α : Tensor0SField (I := I) (M := M) (n := ∞) s) (x : M) {L K₀ K₂ : ℝ} (hL : 0 < L)
    (hK₀ : ∀ y, riemannianEDist I x y ≤ ENNReal.ofReal L → ∀ v : Fin s → TangentSpace I y,
      |α y v| ≤ K₀ * ∏ a, Real.sqrt (g.inner y (v a) (v a)))
    (hK₂ : ∀ y, riemannianEDist I x y ≤ ENNReal.ofReal L →
      ∀ (u u' : TangentSpace I y) (v : Fin s → TangentSpace I y),
        |metricNabla0S g (metricNabla0S g α) y (Fin.cons u (Fin.cons u' v))| ≤
          K₂ * (Real.sqrt (g.inner y u u) * Real.sqrt (g.inner y u' u') *
            ∏ a, Real.sqrt (g.inner y (v a) (v a))))
    (e : TangentSpace I x) (v : Fin s → TangentSpace I x) :
    |metricNabla0S g α x (Fin.cons e v)| ≤
      (2 * K₀ / L + K₂ * L) * (Real.sqrt (g.inner x e e) * ∏ a, Real.sqrt (g.inner x (v a) (v a))) := by
  rcases eq_or_ne e 0 with h0 | h0
  · subst h0
    have hz : metricNabla0S g α x (Fin.cons (0 : TangentSpace I x) v) = 0 :=
      (metricNabla0S g α x).map_coord_zero 0 rfl
    rw [hz, abs_zero]
    simp
  · have hpos : 0 < g.inner x e e := g.pos x e h0
    set r := Real.sqrt (g.inner x e e) with hr
    have hr0 : 0 < r := Real.sqrt_pos.mpr hpos
    set e' : TangentSpace I x := r⁻¹ • e with he'
    have hunit : g.inner x e' e' = 1 := by
      simp only [he', map_smul, smul_apply, smul_eq_mul]
      rw [← mul_assoc, ← sq, inv_pow, hr, Real.sq_sqrt hpos.le, inv_mul_cancel₀ hpos.ne']
    have hb := interpolation_on_ball_unit g hEnorm α x hL hK₀ hK₂ e' hunit v
    have he_eq : e = r • e' := by
      rw [he', smul_smul, mul_inv_cancel₀ hr0.ne', one_smul]
    have hlin : metricNabla0S g α x (Fin.cons e v) = r * metricNabla0S g α x (Fin.cons e' v) := by
      have h := (metricNabla0S g α x).map_update_smul
        (Fin.cons e' v : Fin (s + 1) → TangentSpace I x) 0 r e'
      have h1 : Function.update (Fin.cons e' v : Fin (s + 1) → TangentSpace I x) 0 (r • e') =
          (Fin.cons e v : Fin (s + 1) → TangentSpace I x) := by
        funext i
        refine Fin.cases ?_ (fun j => ?_) i
        · simp [he_eq]
        · simp
      have h2 : Function.update (Fin.cons e' v : Fin (s + 1) → TangentSpace I x) 0 e' =
          (Fin.cons e' v : Fin (s + 1) → TangentSpace I x) := by
        funext i
        refine Fin.cases ?_ (fun j => ?_) i
        · simp
        · simp
      rw [h1, h2, smul_eq_mul] at h
      exact h
    rw [hlin, abs_mul, abs_of_pos hr0]
    calc r * |metricNabla0S g α x (Fin.cons e' v)| ≤
        r * ((2 * K₀ / L + K₂ * L) * ∏ a, Real.sqrt (g.inner x (v a) (v a))) :=
          mul_le_mul_of_nonneg_left hb hr0.le
      _ = _ := by ring

/-- **Optimized interpolation on a metric ball**: with the bounds on the ball of radius `L₀`,
`|∇α(x)(e, v)| ≤ (3 √(K₀ K₂) + 3 K₀ / L₀) |e| Π |v_a|`. -/
theorem interpolation_on_ball_opt (g : SmoothRiemannianMetric I M)
    (hEnorm : IsMetricNorm (I := I) (M := M) g) {s : ℕ}
    (α : Tensor0SField (I := I) (M := M) (n := ∞) s) (x : M) {L₀ K₀ K₂ : ℝ} (hL₀ : 0 < L₀)
    (hK₀0 : 0 ≤ K₀) (hK₂0 : 0 ≤ K₂)
    (hK₀ : ∀ y, riemannianEDist I x y ≤ ENNReal.ofReal L₀ → ∀ v : Fin s → TangentSpace I y,
      |α y v| ≤ K₀ * ∏ a, Real.sqrt (g.inner y (v a) (v a)))
    (hK₂ : ∀ y, riemannianEDist I x y ≤ ENNReal.ofReal L₀ →
      ∀ (u u' : TangentSpace I y) (v : Fin s → TangentSpace I y),
        |metricNabla0S g (metricNabla0S g α) y (Fin.cons u (Fin.cons u' v))| ≤
          K₂ * (Real.sqrt (g.inner y u u) * Real.sqrt (g.inner y u' u') *
            ∏ a, Real.sqrt (g.inner y (v a) (v a))))
    (e : TangentSpace I x) (v : Fin s → TangentSpace I x) :
    |metricNabla0S g α x (Fin.cons e v)| ≤
      (3 * Real.sqrt (K₀ * K₂) + 3 * K₀ / L₀) *
        (Real.sqrt (g.inner x e e) * ∏ a, Real.sqrt (g.inner x (v a) (v a))) := by
  have hN : 0 ≤ Real.sqrt (g.inner x e e) * ∏ a, Real.sqrt (g.inner x (v a) (v a)) :=
    mul_nonneg (Real.sqrt_nonneg _) (Finset.prod_nonneg fun _ _ => Real.sqrt_nonneg _)
  -- the choice of the radius
  by_cases hcase : K₂ * L₀ ^ 2 ≤ K₀
  · -- the whole ball
    have hb := interpolation_on_ball g hEnorm α x hL₀ hK₀ hK₂ e v
    refine hb.trans (mul_le_mul_of_nonneg_right ?_ hN)
    have h1 : K₂ * L₀ ≤ K₀ / L₀ := by
      rw [le_div_iff₀ hL₀]
      nlinarith
    have h2 : 0 ≤ 3 * Real.sqrt (K₀ * K₂) := by positivity
    have h3 : 2 * K₀ / L₀ + K₀ / L₀ = 3 * K₀ / L₀ := by ring
    linarith
  · -- the radius `√(K₀ / K₂)`
    push Not at hcase
    have hK₂pos : 0 < K₂ := by
      by_contra hn
      have : K₂ = 0 := le_antisymm (not_lt.mp hn) hK₂0
      rw [this, zero_mul] at hcase
      linarith
    rcases eq_or_lt_of_le hK₀0 with hK₀z | hK₀pos
    · -- `K₀ = 0`: the bound on a small ball gives `0`
      have hlim : ∀ L, 0 < L → L ≤ L₀ → |metricNabla0S g α x (Fin.cons e v)| ≤
          (K₂ * L) * (Real.sqrt (g.inner x e e) * ∏ a, Real.sqrt (g.inner x (v a) (v a))) := by
        intro L hL hLL
        have hmono : ∀ y, riemannianEDist I x y ≤ ENNReal.ofReal L →
            riemannianEDist I x y ≤ ENNReal.ofReal L₀ :=
          fun y hy => hy.trans (ENNReal.ofReal_le_ofReal hLL)
        have hb := interpolation_on_ball g hEnorm α x hL (fun y hy => hK₀ y (hmono y hy))
          (fun y hy => hK₂ y (hmono y hy)) e v
        rw [← hK₀z, mul_zero, zero_div, zero_add] at hb
        exact hb
      have hz : |metricNabla0S g α x (Fin.cons e v)| ≤ 0 := by
        by_contra hpos
        push Not at hpos
        set N := Real.sqrt (g.inner x e e) * ∏ a, Real.sqrt (g.inner x (v a) (v a))
        set L := min L₀ (|metricNabla0S g α x (Fin.cons e v)| / (2 * (K₂ * N + 1))) with hLdef
        have hL : 0 < L := lt_min hL₀ (by positivity)
        have hb := hlim L hL (min_le_left _ _)
        have hLle : L ≤ |metricNabla0S g α x (Fin.cons e v)| / (2 * (K₂ * N + 1)) :=
          min_le_right _ _
        have hKN : 0 ≤ K₂ * N := mul_nonneg hK₂0 hN
        have hstep : K₂ * L * N ≤ |metricNabla0S g α x (Fin.cons e v)| / 2 := by
          calc K₂ * L * N = (K₂ * N) * L := by ring
            _ ≤ (K₂ * N + 1) * (|metricNabla0S g α x (Fin.cons e v)| / (2 * (K₂ * N + 1))) :=
                mul_le_mul (by linarith) hLle hL.le (by linarith)
            _ = |metricNabla0S g α x (Fin.cons e v)| / 2 := by
                field_simp
        linarith
      calc |metricNabla0S g α x (Fin.cons e v)| ≤ 0 := hz
        _ ≤ _ := mul_nonneg (by rw [← hK₀z]; simp) hN
    · set L := Real.sqrt (K₀ / K₂) with hLdef
      have hL : 0 < L := Real.sqrt_pos.mpr (div_pos hK₀pos hK₂pos)
      have hLL : L ≤ L₀ := by
        rw [hLdef, Real.sqrt_le_left hL₀.le, div_le_iff₀ hK₂pos]
        nlinarith
      have hmono : ∀ y, riemannianEDist I x y ≤ ENNReal.ofReal L →
          riemannianEDist I x y ≤ ENNReal.ofReal L₀ :=
        fun y hy => hy.trans (ENNReal.ofReal_le_ofReal hLL)
      have hb := interpolation_on_ball g hEnorm α x hL (fun y hy => hK₀ y (hmono y hy))
        (fun y hy => hK₂ y (hmono y hy)) e v
      refine hb.trans (mul_le_mul_of_nonneg_right ?_ hN)
      have hLsq : L * L = K₀ / K₂ := Real.mul_self_sqrt (div_pos hK₀pos hK₂pos).le
      have hKLL : K₂ * (L * L) = K₀ := by
        rw [hLsq]
        field_simp
      have hK0L : K₀ / L = K₂ * L := by
        rw [div_eq_iff hL.ne']
        linear_combination (-1 : ℝ) * hKLL
      have hKL : K₂ * L = Real.sqrt (K₀ * K₂) := by
        rw [eq_comm, Real.sqrt_eq_iff_mul_self_eq (by positivity) (by positivity)]
        linear_combination (-K₂) * hKLL
      have h4 : 0 ≤ 3 * K₀ / L₀ := by positivity
      have h5 : 2 * K₀ / L + K₂ * L = 3 * Real.sqrt (K₀ * K₂) := by
        rw [mul_div_assoc, hK0L, hKL]
        ring
      linarith

end BryantVerification.Interpolation
