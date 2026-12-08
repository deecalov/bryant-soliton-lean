import Mathlib.Geometry.Manifold.MFDeriv.Atlas
import Mathlib.Geometry.Manifold.ContMDiff.Atlas
import Mathlib.Geometry.Manifold.LocalDiffeomorph
import Mathlib.Analysis.Calculus.InverseFunctionTheorem.ContDiff
import Mathlib.Topology.Algebra.Module.FiniteDimension

/-! # The inverse function theorem in the normal-manifold setting

The model has no boundary.  The inverse function theorem is applied in a
local chart; no global chart on the target manifold is assumed.
-/

namespace BryantVerification
namespace GlobalRadialChart

open Set Function Manifold
open scoped Topology ContDiff

set_option backward.isDefEq.respectTransparency false

variable {E M : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]
  [FiniteDimensional ℝ E] [CompleteSpace E]
  [TopologicalSpace M] [ChartedSpace E M] [IsManifold 𝓘(ℝ, E) ∞ M]

/-- The intrinsic differential in the preferred tangent-space identifications
with the model.  The explicit model type avoids giving tangent spaces a
second normed-space structure. -/
noncomputable def normalDifferential (f : E → M) (a : E) : E →L[ℝ] E :=
  mfderiv 𝓘(ℝ, E) 𝓘(ℝ, E) f a

omit [FiniteDimensional ℝ E] [CompleteSpace E] in
theorem coordinate_hasFDerivAt {f : E → M}
    (hf : ContMDiff 𝓘(ℝ, E) 𝓘(ℝ, E) ∞ f) (a : E) :
    HasFDerivAt (fun x => extChartAt 𝓘(ℝ, E) (f a) (f x))
      (normalDifferential f a) a := by
  have hc := (contMDiffAt_extChartAt (I := 𝓘(ℝ, E)) (x := f a) (n := ∞))
  have hd := (hc.mdifferentiableAt (by simp)).hasMFDerivAt.comp a
    ((hf.mdifferentiable (by simp)) a).hasMFDerivAt
  apply (hasMFDerivAt_iff_hasFDerivAt (𝕜 := ℝ) (E := E) (E' := E)).mp
  apply hd.congr_mfderiv
  ext v
  simp only [mfderiv_extChartAt_self, ContinuousLinearMap.comp_apply,
    normalDifferential]
  rfl

omit [FiniteDimensional ℝ E] [CompleteSpace E] [IsManifold 𝓘(ℝ, E) ∞ M] in
theorem coordinate_contDiffAt {f : E → M}
    (hf : ContMDiff 𝓘(ℝ, E) 𝓘(ℝ, E) ∞ f) (a : E) :
    ContDiffAt ℝ ∞ (fun x => extChartAt 𝓘(ℝ, E) (f a) (f x)) a :=
  ((contMDiffAt_extChartAt (I := 𝓘(ℝ, E)) (x := f a) (n := ∞)).comp a (hf a)).contDiffAt

theorem localHomeomorph_of_smooth_bijective_differential {f : E → M}
    (hf : ContMDiff 𝓘(ℝ, E) 𝓘(ℝ, E) ∞ f)
    (hd : ∀ a, Bijective (normalDifferential f a)) : IsLocalHomeomorph f := by
  rw [isLocalHomeomorph_iff_isLocalHomeomorphOn_univ]
  apply IsLocalHomeomorphOn.mk
  intro a _
  let D : E ≃L[ℝ] E :=
    (LinearEquiv.ofBijective (normalDifferential f a).toLinearMap (hd a)).toContinuousLinearEquiv
  let F := fun x => extChartAt 𝓘(ℝ, E) (f a) (f x)
  have hFD : HasFDerivAt F (D : E →L[ℝ] E) a := coordinate_hasFDerivAt hf a
  let eF := (coordinate_contDiffAt hf a).toOpenPartialHomeomorph F hFD (by simp)
  let ch := chartAt E (f a)
  let e := (eF.restr (f ⁻¹' ch.source)).trans ch.symm
  have ha : a ∈ eF.source := (coordinate_contDiffAt hf a).mem_toOpenPartialHomeomorph_source hFD (by simp)
  have hac : f a ∈ ch.source := mem_chart_source E (f a)
  refine ⟨e, ?_, ?_⟩
  · refine ⟨⟨ha, ?_⟩, ?_⟩
    · exact mem_interior_iff_mem_nhds.mpr
        (hf.continuous.continuousAt.preimage_mem_nhds (ch.open_source.mem_nhds hac))
    · exact ch.map_source hac
  · intro x hx
    have hxc : f x ∈ ch.source :=
      (show x ∈ f ⁻¹' ch.source from interior_subset hx.1.2)
    exact (ch.left_inv hxc).symm

theorem smooth_inverse_of_regular_homeomorph (H : E ≃ₜ M)
    (hf : ContMDiff 𝓘(ℝ, E) 𝓘(ℝ, E) ∞ H)
    (hd : ∀ a, Bijective (normalDifferential H a)) :
    ContMDiff 𝓘(ℝ, E) 𝓘(ℝ, E) ∞ H.symm := by
  intro p
  let a := H.symm p
  let D : E ≃L[ℝ] E :=
    (LinearEquiv.ofBijective (normalDifferential H a).toLinearMap (hd a)).toContinuousLinearEquiv
  let F := fun x => extChartAt 𝓘(ℝ, E) (H a) (H x)
  have hFD : HasFDerivAt F (D : E →L[ℝ] E) a := coordinate_hasFDerivAt hf a
  have hFC := coordinate_contDiffAt hf a
  let eF := hFC.toOpenPartialHomeomorph F hFD (by simp)
  let G := hFC.localInverse hFD (by simp)
  have hGa : ContDiffAt ℝ ∞ G (F a) := hFC.to_localInverse hFD (by simp)
  have hHa : H a = p := H.apply_symm_apply p
  have hG : ContDiffAt ℝ ∞ G (extChartAt 𝓘(ℝ, E) (H a) p) := by
    simpa only [F, hHa] using hGa
  have hchart : ContMDiffAt 𝓘(ℝ, E) 𝓘(ℝ, E) ∞ (extChartAt 𝓘(ℝ, E) (H a)) p := by
    rw [hHa]
    exact contMDiffAt_extChartAt
  apply (hG.contMDiffAt.comp p hchart).congr_of_eventuallyEq
  have ha : a ∈ eF.source := hFC.mem_toOpenPartialHomeomorph_source hFD (by simp)
  filter_upwards [H.symm.continuous.continuousAt.preimage_mem_nhds (eF.open_source.mem_nhds ha)] with q hq
  have he := eF.left_inv hq
  change G (F (H.symm q)) = H.symm q at he
  simpa only [F, H.apply_symm_apply, Function.comp_apply] using he.symm

noncomputable def diffeomorphOfRegularHomeomorph (H : E ≃ₜ M)
    (hf : ContMDiff 𝓘(ℝ, E) 𝓘(ℝ, E) ∞ H)
    (hd : ∀ a, Bijective (normalDifferential H a)) :
    E ≃ₘ⟮𝓘(ℝ, E), 𝓘(ℝ, E)⟯ M where
  toEquiv := H.toEquiv
  contMDiff_toFun := hf
  contMDiff_invFun := smooth_inverse_of_regular_homeomorph H hf hd

end GlobalRadialChart
end BryantVerification
