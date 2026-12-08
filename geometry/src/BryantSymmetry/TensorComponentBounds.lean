import BryantSymmetry.ChartMatrixConvergence
import DifferentialGeometry.Geometry.Metric.TensorInner.Tensor0S.Coordinates.MetricComparison

/-! Local boundedness of the components of a tensor from a bound for its norm, and the time
translation of an eternal soliton flow.

* `abs_chartMatrix_le`: a component of a two-tensor field in a chart is bounded by the metric
  norm of the tensor times the lengths of the two coordinate vectors,
  `|A(∂_a, ∂_b)| ≤ |A|_g √(g_aa) √(g_bb)` (the Cauchy–Schwarz inequality of the library in an
  orthonormal basis).
* `locBdd_of_component_bound`: functions on space-time bounded in this way by eventually
  locally bounded quantities are eventually locally bounded, for metrics of a
  `ChartMetricFlow` (whose Gram matrices are eventually locally bounded).
* `tensorComponent_locBdd_of_norm`: **the components of tensor fields `A n` with eventually
  locally bounded norms with respect to the metrics `G n` are eventually locally bounded.**
* `tensorComponent_locBdd_transfer`: the same for tensor fields on manifolds `Nf n` with
  metrics `H n` whose Gram germs in the charts coincide with those of `G n` — the hypothesis
  `hbdd` of `tensorComponent_jet_bounds_transfer`.
* `eternal_metric_add`: the metric of an eternal soliton flow at the time `s + t` is the
  pullback of the metric at the time `t` by the diffeomorphism `flow.phi s`. This is the
  first step towards data based at a later time: basing the flow at the time `s` at a point
  is basing it at the time `0` at the flowed point. -/
noncomputable section
open Bundle Manifold Set Filter
open scoped Manifold ContDiff Topology BigOperators
namespace BryantVerification.TensorChart
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Connection
open DifferentialGeometry.Geometry.Curvature DifferentialGeometry.Geometry.Operator
open DifferentialGeometry.Geometry.Metric DifferentialGeometry.CheegerGromovCompactness
open DifferentialGeometry.Tensor0SBundle DifferentialGeometry.Tensor.RSTensor
open DifferentialGeometry.Tensor.Coordinates
open DifferentialGeometry.PDE.RicciFlow DifferentialGeometry.PDE.RicciFlow.Perelman.KappaSolutions
open BryantVerification.UpstreamAdapter BryantVerification.Symmetry BryantVerification.EternalFlow
open BryantVerification.VectorTransport BryantVerification.Killing
open BryantVerification.ParabolicJets BryantVerification.ParabolicLp
open BryantVerification.CGHCoordinates
set_option autoImplicit false
set_option maxHeartbeats 2400000
set_option backward.isDefEq.respectTransparency false
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace
local notation "E3" => EuclideanSpace ℝ (Fin 3)
local notation "ST3" => WithLp 2 (ℝ × E3)
local notation "J" => Fin 3 × Fin 3
local notation "Idx" => Fin (Module.finrank ℝ (Model 3))
local notation "e" => localModelBasis
private local instance : NeZero (Module.finrank ℝ (Model 3)) := ⟨by simp [Model]⟩
variable {M : Type*} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M]
private local instance : ∀ x : M, NormedAddCommGroup (TangentSpace (model 3) x) :=
  fun _ => inferInstanceAs (NormedAddCommGroup (Model 3))
private local instance : ∀ x : M, NormedSpace ℝ (TangentSpace (model 3) x) :=
  fun _ => inferInstanceAs (NormedSpace ℝ (Model 3))

omit [T2Space M] in
/-- **A component of a two-tensor field in a chart is bounded by the norm of the tensor and
the lengths of the coordinate vectors.** -/
theorem abs_chartMatrix_le (g : SmoothRiemannianMetric (model 3) M) (α : M)
    (A : Tensor0SField (I := model 3) (M := M) (n := ∞) 2) (y : Model 3) (a b : Fin 3) :
    |chartMatrix α A y a b| ≤ metricTensorNorm g A ((extChartAt (model 3) α).symm y) *
      (Real.sqrt (localMetricMatrix g α y a a) * Real.sqrt (localMetricMatrix g α y b b)) := by
  classical
  have hB : ∀ i j, g.inner ((extChartAt (model 3) α).symm y)
      (smoothOrthoFrameBasis g ((extChartAt (model 3) α).symm y) i)
      (smoothOrthoFrameBasis g ((extChartAt (model 3) α).symm y) j) =
      if i = j then (1 : ℝ) else 0 := by
    intro i j
    simp only [smoothOrthoFrameBasis_apply]
    exact smoothOrthoFrame_orthonormal_at_center g _ i j
  have h := abs_apply_le_sqrt_normSq0S g ((extChartAt (model 3) α).symm y) 2
    (smoothOrthoFrameBasis g ((extChartAt (model 3) α).symm y)) hB
    (A ((extChartAt (model 3) α).symm y))
    (fun c => trivFromE (model 3) α ((extChartAt (model 3) α).symm y) (![e a, e b] c))
  rw [Fin.prod_univ_two] at h
  exact h

variable {G : ℕ → ℝ → SmoothRiemannianMetric (model 3) M} {α : M} {U : Set ST3}

omit [T2Space M] in
/-- Functions bounded by eventually locally bounded quantities times the lengths of two
coordinate vectors are eventually locally bounded. -/
theorem locBdd_of_component_bound (hU : IsOpen U) (D : ChartMetricFlow U G α)
    (u : ℕ → ST3 → ℂ) (nrm : ℕ → ST3 → ℝ) (a b : Fin 3) (hnn : ∀ n z, 0 ≤ nrm n z)
    (hle : ∀ n, ∀ z ∈ U, ‖u n z‖ ≤ nrm n z *
      (Real.sqrt (localMetricMatrix (G n (stCoord z).1) α (stCoord z).2 a a) *
        Real.sqrt (localMetricMatrix (G n (stCoord z).1) α (stCoord z).2 b b)))
    (hnorm : ∀ z₀ ∈ U, ∃ ρ : ℝ, 0 < ρ ∧ ∃ K : ℝ, ∀ᶠ n in atTop,
      ∀ z ∈ parabolicCylinder ρ, nrm n (z₀ + z) ≤ K) : LocBdd U u := by
  intro z₀ hz₀
  obtain ⟨ρ₀, hρ₀, -, hsub⟩ := exists_cylinder_subset hU hz₀
  obtain ⟨ρ₁, hρ₁, B, hB, hev⟩ := LocBdd.finite_at (κ := Idx × Idx)
    (F := fun p n => gramL G α n p.1 p.2) (fun p => D.gram_bdd p.1 p.2 []) hz₀
  obtain ⟨ρ₂, hρ₂, K, hK⟩ := hnorm z₀ hz₀
  obtain ⟨c, hcdef⟩ : ∃ c : ℝ, c = (Fintype.card Idx : ℝ)^2 * basisMatrixBound^2 := ⟨_, rfl⟩
  refine ⟨min ρ₀ (min ρ₁ ρ₂), lt_min hρ₀ (lt_min hρ₁ hρ₂),
    K * (Real.sqrt (c * B) * Real.sqrt (c * B)), ?_⟩
  filter_upwards [hev, hK] with n hn hnK z hz
  have hρ : 0 ≤ min ρ₀ (min ρ₁ ρ₂) := (lt_min hρ₀ (lt_min hρ₁ hρ₂)).le
  have hz0 := cylinder_bounds (parabolicCylinder_mono (V := E3) hρ (min_le_left _ _) hz)
  have hzU : z₀ + z ∈ U := hsub z hz0.1 hz0.2
  have hz1 := parabolicCylinder_mono (V := E3) hρ
    ((min_le_right _ _).trans (min_le_left _ _)) hz
  have hz2 := parabolicCylinder_mono (V := E3) hρ
    ((min_le_right _ _).trans (min_le_right _ _)) hz
  have hg : ∀ i j : Idx,
      |chartGramOnE (G n (stCoord (z₀ + z)).1) α i j (stCoord (z₀ + z)).2| ≤ B := by
    intro i j
    have h := hn (i, j) z hz1
    have hl : ‖gramL G α n i j (z₀ + z)‖ =
        |chartGramOnE (G n (stCoord (z₀ + z)).1) α i j (stCoord (z₀ + z)).2| := by
      unfold gramL lift
      rw [Complex.norm_real, Real.norm_eq_abs]
    rw [← hl]
    exact h
  have hent : ∀ k : Fin 3, Real.sqrt
      (localMetricMatrix (G n (stCoord (z₀ + z)).1) α (stCoord (z₀ + z)).2 k k) ≤
      Real.sqrt (c * B) := by
    intro k
    have h := localMetricMatrix_entry_bound_native (G n (stCoord (z₀ + z)).1) α
      (stCoord (z₀ + z)).2 hB hg k k
    rw [← hcdef] at h
    exact Real.sqrt_le_sqrt ((le_abs_self _).trans h)
  have hK0 : 0 ≤ K := (hnn n (z₀ + z)).trans (hnK z hz2)
  exact (hle n _ hzU).trans (mul_le_mul (hnK z hz2)
    (mul_le_mul (hent a) (hent b) (Real.sqrt_nonneg _) (Real.sqrt_nonneg _))
    (mul_nonneg (Real.sqrt_nonneg _) (Real.sqrt_nonneg _)) hK0)

omit [T2Space M] in
/-- **The components of tensor fields with eventually locally bounded norms are eventually
locally bounded.** -/
theorem tensorComponent_locBdd_of_norm (hU : IsOpen U) (D : ChartMetricFlow U G α)
    (A : ℕ → ℝ → Tensor0SField (I := model 3) (M := M) (n := ∞) 2)
    (hnorm : ∀ z₀ ∈ U, ∃ ρ : ℝ, 0 < ρ ∧ ∃ K : ℝ, ∀ᶠ n in atTop, ∀ z ∈ parabolicCylinder ρ,
      metricTensorNorm (G n (stCoord (z₀ + z)).1) (A n (stCoord (z₀ + z)).1)
        ((extChartAt (model 3) α).symm (stCoord (z₀ + z)).2) ≤ K)
    (ab : J) : LocBdd U (fun n => tensorComponent α (A n) ab) :=
  locBdd_of_component_bound hU D (fun n => tensorComponent α (A n) ab)
    (fun n z => metricTensorNorm (G n (stCoord z).1) (A n (stCoord z).1)
      ((extChartAt (model 3) α).symm (stCoord z).2)) ab.1 ab.2
    (fun _ _ => Real.sqrt_nonneg _)
    (fun n z _ => by
      have h := abs_chartMatrix_le (G n (stCoord z).1) α (A n (stCoord z).1) (stCoord z).2
        ab.1 ab.2
      have hl : ‖tensorComponent α (A n) ab z‖ =
          |chartMatrix α (A n (stCoord z).1) (stCoord z).2 ab.1 ab.2| := by
        unfold tensorComponent lift
        rw [Complex.norm_real, Real.norm_eq_abs]
      rw [hl]
      exact h)
    hnorm

section Family
variable {Nf : ℕ → Type*} [∀ n, TopologicalSpace (Nf n)] [∀ n, ChartedSpace (Model 3) (Nf n)]
  [∀ n, IsManifold (model 3) ∞ (Nf n)] [∀ n, T2Space (Nf n)]
private local instance : ∀ (n : ℕ) (x : Nf n), NormedAddCommGroup (TangentSpace (model 3) x) :=
  fun _ _ => inferInstanceAs (NormedAddCommGroup (Model 3))
private local instance : ∀ (n : ℕ) (x : Nf n), NormedSpace ℝ (TangentSpace (model 3) x) :=
  fun _ _ => inferInstanceAs (NormedSpace ℝ (Model 3))

omit [T2Space M] [∀ n, T2Space (Nf n)] in
/-- **The components of tensor fields on a sequence of manifolds, with eventually locally
bounded norms with respect to metrics having the Gram germs of a `ChartMetricFlow`, are
eventually locally bounded.** -/
theorem tensorComponent_locBdd_transfer (hU : IsOpen U) (D : ChartMetricFlow U G α)
    (H : ∀ n, ℝ → SmoothRiemannianMetric (model 3) (Nf n))
    (B : ∀ n, ℝ → Tensor0SField (I := model 3) (M := Nf n) (n := ∞) 2) (β : ∀ n, Nf n)
    (hgerm : ∀ n, ∀ z ∈ U, ∀ i j : Idx,
      chartGramOnE (G n (stCoord z).1) α i j =ᶠ[𝓝 (stCoord z).2]
        chartGramOnE (H n (stCoord z).1) (β n) i j)
    (hnorm : ∀ z₀ ∈ U, ∃ ρ : ℝ, 0 < ρ ∧ ∃ K : ℝ, ∀ᶠ n in atTop, ∀ z ∈ parabolicCylinder ρ,
      metricTensorNorm (H n (stCoord (z₀ + z)).1) (B n (stCoord (z₀ + z)).1)
        ((extChartAt (model 3) (β n)).symm (stCoord (z₀ + z)).2) ≤ K)
    (ab : J) : LocBdd U (fun n => tensorComponent (β n) (B n) ab) :=
  locBdd_of_component_bound hU D (fun n => tensorComponent (β n) (B n) ab)
    (fun n z => metricTensorNorm (H n (stCoord z).1) (B n (stCoord z).1)
      ((extChartAt (model 3) (β n)).symm (stCoord z).2)) ab.1 ab.2
    (fun _ _ => Real.sqrt_nonneg _)
    (fun n z hz => by
      have h := abs_chartMatrix_le (H n (stCoord z).1) (β n) (B n (stCoord z).1) (stCoord z).2
        ab.1 ab.2
      have hm := (metricMatrix_germ (G n (stCoord z).1) (H n (stCoord z).1) α (β n)
        (hgerm n z hz)).eq_of_nhds
      have hl : ‖tensorComponent (β n) (B n) ab z‖ =
          |chartMatrix (β n) (B n (stCoord z).1) (stCoord z).2 ab.1 ab.2| := by
        unfold tensorComponent lift
        rw [Complex.norm_real, Real.norm_eq_abs]
      rw [hl, hm]
      exact h)
    hnorm

end Family

variable {g : SmoothRiemannianMetric (model 3) M} {f : C^∞⟮model 3, M; ℝ⟯}

/-- **The metric of an eternal soliton flow at the time `s + t` is the pullback of the metric
at the time `t` by the diffeomorphism of the time `s`.** -/
theorem eternal_metric_add (flow : EternalRicciFlow g f) (s t : ℝ) :
    flow.solution.base.metric (s + t) =
      DifferentialGeometry.Diffeomorph.pullbackMetric (flow.solution.base.metric t)
        (flow.phi s) := by
  rw [flow.metric_pullback (s + t), flow.metric_pullback t, flow.phi_add,
    Diffeomorph.pullbackMetric_trans]

end BryantVerification.TensorChart
