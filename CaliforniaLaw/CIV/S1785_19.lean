/-!
# Civil Code § 1785.19

Status: **passed**

## The law

Stats. 1990, Ch. 842, Sec. 2 (AB 2908, 1989-90 session). In force from 1991-01-01.

**P01** (a) In addition to any other remedy provided by law, a consumer may bring an action for a civil penalty, not to exceed two thousand five hundred dollars ($2,500), against any of the following:

**P02** (1) A person who knowingly and willfully obtains access to a file other than as provided in Section 1785.11.

**P03** (2) Any person who knowingly and willfully obtains data from a file other than as provided in Section 1785.11.

**P04** (3) A person who uses the
data received from a file in a manner contrary to an agreement with the consumer credit reporting agency.

**P05** Such an action may also be brought by the person or entity responsible for the file accessed.

**P06** This remedy is in addition to any other remedy which may exist.

**P07** (b) If a plaintiff prevails in an action under subdivision (a) he or she shall be awarded the civil penalty, costs, and reasonable attorney fees.
-/

/-!
## Choices made where the text is open

- Can the "person or entity responsible for the file accessed" sue on all three grounds in (a), including misuse of data under (a)(3)? I assumed yes.
- Does "knowingly and willfully" in (a)(1) and (a)(2) also apply to (a)(3)? I assumed no, as the header says.
- The $2,500 cap is modelled as a single cap per action, returned in full when the plaintiff prevails. The court may award less, and the statute does not say whether it is per violation.
- The header has no fact for whether the access or use was in fact outside Section 1785.11 or contrary to the agreement; I treat the conduct label as already deciding that.
- Whether the "person or entity responsible for the file accessed" (P05) may sue for (a)(2) obtaining data or (a)(3) misuse of data, where the file may not have been "accessed" by the defendant.
-/

/-!
## Points a checker marked as unclear or missing

- P05 says 'the person or entity responsible for the file accessed'. This could limit that plaintiff to access-type grounds, (a)(1) and maybe (a)(2). The code lets it sue on all three grounds, including (a)(3) misuse. 'Such an action' refers back to the action under (a) generally, so this is a fair reading.
- P01 says 'a consumer' and does not tie the consumer to the file. The code lets any consumer sue, which follows the literal text.
- P07 requires an award of costs and reasonable attorney fees to a prevailing plaintiff. The code models only the penalty cap, which it says itself. Its 250000-cent cap matches 'not to exceed $2,500'.
-/

namespace CaliforniaLaw.CIV.S1785_19

/-- Who is suing. -/
inductive Plaintiff where
  /-- P01: a consumer. -/
  | consumer
  /-- P05: the person or entity responsible for the file accessed. -/
  | fileResponsible
  /-- Anyone else. -/
  | other
  deriving DecidableEq, Repr

/-- Defendant's conduct. -/
inductive Conduct where
  /-- (a)(1) P02: obtained access to a file other than as provided in Section 1785.11. -/
  | accessedFile
  /-- (a)(2) P03: obtained data from a file other than as provided in Section 1785.11. -/
  | obtainedData
  /-- (a)(3) P04: used data received from a file contrary to an agreement with the consumer credit reporting agency. -/
  | misusedData
  /-- Other conduct. -/
  | other
  deriving DecidableEq, Repr

/-- A civil penalty action, from CIV 1785.19. -/
structure Case where
  /-- Who brings the action. -/
  plaintiff : Plaintiff := Plaintiff.other
  /-- What the defendant did. -/
  conduct : Conduct := Conduct.other
  /-- P02, P03: the defendant acted knowingly and willfully (not required for misuse of data under (a)(3)). -/
  knowingAndWillful : Bool := false
  /-- P07: the plaintiff prevailed in the action. -/
  plaintiffPrevailed : Bool := false
  deriving DecidableEq, Repr

/-- Whether the action under (a) may be brought. -/
-- (a) "a consumer may bring an action for a civil penalty ... against any of the following:
-- (1) A person who knowingly and willfully obtains access to a file other than as provided in
-- Section 1785.11. (2) Any person who knowingly and willfully obtains data from a file other than
-- as provided in Section 1785.11. (3) A person who uses the data received from a file in a manner
-- contrary to an agreement with the consumer credit reporting agency."
-- "Such an action may also be brought by the person or entity responsible for the file accessed."
-- Reading: the file-responsible plaintiff may sue on all three grounds.
def mayBringAction (c : Case) : Bool :=
  let plaintiffOk := match c.plaintiff with
    | Plaintiff.consumer => true
    | Plaintiff.fileResponsible => true
    | Plaintiff.other => false
  let conductOk := match c.conduct with
    | Conduct.accessedFile => c.knowingAndWillful
    | Conduct.obtainedData => c.knowingAndWillful
    | Conduct.misusedData => true
    | Conduct.other => false
  plaintiffOk && conductOk

/-- Maximum civil penalty in cents the plaintiff can be awarded (P01, P07): 250000 if the action may
be brought and the plaintiff prevailed, else 0. Does not cover costs, attorney fees, or other remedies. -/
-- (a) "a civil penalty, not to exceed two thousand five hundred dollars ($2,500)"
-- (b) "If a plaintiff prevails in an action under subdivision (a) he or she shall be awarded the
-- civil penalty, costs, and reasonable attorney fees."
def maxPenaltyCents (c : Case) : Nat :=
  if mayBringAction c && c.plaintiffPrevailed then 250000 else 0

#guard mayBringAction { plaintiff := Plaintiff.consumer, conduct := Conduct.accessedFile, knowingAndWillful := true } == true
#guard mayBringAction { plaintiff := Plaintiff.consumer, conduct := Conduct.accessedFile, knowingAndWillful := false } == false
#guard mayBringAction { plaintiff := Plaintiff.consumer, conduct := Conduct.obtainedData, knowingAndWillful := true } == true
#guard mayBringAction { plaintiff := Plaintiff.consumer, conduct := Conduct.obtainedData, knowingAndWillful := false } == false
#guard mayBringAction { plaintiff := Plaintiff.consumer, conduct := Conduct.misusedData, knowingAndWillful := false } == true
#guard mayBringAction { plaintiff := Plaintiff.consumer, conduct := Conduct.other, knowingAndWillful := true } == false
#guard mayBringAction { plaintiff := Plaintiff.fileResponsible, conduct := Conduct.misusedData } == true
#guard mayBringAction { plaintiff := Plaintiff.other, conduct := Conduct.misusedData } == false
#guard maxPenaltyCents { plaintiff := Plaintiff.consumer, conduct := Conduct.misusedData, plaintiffPrevailed := true } == 250000
#guard maxPenaltyCents { plaintiff := Plaintiff.consumer, conduct := Conduct.misusedData, plaintiffPrevailed := false } == 0
#guard maxPenaltyCents { plaintiff := Plaintiff.other, conduct := Conduct.misusedData, plaintiffPrevailed := true } == 0
#guard maxPenaltyCents { plaintiff := Plaintiff.fileResponsible, conduct := Conduct.accessedFile, knowingAndWillful := true, plaintiffPrevailed := true } == 250000

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- consumer, knowing access (P01 P02): (a)(1)
#guard (mayBringAction {plaintiff := Plaintiff.consumer, conduct := Conduct.accessedFile, knowingAndWillful := true} == true)

-- consumer, access not knowing (P02): (a)(1) requires knowingly and willfully
#guard (mayBringAction {plaintiff := Plaintiff.consumer, conduct := Conduct.accessedFile} == false)

-- consumer, knowing data obtained (P03): (a)(2)
#guard (mayBringAction {plaintiff := Plaintiff.consumer, conduct := Conduct.obtainedData, knowingAndWillful := true} == true)

-- consumer, data obtained not knowing (P03): (a)(2) requires knowingly and willfully
#guard (mayBringAction {plaintiff := Plaintiff.consumer, conduct := Conduct.obtainedData} == false)

-- consumer, misuse not knowing (P04): (a)(3) has no knowing requirement
#guard (mayBringAction {plaintiff := Plaintiff.consumer, conduct := Conduct.misusedData} == true)

-- consumer, misuse knowing (P04): (a)(3)
#guard (mayBringAction {plaintiff := Plaintiff.consumer, conduct := Conduct.misusedData, knowingAndWillful := true} == true)

-- consumer, other conduct (P01): conduct not listed
#guard (mayBringAction {plaintiff := Plaintiff.consumer, conduct := Conduct.other, knowingAndWillful := true} == false)

-- other plaintiff (P01 P05): only consumer or file-responsible person
#guard (mayBringAction {plaintiff := Plaintiff.other, conduct := Conduct.accessedFile, knowingAndWillful := true} == false)

-- file-responsible entity, knowing access (P05 P02): P05 lets person responsible for file accessed sue
#guard (mayBringAction {plaintiff := Plaintiff.fileResponsible, conduct := Conduct.accessedFile, knowingAndWillful := true} == true)

-- file-responsible entity, access not knowing (P05 P02): underlying (a)(1) conduct not met
#guard (mayBringAction {plaintiff := Plaintiff.fileResponsible, conduct := Conduct.accessedFile} == false)

-- consumer prevails on misuse (P01 P04 P07): penalty up to $2,500 awarded to prevailing plaintiff
#guard (maxPenaltyCents {plaintiff := Plaintiff.consumer, conduct := Conduct.misusedData, plaintiffPrevailed := true} == 250000)

-- consumer does not prevail (P07): award only if plaintiff prevails
#guard (maxPenaltyCents {plaintiff := Plaintiff.consumer, conduct := Conduct.misusedData} == 0)

-- prevailed but no valid claim (P02 P07): action not available without knowing and willful
#guard (maxPenaltyCents {plaintiff := Plaintiff.consumer, conduct := Conduct.accessedFile, plaintiffPrevailed := true} == 0)

-- other plaintiff prevailed (P01 P07): action not available
#guard (maxPenaltyCents {plaintiff := Plaintiff.other, conduct := Conduct.misusedData, plaintiffPrevailed := true} == 0)

-- file-responsible prevails (P05 P07): $2,500 cap
#guard (maxPenaltyCents {plaintiff := Plaintiff.fileResponsible, conduct := Conduct.accessedFile, knowingAndWillful := true, plaintiffPrevailed := true} == 250000)

-- consumer prevails on knowing data obtaining (P03 P07): $2,500 cap
#guard (maxPenaltyCents {plaintiff := Plaintiff.consumer, conduct := Conduct.obtainedData, knowingAndWillful := true, plaintiffPrevailed := true} == 250000)

end CaliforniaLaw.CIV.S1785_19
