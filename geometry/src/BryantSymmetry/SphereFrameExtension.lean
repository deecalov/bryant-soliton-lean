import BryantSymmetry.SphereWeakFromLocal

/-! A smooth orthonormal frame near a point of the sphere, and continuous extensions.

* `sphereFrameFst θ₀`, `sphereFrameSnd θ₀`: two smooth fields of the sphere that are
  orthonormal on a neighbourhood `sphereFrameNhd θ₀` of `θ₀`; every tangent vector at a point
  of the neighbourhood is expanded in them (`sphereFrame_expand`).
* `exists_continuous_extension_slab`: a function continuous on `S² × [c, d]` has a continuous
  extension to `S² × ℝ` (Tietze). -/
noncomputable section
open Bundle Manifold Set Filter MeasureTheory
open scoped Manifold ContDiff Topology
namespace BryantVerification.CylinderVector
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Tensor0SBundle
open DifferentialGeometry.Geometry.Connection DifferentialGeometry.Geometry.Metric
open DifferentialGeometry.Geometry.Operator DifferentialGeometry.Geometry.Curvature
open DifferentialGeometry.PDE.RicciFlow.Perelman.KappaSolutions
open BryantVerification.Angular

set_option maxHeartbeats 2000000
set_option backward.isDefEq.respectTransparency false
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace
private local instance : Fact (Module.finrank ℝ (EuclideanSpace ℝ (Fin 3)) = 2+1) := ⟨by simp⟩
private local instance : NeZero (Module.finrank ℝ (EuclideanSpace ℝ (Fin 2))) := ⟨by simp⟩
private local instance : ∀ y : SpatialNeckSphere, NormedAddCommGroup (TangentSpace (𝓡 2) y) :=
  fun _ => inferInstanceAs (NormedAddCommGroup (EuclideanSpace ℝ (Fin 2)))
private local instance : ∀ y : SpatialNeckSphere, NormedSpace ℝ (TangentSpace (𝓡 2) y) :=
  fun _ => inferInstanceAs (NormedSpace ℝ (EuclideanSpace ℝ (Fin 2)))
local notation "E2" => EuclideanSpace ℝ (Fin 2)

/-! ### The frame -/

/-- The neighbourhood of `θ₀` on which the frame is orthonormal. -/
def sphereFrameNhd (θ₀ : SpatialNeckSphere) : Set SpatialNeckSphere :=
  smoothOrthoFrameNeighborhood (I := 𝓡 2) (M := SpatialNeckSphere) θ₀

theorem sphereFrameNhd_mem_nhds (θ₀ : SpatialNeckSphere) : sphereFrameNhd θ₀ ∈ 𝓝 θ₀ :=
  smoothOrthoFrameNeighborhood_mem_nhds (I := 𝓡 2) (M := SpatialNeckSphere) θ₀

/-- Expansion of a tangent vector in the smooth orthonormal frame, at every point of the
neighbourhood where the frame is orthonormal. -/
theorem smoothOrthoFrame_expand_nhd (g : SmoothRiemannianMetric (𝓡 2) SpatialNeckSphere)
    (θ₀ : SpatialNeckSphere) {x : SpatialNeckSphere} (hx : x ∈ sphereFrameNhd θ₀)
    (u : TangentSpace (𝓡 2) x) :
    u = ∑ a : Fin (Module.finrank ℝ E2),
      g.inner x (smoothOrthoFrame (I := 𝓡 2) g θ₀ a x) u • smoothOrthoFrame (I := 𝓡 2) g θ₀ a x := by
  classical
  set e : Fin (Module.finrank ℝ E2) → TangentSpace (𝓡 2) x :=
    fun a => smoothOrthoFrame (I := 𝓡 2) g θ₀ a x with he_def
  have horth : ∀ i j : Fin (Module.finrank ℝ E2),
      g.inner x (e i) (e j) = if i = j then (1 : ℝ) else 0 := fun i j =>
    smoothOrthoFrame_orthonormal (I := 𝓡 2) g θ₀ hx i j
  have he_li : LinearIndependent ℝ e := by
    rw [linearIndependent_iff']
    intro fs c hsum k hk_mem
    have h_zero : g.inner x (e k) (∑ j ∈ fs, c j • e j) = 0 := by rw [hsum]; simp
    rw [map_sum] at h_zero
    have h_pull : ∀ j ∈ fs, g.inner x (e k) (c j • e j) =
        c j * (if k = j then (1 : ℝ) else 0) := by
      intro j _
      rw [(g.inner x (e k)).map_smul (c j) (e j), smul_eq_mul, horth k j]
    rw [Finset.sum_congr rfl h_pull, Finset.sum_eq_single_of_mem k hk_mem] at h_zero
    · rwa [if_pos rfl, mul_one] at h_zero
    · intro j _ hjk; rw [if_neg (fun h => hjk h.symm), mul_zero]
  have hcard : Fintype.card (Fin (Module.finrank ℝ E2)) =
      Module.finrank ℝ (TangentSpace (𝓡 2) x) := by
    rw [Fintype.card_fin]; rfl
  set bse : Module.Basis (Fin (Module.finrank ℝ E2)) ℝ (TangentSpace (𝓡 2) x) :=
    basisOfLinearIndependentOfCardEqFinrank he_li hcard with hbse_def
  have hbse_eq : ∀ i, bse i = e i := by
    intro i; rw [hbse_def]
    exact congrFun (coe_basisOfLinearIndependentOfCardEqFinrank he_li hcard) i
  conv_lhs => rw [← bse.sum_repr u]
  refine Finset.sum_congr rfl (fun a _ => ?_)
  rw [hbse_eq a]
  apply congrArg (fun c : ℝ => c • e a)
  have hrepr : g.inner x (e a) u =
      ∑ b : Fin (Module.finrank ℝ E2), bse.repr u b * g.inner x (e a) (e b) := by
    conv_lhs => rw [show u = ∑ b : Fin (Module.finrank ℝ E2),
      bse.repr u b • bse b from (bse.sum_repr u).symm]
    rw [map_sum]
    refine Finset.sum_congr rfl (fun b _ => ?_)
    rw [(g.inner x (e a)).map_smul (bse.repr u b) (bse b), smul_eq_mul, hbse_eq b]
  rw [hrepr, Finset.sum_eq_single a]
  · rw [horth a a, if_pos rfl, mul_one]
  · intro b _ hba; rw [horth a b, if_neg (fun h => hba h.symm), mul_zero]
  · intro h; exact absurd (Finset.mem_univ a) h

theorem finrank_E2 : Module.finrank ℝ E2 = 2 := by simp

/-- The first field of the frame near `θ₀`. -/
def sphereFrameFst (θ₀ : SpatialNeckSphere) : SphereVector :=
  ⟨smoothOrthoFrame (I := 𝓡 2) roundAngularMetric θ₀ (Fin.cast finrank_E2.symm 0),
    smoothOrthoFrame_smooth roundAngularMetric θ₀ _⟩

/-- The second field of the frame near `θ₀`. -/
def sphereFrameSnd (θ₀ : SpatialNeckSphere) : SphereVector :=
  ⟨smoothOrthoFrame (I := 𝓡 2) roundAngularMetric θ₀ (Fin.cast finrank_E2.symm 1),
    smoothOrthoFrame_smooth roundAngularMetric θ₀ _⟩

/-- **Expansion in the frame** at the points of its neighbourhood. -/
theorem sphereFrame_expand (θ₀ : SpatialNeckSphere) {x : SpatialNeckSphere}
    (hx : x ∈ sphereFrameNhd θ₀) (u : TangentSpace (𝓡 2) x) :
    u = roundAngularMetric.inner x u (sphereFrameFst θ₀ x) • sphereFrameFst θ₀ x +
      roundAngularMetric.inner x u (sphereFrameSnd θ₀ x) • sphereFrameSnd θ₀ x := by
  have h := smoothOrthoFrame_expand_nhd roundAngularMetric θ₀ hx u
  have hsum : ∀ f : Fin (Module.finrank ℝ E2) → TangentSpace (𝓡 2) x,
      ∑ a, f a = f (Fin.cast finrank_E2.symm 0) + f (Fin.cast finrank_E2.symm 1) := by
    intro f
    rw [← Equiv.sum_comp (finCongr finrank_E2.symm) f, Fin.sum_univ_two]
    rfl
  rw [hsum] at h
  rw [roundAngularMetric.symm x u (sphereFrameFst θ₀ x),
    roundAngularMetric.symm x u (sphereFrameSnd θ₀ x)]
  exact h

/-! ### Continuous extension from a slab -/

/-- **Tietze.** A function continuous on `S² × [c, d]` has a continuous extension. -/
theorem exists_continuous_extension_slab {F : SpatialNeckCylinder → ℝ} {c d : ℝ}
    (hF : ContinuousOn F ((univ : Set SpatialNeckSphere) ×ˢ Icc c d)) :
    ∃ w : SpatialNeckCylinder → ℝ, Continuous w ∧ ∀ θ, ∀ t ∈ Icc c d, w (θ, t) = F (θ, t) := by
  have hs : IsClosed ((univ : Set SpatialNeckSphere) ×ˢ Icc c d) := isClosed_univ.prod isClosed_Icc
  let f : C(((univ : Set SpatialNeckSphere) ×ˢ Icc c d : Set SpatialNeckCylinder), ℝ) :=
    ⟨((univ : Set SpatialNeckSphere) ×ˢ Icc c d).domRestrict F,
      continuousOn_iff_continuous_domRestrict.mp hF⟩
  obtain ⟨g, hg⟩ := f.exists_restrict_eq hs
  refine ⟨g, g.continuous, fun θ t ht => ?_⟩
  have h := DFunLike.congr_fun hg ⟨(θ, t), ⟨mem_univ θ, ht⟩⟩
  exact h

end BryantVerification.CylinderVector
