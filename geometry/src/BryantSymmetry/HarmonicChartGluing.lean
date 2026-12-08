import BryantSymmetry.LocalDriftCompactness
import BryantSymmetry.SteadyGlobalCorrector

/-! Smooth bundle gluing of local zero-drift limits of one common sequence.
Agreement on overlaps is a consequence of uniqueness of the pointwise limit in each fiber. -/
noncomputable section
set_option autoImplicit false
set_option backward.isDefEq.respectTransparency false
open Set Filter Bundle Manifold
open scoped Topology ContDiff Manifold

namespace BryantVerification.VectorTransport
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Connection
open DifferentialGeometry.Geometry.Curvature DifferentialGeometry.Geometry.Operator
open BryantVerification.UpstreamAdapter BryantVerification.Killing BryantVerification.ParabolicLp
open BryantVerification.EllipticSystem
local notation "E" => Model 3
local notation "E3" => EuclideanSpace ℝ (Fin 3)
set_option maxHeartbeats 1600000
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace

def centeredModelHomeomorph (c : E) : E3 ≃ₜ E where
  toFun := centeredModelCoordinates c
  invFun := fun y => (euclideanModelCoordinates (EuclideanSpace.basisFun (Fin 3) ℝ)).symm (y - c)
  left_inv := by intro x; simp [centeredModelCoordinates]
  right_inv := by intro y; simp [centeredModelCoordinates]
  continuous_toFun := (centeredModelCoordinates_contDiff c).continuous
  continuous_invFun := (euclideanModelCoordinates (EuclideanSpace.basisFun (Fin 3) ℝ)).symm.continuous.comp
    (continuous_id.sub continuous_const)

theorem nondivergenceSystem_congr {a : E3 → Matrix (Fin 3) (Fin 3) ℝ}
    {B : Fin 3 → Fin 3 → Fin 3 → E3 → ℝ} {C : Fin 3 → Fin 3 → E3 → ℝ}
    {v w : Fin 3 → E3 → ℝ} {x : E3} (h : ∀ k, v k =ᶠ[𝓝 x] w k) (k : Fin 3) :
    nondivergenceSystem a B C v k x = nondivergenceSystem a B C w k x := by
  have hfirst (l i : Fin 3) : fderiv ℝ (v l) x (EuclideanSpace.single i 1) =
      fderiv ℝ (w l) x (EuclideanSpace.single i 1) := by rw [(h l).fderiv_eq]
  have hsecond (i j : Fin 3) : fderiv ℝ (fun y => fderiv ℝ (v k) y (EuclideanSpace.single j 1)) x
      (EuclideanSpace.single i 1) =
      fderiv ℝ (fun y => fderiv ℝ (w k) y (EuclideanSpace.single j 1)) x (EuclideanSpace.single i 1) := by
    have he : (fun y => fderiv ℝ (v k) y (EuclideanSpace.single j 1)) =ᶠ[𝓝 x]
        (fun y => fderiv ℝ (w k) y (EuclideanSpace.single j 1)) := by
      filter_upwards [(h k).fderiv (𝕜 := ℝ)] with y hy
      exact congrArg (fun L : E3 →L[ℝ] ℝ => L (EuclideanSpace.single j 1)) hy
    rw [he.fderiv_eq]
  simp only [nondivergenceSystem, classicalSource, hfirst, hsecond,
    fun l => (h l).self_of_nhds]

variable {M : Type*} [TopologicalSpace M] [ChartedSpace E M]
  [IsManifold (model 3) ∞ M] [T2Space M]
private local instance : ∀ x : M, NormedAddCommGroup (TangentSpace (model 3) x) :=
  fun _ => inferInstanceAs (NormedAddCommGroup E)
private local instance : ∀ x : M, NormedSpace ℝ (TangentSpace (model 3) x) :=
  fun _ => inferInstanceAs (NormedSpace ℝ E)

omit [T2Space M] in
/-- Smooth coordinates in a centered chart imply smoothness of the section at the point. -/
theorem section_smoothAt_of_centered (α : M) (c : E)
    (V : ∀ x : M, TangentSpace (model 3) x) (z : E3)
    (hy : centeredModelCoordinates c z ∈ (extChartAt (model 3) α).target)
    (hV : ∀ k, ContDiffAt ℝ ∞ (centeredComponent c (localVectorCoordinates α V) k) z) :
    ContMDiffAt (model 3) (model 3).tangent ∞ (T% V)
      ((extChartAt (model 3) α).symm (centeredModelCoordinates c z)) := by
  let y := centeredModelCoordinates c z
  let x := (extChartAt (model 3) α).symm y
  have hx := (extChartAt (model 3) α).map_target hy
  have hb := chartLeviCivitaGoodSet_mem_baseSet
    ((mem_chartLeviCivitaGoodSet_iff_mem_extChartAt_source (I := model 3) α x).mpr hx)
  have hc : ContDiffAt ℝ ∞ (fun z => localVectorCoordinates α V (centeredModelCoordinates c z)) z :=
    contDiffAt_pi.mpr hV
  have hi : ContDiff ℝ ∞ (fun y : E =>
      (euclideanModelCoordinates (EuclideanSpace.basisFun (Fin 3) ℝ)).symm (y-c)) :=
    (euclideanModelCoordinates (EuclideanSpace.basisFun (Fin 3) ℝ)).symm.contDiff.comp
      (contDiff_id.sub contDiff_const)
  have hiz : (euclideanModelCoordinates (EuclideanSpace.basisFun (Fin 3) ℝ)).symm (y-c) = z := by
    simp [y, centeredModelCoordinates]
  have hc' := hc
  rw [← hiz] at hc'
  have hback := hc'.comp y hi.contDiffAt
  have hu : ContDiffAt ℝ ∞ (localVectorCoordinates α V) y := by
    change ContDiffAt ℝ ∞ (fun t => localVectorCoordinates α V
      (centeredModelHomeomorph c ((centeredModelHomeomorph c).symm t))) y at hback
    simpa only [Homeomorph.apply_symm_apply] using hback
  have hchart : ContMDiffAt (model 3) 𝓘(ℝ, E) ∞ (extChartAt (model 3) α) x := by
    have hx' : x ∈ (chartAt E α).source := by rwa [extChartAt_source (I := model 3)] at hx
    exact (contMDiffOn_extChartAt (I := model 3) (x := α) (n := ∞) x hx').contMDiffAt
      ((chartAt E α).open_source.mem_nhds hx')
  have he : extChartAt (model 3) α x = y := (extChartAt (model 3) α).right_inv hy
  have hs : ContMDiffAt (model 3) 𝓘(ℝ, E) ∞
      (localVectorCoordinates α V ∘ extChartAt (model 3) α) x := by
    have hu' := hu
    rw [← he] at hu'
    exact (contMDiffAt_iff_contDiffAt.mpr hu').comp x hchart
  rw [contMDiffAt_section_iff_chartE (model 3) α V hb]
  apply hs.congr_of_eventuallyEq
  filter_upwards [(isOpen_extChartAt_source (I := model 3) α).mem_nhds hx] with q hq
  simp only [Function.comp_apply, localVectorCoordinates, (extChartAt (model 3) α).left_inv hq]

/-- **All local limits of the same sequence glue to one smooth zero-drift field.** -/
theorem glue_harmonic_chart_limits (g : SmoothRiemannianMetric (model 3) M)
    (f : C^∞⟮model 3,M;ℝ⟯) (W : ℕ → SmoothVectorField M)
    {ι : Type*} (α : ι → M) (c : ι → E) (r : ι → ℝ)
    (htarget : ∀ i z, z ∈ Metric.ball (0 : E3) (r i) →
      centeredModelCoordinates (c i) z ∈ (extChartAt (model 3) (α i)).target)
    (hcover : ∀ x : M, ∃ i z, z ∈ Metric.ball (0 : E3) (r i) ∧
      (extChartAt (model 3) (α i)).symm (centeredModelCoordinates (c i) z) = x)
    (hlim : ∀ i, ∃ w : Fin 3 → E3 → ℝ,
      (∀ k, ContDiffOn ℝ ∞ (w k) (Metric.ball 0 (r i))) ∧
      (∀ k z, z ∈ Metric.ball 0 (r i) → nondivergenceSystem (driftEuclideanPrincipal g (α i) (c i))
        (driftEuclideanFirst g f (α i) (c i)) (driftEuclideanZero g f (α i) (c i)) w k z = 0) ∧
      ∀ k z, z ∈ Metric.ball 0 (r i) → Tendsto
        (fun n => centeredComponent (c i) (localVectorCoordinates (α i) (W n)) k z)
          atTop (𝓝 (w k z))) :
    ∃ V : SmoothVectorField M, (∀ x, vectorDrift g f V x = 0) ∧
      ∀ x, Tendsto (fun n => metricFieldNorm g (W n - V) x) atTop (𝓝 0) := by
  classical
  choose w hw hpde hconv using hlim
  have hex : ∀ x : M, ∃ v : TangentSpace (model 3) x,
      Tendsto (fun n => W n x) atTop (𝓝 v) := by
    intro x
    obtain ⟨i, z, hz, rfl⟩ := hcover x
    let y := centeredModelCoordinates (c i) z
    let p := (extChartAt (model 3) (α i)).symm y
    have hy := htarget i z hz
    have hb := chartLeviCivitaGoodSet_mem_baseSet
      ((mem_chartLeviCivitaGoodSet_iff_mem_extChartAt_source (I := model 3) (α i) p).mpr
        ((extChartAt (model 3) (α i)).map_target hy))
    have ht : Tendsto (fun n => localVectorCoordinates (α i) (W n) y) atTop
        (𝓝 (fun k => w i k z)) := tendsto_pi_nhds.mpr fun k => hconv i k z hz
    refine ⟨trivFromE (model 3) (α i) p (fun k => w i k z), ?_⟩
    have hh := ((trivFromE (model 3) (α i) p).continuous.tendsto _).comp ht
    exact hh.congr fun n => trivFromE_trivToE (model 3) (α i) hb (W n p)
  choose V hV using hex
  have hcoord : ∀ i k z, z ∈ Metric.ball (0 : E3) (r i) →
      centeredComponent (c i) (localVectorCoordinates (α i) V) k z = w i k z := by
    intro i k z hz
    let p := (extChartAt (model 3) (α i)).symm (centeredModelCoordinates (c i) z)
    have ht := ((ContinuousLinearMap.proj k : E →L[ℝ] ℝ).continuous.tendsto _).comp
      (((trivToE (model 3) (α i) p).continuous.tendsto _).comp (hV p))
    exact tendsto_nhds_unique ht (hconv i k z hz)
  have hs : ContMDiff (model 3) (model 3).tangent ∞ (T% V) := by
    intro x
    obtain ⟨i, z, hz, rfl⟩ := hcover x
    refine section_smoothAt_of_centered (α i) (c i) V z (htarget i z hz) (fun k => ?_)
    apply ((hw i k).contDiffAt (Metric.isOpen_ball.mem_nhds hz)).congr_of_eventuallyEq
    filter_upwards [Metric.isOpen_ball.mem_nhds hz] with q hq
    exact hcoord i k q hq
  let Vs : SmoothVectorField M := ⟨V, hs⟩
  refine ⟨Vs, ?_, ?_⟩
  · intro x
    obtain ⟨i, z, hz, rfl⟩ := hcover x
    let y := centeredModelCoordinates (c i) z
    let p := (extChartAt (model 3) (α i)).symm y
    have hy := htarget i z hz
    have hb := chartLeviCivitaGoodSet_mem_baseSet
      ((mem_chartLeviCivitaGoodSet_iff_mem_extChartAt_source (I := model 3) (α i) p).mpr
        ((extChartAt (model 3) (α i)).map_target hy))
    have he : localVectorCoordinates (α i) (vectorDrift g f Vs) y = 0 := by
      ext k
      rw [← driftEuclideanSystem_eq g f (α i) (c i) Vs k z hy]
      have hq : ∀ l, centeredComponent (c i) (localVectorCoordinates (α i) Vs) l =ᶠ[𝓝 z] w i l := by
        intro l
        filter_upwards [Metric.isOpen_ball.mem_nhds hz] with q hq
        exact hcoord i l q hq
      rw [nondivergenceSystem_congr hq]
      exact hpde i k z hz
    have hh := congrArg (trivFromE (model 3) (α i) p) he
    change trivFromE (model 3) (α i) p (trivToE (model 3) (α i) p (vectorDrift g f Vs p)) = _ at hh
    rw [trivFromE_trivToE (model 3) (α i) hb, map_zero] at hh
    exact hh
  · intro x
    have hd : Tendsto (fun n => W n x - V x) atTop (𝓝 (0 : TangentSpace (model 3) x)) := by
      simpa only [sub_self] using (hV x).sub
        (tendsto_const_nhds : Tendsto (fun _ : ℕ => V x) atTop (𝓝 (V x)))
    have hc : Continuous (fun v : TangentSpace (model 3) x => Real.sqrt (g.inner x v v)) :=
      Real.continuous_sqrt.comp ((continuous_const.clm_apply continuous_id).clm_apply continuous_id)
    have hh := (hc.tendsto 0).comp hd
    simpa [metricFieldNorm, Vs, Function.comp_def] using hh

end BryantVerification.VectorTransport
