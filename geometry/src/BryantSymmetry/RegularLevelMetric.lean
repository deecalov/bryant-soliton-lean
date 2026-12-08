import BryantSymmetry.LevelTangency
import DifferentialGeometry.Topology.Morse.RegularLevel.Sublevel
import Mathlib.Geometry.Manifold.MFDeriv.Atlas

noncomputable section
open Bundle Manifold Set Filter
open scoped Manifold Topology ContDiff
set_option backward.isDefEq.respectTransparency false
set_option maxHeartbeats 0
namespace BryantVerification.LevelGeometry
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Operator
open DifferentialGeometry.Topology.Morse
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace
variable {m : ℕ} {H : Type*} [TopologicalSpace H] {M : Type*} [TopologicalSpace M]
  [ChartedSpace H M] (I : ModelWithCorners ℝ (MorseModel (m + 1)) H)
  [I.Boundaryless] [IsManifold I ∞ M]

theorem level_inclusion_mfderiv_injective (f : M → ℝ) (a : ℝ)
    (hf : ContMDiff I 𝓘(ℝ, ℝ) ∞ f)
    (hreg : ∀ x : M, f x = a → ¬ IsCriticalPointAt I f x)
    (x : LevelSetSpace f a) :
    letI := manifoldLevelSetChartedSpace I f a hf hreg
    Function.Injective (mfderiv 𝓘(ℝ, MorseModel m) I (fun y : LevelSetSpace f a => y.1) x) := by
  let hcs := manifoldLevelSetChartedSpace I f a hf hreg
  let := manifoldLevelSetIsManifold I f a hf hreg
  let b := sublevelPullbackBump I x.1
  have hb : Metric.closedBall ((extChartAt I x.1) x.1) b.rOut ⊆ (extChartAt I x.1).target :=
    sublevelPullbackBump_closedBall_target (I := I) x.1
  let g := sublevelPullbackCutoff I f x.1 b
  let p := levelSetPullbackCutoffPoint I f a x b
  have hg : ContDiff ℝ ∞ g := contDiff_sublevelPullbackCutoff I f hf x.1 b hb
  have hr : fderiv ℝ g p.1 ≠ 0 := fderiv_levelSetPullbackCutoffPoint_ne_zero I f hf a hreg x b
  let V := levelSetChartValue g a p hg hr
  let G : M → MorseModel m := V ∘ extChartAt I x.1
  have hV : ContDiff ℝ 1 V := (contDiff_levelSetChartValue g a p hg hr).of_le (by simp)
  have hG : MDifferentiableAt I 𝓘(ℝ, MorseModel m) G x.1 :=
    hV.contMDiff.contMDiffAt.mdifferentiableAt (by simp) |>.comp x.1
      (mdifferentiableAt_extChartAt (mem_chart_source H x.1))
  have hi := (contMDiff_levelSetInclusion I f a hf hreg).contMDiffAt
    (x := x) |>.mdifferentiableAt (by simp)
  have heq : (G ∘ (fun y : LevelSetSpace f a => y.1)) =ᶠ[nhds x]
      extChartAt 𝓘(ℝ, MorseModel m) x := by
    filter_upwards [(chartAt (MorseModel m) x).open_source.mem_nhds
      (mem_chart_source (MorseModel m) x)] with y hy
    change y ∈ (levelSetPullbackChart I f a x b hb ≫ₕ levelSetChart g a p hg hr).source at hy
    change V (extChartAt I x.1 y.1) =
      levelSetChart g a p hg hr (levelSetPullbackChart I f a x b hb y)
    rw [levelSetChart_apply_value, levelSetPullbackChart_apply_of_mem I f a x b hb hy.1]
  have hd : (mfderiv I 𝓘(ℝ, MorseModel m) G x.1).comp
      (mfderiv 𝓘(ℝ, MorseModel m) I (fun y : LevelSetSpace f a => y.1) x) =
      ContinuousLinearMap.id ℝ (MorseModel m) := by
    rw [← mfderiv_comp x hG hi, heq.mfderiv_eq, mfderiv_extChartAt_self]
    rfl
  intro u v huv
  have h := congrArg (mfderiv I 𝓘(ℝ, MorseModel m) G x.1) huv
  rw [← ContinuousLinearMap.comp_apply, ← ContinuousLinearMap.comp_apply, hd] at h
  exact h

variable [T2Space M]

def regularLevelMetric (g : SmoothRiemannianMetric I M) (F : M → ℝ) (c : ℝ)
    (hF : ContMDiff I 𝓘(ℝ, ℝ) ∞ F)
    (hreg : ∀ x, F x = c → ¬ IsCriticalPointAt I F x) :
    letI := manifoldLevelSetChartedSpace I F c hF hreg
    letI := manifoldLevelSetIsManifold I F c hF hreg
    SmoothRiemannianMetric 𝓘(ℝ, MorseModel m) (LevelSetSpace F c) := by
  letI := manifoldLevelSetChartedSpace I F c hF hreg
  letI := manifoldLevelSetIsManifold I F c hF hreg
  exact g.pullback (fun x : LevelSetSpace F c => x.1)
    (contMDiff_levelSetInclusion I F c hF hreg)
    (level_inclusion_mfderiv_injective I F c hF hreg)

theorem regularLevelMetric_inner (g : SmoothRiemannianMetric I M) (F : M → ℝ) (c : ℝ)
    (hF : ContMDiff I 𝓘(ℝ, ℝ) ∞ F)
    (hreg : ∀ x, F x = c → ¬ IsCriticalPointAt I F x) :
    letI := manifoldLevelSetChartedSpace I F c hF hreg
    letI := manifoldLevelSetIsManifold I F c hF hreg
    ∀ (x : LevelSetSpace F c) (v w : TangentSpace 𝓘(ℝ, MorseModel m) x),
      (regularLevelMetric I g F c hF hreg).inner x v w =
        g.inner x.1 (mfderiv 𝓘(ℝ, MorseModel m) I (fun z : LevelSetSpace F c => z.1) x v)
          (mfderiv 𝓘(ℝ, MorseModel m) I (fun z : LevelSetSpace F c => z.1) x w) := by
  letI := manifoldLevelSetChartedSpace I F c hF hreg
  letI := manifoldLevelSetIsManifold I F c hF hreg
  intro x v w
  rfl

end BryantVerification.LevelGeometry

