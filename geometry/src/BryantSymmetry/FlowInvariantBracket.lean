import BryantSymmetry.TensorAlongCurve
import DifferentialGeometry.Geometry.Connection.Flow

/-!
# Fields invariant under a flow commute with its generator

If a smooth vector field `U` is invariant under the flow `Φ_t` of a complete smooth vector
field `Y` along the orbit of a point `x` (`U(Φ_t x) = dΦ_t(U(x))` for `t` near `0`), then
`[U, Y](x) = 0`.  Indeed, along the orbit `c(t) = Φ_t(x)` the covariant derivative of
`U ∘ c` is `∇_{c'} U = ∇_Y U` (chain rule), the covariant derivative of `t ↦ dΦ_t(U(x))` is
`∇_{dΦ_t U(x)} Y` (library `covDerivAlong_mfderiv_curveAt`), so at `t = 0` the two coincide:
`∇_Y U = ∇_U Y`, and `[U, Y] = ∇_U Y - ∇_Y U = 0` (torsion freeness).

This is how the fields `U_a` of Section 3 of
[Brendle, arXiv 1202.1264](https://arxiv.org/abs/1202.1264), transported from a level by the flow
of `X / |X|²`, satisfy `[U_a, X / |X|²] = 0` and hence equation (13).
-/

noncomputable section
open Bundle Manifold Set Filter
open scoped Manifold ContDiff Topology
set_option backward.isDefEq.respectTransparency false
set_option maxHeartbeats 1600000

namespace BryantVerification.Interpolation
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Connection
open DifferentialGeometry.Analysis.ODE
open DifferentialGeometry.Geometry.Riemannian.CovariantDerivativeAlong
open DifferentialGeometry.Geometry.Riemannian.Variation
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace

variable {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E] [FiniteDimensional ℝ E]
  {H : Type*} [TopologicalSpace H] {I : ModelWithCorners ℝ E H} [I.Boundaryless]
  {M : Type*} [TopologicalSpace M] [ChartedSpace H M] [IsManifold I ∞ M] [T2Space M]

/-- **A field invariant under the flow of `Y` along an orbit commutes with `Y` there.** -/
theorem bracket_eq_zero_of_flow_invariant (g : SmoothRiemannianMetric I M)
    (Y U : Cₛ^∞⟮I; E, (TangentSpace I : M → Type _)⟯)
    (hc : ∀ x : M, ∃ γ : ℝ → M, γ 0 = x ∧ IsMIntegralCurve γ (fun y : M ↦ Y y)) (x : M)
    (hinv : ∀ᶠ t in 𝓝 (0 : ℝ), U (curveAt (fun y : M ↦ Y y) hc x t) =
      mfderiv I I (fun y ↦ curveAt (fun z : M ↦ Y z) hc y t) x (U x)) :
    VectorField.mlieBracket I U Y x = 0 := by
  set c : ℝ → M := fun s ↦ curveAt (fun y : M ↦ Y y) hc x s with hcdef
  have hflow : ContMDiff (𝓘(ℝ, ℝ).prod I) I ∞
      (fun p : ℝ × M ↦ curveAt (fun y : M ↦ Y y) hc p.2 p.1) :=
    contMDiff_curveAt (I := I) (fun y : M ↦ Y y) Y.contMDiff hc
  have hcs : ContMDiff 𝓘(ℝ, ℝ) I ∞ c := by
    have hin : ContMDiff 𝓘(ℝ, ℝ) (𝓘(ℝ, ℝ).prod I) ∞ (fun s : ℝ ↦ (s, x)) :=
      contMDiff_id.prodMk contMDiff_const
    simpa only [Function.comp_def] using hflow.comp hin
  have hc0 : c 0 = x := curveAt_zero (fun y : M ↦ Y y) hc x
  -- the covariant derivative of the transported vector
  have h1 := covDerivAlong_mfderiv_curveAt g Y hc x (U x) 0
  -- the covariant derivative of `U` along the orbit
  have h2 := covDerivAlong_eq_leviCivita_of_eventuallyEq (I := I) g c 0
    ((hcs.contMDiffAt).of_le (by decide)) (X := fun y : M ↦ U y)
    (U.contMDiff.mdifferentiableAt (by simp)) (V := fun s ↦ U (c s)) EventuallyEq.rfl
  have h3 : covDerivAlong (I := I) g c (fun s ↦ U (c s)) 0 =
      covDerivAlong (I := I) g c
        (fun s ↦ mfderiv I I (fun y ↦ curveAt (fun z : M ↦ Y z) hc y s) x (U x)) 0 :=
    covDerivAlong_congr_of_eventuallyEq g c hinv
  rw [h2, h1] at h3
  -- the velocity of the orbit and the initial differential
  have hvel : mfderiv 𝓘(ℝ, ℝ) I c 0 (1 : ℝ) = Y (c 0) := by
    have hint := curveAt_integralCurve (fun y : M ↦ Y y) hc x
    rw [(hint 0).mfderiv]
    exact one_smul ℝ _
  have hid : (fun y ↦ curveAt (fun z : M ↦ Y z) hc y 0) = id := by
    funext y
    exact curveAt_zero (fun z : M ↦ Y z) hc y
  have hd0 : mfderiv I I (fun y ↦ curveAt (fun z : M ↦ Y z) hc y 0) x (U x) = U x := by
    rw [hid, mfderiv_id]
    rfl
  rw [hvel, hd0] at h3
  -- `∇_Y U = ∇_U Y` at `x`
  have hkey : ∀ z : M, z = x →
      (LeviCivita (I := I) g).toFun (fun y : M ↦ U y) z (Y z) =
        (LeviCivita (I := I) g).toFun (fun y : M ↦ Y y) z (U x) →
      VectorField.mlieBracket I U Y x = 0 := by
    intro z hz h
    subst hz
    have ht := (CovariantDerivative.torsion_eq_zero_iff (LeviCivita g)).mp
      (LeviCivita_torsion_eq_zero g) (x := z) U.mdifferentiableAt Y.mdifferentiableAt
    rw [← ht]
    change (LeviCivita (I := I) g).toFun (fun y : M ↦ Y y) z (U z) -
      (LeviCivita (I := I) g).toFun (fun y : M ↦ U y) z (Y z) = 0
    rw [h, sub_self]
  exact hkey (c 0) hc0 h3

omit [I.Boundaryless] [T2Space M] in
/-- **The bracket with a rescaled generator** (equation (13) of the paper): if `X = d Y` near
`x` with `d(x) ≠ 0` and `[U, Y](x) = 0`, then `[U, X](x) = (dd(U) / d) X(x)`. -/
theorem bracket_parallel_of_commute (U X Y : (y : M) → TangentSpace I y) (d : M → ℝ) (x : M)
    (hd : MDifferentiableAt I 𝓘(ℝ, ℝ) d x)
    (hY : MDifferentiableAt I I.tangent (fun y ↦ (⟨y, Y y⟩ : TangentBundle I M)) x)
    (hXY : X =ᶠ[𝓝 x] fun y ↦ d y • Y y) (hdx : d x ≠ 0)
    (hcomm : VectorField.mlieBracket I U Y x = 0) :
    VectorField.mlieBracket I U X x = (mvfderiv (I := I) d x (U x) / d x) • X x := by
  have : CompleteSpace E := FiniteDimensional.complete ℝ E
  rw [Filter.EventuallyEq.mlieBracket_vectorField_eq (EventuallyEq.refl _ U) hXY]
  have h := VectorField.mlieBracket_smul_right (V := U) hd hY
  change VectorField.mlieBracket I U (fun y ↦ d y • Y y) x = _ at h
  rw [h, hcomm, smul_zero, add_zero, hXY.self_of_nhds, smul_smul]
  congr 1
  field_simp

end BryantVerification.Interpolation
