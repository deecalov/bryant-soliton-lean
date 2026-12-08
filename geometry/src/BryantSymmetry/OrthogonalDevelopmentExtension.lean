import BryantSymmetry.OrthogonalPairExtension

noncomputable section
open Matrix
namespace BryantVerification.GlobalRadialChart

/-- Only the connected rotation group is supplied. The development may have
nontrivial fibers; no global normal chart or reflection is assumed. -/
structure RotationDevelopment (M : Type*) where
  develop : (Fin 3 → ℝ) → M
  surjective : Function.Surjective develop
  rotations : SpecialOrthogonalMatrices 3 →* Equiv.Perm M
  equivariant : ∀ (R : SpecialOrthogonalMatrices 3) v,
    develop ((R : Matrix (Fin 3) (Fin 3) ℝ) *ᵥ v) =
    rotations R (develop v)

namespace RotationDevelopment
variable {M : Type*} (D : RotationDevelopment M)

/-- The two-vector lemma makes the full orthogonal action well-defined on the
fibers of a merely surjective, SO(3)-equivariant development. -/
theorem orthogonal_respects_fibers (Q : OrthogonalMatrices 3)
    {x y : Fin 3 → ℝ} (hxy : D.develop x = D.develop y) :
    D.develop ((Q : Matrix (Fin 3) (Fin 3) ℝ) *ᵥ x) =
      D.develop ((Q : Matrix (Fin 3) (Fin 3) ℝ) *ᵥ y) := by
  obtain ⟨R, hx, hy⟩ := specialOrthogonal_agrees_on_pair Q x y
  rw [← hx, ← hy, D.equivariant, D.equivariant, hxy]

private def preimage (q : M) : Fin 3 → ℝ := Classical.choose (D.surjective q)

private theorem develop_preimage (q : M) : D.develop (D.preimage q) = q :=
  Classical.choose_spec (D.surjective q)

def orthogonalMap (Q : OrthogonalMatrices 3) (q : M) : M :=
  D.develop ((Q : Matrix (Fin 3) (Fin 3) ℝ) *ᵥ D.preimage q)

theorem orthogonalMap_develop (Q : OrthogonalMatrices 3) (v : Fin 3 → ℝ) :
    D.orthogonalMap Q (D.develop v) =
      D.develop ((Q : Matrix (Fin 3) (Fin 3) ℝ) *ᵥ v) :=
  D.orthogonal_respects_fibers Q (D.develop_preimage (D.develop v))

theorem orthogonalMap_one (q : M) : D.orthogonalMap 1 q = q := by
  obtain ⟨v, rfl⟩ := D.surjective q
  rw [D.orthogonalMap_develop]
  exact congrArg D.develop (Matrix.one_mulVec v)

theorem orthogonalMap_mul (Q P : OrthogonalMatrices 3) (q : M) :
    D.orthogonalMap (Q * P) q = D.orthogonalMap Q (D.orthogonalMap P q) := by
  obtain ⟨v, rfl⟩ := D.surjective q
  simp only [D.orthogonalMap_develop]
  exact congrArg D.develop (Matrix.mulVec_mulVec v (Q : Matrix (Fin 3) (Fin 3) ℝ)
    (P : Matrix (Fin 3) (Fin 3) ℝ)).symm

/-- The actual full orthogonal group law, including the disconnected component,
descends from the SO(3) development. -/
def orthogonalHom : OrthogonalMatrices 3 →* Equiv.Perm M where
  toFun Q :=
    { toFun := D.orthogonalMap Q
      invFun := D.orthogonalMap Q⁻¹
      left_inv := fun q => by rw [← D.orthogonalMap_mul, inv_mul_cancel, D.orthogonalMap_one]
      right_inv := fun q => by rw [← D.orthogonalMap_mul, mul_inv_cancel, D.orthogonalMap_one] }
  map_one' := by ext q; exact D.orthogonalMap_one q
  map_mul' Q P := by ext q; exact D.orthogonalMap_mul Q P q

theorem orthogonalHom_develop (Q : OrthogonalMatrices 3) (v : Fin 3 → ℝ) :
    D.orthogonalHom Q (D.develop v) =
      D.develop ((Q : Matrix (Fin 3) (Fin 3) ℝ) *ᵥ v) :=
  D.orthogonalMap_develop Q v

/-- A single orientation-preserving rotation realizes the extended map on any
pair of points. This is stronger than pointwise agreement. -/
theorem orthogonalHom_agrees_on_pair (Q : OrthogonalMatrices 3) (p q : M) :
    ∃ R : SpecialOrthogonalMatrices 3,
      D.orthogonalHom Q p = D.rotations R p ∧
      D.orthogonalHom Q q = D.rotations R q := by
  obtain ⟨x, rfl⟩ := D.surjective p
  obtain ⟨y, rfl⟩ := D.surjective q
  obtain ⟨R, hx, hy⟩ := specialOrthogonal_agrees_on_pair Q x y
  refine ⟨R, ?_, ?_⟩
  · rw [D.orthogonalHom_develop, ← hx, D.equivariant]
  · rw [D.orthogonalHom_develop, ← hy, D.equivariant]

theorem orthogonalHom_extends_rotations (R : SpecialOrthogonalMatrices 3) :
    D.orthogonalHom ⟨R, (Matrix.mem_specialOrthogonalGroup_iff.mp R.property).1⟩ =
      D.rotations R := by
  ext q
  obtain ⟨v, rfl⟩ := D.surjective q
  exact (D.orthogonalHom_develop _ v).trans (D.equivariant R v)

theorem orthogonalHom_isometry [PseudoEMetricSpace M]
    (hiso : ∀ R, Isometry (D.rotations R)) (Q : OrthogonalMatrices 3) :
    Isometry (D.orthogonalHom Q) := by
  intro p q
  obtain ⟨R, hp, hq⟩ := D.orthogonalHom_agrees_on_pair Q p q
  rw [hp, hq]
  exact hiso R p q

theorem orthogonalHom_preserves_invariant {A : Type*} (F : M → A)
    (hF : ∀ R q, F (D.rotations R q) = F q) (Q : OrthogonalMatrices 3) (q : M) :
    F (D.orthogonalHom Q q) = F q := by
  obtain ⟨R, hq, _⟩ := D.orthogonalHom_agrees_on_pair Q q q
  rw [hq]
  exact hF R q

theorem orthogonalHom_fixes_origin (Q : OrthogonalMatrices 3) :
    D.orthogonalHom Q (D.develop 0) = D.develop 0 := by
  rw [D.orthogonalHom_develop, Matrix.mulVec_zero]

/-- Only local injectivity at zero is needed for faithfulness. This applies to
the exponential at its base point even when its global fibers are nontrivial. -/
theorem orthogonalHom_injective_of_local_injective {r : ℝ} (hr : 0 < r)
    (hinj : Set.InjOn D.develop (Metric.ball 0 r)) :
    Function.Injective D.orthogonalHom := by
  intro Q P hQP
  apply Subtype.ext
  apply Matrix.mulVec_injective
  funext v
  let x := (Q : Matrix (Fin 3) (Fin 3) ℝ) *ᵥ v
  let y := (P : Matrix (Fin 3) (Fin 3) ℝ) *ᵥ v
  let d := ‖x‖ + ‖y‖ + 1
  have hd : 0 < d := by dsimp [d]; positivity
  let t := r / d
  have ht : 0 < t := div_pos hr hd
  have htd : t * d = r := div_mul_cancel₀ r (ne_of_gt hd)
  have hx : t • x ∈ Metric.ball 0 r := by
    rw [Metric.mem_ball, dist_zero_right, norm_smul, Real.norm_eq_abs, abs_of_pos ht]
    dsimp [d] at htd
    nlinarith [norm_nonneg x, norm_nonneg y]
  have hy : t • y ∈ Metric.ball 0 r := by
    rw [Metric.mem_ball, dist_zero_right, norm_smul, Real.norm_eq_abs, abs_of_pos ht]
    dsimp [d] at htd
    nlinarith [norm_nonneg x, norm_nonneg y]
  have heq := congrArg (fun A : Equiv.Perm M => A (D.develop (t • v))) hQP
  rw [D.orthogonalHom_develop, D.orthogonalHom_develop,
    Matrix.mulVec_smul, Matrix.mulVec_smul] at heq
  have hxy := hinj hx hy heq
  change x = y
  ext i
  have hi := congrFun hxy i
  change t * x i = t * y i at hi
  exact mul_left_cancel₀ (ne_of_gt ht) hi

/-- Uniqueness is among actions compatible with this development, not among
arbitrary abstract extensions of the connected group. -/
theorem orthogonalHom_unique (A : OrthogonalMatrices 3 →* Equiv.Perm M)
    (hA : ∀ Q v, A Q (D.develop v) =
      D.develop ((Q : Matrix (Fin 3) (Fin 3) ℝ) *ᵥ v)) : A = D.orthogonalHom := by
  ext Q q
  obtain ⟨v, rfl⟩ := D.surjective q
  exact (hA Q v).trans (D.orthogonalHom_develop Q v).symm

theorem reflection_involutive (k : Fin 3) :
    Function.Involutive (D.orthogonalHom (coordinateReflectionElement k)) := by
  intro q
  rw [← Equiv.Perm.mul_apply, ← map_mul]
  have hsq : coordinateReflectionElement k * coordinateReflectionElement k =
      (1 : OrthogonalMatrices 3) := by
    apply Subtype.ext
    ext i j
    by_cases hij : i = j <;> by_cases hik : i = k <;> by_cases hjk : j = k <;>
      simp_all [coordinateReflectionElement, orthogonalOfColumns, coordinateReflection,
        Matrix.mul_apply]
  rw [hsq, map_one]
  rfl

theorem reflection_ne_one_of_local_injective {r : ℝ} (hr : 0 < r)
    (hinj : Set.InjOn D.develop (Metric.ball 0 r)) (k : Fin 3) :
    D.orthogonalHom (coordinateReflectionElement k) ≠ 1 := by
  intro heq
  have hmat : coordinateReflectionElement k = (1 : OrthogonalMatrices 3) :=
    D.orthogonalHom_injective_of_local_injective hr hinj (heq.trans D.orthogonalHom.map_one.symm)
  have hdet := congrArg (fun Q : OrthogonalMatrices 3 =>
    Matrix.det (Q : Matrix (Fin 3) (Fin 3) ℝ)) hmat
  rw [coordinateReflectionElement_det] at hdet
  norm_num at hdet

end RotationDevelopment
end BryantVerification.GlobalRadialChart
