import BryantSymmetry.LiftSecondDerivative

/-!
# Bounds of bilinear and trilinear forms from their components along a vector

Let `X` be a vector with `|X|² ≥ c₀ > 0` at a point of a Riemannian three-manifold.  Every
vector splits as `v = v_T + α X` with `v_T ⊥ X`, `|v_T| ≤ |v|` and `|α| √c₀ ≤ |v|`
(`exists_orthogonal_split`).  Hence a trilinear form `T` which is bounded by `P` on the vectors
orthogonal to `X` and by `Q` when one of its slots is `X`,

  `|T(X, a, e)|, |T(a, X, e)|, |T(a, e, X)| ≤ Q |a| |e|`,

is bounded by `P + 3 Q / √c₀` on all vectors (`trilinear_split_bound`), and a bilinear form
`D` with `|D(a, b)| ≤ P |a| |b|` for `a, b ⊥ X`, `|D(a, X)| ≤ Q₁ |a|` for `a ⊥ X` and
`|D(X, b)| ≤ Q₂ |b|` is bounded by `P + (Q₁ + Q₂) / √c₀` (`bilinear_split_bound`).

This is the passage from the components tangent and normal to the levels of the potential to
the full norm, for the bound `sup |D(L_U g)| ≤ O(r^(-9/16))` in the proof of Proposition 3.2 of
[Brendle, arXiv 1202.1264](https://arxiv.org/abs/1202.1264).
-/

set_option autoImplicit false
noncomputable section
open Bundle Manifold Set Filter
open scoped Manifold ContDiff Topology BigOperators
set_option backward.isDefEq.respectTransparency false
set_option maxHeartbeats 1600000

namespace BryantVerification.LevelLift
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Operator
open DifferentialGeometry.Geometry.Curvature DifferentialGeometry.Geometry.Connection
open DifferentialGeometry.Analysis.ODE DifferentialGeometry.Topology.Morse
open DifferentialGeometry.PDE.DeTurck DifferentialGeometry.PDE.RicciFlow.Pullback
open DifferentialGeometry.PDE.RicciFlow
open DifferentialGeometry.CheegerGromovCompactness DifferentialGeometry.Tensor0SBundle
open DifferentialGeometry.Tensor.RSTensor DifferentialGeometry.Geometry.Tensor
open BryantVerification.UpstreamAdapter BryantVerification.Symmetry BryantVerification.Killing
open BryantVerification.Roundness BryantVerification.LevelGeometry BryantVerification.MetricLimit
open BryantVerification.TensorPullback
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace

variable {M : Type*} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M]

/-! ### The orthogonal splitting -/

omit [T2Space M] in
/-- **The orthogonal splitting of a vector along a vector of length at least `√c₀`.** -/
theorem exists_orthogonal_split (g : SmoothRiemannianMetric (model 3) M) (x : M)
    (X v : TangentSpace (model 3) x) {c₀ : ℝ} (hc₀ : 0 < c₀) (hN : c₀ ≤ g.inner x X X) :
    ∃ (α : ℝ) (vT : TangentSpace (model 3) x), v = vT + α • X ∧ g.inner x vT X = 0 ∧
      Real.sqrt (g.inner x vT vT) ≤ Real.sqrt (g.inner x v v) ∧
      |α| * Real.sqrt c₀ ≤ Real.sqrt (g.inner x v v) := by
  have hNpos : 0 < g.inner x X X := lt_of_lt_of_le hc₀ hN
  refine ⟨g.inner x v X / g.inner x X X, v - (g.inner x v X / g.inner x X X) • X,
    (sub_add_cancel v _).symm, ?_, ?_, ?_⟩
  · simp only [map_sub, map_smul, sub_apply, smul_apply, smul_eq_mul]
    field_simp
    ring
  · refine Real.sqrt_le_sqrt ?_
    have hexp : g.inner x (v - (g.inner x v X / g.inner x X X) • X)
        (v - (g.inner x v X / g.inner x X X) • X) =
        g.inner x v v - (g.inner x v X) ^ 2 / g.inner x X X := by
      simp only [map_sub, map_smul, sub_apply, smul_apply, smul_eq_mul]
      rw [g.symm x X v]
      field_simp
      ring
    rw [hexp]
    have : 0 ≤ (g.inner x v X) ^ 2 / g.inner x X X := by positivity
    linarith
  · have hcs := abs_metric_inner_le g x v X
    have hsN : Real.sqrt c₀ ≤ Real.sqrt (g.inner x X X) := Real.sqrt_le_sqrt hN
    have hsNpos : 0 < Real.sqrt (g.inner x X X) := Real.sqrt_pos.mpr hNpos
    have hsq : Real.sqrt (g.inner x X X) * Real.sqrt (g.inner x X X) = g.inner x X X :=
      Real.mul_self_sqrt hNpos.le
    rw [abs_div, abs_of_pos hNpos]
    have h1 : |g.inner x v X| / g.inner x X X * Real.sqrt c₀ ≤
        |g.inner x v X| / g.inner x X X * Real.sqrt (g.inner x X X) :=
      mul_le_mul_of_nonneg_left hsN (by positivity)
    have h2 : |g.inner x v X| / g.inner x X X * Real.sqrt (g.inner x X X) =
        |g.inner x v X| / Real.sqrt (g.inner x X X) := by
      rw [div_mul_eq_mul_div, div_eq_div_iff hNpos.ne' hsNpos.ne', mul_assoc, hsq]
    rw [h2] at h1
    refine h1.trans ?_
    rw [div_le_iff₀ hsNpos]
    exact hcs

/-! ### Slots of a trilinear form -/

omit [T2Space M] in
theorem vec3_first_split {x : M} (T : Tensor0SSpace 3 (model 3) x)
    (u w b e : TangentSpace (model 3) x) (c : ℝ) :
    T (vec3 (u + c • w) b e) = T (vec3 u b e) + c * T (vec3 w b e) := by
  have hupd : ∀ z : TangentSpace (model 3) x,
      Function.update (vec3 u b e) 0 z = vec3 z b e := by
    intro z
    funext i
    fin_cases i <;> simp [vec3, Function.update]
  have h1 := T.map_update_add (vec3 u b e) 0 u (c • w)
  have h2 := T.map_update_smul (vec3 u b e) 0 c w
  rw [hupd, hupd, hupd] at h1
  rw [hupd, hupd, smul_eq_mul] at h2
  rw [h1, h2]

omit [T2Space M] in
theorem vec3_second_split {x : M} (T : Tensor0SSpace 3 (model 3) x)
    (a u w e : TangentSpace (model 3) x) (c : ℝ) :
    T (vec3 a (u + c • w) e) = T (vec3 a u e) + c * T (vec3 a w e) := by
  have hupd : ∀ z : TangentSpace (model 3) x,
      Function.update (vec3 a u e) 1 z = vec3 a z e := by
    intro z
    funext i
    fin_cases i <;> simp [vec3, Function.update]
  have h1 := T.map_update_add (vec3 a u e) 1 u (c • w)
  have h2 := T.map_update_smul (vec3 a u e) 1 c w
  rw [hupd, hupd, hupd] at h1
  rw [hupd, hupd, smul_eq_mul] at h2
  rw [h1, h2]

omit [T2Space M] in
theorem vec3_third_split {x : M} (T : Tensor0SSpace 3 (model 3) x)
    (a b u w : TangentSpace (model 3) x) (c : ℝ) :
    T (vec3 a b (u + c • w)) = T (vec3 a b u) + c * T (vec3 a b w) := by
  have hupd : ∀ z : TangentSpace (model 3) x,
      Function.update (vec3 a b u) 2 z = vec3 a b z := by
    intro z
    funext i
    fin_cases i <;> simp [vec3, Function.update]
  have h1 := T.map_update_add (vec3 a b u) 2 u (c • w)
  have h2 := T.map_update_smul (vec3 a b u) 2 c w
  rw [hupd, hupd, hupd] at h1
  rw [hupd, hupd, smul_eq_mul] at h2
  rw [h1, h2]

/-! ### The bounds -/

omit [T2Space M] in
/-- **A trilinear form from its components along a vector.** -/
theorem trilinear_split_bound (g : SmoothRiemannianMetric (model 3) M) (x : M)
    (T : Tensor0SSpace 3 (model 3) x) (X : TangentSpace (model 3) x) {c₀ P Q : ℝ}
    (hc₀ : 0 < c₀) (hN : c₀ ≤ g.inner x X X) (hP : 0 ≤ P) (hQ : 0 ≤ Q)
    (hT : ∀ a b e : TangentSpace (model 3) x, g.inner x a X = 0 → g.inner x b X = 0 →
      g.inner x e X = 0 → |T (vec3 a b e)| ≤
        P * (Real.sqrt (g.inner x a a) * Real.sqrt (g.inner x b b) * Real.sqrt (g.inner x e e)))
    (h1 : ∀ a e : TangentSpace (model 3) x, |T (vec3 a X e)| ≤
      Q * (Real.sqrt (g.inner x a a) * Real.sqrt (g.inner x e e)))
    (h2 : ∀ a e : TangentSpace (model 3) x, |T (vec3 a e X)| ≤
      Q * (Real.sqrt (g.inner x a a) * Real.sqrt (g.inner x e e)))
    (h3 : ∀ a e : TangentSpace (model 3) x, |T (vec3 X a e)| ≤
      Q * (Real.sqrt (g.inner x a a) * Real.sqrt (g.inner x e e)))
    (a b e : TangentSpace (model 3) x) :
    |T (vec3 a b e)| ≤ (P + 3 * Q / Real.sqrt c₀) *
      (Real.sqrt (g.inner x a a) * Real.sqrt (g.inner x b b) * Real.sqrt (g.inner x e e)) := by
  obtain ⟨α, aT, ha, haX, hna, hα⟩ := exists_orthogonal_split g x X a hc₀ hN
  obtain ⟨β, bT, hb, hbX, hnb, hβ⟩ := exists_orthogonal_split g x X b hc₀ hN
  obtain ⟨ε, eT, he, heX, hne, hε⟩ := exists_orthogonal_split g x X e hc₀ hN
  have hs0 : 0 < Real.sqrt c₀ := Real.sqrt_pos.mpr hc₀
  set A := Real.sqrt (g.inner x a a) with hA
  set B := Real.sqrt (g.inner x b b) with hB
  set E := Real.sqrt (g.inner x e e) with hE
  have hA0 : 0 ≤ A := Real.sqrt_nonneg _
  have hB0 : 0 ≤ B := Real.sqrt_nonneg _
  have hE0 : 0 ≤ E := Real.sqrt_nonneg _
  have hα' : |α| ≤ A / Real.sqrt c₀ := (le_div_iff₀ hs0).mpr hα
  have hβ' : |β| ≤ B / Real.sqrt c₀ := (le_div_iff₀ hs0).mpr hβ
  have hε' : |ε| ≤ E / Real.sqrt c₀ := (le_div_iff₀ hs0).mpr hε
  have e1 := vec3_second_split T a bT X e β
  rw [← hb] at e1
  have e2 := vec3_third_split T a bT eT X ε
  rw [← he] at e2
  have e3 := vec3_first_split T aT X bT eT α
  rw [← ha] at e3
  rw [e1, e2, e3]
  have t0 := (hT aT bT eT haX hbX heX).trans (mul_le_mul_of_nonneg_left
    (mul_le_mul (mul_le_mul hna hnb (Real.sqrt_nonneg _) hA0) hne (Real.sqrt_nonneg _)
      (mul_nonneg hA0 hB0)) hP)
  have t1 : |α * T (vec3 X bT eT)| ≤ A / Real.sqrt c₀ * (Q * (B * E)) := by
    rw [abs_mul]
    exact mul_le_mul hα' ((h3 bT eT).trans (mul_le_mul_of_nonneg_left
      (mul_le_mul hnb hne (Real.sqrt_nonneg _) hB0) hQ)) (abs_nonneg _) (by positivity)
  have t2 : |ε * T (vec3 a bT X)| ≤ E / Real.sqrt c₀ * (Q * (A * B)) := by
    rw [abs_mul]
    exact mul_le_mul hε' ((h2 a bT).trans (mul_le_mul_of_nonneg_left
      (mul_le_mul_of_nonneg_left hnb hA0) hQ)) (abs_nonneg _) (by positivity)
  have t3 : |β * T (vec3 a X e)| ≤ B / Real.sqrt c₀ * (Q * (A * E)) := by
    rw [abs_mul]
    exact mul_le_mul hβ' (h1 a e) (abs_nonneg _) (by positivity)
  refine (abs_add_le _ _).trans ((add_le_add ((abs_add_le _ _).trans
    (add_le_add ((abs_add_le _ _).trans (add_le_add t0 t1)) t2)) t3).trans_eq ?_)
  field_simp
  ring

omit [T2Space M] in
/-- **A bilinear form from its components along a vector.** -/
theorem bilinear_split_bound (g : SmoothRiemannianMetric (model 3) M) (x : M)
    (D : TangentSpace (model 3) x → TangentSpace (model 3) x → ℝ)
    (hD1 : ∀ (u w b : TangentSpace (model 3) x) (c : ℝ), D (u + c • w) b = D u b + c * D w b)
    (hD2 : ∀ (a u w : TangentSpace (model 3) x) (c : ℝ), D a (u + c • w) = D a u + c * D a w)
    (X : TangentSpace (model 3) x) {c₀ P Q₁ Q₂ : ℝ}
    (hc₀ : 0 < c₀) (hN : c₀ ≤ g.inner x X X) (hP : 0 ≤ P) (hQ₁ : 0 ≤ Q₁)
    (hT : ∀ a b : TangentSpace (model 3) x, g.inner x a X = 0 → g.inner x b X = 0 →
      |D a b| ≤ P * (Real.sqrt (g.inner x a a) * Real.sqrt (g.inner x b b)))
    (h1 : ∀ a : TangentSpace (model 3) x, g.inner x a X = 0 →
      |D a X| ≤ Q₁ * Real.sqrt (g.inner x a a))
    (h2 : ∀ b : TangentSpace (model 3) x, |D X b| ≤ Q₂ * Real.sqrt (g.inner x b b))
    (a b : TangentSpace (model 3) x) :
    |D a b| ≤ (P + (Q₁ + Q₂) / Real.sqrt c₀) *
      (Real.sqrt (g.inner x a a) * Real.sqrt (g.inner x b b)) := by
  obtain ⟨α, aT, ha, haX, hna, hα⟩ := exists_orthogonal_split g x X a hc₀ hN
  obtain ⟨β, bT, hb, hbX, hnb, hβ⟩ := exists_orthogonal_split g x X b hc₀ hN
  have hs0 : 0 < Real.sqrt c₀ := Real.sqrt_pos.mpr hc₀
  set A := Real.sqrt (g.inner x a a) with hA
  set B := Real.sqrt (g.inner x b b) with hB
  have hA0 : 0 ≤ A := Real.sqrt_nonneg _
  have hB0 : 0 ≤ B := Real.sqrt_nonneg _
  have hα' : |α| ≤ A / Real.sqrt c₀ := (le_div_iff₀ hs0).mpr hα
  have hβ' : |β| ≤ B / Real.sqrt c₀ := (le_div_iff₀ hs0).mpr hβ
  have e1 := hD1 aT X b α
  rw [← ha] at e1
  have e2 := hD2 aT bT X β
  rw [← hb] at e2
  rw [e1, e2]
  have t0 := (hT aT bT haX hbX).trans (mul_le_mul_of_nonneg_left
    (mul_le_mul hna hnb (Real.sqrt_nonneg _) hA0) hP)
  have t1 : |β * D aT X| ≤ B / Real.sqrt c₀ * (Q₁ * A) := by
    rw [abs_mul]
    exact mul_le_mul hβ' ((h1 aT haX).trans (mul_le_mul_of_nonneg_left hna hQ₁))
      (abs_nonneg _) (by positivity)
  have t2 : |α * D X b| ≤ A / Real.sqrt c₀ * (Q₂ * B) := by
    rw [abs_mul]
    exact mul_le_mul hα' (h2 b) (abs_nonneg _) (by positivity)
  refine (abs_add_le _ _).trans ((add_le_add ((abs_add_le _ _).trans (add_le_add t0 t1))
    t2).trans_eq ?_)
  field_simp
  ring

end BryantVerification.LevelLift
