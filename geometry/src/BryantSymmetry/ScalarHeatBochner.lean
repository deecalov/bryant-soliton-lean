import BryantSymmetry.KillingIntegrationPrerequisites
import DifferentialGeometry.Analysis.Parabolic.Harnack.LiYau

noncomputable section
open Bundle Manifold Set
open scoped Manifold ContDiff Topology

namespace BryantVerification.CylinderHeat
open DifferentialGeometry DifferentialGeometry.Geometry.Operator
open DifferentialGeometry.Geometry.Curvature
open DifferentialGeometry.Geometry.Connection
open DifferentialGeometry.Analysis.Parabolic.Harnack
open DifferentialGeometry.Integral.DivergenceTheorem

set_option maxHeartbeats 1400000
set_option backward.isDefEq.respectTransparency false
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace

variable {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]
  [FiniteDimensional ℝ E] [NeZero (Module.finrank ℝ E)]
  {H : Type*} [TopologicalSpace H] {I : ModelWithCorners ℝ E H}
  [I.Boundaryless] {M : Type*} [TopologicalSpace M] [ChartedSpace H M]
  [IsManifold I ∞ M] [T2Space M]

abbrev SmoothScalarFamily (u : ℝ → M → ℝ) : Prop :=
  ContMDiff (𝓘(ℝ, ℝ).prod I) 𝓘(ℝ, ℝ) ∞ (fun p : ℝ × M => u p.1 p.2)

omit [FiniteDimensional ℝ E] [NeZero (Module.finrank ℝ E)] [I.Boundaryless]
  [IsManifold I ∞ M] [T2Space M] in
theorem scalarFamily_slice {u : ℝ → M → ℝ} (hu : SmoothScalarFamily (I := I) u)
    (t : ℝ) : ContMDiff I 𝓘(ℝ, ℝ) ∞ (u t) :=
  hu.comp (contMDiff_const.prodMk contMDiff_id)

/-- The energy is the squared norm of the actual metric gradient. -/
def gradientEnergy (g : SmoothRiemannianMetric I M) (u : ℝ → M → ℝ)
    (t : ℝ) (x : M) : ℝ := normGradSqFun g (u t) x

omit [NeZero (Module.finrank ℝ E)] [I.Boundaryless] [T2Space M] in
theorem gradientEnergy_nonneg (g : SmoothRiemannianMetric I M)
    (u : ℝ → M → ℝ) (t : ℝ) (x : M) : 0 ≤ gradientEnergy g u t x :=
  metric_inner_self_nonneg g x _

omit [NeZero (Module.finrank ℝ E)] [T2Space M] in
theorem gradientEnergy_smooth (g : SmoothRiemannianMetric I M)
    {u : ℝ → M → ℝ} (hu : SmoothScalarFamily (I := I) u) :
    SmoothScalarFamily (I := I) (gradientEnergy g u) := by
  have hh := normGradSqFun_contMDiffOn (D := RealTimeInterval.univ 0) g u hu.contMDiffOn
  apply contMDiffOn_univ.mp
  simpa only [RealTimeInterval.univ, univ_prod_univ, gradientEnergy] using hh

omit [NeZero (Module.finrank ℝ E)] [T2Space M] in
/-- Differentiation of the gradient norm is derived from mixed-derivative
commutation and the fixed metric, not assumed as an energy certificate. -/
theorem gradientEnergy_hasDerivAt (g : SmoothRiemannianMetric I M)
    {u : ℝ → M → ℝ} (hu : SmoothScalarFamily (I := I) u) (t : ℝ) (x : M) :
    HasDerivAt (fun s => gradientEnergy g u s x)
      (2 * g.inner x (gradFun g (u t) x)
        (gradFun g (fun y => deriv (fun s => u s y) t) x)) t := by
  let : NormedAddCommGroup (TangentSpace I x) := inferInstanceAs (NormedAddCommGroup E)
  let : NormedSpace ℝ (TangentSpace I x) := inferInstanceAs (NormedSpace ℝ E)
  have hg := gradientFun_time_deriv (D := RealTimeInterval.univ 0) g u
    hu.contMDiffOn (t := t) (by trivial) (x := x)
  let : NormedAddCommGroup (TangentSpace I x →L[ℝ] TangentSpace I x →L[ℝ] ℝ) :=
    inferInstanceAs (NormedAddCommGroup (E →L[ℝ] E →L[ℝ] ℝ))
  let : NormedSpace ℝ (TangentSpace I x →L[ℝ] TangentSpace I x →L[ℝ] ℝ) :=
    inferInstanceAs (NormedSpace ℝ (E →L[ℝ] E →L[ℝ] ℝ))
  have hd := (g.inner x).hasDerivAt_of_bilinear (fun _ => hg) (fun _ => hg)
  have heq : g.inner x (gradientFun g (fun y => deriv (fun s => u s y) t) x)
      (gradientFun g (u t) x) +
      g.inner x (gradientFun g (u t) x)
        (gradientFun g (fun y => deriv (fun s => u s y) t) x) =
      2 * g.inner x (gradFun g (u t) x)
        (gradFun g (fun y => deriv (fun s => u s y) t) x) := by
    simp only [gradient_eq_gradFun]
    rw [g.symm x (gradFun g (fun y => deriv (fun s => u s y) t) x)]
    ring
  have hd' := hd.congr_deriv ((add_comm _ _).trans heq)
  simpa only [gradientEnergy, normGradSqFun, gradient_eq_gradFun] using hd'

/-- The Bochner evolution identity for a genuine scalar heat solution. -/
theorem heat_gradientEnergy_identity (g : SmoothRiemannianMetric I M)
    {u : ℝ → M → ℝ} (hu : SmoothScalarFamily (I := I) u) (t : ℝ)
    (hpde : ∀ y, HasDerivAt (fun s => u s y)
      (ΔG g ⟨u t, scalarFamily_slice hu t⟩ y) t) (x : M) :
    deriv (fun s => gradientEnergy g u s x) t =
      ΔG g ⟨gradientEnergy g u t, scalarFamily_slice (gradientEnergy_smooth g hu) t⟩ x -
        2 * chartHessFrobeniusSq g (u t) x -
        2 * ricciTensor g x (gradFun g (u t) x) (gradFun g (u t) x) := by
  have hd := (gradientEnergy_hasDerivAt g hu t x).deriv
  have heq : (fun y => deriv (fun s => u s y) t) = ΔG g ⟨u t, scalarFamily_slice hu t⟩ :=
    funext fun y => (hpde y).deriv
  rw [heq] at hd
  have hb := bochner_pointwise_concrete_metric g (scalarFamily_slice hu t) x
  change ΔG g ⟨gradientEnergy g u t, _⟩ x = _ at hb
  linarith

theorem heat_gradientEnergy_inequality (g : SmoothRiemannianMetric I M)
    {u : ℝ → M → ℝ} (hu : SmoothScalarFamily (I := I) u) {k : ℝ}
    (hRic : ∀ x v, k * g.inner x v v ≤ ricciTensor g x v v) (t : ℝ)
    (hpde : ∀ y, HasDerivAt (fun s => u s y)
      (ΔG g ⟨u t, scalarFamily_slice hu t⟩ y) t) (x : M) :
    deriv (fun s => gradientEnergy g u s x) t ≤
      ΔG g ⟨gradientEnergy g u t, scalarFamily_slice (gradientEnergy_smooth g hu) t⟩ x -
        2 * k * gradientEnergy g u t x := by
  rw [heat_gradientEnergy_identity g hu t hpde x]
  have hh := chartHessFrobeniusSq_nonneg g (scalarFamily_slice hu t) x
  have hr := hRic x (gradFun g (u t) x)
  change k * gradientEnergy g u t x ≤ _ at hr
  linarith

/-- Time-dependent diffusivity is evaluated at the current time; the spatial
gradient therefore differentiates only the heat slice. -/
theorem scaled_heat_gradientEnergy_inequality (g : SmoothRiemannianMetric I M)
    {u : ℝ → M → ℝ} (hu : SmoothScalarFamily (I := I) u) {k c : ℝ}
    (hc : 0 ≤ c) (hRic : ∀ x v, k * g.inner x v v ≤ ricciTensor g x v v) (t : ℝ)
    (hpde : ∀ y, HasDerivAt (fun s => u s y)
      (c * ΔG g ⟨u t, scalarFamily_slice hu t⟩ y) t) (x : M) :
    deriv (fun s => gradientEnergy g u s x) t ≤ c *
      (ΔG g ⟨gradientEnergy g u t, scalarFamily_slice (gradientEnergy_smooth g hu) t⟩ x -
        2 * k * gradientEnergy g u t x) := by
  have hd := (gradientEnergy_hasDerivAt g hu t x).deriv
  have heq : (fun y => deriv (fun s => u s y) t) =
      c • (ΔG g ⟨u t, scalarFamily_slice hu t⟩) := funext fun y => (hpde y).deriv
  rw [heq, DifferentialGeometry.Geometry.Operator.gradFun_const_smul g c
    ((Δ_g_contMDiff g ⟨u t, scalarFamily_slice hu t⟩).mdifferentiable (by decide) x)] at hd
  simp only [map_smul, smul_eq_mul] at hd
  have hb := bochner_pointwise_concrete_metric g (scalarFamily_slice hu t) x
  change ΔG g ⟨gradientEnergy g u t, _⟩ x = _ at hb
  have hh := chartHessFrobeniusSq_nonneg g (scalarFamily_slice hu t) x
  have hr := hRic x (gradFun g (u t) x)
  change k * gradientEnergy g u t x ≤ _ at hr
  nlinarith [mul_nonneg hc hh, mul_le_mul_of_nonneg_left hr hc]

end BryantVerification.CylinderHeat
