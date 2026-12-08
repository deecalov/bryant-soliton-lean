import BryantSymmetry.KillingBochner
import Mathlib.Analysis.InnerProductSpace.Projection.Basic

noncomputable section
open scoped BigOperators RealInnerProductSpace InnerProductSpace
namespace BryantVerification.Killing

set_option maxHeartbeats 1400000

section InnerProduct
variable {V : Type*} [NormedAddCommGroup V] [InnerProductSpace ℝ V] [FiniteDimensional ℝ V]

/-- A positive quadratic frame bound detects the whole orthogonal hyperplane. -/
theorem span_eq_orthogonal_of_frame_bound (X : V) (W : Fin 3 → V) {a : ℝ}
    (ha : 0 < a) (htan : ∀ i, ⟪X, W i⟫_ℝ = 0)
    (hframe : ∀ v : V, ⟪X, v⟫_ℝ = 0 → a * ‖v‖ ^ 2 ≤ ∑ i, ⟪W i, v⟫_ℝ ^ 2) :
    Submodule.span ℝ (Set.range W) = (Submodule.span ℝ {X})ᗮ := by
  let S := Submodule.span ℝ (Set.range W)
  let T := (Submodule.span ℝ {X})ᗮ
  have hST : S ≤ T := by
    apply Submodule.span_le.mpr
    rintro _ ⟨i, rfl⟩
    exact (Submodule.mem_orthogonal_singleton_iff_inner_right).mpr (htan i)
  apply le_antisymm hST
  intro v hv
  let p := S.starProjection v
  let u := v - p
  have hp : p ∈ S := S.starProjection_apply_mem v
  have huT : u ∈ T := T.sub_mem hv (hST hp)
  have huS : u ∈ Sᗮ := S.sub_starProjection_mem_orthogonal v
  have hxu : ⟪X, u⟫_ℝ = 0 := Submodule.mem_orthogonal_singleton_iff_inner_right.mp huT
  have hWi (i : Fin 3) : ⟪W i, u⟫_ℝ = 0 :=
    (S.mem_orthogonal u).mp huS (W i) (Submodule.subset_span ⟨i, rfl⟩)
  have hf := hframe u hxu
  simp only [hWi, zero_pow (by decide : (2 : ℕ) ≠ 0), Finset.sum_const_zero] at hf
  have hzero : a * ‖u‖ ^ 2 = 0 := le_antisymm hf (mul_nonneg ha.le (sq_nonneg _))
  have hsq : ‖u‖ ^ 2 = 0 := (mul_eq_zero.mp hzero).resolve_left (ne_of_gt ha)
  have hun : ‖u‖ = 0 := by nlinarith [norm_nonneg u]
  have hu : u = 0 := norm_eq_zero.mp hun
  have hveq : v = p := sub_eq_zero.mp hu
  exact hveq ▸ hp

omit [FiniteDimensional ℝ V] in
/-- Small errors in total squared norm preserve a quantitative frame bound. -/
theorem frame_bound_of_small_correction (X : V) (U W : Fin 3 → V) {a : ℝ}
    (hframe : ∀ v : V, ⟪X, v⟫_ℝ = 0 → a * ‖v‖ ^ 2 ≤ ∑ i, ⟪U i, v⟫_ℝ ^ 2)
    (herr : (∑ i, ‖U i - W i‖ ^ 2) ≤ a / 4) :
    ∀ v : V, ⟪X, v⟫_ℝ = 0 → a / 4 * ‖v‖ ^ 2 ≤ ∑ i, ⟪W i, v⟫_ℝ ^ 2 := by
  intro v hv
  have hcs (i : Fin 3) : ⟪U i - W i, v⟫_ℝ ^ 2 ≤ ‖U i - W i‖ ^ 2 * ‖v‖ ^ 2 := by
    have hh := (sq_le_sq₀ (abs_nonneg ⟪U i - W i, v⟫_ℝ)
      (mul_nonneg (norm_nonneg _) (norm_nonneg _))).mpr (abs_real_inner_le_norm _ _)
    simpa only [sq_abs, mul_pow] using hh
  have he : (∑ i, ⟪U i - W i, v⟫_ℝ ^ 2) ≤ a / 4 * ‖v‖ ^ 2 := by
    calc (∑ i, ⟪U i - W i, v⟫_ℝ ^ 2)
        ≤ ∑ i, ‖U i - W i‖ ^ 2 * ‖v‖ ^ 2 := Finset.sum_le_sum (fun i _ => hcs i)
      _ = (∑ i, ‖U i - W i‖ ^ 2) * ‖v‖ ^ 2 := by rw [Finset.sum_mul]
      _ ≤ a / 4 * ‖v‖ ^ 2 := mul_le_mul_of_nonneg_right herr (sq_nonneg _)
  have hterm (i : Fin 3) : ⟪U i, v⟫_ℝ ^ 2 ≤
      2 * ⟪W i, v⟫_ℝ ^ 2 + 2 * ⟪U i - W i, v⟫_ℝ ^ 2 := by
    rw [inner_sub_left]
    nlinarith [sq_nonneg (⟪U i, v⟫_ℝ - 2 * ⟪W i, v⟫_ℝ)]
  have hs := Finset.sum_le_sum (fun i (_ : i ∈ Finset.univ) => hterm i)
  simp only [Finset.sum_add_distrib, ← Finset.mul_sum] at hs
  nlinarith [hframe v hv]

theorem rank_two_of_small_correction (X : V) (hX : X ≠ 0)
    (hdim : Module.finrank ℝ V = 3) (U W : Fin 3 → V) {a : ℝ}
    (ha : 0 < a) (htan : ∀ i, ⟪X, W i⟫_ℝ = 0)
    (hframe : ∀ v : V, ⟪X, v⟫_ℝ = 0 → a * ‖v‖ ^ 2 ≤ ∑ i, ⟪U i, v⟫_ℝ ^ 2)
    (herr : (∑ i, ‖U i - W i‖ ^ 2) ≤ a / 4) :
    Submodule.span ℝ (Set.range W) = (Submodule.span ℝ {X})ᗮ ∧
      Module.finrank ℝ (Submodule.span ℝ (Set.range W)) = 2 := by
  have heq := span_eq_orthogonal_of_frame_bound X W (by positivity : 0 < a / 4)
    htan (frame_bound_of_small_correction X U W hframe herr)
  refine ⟨heq, ?_⟩
  rw [heq]
  let L : V →ₗ[ℝ] ℝ := (innerSL ℝ X).toLinearMap
  have hXX : ⟪X, X⟫_ℝ ≠ 0 := inner_self_ne_zero.mpr hX
  have hsurj : Function.Surjective L := by
    intro r
    refine ⟨(r / ⟪X, X⟫_ℝ) • X, ?_⟩
    change ⟪X, (r / ⟪X, X⟫_ℝ) • X⟫_ℝ = r
    rw [inner_smul_right]
    exact div_mul_cancel₀ r hXX
  have hker : L.ker = (Submodule.span ℝ {X})ᗮ := by
    ext v
    exact (Submodule.mem_orthogonal_singleton_iff_inner_right).symm
  have hd := L.finrank_range_add_finrank_ker
  rw [LinearMap.range_eq_top.mpr hsurj, finrank_top, Module.finrank_self, hker, hdim] at hd
  omega

end InnerProduct

open Bundle Manifold
open scoped Manifold ContDiff
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Operator
open DifferentialGeometry.Tensor0SBundle
open BryantVerification.UpstreamAdapter
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace

/-- The perturbation criterion in the actual metric tangent space. The resulting
span is exactly the tangent plane to the potential level, expressed as a kernel. -/
theorem metric_rotation_span_rank_two
    {M : Type*} [TopologicalSpace M] [ChartedSpace (Model 3) M] [IsManifold (model 3) ∞ M]
    (g : SmoothRiemannianMetric (model 3) M) (x : M) (X : TangentSpace (model 3) x)
    (hX : X ≠ 0) (U W : Fin 3 → TangentSpace (model 3) x) {a : ℝ} (ha : 0 < a)
    (htan : ∀ i, g.inner x X (W i) = 0)
    (hframe : ∀ v, g.inner x X v = 0 →
      a * g.inner x v v ≤ ∑ i, (g.inner x (U i) v) ^ 2)
    (herr : (∑ i, g.inner x (U i - W i) (U i - W i)) ≤ a / 4) :
    Submodule.span ℝ (Set.range W) = (g.inner x X).ker ∧
      Module.finrank ℝ (Submodule.span ℝ (Set.range W)) = 2 := by
  let D := (tangentMetricData (I := model 3) g x).metric
  let : InnerProductSpace.Core ℝ (TangentSpace (model 3) x) := D.toCore
  let : NormedAddCommGroup (TangentSpace (model 3) x) :=
    @InnerProductSpace.Core.toNormedAddCommGroup ℝ (TangentSpace (model 3) x) _ _ _ D.toCore
  let : InnerProductSpace ℝ (TangentSpace (model 3) x) :=
    @InnerProductSpace.ofCore ℝ (TangentSpace (model 3) x) _ _ _ D.toCore.toCore
  have hin (v w : TangentSpace (model 3) x) : ⟪v, w⟫_ℝ = g.inner x v w :=
    (MetricFiberData.toCore_inner D v w).trans
      (TangentMetricData.inner_eq (tangentMetricData g x) v w)
  have hn (v : TangentSpace (model 3) x) : ‖v‖ ^ 2 = g.inner x v v :=
    (real_inner_self_eq_norm_sq v).symm.trans (hin v v)
  have hdim : Module.finrank ℝ (TangentSpace (model 3) x) = 3 := by
    change Module.finrank ℝ (Model 3) = 3
    simp [Model]
  have hf : ∀ v, ⟪X, v⟫_ℝ = 0 → a * ‖v‖ ^ 2 ≤ ∑ i, ⟪U i, v⟫_ℝ ^ 2 := by
    simpa only [hin, hn] using hframe
  have he : (∑ i, ‖U i - W i‖ ^ 2) ≤ a / 4 := by simpa only [hn] using herr
  have htan' : ∀ i, ⟪X, W i⟫_ℝ = 0 := by simpa only [hin] using htan
  have hr := rank_two_of_small_correction X hX hdim U W ha htan' hf he
  have hker : (Submodule.span ℝ {X})ᗮ = (g.inner x X).ker := by
    ext v
    simp only [Submodule.mem_orthogonal_singleton_iff_inner_right, LinearMap.mem_ker, hin]
    rfl
  exact ⟨hr.1.trans hker, hr.2⟩

open DifferentialGeometry.Geometry.Curvature DifferentialGeometry.PDE.DeTurck
open BryantVerification.Symmetry

/-- For actual corrected fields the tangency input is a theorem. Uniform frame
and correction bounds on the end then imply rank two on every sufficiently high
level. The construction of that triple and those bounds remains explicit. -/
theorem correctedRotation_rank_two_on_high_levels
    {M : Type*} [TopologicalSpace M] [ChartedSpace (Model 3) M]
    [IsManifold (model 3) ∞ M] [T2Space M] [SigmaCompactSpace M]
    {g : SmoothRiemannianMetric (model 3) M} {f : C^∞⟮model 3, M; ℝ⟯} {kappa : ℝ}
    (h : SteadyNoncollapsed3 g f kappa) (U V : Fin 3 → SmoothVectorField M) (a : Fin 3 → ℝ)
    (hsolve : ∀ i x, vectorDrift g f (V i) x = vectorDrift g f (U i) x)
    (hdefect : ∀ i x v w, lieDerivMetric g (U i) x v w - lieDerivMetric g (V i) x v w =
      a i * ricciTensor g x v w)
    (R beta : ℝ) (hbeta : 0 < beta)
    (hframe : ∀ x, R ≤ paperPotential f x → ∀ v,
      g.inner x (potentialGradientSection g f x) v = 0 →
      (beta * paperPotential f x) * g.inner x v v ≤ ∑ i, (g.inner x (U i x) v) ^ 2)
    (herr : ∀ x, R ≤ paperPotential f x →
      (∑ i, g.inner x (U i x - correctedRotation g f (U i) (V i) (a i) x)
        (U i x - correctedRotation g f (U i) (V i) (a i) x)) ≤ beta * paperPotential f x / 4) :
    ∃ r : ℝ, R ≤ r ∧ ∀ x, r ≤ paperPotential f x →
      Submodule.span ℝ (Set.range (fun i => correctedRotation g f (U i) (V i) (a i) x)) =
          (mfderiv (model 3) 𝓘(ℝ, ℝ) (paperPotential f) x).toLinearMap.ker ∧
        Module.finrank ℝ
          (Submodule.span ℝ (Set.range (fun i => correctedRotation g f (U i) (V i) (a i) x))) = 2 := by
  obtain ⟨p, _hp, _hmin, _hunique, hlevels⟩ := steady_spherical_potential_levels h
  let r := max R (max 1 (paperPotential f p + 1))
  refine ⟨r, le_max_left _ _, fun x hx => ?_⟩
  have hxR : R ≤ paperPotential f x := (le_max_left _ _).trans hx
  have hx1 : 1 ≤ paperPotential f x := ((le_max_left _ _).trans (le_max_right _ _)).trans hx
  have hxp : paperPotential f p < paperPotential f x := by
    have hh := ((le_max_right _ _).trans (le_max_right _ _)).trans hx
    change paperPotential f p + 1 ≤ paperPotential f x at hh
    linarith
  have hX : potentialGradientSection g f x ≠ 0 := by
    intro he
    apply (hlevels (paperPotential f x) hxp).2.1 x rfl
    ext v
    have hh := inner_gradFun g (paperPotential f) x v
    change g.inner x (potentialGradientSection g f x) v = _ at hh
    rw [he, map_zero, zero_apply] at hh
    exact hh.symm
  have htan (i : Fin 3) : g.inner x (potentialGradientSection g f x)
      (correctedRotation g f (U i) (V i) (a i) x) = 0 := by
    have hF := (correctedRotation_exact_properties h (U i) (V i) (a i) (hsolve i) (hdefect i)).2.1
    have hh := DFunLike.congr_fun hF x
    rw [potentialAction_eq_inner g] at hh
    rwa [g.symm]
  have hr := metric_rotation_span_rank_two g x (potentialGradientSection g f x) hX
    (fun i => U i x) (fun i => correctedRotation g f (U i) (V i) (a i) x)
    (by positivity : 0 < beta * paperPotential f x) htan (hframe x hxR) (herr x hxR)
  have hker : (g.inner x (potentialGradientSection g f x)).ker =
      (mfderiv (model 3) 𝓘(ℝ, ℝ) (paperPotential f) x).toLinearMap.ker := by
    ext v
    change g.inner x (potentialGradientSection g f x) v = 0 ↔
      mfderiv (model 3) 𝓘(ℝ, ℝ) (paperPotential f) x v = 0
    rw [show g.inner x (potentialGradientSection g f x) v =
      mfderiv (model 3) 𝓘(ℝ, ℝ) (paperPotential f) x v from inner_gradFun g (paperPotential f) x v]
    rfl
  exact ⟨hr.1.trans hker, hr.2⟩

end BryantVerification.Killing
