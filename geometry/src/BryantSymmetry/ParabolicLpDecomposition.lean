import BryantSymmetry.ParabolicCoordinateLift
import BryantSymmetry.ParabolicSourceDecomposition

noncomputable section
open MeasureTheory Set Filter Real BoxIntegral
namespace BryantVerification.ParabolicLp

set_option maxHeartbeats 2400000
set_option backward.isDefEq.respectTransparency false
local notation "ST" => WithLp 2 (ℝ × EuclideanSpace ℝ (Fin 3))
local notation "Coord" => (Fin 4 → ℝ)

def coordinateLiftInput (f : Coord → ℝ) (hf : Continuous f) (hc : HasCompactSupport f) :
    Lp ℂ 2 (volume : Measure ST) :=
  (coordinateLift_memLp f hf hc).toLp (fun z => (coordinateLiftReal f z : ℂ))

def coordinateLiftBad (J : Box (Fin 4)) (f : Coord → ℝ) (hf : Continuous f)
    {B : ℝ} (hB : 0≤B) (hb : ∀ x, ‖f x‖≤B) : Lp ℂ 2 (volume : Measure ST) :=
  (parabolicBoxBadSource_memLp J (coordinateLiftReal f) (coordinateLift_continuous f hf)
    hB (fun z => hb (parabolicSpaceTimeCoordinates z))).toLp (parabolicBoxBadSource J (coordinateLiftReal f))

theorem coordinateLiftBad_ae (J : Box (Fin 4)) (f : Coord → ℝ) (hf : Continuous f)
    {B : ℝ} (hB : 0≤B) (hb : ∀ x, ‖f x‖≤B) :
    coordinateLiftBad J f hf hB hb =ᵐ[volume] parabolicBoxBadSource J (coordinateLiftReal f) :=
  (parabolicBoxBadSource_memLp J (coordinateLiftReal f) (coordinateLift_continuous f hf)
    hB (fun z => hb (parabolicSpaceTimeCoordinates z))).coeFn_toLp

theorem coordinateLift_decomposition_pointwise {I : Box (Fin 4)} (pi : Prepartition I) (hpi : pi.IsPartition)
    (f : Coord → ℝ) (hs : tsupport f ⊆ (I : Set Coord)) (lam : ℝ) (z : ST) :
    (coordinateLiftReal f z : ℂ)=stoppingGoodComplex pi f lam (parabolicSpaceTimeCoordinates z)+
      ∑ J ∈ stoppingBadBoxes pi f lam, parabolicBoxBadSource J (coordinateLiftReal f) z := by
  classical
  have hroot (x : Coord) : (I : Set Coord).indicator f x=f x := by
    by_cases hx : x ∈ (I : Set Coord)
    · exact indicator_of_mem hx _
    · have hz : f x=0 := image_eq_zero_of_notMem_tsupport (fun h => hx (hs h))
      rw [indicator_of_notMem hx,hz]
  have hd := congrArg Complex.ofReal (stopping_source_decomposition pi hpi f lam (parabolicSpaceTimeCoordinates z))
  rw [hroot] at hd
  push_cast at hd
  have hsum : (stoppingBadSum pi f lam (parabolicSpaceTimeCoordinates z) : ℂ)=
      ∑ J ∈ stoppingBadBoxes pi f lam, parabolicBoxBadSource J (coordinateLiftReal f) z := by
    unfold stoppingBadSum
    rw [Complex.ofReal_sum]
    apply Finset.sum_congr rfl
    intro J hJ
    exact (coordinateLift_badSource J f z).symm
  rw [hsum] at hd
  exact hd

/-- The constructed good/bad decomposition is an equality of actual L2
elements in the Fourier operator's space, after preserving the true volume. -/
theorem coordinateLift_L2_decomposition {I : Box (Fin 4)} (pi : Prepartition I) (hpi : pi.IsPartition)
    (f : Coord → ℝ) (hf : Continuous f) (hc : HasCompactSupport f)
    (hs : tsupport f ⊆ (I : Set Coord)) {lam : ℝ} (hlam : 0<lam)
    (hcell : ∀ J ∈ pi, ParabolicStoppingCell f lam J)
    {B : ℝ} (hB : 0≤B) (hb : ∀ x, ‖f x‖≤B) :
    coordinateLiftInput f hf hc=coordinateLiftGood pi hpi f hf hlam hcell+
      ∑ J ∈ stoppingBadBoxes pi f lam, coordinateLiftBad J f hf hB hb := by
  classical
  let s := stoppingBadBoxes pi f lam
  have hbad : ∀ᵐ z : ST ∂volume, ∀ J ∈ s,
      coordinateLiftBad J f hf hB hb z=parabolicBoxBadSource J (coordinateLiftReal f) z :=
    (eventually_all_finset s).mpr (fun J _ => coordinateLiftBad_ae J f hf hB hb)
  apply Lp.ext
  filter_upwards [(coordinateLift_memLp f hf hc).coeFn_toLp,
    Lp.coeFn_add (coordinateLiftGood pi hpi f hf hlam hcell) (∑ J ∈ s, coordinateLiftBad J f hf hB hb),
    coordinateLiftGood_ae pi hpi f hf hlam hcell,
    Lp.coeFn_finsetSum s (fun J => coordinateLiftBad J f hf hB hb),hbad] with z hsrc hadd hgood hsum hbads
  change coordinateLiftInput f hf hc z=(coordinateLiftReal f z : ℂ) at hsrc
  change coordinateLiftInput f hf hc z=
    (coordinateLiftGood pi hpi f hf hlam hcell+∑ J ∈ s, coordinateLiftBad J f hf hB hb) z
  rw [hsrc,hadd]
  simp only [Pi.add_apply]
  rw [hgood,hsum]
  simp only [Finset.sum_apply]
  have he : (∑ J ∈ s, coordinateLiftBad J f hf hB hb z)=
      ∑ J ∈ s, parabolicBoxBadSource J (coordinateLiftReal f) z :=
    Finset.sum_congr rfl (fun J hJ => hbads J hJ)
  rw [he]
  exact coordinateLift_decomposition_pointwise pi hpi f hs lam z

end BryantVerification.ParabolicLp
