import BryantSymmetry.ShrinkingHeatGradient

noncomputable section
open Bundle Manifold Set
open scoped Manifold ContDiff Topology
namespace BryantVerification.CylinderHeat
open DifferentialGeometry DifferentialGeometry.Geometry.Operator
open DifferentialGeometry.Geometry.Curvature DifferentialGeometry.Geometry.Connection
open DifferentialGeometry.Integral.DivergenceTheorem

set_option maxHeartbeats 1800000
set_option backward.isDefEq.respectTransparency false
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace

variable {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E] [FiniteDimensional ℝ E]
  [NeZero (Module.finrank ℝ E)]
  {H : Type*} [TopologicalSpace H] {I : ModelWithCorners ℝ E H} [I.Boundaryless]
  {M : Type*} [TopologicalSpace M] [ChartedSpace H M] [IsManifold I ∞ M]
  [T2Space M] [CompactSpace M]

omit [NeZero (Module.finrank ℝ E)] [CompactSpace M] in
theorem smooth_laplacian_sq (g : SmoothRiemannianMetric I M)
    (f : M → ℝ) (hf : ContMDiff I 𝓘(ℝ, ℝ) ∞ f) (x : M) :
    ΔG g ⟨fun y => f y ^ 2, hf.pow 2⟩ x =
      2 * f x * ΔG g ⟨f,hf⟩ x + 2 * normGradSqFun g f x := by
  let G : MetricConnectionFamily (I := I) (M := M) ℝ :=
    ⟨fun _ => g, fun _ => LeviCivita g, fun _ => LeviCivita_isMetricCompatible g⟩
  have hh := laplacianAt_sq_of_scalarRegular G 0
    (fun y => hf.mdifferentiable (by decide) y) (fun y => gradientFun_mdiffAt g hf y) (x := x)
  change laplacian (LeviCivita g) g (fun y => f y ^ 2) x =
    2*f x*laplacian (LeviCivita g) g f x + 2*g.inner x (gradientFun g f x) (gradientFun g f x) at hh
  have hl := laplacian_levi_eq g (hf.pow 2) x
  have hr := laplacian_levi_eq g hf x
  rw [hl, hr, gradient_eq_gradFun] at hh
  exact hh

/-- A genuine Bernstein estimate: initial scalar size controls later gradient
size without an initial gradient bound. No energy evolution is assumed. -/
theorem heat_bernstein_gradient_bound (g : SmoothRiemannianMetric I M)
    (u : ℝ → M → ℝ) (hu : SmoothScalarFamily (I := I) u) (a : ℝ → ℝ) {T B : ℝ}
    (hRic : ∀ x v, 0 ≤ ricciTensor g x v v)
    (ha : ∀ s ∈ Icc 0 T, (1/2 : ℝ) ≤ a s)
    (hpde : ∀ s ∈ Icc 0 T, 0 < s → ∀ y, HasDerivAt (fun t => u t y)
      (a s * ΔG g ⟨u s, scalarFamily_slice hu s⟩ y) s)
    (hinit : ∀ y, (u 0 y)^2 ≤ B) :
    ∀ t ∈ Icc 0 T, ∀ x, t * gradientEnergy g u t x + (u t x)^2 ≤ B := by
  let v : ℝ → M → ℝ := fun s y => s * gradientEnergy g u s y + (u s y)^2
  have hEs := gradientEnergy_smooth g hu
  have hvs : SmoothScalarFamily (I := I) v := (contMDiff_fst.mul hEs).add (hu.pow 2)
  have hvd (s : ℝ) (y : M) : HasDerivAt (fun z => v z y)
      (gradientEnergy g u s y + s * deriv (fun z => gradientEnergy g u z y) s +
        2*u s y*deriv (fun z => u z y) s) s := by
    have hus : ContMDiff 𝓘(ℝ, ℝ) 𝓘(ℝ, ℝ) ∞ (fun z => u z y) :=
      hu.comp (contMDiff_id.prodMk contMDiff_const)
    have hd := ((hasDerivAt_id s).mul
      (gradientEnergy_hasDerivAt g hu s y).differentiableAt.hasDerivAt).add
        (((contMDiff_iff_contDiff.mp hus).differentiable (by decide) s).hasDerivAt.pow 2)
    convert hd using 1
    · rfl
    · rfl
    · rfl
    · norm_num
  have hP (s : ℝ) (hs : s ∈ Icc 0 T) (hs0 : 0 < s) (y : M) :
      deriv (fun z => v z y) s ≤ a s * ΔG g ⟨v s,scalarFamily_slice hvs s⟩ y := by
    have ha0 : 0 ≤ a s := by linarith [ha s hs]
    have hE := scaled_heat_gradientEnergy_inequality g hu ha0
      (k := 0) (by simpa only [zero_mul] using hRic) s (hpde s hs hs0) y
    simp only [mul_zero, zero_mul, sub_zero] at hE
    have hlap : ΔG g ⟨v s,scalarFamily_slice hvs s⟩ y =
        s * ΔG g ⟨gradientEnergy g u s,scalarFamily_slice hEs s⟩ y +
        2*u s y*ΔG g ⟨u s,scalarFamily_slice hu s⟩ y + 2*gradientEnergy g u s y := by
      have hadd := Δ_g_add g
        ⟨fun z => s*gradientEnergy g u s z, contMDiff_const.mul (scalarFamily_slice hEs s)⟩
        ⟨fun z => (u s z)^2, (scalarFamily_slice hu s).pow 2⟩ y
      have heq : ΔG g ⟨v s,scalarFamily_slice hvs s⟩ y =
          ΔG g ⟨fun z => s*gradientEnergy g u s z, contMDiff_const.mul (scalarFamily_slice hEs s)⟩ y +
          ΔG g ⟨fun z => (u s z)^2, (scalarFamily_slice hu s).pow 2⟩ y := by
        with_unfolding_all exact hadd
      rw [heq, smooth_laplacian_const_mul g _ (scalarFamily_slice hEs s),
        smooth_laplacian_sq g _ (scalarFamily_slice hu s)]
      dsimp only [gradientEnergy]
      ring
    rw [(hvd s y).deriv, hlap, (hpde s hs hs0 y).deriv]
    have hstep := mul_le_mul_of_nonneg_left hE hs.1
    have hn := gradientEnergy_nonneg g u s y
    nlinarith [mul_nonneg (by linarith [ha s hs] : 0 ≤ 2*a s-1) hn]
  exact compact_heat_maximum g v (scalarFamily_slice hvs) a hvs.continuous.continuousOn
    (fun s _ _ y => (hvd s y).differentiableAt) (fun s hs => by linarith [ha s hs]) hP
    (fun y => by simpa only [v,zero_mul,zero_add] using hinit y)

/-- For the shrinking scalar heat equation, scalar initial size alone gives
the required late-time square-root gradient decay. -/
theorem shrinking_heat_late_gradientEnergy_bound (g : SmoothRiemannianMetric I M)
    (u : ℝ → M → ℝ) (hu : SmoothScalarFamily (I := I) u) {T B : ℝ} (hT : T < 1)
    (hRic : ∀ x v, g.inner x v v ≤ ricciTensor g x v v)
    (hpde : ∀ s ∈ Icc 0 T, 0 < s → ∀ y, HasDerivAt (fun t => u t y)
      (ΔG g ⟨u s, scalarFamily_slice hu s⟩ y / (2 * (1-s))) s)
    (hinit : ∀ y, (u 0 y)^2 ≤ B) :
    ∀ t ∈ Icc (1/2 : ℝ) T, ∀ x, gradientEnergy g u t x ≤ 4*B*(1-t) := by
  have ha (s : ℝ) (hs : s ∈ Icc 0 T) : (1/2 : ℝ) ≤ 1/(2*(1-s)) := by
    have hd : 0 < 2*(1-s) := by linarith [hs.2]
    apply (le_div_iff₀ hd).mpr
    nlinarith [hs.1]
  have hpc : ∀ s ∈ Icc 0 T, 0 < s → ∀ y, HasDerivAt (fun t => u t y)
      ((1/(2*(1-s))) * ΔG g ⟨u s, scalarFamily_slice hu s⟩ y) s := by
    intro s hs hs0 y
    convert hpde s hs hs0 y using 1
    ring
  have hb := heat_bernstein_gradient_bound g u hu (fun s => 1/(2*(1-s)))
    (fun x v => (metric_inner_self_nonneg g x v).trans (hRic x v)) ha hpc hinit
  intro t ht x
  have hhalf : (1/2 : ℝ) ∈ Icc 0 T := ⟨by norm_num,ht.1.trans ht.2⟩
  let w : ℝ → M → ℝ := fun r y => u ((r+1)/2) y
  have hw : SmoothScalarFamily (I := I) w :=
    hu.comp (((contMDiff_fst.add contMDiff_const).div_const 2).prodMk contMDiff_snd)
  let S := 2*t-1
  have hS : S < 1 := by dsimp [S]; linarith [ht.2]
  have hwinit : ∀ y, gradientEnergy g w 0 y ≤ 2*B := by
    intro y
    have hh := hb (1/2) hhalf y
    change gradientEnergy g u ((0+1)/2) y ≤ 2*B
    norm_num
    nlinarith [sq_nonneg (u (1/2) y)]
  have hwp : ∀ r ∈ Icc 0 S, 0 < r → ∀ y, HasDerivAt (fun z => w z y)
      (ΔG g ⟨w r, scalarFamily_slice hw r⟩ y / (2*(1-r))) r := by
    intro r hr hr0 y
    have hσ : (r+1)/2 ∈ Icc 0 T := by
      dsimp [S] at hr
      constructor <;> linarith [hr.1,hr.2,ht.2]
    have hσ0 : 0 < (r+1)/2 := by linarith
    have hh := (hpde ((r+1)/2) hσ hσ0 y).comp r
      (((hasDerivAt_id r).add_const 1).div_const 2)
    have hn : 1-r ≠ 0 := by linarith [hr.2,hS]
    have hden : 2*(1-(r+1)/2) = 1-r := by ring
    convert hh using 1 <;> first | rfl | (dsimp only [w]; rw [hden]; field_simp [hn])
  have hfinal := shrinking_heat_gradientEnergy_bound g w hw hS hRic hwp hwinit
    S ⟨by dsimp [S]; linarith [ht.1],le_rfl⟩ x
  have htime : (S+1)/2 = t := by dsimp [S]; ring
  change gradientEnergy g u ((S+1)/2) x ≤ (2*B)*(1-S) at hfinal
  rw [htime] at hfinal
  dsimp [S] at hfinal
  nlinarith

theorem shrinking_heat_late_gradient_norm_bound (g : SmoothRiemannianMetric I M)
    (u : ℝ → M → ℝ) (hu : SmoothScalarFamily (I := I) u) {T B : ℝ} (hT : T < 1)
    (hB : 0 ≤ B) (hRic : ∀ x v, g.inner x v v ≤ ricciTensor g x v v)
    (hpde : ∀ s ∈ Icc 0 T, 0 < s → ∀ y, HasDerivAt (fun t => u t y)
      (ΔG g ⟨u s, scalarFamily_slice hu s⟩ y / (2 * (1-s))) s)
    (hinit : ∀ y, (u 0 y)^2 ≤ B) :
    ∀ t ∈ Icc (1/2 : ℝ) T, ∀ x, Real.sqrt (gradientEnergy g u t x) ≤
      2*Real.sqrt B*Real.sqrt (1-t) := by
  intro t ht x
  have hh := Real.sqrt_le_sqrt (shrinking_heat_late_gradientEnergy_bound g u hu hT hRic hpde hinit t ht x)
  rw [Real.sqrt_mul (mul_nonneg (by norm_num : (0 : ℝ) ≤ 4) hB),
    Real.sqrt_mul (by norm_num : (0 : ℝ) ≤ 4)] at hh
  norm_num at hh
  exact hh

end BryantVerification.CylinderHeat
