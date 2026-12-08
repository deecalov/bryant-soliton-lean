import BryantSymmetry.ParabolicGoodSourceL2
import BryantSymmetry.ParabolicBoxSources

noncomputable section
open MeasureTheory Set Filter Real BoxIntegral
namespace BryantVerification.ParabolicLp

set_option maxHeartbeats 2000000
set_option backward.isDefEq.respectTransparency false
local notation "ST" => WithLp 2 (ℝ × EuclideanSpace ℝ (Fin 3))
local notation "Coord" => (Fin 4 → ℝ)

def coordinateLiftReal (f : Coord → ℝ) (z : ST) : ℝ := f (parabolicSpaceTimeCoordinates z)

theorem coordinateLift_continuous (f : Coord → ℝ) (hf : Continuous f) :
    Continuous (coordinateLiftReal f) := hf.comp parabolicSpaceTimeCoordinates.continuous

theorem coordinateLift_hasCompactSupport (f : Coord → ℝ) (hc : HasCompactSupport f) :
    HasCompactSupport (coordinateLiftReal f) := hc.comp_homeomorph parabolicSpaceTimeCoordinates.toHomeomorph

theorem coordinateLift_memLp (f : Coord → ℝ) (hf : Continuous f) (hc : HasCompactSupport f) :
    MemLp (fun z : ST => (coordinateLiftReal f z : ℂ)) 2 volume :=
  compactRealSource_memLp _ (coordinateLift_continuous f hf) (coordinateLift_hasCompactSupport f hc)

theorem coordinateLift_average (I : Box (Fin 4)) (f : Coord → ℝ) :
    (⨍ z in parabolicHalfOpenBox I, coordinateLiftReal f z)=(⨍ x in I, f x) := by
  rw [setAverage_eq,setAverage_eq]
  simp only [smul_eq_mul]
  have hvol := parabolicSpaceTimeCoordinates_measurePreserving.measureReal_preimage I.measurableSet_coe.nullMeasurableSet
  have hint := parabolicSpaceTimeCoordinates_measurePreserving.setIntegral_preimage_emb
    parabolicSpaceTimeCoordinates.toHomeomorph.measurableEmbedding f (I : Set Coord)
  change ((volume : Measure ST).real (parabolicHalfOpenBox I))⁻¹*
    (∫ z in parabolicHalfOpenBox I, f (parabolicSpaceTimeCoordinates z))=_
  dsimp only [parabolicHalfOpenBox]
  rw [hvol,hint]

theorem coordinateLift_cell_mass (I : Box (Fin 4)) (f : Coord → ℝ) :
    (∫ z in parabolicHalfOpenBox I, ‖coordinateLiftReal f z‖)=boxAbsMass f I :=
  parabolicSpaceTimeCoordinates_measurePreserving.setIntegral_preimage_emb
    parabolicSpaceTimeCoordinates.toHomeomorph.measurableEmbedding (fun x => ‖f x‖) (I : Set Coord)

theorem coordinateLift_badSource (I : Box (Fin 4)) (f : Coord → ℝ) (z : ST) :
    parabolicBoxBadSource I (coordinateLiftReal f) z=
      Complex.ofReal ((I : Set Coord).indicator (fun x => f x-(⨍ y in I, f y)) (parabolicSpaceTimeCoordinates z)) := by
  classical
  rw [parabolicBoxBadSource,coordinateLift_average]
  by_cases hx : parabolicSpaceTimeCoordinates z ∈ (I : Set Coord)
  · have hz : z ∈ parabolicHalfOpenBox I := hx
    simp only [indicator_of_mem hz,indicator_of_mem hx,coordinateLiftReal]
  · have hz : z ∉ parabolicHalfOpenBox I := hx
    simp only [indicator_of_notMem hz,indicator_of_notMem hx,Complex.ofReal_zero]

def coordinateLiftGood {I : Box (Fin 4)} (pi : Prepartition I) (hpi : pi.IsPartition)
    (f : Coord → ℝ) (hf : Continuous f) {lam : ℝ} (hlam : 0<lam)
    (hcell : ∀ J ∈ pi, ParabolicStoppingCell f lam J) : Lp ℂ 2 (volume : Measure ST) :=
  Lp.compMeasurePreserving parabolicSpaceTimeCoordinates parabolicSpaceTimeCoordinates_measurePreserving
    ((stoppingGoodComplex_memLp pi hpi f hf hlam hcell).toLp (stoppingGoodComplex pi f lam))

theorem coordinateLiftGood_norm {I : Box (Fin 4)} (pi : Prepartition I) (hpi : pi.IsPartition)
    (f : Coord → ℝ) (hf : Continuous f) {lam : ℝ} (hlam : 0<lam)
    (hcell : ∀ J ∈ pi, ParabolicStoppingCell f lam J) :
    ‖coordinateLiftGood pi hpi f hf hlam hcell‖^2≤(32*lam)*boxAbsMass f I := by
  rw [coordinateLiftGood,Lp.norm_compMeasurePreserving]
  exact stoppingGoodComplex_L2_bound pi hpi f hf hlam hcell

theorem coordinateLiftGood_ae {I : Box (Fin 4)} (pi : Prepartition I) (hpi : pi.IsPartition)
    (f : Coord → ℝ) (hf : Continuous f) {lam : ℝ} (hlam : 0<lam)
    (hcell : ∀ J ∈ pi, ParabolicStoppingCell f lam J) :
    coordinateLiftGood pi hpi f hf hlam hcell =ᵐ[volume]
      (fun z : ST => stoppingGoodComplex pi f lam (parabolicSpaceTimeCoordinates z)) := by
  have hraw := (stoppingGoodComplex_memLp pi hpi f hf hlam hcell).coeFn_toLp
  have hlift := parabolicSpaceTimeCoordinates_measurePreserving.quasiMeasurePreserving.ae hraw
  filter_upwards [Lp.coeFn_compMeasurePreserving
    ((stoppingGoodComplex_memLp pi hpi f hf hlam hcell).toLp (stoppingGoodComplex pi f lam))
      parabolicSpaceTimeCoordinates_measurePreserving,hlift] with z hz hl
  exact hz.trans hl

end BryantVerification.ParabolicLp
