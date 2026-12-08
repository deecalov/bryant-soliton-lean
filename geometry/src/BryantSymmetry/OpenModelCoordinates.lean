import BryantSymmetry.LocalConnectionCoordinates

noncomputable section
set_option autoImplicit false
open Bundle Manifold Set
open scoped Manifold ContDiff
namespace BryantVerification.CGHCoordinates
open DifferentialGeometry DifferentialGeometry.Geometry.Connection DifferentialGeometry.Geometry.Curvature
open DifferentialGeometry.Integral.Measure
set_option maxHeartbeats 400000
set_option backward.isDefEq.respectTransparency false
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace
variable {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E] [FiniteDimensional ℝ E]
  {M : Type*} [TopologicalSpace M] [ChartedSpace E M] [IsManifold 𝓘(ℝ,E) ∞ M]

omit [FiniteDimensional ℝ E] [IsManifold 𝓘(ℝ,E) ∞ M] in
theorem open_extChartAt_apply (U : TopologicalSpace.Opens M) (α x : U) :
    extChartAt 𝓘(ℝ,E) α x = extChartAt 𝓘(ℝ,E) (α : M) (x : M) := rfl

omit [FiniteDimensional ℝ E] [IsManifold 𝓘(ℝ,E) ∞ M] in
theorem open_extChartAt_source (U : TopologicalSpace.Opens M) (α : U) :
    (extChartAt 𝓘(ℝ,E) α).source = Subtype.val ⁻¹' (extChartAt 𝓘(ℝ,E) (α : M)).source := by
  rw [extChartAt_source,extChartAt_source,TopologicalSpace.Opens.chartAt_eq,
    OpenPartialHomeomorph.subtypeRestr_source]

omit [FiniteDimensional ℝ E] [IsManifold 𝓘(ℝ,E) ∞ M] in
theorem open_extChartAt_target (U : TopologicalSpace.Opens M) (α : U) (y : E) :
    y ∈ (extChartAt 𝓘(ℝ,E) α).target ↔
      y ∈ (extChartAt 𝓘(ℝ,E) (α : M)).target ∧ (extChartAt 𝓘(ℝ,E) (α : M)).symm y ∈ U := by
  simp [TopologicalSpace.Opens.chartAt_eq,
    OpenPartialHomeomorph.subtypeRestr,mfld_simps]

omit [FiniteDimensional ℝ E] [IsManifold 𝓘(ℝ,E) ∞ M] in
theorem open_extChartAt_symm_val (U : TopologicalSpace.Opens M) (α : U) {y : E}
    (hy : y ∈ (extChartAt 𝓘(ℝ,E) α).target) :
    ((extChartAt 𝓘(ℝ,E) α).symm y : M) = (extChartAt 𝓘(ℝ,E) (α : M)).symm y := by
  have hh := (extChartAt 𝓘(ℝ,E) α).right_inv hy
  rw [open_extChartAt_apply] at hh
  calc
    _ = (extChartAt 𝓘(ℝ,E) (α : M)).symm
        (extChartAt 𝓘(ℝ,E) (α : M) ((extChartAt 𝓘(ℝ,E) α).symm y : M)) :=
      ((extChartAt 𝓘(ℝ,E) (α : M)).left_inv
        (by simpa only [open_extChartAt_source,mem_preimage] using (extChartAt 𝓘(ℝ,E) α).map_target hy)).symm
    _ = _ := congrArg (extChartAt 𝓘(ℝ,E) (α : M)).symm hh

omit [FiniteDimensional ℝ E] in
theorem open_trivToE (U : TopologicalSpace.Opens M) (α x : U)
    (hx : (x : M) ∈ (extChartAt 𝓘(ℝ,E) (α : M)).source) (v : E) :
    trivToE 𝓘(ℝ,E) α x v = trivToE 𝓘(ℝ,E) (α : M) (x : M) v := by
  have hxs : x ∈ (extChartAt 𝓘(ℝ,E) α).source := by rw [open_extChartAt_source]; exact hx
  rw [extChartAt_source] at hx hxs
  rw [trivToE,TangentBundle.continuousLinearMapAt_trivializationAt hxs,
    trivToE,TangentBundle.continuousLinearMapAt_trivializationAt hx]
  have hf : (extChartAt 𝓘(ℝ,E) α : U → E) =
      (extChartAt 𝓘(ℝ,E) (α : M) : M → E) ∘ Subtype.val := rfl
  have hc : MDifferentiableAt 𝓘(ℝ,E) 𝓘(ℝ,E) (extChartAt 𝓘(ℝ,E) (α : M)) (x : M) :=
    ((contMDiffOn_extChartAt (I := 𝓘(ℝ,E)) (n := ∞) (x := (α : M))).contMDiffAt
      ((chartAt E (α : M)).open_source.mem_nhds hx)).mdifferentiableAt (by simp)
  have hs : MDifferentiableAt 𝓘(ℝ,E) 𝓘(ℝ,E) (Subtype.val : U → M) x :=
    (contMDiff_subtype_val (n := ∞)).mdifferentiableAt (by simp)
  rw [hf,mfderiv_comp x hc hs,mfderiv_subtype_val]
  rfl

omit [FiniteDimensional ℝ E] in
theorem open_trivFromE (U : TopologicalSpace.Opens M) (α x : U)
    (hx : (x : M) ∈ (extChartAt 𝓘(ℝ,E) (α : M)).source) (v : E) :
    trivFromE 𝓘(ℝ,E) α x v = trivFromE 𝓘(ℝ,E) (α : M) (x : M) v := by
  have hb : (x : M) ∈ (trivializationAt E (TangentSpace 𝓘(ℝ,E)) (α : M)).baseSet := by
    rwa [trivializationAt_baseSet_eq_chartAt_source,← extChartAt_source_eq_chartAt_source (I := 𝓘(ℝ,E))]
  have hbu : x ∈ (trivializationAt E (TangentSpace 𝓘(ℝ,E)) α).baseSet := by
    rw [trivializationAt_baseSet_eq_chartAt_source,← extChartAt_source_eq_chartAt_source (I := 𝓘(ℝ,E)),open_extChartAt_source]
    exact hx
  calc
    _ = trivFromE 𝓘(ℝ,E) (α : M) (x : M) (trivToE 𝓘(ℝ,E) (α : M) (x : M)
        (trivFromE 𝓘(ℝ,E) α x v)) := (trivFromE_trivToE 𝓘(ℝ,E) _ hb _).symm
    _ = _ := by rw [← open_trivToE U α x hx,trivToE_trivFromE 𝓘(ℝ,E) α hbu]

end BryantVerification.CGHCoordinates
