import BryantSymmetry.SolitonRotationFieldsOfGap
import BryantSymmetry.ApproximateRotationsFromLevels
import BryantSymmetry.RoundSurfaceKilling
import BryantSymmetry.ProperPotential
import BryantSymmetry.LevelTransportField
import BryantSymmetry.GradientAsymptotics
import BryantSymmetry.ConvexPotential
import BryantSymmetry.Bootstrap

/-!
# The goal of the program from the roundness estimate

The final assembly, on a manifold of any universe (since Part 90, which made the modules on the
levels of the soliton universe polymorphic).  On a noncollapsed steady soliton all
the set-up hypotheses of `levelRotationFields_of_levelGap` (Part 87) are theorems of the accepted
tree and of the earlier parts:

* Hamilton's identity `R + |∇F|² = C` with `C > 0` (`hamilton_constant_positive`);
* the critical point of the potential is unique (`steady_unique_potential_minimum`);
* `R ≤ C / 2`, hence `|∇F|² ≥ C / 2`, above a level (`steady_scalar_small_on_high_potential`);
* the transport field is complete (`transportField_complete`);
* the high levels are regular, compact, simply connected and nonempty
  (`steady_level_compact_simplyConnected`);
* the potential is proper (`steady_potential_isProperMap`).

Hence the roundness estimate `LevelGap` (Lemma 2.10 of
[Brendle, arXiv 1202.1264](https://arxiv.org/abs/1202.1264)) is the only hypothesis left:

* `levelRotationFields_of_gap_noncollapsed`: `LevelRotationFields g f p` at the critical point
  from `SteadyNoncollapsed3` and `LevelGap`;
* `rotationalSymmetryGoal_of_levelGap`: the goal `RotationalSymmetryGoal f kappa` of the program
  (rotational symmetry, Theorem 1.1 of the paper in the form of `Goal.lean`) from `LevelGap`,
  by Part 62.

`LevelGap` depends on the constant of Hamilton's identity and on the critical point, so the
hypothesis is stated for every constant and every point with these properties.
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
  {g : SmoothRiemannianMetric (model 3) M} {f : C^∞⟮model 3, M; ℝ⟯}

omit [TopologicalSpace M] [ChartedSpace (Model 3) M] [IsManifold (model 3) ∞ M] [T2Space M] in
/-- From Hamilton's identity `R + N = C`: where the scalar curvature is at most half of the
constant, the square of the gradient is at least half of it. -/
theorem half_le_of_hamilton {R N C : ℝ} (hR : R ≤ C / 2) (hid : R + N = C) : C / 2 ≤ N := by
  linarith

/-- **`LevelRotationFields` on a noncollapsed steady soliton from `LevelGap` alone**, at the
critical point of the potential. -/
theorem levelRotationFields_of_gap_noncollapsed [SigmaCompactSpace M] {kappa : ℝ}
    (h : SteadyNoncollapsed3 g f kappa)
    (hgap : ∀ (C : ℝ) (p : M)
      (hcrit : ∀ q : M, mfderiv (model 3) 𝓘(ℝ, ℝ) (paperPotential f : M → ℝ) q = 0 → q = p),
      0 < C →
      (∀ x : M, metricScalarAt g x +
        g.inner x (gradFun g (paperPotential f) x) (gradFun g (paperPotential f) x) = C) →
      LevelGap g f C p hcrit)
    {p : M} (hp : mfderiv (model 3) 𝓘(ℝ, ℝ) (paperPotential f : M → ℝ) p = 0) :
    LevelRotationFields g f p := by
  -- Hamilton's identity
  obtain ⟨C, hCpos, hid⟩ := hamilton_constant_positive h
  have hC : ∀ x : M, metricScalarAt g x +
      g.inner x (gradFun g (paperPotential f) x) (gradFun g (paperPotential f) x) = C := by
    intro x
    have h0 := hid x
    rw [← normGradSq_paperPotential (g := g) (f := f) x] at h0
    exact h0
  -- the critical point
  obtain ⟨p₀, -, -, huniq⟩ := steady_unique_potential_minimum h
  obtain rfl : p = p₀ := huniq p hp
  -- the cut-offs and the level
  obtain ⟨aR, haR⟩ := steady_scalar_small_on_high_potential h (half_pos hCpos)
  obtain ⟨aL, haL⟩ := SphereKilling.steady_level_compact_simplyConnected h
  have hpa : paperPotential f p < max (paperPotential f p) aR + 1 := by
    linarith [le_max_left (paperPotential f p) aR]
  have h01 : max (paperPotential f p) aR + 1 < max (paperPotential f p) aR + 2 := by linarith
  have har : max (paperPotential f p) aR + 2 <
      max (max (paperPotential f p) aR + 2) aL + 1 := by
    linarith [le_max_left (max (paperPotential f p) aR + 2) aL]
  have hrL : aL < max (max (paperPotential f p) aR + 2) aL + 1 := by
    linarith [le_max_right (max (paperPotential f p) aR + 2) aL]
  have hN : ∀ x : M, max (paperPotential f p) aR + 1 ≤ paperPotential f x →
      C / 2 ≤ normGradSqFun g (paperPotential f) x := by
    intro x hx
    exact half_le_of_hamilton (haR x (by linarith [le_max_right (paperPotential f p) aR])) (hC x)
  have hlow : ∀ x : M, max (paperPotential f p) aR + 2 ≤ paperPotential f x →
      C / 2 ≤ normGradSqFun g (paperPotential f) x := fun x hx => hN x (by linarith)
  have hc := transportField_complete h huniq hCpos hpa h01 hN
  obtain ⟨hreg, hcompact, hsc⟩ := haL _ hrL
  have := hcompact
  have := hsc
  have : Nonempty (LevelSetSpace (paperPotential f)
      (max (max (paperPotential f p) aR + 2) aL + 1)) :=
    (inferInstance : PathConnectedSpace (LevelSetSpace (paperPotential f)
      (max (max (paperPotential f p) aR + 2) aL + 1))).nonempty
  exact levelRotationFields_of_levelGap h hCpos hC huniq (hgap C p huniq hCpos hC) hpa h01 har
    hc hreg (steady_potential_isProperMap h) (half_pos hCpos) hlow

end BryantVerification.LevelLift

namespace BryantVerification.Symmetry
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Operator
open DifferentialGeometry.Geometry.Curvature
open BryantVerification.UpstreamAdapter BryantVerification.Killing BryantVerification.Roundness
open BryantVerification.LevelLift
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace

variable {M : Type*} [MetricSpace M] [CompleteSpace M]
  [ChartedSpace (Model 3) M] [IsManifold (model 3) ∞ M]
  [RiemannianBundle (fun p : M => TangentSpace (model 3) p)]
  [IsContMDiffRiemannianBundle (model 3) ∞ (Model 3) (fun p : M => TangentSpace (model 3) p)]
  [IsRiemannianManifold (model 3) M] [SigmaCompactSpace M]

/-- **The goal of the program from the roundness estimate.**  On a three-manifold of any
universe: if every steady noncollapsed soliton structure on it satisfies `LevelGap`
(Lemma 2.10) for the constant of Hamilton's identity at its critical point, then the rotational
symmetry `RotationalSymmetryGoal f kappa` holds. -/
theorem rotationalSymmetryGoal_of_levelGap (f : C^∞⟮model 3, M; ℝ⟯) (kappa : ℝ)
    (hgap : SteadyNoncollapsed3 (smoothMetric (N := 3) (M := M)) f kappa →
      ∀ (C : ℝ) (p : M)
        (hcrit : ∀ q : M, mfderiv (model 3) 𝓘(ℝ, ℝ) (paperPotential f : M → ℝ) q = 0 → q = p),
        0 < C →
        (∀ x : M, metricScalarAt (smoothMetric (N := 3) (M := M)) x +
          (smoothMetric (N := 3) (M := M)).inner x
            (gradFun (smoothMetric (N := 3) (M := M)) (paperPotential f) x)
            (gradFun (smoothMetric (N := 3) (M := M)) (paperPotential f) x) = C) →
        LevelGap (smoothMetric (N := 3) (M := M)) f C p hcrit) :
    RotationalSymmetryGoal f kappa :=
  rotationalSymmetryGoal_of_levelRotations f kappa fun h _ hp =>
    levelRotationFields_of_gap_noncollapsed h (hgap h) hp

end BryantVerification.Symmetry
