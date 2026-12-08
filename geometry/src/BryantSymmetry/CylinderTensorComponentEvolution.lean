import BryantSymmetry.SphereTraceFreeLaplacian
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

open DifferentialGeometry.Tensor.RSTensor

abbrev SymmetricSlice (A : CylinderTwoTensor) := ∀ (x : Cyl) (v w : TangentSpace Ic x),
  A x (vec2 v w) = A x (vec2 w v)

/-- Time differentiation uses fixed product tangent vectors. -/
def CylinderHeatAt (A : ℝ → CylinderTwoTensor) (t : ℝ) (ht : t < 1) : Prop :=
  ∀ (x : Cyl) (v w : TangentSpace Ic x), HasDerivAt (fun s => A s x (vec2 v w))
    (lichnerowiczEval (shrinkingCylinderMetric t ht) (A t) x v w) t

private theorem cyl_smul_left (A : CylinderTwoTensor) (x : Cyl) (v w : TangentSpace Ic x) (a : ℝ) :
    A x (vec2 (a • v) w) = a * A x (vec2 v w) := by
  have he (u : TangentSpace Ic x) : Function.update (vec2 v w) 0 u = vec2 u w := by
    funext i
    fin_cases i <;> simp [vec2]
  rw [← he, (A x).map_update_smul, he]
  rfl

private theorem cyl_smul_right (A : CylinderTwoTensor) (x : Cyl) (v w : TangentSpace Ic x) (a : ℝ) :
    A x (vec2 v (a • w)) = a * A x (vec2 v w) := by
  have he (u : TangentSpace Ic x) : Function.update (vec2 v w) 1 u = vec2 v u := by
    funext i
    fin_cases i <;> simp [vec2]
  rw [← he, (A x).map_update_smul, he]
  rfl

private theorem lc_axis_slot (t : ℝ) (ht : t<1) (A : CylinderTwoTensor) (y : S)
    (w : TangentSpace Ic (y,(0:ℝ))) :
    lichnerowiczEval (shrinkingCylinderMetric t ht) A (y,0) (axisSection (y,0)) w =
      roughLap0SField (shrinkingCylinderMetric t ht) A (y,0) (vec2 (axisSection (y,0)) w) -
        (2*(1-t))⁻¹ * A (y,0) (vec2 (axisSection (y,0)) (w.1,0)) := by
  let x : Cyl := (y,0)
  let c := 2*(1-t)
  have hc : 0<c := by dsimp [c]; linarith
  have hz (v : TangentSpace Ic x) : A x (vec2 0 v) = 0 :=
    (A x).map_coord_zero 0 (by rfl)
  have hcur := cylinder_curvature_blocks c hc A y (axisSection x) w
  have h0 : sphereRestriction A y (vec2 w.1 0) = 0 :=
    (sphereRestriction A y).map_coord_zero 1 (by rfl)
  change curvatureActionField (shrinkingCylinderMetric t ht) A x _ = c⁻¹ *
    (sphereRestriction A y (vec2 w.1 0) - roundAngularMetric.inner y 0 w.1 * _) at hcur
  rw [h0, map_zero, zero_apply, zero_mul, sub_zero, mul_zero] at hcur
  have hAX : ricciSharp (shrinkingCylinderMetric t ht) x (axisSection x) = 0 := by
    rw [shrinking_ricciSharp_apply, axisSection_apply]
    simp only [smul_zero]
    rfl
  have hW : ricciSharp (shrinkingCylinderMetric t ht) x w = c⁻¹ • (w.1,(0:ℝ)) := by
    rw [shrinking_ricciSharp_apply]
    exact Prod.ext rfl (smul_zero _).symm
  change lichnerowiczEval _ A x _ w = _
  rw [lichnerowiczEval, hcur, hAX, hz, hW, cyl_smul_right]
  ring

private theorem horizontal_rate (t : ℝ) (ht : t<1) (A : CylinderTwoTensor) (hi : HeightInvariant A)
    (hs : SymmetricSlice A) (y : S) (v w : TangentSpace (𝓡 2) y) :
    lichnerowiczEval (shrinkingCylinderMetric t ht) A (y,0) (v,0) (w,0) =
      (2*(1-t))⁻¹ * (roughLap0SField roundAngularMetric (sphereRestriction A) y (vec2 v w) -
        4*sphereTraceFree (sphereRestriction A) y (vec2 v w)) := by
  let x : Cyl := (y,0)
  let c := 2*(1-t)
  have hc : 0<c := by dsimp [c]; linarith
  let g := scaleMetric c hc roundAngularMetric
  have restrictPair (T : CylinderTwoTensor) (u z : TangentSpace (𝓡 2) y) :
      T x (vec2 (u,0) (z,0)) = sphereRestriction T y (vec2 u z) := by
    rw [sphereRestriction_apply]
    congr 1
    funext i
    fin_cases i <;> rfl
  have hr := congrArg (fun T : SphereCov 2 => T y (vec2 v w)) (sphereRestriction_roughLap g A hi)
  change sphereRestriction (roughLap0SField (shrinkingCylinderMetric t ht) A) y (vec2 v w) =
    roughLap0SField g (sphereRestriction A) y (vec2 v w) at hr
  have hr2 := sphereTensor_roughLap_scaled c hc roundAngularMetric (sphereRestriction A) y
  have hsharp (u : TangentSpace (𝓡 2) y) :
      ricciSharp (shrinkingCylinderMetric t ht) x (u,0) = c⁻¹ • ((u,0) : TangentSpace Ic x) := by
    rw [shrinking_ricciSharp_apply]
    exact Prod.ext rfl (smul_zero _).symm
  have hcur := cylinder_curvature_blocks c hc A y ((v,0) : TangentSpace Ic x) (w,0)
  change curvatureActionField (shrinkingCylinderMetric t ht) A x (vec2 (v,0) (w,0)) =
    c⁻¹ * (sphereRestriction A y (vec2 w v) - roundAngularMetric.inner y v w * sphereTrace (sphereRestriction A) y) at hcur
  have hsw : sphereRestriction A y (vec2 w v) = sphereRestriction A y (vec2 v w) := by
    rw [← restrictPair, ← restrictPair]
    exact hs x _ _
  change lichnerowiczEval _ A x (v,0) (w,0) = _
  rw [lichnerowiczEval, restrictPair (roughLap0SField _ _), hr, hr2, hcur, hsw,
    hsharp, hsharp, cyl_smul_left, cyl_smul_right, restrictPair, sphereTraceFree_apply]
  change c⁻¹ * roughLap0SField roundAngularMetric (sphereRestriction A) y (vec2 v w) - 2 * _ - c⁻¹ * _ - c⁻¹ * _ = c⁻¹ * _
  ring

theorem axialComponent_apply (T : CylinderTwoTensor) (y : S) :
    axialComponent T y = T (y,0) (vec2 (axisSection (y,0)) (axisSection (y,0))) := by
  apply congrArg (fun v : Fin 2 → TangentSpace Ic (y,(0:ℝ)) => T (y,0) v)
  funext i
  fin_cases i <;> rfl

theorem axialComponent_heat (A : ℝ → CylinderTwoTensor) (t : ℝ) (ht : t<1)
    (hi : HeightInvariant (A t)) (hp : CylinderHeatAt A t ht) (y : S) :
    HasDerivAt (fun s => axialComponent (A s) y)
      ((2*(1-t))⁻¹ * ΔG roundAngularMetric (axialComponent (A t)) y) t := by
  let x : Cyl := (y,0)
  let c := 2*(1-t)
  have hc : 0<c := by dsimp [c]; linarith
  let g := scaleMetric c hc roundAngularMetric
  let U := insertAxis (insertAxis (A t))
  have hU := heightInvariant_insertAxis _ (heightInvariant_insertAxis _ hi)
  have h := hp x (axisSection x) (axisSection x)
  simp_rw [axialComponent_apply]
  apply h.congr_deriv
  rw [lc_axis_slot]
  have hz : A t x (vec2 (axisSection x) ((axisSection x).1,0)) = 0 :=
    (A t x).map_coord_zero 1 (by rfl)
  rw [hz, mul_zero, sub_zero]
  have hr := congrArg (fun T : SphereCov 0 => T y Fin.elim0) (sphereRestriction_roughLap g U hU)
  have h1 := insertAxis_roughLap g (A t) x (Fin.cons (axisSection x) Fin.elim0)
  have h2 := insertAxis_roughLap g (insertAxis (A t)) x Fin.elim0
  have hpair : Fin.cons (axisSection x) (Fin.cons (axisSection x) Fin.elim0) =
      vec2 (axisSection x) (axisSection x) := by funext i; fin_cases i <;> rfl
  rw [hpair] at h1
  change roughLap0SField (cylinderMetric g) (A t) x _ = _
  rw [← h1, ← h2]
  calc _ = roughLap0SField g (sphereRestriction U) y Fin.elim0 := by
              convert hr using 1
              apply congrArg (roughLap0SField (cylinderMetric g) U x)
              exact Subsingleton.elim _ _
       _ = _ := (sphereScalar_roughLap g (sphereRestriction U) y).trans
                 (sphere_scalarLap_scaled c hc roundAngularMetric _ y)

theorem mixedComponent_apply (T : CylinderCov 2) (y : S) (v : Fin 1 → TangentSpace (𝓡 2) y) :
    mixedComponent T y v = T (y,0) (vec2 (axisSection (y,0)) (v 0,0)) := by
  apply congrArg (fun u : Fin 2 → TangentSpace Ic (y,0) => T (y,0) u)
  funext i
  fin_cases i <;> rfl

theorem mixedComponent_heat (A : ℝ → CylinderTwoTensor) (t : ℝ) (ht : t<1)
    (hi : HeightInvariant (A t)) (hp : CylinderHeatAt A t ht)
    (y : S) (v : Fin 1 → TangentSpace (𝓡 2) y) :
    HasDerivAt (fun s => mixedComponent (A s) y v) ((2*(1-t))⁻¹ *
      (roughLap0SField roundAngularMetric (mixedComponent (A t)) y v - mixedComponent (A t) y v)) t := by
  let x : Cyl := (y,0)
  let c := 2*(1-t)
  have hc : 0<c := by dsimp [c]; linarith
  let g := scaleMetric c hc roundAngularMetric
  let U := insertAxis (A t)
  have hr := congrArg (fun F : SphereCov 1 => F y v)
    (sphereRestriction_roughLap g U (heightInvariant_insertAxis _ hi))
  have hh := insertAxis_roughLap g (A t) x (fun i => (v i,0))
  have hslots : Fin.cons (axisSection x) (fun i => (v i,0)) =
      vec2 (axisSection x) (v 0,0) := by funext i; fin_cases i <;> rfl
  rw [hslots] at hh
  have h := hp x (axisSection x) (v 0,0)
  simp_rw [mixedComponent_apply]
  apply h.congr_deriv
  rw [lc_axis_slot]
  change roughLap0SField (cylinderMetric g) (A t) x _ - c⁻¹ * _ = _
  rw [← hh]
  change sphereRestriction (roughLap0SField (cylinderMetric g) U) y v - c⁻¹ * _ = _
  change sphereRestriction (roughLap0SField (cylinderMetric g) U) y v =
    roughLap0SField g (mixedComponent (A t)) y v at hr
  rw [hr, sphereTensor_roughLap_scaled c hc]
  change c⁻¹ * roughLap0SField roundAngularMetric (mixedComponent (A t)) y v - c⁻¹ * _ = c⁻¹ * _
  ring

theorem horizontalComponent_heat (A : ℝ → CylinderTwoTensor) (t : ℝ) (ht : t<1)
    (hi : HeightInvariant (A t)) (hs : SymmetricSlice (A t)) (hp : CylinderHeatAt A t ht)
    (y : S) (v w : TangentSpace (𝓡 2) y) :
    HasDerivAt (fun s => sphereRestriction (A s) y (vec2 v w)) ((2*(1-t))⁻¹ *
      (roughLap0SField roundAngularMetric (sphereRestriction (A t)) y (vec2 v w) -
        4*sphereTraceFree (sphereRestriction (A t)) y (vec2 v w))) t := by
  have he (T : CylinderTwoTensor) :
      sphereRestriction T y (vec2 v w) = T (y,0) (vec2 (v,0) (w,0)) := by
    rw [sphereRestriction_apply]
    congr 1
    funext i
    fin_cases i <;> rfl
  simp_rw [he]
  exact (hp (y,0) (v,0) (w,0)).congr_deriv (horizontal_rate t ht (A t) hi hs y v w)

theorem traceFree_has_zero_trace (B : SphereCov 2) (y : S) :
    sphereTrace (sphereTraceFree B) y = 0 := by
  let g := roundAngularMetric
  obtain ⟨b,hb⟩ := exists_orthonormal_basis g y
  change metricTracePair0SAt g (sphereTraceFree B y) = 0
  rw [sphereTrace_sum g y b hb]
  simp_rw [sphereTraceFree_apply]
  change ∑ i, (B y (vec2 (b i) (b i)) - (1/2:ℝ)*sphereTrace B y*g.inner y (b i) (b i)) = 0
  simp only [hb, if_true, mul_one, Finset.sum_sub_distrib, ← sphereTrace_sum g y b hb]
  change sphereTrace B y - _ = 0
  simp [TangentSpace]

theorem horizontalTrace_heat (A : ℝ → CylinderTwoTensor) (t : ℝ) (ht : t<1)
    (hi : HeightInvariant (A t)) (hs : SymmetricSlice (A t)) (hp : CylinderHeatAt A t ht)
    (y : S) : HasDerivAt (fun s => sphereTrace (sphereRestriction (A s)) y)
      ((2*(1-t))⁻¹ * ΔG roundAngularMetric (sphereTrace (sphereRestriction (A t))) y) t := by
  let g := roundAngularMetric
  let B := fun s => sphereRestriction (A s)
  let c := 2*(1-t)
  obtain ⟨b,hb⟩ := exists_orthonormal_basis g y
  have he (F : SphereCov 2) : sphereTrace F y = ∑ i, F y (vec2 (b i) (b i)) :=
    sphereTrace_sum g y b hb _
  have hder := HasDerivAt.fun_sum (u := Finset.univ)
    (fun i _ => horizontalComponent_heat A t ht hi hs hp y (b i) (b i))
  change HasDerivAt (fun s => sphereTrace (B s) y) _ t
  simp_rw [he (B _)]
  apply hder.congr_deriv
  change (∑ i, c⁻¹ * (roughLap0SField g (B t) y (vec2 (b i) (b i)) -
    4*sphereTraceFree (B t) y (vec2 (b i) (b i)))) = _
  rw [← Finset.mul_sum, Finset.sum_sub_distrib, ← Finset.mul_sum, ← he, ← he,
    traceFree_has_zero_trace, mul_zero, sub_zero, sphereTrace_roughLap]

/-- The trace-free, horizontal covariant two-tensor satisfies the rough heat
equation with damping four, for any axially invariant symmetric solution. -/
theorem traceFreeComponent_heat (A : ℝ → CylinderTwoTensor) (t : ℝ) (ht : t<1)
    (hi : HeightInvariant (A t)) (hs : SymmetricSlice (A t)) (hp : CylinderHeatAt A t ht)
    (y : S) (v w : TangentSpace (𝓡 2) y) :
    let Q := fun s => sphereTraceFree (sphereRestriction (A s))
    HasDerivAt (fun s => Q s y (vec2 v w)) ((2*(1-t))⁻¹ *
      (roughLap0SField roundAngularMetric (Q t) y (vec2 v w) - 4*Q t y (vec2 v w))) t := by
  dsimp only
  let B := fun s => sphereRestriction (A s)
  let g := roundAngularMetric
  have h := (horizontalComponent_heat A t ht hi hs hp y v w).sub
    (((horizontalTrace_heat A t ht hi hs hp y).const_mul (1/2:ℝ)).mul_const (g.inner y v w))
  change HasDerivAt (fun s => sphereTraceFree (B s) y (vec2 v w)) _ t
  simp_rw [sphereTraceFree_apply (B _) y v w]
  apply h.congr_deriv
  rw [sphereTraceFree_roughLap, sphereTraceFree_apply (roughLap0SField _ _), sphereTrace_roughLap]
  simp only [sphereTraceFree_apply]
  dsimp only [g,B]
  ring

/-- The four projected fields reconstruct every evaluation of the original tensor,
including away from the central sphere. -/
theorem cylinderTensor_reconstruction (A : CylinderTwoTensor)
    (hi : HeightInvariant A) (hs : SymmetricSlice A) (x : Cyl) (v w : TangentSpace Ic x) :
    A x (vec2 v w) =
      sphereTraceFree (sphereRestriction A) x.1 (vec2 v.1 w.1) +
      halfTrace (sphereRestriction A) x.1 * roundAngularMetric.inner x.1 v.1 w.1 +
      w.2 * mixedComponent A x.1 (fun _ => v.1) +
      v.2 * mixedComponent A x.1 (fun _ => w.1) + v.2*w.2*axialComponent A x.1 := by
  let o : Cyl := (x.1,0)
  let Z := axisSection o
  let V : TangentSpace Ic o := (v.1,0)
  let W : TangentSpace Ic o := (w.1,0)
  let h (a b : TangentSpace Ic o) := A o (vec2 a b)
  have hleft (a b d : TangentSpace Ic o) : h (a+b) d = h a d + h b d := by
    have hu (u : TangentSpace Ic o) : Function.update (vec2 a d) 0 u = vec2 u d := by
      funext i; fin_cases i <;> simp [vec2]
    simpa only [hu] using (A o).map_update_add (vec2 a d) 0 a b
  have hright (a b d : TangentSpace Ic o) : h a (b+d) = h a b + h a d := by
    have hu (u : TangentSpace Ic o) : Function.update (vec2 a b) 1 u = vec2 a u := by
      funext i; fin_cases i <;> simp [vec2]
    simpa only [hu] using (A o).map_update_add (vec2 a b) 1 b d
  let hor (u : TangentSpace Ic o) : TangentSpace Ic o := (u.1,0)
  have he (u : TangentSpace Ic o) : u = hor u + u.2 • Z := by
    apply Prod.ext
    · change u.1 = u.1 + u.2 • (0 : E₂)
      simp
    · change u.2 = 0 + u.2 * 1
      simp
  have hhor : sphereRestriction A x.1 (vec2 v.1 w.1) = h V W := by
    rw [sphereRestriction_apply]
    apply congrArg (fun vs : Fin 2 → TangentSpace Ic o => A o vs)
    funext i
    fin_cases i <;> rfl
  have heval : A x (vec2 v w) = h (V + v.2 • Z) (W + w.2 • Z) := by
    calc _ = h v w := hi x.1 x.2 _
         _ = _ := congrArg₂ h (he v) (he w)
  rw [heval, hleft, hright, hright, sphereTraceFree_apply, hhor,
    mixedComponent_apply, mixedComponent_apply, axialComponent_apply]
  change h V W + A o (vec2 V (w.2 • Z)) + (A o (vec2 (v.2 • Z) W) +
    A o (vec2 (v.2 • Z) (w.2 • Z))) =
    h V W - (1/2:ℝ)*sphereTrace (sphereRestriction A) x.1*_ +
      ((1/2:ℝ)*sphereTrace (sphereRestriction A) x.1)*_ +
      w.2*h Z V + v.2*h Z W + v.2*w.2*h Z Z
  rw [cyl_smul_right, cyl_smul_left, cyl_smul_left, cyl_smul_right, hs o V Z]
  dsimp only [h]
  ring

end BryantVerification.CylinderTensor
