import BryantSymmetry.KernelRigidityTerminal

/-! Rigidity of the decaying tensor kernel from a bound on the necks.

The compactness statement `NeckTensorCylinderLimitBefore` (Part 26) asks, on the time slice
`1 - τ`, for the uniform convergence of the norms of the Ricci-subtracted tensors read in the
coordinates of the necks `W n` to the slice error of the limit. The proof of the rigidity uses
less: a point of the neck near its central sphere where the norm exceeds a threshold, against
an upper bound for the limit. Comparing the coordinates of the necks with those of the limit
is not needed for that.

`NeckTensorCylinderBoundBefore g f p` is the statement of Part 26 with the last item replaced
by an upper bound: for every Ricci coefficient `a` and every bound `M₀` for the slice error of
the limit on the central sphere, and every `ε > 0`, there is `t > 0` such that eventually the
norms of `H - (L a) Ric` at the points of the neck with height below `t` are at most
`M₀ + ε`.

* `neckTensorCylinderBoundBefore_of_limit_before`: the statement of Part 26 implies it, so
  the new statement is weaker;
* **`steady_decaying_kernel_rigidity_of_neck_bound_before`**: it suffices for the rigidity;
* `steady_decaying_kernel_eq_ricci_span_of_neck_bound_before`,
  `steady_corrected_rotation_isKilling_of_neck_bound_before`: the consequences for the kernel
  and for the corrected rotations.

Nothing of Parts 24 and 26 is changed; the new statement is not proved here. -/
noncomputable section
set_option autoImplicit false
set_option backward.isDefEq.respectTransparency false
set_option maxHeartbeats 1000000
open Bundle Manifold Set Filter
open scoped Manifold ContDiff Topology

namespace BryantVerification.Killing
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Curvature
open DifferentialGeometry.Tensor0SBundle DifferentialGeometry.Tensor.RSTensor
open DifferentialGeometry.PDE.RicciFlow.Perelman.KappaSolutions
open BryantVerification.UpstreamAdapter BryantVerification.Symmetry
open BryantVerification.CylinderVector BryantVerification.CylinderTensor
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace

variable {M : Type*} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M] [SigmaCompactSpace M]
  {g : SmoothRiemannianMetric (model 3) M} {f : C^∞⟮model 3, M; ℝ⟯} {κ : ℝ}
local notation "T2" => Tensor0SField (I := model 3) (M := M) (n := ∞) 2
attribute [local instance] r17ThreeCharted r17Three_isManifold r17ThreeTangentT2

/-- **The compactness input of the kernel rigidity with a bound on the necks.** As
`NeckTensorCylinderLimitBefore`, but on the marked time slice only an eventual upper bound for
the norms of the Ricci-subtracted tensors near the central spheres of the necks is required,
by any bound for the slice error of the limit plus `ε`. This is a statement to be proved, not
an assumption on the soliton. -/
def NeckTensorCylinderBoundBefore (g : SmoothRiemannianMetric (model 3) M)
    (f : C^∞⟮model 3, M; ℝ⟯) (p : M) : Prop :=
  ∀ B : ℝ, 0 < B → ∃ K₀ : ℝ, 0 ≤ K₀ ∧
    ∀ (τ : ℝ) (hτ : τ ∈ Ioo (0:ℝ) 1) (r : ℕ → ℝ) (q : ℕ → M) (H : ℕ → T2) (δ : ℕ → ℝ)
      (mark : ℕ → SpatialNeckSphere)
      (W : ∀ n, SpatialNeckWitness (r17ThreeMetric g) (mark n) (q n) (δ n)),
      Tendsto r atTop atTop → Tendsto δ atTop (𝓝 0) →
      (∀ n, shiftedPotential f p (q n) = τ*r n ∧
        H n ∈ decayingSymmetricTensorKernel g f (shiftedPotential f p) (1/32:ℝ) ∧
        levelRicciDeviation g (shiftedPotential f p) (H n) (r n) = 1 ∧
        (∀ x, shiftedPotential f p x ≤ r n →
          metricTensorNorm g (H n) x ≤ B*r n/shiftedPotential f p x)) →
      ∃ (Tend : ℝ) (hT : 1 - τ < Tend ∧ Tend ≤ 1) (σ : ℕ → ℕ) (L : ℕ → ℝ)
        (A : ℝ → CylinderTwoTensor), StrictMono σ ∧
        CylinderJointSmoothBefore Tend A ∧
        (∀ s, ∀ hs : s ∈ Ioo (0:ℝ) Tend,
          HeightInvariant (A s) ∧ SymmetricSlice (A s) ∧
            CylinderHeatAt A s (hs.2.trans_le hT.2)) ∧
        (∀ s, ∀ hs : s ∈ Ioo (0:ℝ) (min (1/2) Tend), ∀ x : SpatialNeckCylinder,
          Real.sqrt (normSq0S (shrinkingCylinderMetric s
            (lt_of_lt_of_le hs.2 ((min_le_right _ _).trans hT.2))) x 2 (A s x)) ≤
            K₀/(1-s)) ∧
        ∀ a M₀ : ℝ, (∀ θ : SpatialNeckSphere,
            cylinderSliceError A (1-τ) (by linarith [hτ.1]) a θ ≤ M₀) →
          ∀ ε : ℝ, 0 < ε → ∃ t : ℝ, 0 < t ∧ ∀ᶠ n in atTop,
            ∀ x : spatialNeckBuffer (δ (σ n)), |x.val.2| < t →
              metricTensorNorm g (H (σ n) - (L n*a) • metricRicci g) ((W (σ n)).embedding x) ≤
                M₀ + ε

/-- The statement with the uniform convergence on the necks implies the statement with the
bound. -/
theorem neckTensorCylinderBoundBefore_of_limit_before {p : M}
    (hlim : NeckTensorCylinderLimitBefore g f p) : NeckTensorCylinderBoundBefore g f p := by
  intro B hB
  obtain ⟨K₀, hK₀, hl⟩ := hlim B hB
  refine ⟨K₀, hK₀, fun τ hτ r q H δ mark W hr hδ hH => ?_⟩
  obtain ⟨Tend, hT, σ, L, A, hσ, hsm, hprop, hearly, hconv⟩ := hl τ hτ r q H δ mark W hr hδ hH
  refine ⟨Tend, hT, σ, L, A, hσ, hsm, hprop, hearly, fun a M₀ hM ε hε => ?_⟩
  obtain ⟨v, hv, hconvv⟩ := hconv a
  refine ⟨1, one_pos, ?_⟩
  filter_upwards [(Metric.tendstoUniformlyOn_iff.mp hconvv) ε hε] with n hn x hx
  have hd := hn x.val ⟨mem_univ _, abs_le.mp hx.le⟩
  rw [Real.dist_eq] at hd
  rw [hv n x]
  linarith [(abs_lt.mp hd).1, hM x.val.1]

/-- **Rigidity of the decaying kernel from the bound on the necks.** -/
theorem steady_decaying_kernel_rigidity_of_neck_bound_before (h : SteadyNoncollapsed3 g f κ)
    (p : M) (hu : ∀ x, 1 ≤ shiftedPotential f p x)
    (hlim : NeckTensorCylinderBoundBefore g f p) (A : T2)
    (hA : A ∈ decayingSymmetricTensorKernel g f (shiftedPotential f p) (1/32:ℝ)) :
    ∃ a : ℝ, A = a • metricRicci g := by
  by_contra hn
  obtain ⟨B, hB, hneck⟩ := steady_nonricci_tensor_neck_obstruction h p hu
  obtain ⟨K₀, hK₀, hl⟩ := hlim B hB
  obtain ⟨N, hN, hcyl⟩ := cylinderTensor_early_to_late_ricci_bound_before
  have hNK : 0 ≤ N*K₀ := mul_nonneg hN.le hK₀
  have hK : 0 ≤ N*K₀ + 2*K₀ + 1 := by positivity
  obtain ⟨τ, hτ, r, q, H, δ, mark, W, hr, hδ, hH, hs⟩ :=
    hneck (ε := 1/32) (by norm_num) (by norm_num) A hA hn (N*K₀ + 2*K₀ + 1) hK
  obtain ⟨Tend, hT, σ, L, Alim, hσ, hsm, hprop, hearly, hbd⟩ :=
    hl τ hτ r q H δ mark W hr hδ hH
  -- one Ricci coefficient on the marked slice of the limit
  have hbound : ∃ a : ℝ, ∀ θ : SpatialNeckSphere,
      cylinderSliceError Alim (1-τ) (by linarith [hτ.1]) a θ ≤ N*K₀ + 2*K₀ := by
    by_cases hcase : τ ≤ 1/2
    · have hT2 : 1/2 < Tend := by linarith [hT.1]
      obtain ⟨afun, ha⟩ := hcyl hT2 hT.2 Alim hsm hprop hK₀
        (fun s hs x => hearly s ⟨hs.1, lt_min hs.2 (hs.2.trans hT2)⟩ x)
      have ht : (1-τ) ∈ Ico (1/2:ℝ) Tend := ⟨by linarith, hT.1⟩
      refine ⟨afun (1-τ), fun θ => ?_⟩
      have hb := ha (1-τ) ht (θ, 0)
      unfold cylinderSliceError
      linarith
    · rw [not_le] at hcase
      have hsI : (1-τ) ∈ Ioo (0:ℝ) (min (1/2) Tend) :=
        ⟨by linarith [hτ.2], lt_min (by linarith) hT.1⟩
      refine ⟨0, fun θ => ?_⟩
      have hb := hearly (1-τ) hsI (θ, 0)
      have hdiv : K₀/(1-(1-τ)) ≤ 2*K₀ := by
        rw [show 1-(1-τ) = τ by ring, div_le_iff₀ hτ.1]
        nlinarith
      unfold cylinderSliceError
      rw [zero_smul, sub_zero]
      linarith
  obtain ⟨a, ha⟩ := hbound
  obtain ⟨t, ht, hev⟩ := hbd a (N*K₀ + 2*K₀) ha (1/2) (by norm_num)
  obtain ⟨n, hn1, hn2⟩ := (hev.and (hσ.tendsto_atTop.eventually (hs t ht))).exists
  obtain ⟨x, hx, -, he⟩ := hn2 (L n*a)
  have hle := hn1 x hx
  linarith

/-- With the bound on the necks the decaying kernel is exactly the line of the Ricci
tensor. -/
theorem steady_decaying_kernel_eq_ricci_span_of_neck_bound_before
    (h : SteadyNoncollapsed3 g f κ) (p : M) (hu : ∀ x, 1 ≤ shiftedPotential f p x)
    (hlim : NeckTensorCylinderBoundBefore g f p) :
    decayingSymmetricTensorKernel g f (shiftedPotential f p) (1/32:ℝ) =
      Submodule.span ℝ {metricRicci g} := by
  apply le_antisymm
  · intro A hA
    obtain ⟨a, ha⟩ := steady_decaying_kernel_rigidity_of_neck_bound_before h p hu hlim A hA
    rw [ha]
    exact Submodule.smul_mem _ a (Submodule.subset_span (Set.mem_singleton _))
  · exact steady_ricci_span_le_decaying_kernel h p hu (by norm_num)

end BryantVerification.Killing

namespace BryantVerification.VectorTransport
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Curvature
open DifferentialGeometry.Tensor0SBundle BryantVerification.Killing
open BryantVerification.UpstreamAdapter BryantVerification.Symmetry
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace

variable {M : Type*} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M] [SigmaCompactSpace M]

/-- **Exact Killing fields from the bound on the necks.** -/
theorem steady_corrected_rotation_isKilling_of_neck_bound_before
    {g : SmoothRiemannianMetric (model 3) M} {f : C^∞⟮model 3, M; ℝ⟯} {κ : ℝ}
    (h : SteadyNoncollapsed3 g f κ) :
    ∃ p : M, (∀ x : M, 1 ≤ shiftedPotential f p x) ∧
      (NeckTensorCylinderBoundBefore g f p →
        ∀ (U : SmoothVectorField M) (B : ℝ), 0 ≤ B →
          (∀ x : M, Real.sqrt (g.inner x (vectorDrift g f U x) (vectorDrift g f U x)) ≤
            B * (shiftedPotential f p x) ^ (-(9 / 16 : ℝ))) →
          TensorPowerDecay g (shiftedPotential f p) (1 / 32) (metricLieTensor g U) →
          ∃ (V : SmoothVectorField M) (K a : ℝ),
            (∀ x : M, metricFieldNorm g V x ≤ K * (shiftedPotential f p x) ^ (15 / 32 : ℝ)) ∧
            correctedRotation g f U V a ∈ killingFields g) := by
  obtain ⟨p, hu, hcorrect⟩ := steady_corrected_rotation_isKilling_of_kernel_rigidity h
  exact ⟨p, hu, fun hlim => hcorrect (fun A hA =>
    steady_decaying_kernel_rigidity_of_neck_bound_before h p hu hlim A hA)⟩

end BryantVerification.VectorTransport
