import BryantSymmetry.KernelRigidityAssembly
import BryantSymmetry.CylinderTensorTerminalEstimate

/-! Rigidity of the decaying tensor kernel from a limit defined before a terminal time.

The compactness statement `NeckTensorCylinderLimit` of Part 24 asks for the limit of the
normalized kernel elements on the whole parabolic interval `(0,1)`. The convergence of the
rescaled soliton metrics supplied by the accepted Cheeger–Gromov–Hamilton data is backward in
time from the base slice, so the limit of the tensors is available on an interval `(0, Tend)`
with `1 - τ < Tend`, and not up to the singular time of the cylinder.

`NeckTensorCylinderLimitBefore g f p` is the same statement with the limit required on
`(0, Tend)` only, for some `Tend ∈ (1 - τ, 1]` which may depend on the sequence: joint
smoothness, height invariance, symmetry and the Lichnerowicz heat equation on `(0, Tend)`,
the early bound `K₀/(1-s)` for `s < min (1/2) Tend`, and the uniform convergence of the norms
of the Ricci-subtracted tensors on the slab of the slice `1 - τ`. It follows from the
statement of Part 24 (`neckTensorCylinderLimitBefore_of_limit`, with `Tend = 1`).

`steady_decaying_kernel_rigidity_of_neck_limit_before`: this weaker statement suffices for
the rigidity. The slice `1 - τ` lies before `Tend`, and the cylinder estimate before a
terminal time (`cylinderTensor_early_to_late_ricci_bound_before`) bounds it modulo one
multiple of the Ricci tensor by `N K₀`; for `τ > 1/2` the early bound gives `2 K₀`. The
contradiction with the neck obstruction is as in Part 24. The consequences for the kernel and
for the corrected rotations are restated. The compactness statement is not proved here. -/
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

/-- **The compactness input of the kernel rigidity, before a terminal time.** As
`NeckTensorCylinderLimit`, but the limit on the shrinking cylinder is required only on the
parabolic interval `(0, Tend)` for some `Tend` with `1 - τ < Tend ≤ 1`. This is a statement
to be proved, not an assumption on the soliton. -/
def NeckTensorCylinderLimitBefore (g : SmoothRiemannianMetric (model 3) M)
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
        ∀ a : ℝ, ∃ v : ℕ → SpatialNeckCylinder → ℝ,
          (∀ n (x : spatialNeckBuffer (δ (σ n))),
            metricTensorNorm g (H (σ n) - (L n*a) • metricRicci g) ((W (σ n)).embedding x) =
              v n x.val) ∧
          TendstoUniformlyOn v
            (fun y => cylinderSliceError A (1-τ) (by linarith [hτ.1]) a y.1) atTop
            (univ ×ˢ Icc (-1:ℝ) 1)

/-- The statement on the whole interval implies the statement before a terminal time. -/
theorem neckTensorCylinderLimitBefore_of_limit {p : M} (hlim : NeckTensorCylinderLimit g f p) :
    NeckTensorCylinderLimitBefore g f p := by
  intro B hB
  obtain ⟨K₀, hK₀, hl⟩ := hlim B hB
  refine ⟨K₀, hK₀, fun τ hτ r q H δ mark W hr hδ hH => ?_⟩
  obtain ⟨σ, L, A, hσ, hsm, hprop, hearly, hconv⟩ := hl τ hτ r q H δ mark W hr hδ hH
  refine ⟨1, ⟨by linarith [hτ.1], le_rfl⟩, σ, L, A, hσ, hsm, hprop, ?_, hconv⟩
  intro s hs x
  exact hearly s ⟨hs.1, lt_of_lt_of_le hs.2 (min_le_left _ _)⟩ x

/-- **Rigidity of the decaying kernel from the neck limit before a terminal time.** -/
theorem steady_decaying_kernel_rigidity_of_neck_limit_before (h : SteadyNoncollapsed3 g f κ)
    (p : M) (hu : ∀ x, 1 ≤ shiftedPotential f p x)
    (hlim : NeckTensorCylinderLimitBefore g f p) (A : T2)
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
  obtain ⟨Tend, hT, σ, L, Alim, hσ, hsm, hprop, hearly, hconv⟩ :=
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
  obtain ⟨v, hv, hconvv⟩ := hconv a
  have hbad : ∀ t > (0:ℝ), ∀ᶠ n in atTop, ∃ x : spatialNeckBuffer (δ (σ n)),
      |x.val.2| < t ∧ N*K₀ + 2*K₀ + 1 < v n x.val := by
    intro t ht
    filter_upwards [hσ.tendsto_atTop.eventually (hs t ht)] with n hn'
    obtain ⟨x, hx, -, he⟩ := hn' (L n*a)
    exact ⟨x, hx, hv n x ▸ he⟩
  obtain ⟨θ, hθ⟩ := tensor_neck_limit_has_large_error (δ := fun n => δ (σ n)) v
    (fun y => cylinderSliceError Alim (1-τ) (by linarith [hτ.1]) a y.1)
    (cylinderSliceError_continuous Alim (1-τ) (by linarith [hτ.1]) a) (N*K₀ + 2*K₀ + 1)
    hbad hconvv
  have hle : N*K₀ + 2*K₀ + 1 ≤ N*K₀ + 2*K₀ := le_trans hθ (ha θ)
  linarith

/-- With the compactness statement before a terminal time the decaying kernel is exactly the
line of the Ricci tensor. -/
theorem steady_decaying_kernel_eq_ricci_span_of_neck_limit_before
    (h : SteadyNoncollapsed3 g f κ) (p : M) (hu : ∀ x, 1 ≤ shiftedPotential f p x)
    (hlim : NeckTensorCylinderLimitBefore g f p) :
    decayingSymmetricTensorKernel g f (shiftedPotential f p) (1/32:ℝ) =
      Submodule.span ℝ {metricRicci g} := by
  apply le_antisymm
  · intro A hA
    obtain ⟨a, ha⟩ := steady_decaying_kernel_rigidity_of_neck_limit_before h p hu hlim A hA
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

/-- **Exact Killing fields from the neck limit before a terminal time.** With the weaker
compactness statement, every smooth field whose drift decays like `u^(-9/16)` and whose Lie
derivative tensor decays like `u^(-1/32)` is corrected to an exact Killing field. -/
theorem steady_corrected_rotation_isKilling_of_neck_limit_before
    {g : SmoothRiemannianMetric (model 3) M} {f : C^∞⟮model 3, M; ℝ⟯} {κ : ℝ}
    (h : SteadyNoncollapsed3 g f κ) :
    ∃ p : M, (∀ x : M, 1 ≤ shiftedPotential f p x) ∧
      (NeckTensorCylinderLimitBefore g f p →
        ∀ (U : SmoothVectorField M) (B : ℝ), 0 ≤ B →
          (∀ x : M, Real.sqrt (g.inner x (vectorDrift g f U x) (vectorDrift g f U x)) ≤
            B * (shiftedPotential f p x) ^ (-(9 / 16 : ℝ))) →
          TensorPowerDecay g (shiftedPotential f p) (1 / 32) (metricLieTensor g U) →
          ∃ (V : SmoothVectorField M) (K a : ℝ),
            (∀ x : M, metricFieldNorm g V x ≤ K * (shiftedPotential f p x) ^ (15 / 32 : ℝ)) ∧
            correctedRotation g f U V a ∈ killingFields g) := by
  obtain ⟨p, hu, hcorrect⟩ := steady_corrected_rotation_isKilling_of_kernel_rigidity h
  exact ⟨p, hu, fun hlim => hcorrect (fun A hA =>
    steady_decaying_kernel_rigidity_of_neck_limit_before h p hu hlim A hA)⟩

end BryantVerification.VectorTransport
