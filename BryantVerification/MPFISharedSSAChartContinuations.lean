import BryantVerification.MPFISharedSSAReplayCore

/-!
# Chart-specific shared-SSA output continuations

Tail and blend continuations are isolated from the lightweight replay
composition core so a tip certificate does not elaborate either larger
chart expression.
-/

namespace BryantVerification.MPFIKernel.MPFISharedSSAReplay

open MPFIFixedCentered

def tailOutputContinuation? (n coordinate : AD2) (state : State) :
    Option Outputs := do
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

theorem outputs_tail_of_state {atlas : LocalAtlasBits} {n coordinate : AD2}
    {state : State} (hstate : tailState? atlas n coordinate = some state) :
    outputs? 2 atlas n coordinate = tailOutputContinuation? n coordinate state := by
  unfold outputs?
  simp only [Nat.reduceEqDiff, ite_false, ite_true]
  rw [hstate]
  change tailOutputContinuation? n coordinate state = _
  rfl

/-- Compose exact equalities from each stage of the overlap evaluator. -/
theorem outputs_blend_of_stages {atlas : LocalAtlasBits} {n coordinate z u : AD2}
    {tip tail : State} {weights : BlendWeights} {profile : BlendProfile} {out : Outputs}
    (htip : tipState? atlas n coordinate = some tip)
    (hz : AD2.dyadicDiv? 1 coordinate = some z)
    (htail : tailState? atlas n z = some tail)
    (hw : blendWeights? coordinate = some weights)
    (hp : blendProfile? weights tip tail = some profile)
    (hu : (do
      let v ← AD2.dyadicSub? 1 profile.h
      AD2.div? v coordinate) = some u)
    (hout : commonTipLikeOutputs? n coordinate profile.h profile.hp profile.hpp u = some out) :
    outputs? 1 atlas n coordinate = some out := by
  obtain ⟨v, hv, hdiv⟩ : ∃ v, AD2.dyadicSub? 1 profile.h = some v ∧
      AD2.div? v coordinate = some u := Option.bind_eq_some_iff.mp hu
  simp [outputs?, htip, hz, htail, hw, hp, hv, hdiv, hout]

end BryantVerification.MPFIKernel.MPFISharedSSAReplay
