import BryantSymmetry.CylinderTraceSliceBound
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

abbrev SphereCov (n : ℕ) := Tensor0SField (I := 𝓡 2) (M := S) (n := ∞) n
abbrev CylinderCov (n : ℕ) := Tensor0SField (I := Ic) (M := Cyl) (n := ∞) n

/-- Translation invariance in the canonical product tangent identification. -/
def HeightInvariant {n : ℕ} (A : CylinderCov n) : Prop :=
  ∀ (y : S) (z : ℝ) (v : Fin n → TangentSpace Ic (y,z)), A (y,z) v = A (y,0) v

/-- Restriction to the central sphere, putting a horizontal vector in each slot. -/
def sphereRestriction {n : ℕ} (A : CylinderCov n) : SphereCov n :=
  ⟨fun y => (A (y,0)).compContinuousLinearMap
      (fun _ => ContinuousLinearMap.inl ℝ (TangentSpace (𝓡 2) y) ℝ), by
    let b := Module.finBasis ℝ E₂
    refine (contMDiff_multilinearSection_iff_coord (TangentSpace (𝓡 2)) ∞ b _).mpr ?_
    intro σ p
    let e := trivializationAt E₂ (TangentSpace (𝓡 2) : S → Type _) p
    let V (i : Fin n) (y : S) := e.symmL ℝ y (b (σ i))
    have hV (i : Fin n) : ContMDiffAt (𝓡 2) (𝓡 2).tangent ∞ (T% (V i)) p :=
      (e.contMDiffOn_symmL_section (b (σ i))).contMDiffAt
        (e.open_baseSet.mem_nhds (mem_baseSet_trivializationAt _ _ _))
    let W (i : Fin n) (x : Cyl) : TangentSpace Ic x := (V i x.1,0)
    have hW (i : Fin n) : ContMDiffAt Ic (Ic).tangent ∞ (T% (W i)) (p,0) := by
      let Z : ContMDiffSection 𝓘(ℝ) ℝ ∞ (TangentSpace 𝓘(ℝ) : ℝ → Type _) := 0
      exact (contMDiff_equivTangentBundleProd_symm (I := 𝓡 2) (I' := 𝓘(ℝ))
        (M := S) (M' := ℝ)).contMDiffAt.comp _ ((hV i).prodMap Z.contMDiff.contMDiffAt)
    have h := (TensorMultilinear.contMDiffAt_section_apply (fun x => A x) (A.contMDiff (p,0))
      W hW).comp p (contMDiffAt_id.prodMk (contMDiffAt_const (c := (0:ℝ))))
    simp only [continuousMultilinearMap_basis_repr]
    exact h⟩

@[simp] theorem sphereRestriction_apply {n : ℕ} (A : CylinderCov n) (y : S)
    (v : Fin n → TangentSpace (𝓡 2) y) :
    sphereRestriction A y v = A (y,0) (fun i => (v i,0)) := rfl

private def constantAxialLift (W : SphereVector) (a : ℝ) : CylinderSection :=
  horizontalLift W + a • axisSection

private theorem constantAxialLift_apply (W : SphereVector) (a : ℝ) (x : Cyl) :
    constantAxialLift W a x = (W x.1,a) := by
  change ((W x.1,(0:ℝ)) + a • ((0:TangentSpace (𝓡 2) x.1),(1:ℝ)) :
    TangentSpace (𝓡 2) x.1 × ℝ) = _
  simp

private theorem cov_constantAxialLift (g : SmoothRiemannianMetric (𝓡 2) S)
    (W : SphereVector) (a : ℝ) (x : Cyl) (v : TangentSpace Ic x) :
    LeviCivita (cylinderMetric g) (constantAxialLift W a) x v =
      (LeviCivita g W x.1 v.1,0) := by
  let D := LeviCivita (cylinderMetric g)
  have hh := D.isCovariantDerivativeOnUniv.add
    ((horizontalLift W).contMDiff.mdifferentiableAt (by simp) (x := x))
    ((a • axisSection : CylinderSection).contMDiff.mdifferentiableAt (by simp) (x := x))
  have hs := D.isCovariantDerivativeOnUniv.leibniz (axisSection.contMDiff.mdifferentiableAt (by simp)
    (x := x)) (mdifferentiableAt_const (c := a) (I := Ic))
  change D (constantAxialLift W a) x = _ at hh
  rw [hh]
  change D (horizontalLift W) x v + D (fun y => a • axisSection y) x v = _
  change D (fun y => a • axisSection y) x = _ at hs
  rw [hs, cylinder_cov_horizontal, add_apply, smul_apply, cylinder_cov_axis]
  simp [mvfderiv_const]

/-- The first covariant derivative on lifted, height-independent test fields.
The scalar derivative and every correction slot use the round factor's connection. -/
private theorem cylinder_nabla_product_tests {n : ℕ} (g : SmoothRiemannianMetric (𝓡 2) S)
    (A : CylinderCov n) (hi : HeightInvariant A) (x : Cyl) (d : TangentSpace Ic x)
    (W : Fin n → SphereVector) (a : Fin n → ℝ) :
    metricNabla0S (cylinderMetric g) A x (Fin.cons d (fun i => (W i x.1,a i))) =
      mvfderiv (𝓡 2) (fun y : S => A (y,0) (fun i => (W i y,a i))) x.1 d.1 -
      ∑ i, A (x.1,0) (Function.update (fun j => (W j x.1,a j)) i
        (LeviCivita g (W i) x.1 d.1, (0:ℝ))) := by
  let V (i : Fin n) := constantAxialLift (W i) (a i)
  obtain ⟨X,hX⟩ := ContMDiffSection.exists_eq_at (I := Ic) (F := E₂ × ℝ)
    (V := TangentSpace Ic) (n := (⊤ : ℕ∞)) x d
  have hh := totalNabla0SFun_apply_section n (LeviCivita (cylinderMetric g)) X A x (fun i => V i x)
  rw [nabla0SFun_eval_smooth_slots _ X V A x, hX] at hh
  have he : (fun p => A p (fun i => V i p)) =
      (fun p : Cyl => A (p.1,0) (fun i => (W i p.1,a i))) := by
    funext p
    simp only [V, constantAxialLift_apply]
    exact hi p.1 p.2 _
  let f : C^∞⟮𝓡 2,S;ℝ⟯ := ⟨fun y => A (y,0) (fun i => (W i y,a i)), by
    intro y
    have h := (TensorMultilinear.contMDiffAt_section_apply (fun p => A p) (A.contMDiff (y,0))
      (fun i p => V i p) (fun i => (V i).contMDiff (y,0))).comp y
      (contMDiffAt_id.prodMk (contMDiffAt_const (c := (0:ℝ))))
    change ContMDiffAt (𝓡 2) 𝓘(ℝ,ℝ) ∞ (fun y => A (y,0) (fun i => V i (y,0))) y at h
    simpa only [V, constantAxialLift_apply] using h⟩
  rw [he] at hh
  have hd : mvfderiv Ic (fun p : Cyl => A (p.1,0) (fun i => (W i p.1,a i))) x d =
      mvfderiv (𝓡 2) (fun y : S => A (y,0) (fun i => (W i y,a i))) x.1 d.1 :=
    cylinder_scalar_fst_derivative f x d
  rw [hd] at hh
  simp only [V, constantAxialLift_apply] at hh
  change totalNabla0SFun n (LeviCivita (cylinderMetric g)) A x _ = _
  rw [hh]
  congr 1
  apply Finset.sum_congr rfl
  intro i _
  have hc := cov_constantAxialLift g (W i) (a i) x d
  have hf : (⇑(constantAxialLift (W i) (a i))) = (fun p : Cyl => ((W i) p.1,a i)) :=
    funext (constantAxialLift_apply (W i) (a i))
  rw [hf] at hc
  rw [hc]
  exact hi x.1 x.2 _

theorem heightInvariant_nabla {n : ℕ} (g : SmoothRiemannianMetric (𝓡 2) S)
    (A : CylinderCov n) (hi : HeightInvariant A) :
    HeightInvariant (metricNabla0S (cylinderMetric g) A) := by
  intro y z v
  choose W hW using fun i : Fin n => ContMDiffSection.exists_eq_at
    (I := 𝓡 2) (F := E₂) (V := TangentSpace (𝓡 2)) (n := (⊤ : ℕ∞)) y ((Fin.tail v i).1)
  let a := fun i => (Fin.tail v i).2
  have hv : Fin.cons (v 0) (fun i => (W i y,a i)) = v := by
    rw [← Fin.cons_self_tail v]
    congr 1
    funext i
    exact Prod.ext (hW i) rfl
  rw [← hv, cylinder_nabla_product_tests g A hi (y,z) (v 0) W a,
    cylinder_nabla_product_tests g A hi (y,0) (v 0) W a]

theorem invariant_nabla_axis {n : ℕ} (g : SmoothRiemannianMetric (𝓡 2) S)
    (A : CylinderCov n) (hi : HeightInvariant A) (x : Cyl) (v : Fin n → TangentSpace Ic x) :
    metricNabla0S (cylinderMetric g) A x (Fin.cons (axisSection x) v) = 0 := by
  choose W hW using fun i : Fin n => ContMDiffSection.exists_eq_at
    (I := 𝓡 2) (F := E₂) (V := TangentSpace (𝓡 2)) (n := (⊤ : ℕ∞)) x.1 (v i).1
  let a := fun i => (v i).2
  have hv : (fun i => (W i x.1,a i)) = v := funext fun i => Prod.ext (hW i) rfl
  rw [← hv, cylinder_nabla_product_tests g A hi x (axisSection x) W a]
  simp only [axisSection_apply, map_zero, zero_sub, neg_eq_zero]
  apply Finset.sum_eq_zero
  intro i _
  apply (A (x.1,0)).map_coord_zero i
  rw [Function.update_self]
  rfl

/-- On a horizontal slot the covariant derivative at height zero is the
covariant derivative of the restricted sphere tensor. -/
theorem sphereRestriction_nabla {n : ℕ} (g : SmoothRiemannianMetric (𝓡 2) S)
    (A : CylinderCov n) (hi : HeightInvariant A) :
    sphereRestriction (metricNabla0S (cylinderMetric g) A) = metricNabla0S g (sphereRestriction A) := by
  apply DFunLike.ext
  intro y
  apply ContinuousMultilinearMap.ext
  intro v
  choose W hW using fun i : Fin n => ContMDiffSection.exists_eq_at
    (I := 𝓡 2) (F := E₂) (V := TangentSpace (𝓡 2)) (n := (⊤ : ℕ∞)) y (Fin.tail v i)
  obtain ⟨X,hX⟩ := ContMDiffSection.exists_eq_at (I := 𝓡 2) (F := E₂)
    (V := TangentSpace (𝓡 2)) (n := (⊤ : ℕ∞)) y (v 0)
  have hv : Fin.cons (X y) (fun i => W i y) = v := by
    rw [hX, show (fun i => W i y) = Fin.tail v from funext hW, Fin.cons_self_tail]
  have hc : (fun i => ((v i),(0:ℝ))) = Fin.cons (X y,0) (fun i => (W i y,0)) := by
    funext i
    refine Fin.cases ?_ (fun j => ?_) i
    · simp [hX]
    · simp [hW, Fin.tail]
  have hs := totalNabla0SFun_apply_section n (LeviCivita g) X (sphereRestriction A) y (fun i => W i y)
  rw [nabla0SFun_eval_smooth_slots _ X W (sphereRestriction A), hv] at hs
  change sphereRestriction (metricNabla0S (cylinderMetric g) A) y v = totalNabla0SFun n (LeviCivita g) (sphereRestriction A) y v
  rw [sphereRestriction_apply, hc, cylinder_nabla_product_tests g A hi (y,0) (X y,0) W (fun _ => 0), hs]
  simp only [sphereRestriction_apply]
  congr 1
  apply Finset.sum_congr rfl
  intro i _
  congr 1
  funext j
  by_cases h : j=i <;> simp [h]

def productBasis {ι : Type*} {x : Cyl} (b : Module.Basis ι ℝ (TangentSpace (𝓡 2) x.1)) :
    Module.Basis (ι ⊕ Unit) ℝ (TangentSpace Ic x) := by
  with_unfolding_all exact b.prod (Module.Basis.singleton Unit ℝ)

theorem productBasis_inl {ι : Type*} {x : Cyl} (b : Module.Basis ι ℝ (TangentSpace (𝓡 2) x.1)) (i : ι) :
    productBasis (x := x) b (Sum.inl i) = (b i,0) :=
  Prod.ext (b.prod_apply_inl_fst (Module.Basis.singleton Unit ℝ) i)
    (b.prod_apply_inl_snd (Module.Basis.singleton Unit ℝ) i)

theorem productBasis_inr {ι : Type*} {x : Cyl} (b : Module.Basis ι ℝ (TangentSpace (𝓡 2) x.1)) (i : Unit) :
    productBasis (x := x) b (Sum.inr i) = (0,1) :=
  Prod.ext (b.prod_apply_inr_fst (Module.Basis.singleton Unit ℝ) i)
    ((b.prod_apply_inr_snd (Module.Basis.singleton Unit ℝ) i).trans (Module.Basis.singleton_apply Unit ℝ i))

theorem productBasis_orthonormal {ι : Type*} [DecidableEq ι] (g : SmoothRiemannianMetric (𝓡 2) S)
    (x : Cyl) (b : Module.Basis ι ℝ (TangentSpace (𝓡 2) x.1))
    (hb : ∀ i j, g.inner x.1 (b i) (b j) = if i=j then (1:ℝ) else 0) :
    ∀ i j, (cylinderMetric g).inner x (productBasis b i) (productBasis b j) = if i=j then (1:ℝ) else 0 := by
  intro i j
  rcases i with i | i <;> rcases j with j | j
  · simpa [productBasis_inl] using hb i j
  · simp [productBasis_inl,productBasis_inr]
  · simp [productBasis_inl,productBasis_inr]
  · simp [productBasis_inr,Subsingleton.elim i j]

theorem sphereRestriction_roughLap {n : ℕ} (g : SmoothRiemannianMetric (𝓡 2) S)
    (A : CylinderCov n) (hi : HeightInvariant A) :
    sphereRestriction (roughLap0SField (cylinderMetric g) A) = roughLap0SField g (sphereRestriction A) := by
  classical
  apply DFunLike.ext
  intro y
  apply ContinuousMultilinearMap.ext
  intro v
  let x : Cyl := (y,0)
  let D := metricNabla0S (cylinderMetric g) A
  let T := metricNabla0S (cylinderMetric g) D
  have hD := heightInvariant_nabla g A hi
  have hT : sphereRestriction T = metricNabla0S g (metricNabla0S g (sphereRestriction A)) := by
    rw [show sphereRestriction T = _ from sphereRestriction_nabla g D hD, sphereRestriction_nabla g A hi]
  obtain ⟨b,hb⟩ := exists_orthonormal_basis g y
  let B := productBasis (x := x) b
  change metricTraceFirstTwo0STensor (cylinderMetric g) (T x) (fun i => (v i,0)) =
    metricTraceFirstTwo0STensor g (metricNabla0S g (metricNabla0S g (sphereRestriction A)) y) v
  rw [metricTrace_orthonormal _ x B (productBasis_orthonormal g x b hb),
    metricTrace_orthonormal _ y b hb, Fintype.sum_sum_type]
  have haxis : T x (Fin.cons (axisSection x) (Fin.cons (axisSection x) (fun i => (v i,0)))) = 0 :=
    invariant_nabla_axis g D hD x _
  simp only [B, productBasis_inl, productBasis_inr, Fintype.sum_unique]
  change _ + T x (Fin.cons (axisSection x) (Fin.cons (axisSection x) _)) = _
  rw [haxis, add_zero, ← hT]
  apply Finset.sum_congr rfl
  intro i _
  rw [sphereRestriction_apply]
  congr 1
  funext j
  refine Fin.cases rfl (fun k => ?_) j
  exact Fin.cases rfl (fun _ => rfl) k

end BryantVerification.CylinderTensor
