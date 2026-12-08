import BryantSymmetry.LocalEnergyRepresentative

/-! The actual connection-energy density in a chart, with the inverse metric
in the derivative slots and the metric in the vector slots. -/
noncomputable section
set_option autoImplicit false
set_option backward.isDefEq.respectTransparency false
open Bundle Manifold Set Filter
open scoped Manifold ContDiff Topology BigOperators Matrix

namespace BryantVerification.VectorTransport
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Connection
open DifferentialGeometry.Geometry.Curvature DifferentialGeometry.Geometry.Operator
open BryantVerification.UpstreamAdapter BryantVerification.Symmetry BryantVerification.Killing
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace
set_option maxHeartbeats 1200000

variable {M : Type*} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M]
local notation "Base" => Model 3
private local instance : NeZero (Module.finrank ℝ Base) := ⟨by simp [Model]⟩
private local instance : ∀ x : M, NormedAddCommGroup (TangentSpace (model 3) x) :=
  fun _ => inferInstanceAs (NormedAddCommGroup Base)
private local instance : ∀ x : M, NormedSpace ℝ (TangentSpace (model 3) x) :=
  fun _ => inferInstanceAs (NormedSpace ℝ Base)

omit [T2Space M] in
theorem energy_localMetricMatrix_bilinear (g : SmoothRiemannianMetric (model 3) M)
    (α : M) {y : Base} (hy : y ∈ (extChartAt (model 3) α).target)
    (v w : TangentSpace (model 3) ((extChartAt (model 3) α).symm y)) :
    g.inner _ v w = ∑ k : Fin 3, ∑ l : Fin 3, localMetricMatrix g α y k l *
      trivToE (model 3) α _ v k * trivToE (model 3) α _ w l := by
  have hb := chartLeviCivitaGoodSet_mem_baseSet
    ((mem_chartLeviCivitaGoodSet_iff_mem_extChartAt_source (I := model 3) α _).mpr
      ((extChartAt (model 3) α).map_target hy))
  conv_lhs => rw [← localCoordinateFrame_sum α hb v, ← localCoordinateFrame_sum α hb w]
  simp only [map_sum, sum_apply, map_smul, smul_apply, smul_eq_mul, Finset.mul_sum]
  rw [Finset.sum_comm]
  apply Finset.sum_congr rfl
  intro k _
  apply Finset.sum_congr rfl
  intro l _
  change _ = g.inner _ _ _ * _ * _
  ring

/-- Ordinary model-coordinate covariant derivatives of the local value. -/
def localEnergyJet (g : SmoothRiemannianMetric (model 3) M) (α : M)
    (W : SmoothVectorField M) (y : Base) (i : Fin 3) : Base :=
  fderiv ℝ (localVectorCoordinates α W) y (localModelBasis i) +
    localConnectionForm g α y (localModelBasis i) (localVectorCoordinates α W y)

omit [T2Space M] in
theorem localEnergyJet_eq (g : SmoothRiemannianMetric (model 3) M) (α : M)
    (W : SmoothVectorField M) {y : Base} (hy : y ∈ (extChartAt (model 3) α).target) (i : Fin 3) :
    localEnergyJet g α W y i = trivToE (model 3) α _ ((LeviCivita g) W
      ((extChartAt (model 3) α).symm y)
      (trivFromE (model 3) α ((extChartAt (model 3) α).symm y) (localModelBasis i))) := by
  have hx := (mem_chartLeviCivitaGoodSet_iff_mem_extChartAt_source (I := model 3) α _).mpr
    ((extChartAt (model 3) α).map_target hy)
  have hh := local_leviCivita_coordinates g α W hx W.mdifferentiableAt
    (trivFromE (model 3) α ((extChartAt (model 3) α).symm y) (localModelBasis i))
  rw [(extChartAt (model 3) α).right_inv hy,
    trivToE_trivFromE (model 3) α (chartLeviCivitaGoodSet_mem_baseSet hx)] at hh
  exact hh.symm

/-- Algebraic connection-energy form in arbitrary component arrays. -/
def localEnergyForm (G a : Matrix (Fin 3) (Fin 3) ℝ)
    (P Q : Fin 3 → Base) : ℝ :=
  ∑ i, ∑ j, ∑ k, ∑ l, a i j * G k l * P i k * Q j l

omit [T2Space M] in
theorem vectorEnergyDensity_coordinates (g : SmoothRiemannianMetric (model 3) M)
    (α : M) (U W : SmoothVectorField M) {y : Base}
    (hy : y ∈ (extChartAt (model 3) α).target) :
    vectorEnergyDensity g U W ((extChartAt (model 3) α).symm y) =
      localEnergyForm (localMetricMatrix g α y) (localMetricMatrix g α y)⁻¹
        (localEnergyJet g α U y) (localEnergyJet g α W y) := by
  let x := (extChartAt (model 3) α).symm y
  let L := trivFromE (model 3) α x
  let C := ((LeviCivita g) U x).comp L
  let D := ((LeviCivita g) W x).comp L
  let H : Base →L[ℝ] Base →L[ℝ] ℝ := (g.inner x).bilinearComp C D
  have hb := chartLeviCivitaGoodSet_mem_baseSet
    ((mem_chartLeviCivitaGoodSet_iff_mem_extChartAt_source (I := model 3) α x).mpr
      ((extChartAt (model 3) α).map_target hy))
  have htr := local_trace_principal_expand H (localMetricFrameCoordinates g α y)
  rw [local_principal_eq_inverse_metric g α hy] at htr
  have he (a : Fin (Module.finrank ℝ Base)) :
      H (localMetricFrameCoordinates g α y a) (localMetricFrameCoordinates g α y a) =
      g.inner x ((LeviCivita g) U x (smoothOrthoFrame g x a x))
        ((LeviCivita g) W x (smoothOrthoFrame g x a x)) := by
    change g.inner x ((LeviCivita g) U x (trivFromE (model 3) α x
      (trivToE (model 3) α x (smoothOrthoFrame g x a x))))
      ((LeviCivita g) W x (trivFromE (model 3) α x
        (trivToE (model 3) α x (smoothOrthoFrame g x a x)))) = _
    rw [trivFromE_trivToE (model 3) α hb]
  simp_rw [he] at htr
  change vectorEnergyDensity g U W x = _ at htr
  rw [htr]
  unfold localEnergyForm
  apply Finset.sum_congr rfl
  intro i _
  apply Finset.sum_congr rfl
  intro j _
  change (localMetricMatrix g α y)⁻¹ i j * g.inner x (C (localModelBasis i))
    (D (localModelBasis j)) = _
  rw [energy_localMetricMatrix_bilinear g α hy]
  simp_rw [Finset.mul_sum]
  apply Finset.sum_congr rfl
  intro k _
  apply Finset.sum_congr rfl
  intro l _
  rw [localEnergyJet_eq g α U hy, localEnergyJet_eq g α W hy]
  dsimp only [C, D, L, ContinuousLinearMap.comp_apply]
  ring

end BryantVerification.VectorTransport
