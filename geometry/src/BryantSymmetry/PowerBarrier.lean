import BryantSymmetry.PotentialDrift
import DifferentialGeometry.Geometry.Operator.WeightedLaplacian

noncomputable section
open Bundle Manifold Set Filter
open scoped Manifold Topology ContDiff
set_option backward.isDefEq.respectTransparency false
set_option maxHeartbeats 600000
namespace BryantVerification.Killing
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Operator
open DifferentialGeometry.Geometry.Curvature DifferentialGeometry.Geometry.Connection
open BryantVerification.UpstreamAdapter BryantVerification.Symmetry
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace

theorem power_barrier_algebra {u a C e : ℝ} (hu : 1 ≤ u) (ha : 0 ≤ a) (ha1 : a ≤ 1)
    (hC : 0 ≤ C) (he : e ≤ C) :
    a * u ^ (a - 1) * C + a * (a - 1) * u ^ (a - 2) * e ≥
      a ^ 2 * C * u ^ (a - 1) := by
  have hu0 : 0 < u := by linarith
  have hp : u ^ (a - 1) = u ^ (a - 2) * u := by
    convert Real.rpow_add_one hu0.ne' (a - 2) using 1
    congr 1
    ring
  rw [hp]
  have hdiff : 0 ≤ u * C - e := by nlinarith
  have hh := mul_nonneg (mul_nonneg (mul_nonneg ha (sub_nonneg.mpr ha1)) hdiff)
    (Real.rpow_nonneg hu0.le (a - 2))
  nlinarith only [hh]

variable {M : Type*} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M]
  {g : SmoothRiemannianMetric (model 3) M} {f : C^∞⟮model 3, M; ℝ⟯}

def shiftedPotential (f : C^∞⟮model 3, M; ℝ⟯) (p : M) : C^∞⟮model 3, M; ℝ⟯ :=
  paperPotential f + ContMDiffMap.const (1 - paperPotential f p)

omit [T2Space M] in
theorem shiftedPotential_gradient (p : M) (x : M) :
    gradFun g (shiftedPotential f p) x = gradFun g (paperPotential f) x := by
  change gradientFun g (shiftedPotential f p) x = _
  simp only [shiftedPotential, ContMDiffMap.coe_add]
  change gradientFun g (fun y : M => paperPotential f y + (1 - paperPotential f p)) x = _
  rw [gradientFun_add g ((paperPotential f).contMDiff.mdifferentiable (by simp) x)
    mdifferentiableAt_const, gradientFun_const, add_zero]
  rfl

theorem shiftedPotential_weighted_laplacian (hs : gradientRicciSoliton g f 0)
    {C : ℝ} (hid : ∀ x, metricScalarAt g x + g.inner x (gradFun g f x) (gradFun g f x) = C)
    (p : M) (x : M) : weightedLaplacian g f (shiftedPotential f p) x = C := by
  have hh := gradientRicciSoliton_weightedLaplacian_potential hs
    (C := C) (fun y => by simpa only [zero_mul, sub_zero] using hid y) x
  simp only [mul_zero, zero_div, zero_mul, zero_sub] at hh
  have hF : paperPotential f = (-1 : ℝ) • f := by ext y; simp [paperPotential]
  rw [shiftedPotential, weightedLaplacian_add, weightedLaplacian_const, add_zero, hF,
    weightedLaplacian_const_smul, hh]
  ring

def positivePower (u : C^∞⟮model 3, M; ℝ⟯) (a : ℝ) (hu : ∀ x, 0 < u x) :
    C^∞⟮model 3, M; ℝ⟯ :=
  ⟨fun x => u x ^ a, fun x =>
    (Real.contDiffAt_rpow_const_of_ne (p := a) (hu x).ne').comp_contMDiffAt (u.contMDiff x)⟩

theorem weighted_power_barrier (u : C^∞⟮model 3, M; ℝ⟯) (hu : ∀ x, 1 ≤ u x)
    {C : ℝ} (hC : 0 ≤ C) (hLu : ∀ x, weightedLaplacian g f u x = C)
    (henergy : ∀ x, g.inner x (gradFun g u x) (gradFun g u x) ≤ C)
    {a : ℝ} (ha : 0 ≤ a) (ha1 : a ≤ 1) (x : M) :
    weightedLaplacian g f (positivePower u a (fun y => lt_of_lt_of_le zero_lt_one (hu y))) x ≥
      a ^ 2 * C * u x ^ (a - 1) := by
  have hp := weightedLaplacian_rpow g f u a (fun y => lt_of_lt_of_le zero_lt_one (hu y)) x
  change weightedLaplacian g f
    (positivePower u a (fun y => lt_of_lt_of_le zero_lt_one (hu y))) x = _ at hp
  rw [hp, hLu]
  exact power_barrier_algebra (hu x) ha ha1 hC (henergy x)

variable [SigmaCompactSpace M] {kappa : ℝ}

/-- Actual positive exhaustion and scalar barriers, derived from the original soliton input. -/
theorem steady_power_barrier (h : SteadyNoncollapsed3 g f kappa) :
    ∃ p : M, ∃ C : ℝ, 0 < C ∧ ∃ hu : ∀ x : M, 1 ≤ shiftedPotential f p x,
      (∀ x, weightedLaplacian g f (shiftedPotential f p) x = C) ∧
      ∀ a : ℝ, 0 ≤ a → a ≤ 1 → ∀ x : M,
        weightedLaplacian g f (positivePower (shiftedPotential f p) a
          (fun y => lt_of_lt_of_le zero_lt_one (hu y))) x ≥
            a ^ 2 * C * (shiftedPotential f p x) ^ (a - 1) := by
  obtain ⟨p, _hp, hmin, _huniq⟩ := steady_unique_potential_minimum h
  obtain ⟨C, hC, hid⟩ := hamilton_constant_positive h
  have hu (x : M) : 1 ≤ shiftedPotential f p x := by
    by_cases hxp : x = p
    · subst x
      change 1 ≤ paperPotential f p + (1 - paperPotential f p)
      linarith
    · have hm := hmin x hxp
      change 1 ≤ paperPotential f x + (1 - paperPotential f p)
      linarith
  have hLu := shiftedPotential_weighted_laplacian h.steady hid p
  have henergy (x : M) : g.inner x (gradFun g (shiftedPotential f p) x)
      (gradFun g (shiftedPotential f p) x) ≤ C := by
    rw [shiftedPotential_gradient, paperPotential_gradient]
    simp only [map_neg, neg_apply, neg_neg]
    linarith [hid x, steady_scalar_positive h x]
  exact ⟨p, C, hC, hu, hLu, fun a ha ha1 x =>
    weighted_power_barrier (shiftedPotential f p) hu hC.le hLu henergy ha ha1 x⟩

end BryantVerification.Killing
