import BryantSymmetry.RoundSphereOscillation
import DifferentialGeometry.Analysis.Calculus.Cutoff.Clamp.Smooth

noncomputable section
open Bundle Manifold Set Filter
open scoped Manifold ContDiff Topology

namespace BryantVerification.CylinderHeat
open DifferentialGeometry DifferentialGeometry.Geometry
open DifferentialGeometry.Geometry.Operator DifferentialGeometry.Geometry.Curvature
open DifferentialGeometry.Integral.DivergenceTheorem
open DifferentialGeometry.PDE.RicciFlow.Perelman.KappaSolutions

set_option maxHeartbeats 1800000
set_option backward.isDefEq.respectTransparency false
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace

section General

variable {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E] [FiniteDimensional ℝ E]
  {H : Type*} [TopologicalSpace H] {I : ModelWithCorners ℝ E H}
  {M : Type*} [TopologicalSpace M] [ChartedSpace H M] [IsManifold I ∞ M]

omit [FiniteDimensional ℝ E] [IsManifold I ∞ M] in
/-- Extend a scalar family from an open time interval without changing it
near any point of a specified compact time slab. -/
theorem scalarFamily_extend_time_slab
    (u : ℝ → M → ℝ) {U : Set ℝ}
    (hu : ContMDiffOn (𝓘(ℝ, ℝ).prod I) 𝓘(ℝ, ℝ) ∞
      (fun p : ℝ × M => u p.1 p.2) (U ×ˢ univ))
    (hU : IsOpen U) {a b : ℝ} (hab : a < b) (hsub : Icc a b ⊆ U) :
    ∃ v : ℝ → M → ℝ, SmoothScalarFamily (I := I) v ∧
      (∀ t ∈ Icc a b, v t = u t) ∧
      ∀ t ∈ Icc a b, ∀ x, (fun s => v s x) =ᶠ[𝓝 t] (fun s => u s x) := by
  obtain ⟨ρ, lo, hi, hlo, hhi, hρ, hid, _, hrange⟩ :=
    exists_smooth_time_clamp_range_subset hU hab hsub
  let v : ℝ → M → ℝ := fun t x => u (ρ t) x
  have hv : SmoothScalarFamily (I := I) v :=
    hu.comp_contMDiff ((hρ.contMDiff.comp contMDiff_fst).prodMk contMDiff_snd)
      (fun p => ⟨hrange p.1, mem_univ p.2⟩)
  have heq (t : ℝ) (ht : t ∈ Icc a b) : ρ t = t :=
    hid ⟨hlo.le.trans ht.1, ht.2.trans hhi.le⟩
  refine ⟨v, hv, fun t ht => by dsimp [v]; rw [heq t ht], ?_⟩
  intro t ht x
  filter_upwards [isOpen_Ioo.mem_nhds
    (show t ∈ Ioo lo hi from ⟨hlo.trans_le ht.1, ht.2.trans_lt hhi⟩)] with s hs
  change u (ρ s) x = u s x
  rw [hid ⟨hs.1.le, hs.2.le⟩]
  rfl

omit [FiniteDimensional ℝ E] [IsManifold I ∞ M] in
theorem scalarFamily_slice_on_time
    (u : ℝ → M → ℝ) {U : Set ℝ}
    (hu : ContMDiffOn (𝓘(ℝ, ℝ).prod I) 𝓘(ℝ, ℝ) ∞
      (fun p : ℝ × M => u p.1 p.2) (U ×ˢ univ)) {t : ℝ} (ht : t ∈ U) :
    ContMDiff I 𝓘(ℝ, ℝ) ∞ (u t) :=
  hu.comp_contMDiff (contMDiff_const.prodMk contMDiff_id) (fun x => ⟨ht, mem_univ x⟩)

variable [I.Boundaryless] [NeZero (Module.finrank ℝ E)] [T2Space M] [CompactSpace M]

/-- Interior-time estimate for a family smooth only on (0,1) x M.
The equation and scalar size on early positive times suffice; no extension
or initial derivative estimate is required as input. -/
theorem shrinking_heat_interior_gradientEnergy_bound
    (g : SmoothRiemannianMetric I M) (u : ℝ → M → ℝ)
    (hu : ContMDiffOn (𝓘(ℝ, ℝ).prod I) 𝓘(ℝ, ℝ) ∞
      (fun p : ℝ × M => u p.1 p.2) (Ioo 0 1 ×ˢ univ)) {B : ℝ}
    (hRic : ∀ x v, g.inner x v v ≤ ricciTensor g x v v)
    (hpde : ∀ s (hs : s ∈ Ioo (0 : ℝ) 1), ∀ y, HasDerivAt (fun t => u t y)
      (ΔG g ⟨u s, scalarFamily_slice_on_time u hu hs⟩ y /
        (2 * (1-s))) s)
    (hearly : ∀ s ∈ Ioc (0 : ℝ) (1/2), ∀ y, (u s y)^2 ≤ B) :
    ∀ t ∈ Ico (1/2 : ℝ) 1, ∀ x, gradientEnergy g u t x ≤ 8*B*(1-t) := by
  intro t ht x
  obtain ⟨v, hv, hveq, hvevent⟩ := scalarFamily_extend_time_slab u hu isOpen_Ioo
    (show (1/4 : ℝ) < t by linarith [ht.1])
    (show Icc (1/4 : ℝ) t ⊆ Ioo 0 1 by intro s hs; constructor <;> linarith [hs.1, hs.2, ht.2])
  have hvp (s : ℝ) (hs : s ∈ Icc (1/4 : ℝ) t) (y : M) :
      HasDerivAt (fun z => v z y) (ΔG g ⟨v s,scalarFamily_slice hv s⟩ y /
        (2*(1-s))) s := by
    have hs' : s ∈ Ioo (0 : ℝ) 1 := ⟨by linarith [hs.1], hs.2.trans_lt ht.2⟩
    have hd := (hpde s hs' y).congr_of_eventuallyEq (hvevent s hs y)
    simpa only [hveq s hs] using hd
  let w : ℝ → M → ℝ := fun r y => v (r+1/4) y
  have hw : SmoothScalarFamily (I := I) w :=
    hv.comp ((contMDiff_fst.add contMDiff_const).prodMk contMDiff_snd)
  have hwinit (y : M) : (w 0 y)^2 ≤ B := by
    dsimp only [w]
    norm_num only [zero_add]
    rw [hveq (1/4) ⟨le_rfl,by linarith [ht.1]⟩]
    exact hearly _ ⟨by norm_num,by norm_num⟩ y
  have ha (r : ℝ) (hr : r ∈ Icc (0 : ℝ) (1/4)) :
      (1/2 : ℝ) ≤ 1/(2*(1-(r+1/4))) := by
    have hd : 0 < 2*(1-(r+1/4)) := by linarith [hr.2]
    apply (le_div_iff₀ hd).mpr
    nlinarith [hr.1]
  have hwp (r : ℝ) (hr : r ∈ Icc (0 : ℝ) (1/4)) (_hr0 : 0 < r) (y : M) :
      HasDerivAt (fun z => w z y)
        ((1/(2*(1-(r+1/4)))) * ΔG g ⟨w r,scalarFamily_slice hw r⟩ y) r := by
    have hd := (hvp (r+1/4) ⟨by linarith [hr.1],by linarith [hr.2,ht.1]⟩ y).comp r
      ((hasDerivAt_id r).add_const (1/4 : ℝ))
    convert hd using 1 <;> first | rfl | (dsimp only [w]; ring)
  have hb := heat_bernstein_gradient_bound g w hw (fun r => 1/(2*(1-(r+1/4))))
    (fun y z => (metric_inner_self_nonneg g y z).trans (hRic y z)) ha hwp hwinit
  have hhalf (y : M) : gradientEnergy g v (1/2) y ≤ 4*B := by
    have hh := hb (1/4) ⟨by norm_num,le_rfl⟩ y
    change (1/4 : ℝ)*gradientEnergy g v (1/4+1/4) y + (v (1/4+1/4) y)^2 ≤ B at hh
    norm_num only [show (1/4 : ℝ)+1/4=1/2 by norm_num] at hh
    nlinarith [sq_nonneg (v (1/2) y)]
  let z : ℝ → M → ℝ := fun r y => v ((r+1)/2) y
  have hz : SmoothScalarFamily (I := I) z :=
    hv.comp (((contMDiff_fst.add contMDiff_const).div_const 2).prodMk contMDiff_snd)
  let S := 2*t-1
  have hS : S < 1 := by dsimp [S]; linarith [ht.2]
  have hzinit (y : M) : gradientEnergy g z 0 y ≤ 4*B := by
    change gradientEnergy g v ((0+1)/2) y ≤ 4*B
    norm_num only [zero_add, one_div]
    exact hhalf y
  have hzp (r : ℝ) (hr : r ∈ Icc 0 S) (_hr0 : 0 < r) (y : M) :
      HasDerivAt (fun a => z a y) (ΔG g ⟨z r,scalarFamily_slice hz r⟩ y / (2*(1-r))) r := by
    have hs : (r+1)/2 ∈ Icc (1/4 : ℝ) t := by
      dsimp only [S] at hr
      constructor <;> linarith [hr.1,hr.2]
    have hd := (hvp ((r+1)/2) hs y).comp r
      (((hasDerivAt_id r).add_const 1).div_const 2)
    have hn : 1-r ≠ 0 := by linarith [hr.2,hS]
    have hden : 2*(1-(r+1)/2) = 1-r := by ring
    convert hd using 1 <;> first | rfl | (dsimp only [z]; rw [hden]; field_simp [hn])
  have hh := shrinking_heat_gradientEnergy_bound g z hz hS hRic hzp hzinit
    S ⟨by dsimp [S]; linarith [ht.1],le_rfl⟩ x
  have heq : (S+1)/2=t := by dsimp [S]; ring
  change gradientEnergy g v ((S+1)/2) x ≤ (4*B)*(1-S) at hh
  rw [heq] at hh
  have hvt := hveq t ⟨by linarith [ht.1],le_rfl⟩
  change normGradSqFun g (v t) x ≤ _ at hh
  rw [hvt] at hh
  dsimp only [S] at hh
  dsimp only [gradientEnergy]
  nlinarith

end General

private local instance : Fact (Module.finrank ℝ (EuclideanSpace ℝ (Fin 3)) = 2 + 1) := ⟨by simp⟩

/-- The axial oscillation estimate with exactly the open-time smoothness
and early-time scalar bound supplied by a shrinking-cylinder limit. -/
theorem roundSphere_interior_heat_oscillation
    (u : ℝ → SpatialNeckSphere → ℝ)
    (hu : ContMDiffOn (𝓘(ℝ, ℝ).prod (𝓡 2)) 𝓘(ℝ, ℝ) ∞
      (fun p : ℝ × SpatialNeckSphere => u p.1 p.2) (Ioo 0 1 ×ˢ univ))
    {B : ℝ} (hB : 0 ≤ B)
    (hpde : ∀ s (hs : s ∈ Ioo (0 : ℝ) 1), ∀ y, HasDerivAt (fun t => u t y)
      (ΔG (roundMetric (E := EuclideanSpace ℝ (Fin 3)) (n := 2))
        ⟨u s, scalarFamily_slice_on_time u hu hs⟩ y / (2 * (1-s))) s)
    (hearly : ∀ s ∈ Ioc (0 : ℝ) (1/2), ∀ y, (u s y)^2 ≤ B) :
    ∀ t ∈ Ico (1/2 : ℝ) 1, ∀ p q,
      |u t q - u t p| ≤ 3 * Real.pi * Real.sqrt B * Real.sqrt (1-t) := by
  let g := roundMetric (E := EuclideanSpace ℝ (Fin 3)) (n := 2)
  have hRic : ∀ x v, g.inner x v v ≤ ricciTensor g x v v := by
    intro x v
    dsimp only [g]
    rw [ricciTensor_roundSphere]
    norm_num only [Nat.cast_ofNat, show (2 : ℝ)-1=1 by norm_num, one_mul]
    exact le_rfl
  intro t ht p q
  have ht' : t ∈ Ioo (0 : ℝ) 1 := ⟨by linarith [ht.1],ht.2⟩
  have hgrad (x : SpatialNeckSphere) : Real.sqrt (normGradSqFun g (u t) x) ≤
      3 * Real.sqrt B * Real.sqrt (1-t) := by
    have he := shrinking_heat_interior_gradientEnergy_bound g u hu hRic hpde hearly t ht x
    apply (Real.sqrt_le_iff).mpr
    refine ⟨by positivity, ?_⟩
    rw [mul_pow, mul_pow, Real.sq_sqrt hB, Real.sq_sqrt (by linarith [ht.2] : 0 ≤ 1-t)]
    change normGradSqFun g (u t) x ≤ _ at he
    nlinarith [mul_nonneg hB (show 0 ≤ 1-t by linarith [ht.2])]
  have hh := roundSphere_oscillation_of_gradient_bound (u t)
    (scalarFamily_slice_on_time u hu ht') (by positivity) hgrad p q
  nlinarith

theorem roundSphere_interior_heat_mod_constants
    (u : ℝ → SpatialNeckSphere → ℝ)
    (hu : ContMDiffOn (𝓘(ℝ, ℝ).prod (𝓡 2)) 𝓘(ℝ, ℝ) ∞
      (fun p : ℝ × SpatialNeckSphere => u p.1 p.2) (Ioo 0 1 ×ˢ univ))
    {B : ℝ} (hB : 0 ≤ B)
    (hpde : ∀ s (hs : s ∈ Ioo (0 : ℝ) 1), ∀ y, HasDerivAt (fun t => u t y)
      (ΔG (roundMetric (E := EuclideanSpace ℝ (Fin 3)) (n := 2))
        ⟨u s, scalarFamily_slice_on_time u hu hs⟩ y / (2 * (1-s))) s)
    (hearly : ∀ s ∈ Ioc (0 : ℝ) (1/2), ∀ y, (u s y)^2 ≤ B) (p : SpatialNeckSphere) :
    ∀ t ∈ Ico (1/2 : ℝ) 1, ∃ c : ℝ, ∀ q,
      |u t q - c| ≤ 3 * Real.pi * Real.sqrt B * Real.sqrt (1-t) := by
  intro t ht
  exact ⟨u t p, roundSphere_interior_heat_oscillation u hu hB hpde hearly t ht p⟩

end BryantVerification.CylinderHeat
