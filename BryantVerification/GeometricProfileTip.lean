import BryantVerification.GeometricSolitonReduction
import BryantVerification.TipFirstIntegral

/-! # The first-integral normalization derived from the geometric tip -/

namespace BryantVerification

open Set Filter CartesianChart
open scoped Topology

set_option maxHeartbeats 800000 in
/-- A form of the tip limit that only uses limits on the physical side.
It does not demand an arbitrary extension of the inverse coordinate to
negative area radii. -/
theorem bryantFirstIntegral_tendsto_of_tip_limits
    {α : Type*} {l : Filter α} {n a : ℝ} {X H K : α → ℝ}
    (hn2 : n ≠ 2) (hX : Tendsto X l (𝓝 0))
    (hXne : ∀ᶠ t in l, X t ≠ 0)
    (hH : Tendsto H l (𝓝 1)) (hK : Tendsto K l (𝓝 a))
    (hsl : Tendsto (fun t => (H t - 1) / X t) l (𝓝 a)) :
    Tendsto (fun t => bryantFirstIntegral n (X t) (H t) (K t)) l
      (𝓝 (-n * (n - 1) * a / (n - 2) ^ 2)) := by
  have hfirst : Tendsto
      (fun t => (n - 1) / (n - 2) ^ 2 * (-2 * K t - (n - 2) * ((H t - 1) / X t))) l
      (𝓝 ((n - 1) / (n - 2) ^ 2 * (-2 * a - (n - 2) * a))) := tendsto_const_nhds.mul
    ((tendsto_const_nhds.mul hK).sub (tendsto_const_nhds.mul hsl))
  have hnum : Tendsto (fun t => X t * (-((n - 2) * ((H t - 1) / X t)) - K t) ^ 2) l
      (𝓝 (0 * (-((n - 2) * a) - a) ^ 2)) :=
    hX.mul (((tendsto_const_nhds.mul hsl).neg.sub hK).pow 2)
  have hden : Tendsto (fun t => (n - 2) ^ 2 * H t) l (𝓝 ((n - 2) ^ 2 * 1)) :=
    tendsto_const_nhds.mul hH
  have hsecond := hnum.div hden
    (show (n - 2) ^ 2 * (1 : ℝ) ≠ 0 by exact mul_ne_zero (pow_ne_zero 2 (sub_ne_zero.mpr hn2)) one_ne_zero)
  have hmodel : Tendsto
      (fun t => (n - 1) / (n - 2) ^ 2 * (-2 * K t - (n - 2) * ((H t - 1) / X t)) +
        X t * (-((n - 2) * ((H t - 1) / X t)) - K t) ^ 2 / ((n - 2) ^ 2 * H t)) l
      (𝓝 (-n * (n - 1) * a / (n - 2) ^ 2)) := by
    convert hfirst.add hsecond using 1
    · funext t
      rfl
    · ring
  apply hmodel.congr'
  filter_upwards [hXne, hH.eventually (eventually_ne_nhds (by norm_num : (1 : ℝ) ≠ 0))] with t ht htH
  unfold bryantFirstIntegral
  field_simp [ht, htH, sub_ne_zero.mpr hn2]
  ring

namespace GeometricSolitonCompetitor

variable {N : ℕ} (c : GeometricSolitonCompetitor N)

theorem firstIntegral_tendsto_tip :
    Tendsto (fun s => bryantFirstIntegral (N : ℝ) (radialArea c.A s)
      (radialProfile c.A c.A1 s) (radialProfileSlope c.A c.A1 c.A2 s))
      (𝓝[>] (0 : ℝ)) (𝓝 1) := by
  have hn : (3 : ℝ) ≤ N := by exact_mod_cast c.dimension
  have hn2 : (N : ℝ) ≠ 2 := by linarith
  have hA := (c.coefficients.hAd 0).continuousAt.tendsto.mono_left
    (nhdsWithin_le_nhds : 𝓝[>] (0 : ℝ) ≤ 𝓝 0)
  have hX : Tendsto (radialArea c.A) (𝓝[>] (0 : ℝ)) (𝓝 0) := by
    simpa [radialArea] using (c.area_hasDerivAt 0).continuousAt.tendsto.mono_left
      (nhdsWithin_le_nhds : 𝓝[>] (0 : ℝ) ≤ 𝓝 0)
  have hH : Tendsto (radialProfile c.A c.A1) (𝓝[>] (0 : ℝ)) (𝓝 1) := by
    simpa only [c.profile_zero] using (c.profile_hasDerivAt 0).continuousAt.tendsto.mono_left
      (nhdsWithin_le_nhds : 𝓝[>] (0 : ℝ) ≤ 𝓝 0)
  have hK : Tendsto (radialProfileSlope c.A c.A1 c.A2) (𝓝[>] (0 : ℝ)) (𝓝 (3 * c.A1 0)) := by
    simpa only [c.profileSlope_zero] using c.profileSlope_continuous.continuousAt.tendsto.mono_left
      (nhdsWithin_le_nhds : 𝓝[>] (0 : ℝ) ≤ 𝓝 0)
  have hd : HasDerivAt (radialProfile c.A c.A1) (3 * c.A1 0) 0 := by
    simpa [radialAreaSlope, c.A_zero, c.profileSlope_zero] using c.profile_hasDerivAt 0
  have hsl0 : Tendsto (fun s => (radialProfile c.A c.A1 s - 1) / s)
      (𝓝[>] (0 : ℝ)) (𝓝 (3 * c.A1 0)) := by
    simpa [c.profile_zero, div_eq_inv_mul, mul_comm] using hd.tendsto_slope_zero_right
  have hsl : Tendsto (fun s => (radialProfile c.A c.A1 s - 1) / radialArea c.A s)
      (𝓝[>] (0 : ℝ)) (𝓝 (3 * c.A1 0)) := by
    have h := hsl0.div hA (by rw [c.A_zero]; norm_num)
    change Tendsto (fun s => ((radialProfile c.A c.A1 s - 1) / s) / c.A s)
      (𝓝[>] (0 : ℝ)) (𝓝 (3 * c.A1 0 / c.A 0)) at h
    simpa only [c.A_zero, div_one, radialArea, div_div] using h
  have hlim := bryantFirstIntegral_tendsto_of_tip_limits hn2 hX
    (Filter.Eventually.mono self_mem_nhdsWithin fun s hs => (c.areaCoordinate.pos hs).ne') hH hK hsl
  convert hlim using 1
  rw [c.scale, normalizedTipSlope]
  have hn0 : (N : ℝ) ≠ 0 := by linarith
  have hn1 : (N : ℝ) - 1 ≠ 0 := by linarith
  field_simp [hn0, hn1, sub_ne_zero.mpr hn2]

end GeometricSolitonCompetitor
end BryantVerification
