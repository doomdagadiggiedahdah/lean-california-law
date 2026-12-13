/-!
# Code of Civil Procedure § 116.420

Status: **passed**

## The law

Stats. 1994, Ch. 231, Sec. 1 (SB 1771, 1993-94 session). In force from 1995-01-01.

**P01** (a) No claim shall be filed or maintained in small claims court by the assignee of the claim.

**P02** (b) This section does not prevent the filing or defense of an action in the small claims court by (1) a trustee in bankruptcy in the exercise of the trustee’s duties as trustee, or (2) by the holder of a security agreement, retail installment contract, or lien contract subject to the Unruh Act (Chapter 1 (commencing with Section 1801) of Title 2 of Part 4 of Division 3 of the
Civil Code) or the Automobile Sales Finance Act (Chapter 2b (commencing with Section 2981) of Title 14 of Part 4 of Division 3 of the Civil Code), purchased by the holder for the holder’s portfolio of investments, provided that the holder is not an assignee for the purpose of collection.

**P03** (c) This section does not prevent the filing in small claims court by a local government which is self-insured for purposes of workers’ compensation and is seeking subrogation pursuant to Section 3852 of the Labor Code.
-/

/-!
## Choices made where the text is open

- If a bankruptcy trustee is not acting in the exercise of trustee duties, or a self-insured local government does not seek Labor Code 3852 subrogation, is the claim barred? I treated it as barred (the exception does not apply), but the text only bars "assignees", so a person who is not an assignee might be allowed.
- Is a contract holder who did not buy the contract for its investment portfolio (but is not an assignee for collection) barred? I treated it as barred, because P02 grants the exception only if both conditions hold.
- Does "provided that the holder is not an assignee for the purpose of collection" attach to the trustee exception too? I read it as attaching only to the contract-holder exception.
- A bankruptcy trustee not acting in the exercise of trustee duties: the (b)(1) exception does not apply, but the section only bars assignees, and it does not say whether such a trustee counts as an assignee.
- A contract holder who did not buy the contract for its portfolio and is not an assignee for collection (for example, the original seller): it does not get the (b)(2) exception, but it may not be an assignee at all.
- A self-insured local government whose claim is not a 3852 subrogation claim: the (c) exception does not apply, but the section does not say whether it is an assignee.
-/

/-!
## Points a checker marked as unclear or missing

- P03 says the local-government exception covers 'filing'; the code treats it as allowing filing and maintaining. Fair reading.
- there is no fact saying whether a bankruptcyTrustee or selfInsuredLocalGovernment party is actually an assignee. The code bars them whenever their exception condition fails, but the section bars only assignees. E.g., a self-insured local government suing on its own non-subrogation claim is not barred; the user must re-label it 'original' to get the right answer.
-/

namespace CaliforniaLaw.CCP.S116_420

/-- Who is the plaintiff/party in the small claims action (P01, P02, P03). -/
inductive PartyKind where
  /-- An ordinary party suing on its own claim (not an assignee). -/
  | original
  /-- An assignee of the claim (P01). -/
  | assignee
  /-- A trustee in bankruptcy acting in the exercise of trustee duties (P02(b)(1)). -/
  | bankruptcyTrustee
  /-- Holder of a security agreement, retail installment contract, or lien contract subject to the Unruh Act or the Automobile Sales Finance Act (P02(b)(2)). -/
  | contractHolder
  /-- A local government self-insured for workers' compensation, seeking subrogation under Labor Code 3852 (P03). -/
  | selfInsuredLocalGovernment
  deriving DecidableEq, Repr

structure Case where
  /-- What kind of party files or defends the small claims action (P01-P03). -/
  party : PartyKind := PartyKind.original
  /-- Only for contractHolder: the contract was purchased by the holder for the holder's portfolio of investments (P02). -/
  purchasedForPortfolio : Bool := false
  /-- Only for contractHolder: the holder is an assignee for the purpose of collection (P02). -/
  assigneeForCollection : Bool := false
  /-- Only for bankruptcyTrustee: the trustee is acting in the exercise of trustee duties (P02). -/
  actingAsTrustee : Bool := false
  /-- Only for selfInsuredLocalGovernment: the claim is a subrogation claim under Labor Code 3852 (P03). -/
  seeksSubrogationLab3852 : Bool := false
  deriving DecidableEq, Repr

/-- True if the claim may be filed or maintained in small claims court by this party (also covers defending for the P02 exceptions). Does NOT cover other small claims requirements (amount, venue, etc.). -/
/- P01: "No claim shall be filed or maintained in small claims court by the assignee of the claim."
   P02: "This section does not prevent the filing or defense of an action in the small claims court by (1) a trustee in bankruptcy in the exercise of the trustee's duties as trustee, or (2) by the holder of a security agreement, retail installment contract, or lien contract ... purchased by the holder for the holder's portfolio of investments, provided that the holder is not an assignee for the purpose of collection."
   P03: "This section does not prevent the filing in small claims court by a local government which is self-insured for purposes of workers' compensation and is seeking subrogation pursuant to Section 3852 of the Labor Code."
   Reading: a kind that is an exception is allowed only when its stated condition holds; otherwise it is treated as an assignee and barred. -/
def claimAllowed (c : Case) : Bool :=
  match c.party with
  | PartyKind.original => true
  | PartyKind.assignee => false
  | PartyKind.bankruptcyTrustee => c.actingAsTrustee
  | PartyKind.contractHolder => c.purchasedForPortfolio && !c.assigneeForCollection
  | PartyKind.selfInsuredLocalGovernment => c.seeksSubrogationLab3852

#guard claimAllowed {} = true
#guard claimAllowed { party := PartyKind.assignee } = false
#guard claimAllowed { party := PartyKind.assignee, purchasedForPortfolio := true, actingAsTrustee := true } = false
#guard claimAllowed { party := PartyKind.bankruptcyTrustee, actingAsTrustee := true } = true
#guard claimAllowed { party := PartyKind.bankruptcyTrustee, actingAsTrustee := false } = false
#guard claimAllowed { party := PartyKind.contractHolder, purchasedForPortfolio := true } = true
#guard claimAllowed { party := PartyKind.contractHolder, purchasedForPortfolio := true, assigneeForCollection := true } = false
#guard claimAllowed { party := PartyKind.contractHolder, purchasedForPortfolio := false } = false
#guard claimAllowed { party := PartyKind.selfInsuredLocalGovernment, seeksSubrogationLab3852 := true } = true
#guard claimAllowed { party := PartyKind.selfInsuredLocalGovernment, seeksSubrogationLab3852 := false } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- original party suing on own claim (P01): only assignees are barred; an original party is not an assignee
#guard (claimAllowed {} == true)

-- plain assignee (P01): no claim shall be filed or maintained by the assignee
#guard (claimAllowed {party := PartyKind.assignee} == false)

-- assignee with portfolio flags set (P01 P02): the portfolio exception is for holders of Unruh/ASFA contracts, not ordinary assignees
#guard (claimAllowed {party := PartyKind.assignee, purchasedForPortfolio := true} == false)

-- assignee with trustee flag set (P01 P02): not a trustee in bankruptcy; assignee bar applies
#guard (claimAllowed {party := PartyKind.assignee, actingAsTrustee := true} == false)

-- assignee with subrogation flag set (P01 P03): not a self-insured local government; assignee bar applies
#guard (claimAllowed {party := PartyKind.assignee, seeksSubrogationLab3852 := true} == false)

-- bankruptcy trustee acting as trustee (P02): (b)(1) trustee in exercise of duties is not prevented
#guard (claimAllowed {party := PartyKind.bankruptcyTrustee, actingAsTrustee := true} == true)

-- bankruptcy trustee acting, extra flags (P02): trustee exception met; other flags irrelevant
#guard (claimAllowed {party := PartyKind.bankruptcyTrustee, actingAsTrustee := true, purchasedForPortfolio := true, seeksSubrogationLab3852 := true} == true)

-- contract holder bought for portfolio, not collection (P02): (b)(2) exception fully met
#guard (claimAllowed {party := PartyKind.contractHolder, purchasedForPortfolio := true, assigneeForCollection := false} == true)

-- contract holder portfolio but assignee for collection (P01 P02): proviso fails: holder is an assignee for collection, so the assignee bar applies
#guard (claimAllowed {party := PartyKind.contractHolder, purchasedForPortfolio := true, assigneeForCollection := true} == false)

-- contract holder not portfolio and assignee for collection (P01 P02): an assignee for collection is an assignee and neither condition of (b)(2) holds
#guard (claimAllowed {party := PartyKind.contractHolder, purchasedForPortfolio := false, assigneeForCollection := true} == false)

-- contract holder exception with trustee flag (P02): (b)(2) exception met; trustee flag irrelevant
#guard (claimAllowed {party := PartyKind.contractHolder, purchasedForPortfolio := true, actingAsTrustee := true} == true)

-- self-insured local government seeking 3852 subrogation (P03): (c) does not prevent filing
#guard (claimAllowed {party := PartyKind.selfInsuredLocalGovernment, seeksSubrogationLab3852 := true} == true)

-- local government subrogation with other flags (P03): (c) exception met
#guard (claimAllowed {party := PartyKind.selfInsuredLocalGovernment, seeksSubrogationLab3852 := true, assigneeForCollection := false, actingAsTrustee := true} == true)

-- audit 1 case 0 (whole section): The (b)(2) exception for contract holders covers only contracts purchased for the holder's portfolio. Here the contract was not, so the exception does not apply, and the holder, who took the contract by assignment, is barred by (a).
#guard !(claimAllowed { party := PartyKind.contractHolder, purchasedForPortfolio := false, assigneeForCollection := false } == true)

end CaliforniaLaw.CCP.S116_420
