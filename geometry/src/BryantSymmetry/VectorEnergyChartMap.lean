import BryantSymmetry.VectorEnergyChartBounds
import Mathlib.Analysis.Normed.Operator.Extend

/-! Actual local L2 coordinate and derivative maps, extended continuously from
smooth energy tests to the energy completion. -/
noncomputable section
set_option autoImplicit false
set_option backward.isDefEq.respectTransparency false
open Bundle Manifold Set Filter MeasureTheory
open scoped Manifold ContDiff Topology BigOperators ENNReal

namespace BryantVerification.VectorTransport
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Connection
open DifferentialGeometry.Geometry.Curvature DifferentialGeometry.Geometry.Operator
open DifferentialGeometry.Integral.Measure
open BryantVerification.UpstreamAdapter BryantVerification.Symmetry BryantVerification.Killing
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace
set_option maxHeartbeats 600000

variable {M : Type*} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M] [SigmaCompactSpace M]
local notation "Base" => Model 3
local notation "dim" => Module.finrank ℝ Base
local notation "V" => EuclideanSpace ℝ (Fin dim)
private local instance : NeZero dim := ⟨by simp [Model]⟩
private local instance : MeasurableSpace M := borel M
private local instance : BorelSpace M := ⟨rfl⟩

/-- `none` is the coordinate value; `some j` is its ordinary j-th derivative. -/
def energyChartJet (α : M) (W : SmoothVectorField M) (k : Fin 3)
    (i : Option (Fin dim)) : V → ℝ :=
  match i with
  | none => energyChartComponent α W k
  | some j => fun z => fderiv ℝ (energyChartComponent α W k) z (EuclideanSpace.single j 1)

omit [T2Space M] [SigmaCompactSpace M] in
theorem energyChartComponent_add (α : M) (U W : SmoothVectorField M) (k : Fin 3) :
    energyChartComponent α (U + W) k = energyChartComponent α U k + energyChartComponent α W k := by
  funext z
  simp only [energyChartComponent, localVectorCoordinates, Function.comp_apply, chartESectionRepr,
    ContMDiffSection.coe_add, Pi.add_apply, map_add]

omit [T2Space M] [SigmaCompactSpace M] in
theorem energyChartComponent_smul (α : M) (U : SmoothVectorField M) (c : ℝ) (k : Fin 3) :
    energyChartComponent α (c • U) k = c • energyChartComponent α U k := by
  funext z
  simp only [energyChartComponent, localVectorCoordinates, Function.comp_apply, chartESectionRepr,
    ContMDiffSection.coe_smul, Pi.smul_apply, map_smul, smul_eq_mul]

omit [T2Space M] [SigmaCompactSpace M] in
theorem energyChartJet_continuousOn (α : M) (W : SmoothVectorField M) (k : Fin 3)
    (i : Option (Fin dim)) :
    ContinuousOn (energyChartJet α W k i)
      (toEuclidean (E := Base) '' (extChartAt (model 3) α).target) := by
  have hU : IsOpen (toEuclidean (E := Base) '' (extChartAt (model 3) α).target) :=
    (toEuclidean (E := Base)).isOpenMap _ (isOpen_extChartAt_target (I := model 3) α)
  cases i with
  | none => exact (energyChartComponent_smooth α W k).continuousOn
  | some j =>
      have hC : ContDiffOn ℝ 1 (energyChartComponent α W k)
          (toEuclidean (E := Base) '' (extChartAt (model 3) α).target) :=
        (energyChartComponent_smooth α W k).of_le (by simp)
      exact (hC.continuousOn_fderiv_of_isOpen hU le_rfl).clm_apply continuousOn_const

omit [T2Space M] [SigmaCompactSpace M] in
theorem energyChartJet_add (α : M) (U W : SmoothVectorField M) (k : Fin 3)
    (i : Option (Fin dim)) {z : V}
    (hz : z ∈ toEuclidean (E := Base) '' (extChartAt (model 3) α).target) :
    energyChartJet α (U + W) k i z = energyChartJet α U k i z + energyChartJet α W k i z := by
  cases i with
  | none => exact congrFun (energyChartComponent_add α U W k) z
  | some j =>
      have hO : IsOpen (toEuclidean (E := Base) '' (extChartAt (model 3) α).target) :=
        (toEuclidean (E := Base)).isOpenMap _ (isOpen_extChartAt_target (I := model 3) α)
      have hu := ((energyChartComponent_smooth α U k).contDiffAt (hO.mem_nhds hz)).differentiableAt (by simp)
      have hw := ((energyChartComponent_smooth α W k).contDiffAt (hO.mem_nhds hz)).differentiableAt (by simp)
      simp only [energyChartJet, energyChartComponent_add, fderiv_add hu hw,
        add_apply]

omit [T2Space M] [SigmaCompactSpace M] in
theorem energyChartJet_smul (α : M) (U : SmoothVectorField M) (c : ℝ) (k : Fin 3)
    (i : Option (Fin dim)) {z : V}
    (hz : z ∈ toEuclidean (E := Base) '' (extChartAt (model 3) α).target) :
    energyChartJet α (c • U) k i z = c * energyChartJet α U k i z := by
  cases i with
  | none => exact congrFun (energyChartComponent_smul α U c k) z
  | some j =>
      have hO : IsOpen (toEuclidean (E := Base) '' (extChartAt (model 3) α).target) :=
        (toEuclidean (E := Base)).isOpenMap _ (isOpen_extChartAt_target (I := model 3) α)
      have hu := ((energyChartComponent_smooth α U k).contDiffAt (hO.mem_nhds hz)).differentiableAt (by simp)
      simp only [energyChartJet, energyChartComponent_smul, fderiv_const_smul hu,
        smul_apply, smul_eq_mul]

theorem energyChartJet_memLp {g : SmoothRiemannianMetric (model 3) M}
    {f : C^∞⟮model 3, M; ℝ⟯} (α : M) {Ω : Set V}
    (hΩ : IsOpen Ω) (hc : IsCompact (closure Ω))
    (hs : closure Ω ⊆ toEuclidean (E := Base) '' (extChartAt (model 3) α).target)
    (W : VectorEnergyTest g f) (k : Fin 3) (i : Option (Fin dim)) :
    MemLp (energyChartJet α W.field k i) 2 (volume.restrict Ω) := by
  obtain ⟨B, hB, hb⟩ := exists_energy_chart_majorant g f α hc hs
  let R := chartRestrictionLp g α hΩ.measurableSet hc hs 2 W.amplitudeLp
  have he : (R : V → ℝ) =ᵐ[volume.restrict Ω] fun z => vectorEnergyAmplitude g f W.field
      ((extChartAt (model 3) α).symm ((toEuclidean (E := Base)).symm z)) :=
    (chartRestrictionLp_coeFn g α hΩ.measurableSet hc hs 2 W.amplitudeLp).trans
      (ae_chartInverse_of_ae g α hΩ.measurableSet hc hs W.amplitudeLp_coeFn)
  apply ((Lp.memLp R).const_mul B).mono'
    (((energyChartJet_continuousOn α W.field k i).mono (subset_closure.trans hs)).aestronglyMeasurable hΩ.measurableSet)
  filter_upwards [he, ae_restrict_mem hΩ.measurableSet] with z hz hzΩ
  rw [hz, Real.norm_eq_abs]
  cases i with
  | none => exact (hb W.field z hzΩ).1 k
  | some j => exact (hb W.field z hzΩ).2 k j

def energyChartJetLp {g : SmoothRiemannianMetric (model 3) M}
    {f : C^∞⟮model 3, M; ℝ⟯} (α : M) {Ω : Set V}
    (hΩ : IsOpen Ω) (hc : IsCompact (closure Ω))
    (hs : closure Ω ⊆ toEuclidean (E := Base) '' (extChartAt (model 3) α).target)
    (W : VectorEnergyTest g f) (k : Fin 3) (i : Option (Fin dim)) :
    Lp ℝ 2 (volume.restrict Ω) := (energyChartJet_memLp α hΩ hc hs W k i).toLp _

theorem energyChartJetLp_coeFn {g : SmoothRiemannianMetric (model 3) M}
    {f : C^∞⟮model 3, M; ℝ⟯} (α : M) {Ω : Set V}
    (hΩ : IsOpen Ω) (hc : IsCompact (closure Ω))
    (hs : closure Ω ⊆ toEuclidean (E := Base) '' (extChartAt (model 3) α).target)
    (W : VectorEnergyTest g f) (k : Fin 3) (i : Option (Fin dim)) :
    (energyChartJetLp α hΩ hc hs W k i : V → ℝ) =ᵐ[volume.restrict Ω] energyChartJet α W.field k i :=
  MemLp.coeFn_toLp _

theorem steady_energyChartJetLp_bound {g : SmoothRiemannianMetric (model 3) M}
    {f : C^∞⟮model 3, M; ℝ⟯} {κ : ℝ} (h : SteadyNoncollapsed3 g f κ)
    (α : M) {Ω : Set V} (hΩ : IsOpen Ω) (hc : IsCompact (closure Ω))
    (hs : closure Ω ⊆ toEuclidean (E := Base) '' (extChartAt (model 3) α).target) :
    ∃ C : ℝ, 0 ≤ C ∧ ∀ W : VectorEnergyTest g f, ∀ k i,
      ‖energyChartJetLp α hΩ hc hs W k i‖ ≤ C * ‖W‖ := by
  obtain ⟨B, hB, hb⟩ := exists_energy_chart_majorant g f α hc hs
  obtain ⟨K, hK, hKb⟩ := steady_energy_amplitude_bound h
  let R := chartRestrictionLp g α hΩ.measurableSet hc hs 2
  refine ⟨B * ‖R‖ * K, by positivity, fun W k i => ?_⟩
  have he : (R W.amplitudeLp : V → ℝ) =ᵐ[volume.restrict Ω] fun z => vectorEnergyAmplitude g f W.field
      ((extChartAt (model 3) α).symm ((toEuclidean (E := Base)).symm z)) :=
    (chartRestrictionLp_coeFn g α hΩ.measurableSet hc hs 2 W.amplitudeLp).trans
      (ae_chartInverse_of_ae g α hΩ.measurableSet hc hs W.amplitudeLp_coeFn)
  have hn : ‖energyChartJetLp α hΩ hc hs W k i‖ ≤ B * ‖R W.amplitudeLp‖ := by
    apply Lp.norm_le_mul_norm_of_ae_le_mul
    filter_upwards [energyChartJetLp_coeFn α hΩ hc hs W k i, he,
      ae_restrict_mem hΩ.measurableSet] with z hz hzR hzΩ
    rw [hz, hzR, Real.norm_eq_abs, Real.norm_eq_abs,
      abs_of_nonneg (show 0 ≤ vectorEnergyAmplitude g f W.field
        ((extChartAt (model 3) α).symm ((toEuclidean (E := Base)).symm z)) from Real.sqrt_nonneg _)]
    cases i with
    | none => exact (hb W.field z hzΩ).1 k
    | some j => exact (hb W.field z hzΩ).2 k j
  calc
    _ ≤ B * ‖R W.amplitudeLp‖ := hn
    _ ≤ B * (‖R‖ * ‖W.amplitudeLp‖) := mul_le_mul_of_nonneg_left (R.le_opNorm _) hB
    _ ≤ B * (‖R‖ * (K * ‖W‖)) := mul_le_mul_of_nonneg_left
      (mul_le_mul_of_nonneg_left (hKb W) (norm_nonneg _)) hB
    _ = _ := by ring

def energyChartJetMap {g : SmoothRiemannianMetric (model 3) M}
    {f : C^∞⟮model 3, M; ℝ⟯} {κ : ℝ} (h : SteadyNoncollapsed3 g f κ)
    (α : M) {Ω : Set V} (hΩ : IsOpen Ω) (hc : IsCompact (closure Ω))
    (hs : closure Ω ⊆ toEuclidean (E := Base) '' (extChartAt (model 3) α).target)
    (k : Fin 3) (i : Option (Fin dim)) : VectorEnergyTest g f →L[ℝ] Lp ℝ 2 (volume.restrict Ω) := by
  let L : VectorEnergyTest g f →ₗ[ℝ] Lp ℝ 2 (volume.restrict Ω) :=
    { toFun := fun W => energyChartJetLp α hΩ hc hs W k i
      map_add' := fun U W => by
        apply Lp.ext
        filter_upwards [energyChartJetLp_coeFn α hΩ hc hs (U + W) k i,
          energyChartJetLp_coeFn α hΩ hc hs U k i, energyChartJetLp_coeFn α hΩ hc hs W k i,
          Lp.coeFn_add (energyChartJetLp α hΩ hc hs U k i) (energyChartJetLp α hΩ hc hs W k i),
          ae_restrict_mem hΩ.measurableSet] with z hsum hU hW hadd hz
        rw [hadd, Pi.add_apply, hsum, hU, hW]
        exact energyChartJet_add α U.field W.field k i (hs (subset_closure hz))
      map_smul' := fun c W => by
        apply Lp.ext
        filter_upwards [energyChartJetLp_coeFn α hΩ hc hs (c • W) k i,
          energyChartJetLp_coeFn α hΩ hc hs W k i,
          Lp.coeFn_smul c (energyChartJetLp α hΩ hc hs W k i),
          ae_restrict_mem hΩ.measurableSet] with z hsm hW hsLp hz
        change (energyChartJetLp α hΩ hc hs (c • W) k i : V → ℝ) z =
          (c • energyChartJetLp α hΩ hc hs W k i : Lp ℝ 2 (volume.restrict Ω)) z
        rw [hsLp, Pi.smul_apply, smul_eq_mul, hsm, hW]
        exact energyChartJet_smul α W.field c k i (hs (subset_closure hz)) }
  let b := steady_energyChartJetLp_bound h α hΩ hc hs
  exact L.mkContinuous b.choose (fun W => b.choose_spec.2 W k i)

/-- The local value/derivative operator on the actual Hilbert completion. -/
def energyChartRealization {g : SmoothRiemannianMetric (model 3) M}
    {f : C^∞⟮model 3, M; ℝ⟯} {κ : ℝ} (h : SteadyNoncollapsed3 g f κ)
    (α : M) {Ω : Set V} (hΩ : IsOpen Ω) (hc : IsCompact (closure Ω))
    (hs : closure Ω ⊆ toEuclidean (E := Base) '' (extChartAt (model 3) α).target)
    (k : Fin 3) (i : Option (Fin dim)) : VectorEnergySpace g f →L[ℝ] Lp ℝ 2 (volume.restrict Ω) :=
  (energyChartJetMap h α hΩ hc hs k i).extend VectorEnergyTest.toEnergy

theorem energyChartRealization_test {g : SmoothRiemannianMetric (model 3) M}
    {f : C^∞⟮model 3, M; ℝ⟯} {κ : ℝ} (h : SteadyNoncollapsed3 g f κ)
    (α : M) {Ω : Set V} (hΩ : IsOpen Ω) (hc : IsCompact (closure Ω))
    (hs : closure Ω ⊆ toEuclidean (E := Base) '' (extChartAt (model 3) α).target)
    (W : VectorEnergyTest g f) (k : Fin 3) (i : Option (Fin dim)) :
    energyChartRealization h α hΩ hc hs k i W.toEnergy = energyChartJetLp α hΩ hc hs W k i := by
  change (energyChartJetMap h α hΩ hc hs k i).extend VectorEnergyTest.toEnergy
    (VectorEnergyTest.toEnergy W) = _
  exact ContinuousLinearMap.extend_eq _
    (e := VectorEnergyTest.toEnergy (g := g) (f := f))
    UniformSpace.Completion.denseRange_coe
    (UniformSpace.Completion.isUniformInducing_coe (VectorEnergyTest g f)) W

end BryantVerification.VectorTransport
