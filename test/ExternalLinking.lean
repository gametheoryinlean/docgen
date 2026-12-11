import DocGen4.Output.DocString

open Lean DocGen4 DocGen4.Output

#guard (Hierarchy.fromArray #[`EconCSLib, `EconCSLib.Math.FixedPoint]).contains `EconCSLib
#guard (Hierarchy.fromArray #[`EconCSLib.Math.FixedPoint]).contains `EconCSLib.Math.FixedPoint
#guard !(Hierarchy.fromArray #[`EconCSLib.Math.FixedPoint]).contains `EconCSLib.Math
#guard !(Hierarchy.fromArray #[`EconCSLib.Math.FixedPoint]).contains `Mathlib
#guard externalModuleLink `Mathlib.Data.Finset.Basic ==
  "https://leanprover-community.github.io/mathlib4_docs/Mathlib/Data/Finset/Basic.html"
#guard externalDeclLink `Finset.card ==
  "https://leanprover-community.github.io/mathlib4_docs/find/?pattern=Finset.card#doc"
#guard externalDeclLink (Name.str .anonymous "x#y&z%") ==
  "https://leanprover-community.github.io/mathlib4_docs/find/?pattern=%C2%ABx%23y%26z%25%C2%BB#doc"

def linkContext : SiteBaseContext := {
  buildDir := ".lake/build"
  hierarchy := Hierarchy.fromArray #[`EconCSLib, `EconCSLib.Math.FixedPoint]
  depthToRoot := 2
  currentName := some `EconCSLib.Math.FixedPoint
  refs := #[]
}

#guard ((moduleNameToLink `EconCSLib).run linkContext).run == "../.././EconCSLib.html"
#guard ((moduleNameToLink `Mathlib.Data.Finset.Basic).run linkContext).run ==
  externalModuleLink `Mathlib.Data.Finset.Basic

def noModuleContext : SiteBaseContext := { linkContext with currentName := none }

def linkSite : SiteContext := {
  result := { name2ModIdx := {}, moduleNames := #[], moduleInfo := {} }
  sourceLinker := fun _ _ => "#"
  refsMap := {}
}

-- Unknown inline identifiers are not semantically tagged as declarations.
#guard ((nameToLink? "unboundLocalIdentifier").run {} linkSite noModuleContext).1.isNone
#guard ((nameToLink? "open").run {} linkSite noModuleContext).1.isNone
#guard ((extendLink "##Finset.card").run {} linkSite noModuleContext).1 ==
  externalDeclLink `Finset.card
#guard ((nameToLink? "Mathlib/Data/Finset/Basic.lean").run {} linkSite noModuleContext).1 ==
  some (externalModuleLink `Mathlib.Data.Finset.Basic)
