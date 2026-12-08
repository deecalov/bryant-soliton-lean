import BryantSymmetry.HarmonicChartGluing
import BryantSymmetry.DiagonalSubsequence
import Mathlib.Topology.Compactness.Lindelof

/-! Compactness of zero-drift vector fields on an exhaustion by potential sublevels.
Only local elliptic estimates, a countable subcover, and uniqueness of fiber limits are used.
In particular no soliton equation or Dirichlet solver is needed. -/
noncomputable section
set_option autoImplicit false
set_option backward.isDefEq.respectTransparency false
open Set Filter Bundle Manifold
open scoped Topology ContDiff Manifold

namespace BryantVerification.VectorTransport
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Connection
open DifferentialGeometry.Geometry.Curvature DifferentialGeometry.Geometry.Operator
open BryantVerification.UpstreamAdapter BryantVerification.Killing BryantVerification.ParabolicLp
open BryantVerification.EllipticSystem
local notation "E" => Model 3
local notation "E3" => EuclideanSpace ℝ (Fin 3)
set_option maxHeartbeats 1600000
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace

variable {M : Type*} [TopologicalSpace M] [ChartedSpace E M]
  [IsManifold (model 3) ∞ M] [T2Space M]

def HarmonicChartLimit (g : SmoothRiemannianMetric (model 3) M)
    (f : C^∞⟮model 3,M;ℝ⟯) (W : ℕ → SmoothVectorField M) (α : M) (c : E) (r : ℝ)
    (μ : ℕ → ℕ) : Prop :=
  ∃ w : Fin 3 → E3 → ℝ, (∀ k, ContDiffOn ℝ ∞ (w k) (Metric.ball 0 r)) ∧
    (∀ k z, z ∈ Metric.ball 0 r → nondivergenceSystem (driftEuclideanPrincipal g α c)
      (driftEuclideanFirst g f α c) (driftEuclideanZero g f α c) w k z = 0) ∧
    ∀ k z, z ∈ Metric.ball 0 r → Tendsto
      (fun n => centeredComponent c (localVectorCoordinates α (W (μ n))) k z) atTop (𝓝 (w k z))

omit [T2Space M] in
theorem HarmonicChartLimit.comp {g : SmoothRiemannianMetric (model 3) M}
    {f : C^∞⟮model 3,M;ℝ⟯} {W : ℕ → SmoothVectorField M} {α : M} {c : E} {r : ℝ}
    {μ σ : ℕ → ℕ} (hσ : StrictMono σ) (h : HarmonicChartLimit g f W α c r μ) :
    HarmonicChartLimit g f W α c r (μ ∘ σ) := by
  obtain ⟨w, hw, hpde, hconv⟩ := h
  exact ⟨w, hw, hpde, fun k z hz => (hconv k z hz).comp hσ.tendsto_atTop⟩

omit [T2Space M] in
theorem HarmonicChartLimit.of_tail {g : SmoothRiemannianMetric (model 3) M}
    {f : C^∞⟮model 3,M;ℝ⟯} {W : ℕ → SmoothVectorField M} {α : M} {c : E} {r : ℝ}
    {μ : ℕ → ℕ} {N : ℕ} (h : HarmonicChartLimit g f W α c r (fun n => μ (n+N))) :
    HarmonicChartLimit g f W α c r μ := by
  obtain ⟨w, hw, hpde, hconv⟩ := h
  exact ⟨w, hw, hpde, fun k z hz => (tendsto_add_atTop_iff_nat
    (f := fun n => centeredComponent c (localVectorCoordinates α (W (μ n))) k z) N).mp (hconv k z hz)⟩

variable [SigmaCompactSpace M]

/-- **The compactness hypothesis of the global corrector is a theorem.**
This holds for any smooth metric and potential on the given sigma-compact manifold. -/
theorem harmonicFieldCompactness (g : SmoothRiemannianMetric (model 3) M)
    (f : C^∞⟮model 3,M;ℝ⟯) : HarmonicFieldCompactness g f := by
  classical
  intro p₀ W R hR hzero hbound
  let c : M → E := fun p => extChartAt (model 3) p p
  have hc : ∀ p, c p ∈ (extChartAt (model 3) p).target := fun p =>
    (extChartAt (model 3) p).map_source (mem_extChartAt_source (I := model 3) p)
  choose s r hr hrs htarget H using fun p : M => local_drift_compactness g f p (c p) (hc p)
  have htargetr : ∀ p z, z ∈ Metric.ball (0 : E3) (r p) →
      centeredModelCoordinates (c p) z ∈ (extChartAt (model 3) p).target := fun p z hz =>
    htarget p z (Metric.ball_subset_closedBall (Metric.ball_subset_ball (hrs p).le hz))
  let O : M → Set M := fun p => (extChartAt (model 3) p).symm ''
    (centeredModelCoordinates (c p) '' Metric.ball (0 : E3) (r p))
  have hO : ∀ p, IsOpen (O p) := by
    intro p
    change IsOpen ((chartAt E p).symm '' (centeredModelCoordinates (c p) '' Metric.ball (0 : E3) (r p)))
    apply (chartAt E p).isOpen_image_symm_of_subset_target
    · exact (centeredModelHomeomorph (c p)).isOpenMap _ Metric.isOpen_ball
    · rintro _ ⟨z, hz, rfl⟩
      have ht := htargetr p z hz
      rw [extChartAt_target] at ht
      exact ht.1
  have hcover : (univ : Set M) ⊆ ⋃ p, O p := by
    intro p _
    refine mem_iUnion.mpr ⟨p, c p, ?_, (extChartAt (model 3) p).left_inv (mem_extChartAt_source p)⟩
    exact ⟨0, Metric.mem_ball_self (hr p), by simp [centeredModelCoordinates]⟩
  obtain ⟨I, hI, hcoverI⟩ := (isLindelof_univ : IsLindelof (univ : Set M)).elim_countable_subcover O hO hcover
  have hex : ∀ p : M, ∀ μ : ℕ → ℕ, StrictMono μ → ∃ σ : ℕ → ℕ, StrictMono σ ∧
      HarmonicChartLimit g f W p (c p) (r p) (μ ∘ σ) := by
    intro p μ hμ
    have hcont : ContinuousOn (fun z : E3 =>
        shiftedPotential f p₀ ((extChartAt (model 3) p).symm (centeredModelCoordinates (c p) z)))
        (Metric.closedBall 0 (s p)) := by
      intro z hz
      exact ((shiftedPotential f p₀).property.continuous.continuousAt.comp
        ((local_chart_symm_smoothAt p (htarget p z hz)).continuousAt.comp
          (centeredModelCoordinates_contDiff (c p)).continuous.continuousAt)).continuousWithinAt
    obtain ⟨b, hb⟩ := (isCompact_closedBall (0 : E3) (s p)).exists_bound_of_continuousOn hcont
    have hpot : ∀ z ∈ Metric.ball (0 : E3) (s p),
        shiftedPotential f p₀ ((extChartAt (model 3) p).symm (centeredModelCoordinates (c p) z)) ≤ b :=
      fun z hz => (Real.le_norm_self _).trans (hb z (Metric.ball_subset_closedBall hz))
    obtain ⟨D, hD⟩ := hbound b
    obtain ⟨N, hN⟩ := eventually_atTop.mp ((hR.comp hμ.tendsto_atTop).eventually (eventually_ge_atTop b))
    obtain ⟨σ, w, hσ, hw, hpde, hconv⟩ := H p (fun n => W (μ (n+N))) (max D 0) (le_max_right _ _)
      (fun n z hz => (hD (μ (n+N)) (hN (n+N) (Nat.le_add_left N n)) _ (hpot z hz)).trans
        (le_max_left _ _))
      (fun n z hz => hzero (μ (n+N)) _ ((hpot z hz).trans (hN (n+N) (Nat.le_add_left N n))))
    exact ⟨fun n => σ n + N, fun a b hab => Nat.add_lt_add_right (hσ hab) N,
      w, hw, hpde, hconv⟩
  obtain ⟨μ, hμ, hlimits⟩ := exists_diagonal_subseq_countable hI
    (fun p μ => HarmonicChartLimit g f W p (c p) (r p) μ)
    (fun _ _ _ hσ h => h.comp hσ) (fun p _ => hex p)
  have hall : ∀ p ∈ I, HarmonicChartLimit g f W p (c p) (r p) μ := by
    intro p hp
    obtain ⟨N, hN⟩ := hlimits p hp
    exact hN.of_tail
  obtain ⟨V, hVzero, hVlim⟩ := glue_harmonic_chart_limits g f (fun n => W (μ n))
    (fun p : I => (p : M)) (fun p : I => c p) (fun p : I => r p)
    (fun p => htargetr p) (fun x => by
      obtain ⟨p, hp⟩ := mem_iUnion.mp (hcoverI (mem_univ x))
      obtain ⟨hpI, hx⟩ := mem_iUnion.mp hp
      obtain ⟨y, ⟨z, hz, rfl⟩, he⟩ := hx
      exact ⟨⟨p, hpI⟩, z, hz, he⟩) (fun p => hall p p.property)
  exact ⟨μ, V, hμ, hVzero, hVlim⟩

end BryantVerification.VectorTransport
