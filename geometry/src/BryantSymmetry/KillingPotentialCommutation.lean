import BryantSymmetry.ProperFirstIntegralFlow
import BryantSymmetry.PotentialGeometry
import DifferentialGeometry.Geometry.Coordinates.Calculus.FixedBaseDerivative
import DifferentialGeometry.Geometry.Connection.ChartBridge.Scalar.Hessian
import DifferentialGeometry.Geometry.Operator.DirectionalDerivative

noncomputable section
open Bundle Manifold Set Filter
open scoped Manifold ContDiff Topology
set_option backward.isDefEq.respectTransparency false
set_option maxHeartbeats 1000000

namespace BryantVerification.Killing
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Operator
open DifferentialGeometry.Geometry.Connection DifferentialGeometry.Geometry.Curvature
open DifferentialGeometry.PDE.DeTurck DifferentialGeometry.PDE.RicciFlow.Pullback
open DifferentialGeometry.Integral.DivergenceTheorem
open BryantVerification.UpstreamAdapter BryantVerification.Symmetry
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace

variable {M : Type*} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M]

/-- The genuine smooth directional derivative W(F). -/
def potentialAction (f : C^∞⟮model 3, M; ℝ⟯) (W : SmoothVectorField M) :
    C^∞⟮model 3, M; ℝ⟯ :=
  ⟨tangentSectionAction W (paperPotential f),
    tangentSectionAction_contMDiff W (paperPotential f).contMDiff⟩

omit [T2Space M] in
theorem potentialAction_eq_inner (g : SmoothRiemannianMetric (model 3) M)
    (f : C^∞⟮model 3, M; ℝ⟯) (W : SmoothVectorField M) (x : M) :
    potentialAction f W x = g.inner x (W x) (potentialGradientSection g f x) := by
  exact tangentSectionAction_eq_inner_grad_g g (paperPotential f) W x

/-- For an actual Killing field, d(WF) is the metric dual of [W,grad F]. -/
theorem killing_potentialAction_derivative (g : SmoothRiemannianMetric (model 3) M)
    (f : C^∞⟮model 3, M; ℝ⟯) (W : SmoothVectorField M) (hW : W ∈ killingFields g)
    (x : M) (v : TangentSpace (model 3) x) :
    mfderiv (model 3) 𝓘(ℝ, ℝ) (potentialAction f W) x v =
      g.inner x (VectorField.mlieBracket (model 3) W (potentialGradientSection g f) x) v := by
  let X := potentialGradientSection g f
  have hvalue : (potentialAction f W : M → ℝ) = fun y => g.inner y (W y) (X y) :=
    funext (potentialAction_eq_inner g f W)
  have hm := (LeviCivita_isMetricCompatible g).apply
    (x := x) W.mdifferentiableAt X.mdifferentiableAt v
  have hk : lieDerivMetric g W x v (X x) = 0 := by
    exact congrArg (fun B => B x v (X x)) hW
  rw [cartan_formula_for_lie_deriv_metric] at hk
  have hsym := hessFun_symm_of_boundaryless g (paperPotential f).contMDiff x v (W x)
  rw [hessFun_eq_cov_grad g (paperPotential f).contMDiff,
    hessFun_eq_cov_grad g (paperPotential f).contMDiff] at hsym
  have ht := (CovariantDerivative.torsion_eq_zero_iff (LeviCivita g)).mp
    (LeviCivita_torsion_eq_zero g) (x := x) W.mdifferentiableAt X.mdifferentiableAt
  rw [hvalue]
  rw [hm, ← ht]
  simp only [map_sub, sub_apply]
  change g.inner x (LeviCivita g W x v) (X x) +
    g.inner x (W x) (LeviCivita g X x v) = _
  have hs : g.inner x (W x) (LeviCivita g X x v) =
      g.inner x (LeviCivita g X x (W x)) v := by
    rw [g.symm]
    exact hsym
  rw [g.symm x v (LeviCivita g W x (X x))] at hk
  rw [hs]
  linarith

theorem killing_commutes_gradient_of_preserves_potential
    (g : SmoothRiemannianMetric (model 3) M) (f : C^∞⟮model 3, M; ℝ⟯)
    (W : SmoothVectorField M) (hW : W ∈ killingFields g)
    (hF : potentialAction f W = 0) :
    ∀ x, VectorField.mlieBracket (model 3) W (potentialGradientSection g f) x = 0 := by
  intro x
  let b := VectorField.mlieBracket (model 3) W (potentialGradientSection g f) x
  have hd := killing_potentialAction_derivative g f W hW x b
  rw [hF] at hd
  change mfderiv (model 3) 𝓘(ℝ, ℝ) (fun _ : M => (0 : ℝ)) x b = g.inner x b b at hd
  rw [mfderiv_const] at hd
  have hb : g.inner x b b = 0 := by
    change (0 : ℝ) = g.inner x b b at hd
    linarith
  by_contra hn
  exact (ne_of_gt (g.pos x b hn)) hb

/-- Commutation implies conservation on the original connected steady soliton.
The value at its critical point fixes the constant to zero. -/
theorem steady_killing_preserves_potential_of_commutes [SigmaCompactSpace M]
    {g : SmoothRiemannianMetric (model 3) M} {f : C^∞⟮model 3, M; ℝ⟯} {kappa : ℝ}
    (h : SteadyNoncollapsed3 g f kappa) (W : SmoothVectorField M) (hW : W ∈ killingFields g)
    (hcomm : ∀ x, VectorField.mlieBracket (model 3) W (potentialGradientSection g f) x = 0) :
    potentialAction f W = 0 := by
  let _ : ConnectedSpace M := h.connected
  let _ : IsManifold (model 3) 1 M := IsManifold.of_le (n := ∞) (by decide)
  have hd : ∀ x, mfderiv (model 3) 𝓘(ℝ, ℝ) (potentialAction f W) x = 0 := by
    intro x
    ext v
    rw [killing_potentialAction_derivative g f W hW, hcomm]
    simp
  have hc := isLocallyConstant_of_mfderiv_eq_zero
    ((potentialAction f W).contMDiff.mdifferentiable (by decide)) hd
  obtain ⟨q, hq, _⟩ := steady_spherical_potential_levels h
  have hgrad : potentialGradientSection g f q = 0 := by
    exact gradFun_eq_zero_of_mfderiv_eq_zero g (paperPotential f) hq
  apply DFunLike.ext
  intro x
  change potentialAction f W x = 0
  rw [hc.apply_eq_of_preconnectedSpace x q, potentialAction_eq_inner g f W q, hgrad]
  simp

/-- Once conservation is established, completeness follows without a growth assumption. -/
theorem steady_complete_of_preserves_potential [SigmaCompactSpace M]
    {g : SmoothRiemannianMetric (model 3) M} {f : C^∞⟮model 3, M; ℝ⟯} {kappa : ℝ}
    (h : SteadyNoncollapsed3 g f kappa) (W : SmoothVectorField M)
    (hF : potentialAction f W = 0) :
    ∀ q : M, ∃ γ : ℝ → M, γ 0 = q ∧ IsMIntegralCurve γ W := by
  apply complete_of_proper_firstIntegral (paperPotential f) (steady_potential_isProperMap h) W
  intro x
  exact DFunLike.congr_fun hF x

end BryantVerification.Killing
