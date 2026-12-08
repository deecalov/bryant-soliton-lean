import BryantSymmetry.WeakAxialConstancy
import BryantSymmetry.CGHAxisParallel

/-! Calculus of a straightening of a vector field on `ℝ³`.

A straightening of `a` is a pair of mutually inverse smooth maps `Ψ : O' → O`, `Ξ : O → O'`
between open sets with `DΨ(w) e₃ = a(Ψ w)`. Then `DΞ(y) a(y) = e₃`, the coordinate
differentials `dΞ_k` are invariant along `a` (their Lie derivative vanishes, by symmetry of second
derivatives), and Jacobi's formula gives `∂₃ det DΨ = (div a ∘ Ψ) det DΨ`. Finally the weak Lie
integrand of `L_a`, summed against the test covector `φ_m = (DΞ)_{km} χ`, collapses to
`(DΞ u)_k (∂₃χ + (div a) χ)`. -/
noncomputable section
set_option autoImplicit false
open Set Filter MeasureTheory Metric
open scoped Topology ContDiff Manifold
namespace BryantVerification.ParabolicLp
open BryantVerification.UpstreamAdapter BryantVerification.VectorTransport
set_option maxHeartbeats 1600000
set_option synthInstance.maxHeartbeats 200000

/-- The divergence of a vector field on `ℝ³` with respect to Lebesgue measure. -/
def divA (a : Model 3 → Model 3) (y : Model 3) : ℝ := ∑ j, fderiv ℝ a y (localModelBasis j) j

/-- A linear map on `ℝ³`, evaluated componentwise through the standard basis. -/
theorem clm_apply_expand (L : Model 3 →L[ℝ] Model 3) (v : Model 3) (i : Fin 3) :
    L v i = ∑ m, L (localModelBasis m) i * v m := by
  have hv : v = v 0 • localModelBasis 0 + v 1 • localModelBasis 1 + v 2 • localModelBasis 2 := by
    ext k
    fin_cases k <;> simp [localModelBasis]
  conv_lhs => rw [hv]
  simp only [map_add, map_smul, Pi.add_apply, Pi.smul_apply, smul_eq_mul, Fin.sum_univ_three]
  ring

/-- A real linear functional on `ℝ³` through the standard basis. -/
theorem clm_apply_expand_real (L : Model 3 →L[ℝ] ℝ) (v : Model 3) :
    L v = ∑ m, v m * L (localModelBasis m) := by
  have hv : v = v 0 • localModelBasis 0 + v 1 • localModelBasis 1 + v 2 • localModelBasis 2 := by
    ext k
    fin_cases k <;> simp [localModelBasis]
  conv_lhs => rw [hv]
  simp only [map_add, map_smul, smul_eq_mul, Fin.sum_univ_three]

/-- Jacobi's formula for a `3 × 3` family with `N' = B N`. -/
theorem hasDerivAt_det_three {f : Fin 3 → Fin 3 → ℝ → ℝ} {B : Fin 3 → Fin 3 → ℝ} {r₀ : ℝ}
    (hf : ∀ i j, HasDerivAt (f i j) (∑ m, B i m * f m j r₀) r₀) :
    HasDerivAt (fun r => Matrix.det (Matrix.of fun i j => f i j r))
      ((∑ i, B i i) * Matrix.det (Matrix.of fun i j => f i j r₀)) r₀ := by
  simp only [Matrix.det_fin_three, Matrix.of_apply]
  have h00 := hf 0 0
  have h01 := hf 0 1
  have h02 := hf 0 2
  have h10 := hf 1 0
  have h11 := hf 1 1
  have h12 := hf 1 2
  have h20 := hf 2 0
  have h21 := hf 2 1
  have h22 := hf 2 2
  have h := (((((h00.mul h11).mul h22).sub ((h00.mul h12).mul h21)).sub
    ((h01.mul h10).mul h22)).add ((h01.mul h12).mul h20)).add ((h02.mul h10).mul h21) |>.sub
    ((h02.mul h11).mul h20)
  convert h using 1 <;> first | rfl | (simp only [Fin.sum_univ_three, Pi.mul_apply]; ring)

/-- A straightening of the vector field `a`. -/
structure Straightening (a : Model 3 → Model 3) where
  O : Set (Model 3)
  O' : Set (Model 3)
  Ψ : Model 3 → Model 3
  Ξ : Model 3 → Model 3
  isOpen_O : IsOpen O
  isOpen_O' : IsOpen O'
  smooth_Ψ : ContDiffOn ℝ ∞ Ψ O'
  smooth_Ξ : ContDiffOn ℝ ∞ Ξ O
  smooth_a : ContDiffOn ℝ ∞ a O
  mapsTo_Ψ : MapsTo Ψ O' O
  mapsTo_Ξ : MapsTo Ξ O O'
  left_inv : ∀ w ∈ O', Ξ (Ψ w) = w
  right_inv : ∀ y ∈ O, Ψ (Ξ y) = y
  straight : ∀ w ∈ O', fderiv ℝ Ψ w (localModelBasis 2) = a (Ψ w)

namespace Straightening
variable {a : Model 3 → Model 3} (S : Straightening a)

theorem contDiffAt_Ψ {w : Model 3} (hw : w ∈ S.O') : ContDiffAt ℝ ∞ S.Ψ w :=
  S.smooth_Ψ.contDiffAt (S.isOpen_O'.mem_nhds hw)

theorem contDiffAt_Ξ {y : Model 3} (hy : y ∈ S.O) : ContDiffAt ℝ ∞ S.Ξ y :=
  S.smooth_Ξ.contDiffAt (S.isOpen_O.mem_nhds hy)

theorem contDiffAt_a {y : Model 3} (hy : y ∈ S.O) : ContDiffAt ℝ ∞ a y :=
  S.smooth_a.contDiffAt (S.isOpen_O.mem_nhds hy)

/-- `DΞ(y) ∘ DΨ(Ξ y) = id`. -/
theorem fderiv_Ξ_comp_Ψ {y : Model 3} (hy : y ∈ S.O) :
    (fderiv ℝ S.Ξ y).comp (fderiv ℝ S.Ψ (S.Ξ y)) = ContinuousLinearMap.id ℝ (Model 3) := by
  have hw : S.Ξ y ∈ S.O' := S.mapsTo_Ξ hy
  have hev : S.Ξ ∘ S.Ψ =ᶠ[𝓝 (S.Ξ y)] id := by
    filter_upwards [S.isOpen_O'.mem_nhds hw] with w hw'
    exact S.left_inv w hw'
  have hΞ' : DifferentiableAt ℝ S.Ξ (S.Ψ (S.Ξ y)) := by
    rw [S.right_inv y hy]
    exact (S.contDiffAt_Ξ hy).differentiableAt (by simp)
  have h1 : fderiv ℝ (S.Ξ ∘ S.Ψ) (S.Ξ y) = ContinuousLinearMap.id ℝ (Model 3) := by
    rw [hev.fderiv_eq, fderiv_id]
  rw [fderiv_comp (S.Ξ y) hΞ' ((S.contDiffAt_Ψ hw).differentiableAt (by simp)),
    S.right_inv y hy] at h1
  exact h1

/-- `DΞ(y) a(y) = e₃`. -/
theorem fderiv_Ξ_a {y : Model 3} (hy : y ∈ S.O) :
    fderiv ℝ S.Ξ y (a y) = localModelBasis 2 := by
  have h := S.straight (S.Ξ y) (S.mapsTo_Ξ hy)
  rw [S.right_inv y hy] at h
  rw [← h]
  have := congrArg (fun L : Model 3 →L[ℝ] Model 3 => L (localModelBasis 2)) (S.fderiv_Ξ_comp_Ψ hy)
  simpa using this

/-- The coordinate differentials of `Ξ` are invariant along `a`. -/
theorem oneForm {y : Model 3} (hy : y ∈ S.O) (m : Fin 3) :
    fderiv ℝ (fun y' => fderiv ℝ S.Ξ y' (localModelBasis m)) y (a y) =
      -fderiv ℝ S.Ξ y (fderiv ℝ a y (localModelBasis m)) := by
  have hΞ : ContDiffAt ℝ 2 S.Ξ y := (S.contDiffAt_Ξ hy).of_le (by decide)
  have hD : DifferentiableAt ℝ (fderiv ℝ S.Ξ) y :=
    (hΞ.fderiv_right (m := 1) (by norm_num)).differentiableAt one_ne_zero
  have ha : DifferentiableAt ℝ a y := (S.contDiffAt_a hy).differentiableAt (by simp)
  have hsym := hΞ.isSymmSndFDerivAt (by simp)
  have h1 : fderiv ℝ (fun y' => fderiv ℝ S.Ξ y' (localModelBasis m)) y (a y) =
      fderiv ℝ (fderiv ℝ S.Ξ) y (a y) (localModelBasis m) := by
    rw [fderiv_clm_apply hD (differentiableAt_const _)]
    simp
  have hev : (fun y' => fderiv ℝ S.Ξ y' (a y')) =ᶠ[𝓝 y] fun _ => localModelBasis 2 := by
    filter_upwards [S.isOpen_O.mem_nhds hy] with y' hy'
    exact S.fderiv_Ξ_a hy'
  have h2 : fderiv ℝ (fun y' => fderiv ℝ S.Ξ y' (a y')) y (localModelBasis m) = 0 := by
    rw [hev.fderiv_eq]
    simp
  rw [fderiv_clm_apply hD ha] at h2
  simp only [add_apply, ContinuousLinearMap.comp_apply, ContinuousLinearMap.flip_apply] at h2
  rw [h1, hsym (a y) (localModelBasis m), eq_neg_iff_add_eq_zero, add_comm]
  exact h2

/-- Componentwise invariance of the coordinate differentials, through the basis. -/
theorem oneForm_component {y : Model 3} (hy : y ∈ S.O) (k m : Fin 3) :
    ∑ j, a y j * fderiv ℝ (fun y' => fderiv ℝ S.Ξ y' (localModelBasis m) k) y (localModelBasis j)
      = -∑ l, fderiv ℝ S.Ξ y (localModelBasis l) k * fderiv ℝ a y (localModelBasis m) l := by
  have hΞ : ContDiffAt ℝ 2 S.Ξ y := (S.contDiffAt_Ξ hy).of_le (by decide)
  have hD : DifferentiableAt ℝ (fun y' => fderiv ℝ S.Ξ y' (localModelBasis m)) y :=
    ((hΞ.fderiv_right (m := 1) (by norm_num)).differentiableAt one_ne_zero).clm_apply
      (differentiableAt_const _)
  have hcomp : ∀ v, fderiv ℝ (fun y' => fderiv ℝ S.Ξ y' (localModelBasis m) k) y v =
      fderiv ℝ (fun y' => fderiv ℝ S.Ξ y' (localModelBasis m)) y v k := by
    intro v
    have h := ((ContinuousLinearMap.proj k : Model 3 →L[ℝ] ℝ).hasFDerivAt.comp y
      hD.hasFDerivAt).fderiv
    have he : (fun y' => fderiv ℝ S.Ξ y' (localModelBasis m) k) =
        (ContinuousLinearMap.proj k : Model 3 →L[ℝ] ℝ) ∘
          (fun y' => fderiv ℝ S.Ξ y' (localModelBasis m)) := rfl
    rw [he, h]
    rfl
  have h1 := congrArg (fun v : Model 3 => v k) (S.oneForm hy m)
  simp only [Pi.neg_apply] at h1
  rw [← clm_apply_expand_real (fderiv ℝ (fun y' => fderiv ℝ S.Ξ y' (localModelBasis m) k) y),
    hcomp, h1, clm_apply_expand (fderiv ℝ S.Ξ y)]

/-- Jacobi's formula along the straightened direction. -/
theorem hasDerivAt_det {w : Model 3} (hw : w ∈ S.O') :
    HasDerivAt (fun r : ℝ => (fderiv ℝ S.Ψ (w + r • localModelBasis 2)).det)
      (divA a (S.Ψ w) * (fderiv ℝ S.Ψ w).det) 0 := by
  have hmat : ∀ v, (fderiv ℝ S.Ψ v).det =
      Matrix.det (Matrix.of fun i j => fderiv ℝ S.Ψ v (localModelBasis j) i) := by
    intro v
    show LinearMap.det (fderiv ℝ S.Ψ v : Model 3 →ₗ[ℝ] Model 3) = _
    rw [← LinearMap.det_toMatrix']
    congr 1
  have hΨ := S.contDiffAt_Ψ hw
  have hΨ2 : ContDiffAt ℝ 2 S.Ψ w := hΨ.of_le (by decide)
  have hDΨ : DifferentiableAt ℝ (fderiv ℝ S.Ψ) w :=
    (hΨ2.fderiv_right (m := 1) (by norm_num)).differentiableAt one_ne_zero
  have hsym := hΨ2.isSymmSndFDerivAt (by simp)
  have hl : HasDerivAt (fun r : ℝ => w + r • localModelBasis 2) (localModelBasis 2) 0 := by
    simpa using ((hasDerivAt_id (0:ℝ)).smul_const (localModelBasis 2)).const_add w
  have hc : HasDerivAt (fun r : ℝ => fderiv ℝ S.Ψ (w + r • localModelBasis 2))
      (fderiv ℝ (fderiv ℝ S.Ψ) w (localModelBasis 2)) 0 := by
    have h0 : HasFDerivAt (fderiv ℝ S.Ψ) (fderiv ℝ (fderiv ℝ S.Ψ) w)
        (w + (0:ℝ) • localModelBasis 2) := by
      rw [zero_smul, add_zero]
      exact hDΨ.hasFDerivAt
    exact h0.comp_hasDerivAt (0:ℝ) hl
  have hev : (fun w' => fderiv ℝ S.Ψ w' (localModelBasis 2)) =ᶠ[𝓝 w] a ∘ S.Ψ := by
    filter_upwards [S.isOpen_O'.mem_nhds hw] with w' hw'
    exact S.straight w' hw'
  have hval : ∀ j, fderiv ℝ (fderiv ℝ S.Ψ) w (localModelBasis 2) (localModelBasis j) =
      fderiv ℝ a (S.Ψ w) (fderiv ℝ S.Ψ w (localModelBasis j)) := by
    intro j
    rw [hsym]
    have h1 : fderiv ℝ (fun w' => fderiv ℝ S.Ψ w' (localModelBasis 2)) w (localModelBasis j) =
        fderiv ℝ (fderiv ℝ S.Ψ) w (localModelBasis j) (localModelBasis 2) := by
      rw [fderiv_clm_apply hDΨ (differentiableAt_const _)]
      simp
    rw [← h1, hev.fderiv_eq, fderiv_comp w
      ((S.contDiffAt_a (S.mapsTo_Ψ hw)).differentiableAt (by simp))
      (hΨ.differentiableAt (by simp))]
    rfl
  have hentry : ∀ i j, HasDerivAt (fun r : ℝ => fderiv ℝ S.Ψ (w + r • localModelBasis 2)
      (localModelBasis j) i)
      (∑ m, fderiv ℝ a (S.Ψ w) (localModelBasis m) i *
        fderiv ℝ S.Ψ (w + (0:ℝ) • localModelBasis 2) (localModelBasis j) m) 0 := by
    intro i j
    have hcj := hasDerivAt_pi.1 (hc.clm_apply (hasDerivAt_const (0:ℝ) (localModelBasis j))) i
    refine hcj.congr_deriv ?_
    simp only [zero_smul, add_zero, map_zero, Pi.add_apply, Pi.zero_apply]
    rw [hval j, clm_apply_expand]
  have hd := hasDerivAt_det_three
    (f := fun i j r => fderiv ℝ S.Ψ (w + r • localModelBasis 2) (localModelBasis j) i)
    (B := fun i m => fderiv ℝ a (S.Ψ w) (localModelBasis m) i) (r₀ := 0) hentry
  simp only [hmat]
  convert hd using 1
  simp only [zero_smul, add_zero, divA]

end Straightening

/-- The algebraic collapse of the weak Lie integrand against `φ_m = M_m χ`. -/
theorem weakLie_sum_identity (u a : Model 3) (da : Model 3 →L[ℝ] Model 3) (M : Fin 3 → ℝ)
    (χ dχ₃ : ℝ) (dM : Fin 3 → Fin 3 → ℝ) (dχ : Fin 3 → ℝ)
    (hM : ∀ m, ∑ j, a j * dM m j = -∑ l, M l * da (localModelBasis m) l)
    (hχ : ∑ j, a j * dχ j = dχ₃) :
    ∑ m, weakLieIntegrand u a da (M m * χ) (fun j => dM m j * χ + M m * dχ j) m =
      (∑ m, M m * u m) * (dχ₃ + (∑ j, da (localModelBasis j) j) * χ) := by
  have hu : ∀ m, da u m = ∑ l, da (localModelBasis l) m * u l := fun m => clm_apply_expand da u m
  have hM0 := hM 0
  have hM1 := hM 1
  have hM2 := hM 2
  simp only [weakLieIntegrand, hu]
  simp only [Fin.sum_univ_three] at hM0 hM1 hM2 hχ ⊢
  linear_combination (u 0 * χ) * hM0 + (u 1 * χ) * hM1 + (u 2 * χ) * hM2 +
    (M 0 * u 0 + M 1 * u 1 + M 2 * u 2) * hχ

end BryantVerification.ParabolicLp
