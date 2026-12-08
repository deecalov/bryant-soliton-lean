import BryantUpstreamAdapter.Metric
import BryantUpstreamAdapter.Hessian
import BryantVerification.RadialOrdinarySoliton

noncomputable section
open Bundle Manifold
open scoped Manifold ContDiff Bundle

namespace BryantVerification.UpstreamAdapter

open DifferentialGeometry
open DifferentialGeometry.Geometry.Operator
open DifferentialGeometry.Geometry.Curvature
open BryantVerification.GlobalRadialChart

set_option backward.isDefEq.respectTransparency false

attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace
variable {N : ℕ} {M : Type*} [TopologicalSpace M] [ChartedSpace (Model N) M]
  [IsManifold (model N) ∞ M] [T2Space M]
  [RiemannianBundle (fun p : M => TangentSpace (model N) p)]
  [IsContMDiffRiemannianBundle (model N) ∞ (Model N)
    (fun p : M => TangentSpace (model N) p)]

omit [T2Space M] in
theorem coordinateMetric_pullback
    (Φ : Model N ≃ₘ⟮model N, model N⟯ M) :
    coordinateMetric (DifferentialGeometry.Diffeomorph.pullbackMetricCross
      (smoothMetric (N := N) (M := M)) Φ) = normalPullbackMetric Φ := by
  funext x
  ext i j
  simp only [coordinateMetric, DifferentialGeometry.Diffeomorph.pullbackMetricCross_inner,
    smoothMetric_inner, normalPullbackMetric, normalDifferential]
  rfl

omit [IsManifold (model N) ∞ M] [T2Space M]
  [RiemannianBundle (fun p : M => TangentSpace (model N) p)]
  [IsContMDiffRiemannianBundle (model N) ∞ (Model N)
    (fun p : M => TangentSpace (model N) p)] in
theorem diffeomorph_normalDifferential_injective
    (Φ : Model N ≃ₘ⟮model N, model N⟯ M) (x : Model N) :
    Function.Injective (normalDifferential Φ x) := by
  let e := Φ.mfderivToContinuousLinearEquiv (by simp) x
  have he (v : Model N) : e v = normalDifferential Φ x v := by
    exact congrArg
      (fun L : TangentSpace (model N) x →L[ℝ] TangentSpace (model N) (Φ x) => L v)
      (Diffeomorph.mfderivToContinuousLinearEquiv_coe (Φ := Φ) (x := x) (by simp))
  intro v w h
  apply e.injective
  rw [he, he]
  exact h

/-- Actual ambient Ricci in the normal frame, with the coefficient identification proved. -/
theorem ricciTensor_normalCoordinates
    (Φ : Model N ≃ₘ⟮model N, model N⟯ M) (x : Model N) (i j : Fin N) :
    ricciTensor (smoothMetric (N := N) (M := M)) (Φ x)
      (normalDifferential Φ x (Pi.single i 1)) (normalDifferential Φ x (Pi.single j 1)) =
      ricci (normalPullbackMetric Φ) (fun y => (normalPullbackMetric Φ y)⁻¹) x i j := by
  have h := ricciTensor_coordinate (DifferentialGeometry.Diffeomorph.pullbackMetricCross
    (smoothMetric (N := N) (M := M)) Φ) x i j
  rw [ricciTensor_pullbackCross, coordinateMetric_pullback] at h
  exact h

/-- Actual ambient covariant Hessian in the normal frame. -/
theorem hessFun_normalCoordinates
    (Φ : Model N ≃ₘ⟮model N, model N⟯ M) (f : C^∞⟮model N, M; ℝ⟯)
    (x : Model N) (i j : Fin N) :
    hessFun (smoothMetric (N := N) (M := M)) f (Φ x)
      (normalDifferential Φ x (Pi.single i 1)) (normalDifferential Φ x (Pi.single j 1)) =
      hess (normalPullbackMetric Φ) (fun y => (normalPullbackMetric Φ y)⁻¹)
        (fun y => f (Φ y)) x i j := by
  have h := hessFun_coordinate (DifferentialGeometry.Diffeomorph.pullbackMetricCross
    (smoothMetric (N := N) (M := M)) Φ) (f.comp Φ.toContMDiffMap) x i j
  rw [hessFun_pullbackCross, coordinateMetric_pullback] at h
  exact h

/-- Internal chart adapter; the public rotational theorem constructs this chart from R11. -/
theorem ordinary_steady_with_global_chart {f : M → ℝ}
    (hsol : IsSteadyGradientRicciSoliton (N := N) f)
    (Φ : Model N ≃ₘ⟮model N, model N⟯ M) :
    DifferentialGeometry.Geometry.gradientRicciSoliton
      (smoothMetric (N := N) (M := M)) ⟨f, hsol.smooth⟩ 0 := by
  let g := smoothMetric (N := N) (M := M)
  let F : C^∞⟮model N, M; ℝ⟯ := ⟨f, hsol.smooth⟩
  let gp := DifferentialGeometry.Diffeomorph.pullbackMetricCross g Φ
  let fp := F.comp Φ.toContMDiffMap
  have hcoord (x : Model N) (i j : Fin N) :
      ricci (coordinateMetric gp) (fun y => (coordinateMetric gp y)⁻¹) x i j +
      hess (coordinateMetric gp) (fun y => (coordinateMetric gp y)⁻¹) fp x i j = 0 := by
    change ricci (coordinateMetric (DifferentialGeometry.Diffeomorph.pullbackMetricCross
        (smoothMetric (N := N) (M := M)) Φ))
        (fun y => (coordinateMetric (DifferentialGeometry.Diffeomorph.pullbackMetricCross
          (smoothMetric (N := N) (M := M)) Φ) y)⁻¹) x i j +
      hess (coordinateMetric (DifferentialGeometry.Diffeomorph.pullbackMetricCross
        (smoothMetric (N := N) (M := M)) Φ))
        (fun y => (coordinateMetric (DifferentialGeometry.Diffeomorph.pullbackMetricCross
          (smoothMetric (N := N) (M := M)) Φ) y)⁻¹) (fun y => f (Φ y)) x i j = 0
    rw [coordinateMetric_pullback]
    exact hsol.normal_pullback Φ.contMDiff (diffeomorph_normalDifferential_injective Φ x) i j
  have hs := coordinate_steady_to_intrinsic gp fp hcoord
  intro y v w
  have hsurj : Function.Surjective (Φ : Model N → M) := Φ.surjective
  obtain ⟨x, rfl⟩ := hsurj y
  let e := Φ.mfderivToContinuousLinearEquiv (by simp) x
  let v₀ := e.symm v
  let w₀ := e.symm w
  have he (z : TangentSpace (model N) x) : e z = mfderiv (model N) (model N) Φ x z := by
    exact congrArg
      (fun L : TangentSpace (model N) x →L[ℝ] TangentSpace (model N) (Φ x) => L z)
      (Diffeomorph.mfderivToContinuousLinearEquiv_coe (Φ := Φ) (x := x) (by simp))
  have hv : mfderiv (model N) (model N) Φ x v₀ = v := by
    rw [← he]
    exact e.apply_symm_apply v
  have hw : mfderiv (model N) (model N) Φ x w₀ = w := by
    rw [← he]
    exact e.apply_symm_apply w
  have h := hs x v₀ w₀
  change ricciTensor gp x v₀ w₀ + hessFun gp fp x v₀ w₀ = (0 / 2 : ℝ) * gp.inner x v₀ w₀ at h
  dsimp only [gp, fp] at h
  rw [ricciTensor_pullbackCross, hessFun_pullbackCross,
    DifferentialGeometry.Diffeomorph.pullbackMetricCross_inner] at h
  simpa only [g, F, hv, hw, zero_div, zero_mul] using h

end BryantVerification.UpstreamAdapter
