import BryantSymmetry.RicciNablaRoundness
import DifferentialGeometry.Geometry.Connection.MetricTrace.Iterated
import DifferentialGeometry.Geometry.Operator.Hessian.IteratedCovariantDerivative

/-! The covariant derivative of the Ricci tensor with the gradient of the potential in a
slot, in the Euclidean charts.

`2 Ric(N, ·) = dR` for `N = ∇φ`, as an identity of fields of one-forms; its covariant
derivative is `(∇_D Ric)(N, Y) + Ric(∇_D N, Y) = (1/2) (∇dR)(D, Y)`. The Hessian of the
scalar curvature is `O(R²)` (the second jet), and so is `Ric(∇_D N, Y)`, hence
`|(∇_D Ric)(N, Y)| ≤ K R² |D| |Y|`. -/

noncomputable section
open Bundle Manifold Set Filter
open scoped Manifold ContDiff Topology BigOperators
set_option backward.isDefEq.respectTransparency false
set_option maxHeartbeats 1600000

namespace BryantVerification.Roundness
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Operator
open DifferentialGeometry.Geometry.Connection DifferentialGeometry.Geometry.Curvature
open DifferentialGeometry.Tensor0SBundle DifferentialGeometry.Tensor.RicciIdentity
open DifferentialGeometry.Tensor.RSTensor DifferentialGeometry.CheegerGromovCompactness
open DifferentialGeometry.PDE.DeTurck DifferentialGeometry.PDE.RicciFlow.Pullback
open DifferentialGeometry.PDE.RicciFlow DifferentialGeometry.PDE.RicciFlow.Perelman.KappaSolutions
open DifferentialGeometry.PDE.RicciFlow.Perelman.CanonicalNeighborhood
open BryantVerification.UpstreamAdapter BryantVerification.Symmetry BryantVerification.Killing
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace

/-- The bound of `h/2 - r` from the bounds of `h`, `r` and `v`. -/
theorem gradient_slot_real {T hh r KH KR KV R d y v : ℝ} (hKR : 0 ≤ KR) (hR : 0 ≤ R)
    (hy : 0 ≤ y) (hT : T = 1 / 2 * hh - r) (h1 : |hh| ≤ KH * R ^ 2 * (d * y))
    (h2 : |r| ≤ KR * R * (v * y)) (h3 : v ≤ KV * R * d) :
    |T| ≤ (KH / 2 + KR * KV) * R ^ 2 * (d * y) := by
  have h2' : |r| ≤ KR * R * (KV * R * d * y) :=
    h2.trans (mul_le_mul_of_nonneg_left (mul_le_mul_of_nonneg_right h3 hy)
      (mul_nonneg hKR hR))
  have t := abs_sub (1 / 2 * hh) r
  have e : |1 / 2 * hh| = 1 / 2 * |hh| := by
    rw [abs_mul, abs_of_pos (by norm_num : (0:ℝ) < 1 / 2)]
  rw [hT]
  calc |1 / 2 * hh - r| ≤ |1 / 2 * hh| + |r| := t
    _ = 1 / 2 * |hh| + |r| := by rw [e]
    _ ≤ 1 / 2 * (KH * R ^ 2 * (d * y)) + KR * R * (KV * R * d * y) := by linarith
    _ = (KH / 2 + KR * KV) * R ^ 2 * (d * y) := by ring

variable {M : Type*} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M]
attribute [local instance] r17ThreeCharted r17Three_isManifold r17ThreeTangentT2

private local instance : NeZero (Module.finrank ℝ (EuclideanSpace ℝ (Fin 3))) := ⟨by simp⟩
private local instance : IsManifold (𝓡 3) 1 M := IsManifold.of_le (n := ∞) (by decide)
private local instance : IsManifold (𝓡 3) 2 M := IsManifold.of_le (n := ∞) (by decide)

/-- The covariant derivative of a tensor of two slots with a vector field in its first
slot (the accepted `nabla_tensorInsert_apply` in the Euclidean charts). -/
theorem nabla_partialEval_apply (G : SmoothRiemannianMetric (𝓡 3) M)
    (A : Tensor0SField (I := 𝓡 3) (M := M) (n := ∞) 2)
    (Y : ContMDiffSection (𝓡 3) (EuclideanSpace ℝ (Fin 3)) ∞
      (TangentSpace (𝓡 3) : M → Type _)) (x : M) (a b : TangentSpace (𝓡 3) x) :
    metricNabla0S G (partialEval0SField A Y) x (vec2 a b) =
      metricNabla0S G A x (vec3 a (Y x) b) + A x (vec2 (LeviCivita G Y x a) b) := by
  obtain ⟨asec, hasec⟩ := ContMDiffSection.exists_eq_at
    (I := 𝓡 3) (F := EuclideanSpace ℝ (Fin 3)) (V := TangentSpace (𝓡 3)) (n := (⊤ : ℕ∞)) x a
  have hA : TotalNabla0SRealizes 2 (metricCov G) A (metricNabla0S G A) :=
    totalNabla0S_realizes _ _ _ _
  have hI : TotalNabla0SRealizes 1 (metricCov G) (partialEval0SField A Y)
      (metricNabla0S G (partialEval0SField A Y)) := totalNabla0S_realizes _ _ _ _
  have hleft := hI asec x (fun _ : Fin 1 => b)
  rw [hasec] at hleft
  have hcons : (Fin.cons a (fun _ : Fin 1 => b) : Fin 2 → TangentSpace (𝓡 3) x) =
      vec2 a b := by
    funext q
    fin_cases q <;> rfl
  rw [hcons] at hleft
  have hright := congrArg (fun T => T (fun _ : Fin 1 => b))
    (nabla_partialEval0S (metricCov G) A (metricNabla0S G A) hA asec Y x)
  rw [Tensor0SSpace.add_apply, freezeFirstTwoArgs0S_apply, tensor0S_curry_apply_cons,
    hasec] at hright
  have hfirst : metricTraceInput a (Y x) (fun _ : Fin 1 => b) = vec3 a (Y x) b := by
    funext q
    fin_cases q <;> rfl
  have hsecond : (Fin.cons ((metricCov G (fun y : M => Y y) x) a) (fun _ : Fin 1 => b) :
      Fin 2 → TangentSpace (𝓡 3) x) = vec2 ((metricCov G (fun y : M => Y y) x) a) b := by
    funext q
    fin_cases q <;> rfl
  rw [hfirst, hsecond] at hright
  rw [hleft]
  exact hright

/-- On a steady gradient soliton the Ricci tensor with the gradient of the potential in its
first slot is half of the differential of the scalar curvature, as fields of one-forms. -/
theorem soliton_ricci_gradient_field {G : SmoothRiemannianMetric (𝓡 3) M}
    {φ : C^∞⟮𝓡 3, M; ℝ⟯} (hs : gradientRicciSoliton G φ 0) :
    partialEval0SField (metricRicci G) (gradSection G φ) =
      (1 / 2 : ℝ) • duSec (fun y : M => metricScalarAt G y) (metricScalar_smooth G) := by
  apply ContMDiffSection.ext
  intro x
  apply tensor0SSpace_ext 1
  intro slots
  have hslots : slots = fun _ : Fin 1 => slots 0 := by
    funext i
    fin_cases i
    rfl
  rw [hslots]
  have hL : partialEval0SField (metricRicci G) (gradSection G φ) x
      (fun _ : Fin 1 => slots 0) = ricciTensor G x (gradFun G φ x) (slots 0) := by
    rw [partialEval0SField_apply, tensor0S_curry_apply_cons]
    have hcons : (Fin.cons (gradSection G φ x) (fun _ : Fin 1 => slots 0) :
        Fin 2 → TangentSpace (𝓡 3) x) = vec2 (gradFun G φ x) (slots 0) := by
      funext q
      fin_cases q <;> rfl
    rw [hcons, metricRicci_apply, metricRicciAt_apply_eq_ricciTensor]
  have hRr : ((1 / 2 : ℝ) • duSec (fun y : M => metricScalarAt G y) (metricScalar_smooth G)) x
      (fun _ : Fin 1 => slots 0) =
      (1 / 2 : ℝ) * differential1FormFun (fun y : M => metricScalarAt G y) x
        (fun _ : Fin 1 => slots 0) := rfl
  rw [hL, hRr, gradientRicciSoliton_differential_scalar hs x (slots 0)]
  ring

/-- The covariant derivative of the Ricci tensor with the gradient of the potential in its
second slot, through the Hessian of the scalar curvature. -/
theorem soliton_nablaRic_gradient_slot {G : SmoothRiemannianMetric (𝓡 3) M}
    {φ : C^∞⟮𝓡 3, M; ℝ⟯} (hs : gradientRicciSoliton G φ 0) (x : M)
    (D Y : TangentSpace (𝓡 3) x) :
    metricNabla0S G (metricRicci G) x (vec3 D (gradFun G φ x) Y) =
      1 / 2 * metricNabla0S G
          (duSec (fun y : M => metricScalarAt G y) (metricScalar_smooth G)) x (vec2 D Y) -
        ricciTensor G x (LeviCivita G (gradSection G φ) x D) Y := by
  obtain ⟨asec, hasec⟩ := ContMDiffSection.exists_eq_at
    (I := 𝓡 3) (F := EuclideanSpace ℝ (Fin 3)) (V := TangentSpace (𝓡 3)) (n := (⊤ : ℕ∞)) x D
  have hleib := nabla_partialEval_apply G (metricRicci G) (gradSection G φ) x D Y
  have hI : TotalNabla0SRealizes 1 (metricCov G)
      (partialEval0SField (metricRicci G) (gradSection G φ))
      (metricNabla0S G (partialEval0SField (metricRicci G) (gradSection G φ))) :=
    totalNabla0S_realizes _ _ _ _
  have hDu : TotalNabla0SRealizes 1 (metricCov G)
      (duSec (fun y : M => metricScalarAt G y) (metricScalar_smooth G))
      (metricNabla0S G (duSec (fun y : M => metricScalarAt G y) (metricScalar_smooth G))) :=
    totalNabla0S_realizes _ _ _ _
  have hcons : (Fin.cons D (fun _ : Fin 1 => Y) : Fin 2 → TangentSpace (𝓡 3) x) =
      vec2 D Y := by
    funext q
    fin_cases q <;> rfl
  have e1 := hI asec x (fun _ : Fin 1 => Y)
  have e2 := hDu asec x (fun _ : Fin 1 => Y)
  rw [hasec, hcons] at e1 e2
  have e3 : nabla0SFun 1 (metricCov G) asec
      (partialEval0SField (metricRicci G) (gradSection G φ)) x =
      (1 / 2 : ℝ) • nabla0SFun 1 (metricCov G) asec
        (duSec (fun y : M => metricScalarAt G y) (metricScalar_smooth G)) x := by
    rw [soliton_ricci_gradient_field hs, nabla0SFun_smul]
  rw [e3, Tensor0SSpace.smul_apply, ← e2, smul_eq_mul] at e1
  rw [e1, metricRicci_apply, metricRicciAt_apply_eq_ricciTensor] at hleib
  change _ = metricNabla0S G (metricRicci G) x (vec3 D (gradFun G φ x) Y) + _ at hleib
  linarith

end BryantVerification.Roundness
