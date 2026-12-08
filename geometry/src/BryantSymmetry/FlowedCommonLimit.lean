import BryantSymmetry.LevelTimeComponents

/-! The subsequences at the flowed marked points, combined.

For the sequence of Part 20 (`u(q n) = τ r n`, `r n → ∞`, the scalar curvature between `a/u`
and `b/u`, kernel tensors `H n` with `|H n| ≤ B r n/u` on `{u ≤ r n}`) and a base time
`Tend ∈ (0, 1)`, three subsequences were taken separately in Parts 33-34: one for the ratios
`c n = (r n/C) R(y n)` of the two normalizations at the flowed marked points `y n`, the
subsequence of the accepted limit data, and the subsequence of the smooth convergence in a
window. They are combined in this order:

* `flowed_points_ratio_subsequence`: a subsequence `ν` with `c (ν n) → c`,
  `2a/(3C(1 - Tend)) ≤ c ≤ 2b/(C(1 - Tend))`;
* **`flowed_cgh_tensor_common_limit`**: for the subsequence `ν` the accepted limit data exist
  (Cheeger–Gromov–Hamilton maps of `steadyNormalizedSeq h p (y ∘ ν)`, metric extensions over
  a complete reference metric, half-line convergence data, a connected limit identified with
  the scalar-one shrinking round cylinder), and for these data
  - in every window with accepted times in `(-c Tend, 0)` all derivatives of the components
    of the transported tensors are eventually bounded on compact sets;
  - for every sequence of such windows one subsequence of the indices of the data serves
    all of them: the components converge in `C^∞` on the compact subsets of every window, to
    smooth functions `v`;
  - along the same subsequence the components in the normalization by the level (parabolic
    scales `r (ν n)/C`, times `s = t - Tend` relative to the base time) converge to
    `c⁻¹ v (timeScale c z)`, uniformly on the compact sets of space-time whose images under
    `timeScale c` lie in the window.

The accepted time `t'` and the level time `t` of the term `n` are related by
`t = Tend + t'/c n`; along `ν` the accepted times `(-c Tend, 0)` are the level times
`(0, Tend)` in the limit (`timeScale_time_mem`: the times `s ∈ (-Tend, 0)` are sent by
`timeScale c` to `(-c Tend, 0)`). Windows covering the whole limit manifold over these times
are given by `exists_covering_windows`. -/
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
attribute [local instance] PointedRiemannianManifold.topology PointedRiemannianManifold.charted
  PointedRiemannianManifold.smooth PointedRiemannianManifold.t2 PointedRiemannianManifold.sigmaCompact
attribute [local instance] PointedFlowData.topology PointedFlowData.charted
  PointedFlowData.smooth PointedFlowData.t2 PointedFlowData.sigmaCompact
attribute [local instance] sourceDomTop sourceDomCharted sourceDomSmooth sourceDomT2
  targetDomTop targetDomCharted targetDomSmooth targetDomT2 cghSupCharted cghSup_isManifold
variable {M : Type u} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M] [SigmaCompactSpace M]
  {g : SmoothRiemannianMetric (model 3) M} {f : C^∞⟮model 3,M;ℝ⟯} {κ : ℝ}

omit [SigmaCompactSpace M] in
/-- **A subsequence along which the ratios of the two normalizations at the flowed marked
points converge**, to a number between the two bounds. -/
theorem flowed_points_ratio_subsequence (flow : EternalRicciFlow g f) (p : M)
    {a b C τ Tend : ℝ} (ha : 0≤a) (hC : 0<C) (hb : 0≤b) (hτ : τ ∈ Ioo (0:ℝ) 1)
    (hT : Tend ∈ Ico (0:ℝ) 1)
    (hid : ∀ z, metricScalarAt g z + g.inner z (gradFun g f z) (gradFun g f z) = C)
    (hRl : ∀ z, a/shiftedPotential f p z ≤ metricScalarAt g z)
    (hR : ∀ z, 0 ≤ metricScalarAt g z ∧ metricScalarAt g z ≤ b/shiftedPotential f p z)
    {r : ℕ → ℝ} (hr : Tendsto r atTop atTop) (hp : ∀ n, 0 < r n) (q : ℕ → M)
    (hq : ∀ n, shiftedPotential f p (q n) = τ*r n) :
    ∃ (ν : ℕ → ℕ) (c : ℝ), StrictMono ν ∧ 2*a/(3*C*(1-Tend)) ≤ c ∧ c ≤ 2*b/(C*(1-Tend)) ∧
      Tendsto (fun n => r (ν n)/C*metricScalarAt g
        (flow.phi ((r (ν n)/C)*(Tend-(1-τ))) (q (ν n)))) atTop (𝓝 c) :=
  exists_convergent_subsequence_of_eventually_bounded
    (c := fun n => r n/C*metricScalarAt g (flow.phi ((r n/C)*(Tend-(1-τ))) (q n)))
    (flowed_points_ratio_bounds flow p ha hC hb hτ hT hid hRl hR hr hp q hq)

/-- **The combined subsequences at the flowed marked points of the sequence of Part 20.**
Along a subsequence `ν` the ratios of the two normalizations converge to `c`, the accepted
limit data exist, and for these data the components of the transported kernel tensors have
all derivatives eventually bounded in every window with accepted times in `(-c Tend, 0)` and
converge in `C^∞`, along one subsequence of the indices of the data, in all windows of any
given sequence of such windows; along it the components in the normalization by the level
converge uniformly on compact sets over the times `(-Tend, 0)` relative to the base time. -/
theorem flowed_cgh_tensor_common_limit (h : SteadyNoncollapsed3 g f κ) (p : M)
    {a b B C τ Tend : ℝ} (ha : 0<a) (hb : 0≤b) (hB : 0≤B) (hC : 0<C) (hτ : τ ∈ Ioo (0:ℝ) 1)
    (hT : Tend ∈ Ioo (0:ℝ) 1)
    (hid : ∀ z, metricScalarAt g z + g.inner z (gradFun g f z) (gradFun g f z) = C)
    (hRl : ∀ z, a/shiftedPotential f p z ≤ metricScalarAt g z)
    (hR : ∀ z, 0 ≤ metricScalarAt g z ∧ metricScalarAt g z ≤ b/shiftedPotential f p z)
    {r : ℕ → ℝ} (hr : Tendsto r atTop atTop) (hp : ∀ n, 0 < r n) (q : ℕ → M)
    (hq : ∀ n, shiftedPotential f p (q n) = τ*r n)
    (H : ℕ → Tensor0SField (I := model 3) (M := M) (n := ∞) 2)
    (hH : ∀ n z, shiftedPotential f p z ≤ r n →
      metricTensorNorm g (H n) z ≤ B*r n/shiftedPotential f p z)
    (hH0 : ∀ k, tensorDriftField g f (H k) = 0) :
    ∃ (ν : ℕ → ℕ) (c : ℝ), StrictMono ν ∧ 2*a/(3*C*(1-Tend)) ≤ c ∧ c ≤ 2*b/(C*(1-Tend)) ∧
      Tendsto (fun n => r (ν n)/C*metricScalarAt g
        ((tensorSequenceFlow h).phi ((r (ν n)/C)*(Tend-(1-τ))) (q (ν n)))) atTop (𝓝 c) ∧
      ∃ (P : PointedRiemannianManifold.{u,0,0} I3) (phi : ℕ → ℕ), StrictMono phi ∧
      ∃ (Phi : PointedCGHMaps (steadyNormalizedSeq h p
            (fun n => (tensorSequenceFlow h).phi ((r (ν n)/C)*(Tend-(1-τ))) (q (ν n)))) P phi)
        (R₀ : SmoothRiemannianMetric I3 P.M), RiemannianMetricComplete R₀ ∧
        ∃ (bf : BumpFamily Phi) (hsrc : SourceIsSigmaCompact Phi)
          (htgt : TargetIsSigmaCompact Phi)
          (co : HalfLineMetricConvergenceData Phi R₀ bf hsrc htgt),
          ConnectedSpace P.M ∧
          (∀ t : ℝ, t ≤ 0 → MetricComplete
            ({ P with metric := co.gInf t } : PointedRiemannianManifold I3)) ∧
          (∃ (mark : SpatialNeckSphere)
            (e : SpatialNeckCylinder ≃ₘ⟮SpatialNeckCylinderModel, I3⟯ P.M),
            e (mark, 0) = P.basepoint ∧
            ∀ s : ℝ, ∀ hs : s ≤ 0, Diffeomorph.pullbackMetricCross (co.gInf s) e =
              scalarOneShrinkingCylinderMetric s (hs.trans_lt (by norm_num))) ∧
          (∀ (W : CGHTensorWindow co (-(c*Tend))) (ab : J) (j : ℕ) (K : Set ST3),
            IsCompact K → K ⊆ W.U → ∃ Cb : ℝ, ∀ᶠ m in atTop, ∀ z ∈ K,
              ‖iteratedFDeriv ℝ j (windowComponent h p
                (fun n => (tensorSequenceFlow h).phi ((r (ν n)/C)*(Tend-(1-τ))) (q (ν n)))
                co W (fun n => H (ν n)) m ab) z‖ ≤ Cb) ∧
          ∀ W : ℕ → CGHTensorWindow co (-(c*Tend)),
            ∃ (s : ℕ → ℕ) (v : ℕ → J → ST3 → ℂ), StrictMono s ∧ ∀ i ab,
              ContDiffOn ℝ ∞ (v i ab) (W i).U ∧
                MapCInfConvergenceOnCompacts (W i).U
                  (fun k => windowComponent h p
                    (fun n => (tensorSequenceFlow h).phi ((r (ν n)/C)*(Tend-(1-τ))) (q (ν n)))
                    co (W i) (fun n => H (ν n)) (s k) ab) (v i ab) ∧
                ∀ K : Set ST3, IsCompact K → (∀ z ∈ K, timeScale c z ∈ (W i).U) →
                  TendstoUniformlyOn
                    (fun k => levelComponent h p
                      (fun n => (tensorSequenceFlow h).phi ((r (ν n)/C)*(Tend-(1-τ))) (q (ν n)))
                      co (W i) (fun n => H (ν n)) (fun n => r (ν n)/C) (s k) ab)
                    (fun z => c⁻¹ • v i ab (timeScale c z)) atTop K := by
  have hT' : Tend ∈ Ico (0:ℝ) 1 := ⟨hT.1.le, hT.2⟩
  obtain ⟨ν, c, hν, hclo, hchi, hratio⟩ := flowed_points_ratio_subsequence
    (tensorSequenceFlow h) p ha.le hC hb hτ hT' hid hRl hR hr hp q hq
  have hr' : Tendsto (fun n => r (ν n)) atTop atTop := hr.comp hν.tendsto_atTop
  obtain ⟨P, phi, hphi, Phi, R₀, hR₀, bf, hsrc, htgt, co, hconn, hcomp, hcyl⟩ :=
    flowed_points_limit_data h (tensorSequenceFlow h) p hC hb hτ hT' hid hR hr'
      (fun n => hp (ν n)) (fun n => q (ν n)) (fun n => hq (ν n))
  have hσ : (1-Tend) ∈ Ioo (0:ℝ) 1 := ⟨by linarith [hT.2], by linarith [hT.1]⟩
  have hlev : ∀ n, |shiftedPotential f p
      ((tensorSequenceFlow h).phi ((r (ν n)/C)*(Tend-(1-τ))) (q (ν n))) - (1-Tend)*r (ν n)| ≤
        2*b/(C*min τ (1-Tend)) := fun n =>
    flowed_point_level (tensorSequenceFlow h) p (q (ν n)) (hp (ν n)) hC hb hτ hT' (hq (ν n))
      hid hR
  have hlo : -(c*(1-(1-Tend))) ≤ -(c*Tend) := by rw [sub_sub_cancel]
  refine ⟨ν, c, hν, hclo, hchi, hratio, P, phi, hphi, Phi, R₀, hR₀, bf, hsrc, htgt, co, hconn,
    hcomp, hcyl, ?_, ?_⟩
  · intro W ab j K hK hKU
    exact windowComponent_jet_bounds h p hb hB hC hσ hid hR hr' (fun n => hp (ν n)) _ hlev
      hratio (fun n => H (ν n)) (fun n z hz => hH (ν n) z hz) (fun k => hH0 (ν k)) hphi hR₀ co
      hconn hlo W ab j hK hKU
  · intro W
    have hσpos : 0 < 1 - Tend := sub_pos.mpr hT.2
    have hc0 : 0 < c := lt_of_lt_of_le (by positivity) hclo
    obtain ⟨s, v, hs, hv⟩ := steady_cgh_tensor_common_subsequence h p hb hB hC hσ hid hR hr'
      (fun n => hp (ν n)) _ hlev hratio (fun n => H (ν n)) (fun n z hz => hH (ν n) z hz)
      (fun k => hH0 (ν k)) hphi hR₀ co hconn hlo W
    refine ⟨s, v, hs, fun i ab => ⟨(hv i ab).1, (hv i ab).2, fun K hK hKU => ?_⟩⟩
    exact levelComponent_tendstoUniformlyOn h p _ co hphi (W i) (fun n => H (ν n))
      (fun n => r (ν n)/C) (fun n => (div_pos (hp (ν n)) hC).ne') hc0.ne' hratio hs ab
      (hv i ab).1 (hv i ab).2 hK hKU

end BryantVerification.TensorChart
