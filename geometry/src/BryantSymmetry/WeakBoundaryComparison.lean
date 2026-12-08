import BryantSymmetry.KatoTestIntegral
import BryantSymmetry.SublevelDirichletReduction
import BryantSymmetry.SteadyCorrectorCompactness

/-! The weak boundary comparison and the solvability of the drift equation on sublevels.

Let `V` be the zero-Dirichlet variational solution on `{u < T}` with source `U`, `|P U| ≤ B`
there, and let `L u = C > 0`. Let `W_n` be compactly supported smooth fields in `{u < T}`
converging to `V` in energy. For every `ε, δ > 0` the Kato tests `ψ_n` of the fields `W_n`
satisfy `∫ |∇ψ_n|² exp(-f) → 0`: the first inequality of `exists_kato_test` bounds this
integral by `‖W_n - V‖ ‖Φ_n‖`, and the second one bounds `‖Φ_n‖`. By the weighted Poincaré
inequality `∫ ψ_n² exp(-f) → 0`. Near a point where `W_n → S` locally in weighted mass, the
functions `ψ_n` converge in the same sense to `Θ(√(|S|² + ε²) - b)`, which therefore vanishes:

    |S| ≤ (B / C) (T - u)

(`weak_dirichlet_comparison`). No continuity of the solution at the outer level is used; the
zero boundary value enters only through the compact supports of the approximants.

With the smooth section of the variational solution and its drift equation this gives
`SublevelDriftSolvable` on every steady noncollapsed soliton (`steady_sublevelDriftSolvable`),
by the reduction of Part 10 with the boundary estimate replaced by this interior bound. With
the compactness of drift-free fields of Part 9 the global corrector exists without any
remaining hypothesis (`steady_global_corrector_unconditional`). -/
noncomputable section
set_option autoImplicit false
set_option backward.isDefEq.respectTransparency false
open Bundle Manifold Set Filter MeasureTheory
open scoped Manifold ContDiff Topology BigOperators RealInnerProductSpace InnerProductSpace

namespace BryantVerification.VectorTransport
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Connection
open DifferentialGeometry.Geometry.Curvature DifferentialGeometry.Geometry.Operator
open DifferentialGeometry.Integral.Measure DifferentialGeometry.Integral.DivergenceTheorem
open BryantVerification.UpstreamAdapter BryantVerification.Symmetry BryantVerification.Killing
open BryantVerification.SmoothTruncation
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace
set_option maxHeartbeats 1600000

variable {M : Type*} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M] [SigmaCompactSpace M]
local notation "dvol" g => riemannianVolumeMeasure (I := model 3) (M := M) g
private local instance : MeasurableSpace M := borel M
private local instance : BorelSpace M := ⟨rfl⟩
private local instance : NeZero (Module.finrank ℝ (Model 3)) := ⟨by simp [Model]⟩

/-- **The weak boundary comparison.** -/
theorem weak_dirichlet_comparison (g : SmoothRiemannianMetric (model 3) M)
    (f u : C^∞⟮model 3, M; ℝ⟯) {C CP B T : ℝ} (hC : 0 < C) (hCP : 0 < CP) (hB : 0 ≤ B)
    (hLu : ∀ x, weightedLaplacian g f u x = C)
    (hPoin : ∀ ψ : C^∞⟮model 3, M; ℝ⟯, HasCompactSupport (ψ : M → ℝ) →
      CP * (∫ x, ψ x ^ 2 * Real.exp (-f x) ∂(dvol g)) ≤
        4 * ∫ x, g.inner x (gradFun g ψ x) (gradFun g ψ x) * Real.exp (-f x) ∂(dvol g))
    (U : SmoothVectorField M)
    (hU : ∀ x, u x < T → g.inner x (vectorDrift g f U x) (vectorDrift g f U x) ≤ B ^ 2)
    (V : VectorEnergySpace g f)
    (hV : ∀ φ : VectorEnergyTest g f,
      tsupport (φ.field : ∀ x, TangentSpace (model 3) x) ⊆ {x | u x < T} →
      ⟪V, φ.toEnergy⟫_ℝ = vectorEnergyPair g f U φ.field)
    (Wseq : ℕ → VectorEnergyTest g f)
    (hWs : ∀ n, tsupport ((Wseq n).field : ∀ x, TangentSpace (model 3) x) ⊆ {x | u x < T})
    (hW : Tendsto (fun n => (Wseq n).toEnergy) atTop (𝓝 V))
    (S : SmoothVectorField M) {O : Set M} (hO : IsOpen O) (hOD : O ⊆ {x | u x < T})
    (hmass : ∀ η : M → ℝ, Continuous η → HasCompactSupport η → (∀ x, 0 ≤ η x) →
      tsupport η ⊆ O →
      Tendsto (fun n => ∫ x, η x * g.inner x (((Wseq n).field - S) x)
        (((Wseq n).field - S) x) * Real.exp (-f x) ∂(dvol g)) atTop (𝓝 0))
    {x₀ : M} (hx₀ : x₀ ∈ O) :
    Real.sqrt (g.inner x₀ (S x₀) (S x₀)) ≤ B / C * (T - u x₀) := by
  refine le_of_forall_pos_le_add fun ρ hρ => ?_
  have hε : 0 < ρ / 2 := by positivity
  have he : Continuous (fun x : M => Real.exp (-f x)) :=
    Real.continuous_exp.comp f.contMDiff.continuous.neg
  suffices hkey : Real.sqrt (g.inner x₀ (S x₀) (S x₀) + (ρ / 2) ^ 2) ≤
      B / C * (T - u x₀) + (ρ / 2 + ρ / 2) by
    have hmono : Real.sqrt (g.inner x₀ (S x₀) (S x₀)) ≤
        Real.sqrt (g.inner x₀ (S x₀) (S x₀) + (ρ / 2) ^ 2) :=
      Real.sqrt_le_sqrt (by nlinarith [sq_nonneg (ρ / 2)])
    linarith
  -- the Kato tests of the approximants
  choose ψ Φ hψcs hψ0 hψD hJ hΦ using fun n =>
    exists_kato_test g f u hC hB hε hε hLu U hU V hV (Wseq n) (hWs n)
  have hE : Tendsto (fun n => ‖(Wseq n).toEnergy - V‖) atTop (𝓝 0) :=
    tendsto_iff_norm_sub_tendsto_zero.mp hW
  have hJ0 : ∀ n, 0 ≤ ∫ x, g.inner x (gradFun g (ψ n) x) (gradFun g (ψ n) x) *
      Real.exp (-f x) ∂(dvol g) := fun n =>
    integral_nonneg fun x => mul_nonneg (metric_inner_self_nonneg g x _) (Real.exp_pos _).le
  have hK : ∀ n, ‖Wseq n‖ ≤ ‖V‖ + ‖(Wseq n).toEnergy - V‖ := by
    intro n
    rw [← VectorEnergyTest.norm_toEnergy]
    calc ‖(Wseq n).toEnergy‖ = ‖V + ((Wseq n).toEnergy - V)‖ := by rw [add_sub_cancel]
      _ ≤ ‖V‖ + ‖(Wseq n).toEnergy - V‖ := norm_add_le _ _
  have hJE : ∀ n, ∫ x, g.inner x (gradFun g (ψ n) x) (gradFun g (ψ n) x) *
      Real.exp (-f x) ∂(dvol g) ≤ ‖(Wseq n).toEnergy - V‖ * ‖Φ n‖ := by
    intro n
    calc _ ≤ ⟪(Wseq n).toEnergy, (Φ n).toEnergy⟫_ℝ - ⟪V, (Φ n).toEnergy⟫_ℝ := hJ n
      _ = ⟪(Wseq n).toEnergy - V, (Φ n).toEnergy⟫_ℝ := (inner_sub_left _ _ _).symm
      _ ≤ ‖(Wseq n).toEnergy - V‖ * ‖(Φ n).toEnergy‖ := real_inner_le_norm _ _
      _ = _ := by rw [VectorEnergyTest.norm_toEnergy]
  have hX : ∀ n, ‖Φ n‖ ≤ ‖V‖ + 2 * ‖(Wseq n).toEnergy - V‖ := by
    intro n
    have h1 := hΦ n
    have h2 := hJE n
    have h3 := hK n
    have hE0 : 0 ≤ ‖(Wseq n).toEnergy - V‖ := norm_nonneg _
    have hΦ0 : 0 ≤ ‖Φ n‖ := norm_nonneg _
    have hW0 : 0 ≤ ‖Wseq n‖ := norm_nonneg _
    have hV0 : 0 ≤ ‖V‖ := norm_nonneg _
    have hK2 : ‖Wseq n‖ ^ 2 ≤ (‖V‖ + ‖(Wseq n).toEnergy - V‖) ^ 2 := pow_le_pow_left₀ hW0 h3 2
    by_contra hcon
    rw [not_le] at hcon
    nlinarith [mul_pos (sub_pos.mpr hcon)
      (by linarith : 0 < ‖Φ n‖ + (‖V‖ + ‖(Wseq n).toEnergy - V‖)),
      mul_nonneg hE0 (by linarith : 0 ≤ ‖V‖ + ‖(Wseq n).toEnergy - V‖)]
  have hJlim : Tendsto (fun n => ∫ x, g.inner x (gradFun g (ψ n) x) (gradFun g (ψ n) x) *
      Real.exp (-f x) ∂(dvol g)) atTop (𝓝 0) := by
    have hup : Tendsto (fun n => ‖(Wseq n).toEnergy - V‖ *
        (‖V‖ + 2 * ‖(Wseq n).toEnergy - V‖)) atTop (𝓝 0) := by
      have h := hE.mul ((hE.const_mul 2).const_add ‖V‖)
      simpa using h
    exact squeeze_zero hJ0
      (fun n => (hJE n).trans (mul_le_mul_of_nonneg_left (hX n) (norm_nonneg _))) hup
  have hψ2 : Tendsto (fun n => ∫ x, ψ n x ^ 2 * Real.exp (-f x) ∂(dvol g)) atTop (𝓝 0) := by
    have hup : Tendsto (fun n => 4 / CP * ∫ x, g.inner x (gradFun g (ψ n) x)
        (gradFun g (ψ n) x) * Real.exp (-f x) ∂(dvol g)) atTop (𝓝 0) := by
      simpa using hJlim.const_mul (4 / CP)
    refine squeeze_zero
      (fun n => integral_nonneg fun x => mul_nonneg (sq_nonneg _) (Real.exp_pos _).le)
      (fun n => ?_) hup
    have h := hPoin (ψ n) (hψcs n)
    rw [div_mul_eq_mul_div, le_div_iff₀ hCP]
    linarith
  -- a bump function at the point, supported in the neighbourhood
  obtain ⟨η, -, hηs⟩ := (SmoothBumpFunction.nhds_basis_tsupport (I := model 3) x₀).mem_iff.mp
    (hO.mem_nhds hx₀)
  have hm := hmass η η.continuous η.hasCompactSupport (fun x => η.nonneg) hηs
  have hQc : Continuous (fun x => η x * smoothPos (Real.sqrt (g.inner x (S x) (S x) +
      (ρ / 2) ^ 2) - (B / C * (T - u x) + (ρ / 2 + ρ / 2))) ^ 2 * Real.exp (-f x)) :=
    (η.continuous.mul ((smoothPos_contDiff.continuous.comp
      ((Real.continuous_sqrt.comp ((Metric.contMDiff_metric_inner g S S).continuous.add
        continuous_const)).sub ((continuous_const.mul
          (continuous_const.sub u.contMDiff.continuous)).add continuous_const))).pow 2)).mul he
  have hQcs : HasCompactSupport (fun x => η x * smoothPos (Real.sqrt (g.inner x (S x) (S x) +
      (ρ / 2) ^ 2) - (B / C * (T - u x) + (ρ / 2 + ρ / 2))) ^ 2 * Real.exp (-f x)) :=
    η.hasCompactSupport.of_isClosed_subset (isClosed_tsupport _)
      ((tsupport_mul_subset_left).trans (tsupport_mul_subset_left))
  have hQi := Continuous.integrable_of_hasCompactSupport_riemannianVolumeMeasure g hQc hQcs
  have hQ0 : ∀ x, 0 ≤ η x * smoothPos (Real.sqrt (g.inner x (S x) (S x) +
      (ρ / 2) ^ 2) - (B / C * (T - u x) + (ρ / 2 + ρ / 2))) ^ 2 * Real.exp (-f x) := fun x =>
    mul_nonneg (mul_nonneg η.nonneg (sq_nonneg _)) (Real.exp_pos _).le
  have iψ2 : ∀ n, Integrable (fun x => ψ n x ^ 2 * Real.exp (-f x)) (dvol g) := fun n =>
    Continuous.integrable_of_hasCompactSupport_riemannianVolumeMeasure g
      (((ψ n).contMDiff.continuous.pow 2).mul he)
      ((hψcs n).mono fun x hx h0 => hx (by
        show ψ n x ^ 2 * Real.exp (-f x) = 0
        rw [h0]
        ring))
  have im : ∀ n, Integrable (fun x => η x * g.inner x (((Wseq n).field - S) x)
      (((Wseq n).field - S) x) * Real.exp (-f x)) (dvol g) := fun n =>
    Continuous.integrable_of_hasCompactSupport_riemannianVolumeMeasure g
      ((η.continuous.mul (Metric.contMDiff_metric_inner g _ _).continuous).mul he)
      (η.hasCompactSupport.of_isClosed_subset (isClosed_tsupport _)
        ((tsupport_mul_subset_left).trans (tsupport_mul_subset_left)))
  have hQle : ∀ n, ∫ x, η x * smoothPos (Real.sqrt (g.inner x (S x) (S x) +
      (ρ / 2) ^ 2) - (B / C * (T - u x) + (ρ / 2 + ρ / 2))) ^ 2 * Real.exp (-f x) ∂(dvol g) ≤
      2 * (∫ x, ψ n x ^ 2 * Real.exp (-f x) ∂(dvol g)) +
      2 * ∫ x, η x * g.inner x (((Wseq n).field - S) x) (((Wseq n).field - S) x) *
        Real.exp (-f x) ∂(dvol g) := by
    intro n
    rw [← integral_const_mul, ← integral_const_mul,
      ← integral_add ((iψ2 n).const_mul 2) ((im n).const_mul 2)]
    refine integral_mono hQi (((iψ2 n).const_mul 2).add ((im n).const_mul 2)) fun x => ?_
    have hη0 : 0 ≤ η x := η.nonneg
    have hη1 : η x ≤ 1 := η.le_one
    have hex := Real.exp_pos (-f x)
    show η x * smoothPos (Real.sqrt (g.inner x (S x) (S x) + (ρ / 2) ^ 2) -
        (B / C * (T - u x) + (ρ / 2 + ρ / 2))) ^ 2 * Real.exp (-f x) ≤
      2 * (ψ n x ^ 2 * Real.exp (-f x)) +
      2 * (η x * g.inner x ((Wseq n).field x - S x) ((Wseq n).field x - S x) *
        Real.exp (-f x))
    by_cases hx : x ∈ O
    · have h1 : ψ n x = smoothPos (Real.sqrt (g.inner x ((Wseq n).field x)
          ((Wseq n).field x) + (ρ / 2) ^ 2) - (B / C * (T - u x) + (ρ / 2 + ρ / 2))) :=
        hψD n x (hOD hx)
      have h2 := smoothPos_sub_le
        (Real.sqrt (g.inner x (S x) (S x) + (ρ / 2) ^ 2) - (B / C * (T - u x) + (ρ / 2 + ρ / 2)))
        (Real.sqrt (g.inner x ((Wseq n).field x) ((Wseq n).field x) + (ρ / 2) ^ 2) -
          (B / C * (T - u x) + (ρ / 2 + ρ / 2)))
      rw [show Real.sqrt (g.inner x (S x) (S x) + (ρ / 2) ^ 2) -
          (B / C * (T - u x) + (ρ / 2 + ρ / 2)) -
          (Real.sqrt (g.inner x ((Wseq n).field x) ((Wseq n).field x) + (ρ / 2) ^ 2) -
            (B / C * (T - u x) + (ρ / 2 + ρ / 2))) =
          Real.sqrt (g.inner x (S x) (S x) + (ρ / 2) ^ 2) -
            Real.sqrt (g.inner x ((Wseq n).field x) ((Wseq n).field x) + (ρ / 2) ^ 2) by ring]
        at h2
      have h3 := sqrt_reg_sub_sq_le (ε := ρ / 2) (metric_inner_self_nonneg g x (S x))
        (metric_inner_self_nonneg g x ((Wseq n).field x))
        (DifferentialGeometry.Analysis.Laplacian.metric_inner_cauchy_schwarz_sq g x (S x)
          ((Wseq n).field x))
      have h4 : g.inner x ((Wseq n).field x - S x) ((Wseq n).field x - S x) =
          g.inner x (S x) (S x) + g.inner x ((Wseq n).field x) ((Wseq n).field x) -
            2 * g.inner x (S x) ((Wseq n).field x) := by
        simp only [map_sub, sub_apply]
        rw [g.symm x ((Wseq n).field x) (S x)]
        ring
      have hab := (sq_le_sq.mpr h2).trans (h3.trans (le_of_eq h4.symm))
      rw [← h1] at hab
      have hkey2 : η x * smoothPos (Real.sqrt (g.inner x (S x) (S x) + (ρ / 2) ^ 2) -
          (B / C * (T - u x) + (ρ / 2 + ρ / 2))) ^ 2 ≤ 2 * ψ n x ^ 2 +
          2 * (η x * g.inner x ((Wseq n).field x - S x) ((Wseq n).field x - S x)) := by
        nlinarith [sq_nonneg (smoothPos (Real.sqrt (g.inner x (S x) (S x) + (ρ / 2) ^ 2) -
          (B / C * (T - u x) + (ρ / 2 + ρ / 2))) - 2 * ψ n x),
          mul_nonneg (sub_nonneg.mpr hη1) (sq_nonneg (ψ n x)),
          mul_nonneg hη0 (sub_nonneg.mpr hab),
          mul_nonneg hη0 (sq_nonneg (smoothPos (Real.sqrt (g.inner x (S x) (S x) +
            (ρ / 2) ^ 2) - (B / C * (T - u x) + (ρ / 2 + ρ / 2))) - 2 * ψ n x))]
      nlinarith [mul_le_mul_of_nonneg_right hkey2 hex.le]
    · rw [image_eq_zero_of_notMem_tsupport (fun ht => hx (hηs ht)), zero_mul, zero_mul,
        zero_mul, zero_mul, mul_zero, add_zero]
      exact mul_nonneg (by norm_num) (mul_nonneg (sq_nonneg _) hex.le)
  have hlim := (hψ2.const_mul 2).add (hm.const_mul 2)
  have hfin := ge_of_tendsto' hlim hQle
  simp only [mul_zero, add_zero] at hfin
  -- the limit test function vanishes at the point
  by_contra hcon
  have hpos : (fun x => η x * smoothPos (Real.sqrt (g.inner x (S x) (S x) +
      (ρ / 2) ^ 2) - (B / C * (T - u x) + (ρ / 2 + ρ / 2))) ^ 2 * Real.exp (-f x)) x₀ ≠ 0 := by
    show η x₀ * smoothPos (Real.sqrt (g.inner x₀ (S x₀) (S x₀) + (ρ / 2) ^ 2) -
      (B / C * (T - u x₀) + (ρ / 2 + ρ / 2))) ^ 2 * Real.exp (-f x₀) ≠ 0
    rw [η.eq_one, one_mul]
    exact (mul_pos (pow_pos (smoothPos_pos (sub_pos.mpr (lt_of_not_ge hcon))) 2)
      (Real.exp_pos _)).ne'
  have : (dvol g).IsOpenPosMeasure := riemannianVolumeMeasure_isOpenPosMeasure g
  have hlt := (integral_pos_iff_support_of_nonneg hQ0 hQi).mpr
    (hQc.isOpen_support.measure_pos _ ⟨x₀, hpos⟩)
  linarith

/-- **The drift equation is solvable on the sublevels of every steady noncollapsed soliton.**
The solution is the smooth section of the zero-Dirichlet variational solution on a slightly
larger sublevel, cut off outside; the boundary estimate is the weak comparison with the linear
barrier. -/
theorem steady_sublevelDriftSolvable
    {g : SmoothRiemannianMetric (model 3) M} {f : C^∞⟮model 3, M; ℝ⟯} {κ : ℝ}
    (h : SteadyNoncollapsed3 g f κ) (p : M) (U : SmoothVectorField M) :
    SublevelDriftSolvable g f p U := by
  obtain ⟨C, hC, hid⟩ := hamilton_constant_positive h
  have hLu : ∀ x, weightedLaplacian g f (shiftedPotential f p) x = C :=
    shiftedPotential_weighted_laplacian h.steady hid p
  have hPoin : ∀ ψ : C^∞⟮model 3, M; ℝ⟯, HasCompactSupport (ψ : M → ℝ) →
      C * (∫ x, ψ x ^ 2 * Real.exp (-f x) ∂(dvol g)) ≤
        4 * ∫ x, g.inner x (gradFun g ψ x) (gradFun g ψ x) * Real.exp (-f x) ∂(dvol g) := by
    intro ψ hψ
    refine scalar_poincare_of_potential g f (paperPotential f) hC.le ?_ ?_ ψ hψ
    · intro x
      have hp := shiftedPotential_weighted_laplacian h.steady hid x x
      simpa only [shiftedPotential, weightedLaplacian_add, weightedLaplacian_const, add_zero]
        using hp
    · intro x
      rw [paperPotential_gradient]
      simp only [map_neg, neg_apply, neg_neg]
      linarith [hid x, steady_scalar_positive h x]
  refine ⟨1, zero_le_one, 1, fun R hR => ?_⟩
  -- a bound of the source on a larger sublevel
  have hc : Continuous (fun x => Real.sqrt (g.inner x (vectorDriftField g f U x)
      (vectorDriftField g f U x))) :=
    Real.continuous_sqrt.comp
      (Metric.contMDiff_metric_inner g (vectorDriftField g f U) (vectorDriftField g f U)).continuous
  obtain ⟨D, hD⟩ := (shiftedPotential_sublevel_compact h p (R + 1)).exists_bound_of_continuousOn
    hc.continuousOn
  have hB : 0 ≤ max D 0 := le_max_right _ _
  have hsource : ∀ x, shiftedPotential f p x ≤ R + 1 →
      g.inner x (vectorDrift g f U x) (vectorDrift g f U x) ≤ max D 0 ^ 2 := by
    intro x hx
    have hd := hD x hx
    simp only [Real.norm_eq_abs, vectorDriftField_apply] at hd
    have hle : Real.sqrt (g.inner x (vectorDrift g f U x) (vectorDrift g f U x)) ≤ max D 0 :=
      ((le_abs_self _).trans hd).trans (le_max_left _ _)
    have hsq := Real.sq_sqrt (metric_inner_self_nonneg g x (vectorDrift g f U x))
    rw [← hsq]
    exact pow_le_pow_left₀ (Real.sqrt_nonneg _) hle 2
  have hA : 0 ≤ max D 0 / C := div_nonneg hB hC.le
  have hden : 0 < max D 0 / C + 1 := by linarith
  have hδ : 0 < 1 / (max D 0 / C + 1) := one_div_pos.mpr hden
  have hδ1 : 1 / (max D 0 / C + 1) ≤ 1 := by
    apply (div_le_iff₀ hden).mpr
    linarith
  have hRT : R < R + 1 / (max D 0 / C + 1) := by linarith
  have hT : R + 1 / (max D 0 / C + 1) ≤ R + 1 := by linarith
  have hopen : IsOpen {x | shiftedPotential f p x < R + 1 / (max D 0 / C + 1)} :=
    isOpen_lt (shiftedPotential f p).contMDiff.continuous continuous_const
  -- the variational solution and its smooth section
  obtain ⟨Vd, hweak, Wseq, hsupp, hconv, -⟩ :=
    steady_sublevel_dirichlet_energy_solution h p U (R + 1 / (max D 0 / C + 1))
  obtain ⟨W, hWsmooth, hWdrift, hWloc⟩ := variational_solution_smooth_section h hopen U
    (Vd : VectorEnergySpace g f) hweak Wseq hconv
  have hbar : ∀ x, shiftedPotential f p x < R + 1 / (max D 0 / C + 1) →
      Real.sqrt (g.inner x (W x) (W x)) ≤
        max D 0 / C * (R + 1 / (max D 0 / C + 1) - shiftedPotential f p x) := by
    intro x hx
    obtain ⟨S, O, hOo, hxO, hOD, hWS, hmass⟩ := hWloc x hx
    rw [hWS x hxO]
    exact weak_dirichlet_comparison g f (shiftedPotential f p) hC hC hB hLu hPoin U
      (fun y hy => hsource y (hy.le.trans hT)) (Vd : VectorEnergySpace g f) hweak Wseq hsupp
      hconv S hOo hOD hmass hxO
  obtain ⟨Vf, hVf, hVW⟩ := extend_sublevel_drift_solution g f (shiftedPotential f p) hRT W
    hWsmooth (vectorDrift g f U) hWdrift
  refine ⟨Vf, hVf, 0, fun x hx => ?_⟩
  simp only [zero_smul, sub_zero, one_mul]
  change Real.sqrt (g.inner x (Vf x) (Vf x)) ≤ R ^ (15 / 32 : ℝ)
  rw [hVW x hx.le]
  have hbx := hbar x (by rw [hx]; exact hRT)
  rw [hx] at hbx
  have heq : (max D 0 / C + 1) * (1 / (max D 0 / C + 1)) = 1 := mul_one_div_cancel hden.ne'
  have hbr : Real.sqrt (g.inner x (W x) (W x)) ≤ 1 := by
    have hsimp : R + 1 / (max D 0 / C + 1) - R = 1 / (max D 0 / C + 1) := by ring
    rw [hsimp] at hbx
    nlinarith
  exact hbr.trans (Real.one_le_rpow hR (by norm_num))

/-- **The global corrector on a steady noncollapsed soliton, with no analytic hypothesis left.**
For every smooth field `U` whose drift decays like `u^(-9/16)` there is a smooth field `V`
with the same drift on the whole manifold and `|V| ≤ K u^(15/32)`. -/
theorem steady_global_corrector_unconditional
    {g : SmoothRiemannianMetric (model 3) M} {f : C^∞⟮model 3, M; ℝ⟯} {κ : ℝ}
    (h : SteadyNoncollapsed3 g f κ) :
    ∃ p₀ : M, (∀ x : M, 1 ≤ shiftedPotential f p₀ x) ∧
      ∀ (U : SmoothVectorField M) (B : ℝ), 0 ≤ B →
        (∀ x : M, Real.sqrt (g.inner x (vectorDrift g f U x) (vectorDrift g f U x)) ≤
          B * (shiftedPotential f p₀ x) ^ (-(9 / 16 : ℝ))) →
        ∃ (V : SmoothVectorField M) (K : ℝ),
          (∀ x : M, vectorDrift g f V x = vectorDrift g f U x) ∧
          ∀ x : M, metricFieldNorm g V x ≤ K * (shiftedPotential f p₀ x) ^ (15 / 32 : ℝ) := by
  obtain ⟨p₀, hu, H⟩ := steady_global_corrector_of_sublevel_solvable h
  exact ⟨p₀, hu, fun U B hB hQ => H U B hB hQ (steady_sublevelDriftSolvable h p₀ U)⟩

end BryantVerification.VectorTransport
