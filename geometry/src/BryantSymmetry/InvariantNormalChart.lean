import BryantSymmetry.DirectClassification
import BryantVerification.RadialOrdinaryRicciPositive
import BryantVerification.RadialOrdinaryConvexPotential
import BryantVerification.RadialNormalCoordinates
import BryantVerification.RadialOrdinaryTipBranch
import BryantSymmetry.Goal

/-!
# The global normal chart and the rotations from the invariance of the normal coordinates

In the setting of the goal, let `f` satisfy the coordinate soliton equation of the accepted tree
(`IsSteadyGradientRicciSoliton`) and let the metric and the potential in normal coordinates at
`p` be invariant under the orthogonal group.  The accepted machinery of the ordinary rotational
soliton uses its rotational family only through these two invariances, except where it needs
genuine rotations; here those steps are redone from the invariances:

* the radial data, the curvature signs, the Ricci profiles and the convexity of the radial
  potential (copies of the accepted `radiusData`, `normal_ricci_radial_profile`,
  `normal_ricci_tip_profile`, `tip_ricci_branch_iff`, `convexPotential`, with the invariances in
  place of the family);
* the normal map is bijective (closed local homeomorphism with a single point over the tip, as
  in the accepted `RotationalNormalData.normal_bijective`) and a global diffeomorphism
  (`diffeomorphOfRegularHomeomorph`);
* the rotations `e ∘ Q ∘ e⁻¹` are isometries (the metric in normal coordinates is invariant),
  preserve the potential, fix `p` and act on `T_p M` by `Q`; they form a
  `GlobalOrthogonalIsometricAction`, hence a `RotationalIsometryFamily`.
-/

noncomputable section
open Bundle Manifold Set Filter Matrix
open scoped Manifold Topology ContDiff
set_option backward.isDefEq.respectTransparency false
set_option maxHeartbeats 1600000
namespace BryantVerification.GlobalRadialChart
open CartesianChart
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace

variable {M : Type*} [MetricSpace M] [CompleteSpace M]
  [ChartedSpace (Fin 3 → ℝ) M] [IsManifold 𝓘(ℝ, Fin 3 → ℝ) ∞ M]
  [RiemannianBundle (fun p : M => TangentSpace 𝓘(ℝ, Fin 3 → ℝ) p)]
  [IsContMDiffRiemannianBundle 𝓘(ℝ, Fin 3 → ℝ) ∞ (Fin 3 → ℝ)
    (fun p : M => TangentSpace 𝓘(ℝ, Fin 3 → ℝ) p)]
  [IsRiemannianManifold 𝓘(ℝ, Fin 3 → ℝ) M]

namespace InvariantChart

variable {f : M → ℝ} (hsol : IsSteadyGradientRicciSoliton (N := 3) f) {p : M}
  (hG : IsOrthogonallyInvariantTensor (normalPullbackMetric (framedNormalMap (N := 3) p)))
  (hψ : IsOrthogonallyInvariantScalar (fun x => f (framedNormalMap (N := 3) p x)))

theorem haz : (1 : Fin 3) ≠ 0 := by decide

theorem hn3 : (2 : ℝ) < ((3 : ℕ) : ℝ) := by norm_num

include hsol hG hψ

theorem angular_positive : ∀ s, 0 < normalAngularCoefficient (N := 3) p 0 1 s :=
  normalAngularCoefficient_positive_of_spherical_equation p 0 1 hn3
    (deriv (normalPotentialCoefficient f p 0))
    (fun _ hs hA => normalAngularCoefficient_spherical_equation hsol p hG hψ 0 1 haz hs hA)

theorem differential_bijective (x : Fin 3 → ℝ) :
    Function.Bijective (normalDifferential (framedNormalMap (N := 3) p) x) :=
  framedNormalMap_differential_bijective_of_spherical_equation p hG 0 1 haz hn3
    (deriv (normalPotentialCoefficient f p 0))
    (fun _ hs hA => normalAngularCoefficient_spherical_equation hsol p hG hψ 0 1 haz hs hA) x

/-- The radial data of the soliton in normal coordinates. -/
def radiusData : RadialSteadyRadiusData ((3 : ℕ) : ℝ) where
  a := normalAngularRadiusProfile p 0 1
  smooth := normalAngularRadiusProfile_contDiff p 0 1
  tip := normalAngularRadiusProfile_zero p 0 1
  tip_deriv := normalAngularRadiusProfile_deriv_zero p hG 0 1 haz
  positive := angular_positive hsol hG hψ
  F := normalPotentialCoefficient f p 0
  potential_smooth := fun _ hs => normalPotentialCoefficient_contDiffAt hsol.smooth p 0 hs
  radial := fun _ hs => normalAngularCoefficient_radial_equation hsol p hG hψ 0 1 haz
    (angular_positive hsol hG hψ) hs
  spherical := fun s hs => normalAngularCoefficient_spherical_equation hsol p hG hψ 0 1 haz hs
    (angular_positive hsol hG hψ s)

theorem curvature_signs
    (hbranch : deriv (deriv (normalAngularRadiusProfile (N := 3) p 0 1)) 0 < 0) :
    (∀ s, 0 ≤ s → (radiusData hsol hG hψ).K s < 0) ∧
      (∀ s, 0 < s → (radiusData hsol hG hψ).H s < 1) :=
  (radiusData hsol hG hψ).curvature_signs hn3 hbranch

theorem ricci_radial_profile {s : ℝ} (hs : 0 < s) :
    cartesianRicciTensor (normalPullbackMetric (framedNormalMap (N := 3) p))
        (axisPt (0 : Fin 3) (Real.sqrt s)) 0 0 =
      -(((3 : ℕ) : ℝ) - 1) * (radiusData hsol hG hψ).K s := by
  let c := radiusData hsol hG hψ
  have hmetric : normalPullbackMetric (framedNormalMap (N := 3) p) =
      gCart c.A (radialLongitudinalCoefficient (normalPullbackMetric (framedNormalMap p)) 0 1) :=
    funext fun y => framedNormalPullback_cartesian p hG 0 1 haz y
  unfold cartesianRicciTensor
  rw [hmetric]
  have h := ricci_local_axis_radial_profile (normalLongitudinalCoefficient_smooth_positive p 0 1)
    c.positive (normalAngularCoefficient_gauge p 0 1) hs (0 : Fin 3)
  exact h.trans (congrArg (fun k : ℝ => -(((3 : ℕ) : ℝ) - 1) * k) (c.K_germ hs).eq_of_nhds.symm)

theorem ricci_tip_profile :
    cartesianRicciTensor (normalPullbackMetric (framedNormalMap (N := 3) p)) 0 0 0 =
      -(((3 : ℕ) : ℝ) - 1) * (3 / 2 * deriv (deriv (normalAngularRadiusProfile (N := 3) p 0 1)) 0) := by
  let c := radiusData hsol hG hψ
  let G := normalPullbackMetric (framedNormalMap (N := 3) p)
  have hR : Continuous (fun x => cartesianRicciTensor G x 0 0) :=
    (normalPullbackRicci_contDiff (framedNormalMap_contMDiff p)
      (fun x => (differential_bijective hsol hG hψ x).1) 0 0).continuous
  have haxis : Continuous (fun s : ℝ => axisPt (0 : Fin 3) (Real.sqrt s)) := by
    unfold axisPt
    fun_prop
  have hl := (hR.comp haxis).continuousAt (x := (0 : ℝ)) |>.tendsto.mono_left
    (nhdsWithin_le_nhds (s := Ioi (0 : ℝ)))
  have hr : Tendsto (fun s : ℝ => -(((3 : ℕ) : ℝ) - 1) * c.K s) (𝓝[>] 0)
      (𝓝 (-(((3 : ℕ) : ℝ) - 1) * c.K 0)) :=
    (continuous_const.mul c.K_continuous).continuousAt.tendsto.mono_left nhdsWithin_le_nhds
  have heq : (fun s => cartesianRicciTensor G (axisPt (0 : Fin 3) (Real.sqrt s)) 0 0) =ᶠ[𝓝[>] 0]
      fun s => -(((3 : ℕ) : ℝ) - 1) * c.K s := by
    filter_upwards [self_mem_nhdsWithin] with s hs
    exact ricci_radial_profile hsol hG hψ hs
  have h := tendsto_nhds_unique_of_eventuallyEq hl hr heq
  have hzero : axisPt (0 : Fin 3) 0 = (0 : Fin 3 → ℝ) := by
    ext i
    simp [axisPt]
  simpa only [Function.comp_def, Real.sqrt_zero, hzero, c.K_zero] using! h

/-- Positive Ricci curvature at the tip gives the negative initial branch. -/
theorem branch_of_tip
    (htip : 0 < tensorEvaluation (riemannianRicciTensor (N := 3) p)
      (normalFrameEquiv p (Pi.single 0 1)) (normalFrameEquiv p (Pi.single 0 1))) :
    deriv (deriv (normalAngularRadiusProfile (N := 3) p 0 1)) 0 < 0 := by
  have h := normalPullbackRicci_form (framedNormalMap_contMDiff (N := 3) p)
    (framedNormalMap_tip_regular p).1 (Pi.single 0 1) (Pi.single 0 1)
  rw [framedNormalMap_zero, framedNormalMap_differential_zero] at h
  have heq : tensorEvaluation (riemannianRicciTensor (N := 3) p)
      (normalFrameEquiv p (Pi.single 0 1)) (normalFrameEquiv p (Pi.single 0 1)) =
        cartesianRicciTensor (normalPullbackMetric (framedNormalMap (N := 3) p)) 0 0 0 := by
    simpa [tensorEvaluation, cartesianRicciTensor, Pi.single_apply, mul_ite, ite_mul] using h.symm
  rw [heq, ricci_tip_profile hsol hG hψ] at htip
  have hn : -(((3 : ℕ) : ℝ) - 1) < 0 := by norm_num
  have hneg : 3 / 2 * deriv (deriv (normalAngularRadiusProfile (N := 3) p 0 1)) 0 < 0 :=
    ((mul_pos_iff.mp htip).resolve_left (fun hp => (not_lt_of_ge hn.le) hp.1)).2
  linarith

theorem negative_potential_second_deriv {r : ℝ} (hr : 0 < r) :
    deriv (deriv (negativeNormalPotential (N := 3) f p 0)) r =
      -(((3 : ℕ) : ℝ) - 1) * (radiusData hsol hG hψ).K (r * r) := by
  let c := radiusData hsol hG hψ
  have hs : 0 < r * r := mul_pos hr hr
  rw [(negativeNormalPotential_square_germ f p 0 hr).deriv.deriv_eq]
  simp only [deriv.fun_neg', deriv.fun_neg]
  rw [second_deriv_comp_square (normalPotentialCoefficient_contDiffAt hsol.smooth p 0 hs)]
  have heq := c.radial (r * r) hs
  change 2 * deriv c.F (r * r) + 4 * (r * r) * deriv (deriv c.F) (r * r) -
    (((3 : ℕ) : ℝ) - 1) * radialProfileSlope c.A (deriv c.A) (deriv (deriv c.A)) (r * r) = 0 at heq
  rw [← (c.K_germ hs).eq_of_nhds] at heq
  change 2 * deriv (normalPotentialCoefficient f p 0) (r * r) +
    4 * (r * r) * deriv (deriv (normalPotentialCoefficient f p 0)) (r * r) -
      (((3 : ℕ) : ℝ) - 1) * c.K (r * r) = 0 at heq
  linarith

/-- The convex radial potential. -/
def convexPotential (hbranch : deriv (deriv (normalAngularRadiusProfile (N := 3) p 0 1)) 0 < 0) :
    ConvexRadialPotential where
  value := negativeNormalPotential f p 0
  slope := deriv (negativeNormalPotential f p 0)
  second := deriv (deriv (negativeNormalPotential f p 0))
  derivative := fun r _ =>
    ((negativeNormalPotential_contDiff hsol.smooth p 0).differentiable (by simp) r).hasDerivAt
  slope_derivative := fun r _ =>
    (((contDiff_infty_iff_deriv.mp (negativeNormalPotential_contDiff hsol.smooth p 0)).2).differentiable
      (by simp) r).hasDerivAt
  critical := deriv_zero_of_smooth_even (negativeNormalPotential_contDiff hsol.smooth p 0)
    (negativeNormalPotential_even f p 0 hψ)
  strict_convexity := by
    intro r hr
    rw [negative_potential_second_deriv hsol hG hψ hr]
    have hK := (curvature_signs hsol hG hψ hbranch).1 (r * r) (mul_self_nonneg r)
    exact mul_pos_of_neg_of_neg (by norm_num) hK

theorem potential_normal (hbranch : deriv (deriv (normalAngularRadiusProfile (N := 3) p 0 1)) 0 < 0)
    (x : Fin 3 → ℝ) :
    -f (framedNormalMap (N := 3) p x) =
      (convexPotential hsol hG hψ hbranch).value (Real.sqrt (CartesianChart.sq x)) := by
  change -f (framedNormalMap p x) = -normalPotentialRadiusProfile f p 0 (Real.sqrt (sq x))
  rw [hψ.radial_form 0 x]
  rfl

variable [PreconnectedSpace M]

/-- The normal map is bijective. -/
theorem normal_bijective (hbranch : deriv (deriv (normalAngularRadiusProfile (N := 3) p 0 1)) 0 < 0) :
    Function.Bijective (framedNormalMap (N := 3) p) := by
  have hd := differential_bijective hsol hG hψ
  obtain ⟨a, C, ha, hg⟩ := (convexPotential hsol hG hψ hbranch).exists_positive_linear_lower_bound
  have hgrowth : ∀ x, a * ‖x‖ - C ≤ (fun q => -f q) (framedNormalMap (N := 3) p x) := by
    intro x
    simp only
    rw [potential_normal hsol hG hψ hbranch]
    exact (sub_le_sub_right (mul_le_mul_of_nonneg_left (norm_le_sqrt_sq x) ha.le) C).trans
      (hg _ (Real.sqrt_nonneg _))
  have hproper := proper_of_potential_growth (framedNormalMap_contMDiff (N := 3) p).continuous
    hsol.smooth.continuous.neg ha hgrowth
  apply bijective_of_closed_localHomeomorph_singletonFiber
    (localHomeomorph_of_smooth_bijective_differential (framedNormalMap_contMDiff p) hd)
    hproper.isClosedMap
  refine ⟨0, framedNormalMap_zero p, fun x hx => ?_⟩
  have hp0 := potential_normal hsol hG hψ hbranch 0
  have hpx := potential_normal hsol hG hψ hbranch x
  rw [hx] at hpx
  rw [framedNormalMap_zero] at hp0
  have hs0 : CartesianChart.sq (0 : Fin 3 → ℝ) = 0 := by simp [CartesianChart.sq]
  rw [hs0, Real.sqrt_zero] at hp0
  have hv : (convexPotential hsol hG hψ hbranch).value (Real.sqrt (CartesianChart.sq x)) =
      (convexPotential hsol hG hψ hbranch).value 0 := hpx.symm.trans hp0
  have hs : Real.sqrt (CartesianChart.sq x) = 0 :=
    ((convexPotential hsol hG hψ hbranch).value_eq_tip_iff (Real.sqrt_nonneg _)).mp hv
  have hsq : CartesianChart.sq x = 0 := (Real.sqrt_eq_zero (sq_nonneg' x)).mp hs
  funext i
  exact sq_eq_zero' hsq i

/-- The global normal chart. -/
def globalChart (hbranch : deriv (deriv (normalAngularRadiusProfile (N := 3) p 0 1)) 0 < 0) :
    (Fin 3 → ℝ) ≃ₘ⟮𝓘(ℝ, Fin 3 → ℝ), 𝓘(ℝ, Fin 3 → ℝ)⟯ M :=
  diffeomorphOfRegularHomeomorph
    ((localHomeomorph_of_smooth_bijective_differential (framedNormalMap_contMDiff p)
      (differential_bijective hsol hG hψ)).toHomeomorphOfBijective
        (normal_bijective hsol hG hψ hbranch)) (framedNormalMap_contMDiff p)
    (differential_bijective hsol hG hψ)

theorem globalChart_apply (hbranch : deriv (deriv (normalAngularRadiusProfile (N := 3) p 0 1)) 0 < 0)
    (x : Fin 3 → ℝ) : globalChart hsol hG hψ hbranch x = framedNormalMap p x := rfl

omit [CompleteSpace M] [IsManifold 𝓘(ℝ, Fin 3 → ℝ) ∞ M]
  [IsContMDiffRiemannianBundle 𝓘(ℝ, Fin 3 → ℝ) ∞ (Fin 3 → ℝ)
    (fun p : M => TangentSpace 𝓘(ℝ, Fin 3 → ℝ) p)]
  [IsRiemannianManifold 𝓘(ℝ, Fin 3 → ℝ) M] [PreconnectedSpace M] in
omit hsol hG hψ in
theorem bundle_inner_congr {x y : M} (hxy : x = y) (a b : Fin 3 → ℝ) :
    (RiemannianBundle.g (E := fun q : M => TangentSpace 𝓘(ℝ, Fin 3 → ℝ) q)).inner x a b =
      (RiemannianBundle.g (E := fun q : M => TangentSpace 𝓘(ℝ, Fin 3 → ℝ) q)).inner y a b := by
  subst hxy
  rfl

variable (hbranch : deriv (deriv (normalAngularRadiusProfile (N := 3) p 0 1)) 0 < 0)
include hbranch

/-- The chart composed with its inverse has identity differential. -/
theorem chart_symm_mfderiv (q : M) (v : TangentSpace 𝓘(ℝ, Fin 3 → ℝ) q) :
    mfderiv 𝓘(ℝ, Fin 3 → ℝ) 𝓘(ℝ, Fin 3 → ℝ) (globalChart hsol hG hψ hbranch)
        ((globalChart hsol hG hψ hbranch).symm q)
        (mfderiv 𝓘(ℝ, Fin 3 → ℝ) 𝓘(ℝ, Fin 3 → ℝ) (globalChart hsol hG hψ hbranch).symm q v) = v := by
  set e := globalChart hsol hG hψ hbranch
  have he : MDifferentiableAt 𝓘(ℝ, Fin 3 → ℝ) 𝓘(ℝ, Fin 3 → ℝ) e (e.symm q) :=
    (e.contMDiff _).mdifferentiableAt (by simp)
  have hes : MDifferentiableAt 𝓘(ℝ, Fin 3 → ℝ) 𝓘(ℝ, Fin 3 → ℝ) e.symm q :=
    (e.symm.contMDiff _).mdifferentiableAt (by simp)
  have hc := mfderiv_comp q he hes
  have hid : (e : (Fin 3 → ℝ) → M) ∘ e.symm = id := funext fun z => e.apply_symm_apply z
  rw [hid, mfderiv_id] at hc
  exact (congrArg (fun L => L v) hc).symm

/-- The conjugated orthogonal maps are isometries. -/
theorem conj_isometry (Q : Matrix (Fin 3) (Fin 3) ℝ)
    (hQ : ∀ i j, ∑ c, Q c i * Q c j = if i = j then 1 else 0) :
    IsRiemannianMetricIsometry (N := 3)
      (fun q => globalChart hsol hG hψ hbranch (Q *ᵥ (globalChart hsol hG hψ hbranch).symm q)) := by
  set e := globalChart hsol hG hψ hbranch
  let L : (Fin 3 → ℝ) →L[ℝ] (Fin 3 → ℝ) := (Matrix.mulVecLin Q).toContinuousLinearMap
  intro q v w
  set x := e.symm q with hx
  have hρ : (fun q => e (Q *ᵥ e.symm q)) = (e : (Fin 3 → ℝ) → M) ∘ (L ∘ e.symm) := rfl
  have he : MDifferentiableAt 𝓘(ℝ, Fin 3 → ℝ) 𝓘(ℝ, Fin 3 → ℝ) e (L x) :=
    (e.contMDiff _).mdifferentiableAt (by simp)
  have hes : MDifferentiableAt 𝓘(ℝ, Fin 3 → ℝ) 𝓘(ℝ, Fin 3 → ℝ) e.symm q :=
    (e.symm.contMDiff _).mdifferentiableAt (by simp)
  have hL : MDifferentiableAt 𝓘(ℝ, Fin 3 → ℝ) 𝓘(ℝ, Fin 3 → ℝ) L x :=
    L.differentiableAt.mdifferentiableAt
  have hLe : MDifferentiableAt 𝓘(ℝ, Fin 3 → ℝ) 𝓘(ℝ, Fin 3 → ℝ) (L ∘ e.symm) q := hL.comp q hes
  have hd : ∀ u, mfderiv 𝓘(ℝ, Fin 3 → ℝ) 𝓘(ℝ, Fin 3 → ℝ) (fun q => e (Q *ᵥ e.symm q)) q u =
      mfderiv 𝓘(ℝ, Fin 3 → ℝ) 𝓘(ℝ, Fin 3 → ℝ) e (L x)
        (L (mfderiv 𝓘(ℝ, Fin 3 → ℝ) 𝓘(ℝ, Fin 3 → ℝ) e.symm q u)) := by
    intro u
    rw [hρ, mfderiv_comp q he hLe, mfderiv_comp q hL hes]
    simp only [mfderiv_eq_fderiv, L.fderiv]
    rfl
  rw [hd v, hd w]
  set u := mfderiv 𝓘(ℝ, Fin 3 → ℝ) 𝓘(ℝ, Fin 3 → ℝ) e.symm q v
  set u' := mfderiv 𝓘(ℝ, Fin 3 → ℝ) 𝓘(ℝ, Fin 3 → ℝ) e.symm q w
  have h1 := normalPullbackMetric_form (framedNormalMap (N := 3) p) (L x) (L u) (L u')
  have h2 := normalPullbackMetric_form (framedNormalMap (N := 3) p) x u u'
  have h3 := hG Q hQ x u u'
  have hv : mfderiv 𝓘(ℝ, Fin 3 → ℝ) 𝓘(ℝ, Fin 3 → ℝ) e x u = v := chart_symm_mfderiv hsol hG hψ hbranch q v
  have hw : mfderiv 𝓘(ℝ, Fin 3 → ℝ) 𝓘(ℝ, Fin 3 → ℝ) e x u' = w :=
    chart_symm_mfderiv hsol hG hψ hbranch q w
  change tensorEvaluation (normalPullbackMetric (framedNormalMap p) (L x)) (L u) (L u') =
    tensorEvaluation (normalPullbackMetric (framedNormalMap p) x) u u' at h3
  have hv' : normalDifferential (framedNormalMap (N := 3) p) x u = v := hv
  have hw' : normalDifferential (framedNormalMap (N := 3) p) x u' = w := hw
  have k2 : (RiemannianBundle.g (E := fun q : M => TangentSpace 𝓘(ℝ, Fin 3 → ℝ) q)).inner
      (framedNormalMap (N := 3) p x) (normalDifferential (framedNormalMap (N := 3) p) x u)
      (normalDifferential (framedNormalMap (N := 3) p) x u') =
      (RiemannianBundle.g (E := fun q : M => TangentSpace 𝓘(ℝ, Fin 3 → ℝ) q)).inner q v w :=
    (congrArg₂ (fun a b => (RiemannianBundle.g (E := fun q : M => TangentSpace 𝓘(ℝ, Fin 3 → ℝ) q)).inner
      (framedNormalMap (N := 3) p x) a b) hv' hw').trans
      (bundle_inner_congr (e.apply_symm_apply q) v w)
  exact h1.symm.trans (h3.trans (h2.trans k2))

/-- The differential of a conjugated orthogonal map. -/
theorem conj_mfderiv (Q : Matrix (Fin 3) (Fin 3) ℝ) (q : M) (u : TangentSpace 𝓘(ℝ, Fin 3 → ℝ) q) :
    mfderiv 𝓘(ℝ, Fin 3 → ℝ) 𝓘(ℝ, Fin 3 → ℝ)
        (fun q => globalChart hsol hG hψ hbranch (Q *ᵥ (globalChart hsol hG hψ hbranch).symm q)) q u =
      mfderiv 𝓘(ℝ, Fin 3 → ℝ) 𝓘(ℝ, Fin 3 → ℝ) (globalChart hsol hG hψ hbranch)
        (Q *ᵥ (globalChart hsol hG hψ hbranch).symm q)
        (Q *ᵥ mfderiv 𝓘(ℝ, Fin 3 → ℝ) 𝓘(ℝ, Fin 3 → ℝ) (globalChart hsol hG hψ hbranch).symm q u) := by
  set e := globalChart hsol hG hψ hbranch
  let L : (Fin 3 → ℝ) →L[ℝ] (Fin 3 → ℝ) := (Matrix.mulVecLin Q).toContinuousLinearMap
  have hρ : (fun q => e (Q *ᵥ e.symm q)) = (e : (Fin 3 → ℝ) → M) ∘ (L ∘ e.symm) := rfl
  have he : MDifferentiableAt 𝓘(ℝ, Fin 3 → ℝ) 𝓘(ℝ, Fin 3 → ℝ) e (L (e.symm q)) :=
    (e.contMDiff _).mdifferentiableAt (by simp)
  have hes : MDifferentiableAt 𝓘(ℝ, Fin 3 → ℝ) 𝓘(ℝ, Fin 3 → ℝ) e.symm q :=
    (e.symm.contMDiff _).mdifferentiableAt (by simp)
  have hL : MDifferentiableAt 𝓘(ℝ, Fin 3 → ℝ) 𝓘(ℝ, Fin 3 → ℝ) L (e.symm q) :=
    L.differentiableAt.mdifferentiableAt
  have hLe : MDifferentiableAt 𝓘(ℝ, Fin 3 → ℝ) 𝓘(ℝ, Fin 3 → ℝ) (L ∘ e.symm) q := hL.comp q hes
  rw [hρ, mfderiv_comp q he hLe, mfderiv_comp q hL hes]
  simp only [mfderiv_eq_fderiv, L.fderiv]
  rfl

theorem chart_symm_tip : (globalChart hsol hG hψ hbranch).symm p = 0 := by
  have h : globalChart hsol hG hψ hbranch 0 = p := framedNormalMap_zero p
  have h1 := (globalChart hsol hG hψ hbranch).symm_apply_apply 0
  rw [h] at h1
  exact h1

/-- The conjugated orthogonal maps act on the tangent space at the tip by the matrix. -/
theorem conj_tangent (Q : Matrix (Fin 3) (Fin 3) ℝ) (x : Fin 3 → ℝ) :
    mfderiv 𝓘(ℝ, Fin 3 → ℝ) 𝓘(ℝ, Fin 3 → ℝ)
        (fun q => globalChart hsol hG hψ hbranch (Q *ᵥ (globalChart hsol hG hψ hbranch).symm q)) p
        (normalFrameEquiv (N := 3) p x) = normalFrameEquiv (N := 3) p (orthoMap Q x) := by
  set e := globalChart hsol hG hψ hbranch
  have hpt : ∀ z : Fin 3 → ℝ, z = 0 →
      (mfderiv 𝓘(ℝ, Fin 3 → ℝ) 𝓘(ℝ, Fin 3 → ℝ) e z : (Fin 3 → ℝ) →L[ℝ] (Fin 3 → ℝ)) =
        normalDifferential (framedNormalMap (N := 3) p) 0 := by
    rintro z rfl
    rfl
  have h0 := chart_symm_tip hsol hG hψ hbranch
  have hinv := chart_symm_mfderiv hsol hG hψ hbranch p (normalFrameEquiv (N := 3) p x)
  have hD0 := congrArg (fun L : (Fin 3 → ℝ) →L[ℝ] (Fin 3 → ℝ) =>
    L (mfderiv 𝓘(ℝ, Fin 3 → ℝ) 𝓘(ℝ, Fin 3 → ℝ) e.symm p (normalFrameEquiv (N := 3) p x)))
    (hpt _ h0)
  have hw : mfderiv 𝓘(ℝ, Fin 3 → ℝ) 𝓘(ℝ, Fin 3 → ℝ) e.symm p (normalFrameEquiv (N := 3) p x) = x := by
    apply (normalFrameEquiv (N := 3) p).injective
    rw [← framedNormalMap_differential_zero]
    exact hD0.symm.trans hinv
  rw [conj_mfderiv hsol hG hψ hbranch Q p, hw]
  have hQ0 : Q *ᵥ e.symm p = 0 := by rw [h0, Matrix.mulVec_zero]
  have hD1 := congrArg (fun L : (Fin 3 → ℝ) →L[ℝ] (Fin 3 → ℝ) => L (Q *ᵥ x)) (hpt _ hQ0)
  exact hD1.trans (framedNormalMap_differential_zero p (Q *ᵥ x))

/-- The orthogonal group acts by isometries through the global normal chart. -/
def invariantAction : GlobalOrthogonalIsometricAction (N := 3) p f where
  hom := normalOrthogonalHom (globalChart hsol hG hψ hbranch).toEquiv
  faithful := normalOrthogonalHom_injective _
  fixed Q := by
    change globalChart hsol hG hψ hbranch ((Q : Matrix (Fin 3) (Fin 3) ℝ) *ᵥ
      (globalChart hsol hG hψ hbranch).symm p) = p
    rw [chart_symm_tip hsol hG hψ hbranch, Matrix.mulVec_zero]
    exact framedNormalMap_zero p
  smooth Q := (globalChart hsol hG hψ hbranch).contMDiff.comp
    ((Matrix.mulVecLin (Q : Matrix (Fin 3) (Fin 3) ℝ)).toContinuousLinearMap.contMDiff.comp
      (globalChart hsol hG hψ hbranch).symm.contMDiff)
  metric Q := conj_isometry hsol hG hψ hbranch (Q : Matrix (Fin 3) (Fin 3) ℝ)
    (orthogonalMatrices_columns Q)
  potential Q q := by
    change f (globalChart hsol hG hψ hbranch ((Q : Matrix (Fin 3) (Fin 3) ℝ) *ᵥ
      (globalChart hsol hG hψ hbranch).symm q)) = f q
    have h := hψ (Q : Matrix (Fin 3) (Fin 3) ℝ) (orthogonalMatrices_columns Q)
      ((globalChart hsol hG hψ hbranch).symm q)
    change f (globalChart hsol hG hψ hbranch (orthoMap (Q : Matrix (Fin 3) (Fin 3) ℝ)
        ((globalChart hsol hG hψ hbranch).symm q))) =
      f (globalChart hsol hG hψ hbranch ((globalChart hsol hG hψ hbranch).symm q)) at h
    exact h.trans (congrArg f ((globalChart hsol hG hψ hbranch).apply_symm_apply q))
  continuous := normalOrthogonalHom_continuous (globalChart hsol hG hψ hbranch).toHomeomorph
  ambient := normalOrthogonalAmbient (globalChart hsol hG hψ hbranch)
  ambient_smooth := normalOrthogonalAmbient_contMDiff (globalChart hsol hG hψ hbranch)
  ambient_eq := fun _ _ => rfl
  tangent Q x := conj_tangent hsol hG hψ hbranch (Q : Matrix (Fin 3) (Fin 3) ℝ) x

end InvariantChart

/-- **The rotational conclusion of the goal from the invariance of the normal coordinates**: a
soliton in the sense of the accepted tree whose metric and potential in normal coordinates at
`p` are invariant under the orthogonal group, with positive Ricci curvature at `p`, satisfies
`RotationalConclusion`. -/
theorem rotationalConclusion_of_invariance [SigmaCompactSpace M] [PreconnectedSpace M]
    {f : M → ℝ} (hsol : IsSteadyGradientRicciSoliton (N := 3) f) {p : M}
    (hG : IsOrthogonallyInvariantTensor (normalPullbackMetric (framedNormalMap (N := 3) p)))
    (hψ : IsOrthogonallyInvariantScalar (fun x => f (framedNormalMap (N := 3) p x)))
    (htip : 0 < tensorEvaluation (riemannianRicciTensor (N := 3) p)
      (normalFrameEquiv p (Pi.single 0 1)) (normalFrameEquiv p (Pi.single 0 1))) :
    BryantVerification.Symmetry.RotationalConclusion f := by
  have hbranch := InvariantChart.branch_of_tip hsol hG hψ htip
  let A := InvariantChart.invariantAction hsol hG hψ hbranch
  exact ⟨p, A.toRotations, A.toRotations_potential, htip⟩

end BryantVerification.GlobalRadialChart