import BryantSymmetry.ChartEnergyAlgebra
import DifferentialGeometry.Analysis.Elliptic.Operator.ChartMeasureEquiv

/-! Change of variables for the actual weighted vector energy and the complete
first-order chart pairing against an arbitrary compact vector test. -/
noncomputable section
set_option autoImplicit false
set_option backward.isDefEq.respectTransparency false
open Bundle Manifold Set Filter MeasureTheory
open scoped Manifold ContDiff Topology BigOperators Matrix

namespace BryantVerification.VectorTransport
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Connection
open DifferentialGeometry.Geometry.Curvature DifferentialGeometry.Geometry.Operator
open DifferentialGeometry.Integral.Measure DifferentialGeometry.Tensor.Coordinates
open DifferentialGeometry.Analysis.Laplacian.ChartMeasureEquiv
open BryantVerification.UpstreamAdapter BryantVerification.Killing
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace
set_option maxHeartbeats 1000000

variable {M : Type*} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M] [SigmaCompactSpace M]
local notation "Base" => Model 3
local notation "Dim" => Module.finrank ℝ Base
local notation "Euc" => EuclideanSpace ℝ (Fin Dim)
private local instance : MeasurableSpace M := borel M
private local instance : BorelSpace M := ⟨rfl⟩
private local instance : NeZero Dim := ⟨by simp [Model]⟩

omit [SigmaCompactSpace M] in
theorem vectorEnergyDensity_continuous (g : SmoothRiemannianMetric (model 3) M)
    (f : C^∞⟮model 3, M; ℝ⟯) (U W : SmoothVectorField M) : Continuous (vectorEnergyDensity g U W) := by
  have he : vectorEnergyDensity g U W = fun x =>
      (frobeniusSqGradVector g (U + W) x - frobeniusSqGradVector g U x - frobeniusSqGradVector g W x) / 2 := by
    funext x
    have hh := vectorEnergyDensity_polarization g U W x
    linarith
  rw [he]
  exact (((continuous_vector_energy g f (U + W)).sub (continuous_vector_energy g f U)).sub
    (continuous_vector_energy g f W)).div_const 2

omit [T2Space M] [SigmaCompactSpace M] in
theorem vectorEnergyDensity_zero_off_test (g : SmoothRiemannianMetric (model 3) M)
    (U W : SmoothVectorField M) {x : M} (hx : x ∉ tsupport (W : ∀ y, TangentSpace (model 3) y)) :
    vectorEnergyDensity g U W x = 0 := by
  have he : ∀ᶠ y in 𝓝 x, W y = (0 : TangentSpace (model 3) y) :=
    notMem_tsupport_iff_eventuallyEq.mp hx
  have hc := (LeviCivita g).isCovariantDerivativeOnUniv.congr_of_eventuallyEq W.mdifferentiableAt
    (mdifferentiableAt_zeroSection (𝕜 := ℝ) (F := Base) (E := TangentSpace (model 3))
      (IB := model 3)) Filter.univ_mem he
  have hz := congrArg (fun φ => φ x) (LeviCivita g).zero
  change (LeviCivita g) (fun y : M => (0 : TangentSpace (model 3) y)) x = 0 at hz
  unfold vectorEnergyDensity
  rw [hc, hz]
  simp

omit [T2Space M] [SigmaCompactSpace M] in
theorem weightedEnergyDensity_tsupport (g : SmoothRiemannianMetric (model 3) M)
    (f : C^∞⟮model 3, M; ℝ⟯) (U W : SmoothVectorField M) :
    tsupport (fun x => vectorEnergyDensity g U W x * Real.exp (-f x)) ⊆
      tsupport (W : ∀ y, TangentSpace (model 3) y) := by
  apply closure_minimal _ (isClosed_tsupport _)
  intro x hx
  by_contra hn
  exact hx (by change vectorEnergyDensity g U W x * _ = 0; rw [vectorEnergyDensity_zero_off_test g U W hn, zero_mul])

omit [T2Space M] [SigmaCompactSpace M] in
theorem chartEnergyIntegrand_zero_off_test (g : SmoothRiemannianMetric (model 3) M)
    (f : C^∞⟮model 3, M; ℝ⟯) (α : M) (ψ : Euc → Base)
    (u : Fin 3 → Euc → ℝ) (p : Fin 3 → Fin Dim → Euc → ℝ) {z : Euc} (hz : z ∉ tsupport ψ) :
    chartEnergyIntegrand g f α ψ u p z = 0 := by
  have h0 : ψ z = 0 := image_eq_zero_of_notMem_tsupport hz
  have hd : fderiv ℝ ψ z = 0 := by
    have he : ψ =ᶠ[𝓝 z] fun _ => (0 : Base) := notMem_tsupport_iff_eventuallyEq.mp hz
    rw [he.fderiv_eq]
    simp
  simp [chartEnergyIntegrand, chartEnergyValueCoeff, chartEnergyDerivCoeff,
    chartEnergySlope, chartTestCovariant, h0, hd]

def chartEnergyPairing (g : SmoothRiemannianMetric (model 3) M)
    (f : C^∞⟮model 3, M; ℝ⟯) (α : M) (Ω : Set Euc) (ψ : Euc → Base)
    (u : Fin 3 → Euc → ℝ) (p : Fin 3 → Fin Dim → Euc → ℝ) : ℝ :=
  (∑ k : Fin 3, ∫ z in Ω, u k z * chartEnergyValueCoeff g f α ψ k z) +
    ∑ k : Fin 3, ∑ m : Fin Dim, ∫ z in Ω, p k m z * chartEnergyDerivCoeff g f α ψ k m z

omit [IsManifold (model 3) ∞ M] [T2Space M] [SigmaCompactSpace M] in
theorem chart_smooth_memLp (α : M) {Ω : Set Euc} (hΩ : IsOpen Ω)
    (hc : IsCompact (closure Ω))
    (hs : closure Ω ⊆ toEuclidean (E := Base) '' (extChartAt (model 3) α).target)
    {a : Euc → ℝ} (ha : ContDiffOn ℝ ∞ a
      (toEuclidean (E := Base) '' (extChartAt (model 3) α).target)) : MemLp a 2 (volume.restrict Ω) :=
  BryantVerification.EllipticSystem.memWkp_of_contDiffOn hΩ
    ((toEuclidean (E := Base)).isOpenMap _ (isOpen_extChartAt_target (I := model 3) α)) hc hs ha 0

theorem vectorEnergyPair_chart (g : SmoothRiemannianMetric (model 3) M)
    (f : C^∞⟮model 3, M; ℝ⟯) (α : M) {Ω : Set Euc} (hΩ : IsOpen Ω)
    (hc : IsCompact (closure Ω))
    (hs : closure Ω ⊆ toEuclidean (E := Base) '' (extChartAt (model 3) α).target)
    (W : SmoothVectorField M) {ψ : Euc → Base} (hψ : ContDiff ℝ ∞ ψ)
    (hψc : HasCompactSupport ψ) (hψΩ : tsupport ψ ⊆ Ω) :
    vectorEnergyPair g f W (energyChartTest α hψ hψc (hψΩ.trans (subset_closure.trans hs))) =
      chartEnergyPairing g f α Ω ψ (energyChartComponent α W)
        (fun k m z => fderiv ℝ (energyChartComponent α W k) z (EuclideanSpace.single m 1)) := by
  let ht := hψΩ.trans (subset_closure.trans hs)
  let Φ := energyChartTest α hψ hψc ht
  let U := toEuclidean (E := Base) '' (extChartAt (model 3) α).target
  let I := chartEnergyIntegrand g f α ψ (energyChartComponent α W)
    (fun k m z => fderiv ℝ (energyChartComponent α W k) z (EuclideanSpace.single m 1))
  have hΦ : HasCompactSupport (Φ : ∀ x, TangentSpace (model 3) x) :=
    (energyChartTestSupport_compact α hψc ht).of_isClosed_subset (isClosed_tsupport _) (energyChartTest_tsupport α hψ hψc ht)
  have hsupport := (weightedEnergyDensity_tsupport g f W Φ).trans (energyChartTest_tsupport α hψ hψc ht)
  have hcs : HasCompactSupport (fun x => vectorEnergyDensity g W Φ x * Real.exp (-f x)) :=
    (energyChartTestSupport_compact α hψc ht).of_isClosed_subset (isClosed_tsupport _) hsupport
  have hsource : tsupport (fun x => vectorEnergyDensity g W Φ x * Real.exp (-f x)) ⊆ (chartAt Base α).source := by
    rw [← extChartAt_source (I := model 3)]
    exact hsupport.trans (energyChartTestSupport_source α ht)
  have he := integral_riemannianVolumeMeasure_eq_euclidean_chartTarget_of_hasCompactSupport
    g α ((vectorEnergyDensity_continuous g f W Φ).mul
      (Real.continuous_exp.comp f.contMDiff.continuous.neg)) hcs hsource
  rw [map_toEuclidean_modelHaar_eq_volume] at he
  have hchart : vectorEnergyPair g f W Φ = ∫ z in U, I z := by
    change (∫ x, (vectorEnergyDensity g W Φ * (Real.exp ∘ (-(f : M → ℝ)))) x
      ∂(riemannianVolumeMeasure (I := model 3) (M := M) g)) = _
    rw [he]
    apply setIntegral_congr_fun
      ((toEuclidean (E := Base)).isOpenMap _ (isOpen_extChartAt_target (I := model 3) α)).measurableSet
    intro z hz
    have hh := vectorEnergyDensity_test_integrand g f α W hψ hψc ht hz
    change _ = I z at hh
    change _ = I z
    convert hh using 1
    dsimp [chartEnergyWeight, energyChartPoint, DifferentialGeometry.Analysis.Laplacian.MetricExtension.densityOnEuclid]
    ring
  have hz (z : Euc) (hz : z ∉ tsupport ψ) : I z = 0 := chartEnergyIntegrand_zero_off_test g f α ψ _ _ hz
  have hUI : (∫ z in U, I z) = ∫ z in Ω, I z := by
    rw [setIntegral_eq_integral_of_forall_compl_eq_zero (fun z hn => hz z (fun ht' => hn (ht ht'))),
      setIntegral_eq_integral_of_forall_compl_eq_zero (fun z hn => hz z (fun ht' => hn (hψΩ ht')))]
  rw [hchart, hUI]
  have hv (k : Fin 3) : Integrable (fun z => energyChartComponent α W k z * chartEnergyValueCoeff g f α ψ k z)
      (volume.restrict Ω) := MemLp.integrable_mul
    (chart_smooth_memLp α hΩ hc hs (energyChartComponent_smooth α W k))
    (chart_smooth_memLp α hΩ hc hs (chartEnergyValueCoeff_smooth g f α hψ k))
  have hd (k : Fin 3) (m : Fin Dim) : Integrable (fun z =>
      fderiv ℝ (energyChartComponent α W k) z (EuclideanSpace.single m 1) * chartEnergyDerivCoeff g f α ψ k m z)
      (volume.restrict Ω) := MemLp.integrable_mul
    (chart_smooth_memLp α hΩ hc hs
      (((energyChartComponent_smooth α W k).fderiv_of_isOpen
        ((toEuclidean (E := Base)).isOpenMap _ (isOpen_extChartAt_target (I := model 3) α))
        (by rw [ENat.coe_top_add_one])).clm_apply contDiffOn_const))
    (chart_smooth_memLp α hΩ hc hs (chartEnergyDerivCoeff_smooth g f α hψ k m))
  change (∫ z in Ω, (∑ k : Fin 3, _) + ∑ k : Fin 3, ∑ m : Fin Dim, _) = _
  rw [integral_add (integrable_finsetSum _ fun k _ => hv k)
    (integrable_finsetSum _ fun k _ => integrable_finsetSum _ fun m _ => hd k m)]
  simp_rw [integral_finsetSum _ fun k _ => hv k]
  rw [integral_finsetSum _ fun k _ => integrable_finsetSum _ fun m _ => hd k m]
  simp_rw [integral_finsetSum _ fun m _ => hd _ m]
  rfl

end BryantVerification.VectorTransport
