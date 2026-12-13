/-!
# Commercial Code § 2201

Status: **passed**

## The law

Stats. 2024, Ch. 80, Sec. 26 (SB 1525, 2023-24 session). In force from 2025-01-01.

**P01** (1) Except as otherwise provided in this section, a contract for the sale of goods for the price of five hundred dollars ($500) or more is not enforceable by way of action or defense unless there is a record sufficient to indicate that a contract for sale has been made between the parties and signed by the party against whom enforcement is sought or by the party’s authorized agent or broker.

**P02** A record is not insufficient because it omits or incorrectly states a term agreed upon but the contract is not enforceable under this subdivision beyond the quantity of goods shown in the record.

**P03** (2) Between merchants if within a reasonable time a record in confirmation of the contract and sufficient
against the sender is received and the party receiving it has reason to know its contents, it satisfies the requirements of subdivision (1) against the party unless notice in a record of objection to its contents is given within 10 days after it is received.

**P04** (3) A contract which does not satisfy the requirements of subdivision (1) but which is valid in other respects is enforceable:

**P05** (a) If the goods are to be specially manufactured for the buyer and are not suitable for sale to others in the ordinary course of the seller’s business and the seller, before notice of repudiation is received and under circumstances which reasonably indicate that the goods are for the buyer, has made either a substantial beginning of their manufacture or commitments for their procurement;

**P06** (b) If the party against whom enforcement is sought admits in its pleading, testimony, or otherwise in court that a contract for sale was made, but the contract is not enforceable under this provision beyond the quantity of goods admitted; or

**P07** (c) With respect to goods for which payment has been made and accepted or which have been received and accepted (Section 2606).

**P08** (4) Subdivision (1) of this section does not apply to a qualified financial contract as that term is defined in paragraph (2) of subdivision (b) of Section 1624 of the Civil Code if either (a) there is, as provided in paragraph (3) of subdivision (b) of Section 1624 of the Civil Code, sufficient evidence to indicate that a contract
has been made or (b) the parties thereto, by means of a prior or subsequent written contract, have agreed to be bound by the terms of the qualified financial contract from the time they reach agreement (by telephone, by exchange of electronic messages, or otherwise) on those terms.
-/

/-!
## Choices made where the text is open

- Is validInOtherRespects needed for routes other than subdivision (3)? Read as gating only (3)(a)-(c), as the text places it there.
- Should enforceableQuantity be capped at contractQuantity when the record, admission or accepted quantity is larger? Not capped; the section does not say.
- For the merchant confirmation (P03), which quantity limit applies? Read as recordQuantity (the confirming record is "the record" under P02).
- "Within 10 days after it is received": an objection on exactly day 10 is treated as in time; day 11 is late.
- (3)(c) "payment has been made and accepted or ... received and accepted": the header has one quantity, paidOrAcceptedQuantity; a positive value is taken to mean the exception applies, limited to that quantity.
- The enforceable quantity when several routes apply is taken as the largest, not the sum.
- "Reasonable time", "reason to know", "substantial beginning" and "sufficient record" are left to the caller's yes/no facts.
- Whether payment or acceptance is "of part" of the goods when the record is silent is not modelled; no header fact distinguishes partial acceptance beyond the quantity.
- Enforceable quantity when several exceptions combine (e.g., admission of 6 plus 3 paid-for units, or a signed record of 4 plus special manufacture): whether the limits take the maximum, sum, or something else is not stated.
- Whether the P02 quantity limit applies to a merchant's confirming record under P03, and what quantity it shows.
- A signed record showing quantity 0, or a quantity greater than the contract quantity.
- Whether "valid in other respects" matters for contracts under $500 or under the record/merchant routes.
- Whether the merchant route requires the separate recordExists flag as well as the confirming record.
-/

/-!
## Points a checker marked as unclear or missing

- when a signed record covers fewer units than were paid for and accepted, the code lets the (3)(c) quantity win (max). (3) speaks of a contract 'which does not satisfy' (1). Treating the excess beyond the record as not satisfying (1) is a fair reading.
- 'valid in other respects' gates only the (3) exceptions in the code. The code states that it does not cover other defenses, which is fair.
- P05's 'before notice of repudiation is received' and 'circumstances reasonably indicating the goods are for the buyer' are folded into one bool, substantialBeginning.
-/

namespace CaliforniaLaw.COM.S2201

/-- A contract for the sale of goods and its proof (P01-P08). Quantities are in units of the goods. -/
structure Case where
  /-- Contract price in cents (P01). -/
  priceCents : Nat := 0
  /-- Quantity of goods under the contract (P02). -/
  contractQuantity : Nat := 0
  /-- The contract is valid in other respects (P04). -/
  validInOtherRespects : Bool := true
  /-- A record exists sufficient to indicate a contract for sale was made between the parties (P01). -/
  recordExists : Bool := false
  /-- The record is signed by the party against whom enforcement is sought or its authorized agent or broker (P01). -/
  signedByDefendantOrAgent : Bool := false
  /-- Quantity of goods shown in the record (P02). -/
  recordQuantity : Nat := 0
  /-- Both parties are merchants (P03). -/
  betweenMerchants : Bool := false
  /-- A confirming record, sufficient against the sender, was received within a reasonable time (P03). -/
  confirmationReceivedInTime : Bool := false
  /-- The receiving party had reason to know the contents (P03). -/
  receiverKnewContents : Bool := false
  /-- Days after receipt at which written notice of objection was given; none if never given (P03). -/
  objectionGivenAfterDays : Option Nat := none
  /-- Goods are specially manufactured for the buyer and not suitable for sale to others in the seller's ordinary business (P05). -/
  speciallyManufactured : Bool := false
  /-- Before notice of repudiation was received, under circumstances reasonably indicating the goods are for the buyer, the seller made a substantial beginning of manufacture or commitments for procurement (P05). -/
  substantialBeginning : Bool := false
  /-- The party resisting enforcement admits in pleading, testimony or otherwise in court that a contract was made (P06). -/
  admitsInCourt : Bool := false
  /-- Quantity admitted (P06). -/
  admittedQuantity : Nat := 0
  /-- Quantity of goods for which payment has been made and accepted, or which have been received and accepted (P07). -/
  paidOrAcceptedQuantity : Nat := 0
  /-- The contract is a qualified financial contract per Civil Code 1624(b)(2) (P08). -/
  qualifiedFinancialContract : Bool := false
  /-- Sufficient evidence indicates a contract was made, per Civil Code 1624(b)(3) (P08). -/
  cfcSufficientEvidence : Bool := false
  /-- The parties, by prior or subsequent written contract, agreed to be bound from the time of agreement (P08). -/
  cfcAgreedToBeBound : Bool := false
  deriving DecidableEq, Repr

/-- True if the contract is enforceable by action or defense to any extent under this section. Does NOT
cover other defenses. -/
-- P01: "a contract for the sale of goods for the price of five hundred dollars ($500) or more is
-- not enforceable by way of action or defense unless there is a record sufficient to indicate
-- that a contract for sale has been made between the parties and signed by the party against
-- whom enforcement is sought or by the party's authorized agent or broker."
--   -> under $500 (50000 cents) subdivision (1) does not bite; at exactly $500 it does.
-- P03: "Between merchants if within a reasonable time a record in confirmation ... is received
-- and the party receiving it has reason to know its contents, it satisfies the requirements of
-- subdivision (1) against the party unless notice in a record of objection to its contents is
-- given within 10 days after it is received."  Objection on day 10 is in time; day 11 is late.
-- P04-P07: a contract not satisfying (1) "but which is valid in other respects" is enforceable
-- (a) specially manufactured goods with substantial beginning, (b) admission in court,
-- (c) goods paid for and accepted or received and accepted.  "Valid in other respects" gates
-- only (3); (1), (2), (4) and the under-$500 case do not look at it.
-- P08: (1) "does not apply to a qualified financial contract ... if either (a) there is ...
-- sufficient evidence ... or (b) the parties ... have agreed to be bound".
def enforceable (c : Case) : Bool :=
  let small := decide (c.priceCents < 50000)
  let qfc := c.qualifiedFinancialContract && (c.cfcSufficientEvidence || c.cfcAgreedToBeBound)
  let route1 := c.recordExists && c.signedByDefendantOrAgent
  let route2 := c.betweenMerchants && c.confirmationReceivedInTime && c.receiverKnewContents
    && (match c.objectionGivenAfterDays with | none => true | some d => decide (10 < d))
  let exA := c.validInOtherRespects && c.speciallyManufactured && c.substantialBeginning
  let exB := c.validInOtherRespects && c.admitsInCourt
  let exC := c.validInOtherRespects && decide (0 < c.paidOrAcceptedQuantity)
  small || qfc || route1 || route2 || exA || exB || exC

/-- Maximum quantity of goods (in units) for which the contract is enforceable under this section; 0 if
not enforceable. Where the statute sets no quantity limit, the full contractQuantity. -/
-- P02: "the contract is not enforceable under this subdivision beyond the quantity of goods shown
-- in the record."  P06: "not enforceable under this provision beyond the quantity of goods
-- admitted".  P07: only "goods for which payment has been made and accepted or ... received and
-- accepted".  Under $500, the qualified financial contract case and (3)(a) have no quantity limit.
-- Where several routes apply, the largest quantity wins.  Not capped by contractQuantity
-- (the section does not say so).  The confirming record of P03 is limited to recordQuantity too.
def enforceableQuantity (c : Case) : Nat :=
  let small := decide (c.priceCents < 50000)
  let qfc := c.qualifiedFinancialContract && (c.cfcSufficientEvidence || c.cfcAgreedToBeBound)
  let route1 := c.recordExists && c.signedByDefendantOrAgent
  let route2 := c.betweenMerchants && c.confirmationReceivedInTime && c.receiverKnewContents
    && (match c.objectionGivenAfterDays with | none => true | some d => decide (10 < d))
  let exA := c.validInOtherRespects && c.speciallyManufactured && c.substantialBeginning
  let exB := c.validInOtherRespects && c.admitsInCourt
  let exC := c.validInOtherRespects && decide (0 < c.paidOrAcceptedQuantity)
  if !(enforceable c) then 0
  else if small || qfc || exA then c.contractQuantity
  else max (max (if route1 || route2 then c.recordQuantity else 0)
                (if exB then c.admittedQuantity else 0))
           (if exC then c.paidOrAcceptedQuantity else 0)

#guard enforceable { priceCents := 49999, contractQuantity := 10 }
#guard enforceableQuantity { priceCents := 49999, contractQuantity := 10 } == 10
#guard !enforceable { priceCents := 50000, contractQuantity := 10 }
#guard enforceableQuantity { priceCents := 50000, contractQuantity := 10 } == 0
#guard enforceable { priceCents := 50000, contractQuantity := 10, recordExists := true, signedByDefendantOrAgent := true, recordQuantity := 5 }
#guard enforceableQuantity { priceCents := 50000, contractQuantity := 10, recordExists := true, signedByDefendantOrAgent := true, recordQuantity := 5 } == 5
#guard !enforceable { priceCents := 50000, contractQuantity := 10, recordExists := true, recordQuantity := 5 }
#guard enforceable { priceCents := 50000, betweenMerchants := true, confirmationReceivedInTime := true, receiverKnewContents := true, objectionGivenAfterDays := some 11, recordQuantity := 4 }
#guard !enforceable { priceCents := 50000, betweenMerchants := true, confirmationReceivedInTime := true, receiverKnewContents := true, objectionGivenAfterDays := some 10, recordQuantity := 4 }
#guard enforceable { priceCents := 50000, betweenMerchants := true, confirmationReceivedInTime := true, receiverKnewContents := true, recordQuantity := 4 }
#guard enforceableQuantity { priceCents := 50000, contractQuantity := 10, admitsInCourt := true, admittedQuantity := 3 } == 3
#guard !enforceable { priceCents := 50000, contractQuantity := 10, validInOtherRespects := false, admitsInCourt := true, admittedQuantity := 3 }
#guard enforceableQuantity { priceCents := 50000, contractQuantity := 10, speciallyManufactured := true, substantialBeginning := true } == 10
#guard enforceableQuantity { priceCents := 50000, contractQuantity := 10, paidOrAcceptedQuantity := 4 } == 4
#guard enforceableQuantity { priceCents := 50000, contractQuantity := 10, recordExists := true, signedByDefendantOrAgent := true, recordQuantity := 5, paidOrAcceptedQuantity := 7 } == 7
#guard enforceableQuantity { priceCents := 90000, contractQuantity := 10, qualifiedFinancialContract := true, cfcSufficientEvidence := true } == 10
#guard !enforceable { priceCents := 90000, contractQuantity := 10, qualifiedFinancialContract := true }

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- $499.99, no record (P01): under $500 the record requirement does not apply; no quantity limit
#guard (enforceable {priceCents := 49999, contractQuantity := 10} == true && enforceableQuantity {priceCents := 49999, contractQuantity := 10} == 10)

-- exactly $500, no record (P01): $500 or more needs a signed record
#guard (enforceable {priceCents := 50000, contractQuantity := 10} == false && enforceableQuantity {priceCents := 50000, contractQuantity := 10} == 0)

-- $500.01, no record (P01): over $500 without a record
#guard (enforceable {priceCents := 50001, contractQuantity := 10} == false)

-- signed record shows 4 of 10 (P01 P02): not enforceable beyond quantity shown in record
#guard (enforceable {priceCents := 100000, contractQuantity := 10, recordExists := true, signedByDefendantOrAgent := true, recordQuantity := 4} == true && enforceableQuantity {priceCents := 100000, contractQuantity := 10, recordExists := true, signedByDefendantOrAgent := true, recordQuantity := 4} == 4)

-- record not signed by defendant (P01): record must be signed by party against whom enforcement sought
#guard (enforceable {priceCents := 100000, contractQuantity := 10, recordExists := true, recordQuantity := 10} == false)

-- merchant confirmation, no objection (P03): confirmation satisfies (1) absent objection within 10 days
#guard (enforceable {priceCents := 100000, contractQuantity := 10, recordExists := true, recordQuantity := 10, betweenMerchants := true, confirmationReceivedInTime := true, receiverKnewContents := true} == true)

-- merchant objection on day 10 (P03): objection within 10 days defeats the confirmation
#guard (enforceable {priceCents := 100000, contractQuantity := 10, recordExists := true, recordQuantity := 10, betweenMerchants := true, confirmationReceivedInTime := true, receiverKnewContents := true, objectionGivenAfterDays := some 10} == false)

-- merchant objection on day 9 (P03): objection within 10 days
#guard (enforceable {priceCents := 100000, contractQuantity := 10, recordExists := true, recordQuantity := 10, betweenMerchants := true, confirmationReceivedInTime := true, receiverKnewContents := true, objectionGivenAfterDays := some 9} == false)

-- merchant objection on day 11 (P03): objection too late; confirmation satisfies (1)
#guard (enforceable {priceCents := 100000, contractQuantity := 10, recordExists := true, recordQuantity := 10, betweenMerchants := true, confirmationReceivedInTime := true, receiverKnewContents := true, objectionGivenAfterDays := some 11} == true)

-- confirmation but not between merchants (P03): P03 only between merchants
#guard (enforceable {priceCents := 100000, contractQuantity := 10, recordExists := true, recordQuantity := 10, confirmationReceivedInTime := true, receiverKnewContents := true} == false)

-- merchants, receiver had no reason to know contents (P03): receiver must have reason to know contents
#guard (enforceable {priceCents := 100000, contractQuantity := 10, recordExists := true, recordQuantity := 10, betweenMerchants := true, confirmationReceivedInTime := true} == false)

-- merchants, confirmation not timely (P03): must be received within reasonable time
#guard (enforceable {priceCents := 100000, contractQuantity := 10, recordExists := true, recordQuantity := 10, betweenMerchants := true, receiverKnewContents := true} == false)

-- specially manufactured with substantial beginning (P04 P05): (3)(a) exception, no quantity limit
#guard (enforceable {priceCents := 100000, contractQuantity := 10, speciallyManufactured := true, substantialBeginning := true} == true && enforceableQuantity {priceCents := 100000, contractQuantity := 10, speciallyManufactured := true, substantialBeginning := true} == 10)

-- specially manufactured, no beginning (P05): needs substantial beginning or procurement commitments
#guard (enforceable {priceCents := 100000, contractQuantity := 10, speciallyManufactured := true} == false)

-- specially manufactured but not otherwise valid (P04 P05): (3) applies only to contracts valid in other respects
#guard (enforceable {priceCents := 100000, contractQuantity := 10, validInOtherRespects := false, speciallyManufactured := true, substantialBeginning := true} == false)

-- admission in court of 6 of 10 (P06): enforceable only up to quantity admitted
#guard (enforceable {priceCents := 100000, contractQuantity := 10, admitsInCourt := true, admittedQuantity := 6} == true && enforceableQuantity {priceCents := 100000, contractQuantity := 10, admitsInCourt := true, admittedQuantity := 6} == 6)

-- paid/accepted 3 of 10 (P07): enforceable only with respect to goods paid for or received and accepted
#guard (enforceable {priceCents := 100000, contractQuantity := 10, paidOrAcceptedQuantity := 3} == true && enforceableQuantity {priceCents := 100000, contractQuantity := 10, paidOrAcceptedQuantity := 3} == 3)

-- admission but not otherwise valid (P04 P06): (3) requires validity in other respects
#guard (enforceable {priceCents := 100000, contractQuantity := 10, validInOtherRespects := false, admitsInCourt := true, admittedQuantity := 6} == false)

-- QFC with sufficient evidence (P08): (1) does not apply to QFC with sufficient evidence
#guard (enforceable {priceCents := 100000, contractQuantity := 10, qualifiedFinancialContract := true, cfcSufficientEvidence := true} == true && enforceableQuantity {priceCents := 100000, contractQuantity := 10, qualifiedFinancialContract := true, cfcSufficientEvidence := true} == 10)

-- QFC agreed to be bound (P08): (1) does not apply where parties agreed in writing to be bound
#guard (enforceable {priceCents := 100000, contractQuantity := 10, qualifiedFinancialContract := true, cfcAgreedToBeBound := true} == true)

-- QFC with neither condition (P08): (1) still applies; no record
#guard (enforceable {priceCents := 100000, contractQuantity := 10, qualifiedFinancialContract := true} == false)

-- evidence/agreement without QFC (P08): P08 only for qualified financial contracts
#guard (enforceable {priceCents := 100000, contractQuantity := 10, cfcSufficientEvidence := true, cfcAgreedToBeBound := true} == false)

end CaliforniaLaw.COM.S2201
