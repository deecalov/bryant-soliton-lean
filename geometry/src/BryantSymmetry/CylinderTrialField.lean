import BryantSymmetry.CylinderGlobalLimit
import BryantSymmetry.FamilyJointSmooth

/-! Smooth trial solutions on the cylinder and their images on the manifold.

To pass from the weak heat system of a chart to the weak equations on the sphere, the limit
is compared with smooth fields that do not depend on the axial coordinate. This module
builds them and computes their defect in the vector heat equation.

* `supCylField`: a section of the cylinder carried to the manifold by the identification `e`,
  in the supnorm model. Its chart coordinates, read back on the cylinder by `cylVector`, are
  the section (`cylVector_supCylField`).
* `trialSection f₁ f₂ υ E₁ E₂ t = (f₁(·,t)E₁ + f₂(·,t)E₂, υ(·,t))` for smooth functions
  `f₁, f₂, υ` on `S² × ℝ` (the second factor is time) and smooth fields `E₁, E₂` of the
  sphere. It is jointly smooth in time and space, and so is its image on the manifold.
* On the shrinking cylinder its time derivative is the vector heat operator minus
  `trialSource`, the pair `((ΔW + W)/(2(1-t)) - ∂ₜW, Δu/(2(1-t)) - ∂ₜu)`
  (`trialSection_hasDerivAt`), and the same holds on the manifold for every metric carried
  by the classified cylinder, with the source carried by `supPush`
  (`supCylField_trial_hasDerivAt`). -/
noncomputable section
set_option autoImplicit false
open Bundle Manifold Set Filter MeasureTheory
open scoped Manifold ContDiff Topology
universe u
namespace BryantVerification.VectorTransport
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Curvature
open DifferentialGeometry.Geometry.Connection DifferentialGeometry.CheegerGromovCompactness
open DifferentialGeometry.Geometry.Operator DifferentialGeometry.Tensor.Coordinates
open DifferentialGeometry.PDE.RicciFlow.Perelman.CanonicalNeighborhood
open DifferentialGeometry.PDE.RicciFlow.Perelman.CanonicalNeighborhood.FiniteHorn
open DifferentialGeometry.PDE.RicciFlow.Surgery.Topology
open DifferentialGeometry.Geometry.Metric DifferentialGeometry.PDE.RicciFlow.Perelman.KappaSolutions
open BryantVerification.CylinderGradient
open BryantVerification.ParabolicLp BryantVerification.Killing
open BryantVerification.CGHCoordinates BryantVerification.UpstreamAdapter BryantVerification.Symmetry
open BryantVerification.CylinderVector BryantVerification.Angular
set_option maxHeartbeats 1600000
set_option backward.isDefEq.respectTransparency false
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace
local notation "E3" => EuclideanSpace ℝ (Fin 3)
local notation "E2" => EuclideanSpace ℝ (Fin 2)
private local instance : Fact (Module.finrank ℝ (EuclideanSpace ℝ (Fin 3)) = 2+1) := ⟨by simp⟩
private local instance : NeZero (Module.finrank ℝ (EuclideanSpace ℝ (Fin 2) × ℝ)) := ⟨by simp⟩
private local instance : ∀ y : SpatialNeckSphere, NormedAddCommGroup (TangentSpace (𝓡 2) y) :=
  fun _ => inferInstanceAs (NormedAddCommGroup (EuclideanSpace ℝ (Fin 2)))
private local instance : ∀ y : SpatialNeckSphere, NormedSpace ℝ (TangentSpace (𝓡 2) y) :=
  fun _ => inferInstanceAs (NormedSpace ℝ (EuclideanSpace ℝ (Fin 2)))

/-! ### The trial family on the cylinder -/

section Sphere

/-- A smooth function on `S² × ℝ` at a fixed value of the second coordinate. -/
def timeSlice (f : C^∞⟮SpatialNeckCylinderModel, SpatialNeckCylinder; ℝ⟯) (t : ℝ) :
    C^∞⟮𝓡 2, SpatialNeckSphere; ℝ⟯ :=
  ⟨fun θ => f (θ, t), f.contMDiff.comp (contMDiff_id.prodMk contMDiff_const)⟩

@[simp] theorem timeSlice_apply (f : C^∞⟮SpatialNeckCylinderModel, SpatialNeckCylinder; ℝ⟯)
    (t : ℝ) (θ : SpatialNeckSphere) : timeSlice f t θ = f (θ, t) := rfl

/-- The derivative of a function on `S² × ℝ` in the second coordinate. -/
def timeDeriv (f : C^∞⟮SpatialNeckCylinderModel, SpatialNeckCylinder; ℝ⟯)
    (q : SpatialNeckCylinder) : ℝ :=
  deriv (fun s => f (q.1, s)) q.2

theorem timeSlice_hasDerivAt (f : C^∞⟮SpatialNeckCylinderModel, SpatialNeckCylinder; ℝ⟯)
    (θ : SpatialNeckSphere) (t : ℝ) :
    HasDerivAt (fun s => f (θ, s)) (timeDeriv f (θ, t)) t := by
  have h : ContMDiff 𝓘(ℝ) 𝓘(ℝ) ∞ (fun s : ℝ => f (θ, s)) :=
    f.contMDiff.comp (contMDiff_const.prodMk contMDiff_id)
  exact ((contMDiff_iff_contDiff.mp h).differentiable (by simp) t).hasDerivAt

/-- The tangential part of the trial family: `f₁(·,t) E₁ + f₂(·,t) E₂`. -/
def trialW (f₁ f₂ : C^∞⟮SpatialNeckCylinderModel, SpatialNeckCylinder; ℝ⟯)
    (E₁ E₂ : SphereVector) (t : ℝ) : SphereVector :=
  ⟨fun θ => f₁ (θ, t) • E₁ θ + f₂ (θ, t) • E₂ θ,
    ((timeSlice f₁ t).contMDiff.smul_section E₁.contMDiff).add_section
      ((timeSlice f₂ t).contMDiff.smul_section E₂.contMDiff)⟩

@[simp] theorem trialW_apply (f₁ f₂ : C^∞⟮SpatialNeckCylinderModel, SpatialNeckCylinder; ℝ⟯)
    (E₁ E₂ : SphereVector) (t : ℝ) (θ : SpatialNeckSphere) :
    trialW f₁ f₂ E₁ E₂ t θ = f₁ (θ, t) • E₁ θ + f₂ (θ, t) • E₂ θ := rfl

/-- The trial family on the cylinder. -/
def trialSection (f₁ f₂ υ : C^∞⟮SpatialNeckCylinderModel, SpatialNeckCylinder; ℝ⟯)
    (E₁ E₂ : SphereVector) (t : ℝ) : CylinderSection :=
  splitField (trialW f₁ f₂ E₁ E₂ t) (timeSlice υ t)

theorem trialSection_apply (f₁ f₂ υ : C^∞⟮SpatialNeckCylinderModel, SpatialNeckCylinder; ℝ⟯)
    (E₁ E₂ : SphereVector) (t : ℝ) (q : SpatialNeckCylinder) :
    trialSection f₁ f₂ υ E₁ E₂ t q =
      (f₁ (q.1, t) • E₁ q.1 + f₂ (q.1, t) • E₂ q.1, υ (q.1, t)) := by
  unfold trialSection
  rw [splitField_apply]
  rfl

/-- The tangential part of the defect of the trial family in the split equations. -/
def trialSourceS (f₁ f₂ : C^∞⟮SpatialNeckCylinderModel, SpatialNeckCylinder; ℝ⟯)
    (E₁ E₂ : SphereVector) (t : ℝ) (θ : SpatialNeckSphere) : TangentSpace (𝓡 2) θ :=
  (2*(1-t))⁻¹ • (rawBundleConnLap roundAngularMetric (LeviCivita roundAngularMetric)
      (trialW f₁ f₂ E₁ E₂ t) θ + trialW f₁ f₂ E₁ E₂ t θ) -
    (timeDeriv f₁ (θ, t) • E₁ θ + timeDeriv f₂ (θ, t) • E₂ θ)

/-- The axial part of the defect of the trial family in the split equations. -/
def trialSourceZ (υ : C^∞⟮SpatialNeckCylinderModel, SpatialNeckCylinder; ℝ⟯) (t : ℝ)
    (θ : SpatialNeckSphere) : ℝ :=
  ΔG roundAngularMetric (timeSlice υ t) θ/(2*(1-t)) - timeDeriv υ (θ, t)

/-- The defect of the trial family in the vector heat equation of the shrinking cylinder. -/
def trialSource (f₁ f₂ υ : C^∞⟮SpatialNeckCylinderModel, SpatialNeckCylinder; ℝ⟯)
    (E₁ E₂ : SphereVector) (t : ℝ) (q : SpatialNeckCylinder) :
    TangentSpace SpatialNeckCylinderModel q :=
  (trialSourceS f₁ f₂ E₁ E₂ t q.1, trialSourceZ υ t q.1)

/-- The trial family is jointly smooth on the cylinder. -/
theorem trialSection_jointSmooth
    (f₁ f₂ υ : C^∞⟮SpatialNeckCylinderModel, SpatialNeckCylinder; ℝ⟯) (E₁ E₂ : SphereVector) :
    FamilyJointSmooth SpatialNeckCylinderModel
      (fun t q => trialSection f₁ f₂ υ E₁ E₂ t q) := by
  have hc : ∀ f : C^∞⟮SpatialNeckCylinderModel, SpatialNeckCylinder; ℝ⟯,
      ContMDiff (𝓘(ℝ).prod SpatialNeckCylinderModel) 𝓘(ℝ) ∞
        (fun p : ℝ × SpatialNeckCylinder => f (p.2.1, p.1)) := fun f =>
    f.contMDiff.comp ((contMDiff_fst.comp contMDiff_snd).prodMk contMDiff_fst)
  have h := (((familyJointSmooth_const (horizontalLift E₁)).smul (hc f₁)).add
    ((familyJointSmooth_const (horizontalLift E₂)).smul (hc f₂))).add
    ((familyJointSmooth_const axisSection).smul (hc υ))
  unfold FamilyJointSmooth at h ⊢
  refine h.congr (fun p => ?_)
  congr 1
  change (trialSection f₁ f₂ υ E₁ E₂ p.1 p.2 : E2 × ℝ) =
    f₁ (p.2.1, p.1) • ((E₁ p.2.1, (0:ℝ)) : E2 × ℝ) +
      f₂ (p.2.1, p.1) • ((E₂ p.2.1, (0:ℝ)) : E2 × ℝ) +
      υ (p.2.1, p.1) • (((0 : E2), (1:ℝ)) : E2 × ℝ)
  rw [trialSection_apply]
  change ((f₁ (p.2.1, p.1) • E₁ p.2.1 + f₂ (p.2.1, p.1) • E₂ p.2.1, υ (p.2.1, p.1)) :
      E2 × ℝ) =
    f₁ (p.2.1, p.1) • ((E₁ p.2.1, (0:ℝ)) : E2 × ℝ) +
      f₂ (p.2.1, p.1) • ((E₂ p.2.1, (0:ℝ)) : E2 × ℝ) +
      υ (p.2.1, p.1) • (((0 : E2), (1:ℝ)) : E2 × ℝ)
  simp only [Prod.smul_mk, Prod.mk_add_mk, smul_zero, add_zero, smul_eq_mul, mul_one, mul_zero,
    zero_add]

/-- **The trial family in the vector heat equation of the shrinking cylinder.** -/
theorem trialSection_hasDerivAt
    (f₁ f₂ υ : C^∞⟮SpatialNeckCylinderModel, SpatialNeckCylinder; ℝ⟯) (E₁ E₂ : SphereVector)
    (t : ℝ) (ht : t < 1) (q : SpatialNeckCylinder) :
    HasDerivAt (fun s => trialSection f₁ f₂ υ E₁ E₂ s q)
      (heatVector (shrinkingCylinderMetric t ht) (trialSection f₁ f₂ υ E₁ E₂ t) q -
        trialSource f₁ f₂ υ E₁ E₂ t q) t := by
  have hd : HasDerivAt (fun s => ((f₁ (q.1, s) • E₁ q.1 + f₂ (q.1, s) • E₂ q.1, υ (q.1, s)) :
      TangentSpace (𝓡 2) q.1 × ℝ))
      (timeDeriv f₁ (q.1, t) • E₁ q.1 + timeDeriv f₂ (q.1, t) • E₂ q.1,
        timeDeriv υ (q.1, t)) t :=
    (((timeSlice_hasDerivAt f₁ q.1 t).smul_const (E₁ q.1)).add
      ((timeSlice_hasDerivAt f₂ q.1 t).smul_const (E₂ q.1))).prodMk
      (timeSlice_hasDerivAt υ q.1 t)
  have hfun : (fun s => trialSection f₁ f₂ υ E₁ E₂ s q) =
      fun s => ((f₁ (q.1, s) • E₁ q.1 + f₂ (q.1, s) • E₂ q.1, υ (q.1, s)) :
        TangentSpace (𝓡 2) q.1 × ℝ) :=
    funext fun s => trialSection_apply f₁ f₂ υ E₁ E₂ s q
  have hop := shrinking_vector_operator_split t ht (trialW f₁ f₂ E₁ E₂ t) (timeSlice υ t) q
  have hval : heatVector (shrinkingCylinderMetric t ht) (trialSection f₁ f₂ υ E₁ E₂ t) q -
      trialSource f₁ f₂ υ E₁ E₂ t q =
      ((timeDeriv f₁ (q.1, t) • E₁ q.1 + timeDeriv f₂ (q.1, t) • E₂ q.1,
        timeDeriv υ (q.1, t)) : TangentSpace (𝓡 2) q.1 × ℝ) := by
    unfold heatVector trialSection
    rw [hop]
    unfold trialSource trialSourceS trialSourceZ
    change (((2*(1-t))⁻¹ • (rawBundleConnLap roundAngularMetric (LeviCivita roundAngularMetric)
        (trialW f₁ f₂ E₁ E₂ t) q.1 + trialW f₁ f₂ E₁ E₂ t q.1),
        ΔG roundAngularMetric (timeSlice υ t) q.1/(2*(1-t))) : TangentSpace (𝓡 2) q.1 × ℝ) -
      ((2*(1-t))⁻¹ • (rawBundleConnLap roundAngularMetric (LeviCivita roundAngularMetric)
        (trialW f₁ f₂ E₁ E₂ t) q.1 + trialW f₁ f₂ E₁ E₂ t q.1) -
        (timeDeriv f₁ (q.1, t) • E₁ q.1 + timeDeriv f₂ (q.1, t) • E₂ q.1),
        ΔG roundAngularMetric (timeSlice υ t) q.1/(2*(1-t)) - timeDeriv υ (q.1, t)) = _
    rw [Prod.mk_sub_mk, sub_sub_cancel, sub_sub_cancel]
  rw [hfun, hval]
  exact hd

end Sphere

/-! ### Transport to the manifold -/

section Manifold

variable {N : Type*} [TopologicalSpace N] [ChartedSpace (EuclideanSpace ℝ (Fin 3)) N]
  [IsManifold I3 ∞ N] [T2Space N]

attribute [local instance] cghSupCharted cghSup_isManifold

variable (e : SpatialNeckCylinder ≃ₘ⟮SpatialNeckCylinderModel, I3⟯ N)

/-- A section of the cylinder carried to the manifold, in the supnorm model. -/
def supCylField (S : CylinderSection) : SmoothVectorField N :=
  pullbackVector (cghSupEquiv N) (pullbackVector e.symm S)

omit [T2Space N] in
/-- The axial field is the image of the axial section. -/
theorem supAxisField_eq_supCylField : supAxisField e = supCylField e axisSection := rfl

/-- A tangent vector of the cylinder at `e⁻¹ x` carried to `x`, in the supnorm model. -/
def supPush (x : N) (v : TangentSpace SpatialNeckCylinderModel (e.symm x)) :
    TangentSpace (model 3) x :=
  (mfderiv (model 3) I3 (cghSupEquiv N) x).inverse
    ((mfderiv I3 SpatialNeckCylinderModel e.symm x).inverse v)

omit [T2Space N] in
/-- The image of a section at a point is the image of its value. -/
theorem supCylField_apply (S : CylinderSection) (x : N) :
    supCylField e S x = supPush e x (S (e.symm x)) := by
  have h1 := pullbackVector_transport (cghSupEquiv N) (pullbackVector e.symm S) x
  have h2 := pullbackVector_transport e.symm S x
  have h3 := congrArg (mfderiv (model 3) I3 (cghSupEquiv N) x).inverse h1
  rw [(diffeomorph_derivative_isInvertible (cghSupEquiv N) x).inverse_apply_self] at h3
  have h4 := congrArg (mfderiv I3 SpatialNeckCylinderModel e.symm x).inverse h2
  rw [(diffeomorph_derivative_isInvertible e.symm x).inverse_apply_self] at h4
  unfold supCylField supPush
  rw [h3]
  exact congrArg (mfderiv (model 3) I3 (cghSupEquiv N) x).inverse h4

omit [T2Space N] in
/-- **The chart coordinates of a carried vector, read back on the cylinder.** -/
theorem cylVector_supPush (α : N) {y : Model 3} (hy : y ∈ (extChartAt (model 3) α).target)
    (v : TangentSpace SpatialNeckCylinderModel (e.symm ((extChartAt (model 3) α).symm y))) :
    (cylVector e α y (trivToE (model 3) α ((extChartAt (model 3) α).symm y)
      (supPush e ((extChartAt (model 3) α).symm y) v)) : E2 × ℝ) = v := by
  have hb := chartLeviCivitaGoodSet_mem_baseSet (chart_point_good α hy)
  unfold cylVector
  rw [trivFromE_trivToE (model 3) α hb]
  have hr : (r17EuclideanEquiv (supPush e ((extChartAt (model 3) α).symm y) v) : E3) =
      (mfderiv I3 SpatialNeckCylinderModel e.symm ((extChartAt (model 3) α).symm y)).inverse v := by
    have h := (diffeomorph_derivative_isInvertible (cghSupEquiv N)
      ((extChartAt (model 3) α).symm y)).self_apply_inverse
      ((mfderiv I3 SpatialNeckCylinderModel e.symm ((extChartAt (model 3) α).symm y)).inverse v)
    rw [cghSupEquiv_mfderiv] at h
    unfold supPush
    rw [cghSupEquiv_mfderiv]
    exact h
  rw [hr]
  exact (diffeomorph_derivative_isInvertible e.symm
    ((extChartAt (model 3) α).symm y)).self_apply_inverse v

omit [T2Space N] in
/-- The chart coordinates of a carried section, read back on the cylinder, are the section. -/
theorem cylVector_supCylField (S : CylinderSection) (α : N) {y : Model 3}
    (hy : y ∈ (extChartAt (model 3) α).target) :
    (cylVector e α y (localVectorCoordinates α (supCylField e S) y) : E2 × ℝ) =
      S (e.symm ((extChartAt (model 3) α).symm y)) := by
  have hx : (extChartAt (model 3) α).symm y ∈ (extChartAt (model 3) α).source :=
    (extChartAt (model 3) α).map_target hy
  have hc : localVectorCoordinates α (supCylField e S) y =
      trivToE (model 3) α ((extChartAt (model 3) α).symm y)
        (supCylField e S ((extChartAt (model 3) α).symm y)) := by
    have h := localVectorCoordinates_at α (supCylField e S) hx
    rwa [(extChartAt (model 3) α).right_inv hy] at h
  rw [hc, supCylField_apply]
  exact cylVector_supPush e α hy _

omit [T2Space N] in
/-- The image of a jointly smooth family of sections of the cylinder is jointly smooth. -/
theorem supCylField_jointSmooth (S : ℝ → CylinderSection)
    (hS : FamilyJointSmooth SpatialNeckCylinderModel (fun t q => S t q)) :
    ContMDiff (𝓘(ℝ).prod (model 3)) (model 3).tangent ∞
      (fun p : ℝ × N => (⟨p.2, supCylField e (S p.1) p.2⟩ : TangentBundle (model 3) N)) :=
  fixed_pullbackVector_family_smooth (cghSupEquiv N) (fun t => pullbackVector e.symm (S t))
    (fixed_pullbackVector_family_smooth e.symm S hS)

/-- **The trial family on the manifold in the vector heat equation** of a metric carried by
the classified cylinder at time `t`. -/
theorem supCylField_trial_hasDerivAt
    (f₁ f₂ υ : C^∞⟮SpatialNeckCylinderModel, SpatialNeckCylinder; ℝ⟯) (E₁ E₂ : SphereVector)
    (γ : SmoothRiemannianMetric I3 N) (t : ℝ) (ht : t < 1)
    (hmodel : Diffeomorph.pullbackMetricCross γ e = scalarOneShrinkingCylinderMetric t ht)
    (x : N) :
    HasDerivAt (fun s => supCylField e (trialSection f₁ f₂ υ E₁ E₂ s) x)
      (heatVector (supMetric γ) (supCylField e (trialSection f₁ f₂ υ E₁ E₂ t)) x -
        supPush e x (trialSource f₁ f₂ υ E₁ E₂ t (e.symm x))) t := by
  have hγ : Diffeomorph.pullbackMetricCross (shrinkingCylinderMetric t ht) e.symm = γ := by
    rw [← scalarOneShrinkingCylinderMetric_eq_shrinking]
    exact Diffeomorph.pullbackMetricCross_symm_eq_iff.mp hmodel
  have h1 := pullbackVector_heat_rough (shrinkingCylinderMetric t ht) e.symm
    (fun s => trialSection f₁ f₂ υ E₁ E₂ s) t x (trialSource f₁ f₂ υ E₁ E₂ t (e.symm x))
    (trialSection_hasDerivAt f₁ f₂ υ E₁ E₂ t ht (e.symm x))
  rw [hγ] at h1
  exact pullbackVector_heat_rough γ (cghSupEquiv N)
    (fun s => pullbackVector e.symm (trialSection f₁ f₂ υ E₁ E₂ s)) t x
    ((mfderiv I3 SpatialNeckCylinderModel e.symm x).inverse
      (trialSource f₁ f₂ υ E₁ E₂ t (e.symm x))) h1

end Manifold

end BryantVerification.VectorTransport
