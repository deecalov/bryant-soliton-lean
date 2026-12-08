import BryantSymmetry.NeckWholeLevel

noncomputable section
open Bundle Manifold Set Filter
open scoped Manifold ContDiff Topology
namespace BryantVerification.Symmetry
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Operator
open DifferentialGeometry.Geometry.Curvature DifferentialGeometry.Geometry.Metric
open DifferentialGeometry.CheegerGromovCompactness
open DifferentialGeometry.PDE.RicciFlow.Perelman.KappaSolutions
open BryantVerification.UpstreamAdapter BryantVerification.CylinderGradient BryantVerification.LevelTransfer
set_option maxHeartbeats 1800000
set_option backward.isDefEq.respectTransparency false
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace
variable {M : Type*} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M] [SigmaCompactSpace M]
  {g : SmoothRiemannianMetric (model 3) M} {f : C^∞⟮model 3, M; ℝ⟯} {kappa : ℝ}
attribute [local instance] r17ThreeCharted r17Three_isManifold r17ThreeTangentT2
private local instance : Fact (Module.finrank ℝ (EuclideanSpace ℝ (Fin 3)) = 2+1) := ⟨by simp⟩

/-- Every sufficiently high entire potential level lies in an arbitrarily
thin axial slab of an arbitrarily accurate genuine neck. -/
theorem steady_whole_level_in_neck_slab (h : SteadyNoncollapsed3 g f kappa)
    {L η : ℝ} (hL : 0 < L) (hη : 0 < η) :
    ∃ ε : ℝ, 0 < ε ∧ ε ≤ η ∧ ε ≤ 1/10000 ∧ L ≤ ε⁻¹ ∧
      ∃ a : ℝ, ∀ p : M, a ≤ paperPotential f p →
        ∃ mark : SpatialNeckSphere, ∃ W : SpatialNeckWitness (r17ThreeMetric g) mark p ε,
          {q | paperPotential f q=paperPotential f p} ⊆
            W.embedding '' {x : spatialNeckBuffer ε | |x.val.2| < L} := by
  let P := Real.pi+L
  have hP : 0 < P := by dsimp [P]; positivity
  let D := L/(4*P)
  have hD : 0 < D := by dsimp [D]; positivity
  have hD1 : D < 1 := by
    dsimp [D]
    apply (div_lt_iff₀ (by positivity : 0 < 4*P)).mpr
    dsimp [P]; nlinarith [Real.pi_pos]
  have hδ : D^2 ≤ 1 := by nlinarith
  let S := max (L+1) (max η⁻¹ (8*P/L))
  have hS : 0 < S := (by linarith : 0 < L+1).trans_le (le_max_left _ _)
  obtain ⟨C,hC,_hid,hneck⟩ := steady_cylindrical_gradient_convergence h
  obtain ⟨ε,hε,hεsmall,hSlength,aN,hN⟩ := hneck (D^2) S (sq_pos_of_pos hD) hS
  have hεS : ε*S ≤ 1 := by
    have hh := mul_le_mul_of_nonneg_left hSlength hε.le
    simpa only [mul_inv_cancel₀ hε.ne'] using hh
  have hηS : η⁻¹ ≤ S := (le_max_left _ _).trans (le_max_right _ _)
  have hεη : ε ≤ η := by
    have hh := (mul_le_mul_of_nonneg_left hηS hε.le).trans hεS
    rw [← div_eq_mul_inv] at hh
    simpa only [one_mul] using (div_le_iff₀ hη).mp hh
  have hPS : 8*P/L ≤ S := (le_max_right _ _).trans (le_max_right _ _)
  have hεP : ε*8*P ≤ L := by
    have hh := (mul_le_mul_of_nonneg_left hPS hε.le).trans hεS
    rw [← mul_div_assoc] at hh
    have hh' := (div_le_iff₀ hL).mp hh
    nlinarith
  have hlength : L ≤ ε⁻¹ := by
    have hh : L ≤ S := (show L ≤ L+1 by linarith).trans (le_max_left _ _)
    exact hh.trans hSlength
  have herr : (Real.sqrt (D^2)+2*ε)*(Real.pi+L) < L := by
    rw [Real.sqrt_sq hD.le]
    have hDP : D*P = L/4 := by dsimp [D]; field_simp
    change (D+2*ε)*P < L
    nlinarith
  obtain ⟨tip,_htip,_hmin,_hcrit,hlevels⟩ := steady_spherical_potential_levels h
  refine ⟨ε,hε,hεη,hεsmall,hlength,max aN (paperPotential f tip+1),?_⟩
  intro p hp
  obtain ⟨mark,W,σ,hσ,hZ⟩ := hN p ((le_max_left _ _).trans hp)
  have hpc : paperPotential f tip < paperPotential f p := by
    have hh := (le_max_right _ _).trans hp
    linarith
  obtain ⟨_hcompact,_hregular,⟨e⟩⟩ := hlevels (paperPotential f p) hpc
  have hconn : IsPreconnected {q | paperPotential f q=paperPotential f p} := by
    have hr : range (fun z => (e z).val) = {q | paperPotential f q=paperPotential f p} := by
      ext q
      constructor
      · rintro ⟨z,rfl⟩; exact (e z).property
      · intro hq; obtain ⟨z,hz⟩ := e.surjective ⟨q,hq⟩
        exact ⟨z,congrArg Subtype.val hz⟩
    rw [← hr]
    exact isPreconnected_range (continuous_subtype_val.comp e.continuous)
  refine ⟨mark,W,?_⟩
  exact neck_whole_level_in_slab W (threePaperPotential f) (threePaperPotential f).contMDiff C
    hconn hL hlength hδ hσ herr (fun x hx => (hZ x hx).le)

/-- Capture holds in every sufficiently accurate actual neck. Thus a neck
already chosen by a pointed compactness argument can be retained. -/
theorem steady_any_neck_whole_level_in_slab (h : SteadyNoncollapsed3 g f kappa)
    {L : ℝ} (hL : 0 < L) :
    ∃ ε₀ a : ℝ, 0 < ε₀ ∧ ∀ ε : ℝ, 0 < ε → ε ≤ ε₀ →
      ∀ p : M, a ≤ paperPotential f p → ∀ mark : SpatialNeckSphere,
      ∀ W : SpatialNeckWitness (r17ThreeMetric g) mark p ε,
        {q | paperPotential f q=paperPotential f p} ⊆
          W.embedding '' {x : spatialNeckBuffer ε | |x.val.2| < L} := by
  let P := Real.pi+L
  have hP : 0 < P := by dsimp [P]; positivity
  let D := L/(4*P)
  have hD : 0 < D := by dsimp [D]; positivity
  have hD1 : D < 1 := by
    dsimp [D]; apply (div_lt_iff₀ (by positivity : 0 < 4*P)).mpr
    dsimp [P]; nlinarith [Real.pi_pos]
  have hδ : D^2 ≤ 1 := by nlinarith
  let ε₀ := min (1/10000:ℝ) (min (1/(L+1)) (min (D^2/20744) (L/(8*P))))
  have hε₀ : 0 < ε₀ := by dsimp [ε₀]; positivity
  obtain ⟨C,hC,hid,_hdecay⟩ := steady_potential_gradient_energy h
  obtain ⟨η,hη,hRic⟩ := steady_scalar_time_control h
  let A := 2+8*η
  have hA : 0 < A := by dsimp [A]; linarith
  obtain ⟨aR,haR⟩ := steady_scalar_small_on_high_potential h
    (show 0 < D^2*C/(4*A) by positivity)
  obtain ⟨tip,_htip,_hmin,_hcrit,hlevels⟩ := steady_spherical_potential_levels h
  refine ⟨ε₀,max aR (paperPotential f tip+1),hε₀,?_⟩
  intro ε hε hεb p hp mark W
  have hεsmall : ε ≤ 1/10000 := hεb.trans (min_le_left _ _)
  have hεL : ε ≤ 1/(L+1) := hεb.trans ((min_le_right _ _).trans (min_le_left _ _))
  have hεδ : ε ≤ D^2/20744 := hεb.trans ((min_le_right _ _).trans ((min_le_right _ _).trans (min_le_left _ _)))
  have hεP : ε ≤ L/(8*P) := hεb.trans ((min_le_right _ _).trans ((min_le_right _ _).trans (min_le_right _ _)))
  have hlength : L ≤ ε⁻¹ := by
    rw [inv_eq_one_div,le_div_iff₀ hε]
    have hh := (le_div_iff₀ (show 0 < L+1 by linarith)).mp hεL
    nlinarith
  have hr := haR p ((le_max_left _ _).trans hp)
  have hr' := (le_div_iff₀ (show 0 < 4*A by positivity)).mp hr
  have hquarter : A*metricScalarAt g p/C ≤ D^2/4 := by
    apply (div_le_iff₀ hC).mpr
    nlinarith
  have hsmall : A*metricScalarAt g p/C+5186*ε < D^2 := by
    nlinarith [sq_pos_of_pos hD]
  have hid3 (x : M) : metricScalarAt (r17ThreeMetric g) x+
      (r17ThreeMetric g).inner x (gradFun (r17ThreeMetric g) (threePaperPotential f) x)
        (gradFun (r17ThreeMetric g) (threePaperPotential f) x)=C := by
    rw [r17ThreeMetric_scalar,r17ThreeMetric_inner,threePaperPotential_gradient]
    exact hid x
  have hRic3 (x : M) : 2*DifferentialGeometry.Geometry.Curvature.ricciTensor (r17ThreeMetric g) x
      (gradFun (r17ThreeMetric g) (threePaperPotential f) x)
      (gradFun (r17ThreeMetric g) (threePaperPotential f) x) ≤
      η*metricScalarAt (r17ThreeMetric g) x^2 := by
    rw [ricciTensor_cross,r17ThreeEquiv_mfderiv,r17ThreeMetric_scalar]
    change 2*DifferentialGeometry.Geometry.Curvature.ricciTensor g x (r17EuclideanEquiv.symm _) (r17EuclideanEquiv.symm _) ≤ _
    rw [threePaperPotential_gradient]
    exact (hRic x).2
  obtain ⟨σ,hσ,hZ⟩ := neck_gradient_oriented_estimate W hεsmall (threePaperPotential f)
    (threePaperPotential f).contMDiff hC hη hid3
    (fun x => by rw [r17ThreeMetric_scalar]; exact (steady_scalar_positive h x).le) hRic3
    (by rw [r17ThreeMetric_scalar]; exact hsmall.trans_le hδ)
  have herr : (Real.sqrt (D^2)+2*ε)*(Real.pi+L) < L := by
    rw [Real.sqrt_sq hD.le]
    have hDP : D*P=L/4 := by dsimp [D]; field_simp
    have hεP' := (le_div_iff₀ (show 0 < 8*P by positivity)).mp hεP
    change (D+2*ε)*P<L
    nlinarith
  have hpc : paperPotential f tip < paperPotential f p := by
    have hh := (le_max_right _ _).trans hp; linarith
  obtain ⟨_hc,_hr,⟨e⟩⟩ := hlevels (paperPotential f p) hpc
  have hconn : IsPreconnected {q | paperPotential f q=paperPotential f p} := by
    have hrange : range (fun z => (e z).val) = {q | paperPotential f q=paperPotential f p} := by
      ext q
      constructor
      · rintro ⟨z,rfl⟩; exact (e z).property
      · intro hq; obtain ⟨z,hz⟩ := e.surjective ⟨q,hq⟩
        exact ⟨z,congrArg Subtype.val hz⟩
    rw [← hrange]
    exact isPreconnected_range (continuous_subtype_val.comp e.continuous)
  exact neck_whole_level_in_slab W (threePaperPotential f) (threePaperPotential f).contMDiff C
    hconn hL hlength hδ hσ herr (fun x hx => (hZ x hx).trans (by rw [r17ThreeMetric_scalar]; exact hsmall.le))

end BryantVerification.Symmetry
