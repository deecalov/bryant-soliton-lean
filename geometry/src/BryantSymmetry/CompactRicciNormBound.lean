import BryantSymmetry.WindowRicciNormLimit

/-! A bound for the limit gives an eventual bound on compact sets.

For the limit tensor field `A` of the kernel tensors along a subsequence `s` of the indices of
the data, with components converging in `C^∞` on the compact subsets of windows covering the
limit manifold:

* **`ricci_norm_eventually_le_on_compact`**: if, at an accepted time `t ∈ (lo, 0)`, the norm
  of `A t - β Ric` in the limit metric is at most `M₀` on a compact set `K` of the limit
  manifold, and `τ k → t`, then for every `ε > 0` eventually
  `|H - (β/R(y …)) Ric g|_g ≤ M₀ + ε` at the flowed images, at the times `τ k`, of all points
  of `K`.

The proof is by contradiction: points of `K` violating the bound along infinitely many
indices have a convergent subsequence; its limit lies in a window, and along moving points of
a window the norms converge (`window_ricci_norm_tendsto_moving`; the components converge at
the moving points because the convergence is uniform on a compact neighbourhood and the
limit is continuous). -/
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
open BryantVerification.CGHCoordinates BryantVerification.CylinderTensor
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
  targetDomTop targetDomCharted targetDomSmooth targetDomT2 cghSupCharted cghSup_isManifold

variable {M : Type u} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M] [SigmaCompactSpace M]
  {g : SmoothRiemannianMetric (model 3) M} {f : C^∞⟮model 3,M;ℝ⟯} {κ : ℝ}
variable (h : SteadyNoncollapsed3 g f κ) (p : M) (y : ℕ → M)
  {P : PointedRiemannianManifold.{u,0,0} I3} {phi : ℕ → ℕ}
  (Phi : PointedCGHMaps (steadyNormalizedSeq h p y) P phi)
  {R₀ : SmoothRiemannianMetric I3 P.M} {bf : BumpFamily Phi}
  {hsrc : SourceIsSigmaCompact Phi} {htgt : TargetIsSigmaCompact Phi}
  (co : HalfLineMetricConvergenceData Phi R₀ bf hsrc htgt) {lo : ℝ}
  (H : ℕ → Tensor0SField (I := model 3) (M := M) (n := ∞) 2)

/-- **A bound for the norm of the limit minus a multiple of the Ricci tensor on a compact set
gives an eventual bound for the kernel tensors at the flowed images of the set.** -/
theorem ricci_norm_eventually_le_on_compact (W : ℕ → CGHTensorWindow co lo) (s : ℕ → ℕ)
    (A : ℝ → Tensor0SField (I := model 3) (M := P.M) (n := ∞) 2)
    (hcover : ∀ x : P.M, ∃ i, x ∈ (extChartAt (model 3) (W i).α).source ∧
      ∀ z : ST3, (stCoord z).1 ∈ Ioo lo (0:ℝ) →
        (stCoord z).2 = extChartAt (model 3) (W i).α x → z ∈ (W i).U)
    (hcomp : ∀ i ab, ContDiffOn ℝ ∞ (tensorComponent (W i).α A ab) (W i).U ∧
      MapCInfConvergenceOnCompacts (W i).U
        (fun k => windowComponent h p y co (W i) H (s k) ab) (tensorComponent (W i).α A ab))
    (hs : StrictMono s) {K : Set P.M} (hK : IsCompact K) (β : ℝ) {τ : ℕ → ℝ} {t : ℝ}
    (ht : t ∈ Ioo lo (0:ℝ)) (hτ : Tendsto τ atTop (𝓝 t)) {M₀ : ℝ}
    (hM : ∀ X ∈ K, metricTensorNorm (supMetric (co.gInf t))
      (A t - β • metricRicci (supMetric (co.gInf t))) X ≤ M₀) {ε : ℝ} (hε : 0 < ε) :
    ∀ᶠ k in atTop, ∀ X ∈ K, metricTensorNorm g
        (H (phi (co.φ (s k))) -
          ((metricScalarAt g (y (phi (co.φ (s k)))))⁻¹ * β) • metricRicci g)
        ((tensorSequenceFlow h).phi ((metricScalarAt g (y (phi (co.φ (s k)))))⁻¹ * τ k)
          (Phi.map (co.φ (s k)) X)) ≤ M₀ + ε := by
  have : TopologicalSpace.MetrizableSpace P.M := Manifold.metrizableSpace I3 P.M
  by_contra hne
  rw [Filter.not_eventually] at hne
  have hfreq : ∃ᶠ k in atTop, ∃ X ∈ K, M₀ + ε < metricTensorNorm g
      (H (phi (co.φ (s k))) -
        ((metricScalarAt g (y (phi (co.φ (s k)))))⁻¹ * β) • metricRicci g)
      ((tensorSequenceFlow h).phi ((metricScalarAt g (y (phi (co.φ (s k)))))⁻¹ * τ k)
        (Phi.map (co.φ (s k)) X)) :=
    hne.mono fun k hk => by
      push Not at hk
      exact hk
  obtain ⟨φ, hφ, hbadφ⟩ := Filter.extraction_of_frequently_atTop hfreq
  choose X hXK hbad using hbadφ
  obtain ⟨a, haK, ψ, hψ, hXa⟩ := hK.tendsto_subseq hXK
  obtain ⟨i, hsrca, hcov⟩ := hcover a
  have hκ : StrictMono (fun n => φ (ψ n)) := hφ.comp hψ
  -- the points of space-time
  have hXc : Tendsto (fun n => extChartAt (model 3) (W i).α (X (ψ n))) atTop
      (𝓝 (extChartAt (model 3) (W i).α a)) :=
    (continuousAt_extChartAt' hsrca).tendsto.comp hXa
  have hτκ : Tendsto (fun n => τ (φ (ψ n))) atTop (𝓝 t) := hτ.comp hκ.tendsto_atTop
  have hζ : Tendsto (fun n => stCoord.symm (τ (φ (ψ n)),
      extChartAt (model 3) (W i).α (X (ψ n)))) atTop
      (𝓝 (stCoord.symm (t, extChartAt (model 3) (W i).α a))) :=
    (stCoord.symm.continuous.tendsto _).comp (hτκ.prodMk_nhds hXc)
  have hz : stCoord.symm (t, extChartAt (model 3) (W i).α a) ∈ (W i).U := by
    refine hcov _ ?_ ?_
    · rw [ContinuousLinearEquiv.apply_symm_apply]
      exact ht
    · rw [ContinuousLinearEquiv.apply_symm_apply]
  have hXsrc : ∀ᶠ n in atTop, X (ψ n) ∈ (extChartAt (model 3) (W i).α).source :=
    hXa.eventually (extChartAt_source_mem_nhds' hsrca)
  -- the components converge at the moving points
  obtain ⟨Kz, hKz, hzint, hKzU⟩ := exists_compact_subset (W i).isOpen hz
  have hcompm : ∀ ab, Tendsto (fun n => windowComponent h p y co (W i) H (s (φ (ψ n))) ab
      (stCoord.symm (τ (φ (ψ n)), extChartAt (model 3) (W i).α (X (ψ n))))) atTop
      (𝓝 (tensorComponent (W i).α A ab
        (stCoord.symm (t, extChartAt (model 3) (W i).α a)))) := by
    intro ab
    have hunif := tendstoUniformlyOn_of_cPConvergence
      (((hcomp i ab).2.comp_subseq hκ) Kz hKz hKzU 0)
    exact hunif.tendsto_comp
      (((hcomp i ab).1.continuousOn.mono hKzU) _ (interior_subset hzint))
      (tendsto_nhdsWithin_iff.mpr ⟨hζ, hζ.eventually (mem_interior_iff_mem_nhds.mp hzint)⟩)
  have hlim := window_ricci_norm_tendsto_moving h p y Phi co H (W i) A β
    (m := fun n => s (φ (ψ n))) (hs.tendsto_atTop.comp hκ.tendsto_atTop) hz hζ hcompm
  simp only [ContinuousLinearEquiv.apply_symm_apply] at hlim
  rw [(extChartAt (model 3) (W i).α).left_inv hsrca] at hlim
  have hge : ∀ᶠ n in atTop, M₀ + ε ≤ metricTensorNorm g
      (H (phi (co.φ (s (φ (ψ n))))) -
        ((metricScalarAt g (y (phi (co.φ (s (φ (ψ n)))))))⁻¹ * β) • metricRicci g)
      ((tensorSequenceFlow h).phi
        ((metricScalarAt g (y (phi (co.φ (s (φ (ψ n)))))))⁻¹ * τ (φ (ψ n)))
        (Phi.map (co.φ (s (φ (ψ n))))
          ((extChartAt (model 3) (W i).α).symm
            (extChartAt (model 3) (W i).α (X (ψ n)))))) := by
    filter_upwards [hXsrc] with n hn
    rw [(extChartAt (model 3) (W i).α).left_inv hn]
    exact (hbad (ψ n)).le
  have h1 := ge_of_tendsto hlim hge
  have h2 := hM a haK
  linarith

end BryantVerification.TensorChart
