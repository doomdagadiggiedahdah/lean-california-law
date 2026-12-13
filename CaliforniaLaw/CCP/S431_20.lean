/-!
# Code of Civil Procedure § 431.20

Status: **passed**

## The law

Stats. 1971, Ch. 244. In force from between 1971-01-01 and 1973-01-01 (exact day not in files).

**P01** (a) Every material allegation of the complaint or cross-complaint, not controverted by the answer, shall, for the purposes of the action, be taken as true.

**P02** (b) The statement of any new matter in the answer, in avoidance or constituting a defense, shall, on the trial, be deemed controverted by the opposite party.
-/

/-!
## Choices made where the text is open

- An allegation that is only partly denied (or denied only for lack of information) is counted here as controverted or not by the single flag; a person must decide how partial denials are flagged.
- Non-material allegations are simply not counted as taken as true; the section says nothing about them.
- P02 "on the trial": I count nothing when the question is not about the trial (atTrial false), following the header.
-/

/-!
## Points a checker marked as unclear or missing

- P02 says 'on the trial'. The code returns 0 outside trial. The text applies the deeming only at trial, so this is a fair reading.
- Case has no flag for whether a statement in the answer is genuinely 'new matter' (in avoidance or a defense) rather than a denial. Every entry in newMatters is assumed to qualify.
-/

namespace CaliforniaLaw.CCP.S431_20

/-- One material allegation of a complaint or cross-complaint (P01). -/
structure Allegation where
  /-- The allegation is material (P01). -/
  material : Bool := true
  /-- The answer controverts (denies) this allegation (P01). -/
  controverted : Bool := false
  deriving DecidableEq, Repr

/-- One statement of new matter in the answer, in avoidance or constituting a defense (P02). -/
structure NewMatter where
  /-- The opposite party has actually filed a response to it; irrelevant at trial since P02 deems it controverted. -/
  oppositeResponded : Bool := false
  deriving DecidableEq, Repr

/-- The pleadings in one action (complaint or cross-complaint and the answer to it). -/
structure Case where
  /-- Allegations of the complaint or cross-complaint (P01). -/
  allegations : List Allegation := []
  /-- New-matter statements in the answer (P02). -/
  newMatters : List NewMatter := []
  /-- The question concerns the trial (P02 applies "on the trial"). -/
  atTrial : Bool := true
  deriving DecidableEq, Repr

/-- Number of allegations that, for purposes of the action, are taken as true: material allegations not controverted by the answer (P01). Does NOT cover whether an allegation is actually true or non-material allegations. -/
/- P01: "Every material allegation of the complaint or cross-complaint, not controverted by the answer, shall, for the purposes of the action, be taken as true." -/
def allegationsTakenAsTrue (c : Case) : Nat :=
  (c.allegations.filter (fun a => a.material && !a.controverted)).length

/-- Number of new-matter statements in the answer deemed controverted by the opposite party at trial (P02). Zero if the question is not about the trial. Does NOT cover whether the defense succeeds. -/
/- P02: "The statement of any new matter in the answer, in avoidance or constituting a defense, shall, on the trial, be deemed controverted by the opposite party." -/
def newMattersDeemedControverted (c : Case) : Nat :=
  if c.atTrial then c.newMatters.length else 0

-- Tests
#guard allegationsTakenAsTrue {} = 0
#guard allegationsTakenAsTrue { allegations := [{}] } = 1
#guard allegationsTakenAsTrue { allegations := [{ controverted := true }] } = 0
#guard allegationsTakenAsTrue { allegations := [{ material := false }] } = 0
#guard allegationsTakenAsTrue { allegations := [{}, { controverted := true }, {}, { material := false }] } = 2
#guard newMattersDeemedControverted {} = 0
#guard newMattersDeemedControverted { newMatters := [{}, { oppositeResponded := true }] } = 2
#guard newMattersDeemedControverted { newMatters := [{}], atTrial := false } = 0
#guard newMattersDeemedControverted { newMatters := [{}, {}, {}], atTrial := true } = 3

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- empty pleadings (P01): no allegations to take as true
#guard (allegationsTakenAsTrue ({} : Case) == 0)

-- one material uncontroverted allegation (P01): material, not controverted, taken as true
#guard (allegationsTakenAsTrue ({ allegations := [({} : Allegation)] } : Case) == 1)

-- controverted allegation (P01): controverted by the answer
#guard (allegationsTakenAsTrue ({ allegations := [({ controverted := true } : Allegation)] } : Case) == 0)

-- non-material uncontroverted allegation (P01): only material allegations are taken as true
#guard (allegationsTakenAsTrue ({ allegations := [({ material := false } : Allegation)] } : Case) == 0)

-- non-material and controverted (P01): fails both conditions
#guard (allegationsTakenAsTrue ({ allegations := [({ material := false, controverted := true } : Allegation)] } : Case) == 0)

-- mixed allegations (P01): two material uncontroverted of four
#guard (allegationsTakenAsTrue ({ allegations := [({} : Allegation), ({ controverted := true } : Allegation), ({ material := false } : Allegation), ({} : Allegation)] } : Case) == 2)

-- all controverted (P01): answer controverts everything
#guard (allegationsTakenAsTrue ({ allegations := [({ controverted := true } : Allegation), ({ controverted := true } : Allegation)] } : Case) == 0)

-- allegations taken as true outside trial too (P01): for the purposes of the action, not just trial
#guard (allegationsTakenAsTrue ({ allegations := [({} : Allegation)], atTrial := false } : Case) == 1)

-- two new matters at trial (P02): each deemed controverted on the trial
#guard (newMattersDeemedControverted ({ newMatters := [({} : NewMatter), ({} : NewMatter)] } : Case) == 2)

-- new matters not at trial (P02): function defined as zero outside trial
#guard (newMattersDeemedControverted ({ newMatters := [({} : NewMatter), ({} : NewMatter)], atTrial := false } : Case) == 0)

-- new matter actually responded to (P02): deemed controverted regardless of response
#guard (newMattersDeemedControverted ({ newMatters := [({ oppositeResponded := true } : NewMatter)] } : Case) == 1)

-- no new matter (P02): nothing to deem controverted
#guard (newMattersDeemedControverted ({ allegations := [({} : Allegation)] } : Case) == 0)

-- allegations do not affect new matter count (P01 P02): one new matter statement
#guard (newMattersDeemedControverted ({ allegations := [({} : Allegation), ({ controverted := true } : Allegation), ({} : Allegation)], newMatters := [({} : NewMatter)] } : Case) == 1)

end CaliforniaLaw.CCP.S431_20
