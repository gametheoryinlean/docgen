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

-- An inherited external projection has no owner in the local documentation DB.
-- The structure field renderer uses declNameToLink directly (not the tagged-code
-- fallback), so this must resolve externally and must not panic.
#guard ((declNameToLink `LE.le).run {} linkSite noModuleContext).1 ==
  externalDeclLink `LE.le

def localLinkSite : SiteContext := {
  linkSite with result := {
    name2ModIdx := ({} : Std.HashMap Name ModuleIdx).insert `Local.field (0 : Nat)
    moduleNames := #[`EconCSLib]
    moduleInfo := {}
  }
}

#guard ((declNameToLink `Local.field).run {} localLinkSite noModuleContext).1 ==
  "../.././EconCSLib.html#Local.field"

-- An opt-in module under our own root must not be linked to Mathlib's site.
#guard ((nameToLink? "EconCSLib/Examples/OptIn.lean").run {} linkSite noModuleContext).1.isNone
#guard ((nameToLink? "EconCSLib/Math/FixedPoint.lean").run {} linkSite noModuleContext).1 ==
  some "../.././EconCSLib/Math/FixedPoint.html"

def currentModuleSite : SiteContext := {
  linkSite with result := {
    linkSite.result with
    moduleInfo := ({} : Std.HashMap Name Process.Module).insert `EconCSLib.Math.FixedPoint
      { name := `EconCSLib.Math.FixedPoint, members := #[], imports := #[], tactics := #[] }
  }
}
#guard ((nameToLink? "unboundLocalIdentifier").run {} currentModuleSite linkContext).1.isNone
