import BryantSymmetry.VectorEnergyPointwise
import BryantSymmetry.VectorEnergyAmplitude
import BryantSymmetry.BasisMetricMatrix

/-! Uniform chart bounds for the value and ordinary derivatives, with one scalar
majorant that already has a globally controlled L2 norm. -/
noncomputable section
set_option autoImplicit false
set_option backward.isDefEq.respectTransparency false
open Bundle Manifold Set Filter MeasureTheory
open scoped Manifold ContDiff Topology BigOperators

namespace BryantVerification.VectorTransport
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Connection
open DifferentialGeometry.Geometry.Curvature DifferentialGeometry.Geometry.Operator
open DifferentialGeometry.Tensor.Coordinates
open DifferentialGeometry.Integral.Measure
open BryantVerification.UpstreamAdapter BryantVerification.Symmetry BryantVerification.Killing
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace
set_option maxHeartbeats 600000

variable {M : Type*} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M]
local notation "Base" => Model 3
local notation "d" => Module.finrank ℝ Base
local notation "V" => EuclideanSpace ℝ (Fin d)
private local instance : NeZero d := ⟨by simp [Model]⟩
private local instance : IsBoundedSMul ℝ (Base →L[ℝ] Base →L[ℝ] Base) :=
  NormedSpace.toIsBoundedSMul (𝕜 := ℝ) («E» := Base →L[ℝ] Base →L[ℝ] Base)
private local instance : SeminormedAddGroup (Base →L[ℝ] Base →L[ℝ] Base) :=
  @SeminormedAddCommGroup.toSeminormedAddGroup _
    (inferInstance : SeminormedAddCommGroup (Base →L[ℝ] Base →L[ℝ] Base))

omit [T2Space M] in
theorem energy_localMetricMatrix_smoothAt (g : SmoothRiemannianMetric (model 3) M) (α : M)
    (l k : Fin 3) {y : Base} (hy : y ∈ (extChartAt (model 3) α).target) :
    ContDiffAt ℝ ∞ (fun y => localMetricMatrix g α y l k) y := by
  have hopen : IsOpen (extChartAt (model 3) α).target := isOpen_extChartAt_target (I := model 3) α
  have hM : (fun y => localMetricMatrix g α y l k) = fun y =>
      ∑ j, (∑ i, basisCoordinates i l * chartGramOnE (I := model 3) g α i j y) *
        basisCoordinates j k := by
    funext y
    rw [localMetricMatrix_native]
    simp only [Matrix.mul_apply, Matrix.transpose_apply]
    rfl
  rw [hM]
  exact ContDiffAt.sum fun j _ => (ContDiffAt.sum fun i _ => contDiffAt_const.mul
    ((chartGramOnE_contDiffOn (I := model 3) g α i j).contDiffAt (hopen.mem_nhds hy))).mul
    contDiffAt_const

def energyChartComponent (α : M) (W : SmoothVectorField M) (k : Fin 3) (z : V) : ℝ :=
  localVectorCoordinates α W ((toEuclidean (E := Base)).symm z) k

omit [T2Space M] in
theorem energyChartComponent_smooth (α : M) (W : SmoothVectorField M) (k : Fin 3) :
    ContDiffOn ℝ ∞ (energyChartComponent α W k)
      (toEuclidean (E := Base) '' (extChartAt (model 3) α).target) := by
  intro z hz
  obtain ⟨y, hy, rfl⟩ := hz
  have hy' : (toEuclidean (E := Base)).symm (toEuclidean y) ∈
      (extChartAt (model 3) α).target := by simpa using hy
  exact (((contDiffAt_pi.mp (localVectorCoordinates_smoothAt α W W.contMDiff hy')) k).comp _
    (toEuclidean (E := Base)).symm.contDiff.contDiffAt).contDiffWithinAt

omit [T2Space M] in
theorem energyChartComponent_fderiv (α : M) (W : SmoothVectorField M) (k : Fin 3)
    {z : V} (hz : z ∈ toEuclidean (E := Base) '' (extChartAt (model 3) α).target) (v : V) :
    fderiv ℝ (energyChartComponent α W k) z v =
      (fderiv ℝ (localVectorCoordinates α W) ((toEuclidean (E := Base)).symm z)
        ((toEuclidean (E := Base)).symm v)) k := by
  have hy : (toEuclidean (E := Base)).symm z ∈ (extChartAt (model 3) α).target := by
    obtain ⟨y, hy, rfl⟩ := hz
    simpa using hy
  have hw := (localVectorCoordinates_smoothAt α W W.contMDiff hy).differentiableAt
    (by simp)
  change fderiv ℝ ((fun y : Base => localVectorCoordinates α W y k) ∘
    (toEuclidean (E := Base)).symm) z v = _
  rw [fderiv_comp _ (differentiableAt_pi.mp hw k)
    (toEuclidean (E := Base)).symm.differentiableAt]
  rw [fderiv_apply hw k]
  simp only [ContinuousLinearEquiv.fderiv, ContinuousLinearMap.comp_apply,
    ContinuousLinearMap.proj_apply, ContinuousLinearEquiv.coe_coe]

theorem exists_energy_chart_majorant (g : SmoothRiemannianMetric (model 3) M)
    (f : C^∞⟮model 3, M; ℝ⟯) (α : M) {Ω : Set V}
    (hc : IsCompact (closure Ω))
    (hs : closure Ω ⊆ toEuclidean (E := Base) '' (extChartAt (model 3) α).target) :
    ∃ B : ℝ, 0 ≤ B ∧ ∀ (W : SmoothVectorField M) (z : V), z ∈ Ω →
      (∀ k, |energyChartComponent α W k z| ≤ B * vectorEnergyAmplitude g f W
        ((extChartAt (model 3) α).symm ((toEuclidean (E := Base)).symm z))) ∧
      ∀ k j, |fderiv ℝ (energyChartComponent α W k) z (EuclideanSpace.single j 1)| ≤
        B * vectorEnergyAmplitude g f W
          ((extChartAt (model 3) α).symm ((toEuclidean (E := Base)).symm z)) := by
  let L := (toEuclidean (E := Base)).symm
  let D : Set Base := L '' closure Ω
  have hD : IsCompact D := hc.image L.continuous
  have hDs : D ⊆ (extChartAt (model 3) α).target := by
    rintro y ⟨z, hz, rfl⟩
    obtain ⟨y, hy, rfl⟩ := hs hz
    simpa [L] using hy
  have hG : ContinuousOn (fun y (i j : Fin 3) => localMetricMatrix g α y i j) D :=
    continuousOn_pi.mpr fun i => continuousOn_pi.mpr fun j => fun y hy =>
      (energy_localMetricMatrix_smoothAt g α i j (hDs hy)).continuousAt.continuousWithinAt
  have hI : ContinuousOn (fun y (i j : Fin 3) => (localMetricMatrix g α y)⁻¹ i j) D :=
    continuousOn_pi.mpr fun i => continuousOn_pi.mpr fun j => fun y hy =>
      (local_inverseMetric_smoothAt g α (hDs hy) i j).continuousAt.continuousWithinAt
  have hΓ : ContinuousOn (localConnectionForm g α) D := fun y hy =>
    (localConnectionForm_smoothAt g α (hDs hy)).continuousAt.continuousWithinAt
  have hF : ContinuousOn (fun y => Real.exp (f ((extChartAt (model 3) α).symm y))) D :=
    (Real.continuous_exp.comp f.contMDiff.continuous).continuousOn.comp
      ((continuousOn_extChartAt_symm (I := model 3) α).mono hDs) (fun _ _ => mem_univ _)
  obtain ⟨A₁, h₁⟩ := hD.exists_bound_of_continuousOn hG
  obtain ⟨A₂, h₂⟩ := hD.exists_bound_of_continuousOn hI
  obtain ⟨A₃, h₃⟩ := hD.bddAbove_image hΓ.norm
  obtain ⟨A₄, h₄⟩ := hD.exists_bound_of_continuousOn hF
  let A := |A₁| + |A₂| + |A₃| + 1
  let H := |A₄| + 1
  have hA : 0 < A := by dsimp [A]; positivity
  have hH : 0 < H := by dsimp [H]; positivity
  let T := ‖L.toContinuousLinearMap‖
  let C := (9 * A + 162 * A ^ 2 * T ^ 2 + 18 * A ^ 3 * T ^ 2) * H
  have hC : 0 ≤ C := by dsimp [C]; positivity
  refine ⟨Real.sqrt C, Real.sqrt_nonneg _, fun W z hz => ?_⟩
  have hzD : L z ∈ D := ⟨z, subset_closure hz, rfl⟩
  have hy := hDs hzD
  have hg (i j : Fin 3) : |localMetricMatrix g α (L z) i j| ≤ A := by
    have hb := (norm_le_pi_norm (fun j : Fin 3 => localMetricMatrix g α (L z) i j) j).trans
      ((norm_le_pi_norm (fun i j : Fin 3 => localMetricMatrix g α (L z) i j) i).trans (h₁ _ hzD))
    rw [Real.norm_eq_abs] at hb
    dsimp [A]
    linarith [le_abs_self A₁, abs_nonneg A₂, abs_nonneg A₃]
  have hi (i j : Fin 3) : |(localMetricMatrix g α (L z))⁻¹ i j| ≤ A := by
    have hb := (norm_le_pi_norm (fun j : Fin 3 => (localMetricMatrix g α (L z))⁻¹ i j) j).trans
      ((norm_le_pi_norm (fun i j : Fin 3 => (localMetricMatrix g α (L z))⁻¹ i j) i).trans (h₂ _ hzD))
    rw [Real.norm_eq_abs] at hb
    dsimp [A]
    linarith [le_abs_self A₂, abs_nonneg A₁, abs_nonneg A₃]
  have hΓb : ‖localConnectionForm g α (L z)‖ ≤ A := by
    have hb := h₃ ⟨L z, hzD, rfl⟩
    dsimp [A]
    linarith [le_abs_self A₃, abs_nonneg A₁, abs_nonneg A₂]
  let x := (extChartAt (model 3) α).symm (L z)
  let N := g.inner x (W x) (W x)
  let Q := frobeniusSqGradVector g W x
  let a := vectorEnergyAmplitude g f W x
  have hN : 0 ≤ N := metric_inner_self_nonneg g x _
  have hQ : 0 ≤ Q := Finset.sum_nonneg fun _ _ => metric_inner_self_nonneg g x _
  have ha : 0 ≤ a := Real.sqrt_nonneg _
  have he : N + Q = Real.exp (f x) * a ^ 2 := by
    change N + Q = Real.exp (f x) * Real.sqrt ((N + Q) * Real.exp (-f x)) ^ 2
    rw [Real.sq_sqrt (mul_nonneg (add_nonneg hN hQ) (Real.exp_pos _).le)]
    change N + Q = Real.exp (f x) * ((N + Q) * Real.exp (-f x))
    rw [← mul_left_comm, ← Real.exp_add, add_neg_cancel, Real.exp_zero, mul_one]
  have heH : N + Q ≤ H * a ^ 2 := by
    rw [he]
    apply mul_le_mul_of_nonneg_right _ (sq_nonneg a)
    have hb := h₄ _ hzD
    rw [Real.norm_eq_abs, abs_of_pos (Real.exp_pos _)] at hb
    dsimp [H]
    exact hb.trans (by linarith [le_abs_self A₄])
  have hval (k : Fin 3) : |energyChartComponent α W k z| ≤ Real.sqrt C * a := by
    have hb := localVectorCoordinates_norm_sq_le g α W hy hA hg hi
    have hk := norm_le_pi_norm (localVectorCoordinates α W (L z)) k
    rw [Real.norm_eq_abs] at hk
    have hks := (sq_le_sq₀ (abs_nonneg _) (norm_nonneg _)).mpr hk
    have hsum : 9 * A * N ≤ C * a ^ 2 := by
      calc
        _ ≤ 9 * A * (N + Q) := mul_le_mul_of_nonneg_left (le_add_of_nonneg_right hQ) (by positivity)
        _ ≤ 9 * A * (H * a ^ 2) := mul_le_mul_of_nonneg_left heH (by positivity)
        _ ≤ C * a ^ 2 := by
          dsimp only [C]
          have hplus : 0 ≤ (162 * A ^ 2 * T ^ 2 + 18 * A ^ 3 * T ^ 2) * H * a ^ 2 := by positivity
          linarith only [hplus]
    change ‖localVectorCoordinates α W (L z)‖ ^ 2 ≤ 9 * A * N at hb
    apply le_of_sq_le_sq _ (mul_nonneg (Real.sqrt_nonneg _) ha)
    rw [mul_pow, Real.sq_sqrt hC]
    exact hks.trans (hb.trans hsum)
  refine ⟨hval, fun k j => ?_⟩
  rw [energyChartComponent_fderiv α W k (hs (subset_closure hz))]
  let v := L (EuclideanSpace.single j 1)
  have hv : ‖v‖ ≤ T := by
    have hb := L.toContinuousLinearMap.le_opNorm (EuclideanSpace.single j (1 : ℝ))
    simpa [v, T] using hb
  have hvs : ‖v‖ ^ 2 ≤ T ^ 2 := (sq_le_sq₀ (norm_nonneg _) (by dsimp [T]; positivity)).mpr hv
  have hb := localVectorCoordinates_fderiv_sq_le g α W hy hA hg hi hΓb v
  have hk := norm_le_pi_norm (fderiv ℝ (localVectorCoordinates α W) (L z) v) k
  rw [Real.norm_eq_abs] at hk
  have hks := (sq_le_sq₀ (abs_nonneg _) (norm_nonneg _)).mpr hk
  have hs1 := mul_le_mul_of_nonneg_left hvs (by positivity : 0 ≤ 162 * A ^ 2 * Q)
  have hs2 := mul_le_mul_of_nonneg_left hvs (by positivity : 0 ≤ 18 * A ^ 3 * N)
  change ‖fderiv ℝ (localVectorCoordinates α W) (L z) v‖ ^ 2 ≤
    162 * A ^ 2 * ‖v‖ ^ 2 * Q + 18 * A ^ 3 * ‖v‖ ^ 2 * N at hb
  have hbd : ‖fderiv ℝ (localVectorCoordinates α W) (L z) v‖ ^ 2 ≤
      (162 * A ^ 2 * T ^ 2 + 18 * A ^ 3 * T ^ 2) * (N + Q) := by
    have hs1' : 162 * A ^ 2 * ‖v‖ ^ 2 * Q ≤ 162 * A ^ 2 * T ^ 2 * Q := by nlinarith only [hs1]
    have hs2' : 18 * A ^ 3 * ‖v‖ ^ 2 * N ≤ 18 * A ^ 3 * T ^ 2 * N := by nlinarith only [hs2]
    apply hb.trans ((add_le_add hs1' hs2').trans _)
    have hc1 : 0 ≤ (162 * A ^ 2 * T ^ 2) * N := by positivity
    have hc2 : 0 ≤ (18 * A ^ 3 * T ^ 2) * Q := by positivity
    linarith only [hc1, hc2]
  have hfinal : ‖fderiv ℝ (localVectorCoordinates α W) (L z) v‖ ^ 2 ≤ C * a ^ 2 := by
    have hs3 := mul_le_mul_of_nonneg_left heH
      (by positivity : 0 ≤ 162 * A ^ 2 * T ^ 2 + 18 * A ^ 3 * T ^ 2)
    have hs4 : 0 ≤ 9 * A * H * a ^ 2 := by positivity
    dsimp only [C]
    linarith only [hbd, hs3, hs4]
  apply le_of_sq_le_sq _ (mul_nonneg (Real.sqrt_nonneg _) ha)
  rw [mul_pow, Real.sq_sqrt hC]
  exact hks.trans hfinal

end BryantVerification.VectorTransport
