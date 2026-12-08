import BryantSymmetry.VectorDriftSmooth
import BryantSymmetry.KillingPotentialCommutation
import DifferentialGeometry.Geometry.Connection.TensorNabla.Naturality.SlotPermutation
import DifferentialGeometry.Geometry.Curvature.Bochner.Tensor.Weitzenbock
import DifferentialGeometry.Geometry.Connection.RicciIdentity.OneForm.Realization
import BryantSymmetry.PotentialDrift

noncomputable section
open Bundle Manifold Set
open scoped Manifold ContDiff BigOperators
set_option backward.isDefEq.respectTransparency false
set_option maxHeartbeats 1600000

namespace BryantVerification.Killing
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Operator
open DifferentialGeometry.Geometry.Connection DifferentialGeometry.Geometry.Curvature
open DifferentialGeometry.Tensor0SBundle DifferentialGeometry.Tensor.RicciIdentity
open DifferentialGeometry.Tensor.RSTensor
open DifferentialGeometry.PDE.DeTurck DifferentialGeometry.PDE.RicciFlow.Pullback
open DifferentialGeometry.PDE.RicciFlow
open BryantVerification.UpstreamAdapter BryantVerification.Symmetry
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace

variable {M : Type*} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M]
private local instance : NeZero (Module.finrank ℝ (Model 3)) := ⟨by simp [Model]⟩

theorem killing_flat_nabla_skew (g : SmoothRiemannianMetric (model 3) M)
    (W : SmoothVectorField M) (hW : W ∈ killingFields g) (x : M)
    (v w : TangentSpace (model 3) x) :
    metricNabla0S g (metricFlatTensor g W) x (vec2 v w) =
      -metricNabla0S g (metricFlatTensor g W) x (vec2 w v) := by
  have hk : lieDerivMetric g W x v w = 0 := congrArg (fun B => B x v w) hW
  rw [cartan_formula_for_lie_deriv_metric, g.symm x v (LeviCivita g W x w)] at hk
  rw [metricNabla_flat_apply, metricNabla_flat_apply]
  linarith

theorem killing_flat_second_nabla_skew (g : SmoothRiemannianMetric (model 3) M)
    (W : SmoothVectorField M) (hW : W ∈ killingFields g) (x : M)
    (u v w : TangentSpace (model 3) x) :
    metricNabla0S g (metricNabla0S g (metricFlatTensor g W)) x (vec3 u v w) =
      -metricNabla0S g (metricNabla0S g (metricFlatTensor g W)) x (vec3 u w v) := by
  let A := metricNabla0S g (metricFlatTensor g W)
  let e := Equiv.swap (0 : Fin 2) 1
  have hs : Tensor0SField.domDomCongr ∞ e A = (-1 : ℝ) • A := by
    apply DFunLike.ext
    intro y
    apply tensor0SSpace_ext 2
    intro slots
    have hv : slots = vec2 (slots 0) (slots 1) := by funext i; fin_cases i <;> rfl
    rw [hv]
    change (A y).domDomCongr e (vec2 (slots 0) (slots 1)) =
      (-1 : ℝ) * A y (vec2 (slots 0) (slots 1))
    rw [Tensor0SSpace.domDomCongr_apply, neg_one_mul]
    have he : (fun i => vec2 (slots 0) (slots 1) (e i)) = vec2 (slots 1) (slots 0) := by
      funext i; fin_cases i <;> rfl
    rw [he]
    exact killing_flat_nabla_skew g W hW y (slots 1) (slots 0)
  have hn := totalNabla0SFun_domDomCongr (metricCov g) e A x
  have hn' : metricNabla0S g (Tensor0SField.domDomCongr ∞ e A) x =
      (metricNabla0S g A x).domDomCongr (frontExtendEquiv e) := hn
  rw [hs, metricNabla0S_smul] at hn'
  have heval := congrArg (fun T => T (vec3 u v w)) hn'
  have he : (fun i => vec3 u v w (frontExtendEquiv e i)) = vec3 u w v := by
    funext i; fin_cases i <;> rfl
  change (-1 : ℝ) * metricNabla0S g A x (vec3 u v w) =
    (metricNabla0S g A x).domDomCongr (frontExtendEquiv e) (vec3 u v w) at heval
  rw [Tensor0SSpace.domDomCongr_apply, he] at heval
  linarith

/-- The actual Killing Bochner identity, derived from the covector Ricci
commutator and the differentiated Killing equation. -/
theorem killing_roughLap_inner (g : SmoothRiemannianMetric (model 3) M)
    (W : SmoothVectorField M) (hW : W ∈ killingFields g) (x : M)
    (Y : TangentSpace (model 3) x) :
    g.inner x (rawBundleConnLap g (LeviCivita g) W x) Y = -ricciTensor g x Y (W x) := by
  let A := metricFlatTensor g W
  let nA := metricNabla0S g A
  let nnA := metricNabla0S g nA
  have h1 : TotalNabla0SRealizes 1 (metricCov g) A nA := totalNabla0S_realizes _ _ _ _
  have h2 : TotalNabla0SRealizes 2 (metricCov g) nA nnA := totalNabla0S_realizes _ _ _ _
  have hr : Nabla20SRealizesAt 1 (metricCov g) A nA x (nnA x) :=
    ⟨fun y X slots => h1 X y slots, fun X slots => h2 X x slots⟩
  have hc := tensor0S_ricciIdentity_of_leviCivita g (metricRm13 g)
    A nA (A x) (nA x) (nnA x) (metricCurvatureSections g).rm13Realizes rfl rfl hr
  have hslot (Z : TangentSpace (model 3) x) :
      oneFormAtSlot0S (A x) (fun _ : Fin 1 => Z) 0 = A x := by
    apply tensor0SSpace_ext 1
    intro slots
    have hv : slots = fun _ : Fin 1 => slots 0 := by funext i; fin_cases i; rfl
    rw [hv, oneFormAtSlot0S_apply]
    congr 1
    funext i; fin_cases i; rfl
  have hcomp (E : TangentSpace (model 3) x) :
      nnA x (vec3 E E Y) = metricRm13 g x (A x) (vec3 E Y E) := by
    have hh := hc E Y (fun _ : Fin 1 => E)
    have hzero : nnA x (vec3 Y E E) = 0 := by
      have hz := killing_flat_second_nabla_skew g W hW x Y E E
      change nnA x (vec3 Y E E) = -nnA x (vec3 Y E E) at hz
      linarith
    have hsk := killing_flat_second_nabla_skew g W hW x E E Y
    change nnA x (vec3 E E Y) = -nnA x (vec3 E Y E) at hsk
    rw [metricTraceInput_one_eq_vec3, metricTraceInput_one_eq_vec3] at hh
    simp only [curvatureAction0SAt, Fin.sum_univ_one, hslot] at hh
    rw [hzero] at hh
    linarith
  have hcurv (E : TangentSpace (model 3) x) :
      metricRm13 g x (A x) (vec3 E Y E) =
        -g.inner x (riemannOp (LeviCivita g) x E Y (W x)) E := by
    rw [metricRm13_apply, metricRm13At_eq_riemannCurvatureAt,
      DifferentialGeometry.Geometry.Curvature.CovariantDerivative.riemannCurvatureAt_apply_const,
      connectionRiemannCurvatureField_tangentConst_eq_riemannOp
        (hcov := leviCivita_contMDiffCovariantDerivativeLocally g)]
    change g.inner x (W x) (riemannOp (LeviCivita g) x E Y E) = _
    have hout := rm04OutputSkewAt_of_leviCivita_realizes g (metricRm04 g)
      (metricCurvatureSections g).rm04Realizes (x := x) E Y E (W x)
    change metricRm04StandardAt g x E Y E (W x) = -metricRm04StandardAt g x E Y (W x) E at hout
    rw [rm04_eq_inner_riem, rm04_eq_inner_riem, g.symm x E] at hout
    exact hout
  let B := smoothOrthoFrameBasis g x
  have hB : ∀ i j, g.inner x (B i) (B j) = if i = j then 1 else 0 := by
    intro i j
    simp only [B, smoothOrthoFrameBasis_apply]
    exact smoothOrthoFrame_orthonormal_at_center g x i j
  rw [← roughLap_flat_apply g W x Y]
  change metricTraceFirstTwo0STensor g (nnA x) (fun _ : Fin 1 => Y) = _
  rw [metricTrace_orthonormal g x B hB]
  have hcons (U V Z : TangentSpace (model 3) x) :
      Fin.cons U (Fin.cons V (fun _ : Fin 1 => Z)) = vec3 U V Z := by
    funext i; fin_cases i <;> rfl
  simp_rw [hcons]
  simp_rw [hcomp, hcurv]
  rw [Finset.sum_neg_distrib]
  congr 1
  exact (ricciTensor_eq_orthonormal_trace g x Y (W x) B hB).symm

/-- The homogeneous vector equation forces an actual Killing field to commute
with the potential gradient; no bracket certificate is assumed. -/
theorem killing_homogeneous_commutes_potentialGradient
    (g : SmoothRiemannianMetric (model 3) M) (f : C^∞⟮model 3, M; ℝ⟯)
    (hs : gradientRicciSoliton g f 0) (W : SmoothVectorField M)
    (hW : W ∈ killingFields g) (hP : ∀ x, vectorDrift g f W x = 0) :
    ∀ x, VectorField.mlieBracket (model 3) W (potentialGradientSection g f) x = 0 := by
  intro x
  let X := potentialGradientSection g f
  let b := VectorField.mlieBracket (model 3) W X x
  have hz (Y : TangentSpace (model 3) x) : g.inner x b Y = 0 := by
    have ht := (CovariantDerivative.torsion_eq_zero_iff (LeviCivita g)).mp
      (LeviCivita_torsion_eq_zero g) (x := x) W.mdifferentiableAt X.mdifferentiableAt
    have hp := congrArg (fun Z => g.inner x Z Y) (hP x)
    simp only [map_zero, zero_apply] at hp
    change g.inner x (rawBundleConnLap g (LeviCivita g) W x + LeviCivita g W x (X x)) Y = 0 at hp
    rw [map_add, add_apply, killing_roughLap_inner g W hW] at hp
    have hh := paperPotential_hessian g f hs x (W x) Y
    rw [hessFun_eq_cov_grad g (paperPotential f).contMDiff] at hh
    change g.inner x (LeviCivita g X x (W x)) Y = ricciTensor g x (W x) Y at hh
    have hsym : ricciTensor g x (W x) Y = ricciTensor g x Y (W x) := by
      rw [← metricRicciAt_apply_eq_ricciTensor, ← metricRicciAt_apply_eq_ricciTensor]
      exact metricRicciAt_symm g x (W x) Y
    change g.inner x (VectorField.mlieBracket (model 3) W X x) Y = 0
    rw [← ht]
    simp only [map_sub, sub_apply]
    linarith
  by_contra hn
  exact (ne_of_gt (g.pos x b hn)) (hz b)

/-- The correction's potential conservation, commutation and completeness are
derived from its actual defect/source identities. Existence of U,V,a with these
identities is still the separate analytic construction. -/
theorem correctedRotation_exact_properties [SigmaCompactSpace M]
    {g : SmoothRiemannianMetric (model 3) M} {f : C^∞⟮model 3, M; ℝ⟯} {kappa : ℝ}
    (h : SteadyNoncollapsed3 g f kappa) (U V : SmoothVectorField M) (a : ℝ)
    (hsolve : ∀ x, vectorDrift g f V x = vectorDrift g f U x)
    (hdefect : ∀ x v w, lieDerivMetric g U x v w - lieDerivMetric g V x v w =
      a * ricciTensor g x v w) :
    let W := correctedRotation g f U V a
    W ∈ killingFields g ∧ potentialAction f W = 0 ∧
      (∀ x, VectorField.mlieBracket (model 3) W (potentialGradientSection g f) x = 0) ∧
      (∀ q : M, ∃ γ : ℝ → M, γ 0 = q ∧ IsMIntegralCurve γ W) := by
  let W := correctedRotation g f U V a
  have hK : W ∈ killingFields g := correctedRotation_isKilling g f h.steady U V a hdefect
  have hP : ∀ x, vectorDrift g f W x = 0 := correctedRotation_homogeneous h.steady U V a hsolve
  have hc := killing_homogeneous_commutes_potentialGradient g f h.steady W hK hP
  have hF := steady_killing_preserves_potential_of_commutes h W hK hc
  exact ⟨hK, hF, hc, steady_complete_of_preserves_potential h W hF⟩

/-- The complete corrected field integrates to genuine global smooth diffeomorphisms. -/
def correctedRotationFlow [SigmaCompactSpace M]
    {g : SmoothRiemannianMetric (model 3) M} {f : C^∞⟮model 3, M; ℝ⟯} {kappa : ℝ}
    (h : SteadyNoncollapsed3 g f kappa) (U V : SmoothVectorField M) (a : ℝ)
    (hsolve : ∀ x, vectorDrift g f V x = vectorDrift g f U x)
    (hdefect : ∀ x v w, lieDerivMetric g U x v w - lieDerivMetric g V x v w =
      a * ricciTensor g x v w) (t : ℝ) :
    M ≃ₘ⟮model 3, model 3⟯ M :=
  DifferentialGeometry.Analysis.ODE.curveAtDiffeomorph (correctedRotation g f U V a)
    (correctedRotation g f U V a).contMDiff
    (correctedRotation_exact_properties h U V a hsolve hdefect).2.2.2 t

theorem correctedRotationFlow_preserves_potential [SigmaCompactSpace M]
    {g : SmoothRiemannianMetric (model 3) M} {f : C^∞⟮model 3, M; ℝ⟯} {kappa : ℝ}
    (h : SteadyNoncollapsed3 g f kappa) (U V : SmoothVectorField M) (a : ℝ)
    (hsolve : ∀ x, vectorDrift g f V x = vectorDrift g f U x)
    (hdefect : ∀ x v w, lieDerivMetric g U x v w - lieDerivMetric g V x v w =
      a * ricciTensor g x v w) (t : ℝ) (q : M) :
    paperPotential f (correctedRotationFlow h U V a hsolve hdefect t q) = paperPotential f q := by
  let W := correctedRotation g f U V a
  have hp := correctedRotation_exact_properties h U V a hsolve hdefect
  have hF : ∀ x, mfderiv (model 3) 𝓘(ℝ, ℝ) (paperPotential f) x (W x) = 0 :=
    fun x => DFunLike.congr_fun hp.2.1 x
  exact (firstIntegral_constant_along_curve (paperPotential f) W hF
    (DifferentialGeometry.Analysis.ODE.curveAt_integralCurve W hp.2.2.2 q) t).trans
      (congrArg (paperPotential f) (DifferentialGeometry.Analysis.ODE.curveAt_zero W hp.2.2.2 q))

theorem correctedRotationFlow_add [SigmaCompactSpace M]
    {g : SmoothRiemannianMetric (model 3) M} {f : C^∞⟮model 3, M; ℝ⟯} {kappa : ℝ}
    (h : SteadyNoncollapsed3 g f kappa) (U V : SmoothVectorField M) (a : ℝ)
    (hsolve : ∀ x, vectorDrift g f V x = vectorDrift g f U x)
    (hdefect : ∀ x v w, lieDerivMetric g U x v w - lieDerivMetric g V x v w =
      a * ricciTensor g x v w) (s t : ℝ) :
    correctedRotationFlow h U V a hsolve hdefect (s + t) =
      (correctedRotationFlow h U V a hsolve hdefect s).trans
        (correctedRotationFlow h U V a hsolve hdefect t) :=
  DifferentialGeometry.Analysis.ODE.curveAtDiffeomorph_add _ _ _ s t

end BryantVerification.Killing
