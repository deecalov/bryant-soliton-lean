import BryantVerification.CoordinateGeodesicPotential

/-! # Conservation of metric speed from the geodesic equation

The derivative of energy is calculated using the metric's actual partial
derivatives. Metric compatibility is the proved Levi-Civita identity, rather
than a new geometric certificate.
-/

namespace BryantVerification

open Finset

variable {N : ℕ}

private lemma sum_rotate_three {ι κ η : Type*} [Fintype ι] [Fintype κ] [Fintype η]
    (f : ι → κ → η → ℝ) :
    (∑ a, ∑ b, ∑ c, f a b c) = ∑ c, ∑ a, ∑ b, f a b c := by
  calc
    _ = ∑ a, ∑ c, ∑ b, f a b c :=
      Finset.sum_congr rfl (fun _ _ => Finset.sum_comm)
    _ = _ := Finset.sum_comm

private lemma sum_rotate_four {ι κ η μ : Type*}
    [Fintype ι] [Fintype κ] [Fintype η] [Fintype μ]
    (f : ι → κ → η → μ → ℝ) :
    (∑ a, ∑ b, ∑ c, ∑ d, f a b c d) = ∑ d, ∑ c, ∑ a, ∑ b, f a b c d := by
  calc
    _ = ∑ a, ∑ d, ∑ b, ∑ c, f a b c d :=
      Finset.sum_congr rfl (fun a _ => sum_rotate_three (f a))
    _ = ∑ d, ∑ a, ∑ b, ∑ c, f a b c d := Finset.sum_comm
    _ = _ := Finset.sum_congr rfl (fun d _ => sum_rotate_three (fun a b c => f a b c d))

theorem tensorEvaluation_symm {T : Matrix (Fin N) (Fin N) ℝ}
    (hT : ∀ i j, T i j = T j i) (v w : Fin N → ℝ) :
    tensorEvaluation T v w = tensorEvaluation T w v := by
  unfold tensorEvaluation
  rw [Finset.sum_comm]
  apply Finset.sum_congr rfl
  intro i _
  apply Finset.sum_congr rfl
  intro j _
  rw [hT j i]
  ring

/-- The metric variation along a velocity cancels twice the geodesic
acceleration paired with that velocity. -/
theorem metricVariation_geodesicAcceleration
    {g gi : (Fin N → ℝ) → Matrix (Fin N) (Fin N) ℝ}
    (hg : ∀ y i j, g y i j = g y j i) (x v : Fin N → ℝ)
    (hgi : ∀ i j, gi x i j = gi x j i)
    (hinv : ∀ i j, ∑ k, gi x i k * g x j k = if i = j then 1 else 0) :
    (∑ k, ∑ i, ∑ j, pderiv k (fun y => g y i j) x * v k * v i * v j) =
      -2 * tensorEvaluation (g x) (geodesicAcceleration g gi x v) v := by
  simp_rw [christoffel_metric_compatible hg hgi hinv]
  simp only [Finset.sum_mul, add_mul, Finset.sum_add_distrib]
  have hsecond :
      (∑ k, ∑ i, ∑ j, ∑ l, christoffel g gi x l k j * g x i l * v k * v i * v j) =
      ∑ k, ∑ i, ∑ j, ∑ l, christoffel g gi x l k i * g x l j * v k * v i * v j := by
    apply Finset.sum_congr rfl
    intro k _
    rw [Finset.sum_comm]
    apply Finset.sum_congr rfl
    intro i _
    apply Finset.sum_congr rfl
    intro j _
    apply Finset.sum_congr rfl
    intro l _
    rw [hg x j l]
    ring
  rw [hsecond]
  have hfirst :
      (∑ k, ∑ i, ∑ j, ∑ l, christoffel g gi x l k i * g x l j * v k * v i * v j) =
      -tensorEvaluation (g x) (geodesicAcceleration g gi x v) v := by
    rw [sum_rotate_four]
    unfold tensorEvaluation geodesicAcceleration
    simp only [mul_neg, neg_mul, Finset.sum_neg_distrib, neg_neg,
      Finset.sum_mul, Finset.mul_sum]
    apply Finset.sum_congr rfl
    intro l _
    apply Finset.sum_congr rfl
    intro j _
    apply Finset.sum_congr rfl
    intro k _
    apply Finset.sum_congr rfl
    intro i _
    ring
  rw [hfirst]
  ring

/-- Energy has zero derivative along an affine geodesic. -/
theorem hasDerivAt_geodesic_energy_zero
    {g gi : (Fin N → ℝ) → Matrix (Fin N) (Fin N) ℝ}
    {γ velocity : ℝ → (Fin N → ℝ)} {t : ℝ}
    (hg : ∀ y i j, g y i j = g y j i)
    (hgi : ∀ i j, gi (γ t) i j = gi (γ t) j i)
    (hinv : ∀ i j, ∑ k, gi (γ t) i k * g (γ t) j k = if i = j then 1 else 0)
    (hdg : ∀ i j, DifferentiableAt ℝ (fun y => g y i j) (γ t))
    (hγ : HasDerivAt γ (velocity t) t)
    (hv : HasDerivAt velocity (geodesicAcceleration g gi (γ t) (velocity t)) t) :
    HasDerivAt (fun s => tensorEvaluation (g (γ s)) (velocity s) (velocity s)) 0 t := by
  have h := HasDerivAt.fun_sum (u := Finset.univ) (fun i _ =>
    HasDerivAt.fun_sum (u := Finset.univ) (fun j _ =>
      ((hasDerivAt_potential_along_curve (hdg i j) hγ).mul
        ((hasDerivAt_pi.mp hv) i)).mul ((hasDerivAt_pi.mp hv) j)))
  convert! h using 1
  unfold potentialSlope
  simp only [add_mul, Finset.sum_add_distrib, Finset.sum_mul]
  have hvar :
      (∑ i, ∑ j, ∑ k,
        pderiv k (fun y => g y i j) (γ t) * velocity t k * velocity t i * velocity t j) =
      -2 * tensorEvaluation (g (γ t))
        (geodesicAcceleration g gi (γ t) (velocity t)) (velocity t) := by
    rw [sum_rotate_three]
    exact metricVariation_geodesicAcceleration hg (γ t) (velocity t) hgi hinv
  rw [hvar]
  change 0 = -2 * tensorEvaluation (g (γ t))
      (geodesicAcceleration g gi (γ t) (velocity t)) (velocity t) +
    tensorEvaluation (g (γ t)) (geodesicAcceleration g gi (γ t) (velocity t)) (velocity t) +
    tensorEvaluation (g (γ t)) (velocity t) (geodesicAcceleration g gi (γ t) (velocity t))
  rw [tensorEvaluation_symm (hg (γ t)) (velocity t)]
  ring

/-- Metric speed is constant on every open interval of existence. This does
not assume that the interval is already all of real time. -/
theorem coordinate_geodesic_energy_constant
    {g gi : (Fin N → ℝ) → Matrix (Fin N) (Fin N) ℝ}
    {γ velocity : ℝ → (Fin N → ℝ)} {a b s t : ℝ}
    (hg : ∀ y i j, g y i j = g y j i)
    (hgi : ∀ r ∈ Set.Ioo a b, ∀ i j, gi (γ r) i j = gi (γ r) j i)
    (hinv : ∀ r ∈ Set.Ioo a b, ∀ i j,
      ∑ k, gi (γ r) i k * g (γ r) j k = if i = j then 1 else 0)
    (hdg : ∀ r ∈ Set.Ioo a b, ∀ i j, DifferentiableAt ℝ (fun y => g y i j) (γ r))
    (hγ : ∀ r ∈ Set.Ioo a b, HasDerivAt γ (velocity r) r)
    (hv : ∀ r ∈ Set.Ioo a b,
      HasDerivAt velocity (geodesicAcceleration g gi (γ r) (velocity r)) r)
    (hs : s ∈ Set.Ioo a b) (ht : t ∈ Set.Ioo a b) :
    tensorEvaluation (g (γ s)) (velocity s) (velocity s) =
      tensorEvaluation (g (γ t)) (velocity t) (velocity t) := by
  have hd := fun r hr => hasDerivAt_geodesic_energy_zero hg (hgi r hr) (hinv r hr)
    (hdg r hr) (hγ r hr) (hv r hr)
  exact isOpen_Ioo.is_const_of_deriv_eq_zero (convex_Ioo a b).isPreconnected
    (fun r hr => (hd r hr).differentiableAt.differentiableWithinAt)
    (fun r hr => (hd r hr).deriv) hs ht

end BryantVerification
