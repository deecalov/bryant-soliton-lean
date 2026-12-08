import BryantVerification.RadialManifoldInverse

/-! # Actual manifold differentials in the preferred model identifications -/

namespace BryantVerification.GlobalRadialChart

open Manifold
open scoped Topology Manifold ContDiff

set_option backward.isDefEq.respectTransparency false

variable {N : ℕ} {S T U : Type*}
  [TopologicalSpace S] [ChartedSpace (Fin N → ℝ) S]
  [TopologicalSpace T] [ChartedSpace (Fin N → ℝ) T]
  [TopologicalSpace U] [ChartedSpace (Fin N → ℝ) U]

noncomputable def modelDifferential (F : S → T) (x : S) : (Fin N → ℝ) →L[ℝ] (Fin N → ℝ) :=
  mfderiv 𝓘(ℝ, Fin N → ℝ) 𝓘(ℝ, Fin N → ℝ) F x

theorem modelDifferential_comp {F : S → T} {G : T → U} (x : S)
    (hG : MDifferentiableAt 𝓘(ℝ, Fin N → ℝ) 𝓘(ℝ, Fin N → ℝ) G (F x))
    (hF : MDifferentiableAt 𝓘(ℝ, Fin N → ℝ) 𝓘(ℝ, Fin N → ℝ) F x) :
    modelDifferential (N := N) (G ∘ F) x =
      (modelDifferential (N := N) G (F x)).comp (modelDifferential (N := N) F x) :=
  mfderiv_comp x hG hF

theorem modelDifferential_id (x : S) :
    modelDifferential (N := N) (id : S → S) x = ContinuousLinearMap.id ℝ (Fin N → ℝ) :=
  mfderiv_id

theorem modelDifferential_dilation (a : ℝ) (x v : Fin N → ℝ) :
    modelDifferential (fun y : Fin N → ℝ => a • y) x v = a • v := by
  have h : modelDifferential (fun y : Fin N → ℝ => a • y) x =
      a • ContinuousLinearMap.id ℝ (Fin N → ℝ) :=
    ((hasFDerivAt_id x).const_smul a).hasMFDerivAt.mfderiv
  rw [h]
  rfl

end BryantVerification.GlobalRadialChart
