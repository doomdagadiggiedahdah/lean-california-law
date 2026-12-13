/-!
# Commercial Code § 1301

Status: **passed**

## The law

Stats. 2023, Ch. 210, Sec. 3 (SB 95, 2023-24 session). In force from 2024-01-01.

**P01** (a) Except as otherwise provided in this section, when a transaction bears a reasonable relation to this state and also to another state or nation, the parties may agree that the law either of this state or of the other state or nation shall govern their rights and duties.

**P02** (b) In the absence of an agreement effective under subdivision (a), and except as provided in subdivision (c), this code applies to transactions bearing an appropriate relation to this state.

**P03** (c) If one of the following provisions specifies the applicable law, that provision governs and a contrary agreement is effective only
to the extent permitted by the law so specified:

**P04** (1) Section 2402.
(2) Section 4102.

**P05** (3) Section 5116.
(4) Section 6103.

**P06** (5) Section 8110.
(6) Sections 9301 to 9307, inclusive.

**P07** (7) Sections 10105 and 10106.

**P08** (8) Section 11507.
(9) Section 12107.
-/

/-!
## Choices made where the text is open

- Under (c), a contrary agreement is "effective only to the extent permitted by the law so specified". I read that as a necessary condition and also require the (a) reasonable relation to both jurisdictions. Should a permitted contrary agreement be effective even without that dual relation?
- Under (c) "to the extent" could mean a partial override. The header returns one jurisdiction, so I treat the agreement as all or nothing.
- When no agreement is effective and the transaction has no appropriate relation to this state, the section does not say, so I return notDetermined.
- When there is an agreement but the transaction relates only to this state (or only to another), the agreement is not effective under (a). I fall back to (b) and use appropriateRelationToThisState. Confirm.
- "Reasonable relation" in (a) and "appropriate relation" in (b) are worded differently. I keep them as separate facts, as the header does. Whether they mean the same is unclear.
- The (c) list says "Sections 9301 to 9307, inclusive" and others. The header collapses them into one boolean, so I cannot tell which provision applies.
- When a listed provision specifies the law and permits a contrary agreement, whether that agreement must also meet subdivision (a)'s reasonable-relation test (e.g. contrary agreement for another state's law with no reasonable relation to that state).
- Whether the permitting of a contrary agreement can be partial ("only to the extent permitted"), which a yes/no field can't capture.
-/

/-!
## Points a checker marked as unclear or missing

- under (c) the model additionally requires the contrary agreement to satisfy (a)'s dual-relation test; (a) is 'except as otherwise provided in this section', so whether (c)-permitted agreements still need (a)'s relation is open. Fair reading.
- 'effective only to the extent permitted' allows partial effectiveness; the Bool specifiedLawPermitsContraryAgreement cannot express a partially effective agreement.
- the list of provisions (2402, 4102, 5116, 6103, 8110, 9301-9307, 10105, 10106, 11507, 12107) is collapsed into one Bool, so section-number boundaries cannot be tested.
-/

namespace CaliforniaLaw.COM.S1301

/-- Which law the parties agreed would govern (P01). -/
inductive Chosen where
  /-- No effective agreement on governing law. -/
  | noAgreement
  /-- Agreed that the law of this state (California) governs. -/
  | thisState
  /-- Agreed that the law of another state or nation governs. -/
  | otherJurisdiction
  deriving DecidableEq, Repr

/-- Facts about a transaction (COM 1301). -/
structure Case where
  /-- The transaction bears a reasonable relation to this state (P01). -/
  relatedToThisState : Bool := false
  /-- The transaction also bears a reasonable relation to another state or nation (P01). -/
  relatedToOther : Bool := false
  /-- What the parties agreed (P01). -/
  agreement : Chosen := Chosen.noAgreement
  /-- The transaction bears an appropriate relation to this state (P02). -/
  appropriateRelationToThisState : Bool := false
  /-- One of the listed provisions in (c) (Sections 2402, 4102, 5116, 6103, 8110, 9301-9307, 10105, 10106, 11507, 12107) specifies the applicable law (P03-P08). -/
  listedProvisionSpecifiesLaw : Bool := false
  /-- When such a provision specifies the law: it specifies this state's law (true) or another's (false) (P03). -/
  listedProvisionPointsToThisState : Bool := false
  /-- When such a provision specifies the law: the specified law permits a contrary agreement (P03). -/
  specifiedLawPermitsContraryAgreement : Bool := false
  deriving DecidableEq, Repr

/-- Result: which law governs. -/
inductive Governing where
  /-- The law of this state (California) governs. -/
  | thisState
  /-- The law of another state or nation governs. -/
  | otherJurisdiction
  /-- This section does not say. -/
  | notDetermined
  deriving DecidableEq, Repr

/-- Helper: the law an agreement points to. -/
def agreedLaw : Chosen → Governing
  | Chosen.thisState => Governing.thisState
  | Chosen.otherJurisdiction => Governing.otherJurisdiction
  | Chosen.noAgreement => Governing.notDetermined

/-- Which jurisdiction's law governs the parties' rights and duties under this section. It does NOT cover content of the listed provisions. -/
-- (a) "Except as otherwise provided in this section, when a transaction bears a reasonable relation
-- to this state and also to another state or nation, the parties may agree that the law either of
-- this state or of the other state or nation shall govern their rights and duties."
-- (b) "In the absence of an agreement effective under subdivision (a), and except as provided in
-- subdivision (c), this code applies to transactions bearing an appropriate relation to this state."
-- (c) "If one of the following provisions specifies the applicable law, that provision governs and a
-- contrary agreement is effective only to the extent permitted by the law so specified"
-- Reading: with a listed provision, the specified law governs unless there is an agreement that
-- differs from it, that is otherwise effective under (a) (relation to both), and that the specified
-- law permits. Otherwise, an agreement effective under (a) governs; otherwise (b).
def governingLaw (c : Case) : Governing :=
  let specified : Governing :=
    if c.listedProvisionPointsToThisState then Governing.thisState else Governing.otherJurisdiction
  let related : Bool := c.relatedToThisState && c.relatedToOther
  let hasAgreement : Bool := c.agreement != Chosen.noAgreement
  if c.listedProvisionSpecifiesLaw then
    if hasAgreement && agreedLaw c.agreement != specified && related && c.specifiedLawPermitsContraryAgreement
    then agreedLaw c.agreement
    else specified
  else if hasAgreement && related then agreedLaw c.agreement
  else if c.appropriateRelationToThisState then Governing.thisState
  else Governing.notDetermined

#guard governingLaw { relatedToThisState := true, relatedToOther := true, agreement := Chosen.thisState } == Governing.thisState
#guard governingLaw { relatedToThisState := true, relatedToOther := true, agreement := Chosen.otherJurisdiction } == Governing.otherJurisdiction
#guard governingLaw { relatedToThisState := true, relatedToOther := false, agreement := Chosen.otherJurisdiction } == Governing.notDetermined
#guard governingLaw { relatedToThisState := true, relatedToOther := false, agreement := Chosen.otherJurisdiction, appropriateRelationToThisState := true } == Governing.thisState
#guard governingLaw { relatedToThisState := true, relatedToOther := true, appropriateRelationToThisState := true } == Governing.thisState
#guard governingLaw { relatedToThisState := true, relatedToOther := true } == Governing.notDetermined
#guard governingLaw {} == Governing.notDetermined
#guard governingLaw { listedProvisionSpecifiesLaw := true, listedProvisionPointsToThisState := true, relatedToThisState := true, relatedToOther := true, agreement := Chosen.otherJurisdiction } == Governing.thisState
#guard governingLaw { listedProvisionSpecifiesLaw := true, listedProvisionPointsToThisState := true, specifiedLawPermitsContraryAgreement := true, relatedToThisState := true, relatedToOther := true, agreement := Chosen.otherJurisdiction } == Governing.otherJurisdiction
#guard governingLaw { listedProvisionSpecifiesLaw := true, listedProvisionPointsToThisState := false } == Governing.otherJurisdiction
#guard governingLaw { listedProvisionSpecifiesLaw := true, listedProvisionPointsToThisState := true, specifiedLawPermitsContraryAgreement := true, agreement := Chosen.otherJurisdiction } == Governing.thisState
#guard governingLaw { listedProvisionSpecifiesLaw := true, listedProvisionPointsToThisState := true, specifiedLawPermitsContraryAgreement := true, relatedToThisState := true, relatedToOther := true, agreement := Chosen.thisState } == Governing.thisState

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- agreement for this state, both related (P01): parties may agree to this state's law
#guard (governingLaw {relatedToThisState := true, relatedToOther := true, agreement := Chosen.thisState} == Governing.thisState)

-- agreement for other, both related (P01): parties may agree to other law
#guard (governingLaw {relatedToThisState := true, relatedToOther := true, agreement := Chosen.otherJurisdiction} == Governing.otherJurisdiction)

-- effective agreement beats appropriate relation (P01 P02): (b) only in absence of effective agreement
#guard (governingLaw {relatedToThisState := true, relatedToOther := true, agreement := Chosen.otherJurisdiction, appropriateRelationToThisState := true} == Governing.otherJurisdiction)

-- no agreement, appropriate relation (P02): code applies to transactions with appropriate relation
#guard (governingLaw {relatedToThisState := true, relatedToOther := true, appropriateRelationToThisState := true} == Governing.thisState)

-- no agreement, no appropriate relation (P02): section does not say
#guard (governingLaw {relatedToThisState := true, relatedToOther := true, appropriateRelationToThisState := false} == Governing.notDetermined)

-- agreement for other, no relation to other, appropriate (P01 P02): agreement not effective under (a); (b) applies
#guard (governingLaw {relatedToThisState := true, relatedToOther := false, agreement := Chosen.otherJurisdiction, appropriateRelationToThisState := true} == Governing.thisState)

-- agreement for other, no relation to other, not appropriate (P01 P02): no effective agreement, no appropriate relation
#guard (governingLaw {relatedToThisState := true, relatedToOther := false, agreement := Chosen.otherJurisdiction, appropriateRelationToThisState := false} == Governing.notDetermined)

-- agreement, no relation to this state, not appropriate (P01 P02): agreement not effective; (b) not met
#guard (governingLaw {relatedToThisState := false, relatedToOther := true, agreement := Chosen.otherJurisdiction, appropriateRelationToThisState := false} == Governing.notDetermined)

-- defaults (P01 P02): nothing
#guard (governingLaw {} == Governing.notDetermined)

-- listed provision points here, no agreement (P03): listed provision governs
#guard (governingLaw {listedProvisionSpecifiesLaw := true, listedProvisionPointsToThisState := true} == Governing.thisState)

-- listed provision points elsewhere, appropriate relation (P02 P03): (b) is subject to (c); provision governs
#guard (governingLaw {listedProvisionSpecifiesLaw := true, listedProvisionPointsToThisState := false, appropriateRelationToThisState := true} == Governing.otherJurisdiction)

-- listed provision points elsewhere, no relations (P03): provision governs
#guard (governingLaw {listedProvisionSpecifiesLaw := true, listedProvisionPointsToThisState := false} == Governing.otherJurisdiction)

-- listed here, contrary agreement not permitted (P01 P03): contrary agreement effective only to extent permitted
#guard (governingLaw {relatedToThisState := true, relatedToOther := true, agreement := Chosen.otherJurisdiction, appropriateRelationToThisState := true, listedProvisionSpecifiesLaw := true, listedProvisionPointsToThisState := true, specifiedLawPermitsContraryAgreement := false} == Governing.thisState)

-- listed elsewhere, contrary agreement not permitted (P01 P03): provision governs over contrary agreement
#guard (governingLaw {relatedToThisState := true, relatedToOther := true, agreement := Chosen.thisState, appropriateRelationToThisState := true, listedProvisionSpecifiesLaw := true, listedProvisionPointsToThisState := false, specifiedLawPermitsContraryAgreement := false} == Governing.otherJurisdiction)

-- listed here, agreement matches (P01 P03): same result either way
#guard (governingLaw {relatedToThisState := true, relatedToOther := true, agreement := Chosen.thisState, listedProvisionSpecifiesLaw := true, listedProvisionPointsToThisState := true} == Governing.thisState)

-- listed elsewhere, agreement matches (P01 P03): same result either way
#guard (governingLaw {relatedToThisState := true, relatedToOther := true, agreement := Chosen.otherJurisdiction, listedProvisionSpecifiesLaw := true, listedProvisionPointsToThisState := false} == Governing.otherJurisdiction)

-- listed here, contrary agreement permitted (P01 P03): contrary agreement effective as permitted by specified law
#guard (governingLaw {relatedToThisState := true, relatedToOther := true, agreement := Chosen.otherJurisdiction, listedProvisionSpecifiesLaw := true, listedProvisionPointsToThisState := true, specifiedLawPermitsContraryAgreement := true} == Governing.otherJurisdiction)

-- listed elsewhere, contrary agreement permitted (P01 P03): contrary agreement effective as permitted
#guard (governingLaw {relatedToThisState := true, relatedToOther := true, agreement := Chosen.thisState, listedProvisionSpecifiesLaw := true, listedProvisionPointsToThisState := false, specifiedLawPermitsContraryAgreement := true} == Governing.thisState)

end CaliforniaLaw.COM.S1301
