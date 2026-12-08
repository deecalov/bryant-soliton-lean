import BryantSymmetry.LevelCylinderMap
import BryantSymmetry.FlowedLimitTensorLevel
import BryantSymmetry.LimitTensorAxisParallel

/-! The limit of the kernel tensors on the model cylinder, in the level time.

The limit tensor field of Part 36 lives on the limit manifold `P.M` of the accepted data, in
the accepted times `t ∈ (-c Tend, 0)`, `c = 1/(1 - Tend)`; it is covariantly constant along
the axis (Part 37). Here it is transferred to the model cylinder of Part 21:

* **`limit_tensor_cylinder_axis_parallel`**: at every point `X = e u` of the limit manifold
  and every accepted time, the covariant derivative of the limit along any vector whose
  Euclidean form is the image under `e` of an axial vector `(0, λ)` vanishes on all pairs of
  vectors (the windows cover the limit manifold; the statement of Part 37 on the coordinate
  frames; linearity);
* **`flowed_cgh_cylinder_limit`**: for the sequence of Part 20 with symmetric kernel tensors
  and a base time `Tend ∈ (0, 1)` there is a family `A s` of two-tensor fields on the model
  cylinder which is jointly smooth before `Tend`, and for every `s ∈ (0, Tend)` is height
  invariant, symmetric, solves the Lichnerowicz heat equation of the shrinking cylinder
  metric `2 (1 - s) round + dz²`, and satisfies `|A s| ≤ 2B/(1 - s)`. It is
  `cylinderLevelFamily (levelCylinderMap e c) c Tend` of the limit tensor field: the level
  time `s` is the accepted time `t = c (s - Tend)` and the height is scaled by `√c`.

These are the properties required of the limit in `NeckTensorCylinderLimitBefore` except for
the convergence of the Ricci-subtracted norms on the necks (item (g)). -/
noncomputable section
set_option autoImplicit false
open Bundle Manifold Set Filter
open scoped Manifold ContDiff Topology
universe u
namespace BryantVerification.TensorChart
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Connection
open DifferentialGeometry.Geometry.Curvature DifferentialGeometry.Geometry.Operator
open DifferentialGeometry.Geometry.Metric DifferentialGeometry.CheegerGromovCompactness
open DifferentialGeometry.Geometry.Riemannian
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
open BryantVerification.CylinderGradient BryantVerification.CylinderVector
set_option maxHeartbeats 2400000
set_option backward.isDefEq.respectTransparency false
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace
private local instance : Fact (Module.finrank ℝ (EuclideanSpace ℝ (Fin 3)) = 2+1) := ⟨by simp⟩
local notation "E3" => EuclideanSpace ℝ (Fin 3)
local notation "ST3" => WithLp 2 (ℝ × E3)
local notation "J" => Fin 3 × Fin 3
local notation "Cyl" => SpatialNeckCylinder
local notation "Ic" => SpatialNeckCylinderModel
attribute [local instance] PointedRiemannianManifold.topology PointedRiemannianManifold.charted
  PointedRiemannianManifold.smooth PointedRiemannianManifold.t2 PointedRiemannianManifold.sigmaCompact
attribute [local instance] PointedFlowData.topology PointedFlowData.charted
  PointedFlowData.smooth PointedFlowData.t2 PointedFlowData.sigmaCompact
attribute [local instance] sourceDomTop sourceDomCharted sourceDomSmooth sourceDomT2
  targetDomTop targetDomCharted targetDomSmooth targetDomT2 cghSupCharted cghSup_isManifold

variable {M : Type u} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M] [SigmaCompactSpace M]
  {g : SmoothRiemannianMetric (model 3) M} {f : C^∞⟮model 3,M;ℝ⟯} {κ : ℝ}

section Parallel
variable (h : SteadyNoncollapsed3 g f κ) (p : M) (y : ℕ → M)
  {P : PointedRiemannianManifold.{u,0,0} I3} {phi : ℕ → ℕ}
  (Phi : PointedCGHMaps (steadyNormalizedSeq h p y) P phi)
  {R₀ : SmoothRiemannianMetric I3 P.M} {bf : BumpFamily Phi}
  {hsrc : SourceIsSigmaCompact Phi} {htgt : TargetIsSigmaCompact Phi}
  (co : HalfLineMetricConvergenceData Phi R₀ bf hsrc htgt) {lo : ℝ}
  (H : ℕ → Tensor0SField (I := model 3) (M := M) (n := ∞) 2)

/-- **The limit tensor field is covariantly constant along the images of the axial vectors of
the cylinder, on all pairs of vectors.** -/
theorem limit_tensor_cylinder_axis_parallel (hH0 : ∀ k, tensorDriftField g f (H k) = 0)
    (hescape : Tendsto (fun n => (riemannianEDistOf g p (y n)).toReal) atTop atTop)
    (hphi : StrictMono phi)
    (ec : Cyl ≃ₘ⟮Ic, I3⟯ P.M)
    (hmodel : ∀ s : ℝ, ∀ hs : s ≤ 0, Diffeomorph.pullbackMetricCross (co.gInf s) ec =
      scalarOneShrinkingCylinderMetric s (hs.trans_lt (by norm_num)))
    (W : ℕ → CGHTensorWindow co lo) (s : ℕ → ℕ) (hs : StrictMono s)
    (A : ℝ → Tensor0SField (I := model 3) (M := P.M) (n := ∞) 2)
    (hcover : ∀ x : P.M, ∃ i, x ∈ (extChartAt (model 3) (W i).α).source ∧
      ∀ z : ST3, (stCoord z).1 ∈ Ioo lo (0:ℝ) →
        (stCoord z).2 = extChartAt (model 3) (W i).α x → z ∈ (W i).U)
    (hcomp : ∀ i ab, ContDiffOn ℝ ∞ (tensorComponent (W i).α A ab) (W i).U ∧
      MapCInfConvergenceOnCompacts (W i).U
        (fun k => windowComponent h p y co (W i) H (s k) ab) (tensorComponent (W i).α A ab))
    {t : ℝ} (ht : t ∈ Ioo lo (0:ℝ)) (u : Cyl) (lam : ℝ)
    (D : TangentSpace (model 3) (ec u))
    (hD : r17EuclideanEquiv D = mfderiv Ic I3 ec u ((0, lam) : TangentSpace Ic u))
    (v w : TangentSpace (model 3) (ec u)) :
    covDerivOfField (supMetric (co.gInf t)) (A t) 1 (ec u)
      (Fin.cons D (vec2 v w) : Fin 3 → TangentSpace (model 3) (ec u)) = 0 := by
  obtain ⟨C₀, hC₀, hpar⟩ := limit_tensor_axis_parallel h p y Phi co H hH0 hescape hphi ec hmodel
    (lo := lo)
  obtain ⟨i, hsrcX, hcov⟩ := hcover (ec u)
  obtain ⟨z, hz1, hz2⟩ : ∃ z : ST3, (stCoord z).1 = t ∧
      (stCoord z).2 = extChartAt (model 3) (W i).α (ec u) :=
    ⟨stCoord.symm (t, extChartAt (model 3) (W i).α (ec u)), by simp, by simp⟩
  have hzU : z ∈ (W i).U := hcov z (by rw [hz1]; exact ht) hz2
  have hback : (extChartAt (model 3) (W i).α).symm (stCoord z).2 = ec u := by
    rw [hz2]
    exact (extChartAt (model 3) (W i).α).left_inv hsrcX
  obtain ⟨ζ, sg, hsg, hax, hzero⟩ := hpar (W i) s hs A (fun ab => (hcomp i ab).1)
    (fun ab => (hcomp i ab).2) z hzU
  rw [hback] at hax hzero
  rw [hz1] at hzero
  rw [ec.symm_apply_apply] at hax
  have hbase : ec u ∈ (trivializationAt (Model 3) (TangentSpace (model 3)) (W i).α).baseSet := by
    have h1 := hsrcX
    rwa [extChartAt_source] at h1
  -- the vector `D` is a multiple of the limit axis
  have hne : sg * Real.sqrt C₀ ≠ 0 := by
    have hroot : Real.sqrt C₀ ≠ 0 := (Real.sqrt_pos.mpr hC₀).ne'
    rcases hsg with h1 | h1 <;> rw [h1] <;> simpa using hroot
  have hvec : ((0, lam) : TangentSpace Ic u) =
      (lam/(sg * Real.sqrt C₀)) • ((0, sg * Real.sqrt C₀) : TangentSpace Ic u) := by
    apply Prod.ext
    · simp
    · change lam = lam/(sg * Real.sqrt C₀) * (sg * Real.sqrt C₀)
      rw [div_mul_cancel₀ _ hne]
  have hDZ : D = (lam/(sg * Real.sqrt C₀)) •
      trivFromE (model 3) (W i).α (ec u) ζ := by
    apply r17EuclideanEquiv.injective
    rw [hD, hvec, map_smul, map_smul, hax]
  rw [hDZ]
  have hsm := (covDerivOfField (supMetric (co.gInf t)) (A t) 1 (ec u)).cons_smul
    (vec2 v w) (lam/(sg * Real.sqrt C₀)) (trivFromE (model 3) (W i).α (ec u) ζ)
  rw [hsm, covDeriv_one_eq_zero_of_frame (supMetric (co.gInf t)) (A t) (W i).α hbase _ hzero v w,
    smul_zero]

end Parallel

/-- **The limit of the kernel tensors on the model cylinder.** For the sequence of Part 20
(`u(q n) = τ r n`, `r n → ∞`, the scalar curvature between `a/u` and `b/u`, symmetric kernel
tensors `H n` with `|H n| ≤ B r n/u` on `{u ≤ r n}`) and a base time `Tend ∈ (0, 1)` there is
a family of two-tensor fields on the model cylinder, jointly smooth before `Tend`, whose
slices at the times `s ∈ (0, Tend)` are height invariant, symmetric, solve the Lichnerowicz
heat equation of the shrinking cylinder, and are bounded by `2B/(1 - s)`. -/
theorem flowed_cgh_cylinder_limit (h : SteadyNoncollapsed3 g f κ) (p : M)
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
    (hH0 : ∀ k, tensorDriftField g f (H k) = 0)
    (hsym : ∀ (n : ℕ) (z : M) (v w : TangentSpace (model 3) z),
      H n z (vec2 v w) = H n z (vec2 w v)) :
    ∃ A : ℝ → CylinderTwoTensor,
      CylinderJointSmoothBefore Tend A ∧
      (∀ s, ∀ hs : s ∈ Ioo (0:ℝ) Tend,
        HeightInvariant (A s) ∧ SymmetricSlice (A s) ∧
          CylinderHeatAt A s (hs.2.trans hT.2)) ∧
      ∀ s, ∀ hs : s ∈ Ioo (0:ℝ) Tend, ∀ x : Cyl,
        Real.sqrt (normSq0S (shrinkingCylinderMetric s (hs.2.trans hT.2)) x 2 (A s x)) ≤
          2*B/(1-s) := by
  obtain ⟨ν, hν, -, P, phi, hphi, Phi, R₀, -, bf, hsrc, htgt, co, -, -, ⟨-, e, -, hcyl⟩,
      W, s, A, hs, hcover, hcomp, hsmooth, hvals, hnorm⟩ :=
    flowed_cgh_limit_tensor_level h p ha hb hB hC hτ hT hid hRl hR hr hp q hq H hH hH0 hsym
  have hσ : 0 < 1-Tend := sub_pos.mpr hT.2
  have hσne : 1-Tend ≠ 0 := hσ.ne'
  have hc : (0:ℝ) < 1/(1-Tend) := one_div_pos.mpr hσ
  have hescape : Tendsto (fun n => (riemannianEDistOf g p
      (flowedMarkedPoints h r q C τ Tend ν n)).toReal) atTop atTop :=
    flowed_points_escape h (tensorSequenceFlow h) p hC hb hτ ⟨hT.1.le, hT.2⟩ hid hR
      (hr.comp hν.tendsto_atTop) (fun n => hp (ν n)) (fun n => q (ν n)) (fun n => hq (ν n))
  have htime : ∀ s' ∈ Ioo (0:ℝ) Tend,
      1/(1-Tend)*(s'-Tend) ∈ Ioo (-(1/(1-Tend)*Tend)) (0:ℝ) := by
    intro s' hs'
    constructor
    · have h1 := mul_pos hc hs'.1
      linarith [mul_sub (1/(1-Tend)) s' Tend]
    · exact mul_neg_of_pos_of_neg hc (by linarith [hs'.2])
  have hmetric : ∀ s' (hs' : s' ∈ Ioo (0:ℝ) Tend),
      Diffeomorph.pullbackMetricCross
        (scaleMetric (1/(1-Tend))⁻¹ (inv_pos.mpr hc)
          (supMetric (co.gInf (1/(1-Tend)*(s'-Tend)))))
        (levelCylinderMap e (1/(1-Tend)) hc) = shrinkingCylinderMetric s' (hs'.2.trans hT.2) := by
    intro s' hs'
    have ht0 : 1/(1-Tend)*(s'-Tend) ≤ 0 := (htime s' hs').2.le
    refine levelCylinderMap_metric (co.gInf _) e hc (hs'.2.trans hT.2) (ht0.trans_lt one_pos)
      (hcyl _ ht0) ?_
    field_simp
    ring
  refine ⟨cylinderLevelFamily (levelCylinderMap e (1/(1-Tend)) hc) (1/(1-Tend)) Tend A,
    cylinderLevelFamily_jointSmooth _ A hsmooth htime, fun s' hs' => ⟨?_, ?_, ?_⟩,
    fun s' hs' x => ?_⟩
  · refine cylinderLevelFamily_heightInvariant _ (fun t => supMetric (co.gInf t)) A hc
      (hs'.2.trans hT.2) (hmetric s' hs') fun x v w => ?_
    exact limit_tensor_cylinder_axis_parallel h p (flowedMarkedPoints h r q C τ Tend ν) Phi co
      (fun n => H (ν n)) (fun k => hH0 (ν k)) hescape hphi e hcyl W s hs A hcover hcomp
      (htime s' hs') (x.1, Real.sqrt (1/(1-Tend)) * x.2) (Real.sqrt (1/(1-Tend)))
      (mfderiv Ic (model 3) (levelCylinderMap e (1/(1-Tend)) hc) x (axisSection x))
      (levelCylinderMap_axis e (1/(1-Tend)) hc x) v w
  · exact cylinderLevelFamily_symm _ _ Tend A s' fun y v w =>
      (hvals _ (htime s' hs') y v w).2.1
  · exact cylinderLevelFamily_heat _ (fun t => supMetric (co.gInf t)) A hc (hs'.2.trans hT.2)
      (hmetric s' hs') fun y v w => (hvals _ (htime s' hs') y v w).2.2
  · rw [cylinderLevelFamily_norm _ (fun t => supMetric (co.gInf t)) A hc (hs'.2.trans hT.2)
      (hmetric s' hs') x]
    have hbound := (hnorm _ (htime s' hs') (levelCylinderMap e (1/(1-Tend)) hc x)).2
    have hlevel : Tend + 1/(1-Tend)*(s'-Tend)/(1/(1-Tend)) = s' := by
      field_simp
      ring
    rw [hlevel] at hbound
    exact hbound

end BryantVerification.TensorChart
