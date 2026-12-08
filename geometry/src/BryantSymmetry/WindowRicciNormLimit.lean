import BryantSymmetry.LimitTensorNorm
import BryantSymmetry.RicciTransportNorm
import BryantSymmetry.ChartRicciMoving

/-! The norms of the kernel tensors minus multiples of the Ricci tensor converge along moving
points of a window.

`window_norm_tendsto` (Part 36) gives, at a fixed point of a window, the convergence of the
norms `|H|_g` at the flowed images of the point to the norm of the limit tensor field. For
the bound on the necks (item (g)) three things are added: a multiple of the Ricci tensor is
subtracted, the index runs over an arbitrary sequence tending to infinity, and the point of
space-time moves with the index.

* `matNorm`, `metricTensorNorm_eq_matNorm`, `matNorm_tendsto`: the norm of a covariant
  two-tensor through its matrix and the inverse metric matrix in a chart, as a continuous
  function of the two matrices;
* `chartMatrix_sub_smul`: the matrix of `A - β B`;
* **`window_ricci_norm_tendsto_moving`**: for a window `W`, indices `m j → ∞` of the data and
  points `ζ j → z ∈ W.U` at which the components of the transported tensors converge to the
  components of `A` at `z`, the norms on the soliton of
  `H (phi (co.φ (m j))) - (β/R(y …)) Ric g` at the flowed images of the points of `ζ j`
  converge to the norm, in the limit metric of the time of `z`, of `A - β Ric` at the point
  of `z`. The norm on the soliton is the norm of the transported tensor minus `β` times the
  Ricci tensor of the source metric (`steady_cgh_ricci_subtracted_norm`); the inverse metric
  matrices and the Ricci matrices of the source metrics are those of the extensions (equal
  Gram germs) and converge along moving points (`localInv_tendsto_moving`,
  `ricciMatrix_tendsto_moving`). -/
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
local notation "M3" => Matrix (Fin 3) (Fin 3) ℝ
local notation "J" => Fin 3 × Fin 3
attribute [local instance] PointedRiemannianManifold.topology PointedRiemannianManifold.charted
  PointedRiemannianManifold.smooth PointedRiemannianManifold.t2 PointedRiemannianManifold.sigmaCompact
attribute [local instance] PointedFlowData.topology PointedFlowData.charted
  PointedFlowData.smooth PointedFlowData.t2 PointedFlowData.sigmaCompact
attribute [local instance] sourceDomTop sourceDomCharted sourceDomSmooth sourceDomT2
  targetDomTop targetDomCharted targetDomSmooth targetDomT2 cghSupCharted cghSup_isManifold

/-- The norm of a covariant two-tensor with the matrix `T` for the inverse metric matrix
`Gi`. -/
def matNorm (Gi T : M3) : ℝ :=
  Real.sqrt (∑ i : Fin 3, ∑ j : Fin 3, ∑ k : Fin 3, ∑ l : Fin 3, Gi i k * Gi j l * T i j * T k l)

/-- The norm is continuous in the two matrices. -/
theorem matNorm_tendsto {Gi : ℕ → M3} {Gi0 : M3} {T : ℕ → M3} {T0 : M3}
    (hG : Tendsto Gi atTop (𝓝 Gi0))
    (hT : ∀ a b : Fin 3, Tendsto (fun n => T n a b) atTop (𝓝 (T0 a b))) :
    Tendsto (fun n => matNorm (Gi n) (T n)) atTop (𝓝 (matNorm Gi0 T0)) := by
  have hent : ∀ i k : Fin 3, Tendsto (fun n => Gi n i k) atTop (𝓝 (Gi0 i k)) := fun i k =>
    ((continuous_id.matrix_elem i k).tendsto _).comp hG
  unfold matNorm
  refine (Real.continuous_sqrt.tendsto _).comp ?_
  exact tendsto_finsetSum _ fun i _ => tendsto_finsetSum _ fun j _ =>
    tendsto_finsetSum _ fun k _ => tendsto_finsetSum _ fun l _ =>
      (((hent i k).mul (hent j l)).mul (hT i j)).mul (hT k l)

section Chart
variable {N : Type*} [TopologicalSpace N] [ChartedSpace (Model 3) N]
  [IsManifold (model 3) ∞ N]

/-- The norm of a covariant two-tensor field through its matrix in a chart. -/
theorem metricTensorNorm_eq_matNorm (g : SmoothRiemannianMetric (model 3) N)
    (A : Tensor0SField (I := model 3) (M := N) (n := ∞) 2) (α : N) {y : Model 3}
    (hy : y ∈ (extChartAt (model 3) α).target) :
    metricTensorNorm g A ((extChartAt (model 3) α).symm y) =
      matNorm (localMetricMatrix g α y)⁻¹ (chartMatrix α A y) :=
  metricTensorNorm_sq_chart g A α hy

/-- The matrix of a difference with a multiple. -/
theorem chartMatrix_sub_smul (α : N) (A B : Tensor0SField (I := model 3) (M := N) (n := ∞) 2)
    (β : ℝ) (y : Model 3) (a b : Fin 3) :
    chartMatrix α (A - β • B) y a b = chartMatrix α A y a b - β * chartMatrix α B y a b :=
  rfl

end Chart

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

/-- **The norms of the kernel tensors minus multiples of the Ricci tensor converge along
moving points of a window.** -/
theorem window_ricci_norm_tendsto_moving (W : CGHTensorWindow co lo)
    (A : ℝ → Tensor0SField (I := model 3) (M := P.M) (n := ∞) 2) (β : ℝ)
    {m : ℕ → ℕ} (hm : Tendsto m atTop atTop) {ζ : ℕ → ST3} {z : ST3} (hz : z ∈ W.U)
    (hζ : Tendsto ζ atTop (𝓝 z))
    (hcomp : ∀ ab, Tendsto (fun j => windowComponent h p y co W H (m j) ab (ζ j)) atTop
      (𝓝 (tensorComponent W.α A ab z))) :
    Tendsto (fun j => metricTensorNorm g
        (H (phi (co.φ (m j))) -
          ((metricScalarAt g (y (phi (co.φ (m j)))))⁻¹ * β) • metricRicci g)
        ((tensorSequenceFlow h).phi
          ((metricScalarAt g (y (phi (co.φ (m j)))))⁻¹ * (stCoord (ζ j)).1)
          (Phi.map (co.φ (m j)) ((extChartAt (model 3) W.α).symm (stCoord (ζ j)).2))))
      atTop (𝓝 (metricTensorNorm (supMetric (co.gInf (stCoord z).1))
        (A (stCoord z).1 - β • metricRicci (supMetric (co.gInf (stCoord z).1)))
        ((extChartAt (model 3) W.α).symm (stCoord z).2))) := by
  have hD : (steadyNormalizedSeq h p y).D = ancientTimeInterval := rfl
  have hreg : Iio (0:ℝ) ⊆ (steadyNormalizedSeq h p y).D.regular := by rw [hD]; exact Subset.rfl
  have hcarrier : (steadyNormalizedSeq h p y).D.carrier = Iic (0:ℝ) := by rw [hD]; rfl
  have hg := supMetric_smooth _ (co.metricSmooth Phi hcarrier hreg)
  have hsub : Tendsto (fun j => m j - W.N) atTop atTop :=
    (tendsto_sub_atTop_nat W.N).comp hm
  have hζU : ∀ᶠ j in atTop, ζ j ∈ W.U := hζ.eventually (W.isOpen.mem_nhds hz)
  have hmN : ∀ᶠ j in atTop, W.N ≤ m j := hm.eventually (eventually_ge_atTop W.N)
  have ht0 := (W.mem z hz).1
  have hy0 := (W.mem z hz).2
  have hτ : Tendsto (fun j => (stCoord (ζ j)).1) atTop (𝓝 (stCoord z).1) :=
    ((continuous_fst.comp stCoord.continuous).tendsto z).comp hζ
  have hη : Tendsto (fun j => (stCoord (ζ j)).2) atTop (𝓝 (stCoord z).2) :=
    ((continuous_snd.comp stCoord.continuous).tendsto z).comp hζ
  -- compact neighbourhoods of the time and of the point
  have hJO : Icc ((stCoord z).1 - 1) ((stCoord z).1/2) ⊆ Iio (0:ℝ) := fun s hs =>
    lt_of_le_of_lt hs.2 (by linarith [ht0.2])
  have htJ : (stCoord z).1 ∈ Icc ((stCoord z).1 - 1) ((stCoord z).1/2) :=
    ⟨by linarith, by linarith [ht0.2]⟩
  have hτJ : ∀ᶠ j in atTop, (stCoord (ζ j)).1 ∈ Icc ((stCoord z).1 - 1) ((stCoord z).1/2) :=
    hτ.eventually (Icc_mem_nhds (by linarith) (by linarith [ht0.2]))
  obtain ⟨ε, hε, hball⟩ := Metric.nhds_basis_closedBall.mem_iff.mp
    ((isOpen_extChartAt_target (I := model 3) W.α).mem_nhds hy0)
  have hyK : (stCoord z).2 ∈ Metric.closedBall (stCoord z).2 ε := Metric.mem_closedBall_self hε.le
  have hηK : ∀ᶠ j in atTop, (stCoord (ζ j)).2 ∈ Metric.closedBall (stCoord z).2 ε :=
    hη.eventually (Metric.closedBall_mem_nhds _ hε)
  -- the convergence of the extended metrics along the indices `m j`
  have hconv' : ∀ T : Set ℝ, IsCompact T → T ⊆ (steadyNormalizedSeq h p y).D.regular →
      ∀ K : Set P.M, IsCompact K → ∀ r : ℕ, ∀ ε : ℝ, 0 < ε → ∃ N : ℕ, ∀ n ≥ N, ∀ t ∈ T,
        metricDerivNormSupOn K r
          (supMetric (gSeqExt Phi R₀ bf hsrc htgt (co.φ (W.N + (m n - W.N))) t))
          (supMetric (co.gInf t)) (supMetric R₀) < ε := by
    intro T hT hTS K hK r ε hε
    obtain ⟨N', hN'⟩ := cgh_extension_convergence Phi R₀ bf hsrc htgt co W.N T hT
      (by rw [hD] at hTS; exact hTS) K hK r ε hε
    obtain ⟨N, hN⟩ := eventually_atTop.mp (hsub.eventually (eventually_ge_atTop N'))
    exact ⟨N, fun n hn t ht => hN' _ (hN n hn) t ht⟩
  have hinv := localInv_tendsto_moving (supMetric R₀)
    (fun n t => supMetric (gSeqExt Phi R₀ bf hsrc htgt (co.φ (W.N + (m n - W.N))) t))
    (fun t => supMetric (co.gInf t)) hg hconv' W.α isCompact_Icc hJO hreg
    (isCompact_closedBall _ _) hball hτ hη hτJ hηK htJ hyK
  have hric := ricciMatrix_tendsto_moving (supMetric R₀)
    (fun n t => supMetric (gSeqExt Phi R₀ bf hsrc htgt (co.φ (W.N + (m n - W.N))) t))
    (fun t => supMetric (co.gInf t)) hg hconv' W.α isCompact_Icc isOpen_Iio hJO hreg
    (isCompact_closedBall _ _) hball hτ hη hτJ hηK htJ hyK
  have hcomp' : ∀ a b : Fin 3, Tendsto (fun j => chartMatrix (W.window.centre Phi bf (m j - W.N))
      (cghWindowTensor h p y Phi (fun n => co.φ (W.N + n)) H (m j - W.N) (stCoord (ζ j)).1)
      (stCoord (ζ j)).2 a b) atTop (𝓝 (chartMatrix W.α (A (stCoord z).1) (stCoord z).2 a b)) :=
    fun a b => (Complex.continuous_re.tendsto _).comp (hcomp (a, b))
  have hT : ∀ a b : Fin 3, Tendsto (fun j =>
      chartMatrix (W.window.centre Phi bf (m j - W.N))
        (cghWindowTensor h p y Phi (fun n => co.φ (W.N + n)) H (m j - W.N) (stCoord (ζ j)).1)
        (stCoord (ζ j)).2 a b -
      β * chartMatrix W.α (metricRicci (supMetric
        (gSeqExt Phi R₀ bf hsrc htgt (co.φ (W.N + (m j - W.N))) (stCoord (ζ j)).1)))
        (stCoord (ζ j)).2 a b) atTop
      (𝓝 (chartMatrix W.α (A (stCoord z).1) (stCoord z).2 a b -
        β * chartMatrix W.α (metricRicci (supMetric (co.gInf (stCoord z).1)))
          (stCoord z).2 a b)) :=
    fun a b => (hcomp' a b).sub ((hric a b).const_mul β)
  have hmain := matNorm_tendsto
    (T := fun j a b => chartMatrix (W.window.centre Phi bf (m j - W.N))
        (cghWindowTensor h p y Phi (fun n => co.φ (W.N + n)) H (m j - W.N) (stCoord (ζ j)).1)
        (stCoord (ζ j)).2 a b -
      β * chartMatrix W.α (metricRicci (supMetric
        (gSeqExt Phi R₀ bf hsrc htgt (co.φ (W.N + (m j - W.N))) (stCoord (ζ j)).1)))
        (stCoord (ζ j)).2 a b)
    (T0 := fun a b => chartMatrix W.α (A (stCoord z).1) (stCoord z).2 a b -
        β * chartMatrix W.α (metricRicci (supMetric (co.gInf (stCoord z).1)))
          (stCoord z).2 a b) hinv hT
  rw [metricTensorNorm_eq_matNorm _ _ _ hy0]
  have hT0 : chartMatrix W.α (A (stCoord z).1 -
      β • metricRicci (supMetric (co.gInf (stCoord z).1))) (stCoord z).2 =
      fun a b => chartMatrix W.α (A (stCoord z).1) (stCoord z).2 a b -
        β * chartMatrix W.α (metricRicci (supMetric (co.gInf (stCoord z).1)))
          (stCoord z).2 a b := by
    funext a b
    exact chartMatrix_sub_smul _ _ _ _ _ _ _
  rw [hT0]
  refine hmain.congr' ?_
  filter_upwards [hζU, hmN] with j hjU hjN
  have htgt' := W.window.target Phi bf (m j - W.N) hjU
  have hgerm := fun a b => cghWindow_germ Phi R₀ bf hsrc htgt W.window (m j - W.N) hjU a b
  have hgeo := chart_geometry_eq_of_gram_germ
    (supMetric (gSeqExt Phi R₀ bf hsrc htgt (co.φ (W.N + (m j - W.N))) (stCoord (ζ j)).1))
    (supMetric (sourceMetric Phi hsrc htgt (co.φ (W.N + (m j - W.N))) (stCoord (ζ j)).1))
    W.α (W.window.centre Phi bf (m j - W.N)) (W.mem _ hjU).2 htgt' hgerm
  have hricm := fun a b => chartMatrix_ricci_eq_of_gram_germ
    (supMetric (gSeqExt Phi R₀ bf hsrc htgt (co.φ (W.N + (m j - W.N))) (stCoord (ζ j)).1))
    (supMetric (sourceMetric Phi hsrc htgt (co.φ (W.N + (m j - W.N))) (stCoord (ζ j)).1))
    W.α (W.window.centre Phi bf (m j - W.N)) (W.mem _ hjU).2 htgt' hgerm a b
  have hnorm : metricTensorNorm
      (supMetric (sourceMetric Phi hsrc htgt (co.φ (W.N + (m j - W.N))) (stCoord (ζ j)).1))
      (cghWindowTensor h p y Phi (fun n => co.φ (W.N + n)) H (m j - W.N) (stCoord (ζ j)).1 -
        β • metricRicci (supMetric
          (sourceMetric Phi hsrc htgt (co.φ (W.N + (m j - W.N))) (stCoord (ζ j)).1)))
      ((extChartAt (model 3) (W.window.centre Phi bf (m j - W.N))).symm (stCoord (ζ j)).2) =
      metricTensorNorm g (H (phi (co.φ (W.N + (m j - W.N)))) -
          ((metricScalarAt g (y (phi (co.φ (W.N + (m j - W.N))))))⁻¹ * β) • metricRicci g)
        ((tensorSequenceFlow h).phi
          ((metricScalarAt g (y (phi (co.φ (W.N + (m j - W.N))))))⁻¹ * (stCoord (ζ j)).1)
          (Phi.map (co.φ (W.N + (m j - W.N)))
            ((extChartAt (model 3) W.α).symm (stCoord (ζ j)).2))) := by
    have hval : (((extChartAt (model 3) (W.window.centre Phi bf (m j - W.N))).symm
        (stCoord (ζ j)).2 : SourceDomain Phi (co.φ (W.N + (m j - W.N)))) : P.M) =
          (extChartAt (model 3) W.α).symm (stCoord (ζ j)).2 :=
      cghSup_open_symm_val (sourceOpen Phi (co.φ (W.N + (m j - W.N))))
        (W.window.centre Phi bf (m j - W.N)) htgt'
    have hnm := steady_cgh_ricci_subtracted_norm h p y Phi hsrc htgt
      (H (phi (co.φ (W.N + (m j - W.N))))) (co.φ (W.N + (m j - W.N))) (stCoord (ζ j)).1 β
      ((extChartAt (model 3) (W.window.centre Phi bf (m j - W.N))).symm (stCoord (ζ j)).2)
    dsimp only at hnm
    rw [hval] at hnm
    exact hnm
  have hE : matNorm (localMetricMatrix (supMetric
        (gSeqExt Phi R₀ bf hsrc htgt (co.φ (W.N + (m j - W.N))) (stCoord (ζ j)).1)) W.α
        (stCoord (ζ j)).2)⁻¹
      (fun a b => chartMatrix (W.window.centre Phi bf (m j - W.N))
          (cghWindowTensor h p y Phi (fun n => co.φ (W.N + n)) H (m j - W.N) (stCoord (ζ j)).1)
          (stCoord (ζ j)).2 a b -
        β * chartMatrix W.α (metricRicci (supMetric
          (gSeqExt Phi R₀ bf hsrc htgt (co.φ (W.N + (m j - W.N))) (stCoord (ζ j)).1)))
          (stCoord (ζ j)).2 a b) =
      metricTensorNorm
        (supMetric (sourceMetric Phi hsrc htgt (co.φ (W.N + (m j - W.N))) (stCoord (ζ j)).1))
        (cghWindowTensor h p y Phi (fun n => co.φ (W.N + n)) H (m j - W.N) (stCoord (ζ j)).1 -
          β • metricRicci (supMetric
            (sourceMetric Phi hsrc htgt (co.φ (W.N + (m j - W.N))) (stCoord (ζ j)).1)))
        ((extChartAt (model 3) (W.window.centre Phi bf (m j - W.N))).symm (stCoord (ζ j)).2) := by
    have hTm : chartMatrix (W.window.centre Phi bf (m j - W.N))
        (cghWindowTensor h p y Phi (fun n => co.φ (W.N + n)) H (m j - W.N) (stCoord (ζ j)).1 -
          β • metricRicci (supMetric
            (sourceMetric Phi hsrc htgt (co.φ (W.N + (m j - W.N))) (stCoord (ζ j)).1)))
        (stCoord (ζ j)).2 =
        fun a b => chartMatrix (W.window.centre Phi bf (m j - W.N))
            (cghWindowTensor h p y Phi (fun n => co.φ (W.N + n)) H (m j - W.N)
              (stCoord (ζ j)).1) (stCoord (ζ j)).2 a b -
          β * chartMatrix W.α (metricRicci (supMetric
            (gSeqExt Phi R₀ bf hsrc htgt (co.φ (W.N + (m j - W.N))) (stCoord (ζ j)).1)))
            (stCoord (ζ j)).2 a b := by
      funext a b
      rw [hricm a b]
      exact chartMatrix_sub_smul _ _ _ _ _ _ _
    rw [metricTensorNorm_eq_matNorm _ _ _ htgt', ← hgeo.1, hTm]
  exact hE.trans (hnorm.trans (by rw [Nat.add_sub_cancel' hjN]))

end BryantVerification.TensorChart
