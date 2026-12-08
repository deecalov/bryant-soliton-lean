import BryantVerification.MPFICompactCertificateCore

/-!
# Representative compact SSA certificate

This file checks a real arithmetic fragment of centered row 0.  The `n` box,
stored host midpoint, and first local spline coefficient are the actual p96
integers obtained from the frozen binary64 words.  Each theorem checks only
one local SSA edge with `norm_num`; the final semantic theorem composes the
generic soundness constructors and never unfolds `replay?`.
-/

namespace BryantVerification.Generated.MPFICompactCertificateRepresentative

open BryantVerification.MPFIKernel.MPFIFixedCentered
open BryantVerification.MPFIKernel.MPFICompactCertificate

abbrev nDomain : Interval :=
  ⟨237684487542793012780631851008, 238303457562435702918081413120⟩

abbrev midpoint : Interval :=
  ⟨237993972552614357849356632064, 237993972552614357849356632064⟩

abbrev midpointNeg : Interval :=
  ⟨-237993972552614357849356632064, -237993972552614357849356632064⟩

abbrev delta : Interval :=
  ⟨-309485009821345068724781056, 309485009821345068724781056⟩

abbrev deltaSquared : Interval :=
  ⟨0, 1208925819614629174706176⟩

abbrev coefficient : Interval :=
  ⟨432958847165563748553311939219119636792811192320,
    432958847165563748553311939219119636792811192320⟩

abbrev weightedSquare : Interval :=
  ⟨0, 6606427721642513253071776416307367504773120⟩

abbrev oneHalf : Interval :=
  ⟨39614081257132168796771975168, 39614081257132168796771975168⟩

abbrev halfWeightedSquare : Interval :=
  ⟨0, 3303213860821256626535888208153683752386560⟩

abbrev one : Interval :=
  ⟨79228162514264337593543950336, 79228162514264337593543950336⟩

abbrev result : Interval :=
  ⟨79228162514264337593543950336,
    3303213860821335854698402472491277296336896⟩

abbrev inverseN : Interval :=
  ⟨26340791693054117433697728942, 26409387504754779197847983446⟩

abbrev zero : Interval := ⟨0, 0⟩

abbrev nTimesCoefficient : Interval :=
  ⟨1298876541496691245659935817657358910378433576960,
    1302259032490172212445508567182508282540877414400⟩

abbrev nVariableAD2 : AD2 :=
  ⟨nDomain, one, zero, zero, zero, zero⟩

abbrev coefficientConstantAD2 : AD2 :=
  ⟨coefficient, zero, zero, zero, zero, zero⟩

abbrev nTimesCoefficientAD2 : AD2 :=
  ⟨nTimesCoefficient, coefficient, zero, zero, zero, zero⟩

abbrev inverseNDerivative : Interval :=
  ⟨-8803129168251593065949327816, -8757458017430979302631972219⟩

abbrev inverseNSecondDerivative : Interval :=
  ⟨5823140915486573250581259448, 5868752778834395377299551878⟩

abbrev inverseNAD2 : AD2 :=
  ⟨inverseN, inverseNDerivative, zero,
    inverseNSecondDerivative, zero, zero⟩

abbrev coefficientDivNValue : Interval :=
  ⟨143944759577122493025516696670649978938398167040,
    144319615721854582851103979743349684883987435520⟩

abbrev coefficientDivNN : Interval :=
  ⟨-48106538573951527617034659918093034247712849920,
    -47856959028238127551340616032251709801287649280⟩

abbrev coefficientDivNNN : Interval :=
  ⟨31821770159036261436735578444324799205863669760,
    32071025715967685078023106615705162118192271360⟩

abbrev coefficientDivNAD2 : AD2 :=
  ⟨coefficientDivNValue, coefficientDivNN, zero,
    coefficientDivNNN, zero, zero⟩

/-! The explicit endpoints are definitionally tied to the actual row/atlas
binary64 words and to one local fixed operation at a time.  These opaque
declarations are the sharing boundaries absent from the monolithic replay. -/

theorem n_domain_from_bits :
    intervalOfBits? 4613937818241073152 4613955410427117568 = some nDomain := by
  rfl

theorem midpoint_from_bits :
    pointOfBits? 4613946614334095360 = some midpoint := by
  rfl

theorem coefficient_from_bits :
    pointOfBits? 4887238625883656294 = some coefficient := by
  rfl

theorem midpoint_neg_fixed : Interval.neg midpoint = midpointNeg := by
  rfl

theorem delta_add_fixed : Interval.add nDomain midpointNeg = delta := by
  rfl

theorem delta_fixed : Interval.sub nDomain midpoint = delta := by
  rfl

theorem delta_squared_fixed : Interval.sqr delta = deltaSquared := by
  rfl

theorem weighted_square_fixed :
    Interval.mul coefficient deltaSquared = weightedSquare := by
  rfl

theorem half_weighted_square_fixed :
    Interval.half weightedSquare = halfWeightedSquare := by
  rfl


theorem half_weighted_square_mul_fixed :
    Interval.mul oneHalf weightedSquare = halfWeightedSquare := by
  rfl

theorem result_fixed : Interval.add one halfWeightedSquare = result := by
  rfl

theorem inverse_n_fixed : Interval.inv? nDomain = some inverseN := by
  rfl

theorem ad2_product_fixed :
    AD2.mul nVariableAD2 coefficientConstantAD2 = nTimesCoefficientAD2 := by
  rfl

theorem ad2_inverse_fixed : AD2.inv? nVariableAD2 = some inverseNAD2 := by
  rfl

theorem ad2_division_fixed :
    AD2.div? coefficientConstantAD2 nVariableAD2 = some coefficientDivNAD2 := by
  rfl

abbrev Domain := { value : ℝ // (toRat nDomain).Contains value }

noncomputable def midpointValue : ℝ :=
  ((((237993972552614357849356632064 : Int) : ℚ) /
    (denominator : ℚ) : ℚ) : ℝ)

noncomputable def coefficientValue : ℝ :=
  ((((432958847165563748553311939219119636792811192320 : Int) : ℚ) /
    (denominator : ℚ) : ℚ) : ℝ)

noncomputable def halfValue : ℝ := (1 : ℝ) / 2

noncomputable def nCertified : CertifiedValue (fun point : Domain => point.1) :=
  ⟨nDomain, fun point => point.2⟩

noncomputable def midpointCertified :
    CertifiedValue (fun _point : Domain => midpointValue) :=
  ⟨midpoint, fun _point => by
    constructor <;> rfl⟩

noncomputable def coefficientCertified :
    CertifiedValue (fun _point : Domain => coefficientValue) :=
  ⟨coefficient, fun _point => by
    constructor <;> rfl⟩

noncomputable def halfCertified :
    CertifiedValue (fun _point : Domain => halfValue) :=
  ⟨oneHalf, fun _point => by
    norm_num [RatInterval.Contains, toRat, halfValue,
      denominator, scale, scaleNat, precision]⟩

noncomputable def oneCertified :
    CertifiedValue (fun _point : Domain => (1 : ℝ)) :=
  ⟨one, fun _point => by
    norm_num [RatInterval.Contains, toRat,
      denominator, scale, scaleNat, precision]⟩

noncomputable def negMidpointCertified :=
  CertifiedValue.negFixedStep midpointCertified midpointNeg midpoint_neg_fixed

noncomputable def deltaCertified :=
  CertifiedValue.addFixedStep nCertified negMidpointCertified delta delta_add_fixed

noncomputable def deltaSquaredCertified :=
  CertifiedValue.sqrFixedStep deltaCertified deltaSquared delta_squared_fixed

noncomputable def weightedSquareCertified :=
  CertifiedValue.mulFixedStep coefficientCertified deltaSquaredCertified
    weightedSquare weighted_square_fixed

noncomputable def halfWeightedSquareCertified :=
  CertifiedValue.mulFixedStep halfCertified weightedSquareCertified
    halfWeightedSquare half_weighted_square_mul_fixed

noncomputable def resultCertified :=
  CertifiedValue.addFixedStep oneCertified halfWeightedSquareCertified
    result result_fixed

noncomputable def zeroCertified :
    CertifiedValue (fun _point : Domain => (0 : ℝ)) :=
  ⟨zero, fun _point => by
    norm_num [RatInterval.Contains, toRat, denominator, scale, scaleNat, precision]⟩

noncomputable def nJet : ExactAD2 Domain where
  v point := point.1
  n _point := 1
  x _point := 0
  nn _point := 0
  nx _point := 0
  xx _point := 0

noncomputable def coefficientJet : ExactAD2 Domain where
  v _point := coefficientValue
  n _point := 0
  x _point := 0
  nn _point := 0
  nx _point := 0
  xx _point := 0

noncomputable def nCertifiedAD2 : CertifiedAD2 nJet :=
  ⟨nVariableAD2, nCertified.encloses, oneCertified.encloses,
    zeroCertified.encloses, zeroCertified.encloses,
    zeroCertified.encloses, zeroCertified.encloses⟩

noncomputable def coefficientCertifiedAD2 : CertifiedAD2 coefficientJet :=
  ⟨coefficientConstantAD2, coefficientCertified.encloses, zeroCertified.encloses,
    zeroCertified.encloses, zeroCertified.encloses,
    zeroCertified.encloses, zeroCertified.encloses⟩

noncomputable def productCertifiedAD2 :=
  CertifiedAD2.mulFixedStep nCertifiedAD2 coefficientCertifiedAD2
    nTimesCoefficientAD2 ad2_product_fixed

noncomputable def inverseNCertifiedAD2 :=
  CertifiedAD2.invFixedStep nCertifiedAD2 inverseNAD2 ad2_inverse_fixed

noncomputable def coefficientDivNCertifiedAD2 :=
  CertifiedAD2.divFixedStep coefficientCertifiedAD2 nCertifiedAD2
    coefficientDivNAD2 ad2_division_fixed

noncomputable def fragmentValue (point : Domain) : ℝ :=
  1 + halfValue * (coefficientValue * (point.1 + -midpointValue) ^ 2)

/-- Kernel theorem for the actual row-0 centered arithmetic fragment. -/
theorem compact_fragment_encloses (point : Domain) :
    (toRat result).Contains (fragmentValue point) := by
  exact resultCertified.encloses point

/-- The independent reciprocal edge is checked with the same compact format. -/
theorem compact_inverse_encloses (point : Domain) :
    (toRat inverseN).Contains point.1⁻¹ := by
  exact (CertifiedValue.invFixedStep nCertified inverseN inverse_n_fixed).encloses point

/-- One opaque equality checks the complete six-component AD2 product. -/
theorem compact_ad2_product_value_encloses (point : Domain) :
    (toRat nTimesCoefficient).Contains
      ((ExactAD2.mul nJet coefficientJet).v point) := by
  exact productCertifiedAD2.v point

theorem compact_ad2_product_n_encloses (point : Domain) :
    (toRat coefficient).Contains
      ((ExactAD2.mul nJet coefficientJet).n point) := by
  exact productCertifiedAD2.n point

theorem compact_ad2_inverse_nn_encloses (point : Domain) :
    (toRat inverseNSecondDerivative).Contains
      ((ExactAD2.inv nJet).nn point) := by
  exact inverseNCertifiedAD2.nn point

theorem compact_ad2_division_value_encloses (point : Domain) :
    (toRat coefficientDivNValue).Contains
      ((ExactAD2.div coefficientJet nJet).v point) := by
  exact coefficientDivNCertifiedAD2.v point

#print axioms compact_fragment_encloses
#print axioms compact_inverse_encloses
#print axioms compact_ad2_product_value_encloses
#print axioms compact_ad2_inverse_nn_encloses
#print axioms compact_ad2_division_value_encloses

end BryantVerification.Generated.MPFICompactCertificateRepresentative
