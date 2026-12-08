import BryantSymmetry.CylinderTraceLichnerowicz
import BryantSymmetry.SharpRoundHeatOscillation

noncomputable section
open Bundle Manifold Set
open scoped Manifold ContDiff BigOperators
namespace BryantVerification.CylinderTensor
open DifferentialGeometry DifferentialGeometry.Geometry
open DifferentialGeometry.Geometry.Curvature DifferentialGeometry.Geometry.Metric
open DifferentialGeometry.Geometry.Operator DifferentialGeometry.Tensor0SBundle
open DifferentialGeometry.Tensor.RSTensor DifferentialGeometry.Tensor.Coordinates
open DifferentialGeometry.PDE.RicciFlow.Perelman.KappaSolutions
open BryantVerification.Angular BryantVerification.CylinderVector BryantVerification.CylinderHeat

set_option autoImplicit false
set_option backward.isDefEq.respectTransparency false
set_option maxHeartbeats 1600000
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace
private local instance : Fact (Module.finrank ℝ (EuclideanSpace ℝ (Fin 3)) = 2+1) := ⟨by simp⟩

private def cylinderBasis {ι : Type*} {x : SpatialNeckCylinder}
    (b : Module.Basis ι ℝ (TangentSpace (𝓡 2) x.1)) :
    Module.Basis (ι ⊕ Unit) ℝ (TangentSpace SpatialNeckCylinderModel x) := by
  with_unfolding_all exact b.prod (Module.Basis.singleton Unit ℝ)

private theorem cylinderBasis_left {ι : Type*} {x : SpatialNeckCylinder}
    (b : Module.Basis ι ℝ (TangentSpace (𝓡 2) x.1)) (i : ι) :
    cylinderBasis (x := x) b (Sum.inl i) = (b i,0) :=
  Prod.ext (b.prod_apply_inl_fst (Module.Basis.singleton Unit ℝ) i)
    (b.prod_apply_inl_snd (Module.Basis.singleton Unit ℝ) i)

private theorem cylinderBasis_right {ι : Type*} {x : SpatialNeckCylinder}
    (b : Module.Basis ι ℝ (TangentSpace (𝓡 2) x.1)) (i : Unit) :
    cylinderBasis (x := x) b (Sum.inr i) = (0,1) :=
  Prod.ext (b.prod_apply_inr_fst (Module.Basis.singleton Unit ℝ) i)
    ((b.prod_apply_inr_snd (Module.Basis.singleton Unit ℝ) i).trans (Module.Basis.singleton_apply Unit ℝ i))

/-- The squared cylinder norm of the unit horizontal metric is exactly
the sum of its two equal horizontal eigenvalues squared. -/
theorem horizontalMetric_normSq (t : ℝ) (ht : t < 1) (x : SpatialNeckCylinder) :
    normSq0S (shrinkingCylinderMetric t ht) x 2 (horizontalMetric x) =
      2 * ((2*(1-t))⁻¹)^2 := by
  classical
  let c := 2*(1-t)
  have hc : 0 < c := by dsimp [c]; linarith
  let g := scaleMetric c hc roundAngularMetric
  obtain ⟨b,hb⟩ := exists_orthonormal_basis g x.1
  let B := cylinderBasis (x := x) b
  have hB : ∀ i j, (cylinderMetric g).inner x (B i) (B j) = if i = j then (1:ℝ) else 0 := by
    intro i j
    rcases i with i | i <;> rcases j with j | j
    · simpa [B, cylinderBasis_left] using hb i j
    · simp [B, cylinderBasis_left, cylinderBasis_right]
    · simp [B, cylinderBasis_left, cylinderBasis_right]
    · simp [B, cylinderBasis_right, Subsingleton.elim i j]
  have hd (i j) : roundAngularMetric.inner x.1 (b i) (b j) = c⁻¹ * (if i=j then 1 else 0) := by
    have hh := hb i j
    change c * roundAngularMetric.inner x.1 (b i) (b j) = _ at hh
    rw [← hh, ← mul_assoc, inv_mul_cancel₀ hc.ne', one_mul]
  change normSq0S (cylinderMetric g) x 2 (horizontalMetric x) = _
  rw [normSq0S_two_eq_coord (cylinderMetric g) x B _
    (metricInverseInBasis_identity_of_orthonormal _ B hB)]
  change (∑ i, ∑ j, ∑ k, ∑ l, identityInvMetric i k * identityInvMetric j l *
    horizontalMetric x (vec2 (B i) (B j)) * horizontalMetric x (vec2 (B k) (B l))) = _
  simp only [identityInvMetric, diagonalInvMetric, ite_mul, one_mul, zero_mul]
  simp only [horizontalMetric_apply x]
  simp only [Fintype.sum_sum_type, B, cylinderBasis_left (x := x), cylinderBasis_right (x := x),
    hd, map_zero, zero_apply, mul_zero, zero_mul]
  simp [TangentSpace, c, sq, mul_ite]

theorem shrinking_metricRicci_eq_horizontal (t : ℝ) (ht : t < 1) :
    metricRicci (shrinkingCylinderMetric t ht) = horizontalMetric := by
  apply DFunLike.ext
  intro x
  apply ContinuousMultilinearMap.ext
  intro V
  have he : V = vec2 (V 0) (V 1) := by funext i; fin_cases i <;> rfl
  rw [he, metricRicci_apply, metricRicciAt_apply_eq_ricciTensor, shrinking_ricci_apply,
    horizontalMetric_apply]

/-- For a geometric heat solution in the horizontal trace sector, one Ricci
coefficient works on the entire late-time cylinder, in its evolving tensor norm. -/
theorem horizontalTraceLift_uniform_ricci_bound :
    ∃ K > (0:ℝ), ∀ (u : ℝ → C^∞⟮𝓡 2,SpatialNeckSphere;ℝ⟯),
      ContMDiffOn (𝓘(ℝ).prod (𝓡 2)) 𝓘(ℝ) ∞ (fun z : ℝ × SpatialNeckSphere => u z.1 z.2)
        (Ioo 0 1 ×ˢ univ) →
      (∀ t, ∀ ht : t ∈ Ioo (0:ℝ) 1, ∀ (x : SpatialNeckCylinder)
        (v w : TangentSpace SpatialNeckCylinderModel x),
        HasDerivAt (fun s => horizontalTraceLift (u s) x (vec2 v w))
          (lichnerowiczEval (shrinkingCylinderMetric t ht.2) (horizontalTraceLift (u t)) x v w) t) →
      ∀ {B : ℝ}, 0 ≤ B → (∀ y, (u (1/8) y)^2 ≤ B) →
      ∀ t, ∀ ht : t ∈ Ico (1/2:ℝ) 1, ∃ a : ℝ, ∀ x : SpatialNeckCylinder,
        normSq0S (shrinkingCylinderMetric t ht.2) x 2
          (horizontalTraceLift (u t) x - a • metricRicci (shrinkingCylinderMetric t ht.2) x) ≤ K*B := by
  obtain ⟨N,hN,hbound⟩ := roundSphere_heat_oscillation_linear
  refine ⟨N^2/2, by positivity, fun u hu hheat {B} hB hi t ht => ?_⟩
  have hpde (s : ℝ) (hs : s ∈ Ioo (0:ℝ) 1) := (horizontalTraceLift_heat_iff u s hs.2).mp (hheat s hs)
  obtain ⟨p⟩ := (inferInstance : Nonempty SpatialNeckSphere)
  refine ⟨u t p, fun x => ?_⟩
  have hosc := hbound u hu (fun s hs y => by
    simpa only [div_eq_inv_mul] using hpde s hs y) hB hi t ht p x.1
  rw [shrinking_metricRicci_eq_horizontal]
  change normSq0S _ x 2 (u t x.1 • horizontalMetric x - u t p • horizontalMetric x) ≤ _
  rw [← sub_smul, normSq0S_smul, horizontalMetric_normSq]
  have hr : 0 < 1-t := sub_pos.mpr ht.2
  have hsquare := sq_le_sq' ((abs_le.mp hosc).1) ((abs_le.mp hosc).2)
  rw [mul_pow, mul_pow, Real.sq_sqrt hB] at hsquare
  field_simp
  nlinarith [hsquare]

end BryantVerification.CylinderTensor
