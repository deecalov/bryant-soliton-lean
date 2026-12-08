import BryantSymmetry.CGHTensorReading

/-! One limit tensor field on the limit manifold.

For a sequence of windows `W i` of half-line data and a subsequence `s` of the indices of the
data along which the components of the transported tensors converge in `C^∞` on the compact
subsets of every window, to smooth functions `vlim i ab` (Part 35), the limits of different
windows are the components of one family of smooth two-tensor fields on the limit manifold,
when the windows cover it over the whole interval of times `(lo, 0)`.

* `reading_frame_tendsto`: at a point of a window the readings of the tensors on the
  coordinate vectors of the chart converge to the real part of the limit of the component,
  and the limit of the component is real;
* **`reading_tendsto`**: the readings on arbitrary vectors of the model space converge to the
  value of the tensor with the limit components in the frame of the chart
  (`chartTensorAt`); the transported tensors are bilinear, and the coordinates of a vector in
  the frame of a chart of the limit manifold do not depend on the index;
* **`limit_overlap`**: two windows give the same tensor at a common point and time (the
  limits of the readings are unique). No transformation rule of the components is used;
* **`exists_limit_tensor_field`**: a family `A t` of smooth two-tensor fields on the limit
  manifold such that the map `(t, x) ↦ A t x` into the bundle of two-tensors is smooth on
  `(lo, 0) × P.M`, the readings of the transported tensors converge to the values of `A` at
  every time of `(lo, 0)`, every point and all vectors, and the components of `A` in every
  window of the sequence are the limits `vlim i ab`. -/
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
local notation "e" => localModelBasis
local notation "bE" => Pi.basisFun ℝ (Fin 3)
attribute [local instance] PointedRiemannianManifold.topology PointedRiemannianManifold.charted
  PointedRiemannianManifold.smooth PointedRiemannianManifold.t2 PointedRiemannianManifold.sigmaCompact
attribute [local instance] PointedFlowData.topology PointedFlowData.charted
  PointedFlowData.smooth PointedFlowData.t2 PointedFlowData.sigmaCompact
attribute [local instance] sourceDomTop sourceDomCharted sourceDomSmooth sourceDomT2
  targetDomTop targetDomCharted targetDomSmooth targetDomT2 cghSupCharted cghSup_isManifold

/-- The standard basis of the model space consists of the coordinate vectors. -/
theorem basisFun_eq_localModelBasis (c : Fin 3) : (Pi.basisFun ℝ (Fin 3)) c = e c := by
  rw [Pi.basisFun_apply]
  rfl

/-- The real parts of the limits of the components at a point of space-time. -/
def limitForm (vlim : J → ST3 → ℂ) (z : ST3) : J → ℝ := fun ab => (vlim ab z).re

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
  (W : ℕ → CGHTensorWindow co lo) {s : ℕ → ℕ} (hs : StrictMono s) (vlim : ℕ → J → ST3 → ℂ)
  (hconv : ∀ i ab, MapCInfConvergenceOnCompacts (W i).U
    (fun k => windowComponent h p y co (W i) H (s k) ab) (vlim i ab))
include hs hconv

/-- At a point of a window the readings on the coordinate vectors of the chart converge to
the real part of the limit of the component, and the limit is real. -/
theorem reading_frame_tendsto (i : ℕ) (ab : J) {z : ST3} (hz : z ∈ (W i).U) :
    Tendsto (fun k => dataReading h p y Phi H (co.φ (s k)) (stCoord z).1
        ((extChartAt (model 3) (W i).α).symm (stCoord z).2)
        (trivFromE (model 3) (W i).α ((extChartAt (model 3) (W i).α).symm (stCoord z).2)
          (e ab.1))
        (trivFromE (model 3) (W i).α ((extChartAt (model 3) (W i).α).symm (stCoord z).2)
          (e ab.2)))
      atTop (𝓝 (vlim i ab z).re) ∧ vlim i ab z = (((vlim i ab z).re : ℝ) : ℂ) := by
  have ht := tendsto_of_cInf (hconv i ab) hz
  have hev : ∀ᶠ k in atTop, windowComponent h p y co (W i) H (s k) ab z =
      ((dataReading h p y Phi H (co.φ (s k)) (stCoord z).1
        ((extChartAt (model 3) (W i).α).symm (stCoord z).2)
        (trivFromE (model 3) (W i).α ((extChartAt (model 3) (W i).α).symm (stCoord z).2)
          (e ab.1))
        (trivFromE (model 3) (W i).α ((extChartAt (model 3) (W i).α).symm (stCoord z).2)
          (e ab.2)) : ℝ) : ℂ) := by
    filter_upwards [eventually_ge_atTop (W i).N] with k hk
    have hk' : (W i).N ≤ s k := le_trans hk (hs.id_le k)
    exact (windowComponent_eq_reading h p y Phi co (W i) H hk' ab hz).2
  have ht' := ht.congr' hev
  have hre := (Complex.continuous_re.tendsto (vlim i ab z)).comp ht'
  have him := (Complex.continuous_im.tendsto (vlim i ab z)).comp ht'
  have him0 : (vlim i ab z).im = 0 :=
    tendsto_nhds_unique him (tendsto_const_nhds.congr fun k => (Complex.ofReal_im _).symm)
  exact ⟨hre.congr fun k => Complex.ofReal_re _,
    Complex.ext (Complex.ofReal_re _).symm (him0.trans (Complex.ofReal_im _).symm)⟩

/-- **The readings on arbitrary vectors converge to the value of the tensor with the limit
components in the frame of the chart.** -/
theorem reading_tendsto (i : ℕ) {z : ST3} (hz : z ∈ (W i).U) {t : ℝ} {x : P.M}
    (ht : (stCoord z).1 = t) (hx : (extChartAt (model 3) (W i).α).symm (stCoord z).2 = x)
    (v w : Model 3) :
    Tendsto (fun k => dataReading h p y Phi H (co.φ (s k)) t x v w) atTop
      (𝓝 (chartTensorAt (I := model 3) bE (W i).α (limitForm (vlim i) z) x (vec2 v w))) := by
  subst ht
  subst hx
  have hXs : (extChartAt (model 3) (W i).α).symm (stCoord z).2 ∈
      (trivializationAt (Model 3) (TangentSpace (model 3)) (W i).α).baseSet := by
    have h1 := (extChartAt (model 3) (W i).α).map_target ((W i).mem z hz).2
    rwa [extChartAt_source] at h1
  rw [chartTensorAt_apply (I := model 3) bE (W i).α _ hXs]
  have hexp : ∀ u : Model 3, u = ∑ c, (Pi.basisFun ℝ (Fin 3)).repr (trivToE (model 3) (W i).α
      ((extChartAt (model 3) (W i).α).symm (stCoord z).2) u) c •
        (trivFromE (model 3) (W i).α ((extChartAt (model 3) (W i).α).symm (stCoord z).2)
          (e c) : Model 3) := by
    intro u
    have h0 := vector_eq_sum_frame (I := model 3) bE (W i).α hXs u
    simpa only [basisFun_eq_localModelBasis] using h0
  have hlim : Tendsto (fun k => ∑ ij : J, dataReading h p y Phi H (co.φ (s k)) (stCoord z).1
        ((extChartAt (model 3) (W i).α).symm (stCoord z).2)
        (trivFromE (model 3) (W i).α ((extChartAt (model 3) (W i).α).symm (stCoord z).2)
          (e ij.1))
        (trivFromE (model 3) (W i).α ((extChartAt (model 3) (W i).α).symm (stCoord z).2)
          (e ij.2)) *
        ((Pi.basisFun ℝ (Fin 3)).repr (trivToE (model 3) (W i).α
            ((extChartAt (model 3) (W i).α).symm (stCoord z).2) v) ij.1 *
          (Pi.basisFun ℝ (Fin 3)).repr (trivToE (model 3) (W i).α
            ((extChartAt (model 3) (W i).α).symm (stCoord z).2) w) ij.2)) atTop
      (𝓝 (∑ ij : J, limitForm (vlim i) z ij *
        ((Pi.basisFun ℝ (Fin 3)).repr (trivToE (model 3) (W i).α
            ((extChartAt (model 3) (W i).α).symm (stCoord z).2) v) ij.1 *
          (Pi.basisFun ℝ (Fin 3)).repr (trivToE (model 3) (W i).α
            ((extChartAt (model 3) (W i).α).symm (stCoord z).2) w) ij.2))) :=
    tendsto_finsetSum _ fun ij _ =>
      ((reading_frame_tendsto h p y Phi co H W hs vlim hconv i ij hz).1).mul_const _
  refine hlim.congr' ?_
  filter_upwards [eventually_ge_atTop (W i).N] with k hk
  have hk' : (W i).N ≤ s k := le_trans hk (hs.id_le k)
  have hmem := (windowComponent_eq_reading h p y Phi co (W i) H hk' ((0, 0) : J) hz).1
  exact (dataReading_expand h p y Phi H (co.φ (s k)) (stCoord z).1 hmem
    (fun c => trivFromE (model 3) (W i).α ((extChartAt (model 3) (W i).α).symm (stCoord z).2)
      (e c)) _ _ v w (hexp v) (hexp w)).symm

/-- **Two windows give the same tensor at a common point and time.** -/
theorem limit_overlap (i j : ℕ) {zi zj : ST3} (hzi : zi ∈ (W i).U) (hzj : zj ∈ (W j).U)
    {t : ℝ} {x : P.M} (hti : (stCoord zi).1 = t) (htj : (stCoord zj).1 = t)
    (hxi : (extChartAt (model 3) (W i).α).symm (stCoord zi).2 = x)
    (hxj : (extChartAt (model 3) (W j).α).symm (stCoord zj).2 = x) :
    chartTensorAt (I := model 3) bE (W i).α (limitForm (vlim i) zi) x =
      chartTensorAt (I := model 3) bE (W j).α (limitForm (vlim j) zj) x := by
  apply ContinuousMultilinearMap.ext
  intro u
  have hu : u = vec2 (u 0) (u 1) := by
    funext a
    fin_cases a <;> rfl
  rw [hu]
  exact tendsto_nhds_unique
    (reading_tendsto h p y Phi co H W hs vlim hconv i hzi hti hxi (u 0) (u 1))
    (reading_tendsto h p y Phi co H W hs vlim hconv j hzj htj hxj (u 0) (u 1))

/-- **One family of smooth two-tensor fields on the limit manifold with the limits of all
windows as components**, when the windows cover the limit manifold over the times
`(lo, 0)`: it is jointly smooth as a map into the bundle of two-tensors, and the readings of
the transported tensors converge to its values at every time, point and pair of vectors. -/
theorem exists_limit_tensor_field (hv : ∀ i ab, ContDiffOn ℝ ∞ (vlim i ab) (W i).U)
    (hcov : ∀ x : P.M, ∃ i, x ∈ (extChartAt (model 3) (W i).α).source ∧
      ∀ z : ST3, (stCoord z).1 ∈ Ioo lo (0:ℝ) →
        (stCoord z).2 = extChartAt (model 3) (W i).α x → z ∈ (W i).U) :
    ∃ A : ℝ → Tensor0SField (I := model 3) (M := P.M) (n := ∞) 2,
      (∀ q : ℝ × P.M, q.1 ∈ Ioo lo (0:ℝ) →
        ContMDiffAt (𝓘(ℝ, ℝ).prod (model 3))
          ((model 3).prod 𝓘(ℝ, Tensor0SModel 2 ℝ (Model 3))) ∞
          (fun q : ℝ × P.M => TotalSpace.mk' (Tensor0SModel 2 ℝ (Model 3))
            (E := fun x : P.M => Tensor0SSpace 2 (model 3) x) q.2 (A q.1 q.2)) q) ∧
      (∀ t ∈ Ioo lo (0:ℝ), ∀ (x : P.M) (v w : Model 3),
        Tendsto (fun k => dataReading h p y Phi H (co.φ (s k)) t x v w) atTop
          (𝓝 (A t x (vec2 v w)))) ∧
      ∀ i ab, ∀ z ∈ (W i).U, tensorComponent (W i).α A ab z = vlim i ab z := by
  classical
  choose idx hidxs hidxU using hcov
  obtain ⟨b, hb⟩ : ∃ b : (t : ℝ) → (x : P.M) → Tensor0SSpace 2 (model 3) x, ∀ t x, b t x =
      chartTensorAt (I := model 3) bE (W (idx x)).α (limitForm (vlim (idx x))
        (stCoord.symm (t, extChartAt (model 3) (W (idx x)).α x))) x :=
    ⟨fun t x => _, fun _ _ => rfl⟩
  have hbw : ∀ (i : ℕ) (z : ST3) (t : ℝ) (x : P.M), z ∈ (W i).U → (stCoord z).1 = t →
      (extChartAt (model 3) (W i).α).symm (stCoord z).2 = x →
      b t x = chartTensorAt (I := model 3) bE (W i).α (limitForm (vlim i) z) x := by
    intro i z t x hz ht hx
    have htI : t ∈ Ioo lo (0:ℝ) := ht ▸ ((W i).mem z hz).1
    have hzj : stCoord.symm (t, extChartAt (model 3) (W (idx x)).α x) ∈ (W (idx x)).U :=
      hidxU x _ (by rw [stCoord.apply_symm_apply]; exact htI)
        (by rw [stCoord.apply_symm_apply])
    rw [hb]
    exact limit_overlap h p y Phi co H W hs vlim hconv (idx x) i hzj hz
      (by rw [stCoord.apply_symm_apply]) ht
      (by rw [stCoord.apply_symm_apply]
          exact (extChartAt (model 3) (W (idx x)).α).left_inv (hidxs x)) hx
  have hjoint : ∀ q : ℝ × P.M, q.1 ∈ Ioo lo (0:ℝ) →
      ContMDiffAt (𝓘(ℝ, ℝ).prod (model 3))
        ((model 3).prod 𝓘(ℝ, Tensor0SModel 2 ℝ (Model 3))) ∞
        (fun q : ℝ × P.M => TotalSpace.mk' (Tensor0SModel 2 ℝ (Model 3))
          (E := fun x : P.M => Tensor0SSpace 2 (model 3) x) q.2 (b q.1 q.2)) q := by
    rintro ⟨t₀, x₀⟩ ht₀
    obtain ⟨i, hi⟩ : ∃ i, i = idx x₀ := ⟨_, rfl⟩
    have hx₀s : x₀ ∈ (extChartAt (model 3) (W i).α).source := hi ▸ hidxs x₀
    have hx₀c : x₀ ∈ (chartAt (Model 3) (W i).α).source := by
      rwa [extChartAt_source] at hx₀s
    have hz₀ : stCoord.symm (t₀, extChartAt (model 3) (W i).α x₀) ∈ (W i).U := by
      subst hi
      exact hidxU x₀ _ (by rw [stCoord.apply_symm_apply]; exact ht₀)
        (by rw [stCoord.apply_symm_apply])
    have hψ : ContMDiffAt (𝓘(ℝ, ℝ).prod (model 3)) 𝓘(ℝ, ST3) ∞
        (fun q : ℝ × P.M => stCoord.symm (q.1, extChartAt (model 3) (W i).α q.2))
        (t₀, x₀) := by
      have h1 : ContMDiffAt (𝓘(ℝ, ℝ).prod (model 3)) 𝓘(ℝ, ℝ × Model 3) ∞
          (fun q : ℝ × P.M => (q.1, extChartAt (model 3) (W i).α q.2)) (t₀, x₀) :=
        contMDiffAt_fst.prodMk_space
          ((contMDiffAt_extChartAt' hx₀c).comp (t₀, x₀) contMDiffAt_snd)
      exact (stCoord.symm : ℝ × Model 3 →L[ℝ] ST3).contMDiff.contMDiffAt.comp (t₀, x₀) h1
    have hc : ∀ ab : J, ContMDiffAt (𝓘(ℝ, ℝ).prod (model 3)) 𝓘(ℝ, ℝ) ∞
        (fun q : ℝ × P.M => limitForm (vlim i)
          (stCoord.symm (q.1, extChartAt (model 3) (W i).α q.2)) ab) (t₀, x₀) := by
      intro ab
      have h2 : ContMDiffAt 𝓘(ℝ, ST3) 𝓘(ℝ, ℂ) ∞ (vlim i ab)
          (stCoord.symm (t₀, extChartAt (model 3) (W i).α x₀)) :=
        ((hv i ab).contDiffAt ((W i).isOpen.mem_nhds hz₀)).contMDiffAt
      exact (Complex.reCLM.contMDiff.contMDiffAt).comp (t₀, x₀) (h2.comp (t₀, x₀) hψ)
    have hsm := chartTensor_contMDiffAt (I := model 3) (IP := 𝓘(ℝ, ℝ).prod (model 3)) bE (W i).α
      (f := fun q : ℝ × P.M => q.2)
      (c := fun q : ℝ × P.M => limitForm (vlim i)
        (stCoord.symm (q.1, extChartAt (model 3) (W i).α q.2)))
      (p₀ := (t₀, x₀)) contMDiffAt_snd hc hx₀c
    refine hsm.congr_of_eventuallyEq ?_
    have hn1 : ∀ᶠ q : ℝ × P.M in 𝓝 (t₀, x₀),
        stCoord.symm (q.1, extChartAt (model 3) (W i).α q.2) ∈ (W i).U :=
      hψ.continuousAt.preimage_mem_nhds ((W i).isOpen.mem_nhds hz₀)
    have hn2 : ∀ᶠ q : ℝ × P.M in 𝓝 (t₀, x₀), q.2 ∈ (extChartAt (model 3) (W i).α).source :=
      continuousAt_snd.preimage_mem_nhds (extChartAt_source_mem_nhds' (I := model 3) hx₀s)
    filter_upwards [hn1, hn2] with q hq1 hq2
    have hq := hbw i _ q.1 q.2 hq1 (by rw [stCoord.apply_symm_apply])
      (by rw [stCoord.apply_symm_apply]
          exact (extChartAt (model 3) (W i).α).left_inv hq2)
    rw [hq]
  have hsec : ∀ t ∈ Ioo lo (0:ℝ), ContMDiff (model 3)
      ((model 3).prod 𝓘(ℝ, Tensor0SModel 2 ℝ (Model 3))) ∞
      (fun x : P.M => TotalSpace.mk' (Tensor0SModel 2 ℝ (Model 3))
        (E := fun x : P.M => Tensor0SSpace 2 (model 3) x) x (b t x)) := by
    intro t ht x
    exact (hjoint (t, x) ht).comp x (contMDiffAt_const.prodMk contMDiffAt_id)
  obtain ⟨A, hAb⟩ : ∃ A : ℝ → Tensor0SField (I := model 3) (M := P.M) (n := ∞) 2,
      ∀ t, t ∈ Ioo lo (0:ℝ) → ∀ x, A t x = b t x := by
    refine ⟨fun t => if ht : t ∈ Ioo lo (0:ℝ) then ⟨fun x => b t x, hsec t ht⟩ else 0,
      fun t ht x => ?_⟩
    simp only [dif_pos ht]
    rfl
  refine ⟨A, ?_, ?_, ?_⟩
  · intro q hq
    refine (hjoint q hq).congr_of_eventuallyEq ?_
    filter_upwards [(isOpen_Ioo.preimage continuous_fst).mem_nhds hq] with q' hq'
    rw [hAb q'.1 hq' q'.2]
  · intro t ht x v w
    rw [hAb t ht x, hb]
    exact reading_tendsto h p y Phi co H W hs vlim hconv (idx x)
      (hidxU x (stCoord.symm (t, extChartAt (model 3) (W (idx x)).α x))
        (by rw [stCoord.apply_symm_apply]; exact ht) (by rw [stCoord.apply_symm_apply]))
      (by rw [stCoord.apply_symm_apply])
      (by rw [stCoord.apply_symm_apply]
          exact (extChartAt (model 3) (W (idx x)).α).left_inv (hidxs x)) v w
  · intro i ab z hz
    have ht : (stCoord z).1 ∈ Ioo lo (0:ℝ) := ((W i).mem z hz).1
    have hXs : (extChartAt (model 3) (W i).α).symm (stCoord z).2 ∈
        (trivializationAt (Model 3) (TangentSpace (model 3)) (W i).α).baseSet := by
      have h1 := (extChartAt (model 3) (W i).α).map_target ((W i).mem z hz).2
      rwa [extChartAt_source] at h1
    have hval : tensorComponent (W i).α A ab z =
        ((A (stCoord z).1 ((extChartAt (model 3) (W i).α).symm (stCoord z).2)
          (vec2 (trivFromE (model 3) (W i).α
              ((extChartAt (model 3) (W i).α).symm (stCoord z).2) (e ab.1))
            (trivFromE (model 3) (W i).α
              ((extChartAt (model 3) (W i).α).symm (stCoord z).2) (e ab.2))) : ℝ) : ℂ) := by
      unfold tensorComponent lift
      dsimp only
      rw [chartMatrix_eq_vec2]
    rw [hval, hAb _ ht, hbw i z _ _ hz rfl rfl, ← basisFun_eq_localModelBasis ab.1,
      ← basisFun_eq_localModelBasis ab.2, chartTensorAt_frame (I := model 3) bE (W i).α _ hXs]
    exact ((reading_frame_tendsto h p y Phi co H W hs vlim hconv i ab hz).2).symm

end BryantVerification.TensorChart
