import BryantVerification.RadialOrdinaryTipBranch
import Mathlib.LinearAlgebra.UnitaryGroup

noncomputable section
open Bundle Manifold Set Filter Matrix
open scoped Manifold Topology ContDiff BigOperators Matrix.Norms.Operator
set_option backward.isDefEq.respectTransparency false
set_option maxHeartbeats 600000

namespace BryantVerification.GlobalRadialChart
open CartesianChart

abbrev OrthogonalMatrices (N : ℕ) := Matrix.orthogonalGroup (Fin N) ℝ

theorem orthogonalMatrices_columns {N : ℕ} (Q : OrthogonalMatrices N) :
    ∀ i j, ∑ c, (Q : Matrix (Fin N) (Fin N) ℝ) c i * Q c j =
      if i = j then 1 else 0 := by
  have hh := (Matrix.mem_orthogonalGroup_iff' (Fin N) ℝ).mp Q.property
  intro i j
  simpa only [Matrix.mul_apply, Matrix.transpose_apply, Matrix.one_apply] using
    congrArg (fun A : Matrix (Fin N) (Fin N) ℝ => A i j) hh

def orthogonalOfColumns {N : ℕ} (Q : Matrix (Fin N) (Fin N) ℝ)
    (hQ : ∀ i j, ∑ c, Q c i * Q c j = if i = j then 1 else 0) : OrthogonalMatrices N :=
  ⟨Q, (Matrix.mem_orthogonalGroup_iff' (Fin N) ℝ).mpr (by ext i j; exact hQ i j)⟩

def coordinateReflectionElement {N : ℕ} (k : Fin N) : OrthogonalMatrices N :=
  orthogonalOfColumns (coordinateReflection k) (coordinateReflection_orthogonal k)

theorem coordinateReflectionElement_det {N : ℕ} (k : Fin N) :
    Matrix.det (coordinateReflectionElement k : Matrix (Fin N) (Fin N) ℝ) = -1 := by
  classical
  have hh : coordinateReflection k = Matrix.diagonal (fun i : Fin N => if i = k then (-1 : ℝ) else 1) := by
    ext i j
    simp [coordinateReflection, Matrix.diagonal]
  change Matrix.det (coordinateReflection k) = -1
  rw [hh, Matrix.det_diagonal]
  simp

/-- Transport the actual orthogonal matrix group through a bijective normal chart. -/
def normalOrthogonalHom {N : ℕ} {M : Type*} (e : (Fin N → ℝ) ≃ M) :
    OrthogonalMatrices N →* Equiv.Perm M where
  toFun Q :=
    { toFun := fun q => e ((Q : Matrix (Fin N) (Fin N) ℝ) *ᵥ e.symm q)
      invFun := fun q => e (((Q⁻¹ : OrthogonalMatrices N) : Matrix (Fin N) (Fin N) ℝ) *ᵥ e.symm q)
      left_inv := by
        intro q
        simp only [e.symm_apply_apply]
        rw [Matrix.mulVec_mulVec]
        have hh : ((Q⁻¹ : OrthogonalMatrices N) : Matrix (Fin N) (Fin N) ℝ) *
            (Q : Matrix (Fin N) (Fin N) ℝ) = 1 := congrArg Subtype.val (inv_mul_cancel Q)
        rw [hh, Matrix.one_mulVec, e.apply_symm_apply]
      right_inv := by
        intro q
        simp only [e.symm_apply_apply]
        rw [Matrix.mulVec_mulVec]
        have hh : (Q : Matrix (Fin N) (Fin N) ℝ) *
            ((Q⁻¹ : OrthogonalMatrices N) : Matrix (Fin N) (Fin N) ℝ) = 1 :=
          congrArg Subtype.val (mul_inv_cancel Q)
        rw [hh, Matrix.one_mulVec, e.apply_symm_apply] }
  map_one' := by
    ext q
    change e ((1 : Matrix (Fin N) (Fin N) ℝ) *ᵥ e.symm q) = q
    rw [Matrix.one_mulVec, e.apply_symm_apply]
  map_mul' Q P := by
    ext q
    change e (((Q : Matrix (Fin N) (Fin N) ℝ) * (P : Matrix (Fin N) (Fin N) ℝ)) *ᵥ e.symm q) =
      e ((Q : Matrix (Fin N) (Fin N) ℝ) *ᵥ e.symm (e ((P : Matrix (Fin N) (Fin N) ℝ) *ᵥ e.symm q)))
    rw [e.symm_apply_apply, Matrix.mulVec_mulVec]

theorem normalOrthogonalHom_injective {N : ℕ} {M : Type*} (e : (Fin N → ℝ) ≃ M) :
    Function.Injective (normalOrthogonalHom e) := by
  intro Q P h
  apply Subtype.ext
  apply Matrix.mulVec_injective
  funext x
  have hh := congrArg (fun A : Equiv.Perm M => A (e x)) h
  change e ((Q : Matrix (Fin N) (Fin N) ℝ) *ᵥ e.symm (e x)) =
    e ((P : Matrix (Fin N) (Fin N) ℝ) *ᵥ e.symm (e x)) at hh
  simpa only [e.symm_apply_apply] using e.injective hh

theorem normalOrthogonalHom_continuous {N : ℕ} {M : Type*} [TopologicalSpace M]
    (e : (Fin N → ℝ) ≃ₜ M) :
    Continuous (fun z : OrthogonalMatrices N × M => normalOrthogonalHom e.toEquiv z.1 z.2) := by
  change Continuous (fun z : OrthogonalMatrices N × M =>
    e ((z.1 : Matrix (Fin N) (Fin N) ℝ) *ᵥ e.symm z.2))
  apply e.continuous.comp
  unfold Matrix.mulVec dotProduct
  apply continuous_pi
  intro i
  apply continuous_finsetSum
  intro j _
  have hij : Continuous (fun A : Matrix (Fin N) (Fin N) ℝ => A i j) := by fun_prop
  exact (hij.comp
    (continuous_subtype_val.comp continuous_fst)).mul
      ((continuous_apply j).comp (e.symm.continuous.comp continuous_snd))

def normalOrthogonalAmbient {N : ℕ} {M : Type*} [TopologicalSpace M]
    [ChartedSpace (Fin N → ℝ) M]
    (e : (Fin N → ℝ) ≃ₘ⟮𝓘(ℝ, Fin N → ℝ), 𝓘(ℝ, Fin N → ℝ)⟯ M)
    (z : Matrix (Fin N) (Fin N) ℝ × M) : M :=
  e (orthoMap z.1 (e.symm z.2))

/-- A joint smooth extension in the full ambient matrix parameter, including reflections. -/
theorem normalOrthogonalAmbient_contMDiff {N : ℕ} {M : Type*} [TopologicalSpace M]
    [ChartedSpace (Fin N → ℝ) M] [IsManifold 𝓘(ℝ, Fin N → ℝ) ∞ M]
    (e : (Fin N → ℝ) ≃ₘ⟮𝓘(ℝ, Fin N → ℝ), 𝓘(ℝ, Fin N → ℝ)⟯ M) :
    ContMDiff ((𝓘(ℝ, Matrix (Fin N) (Fin N) ℝ)).prod 𝓘(ℝ, Fin N → ℝ))
      𝓘(ℝ, Fin N → ℝ) ∞ (normalOrthogonalAmbient e) := by
  let b := fun z : Matrix (Fin N) (Fin N) ℝ × (Fin N → ℝ) => orthoMap z.1 z.2
  have hb : ContDiff ℝ ∞ b := by
    change ContDiff ℝ ∞ (fun z : Matrix (Fin N) (Fin N) ℝ × (Fin N → ℝ) =>
      fun i => ∑ j, z.1 i j * z.2 j)
    apply contDiff_pi.mpr
    intro i
    apply ContDiff.sum
    intro j _
    let L : Matrix (Fin N) (Fin N) ℝ →ₗ[ℝ] ℝ :=
      { toFun := fun A => A i j
        map_add' := fun _ _ => rfl
        map_smul' := fun _ _ => rfl }
    have hL : ContDiff ℝ ∞ (fun A : Matrix (Fin N) (Fin N) ℝ => A i j) :=
      L.toContinuousLinearMap.contDiff
    have hv : ContDiff ℝ ∞ (fun x : Fin N → ℝ => x j) :=
      (ContinuousLinearMap.proj j : (Fin N → ℝ) →L[ℝ] ℝ).contDiff
    exact (hL.comp contDiff_fst).mul (hv.comp contDiff_snd)
  have hpre : ContMDiff ((𝓘(ℝ, Matrix (Fin N) (Fin N) ℝ)).prod 𝓘(ℝ, Fin N → ℝ))
      𝓘(ℝ, Matrix (Fin N) (Fin N) ℝ × (Fin N → ℝ)) ∞
      (fun z : Matrix (Fin N) (Fin N) ℝ × M => (z.1, e.symm z.2)) :=
    (contMDiff_prod_module_iff _).mpr ⟨contMDiff_fst, e.symm.contMDiff.comp contMDiff_snd⟩
  exact e.contMDiff.comp (hb.comp_contMDiff hpre)

variable {N : ℕ} [Nonempty (Fin N)] {M : Type*} [MetricSpace M] [CompleteSpace M]
  [ChartedSpace (Fin N → ℝ) M] [IsManifold 𝓘(ℝ, Fin N → ℝ) ∞ M]
  [RiemannianBundle (fun p : M => TangentSpace 𝓘(ℝ, Fin N → ℝ) p)]
  [IsContMDiffRiemannianBundle 𝓘(ℝ, Fin N → ℝ) ∞ (Fin N → ℝ)
    (fun p : M => TangentSpace 𝓘(ℝ, Fin N → ℝ) p)]
  [IsRiemannianManifold 𝓘(ℝ, Fin N → ℝ) M]

namespace RotationalIsometryFamily

theorem rotation_eq_normalOrthogonalHom {p : M} (R : RotationalIsometryFamily (N := N) p)
    (e : (Fin N → ℝ) ≃ M) (he : ∀ x, e x = framedNormalMap p x)
    (Q : OrthogonalMatrices N) (q : M) :
    R.rotation Q q = normalOrthogonalHom e Q q := by
  have hh := R.normal_equivariant Q (orthogonalMatrices_columns Q) (e.symm q)
  rw [← he, e.apply_symm_apply] at hh
  rw [← he] at hh
  exact hh

end RotationalIsometryFamily
end BryantVerification.GlobalRadialChart
