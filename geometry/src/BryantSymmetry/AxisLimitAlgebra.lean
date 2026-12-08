import BryantSymmetry.CylinderAxisAlgebra
import Mathlib.Topology.Order.IntermediateValue
import Mathlib.Analysis.SpecialFunctions.Pow.Real

noncomputable section
set_option autoImplicit false
open Bundle Manifold Set Filter
open scoped Manifold Topology ContDiff
namespace BryantVerification.CylinderGradient
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Curvature
open DifferentialGeometry.Geometry.Metric
open DifferentialGeometry.PDE.RicciFlow.Perelman.KappaSolutions
set_option maxHeartbeats 800000
set_option backward.isDefEq.respectTransparency false
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace
private local instance : ∀ p : SpatialNeckCylinder,
    NormedAddCommGroup (TangentSpace SpatialNeckCylinderModel p) :=
  fun _ => inferInstanceAs (NormedAddCommGroup (EuclideanSpace ℝ (Fin 2) × ℝ))
private local instance : ∀ p : SpatialNeckCylinder,
    NormedSpace ℝ (TangentSpace SpatialNeckCylinderModel p) :=
  fun _ => inferInstanceAs (NormedSpace ℝ (EuclideanSpace ℝ (Fin 2) × ℝ))

/-- The positive Hamilton energy survives a diverging normalization scale. -/
theorem axis_scalar_limits {r s q ρ : ℕ → ℝ} {sLim qLim ρLim C η : ℝ}
    (hr : Tendsto r atTop atTop) (hs : Tendsto s atTop (𝓝 sLim))
    (hq : Tendsto q atTop (𝓝 qLim)) (hρ : Tendsto ρ atTop (𝓝 ρLim))
    (he : ∀ n, q n+(r n)⁻¹*s n=C)
    (hR : ∀ n, 2*ρ n ≤ η/r n*(s n)^2) : qLim=C ∧ ρLim ≤ 0 := by
  have hi : Tendsto (fun n => (r n)⁻¹) atTop (𝓝 0) := tendsto_inv_atTop_zero.comp hr
  have he₀ : Tendsto (fun n => q n+(r n)⁻¹*s n) atTop (𝓝 qLim) := by
    simpa using hq.add (hi.mul hs)
  have hRC : Tendsto (fun n => η/r n*(s n)^2) atTop (𝓝 0) := by
    simpa only [div_eq_mul_inv,mul_zero,zero_mul] using (tendsto_const_nhds.mul hi).mul (hs.pow 2)
  have hle : 2*ρLim ≤ 0 := le_of_tendsto_of_tendsto
    (tendsto_const_nhds.mul hρ) hRC (Eventually.of_forall hR)
  refine ⟨?_,by linarith⟩
  have hc : (fun n => q n+(r n)⁻¹*s n)=(fun _ : ℕ => C) := funext he
  rw [hc] at he₀
  exact tendsto_nhds_unique he₀ tendsto_const_nhds

/-- A Ricci-null vector of positive fixed length is a nonzero axial vector. -/
theorem cylinder_null_vector {C : ℝ} (hC : 0 < C) (p : SpatialNeckCylinder)
    (v : TangentSpace SpatialNeckCylinderModel p)
    (he : unitCylinderMetric.inner p v v=C)
    (hR : ricciTensor unitCylinderMetric p v v ≤ 0) :
    ∃ σ : ℝ, (σ=1 ∨ σ = -1) ∧
      v=(0,σ*Real.sqrt C) ∧ v ≠ 0 := by
  have hRic := unitCylinder_ricci_quad p v
  have hh : unitCylinderMetric.inner p v v =
      (roundMetric (E := EuclideanSpace ℝ (Fin 3)) (n := 2)).inner p.1 v.1 v.1+v.2*v.2 := by
    rcases p with ⟨y,z⟩
    rcases v with ⟨w,a⟩
    rw [unitCylinderMetric_inner]
  have hv : v.1=0 := by
    by_contra hn
    have hp := (roundMetric (E := EuclideanSpace ℝ (Fin 3)) (n := 2)).pos p.1 v.1 hn
    nlinarith
  have hsq : v.2^2=(Real.sqrt C)^2 := by
    simp only [hv,map_zero] at hh
    nlinarith [Real.sq_sqrt hC.le]
  have hnz : v ≠ 0 := by
    intro hz
    simp only [hz,map_zero] at he
    linarith
  rcases sq_eq_sq_iff_eq_or_eq_neg.mp hsq with h | h
  · refine ⟨1,Or.inl rfl,?_,hnz⟩
    apply Prod.ext
    · simpa using hv
    · simpa using h
  · refine ⟨-1,Or.inr rfl,?_,hnz⟩
    apply Prod.ext
    · simpa using hv
    · simpa using h

/-- Continuity prevents a sign change on a connected limit domain. -/
theorem continuous_fixed_square {X : Type*} [TopologicalSpace X] [PreconnectedSpace X]
    (x₀ : X) {q : X → ℝ} (hq : Continuous q) {C : ℝ} (hC : 0 < C)
    (hsq : ∀ x, (q x)^2=C) : ∀ x, q x=q x₀ := by
  intro x
  rcases sq_eq_sq_iff_eq_or_eq_neg.mp ((hsq x).trans (hsq x₀).symm) with hh | hh
  · exact hh
  have hn : q x₀ ≠ 0 := by intro hz; have := hsq x₀; rw [hz] at this; nlinarith
  have hzero : 0 ∈ q '' (univ : Set X) := by
    rcases lt_or_gt_of_ne hn with hn | hn
    · exact isPreconnected_univ.intermediate_value (mem_univ x₀) (mem_univ x) hq.continuousOn
        (show 0 ∈ Icc (q x₀) (q x) by constructor <;> linarith)
    · exact isPreconnected_univ.intermediate_value (mem_univ x) (mem_univ x₀) hq.continuousOn
        (show 0 ∈ Icc (q x) (q x₀) by constructor <;> linarith)
  obtain ⟨y,_,hy⟩ := hzero
  have := hsq y
  rw [hy] at this
  nlinarith

/-- The sign is one constant on the entire connected space-time domain. -/
theorem cylinder_limit_axis {X : Type*} [TopologicalSpace X] [PreconnectedSpace X]
    (x₀ : X) (p : X → SpatialNeckCylinder)
    (Z : ∀ x, TangentSpace SpatialNeckCylinderModel (p x))
    (hc : Continuous (fun x => (Z x).2)) {C : ℝ} (hC : 0 < C)
    (he : ∀ x, unitCylinderMetric.inner (p x) (Z x) (Z x)=C)
    (hR : ∀ x, ricciTensor unitCylinderMetric (p x) (Z x) (Z x) ≤ 0) :
    ∃ σ : ℝ, (σ=1 ∨ σ = -1) ∧ ∀ x,
      Z x=(0,σ*Real.sqrt C) ∧ Z x ≠ 0 := by
  have hs (x : X) := cylinder_null_vector hC (p x) (Z x) (he x) (hR x)
  have hsq (x : X) : (Z x).2^2=C := by
    obtain ⟨σ,hσ,hv,_⟩ := hs x
    rw [hv]
    rcases hσ with rfl | rfl <;> simp [Real.sq_sqrt hC.le]
  have hconst := continuous_fixed_square x₀ hc hC hsq
  obtain ⟨σ,hσ,hv,hn⟩ := hs x₀
  refine ⟨σ,hσ,fun x => ⟨?_,(hs x).choose_spec.2.2⟩⟩
  obtain ⟨τ,hτ,hvx,_⟩ := hs x
  have hv₂ := congrArg Prod.snd hv
  have hvx₂ := congrArg Prod.snd hvx
  have heq : τ=σ := by
    have hpos := Real.sqrt_pos.mpr hC
    change (Z x₀).2=σ*Real.sqrt C at hv₂
    change (Z x).2=τ*Real.sqrt C at hvx₂
    nlinarith [hconst x]
  simpa only [heq] using hvx

end BryantVerification.CylinderGradient
