import BryantSymmetry.CGHChartJets

/-! The coefficients of the coordinate heat system through the chart jets.

On the chart target the inverse metric is a fixed sandwich of the inverse Gram entries by the
basis columns, the connection form a fixed linear combination of the Christoffel symbols, and
the Ricci endomorphism a fixed bilinear expression in the inverse Gram entries and the Ricci
tensor. So the geometric jets (the inverse metric with two spatial derivatives, the connection
form with one, the Ricci endomorphism) are a fixed continuous function of the chart jets.

The data of the weak heat identity, where all derivatives sit on the coefficients and the test
function, are fixed continuous expressions in the geometric jets at the chart point and the
spatial two-jet of the test function: this is the product rule in space-time together with
the passage from space-time derivatives to spatial derivatives at fixed time. -/
noncomputable section
set_option autoImplicit false
open Bundle Manifold Set Filter
open scoped Manifold ContDiff Topology
namespace BryantVerification.CGHCoordinates
open DifferentialGeometry DifferentialGeometry.Geometry.Connection DifferentialGeometry.Geometry.Curvature
open DifferentialGeometry.Geometry.Operator DifferentialGeometry.Tensor.Coordinates
open BryantVerification.UpstreamAdapter BryantVerification.VectorTransport BryantVerification.ParabolicLp
set_option maxHeartbeats 1600000
set_option synthInstance.maxHeartbeats 200000
set_option backward.isDefEq.respectTransparency false
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace
local notation "E" => Model 3
local notation "Idx" => Fin (Module.finrank ℝ E)
local notation "E3" => EuclideanSpace ℝ (Fin 3)
local notation "ST" => WithLp 2 (ℝ × E3)
private local instance : IsBoundedSMul ℝ (E →L[ℝ] E →L[ℝ] E) :=
  NormedSpace.toIsBoundedSMul (𝕜 := ℝ) («E» := E →L[ℝ] E →L[ℝ] E)

section Calculus
variable {X : Type*} [NormedAddCommGroup X] [NormedSpace ℝ X]

/-- The product rule in one direction. -/
theorem fderiv_mul_apply {f g : X → ℝ} {z : X} (hf : DifferentiableAt ℝ f z)
    (hg : DifferentiableAt ℝ g z) (v : X) :
    fderiv ℝ (fun x => f x * g x) z v = fderiv ℝ f z v * g z + f z * fderiv ℝ g z v := by
  rw [fderiv_fun_mul hf hg]
  simp only [add_apply, smul_apply, smul_eq_mul]
  ring

/-- The product rule to second order, in two directions. -/
theorem fderiv_fderiv_mul_apply {f g : X → ℝ} {z : X} (hf : ContDiffAt ℝ 2 f z)
    (hg : ContDiffAt ℝ 2 g z) (v w : X) :
    fderiv ℝ (fun x => fderiv ℝ (fun x' => f x' * g x') x v) z w =
      fderiv ℝ (fun x => fderiv ℝ f x v) z w * g z + fderiv ℝ f z v * fderiv ℝ g z w +
        fderiv ℝ f z w * fderiv ℝ g z v + f z * fderiv ℝ (fun x => fderiv ℝ g x v) z w := by
  have hf1 : ∀ᶠ x in 𝓝 z, DifferentiableAt ℝ f x :=
    (hf.eventually (by norm_num)).mono fun x hx => hx.differentiableAt (by norm_num)
  have hg1 : ∀ᶠ x in 𝓝 z, DifferentiableAt ℝ g x :=
    (hg.eventually (by norm_num)).mono fun x hx => hx.differentiableAt (by norm_num)
  have heq : (fun x => fderiv ℝ (fun x' => f x' * g x') x v) =ᶠ[𝓝 z]
      fun x => fderiv ℝ f x v * g x + f x * fderiv ℝ g x v := by
    filter_upwards [hf1, hg1] with x hfx hgx
    exact fderiv_mul_apply hfx hgx v
  have hfz : DifferentiableAt ℝ f z := hf.differentiableAt (by norm_num)
  have hgz : DifferentiableAt ℝ g z := hg.differentiableAt (by norm_num)
  have hdf : DifferentiableAt ℝ (fun x => fderiv ℝ f x v) z :=
    ((hf.fderiv_right (m := 1) (by norm_num)).differentiableAt one_ne_zero).clm_apply
      (differentiableAt_const v)
  have hdg : DifferentiableAt ℝ (fun x => fderiv ℝ g x v) z :=
    ((hg.fderiv_right (m := 1) (by norm_num)).differentiableAt one_ne_zero).clm_apply
      (differentiableAt_const v)
  have h1 : DifferentiableAt ℝ (fun x => fderiv ℝ f x v * g x) z := hdf.mul hgz
  have h2 : DifferentiableAt ℝ (fun x => f x * fderiv ℝ g x v) z := hfz.mul hdg
  rw [heq.fderiv_eq, fderiv_fun_add h1 h2, add_apply, fderiv_mul_apply hdf hgz,
    fderiv_mul_apply hfz hdg]
  ring

/-- The derivative of a fixed component of a bilinear-map valued function. -/
theorem hasFDerivAt_bilin_component {Γ : X → E →L[ℝ] E →L[ℝ] E} {z : X}
    (hΓ : DifferentiableAt ℝ Γ z) (v w : E) (m : Fin 3) :
    HasFDerivAt (fun x => Γ x v w m)
      (((ContinuousLinearMap.proj m).comp ((ContinuousLinearMap.apply ℝ E w).comp
        (ContinuousLinearMap.apply ℝ (E →L[ℝ] E) v))).comp (fderiv ℝ Γ z)) z :=
  (hasFDerivAt_pi'.1 ((hΓ.hasFDerivAt.clm_apply (hasFDerivAt_const v z)).clm_apply
    (hasFDerivAt_const w z)) m).congr_fderiv (by ext u; simp)

/-- Explicit components of the first-order coefficient. -/
theorem canonicalConnectionFirst_apply_component (a : Matrix (Fin 3) (Fin 3) ℝ)
    (G : E →L[ℝ] E →L[ℝ] E) (i k l : Fin 3) :
    canonicalConnectionFirst a G i (localModelBasis l) k =
      (∑ j, a i j * G (localModelBasis j) (localModelBasis l) k +
        ∑ j, a i j * G (localModelBasis j) (localModelBasis l) k) -
      (∑ r, ∑ s, a r s * G (localModelBasis r) (localModelBasis s) i) * localModelBasis l k := by
  unfold canonicalConnectionFirst
  simp only [two_smul, sub_apply, add_apply, smul_apply, sum_apply, Pi.add_apply, Pi.sub_apply,
    Pi.smul_apply, Finset.sum_apply, ContinuousLinearMap.id_apply, smul_eq_mul]

/-- The derivative of the first-order coefficient is bilinear in the inverse metric and the
connection form. -/
theorem fderiv_canonicalConnectionFirst {A : X → Matrix (Fin 3) (Fin 3) ℝ}
    {Γ : X → E →L[ℝ] E →L[ℝ] E} {z : X} (hA : ∀ r s, DifferentiableAt ℝ (fun x => A x r s) z)
    (hΓ : DifferentiableAt ℝ Γ z) (i k l : Fin 3) (u : X) :
    fderiv ℝ (fun x => canonicalConnectionFirst (A x) (Γ x) i (localModelBasis l) k) z u =
      canonicalConnectionFirst (Matrix.of fun r s => fderiv ℝ (fun x => A x r s) z u) (Γ z) i
          (localModelBasis l) k +
        canonicalConnectionFirst (A z) (fderiv ℝ Γ z u) i (localModelBasis l) k := by
  simp only [canonicalConnectionFirst_apply_component, Matrix.of_apply]
  have hγ := fun (v w : E) (m : Fin 3) => hasFDerivAt_bilin_component hΓ v w m
  have hfun : HasFDerivAt (fun x =>
      (∑ j, A x i j * Γ x (localModelBasis j) (localModelBasis l) k +
        ∑ j, A x i j * Γ x (localModelBasis j) (localModelBasis l) k) -
      (∑ r, ∑ s, A x r s * Γ x (localModelBasis r) (localModelBasis s) i) *
        localModelBasis l k) _ z :=
    ((HasFDerivAt.fun_sum fun j _ => (hA i j).hasFDerivAt.fun_mul (hγ _ _ k)).fun_add
      (HasFDerivAt.fun_sum fun j _ => (hA i j).hasFDerivAt.fun_mul (hγ _ _ k))).fun_sub
      ((HasFDerivAt.fun_sum fun r _ => HasFDerivAt.fun_sum fun s _ =>
        (hA r s).hasFDerivAt.fun_mul (hγ _ _ i)).mul_const _)
  rw [hfun.fderiv]
  simp only [sub_apply, add_apply, sum_apply, smul_apply, smul_eq_mul,
    ContinuousLinearMap.comp_apply, ContinuousLinearMap.proj_apply,
    ContinuousLinearMap.apply_apply]
  simp only [Finset.sum_add_distrib, mul_add, Finset.mul_sum, Finset.sum_mul]
  simp only [mul_comm, mul_left_comm]
  ring

end Calculus

section Sandwich
variable {X : Type*} [NormedAddCommGroup X] [NormedSpace ℝ X]

/-- The fixed sandwich of inverse Gram entries by the basis columns. -/
def basisSandwich (Y : Idx → Idx → ℝ) (i j : Fin 3) : ℝ :=
  ∑ r, ∑ s, (basisColumns i r * basisColumns j s) * Y r s

theorem basisSandwich_eq (Y : Idx → Idx → ℝ) (i j : Fin 3) :
    (basisColumns * Matrix.of Y * basisColumns.transpose) i j = basisSandwich Y i j := by
  simp only [basisSandwich, Matrix.mul_apply, Matrix.of_apply, Matrix.transpose_apply,
    Finset.sum_mul]
  conv_lhs => rw [Finset.sum_comm]
  refine Finset.sum_congr rfl fun r _ => Finset.sum_congr rfl fun s _ => ?_
  ring

theorem hasFDerivAt_basisSandwich {Y : Idx → Idx → X → ℝ} {z : X}
    (hY : ∀ r s, DifferentiableAt ℝ (Y r s) z) (i j : Fin 3) :
    HasFDerivAt (fun x => basisSandwich (fun r s => Y r s x) i j)
      (∑ r, ∑ s, (basisColumns i r * basisColumns j s) • fderiv ℝ (Y r s) z) z := by
  unfold basisSandwich
  exact HasFDerivAt.fun_sum fun r _ => HasFDerivAt.fun_sum fun s _ =>
    (hY r s).hasFDerivAt.const_mul _

theorem fderiv_basisSandwich {Y : Idx → Idx → X → ℝ} {z : X}
    (hY : ∀ r s, DifferentiableAt ℝ (Y r s) z) (i j : Fin 3) (v : X) :
    fderiv ℝ (fun x => basisSandwich (fun r s => Y r s x) i j) z v =
      basisSandwich (fun r s => fderiv ℝ (Y r s) z v) i j := by
  rw [(hasFDerivAt_basisSandwich hY i j).fderiv]
  simp only [basisSandwich, sum_apply, smul_apply, smul_eq_mul]

theorem continuous_basisSandwich (i j : Fin 3) :
    Continuous fun Y : Idx → Idx → ℝ => basisSandwich Y i j := by
  unfold basisSandwich
  fun_prop

end Sandwich

/-- A second derivative along two basis directions, as an iterated derivative. -/
theorem iteratedFDeriv_two_basis {f : E → ℝ} {y : E} (hf : ContDiffAt ℝ 2 f y) (v w : E) :
    iteratedFDeriv ℝ 2 f y ![w, v] = fderiv ℝ (fun y' => fderiv ℝ f y' v) y w := by
  have hd : DifferentiableAt ℝ (fderiv ℝ f) y :=
    (hf.fderiv_right (m := 1) (by norm_num)).differentiableAt one_ne_zero
  rw [iteratedFDeriv_two_apply, fderiv_clm_apply hd (differentiableAt_const v)]
  simp

/-- The geometric jets: inverse metric entries with first and second spatial derivatives
along the local basis, the connection form with its first derivatives, the Ricci
endomorphism. -/
abbrev GeomJetSpace :=
  (Fin 3 → Fin 3 → ℝ) × (Fin 3 → Fin 3 → Fin 3 → ℝ) × (Fin 3 → Fin 3 → Fin 3 → Fin 3 → ℝ) ×
    (E →L[ℝ] E →L[ℝ] E) × (Fin 3 → E →L[ℝ] E →L[ℝ] E) × (E →L[ℝ] E)

/-- The spatial two-jet of a test function in the directions of the frame. -/
abbrev PhiJetSpace := ℝ × (Fin 3 → ℝ) × (Fin 3 → Fin 3 → ℝ)

theorem coe_basisBilinearMap : ⇑basisBilinearMap = basisBilinear := by
  funext A
  simp only [basisBilinearMap, LinearMap.coe_toContinuousLinearMap', LinearMap.coe_mk,
    AddHom.coe_mk]

theorem coe_basisLinearMap : ⇑basisLinearMap = basisLinear := by
  funext A
  simp only [basisLinearMap, LinearMap.coe_toContinuousLinearMap', LinearMap.coe_mk,
    AddHom.coe_mk]

/-- The fixed map from chart jets to geometric jets. -/
def jetMap (J : ChartJetSpace) : GeomJetSpace :=
  (fun i j => basisSandwich J.1 i j,
   fun d i j => basisSandwich (J.2.1 d) i j,
   fun d e i j => basisSandwich (J.2.2.1 d e) i j,
   basisBilinear J.2.2.2.1,
   fun d => basisBilinear (J.2.2.2.2.1 d),
   basisLinear (fun i k => ∑ j, J.1 k j * J.2.2.2.2.2 i j))

theorem continuous_jetMap : Continuous fun J : ChartJetSpace => jetMap J := by
  unfold jetMap
  have hB : Continuous fun A : Idx → Idx → Idx → ℝ => basisBilinear A := by
    have h := basisBilinearMap.continuous
    rw [coe_basisBilinearMap] at h
    exact h
  have hL : Continuous fun A : Idx → Idx → ℝ => basisLinear A := by
    have h := basisLinearMap.continuous
    rw [coe_basisLinearMap] at h
    exact h
  refine Continuous.prodMk ?_ (Continuous.prodMk ?_ (Continuous.prodMk ?_
    (Continuous.prodMk ?_ (Continuous.prodMk ?_ ?_))))
  · exact continuous_pi fun i => continuous_pi fun j =>
      (continuous_basisSandwich i j).comp continuous_fst
  · exact continuous_pi fun d => continuous_pi fun i => continuous_pi fun j =>
      (continuous_basisSandwich i j).comp ((continuous_apply d).comp
        (continuous_fst.comp continuous_snd))
  · exact continuous_pi fun d => continuous_pi fun e => continuous_pi fun i =>
      continuous_pi fun j => (continuous_basisSandwich i j).comp ((continuous_apply e).comp
        ((continuous_apply d).comp (continuous_fst.comp (continuous_snd.comp continuous_snd))))
  · exact hB.comp (continuous_fst.comp (continuous_snd.comp (continuous_snd.comp continuous_snd)))
  · exact continuous_pi fun d => hB.comp ((continuous_apply d).comp (continuous_fst.comp
      (continuous_snd.comp (continuous_snd.comp (continuous_snd.comp continuous_snd)))))
  · refine hL.comp (continuous_pi fun i => continuous_pi fun k => ?_)
    fun_prop

section Data

/-- The principal datum of the weak heat identity: two derivatives of the inverse metric
entry against the test function. -/
def heatD2 (J : GeomJetSpace) (P : PhiJetSpace) (i j : Fin 3) : ℝ :=
  J.2.2.1 i j i j * P.1 + J.2.1 i i j * P.2.1 j + J.2.1 j i j * P.2.1 i + J.1 i j * P.2.2 i j

/-- The first-order coefficient through the geometric jets. -/
def jetFirst (J : GeomJetSpace) (i k l : Fin 3) : ℝ :=
  canonicalConnectionFirst (Matrix.of J.1) J.2.2.2.1 i (localModelBasis l) k

/-- Its spatial derivative along `d`, by bilinearity. -/
def jetFirstDeriv (J : GeomJetSpace) (d i k l : Fin 3) : ℝ :=
  canonicalConnectionFirst (Matrix.of (J.2.1 d)) J.2.2.2.1 i (localModelBasis l) k +
    canonicalConnectionFirst (Matrix.of J.1) (J.2.2.2.2.1 d) i (localModelBasis l) k

/-- The first-order datum of the weak heat identity for the component `k`. -/
def heatD1 (k : Fin 3) (J : GeomJetSpace) (P : PhiJetSpace) (i l : Fin 3) : ℝ :=
  jetFirstDeriv J i i k l * P.1 + jetFirst J i k l * P.2.1 i

/-- The zeroth-order coefficient through the geometric jets. -/
def jetZero (J : GeomJetSpace) (k l : Fin 3) : ℝ :=
  ((∑ i, ∑ j, J.1 i j • (J.2.2.2.2.1 i (localModelBasis j) +
      (J.2.2.2.1 (localModelBasis i)).comp (J.2.2.2.1 (localModelBasis j)) -
      J.2.2.2.1 (J.2.2.2.1 (localModelBasis i) (localModelBasis j)))) + J.2.2.2.2.2)
    (localModelBasis l) k

/-- The zeroth-order datum of the weak heat identity for the component `k`. -/
def heatD0 (k : Fin 3) (J : GeomJetSpace) (P : PhiJetSpace) (l : Fin 3) : ℝ :=
  jetZero J k l * P.1

theorem continuous_heatD2 : Continuous fun q : GeomJetSpace × PhiJetSpace => heatD2 q.1 q.2 := by
  refine continuous_pi fun i => continuous_pi fun j => ?_
  unfold heatD2
  fun_prop

theorem continuous_jetFirst (i k l : Fin 3) : Continuous fun J : GeomJetSpace => jetFirst J i k l := by
  simp only [jetFirst, canonicalConnectionFirst_apply_component, Matrix.of_apply]
  fun_prop

theorem continuous_jetFirstDeriv (d i k l : Fin 3) :
    Continuous fun J : GeomJetSpace => jetFirstDeriv J d i k l := by
  simp only [jetFirstDeriv, canonicalConnectionFirst_apply_component, Matrix.of_apply]
  fun_prop

theorem continuous_heatD1 (k : Fin 3) :
    Continuous fun q : GeomJetSpace × PhiJetSpace => heatD1 k q.1 q.2 := by
  refine continuous_pi fun i => continuous_pi fun l => ?_
  unfold heatD1
  exact (((continuous_jetFirstDeriv i i k l).comp continuous_fst).mul
    (continuous_fst.comp continuous_snd)).add (((continuous_jetFirst i k l).comp
      continuous_fst).mul ((continuous_apply i).comp (continuous_fst.comp
        (continuous_snd.comp continuous_snd))))

theorem continuous_jetZero (k l : Fin 3) : Continuous fun J : GeomJetSpace => jetZero J k l := by
  unfold jetZero
  fun_prop

theorem continuous_heatD0 (k : Fin 3) :
    Continuous fun q : GeomJetSpace × PhiJetSpace => heatD0 k q.1 q.2 := by
  refine continuous_pi fun l => ?_
  unfold heatD0
  exact ((continuous_jetZero k l).comp continuous_fst).mul (continuous_fst.comp continuous_snd)

end Data

section GeomJets
variable {M : Type*} [TopologicalSpace M] [ChartedSpace E M] [IsManifold (model 3) ∞ M]
  [T2Space M]

/-- The geometric jets of a metric at a chart point. -/
def geomJets (g : SmoothRiemannianMetric (model 3) M) (β : M) (y : E) : GeomJetSpace :=
  (fun i j => (localMetricMatrix g β y)⁻¹ i j,
   fun d i j => fderiv ℝ (fun y' => (localMetricMatrix g β y')⁻¹ i j) y (localModelBasis d),
   fun d e i j => fderiv ℝ (fun y'' => fderiv ℝ (fun y' => (localMetricMatrix g β y')⁻¹ i j) y''
     (localModelBasis d)) y (localModelBasis e),
   localConnectionForm g β y,
   fun d => fderiv ℝ (localConnectionForm g β) y (localModelBasis d),
   localRicciEndomorphism g β y)

/-- The basis coefficients of the derivative of the connection form are the derivatives of the
Christoffel symbols. -/
theorem connection_derivative_coefficient (g : SmoothRiemannianMetric (model 3) M) (β : M)
    {y : E} (hy : y ∈ (extChartAt (model 3) β).target)
    (hΓ : DifferentiableAt ℝ (localConnectionForm g β) y) (i j k : Idx) (v : E) :
    (chartModelBasis E).repr (fderiv ℝ (localConnectionForm g β) y v (chartModelBasis E i)
      (chartModelBasis E j)) k = fderiv ℝ (chartChristoffel g β i j k) y v := by
  have hF := (hΓ.hasFDerivAt.clm_apply (hasFDerivAt_const (chartModelBasis E i) y)).clm_apply
    (hasFDerivAt_const (chartModelBasis E j) y)
  have hC := (LinearMap.toContinuousLinearMap ((chartModelBasis E).coord k)).hasFDerivAt.comp y hF
  simp only [Function.comp_def, LinearMap.coe_toContinuousLinearMap', Module.Basis.coord_apply]
    at hC
  have hfun : (fun y' => (chartModelBasis E).repr
      (localConnectionForm g β y' (chartModelBasis E i) (chartModelBasis E j)) k) =ᶠ[𝓝 y]
      chartChristoffel g β i j k := by
    filter_upwards [(isOpen_extChartAt_target (I := model 3) β).mem_nhds hy] with y' hy'
    exact localConnectionForm_native_coefficients g β hy' i j k
  rw [← hfun.fderiv_eq, hC.fderiv]
  simp

/-- On the chart target the geometric jets are the fixed image of the chart jets. -/
theorem geomJets_eq_jetMap (g : SmoothRiemannianMetric (model 3) M) (β : M) {y : E}
    (hy : y ∈ (extChartAt (model 3) β).target)
    (hA : ∀ r s : Idx, ContDiffAt ℝ 2 (chartInvGramOnE g β r s) y)
    (hΓ : DifferentiableAt ℝ (localConnectionForm g β) y) :
    geomJets g β y = jetMap (chartJets g β y) := by
  have hT := isOpen_extChartAt_target (I := model 3) β
  have hinv : ∀ y' ∈ (extChartAt (model 3) β).target, ∀ i j : Fin 3,
      (localMetricMatrix g β y')⁻¹ i j =
        basisSandwich (fun r s => chartInvGramOnE g β r s y') i j := by
    intro y' hy' i j
    rw [localMetricMatrix_inverse_native g β hy']
    exact basisSandwich_eq _ i j
  have hloc : ∀ y' ∈ (extChartAt (model 3) β).target, ∀ i j : Fin 3,
      (fun y'' => (localMetricMatrix g β y'')⁻¹ i j) =ᶠ[𝓝 y']
        fun y'' => basisSandwich (fun r s => chartInvGramOnE g β r s y'') i j := by
    intro y' hy' i j
    filter_upwards [hT.mem_nhds hy'] with y'' hy''
    exact hinv y'' hy'' i j
  have hAd : ∀ᶠ y' in 𝓝 y, ∀ r s : Idx, DifferentiableAt ℝ (chartInvGramOnE g β r s) y' :=
    eventually_all.2 fun r => eventually_all.2 fun s =>
      ((hA r s).eventually (by norm_num)).mono fun y' h => h.differentiableAt (by norm_num)
  have hA2 : ∀ (d : Fin 3) (r s : Idx), DifferentiableAt ℝ
      (fun y' => fderiv ℝ (chartInvGramOnE g β r s) y' (localModelBasis d)) y := fun d r s =>
    (((hA r s).fderiv_right (m := 1) (by norm_num)).differentiableAt one_ne_zero).clm_apply
      (differentiableAt_const _)
  have hfirst : ∀ (d i j : Fin 3),
      (fun y' => fderiv ℝ (fun y'' => (localMetricMatrix g β y'')⁻¹ i j) y' (localModelBasis d))
        =ᶠ[𝓝 y] fun y' =>
        basisSandwich (fun r s => fderiv ℝ (chartInvGramOnE g β r s) y' (localModelBasis d))
          i j := by
    intro d i j
    filter_upwards [hT.mem_nhds hy, hAd] with y' hy' hd
    rw [(hloc y' hy' i j).fderiv_eq]
    exact fderiv_basisSandwich hd i j _
  refine Prod.ext ?_ (Prod.ext ?_ (Prod.ext ?_ (Prod.ext ?_ (Prod.ext ?_ ?_))))
  · funext i j
    exact hinv y hy i j
  · funext d i j
    show fderiv ℝ (fun y' => (localMetricMatrix g β y')⁻¹ i j) y (localModelBasis d) =
      basisSandwich (fun r s => iteratedFDeriv ℝ 1 (chartInvGramOnE g β r s) y
        ![localModelBasis d]) i j
    simp only [iteratedFDeriv_one_apply, Matrix.cons_val_zero]
    exact (hfirst d i j).eq_of_nhds
  · funext d e i j
    show fderiv ℝ (fun y'' => fderiv ℝ (fun y' => (localMetricMatrix g β y')⁻¹ i j) y''
        (localModelBasis d)) y (localModelBasis e) =
      basisSandwich (fun r s => iteratedFDeriv ℝ 2 (chartInvGramOnE g β r s) y
        ![localModelBasis e, localModelBasis d]) i j
    rw [(hfirst d i j).fderiv_eq, fderiv_basisSandwich (hA2 d) i j]
    congr 1
    funext r s
    exact (iteratedFDeriv_two_basis (hA r s) _ _).symm
  · exact localConnectionForm_eq_basisBilinear g β hy
  · funext d
    show fderiv ℝ (localConnectionForm g β) y (localModelBasis d) =
      basisBilinear (fun i j k => iteratedFDeriv ℝ 1 (chartChristoffel g β i j k) y
        ![localModelBasis d])
    simp only [iteratedFDeriv_one_apply, Matrix.cons_val_zero]
    rw [← basisBilinear_reconstruct (fderiv ℝ (localConnectionForm g β) y (localModelBasis d))]
    congr 1
    funext i j k
    exact connection_derivative_coefficient g β hy hΓ i j k _
  · show localRicciEndomorphism g β y =
      basisLinear (fun i k => ∑ j, chartInvGramOnE g β k j y * chartRicciTensor g β i j y)
    rw [← basisLinear_reconstruct (localRicciEndomorphism g β y)]
    congr 1
    funext i k
    exact localRicciEndomorphism_native g β hy i k

/-- For a jointly smooth family, at regular times on the chart target. -/
theorem family_geomJets_eq (g : ℝ → SmoothRiemannianMetric (model 3) M) (β : M) {S : Set ℝ}
    (hgram : chartGramFamilyJointSmoothOn g β S) {t : ℝ} {y : E} (ht : t ∈ S)
    (hy : y ∈ (extChartAt (model 3) β).target) :
    geomJets (g t) β y = jetMap (chartJets (g t) β y) := by
  have hyi : y ∈ interior (extChartAt (model 3) β).target := by
    rwa [(isOpen_extChartAt_target (I := model 3) β).interior_eq]
  have hsec : ContDiffAt ℝ ∞ (fun y' : E => (t, y')) y := contDiffAt_const.prodMk contDiffAt_id
  refine geomJets_eq_jetMap (g t) β hy (fun r s => ?_) ?_
  · exact ((chartInvGramOnE_joint_contDiffAt g β hgram r s ht hyi).comp y hsec).of_le
      (by decide)
  · exact ((connection_joint_smooth g β hgram ht hy).comp y hsec).differentiableAt
      (by norm_num)

end GeomJets

section SpaceTime
variable {M : Type*} [TopologicalSpace M] [ChartedSpace E M] [IsManifold (model 3) ∞ M]
  [T2Space M]

/-- The spatial two-jet of a test function in the directions of the frame. -/
def phiJets (b : OrthonormalBasis (Fin 3) ℝ E3) (φ : ST → ℝ) (z : ST) : PhiJetSpace :=
  (φ z, fun i => fderiv ℝ φ z (heatSpaceDirection (b i)),
    fun i j => fderiv ℝ (fun w => fderiv ℝ φ w (heatSpaceDirection (b i))) z
      (heatSpaceDirection (b j)))

theorem continuous_phiJets (b : OrthonormalBasis (Fin 3) ℝ E3) {φ : ST → ℝ}
    (hφ : ContDiff ℝ 2 φ) : Continuous (phiJets b φ) := by
  have h1 : ∀ i : Fin 3, ContDiff ℝ 1 (fun w => fderiv ℝ φ w (heatSpaceDirection (b i))) :=
    fun i => (hφ.fderiv_right (m := 1) (by norm_num)).clm_apply contDiff_const
  refine Continuous.prodMk hφ.continuous (Continuous.prodMk ?_ ?_)
  · exact continuous_pi fun i => (h1 i).continuous
  · exact continuous_pi fun i => continuous_pi fun j =>
      ((h1 i).continuous_fderiv one_ne_zero).clm_apply continuous_const

/-- The principal datum of the weak heat identity through the geometric jets. -/
theorem st_principal_datum (g : ℝ → SmoothRiemannianMetric (model 3) M) (β : M) {S : Set ℝ}
    (hgram : chartGramFamilyJointSmoothOn g β S) (b : OrthonormalBasis (Fin 3) ℝ E3) (τ : ℝ)
    (y₀ : E) {z : ST} (ht : (shiftedRealCoordinates b τ y₀ z).1 ∈ S)
    (hy : (shiftedRealCoordinates b τ y₀ z).2 ∈ (extChartAt (model 3) β).target)
    {φ : ST → ℝ} (hφ : ContDiff ℝ 2 φ) (i j : Fin 3) :
    fderiv ℝ (fun w => fderiv ℝ (fun w' => geometricPrincipal
        (fun q => g (shiftedRealCoordinates b τ y₀ q).1) β
        (fun q => (shiftedRealCoordinates b τ y₀ q).2) w' i j * φ w') w
        (heatSpaceDirection (b i))) z (heatSpaceDirection (b j)) =
      heatD2 (geomJets (g (shiftedRealCoordinates b τ y₀ z).1) β
        (shiftedRealCoordinates b τ y₀ z).2) (phiJets b φ z) i j := by
  have hcrd : ContDiffAt ℝ ∞ (shiftedRealCoordinates b τ y₀) z :=
    (contDiff_const.add (realSpaceTimeCoordinates b).contDiff).contDiffAt
  have hF := inverseMetric_joint_smooth g β hgram ht hy i j
  have ha0 := hF.comp z hcrd
  have ha : ContDiffAt ℝ ∞ (fun w => geometricPrincipal
      (fun q => g (shiftedRealCoordinates b τ y₀ q).1) β
      (fun q => (shiftedRealCoordinates b τ y₀ q).2) w i j) z := ha0
  rw [fderiv_fderiv_mul_apply (ha.of_le (by decide)) (hφ.contDiffAt.of_le le_rfl)]
  have e1 : fderiv ℝ (fun w => geometricPrincipal
      (fun q => g (shiftedRealCoordinates b τ y₀ q).1) β
      (fun q => (shiftedRealCoordinates b τ y₀ q).2) w i j) z (heatSpaceDirection (b i)) =
      fderiv ℝ (fun y => (localMetricMatrix (g (shiftedRealCoordinates b τ y₀ z).1) β y)⁻¹ i j)
        (shiftedRealCoordinates b τ y₀ z).2 (localModelBasis i) :=
    fderiv_comp_shifted_space b τ y₀
      (fun p : ℝ × E => (localMetricMatrix (g p.1) β p.2)⁻¹ i j) z
      (hF.differentiableAt (by norm_num)) i
  have e2 : fderiv ℝ (fun w => geometricPrincipal
      (fun q => g (shiftedRealCoordinates b τ y₀ q).1) β
      (fun q => (shiftedRealCoordinates b τ y₀ q).2) w i j) z (heatSpaceDirection (b j)) =
      fderiv ℝ (fun y => (localMetricMatrix (g (shiftedRealCoordinates b τ y₀ z).1) β y)⁻¹ i j)
        (shiftedRealCoordinates b τ y₀ z).2 (localModelBasis j) :=
    fderiv_comp_shifted_space b τ y₀
      (fun p : ℝ × E => (localMetricMatrix (g p.1) β p.2)⁻¹ i j) z
      (hF.differentiableAt (by norm_num)) j
  have e3 : fderiv ℝ (fun x => fderiv ℝ (fun w => geometricPrincipal
      (fun q => g (shiftedRealCoordinates b τ y₀ q).1) β
      (fun q => (shiftedRealCoordinates b τ y₀ q).2) w i j) x (heatSpaceDirection (b i))) z
      (heatSpaceDirection (b j)) =
      fderiv ℝ (fun y => fderiv ℝ (fun y' =>
        (localMetricMatrix (g (shiftedRealCoordinates b τ y₀ z).1) β y')⁻¹ i j) y
          (localModelBasis i)) (shiftedRealCoordinates b τ y₀ z).2 (localModelBasis j) :=
    fderiv_fderiv_comp_shifted_space b τ y₀
      (fun p : ℝ × E => (localMetricMatrix (g p.1) β p.2)⁻¹ i j) z hF i j
  rw [e3, e1, e2]
  rfl

/-- The first-order datum of the weak heat identity through the geometric jets. -/
theorem st_first_datum (g : ℝ → SmoothRiemannianMetric (model 3) M) (β : M) {S : Set ℝ}
    (hgram : chartGramFamilyJointSmoothOn g β S) (b : OrthonormalBasis (Fin 3) ℝ E3) (τ : ℝ)
    (y₀ : E) {z : ST} (ht : (shiftedRealCoordinates b τ y₀ z).1 ∈ S)
    (hy : (shiftedRealCoordinates b τ y₀ z).2 ∈ (extChartAt (model 3) β).target)
    {φ : ST → ℝ} (hφ : ContDiff ℝ 2 φ) (i k l : Fin 3) :
    fderiv ℝ (fun w => geometricFirst (fun q => g (shiftedRealCoordinates b τ y₀ q).1) β
        (fun q => (shiftedRealCoordinates b τ y₀ q).2) w i k l * φ w) z
        (heatSpaceDirection (b i)) =
      heatD1 k (geomJets (g (shiftedRealCoordinates b τ y₀ z).1) β
        (shiftedRealCoordinates b τ y₀ z).2) (phiJets b φ z) i l := by
  have hcrd : ContDiffAt ℝ ∞ (shiftedRealCoordinates b τ y₀) z :=
    (contDiff_const.add (realSpaceTimeCoordinates b).contDiff).contDiffAt
  have hco := geometric_coefficients_smoothAt g β hgram (shiftedRealCoordinates b τ y₀) hcrd ht hy
  have hΓ := (connection_joint_smooth g β hgram ht hy).comp z hcrd
  rw [fderiv_mul_apply ((hco.2.1 i k l).differentiableAt (by norm_num))
    (hφ.differentiable (by norm_num) z)]
  have hBd : fderiv ℝ (fun w => geometricFirst (fun q => g (shiftedRealCoordinates b τ y₀ q).1) β
      (fun q => (shiftedRealCoordinates b τ y₀ q).2) w i k l) z (heatSpaceDirection (b i)) =
      canonicalConnectionFirst (Matrix.of fun r s => fderiv ℝ (fun x => geometricPrincipal
          (fun q => g (shiftedRealCoordinates b τ y₀ q).1) β
          (fun q => (shiftedRealCoordinates b τ y₀ q).2) x r s) z (heatSpaceDirection (b i)))
        (localConnectionForm (g (shiftedRealCoordinates b τ y₀ z).1) β
          (shiftedRealCoordinates b τ y₀ z).2) i (localModelBasis l) k +
      canonicalConnectionFirst (geometricPrincipal
          (fun q => g (shiftedRealCoordinates b τ y₀ q).1) β
          (fun q => (shiftedRealCoordinates b τ y₀ q).2) z)
        (fderiv ℝ (fun w => localConnectionForm (g (shiftedRealCoordinates b τ y₀ w).1) β
          (shiftedRealCoordinates b τ y₀ w).2) z (heatSpaceDirection (b i)))
        i (localModelBasis l) k :=
    fderiv_canonicalConnectionFirst
      (A := fun x => geometricPrincipal (fun q => g (shiftedRealCoordinates b τ y₀ q).1) β
        (fun q => (shiftedRealCoordinates b τ y₀ q).2) x)
      (Γ := fun w => localConnectionForm (g (shiftedRealCoordinates b τ y₀ w).1) β
        (shiftedRealCoordinates b τ y₀ w).2)
      (fun r s => (hco.1 r s).differentiableAt (by norm_num))
      (hΓ.differentiableAt (by norm_num)) i k l _
  have hA' : (Matrix.of fun r s => fderiv ℝ (fun x => geometricPrincipal
      (fun q => g (shiftedRealCoordinates b τ y₀ q).1) β
      (fun q => (shiftedRealCoordinates b τ y₀ q).2) x r s) z (heatSpaceDirection (b i))) =
      Matrix.of fun r s => fderiv ℝ (fun y =>
        (localMetricMatrix (g (shiftedRealCoordinates b τ y₀ z).1) β y)⁻¹ r s)
        (shiftedRealCoordinates b τ y₀ z).2 (localModelBasis i) := by
    ext r s
    exact fderiv_comp_shifted_space b τ y₀
      (fun p : ℝ × E => (localMetricMatrix (g p.1) β p.2)⁻¹ r s) z
      ((inverseMetric_joint_smooth g β hgram ht hy r s).differentiableAt (by norm_num)) i
  have hΓ' : fderiv ℝ (fun w => localConnectionForm (g (shiftedRealCoordinates b τ y₀ w).1) β
      (shiftedRealCoordinates b τ y₀ w).2) z (heatSpaceDirection (b i)) =
      fderiv ℝ (localConnectionForm (g (shiftedRealCoordinates b τ y₀ z).1) β)
        (shiftedRealCoordinates b τ y₀ z).2 (localModelBasis i) :=
    fderiv_comp_shifted_space b τ y₀ (fun p : ℝ × E => localConnectionForm (g p.1) β p.2) z
      ((connection_joint_smooth g β hgram ht hy).differentiableAt (by norm_num)) i
  rw [hBd, hA', hΓ']
  rfl

/-- The zeroth-order datum of the weak heat identity through the geometric jets. -/
theorem st_zero_datum (g : ℝ → SmoothRiemannianMetric (model 3) M) (β : M)
    (b : OrthonormalBasis (Fin 3) ℝ E3) (τ : ℝ) (y₀ : E) (z : ST) (φ : ST → ℝ) (k l : Fin 3) :
    geometricZero (fun q => g (shiftedRealCoordinates b τ y₀ q).1) β
        (fun q => (shiftedRealCoordinates b τ y₀ q).2) z k l * φ z =
      heatD0 k (geomJets (g (shiftedRealCoordinates b τ y₀ z).1) β
        (shiftedRealCoordinates b τ y₀ z).2) (phiJets b φ z) l :=
  rfl

end SpaceTime

/-- Pairing a uniformly convergent sequence with a fixed function. -/
theorem tendstoUniformlyOn_prod_fixed {α β γ : Type*} [PseudoMetricSpace β] [PseudoMetricSpace γ]
    {F : ℕ → α → β} {f : α → β} {s : Set α} (h : TendstoUniformlyOn F f atTop s) (e : α → γ) :
    TendstoUniformlyOn (fun n x => (F n x, e x)) (fun x => (f x, e x)) atTop s := by
  rw [Metric.tendstoUniformlyOn_iff] at h ⊢
  intro ε hε
  filter_upwards [h ε hε] with n hn x hx
  rw [Prod.dist_eq, dist_self, max_eq_left dist_nonneg]
  exact hn x hx

end BryantVerification.CGHCoordinates
