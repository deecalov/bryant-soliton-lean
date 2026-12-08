import BryantSymmetry.CGHExtensionChartFlow

/-! Interior estimates of all orders for the transported soliton tensors on the source
domains of half-line Cheeger–Gromov–Hamilton data.

The transfer theorem of Part 30 (`tensorComponent_jet_bounds_transfer`) is applied to the
tensors of Part 32. For half-line data `co` of the accepted sequence
`steadyNormalizedSeq h p x`, a chart at `α` of the limit manifold, a window `U` of negative
times (`CGHWindow`, Part 33) and tensors `H k` in the kernel of the drift operator, the
tensors on the source domains of the tail are

`cghWindowTensor h p x Phi ρ H n t = cghSupTensor Phi (ρ n) (steadyNativeTensor h r (H (phi (ρ n))) t)`,

`r = (metricScalarAt g (x (phi (ρ n))))⁻¹`, `ρ n = co.φ (N + n)`. All hypotheses of the
transfer theorem are discharged except the bound for the norms, which is stated on the
soliton: the norms of `H` at the flowed image points are eventually bounded near every point
of the window.

* `cghWindow_germ`: the Gram germs of the extension and of the source metric coincide over
  a window (accepted `cgh_metric_coordinate_germ`);
* `steady_cgh_tensor_locBdd`: the components are eventually locally bounded;
* **`steady_cgh_tensor_jet_bounds`**: all `iteratedFDeriv` of the components are eventually
  bounded on compact subsets of the window;
* **`steady_cgh_tensor_smooth_subsequence`**: a subsequence of the components converges in
  `C^∞` on compact subsets of the window to smooth functions. -/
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
local notation "Idx" => Fin (Module.finrank ℝ (Model 3))
attribute [local instance] PointedRiemannianManifold.topology PointedRiemannianManifold.charted
  PointedRiemannianManifold.smooth PointedRiemannianManifold.t2 PointedRiemannianManifold.sigmaCompact
attribute [local instance] PointedFlowData.topology PointedFlowData.charted
  PointedFlowData.smooth PointedFlowData.t2 PointedFlowData.sigmaCompact
attribute [local instance] sourceDomTop sourceDomCharted sourceDomSmooth sourceDomT2
  targetDomTop targetDomCharted targetDomSmooth targetDomT2 cghSupCharted cghSup_isManifold

section General
variable {X : PointedFlowSeq.{u,0,0} (I := I3)} {P : PointedRiemannianManifold.{u,0,0} I3}
  {phi : ℕ → ℕ} (Phi : PointedCGHMaps X P phi) (R : SmoothRiemannianMetric I3 P.M)
  (bf : BumpFamily Phi) (hsrc : SourceIsSigmaCompact Phi) (htgt : TargetIsSigmaCompact Phi)

/-- **The Gram germs of the extension and of the source metric coincide over a window.** -/
theorem cghWindow_germ {ρ : ℕ → ℕ} {α : P.M} {U : Set ST3} (hw : CGHWindow Phi bf ρ α U)
    (n : ℕ) {z : ST3} (hz : z ∈ U) (i j : Idx) :
    chartGramOnE (supMetric (gSeqExt Phi R bf hsrc htgt (ρ n) (stCoord z).1)) α i j
        =ᶠ[𝓝 (stCoord z).2]
      chartGramOnE (supMetric (sourceMetric Phi hsrc htgt (ρ n) (stCoord z).1))
        (hw.centre Phi bf n) i j :=
  (cgh_metric_coordinate_germ Phi R bf hsrc htgt (ρ n) (hw.centre Phi bf n)
    (hw.target Phi bf n hz) (hw.core Phi bf n hz) (stCoord z).1 i j).symm

end General

variable {M : Type u} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M] [SigmaCompactSpace M]
  {g : SmoothRiemannianMetric (model 3) M} {f : C^∞⟮model 3,M;ℝ⟯} {κ : ℝ}
local notation "T₂" => Tensor0SField (I := model 3) (M := M) (n := ∞) 2
variable (h : SteadyNoncollapsed3 g f κ) (p : M) (x : ℕ → M)
  {P : PointedRiemannianManifold.{u,0,0} I3} {phi : ℕ → ℕ}
  (Phi : PointedCGHMaps (steadyNormalizedSeq h p x) P phi)

/-- The transported soliton tensors on the source domains of a tail `ρ`: the tensor
`H (phi (ρ n))` with the parabolic scale of the `n`-th term. -/
def cghWindowTensor (ρ : ℕ → ℕ) (H : ℕ → T₂) (n : ℕ) (t : ℝ) :
    Tensor0SField (I := model 3) (M := SourceDomain Phi (ρ n)) (n := ∞) 2 :=
  cghSupTensor Phi (ρ n)
    (steadyNativeTensor (M := M) h (metricScalarAt g (x (phi (ρ n))))⁻¹ (H (phi (ρ n))) t)

variable (R : SmoothRiemannianMetric I3 P.M) (bf : BumpFamily Phi)
  (hsrc : SourceIsSigmaCompact Phi) (htgt : TargetIsSigmaCompact Phi)
  (co : HalfLineMetricConvergenceData Phi R bf hsrc htgt)

/-- **The components of the transported soliton tensors are eventually locally bounded**
when the norms of the tensors at the flowed image points are. -/
theorem steady_cgh_tensor_locBdd (α : P.M) {U : Set ST3} (hUo : IsOpen U) (N : ℕ)
    (hU : ∀ z ∈ U, (stCoord z).1 ∈ Iio (0:ℝ) ∧ (stCoord z).2 ∈ (extChartAt (model 3) α).target)
    (hw : CGHWindow Phi bf (fun n => co.φ (N + n)) α U) (H : ℕ → T₂)
    (hnorm : ∀ z₀ ∈ U, ∃ ρ : ℝ, 0 < ρ ∧ ∃ K : ℝ, ∀ᶠ n in atTop, ∀ z ∈ parabolicCylinder ρ,
      metricTensorNorm g (H (phi (co.φ (N + n))))
        ((tensorSequenceFlow h).phi
          ((metricScalarAt g (x (phi (co.φ (N + n)))))⁻¹ * (stCoord (z₀ + z)).1)
          (Phi.map (co.φ (N + n)) ((extChartAt (model 3) α).symm (stCoord (z₀ + z)).2))) ≤ K)
    (ab : J) :
    LocBdd U (fun n => tensorComponent (hw.centre Phi bf n)
      (cghWindowTensor h p x Phi (fun n => co.φ (N + n)) H n) ab) := by
  have D := cgh_extension_chartMetricFlow Phi R bf hsrc htgt co rfl α hUo N hU hw
  refine tensorComponent_locBdd_transfer (Nf := fun n => SourceDomain Phi (co.φ (N + n))) hUo D
    (fun n t => supMetric (sourceMetric Phi hsrc htgt (co.φ (N + n)) t))
    (fun n t => cghWindowTensor h p x Phi (fun n => co.φ (N + n)) H n t)
    (fun n => hw.centre Phi bf n)
    (fun n z hz i j => cghWindow_germ Phi R bf hsrc htgt hw n hz i j) ?_ ab
  intro z₀ hz₀
  obtain ⟨ρ, hρ, K, hK⟩ := hnorm z₀ hz₀
  obtain ⟨ρ₀, hρ₀, -, hsub⟩ := exists_cylinder_subset hUo hz₀
  refine ⟨min ρ₀ ρ, lt_min hρ₀ hρ, K, hK.mono fun n hn z hz => ?_⟩
  have hz0 := cylinder_bounds
    (parabolicCylinder_mono (V := E3) (lt_min hρ₀ hρ).le (min_le_left ρ₀ ρ) hz)
  have hzU : z₀ + z ∈ U := hsub z hz0.1 hz0.2
  have hz1 := parabolicCylinder_mono (V := E3) (lt_min hρ₀ hρ).le (min_le_right ρ₀ ρ) hz
  have hval : (((extChartAt (model 3) (hw.centre Phi bf n)).symm (stCoord (z₀ + z)).2 :
      SourceDomain Phi (co.φ (N + n))) : P.M) =
        (extChartAt (model 3) α).symm (stCoord (z₀ + z)).2 :=
    cghSup_open_symm_val (sourceOpen Phi (co.φ (N + n))) (hw.centre Phi bf n)
      (hw.target Phi bf n hzU)
  have hnm := steady_cgh_tensor_norm h p x Phi hsrc htgt (H (phi (co.φ (N + n))))
    (co.φ (N + n)) (stCoord (z₀ + z)).1
    ((extChartAt (model 3) (hw.centre Phi bf n)).symm (stCoord (z₀ + z)).2)
  dsimp only at hnm
  rw [hval] at hnm
  exact hnm.le.trans (hn z hz1)

/-- **Interior estimates of all orders for the components of the transported soliton
tensors.** -/
theorem steady_cgh_tensor_jet_bounds (α : P.M) {U : Set ST3} (hUo : IsOpen U) (N : ℕ)
    (hU : ∀ z ∈ U, (stCoord z).1 ∈ Iio (0:ℝ) ∧ (stCoord z).2 ∈ (extChartAt (model 3) α).target)
    (hw : CGHWindow Phi bf (fun n => co.φ (N + n)) α U) (H : ℕ → T₂)
    (hH : ∀ k, tensorDriftField g f (H k) = 0)
    (hnorm : ∀ z₀ ∈ U, ∃ ρ : ℝ, 0 < ρ ∧ ∃ K : ℝ, ∀ᶠ n in atTop, ∀ z ∈ parabolicCylinder ρ,
      metricTensorNorm g (H (phi (co.φ (N + n))))
        ((tensorSequenceFlow h).phi
          ((metricScalarAt g (x (phi (co.φ (N + n)))))⁻¹ * (stCoord (z₀ + z)).1)
          (Phi.map (co.φ (N + n)) ((extChartAt (model 3) α).symm (stCoord (z₀ + z)).2))) ≤ K)
    (ab : J) (j : ℕ) {K : Set ST3} (hK : IsCompact K) (hKU : K ⊆ U) :
    ∃ C : ℝ, ∀ᶠ n in atTop, ∀ z ∈ K,
      ‖iteratedFDeriv ℝ j (tensorComponent (hw.centre Phi bf n)
        (cghWindowTensor h p x Phi (fun n => co.φ (N + n)) H n) ab) z‖ ≤ C := by
  have D := cgh_extension_chartMetricFlow Phi R bf hsrc htgt co rfl α hUo N hU hw
  exact tensorComponent_jet_bounds_transfer (Nf := fun n => SourceDomain Phi (co.φ (N + n))) hUo
    (fun n t => supMetric (gSeqExt Phi R bf hsrc htgt (co.φ (N + n)) t)) α
    (D.geometryClass hUo (D.elliptic hUo))
    (fun n t => supMetric (sourceMetric Phi hsrc htgt (co.φ (N + n)) t))
    (fun n t => cghWindowTensor h p x Phi (fun n => co.φ (N + n)) H n t)
    (fun n => hw.centre Phi bf n)
    (fun z hz => (hU z hz).2) (fun n z hz => hw.target Phi bf n hz)
    (fun n z hz i j => cghWindow_germ Phi R bf hsrc htgt hw n hz i j)
    (fun n ab => steady_cgh_tensor_component_smooth h p x Phi (co.φ (N + n)) _ _
      (hw.centre Phi bf n) (fun z hz => hw.target Phi bf n hz) ab)
    (fun n z _ v w => steady_cgh_tensor_PDE h p x Phi hsrc htgt (fun k => H (phi k))
      (fun k => hH (phi k)) (co.φ (N + n)) (stCoord z).1 _ v w)
    (fun ab => steady_cgh_tensor_locBdd h p x Phi R bf hsrc htgt co α hUo N hU hw H hnorm ab)
    ab j hK hKU

/-- **A subsequence of the components of the transported soliton tensors converges in `C^∞`
on compact subsets of the window to smooth functions.** -/
theorem steady_cgh_tensor_smooth_subsequence (α : P.M) {U : Set ST3} (hUo : IsOpen U) (N : ℕ)
    (hU : ∀ z ∈ U, (stCoord z).1 ∈ Iio (0:ℝ) ∧ (stCoord z).2 ∈ (extChartAt (model 3) α).target)
    (hw : CGHWindow Phi bf (fun n => co.φ (N + n)) α U) (H : ℕ → T₂)
    (hH : ∀ k, tensorDriftField g f (H k) = 0)
    (hnorm : ∀ z₀ ∈ U, ∃ ρ : ℝ, 0 < ρ ∧ ∃ K : ℝ, ∀ᶠ n in atTop, ∀ z ∈ parabolicCylinder ρ,
      metricTensorNorm g (H (phi (co.φ (N + n))))
        ((tensorSequenceFlow h).phi
          ((metricScalarAt g (x (phi (co.φ (N + n)))))⁻¹ * (stCoord (z₀ + z)).1)
          (Phi.map (co.φ (N + n)) ((extChartAt (model 3) α).symm (stCoord (z₀ + z)).2))) ≤ K) :
    ∃ (σ : ℕ → ℕ) (v : J → ST3 → ℂ), StrictMono σ ∧ ∀ ab, ContDiffOn ℝ ∞ (v ab) U ∧
      MapCInfConvergenceOnCompacts U
        (fun n => tensorComponent (hw.centre Phi bf (σ n))
          (cghWindowTensor h p x Phi (fun n => co.φ (N + n)) H (σ n)) ab) (v ab) := by
  have D := cgh_extension_chartMetricFlow Phi R bf hsrc htgt co rfl α hUo N hU hw
  have hsm : ∀ n ab, ContDiffOn ℝ ∞ (tensorComponent (hw.centre Phi bf n)
      (cghWindowTensor h p x Phi (fun n => co.φ (N + n)) H n) ab) U :=
    fun n ab => steady_cgh_tensor_component_smooth h p x Phi (co.φ (N + n)) _ _
      (hw.centre Phi bf n) (fun z hz => hw.target Phi bf n hz) ab
  exact tensorSystem_smooth_subsequence
    (fun n t => supMetric (gSeqExt Phi R bf hsrc htgt (co.φ (N + n)) t)) α hUo
    (D.geometryClass hUo (D.elliptic hUo))
    (fun n ab => tensorComponent (hw.centre Phi bf n)
      (cghWindowTensor h p x Phi (fun n => co.φ (N + n)) H n) ab) hsm
    (fun n _ hz ab => tensorComponent_heat_transfer
      (fun t => supMetric (gSeqExt Phi R bf hsrc htgt (co.φ (N + n)) t)) α
      (fun t => supMetric (sourceMetric Phi hsrc htgt (co.φ (N + n)) t))
      (fun t => cghWindowTensor h p x Phi (fun n => co.φ (N + n)) H n t)
      (hw.centre Phi bf n) hUo (fun z hz => (hU z hz).2)
      (fun z hz => hw.target Phi bf n hz)
      (fun z hz i j => cghWindow_germ Phi R bf hsrc htgt hw n hz i j) (hsm n)
      (fun z _ v w => steady_cgh_tensor_PDE h p x Phi hsrc htgt (fun k => H (phi k))
        (fun k => hH (phi k)) (co.φ (N + n)) (stCoord z).1 _ v w) hz ab)
    (fun ab => steady_cgh_tensor_locBdd h p x Phi R bf hsrc htgt co α hUo N hU hw H hnorm ab)

end BryantVerification.TensorChart
