/-!
# Code of Civil Procedure § 377.10

Status: **passed**

## The law

Stats. 1992, Ch. 178, Sec. 20 (SB 1496, 1991-92 session). In force from 1993-01-01.

**P01** For the purposes of this chapter, “beneficiary of the decedent’s estate” means:

**P02** (a) If the decedent died leaving a will, the sole beneficiary or all of the beneficiaries who succeed to a cause of action, or to a particular item of property that is the subject of a cause of action, under the decedent’s will.

**P03** (b) If the decedent died without leaving a will, the sole person or all of the persons who succeed to a cause of action, or to
a particular item of property that is the subject of a cause of action, under Sections 6401 and 6402 of the Probate Code or, if the law of a sister state or foreign nation governs succession to the cause of action or particular item of property, under the law of the sister state or foreign nation.
-/

/-!
## Choices made where the text is open

- "Sole beneficiary or all of the beneficiaries": taken as simply everyone who succeeds. Whether a person who succeeds to only one of several items counts is left to the `succeeds` flag.
- Two people with the same name who both succeed: whether the name should be listed once or twice.
-/

/-!
## Points a checker marked as unclear or missing

- leftWill does not affect the result. Each person's single 'succeeds' flag must already reflect the right source: the will if there is one (P02); otherwise Probate Code 6401/6402, or sister-state/foreign law where that governs (P03). The facts cannot record WHICH source a person succeeds under. So a will case where someone would succeed only by intestacy depends on the user setting succeeds = false; the code cannot check that.
-/

namespace CaliforniaLaw.CCP.S377_10

/-- A person who might succeed to the cause of action (CCP 377.10). -/
structure Person where
  /-- Name identifying the person. -/
  name : String := ""
  /-- P02, P03: the person succeeds to the cause of action, or to a particular item of property that is the subject of the cause of action. If the decedent left a will, this is under the will (P02). If not, this is under Probate Code Sections 6401 and 6402, or under the law of a sister state or foreign nation if that law governs succession to it (P03). -/
  succeeds : Bool := false
  deriving DecidableEq, Repr

/-- Facts about a decedent's cause of action. -/
structure Case where
  /-- P02, P03: the decedent died leaving a will (true) or without a will (false). -/
  leftWill : Bool := false
  /-- P02, P03: the people considered, in order. -/
  people : List Person := []
  deriving DecidableEq, Repr

/-- The names of the "beneficiaries of the decedent's estate": all the people who succeed (P02, P03), which is the sole one if only one does. Does NOT cover who is entitled to sue or any other part of the chapter. -/
-- P02: "If the decedent died leaving a will, the sole beneficiary or all of the beneficiaries who
-- succeed to a cause of action, or to a particular item of property that is the subject of a
-- cause of action, under the decedent's will."
-- P03: "If the decedent died without leaving a will, the sole person or all of the persons who
-- succeed ... under Sections 6401 and 6402 of the Probate Code or ... the law of a sister state
-- or foreign nation".
-- Both branches give the same result here because `succeeds` already reflects the governing
-- source (will or intestacy), so `leftWill` does not change the answer.
def beneficiaries (c : Case) : List String :=
  (c.people.filter (fun p => p.succeeds)).map (fun p => p.name)

#guard beneficiaries {} = []
#guard beneficiaries { leftWill := true, people := [{ name := "A", succeeds := true }] } = ["A"]
#guard beneficiaries { leftWill := true, people := [{ name := "A", succeeds := true }, { name := "B", succeeds := true }] } = ["A", "B"]
#guard beneficiaries { leftWill := true, people := [{ name := "A", succeeds := true }, { name := "B", succeeds := false }] } = ["A"]
#guard beneficiaries { leftWill := false, people := [{ name := "A", succeeds := true }, { name := "B", succeeds := true }] } = ["A", "B"]
#guard beneficiaries { leftWill := false, people := [{ name := "A", succeeds := false }] } = []
#guard beneficiaries { people := [{ name := "A" }, { name := "B", succeeds := true }, { name := "C", succeeds := true }] } = ["B", "C"]
#guard beneficiaries { leftWill := true, people := [{ name := "X" }] } = []

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- no people, will (P02): nobody succeeds
#guard (beneficiaries {leftWill := true} == ([] : List String))

-- no people, no will (P03): nobody succeeds
#guard (beneficiaries {leftWill := false} == ([] : List String))

-- sole beneficiary under will (P02): the sole beneficiary
#guard (beneficiaries {leftWill := true, people := [{name := "A", succeeds := true}]} == ["A"])

-- sole heir intestate (P03): the sole person who succeeds
#guard (beneficiaries {leftWill := false, people := [{name := "A", succeeds := true}]} == ["A"])

-- two beneficiaries under will (P02): all of the beneficiaries
#guard (beneficiaries {leftWill := true, people := [{name := "A", succeeds := true}, {name := "B", succeeds := true}]} == ["A", "B"])

-- two heirs intestate (P03): all of the persons
#guard (beneficiaries {leftWill := false, people := [{name := "A", succeeds := true}, {name := "B", succeeds := true}]} == ["A", "B"])

-- non-successor excluded, will (P02): only those who succeed
#guard (beneficiaries {leftWill := true, people := [{name := "A", succeeds := false}, {name := "B", succeeds := true}]} == ["B"])

-- non-successor excluded, intestate (P03): only those who succeed
#guard (beneficiaries {leftWill := false, people := [{name := "A", succeeds := true}, {name := "B", succeeds := false}]} == ["A"])

-- nobody of several succeeds (P02): none succeed
#guard (beneficiaries {leftWill := true, people := [{name := "A"}, {name := "B"}]} == ([] : List String))

-- order kept (P02): people listed in order
#guard (beneficiaries {leftWill := true, people := [{name := "B", succeeds := true}, {name := "A", succeeds := true}]} == ["B", "A"])

-- three, middle excluded (P03): all who succeed, in order
#guard (beneficiaries {leftWill := false, people := [{name := "A", succeeds := true}, {name := "B", succeeds := false}, {name := "C", succeeds := true}]} == ["A", "C"])

-- three all succeed (P02): all of the beneficiaries
#guard (beneficiaries {leftWill := true, people := [{name := "A", succeeds := true}, {name := "B", succeeds := true}, {name := "C", succeeds := true}]} == ["A", "B", "C"])

end CaliforniaLaw.CCP.S377_10
