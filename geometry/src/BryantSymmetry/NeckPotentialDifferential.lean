import BryantSymmetry.OrientedNeckGradient
import BryantSymmetry.CylinderPotentialControl
import DifferentialGeometry.Analysis.Calculus.Cutoff.Clamp.Smooth

noncomputable section
open Bundle Manifold Set Filter
open scoped Manifold ContDiff Topology
namespace BryantVerification.LevelTransfer
open DifferentialGeometry DifferentialGeometry.Geometry
open DifferentialGeometry.Geometry.Operator DifferentialGeometry.Geometry.Curvature
open DifferentialGeometry.Geometry.Connection DifferentialGeometry.Geometry.Metric
open DifferentialGeometry.Geometry.Riemannian
open DifferentialGeometry.CheegerGromovCompactness
open DifferentialGeometry.PDE.RicciFlow.Perelman.KappaSolutions
open BryantVerification.CylinderGradient
set_option maxHeartbeats 1600000
set_option backward.isDefEq.respectTransparency false
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace

theorem exists_core_scalar_extension {ε : ℝ} (hε : 0 < ε)
    (P : C^∞⟮SpatialNeckCylinderModel, spatialNeckBuffer ε; ℝ⟯) :
    ∃ ψ : SpatialNeckCylinder → ℝ,
      ContMDiff SpatialNeckCylinderModel 𝓘(ℝ,ℝ) ∞ ψ ∧
      ∀ x ∈ spatialNeckClosedCore ε,
        (fun y : spatialNeckBuffer ε => ψ y.val) =ᶠ[𝓝 x] P := by
  obtain ⟨ρ,lo,hi,hlo,hhi,hρ,hid,_,hrange⟩ := exists_smooth_time_clamp_range_subset
    (K := Ioo (-ε⁻¹-1) (ε⁻¹+1)) isOpen_Ioo (show -ε⁻¹ < ε⁻¹ by have := inv_pos.mpr hε; linarith)
    (by intro t ht; constructor <;> linarith [ht.1,ht.2])
  let lift : SpatialNeckCylinder → spatialNeckBuffer ε := fun x =>
    ⟨(x.1,ρ x.2),hrange x.2⟩
  have hlift : ContMDiff SpatialNeckCylinderModel SpatialNeckCylinderModel ∞ lift := by
    intro x
    apply (ContMDiffAt.subtypeVal_comp_iff (spatialNeckBuffer ε) lift x).mp
    exact (contMDiff_fst.prodMk (hρ.contMDiff.comp contMDiff_snd)) x
  refine ⟨fun x => P (lift x),P.contMDiff.comp hlift,?_⟩
  intro x hx
  have hn : x.val.2 ∈ Ioo lo hi := ⟨hlo.trans_le hx.1,hx.2.trans_lt hhi⟩
  filter_upwards [(isOpen_Ioo.preimage
    (continuous_snd.comp continuous_subtype_val)).mem_nhds hn] with y hy
  congr 1
  apply Subtype.ext
  exact Prod.ext rfl (hid ⟨hy.1.le,hy.2.le⟩)

variable {E H N : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]
  [FiniteDimensional ℝ E] [CompleteSpace E] [TopologicalSpace H]
  {I : ModelWithCorners ℝ E H} [I.Boundaryless]
  [TopologicalSpace N] [ChartedSpace H N] [IsManifold I ∞ N]
  [T2Space N] [SigmaCompactSpace N]
  {g : SmoothRiemannianMetric I N} {mark : SpatialNeckSphere} {p : N} {ε : ℝ}

theorem scalar_extension_differential
    (P : C^∞⟮SpatialNeckCylinderModel, spatialNeckBuffer ε; ℝ⟯)
    (ψ : SpatialNeckCylinder → ℝ)
    (hψ : ContMDiff SpatialNeckCylinderModel 𝓘(ℝ,ℝ) ∞ ψ)
    (x : spatialNeckBuffer ε)
    (heq : (fun y : spatialNeckBuffer ε => ψ y.val) =ᶠ[𝓝 x] P)
    (v : TangentSpace SpatialNeckCylinderModel x) :
    mvfderiv SpatialNeckCylinderModel ψ x.val v =
      mvfderiv SpatialNeckCylinderModel P x v := by
  have hv : ContMDiff SpatialNeckCylinderModel SpatialNeckCylinderModel ∞
      (Subtype.val : spatialNeckBuffer ε → SpatialNeckCylinder) := contMDiff_subtype_val
  have hh := mvfderiv_comp_apply (I := SpatialNeckCylinderModel)
    (I' := SpatialNeckCylinderModel)
    (f := (Subtype.val : spatialNeckBuffer ε → SpatialNeckCylinder)) (g := ψ) x
    (hψ.mdifferentiable (by decide) x.val) (hv.mdifferentiable (by decide) x) v
  rw [mfderiv_subtype_val_apply] at hh
  rw [← hh]
  change (show ℝ from mfderiv SpatialNeckCylinderModel 𝓘(ℝ,ℝ)
    (fun y : spatialNeckBuffer ε => ψ y.val) x v) =
    (show ℝ from mfderiv SpatialNeckCylinderModel 𝓘(ℝ,ℝ) P x v)
  rw [heq.mfderiv_eq]
  rfl

def neckNormalizedPotential (W : SpatialNeckWitness g mark p ε)
    (F : N → ℝ) (hF : ContMDiff I 𝓘(ℝ,ℝ) ∞ F) (C : ℝ) :
    C^∞⟮SpatialNeckCylinderModel, spatialNeckBuffer ε; ℝ⟯ :=
  ⟨fun x => ((metricScalarAt g p/2)/Real.sqrt (C*(metricScalarAt g p/2))) *
    (F (W.embedding x)-F p),
    contMDiff_const.mul ((hF.comp W.smooth_embedding.contMDiff).sub contMDiff_const)⟩

omit [I.Boundaryless] in
theorem neckNormalizedPotential_differential (W : SpatialNeckWitness g mark p ε)
    (F : N → ℝ) (hF : ContMDiff I 𝓘(ℝ,ℝ) ∞ F) (C : ℝ)
    (x : spatialNeckBuffer ε) (v : TangentSpace SpatialNeckCylinderModel x) :
    mvfderiv SpatialNeckCylinderModel (neckNormalizedPotential W F hF C) x v =
      W.normalizedMetric.inner x (neckPotentialGradient W F C x) v := by
  let a := (metricScalarAt g p/2)/Real.sqrt (C*(metricScalarAt g p/2))
  have hcomp := hF.comp W.smooth_embedding.contMDiff
  change mvfderiv SpatialNeckCylinderModel (fun x => a*(F (W.embedding x)-F p)) x v = _
  have hm := mvfderiv_mul (f := fun _ : spatialNeckBuffer ε => a)
    (g := fun x : spatialNeckBuffer ε => F (W.embedding x)-F p)
    mdifferentiableAt_const ((hcomp.sub contMDiff_const).mdifferentiable (by decide) x)
  change mvfderiv SpatialNeckCylinderModel (fun x => a*(F (W.embedding x)-F p)) x = _ at hm
  have hs := mvfderiv_sub (g := fun x : spatialNeckBuffer ε => F (W.embedding x))
    (g' := fun _ : spatialNeckBuffer ε => F p)
    (hcomp.mdifferentiable (by decide) x) mdifferentiableAt_const
  change mvfderiv SpatialNeckCylinderModel (fun x => F (W.embedding x)-F p) x = _ at hs
  rw [hm,hs,
    mvfderiv_const,mvfderiv_const]
  simp only [zero_apply,add_apply,smul_apply,smul_eq_mul,sub_zero,mul_zero,add_zero]
  change a * mvfderiv SpatialNeckCylinderModel (F ∘ W.embedding) x v =
    W.normalizedMetric.inner x (a • gradFun W.normalizedMetric (F ∘ W.embedding) x) v
  rw [map_smul,smul_apply,smul_eq_mul]
  congr 1
  change (show ℝ from mfderiv SpatialNeckCylinderModel 𝓘(ℝ,ℝ) (F ∘ W.embedding) x v) = _
  exact (inner_gradFun W.normalizedMetric (F ∘ W.embedding) x v).symm

omit [I.Boundaryless] in
theorem neck_potential_covector_error (W : SpatialNeckWitness g mark p ε)
    (F : N → ℝ) (hF : ContMDiff I 𝓘(ℝ,ℝ) ∞ F) (C : ℝ)
    {δ σ : ℝ} (hδ : δ ≤ 1) (hσ : σ=1 ∨ σ= -1)
    (x : spatialNeckBuffer ε) (hx : x ∈ spatialNeckClosedCore ε)
    (hZ : (unitCylinderMetric.restrictOpen (spatialNeckBuffer ε)).inner x
      (neckPotentialGradient W F C x-σ • restrictedCylinderAxis (spatialNeckBuffer ε) x)
      (neckPotentialGradient W F C x-σ • restrictedCylinderAxis (spatialNeckBuffer ε) x) ≤ δ)
    (v : TangentSpace SpatialNeckCylinderModel x) :
    |mvfderiv SpatialNeckCylinderModel (neckNormalizedPotential W F hF C) x v-σ*v.2| ≤
      (Real.sqrt δ+2*ε) * Real.sqrt ((unitCylinderMetric.restrictOpen (spatialNeckBuffer ε)).inner x v v) := by
  let G := unitCylinderMetric.restrictOpen (spatialNeckBuffer ε)
  let Z := neckPotentialGradient W F C x
  let A : TangentSpace SpatialNeckCylinderModel x :=
    restrictedCylinderAxis (I := 𝓡 2) (spatialNeckBuffer ε) x
  have hunit : G.inner x A A = 1 := by
    change unitCylinderMetric.inner x.val (0,1) (0,1) = 1
    rw [unitCylinderMetric_inner]; simp
  have hq : G.inner x Z Z ≤ 4 := by
    change G.inner x (Z-σ • A) (Z-σ • A) ≤ δ at hZ
    have hn := metric_inner_self_nonneg G x (Z-(2*σ) • A)
    simp only [map_sub,sub_apply,map_smul,smul_apply,smul_eq_mul,hunit] at hZ hn
    rcases hσ with rfl | rfl <;> nlinarith
  have hroot : Real.sqrt (G.inner x Z Z) ≤ 2 := by
    have hh := Real.sqrt_le_sqrt hq
    norm_num at hh
    exact hh
  have hv0 := metric_inner_self_nonneg G x v
  have hdiff := metricDifference_abs_le W.normalizedMetric G G x Z v
  have hmetric : metricDerivNorm 0 W.normalizedMetric G G x ≤ ε :=
    (W.metricDerivNorm_lt 0 (Nat.zero_le _) x hx).le
  have hdiff' : |W.normalizedMetric.inner x Z v-G.inner x Z v| ≤
      2*ε*Real.sqrt (G.inner x v v) := by
    calc
      _ ≤ ε*Real.sqrt (G.inner x Z Z)*Real.sqrt (G.inner x v v) :=
        hdiff.trans (mul_le_mul_of_nonneg_right
          (mul_le_mul_of_nonneg_right hmetric (Real.sqrt_nonneg _)) (Real.sqrt_nonneg _))
      _ ≤ ε*2*Real.sqrt (G.inner x v v) := mul_le_mul_of_nonneg_right
        (mul_le_mul_of_nonneg_left hroot W.epsilon_pos.le) (Real.sqrt_nonneg _)
      _ = 2*ε*Real.sqrt (G.inner x v v) := by ring
  have haxis : G.inner x A v = v.2 := unitCylinder_axis_inner (spatialNeckBuffer ε) x v
  have hflat : G.inner x Z v-σ*v.2 = G.inner x (Z-σ • A) v := by
    rw [map_sub,sub_apply,map_smul,smul_apply,smul_eq_mul,haxis]
  have hi := abs_inner_le_sqrt_mul_sqrt G x (Z-σ • A) v
  have hi' : |G.inner x Z v-σ*v.2| ≤ Real.sqrt δ*Real.sqrt (G.inner x v v) := by
    rw [hflat]
    exact hi.trans (mul_le_mul_of_nonneg_right (Real.sqrt_le_sqrt hZ) (Real.sqrt_nonneg _))
  rw [neckNormalizedPotential_differential]
  change |W.normalizedMetric.inner x Z v-σ*v.2| ≤ _
  exact (abs_sub_le (W.normalizedMetric.inner x Z v) (G.inner x Z v) (σ*v.2)).trans
    ((add_le_add hdiff' hi').trans_eq (by ring))

omit [I.Boundaryless] in
/-- The normalized actual potential converges uniformly to one affine
height function over the entire closed neck core. -/
theorem neck_potential_height_control (W : SpatialNeckWitness g mark p ε)
    (F : N → ℝ) (hF : ContMDiff I 𝓘(ℝ,ℝ) ∞ F) (C : ℝ)
    {δ σ : ℝ} (hδ : δ ≤ 1) (hσ : σ=1 ∨ σ= -1)
    (hZ : ∀ x ∈ spatialNeckClosedCore ε,
      (unitCylinderMetric.restrictOpen (spatialNeckBuffer ε)).inner x
        (neckPotentialGradient W F C x-σ • restrictedCylinderAxis (spatialNeckBuffer ε) x)
        (neckPotentialGradient W F C x-σ • restrictedCylinderAxis (spatialNeckBuffer ε) x) ≤ δ)
    (x : spatialNeckBuffer ε) (hx : x ∈ spatialNeckClosedCore ε) :
    |neckNormalizedPotential W F hF C x-σ*x.val.2| ≤
      (Real.sqrt δ+2*ε)*(Real.pi+|x.val.2|) := by
  obtain ⟨ψ,hψ,heq⟩ := exists_core_scalar_extension W.epsilon_pos (neckNormalizedPotential W F hF C)
  have hd (q : SpatialNeckCylinder) (hq : |q.2| ≤ ε⁻¹)
      (v : TangentSpace SpatialNeckCylinderModel q) :
      |mvfderiv SpatialNeckCylinderModel ψ q v-σ*v.2| ≤
        (Real.sqrt δ+2*ε)*Real.sqrt (unitCylinderMetric.inner q v v) := by
    let y : spatialNeckBuffer ε := ⟨q,by constructor <;> linarith [(abs_le.mp hq).1,(abs_le.mp hq).2]⟩
    have hy : y ∈ spatialNeckClosedCore ε := (abs_le.mp hq)
    rw [scalar_extension_differential _ ψ hψ y (heq y hy) v]
    exact neck_potential_covector_error W F hF C hδ hσ y hy (hZ y hy) v
  let o := spatialNeckCentralPoint ε W.epsilon_pos mark
  have ho : o ∈ spatialNeckClosedCore ε :=
    spatialNeckCentralDomain_subset_core ε W.epsilon_pos (spatialNeckCentralPoint_mem ε W.epsilon_pos mark)
  have hψo : ψ (mark,0) = 0 := by
    have hh := (heq o ho).self_of_nhds
    change ψ (mark,0) = neckNormalizedPotential W F hF C o at hh
    rw [hh]
    change _*(F (W.embedding o)-F p) = 0
    rw [W.marked]; ring
  have hh := cylinder_potential_height_control ψ hψ (inv_pos.mpr W.epsilon_pos).le
    (by have := W.epsilon_pos; positivity : 0 ≤ Real.sqrt δ+2*ε) hd mark x.val.1 (abs_le.mpr hx)
  rw [hψo,sub_zero] at hh
  change |ψ x.val-σ*x.val.2| ≤ _ at hh
  have he : ψ x.val = neckNormalizedPotential W F hF C x := (heq x hx).self_of_nhds
  rw [he] at hh
  exact hh

end BryantVerification.LevelTransfer
