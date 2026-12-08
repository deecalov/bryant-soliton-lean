import BryantSymmetry.CommonWindowSubsequence

/-! The components of the transported tensors in the level normalization.

The accepted sequence is normalized by the scalar curvature at the base points, the sequence
of Part 20 by the level: the parabolic scales are `R(y i)⁻¹` and `L i = r i/C`. With
`γ i = L i R(y i)` the tensor with the scale `R(y i)⁻¹` at the accepted time `γ i s` is
`γ i` times the tensor with the scale `L i` at the time `s` (`parabolicSolitonTensor_rescale`,
Part 32). When `γ i → c ≠ 0`, the `C^∞` convergence of the components in the accepted times
gives the convergence of the components in the level normalization, at the times `s` whose
images `c s` lie in the window:

* `timeScale c`: multiplication of the time coordinate of space-time by `c`;
  `stCoord_timeScale`, `continuous_timeScale`, `timeScale_time_mem` (for `c > 0` the times
  `(-T, 0)` correspond to the times `(-c T, 0)`), `timeScale_tendstoUniformlyOn`;
* **`cInf_tendsto_rescaled_time`**: for maps converging in `C^∞` on the compact subsets of an
  open set `U` to a smooth map and `γ k → c`, the derivatives of every order at the points
  `timeScale (γ k) z` converge to the derivatives of the limit at `timeScale c z`, uniformly
  for `z` in a compact set whose image under `timeScale c` lies in `U` (the library theorem
  on moving inputs);
* `cInf_tendsto_rescaled_value`: the same for the values multiplied by `(γ k)⁻¹`;
* `steadyNativeTensor_rescale`, `cghSupTensor_steadyNative_rescale`: the change of the
  parabolic scale for the tensors in the Euclidean charts and for the transported tensors;
* `levelComponent h p y co W H L m ab`: the component in a window of the transported tensor
  with the parabolic scales `L`;
* **`windowComponent_timeScale`**: the component of Part 35 at the time `γ s` is `γ` times
  the component in the level normalization at the time `s`;
* **`levelComponent_tendstoUniformlyOn`**: along a subsequence on which the components of a
  window converge in `C^∞`, with `L n R(y n) → c ≠ 0`, the components in the level
  normalization converge to `c⁻¹ v (timeScale c z)` uniformly on the compact sets of
  space-time whose images under `timeScale c` lie in the window. -/
noncomputable section
set_option autoImplicit false
open Bundle Manifold Set Filter
open scoped Manifold ContDiff Topology
universe u
namespace BryantVerification.TensorChart
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Connection
open DifferentialGeometry.Geometry.Curvature DifferentialGeometry.Geometry.Operator
open DifferentialGeometry.Geometry.Metric DifferentialGeometry.CheegerGromovCompactness
open DifferentialGeometry.Tensor0SBundle DifferentialGeometry.Tensor.RSTensor
open DifferentialGeometry.Tensor.Coordinates
open DifferentialGeometry.PDE.RicciFlow DifferentialGeometry.PDE.RicciFlow.Perelman.KappaSolutions
open DifferentialGeometry.PDE.RicciFlow.Perelman.CanonicalNeighborhood
open DifferentialGeometry.PDE.RicciFlow.Perelman.CanonicalNeighborhood.FiniteHorn
open DifferentialGeometry.PDE.RicciFlow.Surgery.Topology
open BryantVerification.UpstreamAdapter BryantVerification.Symmetry BryantVerification.EternalFlow
open BryantVerification.VectorTransport BryantVerification.Killing
open BryantVerification.ParabolicJets BryantVerification.ParabolicLp
open BryantVerification.CGHCoordinates
set_option maxHeartbeats 2400000
set_option backward.isDefEq.respectTransparency false
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace
local notation "E3" => EuclideanSpace ℝ (Fin 3)
local notation "ST3" => WithLp 2 (ℝ × E3)
local notation "J" => Fin 3 × Fin 3
attribute [local instance] PointedRiemannianManifold.topology PointedRiemannianManifold.charted
  PointedRiemannianManifold.smooth PointedRiemannianManifold.t2 PointedRiemannianManifold.sigmaCompact
attribute [local instance] PointedFlowData.topology PointedFlowData.charted
  PointedFlowData.smooth PointedFlowData.t2 PointedFlowData.sigmaCompact
attribute [local instance] sourceDomTop sourceDomCharted sourceDomSmooth sourceDomT2
  targetDomTop targetDomCharted targetDomSmooth targetDomT2

section Scale

/-- Multiplication of the time coordinate of space-time by a constant. -/
def timeScale (c : ℝ) (z : ST3) : ST3 := stCoord.symm (c * (stCoord z).1, (stCoord z).2)

theorem stCoord_timeScale (c : ℝ) (z : ST3) :
    stCoord (timeScale c z) = (c * (stCoord z).1, (stCoord z).2) :=
  stCoord.apply_symm_apply _

theorem continuous_timeScale (c : ℝ) : Continuous (timeScale c) :=
  stCoord.symm.continuous.comp
    ((continuous_const.mul (continuous_fst.comp stCoord.continuous)).prodMk
      (continuous_snd.comp stCoord.continuous))

/-- For a positive constant the times `(-T, 0)` correspond to the times `(-c T, 0)`. -/
theorem timeScale_time_mem {c : ℝ} (hc : 0 < c) (T : ℝ) (z : ST3) :
    (stCoord (timeScale c z)).1 ∈ Ioo (-(c*T)) (0:ℝ) ↔ (stCoord z).1 ∈ Ioo (-T) (0:ℝ) := by
  rw [stCoord_timeScale]
  constructor
  · rintro ⟨h1, h2⟩
    refine ⟨lt_of_mul_lt_mul_left ?_ hc.le, lt_of_mul_lt_mul_left ?_ hc.le⟩
    · rw [mul_neg]
      exact h1
    · rw [mul_zero]
      exact h2
  · rintro ⟨h1, h2⟩
    refine ⟨?_, mul_neg_of_pos_of_neg hc h2⟩
    have h3 := mul_lt_mul_of_pos_left h1 hc
    rw [mul_neg] at h3
    exact h3

theorem timeScale_sub (c c' : ℝ) (z : ST3) :
    timeScale c z - timeScale c' z = stCoord.symm ((c - c') * (stCoord z).1, 0) := by
  unfold timeScale
  rw [← map_sub]
  congr 1
  refine Prod.ext ?_ ?_
  · show c * (stCoord z).1 - c' * (stCoord z).1 = (c - c') * (stCoord z).1
    ring
  · show (stCoord z).2 - (stCoord z).2 = 0
    exact sub_self _

/-- The time scalings by a convergent sequence of constants converge uniformly on compact
sets. -/
theorem timeScale_tendstoUniformlyOn {γ : ℕ → ℝ} {c : ℝ} (hγ : Tendsto γ atTop (𝓝 c))
    {K : Set ST3} (hK : IsCompact K) :
    TendstoUniformlyOn (fun k => timeScale (γ k)) (timeScale c) atTop K := by
  rw [Metric.tendstoUniformlyOn_iff]
  intro ε hε
  obtain ⟨T, hT⟩ := hK.exists_bound_of_continuousOn (f := fun z : ST3 => (stCoord z).1)
    (continuous_fst.comp stCoord.continuous).continuousOn
  obtain ⟨L, hLdef⟩ : ∃ L : ℝ, L = ‖(stCoord.symm : ℝ × Model 3 →L[ℝ] ST3)‖ := ⟨_, rfl⟩
  have hL : 0 ≤ L := by
    rw [hLdef]
    exact norm_nonneg _
  have hT1 : 0 < |T| + 1 := by positivity
  have hpos : 0 < L*(|T|+1)+1 := by
    have := mul_nonneg hL hT1.le
    linarith
  obtain ⟨N, hN⟩ := Metric.tendsto_atTop.mp hγ (ε/(L*(|T|+1)+1)) (div_pos hε hpos)
  filter_upwards [eventually_ge_atTop N] with k hkN z hz
  have hk : |γ k - c| < ε/(L*(|T|+1)+1) := by
    have := hN k hkN
    rwa [Real.dist_eq] at this
  rw [dist_comm, dist_eq_norm, timeScale_sub]
  have h1 : ‖stCoord.symm (((γ k - c) * (stCoord z).1, (0 : Model 3)) : ℝ × Model 3)‖ ≤
      L * ‖(((γ k - c) * (stCoord z).1, (0 : Model 3)) : ℝ × Model 3)‖ := by
    rw [hLdef]
    exact (stCoord.symm : ℝ × Model 3 →L[ℝ] ST3).le_opNorm _
  have h2 : ‖(((γ k - c) * (stCoord z).1, (0 : Model 3)) : ℝ × Model 3)‖ =
      |γ k - c| * |(stCoord z).1| := by
    rw [Prod.norm_mk, norm_zero, max_eq_left (norm_nonneg _), Real.norm_eq_abs, abs_mul]
  have h3 : |(stCoord z).1| ≤ |T| + 1 := by
    have h4 := hT z hz
    rw [Real.norm_eq_abs] at h4
    linarith [le_abs_self T]
  refine lt_of_le_of_lt h1 ?_
  rw [h2]
  have h4 : L * (|γ k - c| * |(stCoord z).1|) ≤ L * (ε/(L*(|T|+1)+1) * (|T|+1)) :=
    mul_le_mul_of_nonneg_left
      (mul_le_mul hk.le h3 (abs_nonneg _) (div_pos hε hpos).le) hL
  refine lt_of_le_of_lt h4 ?_
  have h5 : L * (ε/(L*(|T|+1)+1) * (|T|+1)) = ε*(L*(|T|+1))/(L*(|T|+1)+1) := by ring
  rw [h5, div_lt_iff₀ hpos]
  nlinarith

/-- **Derivatives at rescaled times.** For maps converging in `C^∞` on the compact subsets of
an open set to a smooth map and constants `γ k → c`, the derivatives of every order at the
points with the time multiplied by `γ k` converge to the derivatives of the limit at the
points with the time multiplied by `c`, uniformly on compact sets. -/
theorem cInf_tendsto_rescaled_time {U : Set ST3} (hU : IsOpen U) {F : ℕ → ST3 → ℂ}
    {v : ST3 → ℂ} (hF : ∀ k, ContDiffOn ℝ ∞ (F k) U) (hv : ContDiffOn ℝ ∞ v U)
    (hconv : MapCInfConvergenceOnCompacts U F v) {γ : ℕ → ℝ} {c : ℝ}
    (hγ : Tendsto γ atTop (𝓝 c)) {K : Set ST3} (hK : IsCompact K)
    (hKU : ∀ z ∈ K, timeScale c z ∈ U) (j : ℕ) :
    TendstoUniformlyOn (fun k z => iteratedFDeriv ℝ j (F k) (timeScale (γ k) z))
      (fun z => iteratedFDeriv ℝ j v (timeScale c z)) atTop K := by
  have hKi : IsCompact (timeScale c '' K) := hK.image (continuous_timeScale c)
  obtain ⟨δ, hδ, hsub⟩ := hKi.exists_cthickening_subset_open hU (image_subset_iff.mpr hKU)
  have hB := timeScale_tendstoUniformlyOn hγ hK
  refine MapCInfConvergenceOnCompacts.tendstoUniformlyOn_iteratedFDeriv_comp_moving hU
    hKi.cthickening hsub hconv hF hv hB ?_
    (fun z hz => Metric.self_subset_cthickening _ ⟨z, hz, rfl⟩) j
  filter_upwards [(Metric.tendstoUniformlyOn_iff.mp hB) δ hδ] with k hk z hz
  refine Metric.thickening_subset_cthickening δ _
    (Metric.mem_thickening_iff.mpr ⟨timeScale c z, ⟨z, hz, rfl⟩, ?_⟩)
  rw [dist_comm]
  exact hk z hz

/-- **Values at rescaled times, with the factor of the rescaling.** -/
theorem cInf_tendsto_rescaled_value {U : Set ST3} (hU : IsOpen U) {F : ℕ → ST3 → ℂ}
    {v : ST3 → ℂ} (hF : ∀ k, ContDiffOn ℝ ∞ (F k) U) (hv : ContDiffOn ℝ ∞ v U)
    (hconv : MapCInfConvergenceOnCompacts U F v) {γ : ℕ → ℝ} {c : ℝ}
    (hγ : Tendsto γ atTop (𝓝 c)) (hc : c ≠ 0) {K : Set ST3} (hK : IsCompact K)
    (hKU : ∀ z ∈ K, timeScale c z ∈ U) :
    TendstoUniformlyOn (fun k z => (γ k)⁻¹ • F k (timeScale (γ k) z))
      (fun z => c⁻¹ • v (timeScale c z)) atTop K := by
  have h0 := cInf_tendsto_rescaled_time hU hF hv hconv hγ hK hKU 0
  have hval : TendstoUniformlyOn (fun k z => F k (timeScale (γ k) z))
      (fun z => v (timeScale c z)) atTop K := by
    have hu : UniformContinuous
        (fun m : ContinuousMultilinearMap ℝ (fun _ : Fin 0 => ST3) ℂ => m 0) :=
      (ContinuousMultilinearMap.apply ℝ (fun _ : Fin 0 => ST3) ℂ 0).uniformContinuous
    have h1 := hu.comp_tendstoUniformlyOn h0
    simpa only [Function.comp_def, iteratedFDeriv_zero_apply] using h1
  obtain ⟨Bv, hBv⟩ := hK.exists_bound_of_continuousOn (f := fun z => v (timeScale c z))
    (hv.continuousOn.comp (continuous_timeScale c).continuousOn hKU)
  have ha : Tendsto (fun k => (γ k)⁻¹) atTop (𝓝 c⁻¹) := hγ.inv₀ hc
  rw [Metric.tendstoUniformlyOn_iff] at hval ⊢
  intro ε hε
  have hBpos : 0 < |Bv| + 1 := by positivity
  have hapos : 0 < |c⁻¹| + 1 := by positivity
  obtain ⟨N, hN⟩ := Metric.tendsto_atTop.mp ha (min 1 (ε/(2*(|Bv|+1))))
    (lt_min one_pos (by positivity))
  filter_upwards [hval (ε/(2*(|c⁻¹|+1))) (by positivity), eventually_ge_atTop N]
    with k hk hkN z hz
  have hd := hN k hkN
  rw [Real.dist_eq] at hd
  have hd1 : |(γ k)⁻¹ - c⁻¹| < 1 := hd.trans_le (min_le_left _ _)
  have hd2 : |(γ k)⁻¹ - c⁻¹| < ε/(2*(|Bv|+1)) := hd.trans_le (min_le_right _ _)
  have hak : |(γ k)⁻¹| ≤ |c⁻¹| + 1 := by
    have h1 := abs_sub_abs_le_abs_sub (γ k)⁻¹ c⁻¹
    linarith
  have hkz := hk z hz
  rw [dist_eq_norm] at hkz ⊢
  have hsplit : c⁻¹ • v (timeScale c z) - (γ k)⁻¹ • F k (timeScale (γ k) z) =
      (γ k)⁻¹ • (v (timeScale c z) - F k (timeScale (γ k) z)) +
        (c⁻¹ - (γ k)⁻¹) • v (timeScale c z) := by
    rw [smul_sub, sub_smul]
    abel
  rw [hsplit]
  refine lt_of_le_of_lt (norm_add_le _ _) ?_
  rw [norm_smul, norm_smul, Real.norm_eq_abs, Real.norm_eq_abs, abs_sub_comm c⁻¹]
  have hB' : ‖v (timeScale c z)‖ ≤ |Bv| := (hBv z hz).trans (le_abs_self _)
  have e1 : |(γ k)⁻¹| * ‖v (timeScale c z) - F k (timeScale (γ k) z)‖ ≤
      (|c⁻¹|+1) * (ε/(2*(|c⁻¹|+1))) :=
    mul_le_mul hak hkz.le (norm_nonneg _) hapos.le
  have e2 : |(γ k)⁻¹ - c⁻¹| * ‖v (timeScale c z)‖ ≤ ε/(2*(|Bv|+1)) * |Bv| :=
    mul_le_mul hd2.le hB' (norm_nonneg _) (by positivity)
  have e3 : (|c⁻¹|+1) * (ε/(2*(|c⁻¹|+1))) = ε/2 := by field_simp
  have e4 : ε/(2*(|Bv|+1)) * |Bv| < ε/2 := by
    have h5 : ε/(2*(|Bv|+1)) * (|Bv|+1) = ε/2 := by field_simp
    have h6 : ε/(2*(|Bv|+1)) * |Bv| < ε/(2*(|Bv|+1)) * (|Bv|+1) :=
      mul_lt_mul_of_pos_left (lt_add_one _) (by positivity)
    linarith
  linarith

end Scale

variable {M : Type u} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M] [SigmaCompactSpace M]
  {g : SmoothRiemannianMetric (model 3) M} {f : C^∞⟮model 3,M;ℝ⟯} {κ : ℝ}

section Native
attribute [local instance] r17ThreeCharted r17Three_isManifold r17ThreeTangentT2

/-- **Change of the parabolic scale of the soliton tensor in the Euclidean charts.** -/
theorem steadyNativeTensor_rescale (h : SteadyNoncollapsed3 g f κ)
    (H : Tensor0SField (I := model 3) (M := M) (n := ∞) 2) {L ρ : ℝ} (hL : L ≠ 0) (hρ : ρ ≠ 0)
    (s : ℝ) (x : M) (v w : TangentSpace I3 x) :
    steadyNativeTensor h ρ⁻¹ H (L*ρ*s) x (vec2 v w) =
      L*ρ * steadyNativeTensor h L H s x (vec2 v w) := by
  have h1 := parabolicSolitonTensor_rescale (tensorSequenceFlow h) hL (mul_ne_zero hL hρ) H s
  have h2 : L/(L*ρ) = ρ⁻¹ := by field_simp
  rw [h2] at h1
  unfold steadyNativeTensor
  rw [h1, pullbackTensorCross_pair, pullbackTensorCross_pair]
  rfl

end Native

section CGH
attribute [local instance] cghSupCharted cghSup_isManifold
variable (h : SteadyNoncollapsed3 g f κ) (p : M) (y : ℕ → M)
  {P : PointedRiemannianManifold.{u,0,0} I3} {phi : ℕ → ℕ}
  {Phi : PointedCGHMaps (steadyNormalizedSeq h p y) P phi} {R₀ : SmoothRiemannianMetric I3 P.M}
  {bf : BumpFamily Phi} {hsrc : SourceIsSigmaCompact Phi} {htgt : TargetIsSigmaCompact Phi}
  (co : HalfLineMetricConvergenceData Phi R₀ bf hsrc htgt) {lo : ℝ}

/-- **Change of the parabolic scale of the transported soliton tensors.** -/
theorem cghSupTensor_steadyNative_rescale (k : ℕ)
    (H : Tensor0SField (I := model 3) (M := M) (n := ∞) 2) {L ρ : ℝ} (hL : L ≠ 0) (hρ : ρ ≠ 0)
    (s : ℝ) (z : SourceDomain Phi k) (v w : TangentSpace (model 3) z) :
    cghSupTensor Phi k (steadyNativeTensor (M := M) h ρ⁻¹ H (L*ρ*s)) z (vec2 v w) =
      L*ρ * cghSupTensor Phi k (steadyNativeTensor (M := M) h L H s) z (vec2 v w) := by
  rw [cghSupTensor_apply, cghSupTensor_apply]
  exact steadyNativeTensor_rescale (M := M) h H hL hρ s _ _ _

/-- The component in a window of the transported tensor of the index `m` of the data with the
parabolic scales `L`: for `L i = r i/C` this is the normalization by the level. -/
def levelComponent (W : CGHTensorWindow co lo)
    (H : ℕ → Tensor0SField (I := model 3) (M := M) (n := ∞) 2) (L : ℕ → ℝ) (m : ℕ) (ab : J) :
    ST3 → ℂ :=
  tensorComponent (W.window.centre Phi bf (m - W.N))
    (fun s => cghSupTensor Phi (co.φ (W.N + (m - W.N)))
      (steadyNativeTensor (M := M) h (L (phi (co.φ (W.N + (m - W.N)))))
        (H (phi (co.φ (W.N + (m - W.N))))) s)) ab

/-- **The component at the time multiplied by the ratio of the normalizations is the ratio
times the component in the level normalization.** -/
theorem windowComponent_timeScale (W : CGHTensorWindow co lo)
    (H : ℕ → Tensor0SField (I := model 3) (M := M) (n := ∞) 2) (L : ℕ → ℝ)
    (hL : ∀ i, L i ≠ 0) (m : ℕ) (ab : J) (z : ST3) :
    windowComponent h p y co W H m ab
        (timeScale (L (phi (co.φ (W.N + (m - W.N)))) *
          metricScalarAt g (y (phi (co.φ (W.N + (m - W.N)))))) z) =
      (L (phi (co.φ (W.N + (m - W.N)))) *
          metricScalarAt g (y (phi (co.φ (W.N + (m - W.N)))))) •
        levelComponent h p y co W H L m ab z := by
  have hρ : metricScalarAt g (y (phi (co.φ (W.N + (m - W.N))))) ≠ 0 :=
    (steady_scalar_positive h _).ne'
  have hT := cghSupTensor_steadyNative_rescale h p y (Phi := Phi) (co.φ (W.N + (m - W.N)))
    (H (phi (co.φ (W.N + (m - W.N))))) (hL (phi (co.φ (W.N + (m - W.N))))) hρ
  unfold windowComponent levelComponent tensorComponent lift
  rw [stCoord_timeScale]
  dsimp only
  rw [chartMatrix_eq_vec2, chartMatrix_eq_vec2]
  unfold cghWindowTensor
  rw [hT, Complex.real_smul, Complex.ofReal_mul]

/-- **Convergence of the components in the level normalization.** Along a subsequence on
which the components of a window converge in `C^∞` on compact sets, with the ratios of the
normalizations tending to `c ≠ 0`, the components with the parabolic scales `L` converge to
`c⁻¹ v (timeScale c z)`, uniformly on the compact sets of space-time whose images under
`timeScale c` lie in the window. -/
theorem levelComponent_tendstoUniformlyOn (hphi : StrictMono phi) (W : CGHTensorWindow co lo)
    (H : ℕ → Tensor0SField (I := model 3) (M := M) (n := ∞) 2) (L : ℕ → ℝ)
    (hL : ∀ i, L i ≠ 0) {c : ℝ} (hc : c ≠ 0)
    (hratio : Tendsto (fun n => L n*metricScalarAt g (y n)) atTop (𝓝 c))
    {s : ℕ → ℕ} (hs : StrictMono s) (ab : J) {v : ST3 → ℂ} (hv : ContDiffOn ℝ ∞ v W.U)
    (hconv : MapCInfConvergenceOnCompacts W.U
      (fun k => windowComponent h p y co W H (s k) ab) v)
    {K : Set ST3} (hK : IsCompact K) (hKU : ∀ z ∈ K, timeScale c z ∈ W.U) :
    TendstoUniformlyOn (fun k => levelComponent h p y co W H L (s k) ab)
      (fun z => c⁻¹ • v (timeScale c z)) atTop K := by
  have hidx : Tendsto (fun k => phi (co.φ (W.N + (s k - W.N)))) atTop atTop := by
    refine tendsto_atTop_mono (fun k => ?_) tendsto_id
    have h1 : k ≤ s k := hs.id_le k
    have h2 : W.N + (s k - W.N) ≤ co.φ (W.N + (s k - W.N)) := co.strictMono.id_le _
    have h3 : co.φ (W.N + (s k - W.N)) ≤ phi (co.φ (W.N + (s k - W.N))) := hphi.id_le _
    show k ≤ phi (co.φ (W.N + (s k - W.N)))
    omega
  have hγ : Tendsto (fun k => L (phi (co.φ (W.N + (s k - W.N)))) *
      metricScalarAt g (y (phi (co.φ (W.N + (s k - W.N)))))) atTop (𝓝 c) := hratio.comp hidx
  have hmain := cInf_tendsto_rescaled_value W.isOpen
    (fun k => windowComponent_contDiffOn h p y co W H (s k) ab) hv hconv hγ hc hK hKU
  refine hmain.congr (Eventually.of_forall fun k z _ => ?_)
  show (L (phi (co.φ (W.N + (s k - W.N)))) *
      metricScalarAt g (y (phi (co.φ (W.N + (s k - W.N))))))⁻¹ •
      windowComponent h p y co W H (s k) ab
        (timeScale (L (phi (co.φ (W.N + (s k - W.N)))) *
          metricScalarAt g (y (phi (co.φ (W.N + (s k - W.N)))))) z) =
    levelComponent h p y co W H L (s k) ab z
  rw [windowComponent_timeScale h p y co W H L hL (s k) ab z, smul_smul,
    inv_mul_cancel₀ (mul_ne_zero (hL _) (steady_scalar_positive h _).ne'), one_smul]

end CGH

end BryantVerification.TensorChart
