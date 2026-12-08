import BryantSymmetry.RawHeatNorms
import BryantSymmetry.SchwartzRealImag

noncomputable section
set_option autoImplicit false
open MeasureTheory Set
open scoped BigOperators ENNReal ContDiff
namespace BryantVerification.ParabolicLp
set_option maxHeartbeats 600000
set_option backward.isDefEq.respectTransparency false
local notation "E3" => EuclideanSpace ℝ (Fin 3)
local notation "ST" => WithLp 2 (ℝ × E3)

theorem spacetime_finrank : Module.finrank ℝ ST = 4 := by
  rw [(WithLp.linearEquiv 2 ℝ (ℝ × E3)).finrank_eq,Module.finrank_prod]
  norm_num

def spacetimeEuclidean : ST ≃ₗᵢ[ℝ] EuclideanSpace ℝ (Fin 4) :=
  ((stdOrthonormalBasis ℝ ST).reindex (finCongr spacetime_finrank)).repr

theorem spacetime_basis_decomposition (b : OrthonormalBasis (Fin 3) ℝ E3) (z : ST) :
    z = z.fst • heatTimeDirection + ∑ i : Fin 3, (b.repr z.snd i) • heatSpaceDirection (b i) := by
  apply WithLp.ofLp_injective 2
  apply Prod.ext
  · simp [heatTimeDirection,heatSpaceDirection,Prod.fst_sum]
  · change z.snd = _
    simpa [heatTimeDirection,heatSpaceDirection,Prod.snd_sum] using (b.sum_repr z.snd).symm

theorem spacetime_opNorm_bound {F : Type*} [NormedAddCommGroup F] [NormedSpace ℝ F]
    (b : OrthonormalBasis (Fin 3) ℝ E3) (L : ST →L[ℝ] F) :
    ‖L‖ ≤ ‖L heatTimeDirection‖ + ∑ i, ‖L (heatSpaceDirection (b i))‖ := by
  apply L.opNorm_le_bound (add_nonneg (norm_nonneg _) (Finset.sum_nonneg fun _ _ => norm_nonneg _))
  intro z
  have hc (i : Fin 3) : ‖b.repr z.snd i‖ ≤ ‖z‖ :=
    ((PiLp.norm_apply_le (b.repr z.snd) i).trans (by rw [b.repr.norm_map]; exact WithLp.norm_snd_le ℝ z))
  calc
    ‖L z‖ = ‖z.fst • L heatTimeDirection + ∑ i : Fin 3, b.repr z.snd i • L (heatSpaceDirection (b i))‖ := by
      conv_lhs => rw [spacetime_basis_decomposition b z,map_add,map_sum]
      simp only [map_smul]
    _ ≤ ‖z.fst‖*‖L heatTimeDirection‖ + ∑ i : Fin 3, ‖b.repr z.snd i‖*‖L (heatSpaceDirection (b i))‖ := by
      exact (norm_add_le _ _).trans (add_le_add (by rw [norm_smul])
        ((norm_sum_le _ _).trans_eq (by simp only [norm_smul])))
    _ ≤ ‖z‖*‖L heatTimeDirection‖ + ∑ i : Fin 3, ‖z‖*‖L (heatSpaceDirection (b i))‖ :=
      add_le_add (mul_le_mul_of_nonneg_right (WithLp.norm_fst_le ℝ z) (norm_nonneg _))
        (Finset.sum_le_sum fun i _ => mul_le_mul_of_nonneg_right (hc i) (norm_nonneg _))
    _ = _ := by rw [← Finset.mul_sum]; ring

end BryantVerification.ParabolicLp
