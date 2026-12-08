import BryantSymmetry.SteadyCGHAxisLimit

/-! One orientation of the limit axis on connected compact sets.

`steady_normalized_CGH_axis_limit` identifies the limit of the actual axes pointwise,
with a sign which may a priori depend on the point. The limit components are
continuous, and the axial coordinate of the classified cylinder is a smooth function
in the chart. Its differential evaluated on the limit components is therefore a
continuous function with constant square `C > 0`; on a connected set it is constant.
Hence one sign serves a whole connected compact set of the common cylinder. -/
noncomputable section
set_option autoImplicit false
open Bundle Manifold Set Filter
open scoped Manifold ContDiff Topology
universe u
namespace BryantVerification.VectorTransport
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Curvature
open DifferentialGeometry.Geometry.Connection DifferentialGeometry.CheegerGromovCompactness
open DifferentialGeometry.PDE.RicciFlow.Perelman.CanonicalNeighborhood
open DifferentialGeometry.PDE.RicciFlow.Perelman.CanonicalNeighborhood.FiniteHorn
open DifferentialGeometry.PDE.RicciFlow.Surgery.Topology
open DifferentialGeometry.Geometry.Metric DifferentialGeometry.PDE.RicciFlow.Perelman.KappaSolutions
open BryantVerification.CylinderGradient
open BryantVerification.ParabolicLp BryantVerification.Killing
open BryantVerification.CGHCoordinates BryantVerification.UpstreamAdapter BryantVerification.Symmetry
set_option maxHeartbeats 1600000
set_option backward.isDefEq.respectTransparency false
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace
attribute [local instance] PointedRiemannianManifold.topology PointedRiemannianManifold.charted
  PointedRiemannianManifold.smooth PointedRiemannianManifold.t2 PointedRiemannianManifold.sigmaCompact
attribute [local instance] PointedFlowData.topology PointedFlowData.charted
  PointedFlowData.smooth PointedFlowData.t2 PointedFlowData.sigmaCompact
attribute [local instance] sourceDomTop sourceDomCharted sourceDomSmooth sourceDomT2
  targetDomTop targetDomCharted targetDomSmooth targetDomT2 cghSupCharted cghSup_isManifold
local notation "ST" => WithLp 2 (ℝ × EuclideanSpace ℝ (Fin 3))

section Height
variable {N : Type*} [TopologicalSpace N] [ChartedSpace (EuclideanSpace ℝ (Fin 3)) N]
  [IsManifold (𝓡 3) ∞ N]
private local instance : ∀ p : SpatialNeckCylinder,
    NormedAddCommGroup (TangentSpace SpatialNeckCylinderModel p) :=
  fun _ => inferInstanceAs (NormedAddCommGroup (EuclideanSpace ℝ (Fin 2) × ℝ))
private local instance : ∀ p : SpatialNeckCylinder,
    NormedSpace ℝ (TangentSpace SpatialNeckCylinderModel p) :=
  fun _ => inferInstanceAs (NormedSpace ℝ (EuclideanSpace ℝ (Fin 2) × ℝ))

/-- The axial coordinate of the classified cylinder, read in a supnorm chart of the
limit manifold. -/
def chartAxialHeight (e : SpatialNeckCylinder ≃ₘ⟮SpatialNeckCylinderModel, I3⟯ N) (α : N)
    (y : Model 3) : ℝ :=
  (e.symm ((extChartAt (model 3) α).symm y)).2

theorem chartAxialHeight_contDiffOn (e : SpatialNeckCylinder ≃ₘ⟮SpatialNeckCylinderModel, I3⟯ N)
    (α : N) : ContDiffOn ℝ ∞ (chartAxialHeight e α) (extChartAt (model 3) α).target := by
  rw [← contMDiffOn_iff_contDiffOn]
  have h1 := contMDiffOn_extChartAt_symm (I := model 3) (n := ∞) α
  have h2 : ContMDiff (model 3) I3 ∞ (id : N → N) := cghSup_contMDiff_toR17
  have h3 : ContMDiff I3 SpatialNeckCylinderModel ∞ e.symm := e.symm.contMDiff
  have h4 : ContMDiff SpatialNeckCylinderModel 𝓘(ℝ, ℝ) ∞ (Prod.snd : SpatialNeckCylinder → ℝ) :=
    contMDiff_snd
  exact (h4.comp (h3.comp h2)).comp_contMDiffOn h1

omit [IsManifold (𝓡 3) ∞ N] in
/-- The differential of a diffeomorphism followed by that of its inverse. -/
theorem mfderiv_symm_mfderiv (e : SpatialNeckCylinder ≃ₘ⟮SpatialNeckCylinderModel, I3⟯ N)
    (p : SpatialNeckCylinder) (V : TangentSpace SpatialNeckCylinderModel p) :
    mfderiv I3 SpatialNeckCylinderModel e.symm (e p)
      (mfderiv SpatialNeckCylinderModel I3 e p V) = V := by
  have h := mfderiv_comp_apply p (e.symm.mdifferentiable (by simp) (e p))
    (e.mdifferentiable (by simp) p) V
  have hid : mfderiv SpatialNeckCylinderModel SpatialNeckCylinderModel (⇑e.symm ∘ ⇑e) p =
      ContinuousLinearMap.id ℝ (TangentSpace SpatialNeckCylinderModel p) := by
    have hfun : (⇑e.symm ∘ ⇑e) = id := funext e.symm_apply_apply
    rw [hfun]
    exact mfderiv_id
  rw [hid] at h
  exact h.symm

/-- The differential of the axial coordinate on chart components is the axial component
of the genuine tangent vector in the cylinder coordinates. -/
theorem chartAxialHeight_fderiv (e : SpatialNeckCylinder ≃ₘ⟮SpatialNeckCylinderModel, I3⟯ N)
    (α : N) {y : Model 3} (hy : y ∈ (extChartAt (model 3) α).target) (w : Model 3) :
    fderiv ℝ (chartAxialHeight e α) y w =
      (mfderiv I3 SpatialNeckCylinderModel e.symm ((extChartAt (model 3) α).symm y)
        (r17EuclideanEquiv (trivFromE (model 3) α ((extChartAt (model 3) α).symm y) w))).2 := by
  let q : N := (extChartAt (model 3) α).symm y
  let w' : TangentSpace 𝓘(ℝ, Model 3) y := w
  have hq : q ∈ (chartAt (Model 3) α).source := by
    have hh := (extChartAt (model 3) α).map_target hy
    rwa [extChartAt_source] at hh
  have hch : MDifferentiableAt 𝓘(ℝ, Model 3) (model 3) (extChartAt (model 3) α).symm y :=
    ((contMDiffOn_extChartAt_symm (I := model 3) (n := ∞) α).contMDiffAt
      ((isOpen_extChartAt_target α).mem_nhds hy)).mdifferentiableAt (by simp)
  have hid : MDifferentiableAt (model 3) I3 (cghSupEquiv N) q :=
    (cghSupEquiv N).mdifferentiable (by simp) q
  have hes : MDifferentiableAt I3 SpatialNeckCylinderModel e.symm (cghSupEquiv N q) :=
    e.symm.mdifferentiable (by simp) _
  have hsnd : MDifferentiableAt SpatialNeckCylinderModel 𝓘(ℝ, ℝ)
      (Prod.snd : SpatialNeckCylinder → ℝ) (e.symm (cghSupEquiv N q)) := mdifferentiableAt_snd
  have e1 := mfderiv_comp_apply y (hsnd.comp _ hes) (hid.comp y hch) w'
  have e2 := mfderiv_comp_apply y hid hch w'
  have e3 := mfderiv_comp_apply (cghSupEquiv N q) hsnd hes
    (mfderiv (model 3) I3 (cghSupEquiv N) q
      (mfderiv 𝓘(ℝ, Model 3) (model 3) (extChartAt (model 3) α).symm y w'))
  have htriv : trivFromE (model 3) α q =
      mfderiv 𝓘(ℝ, Model 3) (model 3) (extChartAt (model 3) α).symm y := by
    have hh := TangentBundle.symmL_trivializationAt (𝕜 := ℝ) (I := model 3) (x₀ := α) hq
    rw [(extChartAt (model 3) α).right_inv hy] at hh
    rw [← mfderivWithin_univ]
    simpa using hh
  have s1 : mfderiv SpatialNeckCylinderModel 𝓘(ℝ, ℝ) (Prod.snd : SpatialNeckCylinder → ℝ)
      (e.symm (cghSupEquiv N q)) = ContinuousLinearMap.snd ℝ _ _ := mfderiv_snd
  have s2 := cghSupEquiv_mfderiv (M := N) q
  have h0 : fderiv ℝ (chartAxialHeight e α) y w =
      mfderiv 𝓘(ℝ, Model 3) 𝓘(ℝ, ℝ)
        ((Prod.snd ∘ e.symm) ∘ (cghSupEquiv N ∘ (extChartAt (model 3) α).symm)) y w' := by
    rw [mfderiv_eq_fderiv]
    rfl
  have f1 : mfderiv 𝓘(ℝ, Model 3) (model 3) (extChartAt (model 3) α).symm y w' =
      trivFromE (model 3) α q w := (DFunLike.congr_fun htriv w).symm
  have f2 : mfderiv (model 3) I3 (cghSupEquiv N) q
      (mfderiv 𝓘(ℝ, Model 3) (model 3) (extChartAt (model 3) α).symm y w') =
      r17EuclideanEquiv (trivFromE (model 3) α q w) :=
    (congrArg (fun X : Model 3 =>
      (mfderiv (model 3) I3 (cghSupEquiv N) q X : EuclideanSpace ℝ (Fin 3))) f1).trans
      (DFunLike.congr_fun s2 _)
  have f3 := DFunLike.congr_fun s1 (mfderiv I3 SpatialNeckCylinderModel e.symm (cghSupEquiv N q)
    (mfderiv (model 3) I3 (cghSupEquiv N) q
      (mfderiv 𝓘(ℝ, Model 3) (model 3) (extChartAt (model 3) α).symm y w')))
  have f4 := congrArg (fun X : EuclideanSpace ℝ (Fin 3) =>
    (mfderiv I3 SpatialNeckCylinderModel e.symm q X : EuclideanSpace ℝ (Fin 2) × ℝ)) f2
  exact h0.trans (e1.trans ((congrArg (fun X : EuclideanSpace ℝ (Fin 3) =>
    (mfderiv I3 𝓘(ℝ, ℝ) (Prod.snd ∘ e.symm) (cghSupEquiv N q) X : ℝ)) e2).trans
      (e3.trans (f3.trans (congrArg Prod.snd f4)))))

/-- A continuous family of chart components which is pointwise `± √C` times the axial
field has one sign on a connected parameter space. -/
theorem classified_axis_one_sign (e : SpatialNeckCylinder ≃ₘ⟮SpatialNeckCylinderModel, I3⟯ N)
    (α : N) {K : Type*} [TopologicalSpace K] [PreconnectedSpace K]
    (y w : K → Model 3) (hyc : Continuous y) (hwc : Continuous w)
    (hy : ∀ z, y z ∈ (extChartAt (model 3) α).target) {C : ℝ} (hC : 0 < C)
    (hpt : ∀ z, ∃ τ : ℝ, (τ = 1 ∨ τ = -1) ∧
      r17EuclideanEquiv (trivFromE (model 3) α ((extChartAt (model 3) α).symm (y z)) (w z)) =
        mfderiv SpatialNeckCylinderModel I3 e (e.symm ((extChartAt (model 3) α).symm (y z)))
          ((0, τ * Real.sqrt C) : TangentSpace SpatialNeckCylinderModel
            (e.symm ((extChartAt (model 3) α).symm (y z))))) :
    ∃ τ : ℝ, (τ = 1 ∨ τ = -1) ∧ ∀ z,
      r17EuclideanEquiv (trivFromE (model 3) α ((extChartAt (model 3) α).symm (y z)) (w z)) =
        mfderiv SpatialNeckCylinderModel I3 e (e.symm ((extChartAt (model 3) α).symm (y z)))
          ((0, τ * Real.sqrt C) : TangentSpace SpatialNeckCylinderModel
            (e.symm ((extChartAt (model 3) α).symm (y z)))) := by
  by_cases hne : Nonempty K
  swap
  · exact ⟨1, Or.inl rfl, fun z => (hne ⟨z⟩).elim⟩
  obtain ⟨z₀⟩ := hne
  let A : K → ℝ := fun z => fderiv ℝ (chartAxialHeight e α) (y z) (w z)
  have hA : Continuous A := by
    have hd := (chartAxialHeight_contDiffOn e α).continuousOn_fderiv_of_isOpen
      (isOpen_extChartAt_target α) (by simp)
    exact (hd.comp_continuous hyc hy).clm_apply hwc
  have hval (z : K) (τ : ℝ)
      (hτ : r17EuclideanEquiv (trivFromE (model 3) α ((extChartAt (model 3) α).symm (y z)) (w z)) =
        mfderiv SpatialNeckCylinderModel I3 e (e.symm ((extChartAt (model 3) α).symm (y z)))
          ((0, τ * Real.sqrt C) : TangentSpace SpatialNeckCylinderModel
            (e.symm ((extChartAt (model 3) α).symm (y z))))) : A z = τ * Real.sqrt C := by
    have h1 := chartAxialHeight_fderiv e α (hy z) (w z)
    have hh := mfderiv_symm_mfderiv e (e.symm ((extChartAt (model 3) α).symm (y z)))
      ((0, τ * Real.sqrt C) : TangentSpace SpatialNeckCylinderModel
        (e.symm ((extChartAt (model 3) α).symm (y z))))
    rw [e.apply_symm_apply] at hh
    have h2 := (congrArg (fun X : EuclideanSpace ℝ (Fin 3) =>
      (mfderiv I3 SpatialNeckCylinderModel e.symm ((extChartAt (model 3) α).symm (y z)) X :
        EuclideanSpace ℝ (Fin 2) × ℝ)) hτ).trans hh
    exact h1.trans (congrArg Prod.snd h2)
  have hpos := Real.sqrt_pos.mpr hC
  have hsq (z : K) : (A z)^2 = C := by
    obtain ⟨τ, hτ, hW⟩ := hpt z
    rw [hval z τ hW]
    rcases hτ with rfl | rfl <;> simp [Real.sq_sqrt hC.le]
  have hconst := continuous_fixed_square z₀ hA hC hsq
  obtain ⟨τ₀, hτ₀, hW₀⟩ := hpt z₀
  refine ⟨τ₀, hτ₀, fun z => ?_⟩
  obtain ⟨τ, hτ, hW⟩ := hpt z
  have heq : τ = τ₀ := by
    have h1 := hval z τ hW
    have h2 := hval z₀ τ₀ hW₀
    have h3 := hconst z
    rw [h1, h2] at h3
    exact mul_right_cancel₀ hpos.ne' h3
  rw [← heq]
  exact hW

end Height

variable {τ₀ : ℝ}
variable {M : Type u} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M] [SigmaCompactSpace M]
  {g : SmoothRiemannianMetric (model 3) M} {f : C^∞⟮model 3,M;ℝ⟯} {κ : ℝ}

/-- The identified limit axis: real, nonzero, pointwise `± √C` times the axial field of
the cylinder classified on the same CGH data, and with one orientation on every
connected compact set of the common cylinder. All data are produced from the soliton
and the escaping sequence. -/
theorem steady_normalized_CGH_axis_limit_oriented (h : SteadyNoncollapsed3 g f κ) (p : M)
    (x : ℕ → M)
    (hescape : Tendsto (fun n => (riemannianEDistOf g p (x n)).toReal) atTop atTop) :
    ∃ (P : PointedRiemannianManifold.{u,0,0} I3) (phi : ℕ → ℕ), StrictMono phi ∧
      ∃ (Phi : PointedCGHMaps (steadyNormalizedSeq h p x) P phi)
        (R : SmoothRiemannianMetric I3 P.M) (bf : BumpFamily Phi)
        (hsrc : SourceIsSigmaCompact Phi) (htgt : TargetIsSigmaCompact Phi)
        (co : HalfLineMetricConvergenceData Phi R bf hsrc htgt)
        (mark : SpatialNeckSphere)
        (e : SpatialNeckCylinder ≃ₘ⟮SpatialNeckCylinderModel, I3⟯ P.M),
        e (mark, 0) = P.basepoint ∧
        (∀ s : ℝ, ∀ hs : s ≤ 0, Diffeomorph.pullbackMetricCross (co.gInf s) e =
          scalarOneShrinkingCylinderMetric s (hs.trans_lt (by norm_num))) ∧
        ∃ C : ℝ, 0 < C ∧
        ∀ (τ₀ : ℝ), τ₀ < 0 → ∀ (α : P.M) (y₀ : Model 3), y₀ ∈ (extChartAt (model 3) α).target →
        ∀ (b : OrthonormalBasis (Fin 3) ℝ (EuclideanSpace ℝ (Fin 3))),
        ∃ a : CGHCommonCoefficients Phi R bf hsrc htgt co τ₀ α y₀ b,
          ∀ K : ℕ → Set ST, (∀ j, IsCompact (K j)) →
          (∀ j, K j ⊆ parabolicCylinder (a.radius/2)) →
          ∃ σ : ℕ → ℕ, StrictMono σ ∧ ∀ j, ∃ v : K j → (Fin 3 → ℂ), Continuous v ∧
            TendstoUniformly (fun n (z : K j) k =>
              vectorFamilyEuclidean (steadyCGHAxis h p x Phi (co.φ (a.start+σ n)))
                (a.center (σ n)) b τ₀ y₀ k z) v atTop ∧
            (∀ z : K j, (∀ k, v z k = (((v z k).re : ℝ) : ℂ)) ∧ (fun k => (v z k).re) ≠ 0) ∧
            (∀ z : K j, ∃ τ : ℝ, (τ = 1 ∨ τ = -1) ∧
              r17EuclideanEquiv (trivFromE (model 3) α
                ((extChartAt (model 3) α).symm (shiftedRealCoordinates b τ₀ y₀ z).2)
                (fun k => (v z k).re)) =
              mfderiv SpatialNeckCylinderModel I3 e
                (e.symm ((extChartAt (model 3) α).symm (shiftedRealCoordinates b τ₀ y₀ z).2))
                ((0, τ * Real.sqrt C) : TangentSpace SpatialNeckCylinderModel
                  (e.symm ((extChartAt (model 3) α).symm
                    (shiftedRealCoordinates b τ₀ y₀ z).2)))) ∧
            (PreconnectedSpace (K j) → ∃ τ : ℝ, (τ = 1 ∨ τ = -1) ∧ ∀ z : K j,
              r17EuclideanEquiv (trivFromE (model 3) α
                ((extChartAt (model 3) α).symm (shiftedRealCoordinates b τ₀ y₀ z).2)
                (fun k => (v z k).re)) =
              mfderiv SpatialNeckCylinderModel I3 e
                (e.symm ((extChartAt (model 3) α).symm (shiftedRealCoordinates b τ₀ y₀ z).2))
                ((0, τ * Real.sqrt C) : TangentSpace SpatialNeckCylinderModel
                  (e.symm ((extChartAt (model 3) α).symm
                    (shiftedRealCoordinates b τ₀ y₀ z).2)))) := by
  obtain ⟨P,phi,hphi,Phi,R,bf,hsrc,htgt,co,mark,e,hmark,hmodel,C,hC,H⟩ :=
    steady_normalized_CGH_axis_limit h p x hescape
  refine ⟨P,phi,hphi,Phi,R,bf,hsrc,htgt,co,mark,e,hmark,hmodel,C,hC,?_⟩
  intro τ₀ hτ₀ α y₀ hy₀ b
  obtain ⟨a,Ha⟩ := H τ₀ hτ₀ α y₀ hy₀ b
  refine ⟨a,?_⟩
  intro K hK hKR
  obtain ⟨σ,hσ,Hσ⟩ := Ha K hK hKR
  refine ⟨σ,hσ,fun j => ?_⟩
  obtain ⟨v,hvc,hvu,hz⟩ := Hσ j
  have hre (z : K j) (w : Model 3) (hw : ∀ k, v z k = (w k : ℂ)) :
      (fun k => (v z k).re) = w := by
    funext k
    rw [hw k]
    exact Complex.ofReal_re _
  have hpt : ∀ z : K j, ∃ τ : ℝ, (τ = 1 ∨ τ = -1) ∧
      r17EuclideanEquiv (trivFromE (model 3) α
        ((extChartAt (model 3) α).symm (shiftedRealCoordinates b τ₀ y₀ z).2)
        (fun k => (v z k).re)) =
      mfderiv SpatialNeckCylinderModel I3 e
        (e.symm ((extChartAt (model 3) α).symm (shiftedRealCoordinates b τ₀ y₀ z).2))
        ((0, τ * Real.sqrt C) : TangentSpace SpatialNeckCylinderModel
          (e.symm ((extChartAt (model 3) α).symm (shiftedRealCoordinates b τ₀ y₀ z).2))) := by
    intro z
    obtain ⟨w,hw,_,τ,hτ,hW⟩ := hz z
    rw [hre z w hw]
    exact ⟨τ,hτ,hW⟩
  refine ⟨v,hvc,hvu,?_,hpt,?_⟩
  · intro z
    obtain ⟨w,hw,hw0,_⟩ := hz z
    have he := hre z w hw
    refine ⟨fun k => ?_,?_⟩
    · rw [hw k]
      simp
    · rw [he]
      exact hw0
  · intro hconn
    have hcoord : Continuous (shiftedRealCoordinates b τ₀ y₀) :=
      continuous_iff_continuousAt.mpr fun z =>
        (shiftedRealCoordinates_hasFDerivAt b τ₀ y₀ z).continuousAt
    have hyc : Continuous (fun z : K j => (shiftedRealCoordinates b τ₀ y₀ (z : ST)).2) :=
      continuous_snd.comp (hcoord.comp continuous_subtype_val)
    have hwc : Continuous (fun z : K j => (fun k => (v z k).re : Model 3)) :=
      continuous_pi fun k => Complex.continuous_re.comp ((continuous_apply k).comp hvc)
    have hy : ∀ z : K j, (shiftedRealCoordinates b τ₀ y₀ (z : ST)).2 ∈
        (extChartAt (model 3) α).target := by
      intro z
      have hzo : (z : ST) ∈ parabolicCylinder a.outer :=
        parabolicCylinder_mono (by linarith [a.radius_pos])
          (by linarith [a.radius_pos, a.radius_lt_outer]) (hKR j z.property)
      exact (cgh_common_chart_point Phi R bf hsrc htgt co α y₀ b a 0 (z : ST) hzo).1
    exact classified_axis_one_sign e α
      (fun z : K j => (shiftedRealCoordinates b τ₀ y₀ (z : ST)).2)
      (fun z : K j => (fun k => (v z k).re : Model 3)) hyc hwc hy hC hpt

end BryantVerification.VectorTransport
