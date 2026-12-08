import BryantSymmetry.SystemJetBounds

/-! Jet bounds for fields of bilinear forms on `ℝ × ℝ³` from a parabolic system for their
components.

The extraction of smooth limits of Part 23 works with windows in `ℝ × E` and functions with
values in the bilinear forms on `E`, and asks for eventual bounds of the iterated derivatives
of every order on compact sets. The interior estimates `SystemSeq.jet_bounds` are stated for
complex functions on space-time `WithLp 2 (ℝ × ℝ³)`. This module joins the two for
`E = ℝ³`:

`SystemSeq.form_jet_bounds`: let `A n` be smooth fields of bilinear forms on an open set
`U ⊆ ℝ × ℝ³`. If the nine components `A n (e_i, e_j)`, read on space-time
(`formComponent`), solve the homogeneous systems of a `SystemSeq` and are eventually bounded
near every point, then for every order and every compact `K ⊆ U` the norms
`‖iteratedFDeriv ℝ k (A n) x‖` are eventually bounded on `K` — the hypothesis of
`tensorChart_smooth_subsequence` on a window.

The passage (`form_jet_bounds_of_components`): a bilinear form is bounded by the sum of the
absolute values of its components (`form_norm_le`), so a multilinear map with values in the
forms is bounded by the sum of the norms of its components; the components of the iterated
derivative are the iterated derivatives of the components; and the linear identification of
`ℝ × ℝ³` with space-time changes the norm of the `k`-th derivative by at most the `k`-th
power of its norm. -/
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
local notation "Form" => E3 →L[ℝ] E3 →L[ℝ] ℝ

/-- The identification of space-time with the product of the time axis and the space. -/
def stEquiv : ST3 ≃L[ℝ] ℝ × E3 := WithLp.prodContinuousLinearEquiv 2 ℝ ℝ E3

/-- The component of a field of bilinear forms on `ℝ × ℝ³` in the standard frame, as a
complex function on space-time. -/
def formComponent (A : ℝ × E3 → Form) (p : Fin 3 × Fin 3) (z : ST3) : ℂ :=
  ((A (stEquiv z) (stdFrame p.1) (stdFrame p.2) : ℝ) : ℂ)

/-- The evaluation of a bilinear form on two vectors of the standard frame. -/
def evalForm (i j : Fin 3) : Form →L[ℝ] ℝ :=
  (ContinuousLinearMap.apply ℝ ℝ (stdFrame j)).comp
    (ContinuousLinearMap.apply ℝ (E3 →L[ℝ] ℝ) (stdFrame i))

theorem evalForm_apply (i j : Fin 3) (B : Form) : evalForm i j B = B (stdFrame i) (stdFrame j) :=
  rfl

/-- A bilinear form in the coordinates of the standard frame. -/
theorem form_apply_expand (B : Form) (v w : E3) :
    B v w = ∑ i, ∑ j, stdFrame.repr v i * (stdFrame.repr w j * B (stdFrame i) (stdFrame j)) := by
  have h1 : B v w = ∑ i, stdFrame.repr v i * B (stdFrame i) w := by
    conv_lhs => rw [← stdFrame.sum_repr v]
    rw [map_sum, sum_apply]
    refine Finset.sum_congr rfl fun i _ => ?_
    rw [map_smul, smul_apply, smul_eq_mul]
  have h2 : ∀ i, B (stdFrame i) w = ∑ j, stdFrame.repr w j * B (stdFrame i) (stdFrame j) := by
    intro i
    conv_lhs => rw [← stdFrame.sum_repr w]
    rw [map_sum]
    refine Finset.sum_congr rfl fun j _ => ?_
    rw [map_smul, smul_eq_mul]
  rw [h1]
  exact Finset.sum_congr rfl fun i _ => by rw [h2 i, Finset.mul_sum]

theorem abs_repr_le (v : E3) (i : Fin 3) : |stdFrame.repr v i| ≤ ‖v‖ :=
  (PiLp.norm_apply_le (stdFrame.repr v) i).trans (by rw [stdFrame.repr.norm_map])

/-- A bilinear form is bounded by the sum of the absolute values of its components. -/
theorem form_norm_le (B : Form) : ‖B‖ ≤ ∑ i, ∑ j, |B (stdFrame i) (stdFrame j)| := by
  have h0 : 0 ≤ ∑ i, ∑ j, |B (stdFrame i) (stdFrame j)| :=
    Finset.sum_nonneg fun _ _ => Finset.sum_nonneg fun _ _ => abs_nonneg _
  refine B.opNorm_le_bound h0 fun v => ?_
  refine (B v).opNorm_le_bound (mul_nonneg h0 (norm_nonneg _)) fun w => ?_
  rw [form_apply_expand B v w, Real.norm_eq_abs]
  calc |∑ i, ∑ j, stdFrame.repr v i * (stdFrame.repr w j * B (stdFrame i) (stdFrame j))|
      ≤ ∑ i, |∑ j, stdFrame.repr v i * (stdFrame.repr w j * B (stdFrame i) (stdFrame j))| :=
        Finset.abs_sum_le_sum_abs _ _
    _ ≤ ∑ i, ∑ j, |stdFrame.repr v i * (stdFrame.repr w j * B (stdFrame i) (stdFrame j))| :=
        Finset.sum_le_sum fun i _ => Finset.abs_sum_le_sum_abs _ _
    _ ≤ ∑ i, ∑ j, ‖v‖ * (‖w‖ * |B (stdFrame i) (stdFrame j)|) := by
        refine Finset.sum_le_sum fun i _ => Finset.sum_le_sum fun j _ => ?_
        rw [abs_mul, abs_mul]
        exact mul_le_mul (abs_repr_le v i)
          (mul_le_mul_of_nonneg_right (abs_repr_le w j) (abs_nonneg _))
          (mul_nonneg (abs_nonneg _) (abs_nonneg _)) (norm_nonneg _)
    _ = (∑ i, ∑ j, |B (stdFrame i) (stdFrame j)|) * ‖v‖ * ‖w‖ := by
        simp only [Finset.sum_mul]
        refine Finset.sum_congr rfl fun i _ => Finset.sum_congr rfl fun j _ => ?_
        ring

/-- A multilinear map with values in a space whose norm is bounded by finitely many
functionals is bounded by the sum of the norms of its compositions with the functionals. -/
theorem multilinear_norm_le_of_functionals {X F : Type*} [NormedAddCommGroup X]
    [NormedSpace ℝ X] [NormedAddCommGroup F] [NormedSpace ℝ F] {κ : Type*} [Fintype κ]
    (L : κ → F →L[ℝ] ℝ) (hL : ∀ B : F, ‖B‖ ≤ ∑ p, |L p B|) {k : ℕ}
    (G : ContinuousMultilinearMap ℝ (fun _ : Fin k => X) F) :
    ‖G‖ ≤ ∑ p, ‖(L p).compContinuousMultilinearMap G‖ := by
  have h0 : 0 ≤ ∑ p, ‖(L p).compContinuousMultilinearMap G‖ :=
    Finset.sum_nonneg fun _ _ => norm_nonneg _
  refine G.opNorm_le_bound h0 fun m => ?_
  refine (hL (G m)).trans ?_
  rw [Finset.sum_mul]
  exact Finset.sum_le_sum fun p _ => ((L p).compContinuousMultilinearMap G).le_opNorm m

/-- The norm of a bilinear form is bounded by the evaluations on the pairs of frame
vectors. -/
theorem form_norm_le_evalForm (B : Form) :
    ‖B‖ ≤ ∑ p : Fin 3 × Fin 3, |evalForm p.1 p.2 B| := by
  rw [Fintype.sum_prod_type]
  exact form_norm_le B

/-- The components of a smooth field of bilinear forms are smooth on space-time. -/
theorem formComponent_contDiffOn {U : Set (ℝ × E3)} {A : ℝ × E3 → Form}
    (hA : ContDiffOn ℝ ∞ A U) (p : Fin 3 × Fin 3) :
    ContDiffOn ℝ ∞ (formComponent A p) (stEquiv ⁻¹' U) := by
  have h1 : ContDiffOn ℝ ∞ (fun z : ST3 => A (stEquiv z)) (stEquiv ⁻¹' U) :=
    hA.comp stEquiv.contDiff.contDiffOn fun z hz => hz
  have h2 : ContDiffOn ℝ ∞ (fun z : ST3 => A (stEquiv z) (stdFrame p.1) (stdFrame p.2))
      (stEquiv ⁻¹' U) := (h1.clm_apply contDiffOn_const).clm_apply contDiffOn_const
  exact Complex.ofRealCLM.contDiff.comp_contDiffOn h2

/-- **Jet bounds of a sequence of fields of bilinear forms from the jet bounds of the
components on space-time.** -/
theorem form_jet_bounds_of_components {U : Set (ℝ × E3)} (hU : IsOpen U)
    (A : ℕ → ℝ × E3 → Form) (hA : ∀ n, ContDiffOn ℝ ∞ (A n) U) (k : ℕ)
    (hcomp : ∀ p : Fin 3 × Fin 3, ∀ K' : Set ST3, IsCompact K' → K' ⊆ stEquiv ⁻¹' U →
      ∃ B : ℝ, ∀ᶠ n in atTop, ∀ z ∈ K', ‖iteratedFDeriv ℝ k (formComponent (A n) p) z‖ ≤ B)
    {K : Set (ℝ × E3)} (hK : IsCompact K) (hKU : K ⊆ U) :
    ∃ B : ℝ, ∀ᶠ n in atTop, ∀ x ∈ K, ‖iteratedFDeriv ℝ k (A n) x‖ ≤ B := by
  have hK' : IsCompact (stEquiv.symm '' K) := hK.image stEquiv.symm.continuous
  have hK'U : stEquiv.symm '' K ⊆ stEquiv ⁻¹' U := by
    rintro _ ⟨x, hx, rfl⟩
    change stEquiv (stEquiv.symm x) ∈ U
    rw [stEquiv.apply_symm_apply]
    exact hKU hx
  choose Bp hBp using fun p => hcomp p _ hK' hK'U
  obtain ⟨c, hcdef⟩ : ∃ c : ℝ, c = ‖(stEquiv.symm : ℝ × E3 →L[ℝ] ST3)‖^k := ⟨_, rfl⟩
  have hc : 0 ≤ c := by
    rw [hcdef]
    positivity
  refine ⟨∑ p, |Bp p| * c, ?_⟩
  filter_upwards [eventually_all.mpr hBp] with n hn x hx
  have hcd : ContDiffAt ℝ ∞ (A n) x := (hA n).contDiffAt (hU.mem_nhds (hKU hx))
  refine (multilinear_norm_le_of_functionals (fun p : Fin 3 × Fin 3 => evalForm p.1 p.2)
    form_norm_le_evalForm _).trans (Finset.sum_le_sum fun p _ => ?_)
  obtain ⟨i, j⟩ := p
  have e1 : (evalForm i j).compContinuousMultilinearMap (iteratedFDeriv ℝ k (A n) x) =
      iteratedFDeriv ℝ k (fun y => A n y (stdFrame i) (stdFrame j)) x :=
    ((evalForm i j).iteratedFDeriv_comp_left hcd (i := k) (by exact_mod_cast le_top)).symm
  have e2 : (fun y => A n y (stdFrame i) (stdFrame j)) =
      (Complex.reCLM ∘ formComponent (A n) (i, j)) ∘ stEquiv.symm := by
    funext y
    change _ = Complex.re (((A n (stEquiv (stEquiv.symm y)) (stdFrame i) (stdFrame j) : ℝ) : ℂ))
    rw [Complex.ofReal_re, stEquiv.apply_symm_apply]
  have e3 := stEquiv.symm.iteratedFDerivWithin_comp_right
    (Complex.reCLM ∘ formComponent (A n) (i, j)) uniqueDiffOn_univ (x := x) (mem_univ _) k
  simp only [preimage_univ, iteratedFDerivWithin_univ] at e3
  have hz : stEquiv.symm x ∈ stEquiv.symm '' K := mem_image_of_mem _ hx
  have hsm : ContDiffAt ℝ ∞ (formComponent (A n) (i, j)) (stEquiv.symm x) :=
    (formComponent_contDiffOn (hA n) (i, j)).contDiffAt
      ((hU.preimage stEquiv.continuous).mem_nhds (hK'U hz))
  rw [e1, e2, e3]
  calc ‖(iteratedFDeriv ℝ k (Complex.reCLM ∘ formComponent (A n) (i, j))
          (stEquiv.symm x)).compContinuousLinearMap
            fun _ => (stEquiv.symm : ℝ × E3 →L[ℝ] ST3)‖
      ≤ ‖iteratedFDeriv ℝ k (Complex.reCLM ∘ formComponent (A n) (i, j)) (stEquiv.symm x)‖ *
          ∏ _i : Fin k, ‖(stEquiv.symm : ℝ × E3 →L[ℝ] ST3)‖ :=
        ContinuousMultilinearMap.norm_compContinuousLinearMap_le _ _
    _ ≤ (‖Complex.reCLM‖ * ‖iteratedFDeriv ℝ k (formComponent (A n) (i, j))
          (stEquiv.symm x)‖) * c := by
        rw [Finset.prod_const, Finset.card_univ, Fintype.card_fin, ← hcdef]
        exact mul_le_mul_of_nonneg_right
          (Complex.reCLM.norm_iteratedFDeriv_comp_left hsm (by exact_mod_cast le_top)) hc
    _ ≤ |Bp (i, j)| * c := by
        rw [Complex.reCLM_norm, one_mul]
        exact mul_le_mul_of_nonneg_right ((hn (i, j) _ hz).trans (le_abs_self _)) hc

/-- **Jet bounds of all orders for fields of bilinear forms whose components solve a
sequence of parabolic systems.** -/
theorem SystemSeq.form_jet_bounds {U : Set (ℝ × E3)} (hU : IsOpen U)
    (A : ℕ → ℝ × E3 → Form) (hA : ∀ n, ContDiffOn ℝ ∞ (A n) U)
    (S : SystemSeq (stEquiv ⁻¹' U) (Fin 3 × Fin 3))
    (hsol : S.Solves (fun n p => formComponent (A n) p) (fun _ _ _ => 0))
    (hbdd : ∀ p, LocBdd (stEquiv ⁻¹' U) (fun n => formComponent (A n) p)) (k : ℕ)
    {K : Set (ℝ × E3)} (hK : IsCompact K) (hKU : K ⊆ U) :
    ∃ B : ℝ, ∀ᶠ n in atTop, ∀ x ∈ K, ‖iteratedFDeriv ℝ k (A n) x‖ ≤ B :=
  form_jet_bounds_of_components hU A hA k
    (fun p _ hK' hK'U => S.jet_bounds (hU.preimage stEquiv.continuous)
      (fun n p => formComponent (A n) p) (fun n p => formComponent_contDiffOn (hA n) p)
      hsol hbdd p k hK' hK'U) hK hKU

end BryantVerification.ParabolicJets
