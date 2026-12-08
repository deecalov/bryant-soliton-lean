import BryantSymmetry.NeckLevelHeight
import DifferentialGeometry.Topology.Manifold.InverseFunction

/-!
# A level in a neck is a sphere: the projection to the sphere of the neck

Let `W : SpatialNeckWitness g mark p ε` be a neck around `p`, and let `F` be a function whose
normalised gradient is `δ`-close to `σ ∂_z` on the core (hypothesis `hZ`), with error
`e = √δ + 2ε < 1`. Let `ι : Y → N` be a smooth injective immersion of a surface `Y` onto the level
`{F = F(p)}`, and assume that the level lies in the slab `|z| < L` of the neck, with
`e (prj + L) < L`.

* `neckInv`: the inverse of the embedding of the neck (extended arbitrarily off its image), smooth
  at the points of the image (`neckInv_contMDiffAt`, from the library's local inverses of local
  diffeomorphisms), with `dW ∘ d(neckInv) = id` (`mfderiv_embedding_neckInv`);
* **`neck_level_diffeomorph`**: the projection `π(q) = pr_{S²}(W⁻¹(ι q))` is a diffeomorphism
  from `Y` to the sphere of the neck (smooth; bijective by the uniqueness and existence of the
  height, Part 98; its differential is injective since a tangent vector of the level with no
  spherical part vanishes, so the library's inverse function theorem applies), and its inverse
  `Φ` satisfies, for every tangent vector `V` of the sphere,
  `(1 - ε) |V|² ≤ (s²)⁻¹ g(d(ι ∘ Φ) V, d(ι ∘ Φ) V)` and
  `(1 - e²) (s²)⁻¹ g(d(ι ∘ Φ) V, d(ι ∘ Φ) V) ≤ (1 + ε) |V|²`,
  where `s² = 2 / R(p)` is the square of the scale of the neck.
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

/-- An injective continuous linear map between spaces of the same finite dimension is
invertible. -/
theorem isInvertible_of_injective_of_finrank_eq {V V' : Type*}
    [NormedAddCommGroup V] [NormedSpace ℝ V] [FiniteDimensional ℝ V]
    [NormedAddCommGroup V'] [NormedSpace ℝ V'] [FiniteDimensional ℝ V']
    (f : V →L[ℝ] V') (hf : Function.Injective f)
    (hd : Module.finrank ℝ V = Module.finrank ℝ V') : f.IsInvertible := by
  have hs : Function.Surjective f :=
    (LinearMap.injective_iff_surjective_of_finrank_eq_finrank (f := (f : V →ₗ[ℝ] V')) hd).mp hf
  let e := LinearEquiv.ofBijective (f : V →ₗ[ℝ] V') ⟨hf, hs⟩
  exact ⟨e.toContinuousLinearEquiv, by ext v; rfl⟩

/-- A metric at two equal base points. -/
theorem metric_inner_congr_base {E' H' M' : Type*} [NormedAddCommGroup E'] [NormedSpace ℝ E']
    [TopologicalSpace H'] {I' : ModelWithCorners ℝ E' H'} [TopologicalSpace M']
    [ChartedSpace H' M'] [IsManifold I' ∞ M'] (g' : SmoothRiemannianMetric I' M')
    {z₁ z₂ : M'} (h : z₁ = z₂) (a b : E') : g'.inner z₁ a b = g'.inner z₂ a b := by
  subst h
  rfl

/-- The differential of the spherical coordinate of the buffer. -/
theorem mfderiv_buffer_fst {ε : ℝ} (x : spatialNeckBuffer ε)
    (v : TangentSpace SpatialNeckCylinderModel x) :
    mfderiv SpatialNeckCylinderModel (𝓡 2) (fun x : spatialNeckBuffer ε => x.val.1) x v = v.1 := by
  have hv : ContMDiff SpatialNeckCylinderModel SpatialNeckCylinderModel ∞
      (Subtype.val : spatialNeckBuffer ε → SpatialNeckCylinder) := contMDiff_subtype_val
  have hc := mfderiv_comp x (mdifferentiableAt_fst (I := 𝓡 2) (I' := 𝓘(ℝ, ℝ)))
    (hv.mdifferentiable (by decide) x)
  have h1 : mfderiv SpatialNeckCylinderModel SpatialNeckCylinderModel
      (Subtype.val : spatialNeckBuffer ε → SpatialNeckCylinder) x v = v :=
    mfderiv_subtype_val_apply _ x v
  have h2 : mfderiv SpatialNeckCylinderModel (𝓡 2)
      (Prod.fst : SpatialNeckCylinder → SpatialNeckSphere) x.val =
        ContinuousLinearMap.fst ℝ (EuclideanSpace ℝ (Fin 2)) ℝ := mfderiv_fst
  change mfderiv SpatialNeckCylinderModel (𝓡 2) (Prod.fst ∘ Subtype.val) x v = v.1
  rw [hc]
  change (mfderiv SpatialNeckCylinderModel (𝓡 2)
      (Prod.fst : SpatialNeckCylinder → SpatialNeckSphere) x.val)
    (mfderiv SpatialNeckCylinderModel SpatialNeckCylinderModel
      (Subtype.val : spatialNeckBuffer ε → SpatialNeckCylinder) x v) = v.1
  rw [h1, h2]
  rfl

variable {E H N : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]
  [FiniteDimensional ℝ E] [CompleteSpace E] [TopologicalSpace H]
  {I : ModelWithCorners ℝ E H} [I.Boundaryless]
  [TopologicalSpace N] [ChartedSpace H N] [IsManifold I ∞ N]
  [T2Space N] [SigmaCompactSpace N]
  {g : SmoothRiemannianMetric I N} {mark : SpatialNeckSphere} {p : N} {ε : ℝ}

/-- The inverse of the embedding of a neck, extended arbitrarily off its image. -/
def neckInv (W : SpatialNeckWitness g mark p ε) : N → spatialNeckBuffer ε :=
  @Function.invFun _ _ ⟨spatialNeckCentralPoint ε W.epsilon_pos mark⟩ W.embedding

omit [I.Boundaryless] in
theorem neckInv_embedding (W : SpatialNeckWitness g mark p ε) (x : spatialNeckBuffer ε) :
    neckInv W (W.embedding x) = x := by
  have : Nonempty (spatialNeckBuffer ε) := ⟨spatialNeckCentralPoint ε W.epsilon_pos mark⟩
  exact Function.leftInverse_invFun W.smooth_embedding.isEmbedding.injective x

omit [I.Boundaryless] in
theorem embedding_neckInv (W : SpatialNeckWitness g mark p ε) {z : N}
    (hz : z ∈ range W.embedding) : W.embedding (neckInv W z) = z := by
  have : Nonempty (spatialNeckBuffer ε) := ⟨spatialNeckCentralPoint ε W.epsilon_pos mark⟩
  exact Function.invFun_eq hz

/-- Near a point of the image, `neckInv` is a local inverse of the local diffeomorphism `W`. -/
theorem neckInv_eventuallyEq (W : SpatialNeckWitness g mark p ε) (x : spatialNeckBuffer ε) :
    neckInv W =ᶠ[𝓝 (W.embedding x)] (neck_localDiffeomorph W x).localInverse := by
  filter_upwards [(neck_localDiffeomorph W x).localInverse_open_source.mem_nhds
    (neck_localDiffeomorph W x).localInverse_mem_source] with z hz
  have h1 := (neck_localDiffeomorph W x).localInverse_right_inv hz
  calc neckInv W z = neckInv W (W.embedding ((neck_localDiffeomorph W x).localInverse z)) := by
        rw [h1]
    _ = (neck_localDiffeomorph W x).localInverse z := neckInv_embedding W _

/-- `neckInv` is smooth at the points of the image of the neck. -/
theorem neckInv_contMDiffAt (W : SpatialNeckWitness g mark p ε) {z : N}
    (hz : z ∈ range W.embedding) : ContMDiffAt I SpatialNeckCylinderModel ∞ (neckInv W) z := by
  obtain ⟨x, rfl⟩ := hz
  exact (neck_localDiffeomorph W x).localInverse_contMDiffAt.congr_of_eventuallyEq
    (neckInv_eventuallyEq W x)

/-- `dW ∘ d(neckInv) = id` at the points of the image of the neck. -/
theorem mfderiv_embedding_neckInv (W : SpatialNeckWitness g mark p ε) {z : N}
    (hz : z ∈ range W.embedding) (u : TangentSpace I z) :
    mfderiv SpatialNeckCylinderModel I W.embedding (neckInv W z)
      (mfderiv I SpatialNeckCylinderModel (neckInv W) z u) = u := by
  obtain ⟨x, rfl⟩ := hz
  have hev : (W.embedding ∘ neckInv W) =ᶠ[𝓝 (W.embedding x)] id := by
    filter_upwards [neckInv_eventuallyEq W x,
      (neck_localDiffeomorph W x).localInverse_eventuallyEq_right] with z h1 h2
    simp only [Function.comp_apply, id] at h2 ⊢
    rw [h1]
    exact h2
  have hd1 : MDifferentiableAt I SpatialNeckCylinderModel (neckInv W) (W.embedding x) :=
    (neckInv_contMDiffAt W ⟨x, rfl⟩).mdifferentiableAt (by simp)
  have hd2 : MDifferentiableAt SpatialNeckCylinderModel I W.embedding
      (neckInv W (W.embedding x)) :=
    (W.smooth_embedding.contMDiff _).mdifferentiableAt (by simp)
  have hc := mfderiv_comp (W.embedding x) hd2 hd1
  rw [hev.mfderiv_eq, mfderiv_id] at hc
  have h := congrArg (fun L => L u) hc
  exact h.symm

/-- **A level in a neck is a sphere.** The projection of the level to the sphere of the neck is
a diffeomorphism, and its inverse `Φ` pulls the normalised metric back to a metric which is
`(1 - ε)`-below and `(1 + ε) / (1 - e²)`-above the round metric. -/
theorem neck_level_diffeomorph (W : SpatialNeckWitness g mark p ε) (hε1 : ε ≤ 1)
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
    ∃ Φ : SpatialNeckSphere ≃ₘ⟮𝓡 2, IY⟯ Y, ∀ (y : SpatialNeckSphere) (V : TangentSpace (𝓡 2) y),
      (1 - ε) * (roundMetric (E := EuclideanSpace ℝ (Fin 3)) (n := 2)).inner y V V ≤
          ((spatialNeckScale g p) ^ 2)⁻¹ * g.inner (ι (Φ y))
            (mfderiv IY I ι (Φ y) (mfderiv (𝓡 2) IY Φ y V))
            (mfderiv IY I ι (Φ y) (mfderiv (𝓡 2) IY Φ y V)) ∧
        (1 - (Real.sqrt δ + 2 * ε) ^ 2) * (((spatialNeckScale g p) ^ 2)⁻¹ * g.inner (ι (Φ y))
            (mfderiv IY I ι (Φ y) (mfderiv (𝓡 2) IY Φ y V))
            (mfderiv IY I ι (Φ y) (mfderiv (𝓡 2) IY Φ y V))) ≤
          (1 + ε) * (roundMetric (E := EuclideanSpace ℝ (Fin 3)) (n := 2)).inner y V V := by
  classical
  -- the level lies in the slab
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
  -- the projection and its smoothness
  let prj : Y → SpatialNeckSphere := fun q => (neckInv W (ι q)).val.1
  have hdι (q : Y) : MDifferentiableAt IY I ι q := (hι q).mdifferentiableAt (by simp)
  have hdinv (q : Y) : MDifferentiableAt I SpatialNeckCylinderModel (neckInv W) (ι q) :=
    (neckInv_contMDiffAt W (hin q).1).mdifferentiableAt (by simp)
  have hfst : ContMDiff SpatialNeckCylinderModel (𝓡 2) ∞
      (fun x : spatialNeckBuffer ε => x.val.1) :=
    contMDiff_fst.comp contMDiff_subtype_val
  have hprj : ContMDiff IY (𝓡 2) ∞ prj := fun q =>
    (hfst _).comp q ((neckInv_contMDiffAt W (hin q).1).comp q (hι q))
  -- the tangent vectors of the level in the buffer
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
  -- the differential of the projection is invertible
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
  -- the projection is bijective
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
  -- the diffeomorphism and the metric
  let D := hloc.diffeomorphOfBijective hbij
  refine ⟨D.symm, fun y V => ?_⟩
  have hπq : (neckInv W (ι (D.symm y))).val.1 = y := D.apply_symm_apply y
  have hπw : mfderiv IY (𝓡 2) prj (D.symm y) (mfderiv (𝓡 2) IY D.symm y V) = V := by
    have hcomp : prj ∘ D.symm = id := funext fun y => D.apply_symm_apply y
    have hc := mfderiv_comp y ((hprj (D.symm y)).mdifferentiableAt (by simp))
      ((D.symm.contMDiff y).mdifferentiableAt (by simp))
    rw [hcomp, mfderiv_id] at hc
    have h := congrArg (fun L => L V) hc
    exact h.symm
  have hb := neck_level_metric_bounds W hε1 F hF C hδ hσ (neckInv W (ι (D.symm y)))
    (hcore (D.symm y)) (hZ _ (hcore (D.symm y))) _ (htan (D.symm y) (mfderiv (𝓡 2) IY D.symm y V))
  rw [← hdπ (D.symm y), hπw,
    metric_inner_congr_base (roundMetric (E := EuclideanSpace ℝ (Fin 3)) (n := 2)) hπq,
    W.normalized_inner, hdW (D.symm y), metric_inner_congr_base g (hW (D.symm y))] at hb
  exact hb

end BryantVerification.NeckLevel
