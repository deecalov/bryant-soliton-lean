import BryantSymmetry.VectorEnergyCoordinates
import DifferentialGeometry.Analysis.Elliptic.MetricExtension

/-! Genuine globally smooth compact vector tests with prescribed coordinates
inside one chart. No compactness assumption on the manifold is used. -/
noncomputable section
set_option autoImplicit false
set_option backward.isDefEq.respectTransparency false
open Bundle Manifold Set Filter
open scoped Manifold ContDiff Topology

namespace BryantVerification.VectorTransport
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Connection
open BryantVerification.UpstreamAdapter BryantVerification.Killing
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace
set_option maxHeartbeats 600000

variable {M : Type*} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M]
local notation "Base" => Model 3
local notation "Euc" => EuclideanSpace ℝ (Fin (Module.finrank ℝ Base))

def energyChartPoint (α : M) (z : Euc) : M :=
  (extChartAt (model 3) α).symm ((toEuclidean (E := Base)).symm z)

def energyChartTestSupport (α : M) (ψ : Euc → Base) : Set M :=
  energyChartPoint α '' tsupport ψ

omit [IsManifold (model 3) ∞ M] [T2Space M] in
theorem energyChartPoint_mem_source (α : M) {z : Euc}
    (hz : z ∈ toEuclidean (E := Base) '' (extChartAt (model 3) α).target) :
    energyChartPoint α z ∈ (extChartAt (model 3) α).source := by
  obtain ⟨y, hy, rfl⟩ := hz
  simpa [energyChartPoint] using (extChartAt (model 3) α).map_target hy

omit [IsManifold (model 3) ∞ M] [T2Space M] in
theorem energyChartTestSupport_compact (α : M) {ψ : Euc → Base}
    (hψ : HasCompactSupport ψ)
    (hs : tsupport ψ ⊆ toEuclidean (E := Base) '' (extChartAt (model 3) α).target) :
    IsCompact (energyChartTestSupport α ψ) := by
  apply hψ.image_of_continuousOn
  apply (continuousOn_extChartAt_symm (I := model 3) α).comp
    (toEuclidean (E := Base)).symm.continuous.continuousOn
  intro z hz
  obtain ⟨y, hy, rfl⟩ := hs hz
  simpa using hy

omit [IsManifold (model 3) ∞ M] [T2Space M] in
theorem energyChartTestSupport_source (α : M) {ψ : Euc → Base}
    (hs : tsupport ψ ⊆ toEuclidean (E := Base) '' (extChartAt (model 3) α).target) :
    energyChartTestSupport α ψ ⊆ (extChartAt (model 3) α).source := by
  rintro x ⟨z, hz, rfl⟩
  exact energyChartPoint_mem_source α (hs hz)

def energyChartTestRaw (α : M) (ψ : Euc → Base) (x : M) : TangentSpace (model 3) x := by
  classical
  exact if x ∈ (extChartAt (model 3) α).source then
    trivFromE (model 3) α x (ψ (toEuclidean ((extChartAt (model 3) α) x))) else 0

omit [T2Space M] in
theorem energyChartTestRaw_support (α : M) (ψ : Euc → Base) :
    Function.support (energyChartTestRaw α ψ) ⊆ energyChartTestSupport α ψ := by
  classical
  intro x hx
  by_cases hs : x ∈ (extChartAt (model 3) α).source
  · have hn : ψ (toEuclidean ((extChartAt (model 3) α) x)) ≠ 0 := by
      intro hz
      exact hx (by simp only [energyChartTestRaw, if_pos hs, hz, map_zero])
    refine ⟨toEuclidean ((extChartAt (model 3) α) x), subset_tsupport _ hn, ?_⟩
    simp only [energyChartPoint, ContinuousLinearEquiv.symm_apply_apply]
    exact (extChartAt (model 3) α).left_inv hs
  · exact (hx (by simp only [energyChartTestRaw, if_neg hs])).elim

omit [T2Space M] in
theorem energyChartTestRaw_smoothOn (α : M) {ψ : Euc → Base} (hψ : ContDiff ℝ ∞ ψ) :
    ContMDiffOn (model 3) (model 3).tangent ∞ (T% (energyChartTestRaw α ψ))
      (extChartAt (model 3) α).source := by
  classical
  intro x hx
  let e := trivializationAt Base (TangentSpace (model 3)) α
  have hb : x ∈ e.baseSet := by
    exact chartLeviCivitaGoodSet_mem_baseSet
      ((mem_chartLeviCivitaGoodSet_iff_mem_extChartAt_source (I := model 3) α x).mpr hx)
  apply ContMDiffAt.contMDiffWithinAt
  rw [e.contMDiffAt_section_iff hb]
  have hcomp : ContMDiffAt (model 3) 𝓘(ℝ, Base) ∞
      (fun y : M => ψ (toEuclidean ((extChartAt (model 3) α) y))) x := by
    have hd : ContDiff ℝ ∞ (fun y : Base => ψ (toEuclidean y)) :=
      hψ.comp (toEuclidean (E := Base)).contDiff
    have hn : (chartAt Base α).source ∈ 𝓝 x := by
      rw [← extChartAt_source (I := model 3)]
      exact (isOpen_extChartAt_source (I := model 3) α).mem_nhds hx
    exact hd.contMDiff.contMDiffAt.comp x (contMDiffOn_extChartAt.contMDiffAt hn)
  apply hcomp.congr_of_eventuallyEq
  filter_upwards [(isOpen_extChartAt_source (I := model 3) α).mem_nhds hx] with y hy
  have hb' : y ∈ e.baseSet := by
    exact chartLeviCivitaGoodSet_mem_baseSet
      ((mem_chartLeviCivitaGoodSet_iff_mem_extChartAt_source (I := model 3) α y).mpr hy)
  simp only [energyChartTestRaw, if_pos hy]
  rw [← e.continuousLinearMapAt_apply_of_mem ℝ hb']
  exact trivToE_trivFromE (model 3) α hb' _

theorem energyChartTestRaw_smooth (α : M) {ψ : Euc → Base}
    (hψ : ContDiff ℝ ∞ ψ) (hc : HasCompactSupport ψ)
    (hs : tsupport ψ ⊆ toEuclidean (E := Base) '' (extChartAt (model 3) α).target) :
    ContMDiff (model 3) (model 3).tangent ∞ (T% (energyChartTestRaw α ψ)) := by
  intro x
  by_cases hx : x ∈ (extChartAt (model 3) α).source
  · exact (energyChartTestRaw_smoothOn α hψ).contMDiffAt
      ((isOpen_extChartAt_source (I := model 3) α).mem_nhds hx)
  · have hnot : x ∉ energyChartTestSupport α ψ := fun h => hx (energyChartTestSupport_source α hs h)
    have hz : ∀ᶠ y in 𝓝 x, energyChartTestRaw α ψ y = (0 : TangentSpace (model 3) y) := by
      filter_upwards [(energyChartTestSupport_compact α hc hs).isClosed.isOpen_compl.mem_nhds hnot]
        with y hy
      exact Function.notMem_support.mp (fun h => hy (energyChartTestRaw_support α ψ h))
    apply (contMDiff_zeroSection (𝕜 := ℝ) (F := Base) (E := TangentSpace (model 3))
      (IB := model 3)).contMDiffAt.congr_of_eventuallyEq
    exact hz.mono fun y hy => by change (⟨y, energyChartTestRaw α ψ y⟩ : TangentBundle (model 3) M) = ⟨y, 0⟩; rw [hy]

def energyChartTest (α : M) {ψ : Euc → Base}
    (hψ : ContDiff ℝ ∞ ψ) (hc : HasCompactSupport ψ)
    (hs : tsupport ψ ⊆ toEuclidean (E := Base) '' (extChartAt (model 3) α).target) :
    SmoothVectorField M := ⟨energyChartTestRaw α ψ, energyChartTestRaw_smooth α hψ hc hs⟩

theorem energyChartTest_tsupport (α : M) {ψ : Euc → Base}
    (hψ : ContDiff ℝ ∞ ψ) (hc : HasCompactSupport ψ)
    (hs : tsupport ψ ⊆ toEuclidean (E := Base) '' (extChartAt (model 3) α).target) :
    tsupport (energyChartTest α hψ hc hs : ∀ x, TangentSpace (model 3) x) ⊆
      energyChartTestSupport α ψ :=
  closure_minimal (energyChartTestRaw_support α ψ) (energyChartTestSupport_compact α hc hs).isClosed

theorem energyChartTest_coordinates (α : M) {ψ : Euc → Base}
    (hψ : ContDiff ℝ ∞ ψ) (hc : HasCompactSupport ψ)
    (hs : tsupport ψ ⊆ toEuclidean (E := Base) '' (extChartAt (model 3) α).target)
    {z : Euc} (hz : z ∈ toEuclidean (E := Base) '' (extChartAt (model 3) α).target) (k : Fin 3) :
    energyChartComponent α (energyChartTest α hψ hc hs) k z = ψ z k := by
  classical
  have hx := energyChartPoint_mem_source α hz
  have hb := chartLeviCivitaGoodSet_mem_baseSet
    ((mem_chartLeviCivitaGoodSet_iff_mem_extChartAt_source (I := model 3) α _).mpr hx)
  have hy : (toEuclidean (E := Base)).symm z ∈ (extChartAt (model 3) α).target := by
    obtain ⟨y, hy, rfl⟩ := hz
    simpa using hy
  change trivToE (model 3) α _ (energyChartTestRaw α ψ (energyChartPoint α z)) k = _
  unfold energyChartTestRaw
  rw [if_pos hx]
  have hr : toEuclidean ((extChartAt (model 3) α) (energyChartPoint α z)) = z := by
    change toEuclidean ((extChartAt (model 3) α)
      ((extChartAt (model 3) α).symm ((toEuclidean (E := Base)).symm z))) = z
    rw [(extChartAt (model 3) α).right_inv hy, ContinuousLinearEquiv.apply_symm_apply]
  rw [hr, trivToE_trivFromE (model 3) α hb]

end BryantVerification.VectorTransport
