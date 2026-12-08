import BryantSymmetry.SolitonLiftDerivativeBound
import BryantSymmetry.SolitonLevelFamilyBounds
import BryantSymmetry.SolitonLevelCurvature
import BryantSymmetry.SolitonLevelAssembly

/-!
# The approximate rotation fields from the roundness estimate alone

The level data of Section 3 of [Brendle, arXiv 1202.1264](https://arxiv.org/abs/1202.1264)
(the vector fields `U_1, U_2, U_3` of Proposition 3.2 with their estimates) on a
noncollapsed steady soliton, with the roundness estimate `LevelGap` of Lemma 2.10 as the only
analytic hypothesis: for a compact simply connected regular level above a cut-off where
`|∇F|² ≥ c₀ > 0`, a complete transport field and a proper potential,

  `LevelRotationFields g f p`  (`levelRotationFields_of_levelGap`).

The assembly of Part 77 is repeated with its three hypotheses discharged: the bounds of the
rescaled level metrics (Part 86), the convergence of their curvature to one (Part 78), and the
derivative bound `|∇(L_U g)| ≤ C u^(-9/16)` of the lifted Killing fields
(`steady_lift_derivative_bound`), which needs the Killing fields of the limit metric and is
therefore proved inside the assembly.
-/

set_option autoImplicit false
noncomputable section
open Bundle Manifold Set Filter
open scoped Manifold ContDiff Topology BigOperators
set_option backward.isDefEq.respectTransparency false
set_option maxHeartbeats 1600000

namespace BryantVerification.LevelLift
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Operator
open DifferentialGeometry.Geometry.Curvature DifferentialGeometry.Geometry.Connection
open DifferentialGeometry.Analysis.ODE DifferentialGeometry.Topology.Morse
open DifferentialGeometry.PDE.DeTurck DifferentialGeometry.PDE.RicciFlow.Pullback
open DifferentialGeometry.PDE.RicciFlow
open DifferentialGeometry.CheegerGromovCompactness DifferentialGeometry.Tensor0SBundle
open DifferentialGeometry.Tensor.RSTensor DifferentialGeometry.Geometry.Tensor
open BryantVerification.UpstreamAdapter BryantVerification.Symmetry BryantVerification.Killing
open BryantVerification.Roundness BryantVerification.LevelGeometry BryantVerification.MetricLimit
open BryantVerification.TensorPullback
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace

variable {M : Type*} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M]
  {g : SmoothRiemannianMetric (model 3) M} {f : C^∞⟮model 3, M; ℝ⟯}

/-- **`LevelRotationFields` from `LevelGap`.**  On a noncollapsed steady soliton with Hamilton's
identity and the roundness estimate of Lemma 2.10, for a compact simply connected regular level
above a cut-off where `|∇F|² ≥ c₀ > 0`, a complete transport field and a proper potential, the
approximate rotation fields of Proposition 3.2 exist. -/
theorem levelRotationFields_of_levelGap [SigmaCompactSpace M] {kappa : ℝ}
    (h : SteadyNoncollapsed3 g f kappa) {C : ℝ} (hCpos : 0 < C)
    (hC : ∀ x : M, metricScalarAt g x +
      g.inner x (gradFun g (paperPotential f) x) (gradFun g (paperPotential f) x) = C)
    {p : M}
    (hcrit : ∀ q : M, mfderiv (model 3) 𝓘(ℝ, ℝ) (paperPotential f : M → ℝ) q = 0 → q = p)
    (hgap : LevelGap g f C p hcrit)
    {a₀ a₁ r : ℝ} (hp : paperPotential f p < a₀) (h01 : a₀ < a₁) (har : a₁ < r)
    (hc : ∀ x : M, ∃ γ : ℝ → M, γ 0 = x ∧
      IsMIntegralCurve γ (fun y : M ↦ transportSection (g := g) hcrit hp h01 y))
    (hreg : ∀ x : M, paperPotential f x = r →
      ¬ IsCriticalPointAt (model 3) (paperPotential f) x)
    (hproper : IsProperMap (paperPotential f : M → ℝ))
    [CompactSpace (LevelSetSpace (paperPotential f) r)]
    [SimplyConnectedSpace (LevelSetSpace (paperPotential f) r)]
    [Nonempty (LevelSetSpace (paperPotential f) r)]
    {c₀ : ℝ} (hc₀ : 0 < c₀)
    (hlow : ∀ x : M, a₁ ≤ paperPotential f x → c₀ ≤ normGradSqFun g (paperPotential f) x) :
    LevelRotationFields g f p := by
  let := manifoldLevelSetChartedSpace (model 3) (paperPotential f) r
    (paperPotential f).contMDiff hreg
  let := manifoldLevelSetIsManifold (model 3) (paperPotential f) r
    (paperPotential f).contMDiff hreg
  -- the bounds of the rescaled level metrics
  obtain ⟨S, hS1, hfam⟩ := levelFamily_bounds_of_gap h hCpos hC hcrit hgap hp h01 har hc hreg
    (div_pos two_pos hCpos) hc₀ hlow
  have hS0 : 0 < S := by linarith
  have hκ : 1 ≤ r + S + (1 - paperPotential f p) := by linarith
  have hbdd := fun gRef => (hfam S le_rfl gRef).1
  have hlowγ := fun gRef => (hfam S le_rfl gRef).2.1
  have htail := fun gRef => (hfam S le_rfl gRef).2.2
  have hε : (0 : ℝ) < 1 / 8 := by norm_num
  -- the limit metric and the rates
  obtain ⟨γbar, ⟨A₀, hrate⟩, ⟨A, hA⟩, hlie⟩ :=
    steady_level_rates hcrit hp h01 hc hreg (div_pos two_pos hCpos) hS0 hε hκ hbdd hlowγ htail
  -- the curvature of the family tends to one
  have hcurv : ∀ (y : LevelSetSpace (paperPotential f) r)
      (X Y : TangentSpace 𝓘(ℝ, MorseModel 2) y),
      Tendsto (fun s => metricRm04StandardAt
          (levelFamily g f hcrit hp h01 hc r hreg (div_pos two_pos hCpos) s) y X Y Y X -
        ((levelFamily g f hcrit hp h01 hc r hreg (div_pos two_pos hCpos) s).inner y X X *
            (levelFamily g f hcrit hp h01 hc r hreg (div_pos two_pos hCpos) s).inner y Y Y -
          (levelFamily g f hcrit hp h01 hc r hreg (div_pos two_pos hCpos) s).inner y X Y *
            (levelFamily g f hcrit hp h01 hc r hreg (div_pos two_pos hCpos) s).inner y X Y))
        atTop (𝓝 0) := by
    intro y X Y
    have hbound : ∀ Z : TangentSpace 𝓘(ℝ, MorseModel 2) y, ∃ B : ℝ, ∀ᶠ s in atTop,
        (levelFamily g f hcrit hp h01 hc r hreg (div_pos two_pos hCpos) s).inner y Z Z ≤ B := by
      intro Z
      obtain ⟨A', hA'⟩ :=
        htail (levelFamily g f hcrit hp h01 hc r hreg (div_pos two_pos hCpos) S)
      refine ⟨(levelFamily g f hcrit hp h01 hc r hreg (div_pos two_pos hCpos) S).inner y Z Z +
        A' * S ^ (-(1 / 8 : ℝ)) *
          (levelFamily g f hcrit hp h01 hc r hreg (div_pos two_pos hCpos) S).inner y Z Z, ?_⟩
      filter_upwards [eventually_ge_atTop S] with s hs
      have hq0 := surface_metric_nonneg
        (levelFamily g f hcrit hp h01 hc r hreg (div_pos two_pos hCpos) S) y Z
      have h1 := inner_sub_le
        (levelFamily g f hcrit hp h01 hc r hreg (div_pos two_pos hCpos) S)
        (levelFamily g f hcrit hp h01 hc r hreg (div_pos two_pos hCpos) s)
        (levelFamily g f hcrit hp h01 hc r hreg (div_pos two_pos hCpos) S) y Z Z
      rw [Real.mul_self_sqrt hq0] at h1
      have h2 := hA' 0 (Nat.zero_le _) S s le_rfl hs y
      have h3 := (abs_le.mp (h1.trans (mul_le_mul_of_nonneg_right h2 hq0))).1
      linarith
    exact steady_levelFamily_curvature_tendsto h hCpos hC hcrit hgap hp h01 har hc hreg
      (div_pos two_pos hCpos) (div_mul_cancel₀ 2 hCpos.ne') y X Y (hbound X) (hbound Y)
  have hsec := limit_curvature_one inferInstance
    (fun s => levelFamily g f hcrit hp h01 hc r hreg (div_pos two_pos hCpos) s) γbar hε hbdd
    hlowγ htail (hrate 0 (Nat.zero_le _)) hcurv
  -- the Killing frame of the limit
  obtain ⟨Ub, hkill, hframe⟩ :=
    SphereKilling.killing_frame_of_curvature_one (by simp [MorseModel]) γbar hsec
  choose C₁ hC₁ using fun k : Fin 3 => hlie (Ub k) (hkill k)
  -- the derivative bound of the lifted fields
  choose C₅ hC₅ using fun k : Fin 3 => steady_lift_derivative_bound h hcrit hp h01 har hc hreg
    hproper hc₀ hlow (div_pos two_pos hCpos) hS0 hκ γbar (Ub k) (hkill k) hrate (hbdd γbar)
  set Cm : ℝ := |A| + ∑ k : Fin 3, |C₁ k| + ∑ k : Fin 3, |C₅ k| with hCm
  have hsum1 : 0 ≤ ∑ k : Fin 3, |C₁ k| := Finset.sum_nonneg fun k _ => abs_nonneg _
  have hsum5 : 0 ≤ ∑ k : Fin 3, |C₅ k| := Finset.sum_nonneg fun k _ => abs_nonneg _
  have hA_le : A ≤ Cm := by
    rw [hCm]
    linarith [le_abs_self A]
  have hC₁_le : ∀ k : Fin 3, C₁ k ≤ Cm := by
    intro k
    have h1 : |C₁ k| ≤ ∑ j : Fin 3, |C₁ j| :=
      Finset.single_le_sum (f := fun j : Fin 3 => |C₁ j|) (fun j _ => abs_nonneg _)
        (Finset.mem_univ k)
    rw [hCm]
    linarith [le_abs_self (C₁ k), abs_nonneg A]
  have hC₅_le : ∀ k : Fin 3, C₅ k ≤ Cm := by
    intro k
    have h1 : |C₅ k| ≤ ∑ j : Fin 3, |C₅ j| :=
      Finset.single_le_sum (f := fun j : Fin 3 => |C₅ j|) (fun j _ => abs_nonneg _)
        (Finset.mem_univ k)
    rw [hCm]
    linarith [le_abs_self (C₅ k), abs_nonneg A]
  have hCm0 : 0 ≤ Cm := by
    rw [hCm]
    linarith [abs_nonneg A]
  -- the shifted potential on the level `r + s`
  have hu : ∀ s, S ≤ s → ∀ y : LevelSetSpace (paperPotential f) r,
      shiftedPotential f p
        (iota (transportSection (g := g) hcrit hp h01) hc (paperPotential f) r s y) =
        r + s + (1 - paperPotential f p) := by
    intro s hs y
    have hy : paperPotential f y.1 = r := y.2
    change paperPotential f (flow (transportSection (g := g) hcrit hp h01) hc s y.1) +
      (1 - paperPotential f p) = _
    rw [transport_flow_shift hcrit hp h01 hc y.1 s (by rw [hy]; exact har)
      (by rw [hy]; linarith), hy]
  have e78 : (1 - 1 / 8 : ℝ) = 7 / 8 := by norm_num
  refine levelRotationFields_of_level_data hcrit hp h01 har hc hreg har
    (lt_add_of_pos_right r hS0) hproper Ub γbar hframe (div_pos two_pos hCpos) hCm0 ?_ ?_ ?_
  · intro s hs y a b
    have hs' : S ≤ s := by linarith
    rw [hu s hs' y]
    have h0 := hA s hs' y a b
    rw [e78] at h0
    exact le_of_const_le h0 hA_le (Real.rpow_nonneg (by linarith) _)
      (mul_nonneg (Real.sqrt_nonneg _) (Real.sqrt_nonneg _))
  · intro k s hs y a b
    have hs' : S ≤ s := by linarith
    rw [hu s hs' y]
    exact le_of_const_le (hC₁ k s hs' y a b) (hC₁_le k) (Real.rpow_nonneg (by linarith) _)
      (mul_nonneg (Real.sqrt_nonneg _) (Real.sqrt_nonneg _))
  · intro k x hx a b e
    have hx1 : 1 ≤ shiftedPotential f p x := by
      change 1 ≤ paperPotential f x + (1 - paperPotential f p)
      linarith
    exact le_of_const_le (hC₅ k x hx a b e) (hC₅_le k) (Real.rpow_nonneg (by linarith) _)
      (by positivity)

end BryantVerification.LevelLift
