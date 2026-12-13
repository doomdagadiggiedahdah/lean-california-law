/-!
# Civil Code § 1689

Status: **passed**

## The law

Stats. 1961, Ch. 589. In force from between 1961-01-01 and 1963-01-01 (exact day not in files).

**P01** (a) A contract may be rescinded if all the parties thereto consent.

**P02** (b) A party to a contract may rescind the contract in the following cases:

**P03** (1) If the consent of the party rescinding, or of any party jointly contracting with him, was given by mistake, or obtained through duress, menace, fraud, or undue influence, exercised by or with the connivance of the party as to whom he rescinds, or of any other party to the contract jointly interested with such party.

**P04** (2) If the consideration for the obligation of the rescinding party fails, in whole or in part, through the fault of the party as to whom he rescinds.

**P05** (3) If the consideration for the obligation of the rescinding party becomes entirely void from any cause.

**P06** (4) If the consideration for the obligation of the rescinding party, before it is rendered to him, fails in a material respect from any cause.

**P07** (5) If the contract is unlawful for causes which do not appear in its terms or conditions, and the parties are not equally at fault.

**P08** (6) If the public interest will be prejudiced by permitting the contract to stand.

**P09** (7) Under the circumstances provided for in Sections 39, 1533, 1566,
1785, 1789, 1930 and 2314 of this code, Section 2470 of the Corporations Code, Sections 331, 338, 359, 447, 1904 and 2030 of the Insurance Code or any other statute providing for rescission.
-/

/-!
## Choices made where the text is open

- In (b)(1), does "exercised by or with the connivance of the party as to whom he rescinds" limit only duress, menace, fraud and undue influence, or also mistake? The rule lets mistake alone suffice.
-/

/-!
## Points a checker marked as unclear or missing

- In P03, the code treats mistake alone as enough and applies 'exercised by or with the connivance of' only to duress, menace, fraud or undue influence. The grammar allows that reading, though the clause could also cover mistake.
-/

namespace CaliforniaLaw.CIV.S1689

/-- Facts from the viewpoint of a party who wants to rescind a contract. -/
structure Case where
  /-- All parties to the contract consent to rescission (P01). -/
  allPartiesConsent : Bool := false
  /-- The rescinding party's consent (or a joint contracting party's) was given by mistake (P03). -/
  consentGivenByMistake : Bool := false
  /-- Consent was obtained through duress, menace, fraud, or undue influence (P03). -/
  consentObtainedByDuressMenaceFraudOrUndueInfluence : Bool := false
  /-- That duress, menace, fraud or undue influence was exercised by, or with the connivance of, the party as to whom rescission is sought, or another jointly interested party (P03). -/
  exercisedByOrWithConniveanceOfCounterparty : Bool := false
  /-- The rescinding party's consideration failed in whole or part through the fault of the party as to whom they rescind (P04). -/
  considerationFailedThroughOtherPartysFault : Bool := false
  /-- The rescinding party's consideration became entirely void from any cause (P05). -/
  considerationEntirelyVoid : Bool := false
  /-- The rescinding party's consideration, before being rendered to them, failed in a material respect from any cause (P06). -/
  considerationFailedMateriallyBeforeRendered : Bool := false
  /-- The contract is unlawful for causes not appearing in its terms or conditions (P07). -/
  unlawfulForCausesNotInTerms : Bool := false
  /-- The parties are equally at fault (P07). -/
  partiesEquallyAtFault : Bool := false
  /-- Public interest will be prejudiced by letting the contract stand (P08). -/
  publicInterestPrejudiced : Bool := false
  /-- A listed code section or any other statute provides for rescission in these circumstances (P09). -/
  otherStatuteProvidesRescission : Bool := false
  deriving DecidableEq, Repr

/-- Whether the contract may be rescinded under subdivisions (a) or (b) (P01-P09). Does NOT cover procedure, restitution, or whether the rescission is timely. -/
-- (a) "A contract may be rescinded if all the parties thereto consent."
-- (b)(1) "... given by mistake, or obtained through duress, menace, fraud, or undue influence,
--   exercised by or with the connivance of the party as to whom he rescinds ..."
--   Reading: mistake alone suffices; the "exercised by ... connivance" clause attaches only to
--   duress, menace, fraud or undue influence (matches the header fact). Listed in the open points above.
-- (b)(2) "consideration ... fails, in whole or in part, through the fault of the party as to whom he rescinds."
-- (b)(3) "consideration ... becomes entirely void from any cause."
-- (b)(4) "consideration ..., before it is rendered to him, fails in a material respect from any cause."
-- (b)(5) "contract is unlawful for causes which do not appear in its terms or conditions, and the
--   parties are not equally at fault." (both parts needed)
-- (b)(6) "public interest will be prejudiced by permitting the contract to stand."
-- (b)(7) "... or any other statute providing for rescission."
-- The cases in (b) are alternatives: any one is enough.
def mayRescind (c : Case) : Bool :=
  c.allPartiesConsent
    || c.consentGivenByMistake
    || (c.consentObtainedByDuressMenaceFraudOrUndueInfluence && c.exercisedByOrWithConniveanceOfCounterparty)
    || c.considerationFailedThroughOtherPartysFault
    || c.considerationEntirelyVoid
    || c.considerationFailedMateriallyBeforeRendered
    || (c.unlawfulForCausesNotInTerms && !c.partiesEquallyAtFault)
    || c.publicInterestPrejudiced
    || c.otherStatuteProvidesRescission

#guard mayRescind {} = false
#guard mayRescind { allPartiesConsent := true } = true
#guard mayRescind { consentGivenByMistake := true } = true
#guard mayRescind { consentObtainedByDuressMenaceFraudOrUndueInfluence := true } = false
#guard mayRescind { consentObtainedByDuressMenaceFraudOrUndueInfluence := true, exercisedByOrWithConniveanceOfCounterparty := true } = true
#guard mayRescind { exercisedByOrWithConniveanceOfCounterparty := true } = false
#guard mayRescind { considerationFailedThroughOtherPartysFault := true } = true
#guard mayRescind { considerationEntirelyVoid := true } = true
#guard mayRescind { considerationFailedMateriallyBeforeRendered := true } = true
#guard mayRescind { unlawfulForCausesNotInTerms := true } = true
#guard mayRescind { unlawfulForCausesNotInTerms := true, partiesEquallyAtFault := true } = false
#guard mayRescind { partiesEquallyAtFault := true } = false
#guard mayRescind { publicInterestPrejudiced := true } = true
#guard mayRescind { otherStatuteProvidesRescission := true } = true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- no grounds (P01 P02): no ground applies
#guard (mayRescind {} == false)

-- all consent (P01): (a)
#guard (mayRescind {allPartiesConsent := true} == true)

-- mistake (P03): consent given by mistake
#guard (mayRescind {consentGivenByMistake := true} == true)

-- fraud by counterparty (P03): fraud exercised by party rescinded against
#guard (mayRescind {consentObtainedByDuressMenaceFraudOrUndueInfluence := true, exercisedByOrWithConniveanceOfCounterparty := true} == true)

-- fraud by stranger (P03): must be by or with connivance of the other party
#guard (mayRescind {consentObtainedByDuressMenaceFraudOrUndueInfluence := true, exercisedByOrWithConniveanceOfCounterparty := false} == false)

-- connivance flag alone (P03): no duress etc.
#guard (mayRescind {exercisedByOrWithConniveanceOfCounterparty := true} == false)

-- consideration failed by other's fault (P04): (2)
#guard (mayRescind {considerationFailedThroughOtherPartysFault := true} == true)

-- consideration entirely void (P05): (3)
#guard (mayRescind {considerationEntirelyVoid := true} == true)

-- consideration failed materially before rendered (P06): (4)
#guard (mayRescind {considerationFailedMateriallyBeforeRendered := true} == true)

-- unlawful, unequal fault (P07): (5)
#guard (mayRescind {unlawfulForCausesNotInTerms := true, partiesEquallyAtFault := false} == true)

-- unlawful, equal fault (P07): parties equally at fault
#guard (mayRescind {unlawfulForCausesNotInTerms := true, partiesEquallyAtFault := true} == false)

-- equal fault only (P07): not unlawful
#guard (mayRescind {partiesEquallyAtFault := true} == false)

-- public interest (P08): (6)
#guard (mayRescind {publicInterestPrejudiced := true} == true)

-- other statute (P09): (7)
#guard (mayRescind {otherStatuteProvidesRescission := true} == true)

-- unlawful equal fault but public interest (P07 P08): (6) independently
#guard (mayRescind {unlawfulForCausesNotInTerms := true, partiesEquallyAtFault := true, publicInterestPrejudiced := true} == true)

-- fraud by stranger plus consent (P01 P03): (a) independently
#guard (mayRescind {allPartiesConsent := true, consentObtainedByDuressMenaceFraudOrUndueInfluence := true} == true)

-- fraud by stranger plus mistake (P03): mistake suffices
#guard (mayRescind {consentGivenByMistake := true, consentObtainedByDuressMenaceFraudOrUndueInfluence := true} == true)

end CaliforniaLaw.CIV.S1689
