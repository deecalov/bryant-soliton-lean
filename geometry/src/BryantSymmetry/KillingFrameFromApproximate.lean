import BryantSymmetry.NeckBoundBefore
import BryantSymmetry.CorrectedLieTensorKernel
import BryantSymmetry.RotationFrameRank
import BryantSymmetry.RicciRoundnessEstimate

/-!
Three Killing fields of rank two from approximate rotations.

`ApproximateRotations g f p` is the output of Section 3 of Brendle, arXiv 1202.1264
(Proposition 3.2) in the form consumed by Parts 1-39: three smooth vector fields `U_i` with
`|P U_i| ≤ B u^(-9/16)` (`P U = ΔU + D_{∇F} U`), `|L_{U_i} g| = O(u^(-1/32))`, and the frame bound
`β F |v|² ≤ Σ_i g(U_i, v)²` for `v` tangent to the high levels, with `u` the shifted potential
at the critical point `p`. From it: the global corrector gives `V_i` with `P V_i = P U_i` and
`|V_i| = O(u^(15/32))`, the rigidity of the decaying kernel gives `L_{U_i - V_i} g = a_i Ric`,
so the corrected rotations `W_i = U_i - V_i - (a_i / 2) ∇F` are Killing fields tangent to the
levels, commuting with `∇F`, with global integral curves; `|U_i - W_i|² = O(u^(15/16))` is
small against the frame bound, so the `W_i` span the tangent plane of every high level.
-/

noncomputable section
open Bundle Manifold Set
open scoped Manifold ContDiff InnerProductSpace
set_option backward.isDefEq.respectTransparency false
set_option maxHeartbeats 1600000

namespace BryantVerification.Killing
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Curvature
open DifferentialGeometry.Geometry.Operator DifferentialGeometry.Tensor0SBundle
open DifferentialGeometry.PDE.DeTurck
open BryantVerification.UpstreamAdapter BryantVerification.Symmetry
open BryantVerification.TensorChart BryantVerification.VectorTransport
open BryantVerification.Roundness
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace

variable {M : Type*} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M] [SigmaCompactSpace M]
  {g : SmoothRiemannianMetric (model 3) M} {f : C^∞⟮model 3, M; ℝ⟯} {kappa : ℝ}

/-- The output of Section 3 of the paper (Proposition 3.2), in the form consumed by Parts 1-39:
three approximate rotations. -/
def ApproximateRotations (g : SmoothRiemannianMetric (model 3) M) (f : C^∞⟮model 3, M; ℝ⟯)
    (p : M) : Prop :=
  ∃ (U : Fin 3 → SmoothVectorField M) (B β R₀ : ℝ), 0 ≤ B ∧ 0 < β ∧
    (∀ i x, Real.sqrt (g.inner x (vectorDrift g f (U i) x) (vectorDrift g f (U i) x)) ≤
      B * (shiftedPotential f p x) ^ (-(9 / 16 : ℝ))) ∧
    (∀ i, TensorPowerDecay g (shiftedPotential f p) (1 / 32) (metricLieTensor g (U i))) ∧
    (∀ x, R₀ ≤ paperPotential f x → ∀ v,
      g.inner x (potentialGradientSection g f x) v = 0 →
      (β * paperPotential f x) * g.inner x v v ≤ ∑ i, (g.inner x (U i x) v) ^ 2)

/-- The real bound of the correction: `P u^(15/16) + Q ≤ β F / 4` once `F` is large, with
`u = F + c`. -/
theorem correction_real {P Q β c : ℝ} (hP : 0 ≤ P) (hβ : 0 < β) :
    ∃ R : ℝ, ∀ F : ℝ, R ≤ F → 1 ≤ F + c →
      P * (F + c) ^ (15 / 16 : ℝ) + Q ≤ β * F / 4 := by
  set ε : ℝ := β / (16 * (P + 1)) with hε
  have hε0 : 0 < ε := by positivity
  refine ⟨max (max (2 * |c| + 1) (ε ^ (-16 : ℝ) + |c|)) (8 * Q / β + 1), fun F hF hu => ?_⟩
  have hF1 : 2 * |c| + 1 ≤ F := ((le_max_left _ _).trans (le_max_left _ _)).trans hF
  have hF2 : ε ^ (-16 : ℝ) ≤ F + c := by
    have h1 : ε ^ (-16 : ℝ) + |c| ≤ F := ((le_max_right _ _).trans (le_max_left _ _)).trans hF
    have h2 := neg_abs_le c
    linarith
  have hF3 : 8 * Q / β + 1 ≤ F := (le_max_right _ _).trans hF
  have hu0 : 0 < F + c := by linarith
  -- `u^(15/16) ≤ ε u`
  have hpow : (F + c) ^ (15 / 16 : ℝ) ≤ ε * (F + c) := by
    have hroot : ε⁻¹ ≤ (F + c) ^ (1 / 16 : ℝ) := by
      have h1 : (ε ^ (-16 : ℝ)) ^ (1 / 16 : ℝ) = ε⁻¹ := by
        rw [← Real.rpow_mul hε0.le]
        norm_num
        exact Real.rpow_neg_one ε
      rw [← h1]
      exact Real.rpow_le_rpow (Real.rpow_nonneg hε0.le _) hF2 (by norm_num)
    have hinv : ((F + c) ^ (1 / 16 : ℝ))⁻¹ ≤ ε := inv_le_of_inv_le₀ hε0 hroot
    have e1 : (F + c) ^ (15 / 16 : ℝ) = (F + c) * ((F + c) ^ (1 / 16 : ℝ))⁻¹ := by
      rw [← Real.rpow_neg hu0.le, ← Real.rpow_one_add' hu0.le (by norm_num)]
      norm_num
    rw [e1, mul_comm ε]
    exact mul_le_mul_of_nonneg_left hinv hu0.le
  have huF : F + c ≤ 2 * F := by
    have := le_abs_self c
    linarith
  have h1 : P * (F + c) ^ (15 / 16 : ℝ) ≤ β * F / 8 := by
    calc P * (F + c) ^ (15 / 16 : ℝ) ≤ P * (ε * (F + c)) := mul_le_mul_of_nonneg_left hpow hP
      _ ≤ P * (ε * (2 * F)) := by
          apply mul_le_mul_of_nonneg_left _ hP
          exact mul_le_mul_of_nonneg_left huF hε0.le
      _ = β * F / 8 * (P / (P + 1)) := by rw [hε]; field_simp; ring
      _ ≤ β * F / 8 := by
          have hF0 : 0 ≤ β * F / 8 := by
            have : 0 ≤ F := by linarith [abs_nonneg c]
            positivity
          have : P / (P + 1) ≤ 1 := by rw [div_le_one (by linarith)]; linarith
          nlinarith
  have h2 : Q ≤ β * F / 8 := by
    have := (div_le_iff₀ hβ).mp (show 8 * Q / β ≤ F by linarith)
    linarith
  linarith

/-- `g(V + c ∇F, V + c ∇F) ≤ 2 |V|² + 2 c² C`. -/
theorem correction_pointwise (h : SteadyNoncollapsed3 g f kappa) {C : ℝ}
    (hC : ∀ x : M, metricScalarAt g x +
      g.inner x (gradFun g (paperPotential f) x) (gradFun g (paperPotential f) x) = C)
    (V : SmoothVectorField M) (c : ℝ) (x : M) :
    g.inner x (V x + c • potentialGradientSection g f x) (V x + c • potentialGradientSection g f x) ≤
      2 * g.inner x (V x) (V x) + 2 * c ^ 2 * C := by
  have hG : g.inner x (potentialGradientSection g f x) (potentialGradientSection g f x) ≤ C := by
    have h1 := hC x
    have h2 := steady_scalar_positive h x
    change g.inner x (gradFun g (paperPotential f) x) (gradFun g (paperPotential f) x) ≤ C
    linarith
  have hneg := metric_self_nonneg g x (V x - c • potentialGradientSection g f x)
  simp only [map_sub, map_add, map_smul, sub_apply, add_apply, smul_apply, smul_eq_mul] at hneg ⊢
  rw [g.symm x (potentialGradientSection g f x) (V x)] at hneg ⊢
  have hG2 := mul_le_mul_of_nonneg_left hG (sq_nonneg c)
  nlinarith [hG2]

/-- Under `ApproximateRotations`, the corrected rotations are three Killing fields tangent to
the levels, commuting with `∇F`, with global integral curves, which span the tangent plane of
every high level. -/
theorem steady_killing_frame_of_approximate (h : SteadyNoncollapsed3 g f kappa) {C : ℝ}
    (hC : ∀ x : M, metricScalarAt g x +
      g.inner x (gradFun g (paperPotential f) x) (gradFun g (paperPotential f) x) = C)
    {p : M}
    (hcrit : ∀ q : M, mfderiv (model 3) 𝓘(ℝ, ℝ) (paperPotential f : M → ℝ) q = 0 → q = p)
    (happ : ApproximateRotations g f p) :
    ∃ W : Fin 3 → SmoothVectorField M,
      (∀ i, W i ∈ killingFields g) ∧ (∀ i, potentialAction f (W i) = 0) ∧
      (∀ i x, VectorField.mlieBracket (model 3) (W i) (potentialGradientSection g f) x = 0) ∧
      (∀ i (q : M), ∃ γ : ℝ → M, γ 0 = q ∧ IsMIntegralCurve γ (W i)) ∧
      ∃ r : ℝ, ∀ x, r ≤ paperPotential f x →
        Submodule.span ℝ (Set.range (fun i => W i x)) =
            (mfderiv (model 3) 𝓘(ℝ, ℝ) (paperPotential f) x).toLinearMap.ker ∧
          Module.finrank ℝ (Submodule.span ℝ (Set.range (fun i => W i x))) = 2 := by
  obtain ⟨U, B, β, R₀, hB, hβ, hPU, hLU, hframe⟩ := happ
  obtain ⟨p₀, hu₀, Hc⟩ := steady_corrected_lie_tensor_mem_decaying_kernel h
  -- the shifted potential of the corrector is the one at the critical point
  obtain ⟨p₁, hp₁, hmin1, -⟩ := steady_unique_potential_minimum h
  have hp1 : p₁ = p := hcrit p₁ hp₁
  subst hp1
  have hFeq : paperPotential f p₀ = paperPotential f p₁ := by
    have h1 := hu₀ p₁
    change 1 ≤ paperPotential f p₁ + (1 - paperPotential f p₀) at h1
    have hle : paperPotential f p₀ ≤ paperPotential f p₁ := by linarith
    by_cases heq : p₀ = p₁
    · rw [heq]
    · have := hmin1 p₀ heq
      linarith
  have hshift : shiftedPotential f p₀ = shiftedPotential f p₁ := by
    simp only [shiftedPotential, hFeq]
  rw [← hshift] at hPU hLU
  -- the correctors and the coefficients
  have hcor (i : Fin 3) := Hc (U i) B hB (hPU i) (hLU i)
  choose V K hPV hV hmem using hcor
  have hrig (i : Fin 3) := steady_decaying_kernel_rigidity h p₀ hu₀ _ (hmem i)
  choose a ha using hrig
  have hdefect (i : Fin 3) : ∀ x v w, lieDerivMetric g (U i) x v w - lieDerivMetric g (V i) x v w =
      a i * ricciTensor g x v w := by
    intro x v w
    have hx := congrArg (fun A : Tensor0SField (I := model 3) (M := M) (n := ∞) 2 =>
      A x (vec2 v w)) (ha i)
    change metricLieTensor g (U i - V i) x (vec2 v w) = a i * metricRicci g x (vec2 v w) at hx
    rw [metricLieTensor_apply, metricRicci_apply, metricRicciAt_apply_eq_ricciTensor] at hx
    have hUV : U i - V i = U i + (-1 : ℝ) • V i := by
      rw [neg_one_smul, sub_eq_add_neg]
    rw [hUV, lieDerivMetric_add_vectorField, lieDerivMetric_smul_vectorField] at hx
    linarith
  have hprop (i : Fin 3) := correctedRotation_exact_properties h (U i) (V i) (a i) (hPV i)
    (hdefect i)
  -- the correction is small against the frame bound
  set K' : ℝ := ∑ i, max (K i) 0 with hK'
  set P : ℝ := 6 * K' ^ 2 with hP
  set Q : ℝ := ∑ i, 2 * (a i / 2) ^ 2 * C with hQ
  have hP0 : 0 ≤ P := by positivity
  obtain ⟨R₁, hR₁⟩ := correction_real (Q := Q) (c := 1 - paperPotential f p₀) hP0 hβ
  have hu1 : ∀ x, 1 ≤ shiftedPotential f p₀ x := hu₀
  have herr : ∀ x, max R₀ (max R₁ 0) ≤ paperPotential f x →
      (∑ i, g.inner x (U i x - correctedRotation g f (U i) (V i) (a i) x)
        (U i x - correctedRotation g f (U i) (V i) (a i) x)) ≤ β * paperPotential f x / 4 := by
    intro x hx
    have hxR₁ : R₁ ≤ paperPotential f x := ((le_max_left _ _).trans (le_max_right _ _)).trans hx
    have hux := hu1 x
    change 1 ≤ paperPotential f x + (1 - paperPotential f p₀) at hux
    have hfin := hR₁ (paperPotential f x) hxR₁ hux
    have hdiff (i : Fin 3) : U i x - correctedRotation g f (U i) (V i) (a i) x =
        V i x + (a i / 2) • potentialGradientSection g f x := by
      simp only [correctedRotation, ContMDiffSection.coe_sub, ContMDiffSection.coe_smul,
        Pi.sub_apply, Pi.smul_apply]
      abel
    have hterm (i : Fin 3) : g.inner x (U i x - correctedRotation g f (U i) (V i) (a i) x)
        (U i x - correctedRotation g f (U i) (V i) (a i) x) ≤
        2 * (max (K i) 0) ^ 2 * (paperPotential f x + (1 - paperPotential f p₀)) ^ (15 / 16 : ℝ) +
          2 * (a i / 2) ^ 2 * C := by
      rw [hdiff i]
      refine (correction_pointwise h hC (V i) (a i / 2) x).trans ?_
      have hVx := hV i x
      have hsq : g.inner x (V i x) (V i x) ≤
          (max (K i) 0) ^ 2 * (paperPotential f x + (1 - paperPotential f p₀)) ^ (15 / 16 : ℝ) := by
        have hn0 : 0 ≤ metricFieldNorm g (V i) x := Real.sqrt_nonneg _
        have hss : metricFieldNorm g (V i) x ^ 2 = g.inner x (V i x) (V i x) :=
          Real.sq_sqrt (metric_self_nonneg g x (V i x))
        have hu0' : 0 < shiftedPotential f p₀ x := lt_of_lt_of_le one_pos (hu1 x)
        have hbd : metricFieldNorm g (V i) x ≤
            max (K i) 0 * (shiftedPotential f p₀ x) ^ (15 / 32 : ℝ) :=
          hVx.trans (mul_le_mul_of_nonneg_right (le_max_left _ _) (Real.rpow_nonneg hu0'.le _))
        have hsq2 := pow_le_pow_left₀ hn0 hbd 2
        rw [hss] at hsq2
        refine hsq2.trans (le_of_eq ?_)
        have e : ((shiftedPotential f p₀ x) ^ (15 / 32 : ℝ)) ^ 2 =
            (shiftedPotential f p₀ x) ^ (15 / 16 : ℝ) := by
          rw [← Real.rpow_natCast, ← Real.rpow_mul hu0'.le]
          norm_num
        rw [mul_pow, e]
        rfl
      linarith
    calc (∑ i, g.inner x (U i x - correctedRotation g f (U i) (V i) (a i) x)
          (U i x - correctedRotation g f (U i) (V i) (a i) x))
        ≤ ∑ i, (2 * (max (K i) 0) ^ 2 *
            (paperPotential f x + (1 - paperPotential f p₀)) ^ (15 / 16 : ℝ) +
              2 * (a i / 2) ^ 2 * C) := Finset.sum_le_sum (fun i _ => hterm i)
      _ ≤ P * (paperPotential f x + (1 - paperPotential f p₀)) ^ (15 / 16 : ℝ) + Q := by
          rw [Finset.sum_add_distrib, ← Finset.sum_mul]
          have hKs : (∑ i, 2 * (max (K i) 0) ^ 2) ≤ P := by
            rw [hP, hK']
            have h0 (i : Fin 3) : 0 ≤ max (K i) 0 := le_max_right _ _
            simp only [Fin.sum_univ_three]
            nlinarith [h0 0, h0 1, h0 2]
          have hpw : 0 ≤ (paperPotential f x + (1 - paperPotential f p₀)) ^ (15 / 16 : ℝ) :=
            Real.rpow_nonneg (by linarith) _
          have := mul_le_mul_of_nonneg_right hKs hpw
          linarith
      _ ≤ β * paperPotential f x / 4 := hfin
  have hframe' : ∀ x, max R₀ (max R₁ 0) ≤ paperPotential f x → ∀ v,
      g.inner x (potentialGradientSection g f x) v = 0 →
      (β * paperPotential f x) * g.inner x v v ≤ ∑ i, (g.inner x (U i x) v) ^ 2 :=
    fun x hx => hframe x ((le_max_left _ _).trans hx)
  obtain ⟨r, -, hr⟩ := correctedRotation_rank_two_on_high_levels h U V a hPV hdefect
    (max R₀ (max R₁ 0)) β hβ hframe' herr
  exact ⟨fun i => correctedRotation g f (U i) (V i) (a i), fun i => (hprop i).1,
    fun i => (hprop i).2.1, fun i => (hprop i).2.2.1, fun i => (hprop i).2.2.2, r, hr⟩
end BryantVerification.Killing
