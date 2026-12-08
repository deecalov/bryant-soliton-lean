import BryantSymmetry.SphereTrialIdentity

/-! Gluing a weak identity on the sphere from identities for tests with small support.

The weak equations on the sphere are linear in the test object of the sphere and in the test
function of time. If they hold for tests supported near each point of `(a, b) × S²`, they
hold for all tests: a partition of unity on the sphere at a fixed time, then a partition of
unity in time.

The statement is abstract in the type `𝒯` of tests of the sphere: `P Z s` is the pairing of
the unknown with the test `Z` at time `s`, `L` the operator applied to the test, `cut ρ Z`
the test multiplied by a smooth function `ρ` of the sphere, and `vanish Z B` says that `Z`
vanishes off `B`. Only integrals over time appear here. -/
noncomputable section
set_option autoImplicit false
open Bundle Manifold Set Filter MeasureTheory
open scoped Manifold ContDiff Topology
namespace BryantVerification.CylinderVector
open DifferentialGeometry
open DifferentialGeometry.PDE.RicciFlow.Perelman.KappaSolutions

set_option maxHeartbeats 2000000
set_option backward.isDefEq.respectTransparency false
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace
private local instance : Fact (Module.finrank ℝ (EuclideanSpace ℝ (Fin 3)) = 2+1) := ⟨by simp⟩

/-- A positive lower bound of finitely many positive numbers. -/
theorem exists_pos_le_finset {ι : Type*} (t : Finset ι) (ε : ι → ℝ) (hε : ∀ i ∈ t, 0 < ε i) :
    ∃ ε₀ > 0, ∀ i ∈ t, ε₀ ≤ ε i := by
  classical
  induction t using Finset.induction_on with
  | empty => exact ⟨1, one_pos, by simp⟩
  | insert a t ha ih =>
    obtain ⟨ε₀, h0, h⟩ := ih (fun i hi => hε i (Finset.mem_insert_of_mem hi))
    refine ⟨min ε₀ (ε a), lt_min h0 (hε a (Finset.mem_insert_self a t)), fun i hi => ?_⟩
    rcases Finset.mem_insert.mp hi with rfl | hi
    · exact min_le_right _ _
    · exact (min_le_left _ _).trans (h i hi)

/-- A function continuous on an open set times a continuous function with compact support in
it is integrable. -/
theorem integrable_mul_cutoff {c κ : ℝ → ℝ} {U : Set ℝ} (hU : IsOpen U) (hc : ContinuousOn c U)
    (hκ : Continuous κ) (hκc : HasCompactSupport κ) (hκU : tsupport κ ⊆ U) :
    Integrable (fun s => c s * κ s) := by
  have hcont : Continuous (fun s => c s * κ s) := by
    rw [continuous_iff_continuousAt]
    intro s
    by_cases hs : s ∈ tsupport κ
    · exact (hc.continuousAt (hU.mem_nhds (hκU hs))).mul hκ.continuousAt
    · refine (continuousAt_const (y := (0:ℝ))).congr ?_
      filter_upwards [(isClosed_tsupport κ).isOpen_compl.mem_nhds hs] with r hr
      simp [image_eq_zero_of_notMem_tsupport hr]
  exact hcont.integrable_of_hasCompactSupport hκc.mul_left

theorem integral_mul_sum_split {ι : Type*} [Fintype ι] {a b : ℝ} {c : ℝ → ℝ} {ci : ι → ℝ → ℝ}
    {κ : ℝ → ℝ} (hci : ∀ i, ContinuousOn (ci i) (Ioo a b)) (hκ : Continuous κ)
    (hκc : HasCompactSupport κ) (hκs : tsupport κ ⊆ Ioo a b)
    (hc : ∀ s ∈ Ioo a b, c s = ∑ i, ci i s) :
    ∫ s, c s * κ s = ∑ i, ∫ s, ci i s * κ s := by
  rw [← integral_finsetSum _ (fun i _ => integrable_mul_cutoff isOpen_Ioo (hci i) hκ hκc hκs)]
  refine integral_congr_ae (Eventually.of_forall fun s => ?_)
  change c s * κ s = ∑ i, ci i s * κ s
  by_cases hs : s ∈ tsupport κ
  · rw [hc s (hκs hs), Finset.sum_mul]
  · simp [image_eq_zero_of_notMem_tsupport hs]

theorem integral_mul_sum_cutoffs {ι : Type*} [Fintype ι] {a b : ℝ} {c : ℝ → ℝ} {κ : ℝ → ℝ}
    {κi : ι → ℝ → ℝ} (hc : ContinuousOn c (Ioo a b)) (hκi : ∀ i, Continuous (κi i))
    (hκic : ∀ i, HasCompactSupport (κi i)) (hκis : ∀ i, tsupport (κi i) ⊆ Ioo a b)
    (hκ : ∀ s, κ s = ∑ i, κi i s) :
    ∫ s, c s * κ s = ∑ i, ∫ s, c s * κi i s := by
  rw [← integral_finsetSum _ (fun i _ =>
    integrable_mul_cutoff isOpen_Ioo hc (hκi i) (hκic i) (hκis i))]
  refine integral_congr_ae (Eventually.of_forall fun s => ?_)
  change c s * κ s = ∑ i, c s * κi i s
  rw [hκ s, Finset.mul_sum]

theorem tsupport_shrink_kernel_subset (χ : ℝ → ℝ) :
    tsupport (fun t => χ t/(2*(1-t))) ⊆ tsupport χ := by
  refine closure_mono (fun t ht => ?_)
  intro h
  exact ht (by simp [h])

/-- **Gluing.** A weak identity that holds for tests supported near each point of
`(a, b) × S²` holds for all tests. -/
theorem weak_identity_glue {𝒯 : Type*} (P : 𝒯 → ℝ → ℝ) (L : 𝒯 → 𝒯)
    (cut : C^∞⟮𝓡 2, SpatialNeckSphere; ℝ⟯ → 𝒯 → 𝒯) (vanish : 𝒯 → Set SpatialNeckSphere → Prop)
    {a b : ℝ} (hb : b ≤ 1) (hcont : ∀ Z, ContinuousOn (P Z) (Ioo a b))
    (hsplit : ∀ (ι : Type) [Fintype ι] (ρ : ι → C^∞⟮𝓡 2, SpatialNeckSphere; ℝ⟯),
      (∀ x, ∑ i, ρ i x = 1) → ∀ (Z : 𝒯), ∀ s ∈ Ioo a b,
        P Z s = ∑ i, P (cut (ρ i) Z) s ∧ P (L Z) s = ∑ i, P (L (cut (ρ i) Z)) s)
    (hvanish : ∀ (ρ : C^∞⟮𝓡 2, SpatialNeckSphere; ℝ⟯) (Z : 𝒯) (B : Set SpatialNeckSphere),
      (∀ x, x ∉ B → ρ x = 0) → vanish (cut ρ Z) B)
    (hloc : ∀ t₀ ∈ Ioo a b, ∀ θ₀ : SpatialNeckSphere, ∃ ε > 0, ∃ B : Set SpatialNeckSphere,
      B ∈ 𝓝 θ₀ ∧ ∀ Z, vanish Z B → ∀ χ : ℝ → ℝ, ContDiff ℝ ∞ χ → HasCompactSupport χ →
        tsupport χ ⊆ Ioo (t₀-ε) (t₀+ε) →
        (∫ s, P Z s * deriv χ s) + ∫ s, P (L Z) s * (χ s/(2*(1-s))) = 0)
    (Z : 𝒯) {χ : ℝ → ℝ} (hχ : ContDiff ℝ ∞ χ) (hχc : HasCompactSupport χ)
    (hχab : tsupport χ ⊆ Ioo a b) :
    (∫ s, P Z s * deriv χ s) + ∫ s, P (L Z) s * (χ s/(2*(1-s))) = 0 := by
  classical
  have hlt1 : Ioo a b ⊆ Iio (1:ℝ) := fun s hs => lt_of_lt_of_le hs.2 hb
  -- kernels of a test function of time supported in the window
  have hker : ∀ {ψ : ℝ → ℝ}, ContDiff ℝ ∞ ψ → HasCompactSupport ψ → tsupport ψ ⊆ Ioo a b →
      (Continuous (deriv ψ) ∧ HasCompactSupport (deriv ψ) ∧ tsupport (deriv ψ) ⊆ Ioo a b) ∧
      (Continuous (fun s => ψ s/(2*(1-s))) ∧ HasCompactSupport (fun s => ψ s/(2*(1-s))) ∧
        tsupport (fun s => ψ s/(2*(1-s))) ⊆ Ioo a b) := by
    intro ψ hψ hψc hψs
    exact ⟨⟨hψ.continuous_deriv (by simp), hψc.deriv, (tsupport_deriv_subset (𝕜 := ℝ)).trans hψs⟩,
      continuous_shrink_kernel hψ.continuous (hψs.trans hlt1), hasCompactSupport_shrink_kernel hψc,
      (tsupport_shrink_kernel_subset ψ).trans hψs⟩
  -- the identity for tests of time supported near a fixed time
  have hS : ∀ t₀ ∈ Ioo a b, ∃ ε > 0, ∀ (Z : 𝒯) (χ : ℝ → ℝ), ContDiff ℝ ∞ χ →
      HasCompactSupport χ → tsupport χ ⊆ Ioo (t₀-ε) (t₀+ε) →
      (∫ s, P Z s * deriv χ s) + ∫ s, P (L Z) s * (χ s/(2*(1-s))) = 0 := by
    intro t₀ ht₀
    choose ε hε B hB hlocB using hloc t₀ ht₀
    obtain ⟨t, -, ht⟩ := isCompact_univ.elim_nhds_subcover (fun θ => interior (B θ))
      (fun θ _ => interior_mem_nhds.mpr (hB θ))
    obtain ⟨ε₀, hε₀, hε₀le⟩ := exists_pos_le_finset t ε (fun i _ => hε i)
    have hpos : 0 < min ε₀ (min (t₀ - a) (b - t₀)) :=
      lt_min hε₀ (lt_min (by linarith [ht₀.1]) (by linarith [ht₀.2]))
    refine ⟨min ε₀ (min (t₀ - a) (b - t₀)), hpos, ?_⟩
    intro Z χ hχ hχc hχs
    have h1 : min ε₀ (min (t₀ - a) (b - t₀)) ≤ ε₀ := min_le_left _ _
    have h2 : min ε₀ (min (t₀ - a) (b - t₀)) ≤ t₀ - a :=
      (min_le_right _ _).trans (min_le_left _ _)
    have h3 : min ε₀ (min (t₀ - a) (b - t₀)) ≤ b - t₀ :=
      (min_le_right _ _).trans (min_le_right _ _)
    have hχab : tsupport χ ⊆ Ioo a b :=
      hχs.trans (Ioo_subset_Ioo (by linarith) (by linarith))
    obtain ⟨ρ, hρ⟩ := SmoothPartitionOfUnity.exists_isSubordinate (𝓡 2)
      (isClosed_univ : IsClosed (univ : Set SpatialNeckSphere))
      (fun i : {θ // θ ∈ t} => interior (B i)) (fun i => isOpen_interior) (by
        intro x hx
        obtain ⟨i, hi, hxi⟩ := mem_iUnion₂.mp (ht hx)
        exact mem_iUnion.mpr ⟨⟨i, hi⟩, hxi⟩)
    have hsum : ∀ x, ∑ i, ρ i x = 1 := fun x => by
      rw [← finsum_eq_sum_of_fintype]
      exact ρ.sum_eq_one (mem_univ x)
    have hsp := hsplit {θ // θ ∈ t} (fun i => ρ i) hsum Z
    obtain ⟨⟨k1, k1c, k1s⟩, k2, k2c, k2s⟩ := hker hχ hχc hχab
    have key1 : ∫ s, P Z s * deriv χ s =
        ∑ i : {θ // θ ∈ t}, ∫ s, P (cut (ρ i) Z) s * deriv χ s :=
      integral_mul_sum_split (fun i => hcont _) k1 k1c k1s (fun s hs => (hsp s hs).1)
    have key2 : ∫ s, P (L Z) s * (χ s/(2*(1-s))) =
        ∑ i : {θ // θ ∈ t}, ∫ s, P (L (cut (ρ i) Z)) s * (χ s/(2*(1-s))) :=
      integral_mul_sum_split (fun i => hcont _) k2 k2c k2s (fun s hs => (hsp s hs).2)
    rw [key1, key2, ← Finset.sum_add_distrib]
    refine Finset.sum_eq_zero fun i _ => ?_
    refine hlocB i (cut (ρ i) Z) (hvanish (ρ i) Z (B i) (fun x hx => ?_)) χ hχ hχc
      (hχs.trans (Ioo_subset_Ioo (by linarith [hε₀le i i.2]) (by linarith [hε₀le i i.2])))
    exact image_eq_zero_of_notMem_tsupport (fun h => hx (interior_subset (hρ i h)))
  -- partition of unity in time
  choose! ε hε hεloc using hS
  obtain ⟨T, hTK, hT⟩ := hχc.isCompact.elim_nhds_subcover (fun t => Ioo (t - ε t) (t + ε t))
    (fun t ht => Ioo_mem_nhds (by linarith [hε t (hχab ht)]) (by linarith [hε t (hχab ht)]))
  obtain ⟨η, hη⟩ := SmoothPartitionOfUnity.exists_isSubordinate 𝓘(ℝ) (isClosed_tsupport χ)
    (fun i : {t // t ∈ T} => Ioo ((i:ℝ) - ε i) (i + ε i)) (fun i => isOpen_Ioo) (by
      intro s hs
      obtain ⟨i, hi, hsi⟩ := mem_iUnion₂.mp (hT hs)
      exact mem_iUnion.mpr ⟨⟨i, hi⟩, hsi⟩)
  have hχi : ∀ i : {t // t ∈ T}, ContDiff ℝ ∞ (fun s => η i s * χ s) := fun i =>
    (η i).contMDiff.contDiff.mul hχ
  have hχic : ∀ i : {t // t ∈ T}, HasCompactSupport (fun s => η i s * χ s) := fun i =>
    hχc.mul_left
  have hχis : ∀ i : {t // t ∈ T}, tsupport (fun s => η i s * χ s) ⊆
      Ioo ((i:ℝ) - ε i) (i + ε i) := fun i =>
    (tsupport_mul_subset_left (f := fun s => η i s) (g := χ)).trans (hη i)
  have hχiab : ∀ i : {t // t ∈ T}, tsupport (fun s => η i s * χ s) ⊆ Ioo a b := fun i =>
    (tsupport_mul_subset_right (f := fun s => η i s) (g := χ)).trans hχab
  have hsumχ : ∀ s, χ s = ∑ i : {t // t ∈ T}, η i s * χ s := by
    intro s
    by_cases hs : s ∈ tsupport χ
    · rw [← Finset.sum_mul, ← finsum_eq_sum_of_fintype, η.sum_eq_one hs, one_mul]
    · simp [image_eq_zero_of_notMem_tsupport hs]
  have hderiv : ∀ s, deriv χ s = ∑ i : {t // t ∈ T}, deriv (fun r => η i r * χ r) s := by
    intro s
    have hfun : χ = fun r => ∑ i : {t // t ∈ T}, η i r * χ r := funext hsumχ
    have h1 : deriv χ s = deriv (fun r => ∑ i : {t // t ∈ T}, η i r * χ r) s :=
      congrArg (fun f => deriv f s) hfun
    rw [h1]
    exact deriv_fun_sum (fun i _ => (hχi i).differentiable (by simp) s)
  have hkern : ∀ s, χ s/(2*(1-s)) = ∑ i : {t // t ∈ T}, (η i s * χ s)/(2*(1-s)) := by
    intro s
    rw [← Finset.sum_div, ← hsumχ s]
  have key1 : ∫ s, P Z s * deriv χ s =
      ∑ i : {t // t ∈ T}, ∫ s, P Z s * deriv (fun r => η i r * χ r) s :=
    integral_mul_sum_cutoffs (hcont Z) (fun i => (hker (hχi i) (hχic i) (hχiab i)).1.1)
      (fun i => (hker (hχi i) (hχic i) (hχiab i)).1.2.1)
      (fun i => (hker (hχi i) (hχic i) (hχiab i)).1.2.2) hderiv
  have key2 : ∫ s, P (L Z) s * (χ s/(2*(1-s))) =
      ∑ i : {t // t ∈ T}, ∫ s, P (L Z) s * ((η i s * χ s)/(2*(1-s))) :=
    integral_mul_sum_cutoffs (hcont (L Z)) (fun i => (hker (hχi i) (hχic i) (hχiab i)).2.1)
      (fun i => (hker (hχi i) (hχic i) (hχiab i)).2.2.1)
      (fun i => (hker (hχi i) (hχic i) (hχiab i)).2.2.2) hkern
  rw [key1, key2, ← Finset.sum_add_distrib]
  exact Finset.sum_eq_zero fun i _ =>
    hεloc i (hχab (hTK i i.2)) Z (fun s => η i s * χ s) (hχi i) (hχic i) (hχis i)

end BryantVerification.CylinderVector
