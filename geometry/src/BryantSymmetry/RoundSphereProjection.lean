import BryantSymmetry.RoundSphereGap
import DifferentialGeometry.Analysis.Integration.DivergenceTheorem.Green.Identities

/-!
# Projections on the coordinate functions of the round two-sphere

On the round unit sphere with its area `A₀ = |S²|`:

* `integral_coord`: `∫ x_w = 0` (the integral of the Laplacian vanishes and `Δx_w = -2 x_w`);
* `inner_gradFun_coord_coord`: `⟨∇x_v, ∇x_w⟩ = ⟪v, w⟫ - x_v x_w`;
* `integral_coord_mul_coord`: `∫ x_v x_w = ⟪v, w⟫ A₀ / 3` (Green's formula
  `∫ ⟨∇x_v, ∇x_w⟩ = -∫ x_v Δx_w = 2 ∫ x_v x_w`);
* `integral_coord_mul_eq_inner_firstMoment`: `∫ x_v f = ⟪v, b⟫` for the first moment
  `b = Σ_j (∫ x_j f) e_j`;
* **`round_sphere_gap_defect`**: for every smooth `f`, with its mean `t`,
  `6 ∫ (f - t)² ≤ ∫ |∇f|² + (18 / A₀) Σ_j (∫ x_j f)²`. The function
  `φ = f - t - (3 / A₀) x_b` is orthogonal to the constants and to the coordinate functions, so
  `6 ∫ φ² ≤ ∫ |∇φ|²` (Part 92); moreover `∫ |∇f|² ≥ ∫ |∇φ|²` (the cross term is
  `2 ∫ φ x_b = 0` by Green's formula) and `∫ φ² = ∫ (f - t)² - (3 / A₀) |b|²`.

This is the form of the spectral gap of the round sphere used for the nearly round levels in
Lemma 2.10 of [Brendle, arXiv 1202.1264](https://arxiv.org/abs/1202.1264): the projection on the
first eigenspace is not zero there but only small (Kazdan–Warner), and it enters with the
factor `18 / A₀`.
-/

noncomputable section
open Bundle Manifold Set Metric MeasureTheory
open scoped Manifold ContDiff InnerProductSpace RealInnerProductSpace
set_option maxHeartbeats 1600000

namespace BryantVerification.RoundSphere
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Operator
open DifferentialGeometry.Geometry.Connection
open DifferentialGeometry.Integral.Measure DifferentialGeometry.Integral.DivergenceTheorem

local notation "g₀" => roundMetric (E := E3) (n := 2)
local notation "μ₀" => riemannianVolumeMeasure (I := 𝓡 2) (M := S2) g₀
local notation "x[" w "]" => innerCoordFun (E := E3) (n := 2) w

private local instance : MeasurableSpace S2 := borel S2
private local instance : BorelSpace S2 := ⟨rfl⟩
private local instance : IsFiniteMeasure μ₀ :=
  riemannianVolumeMeasure_isFiniteMeasure_of_compactSpace (I := 𝓡 2) (M := S2) g₀

/-- The value of a coordinate function. -/
theorem coord_apply (w : E3) (y : S2) : x[w] y = ⟪w, (y : E3)⟫ := rfl

/-- The area of the round unit sphere. -/
def roundArea : ℝ := Measure.real μ₀ univ

instance nonemptyS2 : Nonempty S2 :=
  ⟨⟨e3 0, by rw [mem_sphere_zero_iff_norm]; exact e3.orthonormal.1 0⟩⟩

/-- The area of the round sphere is positive. -/
theorem roundArea_pos : 0 < roundArea := by
  have := riemannianVolumeMeasure_isOpenPosMeasure (I := 𝓡 2) (M := S2) g₀
  rw [roundArea, measureReal_def]
  exact ENNReal.toReal_pos (isOpen_univ.measure_ne_zero _ univ_nonempty) (measure_ne_top _ _)

/-- Continuous functions are integrable on the round sphere. -/
theorem integrable_of_continuous {F : S2 → ℝ} (hF : Continuous F) : Integrable F μ₀ := by
  have := riemannianVolumeMeasure_isFiniteMeasureOnCompacts (I := 𝓡 2) (M := S2) g₀
  exact hF.integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)

/-- The coordinate functions are continuous. -/
theorem continuous_coord (w : E3) : Continuous (fun y : S2 => ⟪w, (y : E3)⟫) :=
  continuous_const.inner continuous_subtype_val

/-- The integral of the Laplacian of a smooth function vanishes. -/
theorem integral_laplacian_eq_zero (f : C^∞⟮𝓡 2, S2; ℝ⟯) : ∫ y, ΔG g₀ f y ∂μ₀ = 0 :=
  integral_divergence_eq_zero_of_compact g₀ (gradG g₀ f)

/-- **The coordinate functions have mean zero**: `∫ x_w = 0`. -/
theorem integral_coord (w : E3) : ∫ y, ⟪w, (y : E3)⟫ ∂μ₀ = 0 := by
  have h := integral_laplacian_eq_zero x[w]
  simp only [laplacian_coord] at h
  rw [integral_neg, integral_const_mul] at h
  linarith

/-- `⟨∇x_v, ∇x_w⟩ = ⟪v, w⟫ - x_v x_w`. -/
theorem inner_gradFun_coord_coord (v w : E3) (y : S2) :
    (g₀).inner y (gradFun g₀ x[v] y) (gradFun g₀ x[w] y) =
      ⟪v, w⟫ - ⟪v, (y : E3)⟫ * ⟪w, (y : E3)⟫ := by
  rw [inner_gradFun_coord, dIncl_gradFun_coord, inner_sub_right, real_inner_smul_right]
  ring

/-- **Green's formula against a coordinate function**: `∫ ⟨∇φ, ∇x_w⟩ = 2 ∫ φ x_w`. -/
theorem integral_inner_grad_coord (φ : C^∞⟮𝓡 2, S2; ℝ⟯) (w : E3) :
    ∫ y, (g₀).inner y (gradFun g₀ φ y) (gradFun g₀ x[w] y) ∂μ₀ =
      2 * ∫ y, φ y * ⟪w, (y : E3)⟫ ∂μ₀ := by
  have h := green_first_integral_inner_grad_eq_neg_integral_smul_laplacian g₀ φ.contMDiff
    (x[w]).contMDiff (HasCompactSupport.of_compactSpace _)
  change ∫ y, (g₀).inner y (gradFun g₀ φ y) (gradFun g₀ x[w] y) ∂μ₀ =
    -∫ y, φ y * ΔG g₀ x[w] y ∂μ₀ at h
  rw [h]
  simp only [laplacian_coord]
  rw [← integral_neg, ← integral_const_mul]
  congr 1
  funext y
  ring

/-- **The second moments of the round sphere**: `∫ x_v x_w = ⟪v, w⟫ A₀ / 3`. -/
theorem integral_coord_mul_coord (v w : E3) :
    ∫ y, ⟪v, (y : E3)⟫ * ⟪w, (y : E3)⟫ ∂μ₀ = ⟪v, w⟫ * roundArea / 3 := by
  have h := integral_inner_grad_coord x[v] w
  simp only [inner_gradFun_coord_coord, coord_apply] at h
  have hi : Integrable (fun y : S2 => ⟪v, (y : E3)⟫ * ⟪w, (y : E3)⟫) μ₀ :=
    integrable_of_continuous ((continuous_coord v).mul (continuous_coord w))
  rw [integral_sub (integrable_const _) hi, integral_const, smul_eq_mul] at h
  rw [roundArea]
  linarith

/-- The first moment `b = Σ_j (∫ x_j f) e_j` of a function. -/
def firstMoment (f : S2 → ℝ) : E3 := ∑ j, (∫ y, ⟪e3 j, (y : E3)⟫ * f y ∂μ₀) • e3 j

/-- `∫ x_v f = ⟪v, b⟫`. -/
theorem integral_coord_mul_eq_inner_firstMoment (f : C^∞⟮𝓡 2, S2; ℝ⟯) (v : E3) :
    ∫ y, ⟪v, (y : E3)⟫ * f y ∂μ₀ = ⟪v, firstMoment f⟫ := by
  have hexp : ∀ y : S2, ⟪v, (y : E3)⟫ * f y =
      ∑ j, ⟪v, e3 j⟫ * (⟪e3 j, (y : E3)⟫ * f y) := by
    intro y
    rw [← e3.sum_inner_mul_inner v (y : E3), Finset.sum_mul]
    exact Finset.sum_congr rfl fun j _ => by ring
  simp_rw [hexp]
  rw [integral_finsetSum (f := fun j (y : S2) => ⟪v, e3 j⟫ * (⟪e3 j, (y : E3)⟫ * f y))
    Finset.univ (fun j _ => integrable_of_continuous
      (continuous_const.mul ((continuous_coord (e3 j)).mul f.contMDiff.continuous)))]
  simp_rw [integral_const_mul]
  unfold firstMoment
  rw [inner_sum]
  simp_rw [real_inner_smul_right]
  exact Finset.sum_congr rfl fun j _ => by ring

/-- `|b|² = Σ_j (∫ x_j f)²`. -/
theorem inner_firstMoment_self (f : S2 → ℝ) :
    ⟪firstMoment f, firstMoment f⟫ = ∑ j, (∫ y, ⟪e3 j, (y : E3)⟫ * f y ∂μ₀) ^ 2 := by
  unfold firstMoment
  rw [e3.orthonormal.inner_sum]
  exact Finset.sum_congr rfl fun j _ => by simp [sq]

/-- **The spectral gap of the round sphere with the defect of the first eigenspace**: for a
smooth `f` with mean `t`, `6 ∫ (f - t)² ≤ ∫ |∇f|² + (18 / A₀) Σ_j (∫ x_j f)²`. -/
theorem round_sphere_gap_defect (f : C^∞⟮𝓡 2, S2; ℝ⟯) :
    6 * ∫ y, (f y - (∫ z, f z ∂μ₀) / roundArea) ^ 2 ∂μ₀ ≤
      ∫ y, normGradSqFun g₀ f y ∂μ₀ +
        18 / roundArea * ∑ j, (∫ y, ⟪e3 j, (y : E3)⟫ * f y ∂μ₀) ^ 2 := by
  have hA0 : 0 < roundArea := roundArea_pos
  set A := roundArea with hA
  set t := (∫ z, f z ∂μ₀) / A with ht
  set b := firstMoment f with hb
  set s := 3 / A with hs
  have hcf : Continuous (fun y : S2 => f y) := f.contMDiff.continuous
  have hcb := continuous_coord b
  have hAt : t * A = ∫ z, f z ∂μ₀ := by rw [ht]; field_simp
  have hsA : s * A = 3 := by rw [hs]; field_simp
  let ℓ : C^∞⟮𝓡 2, S2; ℝ⟯ := ⟨fun y => t + s * ⟪b, (y : E3)⟫,
    contMDiff_const.add (contMDiff_const.mul (x[b]).contMDiff)⟩
  let φ : C^∞⟮𝓡 2, S2; ℝ⟯ := ⟨fun y => f y - ℓ y, f.contMDiff.sub ℓ.contMDiff⟩
  have hφ (y : S2) : φ y = f y - (t + s * ⟪b, (y : E3)⟫) := rfl
  -- `φ` is orthogonal to the constants
  have h0 : ∫ y, φ y ∂μ₀ = 0 := by
    have i1 : Integrable (fun y : S2 => f y) μ₀ := integrable_of_continuous hcf
    have i2 : Integrable (fun y : S2 => t + s * ⟪b, (y : E3)⟫) μ₀ :=
      integrable_of_continuous (continuous_const.add (continuous_const.mul hcb))
    have i3 : Integrable (fun y : S2 => s * ⟪b, (y : E3)⟫) μ₀ :=
      integrable_of_continuous (continuous_const.mul hcb)
    simp only [hφ]
    rw [integral_sub i1 i2, integral_add (integrable_const t) i3, integral_const, smul_eq_mul,
      integral_const_mul, integral_coord, ← hAt]
    rw [hA, roundArea]
    ring
  -- `φ` is orthogonal to the coordinate functions
  have hmom (v : E3) : ∫ y, ⟪v, (y : E3)⟫ * φ y ∂μ₀ =
      ⟪v, b⟫ - (t * 0 + s * (⟪v, b⟫ * A / 3)) := by
    have hpt : ∀ y : S2, ⟪v, (y : E3)⟫ * φ y =
        ⟪v, (y : E3)⟫ * f y - (t * ⟪v, (y : E3)⟫ + s * (⟪v, (y : E3)⟫ * ⟪b, (y : E3)⟫)) := by
      intro y
      rw [hφ]
      ring
    simp only [hpt]
    have hcv := continuous_coord v
    have i1 : Integrable (fun y : S2 => ⟪v, (y : E3)⟫ * f y) μ₀ :=
      integrable_of_continuous (hcv.mul hcf)
    have i2 : Integrable (fun y : S2 =>
        t * ⟪v, (y : E3)⟫ + s * (⟪v, (y : E3)⟫ * ⟪b, (y : E3)⟫)) μ₀ :=
      integrable_of_continuous ((continuous_const.mul hcv).add
        (continuous_const.mul (hcv.mul hcb)))
    have i3 : Integrable (fun y : S2 => t * ⟪v, (y : E3)⟫) μ₀ :=
      integrable_of_continuous (continuous_const.mul hcv)
    have i4 : Integrable (fun y : S2 => s * (⟪v, (y : E3)⟫ * ⟪b, (y : E3)⟫)) μ₀ :=
      integrable_of_continuous (continuous_const.mul (hcv.mul hcb))
    rw [integral_sub i1 i2, integral_add i3 i4, integral_const_mul, integral_const_mul,
      integral_coord, integral_coord_mul_coord, integral_coord_mul_eq_inner_firstMoment f v,
      ← hA]
  have h1 : ∀ v : E3, ∫ y, ⟪v, (y : E3)⟫ * φ y ∂μ₀ = 0 := by
    intro v
    rw [hmom v]
    have : s * (⟪v, b⟫ * A / 3) = ⟪v, b⟫ := by
      have e : s * (⟪v, b⟫ * A / 3) = (s * A) * ⟪v, b⟫ / 3 := by ring
      rw [e, hsA]
      ring
    rw [this]
    ring
  have hgap := round_sphere_gap φ h0 h1
  -- the gradients
  have hmd : ∀ (F : C^∞⟮𝓡 2, S2; ℝ⟯) (y : S2), MDifferentiableAt (𝓡 2) 𝓘(ℝ, ℝ) F y :=
    fun F y => (F.contMDiff y).mdifferentiableAt (by simp)
  have hgradℓ : ∀ y, gradFun g₀ ℓ y = s • gradFun g₀ x[b] y := by
    intro y
    have e : (ℓ : S2 → ℝ) = fun z => (fun _ : S2 => t) z + (s • (x[b] : S2 → ℝ)) z := by
      funext z
      rfl
    rw [e, Connection.gradFun_add g₀ mdifferentiableAt_const ((hmd x[b] y).const_smul s),
      gradFun_eq_zero_of_mfderiv_eq_zero g₀ _ (mfderiv_const ..), zero_add,
      Connection.gradFun_const_smul g₀ s (hmd x[b] y)]
  have hgf : ∀ y, gradFun g₀ f y = gradFun g₀ φ y + s • gradFun g₀ x[b] y := by
    intro y
    have h := Connection.gradFun_sub g₀ (hmd f y) (hmd ℓ y)
    change gradFun g₀ φ y = _ at h
    rw [h, hgradℓ y]
    abel
  have hpt : ∀ y, normGradSqFun g₀ f y = normGradSqFun g₀ φ y +
      2 * s * (g₀).inner y (gradFun g₀ φ y) (gradFun g₀ x[b] y) +
        s ^ 2 * normGradSqFun g₀ x[b] y := by
    intro y
    simp only [normGradSqFun_def]
    rw [hgf y]
    simp only [map_add, map_smul, add_apply, smul_apply, smul_eq_mul]
    rw [(g₀).symm y (gradFun g₀ x[b] y) (gradFun g₀ φ y)]
    ring
  have hcross : Continuous (fun y => (g₀).inner y (gradFun g₀ φ y) (gradFun g₀ x[b] y)) :=
    (gradPair b φ).contMDiff.continuous.congr
      (fun y => (g₀).symm y (gradFun g₀ x[b] y) (gradFun g₀ φ y))
  have hEφ := normGradSqFun_continuous g₀ φ.contMDiff
  have hEb := normGradSqFun_continuous g₀ (x[b]).contMDiff
  have hcross0 : ∫ y, (g₀).inner y (gradFun g₀ φ y) (gradFun g₀ x[b] y) ∂μ₀ = 0 := by
    rw [integral_inner_grad_coord φ b]
    have e : (fun y : S2 => φ y * ⟪b, (y : E3)⟫) = fun y : S2 => ⟪b, (y : E3)⟫ * φ y := by
      funext y
      ring
    rw [e, h1 b, mul_zero]
  have hE : ∫ y, normGradSqFun g₀ φ y ∂μ₀ ≤ ∫ y, normGradSqFun g₀ f y ∂μ₀ := by
    have j1 : Integrable (fun y => normGradSqFun g₀ φ y +
        2 * s * (g₀).inner y (gradFun g₀ φ y) (gradFun g₀ x[b] y)) μ₀ :=
      integrable_of_continuous (hEφ.add (continuous_const.mul hcross))
    have j2 : Integrable (fun y => s ^ 2 * normGradSqFun g₀ x[b] y) μ₀ :=
      integrable_of_continuous (continuous_const.mul hEb)
    have j3 : Integrable (fun y => normGradSqFun g₀ φ y) μ₀ := integrable_of_continuous hEφ
    have j4 : Integrable (fun y =>
        2 * s * (g₀).inner y (gradFun g₀ φ y) (gradFun g₀ x[b] y)) μ₀ :=
      integrable_of_continuous (continuous_const.mul hcross)
    simp only [hpt]
    rw [integral_add j1 j2, integral_add j3 j4, integral_const_mul, integral_const_mul, hcross0,
      mul_zero, add_zero]
    have hnn : 0 ≤ ∫ y, normGradSqFun g₀ x[b] y ∂μ₀ :=
      integral_nonneg (fun y => normGradSqFun_nonneg g₀ _ y)
    nlinarith [sq_nonneg s]
  -- the squares
  have hsq : ∀ y, φ y ^ 2 = (f y - t) ^ 2 - 2 * s * (⟪b, (y : E3)⟫ * f y) +
      2 * s * t * ⟪b, (y : E3)⟫ + s ^ 2 * (⟪b, (y : E3)⟫ * ⟪b, (y : E3)⟫) := by
    intro y
    rw [hφ]
    ring
  have hL : ∫ y, φ y ^ 2 ∂μ₀ = ∫ y, (f y - t) ^ 2 ∂μ₀ - 3 / A * ⟪b, b⟫ := by
    have k1 : Integrable (fun y : S2 => (f y - t) ^ 2 - 2 * s * (⟪b, (y : E3)⟫ * f y) +
        2 * s * t * ⟪b, (y : E3)⟫) μ₀ :=
      integrable_of_continuous ((((hcf.sub continuous_const).pow 2).sub
        (continuous_const.mul (hcb.mul hcf))).add (continuous_const.mul hcb))
    have k2 : Integrable (fun y : S2 => s ^ 2 * (⟪b, (y : E3)⟫ * ⟪b, (y : E3)⟫)) μ₀ :=
      integrable_of_continuous (continuous_const.mul (hcb.mul hcb))
    have k3 : Integrable (fun y : S2 => (f y - t) ^ 2 - 2 * s * (⟪b, (y : E3)⟫ * f y)) μ₀ :=
      integrable_of_continuous (((hcf.sub continuous_const).pow 2).sub
        (continuous_const.mul (hcb.mul hcf)))
    have k4 : Integrable (fun y : S2 => 2 * s * t * ⟪b, (y : E3)⟫) μ₀ :=
      integrable_of_continuous (continuous_const.mul hcb)
    have k5 : Integrable (fun y : S2 => (f y - t) ^ 2) μ₀ :=
      integrable_of_continuous ((hcf.sub continuous_const).pow 2)
    have k6 : Integrable (fun y : S2 => 2 * s * (⟪b, (y : E3)⟫ * f y)) μ₀ :=
      integrable_of_continuous (continuous_const.mul (hcb.mul hcf))
    simp only [hsq]
    rw [integral_add k1 k2, integral_add k3 k4, integral_sub k5 k6, integral_const_mul,
      integral_const_mul, integral_const_mul, integral_coord_mul_eq_inner_firstMoment f b,
      integral_coord, integral_coord_mul_coord, ← hA]
    have e : s ^ 2 * (⟪b, b⟫ * A / 3) = s * (s * A) * ⟪b, b⟫ / 3 := by ring
    rw [e, hsA, hs]
    ring
  rw [← inner_firstMoment_self f]
  change 6 * ∫ y, (f y - t) ^ 2 ∂μ₀ ≤ ∫ y, normGradSqFun g₀ f y ∂μ₀ + 18 / A * ⟪b, b⟫
  have h6 : 6 * ∫ y, (f y - t) ^ 2 ∂μ₀ = 6 * ∫ y, φ y ^ 2 ∂μ₀ + 18 / A * ⟪b, b⟫ := by
    rw [hL]
    ring
  rw [h6]
  linarith

/-- The coordinate functions are bounded by one. -/
theorem abs_coord_le_one (w : E3) (hw : ‖w‖ = 1) (y : S2) : |⟪w, (y : E3)⟫| ≤ 1 := by
  have h := abs_real_inner_le_norm w (y : E3)
  rw [hw, mem_sphere_zero_iff_norm.mp y.2, one_mul] at h
  exact h

/-- `∫ x_j² = A₀ / 3`. -/
theorem integral_coord_sq (j : Fin (2 + 1)) :
    ∫ y, ⟪e3 j, (y : E3)⟫ ^ 2 ∂μ₀ = roundArea / 3 := by
  simp only [sq]
  rw [integral_coord_mul_coord, real_inner_self_eq_norm_sq, e3.orthonormal.1 j]
  ring

end BryantVerification.RoundSphere
