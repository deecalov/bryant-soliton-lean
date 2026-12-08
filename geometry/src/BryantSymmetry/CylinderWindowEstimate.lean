import BryantSymmetry.FullCylinderVectorEstimate
import BryantSymmetry.InteriorShrinkingHeatWindow

/-! The cylinder vector estimate on a time window, and in the time of an ancient limit.

`full_cylinder_vector_estimate` asks for the vector equation on all of `(0, 1)`, up to the
singular time of the shrinking cylinder. A limit of ancient flows carries the cylinder
`2(1-s)·round + dz²` only for `s ≤ 0`. Two steps remove the mismatch.

* The tangential and the axial estimate hold for split fields `(W, u)` that are smooth and
  solve the split equations only on `(0, T)`, `T ≤ 1`, at the times `t ∈ [1/2, T)`.
* The split equations are invariant under `s = 1 - λ(1-t)`. A solution on the window
  `(1-λ, 0)` of the limit time is a solution on `(0, 1-1/λ)` of the model time. A bound `B` of
  the squared norm on the early part `(1-λ, 1-λ/2]` gives, on `[1-λ/2, 0)`,
  `|V - c·∂z|² ≤ L·B·(1-s)/λ`: the gain is the length `λ` of the window. -/
noncomputable section
open Bundle Manifold Set Filter MeasureTheory
open scoped Manifold ContDiff Topology RealInnerProductSpace InnerProductSpace
namespace BryantVerification.CylinderVector
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Tensor0SBundle
open DifferentialGeometry.Geometry.Connection DifferentialGeometry.Geometry.Metric
open DifferentialGeometry.Geometry.Operator
open DifferentialGeometry.Analysis.Elliptic DifferentialGeometry.Integral.L2
open DifferentialGeometry.Analysis.Spectral
open DifferentialGeometry.Integral.DivergenceTheorem
open DifferentialGeometry.PDE.RicciFlow.Perelman.KappaSolutions
open BryantVerification.Angular BryantVerification.CylinderHeat

set_option maxHeartbeats 2000000
set_option backward.isDefEq.respectTransparency false
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace
private local instance : Fact (Module.finrank ℝ (EuclideanSpace ℝ (Fin 3)) = 2+1) := ⟨by simp⟩
private local instance : MeasurableSpace SpatialNeckSphere := borel SpatialNeckSphere
private local instance : BorelSpace SpatialNeckSphere := ⟨rfl⟩
private local instance : ∀ y : SpatialNeckSphere, NormedAddCommGroup (TangentSpace (𝓡 2) y) :=
  fun _ => inferInstanceAs (NormedAddCommGroup (EuclideanSpace ℝ (Fin 2)))
private local instance : ∀ y : SpatialNeckSphere, NormedSpace ℝ (TangentSpace (𝓡 2) y) :=
  fun _ => inferInstanceAs (NormedSpace ℝ (EuclideanSpace ℝ (Fin 2)))

/-- The tangential equation on a window `(0, T)` determines the shifted heat output at
logarithmic time. The family is only required to be smooth on the window. -/
theorem shrinking_vector_semigroup_window {T : ℝ} (hT : T ≤ 1) (W : ℝ → SphereVector)
    (hW : SphereFamilySmoothOn W (Ioo 0 T))
    (hWeq : ∀ t ∈ Ioo (0:ℝ) T, ∀ y : SpatialNeckSphere, HasDerivAt (fun s => W s y)
      ((2*(1-t))⁻¹ • (rawBundleConnLap roundAngularMetric (LeviCivita roundAngularMetric) (W t) y+
        W t y)) t)
    {t : ℝ} (ht : t ∈ Ico (1/2:ℝ) T) :
    (vectorFlatCc roundAngularMetric (W t) : TensorL2 0 1 roundAngularMetric) =
      Real.exp (cylinderLogTime t) • tensorHeatSemigroup roundAngularMetric 0 1
        (cylinderLogTime t) (vectorFlatCc roundAngularMetric (W (1/4))) := by
  have ht1 : t ∈ Ico (1/2:ℝ) 1 := ⟨ht.1, ht.2.trans_le hT⟩
  obtain ⟨V,hV,hVe,hVevent⟩ := vectorFamily_extend_time_slab W hW isOpen_Ioo
    (a := 1/4) (b := t) (by linarith [ht.1])
    (fun s hs => ⟨by linarith [hs.1],hs.2.trans_lt ht.2⟩)
  let Z : ℝ → SphereVector := fun s => V (shrinkingClock s)
  have hc : ContMDiff 𝓘(ℝ) 𝓘(ℝ) ∞ shrinkingClock := by
    exact (show ContDiff ℝ ∞ shrinkingClock by unfold shrinkingClock; fun_prop).contMDiff
  have hZ : SphereFamilySmooth Z :=
    hV.comp (contMDiff_fst.prodMk (hc.comp contMDiff_snd))
  have hZp (s : ℝ) (hs : s ∈ Icc 0 (cylinderLogTime t)) (y : SpatialNeckSphere) :
      HasDerivAt (fun r => Z r y)
        (rawBundleConnLap roundAngularMetric (LeviCivita roundAngularMetric) (Z s) y+Z s y) s := by
    have hsl := shrinkingClock_slab ht1 hs
    have hsl' : shrinkingClock s ∈ Ioo (0:ℝ) T :=
      ⟨by linarith [hsl.1],hsl.2.trans_lt ht.2⟩
    have he : (fun r => V r y) =ᶠ[𝓝 (shrinkingClock s)] (fun r => W r y) :=
      (hVevent _ hsl).fun_comp (fun A : SphereVector => A y)
    have hd := (hWeq _ hsl' y).congr_of_eventuallyEq he
    rw [← hVe _ hsl] at hd
    have hh := hd.scomp s (shrinkingClock_hasDerivAt s)
    have hn : 2*(1-shrinkingClock s)≠0 := by linarith [hsl'.2, hT]
    simp only [smul_smul,mul_inv_cancel₀ hn,one_smul] at hh
    convert hh using 1 <;> rfl
  have he := vector_pde_semigroup roundAngularMetric Z hZ hZp
    (t := cylinderLogTime t) ⟨(by linarith [cylinderLogTime_lower ht1]),le_rfl⟩
  simp only [sub_zero,Z,shrinkingClock_zero,shrinkingClock_logTime ht1.2] at he
  rw [hVe t ⟨by linarith [ht.1],le_rfl⟩,hVe (1/4) ⟨le_rfl,by linarith [ht.1]⟩] at he
  exact he

/-- **The tangential bound on a window.** The size of `W` at the time `1/4` controls it at
every later time of the window. -/
theorem shrinking_vector_tangential_window :
    ∃ K : ℝ, 0≤K ∧ ∀ {T : ℝ} (_ : T ≤ 1) (W : ℝ → SphereVector),
      SphereFamilySmoothOn W (Ioo 0 T) →
      (∀ t ∈ Ioo (0:ℝ) T, ∀ y : SpatialNeckSphere, HasDerivAt (fun s => W s y)
        ((2*(1-t))⁻¹ • (rawBundleConnLap roundAngularMetric (LeviCivita roundAngularMetric) (W t) y+
          W t y)) t) →
      ∀ {B : ℝ}, (∀ q, roundAngularMetric.inner q (W (1/4) q) (W (1/4) q)≤B) →
      ∀ t ∈ Ico (1/2:ℝ) T, ∀ y, roundAngularMetric.inner y (W t y) (W t y)≤K*B := by
  obtain ⟨C,hC,hbound⟩ := angularHeat_pointwise_after_delay
    (by simp : Module.finrank ℝ (EuclideanSpace ℝ (Fin 2))=2)
    roundAngularMetric roundAngular_ricci (δ := 1/8) (by norm_num) (by norm_num)
  refine ⟨C ^ 2*roundAngularVolume,mul_nonneg (sq_nonneg C) roundAngularVolume_nonneg,?_⟩
  intro T hT W hW hWeq B hinit t ht y
  have ht1 : t ∈ Ico (1/2:ℝ) 1 := ⟨ht.1, ht.2.trans_le hT⟩
  have hL2 := vectorFlat_l2_bound (W (1/4)) hinit
  have hp := hbound (cylinderLogTime t) (cylinderLogTime_lower ht1)
    (vectorFlatCc roundAngularMetric (W (1/4))) (vectorFlatCc roundAngularMetric (W t))
    (shrinking_vector_semigroup_window hT W hW hWeq ht) y
  rw [vectorFlat_fiber_norm] at hp
  exact hp.trans (by nlinarith [mul_le_mul_of_nonneg_left hL2 (sq_nonneg C)])

/-- **The cylinder vector estimate in the time of an ancient limit.** Split fields `(W, u)`
on the round sphere, smooth and solving the split vector equation of the shrinking cylinder
`2(1-s)·round + dz²` on the window `(1-λ, 0)`. If the squared norm is at most `B` on the
early part `(1-λ, 1-λ/2]`, then on `[1-λ/2, 0)` the field is within `L·B·(1-s)/λ` (squared
norm) of a multiple of the axial field. -/
theorem shrinking_cylinder_limit_window_estimate :
    ∃ L : ℝ, 0 ≤ L ∧ ∀ {lam : ℝ} (_ : 1 < lam) (W : ℝ → SphereVector)
      (u : ℝ → SpatialNeckSphere → ℝ),
      SphereFamilySmoothOn W (Ioo (1-lam) 0) →
      ∀ (hu : ContMDiffOn (𝓘(ℝ,ℝ).prod (𝓡 2)) 𝓘(ℝ,ℝ) ∞
        (fun p : ℝ × SpatialNeckSphere => u p.1 p.2) (Ioo (1-lam) 0 ×ˢ univ)),
      (∀ s ∈ Ioo (1-lam) 0, ∀ y : SpatialNeckSphere, HasDerivAt (fun r => W r y)
        ((2*(1-s))⁻¹ • (rawBundleConnLap roundAngularMetric (LeviCivita roundAngularMetric) (W s) y+
          W s y)) s) →
      (∀ s (hs : s ∈ Ioo (1-lam) 0), ∀ y, HasDerivAt (fun r => u r y)
        (ΔG (roundMetric (E := EuclideanSpace ℝ (Fin 3)) (n := 2))
          ⟨u s, scalarFamily_slice_on_time u hu hs⟩ y / (2 * (1-s))) s) →
      ∀ {B : ℝ}, 0 ≤ B →
      (∀ s ∈ Ioc (1-lam) (1-lam/2), ∀ y,
        2*(1-s)*roundAngularMetric.inner y (W s y) (W s y) + (u s y)^2 ≤ B) →
      ∀ s ∈ Ico (1-lam/2) 0, ∃ c : ℝ, ∀ y,
        2*(1-s)*roundAngularMetric.inner y (W s y) (W s y) + (u s y - c)^2 ≤
          L*B*((1-s)/lam) := by
  obtain ⟨K,hK,htan⟩ := shrinking_vector_tangential_window
  refine ⟨4*K/3+(3*Real.pi)^2, by positivity, ?_⟩
  intro lam hlam W u hW hu hWeq hueq B hB hearly s hs
  have hl0 : 0 < lam := by linarith
  have hl : lam ≠ 0 := hl0.ne'
  -- the model time
  let σ : ℝ → ℝ := fun t => 1-lam*(1-t)
  let T : ℝ := 1-1/lam
  have hT : T ≤ 1 := by
    have : 0 < 1/lam := by positivity
    dsimp only [T]
    linarith
  have hσmem : ∀ t ∈ Ioo (0:ℝ) T, σ t ∈ Ioo (1-lam) 0 := by
    intro t ht
    have h1 : t < 1-1/lam := ht.2
    have h2 : 1/lam < 1-t := by linarith
    have h3 : 1 < lam*(1-t) := by
      have := mul_lt_mul_of_pos_left h2 hl0
      rwa [mul_one_div_cancel hl0.ne'] at this
    constructor
    · dsimp only [σ]
      nlinarith [mul_pos hl0 ht.1]
    · dsimp only [σ]
      linarith
  have hσc : ContMDiff 𝓘(ℝ) 𝓘(ℝ) ∞ σ :=
    (show ContDiff ℝ ∞ (fun t : ℝ => 1-lam*(1-t)) by fun_prop).contMDiff
  have hσd : ∀ t : ℝ, HasDerivAt σ lam t := by
    intro t
    have h := (((hasDerivAt_id t).const_sub 1).const_mul lam).const_sub 1
    have hv : -(lam * -1) = lam := by ring
    rw [hv] at h
    exact h
  let W' : ℝ → SphereVector := fun t => W (σ t)
  let u' : ℝ → SpatialNeckSphere → ℝ := fun t y => u (σ t) y
  have hW' : SphereFamilySmoothOn W' (Ioo 0 T) := by
    have h := ContMDiffOn.comp (s := (univ : Set SpatialNeckSphere) ×ˢ Ioo (0:ℝ) T) hW
      (contMDiff_fst.prodMk (hσc.comp contMDiff_snd)).contMDiffOn
      (fun p hp => ⟨mem_univ _, hσmem p.2 hp.2⟩)
    exact h
  have hu' : ContMDiffOn (𝓘(ℝ,ℝ).prod (𝓡 2)) 𝓘(ℝ,ℝ) ∞
      (fun p : ℝ × SpatialNeckSphere => u' p.1 p.2) (Ioo 0 T ×ˢ univ) := by
    have h := ContMDiffOn.comp (s := Ioo (0:ℝ) T ×ˢ (univ : Set SpatialNeckSphere)) hu
      ((hσc.comp contMDiff_fst).prodMk contMDiff_snd).contMDiffOn
      (fun p hp => ⟨hσmem p.1 hp.1, mem_univ _⟩)
    exact h
  have hden : ∀ t : ℝ, 2*(1-σ t) = lam*(2*(1-t)) := by
    intro t
    dsimp only [σ]
    ring
  have hW'eq : ∀ t ∈ Ioo (0:ℝ) T, ∀ y : SpatialNeckSphere, HasDerivAt (fun r => W' r y)
      ((2*(1-t))⁻¹ • (rawBundleConnLap roundAngularMetric (LeviCivita roundAngularMetric) (W' t) y+
        W' t y)) t := by
    intro t ht y
    have hh := (hWeq (σ t) (hσmem t ht) y).scomp t (hσd t)
    have h1t : (1:ℝ)-t ≠ 0 := by
      have : t < 1 := ht.2.trans_le hT
      linarith
    have hk : lam*(2*(1-σ t))⁻¹ = (2*(1-t))⁻¹ := by
      rw [hden t, mul_inv, ← mul_assoc, mul_inv_cancel₀ hl, one_mul]
    rw [smul_smul, hk] at hh
    exact hh
  have hu'eq : ∀ t (ht : t ∈ Ioo (0:ℝ) T), ∀ y, HasDerivAt (fun r => u' r y)
      (ΔG (roundMetric (E := EuclideanSpace ℝ (Fin 3)) (n := 2))
        ⟨u' t, scalarFamily_slice_on_time u' hu' ht⟩ y / (2 * (1-t))) t := by
    intro t ht y
    have hd := (hueq (σ t) (hσmem t ht) y).comp t (hσd t)
    have h1t : (1:ℝ)-t ≠ 0 := by
      have : t < 1 := ht.2.trans_le hT
      linarith
    have hval : ΔG (roundMetric (E := EuclideanSpace ℝ (Fin 3)) (n := 2))
          ⟨u (σ t), scalarFamily_slice_on_time u hu (hσmem t ht)⟩ y / (2*(1-σ t))*lam =
        ΔG (roundMetric (E := EuclideanSpace ℝ (Fin 3)) (n := 2))
          ⟨u (σ t), scalarFamily_slice_on_time u hu (hσmem t ht)⟩ y / (2*(1-t)) := by
      rw [hden t]
      field_simp
    rw [hval] at hd
    exact hd
  -- early bounds
  have hearlyσ : ∀ t ∈ Ioc (0:ℝ) (1/2), σ t ∈ Ioc (1-lam) (1-lam/2) := by
    intro t ht
    constructor
    · dsimp only [σ]
      nlinarith [mul_pos hl0 ht.1]
    · dsimp only [σ]
      nlinarith [mul_nonneg hl0.le (sub_nonneg.mpr ht.2)]
  have hinit : ∀ q, roundAngularMetric.inner q (W' (1/4) q) (W' (1/4) q) ≤ 2*B/(3*lam) := by
    intro q
    have hh := hearly (σ (1/4)) (hearlyσ (1/4) ⟨by norm_num, by norm_num⟩) q
    have hσ4 : 2*(1-σ (1/4)) = 3*lam/2 := by
      dsimp only [σ]
      ring
    rw [hσ4] at hh
    have hsq := sq_nonneg (u (σ (1/4)) q)
    rw [le_div_iff₀ (by linarith : (0:ℝ) < 3*lam)]
    change roundAngularMetric.inner q (W (σ (1/4)) q) (W (σ (1/4)) q) * (3*lam) ≤ 2*B
    nlinarith
  have hscalar : ∀ t ∈ Ioc (0:ℝ) (1/2), ∀ y, (u' t y)^2 ≤ B := by
    intro t ht y
    have hh := hearly (σ t) (hearlyσ t ht) y
    have hσ1 : 0 ≤ 2*(1-σ t) := by
      rw [hden t]
      have : 0 ≤ 1-t := by linarith [ht.2]
      exact mul_nonneg hl0.le (mul_nonneg (by norm_num) this)
    have hn := mul_nonneg hσ1 (metric_inner_self_nonneg roundAngularMetric y (W (σ t) y))
    change (u (σ t) y)^2 ≤ B
    linarith
  -- the time of the model
  let t : ℝ := 1-(1-s)/lam
  have hst : σ t = s := by
    dsimp only [σ, t]
    field_simp
    try ring
  have h1t : 1-t = (1-s)/lam := by
    dsimp only [t]
    ring
  have ht : t ∈ Ico (1/2:ℝ) T := by
    have hs1 : 1-s ≤ lam/2 := by linarith [hs.1]
    have hs2 : 1 < 1-s := by linarith [hs.2]
    constructor
    · have : (1-s)/lam ≤ 1/2 := by
        rw [div_le_iff₀ hl0]
        linarith
      dsimp only [t]
      linarith
    · have hpos : 0 < (1-s-1)/lam := div_pos (by linarith) hl0
      have e : (1-s)/lam-1/lam = (1-s-1)/lam := by ring
      dsimp only [t, T]
      linarith
  have ht0 : 0 ≤ (1-s)/lam := by
    have : 0 ≤ 1-s := by linarith [hs.2]
    exact div_nonneg this hl0.le
  let p : SpatialNeckSphere := Classical.arbitrary SpatialNeckSphere
  refine ⟨u s p, ?_⟩
  intro y
  have htang := htan hT W' hW' hW'eq hinit t ht y
  have hosc := roundSphere_window_heat_oscillation u' hT hu' hB hu'eq hscalar t ht p y
  change roundAngularMetric.inner y (W (σ t) y) (W (σ t) y) ≤ K*(2*B/(3*lam)) at htang
  change |u (σ t) y - u (σ t) p| ≤ 3*Real.pi*Real.sqrt B*Real.sqrt (1-t) at hosc
  rw [hst] at htang hosc
  rw [h1t] at hosc
  have hsquare : (u s y-u s p)^2 ≤ (3*Real.pi)^2*B*((1-s)/lam) := by
    have hh := pow_le_pow_left₀ (abs_nonneg _) hosc 2
    rw [sq_abs] at hh
    simpa only [mul_pow,Real.sq_sqrt hB,Real.sq_sqrt ht0] using hh
  have h1s : 0 ≤ 2*(1-s) := by linarith [hs.2]
  have hmul := mul_le_mul_of_nonneg_left htang h1s
  have hrew : 2*(1-s)*(K*(2*B/(3*lam))) = 4*K/3*B*((1-s)/lam) := by
    field_simp
    try ring
  rw [hrew] at hmul
  have hexp : (4*K/3+(3*Real.pi)^2)*B*((1-s)/lam) =
      4*K/3*B*((1-s)/lam)+(3*Real.pi)^2*B*((1-s)/lam) := by ring
  rw [hexp]
  exact add_le_add hmul hsquare

end BryantVerification.CylinderVector
