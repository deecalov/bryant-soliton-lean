import BryantSymmetry.CompactHeatMaximum

noncomputable section
open Bundle Manifold Set
open scoped Manifold ContDiff Topology
namespace BryantVerification.CylinderHeat
open DifferentialGeometry DifferentialGeometry.Geometry.Operator
open DifferentialGeometry.Geometry.Curvature DifferentialGeometry.Geometry.Connection
open DifferentialGeometry.Integral.DivergenceTheorem

set_option maxHeartbeats 1600000
set_option backward.isDefEq.respectTransparency false
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace

variable {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E] [FiniteDimensional ℝ E]
  [NeZero (Module.finrank ℝ E)]
  {H : Type*} [TopologicalSpace H] {I : ModelWithCorners ℝ E H} [I.Boundaryless]
  {M : Type*} [TopologicalSpace M] [ChartedSpace H M] [IsManifold I ∞ M]
  [T2Space M] [CompactSpace M]

omit [NeZero (Module.finrank ℝ E)] [CompactSpace M] in
theorem smooth_laplacian_const_mul (g : SmoothRiemannianMetric I M)
    (f : M → ℝ) (hf : ContMDiff I 𝓘(ℝ, ℝ) ∞ f) (a : ℝ) (x : M) :
    ΔG g ⟨fun y => a * f y, contMDiff_const.mul hf⟩ x = a * ΔG g ⟨f,hf⟩ x := by
  have haf : ContMDiff I 𝓘(ℝ, ℝ) ∞ (fun y => a * f y) := contMDiff_const.mul hf
  calc
    _ = laplacian (LeviCivita g) g (fun y => a*f y) x := by
      with_unfolding_all exact (laplacian_levi_eq g haf x).symm
    _ = a * laplacian (LeviCivita g) g f x :=
      laplacian_const_smul (LeviCivita g) g a
        (fun y => hf.mdifferentiable (by decide) y) (gradientFun_mdiffAt g hf x)
    _ = _ := by with_unfolding_all exact congrArg (fun z => a*z) (laplacian_levi_eq g hf x)

/-- Quantitative gradient decay for the actual scalar equation appearing in
the axial component of the shrinking-cylinder system. The initial gradient
bound is explicit; no bound on the later energy is assumed. -/
theorem shrinking_heat_gradientEnergy_bound (g : SmoothRiemannianMetric I M)
    (u : ℝ → M → ℝ) (hu : SmoothScalarFamily (I := I) u) {T A : ℝ} (hT : T < 1)
    (hRic : ∀ x v, g.inner x v v ≤ ricciTensor g x v v)
    (hpde : ∀ s ∈ Icc 0 T, 0 < s → ∀ y, HasDerivAt (fun t => u t y)
      (ΔG g ⟨u s, scalarFamily_slice hu s⟩ y / (2 * (1-s))) s)
    (hinit : ∀ y, gradientEnergy g u 0 y ≤ A) :
    ∀ t ∈ Icc 0 T, ∀ x, gradientEnergy g u t x ≤ A * (1-t) := by
  let v : ℝ → M → ℝ := fun s y => gradientEnergy g u s y / (1-s)
  have hEs := gradientEnergy_smooth g hu
  have hvs : ∀ s, ContMDiff I 𝓘(ℝ, ℝ) ∞ (v s) := by
    intro s
    exact (scalarFamily_slice hEs s).div_const (1-s)
  have hdpos (s : ℝ) (hs : s ∈ Icc 0 T) : 0 < 1-s := by linarith [hs.2]
  have hvc : ContinuousOn (fun p : ℝ × M => v p.1 p.2) (Icc 0 T ×ˢ univ) :=
    hEs.continuous.continuousOn.div (continuous_const.sub continuous_fst).continuousOn
      (fun p hp => (hdpos p.1 hp.1).ne')
  have hvd (s : ℝ) (hs : s ∈ Icc 0 T) : ∀ y,
      HasDerivAt (fun z => v z y)
        ((deriv (fun z => gradientEnergy g u z y) s * (1-s) -
          gradientEnergy g u s y * (0-1)) / (1-s)^2) s := by
    intro y
    exact ((gradientEnergy_hasDerivAt g hu s y).differentiableAt.hasDerivAt).div
      ((hasDerivAt_const s 1).sub (hasDerivAt_id s)) (hdpos s hs).ne'
  have hP (s : ℝ) (hs : s ∈ Icc 0 T) (hs0 : 0 < s) (y : M) :
      deriv (fun z => v z y) s ≤ (1 / (2 * (1-s))) * ΔG g ⟨v s, hvs s⟩ y := by
    have hc : 0 ≤ 1 / (2*(1-s)) := by have hh := hdpos s hs; positivity
    have hpc : ∀ z, HasDerivAt (fun t => u t z)
        ((1/(2*(1-s))) * ΔG g ⟨u s, scalarFamily_slice hu s⟩ z) s := by
      intro z
      convert hpde s hs hs0 z using 1
      ring
    have he := scaled_heat_gradientEnergy_inequality g hu hc
      (k := 1) (by simpa only [one_mul] using hRic) s hpc y
    have he' : deriv (fun z => gradientEnergy g u z y) s ≤
        (ΔG g ⟨gradientEnergy g u s, scalarFamily_slice hEs s⟩ y -
          2 * gradientEnergy g u s y) / (2*(1-s)) := by
      simpa only [one_mul, mul_one, one_div_mul_eq_div] using he
    have hn := (le_div_iff₀ (by linarith [hdpos s hs] : 0 < 2*(1-s))).mp he'
    have hmap : (⟨v s,hvs s⟩ : C^∞⟮I, M; ℝ⟯) =
        ⟨fun z => (1/(1-s))*gradientEnergy g u s z,
          contMDiff_const.mul (scalarFamily_slice hEs s)⟩ := by
      ext z
      change gradientEnergy g u s z / (1-s) = (1/(1-s))*gradientEnergy g u s z
      ring
    rw [(hvd s hs y).deriv, hmap,
      smooth_laplacian_const_mul g (gradientEnergy g u s) (scalarFamily_slice hEs s)]
    apply (div_le_iff₀ (sq_pos_of_pos (hdpos s hs))).mpr
    have hcancel : ((1/(2*(1-s))) * ((1/(1-s)) *
        ΔG g ⟨gradientEnergy g u s, scalarFamily_slice hEs s⟩ y)) * (1-s)^2 =
        ΔG g ⟨gradientEnergy g u s, scalarFamily_slice hEs s⟩ y / 2 := by
      field_simp [(hdpos s hs).ne']
    rw [hcancel]
    nlinarith
  have hb := compact_heat_maximum g v hvs (fun s => 1/(2*(1-s))) hvc
    (fun s hs _ y => (hvd s hs y).differentiableAt)
    (fun s hs => by have hh := hdpos s hs; positivity) hP
    (fun y => by simpa only [v,sub_zero,div_one] using hinit y)
  intro t ht x
  exact (div_le_iff₀ (hdpos t ht)).mp (hb t ht x)

theorem shrinking_heat_gradient_norm_bound (g : SmoothRiemannianMetric I M)
    (u : ℝ → M → ℝ) (hu : SmoothScalarFamily (I := I) u) {T A : ℝ} (hT : T < 1)
    (hA : 0 ≤ A) (hRic : ∀ x v, g.inner x v v ≤ ricciTensor g x v v)
    (hpde : ∀ s ∈ Icc 0 T, 0 < s → ∀ y, HasDerivAt (fun t => u t y)
      (ΔG g ⟨u s, scalarFamily_slice hu s⟩ y / (2 * (1-s))) s)
    (hinit : ∀ y, gradientEnergy g u 0 y ≤ A) :
    ∀ t ∈ Icc 0 T, ∀ x, Real.sqrt (gradientEnergy g u t x) ≤
      Real.sqrt A * Real.sqrt (1-t) := by
  intro t ht x
  have hh := Real.sqrt_le_sqrt (shrinking_heat_gradientEnergy_bound g u hu hT hRic hpde hinit t ht x)
  rwa [Real.sqrt_mul hA] at hh

end BryantVerification.CylinderHeat
