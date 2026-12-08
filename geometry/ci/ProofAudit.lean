import Lean.CoreM
import Lean.Replay

open Lean

unsafe def main : IO Unit := do
  initSearchPath (← findSysroot)
  let started ← IO.monoMsNow
  let output := (← IO.getEnv "GEOMETRY_PROOF_OUTPUT").getD ".lake/audit/PROOF_AUDIT.json"
  let ownFile := (← IO.getEnv "GEOMETRY_MODULES_FILE").getD ".lake/audit/MODULES.txt"
  let ownText ← IO.FS.readFile ownFile
  let ownModules : NameSet := ownText.splitOn "\n" |>.foldl (fun s line =>
    let n := line.trimAscii.toString
    if n.isEmpty then s else s.insert n.toName) {}
  Lean.withImportModules #[{module := `BryantWorkspace}] {} fun imported => do
    let env := imported.setExporting false
    let mut roots : Array Name := #[]
    for (name, _) in env.constants.toList do
      if let some idx := env.getModuleIdxFor? name then
        if ownModules.contains env.header.moduleNames[idx.toNat]! then
          roots := roots.push name
    roots := roots.qsort Name.lt
    let required : Array Name := #[
      `BryantVerification.GlobalRadialChart.ordinary_actions_and_direct_unique,
      `BryantVerification.Symmetry.steady_cylindrical_gradient_convergence,
      `BryantVerification.Symmetry.rotationalSymmetryGoal,
      `BryantVerification.Symmetry.steady_noncollapsed_actions_and_homothety,
      `BryantVerification.Symmetry.steady_noncollapsed_faithful_action,
      `BryantVerification.Symmetry.steady_noncollapsed_normal_presentation,
      `BryantVerification.TensorChart.levelRicciDeviation_eq_zero_of_kernel,
      `BryantVerification.TensorChart.kernel_residual_tendstoUniformlyOn,
      `BryantVerification.TensorChart.neckTensorCylinderLimitBefore_of_rigidity]
    let missing := required.filter fun n => !roots.contains n
    unless missing.isEmpty do
      throw <| IO.userError s!"Integrated geometry roots missing: {missing}"
    let mut seen : NameSet := {}
    let mut modules : NameSet := {}
    let mut axs : NameSet := {}
    let mut pending := roots
    let mut selected : Std.HashMap Name ConstantInfo := {}
    while !pending.isEmpty do
      let n := pending.back!
      pending := pending.pop
      if seen.contains n then continue
      seen := seen.insert n
      let some info := env.find? n | throw <| IO.userError s!"Missing declaration {n}"
      if info.isUnsafe || info.isPartial then
        throw <| IO.userError s!"Unsafe/partial proof dependency {n}"
      selected := selected.insert n info
      if let some idx := env.getModuleIdxFor? n then
        modules := modules.insert env.header.moduleNames[idx.toNat]!
      if let .axiomInfo _ := info then
        unless n == `propext || n == `Classical.choice || n == `Quot.sound do
          throw <| IO.userError s!"Forbidden axiom {n}"
        axs := axs.insert n
      for dep in info.getUsedConstantsAsSet do
        if !seen.contains dep then pending := pending.push dep
      if let .inductInfo val := info then
        for other in val.all do
          if !seen.contains other then pending := pending.push other
        for ctor in val.ctors do
          if !seen.contains ctor then pending := pending.push ctor
    let forbidden := #["BryantSolitonData", "NormalizedBryantProfile", "SupportedBryantDimension"]
    for n in seen.toArray do
      for bad in forbidden do
        if (n.toString.splitOn bad).length > 1 then
          throw <| IO.userError s!"Model-dependent proof dependency {n}"
    for m in modules.toArray do
      if (m.toString.splitOn ".Generated.").length > 1 then
        throw <| IO.userError s!"Generated numerical dependency {m}"
    IO.println s!"Selected {roots.size} roots, {selected.size} proof dependencies; axioms {axs.toArray}"
    let beforeReplay ← IO.monoMsNow
    let replayed ← Environment.replay selected (← mkEmptyEnvironment)
    let checked := replayed.toKernelEnv
    for (name, _) in selected.toList do
      unless (checked.find? name).isSome do
        throw <| IO.userError s!"Declaration missing after replay {name}"
    let report := Json.mkObj [
      ("pass", toJson true), ("roots", toJson (roots.map Name.toString)),
      ("declarations", toJson selected.size),
      ("dependencies", toJson (seen.toArray.map Name.toString)),
      ("defining_modules", toJson (modules.toArray.map Name.toString)),
      ("axioms", toJson (axs.toArray.map Name.toString)),
      ("forbidden_model_dependency_hits", toJson (0 : Nat)),
      ("generated_numerical_modules", toJson (0 : Nat)),
      ("mode", toJson "official Lean.Environment.replay into mkEmptyEnvironment"),
      ("independent_kernel_implementation", toJson false),
      ("whole_import_closure_replayed", toJson false),
      ("all_selected_declarations_present", toJson true),
      ("unsafe_or_partial_declarations_skipped", toJson (0 : Nat)),
      ("replay_milliseconds", toJson ((← IO.monoMsNow) - beforeReplay)),
      ("elapsed_milliseconds", toJson ((← IO.monoMsNow) - started))]
    IO.FS.writeFile output (report.pretty ++ "\n")
    IO.println s!"PASS {selected.size} checked declarations; elapsed {(← IO.monoMsNow) - started}ms"
