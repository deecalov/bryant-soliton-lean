import BryantSymmetry.KillingNormalLinearization
import BryantSymmetry.KillingFrameFromApproximate
import BryantSymmetry.GradientAsymptotics
import BryantSymmetry.ProperPotential
import BryantSymmetry.Noncompact
import BryantVerification.RadialManifoldInverse

/-!
# Rigidity of isometries and the rotational invariance of the normal coordinates

* `exists_local_inverse_at`: a smooth map from `ℝ³` with bijective differential at a point is a
  local homeomorphism there (inverse function theorem in a chart, as in the accepted
  `localHomeomorph_of_smooth_bijective_differential`).
* `isometry_eq_id_of_fixed`: an isometry of the connected manifold that fixes a point with
  identity differential is the identity.  The set where it is locally the identity is open; it
  is closed because at a limit point `q` the isometry fixes `q`, commutes with the normal map
  at `q` through its differential `L`, and `L` is orthogonal and equal to the identity on an
  open set of a small ball where the normal map is injective; it contains the given point.
* `killing_eq_zero_of_normalGenerator`: a Killing field preserving the potential whose
  generator at the critical point vanishes is zero (its flow has identity differential at the
  critical point).
* `normal_invariance_of_killing_triple`: three Killing fields preserving the potential whose
  values span a plane at some point.  By linearity and the previous item, the map from
  coefficients to axes of generators has kernel of dimension at most one, so its image
  contains two linearly independent infinitesimal symmetries of the metric and the potential
  in normal coordinates; by Parts 58-59 these are invariant under the orthogonal group.
* 
ormal_invariance_of_approximate: under the hypothesis ApproximateRotations (Part 56) the
  three Killing fields of Part 56 span the tangent planes of the high levels (a high level is
  reached since the potential is proper on the noncompact soliton), so the metric and the
  potential in normal coordinates at the critical point are invariant under the orthogonal group.
-/

noncomputable section
open Bundle Manifold Set Filter Matrix
open scoped Manifold Topology ContDiff
set_option backward.isDefEq.respectTransparency false
namespace BryantVerification.Killing
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Operator
open DifferentialGeometry.Analysis.ODE
open BryantVerification.UpstreamAdapter BryantVerification.Symmetry
open BryantVerification.GlobalRadialChart BryantVerification.Rotations
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace

variable {M : Type*} [MetricSpace M] [CompleteSpace M]
  [ChartedSpace (Model 3) M] [IsManifold (model 3) ∞ M]
  [RiemannianBundle (fun p : M => TangentSpace (model 3) p)]
  [IsContMDiffRiemannianBundle (model 3) ∞ (Model 3) (fun p : M => TangentSpace (model 3) p)]
  [IsRiemannianManifold (model 3) M]

omit [CompleteSpace M] [RiemannianBundle (fun p : M => TangentSpace (model 3) p)]
  [IsContMDiffRiemannianBundle (model 3) ∞ (Model 3) (fun p : M => TangentSpace (model 3) p)]
  [IsRiemannianManifold (model 3) M] in
/-- The inverse function theorem at one point. -/
theorem exists_local_inverse_at {F : (Fin 3 → ℝ) → M}
    (hF : ContMDiff 𝓘(ℝ, Fin 3 → ℝ) 𝓘(ℝ, Fin 3 → ℝ) ∞ F) {a : Fin 3 → ℝ}
    (hda : Function.Bijective (normalDifferential F a)) :
    ∃ e : OpenPartialHomeomorph (Fin 3 → ℝ) M, a ∈ e.source ∧ ∀ x ∈ e.source, e x = F x := by
  let D : (Fin 3 → ℝ) ≃L[ℝ] (Fin 3 → ℝ) :=
    (LinearEquiv.ofBijective (normalDifferential F a).toLinearMap hda).toContinuousLinearEquiv
  let G := fun x => extChartAt 𝓘(ℝ, Fin 3 → ℝ) (F a) (F x)
  have hGD : HasFDerivAt G (D : (Fin 3 → ℝ) →L[ℝ] (Fin 3 → ℝ)) a := coordinate_hasFDerivAt hF a
  let eG := (coordinate_contDiffAt hF a).toOpenPartialHomeomorph G hGD (by simp)
  let ch := chartAt (Fin 3 → ℝ) (F a)
  let e := (eG.restr (F ⁻¹' ch.source)).trans ch.symm
  have ha : a ∈ eG.source :=
    (coordinate_contDiffAt hF a).mem_toOpenPartialHomeomorph_source hGD (by simp)
  have hac : F a ∈ ch.source := mem_chart_source (Fin 3 → ℝ) (F a)
  refine ⟨e, ?_, ?_⟩
  · refine ⟨⟨ha, ?_⟩, ?_⟩
    · exact mem_interior_iff_mem_nhds.mpr
        (hF.continuous.continuousAt.preimage_mem_nhds (ch.open_source.mem_nhds hac))
    · exact ch.map_source hac
  · intro x hx
    have hxc : F x ∈ ch.source :=
      (show x ∈ F ⁻¹' ch.source from interior_subset hx.1.2)
    exact ch.left_inv hxc

/-- The normal map at any point is a local homeomorphism at the origin. -/
theorem framedNormalMap_local_inverse (q : M) :
    ∃ e : OpenPartialHomeomorph (Fin 3 → ℝ) M, (0 : Fin 3 → ℝ) ∈ e.source ∧
      ∀ x ∈ e.source, e x = framedNormalMap (N := 3) q x := by
  apply exists_local_inverse_at (framedNormalMap_contMDiff q)
  have h : ⇑(normalDifferential (framedNormalMap (N := 3) q) 0) = ⇑(normalFrameEquiv (N := 3) q) :=
    funext fun v => framedNormalMap_differential_zero q v
  rw [h]
  exact (normalFrameEquiv (N := 3) q).bijective

omit [CompleteSpace M] [IsManifold (model 3) ∞ M]
  [IsContMDiffRiemannianBundle (model 3) ∞ (Model 3) (fun p : M => TangentSpace (model 3) p)]
  [IsRiemannianManifold (model 3) M] in
theorem bundle_inner_point_congr {x y : M} (hxy : x = y) (a b : Model 3) :
    (RiemannianBundle.g (E := fun q : M => TangentSpace (model 3) q)).inner x a b =
      (RiemannianBundle.g (E := fun q : M => TangentSpace (model 3) q)).inner y a b := by
  subst hxy
  rfl

/-- An isometry fixing a point with identity differential is the identity near that point. -/
theorem isometry_locally_id {ρ : M → M} (hρ : ContMDiff (model 3) (model 3) ∞ ρ)
    (hmetric : IsRiemannianMetricIsometry (N := 3) ρ) {q : M} (hq : ρ q = q)
    (hid : ∀ v, mfderiv (model 3) (model 3) ρ q v = v) : ∀ᶠ z in 𝓝 q, ρ z = z := by
  obtain ⟨e, h0, he⟩ := framedNormalMap_local_inverse q
  have hq0 : e 0 = q := by rw [he 0 h0, framedNormalMap_zero]
  have htarget : e.target ∈ 𝓝 q := by
    rw [← hq0]
    exact e.open_target.mem_nhds (e.map_source h0)
  filter_upwards [htarget] with z hz
  have hs := e.map_target hz
  have hz' : e (e.symm z) = z := e.right_inv hz
  rw [he _ hs] at hz'
  rw [← hz']
  exact framedNormalMap_equivariant hρ hmetric q hq (ContinuousLinearMap.id ℝ _)
    (fun x => hid _) _

/-- An isometry of a connected manifold fixing a point with identity differential is the
identity. -/
theorem isometry_eq_id_of_fixed [ConnectedSpace M] {ρ : M → M}
    (hρ : ContMDiff (model 3) (model 3) ∞ ρ) (hmetric : IsRiemannianMetricIsometry (N := 3) ρ)
    {q₀ : M} (hq₀ : ρ q₀ = q₀) (hid : ∀ v, mfderiv (model 3) (model 3) ρ q₀ v = v) :
    ∀ q, ρ q = q := by
  set S := {q : M | ∀ᶠ z in 𝓝 q, ρ z = z} with hS
  have hopen : IsOpen S := isOpen_setOfPred_eventually_nhds
  have hfixc : IsClosed {z : M | ρ z = z} := isClosed_eq hρ.continuous continuous_id
  have hclosed : IsClosed S := by
    refine closure_subset_iff_isClosed.mp fun q hq => ?_
    have hfq : ρ q = q := (closure_minimal (fun z hz => Filter.Eventually.self_of_nhds hz)
      hfixc) hq
    -- the differential at `q` in the normal frame
    let L : (Fin 3 → ℝ) →L[ℝ] (Fin 3 → ℝ) :=
      ((normalFrameEquiv (N := 3) q).symm : TangentSpace (model 3) q →L[ℝ] (Fin 3 → ℝ)).comp
        ((mfderiv (model 3) (model 3) ρ q : TangentSpace (model 3) q →L[ℝ] TangentSpace (model 3) q).comp
          (normalFrameEquiv (N := 3) q : (Fin 3 → ℝ) →L[ℝ] TangentSpace (model 3) q))
    have haction : ∀ x, mfderiv (model 3) (model 3) ρ q (normalFrameEquiv (N := 3) q x) =
        normalFrameEquiv (N := 3) q (L x) := fun x => by
      simp only [L, ContinuousLinearMap.comp_apply, ContinuousLinearEquiv.coe_coe,
        ContinuousLinearEquiv.apply_symm_apply]
      rfl
    have hequiv := framedNormalMap_equivariant hρ hmetric q hfq L haction
    have hdot : ∀ x, L x ⬝ᵥ L x = x ⬝ᵥ x := fun x => by
      have hm := hmetric q (normalFrameEquiv (N := 3) q x) (normalFrameEquiv (N := 3) q x)
      rw [haction] at hm
      have e1 := normalFrameEquiv_inner (N := 3) q (L x) (L x)
      have e2 := normalFrameEquiv_inner (N := 3) q x x
      have hpt := bundle_inner_point_congr (M := M) hfq (normalFrameEquiv (N := 3) q (L x))
        (normalFrameEquiv (N := 3) q (L x))
      simp only [dotProduct]
      rw [← e1, ← e2]
      exact hpt.symm.trans hm
    -- a small Euclidean ball on which the normal map is injective
    obtain ⟨e, h0, he⟩ := framedNormalMap_local_inverse q
    obtain ⟨r, hr, hball⟩ := Metric.isOpen_iff.mp e.open_source 0 h0
    set B := {x : Fin 3 → ℝ | x ⬝ᵥ x < r ^ 2} with hB
    have hBopen : IsOpen B := isOpen_lt (by fun_prop) continuous_const
    have hBsub : B ⊆ e.source := fun x hx => by
      apply hball
      rw [Metric.mem_ball, dist_zero_right]
      refine (pi_norm_lt_iff hr).mpr fun i => ?_
      have hi : x i ^ 2 ≤ x ⬝ᵥ x := by
        simp only [dotProduct, Fin.sum_univ_three]
        fin_cases i <;> simp <;> nlinarith [mul_self_nonneg (x 0), mul_self_nonneg (x 1),
          mul_self_nonneg (x 2)]
      rw [Real.norm_eq_abs]
      exact abs_lt_of_sq_lt_sq (lt_of_le_of_lt hi hx) hr.le
    have h0B : (0 : Fin 3 → ℝ) ∈ B := by simp [hB, hr]
    have hTopen : IsOpen (e '' B) := e.isOpen_image_of_subset_source hBopen hBsub
    have hqT : q ∈ e '' B := ⟨0, h0B, by rw [he 0 h0, framedNormalMap_zero]⟩
    obtain ⟨z, ⟨x₀, hx₀B, rfl⟩, hzS⟩ := mem_closure_iff.mp hq _ hTopen hqT
    obtain ⟨U, hUsub, hUopen, hzU⟩ := eventually_nhds_iff.mp hzS
    set V := B ∩ (e.source ∩ e ⁻¹' U) with hV
    have hVopen : IsOpen V :=
      hBopen.inter (e.continuousOn.isOpen_inter_preimage e.open_source hUopen)
    have hx₀V : x₀ ∈ V := ⟨hx₀B, hBsub hx₀B, hzU⟩
    have hLV : ∀ x ∈ V, L x = x := by
      intro x hx
      have hLxB : L x ∈ B := by
        show L x ⬝ᵥ L x < r ^ 2
        rw [hdot]
        exact hx.1
      apply e.injOn (hBsub hLxB) hx.2.1
      rw [he _ (hBsub hLxB), he _ hx.2.1, ← hequiv x, ← he _ hx.2.1]
      exact hUsub _ hx.2.2
    -- a linear map equal to the identity on an open set is the identity
    have hLid : ∀ y, L y = y := by
      intro y
      obtain ⟨δ, hδ, hδV⟩ := Metric.isOpen_iff.mp hVopen x₀ hx₀V
      set t := δ / (2 * (‖y‖ + 1)) with ht
      have ht0 : 0 < t := by positivity
      have hmem : x₀ + t • y ∈ V := by
        apply hδV
        rw [Metric.mem_ball, dist_eq_norm, add_sub_cancel_left, norm_smul,
          Real.norm_of_nonneg ht0.le, ht]
        have h1 : 0 ≤ ‖y‖ := norm_nonneg y
        rw [div_mul_eq_mul_div, div_lt_iff₀ (by positivity)]
        nlinarith
      have h1 := hLV _ hmem
      rw [map_add, map_smul, hLV x₀ hx₀V] at h1
      exact smul_right_injective _ ht0.ne' (add_left_cancel h1)
    have hidq : ∀ v, mfderiv (model 3) (model 3) ρ q v = v := by
      intro v
      have hv := haction ((normalFrameEquiv (N := 3) q).symm v)
      rw [hLid, ContinuousLinearEquiv.apply_symm_apply] at hv
      exact hv
    exact isometry_locally_id hρ hmetric hfq hidq
  have hne : S.Nonempty := ⟨q₀, isometry_locally_id hρ hmetric hq₀ hid⟩
  have huniv := (IsClopen.eq_univ ⟨hclosed, hopen⟩ hne)
  intro q
  have hq : q ∈ S := huniv ▸ mem_univ q
  exact (hq : ∀ᶠ z in 𝓝 q, ρ z = z).self_of_nhds

variable [SigmaCompactSpace M] {f : C^∞⟮model 3, M; ℝ⟯} {kappa : ℝ}
  (h : SteadyNoncollapsed3 (smoothMetric (N := 3) (M := M)) f kappa)

/-- A Killing field preserving the potential whose generator at the critical point vanishes is
zero. -/
theorem killing_eq_zero_of_normalGenerator {W : SmoothVectorField M}
    (hF : potentialAction f W = 0) (hW : W ∈ killingFields (smoothMetric (N := 3) (M := M)))
    {p : M} (hp : mfderiv (model 3) 𝓘(ℝ, ℝ) (paperPotential f : M → ℝ) p = 0)
    (hB : normalGenerator h W hF p = 0) (q : M) : (W q : Model 3) = 0 := by
  let _ : ConnectedSpace M := h.connected
  have hfix := killingFlow_fixes_critical h W hF hp
  have hA : killingGenerator h W hF p = 0 := by
    ext v : 1
    have hg := generator_action h hF p ((normalFrameEquiv (N := 3) p).symm v)
    rw [ContinuousLinearEquiv.apply_symm_apply, hB] at hg
    simpa using hg
  have hid : ∀ t (z : M), killingFlow h W hF t z = z := by
    intro t
    apply isometry_eq_id_of_fixed (killingFlow h W hF t).contMDiff
      (killingFlow_metricIsometry h hF hW t) (hfix t)
    intro v
    have hD := killingFlowDiff_eq_id_of_generator hfix hA t
    exact congrArg (fun L : Model 3 →L[ℝ] Model 3 => L v) hD
  have h1 := (killingFlow_integralCurve h W hF q) 0
  have hc : (fun t => killingFlow h W hF t q) = fun _ => q := funext fun t => hid t q
  rw [hc] at h1
  have e := (HasMFDerivAt.mfderiv h1).symm.trans
    (HasMFDerivAt.mfderiv (hasMFDerivAt_const (I := 𝓘(ℝ, ℝ)) (I' := model 3) q (0 : ℝ)))
  have e1 : (1 : ℝ) • (W ((fun _ : ℝ => q) 0) : Model 3) = 0 :=
    congrArg (fun L : ℝ →L[ℝ] Model 3 => L 1) e
  rw [one_smul] at e1
  exact e1

omit [CompleteSpace M] [IsManifold (model 3) ∞ M]
  [RiemannianBundle (fun p : M => TangentSpace (model 3) p)]
  [IsContMDiffRiemannianBundle (model 3) ∞ (Model 3) (fun p : M => TangentSpace (model 3) p)]
  [IsRiemannianManifold (model 3) M] [SigmaCompactSpace M] in
theorem vee_sum {ι : Type*} [Fintype ι] (B : ι → (Fin 3 → ℝ) →L[ℝ] (Fin 3 → ℝ)) (c : ι → ℝ) :
    vee (∑ i, c i • B i) = ∑ i, c i • vee (B i) := by
  ext k
  fin_cases k <;> simp [vee, Finset.sum_apply]

include h in
/-- Three Killing fields preserving the potential, spanning a plane at some point, make the
metric and the potential in normal coordinates at the critical point invariant under the
orthogonal group. -/
theorem normal_invariance_of_killing_triple (U : Fin 3 → SmoothVectorField M)
    (hU : ∀ i, U i ∈ killingFields (smoothMetric (N := 3) (M := M)))
    (hUF : ∀ i, potentialAction f (U i) = 0) {p : M}
    (hp : mfderiv (model 3) 𝓘(ℝ, ℝ) (paperPotential f : M → ℝ) p = 0) {x₀ : M}
    (hrank : Module.finrank ℝ (Submodule.span ℝ (Set.range fun i => (U i x₀ : Model 3))) = 2) :
    IsOrthogonallyInvariantTensor (normalPullbackMetric (framedNormalMap (N := 3) p)) ∧
      IsOrthogonallyInvariantScalar (fun x => paperPotential f (framedNormalMap (N := 3) p x)) := by
  set G := normalPullbackMetric (framedNormalMap (N := 3) p) with hGdef
  set V := fun x => paperPotential f (framedNormalMap (N := 3) p x) with hVdef
  -- linear combinations of the three fields
  set K : (Fin 3 → ℝ) → SmoothVectorField M := fun c => ∑ i, c i • U i with hKdef
  have hKk : ∀ c, K c ∈ killingFields (smoothMetric (N := 3) (M := M)) := fun c =>
    Submodule.sum_mem _ fun i _ => Submodule.smul_mem _ _ (hU i)
  have hKval : ∀ c q, (K c q : Model 3) = ∑ i, c i • (U i q : Model 3) := fun c q => by
    simp [hKdef, ContMDiffSection.finset_sum_apply, ContMDiffSection.coe_smul]
  have hKF : ∀ c, potentialAction f (K c) = 0 := fun c => by
    apply DFunLike.ext
    intro x
    change potentialAction f (K c) x = 0
    rw [potentialAction_eq_inner (smoothMetric (N := 3) (M := M))]
    have hz (i : Fin 3) : (smoothMetric (N := 3) (M := M)).inner x (U i x)
        (potentialGradientSection (smoothMetric (N := 3) (M := M)) f x) = 0 := by
      rw [← potentialAction_eq_inner (smoothMetric (N := 3) (M := M))]
      exact DFunLike.congr_fun (hUF i) x
    simp [hKdef, ContMDiffSection.finset_sum_apply, ContMDiffSection.coe_smul, hz]
  set Bv : Fin 3 → Fin 3 → ℝ := fun i => vee (normalGenerator h (U i) (hUF i) p) with hBv
  have hKgen : ∀ c, vee (normalGenerator h (K c) (hKF c) p) = ∑ i, c i • Bv i := fun c => by
    rw [normalGenerator_sum (hKF c) hp U hUF hU c (hKk c) (hKval c), vee_sum]
  -- the two linear maps
  set Ψ := Fintype.linearCombination ℝ Bv with hΨ
  set Φ := Fintype.linearCombination ℝ (fun i => (U i x₀ : Model 3)) with hΦ
  have hker : LinearMap.ker Ψ ≤ LinearMap.ker Φ := by
    intro c hc
    rw [LinearMap.mem_ker, hΨ, Fintype.linearCombination_apply] at hc
    rw [LinearMap.mem_ker, hΦ, Fintype.linearCombination_apply, ← hKval]
    apply killing_eq_zero_of_normalGenerator h (hKF c) (hKk c) hp
    ext u
    rw [skew_eq_cross _ (normalGenerator_skew (hKF c) (hKk c) hp) u, hKgen, hc]
    simp
  have hrangeΦ : Module.finrank ℝ (LinearMap.range Φ) = 2 := by
    rw [hΦ, Fintype.range_linearCombination]
    exact hrank
  have hΦrn := LinearMap.finrank_range_add_finrank_ker Φ
  have hΨrn := LinearMap.finrank_range_add_finrank_ker Ψ
  rw [Module.finrank_fin_fun] at hΦrn hΨrn
  have hkerle := Submodule.finrank_mono hker
  have hrangeΨ : 1 < Module.finrank ℝ (LinearMap.range Ψ) := by omega
  -- two linearly independent axes of generators
  obtain ⟨b₀, hb₀⟩ : ∃ b : LinearMap.range Ψ, b ≠ 0 :=
    Module.finrank_pos_iff_exists_ne_zero.mp (Nat.zero_lt_of_lt hrangeΨ)
  obtain ⟨c₀, hli⟩ := exists_linearIndependent_pair_of_one_lt_finrank hrangeΨ hb₀
  have hsymm_of_range : ∀ b ∈ LinearMap.range Ψ, IsInfinitesimalSymmetry G V b := by
    rintro b ⟨c, rfl⟩
    rw [hΨ, Fintype.linearCombination_apply, ← hKgen]
    exact normal_infinitesimal_symmetry (hKF c) (hKk c) hp
  have hli' : LinearIndependent ℝ ![(b₀ : Fin 3 → ℝ), (c₀ : Fin 3 → ℝ)] := by
    rw [LinearIndependent.pair_iff] at hli ⊢
    intro s t hst
    apply hli s t
    ext1
    simpa using hst
  have hG2 : ∀ i j, ContDiff ℝ 2 (fun y => G y i j) := fun i j =>
    (normalPullbackMetric_contDiff (framedNormalMap_contMDiff p) i j).of_le (by decide)
  have hV2 : ContDiff ℝ 2 V :=
    (contMDiff_iff_contDiff.mp ((paperPotential f).contMDiff.comp
      (framedNormalMap_contMDiff p))).of_le (by decide)
  have hall := isInfinitesimalSymmetry_of_two hG2 hV2 hli' (hsymm_of_range _ b₀.2)
    (hsymm_of_range _ c₀.2)
  have hsym : ∀ y i j, G y i j = G y j i := fun y i j => by
    simp only [hGdef, normalPullbackMetric]
    exact (RiemannianBundle.g (E := fun q : M => TangentSpace (model 3) q)).symm _ _ _
  exact orthogonallyInvariant_of_infinitesimal hall (fun i j => (hG2 i j).of_le (by simp))
    (hV2.of_le (by simp)) hsym

include h in
/-- Under the approximate rotations of Section 3 (Part 56), the metric and the potential in
normal coordinates at the critical point are invariant under the orthogonal group. -/
theorem normal_invariance_of_approximate {p : M}
    (hp : mfderiv (model 3) 𝓘(ℝ, ℝ) (paperPotential f : M → ℝ) p = 0)
    (happ : ApproximateRotations (smoothMetric (N := 3) (M := M)) f p) :
    IsOrthogonallyInvariantTensor (normalPullbackMetric (framedNormalMap (N := 3) p)) ∧
      IsOrthogonallyInvariantScalar (fun x => paperPotential f (framedNormalMap (N := 3) p x)) := by
  obtain ⟨C, -, hC, -⟩ := steady_potential_gradient_energy h
  obtain ⟨p₀, -, -, huniq⟩ := steady_unique_potential_minimum h
  have hpp : p = p₀ := huniq p hp
  have hcrit : ∀ q : M, mfderiv (model 3) 𝓘(ℝ, ℝ) (paperPotential f : M → ℝ) q = 0 → q = p :=
    fun q hq => (huniq q hq).trans hpp.symm
  obtain ⟨W, hK, hF, -, -, r, hspan⟩ := steady_killing_frame_of_approximate h hC hcrit happ
  have _ : NoncompactSpace M := steady_noncompact h
  obtain ⟨x₀, hx₀⟩ :=
    ((steady_potential_tendsto_cocompact_atTop h).eventually (eventually_ge_atTop r)).exists
  exact normal_invariance_of_killing_triple h W hK hF hp (hspan x₀ hx₀).2

end BryantVerification.Killing