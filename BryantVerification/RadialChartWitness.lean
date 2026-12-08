import BryantVerification.RadialStandardGeometry

/-! # The geometric chart hypotheses have concrete inhabitants -/

namespace BryantVerification
namespace GlobalRadialChart

open CartesianChart
open scoped ContDiff Manifold

set_option backward.isDefEq.respectTransparency false

def quadraticRadialPotential : ConvexRadialPotential where
  value r := r * r
  slope r := 2 * r
  second _ := 2
  derivative r _ := by
    simpa [pow_two] using (hasDerivAt_pow (𝕜 := ℝ) 2 r)
  slope_derivative r _ := by
    simpa only [mul_one] using (hasDerivAt_id' (x := r)).const_mul 2
  critical := by ring
  strict_convexity _ _ := by norm_num

variable {N : ℕ}

noncomputable def euclideanNormalData (z : Fin N) : RotationalNormalData N (Fin N → ℝ) where
  tip := 0
  axis := z
  normal := id
  normal_zero := rfl
  smooth_normal := contMDiff_id
  potential := CartesianChart.sq
  potential_continuous := by unfold CartesianChart.sq; fun_prop
  rotations := orthoMap
  normal_equivariant _ _ _ := rfl
  potential_invariant _ hQ x := ortho_sq hQ x
  radial := quadraticRadialPotential
  potential_on_axis r := sq_axisPt z r

theorem normalDifferential_id (x : Fin N → ℝ) :
    normalDifferential (id : (Fin N → ℝ) → (Fin N → ℝ)) x =
      ContinuousLinearMap.id ℝ (Fin N → ℝ) := by
  unfold normalDifferential
  rw [mfderiv_id]
  rfl

/-- Euclidean normal geometry satisfies every orbit, Gauss and tip condition
in every positive dimension.  This is a consistency witness for the input
class, not a hypothesis in the global-chart theorem. -/
noncomputable def euclideanRotationalGeometry (z : Fin N) :
    StandardRotationalGeometry N (Fin N → ℝ) where
  toRotationalNormalData := euclideanNormalData z
  metric := cartRiemannianMetric (A := fun _ => 1) (B := fun _ => 0)
    (fun _ => zero_lt_one) (fun _ => by ring)
  rotation_metric Q hQ x v w := by
    change gCLM (fun _ => 1) (fun _ => 0) (orthoMap Q x)
      (normalDifferential (id : (Fin N → ℝ) → (Fin N → ℝ)) (orthoMap Q x) (orthoMap Q v))
      (normalDifferential (id : (Fin N → ℝ) → (Fin N → ℝ)) (orthoMap Q x) (orthoMap Q w)) =
      gCLM (fun _ => 1) (fun _ => 0) x
        (normalDifferential (id : (Fin N → ℝ) → (Fin N → ℝ)) x v)
        (normalDifferential (id : (Fin N → ℝ) → (Fin N → ℝ)) x w)
    rw [normalDifferential_id, normalDifferential_id]
    change gCLM (fun _ => 1) (fun _ => 0) (orthoMap Q x) (orthoMap Q v) (orthoMap Q w) =
      gCLM (fun _ => 1) (fun _ => 0) x v w
    simpa [gCLM_apply, gCart] using orthogonal_dot_product hQ v w
  orbit := rotationTangent
  principal_rank _ hp := rotationTangent_rank hp
  differential_equivariance x := by
    change (normalDifferential (id : (Fin N → ℝ) → (Fin N → ℝ)) x).toLinearMap.comp
      (rotationTangent x) = rotationTangent x
    rw [normalDifferential_id]
    rfl
  gauss x w := by
    change gCLM (fun _ => 1) (fun _ => 0) x
      (normalDifferential (id : (Fin N → ℝ) → (Fin N → ℝ)) x x)
      (normalDifferential (id : (Fin N → ℝ) → (Fin N → ℝ)) x w) = _
    rw [normalDifferential_id]
    change gCLM (fun _ => 1) (fun _ => 0) x x w = _
    simp [gCLM_apply, gCart]
  tip_regular := by
    change Function.Bijective (normalDifferential (id : (Fin N → ℝ) → (Fin N → ℝ)) 0)
    rw [normalDifferential_id]
    exact Function.bijective_id

theorem exists_standardRotationalGeometry (z : Fin N) :
    Nonempty (StandardRotationalGeometry N (Fin N → ℝ)) :=
  ⟨euclideanRotationalGeometry z⟩

theorem euclidean_globalChart_apply (z : Fin N) (x : Fin N → ℝ) :
    (euclideanRotationalGeometry z).globalChart x = x := rfl

end GlobalRadialChart
end BryantVerification
