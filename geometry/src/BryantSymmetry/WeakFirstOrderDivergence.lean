import BryantSymmetry.EllipticSystemRepresentative
import DifferentialGeometry.Analysis.Elliptic.Euclidean.WeakFormulation
import DifferentialGeometry.Analysis.Elliptic.Coefficients.Extension
import DifferentialGeometry.Analysis.Sobolev.Euclidean.WeakDerivative.Classical
import DifferentialGeometry.Analysis.Sobolev.Euclidean.Multiplication.SmoothCoefWeakPartialIBP

/-! From a first order weak identity to the scalar-principal weak system.

Let `u_l`, `l ∈ ι`, be functions of class `W^{1,2}` on an open set `Ω` of the Euclidean space,
with weak partial derivatives `p_{l,m}`, and suppose that for one index `k` and every smooth
test function `φ` with compact support in `Ω`

    ∫ φ (Σ_l u_l A0_l + Σ_{l,m} p_{l,m} A1_{l,m})
      + Σ_n ∂_n φ (Σ_l u_l T_{l,n} + Σ_m a_{n,m} p_{k,m}) = 0

with smooth coefficients. This is what a covariant divergence-form system gives after the
substitution of the test fields `φ (ρ G)⁻¹ e_k`: the derivative of `φ` meets the principal
part only through the component `k`, and meets the other components only through their
values. The terms `u_l T_{l,n} ∂_n φ` are integrated by parts weakly, and

    div (a ∇u_k) = - (Σ_{l,n} (T_{l,n} - A1_{l,n}) p_{l,n} + Σ_l (Σ_n ∂_n T_{l,n} - A0_l) u_l)

in the weak sense (`hasWeakDiv_of_first_order_identity`). If this holds for every `k` with one
positive definite matrix field `a`, the system has exactly the form required by
`exists_smooth_representative_of_weak_system`, and the functions `u_k` have smooth
representatives (`exists_smooth_representative_of_first_order_identity`). No continuity of the
given representatives and no further identity is assumed. -/
noncomputable section
set_option autoImplicit false
open MeasureTheory Set Filter
open DifferentialGeometry.Analysis DifferentialGeometry.Analysis.Sobolev
open DifferentialGeometry.Analysis.Sobolev.Euclidean
open DifferentialGeometry.Analysis.Sobolev.NirenbergEuclidean DeGiorgi
open DifferentialGeometry.Analysis.Laplacian.MetricExtension
open scoped ENNReal ContDiff Topology

namespace BryantVerification.EllipticSystem

variable {d : ℕ}
local notation "E" => EuclideanSpace ℝ (Fin d)

/-- A square integrable function, multiplied by a coefficient smooth on the open set and by a
test function with compact support in it, is integrable. -/
theorem integrable_mul_coeff_test {Ω : Set E} (hΩ : IsOpen Ω) {f c θ : E → ℝ}
    (hf : MemLp f 2 (volume.restrict Ω)) (hc : ContDiffOn ℝ ∞ c Ω)
    (hθ : ContDiff ℝ ∞ θ) (hθc : HasCompactSupport θ) (hθΩ : tsupport θ ⊆ Ω) :
    Integrable (fun z => f z * (θ z * c z)) (volume.restrict Ω) := by
  have hs : ContDiff ℝ ∞ (fun z => θ z • c z) := contDiff_cutoff_smul hΩ hθ hθΩ hc
  have hcs : HasCompactSupport (fun z => θ z • c z) := hθc.smul_right
  have hL : MemLp (fun z => θ z • c z) 2 (volume.restrict Ω) :=
    (hs.continuous.memLp_of_hasCompactSupport (μ := volume) (p := 2) hcs).restrict Ω
  exact MemLp.integrable_mul hf hL

/-- A double finite sum of integrable functions is integrable. -/
theorem integrable_sum_sum {α : Type*} [MeasurableSpace α] {μ : Measure α}
    {κ κ' : Type*} [Fintype κ] [Fintype κ'] (F : κ → κ' → α → ℝ)
    (hF : ∀ i j, Integrable (F i j) μ) : Integrable (fun z => ∑ i, ∑ j, F i j z) μ :=
  integrable_finsetSum _ fun i _ => integrable_finsetSum _ fun j _ => hF i j

/-- The integral of a double finite sum. -/
theorem integral_sum_sum {α : Type*} [MeasurableSpace α] {μ : Measure α}
    {κ κ' : Type*} [Fintype κ] [Fintype κ'] (F : κ → κ' → α → ℝ)
    (hF : ∀ i j, Integrable (F i j) μ) :
    ∫ z, ∑ i, ∑ j, F i j z ∂μ = ∑ i, ∑ j, ∫ z, F i j z ∂μ := by
  rw [integral_finsetSum _ fun i _ => integrable_finsetSum _ fun j _ => hF i j]
  exact Finset.sum_congr rfl fun i _ => integral_finsetSum _ fun j _ => hF i j

/-- The `W^{1,2}` data of the difference of a function of class `W^{1,2}` and a function of
class `C¹` which is square integrable together with its first partial derivatives. The weak
gradient is the difference of the weak gradient and the classical derivative. -/
def witnessSubSmooth {Ω : Set E} (hΩ : IsOpen Ω) {u s : E → ℝ} (hu : MemW1pWitness 2 u Ω)
    (hs : ContDiffOn ℝ 1 s Ω) (hsL : MemLp s 2 (volume.restrict Ω))
    (hsd : ∀ m, MemLp (fun z => fderiv ℝ s z (EuclideanSpace.single m 1)) 2
      (volume.restrict Ω)) :
    MemW1pWitness 2 (fun z => u z - s z) Ω where
  memLp := hu.memLp.sub hsL
  weakGrad := fun z => WithLp.toLp 2 fun m =>
    hu.weakGrad z m - fderiv ℝ s z (EuclideanSpace.single m 1)
  weakGrad_component_memLp := fun m => (hu.weakGrad_component_memLp m).sub (hsd m)
  isWeakGrad := fun m => by
    have hp2 : (1 : ℝ≥0∞) ≤ 2 := by norm_num
    have h := (hu.isWeakGrad m).add
      ((hasWeakPartialDeriv_of_contDiffOn hΩ hs m).const_smul (-1))
      (hu.memLp.locallyIntegrable hp2) ((hsL.const_smul (-1 : ℝ)).locallyIntegrable hp2)
      ((hu.weakGrad_component_memLp m).locallyIntegrable hp2)
      (((hsd m).const_smul (-1 : ℝ)).locallyIntegrable hp2)
    refine h.congr_ae (Filter.Eventually.of_forall fun x => ?_)
      (Filter.Eventually.of_forall fun x => ?_)
    · show u x + (-1 : ℝ) • s x = u x - s x
      rw [smul_eq_mul]
      ring
    · show hu.weakGrad x m + (-1 : ℝ) • fderiv ℝ s x (EuclideanSpace.single m 1) =
        hu.weakGrad x m - fderiv ℝ s x (EuclideanSpace.single m 1)
      rw [smul_eq_mul]
      ring

/-- The weak gradient of the difference, componentwise. -/
theorem witnessSubSmooth_weakGrad {Ω : Set E} (hΩ : IsOpen Ω) {u s : E → ℝ}
    (hu : MemW1pWitness 2 u Ω) (hs : ContDiffOn ℝ 1 s Ω) (hsL : MemLp s 2 (volume.restrict Ω))
    (hsd : ∀ m, MemLp (fun z => fderiv ℝ s z (EuclideanSpace.single m 1)) 2
      (volume.restrict Ω)) (z : E) (m : Fin d) :
    (witnessSubSmooth hΩ hu hs hsL hsd).weakGrad z m =
      hu.weakGrad z m - fderiv ℝ s z (EuclideanSpace.single m 1) := rfl

variable {ι : Type*} [Fintype ι]

/-- The lower order terms of the scalar system obtained from the first order identity. -/
def firstOrderSource (u : ι → E → ℝ) (p : ι → Fin d → E → ℝ)
    (A0 : ι → E → ℝ) (A1 T : ι → Fin d → E → ℝ) (z : E) : ℝ :=
  ∑ l, ∑ n, (T l n z - A1 l n z) * p l n z +
    ∑ l, ((∑ n, fderiv ℝ (T l n) z (EuclideanSpace.single n 1)) - A0 l z) * u l z

/-- **The weak divergence of the principal flux of one component.** The identity of the
hypothesis is tested only against scalar test functions; the terms with the values of the
components against the derivative of the test function are integrated by parts weakly. -/
theorem hasWeakDiv_of_first_order_identity {Ω : Set E} (hΩ : IsOpen Ω)
    (u : ι → E → ℝ) (p : ι → Fin d → E → ℝ)
    (hu : ∀ l, MemLp (u l) 2 (volume.restrict Ω))
    (hp : ∀ l m, MemLp (p l m) 2 (volume.restrict Ω))
    (hup : ∀ l m, HasWeakPartialDeriv m (p l m) (u l) Ω) (k : ι)
    (a : Fin d → Fin d → E → ℝ) (A0 : ι → E → ℝ) (A1 T : ι → Fin d → E → ℝ)
    (ha : ∀ n m, ContDiffOn ℝ ∞ (a n m) Ω) (hA0 : ∀ l, ContDiffOn ℝ ∞ (A0 l) Ω)
    (hA1 : ∀ l m, ContDiffOn ℝ ∞ (A1 l m) Ω) (hT : ∀ l n, ContDiffOn ℝ ∞ (T l n) Ω)
    (hid : ∀ φ : E → ℝ, ContDiff ℝ ∞ φ → HasCompactSupport φ → tsupport φ ⊆ Ω →
      ∫ z in Ω, (φ z * ((∑ l, u l z * A0 l z) + ∑ l, ∑ m, p l m z * A1 l m z) +
        ∑ n, fderiv ℝ φ z (EuclideanSpace.single n 1) *
          ((∑ l, u l z * T l n z) + ∑ m, a n m z * p k m z)) = 0) :
    HasWeakDiv (fun z => -firstOrderSource u p A0 A1 T z)
      (fun z => WithLp.toLp 2 (fun n => ∑ m, a n m z * p k m z)) Ω := by
  intro φ hφ hφc hφs
  have hp2 : (1 : ℝ≥0∞) ≤ 2 := by norm_num
  have hdφ : ∀ n, ContDiff ℝ ∞ (fun z => fderiv ℝ φ z (EuclideanSpace.single n 1)) := fun n =>
    (hφ.fderiv_right (m := ∞) (by rw [ENat.coe_top_add_one])).clm_apply contDiff_const
  have hdφc : ∀ n, HasCompactSupport (fun z => fderiv ℝ φ z (EuclideanSpace.single n 1)) :=
    fun n => hφc.fderiv_apply (𝕜 := ℝ) _
  have hdφs : ∀ n, tsupport (fun z => fderiv ℝ φ z (EuclideanSpace.single n 1)) ⊆ Ω :=
    fun n => (tsupport_fderiv_apply_subset (𝕜 := ℝ) _).trans hφs
  have hdT : ∀ l n, ContDiffOn ℝ ∞
      (fun z => fderiv ℝ (T l n) z (EuclideanSpace.single n 1)) Ω := fun l n =>
    ((hT l n).fderiv_of_isOpen hΩ (by rw [ENat.coe_top_add_one])).clm_apply contDiffOn_const
  -- integrability of the elementary products
  have h1 : ∀ l, Integrable (fun z => u l z * (φ z * A0 l z)) (volume.restrict Ω) :=
    fun l => integrable_mul_coeff_test hΩ (hu l) (hA0 l) hφ hφc hφs
  have h2 : ∀ l m, Integrable (fun z => p l m z * (φ z * A1 l m z)) (volume.restrict Ω) :=
    fun l m => integrable_mul_coeff_test hΩ (hp l m) (hA1 l m) hφ hφc hφs
  have h3 : ∀ n l, Integrable (fun z => u l z *
      (fderiv ℝ φ z (EuclideanSpace.single n 1) * T l n z)) (volume.restrict Ω) :=
    fun n l => integrable_mul_coeff_test hΩ (hu l) (hT l n) (hdφ n) (hdφc n) (hdφs n)
  have h4 : ∀ n m, Integrable (fun z => p k m z *
      (fderiv ℝ φ z (EuclideanSpace.single n 1) * a n m z)) (volume.restrict Ω) :=
    fun n m => integrable_mul_coeff_test hΩ (hp k m) (ha n m) (hdφ n) (hdφc n) (hdφs n)
  have h5 : ∀ l n, Integrable (fun z => p l n z * (φ z * T l n z)) (volume.restrict Ω) :=
    fun l n => integrable_mul_coeff_test hΩ (hp l n) (hT l n) hφ hφc hφs
  have h6 : ∀ l n, Integrable (fun z => u l z *
      (φ z * fderiv ℝ (T l n) z (EuclideanSpace.single n 1))) (volume.restrict Ω) :=
    fun l n => integrable_mul_coeff_test hΩ (hu l) (hdT l n) hφ hφc hφs
  -- the elementary integrals
  obtain ⟨I1, hI1⟩ : ∃ I : ι → ℝ, ∀ l, I l = ∫ z in Ω, u l z * (φ z * A0 l z) :=
    ⟨_, fun _ => rfl⟩
  obtain ⟨I2, hI2⟩ : ∃ I : ι → Fin d → ℝ,
      ∀ l m, I l m = ∫ z in Ω, p l m z * (φ z * A1 l m z) := ⟨_, fun _ _ => rfl⟩
  obtain ⟨I3, hI3⟩ : ∃ I : Fin d → ι → ℝ, ∀ n l, I n l =
      ∫ z in Ω, u l z * (fderiv ℝ φ z (EuclideanSpace.single n 1) * T l n z) :=
    ⟨_, fun _ _ => rfl⟩
  obtain ⟨I4, hI4⟩ : ∃ I : Fin d → Fin d → ℝ, ∀ n m, I n m =
      ∫ z in Ω, p k m z * (fderiv ℝ φ z (EuclideanSpace.single n 1) * a n m z) :=
    ⟨_, fun _ _ => rfl⟩
  obtain ⟨I5, hI5⟩ : ∃ I : ι → Fin d → ℝ,
      ∀ l n, I l n = ∫ z in Ω, p l n z * (φ z * T l n z) := ⟨_, fun _ _ => rfl⟩
  obtain ⟨I6, hI6⟩ : ∃ I : ι → Fin d → ℝ, ∀ l n, I l n =
      ∫ z in Ω, u l z * (φ z * fderiv ℝ (T l n) z (EuclideanSpace.single n 1)) :=
    ⟨_, fun _ _ => rfl⟩
  have j1 : Integrable (fun z => ∑ l, u l z * (φ z * A0 l z)) (volume.restrict Ω) :=
    integrable_finsetSum _ fun l _ => h1 l
  have j2 : Integrable (fun z => ∑ l, ∑ m, p l m z * (φ z * A1 l m z)) (volume.restrict Ω) :=
    integrable_sum_sum _ h2
  have j3 : Integrable (fun z => ∑ n, ∑ l, u l z *
      (fderiv ℝ φ z (EuclideanSpace.single n 1) * T l n z)) (volume.restrict Ω) :=
    integrable_sum_sum _ h3
  have j4 : Integrable (fun z => ∑ n, ∑ m, p k m z *
      (fderiv ℝ φ z (EuclideanSpace.single n 1) * a n m z)) (volume.restrict Ω) :=
    integrable_sum_sum _ h4
  have j5 : Integrable (fun z => ∑ l, ∑ n, p l n z * (φ z * T l n z)) (volume.restrict Ω) :=
    integrable_sum_sum _ h5
  have j6 : Integrable (fun z => ∑ l, ∑ n, u l z *
      (φ z * fderiv ℝ (T l n) z (EuclideanSpace.single n 1))) (volume.restrict Ω) :=
    integrable_sum_sum _ h6
  -- the hypothesis in terms of the elementary integrals
  have e1 : (∑ l, I1 l) + (∑ l, ∑ m, I2 l m) + (∑ n, ∑ l, I3 n l) + (∑ n, ∑ m, I4 n m) = 0 := by
    have hh : ∫ z in Ω, ((∑ l, u l z * (φ z * A0 l z)) +
        (∑ l, ∑ m, p l m z * (φ z * A1 l m z)) +
        (∑ n, ∑ l, u l z * (fderiv ℝ φ z (EuclideanSpace.single n 1) * T l n z)) +
        (∑ n, ∑ m, p k m z * (fderiv ℝ φ z (EuclideanSpace.single n 1) * a n m z))) = 0 := by
      rw [← hid φ hφ hφc hφs]
      refine integral_congr_ae (Filter.Eventually.of_forall fun z => ?_)
      have a1 : φ z * ∑ l, u l z * A0 l z = ∑ l, u l z * (φ z * A0 l z) := by
        rw [Finset.mul_sum]
        exact Finset.sum_congr rfl fun l _ => by ring
      have a2 : φ z * ∑ l, ∑ m, p l m z * A1 l m z =
          ∑ l, ∑ m, p l m z * (φ z * A1 l m z) := by
        rw [Finset.mul_sum]
        refine Finset.sum_congr rfl fun l _ => ?_
        rw [Finset.mul_sum]
        exact Finset.sum_congr rfl fun m _ => by ring
      have a3 : ∑ n, fderiv ℝ φ z (EuclideanSpace.single n 1) *
          ((∑ l, u l z * T l n z) + ∑ m, a n m z * p k m z) =
          (∑ n, ∑ l, u l z * (fderiv ℝ φ z (EuclideanSpace.single n 1) * T l n z)) +
          ∑ n, ∑ m, p k m z * (fderiv ℝ φ z (EuclideanSpace.single n 1) * a n m z) := by
        rw [← Finset.sum_add_distrib]
        refine Finset.sum_congr rfl fun n _ => ?_
        rw [mul_add, Finset.mul_sum, Finset.mul_sum]
        congr 1 <;> exact Finset.sum_congr rfl fun _ _ => by ring
      change _ = φ z * ((∑ l, u l z * A0 l z) + ∑ l, ∑ m, p l m z * A1 l m z) +
        ∑ n, fderiv ℝ φ z (EuclideanSpace.single n 1) *
          ((∑ l, u l z * T l n z) + ∑ m, a n m z * p k m z)
      rw [mul_add, a1, a2, a3]
      ring
    have j12 : Integrable (fun z => (∑ l, u l z * (φ z * A0 l z)) +
        ∑ l, ∑ m, p l m z * (φ z * A1 l m z)) (volume.restrict Ω) := j1.add j2
    have j123 : Integrable (fun z => (∑ l, u l z * (φ z * A0 l z)) +
        (∑ l, ∑ m, p l m z * (φ z * A1 l m z)) +
        ∑ n, ∑ l, u l z * (fderiv ℝ φ z (EuclideanSpace.single n 1) * T l n z))
        (volume.restrict Ω) := j12.add j3
    rw [integral_add j123 j4, integral_add j12 j3, integral_add j1 j2,
      integral_finsetSum _ fun l _ => h1 l, integral_sum_sum _ h2, integral_sum_sum _ h3,
      integral_sum_sum _ h4] at hh
    simpa only [hI1, hI2, hI3, hI4] using hh
  -- weak integration by parts of the terms with the values
  have e2 : ∀ n l, I3 n l = -(I5 l n + I6 l n) := by
    intro n l
    have hw := (HasWeakPartialDeriv.mul_contDiffOn hΩ (hup l n) (hT l n)
      ((hu l).locallyIntegrable hp2) ((hp l n).locallyIntegrable hp2)) φ hφ hφc hφs
    rw [hI3, hI5, hI6, ← integral_add (h5 l n) (h6 l n)]
    calc ∫ z in Ω, u l z * (fderiv ℝ φ z (EuclideanSpace.single n 1) * T l n z)
        = ∫ x in Ω, (T l n x * u l x) * fderiv ℝ φ x (EuclideanSpace.single n 1) :=
          integral_congr_ae (by filter_upwards with x; ring)
      _ = -∫ x in Ω, (T l n x * p l n x +
            fderiv ℝ (T l n) x (EuclideanSpace.single n 1) * u l x) * φ x := hw
      _ = _ := by
          congr 1
          exact integral_congr_ae (by filter_upwards with x; ring)
  have e2' : ∑ n, ∑ l, I3 n l = -((∑ l, ∑ n, I5 l n) + ∑ l, ∑ n, I6 l n) := by
    rw [Finset.sum_comm, ← Finset.sum_add_distrib, ← Finset.sum_neg_distrib]
    refine Finset.sum_congr rfl fun l _ => ?_
    rw [← Finset.sum_add_distrib, ← Finset.sum_neg_distrib]
    exact Finset.sum_congr rfl fun n _ => e2 n l
  -- the principal flux
  have e3 : ∫ x in Ω, ∑ i, (WithLp.toLp 2 (fun n => ∑ m, a n m x * p k m x) : E) i *
      fderiv ℝ φ x (EuclideanSpace.single i 1) = ∑ n, ∑ m, I4 n m := by
    calc _ = ∫ x in Ω, ∑ n, ∑ m, p k m x *
          (fderiv ℝ φ x (EuclideanSpace.single n 1) * a n m x) :=
          integral_congr_ae (Filter.Eventually.of_forall fun x =>
            Finset.sum_congr rfl fun n _ => by
              change (∑ m, a n m x * p k m x) * _ = _
              rw [Finset.sum_mul]
              exact Finset.sum_congr rfl fun m _ => by ring)
      _ = _ := by
          rw [integral_sum_sum _ h4]
          simp only [hI4]
  -- the lower order terms
  have e4 : ∫ x in Ω, (-firstOrderSource u p A0 A1 T x) * φ x =
      -(((∑ l, ∑ n, I5 l n) - ∑ l, ∑ m, I2 l m) + ((∑ l, ∑ n, I6 l n) - ∑ l, I1 l)) := by
    have hpt : ∀ x, (-firstOrderSource u p A0 A1 T x) * φ x =
        -(((∑ l, ∑ n, p l n x * (φ x * T l n x)) - ∑ l, ∑ m, p l m x * (φ x * A1 l m x)) +
          ((∑ l, ∑ n, u l x * (φ x * fderiv ℝ (T l n) x (EuclideanSpace.single n 1))) -
            ∑ l, u l x * (φ x * A0 l x))) := by
      intro x
      have b1 : (∑ l, ∑ n, (T l n x - A1 l n x) * p l n x) * φ x =
          (∑ l, ∑ n, p l n x * (φ x * T l n x)) - ∑ l, ∑ m, p l m x * (φ x * A1 l m x) := by
        rw [← Finset.sum_sub_distrib, Finset.sum_mul]
        refine Finset.sum_congr rfl fun l _ => ?_
        rw [← Finset.sum_sub_distrib, Finset.sum_mul]
        exact Finset.sum_congr rfl fun n _ => by ring
      have b2 : (∑ l, ((∑ n, fderiv ℝ (T l n) x (EuclideanSpace.single n 1)) - A0 l x) *
          u l x) * φ x =
          (∑ l, ∑ n, u l x * (φ x * fderiv ℝ (T l n) x (EuclideanSpace.single n 1))) -
            ∑ l, u l x * (φ x * A0 l x) := by
        rw [← Finset.sum_sub_distrib, Finset.sum_mul]
        refine Finset.sum_congr rfl fun l _ => ?_
        simp only [← Finset.mul_sum]
        ring
      unfold firstOrderSource
      rw [neg_mul, add_mul, b1, b2]
    have j52 : Integrable (fun x => (∑ l, ∑ n, p l n x * (φ x * T l n x)) -
        ∑ l, ∑ m, p l m x * (φ x * A1 l m x)) (volume.restrict Ω) := j5.sub j2
    have j61 : Integrable (fun x =>
        (∑ l, ∑ n, u l x * (φ x * fderiv ℝ (T l n) x (EuclideanSpace.single n 1))) -
          ∑ l, u l x * (φ x * A0 l x)) (volume.restrict Ω) := j6.sub j1
    calc ∫ x in Ω, (-firstOrderSource u p A0 A1 T x) * φ x
        = ∫ x in Ω, -(((∑ l, ∑ n, p l n x * (φ x * T l n x)) -
            ∑ l, ∑ m, p l m x * (φ x * A1 l m x)) +
          ((∑ l, ∑ n, u l x * (φ x * fderiv ℝ (T l n) x (EuclideanSpace.single n 1))) -
            ∑ l, u l x * (φ x * A0 l x))) :=
          integral_congr_ae (Filter.Eventually.of_forall hpt)
      _ = _ := by
          rw [integral_neg, integral_add j52 j61, integral_sub j5 j2, integral_sub j6 j1,
            integral_sum_sum _ h5, integral_sum_sum _ h2, integral_sum_sum _ h6,
            integral_finsetSum _ fun l _ => h1 l]
          simp only [hI5, hI2, hI6, hI1]
  change ∫ x in Ω, ∑ i, (WithLp.toLp 2 (fun n => ∑ m, a n m x * p k m x) : E) i *
      fderiv ℝ φ x (EuclideanSpace.single i 1) =
    -∫ x in Ω, (-firstOrderSource u p A0 A1 T x) * φ x
  rw [e3, e4]
  linarith

variable [NeZero d]

/-- **Smooth representatives from the first order identities of all components.** The
principal coefficient is one smooth field of positive definite matrices on a neighbourhood of
the compact closure of the domain; the identities are tested against scalar test functions
only. -/
theorem exists_smooth_representative_of_first_order_identity
    {Ω O : Set E} (hΩ : IsOpen Ω) (hO : IsOpen O) (hΩc : IsCompact (closure Ω))
    (hΩO : closure Ω ⊆ O)
    (u : ι → E → ℝ) (hu : ∀ l, MemW1pWitness 2 (u l) Ω)
    (a : E → Matrix (Fin d) (Fin d) ℝ) (A0 : ι → ι → E → ℝ) (A1 T : ι → ι → Fin d → E → ℝ)
    (ha : ∀ n m, ContDiffOn ℝ ∞ (fun z => a z n m) O) (hpos : ∀ z ∈ O, (a z).PosDef)
    (hA0 : ∀ k l, ContDiffOn ℝ ∞ (A0 k l) O) (hA1 : ∀ k l m, ContDiffOn ℝ ∞ (A1 k l m) O)
    (hT : ∀ k l n, ContDiffOn ℝ ∞ (T k l n) O)
    (hid : ∀ k (φ : E → ℝ), ContDiff ℝ ∞ φ → HasCompactSupport φ → tsupport φ ⊆ Ω →
      ∫ z in Ω, (φ z * ((∑ l, u l z * A0 k l z) +
          ∑ l, ∑ m, (hu l).weakGrad z m * A1 k l m z) +
        ∑ n, fderiv ℝ φ z (EuclideanSpace.single n 1) *
          ((∑ l, u l z * T k l n z) + ∑ m, a z n m * (hu k).weakGrad z m)) = 0) :
    ∃ v : ι → E → ℝ, (∀ k, ContDiffOn ℝ ∞ (v k) Ω) ∧
      ∀ k, u k =ᵐ[volume.restrict Ω] v k := by
  classical
  have hp2 : (1 : ℝ≥0∞) ≤ 2 := by norm_num
  have hsub : Ω ⊆ O := subset_closure.trans hΩO
  have hdT : ∀ k l n, ContDiffOn ℝ ∞
      (fun z => fderiv ℝ (T k l n) z (EuclideanSpace.single n 1)) O := fun k l n =>
    ((hT k l n).fderiv_of_isOpen hO (by rw [ENat.coe_top_add_one])).clm_apply contDiffOn_const
  -- the coefficients of the scalar system
  let b : ι → ι → Fin d → E → ℝ := fun k l n z => T k l n z - A1 k l n z
  let c : ι → ι → E → ℝ := fun k l z =>
    (∑ n, fderiv ℝ (T k l n) z (EuclideanSpace.single n 1)) - A0 k l z
  have hb : ∀ k l n, ContDiffOn ℝ ∞ (b k l n) O := fun k l n => (hT k l n).sub (hA1 k l n)
  have hc : ∀ k l, ContDiffOn ℝ ∞ (c k l) O := fun k l =>
    (ContDiffOn.sum fun n _ => hdT k l n).sub (hA0 k l)
  -- the global elliptic form and the coefficient on the domain
  obtain ⟨B, hBa, hBpos, -⟩ := exists_smoothEllipticBilinearForm_extension hO hΩc hΩO a ha hpos
  obtain ⟨A, hA⟩ := ellipticCoeff_of_continuous_posDef_on_compact hΩ.measurableSet
    subset_closure hΩc B.a (fun i j => (B.smooth_a i j).continuous.measurable)
    (fun i j => (B.smooth_a i j).continuous.continuousOn) (fun x _ => hBpos x)
  have hcoeff : ∀ x ∈ Ω, ∀ i j : Fin d, A.a x i j = 1 * B.a x i j :=
    fun x _ i j => by rw [hA, one_mul]
  -- the chosen weak partial derivatives are those of the witnesses
  have hpL : ∀ l m, MemLp (fun z => (hu l).weakGrad z m) 2 (volume.restrict Ω) :=
    fun l m => (hu l).weakGrad_component_memLp m
  have hae : ∀ᵐ x ∂(volume.restrict Ω), ∀ l i,
      chosenWeakPartialOrZero 2 i (u l) Ω x = (hu l).weakGrad x i := by
    refine ae_all_iff.mpr fun l => ae_all_iff.mpr fun i => ?_
    exact HasWeakPartialDeriv.ae_eq hΩ
      (chosenWeakPartialOrZero_isWeakPartial_of_mem (hu l).memW1p i) ((hu l).isWeakGrad i)
      ((chosenWeakPartialOrZero_memLp_of_mem (hu l).memW1p i).locallyIntegrable hp2)
      ((hpL l i).locallyIntegrable hp2)
  have hsrc_ae : ∀ k, systemSource b c (fun _ _ => 0) u Ω k =ᵐ[volume.restrict Ω]
      firstOrderSource u (fun l m z => (hu l).weakGrad z m) (A0 k) (A1 k) (T k) := fun k => by
    filter_upwards [hae] with x hx
    simp only [systemSource, firstOrderSource, hx, add_zero, b, c]
  -- the lower order terms are square integrable
  have hsrcL : ∀ k, MemLp (firstOrderSource u (fun l m z => (hu l).weakGrad z m)
      (A0 k) (A1 k) (T k)) 2 (volume.restrict Ω) := by
    intro k
    have h1 : MemWkp (d := d) 0 2
        (fun z => ∑ l, ∑ n, (T k l n z - A1 k l n z) * (hu l).weakGrad z n) Ω :=
      MemWkp.finset_sum hp2 hΩ Finset.univ
        (fun l z => ∑ n, (T k l n z - A1 k l n z) * (hu l).weakGrad z n)
        fun l _ => MemWkp.finset_sum hp2 hΩ Finset.univ
          (fun n z => (T k l n z - A1 k l n z) * (hu l).weakGrad z n)
          fun n _ => memWkp_mul_contDiffOn hp2 hΩ hO hΩc hΩO (hb k l n)
            ((MemWkp_zero _ _ _).mpr (hpL l n))
    have h2 : MemWkp (d := d) 0 2 (fun z => ∑ l,
        ((∑ n, fderiv ℝ (T k l n) z (EuclideanSpace.single n 1)) - A0 k l z) * u l z) Ω :=
      MemWkp.finset_sum hp2 hΩ Finset.univ (fun l z =>
        ((∑ n, fderiv ℝ (T k l n) z (EuclideanSpace.single n 1)) - A0 k l z) * u l z)
        fun l _ => memWkp_mul_contDiffOn hp2 hΩ hO hΩc hΩO (hc k l)
          ((MemWkp_zero _ _ _).mpr (hu l).memLp)
    exact (MemWkp_zero _ _ _).mp (MemWkp.add hp2 hΩ h1 h2)
  -- the weak identity for all test functions
  have hweak : ∀ k v, MemH01 v Ω → ∀ hv : MemW1pWitness 2 v Ω,
      bilinFormOfCoeff A (hu k) hv =
        ∫ x in Ω, systemSource b c (fun _ _ => 0) u Ω k x * v x ∂(volume : Measure E) := by
    intro k
    have hf : MemLp (systemSource b c (fun _ _ => 0) u Ω k) 2 (volume.restrict Ω) :=
      (hsrcL k).ae_eq (hsrc_ae k).symm
    refine (bilinFormOfCoeff_eq_integral_iff_hasWeakDiv hΩ (hu k) hf).mpr ?_
    have hdiv := hasWeakDiv_of_first_order_identity hΩ u (fun l m z => (hu l).weakGrad z m)
      (fun l => (hu l).memLp) hpL (fun l m => (hu l).isWeakGrad m) k (fun n m z => a z n m)
      (A0 k) (A1 k) (T k) (fun n m => (ha n m).mono hsub) (fun l => (hA0 k l).mono hsub)
      (fun l m => (hA1 k l m).mono hsub) (fun l n => (hT k l n).mono hsub) (hid k)
    refine hdiv.congr_ae ?_ ?_
    · filter_upwards [hsrc_ae k] with x hx
      exact congrArg Neg.neg hx.symm
    · filter_upwards [ae_restrict_mem hΩ.measurableSet] with x hx
      have h1 : A.a x = a x := by
        rw [hA]
        exact hBa x (subset_closure hx)
      rw [h1]
      rfl
  exact exists_smooth_representative_of_weak_system hΩ B one_ne_zero hcoeff u hu b c
    (fun _ _ => 0) (fun k l n => (hb k l n).mono hsub) (fun k l => (hc k l).mono hsub)
    (fun _ => contDiffOn_const) hweak

end BryantVerification.EllipticSystem
