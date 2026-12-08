import BryantSymmetry.RicciDeterminant

noncomputable section
open Bundle Manifold Set Filter
open scoped Manifold Topology ContDiff
set_option backward.isDefEq.respectTransparency false
set_option maxHeartbeats 0
namespace BryantVerification.Symmetry
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Operator
open DifferentialGeometry.Geometry.Curvature
open DifferentialGeometry.Topology.Morse
open BryantVerification.UpstreamAdapter BryantVerification.LevelGeometry
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace
variable {M : Type*} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M] [SigmaCompactSpace M]
  {g : SmoothRiemannianMetric (model 3) M} {f : C^∞⟮model 3, M; ℝ⟯} {kappa : ℝ}

theorem steady_level_curvature_roundness (h : SteadyNoncollapsed3 g f kappa) :
    ∃ D : ℝ, 0 < D ∧ ∃ a : ℝ, ∀ c : ℝ, a ≤ c →
      ∃ hreg : ∀ z : M, paperPotential f z = c →
          ¬ IsCriticalPointAt (model 3) (paperPotential f) z,
        letI := manifoldLevelSetChartedSpace (model 3) (paperPotential f) c
          (paperPotential f).contMDiff hreg
        letI := manifoldLevelSetIsManifold (model 3) (paperPotential f) c
          (paperPotential f).contMDiff hreg
        let G := regularLevelMetric (model 3) g (paperPotential f) c
          (paperPotential f).contMDiff hreg
        ∀ (x : LevelSetSpace (paperPotential f) c)
          (u v : TangentSpace 𝓘(ℝ, MorseModel 2) x),
          G.inner x u u = 1 → G.inner x v v = 1 → G.inner x u v = 0 →
          |metricRm04StandardAt G x u v v u - metricScalarAt g x.1 / 2| ≤
            D * metricScalarAt g x.1 ^ 2 := by
  classical
  obtain ⟨C, hC, hid, _henergy⟩ := steady_potential_gradient_energy h
  obtain ⟨η, hη, hRicX⟩ := steady_scalar_time_control h
  obtain ⟨a0, ha0⟩ := steady_scalar_small_on_high_potential h (ε := C / 2) (by positivity)
  obtain ⟨p, _hp, _hmin, hcrit⟩ := steady_unique_potential_minimum h
  let D := (η + 1) / C
  let a := max a0 (paperPotential f p + 1)
  refine ⟨D, by dsimp [D]; positivity, a, ?_⟩
  intro c hc
  have hreg : ∀ z : M, paperPotential f z = c →
      ¬ IsCriticalPointAt (model 3) (paperPotential f) z := by
    intro z hz hzc
    have hzp := hcrit z hzc
    subst z
    have hca : paperPotential f p + 1 ≤ c := (le_max_right a0 _).trans hc
    linarith
  refine ⟨hreg, ?_⟩
  let _ := manifoldLevelSetChartedSpace (model 3) (paperPotential f) c (paperPotential f).contMDiff hreg
  let _ := manifoldLevelSetIsManifold (model 3) (paperPotential f) c (paperPotential f).contMDiff hreg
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
  change ∀ (x : LevelSetSpace (paperPotential f) c)
    (u v : TangentSpace 𝓘(ℝ, MorseModel 2) x),
    G.inner x u u = 1 → G.inner x v v = 1 → G.inner x u v = 0 →
    |metricRm04StandardAt G x u v v u - metricScalarAt g x.1 / 2| ≤
      D * metricScalarAt g x.1 ^ 2
  intro x u v hu hv huv
  let X := gradFun g (paperPotential f) x.1
  let U := mfderiv 𝓘(ℝ, MorseModel 2) (model 3) ι x u
  let V := mfderiv 𝓘(ℝ, MorseModel 2) (model 3) ι x v
  let s := g.inner x.1 X X
  have hRsmall : metricScalarAt g x.1 ≤ C / 2 :=
    ha0 x.1 (by rw [x.2]; exact (le_max_left a0 _).trans hc)
  have hslow : C / 2 ≤ s := by
    change C / 2 ≤ g.inner x.1 (gradFun g (paperPotential f) x.1) (gradFun g (paperPotential f) x.1)
    linarith [hid x.1]
  have hs : 0 < s := lt_of_lt_of_le (half_pos hC) hslow
  have hgrad : gradFun g (paperPotential f) (ι x) ≠ 0 := by
    intro hz
    have hsz : s = 0 := by
      change g.inner (ι x) (gradFun g (paperPotential f) (ι x)) (gradFun g (paperPotential f) (ι x)) = 0
      rw [hz]
      simp
    linarith
  have hker := level_kernel_is_tangent_range G g hι hmetric (paperPotential f).contMDiff
    hlevel (by simp [Model, MorseModel]) x hgrad
  have horth (w : TangentSpace 𝓘(ℝ, MorseModel 2) x) :
      g.inner x.1 X (mfderiv 𝓘(ℝ, MorseModel 2) (model 3) ι x w) = 0 := by
    rw [inner_gradFun, ← ContinuousLinearMap.comp_apply,
      ← mfderiv_comp x ((paperPotential f).contMDiff.mdifferentiable (by simp) _) (hι.mdifferentiable (by simp) _)]
    have heq : (paperPotential f : M → ℝ) ∘ ι = fun _ => c := funext hlevel
    rw [heq]
    simp
  have hU : g.inner x.1 U U = 1 := (hmetric x u u).trans hu
  have hV : g.inner x.1 V V = 1 := (hmetric x v v).trans hv
  have hUV : g.inner x.1 U V = 0 := (hmetric x u v).trans huv
  have hK : metricRm04StandardAt G x u v v u =
      metricScalarAt g x.1 / 2 - ricciTensor g x.1 X X / s +
      (ricciTensor g x.1 U U * ricciTensor g x.1 V V - ricciTensor g x.1 U V ^ 2) / s := by
    rw [level_gauss_equation G g hι hmetric (paperPotential f).contMDiff hlevel x hgrad hker]
    rw [tangent_plane_sectional_formula g x.1 X U V hs hU hV hUV (horth u) (horth v)]
    simp only [paperPotential_hessian g f h.steady]
    rfl
  rw [hK]
  exact gauss_roundness_algebra hC hs hslow hη (hRicX x.1).1 (hRicX x.1).2
    (steady_ricci_orthonormal_det_bound h x.1 U V hU hV)

end BryantVerification.Symmetry

