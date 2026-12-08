import BryantSymmetry.EllipticSystemRegularity
import DifferentialGeometry.Analysis.Integration.Measure.ContinuousRepresentative

/-! Weak W1,2 solutions of the scalar-principal elliptic system have smooth
representatives. Continuity of the originally chosen representative is not assumed. -/
noncomputable section
set_option autoImplicit false
open MeasureTheory Set
open DifferentialGeometry.Analysis DifferentialGeometry.Analysis.Sobolev
open DifferentialGeometry.Analysis.Sobolev.Euclidean
open DifferentialGeometry.Analysis.Sobolev.NirenbergEuclidean DeGiorgi
open scoped ENNReal ContDiff

namespace BryantVerification.EllipticSystem
variable {d : ℕ} [NeZero d] {ι : Type*} [Fintype ι]
local notation "E" => EuclideanSpace ℝ (Fin d)

/-- Smooth representatives of genuine weak solutions, with all of the original
coefficient and weak-equation hypotheses exposed. -/
theorem exists_smooth_representative_of_weak_system
    {Ω : Set E} (hΩ : IsOpen Ω) {A : EllipticCoeff d Ω}
    (B : SmoothEllipticBilinearForm d Set.univ) {rho : ℝ} (hrho : rho ≠ 0)
    (hcoeff : ∀ x ∈ Ω, ∀ i j : Fin d, A.a x i j = rho * B.a x i j)
    (u : ι → E → ℝ) (hu : ∀ k, MemW1pWitness 2 (u k) Ω)
    (b : ι → ι → Fin d → E → ℝ) (c : ι → ι → E → ℝ) (q : ι → E → ℝ)
    (hb : ∀ k l i, ContDiffOn ℝ (⊤ : ℕ∞) (b k l i) Ω)
    (hc : ∀ k l, ContDiffOn ℝ (⊤ : ℕ∞) (c k l) Ω)
    (hq : ∀ k, ContDiffOn ℝ (⊤ : ℕ∞) (q k) Ω)
    (hweak : ∀ k v, MemH01 v Ω → ∀ hv : MemW1pWitness 2 v Ω,
      bilinFormOfCoeff A (hu k) hv =
        ∫ x in Ω, systemSource b c q u Ω k x * v x ∂(volume : Measure E)) :
    ∃ v : ι → E → ℝ, (∀ k, ContDiffOn ℝ ∞ (v k) Ω) ∧
      ∀ k, u k =ᵐ[volume.restrict Ω] v k := by
  have hex : ∀ k : ι, ∃ v : E → ℝ, ContDiffOn ℝ ∞ v Ω ∧
      u k =ᵐ[volume.restrict Ω] v := by
    intro k
    have hlocal : ∀ x ∈ Ω, ∃ (U : Set E) (v : E → ℝ),
        IsOpen U ∧ x ∈ U ∧ U ⊆ Ω ∧ ContDiffOn ℝ ∞ v U ∧
          v =ᵐ[volume.restrict U] u k := by
      intro x hx
      obtain ⟨r, hr, hsub⟩ := Metric.isOpen_iff.mp hΩ x hx
      have hhalf : Metric.closedBall x (r / 2) ⊆ Ω :=
        (Metric.closedBall_subset_ball (by linarith : r / 2 < r)).trans hsub
      have hcl : closure (Metric.ball x (r / 2)) = Metric.closedBall x (r / 2) :=
        closure_ball x (half_pos hr).ne'
      have hsob : ∀ m : ℕ, MemWkp (d := d) m 2 (u k) (Metric.ball x (r / 2)) := by
        intro m
        exact (memWkp_of_weak_system hΩ B hrho hcoeff u hu b c q hb hc hq hweak m
          Metric.isOpen_ball (by rw [hcl]; exact isCompact_closedBall _ _)
          (by rwa [hcl]) k).le_succ
      obtain ⟨v, hv, huv⟩ :=
        EuclideanIteratedEmbedding.exists_contDiffOn_ae_eq_of_forall_memWkp_two
          Metric.isOpen_ball hsob
      exact ⟨Metric.ball x (r / 2), v, Metric.isOpen_ball,
        Metric.mem_ball_self (half_pos hr), Metric.ball_subset_closedBall.trans hhalf, hv, huv.symm⟩
    obtain ⟨v, hvc, hvu⟩ := exists_continuousOn_ae_eq_of_locally_continuousOn_ae_eq volume
      (fun x hx => by
        obtain ⟨U, v, hU, hxU, hUΩ, hv, hvu⟩ := hlocal x hx
        exact ⟨U, v, hU, hxU, hUΩ, hv.continuousOn, hvu⟩)
    refine ⟨v, ?_, hvu.symm⟩
    apply contDiffOn_of_locally_contDiffOn
    intro x hx
    obtain ⟨U, w, hU, hxU, hUΩ, hw, hwu⟩ := hlocal x hx
    have hvuU : v =ᵐ[volume.restrict U] u k :=
      hvu.filter_mono (MeasureTheory.ae_mono (Measure.restrict_mono hUΩ le_rfl))
    have heq : EqOn v w U := Measure.eqOn_open_of_ae_eq
      (hvuU.trans hwu.symm) hU (hvc.mono hUΩ) hw.continuousOn
    exact ⟨U, hU, hxU, (hw.mono inter_subset_right).congr (fun y hy => heq hy.2)⟩
  choose v hv he using hex
  exact ⟨v, hv, he⟩

end BryantVerification.EllipticSystem
