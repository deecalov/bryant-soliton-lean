import BryantSymmetry.WeakScalarWindow

/-! The weak form of the split cylinder equations on the round sphere, and the window
estimate for a weak solution.

On the shrinking cylinder `2(1-s)·round + dz²` a field independent of `z` splits into a
tangent field `W` of the sphere and a function `u`, and the vector heat equation splits into
`∂ₛW = (ΔW + W)/(2(1-s))` and `∂ₛu = Δu/(2(1-s))`. This module states both equations in the
weak form on the sphere — tested against a smooth field (function) of the sphere times a
smooth compactly supported function of time — and proves the window estimate from them.

* `WeakSphereVectorHeat`, `WeakSphereScalarHeat`: the weak forms. Nothing is assumed about
  derivatives of `W` and `u`; they are continuous in the sense of pairings. For a jointly
  continuous field the continuity fields are automatic (`of_joint`), so only the weak
  identity (`SphereVectorWeakIdentity`, `SphereScalarWeakIdentity`) remains to be supplied.
* Tested against the eigen-fields the weak forms give the weak coefficient equations required
  by `weak_vector_tangential_limit_window` and `weak_scalar_oscillation_limit_window`
  (`eigenField_laplacian`: a smooth eigen-tensor is an eigen-tensor pointwise).
* `weak_cylinder_limit_window_estimate`: a weak solution `(W, u)` on the window `(1-λ, 0)`
  with `|V|² = 2(1-s)|W|² + u² ≤ B` there is, on `[1-λ/2, 0)`, within `L·B·(1-s)/λ` of a
  multiple of the axial field. -/
noncomputable section
open Bundle Manifold Set Filter MeasureTheory
open scoped Manifold ContDiff Topology RealInnerProductSpace InnerProductSpace
namespace BryantVerification.CylinderVector
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Tensor0SBundle
open DifferentialGeometry.Geometry.Connection DifferentialGeometry.Geometry.Metric
open DifferentialGeometry.Geometry.Operator
open DifferentialGeometry.Analysis.Elliptic DifferentialGeometry.Integral.L2
open DifferentialGeometry.Analysis.Spectral
open DifferentialGeometry.Analysis.Parabolic.TensorHeatEquation
open DifferentialGeometry.Analysis.Parabolic.TensorSpectral (eigenvectorSmooth eigenvectorSmooth_toL2
  tensorResolventHilbertEigenbasisSigma tensorResolventHilbertEigenbasisSigma_apply)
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

/-! ### A smooth eigen-tensor is an eigen-tensor pointwise -/

theorem eigen_rawLap_toL2 (g : SmoothRiemannianMetric (𝓡 2) SpatialNeckSphere)
    (i : TensorEigenIdx g 0 1) :
    SmoothCcTensor.toL2 (rawTensorConnLapSmooth g 0 1 (eigenvectorSmooth g 0 1 i)) =
      (-TensorEigenIdx.lambda i) • SmoothCcTensor.toL2 (eigenvectorSmooth g 0 1 i) := by
  have hbi : SmoothCcTensor.toL2 (eigenvectorSmooth g 0 1 i) =
      tensorResolventHilbertEigenbasisSigma (tensorResolventL2_isCompactOperator g 0 1) i := by
    rw [SmoothCcTensor.toL2_apply, tensorResolventHilbertEigenbasisSigma_apply,
      eigenvectorSmooth_toL2]
  apply (tensorResolventHilbertEigenbasisSigma
    (tensorResolventL2_isCompactOperator g 0 1)).repr.injective
  ext j
  simp only [HilbertBasis.repr_apply_apply]
  have h := rawLap_coeff g 1 (tensorResolventL2_isCompactOperator g 0 1)
    (eigenvectorSmooth g 0 1 i) j
  rw [tensorL2Coeff_eq_inner, tensorL2Coeff_eq_inner] at h
  rw [h, real_inner_smul_right, hbi]
  by_cases hji : j = i
  · rw [hji]
  · rw [(tensorResolventHilbertEigenbasisSigma
      (tensorResolventL2_isCompactOperator g 0 1)).orthonormal.2 hji]
    ring

theorem eigen_rawLap_eq (g : SmoothRiemannianMetric (𝓡 2) SpatialNeckSphere)
    (i : TensorEigenIdx g 0 1) :
    rawTensorConnLapSmooth g 0 1 (eigenvectorSmooth g 0 1 i) =
      (-TensorEigenIdx.lambda i) • eigenvectorSmooth g 0 1 i :=
  SmoothCcTensor.smoothCcTensor_eq_of_toL2_eq _ _ ((eigen_rawLap_toL2 g i).trans
    (map_smul (SmoothCcTensor.toL2 (g := g) (r := 0) (s := 1)) (-TensorEigenIdx.lambda i)
      (eigenvectorSmooth g 0 1 i)).symm)

/-- The eigen-field of the rough Laplacian of vector fields, pointwise. -/
theorem eigenField_laplacian (g : SmoothRiemannianMetric (𝓡 2) SpatialNeckSphere)
    (i : TensorEigenIdx g 0 1) (x : SpatialNeckSphere) :
    rawBundleConnLap g (LeviCivita g) (tensorSharp g (eigenvectorSmooth g 0 1 i)) x =
      (-TensorEigenIdx.lambda i) • tensorSharp g (eigenvectorSmooth g 0 1 i) x := by
  rw [← tensorSharp_laplacian, eigen_rawLap_eq, tensorSharp_smul']

/-! ### The weak forms -/

/-- The weak identity of `∂ₛW = (ΔW + W)/(2(1-s))`: tested against a smooth field of the
sphere times a smooth compactly supported function of time. -/
def SphereVectorWeakIdentity (a b : ℝ) (W : ℝ → RoughSphereVector) : Prop :=
  ∀ (Y : SphereVector) (χ : ℝ → ℝ), ContDiff ℝ ∞ χ → HasCompactSupport χ →
    tsupport χ ⊆ Ioo a b →
    ∫ s, (∫ x, roundAngularMetric.inner x (W s x) (Y x)
        ∂(riemannianVolumeMeasure (I := 𝓡 2) (M := SpatialNeckSphere) roundAngularMetric)) *
        deriv χ s =
      -∫ s, (∫ x, roundAngularMetric.inner x (W s x)
          (rawBundleConnLap roundAngularMetric (LeviCivita roundAngularMetric) Y x + Y x)
        ∂(riemannianVolumeMeasure (I := 𝓡 2) (M := SpatialNeckSphere) roundAngularMetric)) /
        (2*(1-s)) * χ s

/-- The weak identity of `∂ₛu = Δu/(2(1-s))`. -/
def SphereScalarWeakIdentity (a b : ℝ) (u : ℝ → SpatialNeckSphere → ℝ) : Prop :=
  ∀ (φ : SmoothScalar (roundMetric (E := EuclideanSpace ℝ (Fin 3)) (n := 2)))
    (χ : ℝ → ℝ), ContDiff ℝ ∞ χ → HasCompactSupport χ → tsupport χ ⊆ Ioo a b →
    ∫ s, (∫ x, u s x * φ.toFun x
        ∂(riemannianVolumeMeasure (I := 𝓡 2) (M := SpatialNeckSphere)
          (roundMetric (E := EuclideanSpace ℝ (Fin 3)) (n := 2)))) * deriv χ s =
      -∫ s, (∫ x, u s x * φ.laplacian.toFun x
        ∂(riemannianVolumeMeasure (I := 𝓡 2) (M := SpatialNeckSphere)
          (roundMetric (E := EuclideanSpace ℝ (Fin 3)) (n := 2)))) / (2*(1-s)) * χ s

/-- The weak form of `∂ₛW = (ΔW + W)/(2(1-s))` on the round sphere over the window `(a, b)`. -/
structure WeakSphereVectorHeat (a b : ℝ) (W : ℝ → RoughSphereVector) : Prop where
  continuous : ∀ s ∈ Ioo a b, WeaklyContinuousField roundAngularMetric (W s)
  pairing_continuous : ∀ Y : SphereVector, ContinuousOn
    (fun s => ∫ x, roundAngularMetric.inner x (W s x) (Y x)
      ∂(riemannianVolumeMeasure (I := 𝓡 2) (M := SpatialNeckSphere) roundAngularMetric))
    (Ioo a b)
  weak : SphereVectorWeakIdentity a b W

/-- The weak form of `∂ₛu = Δu/(2(1-s))` on the round sphere over the window `(a, b)`. -/
structure WeakSphereScalarHeat (a b : ℝ) (u : ℝ → SpatialNeckSphere → ℝ) : Prop where
  continuous : ∀ s ∈ Ioo a b, Continuous (u s)
  pairing_continuous : ∀ φ : SmoothScalar (roundMetric (E := EuclideanSpace ℝ (Fin 3)) (n := 2)),
    ContinuousOn (fun s => ∫ x, u s x * φ.toFun x
      ∂(riemannianVolumeMeasure (I := 𝓡 2) (M := SpatialNeckSphere)
        (roundMetric (E := EuclideanSpace ℝ (Fin 3)) (n := 2)))) (Ioo a b)
  weak : SphereScalarWeakIdentity a b u

/-! ### The continuity fields from joint continuity -/

/-- An integral over the sphere is continuous in a parameter of joint continuity. -/
theorem sphere_integral_continuousOn (g : SmoothRiemannianMetric (𝓡 2) SpatialNeckSphere)
    {a b : ℝ} {F : ℝ → SpatialNeckSphere → ℝ}
    (hF : ContinuousOn (fun p : ℝ × SpatialNeckSphere => F p.1 p.2) (Ioo a b ×ˢ univ)) :
    ContinuousOn (fun s => ∫ x, F s x
      ∂(riemannianVolumeMeasure (I := 𝓡 2) (M := SpatialNeckSphere) g)) (Ioo a b) := by
  have hμ : IsFiniteMeasure (riemannianVolumeMeasure (I := 𝓡 2) (M := SpatialNeckSphere) g) :=
    riemannianVolumeMeasure_isFiniteMeasure_of_compactSpace g
  intro s₀ hs₀
  apply ContinuousAt.continuousWithinAt
  have hε : 0 < min (s₀-a) (b-s₀)/2 :=
    half_pos (lt_min (by linarith [hs₀.1]) (by linarith [hs₀.2]))
  have hεsub : Icc (s₀-min (s₀-a) (b-s₀)/2) (s₀+min (s₀-a) (b-s₀)/2) ⊆ Ioo a b := by
    intro r hr
    have h1 := min_le_left (s₀-a) (b-s₀)
    have h2 := min_le_right (s₀-a) (b-s₀)
    exact ⟨by linarith [hr.1], by linarith [hr.2]⟩
  have hslice : ∀ s ∈ Ioo a b, Continuous (F s) := fun s hs =>
    hF.comp_continuous (f := fun x : SpatialNeckSphere => (s, x)) (by fun_prop)
      (fun x => ⟨hs, mem_univ x⟩)
  have hK : IsCompact (Icc (s₀-min (s₀-a) (b-s₀)/2) (s₀+min (s₀-a) (b-s₀)/2) ×ˢ
      (univ : Set SpatialNeckSphere)) := isCompact_Icc.prod isCompact_univ
  obtain ⟨C, hC⟩ := hK.exists_bound_of_continuousOn (hF.mono (prod_mono hεsub Subset.rfl))
  apply continuousAt_of_dominated (bound := fun _ => C)
  · filter_upwards [Ioo_mem_nhds hs₀.1 hs₀.2] with s hs
    exact (hslice s hs).aestronglyMeasurable
  · filter_upwards [Icc_mem_nhds (by linarith : s₀-min (s₀-a) (b-s₀)/2 < s₀)
      (by linarith : s₀ < s₀+min (s₀-a) (b-s₀)/2)] with s hs
    exact Filter.Eventually.of_forall (fun x => hC (s, x) ⟨hs, mem_univ x⟩)
  · exact integrable_const C
  · refine Filter.Eventually.of_forall (fun x => ?_)
    have h1 : ContinuousAt (fun p : ℝ × SpatialNeckSphere => F p.1 p.2) (s₀, x) :=
      hF.continuousAt (prod_mem_nhds (Ioo_mem_nhds hs₀.1 hs₀.2) univ_mem)
    exact h1.comp (f := fun s : ℝ => (s, x))
      (by fun_prop : Continuous fun s : ℝ => (s, x)).continuousAt

/-- A jointly weakly continuous field satisfying the weak identity is a weak solution. -/
theorem WeakSphereVectorHeat.of_joint {a b : ℝ} {W : ℝ → RoughSphereVector}
    (hW : ∀ Y : SphereVector, ContinuousOn
      (fun p : ℝ × SpatialNeckSphere => roundAngularMetric.inner p.2 (W p.1 p.2) (Y p.2))
      (Ioo a b ×ˢ univ))
    (hweak : SphereVectorWeakIdentity a b W) : WeakSphereVectorHeat a b W where
  continuous := fun s hs Y =>
    (hW Y).comp_continuous (f := fun x : SpatialNeckSphere => (s, x)) (by fun_prop)
      (fun x => ⟨hs, mem_univ x⟩)
  pairing_continuous := fun Y => sphere_integral_continuousOn roundAngularMetric
    (F := fun s x => roundAngularMetric.inner x (W s x) (Y x)) (hW Y)
  weak := hweak

/-- A jointly continuous function satisfying the weak identity is a weak solution. -/
theorem WeakSphereScalarHeat.of_joint {a b : ℝ} {u : ℝ → SpatialNeckSphere → ℝ}
    (hu : ContinuousOn (fun p : ℝ × SpatialNeckSphere => u p.1 p.2) (Ioo a b ×ˢ univ))
    (hweak : SphereScalarWeakIdentity a b u) : WeakSphereScalarHeat a b u where
  continuous := fun s hs =>
    hu.comp_continuous (f := fun x : SpatialNeckSphere => (s, x)) (by fun_prop)
      (fun x => ⟨hs, mem_univ x⟩)
  pairing_continuous := fun φ => sphere_integral_continuousOn _
    (F := fun s x => u s x * φ.toFun x)
    (hu.mul (φ.smooth.continuous.comp continuous_snd).continuousOn)
  weak := hweak

/-- The weak vector equation, tested against an eigen-field, is the weak coefficient
equation. -/
theorem WeakSphereVectorHeat.coefficient {a b : ℝ} {W : ℝ → RoughSphereVector}
    (hW : WeakSphereVectorHeat a b W) (i : TensorEigenIdx roundAngularMetric 0 1) (χ : ℝ → ℝ)
    (hχ : ContDiff ℝ ∞ χ) (hc : HasCompactSupport χ) (hs : tsupport χ ⊆ Ioo a b) :
    ∫ s, roughPairing roundAngularMetric (W s) (eigenvectorSmooth roundAngularMetric 0 1 i) *
        deriv χ s =
      ∫ s, (TensorEigenIdx.lambda i - 1)/(2*(1-s)) *
        roughPairing roundAngularMetric (W s) (eigenvectorSmooth roundAngularMetric 0 1 i) *
          χ s := by
  have h := hW.weak (tensorSharp roundAngularMetric (eigenvectorSmooth roundAngularMetric 0 1 i))
    χ hχ hc hs
  have hint : ∀ s, (∫ x, roundAngularMetric.inner x (W s x)
      (rawBundleConnLap roundAngularMetric (LeviCivita roundAngularMetric)
        (tensorSharp roundAngularMetric (eigenvectorSmooth roundAngularMetric 0 1 i)) x +
        tensorSharp roundAngularMetric (eigenvectorSmooth roundAngularMetric 0 1 i) x)
      ∂(riemannianVolumeMeasure (I := 𝓡 2) (M := SpatialNeckSphere) roundAngularMetric)) =
      (1 - TensorEigenIdx.lambda i) *
        roughPairing roundAngularMetric (W s) (eigenvectorSmooth roundAngularMetric 0 1 i) := by
    intro s
    unfold roughPairing
    rw [← integral_const_mul]
    apply integral_congr_ae
    refine Filter.Eventually.of_forall (fun x => ?_)
    change roundAngularMetric.inner x (W s x)
      (rawBundleConnLap roundAngularMetric (LeviCivita roundAngularMetric)
        (tensorSharp roundAngularMetric (eigenvectorSmooth roundAngularMetric 0 1 i)) x +
        tensorSharp roundAngularMetric (eigenvectorSmooth roundAngularMetric 0 1 i) x) =
      (1 - TensorEigenIdx.lambda i) * roundAngularMetric.inner x (W s x)
        (tensorSharp roundAngularMetric (eigenvectorSmooth roundAngularMetric 0 1 i) x)
    rw [eigenField_laplacian, map_add, map_smul, smul_eq_mul]
    ring
  simp only [hint] at h
  change ∫ s, roughPairing roundAngularMetric (W s)
    (eigenvectorSmooth roundAngularMetric 0 1 i) * deriv χ s = _ at h
  rw [h, ← integral_neg]
  apply integral_congr_ae
  refine Filter.Eventually.of_forall (fun s => ?_)
  change -((1 - TensorEigenIdx.lambda i) *
      roughPairing roundAngularMetric (W s) (eigenvectorSmooth roundAngularMetric 0 1 i) /
      (2*(1-s)) * χ s) = _
  ring

/-- The weak scalar equation, tested against an eigenfunction, is the weak coefficient
equation. -/
theorem WeakSphereScalarHeat.coefficient {a b : ℝ} {u : ℝ → SpatialNeckSphere → ℝ}
    (hu : WeakSphereScalarHeat a b u)
    (i : TensorEigenIdx (roundMetric (E := EuclideanSpace ℝ (Fin 3)) (n := 2)) 0 0) (χ : ℝ → ℝ)
    (hχ : ContDiff ℝ ∞ χ) (hc : HasCompactSupport χ) (hs : tsupport χ ⊆ Ioo a b) :
    ∫ s, (∫ x, u s x *
        (scalarEigenFunction (roundMetric (E := EuclideanSpace ℝ (Fin 3)) (n := 2)) i).toFun x
          ∂(riemannianVolumeMeasure (I := 𝓡 2) (M := SpatialNeckSphere)
            (roundMetric (E := EuclideanSpace ℝ (Fin 3)) (n := 2)))) * deriv χ s =
      ∫ s, TensorEigenIdx.lambda i/(2*(1-s)) * (∫ x, u s x *
        (scalarEigenFunction (roundMetric (E := EuclideanSpace ℝ (Fin 3)) (n := 2)) i).toFun x
          ∂(riemannianVolumeMeasure (I := 𝓡 2) (M := SpatialNeckSphere)
            (roundMetric (E := EuclideanSpace ℝ (Fin 3)) (n := 2)))) * χ s := by
  have h := hu.weak (scalarEigenFunction (roundMetric (E := EuclideanSpace ℝ (Fin 3)) (n := 2)) i)
    χ hχ hc hs
  have hint : ∀ s, (∫ x, u s x *
      (scalarEigenFunction (roundMetric (E := EuclideanSpace ℝ (Fin 3)) (n := 2)) i).laplacian.toFun x
        ∂(riemannianVolumeMeasure (I := 𝓡 2) (M := SpatialNeckSphere)
          (roundMetric (E := EuclideanSpace ℝ (Fin 3)) (n := 2)))) =
      -TensorEigenIdx.lambda i * ∫ x, u s x *
        (scalarEigenFunction (roundMetric (E := EuclideanSpace ℝ (Fin 3)) (n := 2)) i).toFun x
          ∂(riemannianVolumeMeasure (I := 𝓡 2) (M := SpatialNeckSphere)
            (roundMetric (E := EuclideanSpace ℝ (Fin 3)) (n := 2))) := by
    intro s
    rw [← integral_const_mul, scalarEigenFunction_laplacian_eq]
    apply integral_congr_ae
    refine Filter.Eventually.of_forall (fun x => ?_)
    change u s x * (-TensorEigenIdx.lambda i *
      (scalarEigenFunction (roundMetric (E := EuclideanSpace ℝ (Fin 3)) (n := 2)) i).toFun x) = _
    ring
  simp only [hint] at h
  rw [h, ← integral_neg]
  apply integral_congr_ae
  refine Filter.Eventually.of_forall (fun s => ?_)
  change -(-TensorEigenIdx.lambda i * (∫ x, u s x *
      (scalarEigenFunction (roundMetric (E := EuclideanSpace ℝ (Fin 3)) (n := 2)) i).toFun x
        ∂(riemannianVolumeMeasure (I := 𝓡 2) (M := SpatialNeckSphere)
          (roundMetric (E := EuclideanSpace ℝ (Fin 3)) (n := 2)))) / (2*(1-s)) * χ s) = _
  ring

/-! ### The window estimate for a weak solution -/

/-- **The cylinder estimate in the time of an ancient limit, for a weak solution.** Split
fields `(W, u)` on the round sphere that solve the split equations of the shrinking cylinder
`2(1-s)·round + dz²` weakly on the window `(1-λ, 0)`, with squared norm
`2(1-s)|W|² + u² ≤ B` on the window. On `[1-λ/2, 0)` the field is within `L·B·(1-s)/λ`
(squared norm) of a multiple of the axial field. No derivative of `W` or `u` is assumed. -/
theorem weak_cylinder_limit_window_estimate :
    ∃ L : ℝ, 0 ≤ L ∧ ∀ {lam : ℝ} (_ : 1 < lam) (W : ℝ → RoughSphereVector)
      (u : ℝ → SpatialNeckSphere → ℝ),
      WeakSphereVectorHeat (1-lam) 0 W → WeakSphereScalarHeat (1-lam) 0 u →
      ∀ {B : ℝ}, 0 ≤ B →
      (∀ s ∈ Ioo (1-lam) 0, ∀ y,
        2*(1-s)*roundAngularMetric.inner y (W s y) (W s y) + (u s y)^2 ≤ B) →
      ∀ s ∈ Ico (1-lam/2) 0, ∃ c : ℝ, ∀ y,
        2*(1-s)*roundAngularMetric.inner y (W s y) (W s y) + (u s y - c)^2 ≤
          L*B*((1-s)/lam) := by
  obtain ⟨K, hK, htan⟩ := weak_vector_tangential_limit_window
  refine ⟨K+12*Real.pi^2, by positivity, ?_⟩
  intro lam hlam W u hW hu B hB hbound s hs
  have hl2 : 2 < lam := by linarith [hs.1, hs.2]
  have hWnn : ∀ r ∈ Ioo (1-lam) 0, ∀ y,
      0 ≤ 2*(1-r)*roundAngularMetric.inner y (W r y) (W r y) := by
    intro r hr y
    have h1 : 0 ≤ 2*(1-r) := by linarith [hr.2]
    exact mul_nonneg h1 (metric_inner_self_nonneg roundAngularMetric y (W r y))
  have hbdd : ∀ r ∈ Ioo (1-lam) 0, ∃ A : ℝ, ∀ q,
      roundAngularMetric.inner q (W r q) (W r q) ≤ A := by
    intro r hr
    refine ⟨B/(2*(1-r)), fun q => ?_⟩
    have h1 : 0 < 2*(1-r) := by linarith [hr.2]
    rw [le_div_iff₀ h1]
    have h2 := hbound r hr q
    nlinarith [sq_nonneg (u r q)]
  have hearly : ∀ r ∈ Ioc (1-lam) (1-lam/2), ∀ y,
      2*(1-r)*roundAngularMetric.inner y (W r y) (W r y) ≤ B := by
    intro r hr y
    have h2 := hbound r ⟨hr.1, by linarith [hr.2]⟩ y
    nlinarith [sq_nonneg (u r y)]
  have hub : ∀ r ∈ Ioo (1-lam) 0, ∀ y, (u r y)^2 ≤ B := by
    intro r hr y
    have h2 := hbound r hr y
    linarith [hWnn r hr y]
  have ht := htan hlam W hW.continuous hbdd
    (fun i => hW.pairing_continuous
      (tensorSharp roundAngularMetric (eigenvectorSmooth roundAngularMetric 0 1 i)))
    (fun i χ hχ hc hsupp => hW.coefficient i χ hχ hc hsupp) hearly s hs
  obtain ⟨c, hc⟩ := weak_scalar_oscillation_limit_window hlam u hu.continuous
    (fun i => hu.pairing_continuous _) (fun i χ hχ hcs hsupp => hu.coefficient i χ hχ hcs hsupp)
    hB hub hs
  refine ⟨c, fun y => ?_⟩
  have h1 := ht y
  have h2 := hc y
  have hexp : (K+12*Real.pi^2)*B*((1-s)/lam) =
      K*B*((1-s)/lam) + 12*Real.pi^2*B*((1-s)/lam) := by ring
  rw [hexp]
  exact add_le_add h1 h2

end BryantVerification.CylinderVector
