import BryantVerification.CoordinateGeodesicContinuation
import BryantVerification.CoordinateGeodesicLocal
import BryantVerification.RadialLocalVelocityBounds

/-! # Endpoint continuation using only local chart-metric regularity -/

namespace BryantVerification

open Set Filter Metric
open scoped Topology ContDiff

set_option backward.isDefEq.respectTransparency false

variable {N : ℕ}

theorem matrixMetricForm_joint_continuousAt
    {g : (Fin N → ℝ) → Matrix (Fin N) (Fin N) ℝ} {p : Fin N → ℝ}
    (hg : ∀ i j, ContinuousAt (fun x => g x i j) p) (v : Fin N → ℝ) :
    ContinuousAt (fun z : (Fin N → ℝ) × (Fin N → ℝ) => matrixMetricForm g z.1 z.2 z.2)
      (p, v) := by
  simp only [matrixMetricForm_apply, tensorEvaluation, ContinuousAt]
  apply tendsto_finsetSum
  intro i _
  apply tendsto_finsetSum
  intro j _
  change ContinuousAt (fun z : (Fin N → ℝ) × (Fin N → ℝ) =>
    g z.1 i j * z.2 i * z.2 j) (p, v)
  have h₁ : ContinuousAt (fun z : (Fin N → ℝ) × (Fin N → ℝ) => g z.1 i j) (p, v) :=
    ContinuousAt.comp (f := (Prod.fst : (Fin N → ℝ) × (Fin N → ℝ) → (Fin N → ℝ)))
      (g := fun x => g x i j) (hg i j) continuousAt_fst
  have h₂ : ContinuousAt (fun z : (Fin N → ℝ) × (Fin N → ℝ) => z.2 i) (p, v) :=
    (continuous_apply i).continuousAt.comp continuousAt_snd
  have h₃ : ContinuousAt (fun z : (Fin N → ℝ) × (Fin N → ℝ) => z.2 j) (p, v) :=
    (continuous_apply j).continuousAt.comp continuousAt_snd
  exact (h₁.mul h₂).mul h₃

theorem coordinate_geodesic_velocity_has_limit_local [Nonempty (Fin N)]
    {g gi : (Fin N → ℝ) → Matrix (Fin N) (Fin N) ℝ}
    {γ velocity : ℝ → (Fin N → ℝ)} {p : Fin N → ℝ} {a T : ℝ}
    (hg : ∀ i j, ContDiffAt ℝ ∞ (fun x => g x i j) p)
    (hgi : ∀ i j, ContDiffAt ℝ ∞ (fun x => gi x i j) p)
    (hsym : ∀ y i j, g y i j = g y j i)
    (hgisym : ∀ t ∈ Ioo a T, ∀ i j, gi (γ t) i j = gi (γ t) j i)
    (hinv : ∀ t ∈ Ioo a T, ∀ i j,
      ∑ k, gi (γ t) i k * g (γ t) j k = if i = j then 1 else 0)
    (hdg : ∀ t ∈ Ioo a T, ∀ i j, DifferentiableAt ℝ (fun x => g x i j) (γ t))
    (ha : a < T)
    (hpos : ∀ v : Fin N → ℝ, v ≠ 0 → 0 < tensorEvaluation (g p) v v)
    (hlimit : Tendsto γ (𝓝[<] T) (𝓝 p))
    (hγ : ∀ t ∈ Ioo a T, HasDerivAt γ (velocity t) t)
    (hv : ∀ t ∈ Ioo a T,
      HasDerivAt velocity (geodesicAcceleration g gi (γ t) (velocity t)) t) :
    ∃ vT : Fin N → ℝ, Tendsto velocity (𝓝[<] T) (𝓝 vT) := by
  let t₀ := (a + T) / 2
  have ht₀ : t₀ ∈ Ioo a T := by constructor <;> dsimp [t₀] <;> linarith
  have henergy : ∀ᶠ t in 𝓝[<] T,
      matrixMetricForm g (γ t) (velocity t) (velocity t) =
        tensorEvaluation (g (γ t₀)) (velocity t₀) (velocity t₀) := by
    filter_upwards [Ioo_mem_nhdsLT ha] with t ht
    rw [matrixMetricForm_apply]
    exact coordinate_geodesic_energy_constant hsym hgisym hinv hdg hγ hv ht ht₀
  obtain ⟨R, hR, hbound⟩ := GlobalRadialChart.eventually_velocity_bounded_of_energy
    (G := matrixMetricForm g) (matrixMetricForm_joint_continuousAt (fun i j => (hg i j).continuousAt))
    (by simpa only [matrixMetricForm_apply] using hpos) hlimit henergy
  have hA : ∀ v : Fin N → ℝ, ContinuousAt
      (fun z : (Fin N → ℝ) × (Fin N → ℝ) => geodesicAcceleration g gi z.1 z.2) (p, v) :=
    fun v => (geodesicSpray_contDiffAt hg hgi v).continuousAt.snd
  obtain ⟨C, hacc⟩ := GlobalRadialChart.continuous_acceleration_locally_bounded hA hR.le
  apply exists_left_limit_of_eventually_bounded_derivative (C := C)
  filter_upwards [Ioo_mem_nhdsLT ha, hlimit.eventually hacc, hbound] with t ht hb hvt
  exact ⟨hv t ht, hb (velocity t) (by simpa using hvt)⟩

theorem coordinate_geodesic_extends_past_position_limit_local [Nonempty (Fin N)]
    {g gi : (Fin N → ℝ) → Matrix (Fin N) (Fin N) ℝ}
    {γ velocity : ℝ → (Fin N → ℝ)} {p : Fin N → ℝ} {a T : ℝ}
    (hg : ∀ i j, ContDiffAt ℝ ∞ (fun x => g x i j) p)
    (hgi : ∀ i j, ContDiffAt ℝ ∞ (fun x => gi x i j) p)
    (hsym : ∀ y i j, g y i j = g y j i)
    (hgisym : ∀ t ∈ Ioo a T, ∀ i j, gi (γ t) i j = gi (γ t) j i)
    (hinv : ∀ t ∈ Ioo a T, ∀ i j,
      ∑ k, gi (γ t) i k * g (γ t) j k = if i = j then 1 else 0)
    (hdg : ∀ t ∈ Ioo a T, ∀ i j, DifferentiableAt ℝ (fun x => g x i j) (γ t))
    (ha : a < T)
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
  obtain ⟨vT, hvLimit⟩ := coordinate_geodesic_velocity_has_limit_local
    hg hgi hsym hgisym hinv hdg ha hpos hlimit hγ hv
  have hphase : Tendsto (fun t => (γ t, velocity t)) (𝓝[<] T) (𝓝 (p, vT)) :=
    hlimit.prodMk_nhds hvLimit
  have hs : ContDiffAt ℝ 1 (geodesicSpray g gi) (p, vT) :=
    (geodesicSpray_contDiffAt hg hgi vT).of_le (by simp)
  have hsol : ∀ t ∈ Ioo a T,
      HasDerivAt (fun s => (γ s, velocity s)) (geodesicSpray g gi (γ t, velocity t)) t :=
    fun t ht => (hγ t ht).prodMk (hv t ht)
  obtain ⟨Φ, ε, hε, heq, hΦT, hΦ⟩ := ode_extends_past_left_limit hs ha hphase hsol
  refine ⟨fun t => (Φ t).1, fun t => (Φ t).2, vT, ε, hε,
    fun t ht => congrArg Prod.fst (heq ht), fun t ht => congrArg Prod.snd (heq ht),
    congrArg Prod.fst hΦT, congrArg Prod.snd hΦT, hvLimit, ?_⟩
  exact fun t ht => ⟨(hΦ t ht).fst, (hΦ t ht).snd⟩

end BryantVerification
