import BryantSymmetry.NeckPotentialDifferential
import BryantSymmetry.WholeLevelSlab
import BryantSymmetry.SphericalLevels
import BryantSymmetry.CylindricalAsymptotics

noncomputable section
open Bundle Manifold Set Filter
open scoped Manifold ContDiff Topology
namespace BryantVerification.LevelTransfer
open DifferentialGeometry DifferentialGeometry.Geometry
open DifferentialGeometry.Geometry.Operator DifferentialGeometry.Geometry.Curvature
open DifferentialGeometry.Geometry.Metric
open DifferentialGeometry.PDE.RicciFlow.Perelman.KappaSolutions
open BryantVerification.CylinderGradient
set_option maxHeartbeats 1600000
set_option backward.isDefEq.respectTransparency false
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace

variable {E H N : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]
  [FiniteDimensional ℝ E] [CompleteSpace E] [TopologicalSpace H]
  {I : ModelWithCorners ℝ E H} [I.Boundaryless]
  [TopologicalSpace N] [ChartedSpace H N] [IsManifold I ∞ N]
  [T2Space N] [SigmaCompactSpace N]
  {g : SmoothRiemannianMetric I N} {mark : SpatialNeckSphere} {p : N} {ε : ℝ}

/-- The actual level through the marked point is entirely captured by a
thin slab, provided the already proved gradient error is small enough. -/
theorem neck_whole_level_in_slab (W : SpatialNeckWitness g mark p ε)
    (F : N → ℝ) (hF : ContMDiff I 𝓘(ℝ,ℝ) ∞ F) (C : ℝ)
    (hconn : IsPreconnected {q | F q = F p})
    {L δ σ : ℝ} (hL : 0 < L) (hLe : L ≤ ε⁻¹)
    (hδ : δ ≤ 1) (hσ : σ=1 ∨ σ= -1)
    (herr : (Real.sqrt δ+2*ε)*(Real.pi+L) < L)
    (hZ : ∀ x ∈ spatialNeckClosedCore ε,
      (unitCylinderMetric.restrictOpen (spatialNeckBuffer ε)).inner x
        (neckPotentialGradient W F C x-σ • restrictedCylinderAxis (spatialNeckBuffer ε) x)
        (neckPotentialGradient W F C x-σ • restrictedCylinderAxis (spatialNeckBuffer ε) x) ≤ δ) :
    {q | F q=F p} ⊆ W.embedding '' {x : spatialNeckBuffer ε | |x.val.2| < L} := by
  have he : Topology.IsOpenEmbedding W.embedding :=
    Topology.isOpenEmbedding_iff_isEmbedding_isOpenMap.mpr
      ⟨W.smooth_embedding.isEmbedding,(neck_localDiffeomorph W).isOpenMap⟩
  have hslab (y : SpatialNeckSphere) (t : ℝ) (ht : t ∈ Icc (-L) L) :
      (y,t) ∈ spatialNeckBuffer ε := by
    change -ε⁻¹-1 < t ∧ t < ε⁻¹+1
    constructor <;> linarith [ht.1,ht.2]
  have hface (y : SpatialNeckSphere) (t : ℝ) (ht : |t|=L) :
      F (W.embedding ⟨(y,t),hslab y t (abs_le.mp ht.le)⟩) ≠ F p := by
    intro hf
    let x : spatialNeckBuffer ε := ⟨(y,t),hslab y t (abs_le.mp ht.le)⟩
    have hx : x ∈ spatialNeckClosedCore ε :=
      ⟨by have hh := (abs_le.mp ht.le).1; linarith,
        by have hh := (abs_le.mp ht.le).2; linarith⟩
    have hh := neck_potential_height_control W F hF C hδ hσ hZ x hx
    have hp0 : neckNormalizedPotential W F hF C x = 0 := by
      change _*(F (W.embedding x)-F p)=0
      rw [hf]; ring
    have hs : |σ|=1 := by rcases hσ with rfl | rfl <;> norm_num
    rw [hp0,zero_sub,abs_neg,abs_mul,hs,one_mul,ht] at hh
    exact (not_le_of_gt herr) hh
  have hne : ∃ x : spatialNeckBuffer ε, x.val.2 ∈ Ioo (-L) L ∧ F (W.embedding x)=F p :=
    ⟨spatialNeckCentralPoint ε W.epsilon_pos mark,⟨by change -L<0; linarith,by change 0<L; exact hL⟩,
      by rw [W.marked]⟩
  have hh := whole_level_in_slab (spatialNeckBuffer ε) W.embedding he F hF.continuous
    (show -L<L by linarith) hslab
    (fun y => hface y (-L) (by rw [abs_neg,abs_of_pos hL]))
    (fun y => hface y L (abs_of_pos hL)) hconn hne
  simpa only [abs_lt,mem_Ioo] using hh

end BryantVerification.LevelTransfer
