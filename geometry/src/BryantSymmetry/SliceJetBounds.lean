import BryantSymmetry.TensorChartSystem
import BryantSymmetry.FormJetBounds

/-! Bounds along the frame of space-time from bounds for the jets of the time slices.

The convergence of metrics gives bounds for `iteratedFDeriv` of the coordinate functions at
a fixed time, uniform in the time. The interior estimates need bounds for the iterated
derivatives of the same functions on space-time along the space directions of the frame.

* `iteratedFDeriv_apply_eq_iterD`: the value of the iterated derivative of a function on the
  model space on a tuple of vectors is the iterated directional derivative; `abs_iterD_le`:
  it is bounded by the norm of the iterated derivative for vectors of norm at most one.
* `lift_sDl`: the iterated space derivative of a lift along the frame is the lift of the
  iterated coordinate derivative of the time slices (`sliceD`).
* `locBdd_sDl_of_sliceJetBdd`: **if the jets of the time slices are eventually locally
  bounded (`SliceJetBdd`), then all space derivatives of the lifts along the frame are
  eventually locally bounded.**
* `lift_contDiffOn_of_contDiffAt`: a function of time and coordinates smooth at the points
  over an open set of space-time has a smooth lift.
* `exists_cylinder_box`: a small parabolic cylinder lies over a product of a compact set of
  times and a compact set of coordinates inside given open sets. -/
noncomputable section
open Set Filter
open scoped ContDiff Topology BigOperators
namespace BryantVerification.TensorChart
open BryantVerification.UpstreamAdapter BryantVerification.VectorTransport
open BryantVerification.ParabolicJets BryantVerification.ParabolicLp
set_option autoImplicit false
set_option maxHeartbeats 2000000
set_option backward.isDefEq.respectTransparency false
local notation "E3" => EuclideanSpace ℝ (Fin 3)
local notation "ST3" => WithLp 2 (ℝ × E3)
local notation "e" => localModelBasis

/-- The derivative of a function on the model space in a fixed direction. -/
def dvm (v : Model 3) (f : Model 3 → ℝ) (y : Model 3) : ℝ := fderiv ℝ f y v

/-- The iterated derivative along a list of directions; the head is applied last. -/
def iterD (ℓ : List (Model 3)) (f : Model 3 → ℝ) : Model 3 → ℝ := ℓ.foldr dvm f

theorem iterD_append (ℓ₁ ℓ₂ : List (Model 3)) (f : Model 3 → ℝ) :
    iterD (ℓ₁ ++ ℓ₂) f = iterD ℓ₁ (iterD ℓ₂ f) := by
  unfold iterD
  rw [List.foldr_append]

/-- The value of the iterated derivative on a tuple of vectors is the iterated directional
derivative along the tuple. -/
theorem iteratedFDeriv_apply_eq_iterD : ∀ (k : ℕ) {f : Model 3 → ℝ} {x : Model 3},
    ContDiffAt ℝ ∞ f x → ∀ m : Fin k → Model 3,
      iteratedFDeriv ℝ k f x m = iterD (List.ofFn m) f x := by
  intro k
  induction k with
  | zero =>
    intro f x _ m
    rw [iteratedFDeriv_zero_apply, List.ofFn_zero]
    rfl
  | succ k ih =>
    intro f x hf m
    have hfd : ContDiffAt ℝ ∞ (fderiv ℝ f) x :=
      hf.fderiv_right (m := ∞) (by rw [ENat.coe_top_add_one])
    have hdv : ContDiffAt ℝ ∞ (dvm (m (Fin.last k)) f) x := hfd.clm_apply contDiffAt_const
    have e1 : iteratedFDeriv ℝ k (dvm (m (Fin.last k)) f) x =
        (ContinuousLinearMap.apply ℝ ℝ (m (Fin.last k))).compContinuousMultilinearMap
          (iteratedFDeriv ℝ k (fderiv ℝ f) x) :=
      (ContinuousLinearMap.apply ℝ ℝ (m (Fin.last k))).iteratedFDeriv_comp_left hfd
        (i := k) (by exact_mod_cast le_top)
    have e2 : iterD (List.ofFn m) f = iterD (List.ofFn (Fin.init m)) (dvm (m (Fin.last k)) f) := by
      rw [List.ofFn_succ', List.concat_eq_append, iterD_append]
      rfl
    rw [iteratedFDeriv_succ_apply_right, e2, ← ih hdv (Fin.init m), e1]
    rfl

/-- The iterated directional derivative along vectors of norm at most one is bounded by the
norm of the iterated derivative. -/
theorem abs_iterD_le {ℓ : List (Model 3)} (hℓ : ∀ v ∈ ℓ, ‖v‖ ≤ 1) {f : Model 3 → ℝ}
    {y : Model 3} (hf : ContDiffAt ℝ ∞ f y) :
    |iterD ℓ f y| ≤ ‖iteratedFDeriv ℝ ℓ.length f y‖ := by
  have h := iteratedFDeriv_apply_eq_iterD ℓ.length hf ℓ.get
  rw [List.ofFn_get] at h
  rw [← h, ← Real.norm_eq_abs]
  have hp : ∏ i, ‖ℓ.get i‖ ≤ 1 :=
    Finset.prod_le_one (fun _ _ => norm_nonneg _) (fun i _ => hℓ _ (List.get_mem ℓ i))
  calc ‖iteratedFDeriv ℝ ℓ.length f y ℓ.get‖
      ≤ ‖iteratedFDeriv ℝ ℓ.length f y‖ * ∏ i, ‖ℓ.get i‖ :=
        (iteratedFDeriv ℝ ℓ.length f y).le_opNorm _
    _ ≤ ‖iteratedFDeriv ℝ ℓ.length f y‖ * 1 := mul_le_mul_of_nonneg_left hp (norm_nonneg _)
    _ = ‖iteratedFDeriv ℝ ℓ.length f y‖ := mul_one _

theorem norm_localModelBasis_le (k : Fin 3) : ‖e k‖ ≤ 1 := by
  unfold localModelBasis
  rw [Pi.norm_single, norm_one]

theorem norm_le_of_mem_map_basis (σ : List (Fin 3)) : ∀ v ∈ σ.map e, ‖v‖ ≤ 1 := by
  intro v hv
  obtain ⟨k, -, rfl⟩ := List.mem_map.mp hv
  exact norm_localModelBasis_le k

/-- The iterated coordinate derivative of the time slices of a function of time and
coordinates. -/
def sliceD (σ : List (Fin 3)) (F : ℝ × Model 3 → ℝ) (p : ℝ × Model 3) : ℝ :=
  iterD (σ.map e) (fun y' => F (p.1, y')) p.2

section Lift
variable {U : Set ST3} {F : ℝ × Model 3 → ℝ}

/-- A function with a smooth lift is smooth. -/
theorem contDiffAt_of_lift (hU : IsOpen U) (hF : ContDiffOn ℝ ∞ (lift F) U) {z : ST3}
    (hz : z ∈ U) : ContDiffAt ℝ ∞ F (stCoord z) := by
  have hd : ContDiffAt ℝ ∞ (lift F) z := hF.contDiffAt (hU.mem_nhds hz)
  have he : F = fun p => Complex.reCLM (lift F (stCoord.symm p)) := by
    funext p
    unfold lift
    rw [stCoord.apply_symm_apply]
    exact (Complex.ofReal_re _).symm
  have h1 : ContDiffAt ℝ ∞ (lift F) (stCoord.symm (stCoord z)) := by
    rw [stCoord.symm_apply_apply]
    exact hd
  rw [he]
  exact Complex.reCLM.contDiff.contDiffAt.comp _ (h1.comp _ stCoord.symm.contDiff.contDiffAt)

/-- The time slices of a function with a smooth lift are smooth. -/
theorem slice_contDiffAt_of_lift (hU : IsOpen U) (hF : ContDiffOn ℝ ∞ (lift F) U) {z : ST3}
    (hz : z ∈ U) : ContDiffAt ℝ ∞ (fun y => F ((stCoord z).1, y)) (stCoord z).2 := by
  have h := contDiffAt_of_lift hU hF hz
  have hc : ContDiffAt ℝ ∞ (fun y : Model 3 => ((stCoord z).1, y)) (stCoord z).2 :=
    contDiffAt_const.prodMk contDiffAt_id
  exact ContDiffAt.comp (stCoord z).2 h hc

/-- A function smooth at the points over an open set of space-time has a smooth lift. -/
theorem lift_contDiffOn_of_contDiffAt (h : ∀ z ∈ U, ContDiffAt ℝ ∞ F (stCoord z)) :
    ContDiffOn ℝ ∞ (lift F) U := by
  intro z hz
  have h1 : ContDiffAt ℝ ∞ (fun z' => F (stCoord z')) z :=
    ContDiffAt.comp z (h z hz) stCoord.contDiff.contDiffAt
  exact (Complex.ofRealCLM.contDiff.contDiffAt.comp z h1).contDiffWithinAt

/-- **The iterated space derivatives of a lift along the frame are the lifts of the
iterated coordinate derivatives of the time slices.** -/
theorem lift_sDl (hU : IsOpen U) (hF : ContDiffOn ℝ ∞ (lift F) U) (σ : List (Fin 3)) :
    ContDiffOn ℝ ∞ (lift (sliceD σ F)) U ∧
      ∀ z ∈ U, Dl (σ.map sdir) (lift F) z = lift (sliceD σ F) z := by
  induction σ with
  | nil => exact ⟨hF, fun _ _ => rfl⟩
  | cons k σ ih =>
    obtain ⟨hs, he⟩ := ih
    have h1 : ∀ z ∈ U, dv (sdir k) (lift (sliceD σ F)) z = lift (sliceD (k :: σ) F) z :=
      fun z hz => lift_dv_space hU hs hz k
    exact ⟨(dv_contDiffOn hU hs (sdir k)).congr fun z hz => (h1 z hz).symm,
      fun z hz => (dv_congr hU he (sdir k) z hz).trans (h1 z hz)⟩

end Lift

/-- The jets of the time slices of a sequence of functions of time and coordinates are
eventually bounded near every point of an open set of space-time. -/
def SliceJetBdd (U : Set ST3) (F : ℕ → ℝ × Model 3 → ℝ) : Prop :=
  ∀ r : ℕ, ∀ z₀ ∈ U, ∃ ρ : ℝ, 0 < ρ ∧ ∃ C : ℝ, ∀ᶠ n in atTop, ∀ z ∈ parabolicCylinder ρ,
    ‖iteratedFDeriv ℝ r (fun y => F n ((stCoord (z₀ + z)).1, y)) (stCoord (z₀ + z)).2‖ ≤ C

/-- **Bounds for the jets of the time slices give bounds for all space derivatives of the
lifts along the frame of space-time.** -/
theorem locBdd_sDl_of_sliceJetBdd {U : Set ST3} (hU : IsOpen U) {F : ℕ → ℝ × Model 3 → ℝ}
    (hF : ∀ n, ContDiffOn ℝ ∞ (lift (F n)) U) (hb : SliceJetBdd U F) (σ : List (Fin 3)) :
    LocBdd U (fun n => Dl (σ.map sdir) (lift (F n))) := by
  intro z₀ hz₀
  obtain ⟨ρ₀, hρ₀, -, hsub⟩ := exists_cylinder_subset hU hz₀
  obtain ⟨ρ₁, hρ₁, C, hev⟩ := hb (σ.map e).length z₀ hz₀
  refine ⟨min ρ₀ ρ₁, lt_min hρ₀ hρ₁, C, ?_⟩
  filter_upwards [hev] with n hn z hz
  have hz0 := cylinder_bounds
    (parabolicCylinder_mono (V := E3) (lt_min hρ₀ hρ₁).le (min_le_left ρ₀ ρ₁) hz)
  have hzU : z₀ + z ∈ U := hsub z hz0.1 hz0.2
  have hz1 := parabolicCylinder_mono (V := E3) (lt_min hρ₀ hρ₁).le (min_le_right ρ₀ ρ₁) hz
  rw [(lift_sDl hU (hF n) σ).2 _ hzU]
  have hl : ‖lift (sliceD σ (F n)) (z₀ + z)‖ = |sliceD σ (F n) (stCoord (z₀ + z))| := by
    unfold lift
    rw [Complex.norm_real, Real.norm_eq_abs]
  rw [hl]
  exact (abs_iterD_le (norm_le_of_mem_map_basis σ)
    (slice_contDiffAt_of_lift hU (hF n) hzU)).trans (hn z hz1)

theorem stCoord_fst (z : ST3) : (stCoord z).1 = z.fst := rfl

theorem stCoord_snd_apply (z : ST3) (k : Fin 3) : (stCoord z).2 k = stdFrame.repr z.snd k := rfl

theorem norm_stCoord_snd_le (z : ST3) : ‖(stCoord z).2‖ ≤ ‖z.snd‖ := by
  refine (pi_norm_le_iff_of_nonneg (norm_nonneg _)).mpr fun k => ?_
  rw [stCoord_snd_apply, Real.norm_eq_abs]
  exact abs_repr_le z.snd k

/-- **A small parabolic cylinder lies over a compact box of times and coordinates.** -/
theorem exists_cylinder_box {S : Set ℝ} (hS : IsOpen S) {T : Set (Model 3)} (hT : IsOpen T)
    {z₀ : ST3} (ht : (stCoord z₀).1 ∈ S) (hy : (stCoord z₀).2 ∈ T) :
    ∃ ρ : ℝ, 0 < ρ ∧ ∃ J : Set ℝ, IsCompact J ∧ J ⊆ S ∧ ∃ K : Set (Model 3), IsCompact K ∧
      K ⊆ T ∧ ∀ z ∈ parabolicCylinder ρ,
        (stCoord (z₀ + z)).1 ∈ J ∧ (stCoord (z₀ + z)).2 ∈ K := by
  obtain ⟨ε₁, hε₁, hb₁⟩ := Metric.isOpen_iff.mp hS _ ht
  obtain ⟨ε₂, hε₂, hb₂⟩ := Metric.isOpen_iff.mp hT _ hy
  obtain ⟨δ, hδdef⟩ : ∃ δ : ℝ, δ = min 1 (min (ε₁/2) (ε₂/2)) := ⟨_, rfl⟩
  have hδ : 0 < δ := by
    rw [hδdef]
    exact lt_min one_pos (lt_min (by positivity) (by positivity))
  have hδ1 : δ ≤ 1 := by
    rw [hδdef]
    exact min_le_left _ _
  have hδ₁ : δ < ε₁ := by
    have h : δ ≤ ε₁/2 := by
      rw [hδdef]
      exact (min_le_right _ _).trans (min_le_left _ _)
    linarith
  have hδ₂ : δ < ε₂ := by
    have h : δ ≤ ε₂/2 := by
      rw [hδdef]
      exact (min_le_right _ _).trans (min_le_right _ _)
    linarith
  refine ⟨δ, hδ, Metric.closedBall (stCoord z₀).1 δ, isCompact_closedBall _ _,
    (Metric.closedBall_subset_ball hδ₁).trans hb₁, Metric.closedBall (stCoord z₀).2 δ,
    isCompact_closedBall _ _, (Metric.closedBall_subset_ball hδ₂).trans hb₂, fun z hz => ?_⟩
  obtain ⟨h1, h2⟩ := cylinder_bounds hz
  have hsq : δ^2 ≤ δ := by nlinarith
  rw [map_add]
  constructor
  · rw [Metric.mem_closedBall, dist_eq_norm, Prod.fst_add, add_sub_cancel_left, stCoord_fst,
      Real.norm_eq_abs]
    exact h1.trans hsq
  · rw [Metric.mem_closedBall, dist_eq_norm, Prod.snd_add, add_sub_cancel_left]
    exact (norm_stCoord_snd_le z).trans h2

end BryantVerification.TensorChart
