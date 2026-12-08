import BryantSymmetry.CGHSupnormModel

noncomputable section
set_option autoImplicit false
open Bundle Manifold Set
open scoped Manifold ContDiff
namespace BryantVerification.CGHCoordinates
open BryantVerification.UpstreamAdapter BryantVerification.Symmetry
set_option maxHeartbeats 400000
set_option backward.isDefEq.respectTransparency false

theorem subtypeRestr_transHomeomorph {X Y Z : Type*} [TopologicalSpace X]
    [TopologicalSpace Y] [TopologicalSpace Z] (e : OpenPartialHomeomorph X Y)
    (L : Y ≃ₜ Z) (U : TopologicalSpace.Opens X) (hU : Nonempty U) :
    (e.subtypeRestr hU).transHomeomorph L = (e.transHomeomorph L).subtypeRestr hU := by
  rfl

variable {M : Type*} [TopologicalSpace M] [ChartedSpace (EuclideanSpace ℝ (Fin 3)) M]

/-- Recharting by the fixed linear equivalence commutes with passage to an
open submanifold, including the atlas and the chosen charts. -/
theorem cghSupCharted_opens_eq (U : TopologicalSpace.Opens M) :
    @cghSupCharted U inferInstance (TopologicalSpace.Opens.instChartedSpace U) =
      @TopologicalSpace.Opens.instChartedSpace (Model 3) M inferInstance inferInstance (cghSupCharted M) U := by
  apply ChartedSpace.ext
  · ext e
    change e ∈ (fun f => f.transHomeomorph r17EuclideanEquiv.symm.toHomeomorph) ''
      (⋃ x : U, {(chartAt (EuclideanSpace ℝ (Fin 3)) (x : M)).subtypeRestr ⟨x⟩}) ↔
      e ∈ ⋃ x : U, {((chartAt (EuclideanSpace ℝ (Fin 3)) (x : M)).transHomeomorph
        r17EuclideanEquiv.symm.toHomeomorph).subtypeRestr ⟨x⟩}
    simp only [mem_image,mem_iUnion,mem_singleton_iff]
    constructor
    · rintro ⟨f,⟨x,rfl⟩,rfl⟩
      exact ⟨x,(subtypeRestr_transHomeomorph _ _ U ⟨x⟩).symm⟩
    · rintro ⟨x,rfl⟩
      exact ⟨_,⟨x,rfl⟩,subtypeRestr_transHomeomorph _ _ U ⟨x⟩⟩
  · funext x
    exact subtypeRestr_transHomeomorph _ _ U ⟨x⟩

end BryantVerification.CGHCoordinates
