import BryantVerification.RadialTensorIsotropy
import Mathlib.LinearAlgebra.CrossProduct
import Mathlib.Analysis.Calculus.FDeriv.Symmetric

/-!
# Infinitesimal rotations of a metric on `ℝ³`

Pure calculus on `ℝ³`, for a field `G` of bilinear forms (a metric written in coordinates,
evaluated by `tensorEvaluation`) and a function `V`.  The linear vector field `x ↦ b × x` is an
*infinitesimal symmetry* of `(G, V)` when the Lie derivatives vanish:
`D_{b×x}(G(v, w)) + G_x(b × v, w) + G_x(v, b × w) = 0` and `D_{b×x} V = 0`.

* The infinitesimal symmetries form a linear subspace.
* They are closed under the cross product (the Lie bracket of rotation fields): differentiate
  the identity for `c` in the direction `b × x`, use the identity for `b` on the first-order
  terms, exchange `b` and `c`, and use the symmetry of second derivatives (Mathlib
  `ContDiffAt.isSymmSndFDerivAt`) and `b × (c × u) - c × (b × u) = (b × c) × u`.
* Hence two linearly independent infinitesimal symmetries generate all of them: `b`, `c` and
  `b × c` form a basis.
* A skew linear map of `ℝ³` is `u ↦ vee B × u`.
-/

noncomputable section
open Matrix
namespace BryantVerification.Rotations
open BryantVerification

/-- The coordinate form `y ↦ G_y(v, w)`. -/
def formField (G : (Fin 3 → ℝ) → Matrix (Fin 3) (Fin 3) ℝ) (v w : Fin 3 → ℝ) :
    (Fin 3 → ℝ) → ℝ :=
  fun y => tensorEvaluation (G y) v w

/-- The linear vector field `x ↦ b × x` is an infinitesimal symmetry of `G` and `V`. -/
def IsInfinitesimalSymmetry (G : (Fin 3 → ℝ) → Matrix (Fin 3) (Fin 3) ℝ)
    (V : (Fin 3 → ℝ) → ℝ) (b : Fin 3 → ℝ) : Prop :=
  (∀ x v w, fderiv ℝ (formField G v w) x (b ⨯₃ x) + formField G (b ⨯₃ v) w x +
      formField G v (b ⨯₃ w) x = 0) ∧
  (∀ x, fderiv ℝ V x (b ⨯₃ x) = 0)

section Algebra
variable {G : (Fin 3 → ℝ) → Matrix (Fin 3) (Fin 3) ℝ} {V : (Fin 3 → ℝ) → ℝ}

theorem formField_add_left (v v' w x : Fin 3 → ℝ) :
    formField G (v + v') w x = formField G v w x + formField G v' w x := by
  simp only [formField, tensorEvaluation, Pi.add_apply]
  rw [← Finset.sum_add_distrib]
  refine Finset.sum_congr rfl fun i _ => ?_
  rw [← Finset.sum_add_distrib]
  exact Finset.sum_congr rfl fun j _ => by ring

theorem formField_add_right (v w w' x : Fin 3 → ℝ) :
    formField G v (w + w') x = formField G v w x + formField G v w' x := by
  simp only [formField, tensorEvaluation, Pi.add_apply]
  rw [← Finset.sum_add_distrib]
  refine Finset.sum_congr rfl fun i _ => ?_
  rw [← Finset.sum_add_distrib]
  exact Finset.sum_congr rfl fun j _ => by ring

theorem formField_smul_left (s : ℝ) (v w x : Fin 3 → ℝ) :
    formField G (s • v) w x = s * formField G v w x := by
  simp only [formField, tensorEvaluation, Pi.smul_apply, smul_eq_mul, Finset.mul_sum]
  exact Finset.sum_congr rfl fun i _ => Finset.sum_congr rfl fun j _ => by ring

theorem formField_smul_right (s : ℝ) (v w x : Fin 3 → ℝ) :
    formField G v (s • w) x = s * formField G v w x := by
  simp only [formField, tensorEvaluation, Pi.smul_apply, smul_eq_mul, Finset.mul_sum]
  exact Finset.sum_congr rfl fun i _ => Finset.sum_congr rfl fun j _ => by ring

theorem formField_sub_left (v v' w x : Fin 3 → ℝ) :
    formField G (v - v') w x = formField G v w x - formField G v' w x := by
  simp only [formField, tensorEvaluation, Pi.sub_apply]
  rw [← Finset.sum_sub_distrib]
  refine Finset.sum_congr rfl fun i _ => ?_
  rw [← Finset.sum_sub_distrib]
  exact Finset.sum_congr rfl fun j _ => by ring

theorem formField_sub_right (v w w' x : Fin 3 → ℝ) :
    formField G v (w - w') x = formField G v w x - formField G v w' x := by
  simp only [formField, tensorEvaluation, Pi.sub_apply]
  rw [← Finset.sum_sub_distrib]
  refine Finset.sum_congr rfl fun i _ => ?_
  rw [← Finset.sum_sub_distrib]
  exact Finset.sum_congr rfl fun j _ => by ring

theorem formField_contDiff {n : WithTop ℕ∞} (hG : ∀ i j, ContDiff ℝ n (fun y => G y i j))
    (v w : Fin 3 → ℝ) : ContDiff ℝ n (formField G v w) := by
  unfold formField tensorEvaluation
  exact ContDiff.sum fun i _ => ContDiff.sum fun j _ =>
    ((hG i j).mul contDiff_const).mul contDiff_const

/-- The infinitesimal symmetries form a subspace: sums. -/
theorem IsInfinitesimalSymmetry.add {b c : Fin 3 → ℝ} (hb : IsInfinitesimalSymmetry G V b)
    (hc : IsInfinitesimalSymmetry G V c) : IsInfinitesimalSymmetry G V (b + c) := by
  refine ⟨fun x v w => ?_, fun x => ?_⟩
  · have e1 := hb.1 x v w
    have e2 := hc.1 x v w
    simp only [map_add, LinearMap.add_apply, formField_add_left, formField_add_right]
    linarith
  · have e1 := hb.2 x
    have e2 := hc.2 x
    simp only [map_add, LinearMap.add_apply]
    linarith

/-- The infinitesimal symmetries form a subspace: multiples. -/
theorem IsInfinitesimalSymmetry.smul {b : Fin 3 → ℝ} (hb : IsInfinitesimalSymmetry G V b)
    (s : ℝ) : IsInfinitesimalSymmetry G V (s • b) := by
  refine ⟨fun x v w => ?_, fun x => ?_⟩
  · have e1 := hb.1 x v w
    simp only [map_smul, LinearMap.smul_apply, formField_smul_left, formField_smul_right,
      smul_eq_mul]
    linear_combination s * e1
  · simp only [map_smul, LinearMap.smul_apply, hb.2 x, smul_zero]

end Algebra

section Bracket
variable {G : (Fin 3 → ℝ) → Matrix (Fin 3) (Fin 3) ℝ} {V : (Fin 3 → ℝ) → ℝ}

/-- The derivative of the identity for `c` in the direction `b × x`. -/
theorem formField_second_identity (hG : ∀ i j, ContDiff ℝ 2 (fun y => G y i j))
    {b c : Fin 3 → ℝ} (hb : IsInfinitesimalSymmetry G V b) (hc : IsInfinitesimalSymmetry G V c)
    (x v w : Fin 3 → ℝ) :
    fderiv ℝ (fderiv ℝ (formField G v w)) x (b ⨯₃ x) (c ⨯₃ x) +
        fderiv ℝ (formField G v w) x (c ⨯₃ (b ⨯₃ x)) =
      formField G (b ⨯₃ (c ⨯₃ v)) w x + formField G (c ⨯₃ v) (b ⨯₃ w) x +
        formField G (b ⨯₃ v) (c ⨯₃ w) x + formField G v (b ⨯₃ (c ⨯₃ w)) x := by
  have h2 : ContDiff ℝ 2 (formField G v w) := formField_contDiff hG v w
  have hd2 : HasFDerivAt (fderiv ℝ (formField G v w))
      (fderiv ℝ (fderiv ℝ (formField G v w)) x) x :=
    ((h2.fderiv_right (m := 1) (by norm_num)).differentiable (by norm_num) x).hasFDerivAt
  have hlin : HasFDerivAt (fun y : Fin 3 → ℝ => c ⨯₃ y)
      (LinearMap.toContinuousLinearMap (crossProduct c)) x :=
    (LinearMap.toContinuousLinearMap (crossProduct c)).hasFDerivAt
  have hA := hd2.clm_apply hlin
  have hB : HasFDerivAt (formField G (c ⨯₃ v) w) (fderiv ℝ (formField G (c ⨯₃ v) w) x) x :=
    ((formField_contDiff hG _ _).differentiable (by norm_num) x).hasFDerivAt
  have hC : HasFDerivAt (formField G v (c ⨯₃ w)) (fderiv ℝ (formField G v (c ⨯₃ w)) x) x :=
    ((formField_contDiff hG _ _).differentiable (by norm_num) x).hasFDerivAt
  have hsum := (hA.add hB).add hC
  have hz : (fun y => fderiv ℝ (formField G v w) y (c ⨯₃ y) + formField G (c ⨯₃ v) w y +
      formField G v (c ⨯₃ w) y) = fun _ => 0 := funext fun y => hc.1 y v w
  have hsum' : HasFDerivAt (fun _ : Fin 3 → ℝ => (0 : ℝ))
      ((fderiv ℝ (formField G v w) x).comp (LinearMap.toContinuousLinearMap (crossProduct c)) +
        (fderiv ℝ (fderiv ℝ (formField G v w)) x).flip (c ⨯₃ x) +
          fderiv ℝ (formField G (c ⨯₃ v) w) x + fderiv ℝ (formField G v (c ⨯₃ w)) x) x := by
    rw [← hz]
    exact hsum
  have hu := hsum'.unique (hasFDerivAt_const 0 x)
  have happ := congrArg (fun L : (Fin 3 → ℝ) →L[ℝ] ℝ => L (b ⨯₃ x)) hu
  simp only [_root_.add_apply, ContinuousLinearMap.comp_apply,
    ContinuousLinearMap.flip_apply, _root_.zero_apply,
    LinearMap.coe_toContinuousLinearMap'] at happ
  have e1 := hb.1 x (c ⨯₃ v) w
  have e2 := hb.1 x v (c ⨯₃ w)
  linarith

/-- The scalar analogue. -/
theorem scalar_second_identity (hV : ContDiff ℝ 2 V) {c : Fin 3 → ℝ}
    (hc : ∀ y, fderiv ℝ V y (c ⨯₃ y) = 0) (b x : Fin 3 → ℝ) :
    fderiv ℝ (fderiv ℝ V) x (b ⨯₃ x) (c ⨯₃ x) + fderiv ℝ V x (c ⨯₃ (b ⨯₃ x)) = 0 := by
  have hd2 : HasFDerivAt (fderiv ℝ V) (fderiv ℝ (fderiv ℝ V) x) x :=
    ((hV.fderiv_right (m := 1) (by norm_num)).differentiable (by norm_num) x).hasFDerivAt
  have hlin : HasFDerivAt (fun y : Fin 3 → ℝ => c ⨯₃ y)
      (LinearMap.toContinuousLinearMap (crossProduct c)) x :=
    (LinearMap.toContinuousLinearMap (crossProduct c)).hasFDerivAt
  have hA := hd2.clm_apply hlin
  have hz : (fun y => fderiv ℝ V y (c ⨯₃ y)) = fun _ => 0 := funext hc
  have hA' : HasFDerivAt (fun _ : Fin 3 → ℝ => (0 : ℝ))
      ((fderiv ℝ V x).comp (LinearMap.toContinuousLinearMap (crossProduct c)) +
        (fderiv ℝ (fderiv ℝ V) x).flip (c ⨯₃ x)) x := by
    rw [← hz]
    exact hA
  have hu := hA'.unique (hasFDerivAt_const 0 x)
  have happ := congrArg (fun L : (Fin 3 → ℝ) →L[ℝ] ℝ => L (b ⨯₃ x)) hu
  simp only [_root_.add_apply, ContinuousLinearMap.comp_apply,
    ContinuousLinearMap.flip_apply, _root_.zero_apply,
    LinearMap.coe_toContinuousLinearMap'] at happ
  linarith

/-- The infinitesimal symmetries are closed under the cross product. -/
theorem IsInfinitesimalSymmetry.cross (hG : ∀ i j, ContDiff ℝ 2 (fun y => G y i j))
    (hV : ContDiff ℝ 2 V) {b c : Fin 3 → ℝ} (hb : IsInfinitesimalSymmetry G V b)
    (hc : IsInfinitesimalSymmetry G V c) : IsInfinitesimalSymmetry G V (b ⨯₃ c) := by
  refine ⟨fun x v w => ?_, fun x => ?_⟩
  · have h1 := formField_second_identity hG hb hc x v w
    have h2 := formField_second_identity hG hc hb x v w
    have hs : fderiv ℝ (fderiv ℝ (formField G v w)) x (b ⨯₃ x) (c ⨯₃ x) =
        fderiv ℝ (fderiv ℝ (formField G v w)) x (c ⨯₃ x) (b ⨯₃ x) :=
      ((formField_contDiff hG v w).contDiffAt.isSymmSndFDerivAt (by simp)) _ _
    have hx : fderiv ℝ (formField G v w) x (b ⨯₃ c ⨯₃ x) =
        fderiv ℝ (formField G v w) x (b ⨯₃ (c ⨯₃ x)) -
          fderiv ℝ (formField G v w) x (c ⨯₃ (b ⨯₃ x)) := by
      rw [leibniz_cross b c x, map_add]
      ring
    have hv : formField G (b ⨯₃ c ⨯₃ v) w x =
        formField G (b ⨯₃ (c ⨯₃ v)) w x - formField G (c ⨯₃ (b ⨯₃ v)) w x := by
      rw [leibniz_cross b c v, formField_add_left]
      ring
    have hw : formField G v (b ⨯₃ c ⨯₃ w) x =
        formField G v (b ⨯₃ (c ⨯₃ w)) x - formField G v (c ⨯₃ (b ⨯₃ w)) x := by
      rw [leibniz_cross b c w, formField_add_right]
      ring
    rw [hx, hv, hw]
    linarith
  · have h1 := scalar_second_identity hV hc.2 b x
    have h2 := scalar_second_identity hV hb.2 c x
    have hs : fderiv ℝ (fderiv ℝ V) x (b ⨯₃ x) (c ⨯₃ x) =
        fderiv ℝ (fderiv ℝ V) x (c ⨯₃ x) (b ⨯₃ x) :=
      (hV.contDiffAt.isSymmSndFDerivAt (by simp)) _ _
    have hx : fderiv ℝ V x (b ⨯₃ c ⨯₃ x) =
        fderiv ℝ V x (b ⨯₃ (c ⨯₃ x)) - fderiv ℝ V x (c ⨯₃ (b ⨯₃ x)) := by
      rw [leibniz_cross b c x, map_add]
      ring
    rw [hx]
    linarith

/-- The reciprocal basis of `b, c, b × c`. -/
theorem reciprocal_basis (a b c : Fin 3 → ℝ) :
    ((b ⨯₃ c) ⬝ᵥ (b ⨯₃ c)) • a = ((a ⨯₃ c) ⬝ᵥ (b ⨯₃ c)) • b + ((b ⨯₃ a) ⬝ᵥ (b ⨯₃ c)) • c +
      (a ⬝ᵥ (b ⨯₃ c)) • (b ⨯₃ c) := by
  ext i
  fin_cases i <;> simp [cross_apply, dotProduct, Fin.sum_univ_three] <;> ring

/-- Two linearly independent infinitesimal symmetries generate all infinitesimal
rotations. -/
theorem isInfinitesimalSymmetry_of_two (hG : ∀ i j, ContDiff ℝ 2 (fun y => G y i j))
    (hV : ContDiff ℝ 2 V) {b c : Fin 3 → ℝ} (hind : LinearIndependent ℝ ![b, c])
    (hb : IsInfinitesimalSymmetry G V b) (hc : IsInfinitesimalSymmetry G V c) (a : Fin 3 → ℝ) :
    IsInfinitesimalSymmetry G V a := by
  have hn : b ⨯₃ c ≠ 0 := crossProduct_ne_zero_iff_linearIndependent.mpr hind
  have hnn : (b ⨯₃ c) ⬝ᵥ (b ⨯₃ c) ≠ 0 := fun h => hn (dotProduct_self_eq_zero.mp h)
  have hbc := hb.cross hG hV hc
  have hsum := ((hb.smul ((a ⨯₃ c) ⬝ᵥ (b ⨯₃ c))).add (hc.smul ((b ⨯₃ a) ⬝ᵥ (b ⨯₃ c)))).add
    (hbc.smul (a ⬝ᵥ (b ⨯₃ c)))
  rw [← reciprocal_basis a b c] at hsum
  have ha := hsum.smul ((b ⨯₃ c) ⬝ᵥ (b ⨯₃ c))⁻¹
  rwa [smul_smul, inv_mul_cancel₀ hnn, one_smul] at ha

end Bracket

section Skew

/-- The axis of a skew linear map of `ℝ³`. -/
def vee (B : (Fin 3 → ℝ) →L[ℝ] (Fin 3 → ℝ)) : Fin 3 → ℝ :=
  ![B (Pi.single 1 1) 2, B (Pi.single 2 1) 0, B (Pi.single 0 1) 1]

/-- A skew linear map of `ℝ³` is the cross product with its axis. -/
theorem skew_eq_cross (B : (Fin 3 → ℝ) →L[ℝ] (Fin 3 → ℝ))
    (hB : ∀ v w, B v ⬝ᵥ w + v ⬝ᵥ B w = 0) (u : Fin 3 → ℝ) : B u = vee B ⨯₃ u := by
  have hu : u = u 0 • Pi.single 0 1 + u 1 • Pi.single 1 1 + u 2 • Pi.single 2 1 := by
    ext i
    fin_cases i <;> simp
  have hc : ∀ i j : Fin 3, B (Pi.single i 1) j = -B (Pi.single j 1) i := by
    intro i j
    have h := hB (Pi.single i 1) (Pi.single j 1)
    simp only [dotProduct_single, single_dotProduct, mul_one, one_mul] at h
    linarith
  have hd : ∀ i : Fin 3, B (Pi.single i 1) i = 0 := fun i => by
    have h := hc i i
    linarith
  conv_lhs => rw [hu]
  simp only [map_add, map_smul]
  ext i
  fin_cases i <;> simp [vee, cross_apply, hd] <;> (try rw [hc 1 0]) <;> (try rw [hc 2 1]) <;>
    (try rw [hc 0 2]) <;> ring

theorem vee_add_smul (B C : (Fin 3 → ℝ) →L[ℝ] (Fin 3 → ℝ)) (s t : ℝ) :
    vee (s • B + t • C) = s • vee B + t • vee C := by
  ext i
  fin_cases i <;> simp [vee]

/-- Linearly independent skew maps have linearly independent axes. -/
theorem vee_linearIndependent {B C : (Fin 3 → ℝ) →L[ℝ] (Fin 3 → ℝ)}
    (hB : ∀ v w, B v ⬝ᵥ w + v ⬝ᵥ B w = 0) (hC : ∀ v w, C v ⬝ᵥ w + v ⬝ᵥ C w = 0)
    (hind : LinearIndependent ℝ ![B, C]) : LinearIndependent ℝ ![vee B, vee C] := by
  rw [LinearIndependent.pair_iff] at hind ⊢
  intro s t hst
  apply hind s t
  have hskew : ∀ v w, (s • B + t • C) v ⬝ᵥ w + v ⬝ᵥ (s • B + t • C) w = 0 := by
    intro v w
    have e1 := hB v w
    have e2 := hC v w
    simp only [_root_.add_apply, _root_.smul_apply, add_dotProduct,
      dotProduct_add, smul_dotProduct, dotProduct_smul, smul_eq_mul]
    linear_combination s * e1 + t * e2
  ext u
  rw [skew_eq_cross _ hskew u, vee_add_smul, hst]
  simp

end Skew

end BryantVerification.Rotations
