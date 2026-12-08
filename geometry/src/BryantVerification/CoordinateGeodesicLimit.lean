import BryantVerification.CoordinateGeodesicEnergy
import BryantVerification.RadialMetricCoercivity

/-! # Velocity limits derived from the metric and geodesic equation

The velocity bound and acceleration bound are conclusions. The inputs are
smooth metric entries, their actual inverse, positivity at the position
limit, and the two coordinate geodesic equations.
-/

namespace BryantVerification

open Set Filter Metric
open scoped Topology ContDiff NNReal

set_option backward.isDefEq.respectTransparency false

variable {N : ℕ}

noncomputable def matrixMetricForm
    (g : (Fin N → ℝ) → Matrix (Fin N) (Fin N) ℝ) (x : Fin N → ℝ) :
    (Fin N → ℝ) →L[ℝ] (Fin N → ℝ) →L[ℝ] ℝ :=
  ∑ i, ∑ j, g x i j •
    ContinuousLinearMap.smulRight (ContinuousLinearMap.proj i)
      (ContinuousLinearMap.proj j : (Fin N → ℝ) →L[ℝ] ℝ)

theorem matrixMetricForm_apply
    (g : (Fin N → ℝ) → Matrix (Fin N) (Fin N) ℝ) (x v w : Fin N → ℝ) :
    matrixMetricForm g x v w = tensorEvaluation (g x) v w := by
  unfold matrixMetricForm tensorEvaluation
  simp only [_root_.sum_apply, FunLike.coe_smul, Pi.smul_apply,
    ContinuousLinearMap.smulRight_apply, ContinuousLinearMap.proj_apply, smul_eq_mul]
  exact Finset.sum_congr rfl fun i _ => Finset.sum_congr rfl fun j _ => by ring

theorem matrixMetricForm_joint_continuous
    {g : (Fin N → ℝ) → Matrix (Fin N) (Fin N) ℝ}
    (hg : ∀ i j, Continuous (fun x => g x i j)) :
    Continuous (fun z : (Fin N → ℝ) × (Fin N → ℝ) => matrixMetricForm g z.1 z.2 z.2) := by
  simp only [matrixMetricForm_apply, tensorEvaluation]
  apply continuous_finsetSum
  intro i _
  apply continuous_finsetSum
  intro j _
  exact (((hg i j).comp continuous_fst).mul
    ((continuous_apply i).comp continuous_snd)).mul ((continuous_apply j).comp continuous_snd)

theorem velocity_eventually_bounded_of_position_limit [Nonempty (Fin N)]
    {g : (Fin N → ℝ) → Matrix (Fin N) (Fin N) ℝ}
    (hg : ∀ i j, Continuous (fun x => g x i j))
    {γ velocity : ℝ → (Fin N → ℝ)} {p : Fin N → ℝ} {T E₀ : ℝ}
    (hpos : ∀ v : Fin N → ℝ, v ≠ 0 → 0 < tensorEvaluation (g p) v v)
    (hlimit : Tendsto γ (𝓝[<] T) (𝓝 p))
    (henergy : ∀ᶠ t in 𝓝[<] T, tensorEvaluation (g (γ t)) (velocity t) (velocity t) = E₀) :
    ∃ R : ℝ, 0 < R ∧ ∀ᶠ t in 𝓝[<] T, ‖velocity t‖ ≤ R := by
  obtain ⟨c, hc, hcoercive⟩ := GlobalRadialChart.eventually_uniform_metric_lower_bound
    (G := matrixMetricForm g) (fun _ => (matrixMetricForm_joint_continuous hg).continuousAt)
    (by simpa only [matrixMetricForm_apply] using hpos)
  refine ⟨Real.sqrt (max 0 (E₀ / c)) + 1, by positivity, ?_⟩
  filter_upwards [hlimit.eventually hcoercive, henergy] with t ht he
  have hb := ht (velocity t)
  rw [matrixMetricForm_apply, he] at hb
  have hdiv : ‖velocity t‖ ^ 2 ≤ E₀ / c := by
    rw [le_div_iff₀ hc]
    nlinarith
  have hmax := hdiv.trans (le_max_right 0 (E₀ / c))
  have hs := Real.sq_sqrt (le_max_left 0 (E₀ / c))
  have hnonneg := Real.sqrt_nonneg (max 0 (E₀ / c))
  have hn := norm_nonneg (velocity t)
  nlinarith

theorem continuous_acceleration_eventually_bounded
    {A : ((Fin N → ℝ) × (Fin N → ℝ)) → (Fin N → ℝ)} (hA : Continuous A)
    {γ velocity : ℝ → (Fin N → ℝ)} {p : Fin N → ℝ} {T R : ℝ}
    (hR : 0 < R) (hlimit : Tendsto γ (𝓝[<] T) (𝓝 p))
    (hv : ∀ᶠ t in 𝓝[<] T, ‖velocity t‖ ≤ R) :
    ∃ C : ℝ≥0, ∀ᶠ t in 𝓝[<] T,
      ‖A (γ t, velocity t)‖₊ ≤ C := by
  let S : Set ((Fin N → ℝ) × (Fin N → ℝ)) :=
    closedBall p 1 ×ˢ closedBall (0 : Fin N → ℝ) R
  have hcompact : IsCompact S :=
    (isCompact_closedBall p 1).prod (isCompact_closedBall (0 : Fin N → ℝ) R)
  have hnonempty : S.Nonempty := ⟨(p, 0), mem_closedBall_self zero_le_one,
    mem_closedBall_self hR.le⟩
  have hcont : Continuous (fun z => ‖A z‖₊) := hA.nnnorm
  obtain ⟨q, _, hmax⟩ := hcompact.exists_isMaxOn
    (f := fun z => ‖A z‖₊)
    hnonempty hcont.continuousOn
  refine ⟨‖A q‖₊, ?_⟩
  filter_upwards [hlimit.eventually (closedBall_mem_nhds p zero_lt_one), hv] with t ht hvt
  have hmem : (γ t, velocity t) ∈ S := ⟨ht, by simpa using hvt⟩
  exact hmax hmem

theorem acceleration_eventually_bounded_of_position_limit
    {g gi : (Fin N → ℝ) → Matrix (Fin N) (Fin N) ℝ}
    (hg : ∀ i j, ContDiff ℝ ∞ (fun x => g x i j))
    (hgi : ∀ i j, ContDiff ℝ ∞ (fun x => gi x i j))
    {γ velocity : ℝ → (Fin N → ℝ)} {p : Fin N → ℝ} {T R : ℝ}
    (hR : 0 < R) (hlimit : Tendsto γ (𝓝[<] T) (𝓝 p))
    (hv : ∀ᶠ t in 𝓝[<] T, ‖velocity t‖ ≤ R) :
    ∃ C : ℝ≥0, ∀ᶠ t in 𝓝[<] T,
      ‖geodesicAcceleration g gi (γ t) (velocity t)‖₊ ≤ C := by
  have hs : Continuous (geodesicSpray g gi) := (geodesicSpray_contDiff hg hgi).continuous
  exact continuous_acceleration_eventually_bounded hs.snd hR hlimit hv

/-- A locally bounded derivative near a finite endpoint has a genuine
limit in a complete normed space. No limit is supplied as a certificate. -/
theorem exists_left_limit_of_eventually_bounded_derivative
    {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E] [CompleteSpace E]
    {f f' : ℝ → E} {T : ℝ} {C : ℝ≥0}
    (hd : ∀ᶠ t in 𝓝[<] T, HasDerivAt f (f' t) t ∧ ‖f' t‖₊ ≤ C) :
    ∃ v : E, Tendsto f (𝓝[<] T) (𝓝 v) := by
  obtain ⟨a, ha, hlocal⟩ := mem_nhdsLT_iff_exists_Ioo_subset.mp hd
  have hlip : LipschitzOnWith C f (Ioo a T) :=
    (convex_Ioo a T).lipschitzOnWith_of_nnnorm_hasDerivWithin_le
      (fun t ht => (hlocal ht).1.hasDerivWithinAt) (fun t ht => (hlocal ht).2)
  have hid : Tendsto (id : ℝ → ℝ) (𝓝[<] T) (𝓝 T) := nhdsWithin_le_nhds
  have hc : Cauchy (𝓝[<] T) := by simpa using hid.cauchy_map
  exact cauchy_map_iff_exists_tendsto.mp
    (hc.map_of_le hlip.uniformContinuousOn (le_principal_iff.mpr (Ioo_mem_nhdsLT ha)))

/-- Conservation of energy and positivity at the limiting position imply
that the coordinate velocity converges. Neither a velocity bound, an
acceleration bound, nor a velocity limit is an input. -/
theorem coordinate_geodesic_velocity_has_limit [Nonempty (Fin N)]
    {g gi : (Fin N → ℝ) → Matrix (Fin N) (Fin N) ℝ}
    (hg : ∀ i j, ContDiff ℝ ∞ (fun x => g x i j))
    (hgi : ∀ i j, ContDiff ℝ ∞ (fun x => gi x i j))
    (hsym : ∀ y i j, g y i j = g y j i)
    (hgisym : ∀ y i j, gi y i j = gi y j i)
    (hinv : ∀ y i j, ∑ k, gi y i k * g y j k = if i = j then 1 else 0)
    {γ velocity : ℝ → (Fin N → ℝ)} {p : Fin N → ℝ} {a T : ℝ} (ha : a < T)
    (hpos : ∀ v : Fin N → ℝ, v ≠ 0 → 0 < tensorEvaluation (g p) v v)
    (hlimit : Tendsto γ (𝓝[<] T) (𝓝 p))
    (hγ : ∀ t ∈ Ioo a T, HasDerivAt γ (velocity t) t)
    (hv : ∀ t ∈ Ioo a T,
      HasDerivAt velocity (geodesicAcceleration g gi (γ t) (velocity t)) t) :
    ∃ vT : Fin N → ℝ, Tendsto velocity (𝓝[<] T) (𝓝 vT) := by
  let t₀ := (a + T) / 2
  have ht₀ : t₀ ∈ Ioo a T := by constructor <;> dsimp [t₀] <;> linarith
  have henergy : ∀ᶠ t in 𝓝[<] T,
      tensorEvaluation (g (γ t)) (velocity t) (velocity t) =
        tensorEvaluation (g (γ t₀)) (velocity t₀) (velocity t₀) := by
    filter_upwards [Ioo_mem_nhdsLT ha] with t ht
    exact coordinate_geodesic_energy_constant hsym
      (fun r _ => hgisym (γ r)) (fun r _ => hinv (γ r))
      (fun r _ i j => (hg i j).differentiable (by simp) _) hγ hv ht ht₀
  obtain ⟨R, hR, hbound⟩ := velocity_eventually_bounded_of_position_limit
    (fun i j => (hg i j).continuous) hpos hlimit henergy
  obtain ⟨C, hacc⟩ := acceleration_eventually_bounded_of_position_limit hg hgi hR hlimit hbound
  apply exists_left_limit_of_eventually_bounded_derivative (C := C)
  filter_upwards [Ioo_mem_nhdsLT ha, hacc] with t ht hb
  exact ⟨hv t ht, hb⟩

end BryantVerification
