import BryantSymmetry.SolitonTensorChartLimit
import BryantSymmetry.SolitonTensorGlobalLimit
import BryantSymmetry.SolitonTensorRecenter
import DifferentialGeometry.Analysis.Calculus.MapConvergence.Composition

/-!
## A smooth limit for the sequence in `SolitonTensorParabolicSequence`

Fix 0 < τ < 1. Let u be the shifted potential, C = R + |∇f|², Lₙ = rₙ/C, t₀ = 1−τ,
and let Φ be the flow of ∇f with the project's sign convention. For the representatives
Hₙ from Part 22, set Gₙ(t) = Lₙ⁻¹ Φ_{Lₙ(t−t₀)}*g and Pₙ(t) = Lₙ⁻¹ Φ_{Lₙ(t−t₀)}*Hₙ.
We give the analytic argument for these tensors below. The formal theorems state their
input estimates explicitly.

**Choice of charts.** Write Bₙ = Φ_{−Lₙt₀}, pₙ = Bₙ(qₙ), and ρₙ = u(pₙ).
At t=0 the potential clock estimate gives |ρₙ−rₙ| ≤ 2b/(Cτ), where R ≤ b/u.
Hence ρₙ/rₙ → 1 and pₙ escapes to infinity. For the metric Cg, Hamilton's constant
equals one and the potential generates the flow Φ_{s/C}. Apply Proposition 2.5 in
S. Brendle, *Rotational symmetry of self-similar solutions to the Ricci flow*, to
(Cg,pₙ) at radii ρₙ. The proposition gives the same time-independent embeddings ψₙ
for convergence of the metrics and the normalized gradients.
https://arxiv.org/pdf/1202.1264#page=6

Set ĝₙ(s) = (C/ρₙ) Φ_{(ρₙ/C)s}*g. In the charts ιₙ = Bₙ⁻¹ ∘ ψₙ we have
ιₙ*Gₙ(t) = (ρₙ/rₙ) ψₙ*ĝₙ((rₙ/ρₙ)t). The limit for 0<t<1 is therefore
γ(t) = 2(1−t)g_{S²} + dz². The rescaled field √(Lₙ/C)∇f converges to a unit axial
field because √ρₙ ∇_{Cg}f = (√ρₙ/C)∇_g f. Orient z so this field converges to ∂z.
The flow of ∇f preserves ∇f.

**Tensor compactness.** Take two coordinate parabolic cylinders in 0<t<1 with the
closure of the first compactly contained in the second. Every compact subset of the
spatial slice of the second cylinder lies, together with the base point, in a larger
connected, relatively compact region. At t₀, metric convergence gives a common bound D
on the distances to the base point in Gₙ(t₀) = g/Lₙ. A finite cover by coordinate balls
and paths suffices. The estimate from Part 22 gives |ιₙ*Pₙ(t)| ≤ K/(1−t) on the second
cylinder. In time-independent charts the components vₙ solve the linear system
∂ₜvₙ = aₙⁱʲ ∂ᵢ∂ⱼvₙ + bₙⁱ ∂ᵢvₙ + cₙvₙ. The inverse metric gives the same principal
matrix for each component. The coefficients bₙⁱ and cₙ act on the space of bilinear
forms. On the outer cylinder all coefficients and their derivatives are uniformly
bounded and the system is uniformly elliptic. The interior Lᵖ estimate bounds the
W^{2,1}_p norm on a smaller cylinder by the Lᵖ norm of the solution. Apply the scalar
estimate to each component and absorb bₙⁱ ∂ᵢvₙ by interpolation on nested cylinders.
For p>3+2, parabolic embedding gives Hölder bounds for the first spatial derivatives.
The interior Schauder estimate gives C^{2+α,1+α/2} bounds for every 0<α<1−5/p.
After spatial differentiation, the terms involving derivatives of the coefficients
have order already controlled. Iteration on nested cylinders bounds all spatial
derivatives. The equation and its derivatives then bound all mixed derivatives.
Each fixed order requires only finitely many nested cylinders.

Take a single diagonal subsequence over a countable relatively compact cover of
space-time and over all derivative orders. On overlaps the limits obey the same
covariant tensor transformation law and glue to a smooth h∞. Passing to the equation
requires one time derivative and two spatial derivatives. Convergence of the metrics
and their inverses also passes the norm bound to the limit. Thus h∞ is symmetric,
∂ₜh∞ = Δ_{L,γ(t)} h∞, and |h∞(t)|_{γ(t)} ≤ K/(1−t) on all of S²×ℝ for every 0<t<1.

**Axial translations.** For each fixed z there is an exact identity
Φ_{√(Lₙ/C) z}*Pₙ(t) = Pₙ(t + z/√rₙ). In the same charts the flow maps on the left
converge locally in C¹ to T_z(y,w) = (y,w+z). This follows from convergence of the
fields and the variational equation for the flow differential on a compact set
containing the entire limiting orbit segment. On the right the time shift tends to
zero. Both sides converge on compact sets, including both slots of the bilinear form.
Hence T_z*h∞(t) = h∞(t) for all z and t. To apply the gluing formula, straighten the
orbits by setting jₙ(y,z) = Φ_{√(Lₙ/C)z}(ιₙ(y,0)). In the original charts, jₙ
converges to the identity in C∞ on compact sets. The flow Φ transports the
differential of jₙ at (y,0) to its differential at (y,z). This defines V in
`parabolicSolitonTensor_glue_invariant`. On the central slice, convergence is uniform
in time on every closed interior interval by the extracted C∞ convergence.
The subsequence was chosen before fixing z. At t=1/8 the bound is 8K/7. This
extraction requires neither nonvanishing of the limit nor passage of a minimax
lower bound to the limit.
-/

noncomputable section
set_option autoImplicit false
set_option maxHeartbeats 2200000
open Set Filter
open scoped Topology ContDiff
namespace BryantVerification.CylinderTensor
open DifferentialGeometry.CheegerGromovCompactness BryantVerification.CylinderGradient

variable {X F : Type*} [NormedAddCommGroup X] [NormedSpace ℝ X]
  [NormedAddCommGroup F] [NormedSpace ℝ F]

/-- A scalar component of a linear equation of spacetime order at most two is
a linear functional of these three entries. The first derivative contains the
time derivative and the second contains the spatial Hessian. -/
abbrev TensorHeatChartJet (X F : Type*) [NormedAddCommGroup X] [NormedSpace ℝ X]
    [NormedAddCommGroup F] [NormedSpace ℝ F] :=
  F × (X [×1]→L[ℝ] F) × (X [×2]→L[ℝ] F)

def tensorHeatChartJet (f : X → F) (x : X) : TensorHeatChartJet X F :=
  (f x, iteratedFDeriv ℝ 1 f x, iteratedFDeriv ℝ 2 f x)

theorem tensorChart_limit_equation {U : Set X} (ho : IsOpen U)
    {f : ℕ → X → F} {a : X → F} (hs : ∀ n, ContDiffOn ℝ ∞ (f n) U)
    (ha : ContDiffOn ℝ ∞ a U) (hc : MapCInfConvergenceOnCompacts U f a)
    {x : X} (hx : x ∈ U)
    {P : ℕ → TensorHeatChartJet X F →L[ℝ] ℝ} {p : TensorHeatChartJet X F →L[ℝ] ℝ}
    (hp : Tendsto P atTop (𝓝 p)) (he : ∀ᶠ n in atTop, P n (tensorHeatChartJet (f n) x) = 0) :
    p (tensorHeatChartJet a x) = 0 := by
  have hjet (k : ℕ) : Tendsto (fun n => iteratedFDeriv ℝ k (f n) x) atTop (𝓝 (iteratedFDeriv ℝ k a x)) :=
    (hc.tendstoUniformlyOn_iteratedFDeriv ho (isCompact_singleton (x := x))
      (singleton_subset_iff.mpr hx) hs ha k).tendsto_at (mem_singleton x)
  have h := (tendsto_of_cInf hc hx).prodMk_nhds ((hjet 1).prodMk_nhds (hjet 2))
  exact tendsto_nhds_unique (linear_eval_tendsto hp h) (tendsto_const_nhds.congr' (he.mono fun _ hn => hn.symm))

variable {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E] [FiniteDimensional ℝ E]
local notation "Form" => E →L[ℝ] E →L[ℝ] ℝ

/-- Compactness and axial invariance in the same spacetime chart windows. The
input consists of finite-index estimates and converging
coordinate transport, without assuming a candidate tensor or a subsequence. -/
theorem tensorChart_exists_invariant_smooth_limit (U : ℕ → Set (ℝ × E)) (ho : ∀ j, IsOpen (U j))
    (A : ℕ → ℕ → ℝ × E → Form) (axis : E) {L : ℕ → ℝ} (hL : Tendsto L atTop atTop)
    (hs : ∀ j n, ContDiffOn ℝ ∞ (A j n) (U j))
    (hb : ∀ j k, ∀ K : Set (ℝ × E), IsCompact K → K ⊆ U j →
      ∃ B : ℝ, ∀ᶠ n in atTop, ∀ x ∈ K, ‖iteratedFDeriv ℝ k (A j n) x‖ ≤ B)
    (hsym : ∀ j q, q ∈ U j → ∀ v w, ∀ᶠ n in atTop, A j n q v w = A j n q w v)
    (hflow : ∀ j t x s, (t,x) ∈ U j → (t,x+s • axis) ∈ U j →
      ∃ (y : ℕ → E) (D : ℕ → E →L[ℝ] E), Tendsto y atTop (𝓝 (x+s • axis)) ∧
        (∀ v, Tendsto (fun n => D n v) atTop (𝓝 v)) ∧
        ∀ᶠ n in atTop, ∀ v w, A j n (t,y n) (D n v) (D n w) =
          A j n (t+s/Real.sqrt (L n),x) v w) :
    ∃ (σ : ℕ → ℕ) (a : ℕ → ℝ × E → Form), StrictMono σ ∧ ∀ j,
      ContDiffOn ℝ ∞ (a j) (U j) ∧ MapCInfConvergenceOnCompacts (U j) (fun n => A j (σ n)) (a j) ∧
      (∀ q ∈ U j, ∀ v w, a j q v w = a j q w v) ∧
      (∀ (t : ℝ) (x : E) (s : ℝ), (t,x) ∈ U j → (t,x+s • axis) ∈ U j → a j (t,x+s • axis) = a j (t,x)) := by
  obtain ⟨σ,a,hσ,hc⟩ := tensorChart_smooth_subsequence U ho A hs hb
  refine ⟨σ,a,hσ,fun j => ⟨(hc j).1,(hc j).2,?_,?_⟩⟩
  · intro q hq v w
    have he (v w : E) := linear_eval_tendsto
      (linear_eval_tendsto (tendsto_of_cInf (hc j).2 hq) (tendsto_const_nhds (x := v)))
      (tendsto_const_nhds (x := w))
    exact tendsto_nhds_unique ((he v w).congr' (hσ.tendsto_atTop (hsym j q hq v w))) (he w v)
  · intro t x s hx hy
    obtain ⟨y,D,hy',hD,he⟩ := hflow j t x s hx hy
    exact tensorChart_translation_limit (ho j) (hc j).2 (hc j).1.continuousOn hx hy
      (hL.comp hσ.tendsto_atTop) s (hy'.comp hσ.tendsto_atTop)
      (fun v => (hD v).comp hσ.tendsto_atTop) (hσ.tendsto_atTop he)

end BryantVerification.CylinderTensor
