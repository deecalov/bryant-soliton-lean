import BryantSymmetry.SublevelSmoothExtension

/-! Locality of the drift operator, including sections which are smooth only
on an open set. -/
noncomputable section
set_option autoImplicit false
set_option backward.isDefEq.respectTransparency false
open Bundle Manifold Set Filter
open scoped Manifold ContDiff Topology

namespace BryantVerification.VectorTransport
open DifferentialGeometry DifferentialGeometry.Geometry.Connection
open DifferentialGeometry.Geometry.Curvature DifferentialGeometry.Geometry.Operator
open BryantVerification.UpstreamAdapter BryantVerification.Symmetry BryantVerification.Killing
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace
set_option maxHeartbeats 1000000

variable {M : Type*} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M]

/-- The same differential expression as `vectorDrift`, on an unbundled section. -/
def localVectorDrift (g : SmoothRiemannianMetric (model 3) M)
    (f : C^∞⟮model 3, M; ℝ⟯) (W : ∀ x : M, TangentSpace (model 3) x) (x : M) :=
  rawBundleConnLap g (LeviCivita g) W x +
    (LeviCivita g) W x (gradFun g (paperPotential f) x)

/-- Equality of germs of twice differentiable sections preserves the connection Laplacian. -/
theorem local_roughLap_congr (g : SmoothRiemannianMetric (model 3) M)
    {V W : ∀ x : M, TangentSpace (model 3) x} {x : M}
    (hV : ContMDiffAt (model 3) (model 3).tangent 2 (T% V) x)
    (hW : ContMDiffAt (model 3) (model 3).tangent 2 (T% W) x)
    (he : ∀ᶠ y in 𝓝 x, V y = W y) :
    rawBundleConnLap g (LeviCivita g) V x = rawBundleConnLap g (LeviCivita g) W x := by
  have hcov : CovariantDerivative.ContMDiffCovariantDerivative (LeviCivita g) ∞ := by
    simpa [LeviCivita] using leviCivitaConnectionOfMetric_contMDiffCovariantDerivative g
  have hfirst := (LeviCivita g).isCovariantDerivativeOnUniv.congr_of_eventuallyEq
    (hV.mdifferentiableAt (by decide)) (hW.mdifferentiableAt (by decide)) Filter.univ_mem he
  have hnear : ∀ᶠ y in 𝓝 x, (LeviCivita g) V y = (LeviCivita g) W y := by
    filter_upwards [(contMDiffAt_iff_contMDiffAt_nhds (by decide)).mp hV,
      (contMDiffAt_iff_contMDiffAt_nhds (by decide)).mp hW,
      eventually_eventually_nhds.mpr he] with y hyV hyW hy
    exact (LeviCivita g).isCovariantDerivativeOnUniv.congr_of_eventuallyEq
      (hyV.mdifferentiableAt (by decide)) (hyW.mdifferentiableAt (by decide)) Filter.univ_mem hy
  unfold rawBundleConnLap
  apply Finset.sum_congr rfl
  intro i _
  let _ : NeZero (Module.finrank ℝ (Model 3)) := ⟨by simp [Model]⟩
  let Y := smoothOrthoFrame g x i
  have hY : ContMDiff (model 3) (model 3).tangent ∞ (T% Y) := smoothOrthoFrame_smooth g x i
  have hDV : MDifferentiableAt (model 3) (model 3).tangent
      (T% fun y => (LeviCivita g) V y (Y y)) x :=
    ((hcov.contMDiffAt (m := 1) hV (by norm_num)).clm_bundle_apply
      ((hY x).of_le (by simp))).mdifferentiableAt (by decide)
  have hDW : MDifferentiableAt (model 3) (model 3).tangent
      (T% fun y => (LeviCivita g) W y (Y y)) x :=
    ((hcov.contMDiffAt (m := 1) hW (by norm_num)).clm_bundle_apply
      ((hY x).of_le (by simp))).mdifferentiableAt (by decide)
  have hsecond := (LeviCivita g).isCovariantDerivativeOnUniv.congr_of_eventuallyEq
    hDV hDW Filter.univ_mem (hnear.mono fun y hy => congrArg (fun L => L (Y y)) hy)
  change (LeviCivita g) (fun y => (LeviCivita g) V y (Y y)) x (Y x) -
      (LeviCivita g) V x ((LeviCivita g) Y x (Y x)) =
    (LeviCivita g) (fun y => (LeviCivita g) W y (Y y)) x (Y x) -
      (LeviCivita g) W x ((LeviCivita g) Y x (Y x))
  rw [hsecond, hfirst]

/-- The raw drift is local on smooth germs. -/
theorem localVectorDrift_congr (g : SmoothRiemannianMetric (model 3) M)
    (f : C^∞⟮model 3, M; ℝ⟯) {V W : ∀ x : M, TangentSpace (model 3) x} {x : M}
    (hV : ContMDiffAt (model 3) (model 3).tangent ∞ (T% V) x)
    (hW : ContMDiffAt (model 3) (model 3).tangent ∞ (T% W) x)
    (he : ∀ᶠ y in 𝓝 x, V y = W y) : localVectorDrift g f V x = localVectorDrift g f W x := by
  have hfirst := (LeviCivita g).isCovariantDerivativeOnUniv.congr_of_eventuallyEq
    (hV.mdifferentiableAt (by simp)) (hW.mdifferentiableAt (by simp)) Filter.univ_mem he
  unfold localVectorDrift
  rw [local_roughLap_congr g (hV.of_le (by decide)) (hW.of_le (by decide)) he, hfirst]

/-- A local smooth solution on a larger open sublevel gives an admissible
globally smooth solution on a smaller closed sublevel, with the same values there. -/
theorem extend_sublevel_drift_solution (g : SmoothRiemannianMetric (model 3) M)
    (f u : C^∞⟮model 3, M; ℝ⟯) {R T : ℝ} (hRT : R < T)
    (W : ∀ x : M, TangentSpace (model 3) x)
    (hW : ContMDiffOn (model 3) (model 3).tangent ∞ (T% W) {x | u x < T})
    (Q : ∀ x : M, TangentSpace (model 3) x)
    (hQ : ∀ x, u x < T → localVectorDrift g f W x = Q x) :
    ∃ V : SmoothVectorField M,
      (∀ x, u x ≤ R → vectorDrift g f V x = Q x) ∧
      ∀ x, u x ≤ R → V x = W x := by
  obtain ⟨V, hV, -⟩ := extend_smooth_sublevel u hRT W hW
  refine ⟨V, ?_, fun x hx => (hV x hx).self_of_nhds⟩
  intro x hx
  have hxT : u x < T := hx.trans_lt hRT
  have hs := hW.contMDiffAt ((isOpen_lt u.contMDiff.continuous continuous_const).mem_nhds hxT)
  change localVectorDrift g f V x = Q x
  rw [localVectorDrift_congr g f (V.contMDiff x) hs (hV x hx), hQ x hxT]

end BryantVerification.VectorTransport
