import BryantSymmetry.RicciSecondNablaBound
import BryantSymmetry.RicciLevelRoundness

/-! The derivative of the commutation identity for the covariant derivative of the Ricci
tensor of a steady gradient soliton, in the Euclidean charts.

`(∇²Ric)(D, X, Y, Z) - (∇²Ric)(D, Y, X, Z) = (∇Rm)(D, X, Y, Z, ∇φ) + Rm(X, Y, Z, ∇_D ∇φ)`.
The proof follows the accepted `flat_third_nabla_comm`: the identity of Part 40 is written
as an identity of tensor fields and differentiated. -/

noncomputable section
open Bundle Manifold Set Filter
open scoped Manifold ContDiff Topology BigOperators
set_option backward.isDefEq.respectTransparency false
set_option maxHeartbeats 1600000

namespace BryantVerification.Roundness
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Operator
open DifferentialGeometry.Geometry.Connection DifferentialGeometry.Geometry.Curvature
open DifferentialGeometry.Tensor0SBundle DifferentialGeometry.Tensor.RicciIdentity
open DifferentialGeometry.Tensor.RSTensor
open DifferentialGeometry.PDE.DeTurck DifferentialGeometry.PDE.RicciFlow.Pullback
open DifferentialGeometry.PDE.RicciFlow
open BryantVerification.UpstreamAdapter BryantVerification.Symmetry BryantVerification.Killing
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace

variable {M : Type*} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M]
attribute [local instance] r17ThreeCharted r17Three_isManifold r17ThreeTangentT2

private local instance : NeZero (Module.finrank ℝ (EuclideanSpace ℝ (Fin 3))) := ⟨by simp⟩
private local instance : IsManifold (𝓡 3) 1 M := IsManifold.of_le (n := ∞) (by decide)
private local instance : IsManifold (𝓡 3) 2 M := IsManifold.of_le (n := ∞) (by decide)

/-- The gradient of a smooth function as a smooth vector field of the Euclidean charts. -/
def gradSection (G : SmoothRiemannianMetric (𝓡 3) M) (φ : C^∞⟮𝓡 3, M; ℝ⟯) :
    ContMDiffSection (𝓡 3) (EuclideanSpace ℝ (Fin 3)) ∞ (TangentSpace (𝓡 3) : M → Type _) :=
  ⟨fun x => gradFun G φ x, gradFun_contMDiff_total_section G φ.contMDiff⟩

/-- The curvature tensor with a vector field in the last slot. -/
def rmLastSlotField (G : SmoothRiemannianMetric (𝓡 3) M)
    (W : ContMDiffSection (𝓡 3) (EuclideanSpace ℝ (Fin 3)) ∞
      (TangentSpace (𝓡 3) : M → Type _)) :
    Tensor0SField (I := 𝓡 3) (M := M) (n := ∞) 3 :=
  partialEval0SField (Tensor0SField.domDomCongr ∞ lastSlotFirst (metricRm04 G)) W

theorem rmLastSlotField_apply (G : SmoothRiemannianMetric (𝓡 3) M)
    (W : ContMDiffSection (𝓡 3) (EuclideanSpace ℝ (Fin 3)) ∞
      (TangentSpace (𝓡 3) : M → Type _)) (x : M) (X Y Z : TangentSpace (𝓡 3) x) :
    rmLastSlotField G W x (vec3 X Y Z) = metricRm04 G x (vec4 X Y Z (W x)) := by
  rw [rmLastSlotField, partialEval0SField_apply, tensor0S_curry_apply_cons,
    Tensor0SField.domDomCongr_apply, Tensor0SSpace.domDomCongr_apply]
  congr 1
  funext q
  fin_cases q <;> rfl

/-- The commutation identity of Part 40 as an identity of tensor fields. -/
theorem soliton_nablaRic_comm_field {G : SmoothRiemannianMetric (𝓡 3) M}
    {φ : C^∞⟮𝓡 3, M; ℝ⟯} (hs : gradientRicciSoliton G φ 0) :
    metricNabla0S G (metricRicci G) +
        (-1 : ℝ) • Tensor0SField.domDomCongr ∞ (Equiv.swap (0 : Fin 3) 1)
          (metricNabla0S G (metricRicci G)) =
      rmLastSlotField G (gradSection G φ) := by
  apply ContMDiffSection.ext
  intro x
  apply tensor0SSpace_ext 3
  intro slots
  have hslots : slots = vec3 (slots 0) (slots 1) (slots 2) := by
    funext q
    fin_cases q <;> rfl
  rw [hslots]
  change metricNabla0S G (metricRicci G) x (vec3 (slots 0) (slots 1) (slots 2)) +
      (-1 : ℝ) * (metricNabla0S G (metricRicci G) x).domDomCongr
        (Equiv.swap (0 : Fin 3) 1) (vec3 (slots 0) (slots 1) (slots 2)) =
    rmLastSlotField G (gradSection G φ) x (vec3 (slots 0) (slots 1) (slots 2))
  rw [Tensor0SSpace.domDomCongr_apply, rmLastSlotField_apply]
  have hswap : (fun q : Fin 3 => vec3 (slots 0) (slots 1) (slots 2)
      ((Equiv.swap (0 : Fin 3) 1) q)) = vec3 (slots 1) (slots 0) (slots 2) := by
    funext q
    fin_cases q <;> rfl
  rw [hswap]
  have hc := soliton_nablaRic_comm_rm04 hs x (slots 0) (slots 1) (slots 2)
  change _ = metricRm04 G x (vec4 (slots 0) (slots 1) (slots 2) (gradFun G φ x))
  linarith

/-- The derivative of the commutation identity. -/
theorem soliton_nabla2Ric_comm {G : SmoothRiemannianMetric (𝓡 3) M}
    {φ : C^∞⟮𝓡 3, M; ℝ⟯} (hs : gradientRicciSoliton G φ 0) (x : M)
    (D X Y Z : TangentSpace (𝓡 3) x) :
    metricNabla0S G (metricNabla0S G (metricRicci G)) x (vec4 D X Y Z) -
        metricNabla0S G (metricNabla0S G (metricRicci G)) x (vec4 D Y X Z) =
      metricNabla0S G (metricRm04 G) x (vec5 D X Y Z (gradFun G φ x)) +
        metricRm04 G x (vec4 X Y Z (LeviCivita G (gradSection G φ) x D)) := by
  let cov := metricCov G
  let W := gradSection G φ
  let A2 := metricNabla0S G (metricRicci G)
  let A3 := metricNabla0S G A2
  let swapped := Tensor0SField.domDomCongr ∞ (Equiv.swap (0 : Fin 3) 1) A2
  let Rm04 := metricRm04 G
  let nablaRm04 := metricNabla0S G Rm04
  let rotatedRm := Tensor0SField.domDomCongr ∞ lastSlotFirst Rm04
  let nablaRotatedRm := Tensor0SField.domDomCongr ∞ (frontExtendEquiv lastSlotFirst) nablaRm04
  obtain ⟨Dsec, hDsec⟩ := ContMDiffSection.exists_eq_at
    (I := 𝓡 3) (F := EuclideanSpace ℝ (Fin 3)) (V := TangentSpace (𝓡 3)) (n := (⊤ : ℕ∞)) x D
  have hA2 : TotalNabla0SRealizes 3 cov A2 A3 := totalNabla0S_realizes _ _ _ _
  have hNablaRm : TotalNabla0SRealizes 4 cov Rm04 nablaRm04 := totalNabla0S_realizes _ _ _ _
  have hNablaRotated : TotalNabla0SRealizes 4 cov rotatedRm nablaRotatedRm :=
    totalNabla0SRealizes_domDomCongr cov lastSlotFirst Rm04 nablaRm04 hNablaRm
  have hfield : A2 + (-1 : ℝ) • swapped = rmLastSlotField G W :=
    soliton_nablaRic_comm_field hs
  have hder := congrArg (fun A => nabla0SFun 3 cov Dsec A x) hfield
  rw [nabla0SFun_add, nabla0SFun_smul] at hder
  have hderEval := congrArg (fun A => A (vec3 X Y Z)) hder
  have hleft : nabla0SFun 3 cov Dsec A2 x (vec3 X Y Z) = A3 x (vec4 D X Y Z) := by
    have hreal := hA2 Dsec x (vec3 X Y Z)
    rw [hDsec] at hreal
    have hcons : Fin.cons D (vec3 X Y Z) = vec4 D X Y Z := by
      funext q
      fin_cases q <;> rfl
    rw [hcons] at hreal
    exact hreal.symm
  have hswap : nabla0SFun 3 cov Dsec swapped x (vec3 X Y Z) = A3 x (vec4 D Y X Z) := by
    have hperm := nabla0SFun_domDomCongr cov Dsec (Equiv.swap (0 : Fin 3) 1) A2 x
      (vec3 X Y Z)
    have hreal := hA2 Dsec x (vec3 Y X Z)
    rw [hDsec] at hreal
    have hswapSlots : (vec3 X Y Z) ∘ (Equiv.swap (0 : Fin 3) 1) = vec3 Y X Z := by
      funext q
      fin_cases q <;> rfl
    have hcons : Fin.cons D (vec3 Y X Z) = vec4 D Y X Z := by
      funext q
      fin_cases q <;> rfl
    rw [hcons] at hreal
    rw [hperm, hswapSlots]
    exact hreal.symm
  have hrightTensor := nabla_partialEval0S cov rotatedRm nablaRotatedRm hNablaRotated
    Dsec W x
  have hright := congrArg (fun A => A (vec3 X Y Z)) hrightTensor
  have hright' : nabla0SFun 3 cov Dsec (rmLastSlotField G W) x (vec3 X Y Z) =
      nablaRm04 x (vec5 D X Y Z (W x)) + Rm04 x (vec4 X Y Z (LeviCivita G W x D)) := by
    rw [hDsec] at hright
    rw [Tensor0SSpace.add_apply, freezeFirstTwoArgs0S_apply,
      tensor0S_curry_apply_cons] at hright
    dsimp only [nablaRotatedRm, rotatedRm] at hright
    rw [Tensor0SField.domDomCongr_apply, Tensor0SSpace.domDomCongr_apply,
      Tensor0SField.domDomCongr_apply, Tensor0SSpace.domDomCongr_apply] at hright
    have hfirstSlots : (fun q : Fin 5 => metricTraceInput D (W x) (vec3 X Y Z)
        (frontExtendEquiv lastSlotFirst q)) = vec5 D X Y Z (W x) := by
      funext q
      fin_cases q <;> rfl
    have hsecondSlots : (fun q : Fin 4 =>
        (Fin.cons ((cov (fun y : M => W y) x) D) (vec3 X Y Z) :
          Fin 4 → TangentSpace (𝓡 3) x) (lastSlotFirst q)) =
        vec4 X Y Z ((cov (fun y : M => W y) x) D) := by
      funext q
      fin_cases q <;> rfl
    rw [hfirstSlots, hsecondSlots] at hright
    exact hright
  rw [Tensor0SSpace.add_apply, Tensor0SSpace.smul_apply] at hderEval
  rw [hleft, hswap, hright'] at hderEval
  simp only [smul_eq_mul, neg_one_mul] at hderEval
  change A3 x (vec4 D X Y Z) - A3 x (vec4 D Y X Z) =
    nablaRm04 x (vec5 D X Y Z (W x)) + Rm04 x (vec4 X Y Z (LeviCivita G W x D))
  linarith

end BryantVerification.Roundness
