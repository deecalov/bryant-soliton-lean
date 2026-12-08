import BryantSymmetry.SphereWeakForm

/-! The window estimate for a weak solution on a window that ends before time zero.

The split equations `∂ₛW = (ΔW + W)/(2(1-s))`, `∂ₛu = Δu/(2(1-s))` are autonomous in the
logarithmic time, so they are invariant under the affine changes of time
`s ↦ 1 - κ(1-s)`, `κ > 0`, which fix the singular time `1`.

* `WeakSphereVectorHeat.reparam`, `WeakSphereScalarHeat.reparam`: a weak solution on
  `(1-κ(1-a), 1-κ(1-b))` composed with the change of time is a weak solution on `(a, b)`.
* `weak_cylinder_limit_window_estimate_le`: the window estimate of
  `weak_cylinder_limit_window_estimate` for a weak solution on `(1-λ, c)` with `c ≤ 0`,
  `1 - c < λ`: on `[1-λ/2, c)` the field is within `L·B·(1-s)/λ` of a multiple of the axial
  field, the tangential part being weighted by `1/(1-c)`
  (`weak_cylinder_limit_window_estimate_le'`: without the weight, with the constant
  `(1-c)·L`). The finite covers by charts give weak solutions on such windows. -/
noncomputable section
open Bundle Manifold Set Filter MeasureTheory
open scoped Manifold ContDiff Topology RealInnerProductSpace InnerProductSpace
namespace BryantVerification.CylinderVector
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Tensor0SBundle
open DifferentialGeometry.Geometry.Connection DifferentialGeometry.Geometry.Metric
open DifferentialGeometry.Geometry.Operator
open DifferentialGeometry.Analysis.Elliptic DifferentialGeometry.Integral.L2
open DifferentialGeometry.Analysis.Spectral
open DifferentialGeometry.Analysis.HeatEquation DifferentialGeometry.Analysis.Laplacian
open DifferentialGeometry.Integral.Measure
open DifferentialGeometry.PDE.RicciFlow.Perelman.KappaSolutions
open BryantVerification.Angular BryantVerification.CylinderHeat BryantVerification.ParabolicLp

set_option maxHeartbeats 2000000
set_option backward.isDefEq.respectTransparency false
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace
private local instance : Fact (Module.finrank ℝ (EuclideanSpace ℝ (Fin 3)) = 2+1) := ⟨by simp⟩
private local instance : MeasurableSpace SpatialNeckSphere := borel SpatialNeckSphere
private local instance : BorelSpace SpatialNeckSphere := ⟨rfl⟩
private local instance : ∀ y : SpatialNeckSphere, NormedAddCommGroup (TangentSpace (𝓡 2) y) :=
  fun _ => inferInstanceAs (NormedAddCommGroup (EuclideanSpace ℝ (Fin 2)))
private local instance : ∀ y : SpatialNeckSphere, NormedSpace ℝ (TangentSpace (𝓡 2) y) :=
  fun _ => inferInstanceAs (NormedSpace ℝ (EuclideanSpace ℝ (Fin 2)))

/-! ### The affine change of time -/

/-- An integral over time under the change `s ↦ 1 - κ(1-s)`. -/
theorem integral_comp_affine_time {κ : ℝ} (hκ : 0 < κ) (F : ℝ → ℝ) :
    ∫ s, F (1-κ*(1-s)) = κ⁻¹ * ∫ s, F s := by
  have h1 : (fun s : ℝ => F (1-κ*(1-s))) = fun s => F (κ*s + (1-κ)) := by
    funext s
    congr 1
    ring
  have h2 := Measure.integral_comp_mul_left (fun y => F (y + (1-κ))) κ
  beta_reduce at h2
  have h3 := integral_add_right_eq_self (μ := (volume : Measure ℝ)) (fun y => F y) (1-κ)
  rw [h1, h2, h3, abs_of_pos (inv_pos.mpr hκ), smul_eq_mul]

/-- The change of time maps a window onto a window. -/
theorem affine_time_mem {κ : ℝ} (hκ : 0 < κ) {a b s : ℝ} (hs : s ∈ Ioo a b) :
    1-κ*(1-s) ∈ Ioo (1-κ*(1-a)) (1-κ*(1-b)) :=
  ⟨by nlinarith [hs.1], by nlinarith [hs.2]⟩

/-- **A weak identity in the new time.** An identity of the form
`∫ P χ' = -∫ PL/(2(1-s)) χ` for the test functions supported in `(1-κ(1-a), 1-κ(1-b))` gives
the same identity for `P`, `PL` composed with the change of time and the test functions
supported in `(a, b)`. -/
theorem weak_identity_reparam {κ : ℝ} (hκ : 0 < κ) {a b : ℝ} {P PL : ℝ → ℝ}
    (h : ∀ χ : ℝ → ℝ, ContDiff ℝ ∞ χ → HasCompactSupport χ →
      tsupport χ ⊆ Ioo (1-κ*(1-a)) (1-κ*(1-b)) →
      ∫ s, P s * deriv χ s = -∫ s, PL s / (2*(1-s)) * χ s)
    (χ : ℝ → ℝ) (hχ : ContDiff ℝ ∞ χ) (hc : HasCompactSupport χ) (hs : tsupport χ ⊆ Ioo a b) :
    ∫ s, P (1-κ*(1-s)) * deriv χ s = -∫ s, PL (1-κ*(1-s)) / (2*(1-s)) * χ s := by
  have hκ0 : κ ≠ 0 := hκ.ne'
  have hτσ : ∀ s : ℝ, 1-(1-(1-κ*(1-s)))/κ = s := fun s => by
    field_simp
    ring
  have hστ : ∀ s : ℝ, 1-κ*(1-(1-(1-s)/κ)) = s := fun s => by
    field_simp
    ring
  -- the test function in the old time
  have hχ' : ContDiff ℝ ∞ (fun s => χ (1-(1-s)/κ)) :=
    hχ.comp (contDiff_const.sub ((contDiff_const.sub contDiff_id).div_const κ))
  have hderiv : ∀ s, deriv (fun s => χ (1-(1-s)/κ)) s = deriv χ (1-(1-s)/κ) * κ⁻¹ := by
    intro s
    have h1 : HasDerivAt (fun s : ℝ => 1-(1-s)/κ) κ⁻¹ s := by
      have h0 := (((hasDerivAt_id s).const_sub 1).div_const κ).const_sub 1
      have e : -(-1/κ) = κ⁻¹ := by ring
      rw [e] at h0
      exact h0
    exact ((hχ.differentiable (by simp) (1-(1-s)/κ)).hasDerivAt.comp s h1).deriv
  have hzero : ∀ s, s ∉ (fun r : ℝ => 1-κ*(1-r)) '' tsupport χ → χ (1-(1-s)/κ) = 0 := by
    intro s hsn
    refine image_eq_zero_of_notMem_tsupport (fun hmem => hsn ⟨1-(1-s)/κ, hmem, hστ s⟩)
  have hKc : IsCompact ((fun r : ℝ => 1-κ*(1-r)) '' tsupport χ) :=
    hc.isCompact.image (by fun_prop)
  have hc' : HasCompactSupport (fun s => χ (1-(1-s)/κ)) := HasCompactSupport.intro hKc hzero
  have hs' : tsupport (fun s => χ (1-(1-s)/κ)) ⊆ Ioo (1-κ*(1-a)) (1-κ*(1-b)) := by
    have hsub : tsupport (fun s => χ (1-(1-s)/κ)) ⊆ (fun r : ℝ => 1-κ*(1-r)) '' tsupport χ := by
      refine closure_minimal (fun s hsupp => ?_) hKc.isClosed
      by_contra hn
      exact hsupp (hzero s hn)
    refine hsub.trans ?_
    rintro _ ⟨r, hr, rfl⟩
    exact affine_time_mem hκ (hs hr)
  have hmain := h _ hχ' hc' hs'
  -- both sides in the new time
  have hL : ∫ s, P (1-κ*(1-s)) * deriv χ s =
      ∫ s, P s * deriv (fun s => χ (1-(1-s)/κ)) s := by
    have e1 : (fun s => P (1-κ*(1-s)) * deriv χ s) =
        fun s => (fun r => κ * (P r * deriv (fun s => χ (1-(1-s)/κ)) r)) (1-κ*(1-s)) := by
      funext s
      change P (1-κ*(1-s)) * deriv χ s =
        κ * (P (1-κ*(1-s)) * deriv (fun s => χ (1-(1-s)/κ)) (1-κ*(1-s)))
      rw [hderiv, hτσ]
      field_simp
    rw [e1]
    refine (integral_comp_affine_time hκ
      (fun r => κ * (P r * deriv (fun s => χ (1-(1-s)/κ)) r))).trans ?_
    rw [integral_const_mul, ← mul_assoc, inv_mul_cancel₀ hκ0, one_mul]
  have hR : ∫ s, PL (1-κ*(1-s)) / (2*(1-s)) * χ s =
      ∫ s, PL s / (2*(1-s)) * χ (1-(1-s)/κ) := by
    have e1 : (fun s => PL (1-κ*(1-s)) / (2*(1-s)) * χ s) =
        fun s => (fun r => κ * (PL r / (2*(1-r)) * χ (1-(1-r)/κ))) (1-κ*(1-s)) := by
      funext s
      change PL (1-κ*(1-s)) / (2*(1-s)) * χ s =
        κ * (PL (1-κ*(1-s)) / (2*(1-(1-κ*(1-s)))) * χ (1-(1-(1-κ*(1-s)))/κ))
      rw [hτσ]
      have e2 : 2*(1-(1-κ*(1-s))) = κ*(2*(1-s)) := by ring
      rw [e2, ← mul_assoc, mul_div_assoc', mul_div_mul_left _ _ hκ0]
    rw [e1]
    refine (integral_comp_affine_time hκ
      (fun r => κ * (PL r / (2*(1-r)) * χ (1-(1-r)/κ)))).trans ?_
    rw [integral_const_mul, ← mul_assoc, inv_mul_cancel₀ hκ0, one_mul]
  rw [hL, hR]
  exact hmain

/-! ### Weak solutions in the new time -/

/-- A weak solution of the tangential equation composed with the change of time. -/
theorem WeakSphereVectorHeat.reparam {κ : ℝ} (hκ : 0 < κ) {a b : ℝ} {W : ℝ → RoughSphereVector}
    (hW : WeakSphereVectorHeat (1-κ*(1-a)) (1-κ*(1-b)) W) :
    WeakSphereVectorHeat a b (fun s => W (1-κ*(1-s))) where
  continuous := fun s hs => hW.continuous _ (affine_time_mem hκ hs)
  pairing_continuous := fun Y =>
    (hW.pairing_continuous Y).comp (f := fun s : ℝ => 1-κ*(1-s)) (by fun_prop)
      (fun s hs => affine_time_mem hκ hs)
  weak := fun Y χ hχ hc hs =>
    weak_identity_reparam hκ
      (P := fun s => ∫ x, roundAngularMetric.inner x (W s x) (Y x)
        ∂(riemannianVolumeMeasure (I := 𝓡 2) (M := SpatialNeckSphere) roundAngularMetric))
      (PL := fun s => ∫ x, roundAngularMetric.inner x (W s x)
          (rawBundleConnLap roundAngularMetric (LeviCivita roundAngularMetric) Y x + Y x)
        ∂(riemannianVolumeMeasure (I := 𝓡 2) (M := SpatialNeckSphere) roundAngularMetric))
      (fun χ' hχ' hc' hs' => hW.weak Y χ' hχ' hc' hs') χ hχ hc hs

/-- A weak solution of the scalar equation composed with the change of time. -/
theorem WeakSphereScalarHeat.reparam {κ : ℝ} (hκ : 0 < κ) {a b : ℝ}
    {u : ℝ → SpatialNeckSphere → ℝ}
    (hu : WeakSphereScalarHeat (1-κ*(1-a)) (1-κ*(1-b)) u) :
    WeakSphereScalarHeat a b (fun s => u (1-κ*(1-s))) where
  continuous := fun s hs => hu.continuous _ (affine_time_mem hκ hs)
  pairing_continuous := fun φ =>
    (hu.pairing_continuous φ).comp (f := fun s : ℝ => 1-κ*(1-s)) (by fun_prop)
      (fun s hs => affine_time_mem hκ hs)
  weak := fun φ χ hχ hc hs =>
    weak_identity_reparam hκ
      (P := fun s => ∫ x, u s x * φ.toFun x
        ∂(riemannianVolumeMeasure (I := 𝓡 2) (M := SpatialNeckSphere)
          (roundMetric (E := EuclideanSpace ℝ (Fin 3)) (n := 2))))
      (PL := fun s => ∫ x, u s x * φ.laplacian.toFun x
        ∂(riemannianVolumeMeasure (I := 𝓡 2) (M := SpatialNeckSphere)
          (roundMetric (E := EuclideanSpace ℝ (Fin 3)) (n := 2))))
      (fun χ' hχ' hc' hs' => hu.weak φ χ' hχ' hc' hs') χ hχ hc hs

/-! ### The window estimate on a window ending before time zero -/

/-- **The cylinder estimate for a weak solution on a window `(1-λ, c)`, `c ≤ 0`.** With
`2(1-s)|W|² + u² ≤ B` on the window, on `[1-λ/2, c)` the field is within `L·B·(1-s)/λ`
(squared norm, the tangential part weighted by `1/(1-c)`) of a multiple of the axial field.
The constant `L` is that of `weak_cylinder_limit_window_estimate`. -/
theorem weak_cylinder_limit_window_estimate_le :
    ∃ L : ℝ, 0 ≤ L ∧ ∀ {lam c : ℝ} (_ : c ≤ 0) (_ : 1 - c < lam) (W : ℝ → RoughSphereVector)
      (u : ℝ → SpatialNeckSphere → ℝ),
      WeakSphereVectorHeat (1-lam) c W → WeakSphereScalarHeat (1-lam) c u →
      ∀ {B : ℝ}, 0 ≤ B →
      (∀ s ∈ Ioo (1-lam) c, ∀ y,
        2*(1-s)*roundAngularMetric.inner y (W s y) (W s y) + (u s y)^2 ≤ B) →
      ∀ s ∈ Ico (1-lam/2) c, ∃ c₀ : ℝ, ∀ y,
        2*(1-s)/(1-c)*roundAngularMetric.inner y (W s y) (W s y) + (u s y - c₀)^2 ≤
          L*B*((1-s)/lam) := by
  obtain ⟨L, hL, H⟩ := weak_cylinder_limit_window_estimate
  refine ⟨L, hL, ?_⟩
  intro lam c hc hlam W u hW hu B hB hbound s hs
  have hκ : 0 < 1-c := by linarith
  have hκ0 : (1-c) ≠ 0 := hκ.ne'
  have hlam' : 1 < lam/(1-c) := by rwa [lt_div_iff₀ hκ, one_mul]
  have e1 : 1-(1-c)*(1-(1-lam/(1-c))) = 1-lam := by
    field_simp
    ring
  have e2 : 1-(1-c)*(1-0) = c := by ring
  have hW' : WeakSphereVectorHeat (1-lam/(1-c)) 0 (fun s => W (1-(1-c)*(1-s))) := by
    apply WeakSphereVectorHeat.reparam hκ
    rw [e1, e2]
    exact hW
  have hu' : WeakSphereScalarHeat (1-lam/(1-c)) 0 (fun s => u (1-(1-c)*(1-s))) := by
    apply WeakSphereScalarHeat.reparam hκ
    rw [e1, e2]
    exact hu
  -- the bound in the new time
  have hbound' : ∀ r ∈ Ioo (1-lam/(1-c)) 0, ∀ y,
      2*(1-r)*roundAngularMetric.inner y (W (1-(1-c)*(1-r)) y) (W (1-(1-c)*(1-r)) y) +
        (u (1-(1-c)*(1-r)) y)^2 ≤ B := by
    intro r hr y
    have hmem : 1-(1-c)*(1-r) ∈ Ioo (1-lam) c := by
      have h1 := affine_time_mem hκ hr
      rwa [e1, e2] at h1
    have hb := hbound _ hmem y
    have hI := metric_inner_self_nonneg roundAngularMetric y (W (1-(1-c)*(1-r)) y)
    have h1r : 0 < 1-r := by linarith [hr.2]
    have e3 : 1-(1-(1-c)*(1-r)) = (1-c)*(1-r) := by ring
    rw [e3] at hb
    have hle : 2*(1-r)*roundAngularMetric.inner y (W (1-(1-c)*(1-r)) y) (W (1-(1-c)*(1-r)) y) ≤
        2*((1-c)*(1-r))*roundAngularMetric.inner y (W (1-(1-c)*(1-r)) y)
          (W (1-(1-c)*(1-r)) y) := by
      apply mul_le_mul_of_nonneg_right _ hI
      nlinarith
    linarith
  -- the time of the estimate
  have hs' : 1-(1-s)/(1-c) ∈ Ico (1-(lam/(1-c))/2) 0 := by
    refine ⟨?_, ?_⟩
    · have h1 : (1-s)/(1-c) ≤ (lam/(1-c))/2 := by
        rw [div_div, div_le_div_iff₀ hκ (by positivity)]
        nlinarith [hs.1]
      linarith
    · have h1 : 1 < (1-s)/(1-c) := by
        rw [lt_div_iff₀ hκ, one_mul]
        linarith [hs.2]
      linarith
  obtain ⟨c₀, hc₀⟩ := H hlam' (fun s => W (1-(1-c)*(1-s))) (fun s => u (1-(1-c)*(1-s)))
    hW' hu' hB hbound' (1-(1-s)/(1-c)) hs'
  refine ⟨c₀, fun y => ?_⟩
  have h := hc₀ y
  have e4 : 1-(1-c)*(1-(1-(1-s)/(1-c))) = s := by
    field_simp
    ring
  beta_reduce at h
  rw [e4] at h
  have e5 : 2*(1-(1-(1-s)/(1-c))) = 2*(1-s)/(1-c) := by ring
  have e6 : (1-(1-(1-s)/(1-c)))/(lam/(1-c)) = (1-s)/lam := by
    have hl0 : lam ≠ 0 := by linarith
    field_simp
    ring
  rw [e5, e6] at h
  exact h

/-- The estimate of `weak_cylinder_limit_window_estimate_le` without the weight on the
tangential part, with the constant `(1-c)·L`. -/
theorem weak_cylinder_limit_window_estimate_le' :
    ∃ L : ℝ, 0 ≤ L ∧ ∀ {lam c : ℝ} (_ : c ≤ 0) (_ : 1 - c < lam) (W : ℝ → RoughSphereVector)
      (u : ℝ → SpatialNeckSphere → ℝ),
      WeakSphereVectorHeat (1-lam) c W → WeakSphereScalarHeat (1-lam) c u →
      ∀ {B : ℝ}, 0 ≤ B →
      (∀ s ∈ Ioo (1-lam) c, ∀ y,
        2*(1-s)*roundAngularMetric.inner y (W s y) (W s y) + (u s y)^2 ≤ B) →
      ∀ s ∈ Ico (1-lam/2) c, ∃ c₀ : ℝ, ∀ y,
        2*(1-s)*roundAngularMetric.inner y (W s y) (W s y) + (u s y - c₀)^2 ≤
          (1-c)*L*B*((1-s)/lam) := by
  obtain ⟨L, hL, H⟩ := weak_cylinder_limit_window_estimate_le
  refine ⟨L, hL, ?_⟩
  intro lam c hc hlam W u hW hu B hB hbound s hs
  obtain ⟨c₀, hc₀⟩ := H hc hlam W u hW hu hB hbound s hs
  refine ⟨c₀, fun y => ?_⟩
  have h := hc₀ y
  have hκ : 1 ≤ 1-c := by linarith
  have hκ0 : (1-c) ≠ 0 := by linarith
  have hI := metric_inner_self_nonneg roundAngularMetric y (W s y)
  have hsq := sq_nonneg (u s y - c₀)
  have e1 : 2*(1-s)*roundAngularMetric.inner y (W s y) (W s y) =
      (1-c)*(2*(1-s)/(1-c)*roundAngularMetric.inner y (W s y) (W s y)) := by
    field_simp
  have h2 : (u s y - c₀)^2 ≤ (1-c)*(u s y - c₀)^2 := by nlinarith
  have h3 : (1-c)*(2*(1-s)/(1-c)*roundAngularMetric.inner y (W s y) (W s y) +
      (u s y - c₀)^2) ≤ (1-c)*(L*B*((1-s)/lam)) :=
    mul_le_mul_of_nonneg_left h (by linarith)
  rw [e1]
  have e2 : (1-c)*L*B*((1-s)/lam) = (1-c)*(L*B*((1-s)/lam)) := by ring
  rw [e2]
  linarith

/-! ### The constant -/

/-- The constant of the window estimate for weak solutions. -/
def weakWindowConstant : ℝ := Classical.choose weak_cylinder_limit_window_estimate_le'

theorem weakWindowConstant_nonneg : 0 ≤ weakWindowConstant :=
  (Classical.choose_spec weak_cylinder_limit_window_estimate_le').1

/-- **The window estimate with its constant named**: a weak solution `(W, u)` on `(1-λ, c)`,
`c ≤ 0`, `1 - c < λ`, with `2(1-s)|W|² + u² ≤ B` there, is on `[1-λ/2, c)` within
`(1-c)·weakWindowConstant·B·(1-s)/λ` of a multiple of the axial field. -/
theorem weakWindowConstant_spec {lam c : ℝ} (hc : c ≤ 0) (hlam : 1 - c < lam)
    (W : ℝ → RoughSphereVector) (u : ℝ → SpatialNeckSphere → ℝ)
    (hW : WeakSphereVectorHeat (1-lam) c W) (hu : WeakSphereScalarHeat (1-lam) c u)
    {B : ℝ} (hB : 0 ≤ B)
    (hbound : ∀ s ∈ Ioo (1-lam) c, ∀ y,
      2*(1-s)*roundAngularMetric.inner y (W s y) (W s y) + (u s y)^2 ≤ B) :
    ∀ s ∈ Ico (1-lam/2) c, ∃ c₀ : ℝ, ∀ y,
      2*(1-s)*roundAngularMetric.inner y (W s y) (W s y) + (u s y - c₀)^2 ≤
        (1-c)*weakWindowConstant*B*((1-s)/lam) :=
  (Classical.choose_spec weak_cylinder_limit_window_estimate_le').2 hc hlam W u hW hu hB hbound

end BryantVerification.CylinderVector
