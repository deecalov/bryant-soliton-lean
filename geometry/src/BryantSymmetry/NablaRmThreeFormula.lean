import BryantSymmetry.NablaRicCommField
import DifferentialGeometry.Geometry.Curvature.DimensionThree.Reconstruction.RicciControlsRiemann

/-! The covariant derivative of the curvature tensor in dimension three through the
covariant derivative of the Ricci tensor.

For a fixed direction `D` the tensor `(∇_D Rm)(X, Y, Z, W)` has the three algebraic
symmetries of a curvature tensor and its Ricci contraction is `∇_D Ric`, so the formula of
the library for curvature tensors in dimension three applies to it. -/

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

/-- The trace of `∇_D Ric` in an orthonormal basis of three vectors. -/
def nablaRicTrace (G : SmoothRiemannianMetric (𝓡 3) M) (x : M)
    (basis : Module.Basis (Fin 3) ℝ (TangentSpace (𝓡 3) x)) (D : TangentSpace (𝓡 3) x) : ℝ :=
  ∑ i, metricNabla0S G (metricRicci G) x (vec3 D (basis i) (basis i))

/-- The covariant derivative of the curvature tensor in dimension three. -/
theorem nablaRm04_three_formula (G : SmoothRiemannianMetric (𝓡 3) M) (x : M)
    (basis : Module.Basis (Fin 3) ℝ (TangentSpace (𝓡 3) x))
    (horth : OrthonormalBasisAt G x basis) (D X Y Z W : TangentSpace (𝓡 3) x) :
    metricNabla0S G (metricRm04 G) x (vec5 D X Y Z W) =
      -(metricNabla0S G (metricRicci G) x (vec3 D X Z)) * G.inner x Y W +
        metricNabla0S G (metricRicci G) x (vec3 D Y Z) * G.inner x X W +
        metricNabla0S G (metricRicci G) x (vec3 D X W) * G.inner x Y Z -
        metricNabla0S G (metricRicci G) x (vec3 D Y W) * G.inner x X Z +
        nablaRicTrace G x basis D / 2 *
          (G.inner x X Z * G.inner x Y W - G.inner x Y Z * G.inner x X W) := by
  classical
  let nRm := metricNabla0S G (metricRm04 G) x
  let nRic := metricNabla0S G (metricRicci G) x
  let Q : Tensor04At (I := 𝓡 3) (M := M) x :=
    tensor0SCurry (I := 𝓡 3) (𝕜 := ℝ) (M := M) 4 x nRm D
  let Ric' : Tensor02At (I := 𝓡 3) (M := M) x :=
    (-1 : ℝ) • tensor0SCurry (I := 𝓡 3) (𝕜 := ℝ) (M := M) 2 x nRic D
  have hON : ∀ i j, G.inner x (basis i) (basis j) = if i = j then (1 : ℝ) else 0 :=
    fun i j => horth i j
  have hQ : ∀ A B C E : TangentSpace (𝓡 3) x, Q (vec4 A B C E) = nRm (vec5 D A B C E) := by
    intro A B C E
    have h := tensor0S_curry_apply_cons (I := 𝓡 3) (M := M) 4 nRm D (vec4 A B C E)
    have hcons : (Fin.cons D (vec4 A B C E) : Fin 5 → TangentSpace (𝓡 3) x) =
        vec5 D A B C E := by
      funext q
      fin_cases q <;> rfl
    rw [hcons] at h
    exact h
  have hRic' : ∀ A B : TangentSpace (𝓡 3) x, Ric' (vec2 A B) = -nRic (vec3 D A B) := by
    intro A B
    have h := tensor0S_curry_apply_cons (I := 𝓡 3) (M := M) 2 nRic D (vec2 A B)
    have hcons : (Fin.cons D (vec2 A B) : Fin 3 → TangentSpace (𝓡 3) x) = vec3 D A B := by
      funext q
      fin_cases q <;> rfl
    rw [hcons] at h
    change (-1 : ℝ) * (tensor0SCurry (I := 𝓡 3) (𝕜 := ℝ) (M := M) 2 x nRic D) (vec2 A B) = _
    rw [h]
    ring
  have hsymm : NablaRmSymmAt nRm := levi_civita_covariant_riemann_symmetries G (x := x)
  have hinv := metricInverseInBasis_identity_of_orthonormal G basis hON
  have htrace : NablaRicTraceAt basis identityInvMetric nRm nRic :=
    levi_civita_covariant_ricci_eq_riemann_trace G basis identityInvMetric hinv
  have hcomp : ∀ i j k l : Fin 3, standardRmCompAt basis Q i j k l =
      nRm (vec5 D (basis i) (basis j) (basis k) (basis l)) := by
    intro i j k l
    rw [standardRmCompAt_apply, rm04CompAt_apply, hQ]
  have hricci : ∀ i j : Fin 3,
      ricciCompAt (I := 𝓡 3) basis Ric' i j = standardRicci3 (standardRmCompAt basis Q) i j := by
    intro i j
    rw [ricciCompAt_apply, hRic', htrace D (basis i) (basis j), sum_identityInvMetric]
    simp only [standardRicci3, hcomp, Fin.sum_univ_three]
    rw [hsymm.1 D (basis 0) (basis i) (basis j) (basis 0),
      hsymm.1 D (basis 1) (basis i) (basis j) (basis 1),
      hsymm.1 D (basis 2) (basis i) (basis j) (basis 2)]
    ring
  have hdata : RiemannFromRicci3DTraceDataAt G Ric'
      (standardScalar3 (standardRmCompAt basis Q)) Q basis :=
    { orthonormal := horth
      curvature_symmetries :=
        { anti_first := by
            intro i j k l
            rw [hcomp, hcomp]
            exact hsymm.2.1 D (basis i) (basis j) (basis k) (basis l)
          anti_last := by
            intro i j k l
            rw [hcomp, hcomp]
            have h := hsymm.1 D (basis i) (basis j) (basis k) (basis l)
            linarith
          block_symm := by
            intro i j k l
            rw [hcomp, hcomp]
            exact hsymm.2.2 D (basis k) (basis l) (basis i) (basis j) }
      ricci_trace := hricci
      scalar_trace := rfl }
  have hscalar : standardScalar3 (standardRmCompAt basis Q) = -nablaRicTrace G x basis D := by
    rw [standardScalar3, ← hricci 0 0, ← hricci 1 1, ← hricci 2 2, ricciCompAt_apply,
      ricciCompAt_apply, ricciCompAt_apply, hRic', hRic', hRic', nablaRicTrace,
      Fin.sum_univ_three]
    ring
  have hform := rm04_kn_gform hdata X Y Z W
  rw [hQ, hRic', hRic', hRic', hRic', hscalar] at hform
  change nRm (vec5 D X Y Z W) = _
  rw [hform]
  ring

/-- The derivative of the curvature tensor with one vector `N` in the outer slots and two
vectors orthogonal to it in the inner slots. -/
theorem nablaRm04_normal_tangential (G : SmoothRiemannianMetric (𝓡 3) M) (x : M)
    (basis : Module.Basis (Fin 3) ℝ (TangentSpace (𝓡 3) x))
    (horth : OrthonormalBasisAt G x basis) (D N a b : TangentSpace (𝓡 3) x)
    (ha : G.inner x N a = 0) (hb : G.inner x N b = 0) :
    metricNabla0S G (metricRm04 G) x (vec5 D N a b N) =
      G.inner x N N * (metricNabla0S G (metricRicci G) x (vec3 D a b) -
          nablaRicTrace G x basis D / 2 * G.inner x a b) +
        metricNabla0S G (metricRicci G) x (vec3 D N N) * G.inner x a b := by
  rw [nablaRm04_three_formula G x basis horth, G.symm x a N, ha, hb]
  ring

end BryantVerification.Roundness
