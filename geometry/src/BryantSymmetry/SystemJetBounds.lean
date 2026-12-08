import BryantSymmetry.SystemMixedDerivatives

/-! Interior estimates of all orders for sequences of linear parabolic systems.

`SystemSeq.jet_bounds` — **the main theorem of this block.** Let `S : SystemSeq U ι` be a
sequence of coefficient fields on an open set `U` of space-time for systems with scalar
principal part and finitely many components (smooth, with all frame derivatives eventually
locally bounded and eventually locally uniformly elliptic), and let `u n k` be smooth
solutions of the homogeneous systems which are eventually bounded near every point of `U`.
Then for every order `j` and every compact set `K ⊆ U` there is a constant `B` with

    ‖D^j u_{n,k}(x)‖ ≤ B        for all x ∈ K and all large n,

`D^j` being the full iterated derivative in space-time. This is exactly the hypothesis on
the local jets in the extraction of smooth limits (`tensorChart_smooth_subsequence`).

The passage from the derivatives along lists of frame directions (`SystemSeq.mixed_bounds`)
to the norm of the iterated derivative: the value of the iterated derivative on a tuple of
vectors is the iterated directional derivative (`iteratedFDeriv_apply_eq_Dl`), a multilinear
map is bounded by its values on the tuples of frame vectors (`norm_le_of_frame_bound`), and
a locally eventually bounded sequence is eventually bounded on compact sets
(`LocBdd.bounded_on_compact`). -/
noncomputable section
set_option autoImplicit false
open MeasureTheory Set Filter
open scoped Topology ContDiff
namespace BryantVerification.ParabolicJets
open BryantVerification.ParabolicLp
set_option maxHeartbeats 2000000
set_option backward.isDefEq.respectTransparency false
local notation "E3" => EuclideanSpace ℝ (Fin 3)
local notation "ST3" => WithLp 2 (ℝ × E3)

variable {U : Set ST3}

/-- A locally eventually bounded sequence is eventually bounded on every compact subset. -/
theorem LocBdd.bounded_on_compact {w : ℕ → ST3 → ℂ} (h : LocBdd U w) {K : Set ST3}
    (hK : IsCompact K) (hKU : K ⊆ U) : ∃ B : ℝ, ∀ᶠ n in atTop, ∀ x ∈ K, ‖w n x‖ ≤ B := by
  choose ρ hρ B hB using fun (x : ST3) (hx : x ∈ K) => h x (hKU hx)
  obtain ⟨t, ht⟩ := hK.elim_nhds_subcover'
    (fun x hx => {y : ST3 | y - x ∈ parabolicCylinder (ρ x hx)})
    (fun x hx => ((parabolicCylinder_open (ρ x hx)).preimage
      (continuous_id.sub continuous_const)).mem_nhds (by
        change x - x ∈ parabolicCylinder (ρ x hx)
        rw [sub_self]
        exact zero_mem_cylinder (hρ x hx)))
  refine ⟨∑ x ∈ t, |B x x.2|, ?_⟩
  have hev : ∀ᶠ n in atTop, ∀ x ∈ t, ∀ z ∈ parabolicCylinder (ρ x x.2),
      ‖w n ((x : ST3) + z)‖ ≤ B x x.2 :=
    (eventually_all_finset t).mpr fun x _ => hB x x.2
  filter_upwards [hev] with n hn y hy
  obtain ⟨x, hxt, hyx⟩ := Set.mem_iUnion₂.mp (ht hy)
  have h1 := hn x hxt (y - x) hyx
  rw [add_sub_cancel] at h1
  exact h1.trans ((le_abs_self _).trans
    (Finset.single_le_sum (f := fun x : K => |B x x.2|) (fun _ _ => abs_nonneg _) hxt))

/-- The value of the iterated derivative on a tuple of vectors is the iterated directional
derivative along the tuple. -/
theorem iteratedFDeriv_apply_eq_Dl : ∀ (k : ℕ) {f : ST3 → ℂ} {x : ST3},
    ContDiffAt ℝ ∞ f x → ∀ m : Fin k → ST3,
      iteratedFDeriv ℝ k f x m = Dl (List.ofFn m) f x := by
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
    have hdv : ContDiffAt ℝ ∞ (dv (m (Fin.last k)) f) x := hfd.clm_apply contDiffAt_const
    have e1 : iteratedFDeriv ℝ k (dv (m (Fin.last k)) f) x =
        (ContinuousLinearMap.apply ℝ ℂ (m (Fin.last k))).compContinuousMultilinearMap
          (iteratedFDeriv ℝ k (fderiv ℝ f) x) :=
      (ContinuousLinearMap.apply ℝ ℂ (m (Fin.last k))).iteratedFDeriv_comp_left hfd
        (i := k) (by exact_mod_cast le_top)
    have e2 : Dl (List.ofFn m) f = Dl (List.ofFn (Fin.init m)) (dv (m (Fin.last k)) f) := by
      rw [List.ofFn_succ', List.concat_eq_append, Dl_append]
      rfl
    rw [iteratedFDeriv_succ_apply_right, e2, ← ih hdv (Fin.init m), e1]
    rfl

/-- The coordinates of a vector of space-time in the standard frame. -/
def coord (d : Option (Fin 3)) (v : ST3) : ℝ :=
  match d with
  | none => v.fst
  | some i => stdFrame.repr v.snd i

theorem abs_coord_le (d : Option (Fin 3)) (v : ST3) : |coord d v| ≤ ‖v‖ := by
  cases d with
  | none => exact WithLp.norm_fst_le ℝ v
  | some i =>
    exact (PiLp.norm_apply_le (stdFrame.repr v.snd) i).trans (by
      rw [stdFrame.repr.norm_map]
      exact WithLp.norm_snd_le ℝ v)

theorem sum_coord_dir (v : ST3) : v = ∑ d : Option (Fin 3), coord d v • dir d := by
  rw [Fintype.sum_option]
  exact spacetime_basis_decomposition stdFrame v

/-- A multilinear map on space-time is bounded by its values on the tuples of frame
vectors. -/
theorem norm_le_of_frame_bound {k : ℕ}
    (M : ContinuousMultilinearMap ℝ (fun _ : Fin k => ST3) ℂ) {B : ℝ} (hB : 0 ≤ B)
    (h : ∀ σ : Fin k → Option (Fin 3), ‖M (fun i => dir (σ i))‖ ≤ B) :
    ‖M‖ ≤ (Fintype.card (Fin k → Option (Fin 3)) : ℝ) * B := by
  refine M.opNorm_le_bound (by positivity) fun m => ?_
  have hm : m = fun i => ∑ d : Option (Fin 3), coord d (m i) • dir d :=
    funext fun i => sum_coord_dir (m i)
  have e : M m = ∑ σ : Fin k → Option (Fin 3),
      (∏ i, coord (σ i) (m i)) • M (fun i => dir (σ i)) := by
    conv_lhs => rw [hm]
    rw [M.map_sum]
    exact Finset.sum_congr rfl fun σ _ => M.map_smul_univ _ _
  rw [e]
  calc ‖∑ σ : Fin k → Option (Fin 3), (∏ i, coord (σ i) (m i)) • M (fun i => dir (σ i))‖
      ≤ ∑ σ : Fin k → Option (Fin 3),
          ‖(∏ i, coord (σ i) (m i)) • M (fun i => dir (σ i))‖ := norm_sum_le _ _
    _ ≤ ∑ _σ : Fin k → Option (Fin 3), (∏ i, ‖m i‖) * B := by
      refine Finset.sum_le_sum fun σ _ => ?_
      rw [norm_smul, Real.norm_eq_abs, Finset.abs_prod]
      exact mul_le_mul (Finset.prod_le_prod (fun i _ => abs_nonneg _)
        (fun i _ => abs_coord_le _ _)) (h σ) (norm_nonneg _)
        (Finset.prod_nonneg fun i _ => norm_nonneg _)
    _ = (Fintype.card (Fin k → Option (Fin 3)) : ℝ) * B * ∏ i, ‖m i‖ := by
      rw [Finset.sum_const, Finset.card_univ, nsmul_eq_mul]
      ring

/-- A sequence of smooth functions whose derivatives along all lists of frame directions
are eventually locally bounded has eventually bounded iterated derivatives of every order
on every compact set. -/
theorem jet_bounds_of_frame_bounds (hU : IsOpen U) {w : ℕ → ST3 → ℂ}
    (hw : ∀ n, ContDiffOn ℝ ∞ (w n) U)
    (h : ∀ ℓ : List (Option (Fin 3)), LocBdd U (fun n => Dl (ℓ.map dir) (w n))) (k : ℕ)
    {K : Set ST3} (hK : IsCompact K) (hKU : K ⊆ U) :
    ∃ B : ℝ, ∀ᶠ n in atTop, ∀ x ∈ K, ‖iteratedFDeriv ℝ k (w n) x‖ ≤ B := by
  choose Bσ hBσ using fun σ : Fin k → Option (Fin 3) =>
    (h (List.ofFn σ)).bounded_on_compact hK hKU
  obtain ⟨B₀, hB₀def⟩ : ∃ B₀ : ℝ, B₀ = ∑ σ, |Bσ σ| := ⟨_, rfl⟩
  have hB₀ : 0 ≤ B₀ := by
    rw [hB₀def]
    exact Finset.sum_nonneg fun _ _ => abs_nonneg _
  refine ⟨(Fintype.card (Fin k → Option (Fin 3)) : ℝ) * B₀, ?_⟩
  filter_upwards [eventually_all.mpr hBσ] with n hn x hx
  have hcd : ContDiffAt ℝ ∞ (w n) x := (hw n).contDiffAt (hU.mem_nhds (hKU hx))
  refine norm_le_of_frame_bound _ hB₀ fun σ => ?_
  rw [iteratedFDeriv_apply_eq_Dl k hcd]
  have e : List.ofFn (fun i => dir (σ i)) = (List.ofFn σ).map dir :=
    (List.map_ofFn (f := σ) (g := dir)).symm
  rw [e]
  refine (hn σ x hx).trans ((le_abs_self _).trans ?_)
  rw [hB₀def]
  exact Finset.single_le_sum (f := fun σ => |Bσ σ|) (fun _ _ => abs_nonneg _)
    (Finset.mem_univ σ)

variable {ι : Type*} [Fintype ι]

/-- **Interior estimates of all orders for a sequence of linear parabolic systems.** -/
theorem SystemSeq.jet_bounds (hU : IsOpen U) (S : SystemSeq U ι) (u : ℕ → ι → ST3 → ℂ)
    (hu : ∀ n k, ContDiffOn ℝ ∞ (u n k) U) (hsol : S.Solves u (fun _ _ _ => 0))
    (hub : ∀ k, LocBdd U (fun n => u n k)) (k : ι) (j : ℕ) {K : Set ST3} (hK : IsCompact K)
    (hKU : K ⊆ U) : ∃ B : ℝ, ∀ᶠ n in atTop, ∀ x ∈ K, ‖iteratedFDeriv ℝ j (u n k) x‖ ≤ B :=
  jet_bounds_of_frame_bounds hU (fun n => hu n k)
    (fun ℓ => S.mixed_bounds hU u hu hsol hub ℓ k) j hK hKU

end BryantVerification.ParabolicJets
