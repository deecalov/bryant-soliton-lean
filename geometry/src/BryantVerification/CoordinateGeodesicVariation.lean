import BryantVerification.CoordinateGeodesicEnergy

/-! # Metric compatibility and the first variation of geodesic energy -/

namespace BryantVerification
namespace GeodesicVariation

open Finset

variable {N : ℕ}

private lemma rotate_three {ι κ η : Type*} [Fintype ι] [Fintype κ] [Fintype η]
    (f : ι → κ → η → ℝ) :
    (∑ a, ∑ b, ∑ c, f a b c) = ∑ c, ∑ a, ∑ b, f a b c := by
  calc
    _ = ∑ a, ∑ c, ∑ b, f a b c := Finset.sum_congr rfl (fun _ _ => Finset.sum_comm)
    _ = _ := Finset.sum_comm

private lemma rotate_four {ι κ η μ : Type*}
    [Fintype ι] [Fintype κ] [Fintype η] [Fintype μ] (f : ι → κ → η → μ → ℝ) :
    (∑ a, ∑ b, ∑ c, ∑ d, f a b c d) = ∑ d, ∑ c, ∑ a, ∑ b, f a b c d := by
  calc
    _ = ∑ a, ∑ d, ∑ b, ∑ c, f a b c d :=
      Finset.sum_congr rfl (fun a _ => rotate_three (f a))
    _ = ∑ d, ∑ a, ∑ b, ∑ c, f a b c d := Finset.sum_comm
    _ = _ := Finset.sum_congr rfl (fun d _ => rotate_three (fun a b c => f a b c d))

private lemma rotate_four_middle {ι κ η μ : Type*}
    [Fintype ι] [Fintype κ] [Fintype η] [Fintype μ] (f : ι → κ → η → μ → ℝ) :
    (∑ a, ∑ b, ∑ c, ∑ d, f a b c d) = ∑ b, ∑ d, ∑ a, ∑ c, f a b c d := by
  calc
    _ = ∑ b, ∑ a, ∑ c, ∑ d, f a b c d := Finset.sum_comm
    _ = _ := Finset.sum_congr rfl (fun b _ => rotate_three (fun a c d => f a b c d))

noncomputable def connection
    (g gi : (Fin N → ℝ) → Matrix (Fin N) (Fin N) ℝ)
    (x a b : Fin N → ℝ) : Fin N → ℝ :=
  fun k => ∑ i, ∑ j, christoffel g gi x k i j * a i * b j

noncomputable def metricDerivative
    (g : (Fin N → ℝ) → Matrix (Fin N) (Fin N) ℝ)
    (x a b c : Fin N → ℝ) : ℝ :=
  ∑ k, ∑ i, ∑ j, pderiv k (fun y => g y i j) x * a k * b i * c j

theorem connection_symm
    {g gi : (Fin N → ℝ) → Matrix (Fin N) (Fin N) ℝ}
    (hg : ∀ y i j, g y i j = g y j i) (x a b : Fin N → ℝ) :
    connection g gi x a b = connection g gi x b a := by
  ext k
  unfold connection
  rw [Finset.sum_comm]
  apply Finset.sum_congr rfl
  intro i _
  apply Finset.sum_congr rfl
  intro j _
  rw [christoffel_symm g gi hg x k j i]
  ring

theorem metricDerivative_compatible
    {g gi : (Fin N → ℝ) → Matrix (Fin N) (Fin N) ℝ}
    (hg : ∀ y i j, g y i j = g y j i) (x a b c : Fin N → ℝ)
    (hgi : ∀ i j, gi x i j = gi x j i)
    (hinv : ∀ i j, ∑ k, gi x i k * g x j k = if i = j then 1 else 0) :
    metricDerivative g x a b c =
      tensorEvaluation (g x) (connection g gi x a b) c +
        tensorEvaluation (g x) b (connection g gi x a c) := by
  unfold metricDerivative
  simp_rw [christoffel_metric_compatible hg hgi hinv]
  simp only [Finset.sum_mul, add_mul, Finset.sum_add_distrib]
  congr 1
  · rw [rotate_four]
    unfold tensorEvaluation connection
    simp only [Finset.sum_mul, Finset.mul_sum]
    apply Finset.sum_congr rfl
    intro l _
    apply Finset.sum_congr rfl
    intro j _
    apply Finset.sum_congr rfl
    intro k _
    apply Finset.sum_congr rfl
    intro i _
    ring
  · rw [rotate_four_middle]
    unfold tensorEvaluation connection
    simp only [Finset.mul_sum]
    apply Finset.sum_congr rfl
    intro i _
    apply Finset.sum_congr rfl
    intro l _
    apply Finset.sum_congr rfl
    intro k _
    apply Finset.sum_congr rfl
    intro j _
    ring

theorem tensorEvaluation_neg_left (T : Matrix (Fin N) (Fin N) ℝ) (v w : Fin N → ℝ) :
    tensorEvaluation T (-v) w = -tensorEvaluation T v w := by
  simp [tensorEvaluation, Finset.sum_neg_distrib]

/-- The algebraic first-variation identity is forced by the actual
torsion-free metric connection, not supplied as a Gauss certificate. -/
theorem first_variation_identity
    {g gi : (Fin N → ℝ) → Matrix (Fin N) (Fin N) ℝ}
    (hg : ∀ y i j, g y i j = g y j i) (x v w z : Fin N → ℝ)
    (hgi : ∀ i j, gi x i j = gi x j i)
    (hinv : ∀ i j, ∑ k, gi x i k * g x j k = if i = j then 1 else 0) :
    metricDerivative g x v v w +
        tensorEvaluation (g x) (geodesicAcceleration g gi x v) w + tensorEvaluation (g x) v z =
      (metricDerivative g x w v v + tensorEvaluation (g x) z v +
        tensorEvaluation (g x) v z) / 2 := by
  have ha : geodesicAcceleration g gi x v = -connection g gi x v v := rfl
  rw [metricDerivative_compatible hg x v v w hgi hinv,
    metricDerivative_compatible hg x w v v hgi hinv, ha, tensorEvaluation_neg_left,
    connection_symm hg x w v,
    tensorEvaluation_symm (hg x) (connection g gi x v w) v,
    tensorEvaluation_symm (hg x) z v]
  ring

theorem hasDerivAt_metric_pairing
    {g : (Fin N → ℝ) → Matrix (Fin N) (Fin N) ℝ}
    {γ v w : ℝ → (Fin N → ℝ)} {t : ℝ} {dγ dv dw : Fin N → ℝ}
    (hg : ∀ i j, DifferentiableAt ℝ (fun y => g y i j) (γ t))
    (hγ : HasDerivAt γ dγ t) (hv : HasDerivAt v dv t) (hw : HasDerivAt w dw t) :
    HasDerivAt (fun s => tensorEvaluation (g (γ s)) (v s) (w s))
      (metricDerivative g (γ t) dγ (v t) (w t) +
        tensorEvaluation (g (γ t)) dv (w t) + tensorEvaluation (g (γ t)) (v t) dw) t := by
  have h := HasDerivAt.fun_sum (u := Finset.univ) (fun i _ =>
    HasDerivAt.fun_sum (u := Finset.univ) (fun j _ =>
      ((hasDerivAt_potential_along_curve (hg i j) hγ).mul
        ((hasDerivAt_pi.mp hv) i)).mul ((hasDerivAt_pi.mp hw) j)))
  convert! h using 1
  unfold potentialSlope tensorEvaluation metricDerivative
  simp only [add_mul, Finset.sum_add_distrib, Finset.sum_mul]
  rw [show (∑ i, ∑ j, ∑ k,
      pderiv k (fun y => g y i j) (γ t) * dγ k * v t i * w t j) =
      ∑ k, ∑ i, ∑ j, pderiv k (fun y => g y i j) (γ t) * dγ k * v t i * w t j from
    rotate_three (fun i j k => pderiv k (fun y => g y i j) (γ t) * dγ k * v t i * w t j)]
  rfl

end GeodesicVariation
end BryantVerification
