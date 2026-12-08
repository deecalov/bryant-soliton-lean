import BryantSymmetry.RectangularBadTail
import Mathlib.MeasureTheory.Constructions.Pi

noncomputable section
open MeasureTheory
namespace BryantVerification.ParabolicLp

set_option backward.isDefEq.respectTransparency false

def rawSpaceTimeCoordinates : (ℝ × (Fin 3 → ℝ)) ≃ₗ[ℝ] (Fin 4 → ℝ) where
  toFun p := Fin.cons p.1 p.2
  invFun x := (x 0,Fin.tail x)
  left_inv p := by cases p; rfl
  right_inv x := by
    funext i
    exact Fin.cases rfl (fun _ => rfl) i
  map_add' p q := by
    funext i
    exact Fin.cases rfl (fun _ => rfl) i
  map_smul' r p := by
    funext i
    exact Fin.cases rfl (fun _ => rfl) i

def parabolicSpaceTimeCoordinates :
    WithLp 2 (ℝ × EuclideanSpace ℝ (Fin 3)) ≃L[ℝ] (Fin 4 → ℝ) :=
  ((WithLp.prodContinuousLinearEquiv 2 ℝ ℝ (EuclideanSpace ℝ (Fin 3))).trans
    ((ContinuousLinearEquiv.refl ℝ ℝ).prodCongr
      (PiLp.continuousLinearEquiv 2 ℝ (fun _ : Fin 3 => ℝ)))).trans
    rawSpaceTimeCoordinates.toContinuousLinearEquiv

theorem parabolicSpaceTimeCoordinates_time (z : WithLp 2 (ℝ × EuclideanSpace ℝ (Fin 3))) :
    parabolicSpaceTimeCoordinates z 0=z.fst := rfl

theorem parabolicSpaceTimeCoordinates_space (z : WithLp 2 (ℝ × EuclideanSpace ℝ (Fin 3))) (i : Fin 3) :
    parabolicSpaceTimeCoordinates z i.succ=z.snd i := rfl

theorem rawSpaceTimeCoordinates_measurePreserving :
    MeasurePreserving rawSpaceTimeCoordinates volume volume := by
  have h := (volume_preserving_piFinSuccAbove (fun _ : Fin 4 => ℝ) (0 : Fin 4)).symm
  have he : (rawSpaceTimeCoordinates : (ℝ × (Fin 3 → ℝ)) → (Fin 4 → ℝ))=
      (MeasurableEquiv.piFinSuccAbove (fun _ : Fin 4 => ℝ) (0 : Fin 4)).symm := by
    funext p
    funext i
    refine Fin.cases ?_ (fun j => ?_) i <;>
      simp [rawSpaceTimeCoordinates,MeasurableEquiv.piFinSuccAbove]
  rw [he]
  exact h

/-- The explicit time-first coordinates preserve the actual Hilbert
space-time Lebesgue volume, so rectangle estimates transfer without a
Jacobian assumption. -/
theorem parabolicSpaceTimeCoordinates_measurePreserving :
    MeasurePreserving parabolicSpaceTimeCoordinates volume volume := by
  have hprod : MeasurePreserving (fun p : ℝ × EuclideanSpace ℝ (Fin 3) => (p.1,p.2.ofLp)) volume volume := by
    change MeasurePreserving (Prod.map id WithLp.ofLp) (volume.prod volume) (volume.prod volume)
    exact (MeasurePreserving.id (volume : Measure ℝ)).prod (PiLp.volume_preserving_ofLp (Fin 3))
  exact (rawSpaceTimeCoordinates_measurePreserving.comp hprod).comp
    (WithLp.volume_preserving_ofLp (U := ℝ) (V := EuclideanSpace ℝ (Fin 3)))

end BryantVerification.ParabolicLp
