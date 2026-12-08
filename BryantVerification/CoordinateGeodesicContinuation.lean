import BryantVerification.RadialODEContinuation
import BryantVerification.CoordinateGeodesicLimit

/-! # A coordinate geodesic extends through a finite position endpoint

Only the position limit is supplied. Positivity and continuity of the metric
give the velocity limit, and local ODE uniqueness gives an actual extension
of both original functions across the endpoint.
-/

namespace BryantVerification

open Set Filter
open scoped Topology ContDiff

variable {N : ℕ} [Nonempty (Fin N)]

theorem coordinate_geodesic_extends_past_position_limit
    {g gi : (Fin N → ℝ) → Matrix (Fin N) (Fin N) ℝ}
    (hg : ∀ i j, ContDiff ℝ ∞ (fun x => g x i j))
    (hgi : ∀ i j, ContDiff ℝ ∞ (fun x => gi x i j))
    (hsym : ∀ y i j, g y i j = g y j i)
    (hgisym : ∀ y i j, gi y i j = gi y j i)
    (hinv : ∀ y i j, ∑ k, gi y i k * g y j k = if i = j then 1 else 0)
    {γ velocity : ℝ → (Fin N → ℝ)} {p : Fin N → ℝ} {a T : ℝ} (ha : a < T)
    (hpos : ∀ v : Fin N → ℝ, v ≠ 0 → 0 < tensorEvaluation (g p) v v)
    (hlimit : Tendsto γ (𝓝[<] T) (𝓝 p))
    (hγ : ∀ t ∈ Ioo a T, HasDerivAt γ (velocity t) t)
    (hv : ∀ t ∈ Ioo a T,
      HasDerivAt velocity (geodesicAcceleration g gi (γ t) (velocity t)) t) :
    ∃ γext velocityExt : ℝ → (Fin N → ℝ), ∃ vT : Fin N → ℝ, ∃ ε > (0 : ℝ),
      EqOn γ γext (Ioo a T) ∧ EqOn velocity velocityExt (Ioo a T) ∧
      γext T = p ∧ velocityExt T = vT ∧ Tendsto velocity (𝓝[<] T) (𝓝 vT) ∧
      ∀ t ∈ Ioo a (T + ε), HasDerivAt γext (velocityExt t) t ∧
        HasDerivAt velocityExt (geodesicAcceleration g gi (γext t) (velocityExt t)) t := by
  obtain ⟨vT, hvLimit⟩ := coordinate_geodesic_velocity_has_limit
    hg hgi hsym hgisym hinv ha hpos hlimit hγ hv
  have hphase : Tendsto (fun t => (γ t, velocity t)) (𝓝[<] T) (𝓝 (p, vT)) :=
    hlimit.prodMk_nhds hvLimit
  have hs : ContDiffAt ℝ 1 (geodesicSpray g gi) (p, vT) :=
    (geodesicSpray_contDiff hg hgi).contDiffAt.of_le (by simp)
  have hsol : ∀ t ∈ Ioo a T,
      HasDerivAt (fun s => (γ s, velocity s)) (geodesicSpray g gi (γ t, velocity t)) t :=
    fun t ht => (hγ t ht).prodMk (hv t ht)
  obtain ⟨Φ, ε, hε, heq, hΦT, hΦ⟩ := ode_extends_past_left_limit hs ha hphase hsol
  refine ⟨fun t => (Φ t).1, fun t => (Φ t).2, vT, ε, hε,
    fun t ht => congrArg Prod.fst (heq ht), fun t ht => congrArg Prod.snd (heq ht),
    congrArg Prod.fst hΦT, congrArg Prod.snd hΦT, hvLimit, ?_⟩
  exact fun t ht => ⟨(hΦ t ht).fst, (hΦ t ht).snd⟩

end BryantVerification
