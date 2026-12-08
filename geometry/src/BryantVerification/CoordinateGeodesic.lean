import BryantVerification.CoordinateSmooth
import Mathlib.Analysis.ODE.ExistUnique

/-! # Geodesics from the coordinate Levi-Civita connection

The acceleration is computed from the metric, not supplied as geometric
certificate data. Picard-Lindelof constructs local geodesics for every initial
position and velocity. Global continuation and compatibility between manifold
charts are separate obligations.
-/

namespace BryantVerification

open Set
open scoped ContDiff

variable {N : ℕ}

/-- The right hand side of the affine geodesic equation. -/
noncomputable def geodesicAcceleration
    (g gi : (Fin N → ℝ) → Matrix (Fin N) (Fin N) ℝ)
    (x v : Fin N → ℝ) : Fin N → ℝ :=
  fun k => -(∑ i, ∑ j, christoffel g gi x k i j * v i * v j)

/-- The second order geodesic equation as a first order equation on position
and velocity. -/
noncomputable def geodesicSpray
    (g gi : (Fin N → ℝ) → Matrix (Fin N) (Fin N) ℝ)
    (p : (Fin N → ℝ) × (Fin N → ℝ)) : (Fin N → ℝ) × (Fin N → ℝ) :=
  (p.2, geodesicAcceleration g gi p.1 p.2)

theorem geodesicSpray_contDiff
    {g gi : (Fin N → ℝ) → Matrix (Fin N) (Fin N) ℝ}
    (hg : ∀ i j, ContDiff ℝ ∞ (fun x => g x i j))
    (hgi : ∀ i j, ContDiff ℝ ∞ (fun x => gi x i j)) :
    ContDiff ℝ ∞ (geodesicSpray g gi) := by
  apply ContDiff.prodMk contDiff_snd
  apply contDiff_pi.mpr
  intro k
  apply ContDiff.neg
  apply ContDiff.sum
  intro i _
  apply ContDiff.sum
  intro j _
  exact (((christoffel_contDiff hg hgi k i j).comp contDiff_fst).mul
    ((contDiff_apply ℝ ℝ i).comp contDiff_snd)).mul
    ((contDiff_apply ℝ ℝ j).comp contDiff_snd)

/-- Local existence is proved from smooth metric entries and their inverse,
without a field asserting the existence of geodesics. The two functions in
the conclusion are position and velocity, linked by actual derivatives. -/
theorem exists_local_coordinate_geodesic
    {g gi : (Fin N → ℝ) → Matrix (Fin N) (Fin N) ℝ}
    (hg : ∀ i j, ContDiff ℝ ∞ (fun x => g x i j))
    (hgi : ∀ i j, ContDiff ℝ ∞ (fun x => gi x i j))
    (x v : Fin N → ℝ) (t₀ : ℝ) :
    ∃ γ velocity : ℝ → (Fin N → ℝ), γ t₀ = x ∧ velocity t₀ = v ∧
      ∃ ε > 0, ∀ t ∈ Ioo (t₀ - ε) (t₀ + ε),
        HasDerivAt γ (velocity t) t ∧
        HasDerivAt velocity (geodesicAcceleration g gi (γ t) (velocity t)) t := by
  have hs : ContDiffAt ℝ 1 (geodesicSpray g gi) (x, v) :=
    (geodesicSpray_contDiff hg hgi).contDiffAt.of_le (by simp)
  obtain ⟨α, hα, ε, hε, hderiv⟩ :=
    hs.exists_forall_mem_closedBall_exists_eq_forall_mem_Ioo_hasDerivAt₀ t₀
  refine ⟨fun t => (α t).1, fun t => (α t).2, congrArg Prod.fst hα,
    congrArg Prod.snd hα, ε, hε, ?_⟩
  intro t ht
  exact ⟨(hderiv t ht).fst, (hderiv t ht).snd⟩

/-- A single continuous local family, on a common time interval for all
nearby initial positions and velocities. This strengthens pointwise local
existence and supplies the first step of a normal-family construction. -/
theorem exists_local_coordinate_geodesic_family
    {g gi : (Fin N → ℝ) → Matrix (Fin N) (Fin N) ℝ}
    (hg : ∀ i j, ContDiff ℝ ∞ (fun x => g x i j))
    (hgi : ∀ i j, ContDiff ℝ ∞ (fun x => gi x i j))
    (x v : Fin N → ℝ) (t₀ : ℝ) :
    ∃ r > (0 : ℝ), ∃ ε > (0 : ℝ),
      ∃ Φ : ((Fin N → ℝ) × (Fin N → ℝ)) × ℝ → (Fin N → ℝ) × (Fin N → ℝ),
        ContinuousOn Φ (Metric.closedBall (x, v) r ×ˢ Icc (t₀ - ε) (t₀ + ε)) ∧
        ∀ p ∈ Metric.closedBall (x, v) r, Φ (p, t₀) = p ∧
          ∀ t ∈ Ioo (t₀ - ε) (t₀ + ε),
            HasDerivAt (fun s => (Φ (p, s)).1) (Φ (p, t)).2 t ∧
            HasDerivAt (fun s => (Φ (p, s)).2)
              (geodesicAcceleration g gi (Φ (p, t)).1 (Φ (p, t)).2) t := by
  have hs : ContDiffAt ℝ 1 (geodesicSpray g gi) (x, v) :=
    (geodesicSpray_contDiff hg hgi).contDiffAt.of_le (by simp)
  obtain ⟨ε, hε, a, r, L, K, hr, hpl⟩ := IsPicardLindelof.of_contDiffAt_one hs
  obtain ⟨Φ, hΦ, hcont⟩ :=
    (hpl t₀).exists_forall_mem_closedBall_eq_hasDerivWithinAt_continuousOn
  refine ⟨r, hr, ε, hε, Φ, hcont, ?_⟩
  intro p hp
  refine ⟨(hΦ p hp).1, fun t ht => ?_⟩
  have hd := (hΦ p hp).2 t (Ioo_subset_Icc_self ht)
    |>.hasDerivAt (Icc_mem_nhds ht.1 ht.2)
  exact ⟨hd.fst, hd.snd⟩

end BryantVerification
