import BryantSymmetry.LocalSmoothExtension

noncomputable section
open MeasureTheory Set Filter LineDeriv
open scoped LineDeriv Topology
namespace BryantVerification.ParabolicLp
set_option maxHeartbeats 2000000
set_option backward.isDefEq.respectTransparency false
local notation "E3" => EuclideanSpace ℝ (Fin 3)
local notation "ST3" => WithLp 2 (ℝ × E3)
local notation "M3" => Matrix (Fin 3) (Fin 3) ℝ

def rawHeatTime (u : ST3 → ℂ) (z : ST3) : ℂ := fderiv ℝ u z heatTimeDirection
def rawHeatFirst (v : E3) (u : ST3 → ℂ) (z : ST3) : ℂ := fderiv ℝ u z (heatSpaceDirection v)
def rawHeatSecond (v w : E3) (u : ST3 → ℂ) (z : ST3) : ℂ :=
  fderiv ℝ (rawHeatFirst w u) z (heatSpaceDirection v)

def rawHeatSystemOperator (b : OrthonormalBasis (Fin 3) ℝ E3) (a : ST3 → M3)
    (B : ST3 → Fin 3 → M3) (C : ST3 → M3) (u : Fin 3 → ST3 → ℂ) (k : Fin 3) (z : ST3) : ℂ :=
  rawHeatTime (u k) z - (∑ i, ∑ j, (a z i j : ℂ)*rawHeatSecond (b i) (b j) (u k) z) -
    ((∑ i, ∑ l, (B z i k l : ℂ)*rawHeatFirst (b i) (u l) z) + ∑ l, (C z k l : ℂ)*u l z)

@[simp] theorem rawHeatTime_schwartz (u : SchwartzMap ST3 ℂ) : rawHeatTime u = heatTimeSchwartz u := by
  funext z
  exact (SchwartzMap.lineDerivOp_apply_eq_fderiv _ _ _).symm

@[simp] theorem rawHeatFirst_schwartz (v : E3) (u : SchwartzMap ST3 ℂ) :
    rawHeatFirst v u = (∂_{heatSpaceDirection v} u : SchwartzMap ST3 ℂ) := by
  funext z
  exact (SchwartzMap.lineDerivOp_apply_eq_fderiv _ _ _).symm

@[simp] theorem rawHeatSecond_schwartz (v w : E3) (u : SchwartzMap ST3 ℂ) :
    rawHeatSecond v w u = spaceSecondSchwartz v w u := by
  funext z
  exact (spaceSecondSchwartz_apply v w u z).symm

theorem rawHeatFirst_congr {u v : ST3 → ℂ} {z : ST3} (h : u =ᶠ[𝓝 z] v) (m : E3) :
    rawHeatFirst m u z = rawHeatFirst m v z := by unfold rawHeatFirst; rw [h.fderiv_eq]

theorem rawHeatSecond_congr {u v : ST3 → ℂ} {z : ST3} (h : u =ᶠ[𝓝 z] v) (m n : E3) :
    rawHeatSecond m n u z = rawHeatSecond m n v z := by
  have he : rawHeatFirst n u =ᶠ[𝓝 z] rawHeatFirst n v := by
    filter_upwards [h.fderiv (𝕜 := ℝ)] with x hx
    exact congrArg (fun L : ST3 →L[ℝ] ℂ => L (heatSpaceDirection n)) hx
  unfold rawHeatSecond
  rw [he.fderiv_eq]

@[simp] theorem rawHeatSystemOperator_schwartz (b : OrthonormalBasis (Fin 3) ℝ E3) (a : ST3 → M3)
    (B : ST3 → Fin 3 → M3) (C : ST3 → M3) (u : Fin 3 → SchwartzMap ST3 ℂ) (k : Fin 3) (z : ST3) :
    rawHeatSystemOperator b a B C (fun l => u l) k z = heatSystemOperator b a B C u k z := by
  simp only [rawHeatSystemOperator, rawHeatTime_schwartz, rawHeatFirst_schwartz, rawHeatSecond_schwartz,
    heatSystemOperator, heatVariableOperator, heatSystemLower, heatMatrixAction]

theorem rawHeatSystemOperator_congr (b : OrthonormalBasis (Fin 3) ℝ E3) (a : ST3 → M3)
    (B : ST3 → Fin 3 → M3) (C : ST3 → M3) {u v : Fin 3 → ST3 → ℂ} {z : ST3}
    (h : ∀ k, u k =ᶠ[𝓝 z] v k) (k : Fin 3) :
    rawHeatSystemOperator b a B C u k z = rawHeatSystemOperator b a B C v k z := by
  have ht : rawHeatTime (u k) z = rawHeatTime (v k) z := by unfold rawHeatTime; rw [(h k).fderiv_eq]
  simp only [rawHeatSystemOperator, ht, fun i j => rawHeatSecond_congr (h k) (b i) (b j),
    fun i l => rawHeatFirst_congr (h l) (b i), fun l => (h l).eq_of_nhds]

end BryantVerification.ParabolicLp
