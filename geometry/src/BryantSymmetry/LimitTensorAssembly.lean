import BryantSymmetry.LimitTensorNorm
import BryantSymmetry.FlowedTensorTimeBound

/-! The limit tensor field of the transported kernel tensors, for base points with levels
`σ r n` and convergent ratios of the normalizations.

For base points `y n` with levels `σ r n` up to a constant, ratios
`c n = (r n/C) R(y n) → c > 0`, symmetric tensors `H n` in the kernel of the drift operator
with `|H n| ≤ B r n/u` on `{u ≤ r n}`, and half-line Cheeger–Gromov–Hamilton data `co` of
`steadyNormalizedSeq h p y` over a complete reference metric on a connected limit:

**`steady_cgh_limit_tensor`**: with `T = 1 - σ` there are a sequence of windows covering the
limit manifold over the accepted times `(-c T, 0)`, a subsequence `s` of the indices of the
data and a family `A t` of smooth two-tensor fields on the limit manifold such that

* the components of `A` in the windows are smooth and are the `C^∞` limits on compact sets
  of the components of the transported tensors along `s`;
* `(t, x) ↦ A t x` is smooth on `(-c T, 0) × P.M` as a map into the bundle of two-tensors;
* at every time of `(-c T, 0)`, every point and for all vectors the readings of the
  transported tensors converge to the values of `A`, the values are symmetric, and
  `∂_t A = Δ_L A` with the Lichnerowicz Laplacian of the limit metric;
* the norms `|H|_g` at the flowed images of the point converge to the norm of `A` in the
  limit metric, and this norm is at most `2B/(1 - (T + t/c))` (the bound `2B/(1 - s)` at the
  level time `s = T + t/c`). -/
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

/-- **The limit tensor field of the transported kernel tensors**: covering windows, one
subsequence, a jointly smooth symmetric family of two-tensor fields on the limit manifold
solving the tensor heat equation of the limit metrics, with the norms of the kernel tensors
converging to its norm and the bound `2B/(1 - (T + t/c))`. -/
theorem steady_cgh_limit_tensor (h : SteadyNoncollapsed3 g f κ) (p : M)
    {b B C σ k₀ c T : ℝ} (hb : 0≤b) (hB : 0≤B) (hC : 0<C) (hσ : σ ∈ Ioo (0:ℝ) 1)
    (hT : 1 - σ = T) (hc : 0 < c)
    (hid : ∀ z, metricScalarAt g z + g.inner z (gradFun g f z) (gradFun g f z) = C)
    (hR : ∀ z, 0 ≤ metricScalarAt g z ∧ metricScalarAt g z ≤ b/shiftedPotential f p z)
    {r : ℕ → ℝ} (hr : Tendsto r atTop atTop) (hp : ∀ n, 0 < r n) (y : ℕ → M)
    (hlev : ∀ n, |shiftedPotential f p (y n) - σ*r n| ≤ k₀)
    (hratio : Tendsto (fun n => r n/C*metricScalarAt g (y n)) atTop (𝓝 c))
    (H : ℕ → Tensor0SField (I := model 3) (M := M) (n := ∞) 2)
    (hH : ∀ n z, shiftedPotential f p z ≤ r n →
      metricTensorNorm g (H n) z ≤ B*r n/shiftedPotential f p z)
    (hH0 : ∀ k, tensorDriftField g f (H k) = 0)
    (hsym : ∀ (n : ℕ) (z : M) (v w : TangentSpace (model 3) z),
      H n z (vec2 v w) = H n z (vec2 w v))
    {P : PointedRiemannianManifold.{u,0,0} I3} {phi : ℕ → ℕ} (hphi : StrictMono phi)
    (Phi : PointedCGHMaps (steadyNormalizedSeq h p y) P phi)
    (R₀ : SmoothRiemannianMetric I3 P.M) (hR₀ : RiemannianMetricComplete R₀)
    (bf : BumpFamily Phi) (hsrc : SourceIsSigmaCompact Phi) (htgt : TargetIsSigmaCompact Phi)
    (co : HalfLineMetricConvergenceData Phi R₀ bf hsrc htgt) (hconn : ConnectedSpace P.M) :
    ∃ (W : ℕ → CGHTensorWindow co (-(c*T))) (s : ℕ → ℕ)
      (A : ℝ → Tensor0SField (I := model 3) (M := P.M) (n := ∞) 2), StrictMono s ∧
      (∀ x : P.M, ∃ i, x ∈ (extChartAt (model 3) (W i).α).source ∧
        ∀ z : ST3, (stCoord z).1 ∈ Ioo (-(c*T)) (0:ℝ) →
          (stCoord z).2 = extChartAt (model 3) (W i).α x → z ∈ (W i).U) ∧
      (∀ i ab, ContDiffOn ℝ ∞ (tensorComponent (W i).α A ab) (W i).U ∧
        MapCInfConvergenceOnCompacts (W i).U
          (fun k => windowComponent h p y co (W i) H (s k) ab)
          (tensorComponent (W i).α A ab)) ∧
      (∀ q : ℝ × P.M, q.1 ∈ Ioo (-(c*T)) (0:ℝ) →
        ContMDiffAt (𝓘(ℝ, ℝ).prod (model 3))
          ((model 3).prod 𝓘(ℝ, Tensor0SModel 2 ℝ (Model 3))) ∞
          (fun q : ℝ × P.M => TotalSpace.mk' (Tensor0SModel 2 ℝ (Model 3))
            (E := fun x : P.M => Tensor0SSpace 2 (model 3) x) q.2 (A q.1 q.2)) q) ∧
      (∀ t ∈ Ioo (-(c*T)) (0:ℝ), ∀ (x : P.M) (v w : Model 3),
        Tendsto (fun k => dataReading h p y Phi H (co.φ (s k)) t x v w) atTop
            (𝓝 (A t x (vec2 v w))) ∧
          A t x (vec2 v w) = A t x (vec2 w v) ∧
          HasDerivAt (fun τ => A τ x (vec2 v w))
            (tensorLichnerowiczAt (supMetric (co.gInf t)) (A t) x v w) t) ∧
      ∀ t ∈ Ioo (-(c*T)) (0:ℝ), ∀ x : P.M,
        Tendsto (fun k => metricTensorNorm g (H (phi (co.φ (s k))))
            ((tensorSequenceFlow h).phi ((metricScalarAt g (y (phi (co.φ (s k)))))⁻¹ * t)
              (Phi.map (co.φ (s k)) x))) atTop
          (𝓝 (metricTensorNorm (supMetric (co.gInf t)) (A t) x)) ∧
        metricTensorNorm (supMetric (co.gInf t)) (A t) x ≤ 2*B/(1 - (T + t/c)) := by
  subst hT
  have h1σ : 0 < 1 - σ := sub_pos.mpr hσ.2
  obtain ⟨W, hcov⟩ := exists_covering_windows co (-(c*(1-σ)))
  obtain ⟨s, vlim, hs, hv⟩ := steady_cgh_tensor_common_subsequence h p hb hB hC hσ hid hR hr hp
    y hlev hratio H hH hH0 hphi hR₀ co hconn le_rfl W
  obtain ⟨A, hjoint, hpt, hcompA⟩ := exists_limit_tensor_field h p y Phi co H W hs vlim
    (fun i ab => (hv i ab).2) (fun i ab => (hv i ab).1) hcov
  have hAsm : ∀ i ab, ContDiffOn ℝ ∞ (tensorComponent (W i).α A ab) (W i).U := fun i ab =>
    ((hv i ab).1).congr fun z hz => hcompA i ab z hz
  have hAconv : ∀ i ab, MapCInfConvergenceOnCompacts (W i).U
      (fun k => windowComponent h p y co (W i) H (s k) ab) (tensorComponent (W i).α A ab) :=
    fun i ab => ((hv i ab).2).congr (W i).isOpen (fun k z _ => rfl)
      (fun z hz => hcompA i ab z hz)
  refine ⟨W, s, A, hs, hcov, fun i ab => ⟨hAsm i ab, hAconv i ab⟩, hjoint, ?_, ?_⟩
  · intro t ht x v w
    obtain ⟨i, hxs, hxU⟩ := hcov x
    have hz : stCoord.symm (t, extChartAt (model 3) (W i).α x) ∈ (W i).U :=
      hxU _ (by rw [stCoord.apply_symm_apply]; exact ht) (by rw [stCoord.apply_symm_apply])
    refine ⟨hpt t ht x v w,
      limit_tensor_symm h p y Phi co H hsym A (fun v w => hpt t ht x v w) v w, ?_⟩
    have key : ∀ (t' : ℝ) (x' : P.M),
        (stCoord (stCoord.symm (t, extChartAt (model 3) (W i).α x))).1 = t' →
        (extChartAt (model 3) (W i).α).symm
          (stCoord (stCoord.symm (t, extChartAt (model 3) (W i).α x))).2 = x' →
        ∀ v' w' : TangentSpace (model 3) x', HasDerivAt (fun τ => A τ x' (vec2 v' w'))
          (tensorLichnerowiczAt (supMetric (co.gInf t')) (A t') x' v' w') t' := by
      rintro _ _ rfl rfl v' w'
      exact limit_tensor_field_heat h p y Phi co H hH0 (W i) hs A (hAsm i) (hAconv i) hz v' w'
    exact key t x (by rw [stCoord.apply_symm_apply])
      (by rw [stCoord.apply_symm_apply]
          exact (extChartAt (model 3) (W i).α).left_inv hxs) v w
  · intro t ht x
    obtain ⟨i, hxs, hxU⟩ := hcov x
    have hz : stCoord.symm (t, extChartAt (model 3) (W i).α x) ∈ (W i).U :=
      hxU _ (by rw [stCoord.apply_symm_apply]; exact ht) (by rw [stCoord.apply_symm_apply])
    have hnt : Tendsto (fun k => metricTensorNorm g (H (phi (co.φ (s k))))
        ((tensorSequenceFlow h).phi ((metricScalarAt g (y (phi (co.φ (s k)))))⁻¹ * t)
          (Phi.map (co.φ (s k)) x))) atTop
        (𝓝 (metricTensorNorm (supMetric (co.gInf t)) (A t) x)) := by
      have key : ∀ (t' : ℝ) (x' : P.M),
          (stCoord (stCoord.symm (t, extChartAt (model 3) (W i).α x))).1 = t' →
          (extChartAt (model 3) (W i).α).symm
            (stCoord (stCoord.symm (t, extChartAt (model 3) (W i).α x))).2 = x' →
          Tendsto (fun k => metricTensorNorm g (H (phi (co.φ (s k))))
            ((tensorSequenceFlow h).phi ((metricScalarAt g (y (phi (co.φ (s k)))))⁻¹ * t')
              (Phi.map (co.φ (s k)) x'))) atTop
            (𝓝 (metricTensorNorm (supMetric (co.gInf t')) (A t') x')) := by
        rintro _ _ rfl rfl
        exact window_norm_tendsto h p y Phi co H (W i) hs A hz
          (fun ab => tendsto_of_cInf (hAconv i ab) hz)
      exact key t x (by rw [stCoord.apply_symm_apply])
        (by rw [stCoord.apply_symm_apply]
            exact (extChartAt (model 3) (W i).α).left_inv hxs)
    refine ⟨hnt, ?_⟩
    obtain ⟨a, ha⟩ : ∃ a : ℝ, a = -t/(1-σ) := ⟨_, rfl⟩
    have ha1 : a*(1-σ) = -t := by
      rw [ha]
      field_simp
    have ha0 : 0 < a := by
      rw [ha]
      exact div_pos (by linarith [ht.2]) h1σ
    have hac : a < c := by
      rw [ha, div_lt_iff₀ h1σ]
      linarith [ht.1]
    obtain ⟨clo, hclodef⟩ : ∃ clo : ℝ, clo = (c + a)/2 := ⟨_, rfl⟩
    have hclo : 0 < clo := by rw [hclodef]; linarith
    have hcloc : clo < c := by rw [hclodef]; linarith
    have haclo : a < clo := by rw [hclodef]; linarith
    obtain ⟨δ, hδdef⟩ : ∃ δ : ℝ, δ = (1-σ)*(1 - a/clo) := ⟨_, rfl⟩
    have hδ : 0 < δ := by
      rw [hδdef]
      have h2 : a/clo < 1 := (div_lt_one hclo).mpr haclo
      exact mul_pos h1σ (by linarith)
    have h3 : clo*(1 - a/clo) = clo - a := by
      field_simp
    have h4 : clo*((1-σ)-δ) = -t := by
      rw [hδdef]
      have h5 : clo*((1-σ) - (1-σ)*(1 - a/clo)) = (1-σ)*(clo - clo*(1 - a/clo)) := by ring
      rw [h5, h3]
      linarith [ha1]
    have ht' : t ∈ Icc (-(clo*((1-σ)-δ))) (0:ℝ) := ⟨by rw [h4]; linarith, ht.2.le⟩
    have hev := steady_cgh_tensor_norm_bound_at_times h p hb hB hC hσ hclo hδ hid hR hr hp y hlev
      ((hratio.eventually (lt_mem_nhds hcloc)).mono fun n hn => hn.le) H hH hphi Phi R₀ hR₀ bf
      hsrc htgt co hconn (isCompact_singleton (x := x))
    have hev' : ∀ᶠ k in atTop, metricTensorNorm g (H (phi (co.φ (s k))))
        ((tensorSequenceFlow h).phi ((metricScalarAt g (y (phi (co.φ (s k)))))⁻¹ * t)
          (Phi.map (co.φ (s k)) x)) ≤
        2*B/(1 - ((1-σ) + t/(r (phi (co.φ (s k)))/C*
          metricScalarAt g (y (phi (co.φ (s k))))))) :=
      (hs.tendsto_atTop.eventually hev).mono fun k hk => hk t ht' x rfl
    have hidx : Tendsto (fun k => phi (co.φ (s k))) atTop atTop :=
      hphi.tendsto_atTop.comp (co.strictMono.tendsto_atTop.comp hs.tendsto_atTop)
    have hrat : Tendsto (fun k => r (phi (co.φ (s k)))/C*
        metricScalarAt g (y (phi (co.φ (s k))))) atTop (𝓝 c) := hratio.comp hidx
    have hden : 1 - ((1-σ) + t/c) ≠ 0 := by
      have h6 : t/c ≤ 0 := div_nonpos_of_nonpos_of_nonneg ht.2.le hc.le
      linarith [hσ.1]
    have hbd : Tendsto (fun k => 2*B/(1 - ((1-σ) + t/(r (phi (co.φ (s k)))/C*
        metricScalarAt g (y (phi (co.φ (s k)))))))) atTop (𝓝 (2*B/(1 - ((1-σ) + t/c)))) :=
      tendsto_const_nhds.div (tendsto_const_nhds.sub
        (tendsto_const_nhds.add (tendsto_const_nhds.div hrat hc.ne'))) hden
    exact le_of_tendsto_of_tendsto hnt hbd hev'

end BryantVerification.TensorChart
