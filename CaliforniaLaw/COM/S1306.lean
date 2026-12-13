/-!
# Commercial Code § 1306

Status: **passed**

## The law

Stats. 2023, Ch. 210, Sec. 4 (SB 95, 2023-24 session). In force from 2024-01-01.

**P01** A claim or right arising out of an alleged breach may be discharged in whole or in part without consideration by agreement of the aggrieved party in a signed record.
-/

/-!
## Choices made where the text is open

- "Signed record" is read as signed by the aggrieved party, as the header says. The text does not say who must sign.
- Whether the discharge must be "in whole or in part" as the agreement provides, and how much is discharged, is left to the agreement and is not modelled.
- "Alleged breach" is read as requiring only an allegation, not an actual breach.
- Whether the agreement is effective when the record is signed but not by the aggrieved party (P01 says "agreement of the aggrieved party in a signed record" without saying who signs); cases with an agreement but signedRecordByAggrievedParty = false are left out.
-/

/-!
## Points a checker marked as unclear or missing

- P01 says 'by agreement of the aggrieved party in a signed record' without saying who must sign. The code requires a record signed by the aggrieved party, which is a fair reading.
- P01 says the claim 'may be discharged'. The code returns that it is discharged once the conditions are met, and it does not model whether the agreement actually discharged the claim, or how much of it. This is acceptable for a yes/no rule.
-/

namespace CaliforniaLaw.COM.S1306

/-- Facts about one agreement purporting to discharge a claim (COM 1306). -/
structure Case where
  /-- The claim or right arises out of an alleged breach (P01). -/
  arisesFromAllegedBreach : Bool := false
  /-- The aggrieved party agreed to discharge the claim (P01). -/
  aggrievedPartyAgreed : Bool := false
  /-- The agreement is in a record signed by the aggrieved party (P01). -/
  signedRecordByAggrievedParty : Bool := false
  /-- Consideration was given. Included only to show it does not matter (P01). -/
  considerationGiven : Bool := false
  deriving DecidableEq, Repr

/-- True if the claim or right (in whole or in part, as the agreement provides) is
discharged. Consideration is not required. It does NOT say how much is discharged. -/
-- "A claim or right arising out of an alleged breach may be discharged in whole or in part
-- without consideration by agreement of the aggrieved party in a signed record."
-- Consideration is deliberately ignored.
def claimDischarged (c : Case) : Bool :=
  c.arisesFromAllegedBreach && c.aggrievedPartyAgreed && c.signedRecordByAggrievedParty

#guard claimDischarged
  { arisesFromAllegedBreach := true, aggrievedPartyAgreed := true,
    signedRecordByAggrievedParty := true } == true
#guard claimDischarged
  { arisesFromAllegedBreach := true, aggrievedPartyAgreed := true,
    signedRecordByAggrievedParty := true, considerationGiven := true } == true
#guard claimDischarged
  { arisesFromAllegedBreach := true, aggrievedPartyAgreed := true,
    signedRecordByAggrievedParty := false } == false
#guard claimDischarged
  { arisesFromAllegedBreach := true, aggrievedPartyAgreed := false,
    signedRecordByAggrievedParty := true } == false
#guard claimDischarged
  { arisesFromAllegedBreach := false, aggrievedPartyAgreed := true,
    signedRecordByAggrievedParty := true } == false
#guard claimDischarged { considerationGiven := true } == false
#guard claimDischarged {} == false
#guard claimDischarged
  { arisesFromAllegedBreach := true, aggrievedPartyAgreed := true,
    signedRecordByAggrievedParty := true, considerationGiven := false } == true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- breach claim, agreed, signed record, no consideration (P01): discharged without consideration by agreement in a signed record
#guard (claimDischarged {arisesFromAllegedBreach := true, aggrievedPartyAgreed := true, signedRecordByAggrievedParty := true} == true)

-- same with consideration (P01): consideration does not matter
#guard (claimDischarged {arisesFromAllegedBreach := true, aggrievedPartyAgreed := true, signedRecordByAggrievedParty := true, considerationGiven := true} == true)

-- not from alleged breach (P01): section covers only claims arising out of an alleged breach
#guard (claimDischarged {arisesFromAllegedBreach := false, aggrievedPartyAgreed := true, signedRecordByAggrievedParty := true} == false)

-- not from breach, with consideration (P01): consideration does not bring a non-breach claim into the section
#guard (claimDischarged {arisesFromAllegedBreach := false, aggrievedPartyAgreed := true, signedRecordByAggrievedParty := true, considerationGiven := true} == false)

-- aggrieved party did not agree (P01): requires agreement of the aggrieved party
#guard (claimDischarged {arisesFromAllegedBreach := true, aggrievedPartyAgreed := false, signedRecordByAggrievedParty := true} == false)

-- no agreement, consideration given (P01): consideration cannot replace the aggrieved party's agreement
#guard (claimDischarged {arisesFromAllegedBreach := true, aggrievedPartyAgreed := false, signedRecordByAggrievedParty := true, considerationGiven := true} == false)

-- no breach, no agreement (P01): two required conditions missing
#guard (claimDischarged {arisesFromAllegedBreach := false, aggrievedPartyAgreed := false, signedRecordByAggrievedParty := true} == false)

-- nothing present (P01): no breach claim, no agreement, no record
#guard (claimDischarged {} == false)

-- breach, no agreement, no record (P01): no agreement of the aggrieved party
#guard (claimDischarged {arisesFromAllegedBreach := true} == false)

-- agreed but not breach claim, no record (P01): claim not from alleged breach
#guard (claimDischarged {aggrievedPartyAgreed := true} == false)

-- breach, consideration only (P01): no agreement of the aggrieved party
#guard (claimDischarged {arisesFromAllegedBreach := true, considerationGiven := true} == false)

-- consideration only (P01): consideration alone discharges nothing under this section
#guard (claimDischarged {considerationGiven := true} == false)

end CaliforniaLaw.COM.S1306
