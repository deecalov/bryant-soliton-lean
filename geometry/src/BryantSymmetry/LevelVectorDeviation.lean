import BryantSymmetry.WholeLevelLimitTransfer
import BryantSymmetry.NormalizedFieldBounds

noncomputable section
open Bundle Manifold Set Filter
open scoped Manifold ContDiff Topology
namespace BryantVerification.Killing
open DifferentialGeometry DifferentialGeometry.Geometry
open BryantVerification.UpstreamAdapter BryantVerification.Symmetry

set_option backward.isDefEq.respectTransparency false
variable {M : Type*} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M]
  (g : SmoothRiemannianMetric (model 3) M) (f : C^∞⟮model 3,M;ℝ⟯)

/-- The genuine uniform deviation on the whole potential level, modulo one
constant multiple of the potential gradient. -/
def levelVectorDeviation (V : SmoothVectorField M) (s : ℝ) : ℝ :=
  sInf {A : ℝ | 0≤A ∧ ∃ ell : ℝ, ∀ x : M, paperPotential f x=s →
    metricFieldNorm g (V-ell • potentialGradientSection g f) x≤A}

omit [T2Space M] in
theorem levelVectorDeviation_le_of_bound (V : SmoothVectorField M) {s A ell : ℝ}
    (hA : 0≤A) (hbound : ∀ x : M, paperPotential f x=s →
      metricFieldNorm g (V-ell • potentialGradientSection g f) x≤A) :
    levelVectorDeviation g f V s≤A := by
  apply csInf_le (show BddBelow {A : ℝ | 0≤A ∧ ∃ ell : ℝ, ∀ x : M,
    paperPotential f x=s → metricFieldNorm g (V-ell • potentialGradientSection g f) x≤A}
      from ⟨0,fun _ h => h.1⟩)
  exact ⟨hA,ell,hbound⟩

variable [SigmaCompactSpace M] {g f} {kappa : ℝ}
open DifferentialGeometry.PDE.RicciFlow.Perelman.KappaSolutions
attribute [local instance] r17ThreeCharted r17Three_isManifold r17ThreeTangentT2

/-- A uniform limit of the actual normalized vector errors bounds the infimum
on every point of the original level. Compactness of these errors is an explicit
hypothesis here, to be supplied by a separate analytic theorem. -/
theorem steady_levelVectorDeviation_of_uniform_neck_limit
    (h : SteadyNoncollapsed3 g f kappa)
    (ε : ℕ → ℝ) (p : ℕ → M) (mark : ℕ → SpatialNeckSphere)
    (W : ∀ m, SpatialNeckWitness (r17ThreeMetric g) (mark m) (p m) (ε m))
    (hε : Tendsto ε atTop (𝓝 0))
    (hp : Tendsto (fun m => paperPotential f (p m)) atTop atTop)
    (V : ℕ → SmoothVectorField M) (d ell : ℕ → ℝ) (hd : ∀ m, 0<d m)
    (v : ℕ → SpatialNeckCylinder → ℝ)
    (heval : ∀ m x, metricFieldNorm g (V m-ell m • potentialGradientSection g f)
      ((W m).embedding x)/d m=v m x.val)
    (vLim : SpatialNeckCylinder → ℝ) (hvLim : Continuous vLim) {B : ℝ} (hB : 0≤B)
    (hzero : ∀ x, vLim (x,0)≤B)
    (hconv : TendstoUniformlyOn v vLim atTop (univ ×ˢ Icc (-1:ℝ) 1)) :
    ∀ δ : ℝ, 0<δ → ∀ᶠ m in atTop,
      levelVectorDeviation g f (V m) (paperPotential f (p m))/d m≤B+δ := by
  intro δ hδ
  have hh := steady_whole_level_bound_of_uniform_neck_limit h ε p mark W hε hp
    (fun m q => metricFieldNorm g (V m-ell m • potentialGradientSection g f) q/d m)
    v heval vLim hvLim hzero hconv δ hδ
  filter_upwards [hh] with m hm
  apply (div_le_iff₀ (hd m)).mpr
  apply levelVectorDeviation_le_of_bound g f (V m) (ell := ell m)
    (mul_nonneg (by linarith) (hd m).le)
  intro x hx
  exact (div_le_iff₀ (hd m)).mp (hm x hx)

end BryantVerification.Killing
