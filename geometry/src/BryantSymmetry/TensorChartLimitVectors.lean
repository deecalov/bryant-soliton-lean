import BryantSymmetry.TensorChartLimitEquation

/-! The limit tensor heat equation on arbitrary tangent vectors.

`limit_tensor_heat_frame` (Part 29) gives the equation on the vectors of the coordinate
frame. Both sides are bilinear in the tangent vectors:

* `chartSlots_bilin_expand`: the components of a two-tensor field on the images of two
  coordinate vectors under linear maps of the model space;
* `tensorLichnerowiczAt_frame_expand`: the Lichnerowicz operator on two coordinate vectors
  through its values on the coordinate frame;
* `limit_tensor_heat`: **the limit equation of `limit_tensor_heat_frame` for all tangent
  vectors at the points over `U`.** -/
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
set_option autoImplicit false
set_option maxHeartbeats 2400000
set_option backward.isDefEq.respectTransparency false
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace
local notation "E3" => EuclideanSpace ℝ (Fin 3)
local notation "ST3" => WithLp 2 (ℝ × E3)
local notation "M3" => Matrix (Fin 3) (Fin 3) ℝ
local notation "J" => Fin 3 × Fin 3
local notation "e" => localModelBasis
variable {M : Type*} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M] [SigmaCompactSpace M]
private local instance : ∀ x : M, NormedAddCommGroup (TangentSpace (model 3) x) :=
  fun _ => inferInstanceAs (NormedAddCommGroup (Model 3))
private local instance : ∀ x : M, NormedSpace ℝ (TangentSpace (model 3) x) :=
  fun _ => inferInstanceAs (NormedSpace ℝ (Model 3))
local notation "T₂" => Tensor0SField (I := model 3) (M := M) (n := ∞) 2

omit [T2Space M] [SigmaCompactSpace M] in
theorem chartSlots_pair_left (α : M) (T : T₂) (x w : Model 3) (y : Model 3) :
    chartSlots α T ![x, w] y = ∑ k, x k * chartSlots α T ![e k, w] y := by
  have hu0 : ∀ z : Model 3, Function.update (![x, w] : Fin 2 → Model 3) 0 z = ![z, w] := by
    intro z
    funext b
    fin_cases b <;> rfl
  have h0 := chartSlots_update_expand α T ![x, w] 0 x y
  simp only [hu0] at h0
  exact h0

omit [T2Space M] [SigmaCompactSpace M] in
theorem chartSlots_pair_right (α : M) (T : T₂) (v x : Model 3) (y : Model 3) :
    chartSlots α T ![v, x] y = ∑ k, x k * chartSlots α T ![v, e k] y := by
  have hu1 : ∀ z : Model 3, Function.update (![v, x] : Fin 2 → Model 3) 1 z = ![v, z] := by
    intro z
    funext b
    fin_cases b <;> rfl
  have h1 := chartSlots_update_expand α T ![v, x] 1 x y
  simp only [hu1] at h1
  exact h1

omit [T2Space M] [SigmaCompactSpace M] in
/-- The components are linear in the first slot. -/
theorem chartSlots_pair_linear_left (α : M) (T : T₂) (c : Fin 3 → ℝ) (v : Fin 3 → Model 3)
    (w : Model 3) (y : Model 3) :
    chartSlots α T ![∑ a, c a • v a, w] y = ∑ a, c a * chartSlots α T ![v a, w] y := by
  have h' : ∀ a, chartSlots α T ![v a, w] y = ∑ k, v a k * chartSlots α T ![e k, w] y :=
    fun a => chartSlots_pair_left α T (v a) w y
  rw [chartSlots_pair_left]
  simp only [h', Finset.sum_apply, Pi.smul_apply, smul_eq_mul, Finset.sum_mul, Finset.mul_sum]
  rw [Finset.sum_comm]
  exact Finset.sum_congr rfl fun a _ => Finset.sum_congr rfl fun k _ => by ring

omit [T2Space M] [SigmaCompactSpace M] in
/-- The components are linear in the second slot. -/
theorem chartSlots_pair_linear_right (α : M) (T : T₂) (c : Fin 3 → ℝ) (v : Model 3)
    (w : Fin 3 → Model 3) (y : Model 3) :
    chartSlots α T ![v, ∑ b, c b • w b] y = ∑ b, c b * chartSlots α T ![v, w b] y := by
  have h' : ∀ b, chartSlots α T ![v, w b] y = ∑ k, w b k * chartSlots α T ![v, e k] y :=
    fun b => chartSlots_pair_right α T v (w b) y
  rw [chartSlots_pair_right]
  simp only [h', Finset.sum_apply, Pi.smul_apply, smul_eq_mul, Finset.sum_mul, Finset.mul_sum]
  rw [Finset.sum_comm]
  exact Finset.sum_congr rfl fun b _ => Finset.sum_congr rfl fun k _ => by ring

omit [T2Space M] [SigmaCompactSpace M] in
/-- **The components on the images of two coordinate vectors under linear maps.** -/
theorem chartSlots_bilin_expand (α : M) (T : T₂) (L₁ L₂ : Model 3 →ₗ[ℝ] Model 3)
    (u w : Model 3) (y : Model 3) :
    chartSlots α T ![L₁ u, L₂ w] y =
      ∑ a, ∑ b, u a * w b * chartSlots α T ![L₁ (e a), L₂ (e b)] y := by
  have hu : L₁ u = ∑ a, u a • L₁ (e a) := by
    conv_lhs => rw [← localModelBasis_sum u]
    rw [map_sum]
    exact Finset.sum_congr rfl fun a _ => map_smul _ _ _
  have hw : L₂ w = ∑ b, w b • L₂ (e b) := by
    conv_lhs => rw [← localModelBasis_sum w]
    rw [map_sum]
    exact Finset.sum_congr rfl fun b _ => map_smul _ _ _
  rw [hu, chartSlots_pair_linear_left]
  refine Finset.sum_congr rfl fun a _ => ?_
  rw [hw, chartSlots_pair_linear_right, Finset.mul_sum]
  exact Finset.sum_congr rfl fun b _ => by ring

omit [SigmaCompactSpace M] in
/-- **The Lichnerowicz operator on two coordinate vectors through the coordinate frame.** -/
theorem tensorLichnerowiczAt_frame_expand (g : SmoothRiemannianMetric (model 3) M) (A : T₂)
    (α : M) {y : Model 3} (hy : y ∈ (extChartAt (model 3) α).target) (u w : Model 3) :
    tensorLichnerowiczAt g A ((extChartAt (model 3) α).symm y)
        (trivFromE (model 3) α ((extChartAt (model 3) α).symm y) u)
        (trivFromE (model 3) α ((extChartAt (model 3) α).symm y) w) =
      ∑ a, ∑ b, u a * w b * tensorLichnerowiczAt g A ((extChartAt (model 3) α).symm y)
        (trivFromE (model 3) α ((extChartAt (model 3) α).symm y) (e a))
        (trivFromE (model 3) α ((extChartAt (model 3) α).symm y) (e b)) := by
  obtain ⟨R, hR⟩ : ∃ R : Model 3 →ₗ[ℝ] Model 3,
      R = (localRicciEndomorphism g α y : Model 3 →ₗ[ℝ] Model 3) := ⟨_, rfl⟩
  have hpair : ∀ (T : T₂) (p q : Model 3),
      T ((extChartAt (model 3) α).symm y)
        (vec2 (trivFromE (model 3) α ((extChartAt (model 3) α).symm y) p)
          (trivFromE (model 3) α ((extChartAt (model 3) α).symm y) q)) =
        chartSlots α T ![p, q] y := by
    intro T p q
    unfold chartSlots
    congr 1
    funext c
    fin_cases c <;> rfl
  have hF : ∀ p q : Model 3,
      tensorLichnerowiczAt g A ((extChartAt (model 3) α).symm y)
        (trivFromE (model 3) α ((extChartAt (model 3) α).symm y) p)
        (trivFromE (model 3) α ((extChartAt (model 3) α).symm y) q) =
      chartSlots α (roughLap0SField g A) ![p, q] y -
        2 * chartSlots α (curvatureActionField g A) ![p, q] y -
        chartSlots α A ![R p, q] y - chartSlots α A ![p, R q] y := by
    intro p q
    unfold tensorLichnerowiczAt
    rw [ricciSharp_chart_frame g α hy, ricciSharp_chart_frame g α hy, hpair, hpair, hpair,
      hpair, hR]
    rfl
  have e1 := chartSlots_bilin_expand α (roughLap0SField g A) LinearMap.id LinearMap.id u w y
  have e2 := chartSlots_bilin_expand α (curvatureActionField g A) LinearMap.id LinearMap.id
    u w y
  have e3 := chartSlots_bilin_expand α A R LinearMap.id u w y
  have e4 := chartSlots_bilin_expand α A LinearMap.id R u w y
  simp only [LinearMap.id_coe, id_eq] at e1 e2 e3 e4
  simp only [hF]
  rw [e1, e2, e3, e4]
  simp only [Finset.mul_sum, ← Finset.sum_sub_distrib]
  exact Finset.sum_congr rfl fun a _ => Finset.sum_congr rfl fun b _ => by ring

omit [SigmaCompactSpace M] in
/-- **The limit of solutions of the tensor heat equations in a chart solves the tensor heat
equation of the limit metric.** -/
theorem limit_tensor_heat (g : ℝ → SmoothRiemannianMetric (model 3) M) (A : ℝ → T₂)
    (α : M) {U : Set ST3} (hU : IsOpen U)
    (htarget : ∀ z ∈ U, (stCoord z).2 ∈ (extChartAt (model 3) α).target)
    (hA : ∀ ab, ContDiffOn ℝ ∞ (tensorComponent α A ab) U)
    (u : ℕ → J → ST3 → ℂ) (hu : ∀ n ab, ContDiffOn ℝ ∞ (u n ab) U)
    (hc : ∀ ab, MapCInfConvergenceOnCompacts U (fun n => u n ab) (tensorComponent α A ab))
    (P Ric : ℕ → ST3 → M3) (Γ0 : ℕ → ST3 → Fin 3 → M3) (Γ1 Rm : ℕ → ST3 → Fin 3 → Fin 3 → M3)
    (hsys : ∀ n, ∀ z ∈ U, ∀ ab : J, dv tdir (u n ab) z =
      (∑ k : Fin 3, ∑ l : Fin 3, ((P n z k l : ℝ) : ℂ) * dv (sdir k) (dv (sdir l) (u n ab)) z) +
        (∑ k : Fin 3, ∑ pq : J, ((jetFirst (P n z) (Γ0 n z) (Γ1 n z) k ab pq : ℝ) : ℂ) *
          dv (sdir k) (u n pq) z) +
        ∑ pq : J, ((lichZero (P n z) (Γ0 n z) (Γ1 n z) (Rm n z) (Ric n z) ab pq : ℝ) : ℂ) *
          u n pq z)
    (hP : ∀ z ∈ U, Tendsto (fun n => P n z) atTop (𝓝 (geoInv g α z)))
    (hΓ0 : ∀ z ∈ U, Tendsto (fun n => Γ0 n z) atTop (𝓝 (geoGamma g α z)))
    (hΓ1 : ∀ z ∈ U, Tendsto (fun n => Γ1 n z) atTop (𝓝 (geoGammaD1 g α z)))
    (hRm : ∀ z ∈ U, Tendsto (fun n => Rm n z) atTop (𝓝 (geoRm g α z)))
    (hRic : ∀ z ∈ U, Tendsto (fun n => Ric n z) atTop (𝓝 (geoRic g α z)))
    {z : ST3} (hz : z ∈ U)
    (v w : TangentSpace (model 3) ((extChartAt (model 3) α).symm (stCoord z).2)) :
    HasDerivAt (fun s => A s ((extChartAt (model 3) α).symm (stCoord z).2) (vec2 v w))
      (tensorLichnerowiczAt (g (stCoord z).1) (A (stCoord z).1)
        ((extChartAt (model 3) α).symm (stCoord z).2) v w) (stCoord z).1 := by
  have hy := htarget z hz
  have hb := chartLeviCivitaGoodSet_mem_baseSet
    ((mem_chartLeviCivitaGoodSet_iff_mem_extChartAt_source (I := model 3) α _).mpr
      ((extChartAt (model 3) α).map_target hy))
  obtain ⟨u', hu'⟩ : ∃ u' : Model 3,
      v = trivFromE (model 3) α ((extChartAt (model 3) α).symm (stCoord z).2) u' :=
    ⟨trivToE (model 3) α _ v, (trivFromE_trivToE (model 3) α hb v).symm⟩
  obtain ⟨w', hw'⟩ : ∃ w' : Model 3,
      w = trivFromE (model 3) α ((extChartAt (model 3) α).symm (stCoord z).2) w' :=
    ⟨trivToE (model 3) α _ w, (trivFromE_trivToE (model 3) α hb w).symm⟩
  subst hu' hw'
  have hfun : (fun s => A s ((extChartAt (model 3) α).symm (stCoord z).2)
      (vec2 (trivFromE (model 3) α ((extChartAt (model 3) α).symm (stCoord z).2) u')
        (trivFromE (model 3) α ((extChartAt (model 3) α).symm (stCoord z).2) w'))) =
      fun s => ∑ a, ∑ b, u' a * w' b * chartMatrix α (A s) (stCoord z).2 a b := by
    funext s
    have h := chartSlots_pair_expand α (A s) u' w' (stCoord z).2
    rw [← h]
    unfold chartSlots
    congr 1
    funext c
    fin_cases c <;> rfl
  rw [hfun, tensorLichnerowiczAt_frame_expand (g (stCoord z).1) (A (stCoord z).1) α hy u' w']
  exact HasDerivAt.fun_sum fun a _ => HasDerivAt.fun_sum fun b _ =>
    (limit_tensor_heat_frame g A α hU htarget hA u hu hc P Ric Γ0 Γ1 Rm hsys hP hΓ0 hΓ1 hRm
      hRic hz (a, b)).const_mul (u' a * w' b)

end BryantVerification.TensorChart
