import BryantVerification.MPFICompactCertificateCore
import BryantVerification.Generated.MPFIRowChunks.Chunk000
import BryantVerification.Generated.MPFIRowChunks.Chunk053
import BryantVerification.Generated.MPFIRowChunks.Chunk174

/-!
# Staged fixed-centered representatives for all three charts

The three inputs below are the production sample rows used by the evaluator
metadata layer: global rows 0 (tip), 27,601 (blend), and 89,240 (tail).
-/

namespace BryantVerification.Generated.MPFICompactCertificateChartStages

open BryantVerification.MPFIKernel.MPFIFixedCentered
open BryantVerification.Generated

set_option maxRecDepth 100000

abbrev tipInput : ReplayInput := {
  row := MPFIRowChunks.Chunk000.rows.get ⟨0, by decide⟩
  address := ⟨0, 0, none⟩
  nMidpointBits := 4613946614334095360
  coordinateMidpointBits := 4542503522391573293
  atlas := ⟨4613937818241073152, some ⟨0, [4887238625883656294,
    14056695570469317373, 4770779112244028554, 13899376334313329268,
    4624245634329899112, 13792977965904035840, 14087957850698525368,
    4810667484296049957, 13971482228513247530, 4652988713456813685,
    13824039533499382502, 4581178569359204608, 4831244205298422808,
    14000762418127733389, 4715087905347615582, 13843181371150264400,
    4559851398374806640, 4584090198430537662, 14015283807407773205,
    4737978620966848774, 13898733225165503827, 13795957704475061897,
    13776714044773530705, 4577558784374034570]⟩, none⟩
}

abbrev blendInput : ReplayInput := {
  row := MPFIRowChunks.Chunk053.rows.get ⟨465, by decide⟩
  address := ⟨0, 24, some 49⟩
  nMidpointBits := 4613946614334095360
  coordinateMidpointBits := 4620700254556546662
  atlas := ⟨4613937818241073152,
    some ⟨4620158415226378650, [4546878303729959680, 13772097987573858176,
      13768602952303704064, 4552580433721802752, 4553457189350277120,
      13799214889934389248, 13749918029669906720, 13742937637854134656,
      4534381794605147808, 4545724252770168192, 13787678907963058432,
      4572632245024233472, 13726164043317581728, 4511524795148823560,
      4518704534488873230, 4535737642932342944, 13786460278744912730,
      4581409746239029400, 4481824151091741696, 13703110688426035200,
      4506666052809379336, 4512449043427736518, 13777188793640764411,
      4576362804005450041]⟩,
    some ⟨4593491475932811100, [14002332298340585472, 4744385097856352256,
      4684178251995938816, 13909375360192014336, 4666611899304820736,
      13865619598006353920, 4774557525838803648, 13963442961204606208,
      4693782617225916416, 4680349283502688480, 13887198533820624128,
      4642560217108520704, 13988261441863520084, 4730322696963811768,
      13914047072163045848, 13890767512494681204, 4657430693296046776,
      13862597054426407562, 13972483761306836764, 4714204870770909614,
      4677424893261970782, 13880324135858045505, 13868467191717538964,
      4631107244864641974]⟩⟩
}

abbrev tailInput : ReplayInput := {
  row := MPFIRowChunks.Chunk174.rows.get ⟨152, by decide⟩
  address := ⟨0, 1, none⟩
  nMidpointBits := 4613946614334095360
  coordinateMidpointBits := 4570793333810863800
  atlas := ⟨4613937818241073152, none,
    some ⟨4567911030049346683, [13959624028995223552, 13936686296944214016,
      13916431246958602240, 13896069105506877440, 13876515775420030976,
      13857403860859387904, 4728906699395603936, 4706910881893341440,
      4687197247782787008, 4667946935379570688, 4649536939899157120,
      4631767114580174720, 13941868539083908478, 13921179853447903688,
      13902652329650854954, 13884714881605523304, 13867565596782618444,
      13851877356891635498, 4704344655085315664, 4684738417816770722,
      4667068942710579724, 4650512617574227327, 4635327147499297390,
      4621928821725569058]⟩⟩
}

def variablesOn? (input : ReplayInput) (midpoint : Bool) : Option (AD2 × AD2) := do
  let domain := input.defaultDomain
  let nLower := if midpoint then domain.nMidpointBits else domain.nLowerBits
  let nUpper := if midpoint then domain.nMidpointBits else domain.nUpperBits
  let cLower := if midpoint then domain.coordinateMidpointBits else domain.coordinateLowerBits
  let cUpper := if midpoint then domain.coordinateMidpointBits else domain.coordinateUpperBits
  let n ← AD2.variableBits? nLower nUpper 0
  let coordinate ← AD2.variableBits? cLower cUpper 1
  pure (n, coordinate)

def outputsStage? (input : ReplayInput) (midpoint : Bool) : Option Outputs := do
  let (n, coordinate) ← variablesOn? input midpoint
  outputs? input.row.chart input.atlas n coordinate

def tipStateStage? (input : ReplayInput) (midpoint : Bool) : Option State := do
  let (n, coordinate) ← variablesOn? input midpoint
  tipState? input.atlas n coordinate

def tailStateStage? (input : ReplayInput) (midpoint : Bool) : Option State := do
  let (n, coordinate) ← variablesOn? input midpoint
  tailState? input.atlas n coordinate

def blendTailStateStage? (input : ReplayInput) (midpoint : Bool) : Option State := do
  let (n, coordinate) ← variablesOn? input midpoint
  let z ← AD2.dyadicDiv? 1 coordinate
  tailState? input.atlas n z

def stateComponents (state : State) : List AD2 :=
  [state.h, state.hp, state.hpp, state.auxiliary,
    state.auxiliaryFirst, state.auxiliarySecond]

def outputComponents (outputs : Outputs) : List AD2 :=
  [outputs.residual, outputs.invariantError, outputs.h,
    outputs.hp, outputs.kRad, outputs.kOrb]

def reprState? (state : Option State) : Option (List AD2) :=
  state.map stateComponents

def reprOutputs? (outputs : Option Outputs) : Option (List AD2) :=
  outputs.map outputComponents

/-! ## First concrete sharing boundary: the full-box tip state

This is deliberately split into variables and state.  The final theorem is
obtained by rewriting two small opaque equalities; it does not normalize the
whole centered replay in one proof term.
-/

abbrev tipFullN : AD2 :=
  ⟨⟨237684487542793012780631851008, 238303457562435702918081413120⟩,
    ⟨79228162514264337593543950336, 79228162514264337593543950336⟩,
    ⟨0, 0⟩, ⟨0, 0⟩, ⟨0, 0⟩, ⟨0, 0⟩⟩

abbrev tipFullCoordinate : AD2 :=
  ⟨⟨0, 7922816251426434139029504⟩, ⟨0, 0⟩,
    ⟨79228162514264337593543950336, 79228162514264337593543950336⟩,
    ⟨0, 0⟩, ⟨0, 0⟩, ⟨0, 0⟩⟩

abbrev tipFullState : State :=
  ⟨⟨⟨79226821331960057123873259519, 79228162523249737973440078349⟩,
      ⟨-1575391186527269123823014, 23470502156995997054⟩,
      ⟨-13411823051080502961943412045, -13118969454219243563647549415⟩,
      ⟨0, 467604645862917969939418⟩,
      ⟨-15753913931479573907350022574, -15026381042101300431438562626⟩,
      ⟨1760019155909291341720637595, 1797635779605455613345065407⟩⟩,
    ⟨⟨-13411823051080502961943412045, -13118969454219243563647549415⟩,
      ⟨-15753913931479573907350022574, -15026381042101300431438562625⟩,
      ⟨1760019155909291341720637595, 1797635779605455613345065408⟩,
      ⟨2706339906361030014965018763, 4676639553781743678299776382⟩,
      ⟨4480768269631969092852699005, 4838467643268154606253764311⟩,
      ⟨-24662233881572348763647816843, 24466800454758954704429327587⟩⟩,
    ⟨⟨1760019155909291341720637595, 1797635779605455613345065409⟩,
      ⟨4480768269631969092852699004, 4838467643268154606253764312⟩,
      ⟨-24662233881572348763647816844, 24466800454758954704429327588⟩,
      ⟨-9297687647851522508386203189, 23843290360437356337865361534⟩,
      ⟨-6314167069274058870081393646422, 6262865720826754817746355322547⟩,
      ⟨-776647917224343437095599541436433,
        785127520281678869671738454424396⟩⟩,
    ⟨⟨880295886538421096167925400, 898540037989612715111957793⟩,
      ⟨2312625590485479041913603942, 2347050215699599480359669732⟩,
      ⟨-827580689775309470612822603, 785458665198489841631667987⟩,
      ⟨2466107233520619319539815720, 3594485430432680000745718298⟩,
      ⟨-206620688342407449353811500756, 206317386530885174580778089792⟩,
      ⟨-24158489164072678794993389475445,
        24152016015078714629263974962016⟩⟩,
    ⟨⟨-13411823042804696064190316545, -13119149170081428138184082897⟩,
      ⟨-15753911865272690483275331002, -15026852515318305660209073056⟩,
      ⟨0, 0⟩,
      ⟨2706543440290536882862230264, 4675687010086136207292603828⟩,
      ⟨0, 0⟩, ⟨0, 0⟩⟩,
    ⟨⟨0, 0⟩, ⟨0, 0⟩, ⟨0, 0⟩, ⟨0, 0⟩, ⟨0, 0⟩, ⟨0, 0⟩⟩⟩

theorem tip_full_variables_fixed :
    variablesOn? tipInput false = some (tipFullN, tipFullCoordinate) := by
  rfl

theorem tip_full_state_fixed :
    tipState? tipInput.atlas tipFullN tipFullCoordinate = some tipFullState := by
  rfl

theorem tip_full_state_stage_fixed :
    tipStateStage? tipInput false = some tipFullState := by
  unfold tipStateStage?
  rw [tip_full_variables_fixed]
  exact tip_full_state_fixed

abbrev tipFullOutputs : Outputs :=
  ⟨⟨⟨-1351962403061654765777696, 1351966596667293863515640⟩,
      ⟨-4281519839704694340451792, 4281526232490296880594835⟩,
      ⟨-401322293017916581438122028, 401316148106928561354319465⟩,
      ⟨-12186166458880145661493531, 12186364867782577795330775⟩,
      ⟨-1553564824955376605611221171, 1553598292131287811667974474⟩,
      ⟨-2003693272322721455644425102, 1999800036007216678663455044⟩⟩,
    ⟨⟨-1729807979023420638064360756, 1768408977127116016169657532⟩,
      ⟨-9331455482782980789284277070, 9192242875211440099907296648⟩,
      ⟨-482099912825915914735449370, 488277612646914232885220787⟩,
      ⟨-62498985497531356520036943706, 63186081979210001272777280465⟩,
      ⟨-3667423515092056531716197771, 3665675324981261617571821854⟩,
      ⟨-107203225814163179863855697369, 106977910647603674370122418513⟩⟩,
    tipFullState.h,
    tipFullState.hp,
    ⟨⟨12916362931189717357538696569, 13411823051080502961943412045⟩,
      ⟨-12238888969730767214330586933, -9679856907365727358909697946⟩,
      ⟨-1797635779605455613345065408, -1732837801238977786356043888⟩,
      ⟨5741364762668872556477327477, 22048194025204989822813695510⟩,
      ⟨-1426315184221292993170725663, -788208636624297403956161172⟩,
      ⟨-24466800454758954704429327587, 24662233881572348763647816843⟩⟩,
    ⟨⟨12916451405241023762662401652, 13411823042804696064190316545⟩,
      ⟨-12238655841451141247254074123, -9680033188927049115001309665⟩,
      ⟨-898618583856132564099885015, -866619307544219900998357083⟩,
      ⟨5742472562742103614358812927, 22047075537514128185052412447⟩,
      ⟨-661211101062080600458149989, -445288850316454361177737356⟩,
      ⟨-3986118931904851261930387063, 4071010295957886936496658200⟩⟩⟩

def tipOutputContinuation? (n coordinate : AD2) (state : State) : Option Outputs := do
  let sigma ← sigma? n
  let u := AD2.sub (AD2.neg sigma) (AD2.mul coordinate state.auxiliary)
  commonTipLikeOutputs? n coordinate state.h state.hp state.hpp u

theorem outputs_tip_of_state {atlas : LocalAtlasBits} {n coordinate : AD2}
    {state : State} (hstate : tipState? atlas n coordinate = some state) :
    outputs? 0 atlas n coordinate = tipOutputContinuation? n coordinate state := by
  simp [outputs?, tipOutputContinuation?, hstate]

set_option maxRecDepth 1000000 in
set_option maxHeartbeats 0 in
theorem tip_full_output_continuation_fixed :
    tipOutputContinuation? tipFullN tipFullCoordinate tipFullState =
      some tipFullOutputs := by
  rfl

theorem tip_full_outputs_from_stages :
    outputs? 0 tipInput.atlas tipFullN tipFullCoordinate = some tipFullOutputs := by
  rw [outputs_tip_of_state tip_full_state_fixed]
  exact tip_full_output_continuation_fixed

set_option maxRecDepth 1000000 in
set_option maxHeartbeats 0 in
theorem tip_centered_replay_succeeds :
    (replay? tipInput).isSome = true := by
  rfl

/-! ## Bounded chart-spanning probes

The following declarations intentionally record two different facts.  The
`isSome` theorems kernel-reduce the actual production control flow for one
row of every chart.  The explicit centered endpoints independently check the
final CSV containment predicate.  There is no theorem below identifying the
two: that equality is the still-open, memory-heavy final composition step.
-/

abbrev blendFullN : AD2 := tipFullN

abbrev blendFullCoordinate : AD2 :=
  ⟨⟨633825300114114700748351602688, 635806004176971337335687872512⟩,
    ⟨0, 0⟩,
    ⟨79228162514264337593543950336, 79228162514264337593543950336⟩,
    ⟨0, 0⟩, ⟨0, 0⟩, ⟨0, 0⟩⟩

abbrev tailFullN : AD2 := tipFullN

abbrev tailFullCoordinate : AD2 :=
  ⟨⟨198070406285660813747290112, 396140812571321696214056960⟩,
    ⟨0, 0⟩,
    ⟨79228162514264337593543950336, 79228162514264337593543950336⟩,
    ⟨0, 0⟩, ⟨0, 0⟩, ⟨0, 0⟩⟩

theorem blend_full_variables_fixed :
    variablesOn? blendInput false = some (blendFullN, blendFullCoordinate) := by
  rfl

theorem tail_full_variables_fixed :
    variablesOn? tailInput false = some (tailFullN, tailFullCoordinate) := by
  rfl

set_option maxRecDepth 1000000 in
set_option maxHeartbeats 0 in
theorem blend_full_tip_state_succeeds :
    (tipStateStage? blendInput false).isSome = true := by
  rfl

set_option maxRecDepth 1000000 in
set_option maxHeartbeats 0 in
theorem blend_full_tail_state_succeeds :
    (blendTailStateStage? blendInput false).isSome = true := by
  rfl

set_option maxRecDepth 1000000 in
set_option maxHeartbeats 0 in
theorem blend_full_outputs_succeed :
    (outputsStage? blendInput false).isSome = true := by
  rfl

set_option maxRecDepth 1000000 in
set_option maxHeartbeats 0 in
theorem blend_centered_replay_succeeds :
    (replay? blendInput).isSome = true := by
  rfl

set_option maxRecDepth 1000000 in
set_option maxHeartbeats 0 in
theorem tail_full_state_succeeds :
    (tailStateStage? tailInput false).isSome = true := by
  rfl

set_option maxRecDepth 1000000 in
set_option maxHeartbeats 0 in
theorem tail_full_outputs_succeed :
    (outputsStage? tailInput false).isSome = true := by
  rfl

set_option maxRecDepth 1000000 in
set_option maxHeartbeats 0 in
theorem tail_centered_replay_succeeds :
    (replay? tailInput).isSome = true := by
  rfl

abbrev tipCentered : CenteredOutputs :=
  ⟨⟨-398914929227671112481, 398911711413086821158⟩,
    ⟨-477685382165478553300127, 482921792998738301679931⟩,
    ⟨79226829953612166836173008169, 79228168600843361276525525364⟩,
    ⟨-13324964899945387326016767586, -13204508235546853497041594221⟩,
    ⟨13118866748558702322081528831, 13204756623763461397406681656⟩,
    ⟨13118955280297622477452615586, 13204756332029972871696894209⟩⟩

abbrev blendCentered : CenteredOutputs :=
  ⟨⟨-2786154587503336833927516589, 2822743037076054040141198400⟩,
    ⟨-9208250616077225437849979, 8251755557872771749549167⟩,
    ⟨18459623641574017882799532657, 18735357256779995418009008834⟩,
    ⟨-3339985881511961257787271584, -3296138759145498349294053596⟩,
    ⟨3244887567059585556604241554, 3340003924692329485217066985⟩,
    ⟨7455113731113485311250933597, 7561691101175638667970467625⟩⟩

abbrev tailCentered : CenteredOutputs :=
  ⟨⟨-9650102560226746125095512, 9615933206550450127374730⟩,
    ⟨-1219688807563658531088760, 1225681496154273425203221⟩,
    ⟨198782554002443680804577120, 400212155719526731415007623⟩,
    ⟨-2023399454142549207897777, -370920712544212056730366⟩,
    ⟨351259222576705469575321, 2025585680847076405303894⟩,
    ⟨192974615021482668056910636, 394284569711135324829758762⟩⟩

theorem tip_centered_fits : tipCentered.fitsRowB tipInput.row = true := by
  rfl

theorem blend_centered_fits : blendCentered.fitsRowB blendInput.row = true := by
  rfl

theorem tail_centered_fits : tailCentered.fitsRowB tailInput.row = true := by
  rfl

end BryantVerification.Generated.MPFICompactCertificateChartStages
