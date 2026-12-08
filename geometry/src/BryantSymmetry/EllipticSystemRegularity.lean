import DifferentialGeometry.Analysis.Elliptic.Euclidean.Regularity.HigherOrder
import DifferentialGeometry.Analysis.Calculus.Cutoff.Compact
import DifferentialGeometry.Analysis.Sobolev.Euclidean.Multiplication.MultiplyQuantK
import DifferentialGeometry.Analysis.Sobolev.Euclidean.Embedding.Iterated
import DifferentialGeometry.Analysis.Sobolev.Euclidean.Density
import DifferentialGeometry.Analysis.Sobolev.Euclidean.IteratedSobolevSpace.IteratedSobolevQuant

/-! Interior regularity of the weak solutions of a linear elliptic system with a scalar
principal part.

On an open set `Ω` of the Euclidean space let `u_k`, `k ∈ ι`, be functions of class `W^{1,2}`
which satisfy, for every test function `v ∈ H¹₀(Ω)`,

    ∫ ⟨A ∇u_k, ∇v⟩ = ∫ (Σ_{l,i} b_{k l i} ∂_i u_l + Σ_l c_{k l} u_l + q_k) v,

where the principal coefficients are a multiple of a smooth elliptic matrix field (the same
for all components) and `b`, `c`, `q` are smooth on `Ω`. Then all `u_k` are of class
`W^{m,2}` on every open set with compact closure in `Ω` (`memWkp_of_weak_system`), and if
they are continuous they are smooth on `Ω` (`contDiffOn_of_weak_system`).

The system is the coordinate form of the equation `Δ V + ∇_X V = Q` for a vector field: the
coupling of the components is of lower order. The proof is the bootstrap by the scalar
theorem `DeGiorgi.memWkp_add_two_of_bilinFormOfCoeff_eq_integral` of the library: if the
components are of class `W^{m+1,2}`, the right-hand side is of class `W^{m,2}`, hence the
components are of class `W^{m+2,2}` on a smaller set. -/
noncomputable section
set_option autoImplicit false
open MeasureTheory Set
open DifferentialGeometry.Analysis DifferentialGeometry.Analysis.Sobolev
open DifferentialGeometry.Analysis.Sobolev.Euclidean
open DifferentialGeometry.Analysis.Sobolev.NirenbergEuclidean DeGiorgi
open scoped ENNReal ContDiff

namespace BryantVerification.EllipticSystem

variable {d : ℕ}
local notation "E" => EuclideanSpace ℝ (Fin d)

/-- A function which is smooth on a neighbourhood of the compact closure of an open set is of
class `W^{k,2}` on this set. -/
theorem memWkp_of_contDiffOn {Ω U : Set E} (hΩ : IsOpen Ω) (hU : IsOpen U)
    (hΩ_compact : IsCompact (closure Ω)) (hΩU : closure Ω ⊆ U) {a : E → ℝ}
    (ha : ContDiffOn ℝ (⊤ : ℕ∞) a U) (k : ℕ) : MemWkp (d := d) k 2 a Ω := by
  have hp : (1 : ℝ≥0∞) ≤ 2 := by norm_num
  obtain ⟨χ, hχ_smooth, hχ_compact, hχ_one, hχ_support, _⟩ :=
    DifferentialGeometry.Analysis.exists_bump_compact hΩ_compact hU hΩU
  let b : E → ℝ := fun x => χ x * a x
  have hb_smooth : ContDiff ℝ (⊤ : ℕ∞) b := by
    simpa only [b, smul_eq_mul] using
      DifferentialGeometry.Analysis.contDiff_cutoff_smul hU hχ_smooth hχ_support ha
  have hb_compact : HasCompactSupport b := by
    change HasCompactSupport (fun x => χ x • a x)
    exact hχ_compact.smul_right
  have hb_support : tsupport b ⊆ U := (tsupport_mul_subset_left).trans hχ_support
  have hbU : MemWkp (d := d) k 2 b U :=
    MemWkp_of_smooth_compactSupport hU hb_smooth hb_compact hb_support hp k
  have hbΩ : MemWkp (d := d) k 2 b Ω :=
    MemWkp.mono_set hp hΩ (subset_closure.trans hΩU) hbU
  have heq : b =ᵐ[volume.restrict Ω] a := by
    filter_upwards [ae_restrict_mem hΩ.measurableSet] with x hx
    have hχx : χ x = 1 := hχ_one.self_of_nhdsSet (subset_closure hx)
    simp only [b, hχx, one_mul]
  exact (MemWkp_congr_ae hp hΩ heq).mp hbΩ

/-- The product of a function of class `W^{k,p}` on an open set with compact closure and a
function smooth on a neighbourhood of this closure is of class `W^{k,p}` (the statement of
`MemWkp.mul_contDiffOn` of the library, whose module is not among the compiled objects of the
accepted checkpoint; the proof is the same). -/
theorem memWkp_mul_contDiffOn {k : ℕ} {p : ℝ≥0∞} (hp : 1 ≤ p)
    {Ω U : Set E} (hΩ : IsOpen Ω) (hU : IsOpen U)
    (hΩ_compact : IsCompact (closure Ω)) (hΩU : closure Ω ⊆ U)
    {a f : E → ℝ} (ha : ContDiffOn ℝ (⊤ : ℕ∞) a U)
    (hf : MemWkp (d := d) k p f Ω) : MemWkp (d := d) k p (fun x => a x * f x) Ω := by
  obtain ⟨χ, hχ_smooth, hχ_compact, hχ_one, hχ_support, _⟩ :=
    DifferentialGeometry.Analysis.exists_bump_compact hΩ_compact hU hΩU
  let b : E → ℝ := fun x => χ x * a x
  have hb_smooth : ContDiff ℝ (⊤ : ℕ∞) b := by
    simpa only [b, smul_eq_mul] using
      DifferentialGeometry.Analysis.contDiff_cutoff_smul hU hχ_smooth hχ_support ha
  have hb_compact : HasCompactSupport b := by
    change HasCompactSupport (fun x => χ x • a x)
    exact hχ_compact.smul_right
  obtain ⟨C, _, hC⟩ :=
    exists_uniform_iteratedFDeriv_bound_of_smooth_compactSupport hb_smooth hb_compact k
  have hbf : MemWkp (d := d) k p (fun x => b x * f x) Ω :=
    MemWkp.smul_smooth_bounded k hp hΩ hb_smooth (fun j hj x _ => hC x j hj) hf
  have heq : (fun x => b x * f x) =ᵐ[volume.restrict Ω] (fun x => a x * f x) := by
    filter_upwards [ae_restrict_mem hΩ.measurableSet] with x hx
    have hχx : χ x = 1 := hχ_one.self_of_nhdsSet (subset_closure hx)
    simp only [b, hχx, one_mul]
  exact (MemWkp_congr_ae hp hΩ heq).mp hbf

variable [NeZero d] {ι : Type*} [Fintype ι]

/-- The right-hand side of the system: the lower order terms, with the weak partial
derivatives of the components, and the source. -/
def systemSource (b : ι → ι → Fin d → E → ℝ) (c : ι → ι → E → ℝ) (q : ι → E → ℝ)
    (u : ι → E → ℝ) (Ω : Set E) (k : ι) (x : E) : ℝ :=
  ∑ l, ∑ i, b k l i x * chosenWeakPartialOrZero 2 i (u l) Ω x + ∑ l, c k l x * u l x + q k x

/-- **Interior Sobolev regularity of all orders for the weak solutions of the system.** -/
theorem memWkp_of_weak_system
    {Omega : Set E} (hOmega : IsOpen Omega) {A : EllipticCoeff d Omega}
    (B : SmoothEllipticBilinearForm d Set.univ) {rho : ℝ} (hrho : rho ≠ 0)
    (hcoeff : ∀ x ∈ Omega, ∀ i j : Fin d, A.a x i j = rho * B.a x i j)
    (u : ι → E → ℝ) (hu : ∀ k, MemW1pWitness 2 (u k) Omega)
    (b : ι → ι → Fin d → E → ℝ) (c : ι → ι → E → ℝ) (q : ι → E → ℝ)
    (hb : ∀ k l i, ContDiffOn ℝ (⊤ : ℕ∞) (b k l i) Omega)
    (hc : ∀ k l, ContDiffOn ℝ (⊤ : ℕ∞) (c k l) Omega)
    (hq : ∀ k, ContDiffOn ℝ (⊤ : ℕ∞) (q k) Omega)
    (hweak : ∀ k v, MemH01 v Omega → ∀ hv : MemW1pWitness 2 v Omega,
      bilinFormOfCoeff A (hu k) hv =
        ∫ x in Omega, systemSource b c q u Omega k x * v x ∂(volume : Measure E))
    (m : ℕ) : ∀ {V : Set E}, IsOpen V → IsCompact (closure V) → closure V ⊆ Omega →
      ∀ k, MemWkp (d := d) (m + 1) 2 (u k) V := by
  have hp : (1 : ℝ≥0∞) ≤ 2 := by norm_num
  induction m with
  | zero =>
      intro V hV _ hVO k
      exact MemWkp.mono_set hp hV (subset_closure.trans hVO)
        (MemWkp.one_iff_memW1p.mpr (hu k).memW1p)
  | succ m ih =>
      intro V hV hVc hVO k
      obtain ⟨U, hU_open, hV_U, hU_Omega, hU_compact⟩ :=
        exists_open_between_and_isCompact_closure hVc hOmega hVO
      have hU_sub : U ⊆ Omega := subset_closure.trans hU_Omega
      have huU : ∀ l, MemWkp (d := d) (m + 1) 2 (u l) U :=
        fun l => ih hU_open hU_compact hU_Omega l
      -- the right-hand side is of class `W^{m,2}` on `U`
      have hpart : ∀ l i, MemWkp (d := d) m 2 (chosenWeakPartialOrZero 2 i (u l) Omega) U := by
        intro l i
        have h1 := (huU l).chosenWeakPartial_mem i
        have h2 := chosenWeakPartialOrZero_mono_set_ae (d := d) hp hU_open hU_sub
          (hu l).memW1p i
        exact (MemWkp_congr_ae hp hU_open h2).mpr h1
      have ht1 : MemWkp (d := d) m 2
          (fun x => ∑ l, ∑ i, b k l i x * chosenWeakPartialOrZero 2 i (u l) Omega x) U :=
        MemWkp.finset_sum hp hU_open Finset.univ
          (fun l x => ∑ i, b k l i x * chosenWeakPartialOrZero 2 i (u l) Omega x)
          (fun l _ => MemWkp.finset_sum hp hU_open Finset.univ
            (fun i x => b k l i x * chosenWeakPartialOrZero 2 i (u l) Omega x)
            (fun i _ => memWkp_mul_contDiffOn hp hU_open hOmega hU_compact hU_Omega
              (hb k l i) (hpart l i)))
      have ht2 : MemWkp (d := d) m 2 (fun x => ∑ l, c k l x * u l x) U :=
        MemWkp.finset_sum hp hU_open Finset.univ (fun l x => c k l x * u l x)
          (fun l _ => memWkp_mul_contDiffOn hp hU_open hOmega hU_compact hU_Omega
            (hc k l) (huU l).le_succ)
      have ht3 : MemWkp (d := d) m 2 (q k) U :=
        memWkp_of_contDiffOn hU_open hOmega hU_compact hU_Omega (hq k) m
      have hf : MemWkp (d := d) m 2 (systemSource b c q u Omega k) U :=
        MemWkp.add hp hU_open (MemWkp.add hp hU_open ht1 ht2) ht3
      -- the scalar theorem on `U`
      have hweakU : ∀ v, MemH01 v U → ∀ hv : MemW1pWitness 2 v U,
          bilinFormOfCoeff (A.restrict hU_sub) ((hu k).restrict hU_open hU_sub) hv =
            ∫ x in U, systemSource b c q u Omega k x * v x ∂(volume : Measure E) :=
        fun v hv0 hv => bilinFormOfCoeff_restrict_eq_integral (d := d) hOmega hU_open hU_sub
          (hu k) (hweak k) hv0 hv
      have hcoeffU : ∀ x ∈ U, ∀ i j : Fin d,
          (A.restrict hU_sub).a x i j = rho * B.a x i j :=
        fun x hx i j => hcoeff x (hU_sub hx) i j
      exact memWkp_add_two_of_bilinFormOfCoeff_eq_integral (d := d) m hU_open hV hVc hV_U
        ((hu k).restrict hU_open hU_sub) hf hweakU B hrho hcoeffU

/-- **Continuous weak solutions of the system are smooth.** -/
theorem contDiffOn_of_weak_system
    {Omega : Set E} (hOmega : IsOpen Omega) {A : EllipticCoeff d Omega}
    (B : SmoothEllipticBilinearForm d Set.univ) {rho : ℝ} (hrho : rho ≠ 0)
    (hcoeff : ∀ x ∈ Omega, ∀ i j : Fin d, A.a x i j = rho * B.a x i j)
    (u : ι → E → ℝ) (hu : ∀ k, MemW1pWitness 2 (u k) Omega)
    (hcont : ∀ k, ContinuousOn (u k) Omega)
    (b : ι → ι → Fin d → E → ℝ) (c : ι → ι → E → ℝ) (q : ι → E → ℝ)
    (hb : ∀ k l i, ContDiffOn ℝ (⊤ : ℕ∞) (b k l i) Omega)
    (hc : ∀ k l, ContDiffOn ℝ (⊤ : ℕ∞) (c k l) Omega)
    (hq : ∀ k, ContDiffOn ℝ (⊤ : ℕ∞) (q k) Omega)
    (hweak : ∀ k v, MemH01 v Omega → ∀ hv : MemW1pWitness 2 v Omega,
      bilinFormOfCoeff A (hu k) hv =
        ∫ x in Omega, systemSource b c q u Omega k x * v x ∂(volume : Measure E))
    (k : ι) : ContDiffOn ℝ (∞ : WithTop ℕ∞) (u k) Omega := by
  apply contDiffOn_of_locally_contDiffOn
  intro x hx
  obtain ⟨r, hr, hsub⟩ := Metric.isOpen_iff.mp hOmega x hx
  have hclosure : closure (Metric.ball x (r/2)) ⊆ Omega :=
    (Metric.closure_ball_subset_closedBall.trans
      (Metric.closedBall_subset_ball (by linarith : r/2 < r))).trans hsub
  have hcompact : IsCompact (closure (Metric.ball x (r/2))) :=
    (isCompact_closedBall x (r/2)).of_isClosed_subset isClosed_closure
      Metric.closure_ball_subset_closedBall
  have hball : Metric.ball x (r/2) ⊆ Omega := subset_closure.trans hclosure
  have hall : ∀ j : ℕ, MemWkp (d := d) j 2 (u k) (Metric.ball x (r/2)) := fun j =>
    (memWkp_of_weak_system hOmega B hrho hcoeff u hu b c q hb hc hq hweak j
      Metric.isOpen_ball hcompact hclosure k).le_succ
  have hsmooth : ContDiffOn ℝ (∞ : WithTop ℕ∞) (u k) (Metric.ball x (r/2)) :=
    EuclideanIteratedEmbedding.contDiffOn_of_continuousOn_of_forall_memWkp_two
      Metric.isOpen_ball
      ((hcont k).mono hball) hall
  exact ⟨Metric.ball x (r/2), Metric.isOpen_ball, Metric.mem_ball_self (half_pos hr),
    hsmooth.mono inter_subset_right⟩

end BryantVerification.EllipticSystem
