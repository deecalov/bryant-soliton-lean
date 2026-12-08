import BryantSymmetry.AngularCovariantIdentities

noncomputable section
open Bundle Manifold Set
open scoped Manifold ContDiff BigOperators
namespace BryantVerification.Angular
open DifferentialGeometry DifferentialGeometry.Geometry
open DifferentialGeometry.Geometry.Connection DifferentialGeometry.Geometry.Operator
open DifferentialGeometry.Geometry.Curvature DifferentialGeometry.Tensor0SBundle
open DifferentialGeometry.Tensor.RSTensor DifferentialGeometry.PDE.RicciFlow DifferentialGeometry.PDE.DeTurck
open DifferentialGeometry.Integral.DivergenceTheorem BryantVerification.Killing

set_option maxHeartbeats 1600000
set_option backward.isDefEq.respectTransparency false
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace
variable {E H M : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]
  [FiniteDimensional ℝ E] [NeZero (Module.finrank ℝ E)]
  [TopologicalSpace H] {I : ModelWithCorners ℝ E H}
  [TopologicalSpace M] [ChartedSpace H M] [IsManifold I ∞ M] [T2Space M] [I.Boundaryless]

omit [NeZero (Module.finrank ℝ E)] in
theorem divergence_cov_self (g : SmoothRiemannianMetric I M)
    (W : SmoothTangent (I := I) (M := M)) (x : M)
    {Idx : Type*} [Fintype Idx] [DecidableEq Idx]
    (B : Module.Basis Idx ℝ (TangentSpace I x))
    (hB : ∀ i j, g.inner x (B i) (B j) = if i=j then 1 else 0) :
    divergence (LeviCivita g) (covVectorSection g W W) x =
      (∑ i, metricNabla0S g (metricNabla0S g (metricFlatTensor g W)) x
        (vec3 (B i) (W x) (B i))) +
      ∑ i, ∑ j, g.inner x (LeviCivita g W x (B i)) (B j) *
        g.inner x (LeviCivita g W x (B j)) (B i) := by
  rw [divergence_ortho_trace g (covVectorSection g W W) x B hB, ← Finset.sum_add_distrib]
  apply Finset.sum_congr rfl
  intro i _
  obtain ⟨U,hU⟩ := ContMDiffSection.exists_eq_at
    (I := I) (F := E) (V := TangentSpace I) (n := (⊤ : ℕ∞)) x (B i)
  have hn := second_flat_derivative g W W U U x
  rw [hU] at hn
  have hc : g.inner x (LeviCivita g W x (LeviCivita g W x (B i))) (B i) =
      ∑ j, g.inner x (LeviCivita g W x (B i)) (B j) *
        g.inner x (LeviCivita g W x (B j)) (B i) := by
    have hh := congrArg (fun v => g.inner x (LeviCivita g W x v) (B i))
      (B.sum_repr (LeviCivita g W x (B i)))
    simp only [map_sum, map_smul, sum_apply, smul_apply, smul_eq_mul] at hh
    simp_rw [ortho_basis_repr g x B hB] at hh
    exact hh.symm
  rw [metricNabla_flat_apply]
  simp only [map_sub,sub_apply] at hn
  linarith

omit [NeZero (Module.finrank ℝ E)] in
theorem traced_flat_commutator (g : SmoothRiemannianMetric I M)
    (W : SmoothTangent (I := I) (M := M)) (x : M)
    {Idx : Type*} [Fintype Idx] [DecidableEq Idx]
    (B : Module.Basis Idx ℝ (TangentSpace I x))
    (hB : ∀ i j, g.inner x (B i) (B j) = if i=j then 1 else 0) :
    (∑ i, metricNabla0S g (metricNabla0S g (metricFlatTensor g W)) x
      (vec3 (B i) (W x) (B i))) -
    (∑ i, metricNabla0S g (metricNabla0S g (metricFlatTensor g W)) x
      (vec3 (W x) (B i) (B i))) = ricciTensor g x (W x) (W x) := by
  rw [← Finset.sum_sub_distrib]
  simp_rw [flat_second_commutator]
  symm
  rw [ricciTensor_apply]
  rw [LinearMap.trace_eq_matrix_trace ℝ B]
  simp only [Matrix.trace, Matrix.diag_apply, LinearMap.toMatrix_apply]
  apply Finset.sum_congr rfl
  intro i _
  rw [ortho_basis_repr g x B hB]
  rfl

/-- Intrinsic differential Korn identity, before integrating the flux. -/
theorem korn_flux_divergence (g : SmoothRiemannianMetric I M)
    (W : SmoothTangent (I := I) (M := M)) (x : M)
    {Idx : Type*} [Fintype Idx] [DecidableEq Idx]
    (B : Module.Basis Idx ℝ (TangentSpace I x))
    (hB : ∀ i j, g.inner x (B i) (B j) = if i=j then 1 else 0) :
    divergence (LeviCivita g) (kornFlux g W) x =
      (∑ i, ∑ j, g.inner x (LeviCivita g W x (B i)) (B j) *
        g.inner x (LeviCivita g W x (B j)) (B i)) -
      (divScalar g W x)^2 + ricciTensor g x (W x) (W x) := by
  have hs : divergence (LeviCivita g) (divScalar g W • W : SmoothTangent (I := I) (M := M)) x =
      (divScalar g W x)^2 + mvfderiv (I := I) (divScalar g W) x (W x) := by
    change divergence (LeviCivita g) ((divScalar g W : M → ℝ) • (W : ∀ y, TangentSpace I y)) x = _
    rw [divergence_smul (LeviCivita g) inferInstance
      (divScalar g W).mdifferentiableAt W.mdifferentiableAt]
    change (divScalar g W x) * (divScalar g W x) + _ = _
    ring
  change divergence (LeviCivita g)
    ((covVectorSection g W W : ∀ y, TangentSpace I y) -
      (divScalar g W • W : SmoothTangent (I := I) (M := M))) x = _
  rw [divergence_sub (LeviCivita g) (covVectorSection g W W).mdifferentiableAt
    (divScalar g W • W).mdifferentiableAt, hs, divergence_cov_self g W x B hB,
    derivative_divergence_ortho_trace g W x B hB]
  have hc := traced_flat_commutator g W x B hB
  linarith

end BryantVerification.Angular
