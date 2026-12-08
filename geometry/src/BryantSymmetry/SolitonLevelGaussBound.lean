import BryantSymmetry.SolitonLevelCurvature

/-!
# The Gauss equation on the high levels of the soliton, without Lemma 2.10

For a surface `N` immersed isometrically in a high level `{F = c}` of the soliton, with
`u = c + 1 - F(p)`:

* **`steady_immersed_level_gauss`**: `|R_N - R| ≤ D u⁻²`, together with `0 < R ≤ 2 C / u`.

The proof is the first half of the one of `steady_immersed_level_scalar_of_gap` (Part 78): the
Gauss equation of the accepted `level_gauss_equation` with the soliton identity `Hess F = Ric`
gives `|R_N / 2 - R / 2| ≤ ((η + 1) / C) R²` (accepted `gauss_roundness_algebra`,
`steady_ricci_orthonormal_det_bound`, `steady_scalar_time_control`), and `R u → C`
(`steady_scalar_mul_potential_uniform_at_critical`, unconditional) gives `R ≤ 2 C / u`. Part 78
used Lemma 2.10 only for the rate of `R - C / u`, which is not needed here. This is step (3) of
the proof of Lemma 2.10 in [Brendle, arXiv 1202.1264](https://arxiv.org/abs/1202.1264):
`|2K - R| = O(r⁻²)` on the level `{f = r}`.
-/

noncomputable section
open Bundle Manifold Set Filter
open scoped Manifold ContDiff Topology BigOperators
set_option backward.isDefEq.respectTransparency false
set_option maxHeartbeats 1600000

namespace BryantVerification.LevelLift
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Operator
open DifferentialGeometry.Geometry.Curvature
open DifferentialGeometry.Analysis.ODE DifferentialGeometry.Topology.Morse
open DifferentialGeometry.PDE.DeTurck DifferentialGeometry.PDE.RicciFlow.Pullback
open DifferentialGeometry.PDE.RicciFlow
open DifferentialGeometry.CheegerGromovCompactness
open BryantVerification.UpstreamAdapter BryantVerification.Symmetry BryantVerification.Killing
open BryantVerification.Roundness BryantVerification.LevelGeometry BryantVerification.MetricLimit
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace

/-- The Gauss bound in real numbers: from `|S - R / 2| ≤ ((η + 1) / C) R²` and `R ≤ 2 C / u`,
`|2 S - R| ≤ 8 (η + 1) C u⁻²`. -/
theorem gauss_bound_real {S R C η u : ℝ} (hC : 0 < C) (hη : 1 ≤ η) (hu : 0 < u) (hR0 : 0 ≤ R)
    (hRu : R ≤ 2 * C / u) (hround : |S - R / 2| ≤ (η + 1) / C * R ^ 2) :
    |2 * S - R| ≤ 8 * (η + 1) * C * u ^ (-2 : ℝ) := by
  have e : u ^ (-2 : ℝ) = 1 / u ^ 2 := by
    rw [Real.rpow_neg hu.le]
    norm_num
  rw [e]
  have hR2 : R ^ 2 ≤ 4 * C ^ 2 * (1 / u ^ 2) := by
    calc R ^ 2 ≤ (2 * C / u) ^ 2 := pow_le_pow_left₀ hR0 hRu 2
      _ = 4 * C ^ 2 * (1 / u ^ 2) := by field_simp; ring
  have h2 : |2 * S - R| = 2 * |S - R / 2| := by
    rw [show 2 * S - R = 2 * (S - R / 2) by ring, abs_mul, abs_two]
  rw [h2]
  have hk : 0 ≤ (η + 1) / C := div_nonneg (by linarith) hC.le
  calc 2 * |S - R / 2| ≤ 2 * ((η + 1) / C * R ^ 2) := by linarith
    _ ≤ 2 * ((η + 1) / C * (4 * C ^ 2 * (1 / u ^ 2))) := by
        have := mul_le_mul_of_nonneg_left hR2 hk
        linarith
    _ = 8 * (η + 1) * C * (1 / u ^ 2) := by field_simp; ring

variable {M : Type*} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M] [SigmaCompactSpace M]
  {g : SmoothRiemannianMetric (model 3) M} {f : C^∞⟮model 3, M; ℝ⟯} {kappa : ℝ}

universe v in
/-- **The Gauss equation on the high levels**: for a surface `N` immersed isometrically in a
high level `{F = c}`, `|R_N - R| ≤ D u⁻²` with `u = c + 1 - F(p)`, and `0 < R ≤ 2 C / u`. -/
theorem steady_immersed_level_gauss (h : SteadyNoncollapsed3 g f kappa) {C : ℝ}
    (hCpos : 0 < C)
    (hC : ∀ x : M, metricScalarAt g x +
      g.inner x (gradFun g (paperPotential f) x) (gradFun g (paperPotential f) x) = C)
    {p : M}
    (hcrit : ∀ q : M, mfderiv (model 3) 𝓘(ℝ, ℝ) (paperPotential f : M → ℝ) q = 0 → q = p) :
    ∃ a D : ℝ, 0 ≤ D ∧ ∀ c : ℝ, a ≤ c →
      ∀ (N : Type v) [TopologicalSpace N] [ChartedSpace (MorseModel 2) N]
        [IsManifold 𝓘(ℝ, MorseModel 2) ∞ N] [T2Space N]
        (gN : SmoothRiemannianMetric 𝓘(ℝ, MorseModel 2) N) (ι : N → M),
        ContMDiff 𝓘(ℝ, MorseModel 2) (model 3) ∞ ι →
        (∀ (y : N) (u v : TangentSpace 𝓘(ℝ, MorseModel 2) y),
          g.inner (ι y) (mfderiv 𝓘(ℝ, MorseModel 2) (model 3) ι y u)
            (mfderiv 𝓘(ℝ, MorseModel 2) (model 3) ι y v) = gN.inner y u v) →
        (∀ z : N, paperPotential f (ι z) = c) → ∀ y : N,
        |metricScalarAt gN y - metricScalarAt g (ι y)| ≤
            D * (c + 1 - paperPotential f p) ^ (-2 : ℝ) ∧
          0 < metricScalarAt g (ι y) ∧
          metricScalarAt g (ι y) ≤ 2 * C / (c + 1 - paperPotential f p) := by
  obtain ⟨η, hη, hRicX⟩ := steady_scalar_time_control h
  obtain ⟨A₁, hA₁⟩ := steady_scalar_mul_potential_uniform_at_critical h hCpos hC hcrit
    (ε := C / 2) (by positivity)
  refine ⟨max A₁ 4 + paperPotential f p, 8 * (η + 1) * C, by positivity,
    fun c hc N _ _ _ _ gN ι hι hmetric hlevel y => ?_⟩
  have hux : shiftedPotential f p (ι y) = c + 1 - paperPotential f p := by
    rw [shiftedPotential_apply, hlevel y]
    ring
  have hu4 : 4 ≤ c + 1 - paperPotential f p := by
    have := le_max_right A₁ 4
    linarith
  have hu0 : 0 < c + 1 - paperPotential f p := by linarith
  have hb := hA₁ (ι y) (by rw [hux]; have := le_max_left A₁ 4; linarith)
  rw [hux] at hb
  have hR0 := steady_scalar_positive h (ι y)
  have hRu : metricScalarAt g (ι y) ≤ 2 * C / (c + 1 - paperPotential f p) := by
    rw [le_div_iff₀ hu0]
    have := (abs_le.mp hb).2
    linarith
  have hRsmall : metricScalarAt g (ι y) ≤ C / 2 := by
    have : 2 * C / (c + 1 - paperPotential f p) ≤ C / 2 := by
      rw [div_le_div_iff₀ hu0 two_pos]
      nlinarith
    linarith
  refine ⟨?_, hR0, hRu⟩
  let X := gradFun g (paperPotential f) (ι y)
  let s := g.inner (ι y) X X
  have hslow : C / 2 ≤ s := by
    change C / 2 ≤ g.inner (ι y) (gradFun g (paperPotential f) (ι y))
      (gradFun g (paperPotential f) (ι y))
    linarith [hC (ι y)]
  have hs : 0 < s := lt_of_lt_of_le (half_pos hCpos) hslow
  have hgrad : gradFun g (paperPotential f) (ι y) ≠ 0 := by
    intro hz
    have hsz : s = 0 := by
      change g.inner (ι y) (gradFun g (paperPotential f) (ι y))
        (gradFun g (paperPotential f) (ι y)) = 0
      rw [hz]
      simp
    linarith
  let _ : NeZero (Module.finrank ℝ (Model 3)) := ⟨by simp [Model]⟩
  let _ : NeZero (Module.finrank ℝ (MorseModel 2)) := ⟨by simp [MorseModel]⟩
  have hker := level_kernel_is_tangent_range gN g hι hmetric (paperPotential f).contMDiff
    hlevel (by simp [Model, MorseModel]) y hgrad
  have horth (w : TangentSpace 𝓘(ℝ, MorseModel 2) y) :
      g.inner (ι y) X (mfderiv 𝓘(ℝ, MorseModel 2) (model 3) ι y w) = 0 := by
    rw [inner_gradFun, ← ContinuousLinearMap.comp_apply,
      ← mfderiv_comp y ((paperPotential f).contMDiff.mdifferentiable (by simp) _)
        (hι.mdifferentiable (by simp) _)]
    have heq : (paperPotential f : M → ℝ) ∘ ι = fun _ => c := funext hlevel
    rw [heq]
    simp
  -- an orthonormal pair of the surface
  have hdim : Module.finrank ℝ (MorseModel 2) = 2 := by simp [MorseModel]
  have hdimT : Module.finrank ℝ (TangentSpace 𝓘(ℝ, MorseModel 2) y) = 2 := hdim
  obtain ⟨v₀, hv₀⟩ : ∃ v₀ : TangentSpace 𝓘(ℝ, MorseModel 2) y, v₀ ≠ 0 :=
    Module.finrank_pos_iff_exists_ne_zero.mp (by rw [hdimT]; norm_num)
  obtain ⟨w₀, hind⟩ := exists_linearIndependent_pair_of_one_lt_finrank
    (by rw [hdimT]; norm_num) hv₀
  obtain ⟨u, v, hu, hv, huv, -⟩ := exists_orthonormal_pair_sectional_quotient gN y v₀ w₀ hind
  let U := mfderiv 𝓘(ℝ, MorseModel 2) (model 3) ι y u
  let V := mfderiv 𝓘(ℝ, MorseModel 2) (model 3) ι y v
  have hU : g.inner (ι y) U U = 1 := (hmetric y u u).trans hu
  have hV : g.inner (ι y) V V = 1 := (hmetric y v v).trans hv
  have hUV : g.inner (ι y) U V = 0 := (hmetric y u v).trans huv
  have hK : metricRm04StandardAt gN y u v v u =
      metricScalarAt g (ι y) / 2 - ricciTensor g (ι y) X X / s +
      (ricciTensor g (ι y) U U * ricciTensor g (ι y) V V - ricciTensor g (ι y) U V ^ 2) / s := by
    rw [level_gauss_equation gN g hι hmetric (paperPotential f).contMDiff hlevel y hgrad hker]
    rw [tangent_plane_sectional_formula g (ι y) X U V hs hU hV hUV (horth u) (horth v)]
    simp only [paperPotential_hessian g f h.steady]
    rfl
  have hround : |metricRm04StandardAt gN y u v v u - metricScalarAt g (ι y) / 2| ≤
      (η + 1) / C * metricScalarAt g (ι y) ^ 2 := by
    rw [hK]
    exact gauss_roundness_algebra hCpos hs hslow hη (hRicX (ι y)).1 (hRicX (ι y)).2
      (steady_ricci_orthonormal_det_bound h (ι y) U V hU hV)
  have hS : metricRm04StandardAt gN y u v v u = metricScalarAt gN y / 2 := by
    rw [metricRm04StdAt_eq_scalar_div_two_of_finrank_eq_two gN hdim y u v v u,
      gN.symm y v u, hu, hv, huv]
    ring
  rw [hS] at hround
  have hfin := gauss_bound_real hCpos hη hu0 hR0.le hRu hround
  have e : 2 * (metricScalarAt gN y / 2) = metricScalarAt gN y := by ring
  rw [e] at hfin
  exact hfin

end BryantVerification.LevelLift
