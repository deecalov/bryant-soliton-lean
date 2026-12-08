import BryantVerification.AtlasScaledResidual
import Mathlib.Analysis.Calculus.MeanValue

/-!
# Explicit Lipschitz data for the Bryant vector field

`GlobalContinuation` obtains a Lipschitz constant by compactness.  That is
enough for existence, but a numerical shadowing certificate needs a value
which can be audited.  Here we expose the exact Jacobian and a conservative
closed-form box bound for its operator norm (the phase space carries the
product/max norm).
-/

namespace BryantVerification

open Set
open scoped NNReal

/-- Algebraically separated form of the Bryant acceleration. -/
theorem bryantAcceleration_eq_separated
    {n ξ h p : ℝ} (hξ : ξ ≠ 0) (hh : h ≠ 0) :
    bryantAcceleration n ξ h p =
      (n - 2) * (h - 1) / (2 * ξ ^ 2) +
      p ^ 2 / (2 * h) - (n - 2) * p / (2 * ξ * h) := by
  unfold bryantAcceleration
  field_simp [hξ, hh]
  ring

/-- Coordinate projections as continuous linear maps. -/
def phaseXiCLM : BryantPhaseSpace →L[ℝ] ℝ :=
  ContinuousLinearMap.fst ℝ ℝ (ℝ × ℝ)

def phaseHCLM : BryantPhaseSpace →L[ℝ] ℝ :=
  (ContinuousLinearMap.fst ℝ ℝ ℝ).comp
    (ContinuousLinearMap.snd ℝ ℝ (ℝ × ℝ))

def phasePCLM : BryantPhaseSpace →L[ℝ] ℝ :=
  (ContinuousLinearMap.snd ℝ ℝ ℝ).comp
    (ContinuousLinearMap.snd ℝ ℝ (ℝ × ℝ))

noncomputable def bryantAccelerationDxi (n ξ h p : ℝ) : ℝ :=
  -(n - 2) * (h - 1) / ξ ^ 3 + (n - 2) * p / (2 * ξ ^ 2 * h)

noncomputable def bryantAccelerationDh (n ξ h p : ℝ) : ℝ :=
  (n - 2) / (2 * ξ ^ 2) - p ^ 2 / (2 * h ^ 2) +
    (n - 2) * p / (2 * ξ * h ^ 2)

noncomputable def bryantAccelerationDp (n ξ h p : ℝ) : ℝ :=
  p / h - (n - 2) / (2 * ξ * h)

/-- The exact differential of the scalar acceleration component. -/
noncomputable def bryantAccelerationFDeriv
    (n : ℝ) (x : BryantPhaseSpace) : BryantPhaseSpace →L[ℝ] ℝ :=
  bryantAccelerationDxi n x.1 x.2.1 x.2.2 • phaseXiCLM +
  bryantAccelerationDh n x.1 x.2.1 x.2.2 • phaseHCLM +
  bryantAccelerationDp n x.1 x.2.1 x.2.2 • phasePCLM

theorem bryantAcceleration_hasFDerivAt_explicit
    {n : ℝ} {x : BryantPhaseSpace} (hξ : x.1 ≠ 0) (hh : x.2.1 ≠ 0) :
    HasFDerivAt
      (fun y : BryantPhaseSpace => bryantAcceleration n y.1 y.2.1 y.2.2)
      (bryantAccelerationFDeriv n x) x := by
  have hX : HasFDerivAt (fun y : BryantPhaseSpace => y.1) phaseXiCLM x :=
    hasFDerivAt_fst
  have hHPair : HasFDerivAt (fun y : BryantPhaseSpace => y.2)
      (ContinuousLinearMap.snd ℝ ℝ (ℝ × ℝ)) x := hasFDerivAt_snd
  have hH : HasFDerivAt (fun y : BryantPhaseSpace => y.2.1) phaseHCLM x :=
    hasFDerivAt_fst.comp x hHPair
  have hP : HasFDerivAt (fun y : BryantPhaseSpace => y.2.2) phasePCLM x :=
    hasFDerivAt_snd.comp x hHPair
  have hden : 2 * x.1 ^ 2 * x.2.1 ≠ 0 := by
    exact mul_ne_zero (mul_ne_zero (by norm_num) (pow_ne_zero 2 hξ)) hh
  have hXP : HasFDerivAt (fun y : BryantPhaseSpace => y.1 * y.2.2)
      (x.1 • phasePCLM + x.2.2 • phaseXiCLM) x := by
    convert hX.mul hP using 1 <;> ext z <;> simp
  have hnum := ((hH.const_mul (n - 2)).mul (hH.sub_const 1)).add
    (hXP.mul (hXP.sub_const (n - 2)))
  have hdenDeriv := ((hX.pow 2).const_mul 2).mul hH
  have hinv := (hasFDerivAt_inv' hden).comp x hdenDeriv
  have hquot := hnum.mul hinv
  unfold bryantAcceleration
  rw [show
    (fun y : BryantPhaseSpace =>
      ((n - 2) * y.2.1 * (y.2.1 - 1) +
        y.1 * y.2.2 * (y.1 * y.2.2 - (n - 2))) /
          (2 * y.1 ^ 2 * y.2.1)) =
      ((((fun y : BryantPhaseSpace => (n - 2) * y.2.1) *
          fun y : BryantPhaseSpace => y.2.1 - 1) +
        (fun y : BryantPhaseSpace => y.1 * y.2.2) *
          fun y : BryantPhaseSpace => y.1 * y.2.2 - (n - 2)) *
        Inv.inv ∘
          ((fun y : BryantPhaseSpace => 2 * y.1 ^ 2) *
            fun y : BryantPhaseSpace => y.2.1)) by
      funext y
      simp only [Pi.add_apply, Pi.mul_apply, Function.comp_apply, inv_eq_one_div]
      ring]
  apply hquot.congr_fderiv
  apply ContinuousLinearMap.ext
  intro z
  rcases z with ⟨zξ, zh, zp⟩
  simp [bryantAccelerationFDeriv, bryantAccelerationDxi,
    bryantAccelerationDh, bryantAccelerationDp, phaseXiCLM,
    phaseHCLM, phasePCLM]
  field_simp [hξ, hh]
  ring

/-- The max-norm operator norm of the acceleration differential is bounded
by the sum of the absolute coordinate derivatives. -/
theorem norm_bryantAccelerationFDeriv_le
    (n : ℝ) (x : BryantPhaseSpace) :
    ‖bryantAccelerationFDeriv n x‖ ≤
      |bryantAccelerationDxi n x.1 x.2.1 x.2.2| +
      |bryantAccelerationDh n x.1 x.2.1 x.2.2| +
      |bryantAccelerationDp n x.1 x.2.1 x.2.2| := by
  let a := bryantAccelerationDxi n x.1 x.2.1 x.2.2
  let b := bryantAccelerationDh n x.1 x.2.1 x.2.2
  let c := bryantAccelerationDp n x.1 x.2.1 x.2.2
  apply ContinuousLinearMap.opNorm_le_bound
  · positivity
  · intro z
    rcases z with ⟨zξ, zh, zp⟩
    have hξnorm : |zξ| ≤ ‖(zξ, zh, zp)‖ := by
      simp [Real.norm_eq_abs]
    have hhnorm : |zh| ≤ ‖(zξ, zh, zp)‖ := by
      simp [Real.norm_eq_abs]
    have hpnorm : |zp| ≤ ‖(zξ, zh, zp)‖ := by
      simp [Real.norm_eq_abs]
    change |a * zξ + b * zh + c * zp| ≤
      (|a| + |b| + |c|) * ‖(zξ, zh, zp)‖
    calc
      |a * zξ + b * zh + c * zp| ≤
          |a * zξ| + |b * zh| + |c * zp| := by
        calc
          |a * zξ + b * zh + c * zp| ≤
              |a * zξ + b * zh| + |c * zp| := abs_add_le _ _
          _ ≤ (|a * zξ| + |b * zh|) + |c * zp| := by
            gcongr
            exact abs_add_le _ _
      _ = |a| * |zξ| + |b| * |zh| + |c| * |zp| := by
        simp only [abs_mul]
      _ ≤ |a| * ‖(zξ, zh, zp)‖ +
          |b| * ‖(zξ, zh, zp)‖ + |c| * ‖(zξ, zh, zp)‖ := by
        gcongr
      _ = (|a| + |b| + |c|) * ‖(zξ, zh, zp)‖ := by ring

/-- Exact Jacobian of the full autonomous phase field. -/
noncomputable def bryantVectorFieldFDeriv
    (n : ℝ) (x : BryantPhaseSpace) :
    BryantPhaseSpace →L[ℝ] BryantPhaseSpace :=
  (0 : BryantPhaseSpace →L[ℝ] ℝ).prod
    (phasePCLM.prod (bryantAccelerationFDeriv n x))

theorem bryantVectorField_hasFDerivAt_explicit
    {n : ℝ} {x : BryantPhaseSpace} (hξ : x.1 ≠ 0) (hh : x.2.1 ≠ 0) :
    HasFDerivAt (bryantVectorField n) (bryantVectorFieldFDeriv n x) x := by
  have hp : HasFDerivAt (fun y : BryantPhaseSpace => y.2.2) phasePCLM x :=
    hasFDerivAt_snd.comp x
      (hasFDerivAt_snd : HasFDerivAt
        (fun y : BryantPhaseSpace => y.2)
        (ContinuousLinearMap.snd ℝ ℝ (ℝ × ℝ)) x)
  have ha := bryantAcceleration_hasFDerivAt_explicit (n := n) hξ hh
  unfold bryantVectorField
  simpa [bryantVectorFieldFDeriv] using
    (hasFDerivAt_const (x := x) (c := (1 : ℝ))).prodMk (hp.prodMk ha)

/-- A scalar acceleration-Jacobian bound `L` gives the auditable full-field
bound `max 1 L`; the `1` is the exact `p ↦ h'` entry. -/
theorem norm_bryantVectorFieldFDeriv_le
    {n L : ℝ} {x : BryantPhaseSpace} (_hL : 0 ≤ L)
    (hacc :
      |bryantAccelerationDxi n x.1 x.2.1 x.2.2| +
        |bryantAccelerationDh n x.1 x.2.1 x.2.2| +
        |bryantAccelerationDp n x.1 x.2.1 x.2.2| ≤ L) :
    ‖bryantVectorFieldFDeriv n x‖ ≤ max 1 L := by
  apply ContinuousLinearMap.opNorm_le_bound
  · exact (zero_le_one.trans (le_max_left 1 L))
  · intro z
    have hpz : ‖z.2.2‖ ≤ ‖z‖ :=
      (norm_snd_le z.2).trans (norm_snd_le z)
    have hAz0 := (bryantAccelerationFDeriv n x).le_opNorm z
    have hAnorm := norm_bryantAccelerationFDeriv_le n x
    have hAz : ‖bryantAccelerationFDeriv n x z‖ ≤ L * ‖z‖ := by
      calc
        ‖bryantAccelerationFDeriv n x z‖ ≤
            ‖bryantAccelerationFDeriv n x‖ * ‖z‖ := hAz0
        _ ≤ L * ‖z‖ := by
          gcongr
          exact hAnorm.trans hacc
    rw [norm_prod_le_iff]
    constructor
    · simp only [bryantVectorFieldFDeriv, ContinuousLinearMap.prod_apply,
        zero_apply, norm_zero]
      positivity
    · rw [norm_prod_le_iff]
      constructor
      · change ‖z.2.2‖ ≤ max 1 L * ‖z‖
        calc
          ‖z.2.2‖ ≤ ‖z‖ := hpz
          _ ≤ max 1 L * ‖z‖ := by
            nlinarith [norm_nonneg z, le_max_left (1 : ℝ) L]
      · change ‖bryantAccelerationFDeriv n x z‖ ≤ max 1 L * ‖z‖
        exact hAz.trans <| by
          gcongr
          exact le_max_right 1 L

/-- Nonnnegative-real packaging of the explicit field bound. -/
def bryantExplicitLipschitzConstant (L : ℝ) : ℝ≥0 :=
  ⟨max 1 L, zero_le_one.trans (le_max_left (1 : ℝ) L)⟩

@[simp] theorem coe_bryantExplicitLipschitzConstant (L : ℝ) :
    (bryantExplicitLipschitzConstant L : ℝ) = max 1 L := by
  rfl

/-- A pointwise audit of the three exact Jacobian entries turns directly
into a concrete Lipschitz certificate on any convex nonsingular set. -/
theorem bryantVectorField_lipschitzOnWith_of_jacobianBound
    {n L : ℝ} {s : Set BryantPhaseSpace}
    (hL : 0 ≤ L) (hs : Convex ℝ s)
    (hξ : ∀ x ∈ s, x.1 ≠ 0) (hh : ∀ x ∈ s, x.2.1 ≠ 0)
    (hbound : ∀ x ∈ s,
      |bryantAccelerationDxi n x.1 x.2.1 x.2.2| +
        |bryantAccelerationDh n x.1 x.2.1 x.2.2| +
        |bryantAccelerationDp n x.1 x.2.1 x.2.2| ≤ L) :
    LipschitzOnWith (bryantExplicitLipschitzConstant L)
      (bryantVectorField n) s := by
  apply hs.lipschitzOnWith_of_nnnorm_fderiv_le (𝕜 := ℝ)
  · intro x hx
    exact (bryantVectorField_hasFDerivAt_explicit
      (hξ x hx) (hh x hx)).differentiableAt
  · intro x hx
    have hderiv := bryantVectorField_hasFDerivAt_explicit
      (n := n) (hξ x hx) (hh x hx)
    rw [hderiv.fderiv]
    exact_mod_cast norm_bryantVectorFieldFDeriv_le hL (hbound x hx)

/-! ## Closed-form bounds usable by generated numerical certificates -/

/-- Conservative closed-form sum of the three Jacobian row entries.  The
`Dξ` bound takes `hLower` as well because of its mixed `p/(ξ²h)` term. -/
noncomputable def bryantAccelerationJacobianBoxBound
    (mBound ξLower hLower hUpper pBound : ℝ) : ℝ :=
  mBound * (hUpper + 1) / ξLower ^ 3 +
    mBound * pBound / (2 * ξLower ^ 2 * hLower) +
    mBound / (2 * ξLower ^ 2) +
    pBound ^ 2 / (2 * hLower ^ 2) +
    mBound * pBound / (2 * ξLower * hLower ^ 2) +
    pBound / hLower + mBound / (2 * ξLower * hLower)

theorem abs_bryantAccelerationDxi_le_box
    {n ξ h p mBound ξLower hLower hUpper pBound : ℝ}
    (hmBound : 0 ≤ mBound) (hm : |n - 2| ≤ mBound)
    (hξLower : 0 < ξLower) (hξ : ξLower ≤ ξ)
    (hhLower : 0 < hLower) (hh : hLower ≤ h)
    (hhUpper : h ≤ hUpper) (hpBound : 0 ≤ pBound)
    (hp : |p| ≤ pBound) :
    |bryantAccelerationDxi n ξ h p| ≤
      mBound * (hUpper + 1) / ξLower ^ 3 +
        mBound * pBound / (2 * ξLower ^ 2 * hLower) := by
  have hξpos : 0 < ξ := hξLower.trans_le hξ
  have hhpos : 0 < h := hhLower.trans_le hh
  have hhabs : |h - 1| ≤ hUpper + 1 := by
    calc
      |h - 1| ≤ |h| + |(1 : ℝ)| := abs_sub _ _
      _ = h + 1 := by simp [abs_of_pos hhpos]
      _ ≤ hUpper + 1 := by linarith
  have hξcube : ξLower ^ 3 ≤ ξ ^ 3 :=
    pow_le_pow_left₀ hξLower.le hξ 3
  have hξsq : ξLower ^ 2 ≤ ξ ^ 2 := by nlinarith
  have hmix : 2 * ξLower ^ 2 * hLower ≤ 2 * ξ ^ 2 * h := by
    nlinarith [sq_nonneg ξLower, sq_nonneg ξ]
  rw [bryantAccelerationDxi]
  calc
    |-(n - 2) * (h - 1) / ξ ^ 3 +
        (n - 2) * p / (2 * ξ ^ 2 * h)| ≤
        |-(n - 2) * (h - 1) / ξ ^ 3| +
          |(n - 2) * p / (2 * ξ ^ 2 * h)| := abs_add_le _ _
    _ = |n - 2| * |h - 1| / ξ ^ 3 +
        |n - 2| * |p| / (2 * ξ ^ 2 * h) := by
      rw [abs_div, abs_div]
      simp [abs_mul, abs_of_pos hξpos, abs_of_pos hhpos, abs_sub_comm]
    _ ≤ mBound * (hUpper + 1) / ξLower ^ 3 +
        mBound * pBound / (2 * ξLower ^ 2 * hLower) := by
      apply add_le_add
      · exact div_le_div₀
          (mul_nonneg hmBound (by linarith [hhUpper, hhpos]))
          (mul_le_mul hm hhabs (abs_nonneg _) hmBound)
          (by positivity) hξcube
      · exact div_le_div₀
          (mul_nonneg hmBound hpBound)
          (mul_le_mul hm hp (abs_nonneg _) hmBound)
          (by positivity) hmix

theorem abs_bryantAccelerationDh_le_box
    {n ξ h p mBound ξLower hLower pBound : ℝ}
    (hmBound : 0 ≤ mBound) (hm : |n - 2| ≤ mBound)
    (hξLower : 0 < ξLower) (hξ : ξLower ≤ ξ)
    (hhLower : 0 < hLower) (hh : hLower ≤ h)
    (hpBound : 0 ≤ pBound) (hp : |p| ≤ pBound) :
    |bryantAccelerationDh n ξ h p| ≤
      mBound / (2 * ξLower ^ 2) + pBound ^ 2 / (2 * hLower ^ 2) +
        mBound * pBound / (2 * ξLower * hLower ^ 2) := by
  have hξpos : 0 < ξ := hξLower.trans_le hξ
  have hhpos : 0 < h := hhLower.trans_le hh
  have hξsq : ξLower ^ 2 ≤ ξ ^ 2 := pow_le_pow_left₀ hξLower.le hξ 2
  have hhsq : hLower ^ 2 ≤ h ^ 2 := pow_le_pow_left₀ hhLower.le hh 2
  have hdenξ : 2 * ξLower ^ 2 ≤ 2 * ξ ^ 2 := by nlinarith
  have hdenh : 2 * hLower ^ 2 ≤ 2 * h ^ 2 := by nlinarith
  have hdenmix : 2 * ξLower * hLower ^ 2 ≤ 2 * ξ * h ^ 2 := by
    nlinarith [sq_nonneg hLower, sq_nonneg h]
  have hpsq : p ^ 2 ≤ pBound ^ 2 := by
    rw [← sq_abs]
    exact (sq_le_sq₀ (abs_nonneg p) hpBound).2 hp
  rw [bryantAccelerationDh]
  calc
    |(n - 2) / (2 * ξ ^ 2) - p ^ 2 / (2 * h ^ 2) +
        (n - 2) * p / (2 * ξ * h ^ 2)| ≤
        |(n - 2) / (2 * ξ ^ 2)| + |p ^ 2 / (2 * h ^ 2)| +
          |(n - 2) * p / (2 * ξ * h ^ 2)| := by
      calc
        |_ + _| ≤ |(n - 2) / (2 * ξ ^ 2) - p ^ 2 / (2 * h ^ 2)| +
            |(n - 2) * p / (2 * ξ * h ^ 2)| := abs_add_le _ _
        _ ≤ (|(n - 2) / (2 * ξ ^ 2)| + |p ^ 2 / (2 * h ^ 2)|) +
            |(n - 2) * p / (2 * ξ * h ^ 2)| := by
          gcongr
          exact abs_sub _ _
    _ = |n - 2| / (2 * ξ ^ 2) + p ^ 2 / (2 * h ^ 2) +
        |n - 2| * |p| / (2 * ξ * h ^ 2) := by
      rw [abs_div, abs_div, abs_div]
      simp [abs_mul, abs_of_pos hξpos, abs_of_pos hhpos,
        abs_of_nonneg (sq_nonneg p)]
    _ ≤ mBound / (2 * ξLower ^ 2) + pBound ^ 2 / (2 * hLower ^ 2) +
        mBound * pBound / (2 * ξLower * hLower ^ 2) := by
      apply add_le_add
      · apply add_le_add
        · exact div_le_div₀ hmBound hm (by positivity) hdenξ
        · exact div_le_div₀ (sq_nonneg pBound) hpsq (by positivity) hdenh
      · exact div_le_div₀ (mul_nonneg hmBound hpBound)
          (mul_le_mul hm hp (abs_nonneg _) hmBound)
          (by positivity) hdenmix

theorem abs_bryantAccelerationDp_le_box
    {n ξ h p mBound ξLower hLower pBound : ℝ}
    (hmBound : 0 ≤ mBound) (hm : |n - 2| ≤ mBound)
    (hξLower : 0 < ξLower) (hξ : ξLower ≤ ξ)
    (hhLower : 0 < hLower) (hh : hLower ≤ h)
    (hpBound : 0 ≤ pBound) (hp : |p| ≤ pBound) :
    |bryantAccelerationDp n ξ h p| ≤
      pBound / hLower + mBound / (2 * ξLower * hLower) := by
  have hξpos : 0 < ξ := hξLower.trans_le hξ
  have hhpos : 0 < h := hhLower.trans_le hh
  have hdenmix : 2 * ξLower * hLower ≤ 2 * ξ * h := by nlinarith
  rw [bryantAccelerationDp]
  calc
    |p / h - (n - 2) / (2 * ξ * h)| ≤
        |p / h| + |(n - 2) / (2 * ξ * h)| := abs_sub _ _
    _ = |p| / h + |n - 2| / (2 * ξ * h) := by
      rw [abs_div, abs_div]
      simp [abs_mul, abs_of_pos hξpos, abs_of_pos hhpos]
    _ ≤ pBound / hLower + mBound / (2 * ξLower * hLower) := by
      apply add_le_add
      · exact div_le_div₀ hpBound hp hhLower hh
      · exact div_le_div₀ hmBound hm (by positivity) hdenmix

/-- Closed-form Jacobian audit from ordinary interval bounds. -/
theorem bryantAcceleration_jacobian_le_boxBound
    {n ξ h p mBound ξLower hLower hUpper pBound : ℝ}
    (hmBound : 0 ≤ mBound) (hm : |n - 2| ≤ mBound)
    (hξLower : 0 < ξLower) (hξ : ξLower ≤ ξ)
    (hhLower : 0 < hLower) (hh : hLower ≤ h)
    (hhUpper : h ≤ hUpper) (hpBound : 0 ≤ pBound)
    (hp : |p| ≤ pBound) :
    |bryantAccelerationDxi n ξ h p| +
        |bryantAccelerationDh n ξ h p| +
        |bryantAccelerationDp n ξ h p| ≤
      bryantAccelerationJacobianBoxBound
        mBound ξLower hLower hUpper pBound := by
  have h₁ := abs_bryantAccelerationDxi_le_box
    hmBound hm hξLower hξ hhLower hh hhUpper hpBound hp
  have h₂ := abs_bryantAccelerationDh_le_box
    hmBound hm hξLower hξ hhLower hh hpBound hp
  have h₃ := abs_bryantAccelerationDp_le_box
    hmBound hm hξLower hξ hhLower hh hpBound hp
  unfold bryantAccelerationJacobianBoxBound
  linarith

/-- Fully explicit replacement for the compactness-only Lipschitz theorem on
a positive Bryant box. -/
theorem bryantVectorField_lipschitzOn_positiveBox_explicit
    {n δ T η H P mBound : ℝ}
    (hδ : 0 < δ) (hη : 0 < η) (hηH : η ≤ H) (hP : 0 ≤ P)
    (hmBound : 0 ≤ mBound) (hm : |n - 2| ≤ mBound) :
    LipschitzOnWith
      (bryantExplicitLipschitzConstant
        (bryantAccelerationJacobianBoxBound mBound δ η H P))
      (bryantVectorField n) (positiveBryantBox δ T η H P) := by
  have hL : 0 ≤ bryantAccelerationJacobianBoxBound mBound δ η H P := by
    unfold bryantAccelerationJacobianBoxBound
    have hH : 0 < H := hη.trans_le hηH
    positivity
  apply bryantVectorField_lipschitzOnWith_of_jacobianBound hL
    (positiveBryantBox_convex δ T η H P)
  · intro x hx
    exact (positiveBryantBox_nonsingular hδ hη hx).1
  · intro x hx
    exact (positiveBryantBox_nonsingular hδ hη hx).2
  · intro x hx
    apply bryantAcceleration_jacobian_le_boxBound
      hmBound hm hδ hx.1.1 hη hx.2.1.1 hx.2.1.2 hP
    exact abs_le.mpr hx.2.2

/-- The same auditable constant works globally after coordinatewise
projection to the box, because the projection is `1`-Lipschitz. -/
theorem clippedBryantVectorField_lipschitz_explicit
    {n δ T η H P mBound : ℝ}
    (hδ : 0 < δ) (hδT : δ ≤ T) (hη : 0 < η) (hηH : η ≤ H)
    (hP : 0 ≤ P) (hmBound : 0 ≤ mBound) (hm : |n - 2| ≤ mBound) :
    LipschitzWith
      (bryantExplicitLipschitzConstant
        (bryantAccelerationJacobianBoxBound mBound δ η H P))
      (clippedBryantVectorField n δ T η H P hδT hηH hP) := by
  let S := positiveBryantBox δ T η H P
  let c := clipBryantPhase δ T η H P hδT hηH hP
  have hv := bryantVectorField_lipschitzOn_positiveBox_explicit
    (n := n) (δ := δ) (T := T) (η := η) (H := H) (P := P)
    (mBound := mBound) hδ hη hηH hP hmBound hm
  have hc : LipschitzWith 1 c :=
    clipBryantPhase_lipschitz δ T η H P hδT hηH hP
  have hmaps : MapsTo c Set.univ S := by
    intro x _
    exact clipBryantPhase_mem δ T η H P hδT hηH hP x
  rw [← lipschitzOnWith_univ]
  unfold clippedBryantVectorField
  simpa [c, S, Function.comp_def] using hv.comp hc.lipschitzOnWith hmaps

end BryantVerification
