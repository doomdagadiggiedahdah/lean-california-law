/-!
# Civil Code § 1633.17

Status: **passed**

## The law

Stats. 1999, Ch. 428, Sec. 1 (SB 820, 1999-00 session). In force from 2000-01-01.

**P01** No state agency, board, or commission may require, prohibit, or regulate the use of an electronic signature in a transaction in which the agency, board, or commission is not a party unless a law other than this title expressly authorizes the requirement, prohibition, or regulation.
-/

/-!
## Points a checker marked as unclear or missing

- the code has no fact separating express from implied authorization, or authorization by a law outside this title from authorization within it. That is folded into otherLawExpresslyAuthorizes.
-/

namespace CaliforniaLaw.CIV.S1633_17

/-- Facts about a state body's attempt to regulate electronic signatures (Civil Code 1633.17). -/
structure Case where
  /-- The body is a state agency, board, or commission (P01). -/
  isStateAgencyBoardOrCommission : Bool := true
  /-- The body is itself a party to the transaction (P01). -/
  agencyIsPartyToTransaction : Bool := false
  /-- A law other than this title expressly authorizes the requirement, prohibition, or regulation (P01). -/
  otherLawExpresslyAuthorizes : Bool := false
  deriving DecidableEq, Repr

/-- True if the body may require, prohibit, or regulate the use of an electronic signature in the transaction (P01). Does not cover any other limits on agency power. -/
/- "No state agency, board, or commission may require, prohibit, or regulate the use of an electronic signature in a transaction in which the agency, board, or commission is not a party unless a law other than this title expressly authorizes the requirement, prohibition, or regulation."
   The ban applies only to a state body that is not a party; otherwise this section does not forbid it (true). -/
def mayRegulateElectronicSignature (c : Case) : Bool :=
  !c.isStateAgencyBoardOrCommission || c.agencyIsPartyToTransaction || c.otherLawExpresslyAuthorizes

#guard mayRegulateElectronicSignature {} == false
#guard mayRegulateElectronicSignature { agencyIsPartyToTransaction := true } == true
#guard mayRegulateElectronicSignature { otherLawExpresslyAuthorizes := true } == true
#guard mayRegulateElectronicSignature { isStateAgencyBoardOrCommission := false } == true
#guard mayRegulateElectronicSignature { isStateAgencyBoardOrCommission := false, agencyIsPartyToTransaction := true } == true
#guard mayRegulateElectronicSignature { agencyIsPartyToTransaction := true, otherLawExpresslyAuthorizes := true } == true
#guard mayRegulateElectronicSignature { isStateAgencyBoardOrCommission := true, agencyIsPartyToTransaction := false, otherLawExpresslyAuthorizes := false } == false
#guard mayRegulateElectronicSignature { isStateAgencyBoardOrCommission := false, otherLawExpresslyAuthorizes := true } == true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- state, not party, no law (P01): barred
#guard (mayRegulateElectronicSignature {isStateAgencyBoardOrCommission := true, agencyIsPartyToTransaction := false, otherLawExpresslyAuthorizes := false} == false)

-- state, not party, other law (P01): other law expressly authorizes
#guard (mayRegulateElectronicSignature {isStateAgencyBoardOrCommission := true, agencyIsPartyToTransaction := false, otherLawExpresslyAuthorizes := true} == true)

-- state, party, no law (P01): bar only where agency is not a party
#guard (mayRegulateElectronicSignature {isStateAgencyBoardOrCommission := true, agencyIsPartyToTransaction := true, otherLawExpresslyAuthorizes := false} == true)

-- state, party, other law (P01): party and authorized
#guard (mayRegulateElectronicSignature {isStateAgencyBoardOrCommission := true, agencyIsPartyToTransaction := true, otherLawExpresslyAuthorizes := true} == true)

-- not state, not party, no law (P01): bar covers only state agencies, boards, commissions
#guard (mayRegulateElectronicSignature {isStateAgencyBoardOrCommission := false, agencyIsPartyToTransaction := false, otherLawExpresslyAuthorizes := false} == true)

-- not state, not party, law (P01): bar does not apply
#guard (mayRegulateElectronicSignature {isStateAgencyBoardOrCommission := false, agencyIsPartyToTransaction := false, otherLawExpresslyAuthorizes := true} == true)

-- not state, party, no law (P01): bar does not apply
#guard (mayRegulateElectronicSignature {isStateAgencyBoardOrCommission := false, agencyIsPartyToTransaction := true, otherLawExpresslyAuthorizes := false} == true)

-- not state, party, law (P01): bar does not apply
#guard (mayRegulateElectronicSignature {isStateAgencyBoardOrCommission := false, agencyIsPartyToTransaction := true, otherLawExpresslyAuthorizes := true} == true)

-- defaults (P01): state agency, not party, no authorizing law
#guard (mayRegulateElectronicSignature {} == false)

-- defaults with other law (P01): exception for express authorization
#guard (mayRegulateElectronicSignature {otherLawExpresslyAuthorizes := true} == true)

-- defaults with party (P01): agency is a party
#guard (mayRegulateElectronicSignature {agencyIsPartyToTransaction := true} == true)

-- defaults not state (P01): not a state body
#guard (mayRegulateElectronicSignature {isStateAgencyBoardOrCommission := false} == true)

end CaliforniaLaw.CIV.S1633_17
