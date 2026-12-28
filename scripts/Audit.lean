module

public meta import Lean.Elab.Command
import all Fields
import all Fields.Defs
import all Fields.Dictionary
import all Fields.Orientation
import all Palomar.Solution

/-! # Check transitive axioms in the library and in the compared Solution -/

open Lean Elab Command

elab "#audit" : command => do
  let env ← getEnv
  let mut seen := false
  for m in env.header.moduleNames, data in env.header.moduleData do
    if (`Fields).isPrefixOf m || m == `Palomar.Solution then
      for decl in data.constNames do
        let used ← liftCoreM <| collectAxioms decl
        for a in used do
          unless [``propext, ``Classical.choice, ``Quot.sound].contains a do
            throwError m!"Forbidden axiom {a} in {decl}"
        if (`FieldsChallenge).isPrefixOf decl && (env.find? decl).any (·.isTheorem) then
          seen := true
          logInfo m!"{decl} uses {used}"
  unless seen do throwError "The Solution theorem namespace is empty"

#audit
