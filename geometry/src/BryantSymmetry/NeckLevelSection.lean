import BryantSymmetry.NeckLevelProjection

/-!
# A level in a neck as a section over the sphere of the neck

The setting of Part 99: a neck `W`, a function `F` with normalised gradient `δ`-close to `σ ∂_z`
on the core, `e = √δ + 2ε < 1`, and a smooth injective immersion `ι : Y → N` of a surface onto the
level `{F = F(p)}`, which lies in the slab `|z| < L`.

* **`neck_level_diffeomorph_proj`**: there is a diffeomorphism `Φ` from the sphere of the neck onto
  `Y` with `pr_{S²}(W⁻¹(ι (Φ y))) = y` for every `y` (the inverse of the projection of Part 99; the
  statement of Part 99 does not expose this identity);
* `neck_level_section_core`, `neck_level_section_contMDiff`: the section
  `s = W⁻¹ ∘ ι ∘ Φ : S² → buffer` takes values in the core and is smooth;
* `neck_level_section_fst`: `(ds V)_{S²} = V`; `neck_level_section_tangent`: `dP(ds V) = 0`;
  `neck_level_section_inner`: `ĝ(ds V, ds V') = (s²)⁻¹ g(d(ι ∘ Φ) V, d(ι ∘ Φ) V')`.
-/

noncomputable section
open Bundle Manifold Set Filter
open scoped Manifold ContDiff Topology
namespace BryantVerification.NeckLevel
open DifferentialGeometry DifferentialGeometry.Geometry
open DifferentialGeometry.Geometry.Operator DifferentialGeometry.Geometry.Curvature
open DifferentialGeometry.Geometry.Connection DifferentialGeometry.Geometry.Metric
open DifferentialGeometry.Geometry.Riemannian
open DifferentialGeometry.CheegerGromovCompactness
open DifferentialGeometry.PDE.RicciFlow.Perelman.KappaSolutions
open BryantVerification.CylinderGradient BryantVerification.LevelTransfer
set_option maxHeartbeats 1600000
set_option backward.isDefEq.respectTransparency false
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace
private local instance : Fact (Module.finrank ℝ (EuclideanSpace ℝ (Fin 3)) = 2 + 1) := ⟨by simp⟩

variable {E H N : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]
  [FiniteDimensional ℝ E] [CompleteSpace E] [TopologicalSpace H]
  {I : ModelWithCorners ℝ E H} [I.Boundaryless]
  [TopologicalSpace N] [ChartedSpace H N] [IsManifold I ∞ N]
  [T2Space N] [SigmaCompactSpace N]
  {g : SmoothRiemannianMetric I N} {mark : SpatialNeckSphere} {p : N} {ε : ℝ}

/-- **The level as a section over the sphere of the neck.** The inverse `Φ` of the projection of
the level to the sphere of the neck (Part 99) satisfies `pr_{S²}(W⁻¹(ι (Φ y))) = y`. -/
theorem neck_level_diffeomorph_proj (W : SpatialNeckWitness g mark p ε)
    (F : N → ℝ) (hF : ContMDiff I 𝓘(ℝ, ℝ) ∞ F) {C : ℝ} (hC : 0 < C)
    {δ σ L : ℝ} (hδ : δ ≤ 1) (hσ : σ = 1 ∨ σ = -1) (he : Real.sqrt δ + 2 * ε < 1)
    (hZ : ∀ x ∈ spatialNeckClosedCore ε,
      (unitCylinderMetric.restrictOpen (spatialNeckBuffer ε)).inner x
        (neckPotentialGradient W F C x - σ • restrictedCylinderAxis (spatialNeckBuffer ε) x)
        (neckPotentialGradient W F C x - σ • restrictedCylinderAxis (spatialNeckBuffer ε) x) ≤ δ)
    (hL : 0 < L) (hLe : L ≤ ε⁻¹) (herr : (Real.sqrt δ + 2 * ε) * (Real.pi + L) < L)
    {EY HY Y : Type*} [NormedAddCommGroup EY] [NormedSpace ℝ EY] [FiniteDimensional ℝ EY]
    [CompleteSpace EY] [TopologicalSpace HY] {IY : ModelWithCorners ℝ EY HY} [IY.Boundaryless]
    [TopologicalSpace Y] [ChartedSpace HY Y] [IsManifold IY ∞ Y]
    (hfin : Module.finrank ℝ EY = 2)
    (ι : Y → N) (hι : ContMDiff IY I ∞ ι) (hinj : Function.Injective ι)
    (himm : ∀ q, Function.Injective (mfderiv IY I ι q))
    (hlev : ∀ q, F (ι q) = F p) (honto : ∀ z, F z = F p → ∃ q, ι q = z)
    (hslab : {z | F z = F p} ⊆ W.embedding '' {x : spatialNeckBuffer ε | |x.val.2| < L}) :
    ∃ Φ : SpatialNeckSphere ≃ₘ⟮𝓡 2, IY⟯ Y, ∀ y, (neckInv W (ι (Φ y))).val.1 = y := by
  classical
  have hin (q : Y) : ι q ∈ range W.embedding ∧ |(neckInv W (ι q)).val.2| < L := by
    obtain ⟨x, hx, hxq⟩ := hslab (show F (ι q) = F p from hlev q)
    refine ⟨⟨x, hxq⟩, ?_⟩
    rw [← hxq, neckInv_embedding]
    exact hx
  have hcore (q : Y) : neckInv W (ι q) ∈ spatialNeckClosedCore ε := by
    have h := abs_lt.mp (hin q).2
    exact ⟨by linarith [h.1], by linarith [h.2]⟩
  have hW (q : Y) : W.embedding (neckInv W (ι q)) = ι q := embedding_neckInv W (hin q).1
  have hP0 (q : Y) : neckNormalizedPotential W F hF C (neckInv W (ι q)) = 0 :=
    (neckNormalizedPotential_eq_zero_iff W F hF hC _).mpr (by rw [hW q]; exact hlev q)
  let prj : Y → SpatialNeckSphere := fun q => (neckInv W (ι q)).val.1
  have hdι (q : Y) : MDifferentiableAt IY I ι q := (hι q).mdifferentiableAt (by simp)
  have hdinv (q : Y) : MDifferentiableAt I SpatialNeckCylinderModel (neckInv W) (ι q) :=
    (neckInv_contMDiffAt W (hin q).1).mdifferentiableAt (by simp)
  have hfst : ContMDiff SpatialNeckCylinderModel (𝓡 2) ∞
      (fun x : spatialNeckBuffer ε => x.val.1) :=
    contMDiff_fst.comp contMDiff_subtype_val
  have hprj : ContMDiff IY (𝓡 2) ∞ prj := fun q =>
    (hfst _).comp q ((neckInv_contMDiffAt W (hin q).1).comp q (hι q))
  have htan (q : Y) (w : TangentSpace IY q) :
      mvfderiv SpatialNeckCylinderModel (neckNormalizedPotential W F hF C) (neckInv W (ι q))
        (mfderiv I SpatialNeckCylinderModel (neckInv W) (ι q) (mfderiv IY I ι q w)) = 0 := by
    have hc := mfderiv_comp q
      ((neckNormalizedPotential W F hF C).contMDiff.mdifferentiableAt (by simp)
        (x := neckInv W (ι q)))
      ((hdinv q).comp q (hdι q))
    have hc2 := mfderiv_comp q (hdinv q) (hdι q)
    have h0 : mfderiv IY 𝓘(ℝ, ℝ)
        ((neckNormalizedPotential W F hF C) ∘ (neckInv W ∘ ι)) q = 0 := by
      have hfun : ((neckNormalizedPotential W F hF C) ∘ (neckInv W ∘ ι)) = fun _ => (0 : ℝ) :=
        funext hP0
      rw [hfun, mfderiv_const]
    rw [h0, hc2] at hc
    have h := congrArg (fun L => L w) hc
    change (0 : ℝ) = mfderiv SpatialNeckCylinderModel 𝓘(ℝ, ℝ) (neckNormalizedPotential W F hF C)
      (neckInv W (ι q)) (mfderiv I SpatialNeckCylinderModel (neckInv W) (ι q)
        (mfderiv IY I ι q w)) at h
    exact h.symm
  have hdπ (q : Y) (w : TangentSpace IY q) :
      mfderiv IY (𝓡 2) prj q w =
        (mfderiv I SpatialNeckCylinderModel (neckInv W) (ι q) (mfderiv IY I ι q w)).1 := by
    have hc := mfderiv_comp q ((hfst (neckInv W (ι q))).mdifferentiableAt (by simp))
      ((hdinv q).comp q (hdι q))
    have hc2 := mfderiv_comp q (hdinv q) (hdι q)
    change mfderiv IY (𝓡 2) ((fun x : spatialNeckBuffer ε => x.val.1) ∘ (neckInv W ∘ ι)) q w = _
    rw [hc, hc2]
    exact mfderiv_buffer_fst (neckInv W (ι q))
      (mfderiv I SpatialNeckCylinderModel (neckInv W) (ι q) (mfderiv IY I ι q w))
  have hdW (q : Y) (w : TangentSpace IY q) :
      mfderiv SpatialNeckCylinderModel I W.embedding (neckInv W (ι q))
        (mfderiv I SpatialNeckCylinderModel (neckInv W) (ι q) (mfderiv IY I ι q w)) =
        mfderiv IY I ι q w :=
    mfderiv_embedding_neckInv W (hin q).1 _
  have hinjπ (q : Y) : Function.Injective (mfderiv IY (𝓡 2) prj q) := by
    refine (injective_iff_map_eq_zero (mfderiv IY (𝓡 2) prj q)).mpr fun w hw => ?_
    rw [hdπ] at hw
    have hv0 := neck_level_tangent_eq_zero W F hF C hδ hσ he _ (hcore q) (hZ _ (hcore q)) _
      (htan q w) hw
    have hιw : mfderiv IY I ι q w = 0 := by rw [← hdW q w, hv0, map_zero]
    exact himm q (hιw.trans (map_zero _).symm)
  have hinv (q : Y) : (mfderiv IY (𝓡 2) prj q).IsInvertible :=
    isInvertible_of_injective_of_finrank_eq (V := EY) (V' := EuclideanSpace ℝ (Fin 2))
      (mfderiv IY (𝓡 2) prj q) (hinjπ q) (by rw [hfin, finrank_euclideanSpace_fin])
  have hloc : IsLocalDiffeomorph IY (𝓡 2) ∞ prj := fun q =>
    DifferentialGeometry.Topology.isLocalDiffeomorphAt_of_contMDiffOn_of_isInvertible_mfderiv
      isOpen_univ (mem_univ q) hprj.contMDiffOn (hinv q)
  have hbij : Function.Bijective prj := by
    constructor
    · intro q₁ q₂ h12
      have hx := neck_level_height_unique W F hF C hδ hσ he hZ _ _ (hcore q₁) (hcore q₂) h12
        ((hP0 q₁).trans (hP0 q₂).symm)
      apply hinj
      rw [← hW q₁, ← hW q₂, hx]
    · intro y
      obtain ⟨x, hxy, _hxL, hx0⟩ := neck_level_height_exists W F hF C hδ hσ hZ hL hLe herr y
      obtain ⟨q, hq⟩ := honto (W.embedding x)
        ((neckNormalizedPotential_eq_zero_iff W F hF hC x).mp hx0)
      refine ⟨q, ?_⟩
      change (neckInv W (ι q)).val.1 = y
      rw [hq, neckInv_embedding]
      exact hxy
  let D := hloc.diffeomorphOfBijective hbij
  exact ⟨D.symm, fun y => D.apply_symm_apply y⟩

section Section
variable {EY HY Y : Type*} [NormedAddCommGroup EY] [NormedSpace ℝ EY] [FiniteDimensional ℝ EY]
  [CompleteSpace EY] [TopologicalSpace HY] {IY : ModelWithCorners ℝ EY HY} [IY.Boundaryless]
  [TopologicalSpace Y] [ChartedSpace HY Y] [IsManifold IY ∞ Y]

omit [I.Boundaryless] [FiniteDimensional ℝ EY] [CompleteSpace EY] [IY.Boundaryless]
  [IsManifold IY ∞ Y] [TopologicalSpace Y] in
/-- A point of a level lying in the slab is in the image of the neck, at height `|z| < L`. -/
theorem neck_level_mem (W : SpatialNeckWitness g mark p ε) (F : N → ℝ) {L : ℝ} {ι : Y → N}
    (hlev : ∀ q, F (ι q) = F p)
    (hslab : {z | F z = F p} ⊆ W.embedding '' {x : spatialNeckBuffer ε | |x.val.2| < L})
    (q : Y) : ι q ∈ range W.embedding ∧ |(neckInv W (ι q)).val.2| < L := by
  obtain ⟨x, hx, hxq⟩ := hslab (show F (ι q) = F p from hlev q)
  refine ⟨⟨x, hxq⟩, ?_⟩
  rw [← hxq, neckInv_embedding]
  exact hx

omit [I.Boundaryless] [FiniteDimensional ℝ EY] [CompleteSpace EY] [IY.Boundaryless]
  [IsManifold IY ∞ Y] [TopologicalSpace Y] in
/-- A point of a level lying in the slab is in the core of the neck. -/
theorem neck_level_core (W : SpatialNeckWitness g mark p ε) (F : N → ℝ) {L : ℝ} (hLe : L ≤ ε⁻¹)
    {ι : Y → N} (hlev : ∀ q, F (ι q) = F p)
    (hslab : {z | F z = F p} ⊆ W.embedding '' {x : spatialNeckBuffer ε | |x.val.2| < L})
    (q : Y) : neckInv W (ι q) ∈ spatialNeckClosedCore ε := by
  have h := abs_lt.mp (neck_level_mem W F hlev hslab q).2
  exact ⟨by linarith [h.1], by linarith [h.2]⟩

omit [CompleteSpace EY] [IY.Boundaryless] [FiniteDimensional ℝ EY] [IsManifold IY ∞ Y] in
/-- The section `s = W⁻¹ ∘ ι ∘ Φ` is smooth. -/
theorem neck_level_section_contMDiff (W : SpatialNeckWitness g mark p ε) (F : N → ℝ) {L : ℝ}
    {ι : Y → N} (hι : ContMDiff IY I ∞ ι) (hlev : ∀ q, F (ι q) = F p)
    (hslab : {z | F z = F p} ⊆ W.embedding '' {x : spatialNeckBuffer ε | |x.val.2| < L})
    (Φ : SpatialNeckSphere ≃ₘ⟮𝓡 2, IY⟯ Y) :
    ContMDiff (𝓡 2) SpatialNeckCylinderModel ∞ (fun y => neckInv W (ι (Φ y))) := fun y =>
  (neckInv_contMDiffAt W (neck_level_mem W F hlev hslab (Φ y)).1).comp y
    ((hι (Φ y)).comp y (Φ.contMDiff y))

omit [CompleteSpace EY] [IY.Boundaryless] [FiniteDimensional ℝ EY] [IsManifold IY ∞ Y] in
/-- The differential of the section. -/
theorem neck_level_section_mfderiv (W : SpatialNeckWitness g mark p ε) (F : N → ℝ) {L : ℝ}
    {ι : Y → N} (hι : ContMDiff IY I ∞ ι) (hlev : ∀ q, F (ι q) = F p)
    (hslab : {z | F z = F p} ⊆ W.embedding '' {x : spatialNeckBuffer ε | |x.val.2| < L})
    (Φ : SpatialNeckSphere ≃ₘ⟮𝓡 2, IY⟯ Y) (y : SpatialNeckSphere) (V : TangentSpace (𝓡 2) y) :
    mfderiv (𝓡 2) SpatialNeckCylinderModel (fun y => neckInv W (ι (Φ y))) y V =
      mfderiv I SpatialNeckCylinderModel (neckInv W) (ι (Φ y))
        (mfderiv IY I ι (Φ y) (mfderiv (𝓡 2) IY Φ y V)) := by
  have hdΦ : MDifferentiableAt (𝓡 2) IY Φ y := (Φ.contMDiff y).mdifferentiableAt (by simp)
  have hdι : MDifferentiableAt IY I ι (Φ y) := (hι (Φ y)).mdifferentiableAt (by simp)
  have hdinv : MDifferentiableAt I SpatialNeckCylinderModel (neckInv W) (ι (Φ y)) :=
    (neckInv_contMDiffAt W (neck_level_mem W F hlev hslab (Φ y)).1).mdifferentiableAt (by simp)
  have h1 := mfderiv_comp y hdinv (hdι.comp y hdΦ)
  have h2 := mfderiv_comp y hdι hdΦ
  change mfderiv (𝓡 2) SpatialNeckCylinderModel (neckInv W ∘ (ι ∘ Φ)) y V = _
  rw [h1, h2]
  rfl

omit [CompleteSpace EY] [IY.Boundaryless] [FiniteDimensional ℝ EY] [IsManifold IY ∞ Y] in
/-- The spherical part of the differential of the section is the identity. -/
theorem neck_level_section_fst (W : SpatialNeckWitness g mark p ε) (F : N → ℝ) {L : ℝ}
    {ι : Y → N} (hι : ContMDiff IY I ∞ ι) (hlev : ∀ q, F (ι q) = F p)
    (hslab : {z | F z = F p} ⊆ W.embedding '' {x : spatialNeckBuffer ε | |x.val.2| < L})
    (Φ : SpatialNeckSphere ≃ₘ⟮𝓡 2, IY⟯ Y) (hπ : ∀ y, (neckInv W (ι (Φ y))).val.1 = y)
    (y : SpatialNeckSphere) (V : TangentSpace (𝓡 2) y) :
    (mfderiv (𝓡 2) SpatialNeckCylinderModel (fun y => neckInv W (ι (Φ y))) y V).1 = V := by
  have hs := neck_level_section_contMDiff W F hι hlev hslab Φ
  have hfst : ContMDiff SpatialNeckCylinderModel (𝓡 2) ∞
      (fun x : spatialNeckBuffer ε => x.val.1) :=
    contMDiff_fst.comp contMDiff_subtype_val
  have hcomp : (fun x : spatialNeckBuffer ε => x.val.1) ∘ (fun y => neckInv W (ι (Φ y))) = id :=
    funext hπ
  have hc := mfderiv_comp y ((hfst _).mdifferentiableAt (by simp)) ((hs y).mdifferentiableAt
    (by simp))
  rw [hcomp, mfderiv_id] at hc
  have h := congrArg (fun L => L V) hc
  change V = mfderiv SpatialNeckCylinderModel (𝓡 2) (fun x : spatialNeckBuffer ε => x.val.1)
    (neckInv W (ι (Φ y)))
    (mfderiv (𝓡 2) SpatialNeckCylinderModel (fun y => neckInv W (ι (Φ y))) y V) at h
  rw [mfderiv_buffer_fst] at h
  exact h.symm

omit [CompleteSpace EY] [IY.Boundaryless] [FiniteDimensional ℝ EY] [IsManifold IY ∞ Y] in
/-- The differential of the section is tangent to the level: `dP(ds V) = 0`. -/
theorem neck_level_section_tangent (W : SpatialNeckWitness g mark p ε) (F : N → ℝ)
    (hF : ContMDiff I 𝓘(ℝ, ℝ) ∞ F) {C : ℝ} (hC : 0 < C) {L : ℝ}
    {ι : Y → N} (hι : ContMDiff IY I ∞ ι) (hlev : ∀ q, F (ι q) = F p)
    (hslab : {z | F z = F p} ⊆ W.embedding '' {x : spatialNeckBuffer ε | |x.val.2| < L})
    (Φ : SpatialNeckSphere ≃ₘ⟮𝓡 2, IY⟯ Y) (y : SpatialNeckSphere) (V : TangentSpace (𝓡 2) y) :
    mvfderiv SpatialNeckCylinderModel (neckNormalizedPotential W F hF C) (neckInv W (ι (Φ y)))
      (mfderiv (𝓡 2) SpatialNeckCylinderModel (fun y => neckInv W (ι (Φ y))) y V) = 0 := by
  have hs := neck_level_section_contMDiff W F hι hlev hslab Φ
  have hP0 (y : SpatialNeckSphere) :
      neckNormalizedPotential W F hF C (neckInv W (ι (Φ y))) = 0 := by
    have hW := embedding_neckInv W (neck_level_mem W F hlev hslab (Φ y)).1
    exact (neckNormalizedPotential_eq_zero_iff W F hF hC _).mpr (by rw [hW]; exact hlev (Φ y))
  have hc := mfderiv_comp y
    ((neckNormalizedPotential W F hF C).contMDiff.mdifferentiableAt (by simp)
      (x := neckInv W (ι (Φ y))))
    ((hs y).mdifferentiableAt (by simp))
  have h0 : mfderiv (𝓡 2) 𝓘(ℝ, ℝ)
      ((neckNormalizedPotential W F hF C) ∘ (fun y => neckInv W (ι (Φ y)))) y = 0 := by
    have hfun : ((neckNormalizedPotential W F hF C) ∘ (fun y => neckInv W (ι (Φ y)))) =
        fun _ => (0 : ℝ) := funext hP0
    rw [hfun, mfderiv_const]
  rw [h0] at hc
  have h := congrArg (fun L => L V) hc
  change (0 : ℝ) = mfderiv SpatialNeckCylinderModel 𝓘(ℝ, ℝ) (neckNormalizedPotential W F hF C)
    (neckInv W (ι (Φ y)))
    (mfderiv (𝓡 2) SpatialNeckCylinderModel (fun y => neckInv W (ι (Φ y))) y V) at h
  exact h.symm

omit [CompleteSpace EY] [IY.Boundaryless] [FiniteDimensional ℝ EY] [IsManifold IY ∞ Y] in
/-- The normalised metric on the differential of the section. -/
theorem neck_level_section_inner (W : SpatialNeckWitness g mark p ε) (F : N → ℝ) {L : ℝ}
    {ι : Y → N} (hι : ContMDiff IY I ∞ ι) (hlev : ∀ q, F (ι q) = F p)
    (hslab : {z | F z = F p} ⊆ W.embedding '' {x : spatialNeckBuffer ε | |x.val.2| < L})
    (Φ : SpatialNeckSphere ≃ₘ⟮𝓡 2, IY⟯ Y) (y : SpatialNeckSphere) (V V' : TangentSpace (𝓡 2) y) :
    W.normalizedMetric.inner (neckInv W (ι (Φ y)))
        (mfderiv (𝓡 2) SpatialNeckCylinderModel (fun y => neckInv W (ι (Φ y))) y V)
        (mfderiv (𝓡 2) SpatialNeckCylinderModel (fun y => neckInv W (ι (Φ y))) y V') =
      ((spatialNeckScale g p) ^ 2)⁻¹ * g.inner (ι (Φ y))
        (mfderiv IY I ι (Φ y) (mfderiv (𝓡 2) IY Φ y V))
        (mfderiv IY I ι (Φ y) (mfderiv (𝓡 2) IY Φ y V')) := by
  have hin := (neck_level_mem W F hlev hslab (Φ y)).1
  rw [neck_level_section_mfderiv W F hι hlev hslab Φ y V,
    neck_level_section_mfderiv W F hι hlev hslab Φ y V', W.normalized_inner,
    mfderiv_embedding_neckInv W hin, mfderiv_embedding_neckInv W hin,
    metric_inner_congr_base g (embedding_neckInv W hin)]

end Section

end BryantVerification.NeckLevel
