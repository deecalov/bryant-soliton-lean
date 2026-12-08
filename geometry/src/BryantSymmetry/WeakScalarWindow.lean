import BryantSymmetry.WeakTangentialWindow
import DifferentialGeometry.Analysis.Heat.Smoothing.Scalar.HeatFlow

/-! The axial (scalar) part of the cylinder estimate for a function that is only weakly a
solution.

`roundSphere_window_heat_oscillation` needs a jointly smooth classical solution of
`∂ₜu = Δu/(2(1-t))`. The scalar component of a limit field is only continuous and solves the
equation weakly. For scalars the classical theory is available: the heat flow of an `L²`
datum is jointly smooth at positive times and solves the heat equation classically. So the
weak solution is identified with a classical one.

* The eigen-coefficients of a weak solution are continuous in time and solve their linear ODE
  weakly, hence are explicit (`weak_scalar_ode`).
* A continuous function whose eigen-coefficients are those of the heat flow of a continuous
  datum equals that heat flow at every point (`rough_scalar_eq_heat_flow`): the two have the
  same `L²` class, both are continuous, and the Riemannian measure is positive on open sets.
* The heat flow read in the time of the shrinking cylinder (`scalarModelFlow`) is a smooth
  classical solution on `(0, 1)`, and the accepted oscillation estimate applies to it. -/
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

/-! ### The `L²` class of a continuous function and its eigen-coefficients -/

theorem continuous_memLp_two (g : SmoothRiemannianMetric (𝓡 2) SpatialNeckSphere)
    {u : SpatialNeckSphere → ℝ} (hu : Continuous u) :
    MemLp u 2 (riemannianVolumeMeasure (I := 𝓡 2) (M := SpatialNeckSphere) g) := by
  have hμ : IsFiniteMeasure (riemannianVolumeMeasure (I := 𝓡 2) (M := SpatialNeckSphere) g) :=
    riemannianVolumeMeasure_isFiniteMeasure_of_compactSpace g
  exact hu.memLp_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)

/-- The inner product of two classes is the integral of the product of representatives. -/
theorem inner_toLp_eq_integral (g : SmoothRiemannianMetric (𝓡 2) SpatialNeckSphere)
    {f h : SpatialNeckSphere → ℝ}
    (hf : MemLp f 2 (riemannianVolumeMeasure (I := 𝓡 2) (M := SpatialNeckSphere) g))
    (hh : MemLp h 2 (riemannianVolumeMeasure (I := 𝓡 2) (M := SpatialNeckSphere) g)) :
    inner ℝ (hf.toLp f) (hh.toLp h) =
      ∫ x, h x * f x ∂(riemannianVolumeMeasure (I := 𝓡 2) (M := SpatialNeckSphere) g) := by
  rw [MeasureTheory.L2.inner_def]
  apply integral_congr_ae
  filter_upwards [hf.coeFn_toLp, hh.coeFn_toLp] with x hx1 hx2
  rw [hx1, hx2]
  simp only [RCLike.inner_apply, conj_trivial]

/-- The coefficient of the class of a continuous function against a scalar eigenfunction. -/
theorem scalar_coeff_integral (g : SmoothRiemannianMetric (𝓡 2) SpatialNeckSphere)
    {u : SpatialNeckSphere → ℝ} (hu : Continuous u) (i : TensorEigenIdx g 0 0) :
    inner ℝ (scalarEigenFunctionLp g i) ((continuous_memLp_two g hu).toLp u) =
      ∫ x, u x * (scalarEigenFunction g i).toFun x
        ∂(riemannianVolumeMeasure (I := 𝓡 2) (M := SpatialNeckSphere) g) :=
  inner_toLp_eq_integral g (scalarEigenFunction g i).memLp_two (continuous_memLp_two g hu)

/-- The eigenbasis of the tensor `L²` space, transported to functions, is the family of
scalar eigenfunctions. -/
theorem basis_inner_symm (g : SmoothRiemannianMetric (𝓡 2) SpatialNeckSphere)
    (V : Lp ℝ 2 (riemannianVolumeMeasure (I := 𝓡 2) (M := SpatialNeckSphere) g))
    (i : TensorEigenIdx g 0 0) :
    inner ℝ (tensorResolventHilbertEigenbasisSigma (tensorResolventL2_isCompactOperator g 0 0) i)
        ((tensor00ScalarL2Equiv g).symm V) = inner ℝ (scalarEigenFunctionLp g i) V := by
  rw [scalarEigenFunctionLp_eq_tensorBasis, tensorResolventHilbertEigenbasisSigma_apply,
    ← eigenvectorSmooth_toL2]
  have h := (tensor00ScalarL2Equiv g).inner_map_map
    ((eigenvectorSmooth g 0 0 i : SmoothCcTensor g 0 0) : TensorL2 0 0 g)
    ((tensor00ScalarL2Equiv g).symm V)
  rw [LinearIsometryEquiv.apply_symm_apply] at h
  exact h.symm

/-- **A continuous function with the eigen-coefficients of a heat flow is that heat flow.**
The datum `u₀` is only continuous; the flow is the classical one of its `L²` class. -/
theorem rough_scalar_eq_heat_flow (g : SmoothRiemannianMetric (𝓡 2) SpatialNeckSphere)
    {u₀ u₁ : SpatialNeckSphere → ℝ} (h₀ : Continuous u₀) (h₁ : Continuous u₁) {τ : ℝ}
    (hτ : 0 < τ)
    (hcoef : ∀ i : TensorEigenIdx g 0 0,
      ∫ x, u₁ x * (scalarEigenFunction g i).toFun x
          ∂(riemannianVolumeMeasure (I := 𝓡 2) (M := SpatialNeckSphere) g) =
        (∫ x, u₀ x * (scalarEigenFunction g i).toFun x
          ∂(riemannianVolumeMeasure (I := 𝓡 2) (M := SpatialNeckSphere) g)) *
          Real.exp (-(TensorEigenIdx.lambda i*τ)))
    (x : SpatialNeckSphere) :
    u₁ x = scalarHeatFlow g ((continuous_memLp_two g h₀).toLp u₀) τ x := by
  let μ := riemannianVolumeMeasure (I := 𝓡 2) (M := SpatialNeckSphere) g
  have hμ : IsFiniteMeasure μ := riemannianVolumeMeasure_isFiniteMeasure_of_compactSpace g
  have hpos : μ.IsOpenPosMeasure := riemannianVolumeMeasure_isOpenPosMeasure g
  have hab : τ/2 < 2*τ := by linarith
  have ha : 0 < τ/2 := by linarith
  have ht : τ ∈ Icc (τ/2) (2*τ) := ⟨by linarith, by linarith⟩
  have hslice := scalarHeatFlowSlice_toL2_eq_heatSemigroup g
    ((continuous_memLp_two g h₀).toLp u₀) hab ha ht
  have hclass : (continuous_memLp_two g h₁).toLp u₁ =
      heatSemigroup g τ ((continuous_memLp_two g h₀).toLp u₀) := by
    apply (tensor00ScalarL2Equiv g).symm.injective
    apply (tensorResolventHilbertEigenbasisSigma
      (tensorResolventL2_isCompactOperator g 0 0)).repr.injective
    ext i
    simp only [HilbertBasis.repr_apply_apply]
    have hsem : (tensor00ScalarL2Equiv g).symm
        (heatSemigroup g τ ((continuous_memLp_two g h₀).toLp u₀)) =
        tensorHeatSemigroup g 0 0 τ
          ((tensor00ScalarL2Equiv g).symm ((continuous_memLp_two g h₀).toLp u₀)) := by
      rw [LinearIsometryEquiv.symm_apply_eq, tensor00ScalarL2Equiv_tensorHeatSemigroup g hτ.le,
        LinearIsometryEquiv.apply_symm_apply]
    rw [hsem, tensorHeatSemigroup_inner_eigenbasis g 0 0 hτ.le, basis_inner_symm,
      basis_inner_symm, scalar_coeff_integral g h₁ i, scalar_coeff_integral g h₀ i, hcoef i,
      neg_mul, mul_comm]
  have hfun : u₁ =ᵐ[μ] (scalarHeatFlowSlice g ((continuous_memLp_two g h₀).toLp u₀)
      hab ha ht).toFun := by
    have h1 : (continuous_memLp_two g h₁).toLp u₁ =
        (scalarHeatFlowSlice g ((continuous_memLp_two g h₀).toLp u₀) hab ha ht).memLp_two.toLp
          (scalarHeatFlowSlice g ((continuous_memLp_two g h₀).toLp u₀) hab ha ht).toFun :=
      hclass.trans hslice.symm
    exact (MemLp.toLp_eq_toLp_iff _ _).mp h1
  have heq := Measure.eq_of_ae_eq hfun h₁
    (scalarHeatFlowSlice g ((continuous_memLp_two g h₀).toLp u₀) hab ha ht).smooth.continuous
  exact congrFun heq x

/-! ### The heat flow in the time of the shrinking cylinder -/

/-- The classical heat flow of an `L²` datum, read in the time `t ∈ (0, 1)` of the shrinking
cylinder: the logarithmic time is `-log(1-t)/2`. -/
def scalarModelFlow (g : SmoothRiemannianMetric (𝓡 2) SpatialNeckSphere)
    (U : Lp ℝ 2 (riemannianVolumeMeasure (I := 𝓡 2) (M := SpatialNeckSphere) g))
    (t : ℝ) (y : SpatialNeckSphere) : ℝ :=
  scalarHeatFlow g U (-Real.log (1-t)/2) y

theorem neg_half_log_pos {t : ℝ} (ht : t ∈ Ioo (0:ℝ) 1) : 0 < -Real.log (1-t)/2 := by
  have h := Real.log_neg (by linarith [ht.2] : (0:ℝ) < 1-t) (by linarith [ht.1])
  linarith

theorem neg_half_log_hasDerivAt {t : ℝ} (ht : t < 1) :
    HasDerivAt (fun r : ℝ => -Real.log (1-r)/2) (1/(2*(1-t))) t := by
  have h1t : (1:ℝ)-t ≠ 0 := (sub_pos.mpr ht).ne'
  have h1 : HasDerivAt (fun x : ℝ => 1-x) (-1) t := by
    simpa using (hasDerivAt_id t).const_sub 1
  have h2 := ((h1.log h1t).neg).div_const 2
  refine h2.congr_deriv ?_
  field_simp

theorem scalarModelFlow_smoothOn (g : SmoothRiemannianMetric (𝓡 2) SpatialNeckSphere)
    (U : Lp ℝ 2 (riemannianVolumeMeasure (I := 𝓡 2) (M := SpatialNeckSphere) g)) :
    ContMDiffOn (𝓘(ℝ, ℝ).prod (𝓡 2)) 𝓘(ℝ, ℝ) ∞
      (fun p : ℝ × SpatialNeckSphere => scalarModelFlow g U p.1 p.2) (Ioo 0 1 ×ˢ univ) := by
  intro p hp
  apply ContMDiffAt.contMDiffWithinAt
  have ht : p.1 ∈ Ioo (0:ℝ) 1 := hp.1
  have hτ := neg_half_log_pos ht
  have hH := scalarHeatFlowTensor_contMDiffOn_top g ((tensor00ScalarL2Equiv g).symm U)
    (scalar_eigen_tail g) (a := (-Real.log (1-p.1)/2)/2) (b := 2*(-Real.log (1-p.1)/2))
    (by linarith) (by linarith)
  have hHat : ContMDiffAt (𝓘(ℝ, ℝ).prod (𝓡 2)) 𝓘(ℝ, ℝ) ∞
      (fun q : ℝ × SpatialNeckSphere =>
        scalarHeatFlowTensor g ((tensor00ScalarL2Equiv g).symm U) q.1 q.2)
      (-Real.log (1-p.1)/2, p.2) :=
    hH.contMDiffAt (prod_mem_nhds (Icc_mem_nhds (by linarith) (by linarith)) univ_mem)
  have h1 : ContMDiffAt 𝓘(ℝ, ℝ) 𝓘(ℝ, ℝ) ∞ (fun r : ℝ => -Real.log (1-r)/2) p.1 := by
    have hne : (1:ℝ)-p.1 ≠ 0 := by linarith [ht.2]
    have hc : ContDiffAt ℝ ∞ (fun r : ℝ => -Real.log (1-r)/2) p.1 :=
      ((contDiffAt_const.sub contDiffAt_id).log hne).neg.div_const 2
    exact hc.contMDiffAt
  have hφ : ContMDiffAt (𝓘(ℝ, ℝ).prod (𝓡 2)) (𝓘(ℝ, ℝ).prod (𝓡 2)) ∞
      (fun q : ℝ × SpatialNeckSphere => (-Real.log (1-q.1)/2, q.2)) p :=
    (h1.comp p contMDiffAt_fst).prodMk contMDiffAt_snd
  exact hHat.comp p hφ

theorem scalarModelFlow_hasDerivAt (g : SmoothRiemannianMetric (𝓡 2) SpatialNeckSphere)
    (U : Lp ℝ 2 (riemannianVolumeMeasure (I := 𝓡 2) (M := SpatialNeckSphere) g))
    {t : ℝ} (ht : t ∈ Ioo (0:ℝ) 1) (y : SpatialNeckSphere)
    (hsm : ContMDiff (𝓡 2) 𝓘(ℝ, ℝ) ∞ (scalarModelFlow g U t)) :
    HasDerivAt (fun r => scalarModelFlow g U r y)
      (ΔG g ⟨scalarModelFlow g U t, hsm⟩ y / (2*(1-t))) t := by
  have hτ := neg_half_log_pos ht
  have hab : (-Real.log (1-t)/2)/2 < 2*(-Real.log (1-t)/2) := by linarith
  have ha : 0 < (-Real.log (1-t)/2)/2 := by linarith
  have hd := scalarHeatFlowTensor_hasDerivAt g ((tensor00ScalarL2Equiv g).symm U)
    (scalar_eigen_tail g) hab ha (t := -Real.log (1-t)/2) ⟨by linarith, by linarith⟩ y
  have hl := scalarHeatFlowTensor_laplacian_eq_time_deriv g ((tensor00ScalarL2Equiv g).symm U)
    (scalar_eigen_tail g) hab ha (t := -Real.log (1-t)/2) ⟨by linarith, by linarith⟩ y
  rw [← hl] at hd
  have hlev : laplacian (I := 𝓡 2) (LeviCivita (I := 𝓡 2) g) g (scalarModelFlow g U t) y =
      ΔG g ⟨scalarModelFlow g U t, hsm⟩ y := laplacian_levi_eq g hsm y
  have hc := HasDerivAt.comp t hd (neg_half_log_hasDerivAt ht.2)
  refine hc.congr_deriv ?_
  rw [← hlev]
  change laplacian (I := 𝓡 2) (LeviCivita (I := 𝓡 2) g) g (scalarModelFlow g U t) y *
    (1/(2*(1-t))) = _
  ring

/-! ### The oscillation estimate for a weak solution -/

/-- **The axial part in the time of an ancient limit, weak form.** `u s` is a continuous
function on the round sphere for each time of the window `(1-λ, 0)`, with `u² ≤ B` on the
window. Its eigen-coefficients are continuous in time and solve `c' = -μ/(2(1-s))·c` weakly.
Then on `[1-λ/2, 0)` the function is within `12π²·B·(1-s)/λ` (squared) of a constant. -/
theorem weak_scalar_oscillation_limit_window {lam : ℝ} (_hlam : 1 < lam)
    (u : ℝ → SpatialNeckSphere → ℝ)
    (hcont : ∀ s ∈ Ioo (1-lam) 0, Continuous (u s))
    (hcoeff : ∀ i : TensorEigenIdx (roundMetric (E := EuclideanSpace ℝ (Fin 3)) (n := 2)) 0 0,
      ContinuousOn (fun s => ∫ x, u s x *
        (scalarEigenFunction (roundMetric (E := EuclideanSpace ℝ (Fin 3)) (n := 2)) i).toFun x
          ∂(riemannianVolumeMeasure (I := 𝓡 2) (M := SpatialNeckSphere)
            (roundMetric (E := EuclideanSpace ℝ (Fin 3)) (n := 2)))) (Ioo (1-lam) 0))
    (hweak : ∀ (i : TensorEigenIdx (roundMetric (E := EuclideanSpace ℝ (Fin 3)) (n := 2)) 0 0)
      (χ : ℝ → ℝ), ContDiff ℝ ∞ χ → HasCompactSupport χ → tsupport χ ⊆ Ioo (1-lam) 0 →
      ∫ s, (∫ x, u s x *
          (scalarEigenFunction (roundMetric (E := EuclideanSpace ℝ (Fin 3)) (n := 2)) i).toFun x
            ∂(riemannianVolumeMeasure (I := 𝓡 2) (M := SpatialNeckSphere)
              (roundMetric (E := EuclideanSpace ℝ (Fin 3)) (n := 2)))) * deriv χ s =
        ∫ s, TensorEigenIdx.lambda i/(2*(1-s)) * (∫ x, u s x *
          (scalarEigenFunction (roundMetric (E := EuclideanSpace ℝ (Fin 3)) (n := 2)) i).toFun x
            ∂(riemannianVolumeMeasure (I := 𝓡 2) (M := SpatialNeckSphere)
              (roundMetric (E := EuclideanSpace ℝ (Fin 3)) (n := 2)))) * χ s)
    {B : ℝ} (hB : 0 ≤ B) (hbound : ∀ s ∈ Ioo (1-lam) 0, ∀ y, (u s y)^2 ≤ B)
    {s : ℝ} (hs : s ∈ Ico (1-lam/2) 0) :
    ∃ c : ℝ, ∀ y, (u s y - c)^2 ≤ 12*Real.pi^2*B*((1-s)/lam) := by
  have hl2 : 2 < lam := by linarith [hs.1, hs.2]
  have hl0 : 0 < lam := by linarith
  have hsI : s ∈ Ioo (1-lam) 0 := ⟨by linarith [hs.1], hs.2⟩
  have hpi : (9:ℝ) < Real.pi^2 := by nlinarith [Real.pi_gt_three]
  by_cases htriv : 3/8 ≤ (1-s)/lam
  · refine ⟨0, fun y => ?_⟩
    rw [sub_zero]
    have h1 := hbound s hsI y
    have h2 : B*1 ≤ B*(12*Real.pi^2*((1-s)/lam)) := by
      apply mul_le_mul_of_nonneg_left _ hB
      nlinarith
    calc (u s y)^2 ≤ B*1 := by linarith
      _ ≤ B*(12*Real.pi^2*((1-s)/lam)) := h2
      _ = 12*Real.pi^2*B*((1-s)/lam) := by ring
  · have hsl : 1-s < 3/8*lam := (div_lt_iff₀ hl0).mp (not_le.mp htriv)
    have hl83 : 8/3 < lam := by linarith [hs.2]
    have hs0 : 1-3*lam/4 ∈ Ioo (1-lam) 0 := ⟨by linarith, by linarith⟩
    -- the weak solution is the model flow of its class at the time `1-3λ/4`
    have hid : ∀ t ∈ Ioo (0:ℝ) (1-4/(3*lam)), ∀ y,
        u (1-(3*lam/4)*(1-t)) y =
          scalarModelFlow (roundMetric (E := EuclideanSpace ℝ (Fin 3)) (n := 2))
            ((continuous_memLp_two _ (hcont _ hs0)).toLp (u (1-3*lam/4))) t y := by
      intro t ht y
      have h4 : 4/(3*lam) < 1-t := by linarith [ht.2]
      have h5 : 1 < (3*lam/4)*(1-t) := by
        have h6 := mul_lt_mul_of_pos_left h4 (by positivity : (0:ℝ) < 3*lam/4)
        have h7 : 3*lam/4*(4/(3*lam)) = 1 := by field_simp
        linarith
      have ht1 : t ∈ Ioo (0:ℝ) 1 := ⟨ht.1, by
        have : 0 < 4/(3*lam) := by positivity
        linarith [ht.2]⟩
      have hs1 : 1-(3*lam/4)*(1-t) ∈ Ioo (1-lam) 0 := by
        constructor
        · nlinarith [ht.1]
        · linarith
      refine rough_scalar_eq_heat_flow _ (hcont _ hs0) (hcont _ hs1) (neg_half_log_pos ht1)
        (fun i => ?_) y
      have hk : ContDiffOn ℝ ∞ (fun r : ℝ => TensorEigenIdx.lambda i/(2*(1-r)))
          (Ioo (1-lam) 0) := by
        apply ContDiffOn.div contDiffOn_const (by fun_prop)
        intro r hr
        have h2 : 0 < 2*(1-r) := by linarith [hr.2]
        exact h2.ne'
      have hode := weak_scalar_ode
        (c := fun r => ∫ x, u r x *
          (scalarEigenFunction (roundMetric (E := EuclideanSpace ℝ (Fin 3)) (n := 2)) i).toFun x
            ∂(riemannianVolumeMeasure (I := 𝓡 2) (M := SpatialNeckSphere)
              (roundMetric (E := EuclideanSpace ℝ (Fin 3)) (n := 2))))
        (k := fun r => TensorEigenIdx.lambda i/(2*(1-r)))
        (hcoeff i) hk (hweak i) hs0 hs1
      beta_reduce at hode
      rw [integral_shrinking_rate _ (by linarith [hs0.2]) (by linarith [hs1.2])] at hode
      have hlog : (Real.log (1-(1-3*lam/4)) - Real.log (1-(1-(3*lam/4)*(1-t))))/2 =
          -Real.log (1-t)/2 := by
        have e1 : 1-(1-3*lam/4) = 3*lam/4 := by ring
        have e2 : 1-(1-(3*lam/4)*(1-t)) = (3*lam/4)*(1-t) := by ring
        rw [e1, e2, Real.log_mul (by positivity) (by linarith [ht1.2])]
        ring
      rw [hlog] at hode
      exact hode
    have hvs := scalarModelFlow_smoothOn (roundMetric (E := EuclideanSpace ℝ (Fin 3)) (n := 2))
      ((continuous_memLp_two _ (hcont _ hs0)).toLp (u (1-3*lam/4)))
    have hT : (1/2:ℝ) < 1-4/(3*lam) := by
      have : 4/(3*lam) < 1/2 := by
        rw [div_lt_iff₀ (by positivity)]
        linarith
      linarith
    have hearly : ∀ t ∈ Ioc (0:ℝ) (1/2), ∀ y,
        (scalarModelFlow (roundMetric (E := EuclideanSpace ℝ (Fin 3)) (n := 2))
          ((continuous_memLp_two _ (hcont _ hs0)).toLp (u (1-3*lam/4))) t y)^2 ≤ B := by
      intro t ht y
      have htT : t ∈ Ioo (0:ℝ) (1-4/(3*lam)) := ⟨ht.1, by linarith [ht.2]⟩
      rw [← hid t htT y]
      refine hbound _ ⟨?_, ?_⟩ y
      · nlinarith [ht.1]
      · nlinarith [ht.2]
    have hosc := roundSphere_window_heat_oscillation
      (scalarModelFlow (roundMetric (E := EuclideanSpace ℝ (Fin 3)) (n := 2))
        ((continuous_memLp_two _ (hcont _ hs0)).toLp (u (1-3*lam/4))))
      (T := 1) le_rfl hvs hB
      (fun t ht y => scalarModelFlow_hasDerivAt _ _ ht y _) hearly
    -- the model time of `s`
    have h1s : 1 < 1-s := by linarith [hs.2]
    have hq : (1-s)/(3*lam/4) = 4/3*((1-s)/lam) := by
      field_simp
    have ht : 1-(1-s)/(3*lam/4) ∈ Ico (1/2:ℝ) 1 := by
      rw [hq]
      constructor
      · linarith
      · have : 0 < (1-s)/lam := div_pos (by linarith) hl0
        linarith
    have htT : 1-(1-s)/(3*lam/4) ∈ Ioo (0:ℝ) (1-4/(3*lam)) := by
      constructor
      · linarith [ht.1]
      · have h8 : 4/(3*lam) < (1-s)/(3*lam/4) := by
          rw [div_lt_div_iff₀ (by positivity) (by positivity)]
          nlinarith
        linarith
    have hst : 1-(3*lam/4)*(1-(1-(1-s)/(3*lam/4))) = s := by
      field_simp
      ring
    let p : SpatialNeckSphere := Classical.arbitrary SpatialNeckSphere
    refine ⟨u s p, fun y => ?_⟩
    have h := hosc _ ht p y
    rw [← hid _ htT y, ← hid _ htT p, hst] at h
    have h1t : 1-(1-(1-s)/(3*lam/4)) = 4/3*((1-s)/lam) := by
      rw [hq]
      ring
    have hnn : 0 ≤ 4/3*((1-s)/lam) := by
      have : 0 < (1-s)/lam := div_pos (by linarith) hl0
      linarith
    rw [h1t] at h
    have hsq := pow_le_pow_left₀ (abs_nonneg _) h 2
    rw [sq_abs, mul_pow, mul_pow, mul_pow, Real.sq_sqrt hB, Real.sq_sqrt hnn] at hsq
    calc (u s y - u s p)^2 ≤ 3^2*Real.pi^2*B*(4/3*((1-s)/lam)) := hsq
      _ = 12*Real.pi^2*B*((1-s)/lam) := by ring

end BryantVerification.CylinderVector
