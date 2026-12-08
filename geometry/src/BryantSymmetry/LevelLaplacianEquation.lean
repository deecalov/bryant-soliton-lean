import BryantSymmetry.LevelScalarTransfer
import BryantSymmetry.RestrictionLaplacian
import BryantSymmetry.LevelRoundness
import BryantSymmetry.PotentialDrift

/-! Lemma 2.9 of Brendle's paper on the levels of the potential as Riemannian manifolds.

For a high level `Σ` of the paper potential `F` with the induced metric,
`|⟨∇R, ∇F⟩ + Δ_Σ (R|Σ) + R²| ≤ K R² √R` at every point of the level. The Laplacian is the
Laplacian of the level itself; it is identified with `ΔR - D²R(ν, ν) - H ν(R)` by the
formula for the Laplacian of a restriction, and the bound is the extrinsic statement of
`steady_level_scalar_equation_soliton` divided by `|∇F|⁴`. -/

noncomputable section
open Bundle Manifold Set Filter
open scoped Manifold Topology ContDiff
set_option backward.isDefEq.respectTransparency false
set_option maxHeartbeats 1600000
namespace BryantVerification.Roundness
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Operator
open DifferentialGeometry.Geometry.Connection DifferentialGeometry.Geometry.Curvature
open DifferentialGeometry.Topology.Morse
open BryantVerification.UpstreamAdapter BryantVerification.LevelGeometry
open BryantVerification.Symmetry BryantVerification.Killing
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace

/-- The extrinsic statement divided by `s²`, where `s ≥ C / 2`. -/
theorem level_laplacian_real {s L p R Hs ρ LF LS K C Q : ℝ} (hC : 0 < C) (hs : C / 2 ≤ s)
    (hLS : LS = L - Hs / s - (LF - ρ / s) * p / s) (hLF : LF = R)
    (hE : |s ^ 2 * (L + p + R ^ 2) - s * Hs - (s * R - ρ) * p| ≤ K * Q) :
    |p + LS + R ^ 2| ≤ 4 * K / C ^ 2 * Q := by
  have hs0 : 0 < s := lt_of_lt_of_le (half_pos hC) hs
  have hs2 : C ^ 2 / 4 ≤ s ^ 2 := by nlinarith
  have e : s ^ 2 * (p + LS + R ^ 2) =
      s ^ 2 * (L + p + R ^ 2) - s * Hs - (s * R - ρ) * p := by
    rw [hLS, hLF]
    field_simp
    ring
  have h2 : s ^ 2 * |p + LS + R ^ 2| = |s ^ 2 * (p + LS + R ^ 2)| := by
    rw [abs_mul, abs_of_pos (pow_pos hs0 2)]
  have habs : s ^ 2 * |p + LS + R ^ 2| ≤ K * Q := by
    rw [h2, e]
    exact hE
  have h1 : C ^ 2 / 4 * |p + LS + R ^ 2| ≤ K * Q :=
    (mul_le_mul_of_nonneg_right hs2 (abs_nonneg _)).trans habs
  have hC2 : 0 < C ^ 2 := pow_pos hC 2
  rw [div_mul_eq_mul_div, le_div_iff₀ hC2]
  linarith

variable {M : Type*} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M] [SigmaCompactSpace M]
  {g : SmoothRiemannianMetric (model 3) M} {f : C^∞⟮model 3, M; ℝ⟯} {kappa : ℝ}

/-- Lemma 2.9 of the paper: on the high levels of the potential, with the Laplacian of the
level as a Riemannian manifold, `|⟨∇R, ∇F⟩ + Δ_Σ R + R²| ≤ K R² √R`. -/
theorem steady_level_laplacian_scalar_equation (h : SteadyNoncollapsed3 g f kappa) :
    ∃ K : ℝ, 0 < K ∧ ∃ a : ℝ, ∀ c : ℝ, a ≤ c →
      ∃ hreg : ∀ z : M, paperPotential f z = c →
          ¬ IsCriticalPointAt (model 3) (paperPotential f) z,
        letI := manifoldLevelSetChartedSpace (model 3) (paperPotential f) c
          (paperPotential f).contMDiff hreg
        letI := manifoldLevelSetIsManifold (model 3) (paperPotential f) c
          (paperPotential f).contMDiff hreg
        let G := regularLevelMetric (model 3) g (paperPotential f) c
          (paperPotential f).contMDiff hreg
        ∀ x : LevelSetSpace (paperPotential f) c,
          |g.inner x.1 (gradFun g (fun y : M => metricScalarAt g y) x.1)
                (gradFun g (paperPotential f) x.1) +
              laplacian (LeviCivita G) G
                (fun y : LevelSetSpace (paperPotential f) c => metricScalarAt g y.1) x +
              metricScalarAt g x.1 ^ 2| ≤
            K * (metricScalarAt g x.1 ^ 2 * Real.sqrt (metricScalarAt g x.1)) := by
  classical
  obtain ⟨C, hC, hid, _henergy⟩ := steady_potential_gradient_energy h
  obtain ⟨a0, ha0⟩ := steady_scalar_small_on_high_potential h (ε := C / 2) (by positivity)
  obtain ⟨p, _hp, _hmin, hcrit⟩ := steady_unique_potential_minimum h
  obtain ⟨K, hK, hE⟩ := steady_level_scalar_equation_soliton h
  let a := max a0 (paperPotential f p + 1)
  refine ⟨4 * K / C ^ 2, by positivity, a, ?_⟩
  intro c hc
  have hreg : ∀ z : M, paperPotential f z = c →
      ¬ IsCriticalPointAt (model 3) (paperPotential f) z := by
    intro z hz hzc
    have hzp := hcrit z hzc
    subst z
    have hca : paperPotential f p + 1 ≤ c := (le_max_right a0 _).trans hc
    linarith
  refine ⟨hreg, ?_⟩
  let _ := manifoldLevelSetChartedSpace (model 3) (paperPotential f) c
    (paperPotential f).contMDiff hreg
  let _ := manifoldLevelSetIsManifold (model 3) (paperPotential f) c
    (paperPotential f).contMDiff hreg
  let G := regularLevelMetric (model 3) g (paperPotential f) c (paperPotential f).contMDiff hreg
  let ι := fun y : LevelSetSpace (paperPotential f) c => y.1
  have hι : ContMDiff 𝓘(ℝ, MorseModel 2) (model 3) ∞ ι :=
    contMDiff_levelSetInclusion (model 3) (paperPotential f) c (paperPotential f).contMDiff hreg
  have hmetric (y : LevelSetSpace (paperPotential f) c)
      (u v : TangentSpace 𝓘(ℝ, MorseModel 2) y) :
      g.inner (ι y) (mfderiv 𝓘(ℝ, MorseModel 2) (model 3) ι y u)
        (mfderiv 𝓘(ℝ, MorseModel 2) (model 3) ι y v) = G.inner y u v :=
    (regularLevelMetric_inner (model 3) g (paperPotential f) c
      (paperPotential f).contMDiff hreg y u v).symm
  have hlevel : ∀ y : LevelSetSpace (paperPotential f) c, paperPotential f (ι y) = c :=
    fun y => y.2
  let _ : NeZero (Module.finrank ℝ (Model 3)) := ⟨by simp [Model]⟩
  let _ : NeZero (Module.finrank ℝ (MorseModel 2)) := ⟨by simp [MorseModel]⟩
  intro G₀ x
  have hRsmall : metricScalarAt g x.1 ≤ C / 2 :=
    ha0 x.1 (by rw [x.2]; exact (le_max_left a0 _).trans hc)
  have hslow : C / 2 ≤ g.inner x.1 (gradFun g (paperPotential f) x.1)
      (gradFun g (paperPotential f) x.1) := by
    linarith [hid x.1]
  have hgrad : gradFun g (paperPotential f) (ι x) ≠ 0 := by
    intro hz
    have hsz : g.inner x.1 (gradFun g (paperPotential f) x.1)
        (gradFun g (paperPotential f) x.1) = 0 := by
      change g.inner (ι x) (gradFun g (paperPotential f) (ι x))
        (gradFun g (paperPotential f) (ι x)) = 0
      rw [hz]
      simp
    linarith
  have hΔ := level_restriction_laplacian G g hι hmetric (paperPotential f).contMDiff hlevel
    (by simp [Model, MorseModel]) x hgrad (metricScalar_smooth g)
  have hLF : laplacian (LeviCivita g) g (paperPotential f) x.1 = metricScalarAt g x.1 := by
    rw [laplacian_levi_eq g (paperPotential f).contMDiff x.1]
    exact congrFun (paperPotential_laplacian h.steady) x.1
  rw [paperPotential_hessian g f h.steady] at hΔ
  exact level_laplacian_real hC hslow hΔ hLF (hE x.1)

end BryantVerification.Roundness
