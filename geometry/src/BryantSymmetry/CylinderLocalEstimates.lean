import BryantSymmetry.ComplexParabolicCutoff

noncomputable section
open MeasureTheory LineDeriv Set
open scoped ENNReal LineDeriv
namespace BryantVerification.ParabolicLp
set_option maxHeartbeats 2000000
set_option backward.isDefEq.respectTransparency false
local notation "E3" => EuclideanSpace ℝ (Fin 3)
local notation "ST3" => WithLp 2 (ℝ × E3)
local notation "M3" => Matrix (Fin 3) (Fin 3) ℝ

def heatInteriorConstant (b : OrthonormalBasis (Fin 3) ℝ E3) (A : M3) (hA : A.PosDef) (M : ℝ) : ℝ :=
  2 * heatMatrixConstant b A hA * (1 + 8 * smoothStepBound + 240 * M * smoothStepBound)

theorem heatInteriorConstant_pos (b : OrthonormalBasis (Fin 3) ℝ E3) (A : M3) (hA : A.PosDef)
    {M : ℝ} (hM : 0 ≤ M) : 0 < heatInteriorConstant b A hA M := by
  have hC := heatMatrixConstant_pos b A hA
  have hD := smoothStepBound_pos
  unfold heatInteriorConstant
  positivity

theorem heatInteriorConstant_controls (b : OrthonormalBasis (Fin 3) ℝ E3) (A : M3) (hA : A.PosDef)
    {M : ℝ} (hM : 0 ≤ M) :
    2 * heatMatrixConstant b A hA ≤ heatInteriorConstant b A hA M ∧
    2 * heatMatrixConstant b A hA * (8 * smoothStepBound + 216 * M * smoothStepBound) ≤ heatInteriorConstant b A hA M ∧
    2 * heatMatrixConstant b A hA * (24 * M * smoothStepBound) ≤ heatInteriorConstant b A hA M := by
  have hC : 0 ≤ 2 * heatMatrixConstant b A hA := by have h := heatMatrixConstant_pos b A hA; positivity
  have hD := smoothStepBound_pos.le
  have hMD := mul_nonneg hM hD
  unfold heatInteriorConstant
  constructor
  · calc
      _ = 2 * heatMatrixConstant b A hA * 1 := by ring
      _ ≤ _ := mul_le_mul_of_nonneg_left (by nlinarith : 1 ≤ 1 + 8 * smoothStepBound + 240 * M * smoothStepBound) hC
  · constructor <;> apply mul_le_mul_of_nonneg_left _ hC <;> nlinarith only [hD, hMD]

theorem cylinder_gradient_interpolation (b : OrthonormalBasis (Fin 3) ℝ E3) (f : SchwartzMap ST3 ℂ)
    {r s ε : ℝ} (hr : 0 ≤ r) (hrs : r < s) (hε : 0 < ε) :
    heatFirstSixNormOn b f (parabolicCylinder r) ≤
      ε * heatSecondSixNormOn b f (parabolicCylinder s) +
      3 * (5 / ε + 48 * smoothStepBound / (s-r)) * lpNorm ((parabolicCylinder s).indicator f) 6 volume := by
  have hg : 0 < s-r := sub_pos.mpr hrs
  have hD := smoothStepBound_pos.le
  have hbn (i : Fin 3) : ‖b i‖ = 1 := b.orthonormal.norm_eq_one i
  have h := heatFirstSixNormOn_interpolate b (parabolicCutoff r s hr hrs) f
    (parabolicCylinder r) (parabolicCylinder s) (parabolicCylinder_open r).measurableSet
    (parabolicCylinder_open s).measurableSet (parabolicCutoff_support hr hrs)
    (fun x hx => parabolicCutoffFun_one hr hrs hx) (by positivity : 0 ≤ 4 * smoothStepBound / (s-r)) hε
    (parabolicCutoff_norm_le hr hrs)
    (fun i x => by simpa only [hbn, mul_one] using parabolicCutoff_space_bound hr hrs x (b i))
  convert h using 1; ring

/-- The actual coefficient PDE and the constructed parabolic cutoff give
a radius-uniform estimate with the outer gradient still visible. -/
theorem cylinder_principal_localization (b : OrthonormalBasis (Fin 3) ℝ E3)
    (a : ST3 → M3) (A : M3) (hA : A.PosDef) (f : SchwartzMap ST3 ℂ) (q : ST3 → ℂ)
    {r s R ε M : ℝ} (hr : 0 ≤ r) (hrs : r < s) (hsR : s ≤ R) (hε : 0 ≤ ε) (hM : 0 ≤ M)
    (hq : MemLp ((parabolicCylinder R).indicator q) 6 volume)
    (hPDE : ∀ z ∈ parabolicCylinder R, heatVariableOperator b a f z = q z)
    (ha : ∀ i j, AEStronglyMeasurable (fun z => (a z i j : ℂ)) volume)
    (hosc : ∀ z ∈ parabolicCylinder R, ∀ i j, |a z i j - A i j| ≤ ε)
    (hsmall : heatMatrixConstant b A hA * ε ≤ 1/2)
    (hb : ∀ z ∈ parabolicCylinder R, ∀ i j, |a z i j| ≤ M) :
    heatSecondSixNormOn b f (parabolicCylinder r) ≤
      heatInteriorConstant b A hA M * lpNorm ((parabolicCylinder R).indicator q) 6 volume +
      (heatInteriorConstant b A hA M / (s-r)^2) * lpNorm ((parabolicCylinder R).indicator f) 6 volume +
      (heatInteriorConstant b A hA M / (s-r)) * heatFirstSixNormOn b f (parabolicCylinder s) := by
  have hg : 0 < s-r := sub_pos.mpr hrs
  have hs : 0 ≤ s := hr.trans hrs.le
  have hD := smoothStepBound_pos.le
  have hC := heatMatrixConstant_pos b A hA
  have hL := heatInteriorConstant_pos b A hA hM
  have hbn (i : Fin 3) : ‖b i‖ = 1 := b.orthonormal.norm_eq_one i
  have hSR := parabolicCylinder_mono (V := E3) hs hsR
  have hQs := restricted_lpNorm_mono hq (parabolicCylinder_open s).measurableSet hSR
  have hFs := (restricted_lpNorm_mono ((f.memLp 6 volume).indicator (parabolicCylinder_open R).measurableSet)
    (parabolicCylinder_open s).measurableSet hSR).2
  have hsupp := (parabolicComplexCutoff_support (V := E3) hr hrs).trans hSR
  have h := heat_localization_Lsix b a A hA (parabolicComplexCutoff r s hr hrs) f q
    (parabolicCylinder r) (parabolicCylinder s) (parabolicCylinder_open r)
    (parabolicCylinder_open s).measurableSet (parabolicComplexCutoff_support hr hrs)
    (fun z hz => parabolicComplexCutoff_one hr hrs hz) hQs.1 (fun z hz => hPDE z (hSR hz))
    hε hM (by norm_num : (0:ℝ) ≤ 1) (by positivity : 0 ≤ 8 * smoothStepBound / (s-r)^2)
    (by positivity : 0 ≤ 4 * smoothStepBound / (s-r)) (by positivity : 0 ≤ 24 * smoothStepBound / (s-r)^2)
    ha (fun z hz => hosc z (hsupp hz)) hsmall (fun z hz => hb z (hsupp hz))
    (parabolicComplexCutoff_norm_le hr hrs) (parabolicComplexCutoff_time_bound hr hrs)
    (fun i z => by simpa only [hbn, mul_one] using parabolicComplexCutoff_space_bound hr hrs z (b i))
    (fun i j z => by simpa only [hbn, mul_one] using parabolicComplexCutoff_second_bound hr hrs z (b i) (b j))
  obtain ⟨hLq,hLf,hLg⟩ := heatInteriorConstant_controls b A hA hM
  have hfcoef := div_le_div_of_nonneg_right hLf (sq_nonneg (s-r))
  have hgcoef := div_le_div_of_nonneg_right hLg hg.le
  have hqterm := mul_le_mul hLq hQs.2 lpNorm_nonneg hL.le
  have hfterm := mul_le_mul hfcoef hFs lpNorm_nonneg (div_nonneg hL.le (sq_nonneg _))
  have hgterm := mul_le_mul_of_nonneg_right hgcoef (heatFirstSixNormOn_nonneg b f (parabolicCylinder s))
  simp only [one_mul] at h
  have he : 2 * heatMatrixConstant b A hA *
      (lpNorm ((parabolicCylinder s).indicator q) 6 volume +
        (8 * smoothStepBound / (s-r)^2 + 9 * M * (24 * smoothStepBound / (s-r)^2)) * lpNorm ((parabolicCylinder s).indicator f) 6 volume +
        6 * M * (4 * smoothStepBound / (s-r)) * heatFirstSixNormOn b f (parabolicCylinder s)) =
      2 * heatMatrixConstant b A hA * lpNorm ((parabolicCylinder s).indicator q) 6 volume +
        (2 * heatMatrixConstant b A hA * (8 * smoothStepBound + 216 * M * smoothStepBound) / (s-r)^2) * lpNorm ((parabolicCylinder s).indicator f) 6 volume +
        (2 * heatMatrixConstant b A hA * (24 * M * smoothStepBound) / (s-r)) * heatFirstSixNormOn b f (parabolicCylinder s) := by ring
  rw [he] at h
  exact h.trans (add_le_add (add_le_add hqterm hfterm) hgterm)

end BryantVerification.ParabolicLp
