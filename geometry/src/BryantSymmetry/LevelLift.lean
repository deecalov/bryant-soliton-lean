import BryantSymmetry.FlowInvariantBracket
import BryantSymmetry.RegularLevelMetric
import BryantSymmetry.LevelTransportField
import Mathlib.Geometry.Manifold.ContMDiffMFDeriv

/-!
# The lift of vector fields from a level by a flow

Let `Y` be a complete smooth vector field whose flow `Ψ_t` moves the levels of a smooth function
`F` by `t` above a value `a` (`F(Ψ_t x) = F x + t` while `F > a`), and let `Σ = {F = r}` be a
regular level with `r > a`.  A smooth vector field `Ū` on `Σ` is transported by the flow:
on `W = {F > a}`

  `U(x) = dΘ_{(F x - r, π x)} (0, Ū(π x))`,  `Θ(s, y) = Ψ_s(y)`,  `π x = Ψ_{r - F x}(x) ∈ Σ`.

`U` is smooth on `W` (the tangent map of `Θ` composed with smooth maps, Mathlib
`contMDiff_equivTangentBundleProd_symm`); cut off by a function of `F` it is a smooth vector field
on the whole manifold.  This is the construction of the fields `U_a` of Section 3 of
[Brendle, arXiv 1202.1264](https://arxiv.org/abs/1202.1264) from the Killing fields of the limit
metric (Part 63), with `Y = X / |X|²` (the transport field of Part 54).
-/

noncomputable section
open Bundle Manifold Set Filter TopologicalSpace
open scoped Manifold ContDiff Topology
set_option backward.isDefEq.respectTransparency false
set_option maxHeartbeats 1600000

namespace BryantVerification.LevelLift
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Analysis.ODE
open DifferentialGeometry.Topology.Morse
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace

variable {m : ℕ} {H : Type*} [TopologicalSpace H] {I : ModelWithCorners ℝ (MorseModel (m + 1)) H}
  [I.Boundaryless] {M : Type*} [TopologicalSpace M] [ChartedSpace H M] [IsManifold I ∞ M]
  [T2Space M]

/-- The flow of a complete field. -/
def flow (Y : Cₛ^∞⟮I; MorseModel (m + 1), (TangentSpace I : M → Type _)⟯)
    (hc : ∀ x : M, ∃ γ : ℝ → M, γ 0 = x ∧ IsMIntegralCurve γ (fun y : M ↦ Y y))
    (t : ℝ) (x : M) : M :=
  curveAt (fun y : M ↦ Y y) hc x t

omit [I.Boundaryless] [T2Space M] in
theorem flow_zero (Y : Cₛ^∞⟮I; MorseModel (m + 1), (TangentSpace I : M → Type _)⟯)
    (hc : ∀ x : M, ∃ γ : ℝ → M, γ 0 = x ∧ IsMIntegralCurve γ (fun y : M ↦ Y y)) (x : M) :
    flow Y hc 0 x = x :=
  curveAt_zero (fun y : M ↦ Y y) hc x

theorem flow_add (Y : Cₛ^∞⟮I; MorseModel (m + 1), (TangentSpace I : M → Type _)⟯)
    (hc : ∀ x : M, ∃ γ : ℝ → M, γ 0 = x ∧ IsMIntegralCurve γ (fun y : M ↦ Y y)) (x : M)
    (s t : ℝ) : flow Y hc (s + t) x = flow Y hc t (flow Y hc s x) :=
  curveAt_add (fun y : M ↦ Y y) (Y.contMDiff.of_le (by simp)) hc x s t

theorem flow_smooth (Y : Cₛ^∞⟮I; MorseModel (m + 1), (TangentSpace I : M → Type _)⟯)
    (hc : ∀ x : M, ∃ γ : ℝ → M, γ 0 = x ∧ IsMIntegralCurve γ (fun y : M ↦ Y y)) :
    ContMDiff (𝓘(ℝ, ℝ).prod I) I ∞ (fun p : ℝ × M ↦ flow Y hc p.1 p.2) :=
  contMDiff_curveAt (I := I) (fun y : M ↦ Y y) Y.contMDiff hc

/-- The projection to the level along the flow. -/
def proj (Y : Cₛ^∞⟮I; MorseModel (m + 1), (TangentSpace I : M → Type _)⟯)
    (hc : ∀ x : M, ∃ γ : ℝ → M, γ 0 = x ∧ IsMIntegralCurve γ (fun y : M ↦ Y y))
    (F : M → ℝ) (r : ℝ) (x : M) : M :=
  flow Y hc (r - F x) x

/-- The region above `a`. -/
def region (F : M → ℝ) (hF : Continuous F) (a : ℝ) : Opens M :=
  ⟨{x | a < F x}, isOpen_lt continuous_const hF⟩

omit [I.Boundaryless] [T2Space M] in
/-- The level of the projection. -/
theorem proj_level (Y : Cₛ^∞⟮I; MorseModel (m + 1), (TangentSpace I : M → Type _)⟯)
    (hc : ∀ x : M, ∃ γ : ℝ → M, γ 0 = x ∧ IsMIntegralCurve γ (fun y : M ↦ Y y))
    {F : M → ℝ} {a r : ℝ} (har : a < r)
    (hflow : ∀ x t, a < F x → a < F x + t → F (flow Y hc t x) = F x + t)
    {x : M} (hx : a < F x) : F (proj Y hc F r x) = r := by
  have h := hflow x (r - F x) hx (by linarith)
  unfold proj
  rw [h]
  ring

/-- The flow map from the product of the line with the level is smooth. -/
theorem theta_smooth (Y : Cₛ^∞⟮I; MorseModel (m + 1), (TangentSpace I : M → Type _)⟯)
    (hc : ∀ x : M, ∃ γ : ℝ → M, γ 0 = x ∧ IsMIntegralCurve γ (fun y : M ↦ Y y))
    (F : M → ℝ) (r : ℝ) (hF : ContMDiff I 𝓘(ℝ, ℝ) ∞ F)
    (hreg : ∀ x : M, F x = r → ¬ IsCriticalPointAt I F x) :
    letI := manifoldLevelSetChartedSpace I F r hF hreg
    letI := manifoldLevelSetIsManifold I F r hF hreg
    ContMDiff (𝓘(ℝ, ℝ).prod 𝓘(ℝ, MorseModel m)) I ∞
      (fun p : ℝ × LevelSetSpace F r ↦ flow Y hc p.1 p.2.1) := by
  let := manifoldLevelSetChartedSpace I F r hF hreg
  let := manifoldLevelSetIsManifold I F r hF hreg
  have hι : ContMDiff 𝓘(ℝ, MorseModel m) I ∞ (fun y : LevelSetSpace F r ↦ y.1) :=
    contMDiff_levelSetInclusion I F r hF hreg
  exact (flow_smooth Y hc).comp (contMDiff_fst.prodMk (hι.comp contMDiff_snd))

/-- The projection to the level is smooth on the region above `a`. -/
theorem sigma_smooth (Y : Cₛ^∞⟮I; MorseModel (m + 1), (TangentSpace I : M → Type _)⟯)
    (hc : ∀ x : M, ∃ γ : ℝ → M, γ 0 = x ∧ IsMIntegralCurve γ (fun y : M ↦ Y y))
    {F : M → ℝ} {a r : ℝ} (har : a < r) (hF : ContMDiff I 𝓘(ℝ, ℝ) ∞ F)
    (hreg : ∀ x : M, F x = r → ¬ IsCriticalPointAt I F x)
    (hflow : ∀ x t, a < F x → a < F x + t → F (flow Y hc t x) = F x + t) :
    letI := manifoldLevelSetChartedSpace I F r hF hreg
    letI := manifoldLevelSetIsManifold I F r hF hreg
    ContMDiff I 𝓘(ℝ, MorseModel m) ∞ (fun x : region F hF.continuous a ↦
      (⟨proj Y hc F r x.1, proj_level Y hc har hflow x.2⟩ : LevelSetSpace F r)) := by
  have hp : ContMDiff I I ∞ (fun x : region F hF.continuous a ↦ proj Y hc F r x.1) := by
    have h1 : ContMDiff I I ∞ (fun x : M ↦ proj Y hc F r x) :=
      (flow_smooth Y hc).comp ((contMDiff_const.sub hF).prodMk contMDiff_id)
    exact h1.comp contMDiff_subtype_val
  exact contMDiff_levelSet_factor I F r hF hreg _ hp _

/-- The lifted field on the region, as a map into the tangent bundle. -/
def liftTot (Y : Cₛ^∞⟮I; MorseModel (m + 1), (TangentSpace I : M → Type _)⟯)
    (hc : ∀ x : M, ∃ γ : ℝ → M, γ 0 = x ∧ IsMIntegralCurve γ (fun y : M ↦ Y y))
    {F : M → ℝ} {a r : ℝ} (har : a < r) (hF : ContMDiff I 𝓘(ℝ, ℝ) ∞ F)
    (hreg : ∀ x : M, F x = r → ¬ IsCriticalPointAt I F x)
    (hflow : ∀ x t, a < F x → a < F x + t → F (flow Y hc t x) = F x + t) :
    letI := manifoldLevelSetChartedSpace I F r hF hreg
    letI := manifoldLevelSetIsManifold I F r hF hreg
    Cₛ^∞⟮𝓘(ℝ, MorseModel m); MorseModel m,
      (TangentSpace 𝓘(ℝ, MorseModel m) : LevelSetSpace F r → Type _)⟯ →
    region F hF.continuous a → TangentBundle I M := by
  let := manifoldLevelSetChartedSpace I F r hF hreg
  let := manifoldLevelSetIsManifold I F r hF hreg
  exact fun Ub x ↦ tangentMap (𝓘(ℝ, ℝ).prod 𝓘(ℝ, MorseModel m)) I
    (fun p : ℝ × LevelSetSpace F r ↦ flow Y hc p.1 p.2.1)
    ((equivTangentBundleProd 𝓘(ℝ, ℝ) ℝ 𝓘(ℝ, MorseModel m) (LevelSetSpace F r)).symm
      (⟨F x.1 - r, 0⟩,
        ⟨⟨proj Y hc F r x.1, proj_level Y hc har hflow x.2⟩,
          Ub ⟨proj Y hc F r x.1, proj_level Y hc har hflow x.2⟩⟩))

/-- The lifted field is smooth on the region. -/
theorem liftTot_smooth (Y : Cₛ^∞⟮I; MorseModel (m + 1), (TangentSpace I : M → Type _)⟯)
    (hc : ∀ x : M, ∃ γ : ℝ → M, γ 0 = x ∧ IsMIntegralCurve γ (fun y : M ↦ Y y))
    {F : M → ℝ} {a r : ℝ} (har : a < r) (hF : ContMDiff I 𝓘(ℝ, ℝ) ∞ F)
    (hreg : ∀ x : M, F x = r → ¬ IsCriticalPointAt I F x)
    (hflow : ∀ x t, a < F x → a < F x + t → F (flow Y hc t x) = F x + t) :
    letI := manifoldLevelSetChartedSpace I F r hF hreg
    letI := manifoldLevelSetIsManifold I F r hF hreg
    ∀ Ub : Cₛ^∞⟮𝓘(ℝ, MorseModel m); MorseModel m,
      (TangentSpace 𝓘(ℝ, MorseModel m) : LevelSetSpace F r → Type _)⟯,
    ContMDiff I I.tangent ∞ (liftTot Y hc har hF hreg hflow Ub) := by
  let := manifoldLevelSetChartedSpace I F r hF hreg
  let := manifoldLevelSetIsManifold I F r hF hreg
  intro Ub
  have hΘ := theta_smooth Y hc F r hF hreg
  have hσ := sigma_smooth Y hc har hF hreg hflow
  have h1 : ContMDiff I (𝓘(ℝ, ℝ).tangent) ∞ (fun x : region F hF.continuous a ↦
      (⟨F x.1 - r, 0⟩ : TangentBundle 𝓘(ℝ, ℝ) ℝ)) := by
    have hz : ContMDiff 𝓘(ℝ, ℝ) (𝓘(ℝ, ℝ).tangent) ∞
        (fun t : ℝ ↦ (⟨t, 0⟩ : TangentBundle 𝓘(ℝ, ℝ) ℝ)) :=
      Bundle.contMDiff_zeroSection ℝ (TangentSpace 𝓘(ℝ, ℝ) : ℝ → Type _)
    exact hz.comp ((hF.comp contMDiff_subtype_val).sub contMDiff_const)
  have h2 : ContMDiff I (𝓘(ℝ, MorseModel m).tangent) ∞ (fun x : region F hF.continuous a ↦
      (⟨⟨proj Y hc F r x.1, proj_level Y hc har hflow x.2⟩,
        Ub ⟨proj Y hc F r x.1, proj_level Y hc har hflow x.2⟩⟩ :
        TangentBundle 𝓘(ℝ, MorseModel m) (LevelSetSpace F r))) :=
    Ub.contMDiff.comp hσ
  exact (hΘ.contMDiff_tangentMap le_rfl).comp
    ((contMDiff_equivTangentBundleProd_symm).comp (h1.prodMk h2))

/-- The base point of the lifted field is the point itself. -/
theorem liftTot_proj (Y : Cₛ^∞⟮I; MorseModel (m + 1), (TangentSpace I : M → Type _)⟯)
    (hc : ∀ x : M, ∃ γ : ℝ → M, γ 0 = x ∧ IsMIntegralCurve γ (fun y : M ↦ Y y))
    {F : M → ℝ} {a r : ℝ} (har : a < r) (hF : ContMDiff I 𝓘(ℝ, ℝ) ∞ F)
    (hreg : ∀ x : M, F x = r → ¬ IsCriticalPointAt I F x)
    (hflow : ∀ x t, a < F x → a < F x + t → F (flow Y hc t x) = F x + t) :
    letI := manifoldLevelSetChartedSpace I F r hF hreg
    letI := manifoldLevelSetIsManifold I F r hF hreg
    ∀ (Ub : Cₛ^∞⟮𝓘(ℝ, MorseModel m); MorseModel m,
      (TangentSpace 𝓘(ℝ, MorseModel m) : LevelSetSpace F r → Type _)⟯)
      (x : region F hF.continuous a),
    (liftTot Y hc har hF hreg hflow Ub x).proj = x.1 := by
  let := manifoldLevelSetChartedSpace I F r hF hreg
  let := manifoldLevelSetIsManifold I F r hF hreg
  intro Ub x
  change flow Y hc (F x.1 - r) (proj Y hc F r x.1) = x.1
  unfold proj
  rw [← flow_add, show r - F x.1 + (F x.1 - r) = 0 by ring, flow_zero]

/-- **The lifted field**, cut off below `a₂` (equal to the transported field above `a₃`). -/
def lift (Y : Cₛ^∞⟮I; MorseModel (m + 1), (TangentSpace I : M → Type _)⟯)
    (hc : ∀ x : M, ∃ γ : ℝ → M, γ 0 = x ∧ IsMIntegralCurve γ (fun y : M ↦ Y y))
    {F : M → ℝ} {a r : ℝ} (har : a < r) (hF : ContMDiff I 𝓘(ℝ, ℝ) ∞ F)
    (hreg : ∀ x : M, F x = r → ¬ IsCriticalPointAt I F x)
    (hflow : ∀ x t, a < F x → a < F x + t → F (flow Y hc t x) = F x + t) (a₂ a₃ : ℝ) :
    letI := manifoldLevelSetChartedSpace I F r hF hreg
    letI := manifoldLevelSetIsManifold I F r hF hreg
    Cₛ^∞⟮𝓘(ℝ, MorseModel m); MorseModel m,
      (TangentSpace 𝓘(ℝ, MorseModel m) : LevelSetSpace F r → Type _)⟯ →
    (x : M) → TangentSpace I x := by
  letI := manifoldLevelSetChartedSpace I F r hF hreg
  letI := manifoldLevelSetIsManifold I F r hF hreg
  exact fun Ub x ↦ if hx : a < F x then
    Roundness.levelCutoff a₂ a₃ (F x) • (liftTot Y hc har hF hreg hflow Ub ⟨x, hx⟩).2 else 0

/-- **The lifted field is smooth.** -/
theorem lift_smooth (Y : Cₛ^∞⟮I; MorseModel (m + 1), (TangentSpace I : M → Type _)⟯)
    (hc : ∀ x : M, ∃ γ : ℝ → M, γ 0 = x ∧ IsMIntegralCurve γ (fun y : M ↦ Y y))
    {F : M → ℝ} {a r : ℝ} (har : a < r) (hF : ContMDiff I 𝓘(ℝ, ℝ) ∞ F)
    (hreg : ∀ x : M, F x = r → ¬ IsCriticalPointAt I F x)
    (hflow : ∀ x t, a < F x → a < F x + t → F (flow Y hc t x) = F x + t)
    {a₂ a₃ : ℝ} (h2 : a < a₂) (h23 : a₂ < a₃) :
    letI := manifoldLevelSetChartedSpace I F r hF hreg
    letI := manifoldLevelSetIsManifold I F r hF hreg
    ∀ Ub : Cₛ^∞⟮𝓘(ℝ, MorseModel m); MorseModel m,
      (TangentSpace 𝓘(ℝ, MorseModel m) : LevelSetSpace F r → Type _)⟯,
    ContMDiff I I.tangent ∞ (fun x : M ↦
      (⟨x, lift Y hc har hF hreg hflow a₂ a₃ Ub x⟩ : TangentBundle I M)) := by
  let := manifoldLevelSetChartedSpace I F r hF hreg
  let := manifoldLevelSetIsManifold I F r hF hreg
  intro Ub x
  by_cases hx : F x < a₂
  · -- below `a₂` the field vanishes near `x`
    have hev : (fun y : M ↦ (⟨y, lift Y hc har hF hreg hflow a₂ a₃ Ub y⟩ : TangentBundle I M))
        =ᶠ[𝓝 x] fun y ↦ (⟨y, 0⟩ : TangentBundle I M) := by
      filter_upwards [(isOpen_lt hF.continuous continuous_const).mem_nhds hx] with y hy
      have hz : lift Y hc har hF hreg hflow a₂ a₃ Ub y = 0 := by
        unfold lift
        split_ifs with h
        · rw [Roundness.levelCutoff_eq_zero h23 hy.le, zero_smul]
        · rfl
      rw [hz]
    exact ((Bundle.contMDiff_zeroSection ℝ (TangentSpace I : M → Type _)) x).congr_of_eventuallyEq
      hev
  · -- in the region the field is the cut-off transported field
    have hxa : a < F x := by linarith [not_lt.mp hx]
    set e := trivializationAt (MorseModel (m + 1)) (TangentSpace I : M → Type _) x with he
    have hxe : x ∈ e.baseSet := FiberBundle.mem_baseSet_trivializationAt' x
    refine (e.contMDiffAt_section_iff hxe).mpr ?_
    set W := region F hF.continuous a with hW
    have hxW : x ∈ W := hxa
    -- the fibre coordinates of the transported field on the region
    have hL := liftTot_smooth Y hc har hF hreg hflow Ub
    have hP := liftTot_proj Y hc har hF hreg hflow Ub
    have hsrc : liftTot Y hc har hF hreg hflow Ub ⟨x, hxW⟩ ∈ e.source := by
      rw [e.mem_source, hP]
      exact hxe
    have hG : ContMDiffAt I 𝓘(ℝ, MorseModel (m + 1)) ∞
        (fun y : W ↦ (e (liftTot Y hc har hF hreg hflow Ub y)).2) ⟨x, hxW⟩ := by
      have he' := (Trivialization.contMDiffOn (IB := I) (n := ∞) e).contMDiffAt
        (e.open_source.mem_nhds hsrc)
      exact contMDiffAt_snd.comp _ (he'.comp _ (hL _))
    have hcut : ContMDiffAt I 𝓘(ℝ, ℝ) ∞
        (fun y : W ↦ Roundness.levelCutoff a₂ a₃ (F y.1)) ⟨x, hxW⟩ :=
      ((Roundness.levelCutoff_contDiff a₂ a₃).comp_contMDiff
        (hF.comp contMDiff_subtype_val)) _
    have hprod := hcut.smul hG
    -- the two expressions agree near `x` in the region
    have heq : (fun y : W ↦ (e ⟨y.1, lift Y hc har hF hreg hflow a₂ a₃ Ub y.1⟩).2) =ᶠ[𝓝 ⟨x, hxW⟩]
        fun y : W ↦ Roundness.levelCutoff a₂ a₃ (F y.1) •
          (e (liftTot Y hc har hF hreg hflow Ub y)).2 := by
      have hopen : IsOpen ((Subtype.val : W → M) ⁻¹' e.baseSet) :=
        e.open_baseSet.preimage continuous_subtype_val
      filter_upwards [hopen.mem_nhds hxe] with y hy
      have hlift : lift Y hc har hF hreg hflow a₂ a₃ Ub y.1 =
          Roundness.levelCutoff a₂ a₃ (F y.1) • (liftTot Y hc har hF hreg hflow Ub y).2 := by
        unfold lift
        rw [dif_pos (show a < F y.1 from y.2)]
      have htot : (⟨y.1, (liftTot Y hc har hF hreg hflow Ub y).2⟩ : TangentBundle I M) =
          liftTot Y hc har hF hreg hflow Ub y :=
        Bundle.TotalSpace.ext (hP y).symm HEq.rfl
      rw [hlift]
      have hlin := (e.linear ℝ hy).map_smul (Roundness.levelCutoff a₂ a₃ (F y.1))
        (liftTot Y hc har hF hreg hflow Ub y).2
      change (e ⟨y.1, Roundness.levelCutoff a₂ a₃ (F y.1) •
        (liftTot Y hc har hF hreg hflow Ub y).2⟩).2 = _
      rw [hlin, htot]
    have hW' : ContMDiffAt I 𝓘(ℝ, MorseModel (m + 1)) ∞
        (fun y : W ↦ (e ⟨y.1, lift Y hc har hF hreg hflow a₂ a₃ Ub y.1⟩).2) ⟨x, hxW⟩ :=
      hprod.congr_of_eventuallyEq heq
    exact (contMDiffAt_subtype_iff (U := W) (x := ⟨x, hxW⟩)).mp hW'

/-- **The transported field is tangent to the levels.** -/
theorem liftTot_tangent (Y : Cₛ^∞⟮I; MorseModel (m + 1), (TangentSpace I : M → Type _)⟯)
    (hc : ∀ x : M, ∃ γ : ℝ → M, γ 0 = x ∧ IsMIntegralCurve γ (fun y : M ↦ Y y))
    {F : M → ℝ} {a r : ℝ} (har : a < r) (hF : ContMDiff I 𝓘(ℝ, ℝ) ∞ F)
    (hreg : ∀ x : M, F x = r → ¬ IsCriticalPointAt I F x)
    (hflow : ∀ x t, a < F x → a < F x + t → F (flow Y hc t x) = F x + t) :
    letI := manifoldLevelSetChartedSpace I F r hF hreg
    letI := manifoldLevelSetIsManifold I F r hF hreg
    ∀ (Ub : Cₛ^∞⟮𝓘(ℝ, MorseModel m); MorseModel m,
      (TangentSpace 𝓘(ℝ, MorseModel m) : LevelSetSpace F r → Type _)⟯)
      (x : region F hF.continuous a),
    mfderiv I 𝓘(ℝ, ℝ) F x.1 (liftTot Y hc har hF hreg hflow Ub x).2 = 0 := by
  let := manifoldLevelSetChartedSpace I F r hF hreg
  let := manifoldLevelSetIsManifold I F r hF hreg
  intro Ub x
  set Θ : ℝ × LevelSetSpace F r → M := fun p ↦ flow Y hc p.1 p.2.1 with hΘdef
  set y₀ : LevelSetSpace F r := ⟨proj Y hc F r x.1, proj_level Y hc har hflow x.2⟩ with hy₀
  set p₀ : ℝ × LevelSetSpace F r := (F x.1 - r, y₀) with hp₀
  have hΘp₀ : Θ p₀ = x.1 := liftTot_proj Y hc har hF hreg hflow Ub x
  have hΘ : ContMDiff (𝓘(ℝ, ℝ).prod 𝓘(ℝ, MorseModel m)) I ∞ Θ := theta_smooth Y hc F r hF hreg
  -- `F ∘ Θ = r + s` near `p₀`
  have hcomp : (F ∘ Θ) =ᶠ[𝓝 p₀] fun p ↦ r + p.1 := by
    have hopen : IsOpen {p : ℝ × LevelSetSpace F r | a < r + p.1} :=
      isOpen_lt continuous_const (continuous_const.add continuous_fst)
    have hmem : p₀ ∈ {p : ℝ × LevelSetSpace F r | a < r + p.1} := by
      change a < r + (F x.1 - r)
      have := x.2
      change a < F x.1 at this
      linarith
    filter_upwards [hopen.mem_nhds hmem] with p hp
    have hpr : F p.2.1 = r := p.2.2
    have h := hflow p.2.1 p.1 (by rw [hpr]; exact har) (by rw [hpr]; exact hp)
    change F (flow Y hc p.1 p.2.1) = r + p.1
    rw [h, hpr]
  -- the derivative of `F ∘ Θ` kills the vertical vectors
  have hFd : MDifferentiableAt I 𝓘(ℝ, ℝ) F (Θ p₀) := hF.mdifferentiableAt (by simp)
  have hΘd : MDifferentiableAt (𝓘(ℝ, ℝ).prod 𝓘(ℝ, MorseModel m)) I Θ p₀ :=
    hΘ.mdifferentiableAt (by simp)
  have hchain := mfderiv_comp p₀ hFd hΘd
  have hlin : mfderiv (𝓘(ℝ, ℝ).prod 𝓘(ℝ, MorseModel m)) 𝓘(ℝ, ℝ) (F ∘ Θ) p₀
      ((0 : ℝ), Ub y₀) = 0 := by
    rw [hcomp.mfderiv_eq]
    have hg : (fun p : ℝ × LevelSetSpace F r ↦ r + p.1) = (fun s : ℝ ↦ r + s) ∘ Prod.fst := rfl
    have hgd : MDifferentiableAt 𝓘(ℝ, ℝ) 𝓘(ℝ, ℝ) (fun s : ℝ ↦ r + s) p₀.1 :=
      (differentiableAt_id.const_add r).mdifferentiableAt
    rw [hg, mfderiv_comp p₀ hgd mdifferentiableAt_fst, mfderiv_fst]
    change mfderiv 𝓘(ℝ, ℝ) 𝓘(ℝ, ℝ) (fun s : ℝ ↦ r + s) p₀.1 0 = 0
    exact map_zero _
  rw [hchain] at hlin
  have hfib : (liftTot Y hc har hF hreg hflow Ub x).2 =
      mfderiv (𝓘(ℝ, ℝ).prod 𝓘(ℝ, MorseModel m)) I Θ p₀ ((0 : ℝ), Ub y₀) := rfl
  rw [hfib]
  have hkey : ∀ z : M, z = Θ p₀ →
      mfderiv I 𝓘(ℝ, ℝ) F z (mfderiv (𝓘(ℝ, ℝ).prod 𝓘(ℝ, MorseModel m)) I Θ p₀ ((0 : ℝ), Ub y₀))
        = mfderiv I 𝓘(ℝ, ℝ) F (Θ p₀)
          (mfderiv (𝓘(ℝ, ℝ).prod 𝓘(ℝ, MorseModel m)) I Θ p₀ ((0 : ℝ), Ub y₀)) := by
    intro z hz
    subst hz
    rfl
  rw [hkey x.1 hΘp₀.symm]
  exact hlin

/-- **The transported field is invariant under the flow.** -/
theorem liftTot_invariant (Y : Cₛ^∞⟮I; MorseModel (m + 1), (TangentSpace I : M → Type _)⟯)
    (hc : ∀ x : M, ∃ γ : ℝ → M, γ 0 = x ∧ IsMIntegralCurve γ (fun y : M ↦ Y y))
    {F : M → ℝ} {a r : ℝ} (har : a < r) (hF : ContMDiff I 𝓘(ℝ, ℝ) ∞ F)
    (hreg : ∀ x : M, F x = r → ¬ IsCriticalPointAt I F x)
    (hflow : ∀ x t, a < F x → a < F x + t → F (flow Y hc t x) = F x + t) :
    letI := manifoldLevelSetChartedSpace I F r hF hreg
    letI := manifoldLevelSetIsManifold I F r hF hreg
    ∀ (Ub : Cₛ^∞⟮𝓘(ℝ, MorseModel m); MorseModel m,
      (TangentSpace 𝓘(ℝ, MorseModel m) : LevelSetSpace F r → Type _)⟯)
      {x : M} (hx : a < F x) {t : ℝ} (ht : a < F x + t),
    (liftTot Y hc har hF hreg hflow Ub ⟨flow Y hc t x,
        show a < F (flow Y hc t x) by rw [hflow x t hx ht]; exact ht⟩).2 =
      mfderiv I I (flow Y hc t) x (liftTot Y hc har hF hreg hflow Ub ⟨x, hx⟩).2 := by
  let := manifoldLevelSetChartedSpace I F r hF hreg
  let := manifoldLevelSetIsManifold I F r hF hreg
  intro Ub x hx t ht
  set Θ : ℝ × LevelSetSpace F r → M := fun p ↦ flow Y hc p.1 p.2.1 with hΘdef
  set y₀ : LevelSetSpace F r := ⟨proj Y hc F r x, proj_level Y hc har hflow hx⟩ with hy₀
  have hΘ : ContMDiff (𝓘(ℝ, ℝ).prod 𝓘(ℝ, MorseModel m)) I ∞ Θ := theta_smooth Y hc F r hF hreg
  let G : ℝ → LevelSetSpace F r → MorseModel (m + 1) := fun s y ↦
    mfderiv (𝓘(ℝ, ℝ).prod 𝓘(ℝ, MorseModel m)) I Θ (s, y) ((0 : ℝ), Ub y)
  -- the left side
  have hFt : F (flow Y hc t x) = F x + t := hflow x t hx ht
  have hσ : (⟨proj Y hc F r (flow Y hc t x),
      proj_level Y hc har hflow (show a < F (flow Y hc t x) by rw [hFt]; exact ht)⟩ :
        LevelSetSpace F r) = y₀ := by
    apply Subtype.ext
    change flow Y hc (r - F (flow Y hc t x)) (flow Y hc t x) = flow Y hc (r - F x) x
    rw [hFt, ← flow_add]
    congr 1
    ring
  have hL : (liftTot Y hc har hF hreg hflow Ub ⟨flow Y hc t x,
      show a < F (flow Y hc t x) by rw [hFt]; exact ht⟩).2 = G (F x - r + t) y₀ := by
    change G (F (flow Y hc t x) - r) ⟨proj Y hc F r (flow Y hc t x), _⟩ = _
    rw [hσ, hFt]
    congr 1
    ring
  -- the right side
  have hR : (liftTot Y hc har hF hreg hflow Ub ⟨x, hx⟩).2 = G (F x - r) y₀ := rfl
  rw [hL, hR]
  have hΘp₀ : Θ (F x - r, y₀) = x := liftTot_proj Y hc har hF hreg hflow Ub ⟨x, hx⟩
  have hshift : (flow Y hc t ∘ Θ) =
      Θ ∘ (Prod.map (fun s : ℝ ↦ s + t) (id : LevelSetSpace F r → LevelSetSpace F r)) := by
    funext p
    change flow Y hc t (flow Y hc p.1 p.2.1) = flow Y hc (p.1 + t) p.2.1
    rw [flow_add]
  have hft : ContMDiff I I ∞ (flow Y hc t) :=
    (flow_smooth Y hc).comp (contMDiff_const.prodMk contMDiff_id)
  set p₀ : ℝ × LevelSetSpace F r := (F x - r, y₀) with hp₀
  set v₀ : TangentSpace (𝓘(ℝ, ℝ).prod 𝓘(ℝ, MorseModel m)) p₀ := ((0 : ℝ), Ub y₀) with hv₀
  -- the derivative of the shift
  have hT : HasMFDerivAt 𝓘(ℝ, ℝ) 𝓘(ℝ, ℝ) (fun s : ℝ ↦ s + t) (F x - r)
      (ContinuousLinearMap.id ℝ ℝ) :=
    hasMFDerivAt_iff_hasFDerivAt.mpr ((hasFDerivAt_id (F x - r)).add_const t)
  have hsh := HasMFDerivAt.prodMap (p := p₀) hT (hasMFDerivAt_id (I := 𝓘(ℝ, MorseModel m)) y₀)
  -- the two derivatives of `Ψ_t ∘ Θ = Θ ∘ shift`
  have h1 : HasMFDerivAt (𝓘(ℝ, ℝ).prod 𝓘(ℝ, MorseModel m)) I (flow Y hc t ∘ Θ) p₀
      ((mfderiv I I (flow Y hc t) (Θ p₀)).comp
        (mfderiv (𝓘(ℝ, ℝ).prod 𝓘(ℝ, MorseModel m)) I Θ p₀)) :=
    ((hft _).mdifferentiableAt (by simp)).hasMFDerivAt.comp p₀
      ((hΘ _).mdifferentiableAt (by simp)).hasMFDerivAt
  have h2 := ((hΘ (Prod.map (fun s : ℝ ↦ s + t)
    (id : LevelSetSpace F r → LevelSetSpace F r) p₀)).mdifferentiableAt (by simp)).hasMFDerivAt.comp
      p₀ hsh
  rw [← hshift] at h2
  have heq := h1.mfderiv.symm.trans h2.mfderiv
  have key := DFunLike.congr_fun heq v₀
  have hid : mfderiv 𝓘(ℝ, MorseModel m) 𝓘(ℝ, MorseModel m) (id : LevelSetSpace F r → LevelSetSpace F r)
      y₀ (Ub y₀) = Ub y₀ := by
    rw [mfderiv_id]
    rfl
  change mfderiv I I (flow Y hc t) (Θ p₀)
      (mfderiv (𝓘(ℝ, ℝ).prod 𝓘(ℝ, MorseModel m)) I Θ p₀ v₀) =
    mfderiv (𝓘(ℝ, ℝ).prod 𝓘(ℝ, MorseModel m)) I Θ (F x - r + t, y₀)
      (mfderiv 𝓘(ℝ, ℝ) 𝓘(ℝ, ℝ) (fun s : ℝ ↦ s + t) (F x - r) 0,
        mfderiv 𝓘(ℝ, MorseModel m) 𝓘(ℝ, MorseModel m) (id : LevelSetSpace F r → LevelSetSpace F r)
          y₀ (Ub y₀)) at key
  rw [map_zero, hid] at key
  have hkey : ∀ z : M, z = Θ p₀ →
      mfderiv I I (flow Y hc t) z (mfderiv (𝓘(ℝ, ℝ).prod 𝓘(ℝ, MorseModel m)) I Θ p₀ v₀) =
        mfderiv I I (flow Y hc t) (Θ p₀)
          (mfderiv (𝓘(ℝ, ℝ).prod 𝓘(ℝ, MorseModel m)) I Θ p₀ v₀) := by
    intro z hz
    subst hz
    rfl
  change mfderiv (𝓘(ℝ, ℝ).prod 𝓘(ℝ, MorseModel m)) I Θ (F x - r + t, y₀) v₀ =
    mfderiv I I (flow Y hc t) x (mfderiv (𝓘(ℝ, ℝ).prod 𝓘(ℝ, MorseModel m)) I Θ p₀ v₀)
  rw [hkey x hΘp₀.symm, key]


/-- The lifted field as a smooth vector field. -/
def liftField (Y : Cₛ^∞⟮I; MorseModel (m + 1), (TangentSpace I : M → Type _)⟯)
    (hc : ∀ x : M, ∃ γ : ℝ → M, γ 0 = x ∧ IsMIntegralCurve γ (fun y : M ↦ Y y))
    {F : M → ℝ} {a r : ℝ} (har : a < r) (hF : ContMDiff I 𝓘(ℝ, ℝ) ∞ F)
    (hreg : ∀ x : M, F x = r → ¬ IsCriticalPointAt I F x)
    (hflow : ∀ x t, a < F x → a < F x + t → F (flow Y hc t x) = F x + t)
    {a₂ a₃ : ℝ} (h2 : a < a₂) (h23 : a₂ < a₃) :
    letI := manifoldLevelSetChartedSpace I F r hF hreg
    letI := manifoldLevelSetIsManifold I F r hF hreg
    Cₛ^∞⟮𝓘(ℝ, MorseModel m); MorseModel m,
      (TangentSpace 𝓘(ℝ, MorseModel m) : LevelSetSpace F r → Type _)⟯ →
    Cₛ^∞⟮I; MorseModel (m + 1), (TangentSpace I : M → Type _)⟯ := by
  letI := manifoldLevelSetChartedSpace I F r hF hreg
  letI := manifoldLevelSetIsManifold I F r hF hreg
  exact fun Ub ↦ ⟨lift Y hc har hF hreg hflow a₂ a₃ Ub,
    lift_smooth Y hc har hF hreg hflow h2 h23 Ub⟩

/-- Above `a₃` the lifted field is the transported field. -/
theorem liftField_apply (Y : Cₛ^∞⟮I; MorseModel (m + 1), (TangentSpace I : M → Type _)⟯)
    (hc : ∀ x : M, ∃ γ : ℝ → M, γ 0 = x ∧ IsMIntegralCurve γ (fun y : M ↦ Y y))
    {F : M → ℝ} {a r : ℝ} (har : a < r) (hF : ContMDiff I 𝓘(ℝ, ℝ) ∞ F)
    (hreg : ∀ x : M, F x = r → ¬ IsCriticalPointAt I F x)
    (hflow : ∀ x t, a < F x → a < F x + t → F (flow Y hc t x) = F x + t)
    {a₂ a₃ : ℝ} (h2 : a < a₂) (h23 : a₂ < a₃) :
    letI := manifoldLevelSetChartedSpace I F r hF hreg
    letI := manifoldLevelSetIsManifold I F r hF hreg
    ∀ (Ub : Cₛ^∞⟮𝓘(ℝ, MorseModel m); MorseModel m,
      (TangentSpace 𝓘(ℝ, MorseModel m) : LevelSetSpace F r → Type _)⟯) {x : M}
      (hx : a₃ ≤ F x),
    liftField Y hc har hF hreg hflow h2 h23 Ub x =
      (liftTot Y hc har hF hreg hflow Ub ⟨x, show a < F x by linarith⟩).2 := by
  let := manifoldLevelSetChartedSpace I F r hF hreg
  let := manifoldLevelSetIsManifold I F r hF hreg
  intro Ub x hx
  change lift Y hc har hF hreg hflow a₂ a₃ Ub x = _
  unfold lift
  rw [dif_pos (show a < F x by linarith), Roundness.levelCutoff_eq_one h23 hx, one_smul]

/-- **The lifted field commutes with the generator above `a₃`.** -/
theorem liftField_bracket (g : SmoothRiemannianMetric I M)
    (Y : Cₛ^∞⟮I; MorseModel (m + 1), (TangentSpace I : M → Type _)⟯)
    (hc : ∀ x : M, ∃ γ : ℝ → M, γ 0 = x ∧ IsMIntegralCurve γ (fun y : M ↦ Y y))
    {F : M → ℝ} {a r : ℝ} (har : a < r) (hF : ContMDiff I 𝓘(ℝ, ℝ) ∞ F)
    (hreg : ∀ x : M, F x = r → ¬ IsCriticalPointAt I F x)
    (hflow : ∀ x t, a < F x → a < F x + t → F (flow Y hc t x) = F x + t)
    {a₂ a₃ : ℝ} (h2 : a < a₂) (h23 : a₂ < a₃) :
    letI := manifoldLevelSetChartedSpace I F r hF hreg
    letI := manifoldLevelSetIsManifold I F r hF hreg
    ∀ (Ub : Cₛ^∞⟮𝓘(ℝ, MorseModel m); MorseModel m,
      (TangentSpace 𝓘(ℝ, MorseModel m) : LevelSetSpace F r → Type _)⟯) {x : M}
      (_hx : a₃ < F x),
    VectorField.mlieBracket I (liftField Y hc har hF hreg hflow h2 h23 Ub) Y x = 0 := by
  let := manifoldLevelSetChartedSpace I F r hF hreg
  let := manifoldLevelSetIsManifold I F r hF hreg
  intro Ub x hx
  have h3a : a < a₃ := h2.trans h23
  refine Interpolation.bracket_eq_zero_of_flow_invariant g Y
    (liftField Y hc har hF hreg hflow h2 h23 Ub) hc x ?_
  have hnear : ∀ᶠ t in 𝓝 (0 : ℝ), a₃ < F x + t := by
    have hc0 : Continuous (fun t : ℝ ↦ F x + t) := continuous_const.add continuous_id
    exact hc0.continuousAt.eventually (isOpen_lt continuous_const continuous_id |>.mem_nhds
      (by simpa using hx))
  filter_upwards [hnear] with t ht
  have hxa : a < F x := h3a.trans hx
  have hta : a < F x + t := h3a.trans ht
  have hFt : F (flow Y hc t x) = F x + t := hflow x t hxa hta
  have hL := liftField_apply Y hc har hF hreg hflow h2 h23 Ub
    (x := flow Y hc t x) (by rw [hFt]; exact ht.le)
  have hR := liftField_apply Y hc har hF hreg hflow h2 h23 Ub (x := x) hx.le
  have hinv := liftTot_invariant Y hc har hF hreg hflow Ub hxa hta
  change liftField Y hc har hF hreg hflow h2 h23 Ub (flow Y hc t x) =
    mfderiv I I (flow Y hc t) x (liftField Y hc har hF hreg hflow h2 h23 Ub x)
  rw [hL, hR]
  exact hinv


/-- **The lifted field is tangent to the levels.** -/
theorem liftField_tangent (Y : Cₛ^∞⟮I; MorseModel (m + 1), (TangentSpace I : M → Type _)⟯)
    (hc : ∀ x : M, ∃ γ : ℝ → M, γ 0 = x ∧ IsMIntegralCurve γ (fun y : M ↦ Y y))
    {F : M → ℝ} {a r : ℝ} (har : a < r) (hF : ContMDiff I 𝓘(ℝ, ℝ) ∞ F)
    (hreg : ∀ x : M, F x = r → ¬ IsCriticalPointAt I F x)
    (hflow : ∀ x t, a < F x → a < F x + t → F (flow Y hc t x) = F x + t)
    {a₂ a₃ : ℝ} (h2 : a < a₂) (h23 : a₂ < a₃) :
    letI := manifoldLevelSetChartedSpace I F r hF hreg
    letI := manifoldLevelSetIsManifold I F r hF hreg
    ∀ (Ub : Cₛ^∞⟮𝓘(ℝ, MorseModel m); MorseModel m,
      (TangentSpace 𝓘(ℝ, MorseModel m) : LevelSetSpace F r → Type _)⟯) (x : M),
    mfderiv I 𝓘(ℝ, ℝ) F x (liftField Y hc har hF hreg hflow h2 h23 Ub x) = 0 := by
  let := manifoldLevelSetChartedSpace I F r hF hreg
  let := manifoldLevelSetIsManifold I F r hF hreg
  intro Ub x
  change mfderiv I 𝓘(ℝ, ℝ) F x (lift Y hc har hF hreg hflow a₂ a₃ Ub x) = 0
  unfold lift
  split_ifs with hx
  · rw [map_smul, liftTot_tangent Y hc har hF hreg hflow Ub ⟨x, hx⟩, smul_zero]
  · exact map_zero _

end BryantVerification.LevelLift
