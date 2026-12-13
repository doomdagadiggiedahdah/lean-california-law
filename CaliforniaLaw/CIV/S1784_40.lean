/-!
# Civil Code § 1784.40

Status: **passed**

## The law

Stats. 2025, Ch. 354, Sec. 1 (SB 766, 2025-26 session). In force from 2026-10-01.

**P01** It is a violation of this title for any dealer to make any misrepresentation regarding material information about any of the following:

**P02** (a) The costs or terms of purchasing, financing, or leasing a vehicle.

**P03** (b) Any costs, limitation, benefit, or any other aspect of an add-on product or service.

**P04** (c) Whether the final contract is for the lease or sale of a motor vehicle.

**P05** This subdivision shall not be construed to restrict the ability of a dealer to present multiple financing and lease payment options to the customer prior to the sale or lease of a motor vehicle.

**P06** (d) The availability of vehicles at a total price communicated by the dealer.

**P07** A dealer is not in violation of this subdivision if the advertisement in question is withdrawn following the sale of the vehicle in compliance with subdivision (c) of Section 11713 of the Vehicle Code.

**P08** (e) Whether any consumer has been or will be preapproved or guaranteed for any product, service, or term.

**P09** (f) Information on or about a consumer’s application for financing.

**P10** (g) Whether the dealer will keep cash downpayments or trade-in vehicles, charge fees, or initiate legal process, or any action if a transaction is not finalized or if the consumer does not go forward with the
transaction.

**P11** (h) Whether, and if so, when, a dealer will pay off some or all of the financing or a lease on a consumer’s trade-in vehicle, and what happens if a dealer fails to pay off the trade-in vehicle within the time period required by Section 11709.4 of the Vehicle Code.

**P12** (i) The remedy available if a dealer fails to sell or lease a vehicle at the total price.

**P13** (j) Whether the dealer or any of the dealer’s personnel or products or services is or was affiliated with, endorsed or approved by, or otherwise associated with the United States government or any federal, state, or local governmental agency, unit, or department, including the United States Department of Defense or its military departments.

**P14** (k) Whether, or under what circumstances, a vehicle may be repossessed.
( l ) Whether a vehicle can be moved outside of California or outside of the United States.

**P15** (m) Any of the required disclosures identified in this title.
-/

/-!
## Choices made where the text is open

- I read "material information" as applying to every listed topic (a)-(m). Confirm.
- P05 ("shall not be construed to restrict ... present multiple financing and lease payment options"): I treat a lease-or-sale statement that is only such a presentation as not a violation. Confirm this is the intended effect.
- P07 withdrawal exception is applied only to the availability-at-total-price topic, as the text says "this subdivision".
- Each qualifying statement counts as one violation. Confirm whether one statement touching several topics, or repeated statements on one topic, should count once or more.
- The list of facts gives each statement a single topic. A statement covering several topics cannot be shown.
- The list of facts has no flag for "the person is a dealer" or for the other required disclosures of the title, so topic requiredDisclosure only checks for a material misrepresentation.
- A material misrepresentation about lease vs. sale made while presenting multiple financing/lease options (P05): P05 only says (c) is not to be construed to restrict presenting options; whether it excuses a misrepresentation is unclear.
- The multiple-options flag set on a costsOrTerms statement: whether P05's "this subdivision" reaches beyond (c).
-/

/-!
## Points a checker marked as unclear or missing

- P05 says (c) is not to be construed to restrict presenting multiple financing/lease options. The code excuses a leaseOrSale misrepresentation flagged as a multiple-options presentation. That is a fair reading of a construction clause, but an actual misrepresentation about whether the final contract is a lease or a sale arguably still violates (c).
- no fact says the speaker is a dealer. The Case is assumed to be a dealer's statements.
-/

namespace CaliforniaLaw.CIV.S1784_40

/-- Subject of a statement by a dealer (CIV 1784.40(a)-(m)). -/
inductive Topic where
  /-- P02 (a): costs or terms of purchasing, financing or leasing. -/
  | costsOrTerms
  /-- P03 (b): costs, limitations, benefits or other aspects of an add-on. -/
  | addOn
  /-- P04 (c): whether the final contract is a lease or a sale. -/
  | leaseOrSale
  /-- P06 (d): availability of vehicles at a communicated total price. -/
  | availabilityAtTotalPrice
  /-- P08 (e): preapproval or guarantee for any product, service or term. -/
  | preapproval
  /-- P09 (f): information on a consumer's financing application. -/
  | financingApplication
  /-- P10 (g): whether dealer keeps deposits/trade-ins, charges fees, or takes action if transaction not finalized. -/
  | ifNotFinalized
  /-- P11 (h): payoff of trade-in financing or lease, timing, and consequences of failing to pay off. -/
  | tradeInPayoff
  /-- P12 (i): remedy if dealer fails to sell or lease at the total price. -/
  | remedyAtTotalPrice
  /-- P13 (j): affiliation with or endorsement by government. -/
  | governmentAffiliation
  /-- P14 (k): whether or when a vehicle may be repossessed. -/
  | repossession
  /-- P14 (l): whether a vehicle can be moved outside California or the United States. -/
  | movingOutOfState
  /-- P15 (m): any required disclosure identified in this title. -/
  | requiredDisclosure
  /-- Any other subject, not listed. -/
  | other
  deriving DecidableEq, Repr

/-- One statement made by a dealer. -/
structure Statement where
  /-- P01: the subject of the statement. -/
  topic : Topic := Topic.other
  /-- P01: the statement is a misrepresentation. -/
  isMisrepresentation : Bool := false
  /-- P01: the information is material (likely to affect a person's choice or conduct about goods or services). -/
  isMaterial : Bool := false
  /-- P05: the statement merely presents multiple financing and lease payment options before the sale or lease (only relevant to topic leaseOrSale). -/
  isMultipleOptionsPresentation : Bool := false
  /-- P07: for availabilityAtTotalPrice, the advertisement was withdrawn after the sale of the vehicle in compliance with Vehicle Code 11713(c). -/
  adWithdrawnAfterSaleCompliantly : Bool := false
  deriving DecidableEq, Repr

/-- Facts about a dealer's statements. -/
structure Case where
  /-- P01: statements made by the dealer. -/
  statements : List Statement := []
  deriving DecidableEq, Repr

/-
Helper. "It is a violation of this title for any dealer to make any misrepresentation
regarding material information about any of the following: (a) ... (m)".
(c) "This subdivision shall not be construed to restrict the ability of a dealer to present
multiple financing and lease payment options ..." -> not a violation for leaseOrSale.
(d) "A dealer is not in violation of this subdivision if the advertisement in question is
withdrawn following the sale of the vehicle in compliance with subdivision (c) of Section
11713" -> not a violation for availabilityAtTotalPrice.
Reading: materiality applies to every listed topic; topic `other` is not a violation.
-/
def statementViolates (s : Statement) : Bool :=
  s.isMisrepresentation && s.isMaterial &&
  (match s.topic with
   | Topic.other => false
   | Topic.leaseOrSale => !s.isMultipleOptionsPresentation
   | Topic.availabilityAtTotalPrice => !s.adWithdrawnAfterSaleCompliantly
   | _ => true)

/-- P01-P15: the number of the dealer's statements that are violations of this title. Does not cover penalties or other violations of the title. -/
/-
"It is a violation of this title for any dealer to make any misrepresentation regarding
material information about any of the following ..."
Reading: one violation per qualifying statement.
-/
def violationCount (c : Case) : Nat :=
  c.statements.countP statementViolates

def mis (t : Topic) : Statement :=
  { topic := t, isMisrepresentation := true, isMaterial := true }

#guard violationCount ({} : Case) == 0
#guard violationCount ({ statements := [mis Topic.costsOrTerms] } : Case) == 1
#guard violationCount ({ statements := [{ mis Topic.costsOrTerms with isMaterial := false }] } : Case) == 0
#guard violationCount ({ statements := [{ mis Topic.addOn with isMisrepresentation := false }] } : Case) == 0
#guard violationCount ({ statements := [mis Topic.other] } : Case) == 0
#guard violationCount ({ statements := [mis Topic.leaseOrSale] } : Case) == 1
#guard violationCount ({ statements := [{ mis Topic.leaseOrSale with isMultipleOptionsPresentation := true }] } : Case) == 0
#guard violationCount ({ statements := [mis Topic.availabilityAtTotalPrice] } : Case) == 1
#guard violationCount ({ statements := [{ mis Topic.availabilityAtTotalPrice with adWithdrawnAfterSaleCompliantly := true }] } : Case) == 0
#guard violationCount ({ statements := [{ mis Topic.costsOrTerms with adWithdrawnAfterSaleCompliantly := true }] } : Case) == 1
#guard violationCount ({ statements := [mis Topic.repossession, mis Topic.requiredDisclosure, mis Topic.other] } : Case) == 2

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- no statements (P01): nothing said
#guard (violationCount {} == 0)

-- material misrep on costs (P01 P02): listed topic (a)
#guard (violationCount {statements := [{topic := Topic.costsOrTerms, isMisrepresentation := true, isMaterial := true}]} == 1)

-- misrep not material (P01): must be material information
#guard (violationCount {statements := [{topic := Topic.costsOrTerms, isMisrepresentation := true, isMaterial := false}]} == 0)

-- material but true (P01): must be a misrepresentation
#guard (violationCount {statements := [{topic := Topic.addOn, isMisrepresentation := false, isMaterial := true}]} == 0)

-- unlisted topic (P01): not one of (a)-(m)
#guard (violationCount {statements := [{topic := Topic.other, isMisrepresentation := true, isMaterial := true}]} == 0)

-- lease or sale misrep (P04): listed topic (c)
#guard (violationCount {statements := [{topic := Topic.leaseOrSale, isMisrepresentation := true, isMaterial := true}]} == 1)

-- availability misrep, ad not withdrawn (P06): listed topic (d)
#guard (violationCount {statements := [{topic := Topic.availabilityAtTotalPrice, isMisrepresentation := true, isMaterial := true}]} == 1)

-- availability, ad withdrawn after sale (P06 P07): not a violation of (d) if ad withdrawn following sale per VC 11713(c)
#guard (violationCount {statements := [{topic := Topic.availabilityAtTotalPrice, isMisrepresentation := true, isMaterial := true, adWithdrawnAfterSaleCompliantly := true}]} == 0)

-- withdrawn flag on costs topic (P02 P07): P07 safe harbor is limited to subdivision (d)
#guard (violationCount {statements := [{topic := Topic.costsOrTerms, isMisrepresentation := true, isMaterial := true, adWithdrawnAfterSaleCompliantly := true}]} == 1)

-- government affiliation (P13): listed topic (j)
#guard (violationCount {statements := [{topic := Topic.governmentAffiliation, isMisrepresentation := true, isMaterial := true}]} == 1)

-- repossession and moving out of state (P14): topics (k) and (l)
#guard (violationCount {statements := [{topic := Topic.repossession, isMisrepresentation := true, isMaterial := true}, {topic := Topic.movingOutOfState, isMisrepresentation := true, isMaterial := true}]} == 2)

-- required disclosure (P15): listed topic (m)
#guard (violationCount {statements := [{topic := Topic.requiredDisclosure, isMisrepresentation := true, isMaterial := true}]} == 1)

-- all 13 listed topics (P02 P03 P04 P06 P08 P09 P10 P11 P12 P13 P14 P15): each listed topic is a violation
#guard (violationCount {statements := [{topic := Topic.costsOrTerms, isMisrepresentation := true, isMaterial := true}, {topic := Topic.addOn, isMisrepresentation := true, isMaterial := true}, {topic := Topic.leaseOrSale, isMisrepresentation := true, isMaterial := true}, {topic := Topic.availabilityAtTotalPrice, isMisrepresentation := true, isMaterial := true}, {topic := Topic.preapproval, isMisrepresentation := true, isMaterial := true}, {topic := Topic.financingApplication, isMisrepresentation := true, isMaterial := true}, {topic := Topic.ifNotFinalized, isMisrepresentation := true, isMaterial := true}, {topic := Topic.tradeInPayoff, isMisrepresentation := true, isMaterial := true}, {topic := Topic.remedyAtTotalPrice, isMisrepresentation := true, isMaterial := true}, {topic := Topic.governmentAffiliation, isMisrepresentation := true, isMaterial := true}, {topic := Topic.repossession, isMisrepresentation := true, isMaterial := true}, {topic := Topic.movingOutOfState, isMisrepresentation := true, isMaterial := true}, {topic := Topic.requiredDisclosure, isMisrepresentation := true, isMaterial := true}]} == 13)

-- mixed list (P01 P03 P08): only the add-on statement qualifies
#guard (violationCount {statements := [{topic := Topic.addOn, isMisrepresentation := true, isMaterial := true}, {topic := Topic.other, isMisrepresentation := true, isMaterial := true}, {topic := Topic.preapproval, isMisrepresentation := true, isMaterial := false}, {topic := Topic.tradeInPayoff, isMisrepresentation := false, isMaterial := true}]} == 1)

-- same violation twice (P01 P09): each statement counted
#guard (violationCount {statements := [{topic := Topic.financingApplication, isMisrepresentation := true, isMaterial := true}, {topic := Topic.financingApplication, isMisrepresentation := true, isMaterial := true}]} == 2)

-- withdrawn ad plus remedy misrep (P07 P12): safe harbor covers only (d); (i) still violated
#guard (violationCount {statements := [{topic := Topic.availabilityAtTotalPrice, isMisrepresentation := true, isMaterial := true, adWithdrawnAfterSaleCompliantly := true}, {topic := Topic.remedyAtTotalPrice, isMisrepresentation := true, isMaterial := true}]} == 1)

end CaliforniaLaw.CIV.S1784_40
