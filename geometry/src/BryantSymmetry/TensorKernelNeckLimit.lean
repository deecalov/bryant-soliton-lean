import BryantSymmetry.TensorKernelBlowdown
import BryantSymmetry.WholeLevelLimitTransfer

/-! Detecting a non-Ricci solution on the central sphere of shrinking spatial necks. -/
noncomputable section
set_option autoImplicit false
set_option backward.isDefEq.respectTransparency false
open Bundle Manifold Set Filter
open scoped Manifold ContDiff Topology

namespace BryantVerification.Killing
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Curvature
open DifferentialGeometry.Tensor0SBundle
open DifferentialGeometry.PDE.RicciFlow.Perelman.KappaSolutions
open BryantVerification.UpstreamAdapter BryantVerification.Symmetry
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace

variable {M : Type*} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M] [SigmaCompactSpace M]
  {g : SmoothRiemannianMetric (model 3) M} {f : C^∞⟮model 3, M; ℝ⟯} {κ : ℝ}
local notation "T2" => Tensor0SField (I := model 3) (M := M) (n := ∞) 2
attribute [local instance] r17ThreeCharted r17Three_isManifold r17ThreeTangentT2

/-- With any prescribed error threshold, a non-Ricci solution produces genuine spatial
necks of improving quality. On every thin slab, eventually every Ricci coefficient
fails somewhere on the marked potential level. The same normalized tensors satisfy
the uniform sublevel bound right up to their outer radii. -/
theorem steady_nonricci_tensor_neck_obstruction (h : SteadyNoncollapsed3 g f κ) (p : M)
    (hu : ∀ x, 1 ≤ shiftedPotential f p x) :
    ∃ B > 0, ∀ {ε : ℝ}, 0 < ε → ε ≤ 1 → ∀ (A : T2),
      A ∈ decayingSymmetricTensorKernel g f (shiftedPotential f p) ε →
      (¬ ∃ a : ℝ, A = a • metricRicci g) → ∀ K : ℝ, 0 ≤ K →
      ∃ τ ∈ Ioo (0:ℝ) 1, ∃ (r : ℕ → ℝ) (q : ℕ → M) (H : ℕ → T2)
        (δ : ℕ → ℝ) (mark : ℕ → SpatialNeckSphere)
        (W : ∀ n, SpatialNeckWitness (r17ThreeMetric g) (mark n) (q n) (δ n)),
        Tendsto r atTop atTop ∧ Tendsto δ atTop (𝓝 0) ∧
        (∀ n, shiftedPotential f p (q n) = τ*r n ∧
          H n ∈ decayingSymmetricTensorKernel g f (shiftedPotential f p) ε ∧
          levelRicciDeviation g (shiftedPotential f p) (H n) (r n) = 1 ∧
          (∀ x, shiftedPotential f p x ≤ r n →
            metricTensorNorm g (H n) x ≤ B*r n/shiftedPotential f p x)) ∧
        ∀ t > (0:ℝ), ∀ᶠ n in atTop, ∀ b : ℝ, ∃ x : spatialNeckBuffer (δ n),
          |x.val.2| < t ∧ shiftedPotential f p ((W n).embedding x) = τ*r n ∧
          K < metricTensorNorm g (H n - b • metricRicci g) ((W n).embedding x) := by
  classical
  obtain ⟨B, hB, hseq⟩ := steady_nonricci_normalized_tensor_sequence h p hu
  refine ⟨B, hB, fun {ε} hε hε1 A hA hn K hK => ?_⟩
  let τ := (1/(4*(K+1)))^(ε⁻¹)
  have hx : 0 < 1/(4*(K+1)) := by positivity
  have hx1 : 1/(4*(K+1)) < 1 := (div_lt_one (by positivity)).mpr (by linarith)
  have hτ : 0 < τ := Real.rpow_pos_of_pos hx _
  have hτ1 : τ < 1 := Real.rpow_lt_one hx.le hx1 (inv_pos.mpr hε)
  have hτε : τ^ε = 1/(4*(K+1)) := by
    rw [show τ^ε = (1/(4*(K+1)))^(ε⁻¹*ε) by rw [Real.rpow_mul hx.le], inv_mul_cancel₀ hε.ne', Real.rpow_one]
  have hlarge : K < (2*τ^ε)⁻¹ := by
    rw [hτε]
    field_simp
    nlinarith
  obtain ⟨s, a, y, hs, hdata⟩ := hseq hε1 A hA hn hτ hτ1
  have hy : Tendsto (fun n => paperPotential f (y n)) atTop atTop := by
    apply tendsto_atTop.mpr
    intro c
    filter_upwards [(tendsto_atTop.mp hs) ((c+(1-paperPotential f p))/τ)] with n hn
    have he := (hdata n).2.1
    change paperPotential f (y n) + (1-paperPotential f p) = τ*s n at he
    have := (div_le_iff₀ hτ).mp hn
    linarith
  let δ := fun n : ℕ => 1/((n:ℝ)+2)
  have hδ (n : ℕ) : 0 < δ n := by dsimp [δ]; positivity
  have hδ1 (n : ℕ) : δ n < 1 := by
    apply (div_lt_one (by positivity : (0:ℝ)<n+2)).mpr
    linarith [Nat.cast_nonneg (α := ℝ) n]
  have hlim : Tendsto δ atTop (𝓝 0) := by
    apply tendsto_const_nhds.div_atTop
    exact tendsto_atTop_add_const_right _ 2 tendsto_natCast_atTop_atTop
  have hneck (n : ℕ) := steady_uniform_spatial_necks h (hδ n) (hδ1 n)
  choose c hc using hneck
  have hpick (n : ℕ) : ∃ k : ℕ, n ≤ k ∧ c n ≤ paperPotential f (y k) :=
    ((eventually_ge_atTop n).and ((tendsto_atTop.mp hy) (c n))).exists
  choose k hnk hck using hpick
  have hk : Tendsto k atTop atTop := tendsto_atTop_mono hnk tendsto_id
  choose mark W using fun n => hc n (y (k n)) (hck n)
  let V := fun n => (W n).some
  let u := shiftedPotential f p
  let H := fun n => (levelRicciDeviation g u A (s (k n)))⁻¹ • (A - a (k n) • metricRicci g)
  refine ⟨τ, ⟨hτ,hτ1⟩, fun n => s (k n), fun n => y (k n), H, δ, mark, V,
    hs.comp hk, hlim, fun n => ?_, fun t ht => ?_⟩
  · obtain ⟨_, hq, _, hH, _, he, hbd, _⟩ := hdata (k n)
    exact ⟨hq, hH, he, hbd⟩
  filter_upwards [steady_neck_sequence_captures_whole_levels h δ (fun n => y (k n))
    mark V hlim (hy.comp hk) t ht] with n hcap
  intro b
  obtain ⟨_, hq, _, _, _, _, _, hlow⟩ := hdata (k n)
  have hbad : ∃ z, u z = τ*s (k n) ∧ K < metricTensorNorm g (H n - b • metricRicci g) z := by
    by_contra! hall
    exact (not_le_of_gt (hlarge.trans_le hlow)) (levelRicciDeviation_le u (H n) hK hall)
  obtain ⟨z, hz, hbad⟩ := hbad
  have hF : paperPotential f z = paperPotential f (y (k n)) := by
    have he := hz.trans hq.symm
    exact add_right_cancel he
  obtain ⟨x, hx, he⟩ := hcap hF
  exact ⟨x, hx, he ▸ hz, he ▸ hbad⟩

/-- A strict upper bound on the central sphere is incompatible with obstructions
on arbitrarily thin slabs if the actual errors converge uniformly there. -/
theorem tensor_neck_limit_has_large_error {δ : ℕ → ℝ}
    (v : ℕ → SpatialNeckCylinder → ℝ) (vLim : SpatialNeckCylinder → ℝ)
    (hv : Continuous vLim) (K : ℝ)
    (hbad : ∀ t > (0:ℝ), ∀ᶠ n in atTop, ∃ x : spatialNeckBuffer (δ n),
      |x.val.2| < t ∧ K < v n x.val)
    (hconv : TendstoUniformlyOn v vLim atTop (univ ×ˢ Icc (-1:ℝ) 1)) :
    ∃ θ : SpatialNeckSphere, K ≤ vLim (θ,0) := by
  let w := fun θ : SpatialNeckSphere => vLim (θ, 0)
  have hw : Continuous w := hv.comp (continuous_id.prodMk continuous_const)
  obtain ⟨θ, _, hθ⟩ := isCompact_univ.exists_isMaxOn Set.univ_nonempty hw.continuousOn
  refine ⟨θ, ?_⟩
  by_contra! hlt
  let η := (K-w θ)/2
  have hη : 0 < η := by dsimp [η,w]; linarith
  have hopen := hv.upperSemicontinuous.isOpen_setOf_forall_lt (w θ+η)
  have hmem : (0:ℝ) ∈ {z : ℝ | ∀ y : SpatialNeckSphere, vLim (y,z) < w θ+η} := fun y =>
    (hθ (Set.mem_univ y)).trans_lt (lt_add_of_pos_right _ hη)
  obtain ⟨t, ht, hslab⟩ := Metric.mem_nhds_iff.mp (hopen.mem_nhds hmem)
  obtain ⟨n, ⟨x, hx, herr⟩, hu⟩ := ((hbad (min 1 t) (lt_min zero_lt_one ht)).and
    ((Metric.tendstoUniformlyOn_iff.mp hconv) η hη)).exists
  have hx1 := hx.trans_le (min_le_left _ _)
  have hxt := hx.trans_le (min_le_right _ _)
  have hlim := hslab (by simpa only [Metric.mem_ball, Real.dist_eq, sub_zero] using hxt) x.val.1
  have hd := hu x.val ⟨mem_univ _, abs_le.mp hx1.le⟩
  rw [Real.dist_eq] at hd
  change vLim x.val < w θ + η at hlim
  dsimp only [η] at hlim hd
  linarith [(abs_lt.mp hd).1]

end BryantVerification.Killing
