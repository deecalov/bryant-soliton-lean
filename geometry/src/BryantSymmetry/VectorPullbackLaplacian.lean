import BryantSymmetry.VectorPullbackGeometry
import DifferentialGeometry.Geometry.Connection.Laplacian.VectorBundleTrace
import DifferentialGeometry.Geometry.Curvature.RicciPullback

noncomputable section
open Bundle Manifold
open scoped Manifold ContDiff BigOperators
namespace BryantVerification.VectorTransport
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Connection
open DifferentialGeometry.Geometry.Curvature

set_option maxHeartbeats 2000000
set_option backward.isDefEq.respectTransparency false
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace
variable {E F : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]
  [FiniteDimensional ℝ E] [CompleteSpace E]
  [NormedAddCommGroup F] [NormedSpace ℝ F] [FiniteDimensional ℝ F] [CompleteSpace F]
  {H G : Type*} [TopologicalSpace H] [TopologicalSpace G]
  {I : ModelWithCorners ℝ E H} {J : ModelWithCorners ℝ F G}
  {M N : Type*} [TopologicalSpace M] [ChartedSpace H M] [IsManifold I ∞ M] [T2Space M]
  [TopologicalSpace N] [ChartedSpace G N] [IsManifold J ∞ N] [T2Space N]

private local instance : ∀ x : M, NormedAddCommGroup (TangentSpace I x) :=
  fun _ => inferInstanceAs (NormedAddCommGroup E)
private local instance : ∀ x : M, NormedSpace ℝ (TangentSpace I x) :=
  fun _ => inferInstanceAs (NormedSpace ℝ E)
private local instance : ∀ x : N, NormedAddCommGroup (TangentSpace J x) :=
  fun _ => inferInstanceAs (NormedAddCommGroup F)
private local instance : ∀ x : N, NormedSpace ℝ (TangentSpace J x) :=
  fun _ => inferInstanceAs (NormedSpace ℝ F)

def covariantAlong (g : SmoothRiemannianMetric I M) (V Y : VectorSection I M) :
    VectorSection I M :=
  ⟨fun x => LeviCivita g V x (Y x), by
    have hc : CovariantDerivative.ContMDiffCovariantDerivative (LeviCivita g) ∞ := by
      simpa [LeviCivita] using leviCivitaConnectionOfMetric_contMDiffCovariantDerivative g
    intro x
    exact (hc.contMDiffAt (m := ⊤) (V.contMDiff x) (by simp)).clm_bundle_apply (Y.contMDiff x)⟩

theorem pullbackVector_covariantAlong (g : SmoothRiemannianMetric J N)
    (Φ : M ≃ₘ⟮I,J⟯ N) (V Y : VectorSection J N) :
    covariantAlong (Diffeomorph.pullbackMetricCross g Φ) (pullbackVector Φ V) (pullbackVector Φ Y)=
      pullbackVector Φ (covariantAlong g V Y) := by
  ext x
  apply (Φ.mfderivToContinuousLinearEquiv (by simp : (∞ : WithTop ℕ∞)≠0) x).injective
  change mfderiv I J Φ x (LeviCivita (Diffeomorph.pullbackMetricCross g Φ)
      (pullbackVector Φ V) x (pullbackVector Φ Y x))=
    mfderiv I J Φ x (pullbackVector Φ (covariantAlong g V Y) x)
  rw [pullbackVector_covariance,pullbackVector_transport,pullbackVector_transport]
  rfl

/-- The actual rough Laplacian commutes with inverse-differential pullback.
The spatial map, all derivatives and all trace/frame correction terms are real. -/
theorem pullbackVector_roughLaplacian [NeZero (Module.finrank ℝ F)]
    (g : SmoothRiemannianMetric J N) (Φ : M ≃ₘ⟮I,J⟯ N)
    (V : VectorSection J N) (x : M) :
    mfderiv I J Φ x (rawBundleConnLap (Diffeomorph.pullbackMetricCross g Φ)
      (LeviCivita (Diffeomorph.pullbackMetricCross g Φ)) (pullbackVector Φ V) x)=
      rawBundleConnLap g (LeviCivita g) V (Φ x) := by
  classical
  let q := Diffeomorph.pullbackMetricCross g Φ
  have hdim : Module.finrank ℝ E=Module.finrank ℝ F :=
    (Φ.mfderivToContinuousLinearEquiv (by simp : (∞ : WithTop ℕ∞)≠0) x).toLinearEquiv.finrank_eq
  let τ : Fin (Module.finrank ℝ E) ≃ Fin (Module.finrank ℝ F) := finCongr hdim
  let Y (i : Fin (Module.finrank ℝ E)) : VectorSection J N :=
    ⟨smoothOrthoFrame g (Φ x) (τ i),smoothOrthoFrame_smooth g (Φ x) (τ i)⟩
  let X (i : Fin (Module.finrank ℝ E)) := pullbackVector Φ (Y i)
  have horth (i j) : q.inner x (X i x) (X j x)=if i=j then (1:ℝ) else 0 := by
    rw [pullbackVector_inner]
    simpa only [Y,ContMDiffSection.coeFn_mk,Equiv.apply_eq_iff_eq] using
      smoothOrthoFrame_orthonormal_at_center g (Φ x) (τ i) (τ j)
  have hcov : CovariantDerivative.ContMDiffCovariantDerivative (LeviCivita q) ∞ := by
    simpa [LeviCivita] using leviCivitaConnectionOfMetric_contMDiffCovariantDerivative q
  have hlap := rawBundleConnLap_eq_sum_covariantDerivative_of_orthonormal_of_contMDiffAt
    q (LeviCivita q) hcov (σ := fun y => pullbackVector Φ V y)
    ((pullbackVector Φ V).contMDiff.contMDiffAt.of_le (by decide : (2:ℕ∞ω)≤∞))
    (fun i y => X i y) horth
    (fun i => (X i).contMDiff.mdifferentiableAt (by simp))
  rw [hlap,map_sum]
  have hterm (i : Fin (Module.finrank ℝ E)) :
      mfderiv I J Φ x (LeviCivita q (fun y => LeviCivita q (pullbackVector Φ V) y (X i y)) x (X i x)-
        LeviCivita q (pullbackVector Φ V) x (LeviCivita q (X i) x (X i x)))=
      LeviCivita g (fun y => LeviCivita g V y (Y i y)) (Φ x) (Y i (Φ x))-
        LeviCivita g V (Φ x) (LeviCivita g (Y i) (Φ x) (Y i (Φ x))) := by
    change mfderiv I J Φ x (LeviCivita q (covariantAlong q (pullbackVector Φ V) (X i)) x (X i x)-
      LeviCivita q (pullbackVector Φ V) x (LeviCivita q (X i) x (X i x)))=_
    have he := pullbackVector_covariantAlong g Φ V (Y i)
    rw [he,map_sub,pullbackVector_covariance,pullbackVector_transport,
      pullbackVector_covariance,pullbackVector_covariance,pullbackVector_transport]
    rfl
  simp_rw [hterm]
  unfold rawBundleConnLap covApply
  simpa only [Y,ContMDiffSection.coeFn_mk] using
    (τ.sum_comp (fun j => LeviCivita g (fun y => LeviCivita g V y (smoothOrthoFrame g (Φ x) j y))
      (Φ x) (smoothOrthoFrame g (Φ x) j (Φ x))-
        LeviCivita g V (Φ x) (LeviCivita g (smoothOrthoFrame g (Φ x) j) (Φ x)
          (smoothOrthoFrame g (Φ x) j (Φ x)))))

end BryantVerification.VectorTransport
