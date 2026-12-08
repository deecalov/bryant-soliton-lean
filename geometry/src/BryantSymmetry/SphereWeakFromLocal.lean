import BryantSymmetry.WeakIdentityGluing

/-! The weak equations on the sphere from their local forms.

`LocalVectorWeak W t₀ θ₀` (`LocalScalarWeak u t₀ θ₀`): the weak vector (scalar) equation
holds for test fields (functions) of the sphere vanishing off a neighbourhood of `θ₀` and
test functions of time supported near `t₀`. If this holds at every point of `(a, b) × S²` and
the field is continuous in the sense of pairings, the weak identity of `SphereWeakForm`
holds on `(a, b)` (`sphereVectorWeakIdentity_of_local`, `sphereScalarWeakIdentity_of_local`).

The rough Laplacian of vector fields of the sphere is additive and local
(`sphereLap_add`, `sphereLap_zero`, `sphereLap_eq_zero_of_vanish`), which is what the
partition of unity needs. -/
noncomputable section
open Bundle Manifold Set Filter MeasureTheory
open scoped Manifold ContDiff Topology RealInnerProductSpace InnerProductSpace
namespace BryantVerification.CylinderVector
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Tensor0SBundle
open DifferentialGeometry.Geometry.Connection DifferentialGeometry.Geometry.Metric
open DifferentialGeometry.Geometry.Operator DifferentialGeometry.Geometry.Curvature
open DifferentialGeometry.Analysis.Elliptic DifferentialGeometry.Integral.L2
open DifferentialGeometry.Analysis.Spectral
open DifferentialGeometry.Analysis.HeatEquation DifferentialGeometry.Analysis.Laplacian
open DifferentialGeometry.Integral.Measure
open DifferentialGeometry.PDE.RicciFlow.Perelman.KappaSolutions
open BryantVerification.Angular BryantVerification.CylinderHeat BryantVerification.ParabolicLp
open BryantVerification.VectorTransport

set_option maxHeartbeats 2000000
set_option backward.isDefEq.respectTransparency false
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace
private local instance : Fact (Module.finrank ℝ (EuclideanSpace ℝ (Fin 3)) = 2+1) := ⟨by simp⟩
private local instance : NeZero (Module.finrank ℝ (EuclideanSpace ℝ (Fin 2))) := ⟨by simp⟩
private local instance : MeasurableSpace SpatialNeckSphere := borel SpatialNeckSphere
private local instance : BorelSpace SpatialNeckSphere := ⟨rfl⟩
private local instance : ∀ y : SpatialNeckSphere, NormedAddCommGroup (TangentSpace (𝓡 2) y) :=
  fun _ => inferInstanceAs (NormedAddCommGroup (EuclideanSpace ℝ (Fin 2)))
private local instance : ∀ y : SpatialNeckSphere, NormedSpace ℝ (TangentSpace (𝓡 2) y) :=
  fun _ => inferInstanceAs (NormedSpace ℝ (EuclideanSpace ℝ (Fin 2)))
local notation "E2" => EuclideanSpace ℝ (Fin 2)
local notation "μS" =>
  riemannianVolumeMeasure (I := 𝓡 2) (M := SpatialNeckSphere) roundAngularMetric

/-! ### Additivity and locality of the rough Laplacian of the sphere -/

theorem sphere_rawLap_add (g : SmoothRiemannianMetric (𝓡 2) SpatialNeckSphere)
    (U V : SphereVector) (x : SpatialNeckSphere) :
    rawBundleConnLap g (LeviCivita g) (U+V) x =
      rawBundleConnLap g (LeviCivita g) U x + rawBundleConnLap g (LeviCivita g) V x := by
  let cov := LeviCivita g
  let : CovariantDerivative.ContMDiffCovariantDerivative cov ∞ := by
    simpa [cov,LeviCivita] using leviCivitaConnectionOfMetric_contMDiffCovariantDerivative g
  have hsum (y : SpatialNeckSphere) : cov (U+V) y = cov U y + cov V y :=
    cov.isCovariantDerivativeOnUniv.add (U.contMDiff.mdifferentiable (by simp) y)
      (V.contMDiff.mdifferentiable (by simp) y)
  have hfirst (Y : SphereVector) :
      (fun y => cov (U+V) y (Y y)) = (fun y => cov U y (Y y) + cov V y (Y y)) := by
    funext y
    rw [hsum]
    rfl
  have hreg (Z Y : SphereVector) : ContMDiff (𝓡 2) ((𝓡 2).prod 𝓘(ℝ, E2)) ∞
      (fun y => TotalSpace.mk' E2 y (cov Z y (Y y))) :=
    covApply_contMDiff cov Y.contMDiff Z.contMDiff
  unfold rawBundleConnLap
  rw [← Finset.sum_add_distrib]
  apply Finset.sum_congr rfl
  intro i _
  let Y : SphereVector := ⟨smoothOrthoFrame g x i, smoothOrthoFrame_smooth g x i⟩
  change cov (fun y => cov (U+V) y (Y y)) x (Y x) - cov (U+V) x (LeviCivita g Y x (Y x)) =
    (cov (fun y => cov U y (Y y)) x (Y x) - cov U x (LeviCivita g Y x (Y x))) +
    (cov (fun y => cov V y (Y y)) x (Y x) - cov V x (LeviCivita g Y x (Y x)))
  rw [hfirst Y, hsum]
  have hsecond := cov.isCovariantDerivativeOnUniv.add
    ((hreg U Y).mdifferentiable (by simp) x) ((hreg V Y).mdifferentiable (by simp) x)
  change cov (fun y => cov U y (Y y) + cov V y (Y y)) x =
    cov (fun y => cov U y (Y y)) x + cov (fun y => cov V y (Y y)) x at hsecond
  rw [hsecond]
  simp only [add_apply]
  abel

theorem sphereLap_add (g : SmoothRiemannianMetric (𝓡 2) SpatialNeckSphere) (U V : SphereVector)
    (x : SpatialNeckSphere) : sphereLap g (U+V) x = sphereLap g U x + sphereLap g V x := by
  rw [sphereLap_apply, sphereLap_apply, sphereLap_apply]
  exact sphere_rawLap_add g U V x

/-- The rough Laplacian vanishes where the field vanishes on a neighbourhood. -/
theorem sphereLap_eq_zero_of_vanish (g : SmoothRiemannianMetric (𝓡 2) SpatialNeckSphere)
    (Z : SphereVector) {U : Set SpatialNeckSphere} (hU : IsOpen U) {x : SpatialNeckSphere}
    (hx : x ∈ U) (hZ : ∀ y ∈ U, Z y = 0) : sphereLap g Z x = 0 := by
  let : CovariantDerivative.ContMDiffCovariantDerivative (LeviCivita g) ∞ := by
    simpa [LeviCivita] using leviCivitaConnectionOfMetric_contMDiffCovariantDerivative g
  rw [sphereLap_apply]
  exact rawBundleConnLap_eq_zero_of_eventually_zero g (LeviCivita g) Z hU hx hZ

theorem sphereLap_zero (g : SmoothRiemannianMetric (𝓡 2) SpatialNeckSphere)
    (x : SpatialNeckSphere) : sphereLap g (0 : SphereVector) x = 0 :=
  sphereLap_eq_zero_of_vanish g 0 isOpen_univ (mem_univ x) (fun _ _ => rfl)

theorem sphereVector_sum_apply {ι : Type*} (s : Finset ι) (Z : ι → SphereVector)
    (x : SpatialNeckSphere) : (∑ i ∈ s, Z i) x = ∑ i ∈ s, Z i x := by
  classical
  induction s using Finset.induction_on with
  | empty => simp
  | insert a s ha ih => rw [Finset.sum_insert ha, Finset.sum_insert ha, ← ih]; rfl

theorem sphereLap_sum (g : SmoothRiemannianMetric (𝓡 2) SpatialNeckSphere) {ι : Type*}
    (s : Finset ι) (Z : ι → SphereVector) (x : SpatialNeckSphere) :
    sphereLap g (∑ i ∈ s, Z i) x = ∑ i ∈ s, sphereLap g (Z i) x := by
  classical
  induction s using Finset.induction_on with
  | empty => simpa using sphereLap_zero g x
  | insert a s ha ih => rw [Finset.sum_insert ha, Finset.sum_insert ha, sphereLap_add, ih]

/-- A smooth field of the sphere multiplied by a smooth function. -/
def cutVector (ρ : C^∞⟮𝓡 2, SpatialNeckSphere; ℝ⟯) (Z : SphereVector) : SphereVector :=
  ⟨fun x => ρ x • Z x, ρ.contMDiff.smul_section Z.contMDiff⟩

@[simp] theorem cutVector_apply (ρ : C^∞⟮𝓡 2, SpatialNeckSphere; ℝ⟯) (Z : SphereVector)
    (x : SpatialNeckSphere) : cutVector ρ Z x = ρ x • Z x := rfl

/-! ### The vector equation -/

/-- The weak vector equation for tests supported near a point of the sphere and a time. -/
def LocalVectorWeak (W : ℝ → RoughSphereVector) (t₀ : ℝ) (θ₀ : SpatialNeckSphere) : Prop :=
  ∃ ε > 0, ∃ B : Set SpatialNeckSphere, B ∈ 𝓝 θ₀ ∧
    ∀ Y : SphereVector, (∀ θ, θ ∉ B → Y θ = 0) →
    ∀ χ : ℝ → ℝ, ContDiff ℝ ∞ χ → HasCompactSupport χ → tsupport χ ⊆ Ioo (t₀-ε) (t₀+ε) →
      (∫ s, (∫ x, roundAngularMetric.inner x (W s x) (Y x) ∂μS) * deriv χ s) +
        ∫ s, (∫ x, roundAngularMetric.inner x (W s x)
          ((sphereLap roundAngularMetric Y + Y) x) ∂μS) * (χ s/(2*(1-s))) = 0

/-- **The weak vector identity on a window from its local forms.** -/
theorem sphereVectorWeakIdentity_of_local {a b : ℝ} (hb : b ≤ 1) {W : ℝ → RoughSphereVector}
    (hW : ∀ Y : SphereVector, ContinuousOn
      (fun p : ℝ × SpatialNeckSphere => roundAngularMetric.inner p.2 (W p.1 p.2) (Y p.2))
      (Ioo a b ×ˢ univ))
    (hloc : ∀ t₀ ∈ Ioo a b, ∀ θ₀, LocalVectorWeak W t₀ θ₀) :
    SphereVectorWeakIdentity a b W := by
  have hμ : IsFiniteMeasure μS :=
    riemannianVolumeMeasure_isFiniteMeasure_of_compactSpace roundAngularMetric
  have hsl : ∀ s ∈ Ioo a b, ∀ Z : SphereVector,
      Continuous (fun x => roundAngularMetric.inner x (W s x) (Z x)) := fun s hs Z =>
    (hW Z).comp_continuous (f := fun x : SpatialNeckSphere => (s, x)) (by fun_prop)
      (fun x => ⟨hs, mem_univ x⟩)
  have hint : ∀ s ∈ Ioo a b, ∀ Z : SphereVector,
      Integrable (fun x => roundAngularMetric.inner x (W s x) (Z x)) μS := fun s hs Z =>
    (hsl s hs Z).integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)
  have hglue := weak_identity_glue (𝒯 := SphereVector)
    (fun Z s => ∫ x, roundAngularMetric.inner x (W s x) (Z x) ∂μS)
    (fun Z => sphereLap roundAngularMetric Z + Z) cutVector
    (fun Z B => ∀ θ, θ ∉ B → Z θ = 0) hb
    (fun Z => sphere_integral_continuousOn roundAngularMetric
      (F := fun s x => roundAngularMetric.inner x (W s x) (Z x)) (hW Z))
    (by
      intro ι _ ρ hsum Z s hs
      have hZ : Z = ∑ i, cutVector (ρ i) Z := by
        apply DFunLike.ext
        intro x
        rw [sphereVector_sum_apply]
        simp only [cutVector_apply]
        rw [← Finset.sum_smul, hsum x, one_smul]
      refine ⟨?_, ?_⟩
      · rw [← integral_finsetSum _ (fun i _ => hint s hs _)]
        refine integral_congr_ae (Eventually.of_forall fun x => ?_)
        change roundAngularMetric.inner x (W s x) (Z x) =
          ∑ i, roundAngularMetric.inner x (W s x) (cutVector (ρ i) Z x)
        simp only [cutVector_apply, map_smul, smul_eq_mul]
        rw [← Finset.sum_mul, hsum x, one_mul]
      · rw [← integral_finsetSum _ (fun i _ => hint s hs _)]
        refine integral_congr_ae (Eventually.of_forall fun x => ?_)
        change roundAngularMetric.inner x (W s x) (sphereLap roundAngularMetric Z x + Z x) =
          ∑ i, roundAngularMetric.inner x (W s x)
            (sphereLap roundAngularMetric (cutVector (ρ i) Z) x + cutVector (ρ i) Z x)
        have h1 : sphereLap roundAngularMetric Z x =
            ∑ i, sphereLap roundAngularMetric (cutVector (ρ i) Z) x := by
          conv_lhs => rw [hZ]
          exact sphereLap_sum roundAngularMetric Finset.univ _ x
        have h2 : Z x = ∑ i, cutVector (ρ i) Z x := by
          conv_lhs => rw [hZ]
          exact sphereVector_sum_apply Finset.univ _ x
        rw [h1]
        conv_lhs => rw [h2]
        rw [← Finset.sum_add_distrib, map_sum])
    (by
      intro ρ Z B hρ θ hθ
      rw [cutVector_apply, hρ θ hθ, zero_smul])
    (by
      intro t₀ ht₀ θ₀
      obtain ⟨ε, hε, B, hB, h⟩ := hloc t₀ ht₀ θ₀
      exact ⟨ε, hε, B, hB, h⟩)
  intro Y χ hχ hχc hχab
  have h := hglue Y hχ hχc hχab
  have h2 : ∫ s, (∫ x, roundAngularMetric.inner x (W s x)
      (rawBundleConnLap roundAngularMetric (LeviCivita roundAngularMetric) Y x + Y x) ∂μS) /
      (2*(1-s)) * χ s =
      ∫ s, (∫ x, roundAngularMetric.inner x (W s x)
        ((sphereLap roundAngularMetric Y + Y) x) ∂μS) * (χ s/(2*(1-s))) := by
    refine integral_congr_ae (Eventually.of_forall fun s => ?_)
    have h3 : ∫ x, roundAngularMetric.inner x (W s x)
        (rawBundleConnLap roundAngularMetric (LeviCivita roundAngularMetric) Y x + Y x) ∂μS =
        ∫ x, roundAngularMetric.inner x (W s x) ((sphereLap roundAngularMetric Y + Y) x) ∂μS := by
      refine integral_congr_ae (Eventually.of_forall fun x => ?_)
      change _ = roundAngularMetric.inner x (W s x) (sphereLap roundAngularMetric Y x + Y x)
      rw [sphereLap_apply]
    change _ / (2*(1-s)) * χ s = _ * (χ s/(2*(1-s)))
    rw [h3, div_mul_eq_mul_div, mul_div_assoc]
  rw [h2]
  linarith

/-! ### The scalar equation -/

theorem smoothMap_sum_apply {ι : Type*} (s : Finset ι)
    (f : ι → C^∞⟮𝓡 2, SpatialNeckSphere; ℝ⟯) (x : SpatialNeckSphere) :
    (∑ i ∈ s, f i) x = ∑ i ∈ s, f i x := by
  classical
  induction s using Finset.induction_on with
  | empty => simp
  | insert a s ha ih => rw [Finset.sum_insert ha, Finset.sum_insert ha, ← ih]; rfl

theorem sphere_laplacian_sum {ι : Type*} (s : Finset ι)
    (f : ι → C^∞⟮𝓡 2, SpatialNeckSphere; ℝ⟯) (x : SpatialNeckSphere) :
    ΔG roundAngularMetric (∑ i ∈ s, f i) x = ∑ i ∈ s, ΔG roundAngularMetric (f i) x := by
  classical
  induction s using Finset.induction_on with
  | empty =>
    rw [Finset.sum_empty, Finset.sum_empty]
    exact Δ_g_const roundAngularMetric 0 x
  | insert a s ha ih => rw [Finset.sum_insert ha, Finset.sum_insert ha, Δ_g_add, ih]

/-- A smooth function of the sphere multiplied by a smooth function. -/
def cutScalar (ρ : C^∞⟮𝓡 2, SpatialNeckSphere; ℝ⟯) (φ : SmoothScalar roundAngularMetric) :
    SmoothScalar roundAngularMetric :=
  ⟨fun x => ρ x * φ.toFun x, ρ.contMDiff.mul φ.smooth⟩

/-- The weak scalar equation for tests supported near a point of the sphere and a time. -/
def LocalScalarWeak (u : ℝ → SpatialNeckSphere → ℝ) (t₀ : ℝ) (θ₀ : SpatialNeckSphere) : Prop :=
  ∃ ε > 0, ∃ B : Set SpatialNeckSphere, B ∈ 𝓝 θ₀ ∧
    ∀ φ : SmoothScalar roundAngularMetric, (∀ θ, θ ∉ B → φ.toFun θ = 0) →
    ∀ χ : ℝ → ℝ, ContDiff ℝ ∞ χ → HasCompactSupport χ → tsupport χ ⊆ Ioo (t₀-ε) (t₀+ε) →
      (∫ s, (∫ x, u s x * φ.toFun x ∂μS) * deriv χ s) +
        ∫ s, (∫ x, u s x * φ.laplacian.toFun x ∂μS) * (χ s/(2*(1-s))) = 0

/-- **The weak scalar identity on a window from its local forms.** -/
theorem sphereScalarWeakIdentity_of_local {a b : ℝ} (hb : b ≤ 1)
    {u : ℝ → SpatialNeckSphere → ℝ}
    (hu : ContinuousOn (fun p : ℝ × SpatialNeckSphere => u p.1 p.2) (Ioo a b ×ˢ univ))
    (hloc : ∀ t₀ ∈ Ioo a b, ∀ θ₀, LocalScalarWeak u t₀ θ₀) :
    SphereScalarWeakIdentity a b u := by
  have hμ : IsFiniteMeasure μS :=
    riemannianVolumeMeasure_isFiniteMeasure_of_compactSpace roundAngularMetric
  have hsl : ∀ s ∈ Ioo a b, Continuous (u s) := fun s hs =>
    hu.comp_continuous (f := fun x : SpatialNeckSphere => (s, x)) (by fun_prop)
      (fun x => ⟨hs, mem_univ x⟩)
  have hint : ∀ s ∈ Ioo a b, ∀ φ : SmoothScalar roundAngularMetric,
      Integrable (fun x => u s x * φ.toFun x) μS := fun s hs φ =>
    ((hsl s hs).mul φ.smooth.continuous).integrable_of_hasCompactSupport
      (HasCompactSupport.of_compactSpace _)
  have hglue := weak_identity_glue (𝒯 := SmoothScalar roundAngularMetric)
    (fun φ s => ∫ x, u s x * φ.toFun x ∂μS) (fun φ => φ.laplacian) cutScalar
    (fun φ B => ∀ θ, θ ∉ B → φ.toFun θ = 0) hb
    (fun φ => sphere_integral_continuousOn roundAngularMetric
      (F := fun s x => u s x * φ.toFun x)
      (hu.mul (φ.smooth.continuous.comp continuous_snd).continuousOn))
    (by
      intro ι _ ρ hsum φ s hs
      have hφ : φ.toContMDiffMap = ∑ i, (cutScalar (ρ i) φ).toContMDiffMap := by
        apply DFunLike.ext
        intro x
        rw [smoothMap_sum_apply]
        change φ.toFun x = ∑ i, ρ i x * φ.toFun x
        rw [← Finset.sum_mul, hsum x, one_mul]
      refine ⟨?_, ?_⟩
      · rw [← integral_finsetSum _ (fun i _ => hint s hs _)]
        refine integral_congr_ae (Eventually.of_forall fun x => ?_)
        change u s x * φ.toFun x = ∑ i, u s x * (ρ i x * φ.toFun x)
        rw [← Finset.mul_sum, ← Finset.sum_mul, hsum x, one_mul]
      · rw [← integral_finsetSum _ (fun i _ => hint s hs _)]
        refine integral_congr_ae (Eventually.of_forall fun x => ?_)
        change u s x * ΔG roundAngularMetric φ.toContMDiffMap x =
          ∑ i, u s x * ΔG roundAngularMetric (cutScalar (ρ i) φ).toContMDiffMap x
        rw [hφ, sphere_laplacian_sum, Finset.mul_sum])
    (by
      intro ρ φ B hρ θ hθ
      change ρ θ * φ.toFun θ = 0
      rw [hρ θ hθ, zero_mul])
    (by
      intro t₀ ht₀ θ₀
      obtain ⟨ε, hε, B, hB, h⟩ := hloc t₀ ht₀ θ₀
      exact ⟨ε, hε, B, hB, h⟩)
  intro φ χ hχ hχc hχab
  have h := hglue φ hχ hχc hχab
  have h2 : ∫ s, (∫ x, u s x * φ.laplacian.toFun x ∂μS) / (2*(1-s)) * χ s =
      ∫ s, (∫ x, u s x * φ.laplacian.toFun x ∂μS) * (χ s/(2*(1-s))) := by
    refine integral_congr_ae (Eventually.of_forall fun s => ?_)
    change _ / (2*(1-s)) * χ s = _ * (χ s/(2*(1-s)))
    rw [div_mul_eq_mul_div, mul_div_assoc]
  have h3 : ∫ s, (∫ x, u s x * φ.toFun x ∂μS) * deriv χ s =
      -∫ s, (∫ x, u s x * φ.laplacian.toFun x ∂μS) / (2*(1-s)) * χ s := by
    rw [h2]
    linarith
  exact h3

end BryantVerification.CylinderVector
