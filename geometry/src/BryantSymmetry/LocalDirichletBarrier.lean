import BryantSymmetry.LocalVectorDrift
import BryantSymmetry.VectorBoundaryEstimate

/-! The linear Dirichlet barrier for fields smooth in the open domain and
with continuous norm on its closure.  Smoothness across the boundary is not needed. -/
noncomputable section
set_option autoImplicit false
set_option backward.isDefEq.respectTransparency false
open Bundle Manifold Set Filter
open scoped Manifold ContDiff Topology BigOperators

namespace BryantVerification.VectorTransport
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Connection
open DifferentialGeometry.Geometry.Curvature DifferentialGeometry.Geometry.Operator
open BryantVerification.UpstreamAdapter BryantVerification.Symmetry BryantVerification.Killing
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace
set_option maxHeartbeats 1200000

variable {M : Type*} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M]

/-- A maximum principle stated in terms of smooth germs at the possible maxima. -/
theorem weighted_local_strict_maximum (g : SmoothRiemannianMetric (model 3) M)
    (f : C^∞⟮model 3, M; ℝ⟯) (q : M → ℝ) {K : Set M} (hK : IsCompact K)
    (hq : ContinuousOn q K) {B : ℝ}
    (hlocal : ∀ x ∈ interior K, B < q x → ∃ s : C^∞⟮model 3, M; ℝ⟯,
      (s : M → ℝ) =ᶠ[𝓝 x] q ∧ 0 < weightedLaplacian g f s x)
    (hb : ∀ x ∈ frontier K, q x ≤ B) : ∀ x ∈ K, q x ≤ B := by
  intro x hx
  by_contra hbad
  have hBx : B < q x := lt_of_not_ge hbad
  obtain ⟨y, hy, hmax⟩ := hq.upperSemicontinuousOn.exists_isMaxOn ⟨x, hx⟩ hK
  have hBy : B < q y := hBx.trans_le (hmax hx)
  have hyi : y ∈ interior K := by
    by_contra hnot
    exact (not_le_of_gt hBy) (hb y ⟨subset_closure hy, hnot⟩)
  obtain ⟨s, he, hLs⟩ := hlocal y hyi hBy
  have hm : IsLocalMax (s : M → ℝ) y := by
    filter_upwards [mem_of_superset (isOpen_interior.mem_nhds hyi) interior_subset, he] with z hz hze
    change s z ≤ s y
    rw [hze, he.self_of_nhds]
    exact hmax hz
  exact (not_lt_of_ge (weighted_laplacian_nonpos_at_localMax g f s hm)) hLs

/-- A classical local Dirichlet solution has the linear barrier B/C (T-u),
with B a bound for the genuine vector drift. -/
theorem local_dirichlet_linear_barrier (g : SmoothRiemannianMetric (model 3) M)
    (f u : C^∞⟮model 3, M; ℝ⟯) {T C B : ℝ} (hC : 0 < C)
    (hK : IsCompact {x : M | u x ≤ T})
    (hLu : ∀ x, weightedLaplacian g f u x = C)
    (W : ∀ x : M, TangentSpace (model 3) x)
    (hW : ContMDiffOn (model 3) (model 3).tangent ∞ (T% W) {x | u x < T})
    (hNorm : ContinuousOn (fun x => Real.sqrt (g.inner x (W x) (W x))) {x | u x ≤ T})
    (hzero : ∀ x, u x = T → W x = 0)
    (hQ : ∀ x, u x < T → Real.sqrt
      (g.inner x (localVectorDrift g f W x) (localVectorDrift g f W x)) ≤ B) :
    ∀ x, u x ≤ T → Real.sqrt (g.inner x (W x) (W x)) ≤ B / C * (T - u x) := by
  have hstrict : ∀ a : ℝ, B < a * C → ∀ x, u x ≤ T →
      Real.sqrt (g.inner x (W x) (W x)) ≤ a * (T - u x) := by
    intro a ha x hx
    apply le_of_forall_pos_le_add
    intro ε hε
    let δ := ε ^ 2
    have hδ : 0 < δ := sq_pos_of_pos hε
    let q : M → ℝ := fun y => Real.sqrt (g.inner y (W y) (W y) + δ) + a * u y - a * T
    have hN : ContinuousOn (fun y => g.inner y (W y) (W y)) {y | u y ≤ T} := by
      convert hNorm.pow 2 using 1
      funext y
      exact (Real.sq_sqrt (metric_inner_self_nonneg g y _)).symm
    have hq : ContinuousOn q {y | u y ≤ T} :=
      ((Real.continuous_sqrt.comp_continuousOn (hN.add continuousOn_const)).add
        (continuousOn_const.mul u.contMDiff.continuous.continuousOn)).sub continuousOn_const
    have hcmp := weighted_local_strict_maximum g f q hK hq (B := ε) (fun y hy hεy => ?_)
      (fun y hy => ?_) x hx
    · have hl := Real.sqrt_le_sqrt (le_add_of_nonneg_right (a := g.inner x (W x) (W x)) hδ.le)
      dsimp only [q] at hcmp
      linarith
    · have hyK : u y ≤ T := show y ∈ {x : M | u x ≤ T} from interior_subset hy
      have hyT : u y < T := by
        by_contra hnot
        have hey : u y = T := le_antisymm hyK (le_of_not_gt hnot)
        have hqy : q y = ε := by
          dsimp [q]
          rw [hzero y hey, hey]
          simp only [map_zero, zero_add]
          rw [Real.sqrt_sq hε.le]
          ring
        exact (not_lt_of_ge hqy.le) hεy
      let S := (u y + T) / 2
      have hyS : u y ≤ S := by dsimp [S]; linarith
      have hST : S < T := by dsimp [S]; linarith
      obtain ⟨V, hV, -⟩ := extend_smooth_sublevel u hST W hW
      let s : C^∞⟮model 3, M; ℝ⟯ :=
        regularizedVectorNorm g V δ hδ + a • u - ContMDiffMap.const (a * T)
      have he : (s : M → ℝ) =ᶠ[𝓝 y] q := by
        filter_upwards [hV y hyS] with z hz
        change regularizedVectorNorm g V δ hδ z + a * u z - a * T = _
        rw [regularizedVectorNorm_apply, hz]
      have hP : vectorDrift g f V y = localVectorDrift g f W y :=
        localVectorDrift_congr g f (V.contMDiff y)
          (hW.contMDiffAt ((isOpen_lt u.contMDiff.continuous continuous_const).mem_nhds hyT))
          (hV y hyS)
      refine ⟨s, he, ?_⟩
      have hk := regularized_vector_kato_source g f V δ hδ y
      rw [hP] at hk
      have hQy := hQ y hyT
      dsimp only [s]
      rw [weightedLaplacian_sub_const, weightedLaplacian_add, weightedLaplacian_const_smul, hLu]
      linarith
    · have hey : u y = T := frontier_le_subset_eq u.contMDiff.continuous continuous_const hy
      dsimp [q]
      rw [hzero y hey, hey]
      simp only [map_zero, zero_add]
      rw [Real.sqrt_sq hε.le]
      linarith
  intro x hx
  apply le_of_forall_pos_le_add
  intro ε hε
  let D := T - u x
  have hD : 0 ≤ D := sub_nonneg.mpr hx
  have hden : 0 < D + 1 := by linarith
  let a := B / C + ε / (D + 1)
  have ha : B < a * C := by
    have hp := mul_pos (div_pos hε hden) hC
    have hc := div_mul_cancel₀ B hC.ne'
    dsimp only [a]
    nlinarith
  have hbound := hstrict a ha x hx
  have herr : ε / (D + 1) * D ≤ ε := by
    rw [div_mul_eq_mul_div]
    apply (div_le_iff₀ hden).mpr
    nlinarith
  change Real.sqrt (g.inner x (W x) (W x)) ≤ B / C * D + ε
  change Real.sqrt (g.inner x (W x) (W x)) ≤ a * D at hbound
  dsimp only [a] at hbound
  nlinarith

end BryantVerification.VectorTransport
