import BryantSymmetry.CylinderTensorRestriction

/-! Height invariance from the vanishing of the covariant derivative along the axis.

`invariant_nabla_axis` (Part 21) shows that a height invariant tensor field on the cylinder
has zero covariant derivative along the axis, for every product metric. Here the converse:

* `axialLift W a`: the vector field `(W, a)` on the cylinder for a vector field `W` on the
  sphere and a constant `a`; `cov_axialLift`: its covariant derivative for a product metric
  is the covariant derivative of `W` on the sphere, so it is parallel along the axis;
* `cylinder_axis_line_const`: a smooth function on the cylinder whose derivative along the
  axis vanishes does not depend on the height;
* **`heightInvariant_of_nabla_axis`**: a tensor field `A` on the cylinder with
  `(∇_{∂z} A)(v) = 0` at every point and for all vectors, for the product metric
  `cylinderMetric g`, is `HeightInvariant` (in the canonical product identification of the
  tangent spaces, the one of Part 21). -/
noncomputable section
open Bundle Manifold Set Filter
open scoped Manifold ContDiff BigOperators Topology
namespace BryantVerification.CylinderTensor
open DifferentialGeometry DifferentialGeometry.Geometry
open DifferentialGeometry.Geometry.Connection DifferentialGeometry.Geometry.Operator
open DifferentialGeometry.Geometry.Curvature DifferentialGeometry.Geometry.Metric
open DifferentialGeometry.PDE.RicciFlow DifferentialGeometry.Tensor0SBundle
open DifferentialGeometry.PDE.RicciFlow.Perelman.KappaSolutions
open BryantVerification.Angular BryantVerification.CylinderVector BryantVerification.Killing
set_option autoImplicit false
set_option backward.isDefEq.respectTransparency false
set_option maxHeartbeats 2400000
private local instance : Fact (Module.finrank ℝ (EuclideanSpace ℝ (Fin 3)) = 2+1) := ⟨by simp⟩
local notation "S" => SpatialNeckSphere
local notation "Cyl" => SpatialNeckCylinder
local notation "Ic" => SpatialNeckCylinderModel
local notation "E₂" => EuclideanSpace ℝ (Fin 2)

open DifferentialGeometry.Tensor.Multilinear

/-- The vector field `(W, a)` on the cylinder: the horizontal lift of a vector field on the
sphere plus a constant multiple of the axial field. -/
def axialLift (W : SphereVector) (a : ℝ) : CylinderSection :=
  horizontalLift W + a • axisSection

theorem axialLift_apply (W : SphereVector) (a : ℝ) (x : Cyl) :
    axialLift W a x = (W x.1,a) := by
  change ((W x.1,(0:ℝ)) + a • ((0:TangentSpace (𝓡 2) x.1),(1:ℝ)) :
    TangentSpace (𝓡 2) x.1 × ℝ) = _
  simp

/-- The covariant derivative of `(W, a)` for a product metric. -/
theorem cov_axialLift (g : SmoothRiemannianMetric (𝓡 2) S)
    (W : SphereVector) (a : ℝ) (x : Cyl) (v : TangentSpace Ic x) :
    LeviCivita (cylinderMetric g) (axialLift W a) x v =
      (LeviCivita g W x.1 v.1,0) := by
  let D := LeviCivita (cylinderMetric g)
  have hh := D.isCovariantDerivativeOnUniv.add
    ((horizontalLift W).contMDiff.mdifferentiableAt (by simp) (x := x))
    ((a • axisSection : CylinderSection).contMDiff.mdifferentiableAt (by simp) (x := x))
  have hs := D.isCovariantDerivativeOnUniv.leibniz (axisSection.contMDiff.mdifferentiableAt (by simp)
    (x := x)) (mdifferentiableAt_const (c := a) (I := Ic))
  change D (axialLift W a) x = _ at hh
  rw [hh]
  change D (horizontalLift W) x v + D (fun y => a • axisSection y) x v = _
  change D (fun y => a • axisSection y) x = _ at hs
  rw [hs, cylinder_cov_horizontal, add_apply, smul_apply, cylinder_cov_axis]
  simp [mvfderiv_const]

/-- **A smooth function on the cylinder with zero derivative along the axis does not depend on
the height.** -/
theorem cylinder_axis_line_const {F : Cyl → ℝ} (hF : ContMDiff Ic 𝓘(ℝ,ℝ) ∞ F)
    (hd : ∀ p : Cyl, mvfderiv Ic F p (axisSection p) = 0) (y : S) (z : ℝ) :
    F (y,z) = F (y,0) := by
  let γ : ℝ → Cyl := fun t => (y,t)
  have hγ : ContMDiff 𝓘(ℝ,ℝ) Ic ∞ γ := contMDiff_const.prodMk contMDiff_id
  have hsm : ContDiff ℝ ∞ (F ∘ γ) := contMDiff_iff_contDiff.mp (hF.comp hγ)
  have hdiff : Differentiable ℝ (F ∘ γ) := hsm.differentiable (by decide)
  have hder : ∀ t : ℝ, deriv (F ∘ γ) t = 0 := by
    intro t
    have hγd : HasMFDerivAt 𝓘(ℝ,ℝ) Ic γ t
        ((0 : TangentSpace 𝓘(ℝ,ℝ) t →L[ℝ] TangentSpace (𝓡 2) y).prod
          (ContinuousLinearMap.id ℝ (TangentSpace 𝓘(ℝ,ℝ) t))) :=
      (hasMFDerivAt_const y t).prodMk (hasMFDerivAt_id t)
    have hc := MDifferentiableAt.mvfderiv_comp_apply (I := 𝓘(ℝ,ℝ)) (J := Ic) (f := γ) (g := F)
      (x := t) ((hF (γ t)).mdifferentiableAt (by simp)) hγd.mdifferentiableAt (1:ℝ)
    rw [hγd.mfderiv] at hc
    have hzero : mvfderiv 𝓘(ℝ,ℝ) (F ∘ γ) t (1:ℝ) = 0 := hc.trans (hd (γ t))
    have hm : mvfderiv 𝓘(ℝ,ℝ) (F ∘ γ) t (1:ℝ) = deriv (F ∘ γ) t := by
      change mfderiv 𝓘(ℝ,ℝ) 𝓘(ℝ,ℝ) (F ∘ γ) t (1:ℝ) = _
      rw [mfderiv_eq_fderiv]
      rfl
    rw [← hm]
    exact hzero
  exact is_const_of_deriv_eq_zero hdiff hder z 0

/-- **Height invariance from the covariant derivative along the axis.** A tensor field on the
cylinder whose covariant derivative along the axis, for a product metric, vanishes on all
vectors is height invariant. -/
theorem heightInvariant_of_nabla_axis {n : ℕ} (g : SmoothRiemannianMetric (𝓡 2) S)
    (A : CylinderCov n)
    (hA : ∀ (x : Cyl) (v : Fin n → TangentSpace Ic x),
      metricNabla0S (cylinderMetric g) A x (Fin.cons (axisSection x) v) = 0) :
    HeightInvariant A := by
  intro y z v
  choose W hW using fun i : Fin n => ContMDiffSection.exists_eq_at
    (I := 𝓡 2) (F := E₂) (V := TangentSpace (𝓡 2)) (n := (⊤ : ℕ∞)) y (v i).1
  let a := fun i => (v i).2
  let V (i : Fin n) := axialLift (W i) (a i)
  have hF : ContMDiff Ic 𝓘(ℝ,ℝ) ∞ (fun p : Cyl => A p (fun i => V i p)) := fun p =>
    TensorMultilinear.contMDiffAt_section_apply (fun p => A p) (A.contMDiff p)
      (fun i p => V i p) (fun i => (V i).contMDiff p)
  have hd : ∀ p : Cyl,
      mvfderiv Ic (fun p : Cyl => A p (fun i => V i p)) p (axisSection p) = 0 := by
    intro p
    have hh := totalNabla0SFun_apply_section n (LeviCivita (cylinderMetric g)) axisSection A p
      (fun i => V i p)
    rw [nabla0SFun_eval_smooth_slots _ axisSection V A p] at hh
    have h0 : totalNabla0SFun n (LeviCivita (cylinderMetric g)) A p
        (Fin.cons (axisSection p) (fun i => V i p)) = 0 := hA p (fun i => V i p)
    rw [h0] at hh
    have hsum : ∑ i, A p (Function.update (fun j => V j p) i
        (LeviCivita (cylinderMetric g) (fun q : Cyl => V i q) p (axisSection p))) = 0 := by
      apply Finset.sum_eq_zero
      intro i _
      apply (A p).map_coord_zero i
      rw [Function.update_self]
      have hc := cov_axialLift g (W i) (a i) p (axisSection p)
      change LeviCivita (cylinderMetric g) (axialLift (W i) (a i)) p (axisSection p) = 0
      rw [hc]
      simp only [axisSection_apply, map_zero]
      rfl
    rw [hsum, sub_zero] at hh
    exact hh.symm
  have hconst := cylinder_axis_line_const hF hd y z
  simp only [V, axialLift_apply] at hconst
  have hv : (fun i => (W i y,a i)) = v := funext fun i => Prod.ext (hW i) rfl
  rw [hv] at hconst
  exact hconst

end BryantVerification.CylinderTensor
