import BryantSymmetry.CoefficientAlgebra

/-! Bounds for all derivatives in a differential algebra with bounded generators.

`PolyGen U 𝒢` is the set of the sequences of functions on an open set `U` of space-time
obtained from a family `𝒢` of generators and constants by sums and products, up to equality
on `U`.

`PolyGen.coefClass`: if the generators are smooth on `U` and eventually bounded near every
point, and the derivative of every generator along every frame direction is again in
`PolyGen U 𝒢`, then every element of `PolyGen U 𝒢` is a coefficient sequence: all its
derivatives along the frame are eventually bounded near every point of `U`.

The statement turns bounds for the space derivatives of the solutions of a nonlinear
evolution equation `∂_t w = F(w, ∂w, ∂²w)` with polynomial right hand side into bounds for
all mixed derivatives; no estimate is proved by induction on the order, the induction is on
the structure of the polynomials (`PolyGen.deriv_mem`, the Leibniz rule). -/
noncomputable section
set_option autoImplicit false
open MeasureTheory Set Filter
open scoped Topology ContDiff BigOperators
set_option maxHeartbeats 2000000
set_option backward.isDefEq.respectTransparency false

namespace BryantVerification.ParabolicJets
open BryantVerification.ParabolicLp
local notation "E3" => EuclideanSpace ℝ (Fin 3)
local notation "ST3" => WithLp 2 (ℝ × E3)

/-- Polynomials in the generators `𝒢`, up to equality on `U`. -/
inductive PolyGen (U : Set ST3) (𝒢 : (ℕ → ST3 → ℂ) → Prop) : (ℕ → ST3 → ℂ) → Prop
  | gen {c : ℕ → ST3 → ℂ} : 𝒢 c → PolyGen U 𝒢 c
  | const (κ : ℂ) : PolyGen U 𝒢 (fun _ _ => κ)
  | add {f g : ℕ → ST3 → ℂ} : PolyGen U 𝒢 f → PolyGen U 𝒢 g →
      PolyGen U 𝒢 (fun n z => f n z + g n z)
  | mul {f g : ℕ → ST3 → ℂ} : PolyGen U 𝒢 f → PolyGen U 𝒢 g →
      PolyGen U 𝒢 (fun n z => f n z * g n z)
  | congr {f g : ℕ → ST3 → ℂ} : PolyGen U 𝒢 f → (∀ n, ∀ z ∈ U, g n z = f n z) → PolyGen U 𝒢 g

variable {U : Set ST3} {𝒢 : (ℕ → ST3 → ℂ) → Prop} {f g : ℕ → ST3 → ℂ}

theorem PolyGen.neg (hf : PolyGen U 𝒢 f) : PolyGen U 𝒢 (fun n z => -f n z) :=
  PolyGen.congr (PolyGen.mul (PolyGen.const (-1)) hf) fun _ _ _ => (neg_one_mul _).symm

theorem PolyGen.sub (hf : PolyGen U 𝒢 f) (hg : PolyGen U 𝒢 g) :
    PolyGen U 𝒢 (fun n z => f n z - g n z) :=
  PolyGen.congr (PolyGen.add hf hg.neg) fun _ _ _ => sub_eq_add_neg _ _

theorem PolyGen.sum {κ : Type*} (s : Finset κ) {F : κ → ℕ → ST3 → ℂ}
    (h : ∀ i ∈ s, PolyGen U 𝒢 (F i)) : PolyGen U 𝒢 (fun n z => ∑ i ∈ s, F i n z) := by
  classical
  induction s using Finset.induction_on with
  | empty => simpa only [Finset.sum_empty] using (PolyGen.const (U := U) (𝒢 := 𝒢) 0)
  | insert a s ha ih =>
    have he : (fun n z => ∑ i ∈ insert a s, F i n z) =
        fun n z => F a n z + ∑ i ∈ s, F i n z := by
      funext n z
      rw [Finset.sum_insert ha]
    rw [he]
    exact PolyGen.add (h a (Finset.mem_insert_self a s))
      (ih fun i hi => h i (Finset.mem_insert_of_mem hi))

/-- The elements are smooth when the generators are. -/
theorem PolyGen.smooth (h𝒢 : ∀ c, 𝒢 c → ∀ n, ContDiffOn ℝ ∞ (c n) U) (h : PolyGen U 𝒢 f) :
    ∀ n, ContDiffOn ℝ ∞ (f n) U := by
  induction h with
  | gen hc => exact h𝒢 _ hc
  | const κ => exact fun _ => contDiffOn_const
  | add _ _ ihf ihg => exact fun n => (ihf n).add (ihg n)
  | mul _ _ ihf ihg => exact fun n => (ihf n).mul (ihg n)
  | congr _ he ih => exact fun n => (ih n).congr (he n)

/-- The elements are eventually locally bounded when the generators are. -/
theorem PolyGen.locBdd (hU : IsOpen U) (h𝒢 : ∀ c, 𝒢 c → LocBdd U c) (h : PolyGen U 𝒢 f) :
    LocBdd U f := by
  induction h with
  | gen hc => exact h𝒢 _ hc
  | const κ => exact (CoefClass.const U κ).locBdd
  | add _ _ ihf ihg => exact ihf.add ihg
  | mul _ _ ihf ihg => exact ihf.mul ihg
  | congr _ he ih => exact ih.congr hU he

/-- **The Leibniz rule: the derivative in a direction keeps the algebra as soon as it maps
the generators into the algebra.** -/
theorem PolyGen.deriv_mem (hU : IsOpen U) (h𝒢 : ∀ c, 𝒢 c → ∀ n, ContDiffOn ℝ ∞ (c n) U) (v : ST3)
    (hv : ∀ c, 𝒢 c → PolyGen U 𝒢 (fun n => dv v (c n))) (h : PolyGen U 𝒢 f) :
    PolyGen U 𝒢 (fun n => dv v (f n)) := by
  induction h with
  | gen hc => exact hv _ hc
  | const κ =>
    refine PolyGen.congr (PolyGen.const 0) fun n z _ => ?_
    unfold dv
    rw [fderiv_fun_const]
    rfl
  | @add f₁ g₁ hf hg ihf ihg =>
    refine PolyGen.congr (PolyGen.add ihf ihg) fun n z hz => ?_
    exact dv_add (differentiableAt_of_contDiffOn hU (PolyGen.smooth h𝒢 hf n) hz)
      (differentiableAt_of_contDiffOn hU (PolyGen.smooth h𝒢 hg n) hz) v
  | @mul f₁ g₁ hf hg ihf ihg =>
    refine PolyGen.congr (PolyGen.add (PolyGen.mul ihf hg) (PolyGen.mul hf ihg)) fun n z hz => ?_
    exact dv_mul (differentiableAt_of_contDiffOn hU (PolyGen.smooth h𝒢 hf n) hz)
      (differentiableAt_of_contDiffOn hU (PolyGen.smooth h𝒢 hg n) hz) v
  | congr _ he ih => exact PolyGen.congr ih fun n z hz => dv_congr hU (he n) v z hz

/-- The iterated derivatives along the frame stay in the algebra. -/
theorem PolyGen.iterated_mem (hU : IsOpen U) (h𝒢 : ∀ c, 𝒢 c → ∀ n, ContDiffOn ℝ ∞ (c n) U)
    (hd : ∀ (d : Option (Fin 3)) c, 𝒢 c → PolyGen U 𝒢 (fun n => dv (dir d) (c n)))
    (h : PolyGen U 𝒢 f) (ℓ : List (Option (Fin 3))) :
    PolyGen U 𝒢 (fun n => Dl (ℓ.map dir) (f n)) := by
  induction ℓ with
  | nil => exact h
  | cons d ℓ ih => exact PolyGen.deriv_mem hU h𝒢 (dir d) (hd d) ih

/-- **All derivatives of the elements of a differential algebra with smooth eventually
locally bounded generators are eventually locally bounded.** -/
theorem PolyGen.coefClass (hU : IsOpen U) (h𝒢 : ∀ c, 𝒢 c → ∀ n, ContDiffOn ℝ ∞ (c n) U)
    (hb : ∀ c, 𝒢 c → LocBdd U c)
    (hd : ∀ (d : Option (Fin 3)) c, 𝒢 c → PolyGen U 𝒢 (fun n => dv (dir d) (c n)))
    (h : PolyGen U 𝒢 f) : CoefClass U f :=
  ⟨PolyGen.smooth h𝒢 h, fun ℓ => PolyGen.locBdd hU hb (PolyGen.iterated_mem hU h𝒢 hd h ℓ)⟩

end BryantVerification.ParabolicJets
