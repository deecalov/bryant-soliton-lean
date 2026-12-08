import BryantModelComparison
import BryantVerification.BryantSolitonSmooth
import DifferentialGeometry.Geometry.Metric.Construction.SmoothMetricFromCoefficients

/-! The normalized Bryant model belongs to the intrinsic three-dimensional soliton class. -/

noncomputable section
open Bundle Manifold Set Filter
open scoped Manifold ContDiff Topology ENNReal

namespace BryantVerification.Symmetry
open DifferentialGeometry DifferentialGeometry.Geometry
open CartesianChart UpstreamAdapter Kappa

set_option backward.isDefEq.respectTransparency false
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace

private theorem supported_three : SupportedBryantDimension ((3 : ℕ) : ℝ) :=
  Or.inl (by norm_num)

private theorem model_inner_smooth (v w : Model 3) :
    ContDiff ℝ ∞ (fun x : Model 3 => gCLM certifiedBryantModel3.A certifiedBryantModel3.B x v w) := by
  simp only [gCLM_apply]
  exact ContDiff.sum fun k _ => ContDiff.sum fun l _ =>
    ((certifiedBryantModel3.metric_contDiff supported_three k l).mul contDiff_const).mul contDiff_const

private theorem model_metric_exists :
    ∃ g : SmoothRiemannianMetric (model 3) (Model 3), ∀ x v w,
      g.inner x v w = gCLM certifiedBryantModel3.A certifiedBryantModel3.B x v w := by
  let d := certifiedBryantModel3
  apply smoothMetric_of_localCoeff (I := model 3) (M := Model 3) (fun x => gCLM d.A d.B x)
    (gCLM_symm _ _) (gCLM_pos d.metric.2.1 d.metric.2.2.1)
  intro x₀ i j
  simp only [frameVec, TangentBundle.symmL_model_space]
  exact (model_inner_smooth _ _).contMDiff.contMDiffOn

/-- The intrinsic metric in the certified model's own Cartesian coordinates. -/
def certifiedBryantMetric3 : SmoothRiemannianMetric (model 3) (Model 3) :=
  model_metric_exists.choose

private theorem model_inner (x v w : Model 3) :
    certifiedBryantMetric3.inner x v w = gCLM certifiedBryantModel3.A certifiedBryantModel3.B x v w :=
  model_metric_exists.choose_spec x v w

theorem certifiedBryantMetric3_coordinates :
    coordinateMetric certifiedBryantMetric3 = gCart certifiedBryantModel3.A certifiedBryantModel3.B := by
  funext x i j
  change certifiedBryantMetric3.inner x (Pi.single i 1) (Pi.single j 1) = _
  rw [model_inner, gCLM_apply]
  simp [Pi.single_apply, mul_ite]

/-- The potential retains the additive constant chosen by the certified reconstruction. -/
def certifiedBryantPotential3 : C^∞⟮model 3, Model 3; ℝ⟯ :=
  ⟨fun x => certifiedBryantModel3.Fp (CartesianChart.sq x),
    (certifiedBryantModel3.potential_contDiff supported_three).contMDiff⟩

theorem certifiedBryantPotential3_apply (x : Model 3) :
    certifiedBryantPotential3 x = certifiedBryantModel3.Fp (CartesianChart.sq x) := rfl

private theorem model_inverse :
    (fun x : Model 3 => (gCart certifiedBryantModel3.A certifiedBryantModel3.B x)⁻¹) =
      ginvCart certifiedBryantModel3.A certifiedBryantModel3.B :=
  funext fun x => gCart_inverse_eq x (certifiedBryantModel3.metric.2.1 _).ne'
    (certifiedBryantModel3.metric.2.2.1 _)

private theorem model_steady : gradientRicciSoliton certifiedBryantMetric3 certifiedBryantPotential3 0 := by
  apply coordinate_steady_to_intrinsic
  rw [certifiedBryantMetric3_coordinates, model_inverse]
  exact certifiedBryantModel3.metric.2.2.2.2.1

theorem certifiedBryantMetric3_edist (x y : Model 3) :
    riemannianEDistOf certifiedBryantMetric3 x y =
      cartPathInf certifiedBryantModel3.A certifiedBryantModel3.B x y := by
  let : RiemannianBundle (fun x : Model 3 => TangentSpace (model 3) x) :=
    ⟨certifiedBryantMetric3.toRiemannianMetric⟩
  exact riemannianEDist_eq_cartPathInf certifiedBryantModel3.contA certifiedBryantModel3.contB model_inner x y

private theorem model_complete : RiemannianMetricComplete certifiedBryantMetric3 := by
  constructor
  let g := certifiedBryantMetric3
  let : RiemannianBundle (fun x : Model 3 => TangentSpace (model 3) x) := ⟨g.toRiemannianMetric⟩
  let : IsContinuousRiemannianBundle (Model 3) (fun x : Model 3 => TangentSpace (model 3) x) :=
    ⟨⟨g.inner, g.contMDiff.continuous, fun _ _ _ => rfl⟩⟩
  let metricSpace := EMetricSpace.ofRiemannianMetric (model 3) (Model 3)
  let : PseudoEMetricSpace (Model 3) := metricSpace.toPseudoEMetricSpace
  let e : @IsometryEquiv (Model 3) (BryantSpace 3 certifiedBryantModel3)
      metricSpace.toPseudoEMetricSpace BryantSpace.instEMetricSpace.toPseudoEMetricSpace :=
    { toFun := BryantSpace.ofPoint, invFun := BryantSpace.toPoint,
      left_inv := fun _ => rfl, right_inv := fun _ => rfl,
      isometry_toFun := fun x y => (certifiedBryantMetric3_edist x y).symm }
  exact e.completeSpace

private theorem model_angular_tip :
    deriv (deriv (fun r : ℝ => certifiedBryantModel3.A (r * r))) 0 < 0 := by
  let d := certifiedBryantModel3
  obtain ⟨c⟩ := exists_regularGeometricSoliton (N := 3) supported_three
  have heq : (fun r : ℝ => d.A (r * r)) = fun r => c.A (r * r) :=
    funext fun r => (c.toCompetitor.A_eqOn d (mul_self_nonneg r)).symm
  have hd : deriv (fun r : ℝ => c.A (r * r)) = fun r => c.A1 (r * r) * (2 * r) :=
    funext fun r => ((c.coefficients.hAd (r * r)).comp (h := fun t : ℝ => t * t)
      r (hasDerivAt_real_square r)).deriv
  have hd₂ := (((c.coefficients.hA1d (0 * 0)).comp (h := fun t : ℝ => t * t)
    0 (hasDerivAt_real_square 0)).mul ((hasDerivAt_id' (x := (0 : ℝ))).const_mul 2)).deriv
  rw [heq, hd]
  have htip : deriv (fun r : ℝ => c.A1 (r * r) * (2 * r)) 0 = c.A1 0 * 2 := by
    simpa [Function.comp_def, Pi.mul_def] using hd₂
  rw [htip]
  exact mul_neg_of_neg_of_pos (UnscaledGeometricSoliton.ofNormalized c).tip_negative (by norm_num)

private theorem model_positive_presentation : Nonempty (PositiveRadialPresentation certifiedBryantMetric3) := by
  let d := certifiedBryantModel3
  obtain ⟨A, B, F, _, hAs, hBs, hFs, hAA, hBB, hF⟩ := d.exists_smooth_reconstruction supported_three
  let a := fun r : ℝ => d.A (r * r)
  let L := fun s : ℝ => if 0 ≤ s then d.B s else 0
  have ha : ContDiff ℝ ∞ a := by
    have heq : a = fun r : ℝ => A (r * r) := funext fun r => hAA (mul_self_nonneg r)
    rw [heq]
    exact contDiff_iff_contDiffAt.mpr fun r =>
      (hAs _ (mul_self_nonneg r)).comp (f := fun t : ℝ => t * t) r (contDiffAt_id.mul contDiffAt_id)
  have hA (s : ℝ) (hs : 0 ≤ s) : squaredRadiusCoefficient a s = d.A s := by
    simp only [squaredRadiusCoefficient, a, Real.mul_self_sqrt hs]
  have hpos (s : ℝ) : 0 < squaredRadiusCoefficient a s := d.metric.2.1 _
  have hgauge (s : ℝ) : squaredRadiusCoefficient a s + s * L s = 1 := by
    by_cases hs : 0 ≤ s
    · simpa only [hA s hs, L, if_pos hs] using d.metric.2.2.1 s
    · simp [squaredRadiusCoefficient, a, L, hs, Real.sqrt_eq_zero_of_nonpos (le_of_not_ge hs),
        d.metric.1]
  have hmetric : gCart (N := 3) (squaredRadiusCoefficient a) L = gCart d.A d.B := by
    funext x i j
    simp only [gCart, Matrix.of_apply, hA _ (sq_nonneg' x), L, if_pos (sq_nonneg' x)]
  have hL : ContDiffOn ℝ ∞ L (Ioi 0) := by
    apply (show ContDiffOn ℝ ∞ B (Ioi 0) from fun s hs => (hBs s hs.le).contDiffWithinAt).congr
    intro s hs
    change 0 < s at hs
    simpa only [L, if_pos hs.le] using hBB hs.le
  have hFp (s : ℝ) (hs : 0 < s) : ContDiffAt ℝ ∞ d.Fp s := by
    apply ((hFs s hs.le).add (contDiffAt_const (c := d.Fp 0 - F 0))).congr_of_eventuallyEq
    filter_upwards [lt_mem_nhds hs] with t ht using hF t ht.le
  have hcoord (x : Model 3) (i j : Fin 3) :
      ricci (gCart (squaredRadiusCoefficient a) L) (fun y => (gCart (squaredRadiusCoefficient a) L y)⁻¹) x i j +
        hess (gCart (squaredRadiusCoefficient a) L) (fun y => (gCart (squaredRadiusCoefficient a) L y)⁻¹)
          (fun y => d.Fp (CartesianChart.sq y)) x i j = 0 := by
    rw [hmetric, model_inverse]
    exact d.metric.2.2.2.2.1 x i j
  let P : RadialSteadyRadiusData ((3 : ℕ) : ℝ) := {
    a := a, smooth := ha, tip := by simpa [a] using d.metric.1
    tip_deriv := deriv_zero_of_smooth_even ha (fun r => by simp [a])
    positive := hpos, F := d.Fp, potential_smooth := hFp
    radial := fun s hs => radialEquation_of_local_axis_soliton isOpen_Ioi hL
      (fun t ht => (hFp t ht).contDiffWithinAt) (fun t _ => hpos t) hgauge hs hs
      (0 : Fin 3) (hcoord _ _ _)
    spherical := fun s hs => sphericalSteadyResidual_of_local_axis_soliton isOpen_Ioi hL
      (fun t ht => (hFp t ht).contDiffWithinAt) (fun t _ => hpos t) hgauge hs hs
      (0 : Fin 3) 1 (by decide) (hcoord _ _ _) }
  refine ⟨{ chart := Diffeomorph.refl (model 3) (Model 3) ∞, profile := P, longitudinal := L,
            positive := fun _ => d.metric.2.1 _, branch := model_angular_tip,
            coefficients := ?_, gauge := hgauge }⟩
  rw [DifferentialGeometry.Diffeomorph.pullbackMetricCross_refl, certifiedBryantMetric3_coordinates]
  exact hmetric.symm

/-- The same normalized model that occurs in the classification is itself a complete,
nonflat, spatially κ-noncollapsed steady gradient Ricci soliton for some positive κ. -/
theorem certifiedBryantModel3_steady_noncollapsed :
    ∃ κ : ℝ, 0 < κ ∧ SteadyNoncollapsed3 certifiedBryantMetric3 certifiedBryantPotential3 κ := by
  obtain ⟨P⟩ := model_positive_presentation
  obtain ⟨κ, hκ, hvol⟩ := P.exists_noncollapsed
  exact ⟨κ, hκ, ⟨inferInstance, model_complete, model_steady, hκ, hvol, P.not_flat⟩⟩

/-- A fixed spatial noncollapse constant for the certified metric. -/
def certifiedBryantKappa3 : ℝ := certifiedBryantModel3_steady_noncollapsed.choose

theorem certifiedBryantKappa3_pos : 0 < certifiedBryantKappa3 :=
  certifiedBryantModel3_steady_noncollapsed.choose_spec.1

theorem certifiedBryantModel3_membership :
    SteadyNoncollapsed3 certifiedBryantMetric3 certifiedBryantPotential3 certifiedBryantKappa3 :=
  certifiedBryantModel3_steady_noncollapsed.choose_spec.2

end BryantVerification.Symmetry

#print axioms BryantVerification.Symmetry.certifiedBryantModel3_steady_noncollapsed
#print axioms BryantVerification.Symmetry.certifiedBryantModel3_membership
