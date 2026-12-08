import BryantSymmetry.SolitonVectorEvolution

noncomputable section
open Bundle Manifold Set Filter
open scoped Manifold ContDiff Topology
namespace BryantVerification.VectorTransport
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Connection
open DifferentialGeometry.Geometry.Curvature
open BryantVerification.UpstreamAdapter BryantVerification.Symmetry
open BryantVerification.Killing BryantVerification.EternalFlow

set_option maxHeartbeats 2000000
set_option backward.isDefEq.respectTransparency false
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace
variable {M : Type*} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M]
  {g : SmoothRiemannianMetric (model 3) M} {f : C^∞⟮model 3,M;ℝ⟯}
private local instance : ∀ x : M, NormedAddCommGroup (TangentSpace (model 3) x) :=
  fun _ => inferInstanceAs (NormedAddCommGroup (Model 3))
private local instance : ∀ x : M, NormedSpace ℝ (TangentSpace (model 3) x) :=
  fun _ => inferInstanceAs (NormedSpace ℝ (Model 3))

/-- The actual rescaled generator, in the same tangent bundle as the field. -/
def normalizedSolitonAxis (flow : EternalRicciFlow g f) (r t : ℝ) : SmoothVectorField M :=
  Real.sqrt r • pullbackVector (flow.phi (r*t)) (potentialGradientSection g f)

/-- The axial bracket is exactly a vanishing scale factor times the time
derivative. This identity alone does not assert a uniform derivative bound. -/
theorem normalizedSolitonVector_axis_bracket (flow : EternalRicciFlow g f)
    (V : SmoothVectorField M) {r : ℝ} (hr : 0<r) (d : ℝ) (x : M)
    {t : ℝ} (ht : 0<t) :
    VectorField.mlieBracket (model 3) (normalizedSolitonAxis flow r t)
      (normalizedSolitonVector flow r d V t) x=
      -(Real.sqrt r)⁻¹ • deriv (fun s => normalizedSolitonVector flow r d V s x) t := by
  let Φ := flow.phi (r*t)
  let X := potentialGradientSection g f
  let a : ℝ := (d*Real.sqrt r⁻¹)⁻¹
  have : IsManifold (model 3) (minSmoothness ℝ (2 : ℕ∞ω)) M := by
    rw [minSmoothness_of_isRCLikeNormedField]
    infer_instance
  have hB := VectorField.mpullback_mlieBracket
    (X.contMDiff.mdifferentiable (by simp) (Φ x))
    (V.contMDiff.mdifferentiable (by simp) (Φ x)) Φ.contMDiffAt (by
      rw [minSmoothness_of_isRCLikeNormedField]
      exact ENat.natCast_le_of_coe_top_le_withTop le_rfl 2)
  change VectorField.mpullback (model 3) (model 3) Φ
    (VectorField.mlieBracket (model 3) X V) x=
    VectorField.mlieBracket (model 3) (pullbackVector Φ X) (pullbackVector Φ V) x at hB
  have hd := ((soliton_pullbackVector_contDiff_time flow V x).differentiable (by simp)
    (r*t)).hasDerivAt
  have hds := (hd.scomp t ((hasDerivAt_id t).const_mul r)).const_smul a
  have hf : (a • ((fun s => pullbackVector (flow.phi s) V x) ∘ (fun s => r*s)))=
      (fun s => normalizedSolitonVector flow r d V s x) := funext (fun _ => rfl)
  change HasDerivAt (a • ((fun s => pullbackVector (flow.phi s) V x) ∘
    (fun s => r*s))) _ t at hds
  rw [hf] at hds
  have he : deriv (fun s => normalizedSolitonVector flow r d V s x) t=
      a • (r • deriv (fun s => pullbackVector (flow.phi s) V x) (r*t)) := by
    simpa only [mul_one] using hds.deriv
  rw [he]
  change VectorField.mlieBracket (model 3)
    (Real.sqrt r • (fun y => pullbackVector Φ X y))
    (a • (fun y => pullbackVector Φ V y)) x=_
  rw [VectorField.mlieBracket_const_smul_left
    ((pullbackVector Φ X).contMDiff.mdifferentiable (by simp) x),
    VectorField.mlieBracket_const_smul_right
      ((pullbackVector Φ V).contMDiff.mdifferentiable (by simp) x),← hB]
  apply (diffeomorph_derivative_isInvertible Φ x).injective
  rw [map_smul,map_smul,map_smul,map_smul,map_smul,
    soliton_pullbackVector_derivative_transport flow V x (mul_pos hr ht)]
  unfold VectorField.mpullback
  rw [(diffeomorph_derivative_isInvertible Φ x).self_apply_inverse]
  have hs : (Real.sqrt r)⁻¹*r=Real.sqrt r := by
    have hs0 : Real.sqrt r≠0 := ne_of_gt (Real.sqrt_pos.mpr hr)
    have hsq : Real.sqrt r*Real.sqrt r=r := by nlinarith [Real.sq_sqrt hr.le]
    calc
      (Real.sqrt r)⁻¹*r=(Real.sqrt r)⁻¹*(Real.sqrt r*Real.sqrt r) := by rw [hsq]
      _ = Real.sqrt r := by field_simp
  simp only [smul_smul,smul_neg]
  change (Real.sqrt r*a) • VectorField.mlieBracket (model 3) X V (Φ x)=
    -((-(Real.sqrt r)⁻¹*(a*r)) • VectorField.mlieBracket (model 3) X V (Φ x))
  rw [← neg_smul]
  congr 1
  calc
    Real.sqrt r*a=((Real.sqrt r)⁻¹*r)*a := by rw [hs]
    _ = _ := by ring

/-- The spatial derivative of the actual normalized generator is small when
the normalized Ricci endomorphism is bounded. -/
theorem normalizedSolitonAxis_covariant (flow : EternalRicciFlow g f)
    (hs : gradientRicciSoliton g f 0) {r : ℝ} (hr : 0<r) (t : ℝ)
    (x : M) (v : TangentSpace (model 3) x) :
    LeviCivita (normalizedSolitonMetric flow r hr t)
      (normalizedSolitonAxis flow r t) x v=
      (Real.sqrt r)⁻¹ • ricciSharp (normalizedSolitonMetric flow r hr t) x v := by
  let Φ := flow.phi (r*t)
  let q := Diffeomorph.pullbackMetricCross g Φ
  have he : normalizedSolitonMetric flow r hr t=scaleMetric r⁻¹ (inv_pos.mpr hr) q := by
    unfold normalizedSolitonMetric q Φ
    rw [flow.metric_pullback,Diffeomorph.pullbackMetricCross_eq_pullbackMetric]
  have hconn : LeviCivita (scaleMetric r⁻¹ (inv_pos.mpr hr) q)=LeviCivita q :=
    lcConn_scaleMetric r⁻¹ (inv_pos.mpr hr) q
  rw [he,hconn,ricciSharp_scaleMetric]
  unfold normalizedSolitonAxis
  simp only [ContMDiffSection.coe_smul]
  have hc := (LeviCivita q).isCovariantDerivativeOnUniv.smul_const (Real.sqrt r)
    ((pullbackVector Φ (potentialGradientSection g f)).contMDiff.mdifferentiable (by simp) x)
  rw [hc]
  simp only [smul_apply]
  apply (diffeomorph_derivative_isInvertible Φ x).injective
  rw [map_smul,pullbackVector_covariance,potentialGradient_cov_eq_ricciSharp g f hs,
    map_smul,map_smul,ricciSharp_pullbackMetricCross,inv_inv]
  have heq : (Real.sqrt r)⁻¹*r=Real.sqrt r := by
    have hsr : Real.sqrt r≠0 := ne_of_gt (Real.sqrt_pos.mpr hr)
    have hsq : Real.sqrt r*Real.sqrt r=r := by nlinarith [Real.sq_sqrt hr.le]
    calc
      (Real.sqrt r)⁻¹*r=(Real.sqrt r)⁻¹*(Real.sqrt r*Real.sqrt r) := by rw [hsq]
      _=Real.sqrt r := by field_simp
  rw [smul_smul,heq]

end BryantVerification.VectorTransport
