import BryantSymmetry.ParabolicBoxGeometry

noncomputable section
open MeasureTheory Set Filter Real BoxIntegral
open scoped Topology ContDiff
namespace BryantVerification.ParabolicLp
open DifferentialGeometry.Analysis.Parabolic.Euclidean

set_option maxHeartbeats 2000000
set_option backward.isDefEq.respectTransparency false

def parabolicHalfOpenBox (I : Box (Fin 4)) : Set (WithLp 2 (ℝ × EuclideanSpace ℝ (Fin 3))) :=
  parabolicSpaceTimeCoordinates ⁻¹' (I : Set (Fin 4 → ℝ))

theorem parabolicHalfOpenBox_ae_open (I : Box (Fin 4)) :
    parabolicHalfOpenBox I =ᵐ[volume]
      rectangularRegion parabolicSpaceTimeCoordinates I.lower I.upper := by
  have h : (I : Set (Fin 4 → ℝ))=ᵐ[volume] Box.Ioo I :=
    I.coe_ae_eq_Icc.trans I.Ioo_ae_eq_Icc.symm
  exact parabolicSpaceTimeCoordinates_measurePreserving.quasiMeasurePreserving.ae h

theorem parabolicHalfOpenBox_measure (I : Box (Fin 4)) :
    volume (parabolicHalfOpenBox I)=volume (I : Set (Fin 4 → ℝ)) :=
  parabolicSpaceTimeCoordinates_measurePreserving.measure_preimage I.measurableSet_coe.nullMeasurableSet

theorem parabolicHalfOpenBox_volume (I : Box (Fin 4)) {r : ℝ} (hshape : ParabolicBoxScale I r) :
    volume (parabolicHalfOpenBox I)=ENNReal.ofReal (r^5) := by
  rw [parabolicHalfOpenBox_measure,parabolicBox_volume I hshape]

def parabolicBoxBadSource (I : Box (Fin 4))
    (f : WithLp 2 (ℝ × EuclideanSpace ℝ (Fin 3)) → ℝ) :
    WithLp 2 (ℝ × EuclideanSpace ℝ (Fin 3)) → ℂ :=
  (parabolicHalfOpenBox I).indicator
    (fun p => ((f p-(⨍ x in parabolicHalfOpenBox I, f x) : ℝ) : ℂ))

theorem parabolicBoxBadSource_ae (I : Box (Fin 4))
    (f : WithLp 2 (ℝ × EuclideanSpace ℝ (Fin 3)) → ℝ) :
    parabolicBoxBadSource I f =ᵐ[volume]
      rectangularBadSource volume parabolicSpaceTimeCoordinates I.lower I.upper f := by
  have hrestrict := Measure.restrict_congr_set (parabolicHalfOpenBox_ae_open I)
  have hmean : (⨍ x in parabolicHalfOpenBox I, f x)=
      rectangularMean volume parabolicSpaceTimeCoordinates I.lower I.upper f := by
    change (⨍ x, f x ∂volume.restrict (parabolicHalfOpenBox I))=
      (⨍ x, f x ∂volume.restrict (rectangularRegion parabolicSpaceTimeCoordinates I.lower I.upper))
    rw [hrestrict]
  filter_upwards [parabolicHalfOpenBox_ae_open I] with p hp
  by_cases hx : p ∈ rectangularRegion parabolicSpaceTimeCoordinates I.lower I.upper
  · have hy : p ∈ parabolicHalfOpenBox I := hp.mpr hx
    simp only [parabolicBoxBadSource,rectangularBadSource,rectangularSource,
      indicator_of_mem hx,indicator_of_mem hy,hmean]
  · have hy : p ∉ parabolicHalfOpenBox I := fun h => hx (hp.mp h)
    simp only [parabolicBoxBadSource,rectangularBadSource,rectangularSource,
      indicator_of_notMem hx,indicator_of_notMem hy]

theorem parabolicBoxBadSource_memLp (I : Box (Fin 4))
    (f : WithLp 2 (ℝ × EuclideanSpace ℝ (Fin 3)) → ℝ) (hf : Continuous f)
    {B : ℝ} (hB : 0≤B) (hb : ∀ p, ‖f p‖≤B) :
    MemLp (parabolicBoxBadSource I f) 2 volume := by
  have hh := rectangularBadSource_memLp parabolicSpaceTimeCoordinates I.lower I.upper f hf hB hb
  exact hh.ae_eq (parabolicBoxBadSource_ae I f).symm

theorem parabolicBoxBadSource_toLp (I : Box (Fin 4))
    (f : WithLp 2 (ℝ × EuclideanSpace ℝ (Fin 3)) → ℝ) (hf : Continuous f)
    {B : ℝ} (hB : 0≤B) (hb : ∀ p, ‖f p‖≤B) :
    (parabolicBoxBadSource_memLp I f hf hB hb).toLp (parabolicBoxBadSource I f)=
      (rectangularBadSource_memLp parabolicSpaceTimeCoordinates I.lower I.upper f hf hB hb).toLp
        (rectangularBadSource volume parabolicSpaceTimeCoordinates I.lower I.upper f) :=
  MemLp.toLp_congr _ _ (parabolicBoxBadSource_ae I f)

/-- The uniform operator tail estimate applies to the actual half-open
parabolic cells used by finite partitions, with their actual box average. -/
theorem heatHessianL2_parabolic_box_tail (I : Box (Fin 4)) {r : ℝ} (hr : 0<r)
    (hshape : ParabolicBoxScale I r) (v w : EuclideanSpace ℝ (Fin 3))
    (f : WithLp 2 (ℝ × EuclideanSpace ℝ (Fin 3)) → ℝ) (hf : ContDiff ℝ ∞ f)
    {B : ℝ} (hB : 0≤B) (hb : ∀ p, ‖f p‖≤B) :
    IntegrableOn (heatHessL2 v w ((parabolicBoxBadSource_memLp I f hf.continuous hB hb).toLp
      (parabolicBoxBadSource I f))) (hessianExterior r (parabolicBoxCenter I)) volume ∧
    (∫ z in hessianExterior r (parabolicBoxCenter I),
      ‖heatHessL2 v w ((parabolicBoxBadSource_memLp I f hf.continuous hB hb).toLp
        (parabolicBoxBadSource I f)) z‖)≤
      2*(heatHessianHormanderConst (EuclideanSpace ℝ (Fin 3))*‖v‖*‖w‖)*
        (∫ p in parabolicHalfOpenBox I, ‖f p‖) := by
  rw [parabolicBoxBadSource_toLp I f hf.continuous hB hb]
  have hh := heatHessianL2_rectangular_bad_tail hr v w (parabolicBoxCenter I)
    parabolicSpaceTimeCoordinates I.lower I.upper (parabolicBoxClosure_subset_sourceBox I hr hshape)
    f hf hB hb
  rw [Measure.restrict_congr_set (parabolicHalfOpenBox_ae_open I)]
  exact hh

end BryantVerification.ParabolicLp
