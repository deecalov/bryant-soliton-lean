import BryantVerification.MPFIEvaluatorSemantics
import BryantVerification.Generated.MPFIRowChunks.Chunk000
import BryantVerification.Generated.MPFIEvaluatorChunks.Chunk000
import BryantVerification.Generated.MPFIRowChunks.Chunk053
import BryantVerification.Generated.MPFIEvaluatorChunks.Chunk053
import BryantVerification.Generated.MPFIRowChunks.Chunk174
import BryantVerification.Generated.MPFIEvaluatorChunks.Chunk174

/-! Generated bindings for one exact midpoint evaluator obligation in every chart.

The generator emits the exact atlas coefficient payload needed by these three
rows, but intentionally leaves the potentially expensive rational interval
normalization as an explicit `intervalEval` premise.  No external arithmetic is
silently promoted to a Lean theorem. -/

namespace BryantVerification.MPFIKernel.MPFIEvaluatorSamples

open MPFIRowFormat MPFIEvaluator
open BryantVerification.Generated

def sampleNKnot : Nat → ℚ
  | 0 => binary64RatFull 4613937818241073152
  | _ => 0

def sampleTipKnot : Nat → ℚ
  | 0 => binary64RatFull 0
  | 24 => binary64RatFull 4620158415226378650
  | _ => 0

def sampleTailKnot : Nat → ℚ
  | 1 => binary64RatFull 4567911030049346683
  | 49 => binary64RatFull 4593491475932811100
  | _ => 0

def sampleTipCoefficient : Nat → Nat → Nat → Nat → ℚ
  | 0, 0, 0, 24 => binary64RatFull 4546878303729959680
  | 0, 0, 1, 24 => binary64RatFull 13772097987573858176
  | 0, 0, 2, 24 => binary64RatFull 13768602952303704064
  | 0, 0, 3, 24 => binary64RatFull 4552580433721802752
  | 0, 0, 4, 24 => binary64RatFull 4553457189350277120
  | 0, 0, 5, 24 => binary64RatFull 13799214889934389248
  | 1, 0, 0, 24 => binary64RatFull 13749918029669906720
  | 1, 0, 1, 24 => binary64RatFull 13742937637854134656
  | 1, 0, 2, 24 => binary64RatFull 4534381794605147808
  | 1, 0, 3, 24 => binary64RatFull 4545724252770168192
  | 1, 0, 4, 24 => binary64RatFull 13787678907963058432
  | 1, 0, 5, 24 => binary64RatFull 4572632245024233472
  | 2, 0, 0, 24 => binary64RatFull 13726164043317581728
  | 2, 0, 1, 24 => binary64RatFull 4511524795148823560
  | 2, 0, 2, 24 => binary64RatFull 4518704534488873230
  | 2, 0, 3, 24 => binary64RatFull 4535737642932342944
  | 2, 0, 4, 24 => binary64RatFull 13786460278744912730
  | 2, 0, 5, 24 => binary64RatFull 4581409746239029400
  | 3, 0, 0, 24 => binary64RatFull 4481824151091741696
  | 3, 0, 1, 24 => binary64RatFull 13703110688426035200
  | 3, 0, 2, 24 => binary64RatFull 4506666052809379336
  | 3, 0, 3, 24 => binary64RatFull 4512449043427736518
  | 3, 0, 4, 24 => binary64RatFull 13777188793640764411
  | 3, 0, 5, 24 => binary64RatFull 4576362804005450041
  | 0, 0, 0, 0 => binary64RatFull 4887238625883656294
  | 0, 0, 1, 0 => binary64RatFull 14056695570469317373
  | 0, 0, 2, 0 => binary64RatFull 4770779112244028554
  | 0, 0, 3, 0 => binary64RatFull 13899376334313329268
  | 0, 0, 4, 0 => binary64RatFull 4624245634329899112
  | 0, 0, 5, 0 => binary64RatFull 13792977965904035840
  | 1, 0, 0, 0 => binary64RatFull 14087957850698525368
  | 1, 0, 1, 0 => binary64RatFull 4810667484296049957
  | 1, 0, 2, 0 => binary64RatFull 13971482228513247530
  | 1, 0, 3, 0 => binary64RatFull 4652988713456813685
  | 1, 0, 4, 0 => binary64RatFull 13824039533499382502
  | 1, 0, 5, 0 => binary64RatFull 4581178569359204608
  | 2, 0, 0, 0 => binary64RatFull 4831244205298422808
  | 2, 0, 1, 0 => binary64RatFull 14000762418127733389
  | 2, 0, 2, 0 => binary64RatFull 4715087905347615582
  | 2, 0, 3, 0 => binary64RatFull 13843181371150264400
  | 2, 0, 4, 0 => binary64RatFull 4559851398374806640
  | 2, 0, 5, 0 => binary64RatFull 4584090198430537662
  | 3, 0, 0, 0 => binary64RatFull 14015283807407773205
  | 3, 0, 1, 0 => binary64RatFull 4737978620966848774
  | 3, 0, 2, 0 => binary64RatFull 13898733225165503827
  | 3, 0, 3, 0 => binary64RatFull 13795957704475061897
  | 3, 0, 4, 0 => binary64RatFull 13776714044773530705
  | 3, 0, 5, 0 => binary64RatFull 4577558784374034570
  | _, _, _, _ => 0

def sampleTailCoefficient : Nat → Nat → Nat → Nat → ℚ
  | 0, 0, 0, 1 => binary64RatFull 13959624028995223552
  | 0, 0, 1, 1 => binary64RatFull 13936686296944214016
  | 0, 0, 2, 1 => binary64RatFull 13916431246958602240
  | 0, 0, 3, 1 => binary64RatFull 13896069105506877440
  | 0, 0, 4, 1 => binary64RatFull 13876515775420030976
  | 0, 0, 5, 1 => binary64RatFull 13857403860859387904
  | 1, 0, 0, 1 => binary64RatFull 4728906699395603936
  | 1, 0, 1, 1 => binary64RatFull 4706910881893341440
  | 1, 0, 2, 1 => binary64RatFull 4687197247782787008
  | 1, 0, 3, 1 => binary64RatFull 4667946935379570688
  | 1, 0, 4, 1 => binary64RatFull 4649536939899157120
  | 1, 0, 5, 1 => binary64RatFull 4631767114580174720
  | 2, 0, 0, 1 => binary64RatFull 13941868539083908478
  | 2, 0, 1, 1 => binary64RatFull 13921179853447903688
  | 2, 0, 2, 1 => binary64RatFull 13902652329650854954
  | 2, 0, 3, 1 => binary64RatFull 13884714881605523304
  | 2, 0, 4, 1 => binary64RatFull 13867565596782618444
  | 2, 0, 5, 1 => binary64RatFull 13851877356891635498
  | 3, 0, 0, 1 => binary64RatFull 4704344655085315664
  | 3, 0, 1, 1 => binary64RatFull 4684738417816770722
  | 3, 0, 2, 1 => binary64RatFull 4667068942710579724
  | 3, 0, 3, 1 => binary64RatFull 4650512617574227327
  | 3, 0, 4, 1 => binary64RatFull 4635327147499297390
  | 3, 0, 5, 1 => binary64RatFull 4621928821725569058
  | 0, 0, 0, 49 => binary64RatFull 14002332298340585472
  | 0, 0, 1, 49 => binary64RatFull 4744385097856352256
  | 0, 0, 2, 49 => binary64RatFull 4684178251995938816
  | 0, 0, 3, 49 => binary64RatFull 13909375360192014336
  | 0, 0, 4, 49 => binary64RatFull 4666611899304820736
  | 0, 0, 5, 49 => binary64RatFull 13865619598006353920
  | 1, 0, 0, 49 => binary64RatFull 4774557525838803648
  | 1, 0, 1, 49 => binary64RatFull 13963442961204606208
  | 1, 0, 2, 49 => binary64RatFull 4693782617225916416
  | 1, 0, 3, 49 => binary64RatFull 4680349283502688480
  | 1, 0, 4, 49 => binary64RatFull 13887198533820624128
  | 1, 0, 5, 49 => binary64RatFull 4642560217108520704
  | 2, 0, 0, 49 => binary64RatFull 13988261441863520084
  | 2, 0, 1, 49 => binary64RatFull 4730322696963811768
  | 2, 0, 2, 49 => binary64RatFull 13914047072163045848
  | 2, 0, 3, 49 => binary64RatFull 13890767512494681204
  | 2, 0, 4, 49 => binary64RatFull 4657430693296046776
  | 2, 0, 5, 49 => binary64RatFull 13862597054426407562
  | 3, 0, 0, 49 => binary64RatFull 13972483761306836764
  | 3, 0, 1, 49 => binary64RatFull 4714204870770909614
  | 3, 0, 2, 49 => binary64RatFull 4677424893261970782
  | 3, 0, 3, 49 => binary64RatFull 13880324135858045505
  | 3, 0, 4, 49 => binary64RatFull 13868467191717538964
  | 3, 0, 5, 49 => binary64RatFull 4631107244864641974
  | _, _, _, _ => 0

def samplePayload : ExactSplinePayload where
  nKnot := sampleNKnot
  tipKnot := sampleTipKnot
  tailKnot := sampleTailKnot
  tipCoefficient := sampleTipCoefficient
  tailCoefficient := sampleTailCoefficient

def midpointDomain (row : RawRow) (metadata : EvaluatorMetadata) : MPFIChart where
  chartId := row.chart
  nRange := ⟨binary64Rat metadata.nMidpointBits,
    binary64Rat metadata.nMidpointBits⟩
  coordinateRange := ⟨binary64Rat metadata.coordinateMidpointBits,
    binary64Rat metadata.coordinateMidpointBits⟩

def midpointPoint (row : RawRow) (metadata : EvaluatorMetadata) : FrozenAtlasPoint where
  chartId := row.chart
  n := binary64Rat metadata.nMidpointBits
  coordinate := binary64Rat metadata.coordinateMidpointBits

theorem midpointDomain_n_contains (row : RawRow) (metadata : EvaluatorMetadata) :
    (midpointDomain row metadata).nRange.Contains
      (midpointPoint row metadata).n := ⟨le_rfl, le_rfl⟩

theorem midpointDomain_coordinate_contains (row : RawRow)
    (metadata : EvaluatorMetadata) :
    (midpointDomain row metadata).coordinateRange.Contains
      (midpointPoint row metadata).coordinate := ⟨le_rfl, le_rfl⟩


set_option maxRecDepth 100000 in
private abbrev tipRawRow : RawRow :=
  MPFIRowChunks.Chunk000.rows.get ⟨0, by decide⟩
set_option maxRecDepth 100000 in
private abbrev tipMetadata : EvaluatorMetadata :=
  MPFIEvaluatorChunks.Chunk000.metadata.get ⟨0, by decide⟩
def tipBox : MPFIBox := tipRawRow.toBox
def tipAddress : CellAddress := .tip ⟨0, by decide⟩ ⟨0, by decide⟩
def tipProgram := ExactSplineProgram.outputs samplePayload tipAddress
set_option maxRecDepth 100000 in
def tipDomain : MPFIChart := midpointDomain tipRawRow tipMetadata
set_option maxRecDepth 100000 in
def tipPoint : FrozenAtlasPoint := midpointPoint tipRawRow tipMetadata

set_option maxRecDepth 100000 in
theorem tip_metadata_address :
    tipMetadata.address? 0 = some tipAddress := by
  rfl

theorem tip_n_midpoint_voronoi :
    let midpoint := tipMetadata.nMidpoint
    (binary64Rat (midpoint.midpointBits - 1) + midpoint.storedValue) / 2 ≤
        midpoint.exactAverage ∧
      midpoint.exactAverage ≤
        (midpoint.storedValue + binary64Rat (midpoint.midpointBits + 1)) / 2 :=
  tipMetadata.nMidpoint.voronoi_bounds

theorem tip_coordinate_midpoint_voronoi :
    let midpoint := tipMetadata.coordinateMidpoint
    (binary64Rat (midpoint.midpointBits - 1) + midpoint.storedValue) / 2 ≤
        midpoint.exactAverage ∧
      midpoint.exactAverage ≤
        (midpoint.storedValue + binary64Rat (midpoint.midpointBits + 1)) / 2 :=
  tipMetadata.coordinateMidpoint.voronoi_bounds

/-- This is the exact, deliberately visible remaining evaluator obligation
for the representative row.  Supplying a kernel-checked interval replay and
the row-fit comparison produces the pointwise `RowsSound` fact. -/
theorem tip_midpoint_enclosed_of
    (intervals : ExactSplineProgram.ObservableExprs.Intervals)
    (intervalEval : tipProgram.intervalEval tipDomain = some intervals)
    (fits : intervals.Fits tipBox) :
    tipBox.Encloses ⟨tipProgram.observables⟩ tipPoint := by
  apply ExactSplineProgram.ObservableExprs.encloses_of_intervalEval_fits_on
    tipProgram tipBox tipDomain intervals
    intervalEval fits tipPoint
  · exact midpointDomain_n_contains tipRawRow tipMetadata
  · exact midpointDomain_coordinate_contains tipRawRow tipMetadata

set_option maxRecDepth 100000 in
private abbrev blendRawRow : RawRow :=
  MPFIRowChunks.Chunk053.rows.get ⟨465, by decide⟩
set_option maxRecDepth 100000 in
private abbrev blendMetadata : EvaluatorMetadata :=
  MPFIEvaluatorChunks.Chunk053.metadata.get ⟨465, by decide⟩
def blendBox : MPFIBox := blendRawRow.toBox
def blendAddress : CellAddress := .blend ⟨0, by decide⟩ ⟨24, by decide⟩ ⟨49, by decide⟩
def blendProgram := ExactSplineProgram.outputs samplePayload blendAddress
set_option maxRecDepth 100000 in
def blendDomain : MPFIChart := midpointDomain blendRawRow blendMetadata
set_option maxRecDepth 100000 in
def blendPoint : FrozenAtlasPoint := midpointPoint blendRawRow blendMetadata

set_option maxRecDepth 100000 in
theorem blend_metadata_address :
    blendMetadata.address? 1 = some blendAddress := by
  rfl

theorem blend_n_midpoint_voronoi :
    let midpoint := blendMetadata.nMidpoint
    (binary64Rat (midpoint.midpointBits - 1) + midpoint.storedValue) / 2 ≤
        midpoint.exactAverage ∧
      midpoint.exactAverage ≤
        (midpoint.storedValue + binary64Rat (midpoint.midpointBits + 1)) / 2 :=
  blendMetadata.nMidpoint.voronoi_bounds

theorem blend_coordinate_midpoint_voronoi :
    let midpoint := blendMetadata.coordinateMidpoint
    (binary64Rat (midpoint.midpointBits - 1) + midpoint.storedValue) / 2 ≤
        midpoint.exactAverage ∧
      midpoint.exactAverage ≤
        (midpoint.storedValue + binary64Rat (midpoint.midpointBits + 1)) / 2 :=
  blendMetadata.coordinateMidpoint.voronoi_bounds

/-- This is the exact, deliberately visible remaining evaluator obligation
for the representative row.  Supplying a kernel-checked interval replay and
the row-fit comparison produces the pointwise `RowsSound` fact. -/
theorem blend_midpoint_enclosed_of
    (intervals : ExactSplineProgram.ObservableExprs.Intervals)
    (intervalEval : blendProgram.intervalEval blendDomain = some intervals)
    (fits : intervals.Fits blendBox) :
    blendBox.Encloses ⟨blendProgram.observables⟩ blendPoint := by
  apply ExactSplineProgram.ObservableExprs.encloses_of_intervalEval_fits_on
    blendProgram blendBox blendDomain intervals
    intervalEval fits blendPoint
  · exact midpointDomain_n_contains blendRawRow blendMetadata
  · exact midpointDomain_coordinate_contains blendRawRow blendMetadata

set_option maxRecDepth 100000 in
private abbrev tailRawRow : RawRow :=
  MPFIRowChunks.Chunk174.rows.get ⟨152, by decide⟩
set_option maxRecDepth 100000 in
private abbrev tailMetadata : EvaluatorMetadata :=
  MPFIEvaluatorChunks.Chunk174.metadata.get ⟨152, by decide⟩
def tailBox : MPFIBox := tailRawRow.toBox
def tailAddress : CellAddress := .tail ⟨0, by decide⟩ ⟨1, by decide⟩
def tailProgram := ExactSplineProgram.outputs samplePayload tailAddress
set_option maxRecDepth 100000 in
def tailDomain : MPFIChart := midpointDomain tailRawRow tailMetadata
set_option maxRecDepth 100000 in
def tailPoint : FrozenAtlasPoint := midpointPoint tailRawRow tailMetadata

set_option maxRecDepth 100000 in
theorem tail_metadata_address :
    tailMetadata.address? 2 = some tailAddress := by
  rfl

theorem tail_n_midpoint_voronoi :
    let midpoint := tailMetadata.nMidpoint
    (binary64Rat (midpoint.midpointBits - 1) + midpoint.storedValue) / 2 ≤
        midpoint.exactAverage ∧
      midpoint.exactAverage ≤
        (midpoint.storedValue + binary64Rat (midpoint.midpointBits + 1)) / 2 :=
  tailMetadata.nMidpoint.voronoi_bounds

theorem tail_coordinate_midpoint_voronoi :
    let midpoint := tailMetadata.coordinateMidpoint
    (binary64Rat (midpoint.midpointBits - 1) + midpoint.storedValue) / 2 ≤
        midpoint.exactAverage ∧
      midpoint.exactAverage ≤
        (midpoint.storedValue + binary64Rat (midpoint.midpointBits + 1)) / 2 :=
  tailMetadata.coordinateMidpoint.voronoi_bounds

/-- This is the exact, deliberately visible remaining evaluator obligation
for the representative row.  Supplying a kernel-checked interval replay and
the row-fit comparison produces the pointwise `RowsSound` fact. -/
theorem tail_midpoint_enclosed_of
    (intervals : ExactSplineProgram.ObservableExprs.Intervals)
    (intervalEval : tailProgram.intervalEval tailDomain = some intervals)
    (fits : intervals.Fits tailBox) :
    tailBox.Encloses ⟨tailProgram.observables⟩ tailPoint := by
  apply ExactSplineProgram.ObservableExprs.encloses_of_intervalEval_fits_on
    tailProgram tailBox tailDomain intervals
    intervalEval fits tailPoint
  · exact midpointDomain_n_contains tailRawRow tailMetadata
  · exact midpointDomain_coordinate_contains tailRawRow tailMetadata


end BryantVerification.MPFIKernel.MPFIEvaluatorSamples
