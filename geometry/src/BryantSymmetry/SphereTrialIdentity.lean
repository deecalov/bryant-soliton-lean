import BryantSymmetry.SphereWeakForm
import BryantSymmetry.CylinderTrialField

/-! The weak sphere identities for smooth trial families.

For a trial family `W = f₁E₁ + f₂E₂`, `u = υ` the defect of the split equations, paired with a
smooth field `Y` (function `φ`) of the sphere and a smooth compactly supported function `χ`
of time, is moved onto `Y` and `χ`:

`∫ χ ∫ ⟨Y, (ΔW + W)/(2(1-t)) - ∂ₜW⟩ = ∫ (∫ ⟨W, Y⟩) χ' + ∫ (∫ ⟨W, ΔY + Y⟩)/(2(1-t)) χ`.

The right side is written with `spherePairing h a κ = ∫ (∫ h(·,t) a) κ(t) dt`, which is
continuous in `h` for the uniform norm (`spherePairing_tendsto`): this is how the identity
passes from trial families to a continuous limit.

Tools: the time derivative of a smooth function on `S² × ℝ` is smooth (`timeDerivMap`);
the rough Laplacian of vector fields and the Laplacian of functions of the sphere are
symmetric (`sphere_vector_selfAdjoint`, `sphere_scalar_selfAdjoint`); integration by parts
in time under the integral over the sphere (`spherePairing_timeDeriv`). -/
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
open BryantVerification.VectorTransport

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
local notation "E2" => EuclideanSpace ℝ (Fin 2)
local notation "μS" =>
  riemannianVolumeMeasure (I := 𝓡 2) (M := SpatialNeckSphere) roundAngularMetric

/-! ### The time derivative of a smooth function on `S² × ℝ` -/

theorem timeDeriv_eq_mvfderiv (f : C^∞⟮SpatialNeckCylinderModel, SpatialNeckCylinder; ℝ⟯)
    (q : SpatialNeckCylinder) :
    timeDeriv f q =
      mvfderiv SpatialNeckCylinderModel (f : SpatialNeckCylinder → ℝ) q (axisSection q) := by
  obtain ⟨θ, t⟩ := q
  have hγ1 : MDifferentiableAt 𝓘(ℝ) (𝓡 2) (fun _ : ℝ => θ) t := mdifferentiableAt_const
  have hγ2 : MDifferentiableAt 𝓘(ℝ) 𝓘(ℝ) (fun s : ℝ => s) t := mdifferentiableAt_id
  have hf : MDifferentiableAt SpatialNeckCylinderModel 𝓘(ℝ) (f : SpatialNeckCylinder → ℝ)
      (θ, t) := f.contMDiff.mdifferentiableAt (by simp)
  have hc := mfderiv_comp_apply (I := 𝓘(ℝ)) (I' := SpatialNeckCylinderModel) (I'' := 𝓘(ℝ))
    (x := t) (g := (f : SpatialNeckCylinder → ℝ))
    (f := fun s : ℝ => ((θ, s) : SpatialNeckCylinder)) hf (hγ1.prodMk hγ2) (1 : ℝ)
  have hγ : (mfderiv 𝓘(ℝ) SpatialNeckCylinderModel
      (fun s : ℝ => ((θ, s) : SpatialNeckCylinder)) t (1 : ℝ) : E2 × ℝ) = ((0 : E2), (1 : ℝ)) := by
    rw [mfderiv_prodMk hγ1 hγ2]
    refine Prod.ext ?_ ?_
    · change mfderiv 𝓘(ℝ) (𝓡 2) (fun _ : ℝ => θ) t (1 : ℝ) = 0
      rw [mfderiv_const]
      rfl
    · change mfderiv 𝓘(ℝ) 𝓘(ℝ) (fun s : ℝ => s) t (1 : ℝ) = 1
      rw [show (fun s : ℝ => s) = id from rfl, mfderiv_id]
      rfl
  have hd : timeDeriv f (θ, t) = mfderiv 𝓘(ℝ) 𝓘(ℝ)
      ((f : SpatialNeckCylinder → ℝ) ∘ fun s : ℝ => ((θ, s) : SpatialNeckCylinder)) t (1 : ℝ) := by
    rw [mfderiv_eq_fderiv]
    rfl
  rw [hd, hc, hγ]
  rfl

/-- The time derivative of a smooth function on `S² × ℝ`, as a smooth function. -/
def timeDerivMap (f : C^∞⟮SpatialNeckCylinderModel, SpatialNeckCylinder; ℝ⟯) :
    C^∞⟮SpatialNeckCylinderModel, SpatialNeckCylinder; ℝ⟯ :=
  ⟨timeDeriv f, (DifferentialGeometry.mvfderiv_apply_contMDiff SpatialNeckCylinderModel
    (f : SpatialNeckCylinder → ℝ) f.contMDiff axisSection).congr
      (fun q => timeDeriv_eq_mvfderiv f q)⟩

@[simp] theorem timeDerivMap_apply (f : C^∞⟮SpatialNeckCylinderModel, SpatialNeckCylinder; ℝ⟯)
    (q : SpatialNeckCylinder) : timeDerivMap f q = timeDeriv f q := rfl

/-! ### Symmetry of the Laplacians of the sphere -/

/-- The rough Laplacian of a smooth field of the sphere, as a smooth field. -/
def sphereLap (g : SmoothRiemannianMetric (𝓡 2) SpatialNeckSphere) (W : SphereVector) :
    SphereVector :=
  tensorSharp g (rawTensorConnLapSmooth g 0 1 (vectorFlatCc g W))

theorem sphereLap_apply (g : SmoothRiemannianMetric (𝓡 2) SpatialNeckSphere) (W : SphereVector)
    (x : SpatialNeckSphere) :
    sphereLap g W x = rawBundleConnLap g (LeviCivita g) W x := by
  unfold sphereLap
  rw [tensorSharp_laplacian, tensorSharp_flat]

/-- **The rough Laplacian of vector fields of the sphere is symmetric.** -/
theorem sphere_vector_selfAdjoint (g : SmoothRiemannianMetric (𝓡 2) SpatialNeckSphere)
    (W Y : SphereVector) :
    ∫ x, g.inner x (sphereLap g W x) (Y x)
        ∂(riemannianVolumeMeasure (I := 𝓡 2) (M := SpatialNeckSphere) g) =
      ∫ x, g.inner x (W x) (sphereLap g Y x)
        ∂(riemannianVolumeMeasure (I := 𝓡 2) (M := SpatialNeckSphere) g) := by
  have h := rawTensorConnLapSmooth_l2Inner_selfAdjoint g 0 1 (vectorFlatCc g W) (vectorFlatCc g Y)
  unfold tensorL2Inner at h
  have h1 : ∀ x, tensorInnerPointwise g 0 1 x
      ((rawTensorConnLapSmooth g 0 1 (vectorFlatCc g W)).toFun x) ((vectorFlatCc g Y).toFun x) =
      g.inner x (sphereLap g W x) (Y x) := by
    intro x
    rw [tensor_pointwise_sharp_pair, tensorSharp_flat]
    rfl
  have h2 : ∀ x, tensorInnerPointwise g 0 1 x ((vectorFlatCc g W).toFun x)
      ((rawTensorConnLapSmooth g 0 1 (vectorFlatCc g Y)).toFun x) =
      g.inner x (W x) (sphereLap g Y x) := by
    intro x
    rw [tensor_pointwise_sharp_pair, tensorSharp_flat]
    rfl
  rw [integral_congr_ae (Eventually.of_forall h1), integral_congr_ae (Eventually.of_forall h2)]
    at h
  exact h

/-- **The Laplacian of functions of the round sphere is symmetric.** -/
theorem sphere_scalar_selfAdjoint (u v : SmoothScalar roundAngularMetric) :
    ∫ x, u.laplacian.toFun x * v.toFun x ∂μS = ∫ x, u.toFun x * v.laplacian.toFun x ∂μS := by
  have hμ : IsFiniteMeasure μS :=
    riemannianVolumeMeasure_isFiniteMeasure_of_compactSpace roundAngularMetric
  have hi : ∀ a b : SmoothScalar roundAngularMetric,
      Integrable (fun x => a.toFun x * b.toFun x) μS := fun a b =>
    (a.smooth.continuous.mul b.smooth.continuous).integrable_of_hasCompactSupport
      (HasCompactSupport.of_compactSpace _)
  have h1 := smoothScalarH1Inner_eq_integral_oneSubLap_mul u v
  have h2 := smoothScalarH1Inner_eq_integral_oneSubLap_mul v u
  rw [smoothScalarH1Inner_symm u v, h2] at h1
  have e1 : ∫ x, (v.toFun x - ΔG roundAngularMetric ⟨v.toFun, v.smooth⟩ x) * u.toFun x ∂μS =
      (∫ x, v.toFun x * u.toFun x ∂μS) - ∫ x, v.laplacian.toFun x * u.toFun x ∂μS := by
    rw [← integral_sub (hi v u) (hi v.laplacian u)]
    refine integral_congr_ae (Eventually.of_forall fun x => ?_)
    simp only [SmoothScalar.laplacian_toFun]
    ring
  have e2 : ∫ x, (u.toFun x - ΔG roundAngularMetric ⟨u.toFun, u.smooth⟩ x) * v.toFun x ∂μS =
      (∫ x, u.toFun x * v.toFun x ∂μS) - ∫ x, u.laplacian.toFun x * v.toFun x ∂μS := by
    rw [← integral_sub (hi u v) (hi u.laplacian v)]
    refine integral_congr_ae (Eventually.of_forall fun x => ?_)
    simp only [SmoothScalar.laplacian_toFun]
    ring
  rw [e1, e2] at h1
  have hc : ∫ x, v.toFun x * u.toFun x ∂μS = ∫ x, u.toFun x * v.toFun x ∂μS :=
    integral_congr_ae (Eventually.of_forall fun x => mul_comm _ _)
  have hc2 : ∫ x, v.laplacian.toFun x * u.toFun x ∂μS =
      ∫ x, u.toFun x * v.laplacian.toFun x ∂μS :=
    integral_congr_ae (Eventually.of_forall fun x => mul_comm _ _)
  linarith

/-! ### The pairing over the sphere and time -/

/-- The pairing of a function on `S² × ℝ` with a function of the sphere and a function of
time. -/
def spherePairing (h : SpatialNeckCylinder → ℝ) (a : SpatialNeckSphere → ℝ) (κ : ℝ → ℝ) : ℝ :=
  ∫ t, (∫ θ, h (θ, t) * a θ ∂μS) * κ t

/-- An integral over the sphere is continuous in a parameter of joint continuity. -/
theorem sphere_integral_continuous {F : ℝ → SpatialNeckSphere → ℝ}
    (hF : Continuous (fun p : ℝ × SpatialNeckSphere => F p.1 p.2)) :
    Continuous (fun s => ∫ x, F s x ∂μS) := by
  rw [continuous_iff_continuousAt]
  intro s₀
  exact (sphere_integral_continuousOn roundAngularMetric (a := s₀ - 1) (b := s₀ + 1)
    hF.continuousOn).continuousAt (Ioo_mem_nhds (by linarith) (by linarith))

theorem spherePairing_inner_continuous {h : SpatialNeckCylinder → ℝ} (hh : Continuous h)
    {a : SpatialNeckSphere → ℝ} (ha : Continuous a) :
    Continuous (fun t => ∫ θ, h (θ, t) * a θ ∂μS) :=
  sphere_integral_continuous (F := fun t θ => h (θ, t) * a θ)
    ((hh.comp (continuous_snd.prodMk continuous_fst)).mul (ha.comp continuous_snd))

theorem spherePairing_integrable {h : SpatialNeckCylinder → ℝ} (hh : Continuous h)
    {a : SpatialNeckSphere → ℝ} (ha : Continuous a) {κ : ℝ → ℝ} (hκ : Continuous κ)
    (hκc : HasCompactSupport κ) :
    Integrable (fun t => (∫ θ, h (θ, t) * a θ ∂μS) * κ t) :=
  ((spherePairing_inner_continuous hh ha).mul hκ).integrable_of_hasCompactSupport hκc.mul_left

/-- **The pairing is continuous for the uniform norm.** -/
theorem spherePairing_tendsto {h : ℕ → SpatialNeckCylinder → ℝ} {h₀ : SpatialNeckCylinder → ℝ}
    (hh : ∀ n, Continuous (h n)) (hh₀ : Continuous h₀) {ε : ℕ → ℝ}
    (hε : Tendsto ε atTop (𝓝 0)) (hclose : ∀ n q, |h n q - h₀ q| ≤ ε n)
    {a : SpatialNeckSphere → ℝ} (ha : Continuous a) {κ : ℝ → ℝ} (hκ : Continuous κ)
    (hκc : HasCompactSupport κ) :
    Tendsto (fun n => spherePairing (h n) a κ) atTop (𝓝 (spherePairing h₀ a κ)) := by
  have hμ : IsFiniteMeasure μS :=
    riemannianVolumeMeasure_isFiniteMeasure_of_compactSpace roundAngularMetric
  have hint : ∀ {f : SpatialNeckSphere → ℝ}, Continuous f → Integrable f μS := fun hf =>
    hf.integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)
  have hκi : Integrable (fun t => |κ t|) :=
    hκ.abs.integrable_of_hasCompactSupport hκc.abs
  have hsl : ∀ {f : SpatialNeckCylinder → ℝ}, Continuous f → ∀ t : ℝ,
      Continuous (fun θ : SpatialNeckSphere => f (θ, t) * a θ) := fun hf t =>
    (hf.comp (continuous_id.prodMk continuous_const)).mul ha
  have hbound : ∀ n, ‖spherePairing (h n) a κ - spherePairing h₀ a κ‖ ≤
      ε n * ((∫ θ, |a θ| ∂μS) * ∫ t, |κ t|) := by
    intro n
    unfold spherePairing
    rw [← integral_sub (spherePairing_integrable (hh n) ha hκ hκc)
      (spherePairing_integrable hh₀ ha hκ hκc)]
    have hpt : ∀ t, ‖(∫ θ, h n (θ, t) * a θ ∂μS) * κ t - (∫ θ, h₀ (θ, t) * a θ ∂μS) * κ t‖ ≤
        ε n * (∫ θ, |a θ| ∂μS) * |κ t| := by
      intro t
      rw [← sub_mul, norm_mul, Real.norm_eq_abs (κ t)]
      refine mul_le_mul_of_nonneg_right ?_ (abs_nonneg _)
      rw [← integral_sub (hint (hsl (hh n) t)) (hint (hsl hh₀ t)), ← integral_const_mul]
      refine norm_integral_le_of_norm_le ((hint ha.abs).const_mul _)
        (Eventually.of_forall fun θ => ?_)
      rw [Real.norm_eq_abs, ← sub_mul, abs_mul]
      exact mul_le_mul_of_nonneg_right (hclose n (θ, t)) (abs_nonneg _)
    calc ‖∫ t, ((∫ θ, h n (θ, t) * a θ ∂μS) * κ t - (∫ θ, h₀ (θ, t) * a θ ∂μS) * κ t)‖
        ≤ ∫ t, ε n * (∫ θ, |a θ| ∂μS) * |κ t| :=
          norm_integral_le_of_norm_le (hκi.const_mul _) (Eventually.of_forall hpt)
      _ = ε n * ((∫ θ, |a θ| ∂μS) * ∫ t, |κ t|) := by
          rw [integral_const_mul]
          ring
  rw [tendsto_iff_norm_sub_tendsto_zero]
  refine squeeze_zero (fun n => norm_nonneg _) hbound ?_
  simpa using hε.mul_const ((∫ θ, |a θ| ∂μS) * ∫ t, |κ t|)

/-- **Integration by parts in time under the integral over the sphere.** -/
theorem spherePairing_timeDeriv (f : C^∞⟮SpatialNeckCylinderModel, SpatialNeckCylinder; ℝ⟯)
    {a : SpatialNeckSphere → ℝ} (ha : Continuous a) {χ : ℝ → ℝ} (hχ : ContDiff ℝ ∞ χ)
    (hχc : HasCompactSupport χ) :
    spherePairing (timeDerivMap f) a χ = -spherePairing f a (deriv χ) := by
  have hμ : IsFiniteMeasure μS :=
    riemannianVolumeMeasure_isFiniteMeasure_of_compactSpace roundAngularMetric
  have hdχ : Continuous (deriv χ) := hχ.continuous_deriv (by simp)
  have hdχc : HasCompactSupport (deriv χ) := hχc.deriv
  have hfc : Continuous (fun q : SpatialNeckCylinder => f q) := f.contMDiff.continuous
  have hfdc : Continuous (fun q : SpatialNeckCylinder => timeDerivMap f q) :=
    (timeDerivMap f).contMDiff.continuous
  -- integrability on the product
  have hprod : ∀ {h : SpatialNeckCylinder → ℝ} {κ : ℝ → ℝ}, Continuous h → Continuous κ →
      HasCompactSupport κ → Integrable
        (Function.uncurry fun (t : ℝ) (θ : SpatialNeckSphere) => h (θ, t) * a θ * κ t)
        ((volume : Measure ℝ).prod μS) := by
    intro h κ hh hκ hκc
    have hcont : Continuous
        (Function.uncurry fun (t : ℝ) (θ : SpatialNeckSphere) => h (θ, t) * a θ * κ t) :=
      ((hh.comp (continuous_snd.prodMk continuous_fst)).mul (ha.comp continuous_snd)).mul
        (hκ.comp continuous_fst)
    refine hcont.integrable_of_hasCompactSupport
      (HasCompactSupport.intro (hκc.isCompact.prod isCompact_univ) ?_)
    rintro ⟨t, θ⟩ hp
    have ht : t ∉ tsupport κ := fun ht => hp ⟨ht, mem_univ θ⟩
    simp [Function.uncurry, image_eq_zero_of_notMem_tsupport ht]
  have hswap : ∀ {h : SpatialNeckCylinder → ℝ} {κ : ℝ → ℝ}, Continuous h → Continuous κ →
      HasCompactSupport κ → spherePairing h a κ = ∫ θ, (∫ t, h (θ, t) * a θ * κ t) ∂μS := by
    intro h κ hh hκ hκc
    unfold spherePairing
    rw [← integral_integral_swap (hprod hh hκ hκc)]
    refine integral_congr_ae (Eventually.of_forall fun t => ?_)
    exact (integral_mul_const _ _).symm
  -- integration by parts in time at a fixed point of the sphere
  have hibp : ∀ θ : SpatialNeckSphere, ∫ t, timeDerivMap f (θ, t) * a θ * χ t =
      -∫ t, f (θ, t) * a θ * deriv χ t := by
    intro θ
    have hsl : Continuous (fun t : ℝ => f (θ, t)) :=
      hfc.comp (continuous_const.prodMk continuous_id)
    have hsld : Continuous (fun t : ℝ => timeDeriv f (θ, t)) :=
      hfdc.comp (continuous_const.prodMk continuous_id)
    have h := integral_mul_deriv_eq_deriv_mul_of_integrable
      (u := fun t => f (θ, t)) (u' := fun t => timeDeriv f (θ, t)) (v := χ) (v' := deriv χ)
      (fun t _ => timeSlice_hasDerivAt f θ t)
      (fun t _ => (hχ.differentiable (by simp) t).hasDerivAt)
      ((hsl.mul hdχ).integrable_of_hasCompactSupport hdχc.mul_left)
      ((hsld.mul hχ.continuous).integrable_of_hasCompactSupport hχc.mul_left)
      ((hsl.mul hχ.continuous).integrable_of_hasCompactSupport hχc.mul_left)
    have e1 : ∫ t, timeDerivMap f (θ, t) * a θ * χ t =
        a θ * ∫ t, timeDeriv f (θ, t) * χ t := by
      rw [← integral_const_mul]
      refine integral_congr_ae (Eventually.of_forall fun t => ?_)
      simp only [timeDerivMap_apply]
      ring
    have e2 : ∫ t, f (θ, t) * a θ * deriv χ t = a θ * ∫ t, f (θ, t) * deriv χ t := by
      rw [← integral_const_mul]
      refine integral_congr_ae (Eventually.of_forall fun t => ?_)
      ring
    rw [e1, e2, h]
    ring
  rw [hswap hfdc hχ.continuous hχc, hswap hfc hdχ hdχc, ← integral_neg]
  exact integral_congr_ae (Eventually.of_forall hibp)

/-! ### The kernel of the shrinking factor -/

theorem continuous_shrink_kernel {χ : ℝ → ℝ} (hχ : Continuous χ) (h1 : tsupport χ ⊆ Iio 1) :
    Continuous (fun t => χ t/(2*(1-t))) := by
  rw [continuous_iff_continuousAt]
  intro t
  by_cases ht : t ∈ tsupport χ
  · have hne : 2*(1-t) ≠ 0 := by
      have h := h1 ht
      simp only [mem_Iio] at h
      intro h0
      linarith
    exact hχ.continuousAt.div₀ (by fun_prop) hne
  · refine (continuousAt_const (y := (0:ℝ))).congr ?_
    filter_upwards [(isClosed_tsupport χ).isOpen_compl.mem_nhds ht] with s hs
    simp [image_eq_zero_of_notMem_tsupport hs]

theorem hasCompactSupport_shrink_kernel {χ : ℝ → ℝ} (hχc : HasCompactSupport χ) :
    HasCompactSupport (fun t => χ t/(2*(1-t))) :=
  HasCompactSupport.intro hχc.isCompact
    (fun t ht => by simp [image_eq_zero_of_notMem_tsupport ht])

/-! ### The identities for trial families -/

/-- The pairing of the tangential trial family with a smooth field. -/
theorem trialW_pair (f₁ f₂ : C^∞⟮SpatialNeckCylinderModel, SpatialNeckCylinder; ℝ⟯)
    (E₁ E₂ Z : SphereVector) (t : ℝ) :
    ∫ θ, roundAngularMetric.inner θ (trialW f₁ f₂ E₁ E₂ t θ) (Z θ) ∂μS =
      (∫ θ, f₁ (θ, t) * roundAngularMetric.inner θ (E₁ θ) (Z θ) ∂μS) +
        ∫ θ, f₂ (θ, t) * roundAngularMetric.inner θ (E₂ θ) (Z θ) ∂μS := by
  have hμ : IsFiniteMeasure μS :=
    riemannianVolumeMeasure_isFiniteMeasure_of_compactSpace roundAngularMetric
  have hi : ∀ (f : C^∞⟮SpatialNeckCylinderModel, SpatialNeckCylinder; ℝ⟯) (E : SphereVector),
      Integrable (fun θ => f (θ, t) * roundAngularMetric.inner θ (E θ) (Z θ)) μS := fun f E =>
    ((f.contMDiff.continuous.comp (continuous_id.prodMk continuous_const)).mul
      (contMDiff_metric_inner roundAngularMetric E Z).continuous).integrable_of_hasCompactSupport
      (HasCompactSupport.of_compactSpace _)
  rw [← integral_add (hi f₁ E₁) (hi f₂ E₂)]
  refine integral_congr_ae (Eventually.of_forall fun θ => ?_)
  simp only [trialW_apply, map_add, map_smul, add_apply, smul_apply, smul_eq_mul]

/-- **The vector identity for a trial family.** -/
theorem trial_vector_identity (f₁ f₂ : C^∞⟮SpatialNeckCylinderModel, SpatialNeckCylinder; ℝ⟯)
    (E₁ E₂ Y : SphereVector) {χ : ℝ → ℝ} (hχ : ContDiff ℝ ∞ χ) (hχc : HasCompactSupport χ)
    (hχ1 : tsupport χ ⊆ Iio 1) :
    ∫ t, χ t * (∫ θ, roundAngularMetric.inner θ (Y θ) (trialSourceS f₁ f₂ E₁ E₂ t θ) ∂μS) =
      (spherePairing f₁ (fun θ => roundAngularMetric.inner θ (E₁ θ) (Y θ)) (deriv χ) +
        spherePairing f₂ (fun θ => roundAngularMetric.inner θ (E₂ θ) (Y θ)) (deriv χ)) +
      (spherePairing f₁ (fun θ => roundAngularMetric.inner θ (E₁ θ)
          ((sphereLap roundAngularMetric Y + Y) θ)) (fun t => χ t/(2*(1-t))) +
        spherePairing f₂ (fun θ => roundAngularMetric.inner θ (E₂ θ)
          ((sphereLap roundAngularMetric Y + Y) θ)) (fun t => χ t/(2*(1-t)))) := by
  have hμ : IsFiniteMeasure μS :=
    riemannianVolumeMeasure_isFiniteMeasure_of_compactSpace roundAngularMetric
  have hI : ∀ A B : SphereVector,
      Integrable (fun θ => roundAngularMetric.inner θ (A θ) (B θ)) μS := fun A B =>
    (contMDiff_metric_inner roundAngularMetric A B).continuous.integrable_of_hasCompactSupport
      (HasCompactSupport.of_compactSpace _)
  have hac : ∀ A B : SphereVector,
      Continuous (fun θ => roundAngularMetric.inner θ (A θ) (B θ)) := fun A B =>
    (contMDiff_metric_inner roundAngularMetric A B).continuous
  have hfc : ∀ f : C^∞⟮SpatialNeckCylinderModel, SpatialNeckCylinder; ℝ⟯,
      Continuous (fun q : SpatialNeckCylinder => f q) := fun f => f.contMDiff.continuous
  have hκ := continuous_shrink_kernel hχ.continuous hχ1
  have hκc := hasCompactSupport_shrink_kernel hχc
  -- the integral over the sphere at a fixed time
  have hpt : ∀ t, ∫ θ, roundAngularMetric.inner θ (Y θ) (trialSourceS f₁ f₂ E₁ E₂ t θ) ∂μS =
      (2*(1-t))⁻¹ * (∫ θ, roundAngularMetric.inner θ (trialW f₁ f₂ E₁ E₂ t θ)
        ((sphereLap roundAngularMetric Y + Y) θ) ∂μS) -
      ∫ θ, roundAngularMetric.inner θ
        (trialW (timeDerivMap f₁) (timeDerivMap f₂) E₁ E₂ t θ) (Y θ) ∂μS := by
    intro t
    have hsa := sphere_vector_selfAdjoint roundAngularMetric (trialW f₁ f₂ E₁ E₂ t) Y
    have e1 : ∫ θ, roundAngularMetric.inner θ (trialW f₁ f₂ E₁ E₂ t θ)
        ((sphereLap roundAngularMetric Y + Y) θ) ∂μS =
        (∫ θ, roundAngularMetric.inner θ
          (sphereLap roundAngularMetric (trialW f₁ f₂ E₁ E₂ t) θ) (Y θ) ∂μS) +
        ∫ θ, roundAngularMetric.inner θ (trialW f₁ f₂ E₁ E₂ t θ) (Y θ) ∂μS := by
      rw [hsa, ← integral_add (hI _ _) (hI _ _)]
      refine integral_congr_ae (Eventually.of_forall fun θ => ?_)
      change roundAngularMetric.inner θ (trialW f₁ f₂ E₁ E₂ t θ)
        (sphereLap roundAngularMetric Y θ + Y θ) = _
      rw [map_add]
    have hA : Integrable (fun θ => roundAngularMetric.inner θ
        (sphereLap roundAngularMetric (trialW f₁ f₂ E₁ E₂ t) θ) (Y θ)) μS := hI _ _
    have hB : Integrable (fun θ => roundAngularMetric.inner θ
        (trialW f₁ f₂ E₁ E₂ t θ) (Y θ)) μS := hI _ _
    have hC : Integrable (fun θ => roundAngularMetric.inner θ
        (trialW (timeDerivMap f₁) (timeDerivMap f₂) E₁ E₂ t θ) (Y θ)) μS := hI _ _
    have hs : ∀ θ, roundAngularMetric.inner θ (Y θ) (trialSourceS f₁ f₂ E₁ E₂ t θ) =
        (2*(1-t))⁻¹ * (roundAngularMetric.inner θ
            (sphereLap roundAngularMetric (trialW f₁ f₂ E₁ E₂ t) θ) (Y θ) +
          roundAngularMetric.inner θ (trialW f₁ f₂ E₁ E₂ t θ) (Y θ)) -
        roundAngularMetric.inner θ
          (trialW (timeDerivMap f₁) (timeDerivMap f₂) E₁ E₂ t θ) (Y θ) := by
      intro θ
      have hsrc : trialSourceS f₁ f₂ E₁ E₂ t θ =
          (2*(1-t))⁻¹ • (sphereLap roundAngularMetric (trialW f₁ f₂ E₁ E₂ t) θ +
            trialW f₁ f₂ E₁ E₂ t θ) -
          trialW (timeDerivMap f₁) (timeDerivMap f₂) E₁ E₂ t θ := by
        unfold trialSourceS
        rw [sphereLap_apply]
        rfl
      rw [hsrc, map_sub, map_smul, map_add, smul_eq_mul,
        roundAngularMetric.symm θ (Y θ) (sphereLap roundAngularMetric (trialW f₁ f₂ E₁ E₂ t) θ),
        roundAngularMetric.symm θ (Y θ) (trialW f₁ f₂ E₁ E₂ t θ),
        roundAngularMetric.symm θ (Y θ) (trialW (timeDerivMap f₁) (timeDerivMap f₂) E₁ E₂ t θ)]
    rw [e1, ← integral_add' hA hB, ← integral_const_mul,
      ← integral_sub ((hA.add hB).const_mul _) hC]
    exact integral_congr_ae (Eventually.of_forall hs)
  -- expansion in the frame and integration in time
  have hexp : ∀ t, χ t * (∫ θ, roundAngularMetric.inner θ (Y θ)
      (trialSourceS f₁ f₂ E₁ E₂ t θ) ∂μS) =
      ((∫ θ, f₁ (θ, t) * roundAngularMetric.inner θ (E₁ θ)
          ((sphereLap roundAngularMetric Y + Y) θ) ∂μS) * (χ t/(2*(1-t))) +
        (∫ θ, f₂ (θ, t) * roundAngularMetric.inner θ (E₂ θ)
          ((sphereLap roundAngularMetric Y + Y) θ) ∂μS) * (χ t/(2*(1-t)))) -
      ((∫ θ, timeDerivMap f₁ (θ, t) * roundAngularMetric.inner θ (E₁ θ) (Y θ) ∂μS) * χ t +
        (∫ θ, timeDerivMap f₂ (θ, t) * roundAngularMetric.inner θ (E₂ θ) (Y θ) ∂μS) * χ t) := by
    intro t
    rw [hpt t, trialW_pair, trialW_pair, div_eq_mul_inv]
    ring
  have i1 := spherePairing_integrable (hfc f₁) (hac E₁ (sphereLap roundAngularMetric Y + Y)) hκ hκc
  have i2 := spherePairing_integrable (hfc f₂) (hac E₂ (sphereLap roundAngularMetric Y + Y)) hκ hκc
  have i3 := spherePairing_integrable (hfc (timeDerivMap f₁)) (hac E₁ Y) hχ.continuous hχc
  have i4 := spherePairing_integrable (hfc (timeDerivMap f₂)) (hac E₂ Y) hχ.continuous hχc
  have key : ∫ t, χ t * (∫ θ, roundAngularMetric.inner θ (Y θ)
      (trialSourceS f₁ f₂ E₁ E₂ t θ) ∂μS) =
      ((∫ t, (∫ θ, f₁ (θ, t) * roundAngularMetric.inner θ (E₁ θ)
          ((sphereLap roundAngularMetric Y + Y) θ) ∂μS) * (χ t/(2*(1-t)))) +
        ∫ t, (∫ θ, f₂ (θ, t) * roundAngularMetric.inner θ (E₂ θ)
          ((sphereLap roundAngularMetric Y + Y) θ) ∂μS) * (χ t/(2*(1-t)))) -
      ((∫ t, (∫ θ, timeDerivMap f₁ (θ, t) * roundAngularMetric.inner θ (E₁ θ) (Y θ) ∂μS) * χ t) +
        ∫ t, (∫ θ, timeDerivMap f₂ (θ, t) * roundAngularMetric.inner θ (E₂ θ) (Y θ) ∂μS) * χ t) := by
    rw [← integral_add' i1 i2, ← integral_add' i3 i4, ← integral_sub (i1.add i2) (i3.add i4)]
    exact integral_congr_ae (Eventually.of_forall hexp)
  have t3 := spherePairing_timeDeriv f₁ (hac E₁ Y) hχ hχc
  have t4 := spherePairing_timeDeriv f₂ (hac E₂ Y) hχ hχc
  unfold spherePairing at t3 t4 ⊢
  rw [key, t3, t4]
  ring

/-- **The scalar identity for a trial function.** -/
theorem trial_scalar_identity (υ : C^∞⟮SpatialNeckCylinderModel, SpatialNeckCylinder; ℝ⟯)
    (φ : SmoothScalar roundAngularMetric) {χ : ℝ → ℝ} (hχ : ContDiff ℝ ∞ χ)
    (hχc : HasCompactSupport χ) (hχ1 : tsupport χ ⊆ Iio 1) :
    ∫ t, χ t * (∫ θ, φ.toFun θ * trialSourceZ υ t θ ∂μS) =
      spherePairing υ φ.toFun (deriv χ) +
        spherePairing υ φ.laplacian.toFun (fun t => χ t/(2*(1-t))) := by
  have hμ : IsFiniteMeasure μS :=
    riemannianVolumeMeasure_isFiniteMeasure_of_compactSpace roundAngularMetric
  have hint : ∀ {f : SpatialNeckSphere → ℝ}, Continuous f → Integrable f μS := fun hf =>
    hf.integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)
  have hυc : Continuous (fun q : SpatialNeckCylinder => υ q) := υ.contMDiff.continuous
  have hυdc : Continuous (fun q : SpatialNeckCylinder => timeDerivMap υ q) :=
    (timeDerivMap υ).contMDiff.continuous
  have hκ := continuous_shrink_kernel hχ.continuous hχ1
  have hκc := hasCompactSupport_shrink_kernel hχc
  have hpt : ∀ t, ∫ θ, φ.toFun θ * trialSourceZ υ t θ ∂μS =
      (2*(1-t))⁻¹ * (∫ θ, υ (θ, t) * φ.laplacian.toFun θ ∂μS) -
        ∫ θ, timeDerivMap υ (θ, t) * φ.toFun θ ∂μS := by
    intro t
    let us : SmoothScalar roundAngularMetric := ⟨fun θ => υ (θ, t), (timeSlice υ t).contMDiff⟩
    have hsa := sphere_scalar_selfAdjoint us φ
    have hlc : Continuous us.laplacian.toFun := us.laplacian.smooth.continuous
    have hsl : Continuous (fun θ : SpatialNeckSphere => υ (θ, t)) := us.smooth.continuous
    have hsld : Continuous (fun θ : SpatialNeckSphere => timeDerivMap υ (θ, t)) :=
      hυdc.comp (continuous_id.prodMk continuous_const)
    have hus : ∫ θ, υ (θ, t) * φ.laplacian.toFun θ ∂μS =
        ∫ θ, us.laplacian.toFun θ * φ.toFun θ ∂μS := hsa.symm
    have hL : Integrable (fun θ => us.laplacian.toFun θ * φ.toFun θ) μS :=
      hint (hlc.mul φ.smooth.continuous)
    have hD : Integrable (fun θ => timeDerivMap υ (θ, t) * φ.toFun θ) μS :=
      hint (hsld.mul φ.smooth.continuous)
    have hs : ∀ θ, φ.toFun θ * trialSourceZ υ t θ =
        (2*(1-t))⁻¹ * (us.laplacian.toFun θ * φ.toFun θ) - timeDerivMap υ (θ, t) * φ.toFun θ := by
      intro θ
      unfold trialSourceZ
      have hl : us.laplacian.toFun θ = ΔG roundAngularMetric (timeSlice υ t) θ := rfl
      rw [hl, timeDerivMap_apply, div_eq_mul_inv]
      ring
    rw [hus, ← integral_const_mul, ← integral_sub (hL.const_mul _) hD]
    exact integral_congr_ae (Eventually.of_forall hs)
  have hexp : ∀ t, χ t * (∫ θ, φ.toFun θ * trialSourceZ υ t θ ∂μS) =
      (∫ θ, υ (θ, t) * φ.laplacian.toFun θ ∂μS) * (χ t/(2*(1-t))) -
        (∫ θ, timeDerivMap υ (θ, t) * φ.toFun θ ∂μS) * χ t := by
    intro t
    rw [hpt t, div_eq_mul_inv]
    ring
  have i1 := spherePairing_integrable hυc φ.laplacian.smooth.continuous hκ hκc
  have i2 := spherePairing_integrable hυdc φ.smooth.continuous hχ.continuous hχc
  have key : ∫ t, χ t * (∫ θ, φ.toFun θ * trialSourceZ υ t θ ∂μS) =
      (∫ t, (∫ θ, υ (θ, t) * φ.laplacian.toFun θ ∂μS) * (χ t/(2*(1-t)))) -
        ∫ t, (∫ θ, timeDerivMap υ (θ, t) * φ.toFun θ ∂μS) * χ t := by
    rw [← integral_sub i1 i2]
    exact integral_congr_ae (Eventually.of_forall hexp)
  have t2 := spherePairing_timeDeriv υ φ.smooth.continuous hχ hχc
  unfold spherePairing at t2 ⊢
  rw [key, t2]
  ring

end BryantVerification.CylinderVector
