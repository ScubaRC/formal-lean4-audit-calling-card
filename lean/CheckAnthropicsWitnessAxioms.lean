import Lean
import AnthropicLatticesCasesBridge

open Lean Elab Command

#eval show CommandElabM Unit from do
  let env ← getEnv
  let allowed : List Name := [`propext, `Classical.choice, `Quot.sound]
  let targets : List Name := [
    `QL.Minimal.moduleLWE_exists_sharpened,
    `QL.Minimal.MLKEMLike.keyRecoveryInFamilies_k68,
    `QL.Minimal.MLKEMLike.messageRecoveryInFamilies_k284,
    `QL.Minimal.MLDSALike.keyRecoveryInFamilies_unmodified_sharpened,
    `QL.Minimal.MLDSALike.keyRecoveryInFamilies_sharpened,
    `FormalMathAudit.AnthropicLatticesBridge.all_sharpened_and_stock_cases_proved_unconditionally
  ]
  for nm in targets do
    match env.find? nm with
    | none => throwError s!"FAIL: missing target theorem {nm}"
    | some ci =>
      match ci with
      | .thmInfo _ => pure ()
      | _ => throwError s!"FAIL: {nm} is not a kernel theorem (ConstantInfo.thmInfo)"
      let axs ← liftCoreM (Lean.collectAxioms nm)
      for ax in axs do
        if ax == `sorryAx then
          throwError s!"FAIL: {nm} depends on sorryAx"
        if !allowed.contains ax then
          throwError s!"FAIL: {nm} depends on non-standard axiom {ax}"
      IO.println s!"WITNESS_AXIOM_OK: {nm} -> axioms={axs.toList}"
  IO.println "ANTHROPICS_WITNESS_AXIOM_AUDIT_PASS: all 6 unconditional top-level theorems verified (sorryAx=0)."
