import BryantSymmetry.LieNaturality
import BryantSymmetry.VectorPullbackGeometry

/-!
# The lifted fields and the transported level metrics

In the setting of Part 67 (a complete flow `Ψ_t` shifting the levels of `F` above `a`, a regular
level `Σ = {F = r}`), the embedding of `Σ` onto the level `r + s` is `ι_s = Ψ_s ∘ ι`, and the
transported level metric is `G_s = ι_s^* g`.  Above the cut-off (`a₃ ≤ r + s`) the lifted field
`U` of a field `Ū` on `Σ` is `ι_s`-related to `Ū` (`liftField_related`).  Hence:

* `g(U(ι_s y), dι_s a) = G_s(Ū(y), a)` (`liftField_inner`);
* `L_U g(dι_s a, dι_s b) = L_Ū G_s(a, b)` (`liftField_lie`, from Part 69), when `U` and `Ū` are
  complete;
* `dι_s` maps `T_yΣ` onto the tangent space of the level (`iota_surjective`).

So the frame identity and the tangential Lie derivative (12) of the fields `U_a` of Section 3 of
[Brendle, arXiv 1202.1264](https://arxiv.org/abs/1202.1264) on the soliton are those of the
fields `Ū_a` with respect to the transported level metrics.
-/

noncomputable section
open Bundle Manifold Set Filter TopologicalSpace
open scoped Manifold ContDiff Topology
set_option backward.isDefEq.respectTransparency false
set_option maxHeartbeats 1600000

namespace BryantVerification.LevelLift
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Analysis.ODE
open DifferentialGeometry.Topology.Morse BryantVerification.LevelGeometry
open DifferentialGeometry.PDE.DeTurck DifferentialGeometry.PDE.RicciFlow.Pullback
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace

variable {m : ℕ} {H : Type*} [TopologicalSpace H] {I : ModelWithCorners ℝ (MorseModel (m + 1)) H}
  [I.Boundaryless] {M : Type*} [TopologicalSpace M] [ChartedSpace H M] [IsManifold I ∞ M]
  [T2Space M]

/-- The embedding of the level onto the level `r + s`. -/
def iota (Y : Cₛ^∞⟮I; MorseModel (m + 1), (TangentSpace I : M → Type _)⟯)
    (hc : ∀ x : M, ∃ γ : ℝ → M, γ 0 = x ∧ IsMIntegralCurve γ (fun y : M ↦ Y y))
    (F : M → ℝ) (r s : ℝ) : LevelSetSpace F r → M :=
  fun y ↦ flow Y hc s y.1

theorem iota_smooth (Y : Cₛ^∞⟮I; MorseModel (m + 1), (TangentSpace I : M → Type _)⟯)
    (hc : ∀ x : M, ∃ γ : ℝ → M, γ 0 = x ∧ IsMIntegralCurve γ (fun y : M ↦ Y y))
    (F : M → ℝ) (r : ℝ) (hF : ContMDiff I 𝓘(ℝ, ℝ) ∞ F)
    (hreg : ∀ x : M, F x = r → ¬ IsCriticalPointAt I F x) (s : ℝ) :
    letI := manifoldLevelSetChartedSpace I F r hF hreg
    letI := manifoldLevelSetIsManifold I F r hF hreg
    ContMDiff 𝓘(ℝ, MorseModel m) I ∞ (iota Y hc F r s) := by
  let := manifoldLevelSetChartedSpace I F r hF hreg
  let := manifoldLevelSetIsManifold I F r hF hreg
  exact (theta_smooth Y hc F r hF hreg).comp (contMDiff_const.prodMk contMDiff_id)

/-- The differential of the embedding is the vertical part of the differential of `Θ`. -/
theorem iota_mfderiv (Y : Cₛ^∞⟮I; MorseModel (m + 1), (TangentSpace I : M → Type _)⟯)
    (hc : ∀ x : M, ∃ γ : ℝ → M, γ 0 = x ∧ IsMIntegralCurve γ (fun y : M ↦ Y y))
    (F : M → ℝ) (r : ℝ) (hF : ContMDiff I 𝓘(ℝ, ℝ) ∞ F)
    (hreg : ∀ x : M, F x = r → ¬ IsCriticalPointAt I F x) (s : ℝ) :
    letI := manifoldLevelSetChartedSpace I F r hF hreg
    letI := manifoldLevelSetIsManifold I F r hF hreg
    ∀ (y : LevelSetSpace F r) (w : TangentSpace 𝓘(ℝ, MorseModel m) y),
      mfderiv 𝓘(ℝ, MorseModel m) I (iota Y hc F r s) y w =
        mfderiv (𝓘(ℝ, ℝ).prod 𝓘(ℝ, MorseModel m)) I
          (fun p : ℝ × LevelSetSpace F r ↦ flow Y hc p.1 p.2.1) (s, y) ((0 : ℝ), w) := by
  let := manifoldLevelSetChartedSpace I F r hF hreg
  let := manifoldLevelSetIsManifold I F r hF hreg
  intro y w
  have hΘ := theta_smooth Y hc F r hF hreg
  have hj : HasMFDerivAt 𝓘(ℝ, MorseModel m) (𝓘(ℝ, ℝ).prod 𝓘(ℝ, MorseModel m))
      (fun z : LevelSetSpace F r ↦ (s, z)) y
      ((0 : TangentSpace 𝓘(ℝ, MorseModel m) y →L[ℝ] ℝ).prod
        (ContinuousLinearMap.id ℝ (TangentSpace 𝓘(ℝ, MorseModel m) y))) :=
    (hasMFDerivAt_const s y).prodMk (hasMFDerivAt_id y)
  have h := ((hΘ (s, y)).mdifferentiableAt (by simp)).hasMFDerivAt.comp y hj
  have he : iota Y hc F r s = (fun p : ℝ × LevelSetSpace F r ↦ flow Y hc p.1 p.2.1) ∘
      (fun z : LevelSetSpace F r ↦ (s, z)) := rfl
  rw [he, h.mfderiv]
  rfl


/-- The differential of the embedding is injective. -/
theorem iota_injective (Y : Cₛ^∞⟮I; MorseModel (m + 1), (TangentSpace I : M → Type _)⟯)
    (hc : ∀ x : M, ∃ γ : ℝ → M, γ 0 = x ∧ IsMIntegralCurve γ (fun y : M ↦ Y y))
    (F : M → ℝ) (r : ℝ) (hF : ContMDiff I 𝓘(ℝ, ℝ) ∞ F)
    (hreg : ∀ x : M, F x = r → ¬ IsCriticalPointAt I F x) (s : ℝ) :
    letI := manifoldLevelSetChartedSpace I F r hF hreg
    letI := manifoldLevelSetIsManifold I F r hF hreg
    ∀ y : LevelSetSpace F r, Function.Injective (mfderiv 𝓘(ℝ, MorseModel m) I (iota Y hc F r s) y) := by
  let := manifoldLevelSetChartedSpace I F r hF hreg
  let := manifoldLevelSetIsManifold I F r hF hreg
  intro y
  set Φ : M ≃ₘ⟮I, I⟯ M := curveAtDiffeomorph (fun z : M ↦ Y z) Y.contMDiff hc s with hΦ
  have hfl : flow Y hc s = (Φ : M → M) := rfl
  have he : iota Y hc F r s = (Φ : M → M) ∘ (fun z : LevelSetSpace F r ↦ z.1) := by
    funext z
    rfl
  have hι : ContMDiff 𝓘(ℝ, MorseModel m) I ∞ (fun z : LevelSetSpace F r ↦ z.1) :=
    contMDiff_levelSetInclusion I F r hF hreg
  have hcomp := mfderiv_comp y ((Φ.contMDiff y.1).mdifferentiableAt (by simp))
    ((hι y).mdifferentiableAt (by simp))
  rw [he, hcomp]
  obtain ⟨e, he'⟩ := VectorTransport.diffeomorph_derivative_isInvertible Φ y.1
  intro u v huv
  change mfderiv I I (Φ : M → M) y.1 (mfderiv 𝓘(ℝ, MorseModel m) I (fun z : LevelSetSpace F r ↦ z.1) y u) =
    mfderiv I I (Φ : M → M) y.1 (mfderiv 𝓘(ℝ, MorseModel m) I (fun z : LevelSetSpace F r ↦ z.1) y v) at huv
  rw [← he'] at huv
  exact level_inclusion_mfderiv_injective I F r hF hreg y (e.injective huv)

/-- **The transported level metric** `G_s = ι_s^* g`. -/
def levelMetric (g : SmoothRiemannianMetric I M)
    (Y : Cₛ^∞⟮I; MorseModel (m + 1), (TangentSpace I : M → Type _)⟯)
    (hc : ∀ x : M, ∃ γ : ℝ → M, γ 0 = x ∧ IsMIntegralCurve γ (fun y : M ↦ Y y))
    (F : M → ℝ) (r : ℝ) (hF : ContMDiff I 𝓘(ℝ, ℝ) ∞ F)
    (hreg : ∀ x : M, F x = r → ¬ IsCriticalPointAt I F x) (s : ℝ) :
    letI := manifoldLevelSetChartedSpace I F r hF hreg
    letI := manifoldLevelSetIsManifold I F r hF hreg
    SmoothRiemannianMetric 𝓘(ℝ, MorseModel m) (LevelSetSpace F r) := by
  letI := manifoldLevelSetChartedSpace I F r hF hreg
  letI := manifoldLevelSetIsManifold I F r hF hreg
  exact g.pullback (iota Y hc F r s) (iota_smooth Y hc F r hF hreg s)
    (iota_injective Y hc F r hF hreg s)

theorem levelMetric_inner (g : SmoothRiemannianMetric I M)
    (Y : Cₛ^∞⟮I; MorseModel (m + 1), (TangentSpace I : M → Type _)⟯)
    (hc : ∀ x : M, ∃ γ : ℝ → M, γ 0 = x ∧ IsMIntegralCurve γ (fun y : M ↦ Y y))
    (F : M → ℝ) (r : ℝ) (hF : ContMDiff I 𝓘(ℝ, ℝ) ∞ F)
    (hreg : ∀ x : M, F x = r → ¬ IsCriticalPointAt I F x) (s : ℝ) :
    letI := manifoldLevelSetChartedSpace I F r hF hreg
    letI := manifoldLevelSetIsManifold I F r hF hreg
    ∀ (y : LevelSetSpace F r) (u v : TangentSpace 𝓘(ℝ, MorseModel m) y),
      (levelMetric g Y hc F r hF hreg s).inner y u v =
        g.inner (iota Y hc F r s y) (mfderiv 𝓘(ℝ, MorseModel m) I (iota Y hc F r s) y u)
          (mfderiv 𝓘(ℝ, MorseModel m) I (iota Y hc F r s) y v) := by
  let := manifoldLevelSetChartedSpace I F r hF hreg
  let := manifoldLevelSetIsManifold I F r hF hreg
  intro y u v
  rfl

/-- **Above the cut-off the lifted field is `ι_s`-related to the field on the level.** -/
theorem liftField_related (Y : Cₛ^∞⟮I; MorseModel (m + 1), (TangentSpace I : M → Type _)⟯)
    (hc : ∀ x : M, ∃ γ : ℝ → M, γ 0 = x ∧ IsMIntegralCurve γ (fun y : M ↦ Y y))
    {F : M → ℝ} {a r : ℝ} (har : a < r) (hF : ContMDiff I 𝓘(ℝ, ℝ) ∞ F)
    (hreg : ∀ x : M, F x = r → ¬ IsCriticalPointAt I F x)
    (hflow : ∀ x t, a < F x → a < F x + t → F (flow Y hc t x) = F x + t)
    {a₂ a₃ : ℝ} (h2 : a < a₂) (h23 : a₂ < a₃) {s : ℝ} (hs : a₃ ≤ r + s) :
    letI := manifoldLevelSetChartedSpace I F r hF hreg
    letI := manifoldLevelSetIsManifold I F r hF hreg
    ∀ (Ub : Cₛ^∞⟮𝓘(ℝ, MorseModel m); MorseModel m,
      (TangentSpace 𝓘(ℝ, MorseModel m) : LevelSetSpace F r → Type _)⟯) (y : LevelSetSpace F r),
    mfderiv 𝓘(ℝ, MorseModel m) I (iota Y hc F r s) y (Ub y) =
      liftField Y hc har hF hreg hflow h2 h23 Ub (iota Y hc F r s y) := by
  let := manifoldLevelSetChartedSpace I F r hF hreg
  let := manifoldLevelSetIsManifold I F r hF hreg
  intro Ub y
  have hy : F y.1 = r := y.2
  have hFx : F (iota Y hc F r s y) = r + s := by
    change F (flow Y hc s y.1) = r + s
    rw [hflow y.1 s (by rw [hy]; exact har) (by rw [hy]; linarith), hy]
  rw [liftField_apply Y hc har hF hreg hflow h2 h23 Ub (by rw [hFx]; exact hs)]
  set Θ : ℝ × LevelSetSpace F r → M := fun p ↦ flow Y hc p.1 p.2.1 with hΘdef
  let G : ℝ → LevelSetSpace F r → MorseModel (m + 1) := fun t z ↦
    mfderiv (𝓘(ℝ, ℝ).prod 𝓘(ℝ, MorseModel m)) I Θ (t, z) ((0 : ℝ), Ub z)
  have hσ : (⟨proj Y hc F r (iota Y hc F r s y),
      proj_level Y hc har hflow (show a < F (iota Y hc F r s y) by rw [hFx]; linarith)⟩ :
        LevelSetSpace F r) = y := by
    apply Subtype.ext
    change flow Y hc (r - F (flow Y hc s y.1)) (flow Y hc s y.1) = y.1
    have h1 : F (flow Y hc s y.1) = r + s := hFx
    rw [h1, ← flow_add, show s + (r - (r + s)) = 0 by ring, flow_zero]
  have hR : (liftTot Y hc har hF hreg hflow Ub ⟨iota Y hc F r s y,
      show a < F (iota Y hc F r s y) by rw [hFx]; linarith⟩).2 = G s y := by
    change G (F (iota Y hc F r s y) - r) ⟨proj Y hc F r (iota Y hc F r s y), _⟩ = _
    rw [hσ, hFx]
    congr 1
    ring
  rw [hR, iota_mfderiv Y hc F r hF hreg s y (Ub y)]


/-- **The frame identity transfers**: `g(U(ι_s y), dι_s a) = G_s(Ū(y), a)`. -/
theorem liftField_inner (g : SmoothRiemannianMetric I M)
    (Y : Cₛ^∞⟮I; MorseModel (m + 1), (TangentSpace I : M → Type _)⟯)
    (hc : ∀ x : M, ∃ γ : ℝ → M, γ 0 = x ∧ IsMIntegralCurve γ (fun y : M ↦ Y y))
    {F : M → ℝ} {a r : ℝ} (har : a < r) (hF : ContMDiff I 𝓘(ℝ, ℝ) ∞ F)
    (hreg : ∀ x : M, F x = r → ¬ IsCriticalPointAt I F x)
    (hflow : ∀ x t, a < F x → a < F x + t → F (flow Y hc t x) = F x + t)
    {a₂ a₃ : ℝ} (h2 : a < a₂) (h23 : a₂ < a₃) {s : ℝ} (hs : a₃ ≤ r + s) :
    letI := manifoldLevelSetChartedSpace I F r hF hreg
    letI := manifoldLevelSetIsManifold I F r hF hreg
    ∀ (Ub : Cₛ^∞⟮𝓘(ℝ, MorseModel m); MorseModel m,
      (TangentSpace 𝓘(ℝ, MorseModel m) : LevelSetSpace F r → Type _)⟯) (y : LevelSetSpace F r)
      (u : TangentSpace 𝓘(ℝ, MorseModel m) y),
    g.inner (iota Y hc F r s y) (liftField Y hc har hF hreg hflow h2 h23 Ub (iota Y hc F r s y))
        (mfderiv 𝓘(ℝ, MorseModel m) I (iota Y hc F r s) y u) =
      (levelMetric g Y hc F r hF hreg s).inner y (Ub y) u := by
  let := manifoldLevelSetChartedSpace I F r hF hreg
  let := manifoldLevelSetIsManifold I F r hF hreg
  intro Ub y u
  rw [levelMetric_inner, ← liftField_related Y hc har hF hreg hflow h2 h23 hs Ub y]

/-- A smooth field on a compact level is complete. -/
theorem level_field_complete (F : M → ℝ) (r : ℝ) (hF : ContMDiff I 𝓘(ℝ, ℝ) ∞ F)
    (hreg : ∀ x : M, F x = r → ¬ IsCriticalPointAt I F x) [CompactSpace (LevelSetSpace F r)] :
    letI := manifoldLevelSetChartedSpace I F r hF hreg
    letI := manifoldLevelSetIsManifold I F r hF hreg
    ∀ (Ub : Cₛ^∞⟮𝓘(ℝ, MorseModel m); MorseModel m,
      (TangentSpace 𝓘(ℝ, MorseModel m) : LevelSetSpace F r → Type _)⟯) (y : LevelSetSpace F r),
      ∃ γ : ℝ → LevelSetSpace F r, γ 0 = y ∧ IsMIntegralCurve γ (fun z ↦ Ub z) := by
  let := manifoldLevelSetChartedSpace I F r hF hreg
  let := manifoldLevelSetIsManifold I F r hF hreg
  intro Ub
  exact exists_globalIntegralCurve_of_compactSupport (fun z ↦ Ub z) Ub.contMDiff
    (isClosed_tsupport _).isCompact

/-- **The tangential Lie derivative transfers** (from Part 69): for complete lifted fields,
`L_U g(dι_s a, dι_s b) = L_Ū G_s(a, b)`. -/
theorem liftField_lie (g : SmoothRiemannianMetric I M)
    (Y : Cₛ^∞⟮I; MorseModel (m + 1), (TangentSpace I : M → Type _)⟯)
    (hc : ∀ x : M, ∃ γ : ℝ → M, γ 0 = x ∧ IsMIntegralCurve γ (fun y : M ↦ Y y))
    {F : M → ℝ} {a r : ℝ} (har : a < r) (hF : ContMDiff I 𝓘(ℝ, ℝ) ∞ F)
    (hreg : ∀ x : M, F x = r → ¬ IsCriticalPointAt I F x)
    (hflow : ∀ x t, a < F x → a < F x + t → F (flow Y hc t x) = F x + t)
    {a₂ a₃ : ℝ} (h2 : a < a₂) (h23 : a₂ < a₃) {s : ℝ} (hs : a₃ ≤ r + s)
    [CompactSpace (LevelSetSpace F r)] :
    letI := manifoldLevelSetChartedSpace I F r hF hreg
    letI := manifoldLevelSetIsManifold I F r hF hreg
    ∀ (Ub : Cₛ^∞⟮𝓘(ℝ, MorseModel m); MorseModel m,
      (TangentSpace 𝓘(ℝ, MorseModel m) : LevelSetSpace F r → Type _)⟯),
    (∀ x : M, ∃ γ : ℝ → M, γ 0 = x ∧
      IsMIntegralCurve γ (fun z : M ↦ liftField Y hc har hF hreg hflow h2 h23 Ub z)) →
    ∀ (y : LevelSetSpace F r) (u v : TangentSpace 𝓘(ℝ, MorseModel m) y),
    lieDerivMetric g (liftField Y hc har hF hreg hflow h2 h23 Ub) (iota Y hc F r s y)
        (mfderiv 𝓘(ℝ, MorseModel m) I (iota Y hc F r s) y u)
        (mfderiv 𝓘(ℝ, MorseModel m) I (iota Y hc F r s) y v) =
      lieDerivMetric (levelMetric g Y hc F r hF hreg s) Ub y u v := by
  let := manifoldLevelSetChartedSpace I F r hF hreg
  let := manifoldLevelSetIsManifold I F r hF hreg
  intro Ub hcU y u v
  exact (lieDerivMetric_natural g (levelMetric g Y hc F r hF hreg s) (iota Y hc F r s)
    (iota_smooth Y hc F r hF hreg s)
    (fun z u' v' ↦ (levelMetric_inner g Y hc F r hF hreg s z u' v').symm) Ub
    (liftField Y hc har hF hreg hflow h2 h23 Ub)
    (liftField_related Y hc har hF hreg hflow h2 h23 hs Ub)
    (level_field_complete F r hF hreg Ub) hcU y u v).symm


omit [IsManifold I ∞ M] [T2Space M] [I.Boundaryless] in
/-- Linear algebra: the kernel of a nonzero functional is the range of an injective map from a
space of one dimension less into it. -/
theorem range_of_kernel {V W : Type*} [AddCommGroup V] [Module ℝ V] [FiniteDimensional ℝ V]
    [AddCommGroup W] [Module ℝ W] [FiniteDimensional ℝ W] (f : V →ₗ[ℝ] W)
    (hf : Function.Injective f) (φ : W →ₗ[ℝ] ℝ) (hφ : φ ≠ 0) (hcomp : ∀ v, φ (f v) = 0)
    (hdim : Module.finrank ℝ V + 1 = Module.finrank ℝ W) (w : W) (hw : φ w = 0) :
    ∃ v, f v = w := by
  have hle : LinearMap.range f ≤ LinearMap.ker φ := by
    rintro _ ⟨v, rfl⟩
    exact hcomp v
  have hsurj : Function.Surjective φ := by
    obtain ⟨w₀, hw₀⟩ : ∃ w₀, φ w₀ ≠ 0 := by
      by_contra hcon
      push Not at hcon
      exact hφ (LinearMap.ext hcon)
    intro c
    exact ⟨(c / φ w₀) • w₀, by rw [map_smul, smul_eq_mul, div_mul_cancel₀ c hw₀]⟩
  have h1 := LinearMap.finrank_range_add_finrank_ker φ
  rw [LinearMap.range_eq_top.mpr hsurj, finrank_top, Module.finrank_self] at h1
  have heq := Submodule.eq_of_le_of_finrank_eq hle (by
    rw [LinearMap.finrank_range_of_inj hf]
    omega)
  have hwk : w ∈ LinearMap.ker φ := hw
  rw [← heq] at hwk
  exact hwk

/-- **The embedding covers the tangent space of the level**: every vector tangent to the level
`r + s` at `ι_s y` is `dι_s u`. -/
theorem iota_surjective (Y : Cₛ^∞⟮I; MorseModel (m + 1), (TangentSpace I : M → Type _)⟯)
    (hc : ∀ x : M, ∃ γ : ℝ → M, γ 0 = x ∧ IsMIntegralCurve γ (fun y : M ↦ Y y))
    {F : M → ℝ} {a r : ℝ} (har : a < r) (hF : ContMDiff I 𝓘(ℝ, ℝ) ∞ F)
    (hreg : ∀ x : M, F x = r → ¬ IsCriticalPointAt I F x)
    (hflow : ∀ x t, a < F x → a < F x + t → F (flow Y hc t x) = F x + t) {s : ℝ} (hs : a < r + s) :
    letI := manifoldLevelSetChartedSpace I F r hF hreg
    letI := manifoldLevelSetIsManifold I F r hF hreg
    ∀ (y : LevelSetSpace F r), mfderiv I 𝓘(ℝ, ℝ) F (iota Y hc F r s y) ≠ 0 →
    ∀ v : TangentSpace I (iota Y hc F r s y), mfderiv I 𝓘(ℝ, ℝ) F (iota Y hc F r s y) v = 0 →
    ∃ u : TangentSpace 𝓘(ℝ, MorseModel m) y,
      mfderiv 𝓘(ℝ, MorseModel m) I (iota Y hc F r s) y u = v := by
  let := manifoldLevelSetChartedSpace I F r hF hreg
  let := manifoldLevelSetIsManifold I F r hF hreg
  intro y hdF v hv
  have hconst : F ∘ iota Y hc F r s = fun _ ↦ r + s := by
    funext z
    have hz : F z.1 = r := z.2
    change F (flow Y hc s z.1) = r + s
    rw [hflow z.1 s (by rw [hz]; exact har) (by rw [hz]; exact hs), hz]
  have hcomp := mfderiv_comp y ((hF (iota Y hc F r s y)).mdifferentiableAt (by simp))
    (((iota_smooth Y hc F r hF hreg s) y).mdifferentiableAt (by simp))
  rw [hconst, mfderiv_const] at hcomp
  have : FiniteDimensional ℝ (TangentSpace 𝓘(ℝ, MorseModel m) y) :=
    inferInstanceAs (FiniteDimensional ℝ (MorseModel m))
  have : FiniteDimensional ℝ (TangentSpace I (iota Y hc F r s y)) :=
    inferInstanceAs (FiniteDimensional ℝ (MorseModel (m + 1)))
  refine range_of_kernel (mfderiv 𝓘(ℝ, MorseModel m) I (iota Y hc F r s) y).toLinearMap
    (iota_injective Y hc F r hF hreg s y)
    (mfderiv I 𝓘(ℝ, ℝ) F (iota Y hc F r s y)).toLinearMap
    (fun h0 ↦ hdF (ContinuousLinearMap.coe_injective h0)) (fun u ↦ ?_) ?_ v hv
  · have h1 := DFunLike.congr_fun hcomp u
    exact h1.symm
  · change Module.finrank ℝ (Fin m → ℝ) + 1 = Module.finrank ℝ (Fin (m + 1) → ℝ)
    simp

end BryantVerification.LevelLift
