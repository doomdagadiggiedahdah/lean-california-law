/-!
# Code of Civil Procedure § 410.40

Status: **passed**

## The law

Stats. 1992, Ch. 615, Sec. 5 (SB 1804, 1991-92 session). In force from 1993-01-01.

**P01** Any person may maintain an action or proceeding in a court of this state against a foreign corporation or nonresident person where the action or proceeding arises out of or relates to any contract, agreement, or undertaking for which a choice of California law has been made in whole or in part by the parties thereto and which (a) is a contract, agreement, or undertaking, contingent or otherwise, relating to a transaction involving in the aggregate not less than one million dollars ($1,000,000), and (b) contains a provision or provisions under which the foreign
corporation or nonresident agrees to submit to the jurisdiction of the courts of this state.

**P02** This section applies to contracts, agreements, and undertakings entered into before, on, or after its effective date; it shall be fully retroactive.

**P03** Contracts, agreements, and undertakings selecting California law entered into before the effective date of this section shall be valid, enforceable, and effective as if this section had been in effect on the date they were entered into; and actions and proceedings commencing in a court of this state before the effective date of this section may be maintained as if this section were in effect on the date they were commenced.
-/

/-!
## Choices made where the text is open

- "(a) ... not less than one million dollars" is read as 1,000,000 dollars or more (100,000,000 cents), including contingent amounts as the header counts them.
-/

namespace CaliforniaLaw.CCP.S410_40

/-- Facts about one contract and one action against a defendant who is a foreign corporation or nonresident. -/
structure Case where
  /-- The defendant is a foreign corporation (P01). -/
  defendantIsForeignCorporation : Bool := false
  /-- The defendant is a nonresident person (P01). -/
  defendantIsNonresidentPerson : Bool := false
  /-- The action or proceeding arises out of or relates to the contract, agreement, or undertaking (P01). -/
  arisesOutOfContract : Bool := true
  /-- The parties chose California law, in whole or in part (P01). -/
  choiceOfCaliforniaLaw : Bool := false
  /-- Aggregate value of the transaction the contract relates to, in cents, counting contingent amounts (P01). -/
  transactionAmountCents : Nat := 0
  /-- The contract contains a provision under which the foreign corporation or nonresident agrees to submit to the jurisdiction of California courts (P01). -/
  hasSubmissionToCaliforniaJurisdiction : Bool := false
  deriving DecidableEq, Repr

/-- True if any person may maintain the action in a California court against the defendant under this section (P01). The section applies regardless of when the contract was made or the action begun (P02, P03). Does not cover other bases of jurisdiction or venue. -/
-- "Any person may maintain an action or proceeding in a court of this state against a foreign corporation or nonresident person where the action or proceeding arises out of or relates to any contract ... for which a choice of California law has been made in whole or in part ... and which (a) ... [involves] not less than one million dollars ($1,000,000), and (b) contains a provision ... under which the foreign corporation or nonresident agrees to submit to the jurisdiction of the courts of this state."
-- P02/P03: "...entered into before, on, or after its effective date; it shall be fully retroactive." So no date test is made.
def mayMaintainAction (c : Case) : Bool :=
  (c.defendantIsForeignCorporation || c.defendantIsNonresidentPerson)
    && c.arisesOutOfContract
    && c.choiceOfCaliforniaLaw
    && decide (100000000 ≤ c.transactionAmountCents)
    && c.hasSubmissionToCaliforniaJurisdiction

def jurisBase : Case :=
  { defendantIsForeignCorporation := true, choiceOfCaliforniaLaw := true,
    transactionAmountCents := 100000000, hasSubmissionToCaliforniaJurisdiction := true }

#guard mayMaintainAction jurisBase
#guard !mayMaintainAction { jurisBase with transactionAmountCents := 99999999 }
#guard mayMaintainAction { jurisBase with transactionAmountCents := 100000001 }
#guard mayMaintainAction { jurisBase with defendantIsForeignCorporation := false, defendantIsNonresidentPerson := true }
#guard !mayMaintainAction { jurisBase with defendantIsForeignCorporation := false }
#guard !mayMaintainAction { jurisBase with arisesOutOfContract := false }
#guard !mayMaintainAction { jurisBase with choiceOfCaliforniaLaw := false }
#guard !mayMaintainAction { jurisBase with hasSubmissionToCaliforniaJurisdiction := false }
#guard !mayMaintainAction {}

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- foreign corp, exactly $1,000,000 (P01): not less than $1,000,000
#guard (mayMaintainAction {defendantIsForeignCorporation := true, choiceOfCaliforniaLaw := true, transactionAmountCents := 100000000, hasSubmissionToCaliforniaJurisdiction := true} == true)

-- foreign corp, one cent under (P01): less than $1,000,000
#guard (mayMaintainAction {defendantIsForeignCorporation := true, choiceOfCaliforniaLaw := true, transactionAmountCents := 99999999, hasSubmissionToCaliforniaJurisdiction := true} == false)

-- foreign corp, one cent over (P01): over threshold
#guard (mayMaintainAction {defendantIsForeignCorporation := true, choiceOfCaliforniaLaw := true, transactionAmountCents := 100000001, hasSubmissionToCaliforniaJurisdiction := true} == true)

-- nonresident person, $5M (P01): nonresident person covered
#guard (mayMaintainAction {defendantIsNonresidentPerson := true, choiceOfCaliforniaLaw := true, transactionAmountCents := 500000000, hasSubmissionToCaliforniaJurisdiction := true} == true)

-- nonresident, $999,999 (P01): below threshold
#guard (mayMaintainAction {defendantIsNonresidentPerson := true, choiceOfCaliforniaLaw := true, transactionAmountCents := 99999900, hasSubmissionToCaliforniaJurisdiction := true} == false)

-- no choice of California law (P01): choice of California law required
#guard (mayMaintainAction {defendantIsForeignCorporation := true, choiceOfCaliforniaLaw := false, transactionAmountCents := 100000000, hasSubmissionToCaliforniaJurisdiction := true} == false)

-- no submission clause (P01): submission provision required (b)
#guard (mayMaintainAction {defendantIsForeignCorporation := true, choiceOfCaliforniaLaw := true, transactionAmountCents := 100000000, hasSubmissionToCaliforniaJurisdiction := false} == false)

-- action unrelated to contract (P01): must arise out of or relate to the contract
#guard (mayMaintainAction {defendantIsForeignCorporation := true, arisesOutOfContract := false, choiceOfCaliforniaLaw := true, transactionAmountCents := 100000000, hasSubmissionToCaliforniaJurisdiction := true} == false)

-- defendant neither foreign nor nonresident (P01): section covers foreign corporation or nonresident
#guard (mayMaintainAction {choiceOfCaliforniaLaw := true, transactionAmountCents := 100000000, hasSubmissionToCaliforniaJurisdiction := true} == false)

-- both foreign corp and nonresident flags (P01): all conditions met
#guard (mayMaintainAction {defendantIsForeignCorporation := true, defendantIsNonresidentPerson := true, choiceOfCaliforniaLaw := true, transactionAmountCents := 200000000, hasSubmissionToCaliforniaJurisdiction := true} == true)

-- zero amount (P01): amount 0 below threshold
#guard (mayMaintainAction {defendantIsForeignCorporation := true, choiceOfCaliforniaLaw := true, hasSubmissionToCaliforniaJurisdiction := true} == false)

-- all defaults (P01): nothing met
#guard (mayMaintainAction {} == false)

end CaliforniaLaw.CCP.S410_40
