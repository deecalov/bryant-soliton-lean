import BryantSymmetry.KatoTestField

/-! The integrated Kato test for one compactly supported smooth field.

Let `u` be a smooth function with `L u = C > 0` for the weighted Laplacian, let `V` satisfy the
variational identity with source `U` on `{u < T}`, `|P U| ≤ B` there, and let `W` be a smooth
field with compact support in `{u < T}`. With the barrier `b = (B/C)(T - u) + δ + ε`, the
regularized norm `s = √(|W|² + ε²)`, a cutoff `ζ` and the smooth positive part `Θ`, put
`ψ = Θ(s - b) ζ` and `Φ = (ψ / s) W`. Then `ψ ≥ 0` has compact support, `ψ = Θ(s - b)` on
`{u < T}`, and (`exists_kato_test`)

    ∫ |∇ψ|² exp(-f) ≤ ⟨W, Φ⟩ - ⟨V, Φ⟩,      ‖Φ‖² ≤ ‖W‖² + ∫ |∇ψ|² exp(-f)

in the energy space. The first inequality combines Kato's inequality in energy form, the
weighted Green identities for the vector drift operator and for the barrier, and the bound of
the source. No property of `W` other than its support is used. -/
noncomputable section
set_option autoImplicit false
set_option backward.isDefEq.respectTransparency false
open Bundle Manifold Set Filter MeasureTheory
open scoped Manifold ContDiff Topology BigOperators RealInnerProductSpace InnerProductSpace

namespace BryantVerification.VectorTransport
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Connection
open DifferentialGeometry.Geometry.Curvature DifferentialGeometry.Geometry.Operator
open DifferentialGeometry.Integral.Measure DifferentialGeometry.Integral.DivergenceTheorem
open BryantVerification.UpstreamAdapter BryantVerification.Symmetry BryantVerification.Killing
open BryantVerification.SmoothTruncation
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace
set_option maxHeartbeats 1600000

variable {M : Type*} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M] [SigmaCompactSpace M]
local notation "dvol" g => riemannianVolumeMeasure (I := model 3) (M := M) g
private local instance : NeZero (Module.finrank ℝ (Model 3)) := ⟨by simp [Model]⟩

omit [SigmaCompactSpace M] in
/-- The inner product of two gradients has compact support if the first function has. -/
theorem hasCompactSupport_grad_inner (g : SmoothRiemannianMetric (model 3) M)
    (a b : C^∞⟮model 3, M; ℝ⟯) (ha : HasCompactSupport (a : M → ℝ)) :
    HasCompactSupport (fun x => g.inner x (gradFun g a x) (gradFun g b x)) := by
  have hg := hasCompactSupport_grad_g g a ha
  apply hg.mono'
  intro x hx
  by_contra hnot
  have hz : gradG g a x = 0 := image_eq_zero_of_notMem_tsupport hnot
  apply hx
  change g.inner x (gradG g a x) (gradG g b x) = 0
  rw [hz, map_zero, zero_apply]

omit [T2Space M] [SigmaCompactSpace M] in
theorem continuous_grad_inner (g : SmoothRiemannianMetric (model 3) M)
    (a b : C^∞⟮model 3, M; ℝ⟯) :
    Continuous (fun x => g.inner x (gradFun g a x) (gradFun g b x)) :=
  (Metric.contMDiff_metric_inner g (gradG g a) (gradG g b)).continuous

theorem integrable_grad_inner (g : SmoothRiemannianMetric (model 3) M)
    (f a b : C^∞⟮model 3, M; ℝ⟯) (ha : HasCompactSupport (a : M → ℝ)) :
    Integrable (fun x => g.inner x (gradFun g a x) (gradFun g b x) * Real.exp (-f x)) (dvol g) :=
  Continuous.integrable_of_hasCompactSupport_riemannianVolumeMeasure g
    ((continuous_grad_inner g a b).mul (Real.continuous_exp.comp f.contMDiff.continuous.neg))
    (hasCompactSupport_grad_inner g a b ha).mul_right

/-- **A weighted Poincaré inequality** for compactly supported smooth functions, from a
function with constant positive weighted Laplacian and bounded gradient. -/
theorem scalar_poincare_of_potential (g : SmoothRiemannianMetric (model 3) M)
    (f u : C^∞⟮model 3, M; ℝ⟯) {C : ℝ} (hC : 0 ≤ C)
    (hLu : ∀ x, weightedLaplacian g f u x = C)
    (hu : ∀ x, g.inner x (gradFun g u x) (gradFun g u x) ≤ C)
    (ψ : C^∞⟮model 3, M; ℝ⟯) (hψ : HasCompactSupport (ψ : M → ℝ)) :
    C * (∫ x, ψ x ^ 2 * Real.exp (-f x) ∂(dvol g)) ≤
      4 * ∫ x, g.inner x (gradFun g ψ x) (gradFun g ψ x) * Real.exp (-f x) ∂(dvol g) := by
  have hgrad : ∀ x, gradFun g (ψ * ψ : C^∞⟮model 3, M; ℝ⟯) x = (2 * ψ x) • gradFun g ψ x := by
    intro x
    apply gradFun_smul_of_mvfderiv
    intro v
    have h := mvfderiv_mul_apply ψ ψ x v
    show mvfderiv (I := model 3) (fun y => ψ y * ψ y) x v = _
    rw [h]
    ring
  have h := weighted_test_coercivity g f u (ψ * ψ)
    (fun x => g.inner x (gradFun g ψ x) (gradFun g ψ x)) hC hψ.mul_left
    (fun x => mul_self_nonneg (ψ x)) (continuous_grad_inner g ψ ψ)
    (hasCompactSupport_grad_inner g ψ ψ hψ) (fun x => metric_inner_self_nonneg g x _) hLu hu
    (fun x => by
      rw [hgrad x]
      simp only [map_smul, smul_apply, smul_eq_mul]
      show _ ≤ 4 * (ψ x * ψ x) * _
      exact le_of_eq (by ring))
  have he : (fun x => (ψ * ψ : C^∞⟮model 3, M; ℝ⟯) x * Real.exp (-f x)) =
      fun x => ψ x ^ 2 * Real.exp (-f x) := funext fun x => by
    show ψ x * ψ x * Real.exp (-f x) = _
    ring
  rw [he] at h
  exact h

/-- The barrier `A (T - u) + c`. -/
def katoBarrier (u : C^∞⟮model 3, M; ℝ⟯) (A T c : ℝ) : C^∞⟮model 3, M; ℝ⟯ :=
  ⟨fun x => A * (T - u x) + c,
    (contMDiff_const.mul (contMDiff_const.sub u.contMDiff)).add contMDiff_const⟩

omit [T2Space M] [SigmaCompactSpace M] in
theorem katoBarrier_grad (g : SmoothRiemannianMetric (model 3) M) (u : C^∞⟮model 3, M; ℝ⟯)
    (A T c : ℝ) (x : M) :
    gradFun g (katoBarrier u A T c) x = (-A) • gradFun g u x := by
  apply gradFun_smul_of_mvfderiv
  intro v
  have hΛ : HasDerivAt (fun t : ℝ => A * (T - t) + c) (A * (0 - 1)) (u x) :=
    (((hasDerivAt_const (u x) T).sub (hasDerivAt_id (u x))).const_mul A).add_const c
  have h := mvfderiv_comp_real (φ := u) (x := x) hΛ (u.contMDiff.mdifferentiableAt (by simp)) v
  show mvfderiv (I := model 3) (fun y => A * (T - u y) + c) x v = _
  rw [h]
  ring

/-- The test function `Θ(s - b) ζ`. -/
def katoTestFunction (s b ζ : C^∞⟮model 3, M; ℝ⟯) : C^∞⟮model 3, M; ℝ⟯ :=
  ⟨fun x => smoothPos (s x - b x) * ζ x,
    (smoothPos_contDiff.comp_contMDiff (s.contMDiff.sub b.contMDiff)).mul ζ.contMDiff⟩

/-- **The integrated Kato test for one field.** -/
theorem exists_kato_test (g : SmoothRiemannianMetric (model 3) M)
    (f u : C^∞⟮model 3, M; ℝ⟯) {C B T ε δ : ℝ} (hC : 0 < C) (hB : 0 ≤ B) (hε : 0 < ε)
    (hδ : 0 < δ) (hLu : ∀ x, weightedLaplacian g f u x = C)
    (U : SmoothVectorField M)
    (hU : ∀ x, u x < T → g.inner x (vectorDrift g f U x) (vectorDrift g f U x) ≤ B ^ 2)
    (V : VectorEnergySpace g f)
    (hV : ∀ φ : VectorEnergyTest g f,
      tsupport (φ.field : ∀ x, TangentSpace (model 3) x) ⊆ {x | u x < T} →
      ⟪V, φ.toEnergy⟫_ℝ = vectorEnergyPair g f U φ.field)
    (Wt : VectorEnergyTest g f)
    (hWt : tsupport (Wt.field : ∀ x, TangentSpace (model 3) x) ⊆ {x | u x < T}) :
    ∃ (ψ : C^∞⟮model 3, M; ℝ⟯) (Φ : VectorEnergyTest g f),
      HasCompactSupport (ψ : M → ℝ) ∧ (∀ x, 0 ≤ ψ x) ∧
      (∀ x, u x < T → ψ x =
        smoothPos (regNorm g Wt.field ε hε x - (B / C * (T - u x) + (δ + ε)))) ∧
      (∫ x, g.inner x (gradFun g ψ x) (gradFun g ψ x) * Real.exp (-f x) ∂(dvol g) ≤
        ⟪Wt.toEnergy, Φ.toEnergy⟫_ℝ - ⟪V, Φ.toEnergy⟫_ℝ) ∧
      ‖Φ‖ ^ 2 ≤ ‖Wt‖ ^ 2 +
        ∫ x, g.inner x (gradFun g ψ x) (gradFun g ψ x) * Real.exp (-f x) ∂(dvol g) := by
  classical
  have hA0 : 0 ≤ B / C := div_nonneg hB hC.le
  have he : Continuous (fun x : M => Real.exp (-f x)) :=
    Real.continuous_exp.comp f.contMDiff.continuous.neg
  -- a level strictly below `T` containing the support
  obtain ⟨R', hR'T, hKR'⟩ : ∃ R' < T,
      tsupport (Wt.field : ∀ x, TangentSpace (model 3) x) ⊆ {x | u x ≤ R'} := by
    by_cases hne : (tsupport (Wt.field : ∀ x, TangentSpace (model 3) x)).Nonempty
    · obtain ⟨xm, hxm, hmax⟩ := IsCompact.exists_isMaxOn Wt.compactSupport hne
        u.contMDiff.continuous.continuousOn
      exact ⟨u xm, hWt hxm, fun y hy => isMaxOn_iff.mp hmax y hy⟩
    · exact ⟨T - 1, by linarith, fun y hy => (hne ⟨y, hy⟩).elim⟩
  obtain ⟨ζ, hζs, hζ1, hζ01⟩ := exists_smooth_sublevel_cutoff u hR'T
  -- values where the field vanishes
  have hsp : ∀ x, Wt.field x = 0 → u x < T →
      smoothPos (regNorm g Wt.field ε hε x - katoBarrier u (B / C) T (δ + ε) x) = 0 := by
    intro x hx hxT
    have h00 : g.inner x (Wt.field x) (Wt.field x) = 0 := by
      rw [hx, map_zero]
    have hs : regNorm g Wt.field ε hε x = ε := by
      show Real.sqrt (g.inner x (Wt.field x) (Wt.field x) + ε ^ 2) = ε
      rw [h00, zero_add, Real.sqrt_sq hε.le]
    refine smoothPos_of_nonpos ?_
    rw [hs]
    show ε - (B / C * (T - u x) + (δ + ε)) ≤ 0
    nlinarith [mul_nonneg hA0 (sub_nonneg.mpr hxT.le)]
  have hzero : ∀ x, Wt.field x = 0 → katoTestFunction (regNorm g Wt.field ε hε)
      (katoBarrier u (B / C) T (δ + ε)) ζ x = 0 := by
    intro x hx
    show smoothPos (regNorm g Wt.field ε hε x - katoBarrier u (B / C) T (δ + ε) x) * ζ x = 0
    by_cases hxT : u x < T
    · rw [hsp x hx hxT, zero_mul]
    · rw [image_eq_zero_of_notMem_tsupport (fun ht => hxT (hζs ht)), mul_zero]
  have hψ0 : ∀ x, 0 ≤ katoTestFunction (regNorm g Wt.field ε hε)
      (katoBarrier u (B / C) T (δ + ε)) ζ x := fun x =>
    mul_nonneg (smoothPos_nonneg _) (hζ01 x).1
  have hψsupp : Function.support (katoTestFunction (regNorm g Wt.field ε hε)
      (katoBarrier u (B / C) T (δ + ε)) ζ : M → ℝ) ⊆
      Function.support (Wt.field : ∀ x, TangentSpace (model 3) x) :=
    fun x hx hW => hx (hzero x hW)
  have hψcs : HasCompactSupport (katoTestFunction (regNorm g Wt.field ε hε)
      (katoBarrier u (B / C) T (δ + ε)) ζ : M → ℝ) := Wt.compactSupport.mono hψsupp
  have hψD : ∀ x, u x < T → katoTestFunction (regNorm g Wt.field ε hε)
      (katoBarrier u (B / C) T (δ + ε)) ζ x =
      smoothPos (regNorm g Wt.field ε hε x - katoBarrier u (B / C) T (δ + ε) x) := by
    intro x hxT
    by_cases hx : x ∈ tsupport (Wt.field : ∀ x, TangentSpace (model 3) x)
    · have h1 : ζ x = 1 := (hζ1 x (hKR' hx)).self_of_nhds
      show smoothPos _ * ζ x = _
      rw [h1, mul_one]
    · have hW0 : Wt.field x = 0 := image_eq_zero_of_notMem_tsupport hx
      rw [hzero x hW0, hsp x hW0 hxT]
  have hlocal : ∀ x, ((ζ : M → ℝ) =ᶠ[𝓝 x] fun _ => 1) ∨
      ((katoTestFunction (regNorm g Wt.field ε hε)
        (katoBarrier u (B / C) T (δ + ε)) ζ : M → ℝ) =ᶠ[𝓝 x] fun _ => 0) := by
    intro x
    by_cases hx : x ∈ tsupport (Wt.field : ∀ x, TangentSpace (model 3) x)
    · exact Or.inl (hζ1 x (hKR' hx))
    · refine Or.inr ?_
      filter_upwards [(isClosed_tsupport _).isOpen_compl.mem_nhds hx] with y hy
      exact hzero y (image_eq_zero_of_notMem_tsupport hy)
  have hgradB : ∀ x, g.inner x
      (gradFun g (katoTestFunction (regNorm g Wt.field ε hε)
        (katoBarrier u (B / C) T (δ + ε)) ζ) x)
      (gradFun g (katoTestFunction (regNorm g Wt.field ε hε)
        (katoBarrier u (B / C) T (δ + ε)) ζ) x) ≤
      g.inner x (gradFun g (katoTestFunction (regNorm g Wt.field ε hε)
        (katoBarrier u (B / C) T (δ + ε)) ζ) x) (gradFun g (regNorm g Wt.field ε hε) x) -
      g.inner x (gradFun g (katoTestFunction (regNorm g Wt.field ε hε)
        (katoBarrier u (B / C) T (δ + ε)) ζ) x)
        (gradFun g (katoBarrier u (B / C) T (δ + ε)) x) := by
    intro x
    rcases hlocal x with h1 | h0
    · exact kato_test_gradient g _ _ ζ _ x (fun y => rfl) h1
    · rw [gradFun_eq_zero_of_eventuallyEq_zero g h0]
      simp only [map_zero, zero_apply, sub_self, le_refl]
  have hθ1 : ∀ x, katoWeight g Wt.field ε hε (katoTestFunction (regNorm g Wt.field ε hε)
      (katoBarrier u (B / C) T (δ + ε)) ζ) x ≤ 1 := by
    intro x
    have hpos := regNorm_pos g Wt.field ε hε x
    show katoTestFunction (regNorm g Wt.field ε hε) (katoBarrier u (B / C) T (δ + ε)) ζ x *
      (regNorm g Wt.field ε hε x)⁻¹ ≤ 1
    rw [← div_eq_mul_inv, div_le_one hpos]
    by_cases hxT : u x < T
    · rw [hψD x hxT]
      rcases le_or_gt (regNorm g Wt.field ε hε x - katoBarrier u (B / C) T (δ + ε) x) 0
        with hn | hp
      · rw [smoothPos_of_nonpos hn]
        exact hpos.le
      · have hb0 : 0 ≤ katoBarrier u (B / C) T (δ + ε) x := by
          show 0 ≤ B / C * (T - u x) + (δ + ε)
          nlinarith [mul_nonneg hA0 (sub_nonneg.mpr hxT.le)]
        exact (smoothPos_le hp.le).trans (by linarith)
    · rw [hzero x (by
        by_contra hW
        exact hxT (hWt (subset_tsupport _ hW)))]
      exact hpos.le
  -- the test field
  have hΦcs : HasCompactSupport (smoothSmul (I := model 3)
      (katoWeight g Wt.field ε hε (katoTestFunction (regNorm g Wt.field ε hε)
        (katoBarrier u (B / C) T (δ + ε)) ζ))
      (katoWeight g Wt.field ε hε (katoTestFunction (regNorm g Wt.field ε hε)
        (katoBarrier u (B / C) T (δ + ε)) ζ)).contMDiff Wt.field :
      ∀ x, TangentSpace (model 3) x) := by
    change HasCompactSupport (((katoWeight g Wt.field ε hε
      (katoTestFunction (regNorm g Wt.field ε hε) (katoBarrier u (B / C) T (δ + ε)) ζ)) :
        M → ℝ) • (Wt.field : ∀ x, TangentSpace (model 3) x))
    exact Wt.compactSupport.smul_left
  have hΦD : tsupport (smoothSmul (I := model 3)
      (katoWeight g Wt.field ε hε (katoTestFunction (regNorm g Wt.field ε hε)
        (katoBarrier u (B / C) T (δ + ε)) ζ))
      (katoWeight g Wt.field ε hε (katoTestFunction (regNorm g Wt.field ε hε)
        (katoBarrier u (B / C) T (δ + ε)) ζ)).contMDiff Wt.field :
      ∀ x, TangentSpace (model 3) x) ⊆ {x | u x < T} :=
    (tsupport_smul_subset_right _ _).trans hWt
  obtain ⟨Φ, hΦ⟩ : ∃ Φ : VectorEnergyTest g f, Φ.field = smoothSmul (I := model 3)
      (katoWeight g Wt.field ε hε (katoTestFunction (regNorm g Wt.field ε hε)
        (katoBarrier u (B / C) T (δ + ε)) ζ))
      (katoWeight g Wt.field ε hε (katoTestFunction (regNorm g Wt.field ε hε)
        (katoBarrier u (B / C) T (δ + ε)) ζ)).contMDiff Wt.field := ⟨⟨_, hΦcs⟩, rfl⟩
  refine ⟨katoTestFunction (regNorm g Wt.field ε hε) (katoBarrier u (B / C) T (δ + ε)) ζ, Φ,
    hψcs, hψ0, hψD, ?_, ?_⟩
  · -- the gradient integral
    have iS := integrable_grad_inner g f _ (regNorm g Wt.field ε hε) hψcs
    have ibb := integrable_grad_inner g f _ (katoBarrier u (B / C) T (δ + ε)) hψcs
    have iu := integrable_grad_inner g f _ u hψcs
    have iJ := integrable_grad_inner g f _ (katoTestFunction (regNorm g Wt.field ε hε)
      (katoBarrier u (B / C) T (δ + ε)) ζ) hψcs
    have iψ : Integrable (fun x => katoTestFunction (regNorm g Wt.field ε hε)
        (katoBarrier u (B / C) T (δ + ε)) ζ x * Real.exp (-f x)) (dvol g) :=
      Continuous.integrable_of_hasCompactSupport_riemannianVolumeMeasure g
        ((katoTestFunction (regNorm g Wt.field ε hε)
          (katoBarrier u (B / C) T (δ + ε)) ζ).contMDiff.continuous.mul he) hψcs.mul_right
    have iE := integrable_vectorEnergyDensity g f Wt.field _ Wt.compactSupport hΦcs
    -- Kato in energy form
    have hA1 : ∫ x, g.inner x (gradFun g (katoTestFunction (regNorm g Wt.field ε hε)
        (katoBarrier u (B / C) T (δ + ε)) ζ) x) (gradFun g (regNorm g Wt.field ε hε) x) *
        Real.exp (-f x) ∂(dvol g) ≤
        vectorEnergyPair g f Wt.field (smoothSmul (I := model 3)
          (katoWeight g Wt.field ε hε (katoTestFunction (regNorm g Wt.field ε hε)
            (katoBarrier u (B / C) T (δ + ε)) ζ))
          (katoWeight g Wt.field ε hε (katoTestFunction (regNorm g Wt.field ε hε)
            (katoBarrier u (B / C) T (δ + ε)) ζ)).contMDiff Wt.field) :=
      integral_mono iS iE fun x => mul_le_mul_of_nonneg_right
        (kato_energy_lower g Wt.field ε hε _ x (hψ0 x)) (Real.exp_pos _).le
    -- the source
    have hD1 : vectorEnergyPair g f U (smoothSmul (I := model 3)
          (katoWeight g Wt.field ε hε (katoTestFunction (regNorm g Wt.field ε hε)
            (katoBarrier u (B / C) T (δ + ε)) ζ))
          (katoWeight g Wt.field ε hε (katoTestFunction (regNorm g Wt.field ε hε)
            (katoBarrier u (B / C) T (δ + ε)) ζ)).contMDiff Wt.field) ≤
        B * ∫ x, katoTestFunction (regNorm g Wt.field ε hε)
          (katoBarrier u (B / C) T (δ + ε)) ζ x * Real.exp (-f x) ∂(dvol g) := by
      rw [vectorEnergyPair_eq_neg_drift g f U _ hΦcs, ← integral_neg, ← integral_const_mul]
      refine integral_mono (integrable_drift_pairing g f U _ hΦcs).neg (iψ.const_mul B)
        fun x => ?_
      by_cases hx : katoTestFunction (regNorm g Wt.field ε hε)
          (katoBarrier u (B / C) T (δ + ε)) ζ x = 0
      · have hθ0 : katoWeight g Wt.field ε hε (katoTestFunction (regNorm g Wt.field ε hε)
            (katoBarrier u (B / C) T (δ + ε)) ζ) x = 0 := by
          show katoTestFunction (regNorm g Wt.field ε hε)
            (katoBarrier u (B / C) T (δ + ε)) ζ x * (regNorm g Wt.field ε hε x)⁻¹ = 0
          rw [hx, zero_mul]
        show -(g.inner x (vectorDrift g f U x) (katoWeight g Wt.field ε hε
          (katoTestFunction (regNorm g Wt.field ε hε)
            (katoBarrier u (B / C) T (δ + ε)) ζ) x • Wt.field x) * Real.exp (-f x)) ≤
          B * (katoTestFunction (regNorm g Wt.field ε hε)
            (katoBarrier u (B / C) T (δ + ε)) ζ x * Real.exp (-f x))
        rw [hθ0, zero_smul, map_zero, zero_mul, hx, zero_mul, mul_zero, neg_zero]
      · have hxT : u x < T := hWt (subset_tsupport _ (hψsupp hx))
        have hk := kato_drift_pairing g Wt.field ε hε (katoTestFunction
          (regNorm g Wt.field ε hε) (katoBarrier u (B / C) T (δ + ε)) ζ) x (hψ0 x)
          (vectorDrift g f U x) hB (hU x hxT)
        have hk' := mul_le_mul_of_nonneg_right hk (Real.exp_pos (-f x)).le
        show -(g.inner x (vectorDrift g f U x) _ * Real.exp (-f x)) ≤
          B * (katoTestFunction (regNorm g Wt.field ε hε)
            (katoBarrier u (B / C) T (δ + ε)) ζ x * Real.exp (-f x))
        linarith
    -- the barrier
    have hb1 : ∫ x, g.inner x (gradFun g (katoTestFunction (regNorm g Wt.field ε hε)
        (katoBarrier u (B / C) T (δ + ε)) ζ) x)
        (gradFun g (katoBarrier u (B / C) T (δ + ε)) x) * Real.exp (-f x) ∂(dvol g) =
        B * ∫ x, katoTestFunction (regNorm g Wt.field ε hε)
          (katoBarrier u (B / C) T (δ + ε)) ζ x * Real.exp (-f x) ∂(dvol g) := by
      have hG := weighted_green_zero_of_compact_test g f (katoTestFunction
        (regNorm g Wt.field ε hε) (katoBarrier u (B / C) T (δ + ε)) ζ) u hψcs
      simp only [hLu] at hG
      have hsplit : ∫ x, (katoTestFunction (regNorm g Wt.field ε hε)
          (katoBarrier u (B / C) T (δ + ε)) ζ x * C +
          g.inner x (gradFun g (katoTestFunction (regNorm g Wt.field ε hε)
            (katoBarrier u (B / C) T (δ + ε)) ζ) x) (gradFun g u x)) * Real.exp (-f x)
          ∂(dvol g) =
          C * (∫ x, katoTestFunction (regNorm g Wt.field ε hε)
            (katoBarrier u (B / C) T (δ + ε)) ζ x * Real.exp (-f x) ∂(dvol g)) +
          ∫ x, g.inner x (gradFun g (katoTestFunction (regNorm g Wt.field ε hε)
            (katoBarrier u (B / C) T (δ + ε)) ζ) x) (gradFun g u x) * Real.exp (-f x)
            ∂(dvol g) := by
        rw [← integral_const_mul, ← integral_add (iψ.const_mul C) iu]
        exact integral_congr_ae (Eventually.of_forall fun x => by
          show (_ * C + _) * _ = C * (_ * _) + _ * _
          ring)
      have hbb : ∫ x, g.inner x (gradFun g (katoTestFunction (regNorm g Wt.field ε hε)
          (katoBarrier u (B / C) T (δ + ε)) ζ) x)
          (gradFun g (katoBarrier u (B / C) T (δ + ε)) x) * Real.exp (-f x) ∂(dvol g) =
          -(B / C) * ∫ x, g.inner x (gradFun g (katoTestFunction (regNorm g Wt.field ε hε)
            (katoBarrier u (B / C) T (δ + ε)) ζ) x) (gradFun g u x) * Real.exp (-f x)
            ∂(dvol g) := by
        rw [← integral_const_mul]
        exact integral_congr_ae (Eventually.of_forall fun x => by
          show g.inner x _ (gradFun g (katoBarrier u (B / C) T (δ + ε)) x) * _ =
            -(B / C) * (_ * _)
          rw [katoBarrier_grad, map_smul, smul_eq_mul]
          ring)
      rw [hbb]
      have hu' : ∫ x, g.inner x (gradFun g (katoTestFunction (regNorm g Wt.field ε hε)
          (katoBarrier u (B / C) T (δ + ε)) ζ) x) (gradFun g u x) * Real.exp (-f x)
          ∂(dvol g) = -(C * ∫ x, katoTestFunction (regNorm g Wt.field ε hε)
            (katoBarrier u (B / C) T (δ + ε)) ζ x * Real.exp (-f x) ∂(dvol g)) := by
        rw [hsplit] at hG
        linarith
      rw [hu']
      field_simp
    -- the gradient of the test function
    have hJ : ∫ x, g.inner x (gradFun g (katoTestFunction (regNorm g Wt.field ε hε)
        (katoBarrier u (B / C) T (δ + ε)) ζ) x) (gradFun g (katoTestFunction
          (regNorm g Wt.field ε hε) (katoBarrier u (B / C) T (δ + ε)) ζ) x) *
        Real.exp (-f x) ∂(dvol g) ≤
        (∫ x, g.inner x (gradFun g (katoTestFunction (regNorm g Wt.field ε hε)
          (katoBarrier u (B / C) T (δ + ε)) ζ) x) (gradFun g (regNorm g Wt.field ε hε) x) *
          Real.exp (-f x) ∂(dvol g)) -
        ∫ x, g.inner x (gradFun g (katoTestFunction (regNorm g Wt.field ε hε)
          (katoBarrier u (B / C) T (δ + ε)) ζ) x)
          (gradFun g (katoBarrier u (B / C) T (δ + ε)) x) * Real.exp (-f x) ∂(dvol g) := by
      rw [← integral_sub iS ibb]
      refine integral_mono iJ (iS.sub ibb) fun x => ?_
      have hx := mul_le_mul_of_nonneg_right (hgradB x) (Real.exp_pos (-f x)).le
      show _ * Real.exp (-f x) ≤ _ * Real.exp (-f x) - _ * Real.exp (-f x)
      linarith
    rw [VectorEnergyTest.inner_toEnergy, hV Φ (by rw [hΦ]; exact hΦD), hΦ]
    linarith
  · -- the energy of the test field
    have iJ := integrable_grad_inner g f _ (katoTestFunction (regNorm g Wt.field ε hε)
      (katoBarrier u (B / C) T (δ + ε)) ζ) hψcs
    have iF (Z : SmoothVectorField M)
        (hZ : HasCompactSupport (Z : ∀ x, TangentSpace (model 3) x)) :
        Integrable (fun x => frobeniusSqGradVector g Z x * Real.exp (-f x)) (dvol g) :=
      Continuous.integrable_of_hasCompactSupport_riemannianVolumeMeasure g
        ((continuous_vector_energy g f Z).mul he) (compactSupport_vector_energy g Z hZ).mul_right
    rw [VectorEnergyTest.norm_sq, VectorEnergyTest.norm_sq, hΦ, ← integral_add
      (iF Wt.field Wt.compactSupport) iJ]
    refine integral_mono (iF _ hΦcs) ((iF Wt.field Wt.compactSupport).add iJ) fun x => ?_
    have hx := mul_le_mul_of_nonneg_right
      (kato_frobenius_upper g Wt.field ε hε _ x (hψ0 x) (hθ1 x)) (Real.exp_pos (-f x)).le
    show frobeniusSqGradVector g _ x * Real.exp (-f x) ≤
      frobeniusSqGradVector g Wt.field x * Real.exp (-f x) + _ * Real.exp (-f x)
    linarith

end BryantVerification.VectorTransport
