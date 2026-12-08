import BryantSymmetry.TensorKernelNeckLimit
import BryantSymmetry.CylinderTensorSliceEstimate
import BryantSymmetry.TensorKernelLevelRigidity

/-! Rigidity of the decaying tensor kernel from one compactness statement.

Parts 16--23 reduce the equality of the decaying symmetric kernel of `T` with the multiples of
the Ricci tensor to a blow-down argument. Here the algebra of that argument is closed and the
analytic input which is still missing is isolated in one definition.

`NeckTensorCylinderLimit g f p` says: for every sequence of normalized kernel elements `H n`
with outer deviation one and the sublevel bound `|H n| ≤ B r n / u`, marked on the inner levels
`u = τ r n` by spatial necks `W n` of improving quality, a subsequence of the tensors read in
the coordinates of these necks converges to a smooth symmetric height-invariant solution `A` of
the Lichnerowicz heat equation on the shrinking round cylinder, with the early bound
`|A(s)| ≤ K₀/(1-s)` and with uniform convergence, on the slab `S² × [-1,1]`, of the norms of
the Ricci-subtracted tensors on the time slice `1 - τ`. The constant `K₀` depends on `B` only.

`steady_decaying_kernel_rigidity_of_neck_limit` derives the rigidity from it: the cylinder
estimate of Part 21 bounds the limit slice, modulo one multiple of the Ricci tensor, by `N K₀`
(for `τ > 1/2` the early bound itself gives `2 K₀`); the neck obstruction of Part 17 with the
threshold `N K₀ + 2 K₀ + 1` gives a point of the central sphere where the limit error is at
least the threshold. `steady_corrected_rotation_isKilling_of_neck_limit` is the consequence
for the corrected rotations. The compactness statement itself is not proved here. -/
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

/-- The norm, in the shrinking cylinder metric of the time `t`, of the slice of a cylinder
tensor minus `a` times the Ricci tensor, at the point `(θ, 0)` of the central sphere. -/
def cylinderSliceError (A : ℝ → CylinderTwoTensor) (t : ℝ) (ht : t < 1) (a : ℝ)
    (θ : SpatialNeckSphere) : ℝ :=
  Real.sqrt (normSq0S (shrinkingCylinderMetric t ht) (θ, 0) 2
    (A t (θ, 0) - a • metricRicci (shrinkingCylinderMetric t ht) (θ, 0)))

/-- **The compactness input of the kernel rigidity.** Normalized kernel elements marked by
spatial necks on the inner levels have, along a subsequence and in the coordinates of the
necks, a smooth symmetric height-invariant limit solving the Lichnerowicz heat equation on the
shrinking cylinder, with an early bound depending only on the sublevel constant, and the
norms of the Ricci-subtracted tensors converge uniformly on the unit slab of the marked time
slice. The scale factors `L n` relate the Ricci coefficients on the soliton and on the
cylinder. This is a statement to be proved, not an assumption on the soliton. -/
def NeckTensorCylinderLimit (g : SmoothRiemannianMetric (model 3) M)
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
      ∃ (σ : ℕ → ℕ) (L : ℕ → ℝ) (A : ℝ → CylinderTwoTensor), StrictMono σ ∧
        CylinderJointSmooth A ∧
        (∀ s, ∀ hs : s ∈ Ioo (0:ℝ) 1,
          HeightInvariant (A s) ∧ SymmetricSlice (A s) ∧ CylinderHeatAt A s hs.2) ∧
        (∀ s, ∀ hs : s ∈ Ioo (0:ℝ) (1/2), ∀ x : SpatialNeckCylinder,
          Real.sqrt (normSq0S (shrinkingCylinderMetric s (by linarith [hs.2])) x 2 (A s x)) ≤
            K₀/(1-s)) ∧
        ∀ a : ℝ, ∃ v : ℕ → SpatialNeckCylinder → ℝ,
          (∀ n (x : spatialNeckBuffer (δ (σ n))),
            metricTensorNorm g (H (σ n) - (L n*a) • metricRicci g) ((W (σ n)).embedding x) =
              v n x.val) ∧
          TendstoUniformlyOn v
            (fun y => cylinderSliceError A (1-τ) (by linarith [hτ.1]) a y.1) atTop
            (univ ×ˢ Icc (-1:ℝ) 1)

omit [SigmaCompactSpace M] in
/-- The slice error is continuous on the cylinder. -/
theorem cylinderSliceError_continuous (A : ℝ → CylinderTwoTensor) (t : ℝ) (ht : t < 1)
    (a : ℝ) : Continuous (fun y : SpatialNeckCylinder => cylinderSliceError A t ht a y.1) := by
  let γ := shrinkingCylinderMetric t ht
  let Tf : CylinderTwoTensor := A t - a • metricRicci γ
  have hc : Continuous (fun x : SpatialNeckCylinder => normSq0S γ x 2 (Tf x)) :=
    (normSq0S_smooth γ Tf).continuous
  have hp : Continuous (fun y : SpatialNeckCylinder => ((y.1, (0:ℝ)) : SpatialNeckCylinder)) :=
    continuous_fst.prodMk continuous_const
  exact Real.continuous_sqrt.comp (hc.comp hp)

/-- **Rigidity of the decaying kernel from the neck limit.** If the compactness statement
holds, every element of the decaying symmetric kernel of `T` with exponent `1/32` is a
multiple of the Ricci tensor. -/
theorem steady_decaying_kernel_rigidity_of_neck_limit (h : SteadyNoncollapsed3 g f κ) (p : M)
    (hu : ∀ x, 1 ≤ shiftedPotential f p x) (hlim : NeckTensorCylinderLimit g f p)
    (A : T2) (hA : A ∈ decayingSymmetricTensorKernel g f (shiftedPotential f p) (1/32:ℝ)) :
    ∃ a : ℝ, A = a • metricRicci g := by
  by_contra hn
  obtain ⟨B, hB, hneck⟩ := steady_nonricci_tensor_neck_obstruction h p hu
  obtain ⟨K₀, hK₀, hl⟩ := hlim B hB
  obtain ⟨N, hN, hcyl⟩ := cylinderTensor_early_to_late_ricci_bound
  have hNK : 0 ≤ N*K₀ := mul_nonneg hN.le hK₀
  have hK : 0 ≤ N*K₀ + 2*K₀ + 1 := by positivity
  obtain ⟨τ, hτ, r, q, H, δ, mark, W, hr, hδ, hH, hs⟩ :=
    hneck (ε := 1/32) (by norm_num) (by norm_num) A hA hn (N*K₀ + 2*K₀ + 1) hK
  obtain ⟨σ, L, Alim, hσ, hsm, hprop, hearly, hconv⟩ := hl τ hτ r q H δ mark W hr hδ hH
  -- one Ricci coefficient on the marked slice of the limit
  have hbound : ∃ a : ℝ, ∀ θ : SpatialNeckSphere,
      cylinderSliceError Alim (1-τ) (by linarith [hτ.1]) a θ ≤ N*K₀ + 2*K₀ := by
    by_cases hcase : τ ≤ 1/2
    · obtain ⟨afun, ha⟩ := hcyl Alim hsm hprop hK₀ hearly
      have ht : (1-τ) ∈ Ico (1/2:ℝ) 1 := ⟨by linarith, by linarith [hτ.1]⟩
      refine ⟨afun (1-τ), fun θ => ?_⟩
      have hb := ha (1-τ) ht (θ, 0)
      unfold cylinderSliceError
      linarith
    · rw [not_le] at hcase
      have hsI : (1-τ) ∈ Ioo (0:ℝ) (1/2) := ⟨by linarith [hτ.2], by linarith⟩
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
    (cylinderSliceError_continuous Alim (1-τ) (by linarith [hτ.1]) a) (N*K₀ + 2*K₀ + 1) hbad hconvv
  have hle : N*K₀ + 2*K₀ + 1 ≤ N*K₀ + 2*K₀ := le_trans hθ (ha θ)
  linarith

/-- With the compactness statement the decaying kernel is exactly the line of the Ricci
tensor. -/
theorem steady_decaying_kernel_eq_ricci_span_of_neck_limit (h : SteadyNoncollapsed3 g f κ)
    (p : M) (hu : ∀ x, 1 ≤ shiftedPotential f p x) (hlim : NeckTensorCylinderLimit g f p) :
    decayingSymmetricTensorKernel g f (shiftedPotential f p) (1/32:ℝ) =
      Submodule.span ℝ {metricRicci g} := by
  apply le_antisymm
  · intro A hA
    obtain ⟨a, ha⟩ := steady_decaying_kernel_rigidity_of_neck_limit h p hu hlim A hA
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

/-- **Exact Killing fields from the neck limit.** With the compactness statement, every smooth
field whose drift decays like `u^(-9/16)` and whose Lie derivative tensor decays like
`u^(-1/32)` is corrected to an exact Killing field: the only remaining input of the corrected
rotation is the compactness of the normalized kernel elements in the neck coordinates. -/
theorem steady_corrected_rotation_isKilling_of_neck_limit
    {g : SmoothRiemannianMetric (model 3) M} {f : C^∞⟮model 3, M; ℝ⟯} {κ : ℝ}
    (h : SteadyNoncollapsed3 g f κ) :
    ∃ p : M, (∀ x : M, 1 ≤ shiftedPotential f p x) ∧
      (NeckTensorCylinderLimit g f p →
        ∀ (U : SmoothVectorField M) (B : ℝ), 0 ≤ B →
          (∀ x : M, Real.sqrt (g.inner x (vectorDrift g f U x) (vectorDrift g f U x)) ≤
            B * (shiftedPotential f p x) ^ (-(9 / 16 : ℝ))) →
          TensorPowerDecay g (shiftedPotential f p) (1 / 32) (metricLieTensor g U) →
          ∃ (V : SmoothVectorField M) (K a : ℝ),
            (∀ x : M, metricFieldNorm g V x ≤ K * (shiftedPotential f p x) ^ (15 / 32 : ℝ)) ∧
            correctedRotation g f U V a ∈ killingFields g) := by
  obtain ⟨p, hu, hcorrect⟩ := steady_corrected_rotation_isKilling_of_kernel_rigidity h
  exact ⟨p, hu, fun hlim => hcorrect (fun A hA =>
    steady_decaying_kernel_rigidity_of_neck_limit h p hu hlim A hA)⟩

end BryantVerification.VectorTransport
