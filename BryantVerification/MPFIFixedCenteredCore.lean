import BryantVerification.MPFICenteredTaylorReplay

/-!
# Fixed-dyadic replay core for the centered AD2 evaluator

This is a transparent, executable transcription of the arithmetic shape used
by `external/mpfi_reproducer/code/mpfi_spline_certificate.cpp`.  Every finite
binary64 input used by the replay is embedded exactly at precision `2^-96`;
multiplication and reciprocal round outward with Euclidean integer division.

The generated modules built on this core retain the coefficient words and the
cell address.  Thus a successful Boolean fit is stronger than merely copying
the printed output interval: it recomputes the centered range from the local
spline payload.  Semantic connection to the exact frozen atlas is kept as a
separate proof object below, so this module does not claim MPFI provenance or
knot continuity.
-/

namespace BryantVerification.MPFIKernel.MPFIFixedCentered

open MPFIRowFormat MPFIEvaluator

abbrev precision : Nat := 96
abbrev scaleNat : Nat := 2 ^ precision
abbrev scale : Int := (scaleNat : Int)
abbrev scaleSquared : Int := scale * scale

/-- An interval whose endpoints denote `lower / 2^96` and `upper / 2^96`. -/
structure Interval where
  lower : Int
  upper : Int
  deriving DecidableEq, Repr

namespace Interval

abbrev pointRaw (value : Int) : Interval := ⟨value, value⟩
abbrev zero : Interval := pointRaw 0
abbrev one : Interval := pointRaw scale

def pointDyadic (mantissa : Int) (sourcePrecision : Nat) : Option Interval :=
  if _h : sourcePrecision ≤ precision then
    some (pointRaw (mantissa * (2 : Int) ^ (precision - sourcePrecision)))
  else
    none

def add (left right : Interval) : Interval :=
  ⟨left.lower + right.lower, left.upper + right.upper⟩

def neg (value : Interval) : Interval := ⟨-value.upper, -value.lower⟩

def sub (left right : Interval) : Interval :=
  ⟨left.lower - right.upper, left.upper - right.lower⟩

abbrev floorDiv (numerator denominator : Int) : Int := numerator / denominator
abbrev ceilDiv (numerator denominator : Int) : Int :=
  -((-numerator) / denominator)

def mul (left right : Interval) : Interval :=
  let p00 := left.lower * right.lower
  let p01 := left.lower * right.upper
  let p10 := left.upper * right.lower
  let p11 := left.upper * right.upper
  let lowerProduct := min (min p00 p01) (min p10 p11)
  let upperProduct := max (max p00 p01) (max p10 p11)
  ⟨floorDiv lowerProduct scale, ceilDiv upperProduct scale⟩

/-- Dependency-aware square, used exactly at the MPFI `sqr` call sites. -/
def sqr (value : Interval) : Interval :=
  let lowerProduct :=
    if value.lower ≤ 0 && 0 ≤ value.upper then 0
    else min (value.lower * value.lower) (value.upper * value.upper)
  let upperProduct :=
    max (value.lower * value.lower) (value.upper * value.upper)
  ⟨floorDiv lowerProduct scale, ceilDiv upperProduct scale⟩

/-- Outward reciprocal.  Both denominators passed to `floorDiv`/`ceilDiv`
are positive, including the negative-interval branch. -/
def inv? (value : Interval) : Option Interval :=
  if 0 < value.lower then
    some ⟨floorDiv scaleSquared value.upper,
      ceilDiv scaleSquared value.lower⟩
  else if value.upper < 0 then
    some ⟨floorDiv (-scaleSquared) (-value.upper),
      ceilDiv (-scaleSquared) (-value.lower)⟩
  else
    none

def half (value : Interval) : Interval :=
  ⟨floorDiv value.lower 2, ceilDiv value.upper 2⟩

end Interval

/-- Exact fixed-precision embedding of a normal finite binary64 word.  Zero
is admitted separately.  All knots, coefficients, row endpoints, and stored
midpoints in the current artifact lie in this supported range. -/
def binary64Fixed? (bits : Nat) : Option Int :=
  let sign := bits / 2 ^ 63
  let exponentBits := (bits / 2 ^ 52) % 2 ^ 11
  let fraction := bits % 2 ^ 52
  if exponentBits = 0 then
    if fraction = 0 then some 0 else none
  else if exponentBits < 2 ^ 11 - 1 && 1075 ≤ exponentBits + precision then
    let significand : Nat := 2 ^ 52 + fraction
    let signed : Int := if sign = 0 then significand else -(significand : Int)
    some (signed * (2 : Int) ^ (exponentBits + precision - 1075))
  else
    none

def intervalOfBits? (lowerBits upperBits : Nat) : Option Interval := do
  let lower ← binary64Fixed? lowerBits
  let upper ← binary64Fixed? upperBits
  pure ⟨lower, upper⟩

def pointOfBits? (bits : Nat) : Option Interval := do
  let value ← binary64Fixed? bits
  pure (Interval.pointRaw value)

/-- Value, two first partials, and the symmetric Hessian entries. -/
structure AD2 where
  v : Interval
  n : Interval
  x : Interval
  nn : Interval
  nx : Interval
  xx : Interval
  deriving DecidableEq, Repr

namespace AD2

abbrev zero : AD2 := ⟨Interval.zero, Interval.zero, Interval.zero,
  Interval.zero, Interval.zero, Interval.zero⟩

def constRaw (value : Interval) : AD2 :=
  ⟨value, Interval.zero, Interval.zero, Interval.zero, Interval.zero,
    Interval.zero⟩

def constBits? (bits : Nat) : Option AD2 :=
  return constRaw (← pointOfBits? bits)

def constDyadic? (mantissa : Int) (sourcePrecision : Nat := 0) : Option AD2 :=
  return constRaw (← Interval.pointDyadic mantissa sourcePrecision)

def variableBits? (lowerBits upperBits : Nat) (axis : Nat) : Option AD2 := do
  let value ← intervalOfBits? lowerBits upperBits
  pure ⟨value,
    if axis = 0 then Interval.one else Interval.zero,
    if axis = 1 then Interval.one else Interval.zero,
    Interval.zero, Interval.zero, Interval.zero⟩

def add (a b : AD2) : AD2 :=
  ⟨Interval.add a.v b.v, Interval.add a.n b.n, Interval.add a.x b.x,
   Interval.add a.nn b.nn, Interval.add a.nx b.nx,
   Interval.add a.xx b.xx⟩

def neg (a : AD2) : AD2 :=
  ⟨Interval.neg a.v, Interval.neg a.n, Interval.neg a.x,
   Interval.neg a.nn, Interval.neg a.nx, Interval.neg a.xx⟩

def sub (a b : AD2) : AD2 :=
  ⟨Interval.sub a.v b.v, Interval.sub a.n b.n, Interval.sub a.x b.x,
   Interval.sub a.nn b.nn, Interval.sub a.nx b.nx,
   Interval.sub a.xx b.xx⟩

def mul (a b : AD2) : AD2 :=
  let v := Interval.mul a.v b.v
  let n := Interval.add (Interval.mul a.n b.v) (Interval.mul a.v b.n)
  let x := Interval.add (Interval.mul a.x b.v) (Interval.mul a.v b.x)
  let nn := Interval.add
    (Interval.add (Interval.mul a.nn b.v)
      (Interval.mul (Interval.mul a.n b.n) (Interval.pointRaw (2 * scale))))
    (Interval.mul a.v b.nn)
  let nx := Interval.add
    (Interval.add
      (Interval.add (Interval.mul a.nx b.v) (Interval.mul a.n b.x))
      (Interval.mul a.x b.n))
    (Interval.mul a.v b.nx)
  let xx := Interval.add
    (Interval.add (Interval.mul a.xx b.v)
      (Interval.mul (Interval.mul a.x b.x) (Interval.pointRaw (2 * scale))))
    (Interval.mul a.v b.xx)
  ⟨v, n, x, nn, nx, xx⟩

def mulDyadic? (a : AD2) (mantissa : Int)
    (sourcePrecision : Nat := 0) : Option AD2 := do
  let scalar ← Interval.pointDyadic mantissa sourcePrecision
  pure ⟨Interval.mul a.v scalar, Interval.mul a.n scalar,
    Interval.mul a.x scalar, Interval.mul a.nn scalar,
    Interval.mul a.nx scalar, Interval.mul a.xx scalar⟩

def addDyadic? (a : AD2) (mantissa : Int)
    (sourcePrecision : Nat := 0) : Option AD2 := do
  let scalar ← Interval.pointDyadic mantissa sourcePrecision
  pure { a with v := Interval.add a.v scalar }

def subDyadic? (a : AD2) (mantissa : Int)
    (sourcePrecision : Nat := 0) : Option AD2 := do
  let scalar ← Interval.pointDyadic mantissa sourcePrecision
  pure { a with v := Interval.sub a.v scalar }

def dyadicSub? (mantissa : Int) (a : AD2)
    (sourcePrecision : Nat := 0) : Option AD2 := do
  let scalar ← Interval.pointDyadic mantissa sourcePrecision
  pure ⟨Interval.sub scalar a.v, Interval.neg a.n, Interval.neg a.x,
    Interval.neg a.nn, Interval.neg a.nx, Interval.neg a.xx⟩

def inv? (a : AD2) : Option AD2 := do
  let inverse ← Interval.inv? a.v
  let inverse2 := Interval.sqr inverse
  let inverse3 := Interval.mul inverse2 inverse
  let n := Interval.neg (Interval.mul a.n inverse2)
  let x := Interval.neg (Interval.mul a.x inverse2)
  let two := Interval.pointRaw (2 * scale)
  let nn := Interval.sub
    (Interval.mul (Interval.mul (Interval.sqr a.n) inverse3) two)
    (Interval.mul a.nn inverse2)
  let nx := Interval.sub
    (Interval.mul (Interval.mul (Interval.mul a.n a.x) inverse3) two)
    (Interval.mul a.nx inverse2)
  let xx := Interval.sub
    (Interval.mul (Interval.mul (Interval.sqr a.x) inverse3) two)
    (Interval.mul a.xx inverse2)
  pure ⟨inverse, n, x, nn, nx, xx⟩

def div? (a b : AD2) : Option AD2 := return mul a (← inv? b)
def sqr (a : AD2) : AD2 := mul a a
def dyadicDiv? (mantissa : Int) (a : AD2)
    (sourcePrecision : Nat := 0) : Option AD2 :=
  return ← div? (← constDyadic? mantissa sourcePrecision) a

end AD2

/-- The 24 coefficient words for one `(nCell, coordinateCell)` block, in
the C++ order `a * 6 + k`, together with that coordinate cell's left knot. -/
structure SplineCellBits where
  coordinateKnotBits : Nat
  coefficientBits : List Nat
  deriving DecidableEq, Repr

/-- All local atlas input needed by one row.  `none` corresponds to a chart
that does not use that side of the atlas. -/
structure LocalAtlasBits where
  nKnotBits : Nat
  tip : Option SplineCellBits
  tail : Option SplineCellBits
  deriving DecidableEq, Repr

/-- Address retained independently of the local coefficient payload. -/
structure LocalAddress where
  nCell : Nat
  coordinateCell : Nat
  coordinateCell2 : Option Nat
  deriving DecidableEq, Repr

/-- Exact chart and indices of the polynomial used by the semantic evaluator. -/
def LocalAddress.matches (chart : Nat) (raw : LocalAddress) : CellAddress → Prop
  | .tip n x => chart = 0 ∧ raw = ⟨n.val, x.val, none⟩
  | .blend n x z => chart = 1 ∧ raw = ⟨n.val, x.val, some z.val⟩
  | .tail n z => chart = 2 ∧ raw = ⟨n.val, z.val, none⟩

def SplineCellBits.coefficient? (cell : SplineCellBits)
    (a k : Nat) : Option AD2 := do
  let bits ← cell.coefficientBits[a * 6 + k]?
  AD2.constBits? bits

structure QuinticCoefficients where
  c0 : AD2
  c1 : AD2
  c2 : AD2
  c3 : AD2
  c4 : AD2
  c5 : AD2

def loadCoefficients? (atlas : LocalAtlasBits) (cell : SplineCellBits)
    (n : AD2) : Option QuinticCoefficients := do
  let knot ← AD2.constBits? atlas.nKnotBits
  let dn := AD2.sub n knot
  let build (k : Nat) : Option AD2 := do
    let a0 ← cell.coefficient? 0 k
    let a1 ← cell.coefficient? 1 k
    let a2 ← cell.coefficient? 2 k
    let a3 ← cell.coefficient? 3 k
    pure (AD2.add (AD2.mul (AD2.add (AD2.mul
      (AD2.add (AD2.mul a0 dn) a1) dn) a2) dn) a3)
  pure ⟨← build 0, ← build 1, ← build 2,
    ← build 3, ← build 4, ← build 5⟩

structure QuinticJet where
  value : AD2
  first : AD2
  second : AD2

def quintic? (coefficients : QuinticCoefficients) (delta : AD2) :
    Option QuinticJet := do
  let value := AD2.add (AD2.mul
    (AD2.add (AD2.mul
      (AD2.add (AD2.mul
        (AD2.add (AD2.mul
          (AD2.add (AD2.mul coefficients.c0 delta) coefficients.c1)
          delta) coefficients.c2)
        delta) coefficients.c3)
      delta) coefficients.c4)
    delta) coefficients.c5
  let first ← AD2.mulDyadic? coefficients.c0 5
  let first := AD2.add (AD2.mul first delta) (← AD2.mulDyadic? coefficients.c1 4)
  let first := AD2.add (AD2.mul first delta) (← AD2.mulDyadic? coefficients.c2 3)
  let first := AD2.add (AD2.mul first delta) (← AD2.mulDyadic? coefficients.c3 2)
  let first := AD2.add (AD2.mul first delta) coefficients.c4
  let second ← AD2.mulDyadic? coefficients.c0 20
  let second := AD2.add (AD2.mul second delta) (← AD2.mulDyadic? coefficients.c1 12)
  let second := AD2.add (AD2.mul second delta) (← AD2.mulDyadic? coefficients.c2 6)
  let second := AD2.add (AD2.mul second delta) (← AD2.mulDyadic? coefficients.c3 2)
  pure ⟨value, first, second⟩

def splineJet? (atlas : LocalAtlasBits) (cell : SplineCellBits)
    (n coordinate : AD2) : Option QuinticJet := do
  let knot ← AD2.constBits? cell.coordinateKnotBits
  quintic? (← loadCoefficients? atlas cell n) (AD2.sub coordinate knot)

structure State where
  h : AD2
  hp : AD2
  hpp : AD2
  auxiliary : AD2
  auxiliaryFirst : AD2
  auxiliarySecond : AD2

def sigma? (n : AD2) : Option AD2 := do
  let nm2 ← AD2.subDyadic? n 2
  let nm1 ← AD2.subDyadic? n 1
  AD2.div? (AD2.neg (AD2.sqr nm2)) (AD2.mul n nm1)

def b1? (n : AD2) : Option AD2 := do
  AD2.div? (← AD2.dyadicSub? 5 n) (← AD2.subDyadic? n 2)

def tipState? (atlas : LocalAtlasBits) (n x : AD2) : Option State := do
  let cell ← atlas.tip
  let jet ← splineJet? atlas cell n x
  let sigma ← sigma? n
  let x2 := AD2.sqr x
  let h := AD2.add (AD2.add (← AD2.constDyadic? 1) (AD2.mul sigma x))
    (AD2.mul x2 jet.value)
  let hp := AD2.add sigma (AD2.add
    (← AD2.mulDyadic? (AD2.mul x jet.value) 2)
    (AD2.mul x2 jet.first))
  let hpp := AD2.add (← AD2.mulDyadic? jet.value 2) (AD2.add
    (← AD2.mulDyadic? (AD2.mul x jet.first) 4)
    (AD2.mul x2 jet.second))
  pure ⟨h, hp, hpp, jet.value, sigma, AD2.zero⟩

def tailState? (atlas : LocalAtlasBits) (n z : AD2) : Option State := do
  let cell ← atlas.tail
  let jet ← splineJet? atlas cell n z
  let b1 ← b1? n
  let z2 := AD2.sqr z
  let capH := AD2.add (AD2.add (← AD2.constDyadic? 1) (AD2.mul b1 z))
    (AD2.mul z2 jet.value)
  let hz := AD2.add b1 (AD2.add
    (← AD2.mulDyadic? (AD2.mul z jet.value) 2)
    (AD2.mul z2 jet.first))
  let hzz := AD2.add (← AD2.mulDyadic? jet.value 2) (AD2.add
    (← AD2.mulDyadic? (AD2.mul z jet.first) 4)
    (AD2.mul z2 jet.second))
  let h := AD2.mul z capH
  let hp := AD2.neg (AD2.mul z2 (AD2.add capH (AD2.mul z hz)))
  let z3 := AD2.mul z2 z
  let z4 := AD2.sqr z2
  let z5 := AD2.mul z4 z
  let hpp := AD2.add (← AD2.mulDyadic? (AD2.mul z3 capH) 2) (AD2.add
    (← AD2.mulDyadic? (AD2.mul z4 hz) 4) (AD2.mul z5 hzz))
  pure ⟨h, hp, hpp, capH, hz, hzz⟩

structure Outputs where
  residual : AD2
  invariantError : AD2
  h : AD2
  hp : AD2
  kRad : AD2
  kOrb : AD2

def commonTipLikeOutputs? (n coordinate h hp hpp u : AD2) :
    Option Outputs := do
  let m ← AD2.subDyadic? n 2
  let m2 := AD2.sqr m
  let raw := AD2.sub (AD2.sub
    (← AD2.mulDyadic? (AD2.mul (AD2.mul (AD2.sqr coordinate) h) hpp) 2)
    (AD2.mul (AD2.mul m h) (← AD2.subDyadic? h 1)))
    (AD2.mul (AD2.mul coordinate hp)
      (AD2.sub (AD2.mul coordinate hp) m))
  let residual ← AD2.div?
    (AD2.mul (AD2.sqr (← AD2.addDyadic? coordinate 1)) raw) m
  let kRad ← AD2.div? (AD2.neg hp) m2
  let kOrb ← AD2.div? u m2
  let nm1 ← AD2.subDyadic? n 1
  let scalar := AD2.add (← AD2.mulDyadic? (AD2.mul nm1 kRad) 2)
    (AD2.mul (AD2.mul nm1 m) kOrb)
  let phi ← AD2.div?
    (AD2.mul coordinate (AD2.sqr (AD2.sub (AD2.mul m u) hp)))
    (AD2.mul m2 h)
  pure ⟨residual, ← AD2.subDyadic? (AD2.add scalar phi) 1,
    h, hp, kRad, kOrb⟩

/-- Quintic interpolation weights and their first two derivatives on the overlap. -/
structure BlendWeights where
  w : AD2
  oneMinusW : AD2
  w1 : AD2
  w2 : AD2

def blendWeights? (coordinate : AD2) : Option BlendWeights := do
  let s ← AD2.mulDyadic? (← AD2.subDyadic? coordinate 8) 1 2
  let s2 := AD2.sqr s
  let s3 := AD2.mul s2 s
  let inner := AD2.add (← AD2.constDyadic? 10) (AD2.add
    (← AD2.mulDyadic? s (-15)) (← AD2.mulDyadic? s2 6))
  let w := AD2.mul s3 inner
  let sm1 ← AD2.subDyadic? s 1
  let w1 ← AD2.mulDyadic? (AD2.mul s2 (AD2.sqr sm1)) 15 1
  let w2 ← AD2.mulDyadic?
    (AD2.mul (AD2.mul s sm1) (← AD2.subDyadic? (← AD2.mulDyadic? s 2) 1))
    15 2
  let oneMinusW ← AD2.dyadicSub? 1 w
  pure ⟨w, oneMinusW, w1, w2⟩

structure BlendProfile where
  h : AD2
  hp : AD2
  hpp : AD2

def blendProfile? (weights : BlendWeights) (tip tail : State) : Option BlendProfile := do
  let h := AD2.add (AD2.mul weights.oneMinusW tip.h) (AD2.mul weights.w tail.h)
  let hp := AD2.add
    (AD2.add (AD2.mul weights.oneMinusW tip.hp) (AD2.mul weights.w tail.hp))
    (AD2.mul weights.w1 (AD2.sub tail.h tip.h))
  let hpp := AD2.add
    (AD2.add (AD2.mul weights.oneMinusW tip.hpp) (AD2.mul weights.w tail.hpp))
    (AD2.add
      (← AD2.mulDyadic? (AD2.mul weights.w1 (AD2.sub tail.hp tip.hp)) 2)
      (AD2.mul weights.w2 (AD2.sub tail.h tip.h)))
  pure ⟨h, hp, hpp⟩

def outputs? (chart : Nat) (atlas : LocalAtlasBits)
    (n coordinate : AD2) : Option Outputs := do
  if chart = 0 then
    let state ← tipState? atlas n coordinate
    let sigma ← sigma? n
    let u := AD2.sub (AD2.neg sigma) (AD2.mul coordinate state.auxiliary)
    commonTipLikeOutputs? n coordinate state.h state.hp state.hpp u
  else if chart = 2 then
    let state ← tailState? atlas n coordinate
    let m ← AD2.subDyadic? n 2
    let m2 := AD2.sqr m
    let z2 := AD2.sqr coordinate
    let core := AD2.sub (AD2.add (AD2.add
      (← AD2.mulDyadic?
        (AD2.mul (AD2.mul z2 state.auxiliary) state.auxiliarySecond) 2)
      (← AD2.mulDyadic?
        (AD2.mul (AD2.mul coordinate state.auxiliary) state.auxiliaryFirst) 6))
      (AD2.mul (← AD2.dyadicSub? 5 n) (AD2.sqr state.auxiliary)))
      (AD2.add (AD2.mul m state.auxiliaryFirst)
        (AD2.mul z2 (AD2.sqr state.auxiliaryFirst)))
    let residual ← AD2.div?
      (AD2.mul (AD2.sqr (← AD2.addDyadic? coordinate 1)) core) m
    let kRad ← AD2.div? (AD2.neg state.hp) m2
    let u := AD2.sub coordinate (AD2.mul z2 state.auxiliary)
    let kOrb ← AD2.div? u m2
    let nm1 ← AD2.subDyadic? n 1
    let scalar := AD2.add (← AD2.mulDyadic? (AD2.mul nm1 kRad) 2)
      (AD2.mul (AD2.mul nm1 m) kOrb)
    let oneMinusM ← AD2.dyadicSub? 1 m
    let inside := AD2.add m (AD2.mul coordinate
      (AD2.add (AD2.mul oneMinusM state.auxiliary)
        (AD2.mul coordinate state.auxiliaryFirst)))
    let phi ← AD2.div? (AD2.sqr inside) (AD2.mul m2 state.auxiliary)
    pure ⟨residual, ← AD2.subDyadic? (AD2.add scalar phi) 1,
      state.h, state.hp, kRad, kOrb⟩
  else if chart = 1 then
    let tip ← tipState? atlas n coordinate
    let z ← AD2.dyadicDiv? 1 coordinate
    let tail ← tailState? atlas n z
    let weights ← blendWeights? coordinate
    let profile ← blendProfile? weights tip tail
    let u ← AD2.div? (← AD2.dyadicSub? 1 profile.h) coordinate
    commonTipLikeOutputs? n coordinate profile.h profile.hp profile.hpp u
  else
    none

structure ReplayInput where
  row : RawRow
  address : LocalAddress
  nMidpointBits : Nat
  coordinateMidpointBits : Nat
  atlas : LocalAtlasBits
  deriving DecidableEq, Repr

/-- Evaluation rectangle and the two host-rounded binary64 centers used by
the centered formula.  A boundary replay may use a face/sliver rectangle
while retaining the original row's six output ranges. -/
structure EvaluationDomainBits where
  nLowerBits : Nat
  nUpperBits : Nat
  coordinateLowerBits : Nat
  coordinateUpperBits : Nat
  nMidpointBits : Nat
  coordinateMidpointBits : Nat
  deriving DecidableEq, Repr

def ReplayInput.defaultDomain (input : ReplayInput) : EvaluationDomainBits :=
  ⟨input.row.nLowerBits, input.row.nUpperBits,
    input.row.coordinateLowerBits, input.row.coordinateUpperBits,
    input.nMidpointBits, input.coordinateMidpointBits⟩

def centeredRange (full midpoint : AD2) (dn dc dn2 dc2 dnc : Interval) :
    Interval :=
  let linear := Interval.add midpoint.v (Interval.add
    (Interval.mul midpoint.n dn) (Interval.mul midpoint.x dc))
  let remainder := Interval.add
    (Interval.half (Interval.mul full.nn dn2))
    (Interval.add (Interval.mul full.nx dnc)
      (Interval.half (Interval.mul full.xx dc2)))
  Interval.add linear remainder

structure CenteredOutputs where
  residual : Interval
  invariantError : Interval
  h : Interval
  hp : Interval
  kRad : Interval
  kOrb : Interval
  deriving DecidableEq, Repr

def replayOn? (input : ReplayInput) (domain : EvaluationDomainBits) :
    Option CenteredOutputs := do
  let fullN ← AD2.variableBits? domain.nLowerBits domain.nUpperBits 0
  let fullCoordinate ← AD2.variableBits? domain.coordinateLowerBits
    domain.coordinateUpperBits 1
  let midpointN ← AD2.variableBits? domain.nMidpointBits domain.nMidpointBits 0
  let midpointCoordinate ← AD2.variableBits? domain.coordinateMidpointBits
    domain.coordinateMidpointBits 1
  let full ← outputs? input.row.chart input.atlas fullN fullCoordinate
  let midpoint ← outputs? input.row.chart input.atlas midpointN midpointCoordinate
  let nDomain ← intervalOfBits? domain.nLowerBits domain.nUpperBits
  let coordinateDomain ← intervalOfBits? domain.coordinateLowerBits
    domain.coordinateUpperBits
  let nMidpoint ← pointOfBits? domain.nMidpointBits
  let coordinateMidpoint ← pointOfBits? domain.coordinateMidpointBits
  let dn := Interval.sub nDomain nMidpoint
  let dc := Interval.sub coordinateDomain coordinateMidpoint
  let dn2 := Interval.sqr dn
  let dc2 := Interval.sqr dc
  let dnc := Interval.mul dn dc
  pure ⟨centeredRange full.residual midpoint.residual dn dc dn2 dc2 dnc,
    centeredRange full.invariantError midpoint.invariantError dn dc dn2 dc2 dnc,
    centeredRange full.h midpoint.h dn dc dn2 dc2 dnc,
    centeredRange full.hp midpoint.hp dn dc dn2 dc2 dnc,
    centeredRange full.kRad midpoint.kRad dn dc dn2 dc2 dnc,
    centeredRange full.kOrb midpoint.kOrb dn dc dn2 dc2 dnc⟩

def replay? (input : ReplayInput) : Option CenteredOutputs :=
  replayOn? input input.defaultDomain

abbrev intervalFitsBitsB (value : Interval) (lowerBits upperBits : Nat) : Bool :=
  match binary64Fixed? lowerBits, binary64Fixed? upperBits with
  | some lower, some upper => decide (lower ≤ value.lower) &&
      decide (value.upper ≤ upper)
  | _, _ => false

def CenteredOutputs.fitsRowB (outputs : CenteredOutputs) (row : RawRow) : Bool :=
  intervalFitsBitsB outputs.residual row.residualLowerBits row.residualUpperBits &&
  intervalFitsBitsB outputs.invariantError row.invariantLowerBits row.invariantUpperBits &&
  intervalFitsBitsB outputs.h row.hLowerBits row.hUpperBits &&
  intervalFitsBitsB outputs.hp row.hXiLowerBits row.hXiUpperBits &&
  intervalFitsBitsB outputs.kRad row.kRadLowerBits row.kRadUpperBits &&
  intervalFitsBitsB outputs.kOrb row.kOrbLowerBits row.kOrbUpperBits

def replayFitsB (input : ReplayInput) : Bool :=
  match replay? input with
  | some outputs => outputs.fitsRowB input.row
  | none => false

structure BoundaryReplayInput where
  input : ReplayInput
  domain : EvaluationDomainBits
  deriving DecidableEq, Repr

def boundaryReplayFitsB (boundary : BoundaryReplayInput) : Bool :=
  match replayOn? boundary.input boundary.domain with
  | some outputs => outputs.fitsRowB boundary.input.row
  | none => false

/-! ## Honest semantic handoff

The finite checker above does not by itself identify the local words with a
global `ExactSplinePayload`, nor prove the two-variable Taylor theorem.  The
following structure records exactly those remaining mathematical facts.  A
generated `replayFitsB = true` theorem may be combined with an instance of
this structure, but cannot manufacture one.
-/

/-- Semantic obligations that turn one fixed replay into the previously
proved `CenteredRowProgramCertificate`.  This is deliberately a proposition,
not a Boolean assertion about the external binary file. -/
structure SemanticBridge (payload : ExactSplinePayload)
    (input : ReplayInput) where
  address : CellAddress
  addressMatches : input.address.matches input.row.chart address
  certificate : CenteredRowProgramCertificate
    ⟨(ExactSplineProgram.outputs payload address).observables⟩ input.row.toBox

theorem SemanticBridge.enclosesProgram
    {payload : ExactSplinePayload} {input : ReplayInput}
    (bridge : SemanticBridge payload input)
    (point : FrozenAtlasPoint) (hcover : Covers input.row.toBox point) :
    input.row.toBox.Encloses
      ⟨(ExactSplineProgram.outputs payload bridge.address).observables⟩ point :=
  bridge.certificate.encloses point hcover

/-! ## Piecewise boundary handoff

Exact PPoly cells are not assumed to agree at knots.  Boundary cells are
therefore replayed on their actual selector face or one-ULP halo sliver. -/

def withDomainBox (box : MPFIBox) (domain : MPFIChart) : MPFIBox :=
  { box with domain := domain }

@[simp] theorem withDomainBox_encloses
    (box : MPFIBox) (domain : MPFIChart) (atlas : FrozenAtlas)
    (point : FrozenAtlasPoint) :
    (withDomainBox box domain).Encloses atlas point ↔ box.Encloses atlas point := by
  rfl

/-- One neighboring program replayed only on the face/sliver where the
half-open selector can choose it. -/
structure CenteredBoundaryCaseCertificate (payload : ExactSplinePayload)
    (box : MPFIBox) where
  address : CellAddress
  domain : MPFIChart
  replay : CenteredRowProgramCertificate
    ⟨(ExactSplineProgram.outputs payload address).observables⟩
    (withDomainBox box domain)

/-- Finite piecewise replacement for a false exact-continuity assumption.
`complete` is a selector-coverage fact; arithmetic lives in each centered
case replay. -/
structure CenteredBoundaryFamilyCertificate (payload : ExactSplinePayload)
    (select : FrozenAtlasPoint → CellAddress) (box : MPFIBox)
    (primary : CellAddress) where
  cases : List (CenteredBoundaryCaseCertificate payload box)
  complete : ∀ point, Covers box point → select point ≠ primary →
    ∃ boundary ∈ cases,
      select point = boundary.address ∧
      Covers (withDomainBox box boundary.domain) point

theorem CenteredBoundaryFamilyCertificate.compatible
    {payload : ExactSplinePayload} {select : FrozenAtlasPoint → CellAddress}
    {box : MPFIBox} {primary : CellAddress}
    (family : CenteredBoundaryFamilyCertificate payload select box primary) :
    CenteredBoundaryCompatible payload select box primary := by
  intro point hcover hnotPrimary
  rcases family.complete point hcover hnotPrimary with
    ⟨boundary, _hmem, hselected, hboundaryCover⟩
  have hencloses := boundary.replay.encloses point hboundaryCover
  simpa [withDomainBox, exactFrozenAtlas,
    MPFIBox.Encloses, hselected,
    ExactSplineProgram.ObservableExprs.observables] using hencloses

end BryantVerification.MPFIKernel.MPFIFixedCentered
