/-!
# Business and Professions Code § 17550.53

Status: **passed**

## The law

Stats. 1998, Ch. 924, Sec. 27 (SB 2175, 1997-98 session). In force from 1999-01-01.

**P01** (a) The Travel Consumer Restitution Corporation shall have independent authority to investigate claims filed by persons aggrieved pursuant to Section 17550.47.

**P02** (b) The corporation, upon the request of the office of the Attorney General, may participate in an examination or investigation of the books and records of a participant for the purpose of evaluating a claim related to that seller of travel.

**P03** There shall be no liability on the part of, and no cause of action of any
nature shall arise against, the State of California or any of its employees, agents, or representatives for the release of any information furnished to the Travel Consumer Restitution Corporation pursuant to this subdivision or in connection with the investigation or review of any claim.

**P04** (c) With the consent of a majority of its directors, the corporation, in order to fulfill its obligations under this article, may appoint an independent certified public accountant or public accountant or hire or appoint a specialized committee or employees to conduct an examination or investigation authorized by this section.

**P05** Any reports as a result thereof shall be furnished to the office of the Attorney General.

**P06** (d) To assist the corporation in evaluating a claim related to a participant, the participant shall provide or make available for inspection by the corporation those books, accounts,
bank account records, and files which are necessary for the corporation to evaluate the claim.

**P07** (e) The corporation, any participant, an agent of the corporation or any person other than a law enforcement agency who uses information obtained under this section for any purpose not authorized in this article or Article 2.6 (commencing with Section 17550) is guilty of a misdemeanor.

**P08** (f) Costs and expenses for any examination under this section shall be paid for by the participant if a claim directly related to that seller of travel has been approved and payment has been made to a person aggrieved.

**P09** The corporation may maintain an action for recovery of these examination costs and expenses in any court of competent jurisdiction, and shall recover its reasonable costs and attorney’s fees as an item of costs, as provided for in paragraph (10) of subdivision (a) and paragraph (5) of
subdivision (c) of Section 1033.5 of the Code of Civil Procedure.
-/

/-!
## Choices made where the text is open

- P04 "majority of its directors": read as more than half of all directors, not of those present. Confirm.
- P07 "any purpose not authorized in this article": whether a purpose is authorized is supplied as a fact (usedForUnauthorizedPurpose); a person must decide it.
- P08 "directly related" claim and "any examination": the header gives no link between the examination and the claim beyond the two flags.
- Majority consent when the corporation has zero directors (0 of 0), or when consenting exceeds the total: impossible or undefined facts.
- Whether "majority of its directors" means majority of all directors in office or of those present/voting; tests use total directors only.
-/

/-!
## Points a checker marked as unclear or missing

- P04 'a majority of its directors' is read as more than half of all directors, not of directors present or voting; a fair reading.
- P01-P03, P05, P06 and P09 (investigation authority, AG-requested participation, State immunity, furnishing reports to the AG, the duty to produce records, the cost-recovery action and attorney's fees) are not modeled.
-/

namespace CaliforniaLaw.BPC.S17550_53

/-- Who is using information obtained under this section (P07). -/
inductive User where
  /-- The corporation, a participant, an agent of the corporation, or any person other than a law enforcement agency. -/
  | covered
  /-- A law enforcement agency. -/
  | lawEnforcement
  deriving DecidableEq, Repr

/-- An examination or investigation of a participant's records by the Travel Consumer Restitution Corporation. -/
structure Case where
  /-- Who used the information (P07). -/
  user : User := User.covered
  /-- The information was used for a purpose not authorized in this article or Article 2.6 (P07). -/
  usedForUnauthorizedPurpose : Bool := false
  /-- A claim directly related to that seller of travel has been approved (P08). -/
  relatedClaimApproved : Bool := false
  /-- Payment has been made to a person aggrieved on that claim (P08). -/
  paymentMadeToAggrieved : Bool := false
  /-- Number of directors of the corporation (P04). -/
  directorsTotal : Nat := 0
  /-- Number of directors consenting to appoint an accountant, committee or employees to conduct the examination (P04). -/
  directorsConsenting : Nat := 0
  deriving DecidableEq, Repr

/-- Whether the participant must pay the costs and expenses of the examination (P08): true if a directly related claim was approved and payment made. Does NOT cover the amount or the recovery action. -/
-- P08: "Costs and expenses for any examination under this section shall be paid for by the
-- participant if a claim directly related to that seller of travel has been approved and
-- payment has been made to a person aggrieved."
def participantPaysExamCosts (c : Case) : Bool :=
  c.relatedClaimApproved && c.paymentMadeToAggrieved

/-- Whether the person is guilty of a misdemeanor for using the information for an unauthorized purpose (P07). -/
-- P07: "The corporation, any participant, an agent of the corporation or any person other than
-- a law enforcement agency who uses information obtained under this section for any purpose not
-- authorized in this article or Article 2.6 ... is guilty of a misdemeanor."
def guiltyOfMisdemeanor (c : Case) : Bool :=
  c.user == User.covered && c.usedForUnauthorizedPurpose

/-- Whether the corporation has the consent of a majority of its directors needed to appoint an accountant, committee or employees for an examination (P04). -/
-- P04: "With the consent of a majority of its directors, the corporation ... may appoint ..."
-- Plainest reading: more than half of ALL directors (not only those present).
def hasMajorityConsent (c : Case) : Bool :=
  decide (c.directorsConsenting * 2 > c.directorsTotal)

#guard participantPaysExamCosts { relatedClaimApproved := true, paymentMadeToAggrieved := true } = true
#guard participantPaysExamCosts { relatedClaimApproved := true, paymentMadeToAggrieved := false } = false
#guard participantPaysExamCosts { relatedClaimApproved := false, paymentMadeToAggrieved := true } = false
#guard guiltyOfMisdemeanor { usedForUnauthorizedPurpose := true } = true
#guard guiltyOfMisdemeanor { user := User.lawEnforcement, usedForUnauthorizedPurpose := true } = false
#guard guiltyOfMisdemeanor { usedForUnauthorizedPurpose := false } = false
#guard hasMajorityConsent { directorsTotal := 9, directorsConsenting := 5 } = true
#guard hasMajorityConsent { directorsTotal := 9, directorsConsenting := 4 } = false
#guard hasMajorityConsent { directorsTotal := 8, directorsConsenting := 4 } = false
#guard hasMajorityConsent { directorsTotal := 8, directorsConsenting := 5 } = true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- claim approved and paid (P08): both conditions met
#guard (participantPaysExamCosts {relatedClaimApproved := true, paymentMadeToAggrieved := true} == true)

-- approved, not paid (P08): payment also required
#guard (participantPaysExamCosts {relatedClaimApproved := true, paymentMadeToAggrieved := false} == false)

-- paid, not approved (P08): approval also required
#guard (participantPaysExamCosts {relatedClaimApproved := false, paymentMadeToAggrieved := true} == false)

-- neither (P08): no approved claim
#guard (participantPaysExamCosts {} == false)

-- covered user, unauthorized use (P07): misdemeanor
#guard (guiltyOfMisdemeanor {user := User.covered, usedForUnauthorizedPurpose := true} == true)

-- covered user, authorized use (P07): use was authorized
#guard (guiltyOfMisdemeanor {user := User.covered, usedForUnauthorizedPurpose := false} == false)

-- law enforcement, unauthorized use (P07): law enforcement agency excluded
#guard (guiltyOfMisdemeanor {user := User.lawEnforcement, usedForUnauthorizedPurpose := true} == false)

-- law enforcement, authorized use (P07): excluded and authorized
#guard (guiltyOfMisdemeanor {user := User.lawEnforcement, usedForUnauthorizedPurpose := false} == false)

-- 3 of 5 directors (P04): 3 > 2.5
#guard (hasMajorityConsent {directorsTotal := 5, directorsConsenting := 3} == true)

-- 2 of 5 directors (P04): 2 < 2.5
#guard (hasMajorityConsent {directorsTotal := 5, directorsConsenting := 2} == false)

-- 2 of 4 directors (half) (P04): exactly half is not a majority
#guard (hasMajorityConsent {directorsTotal := 4, directorsConsenting := 2} == false)

-- 3 of 4 directors (P04): more than half
#guard (hasMajorityConsent {directorsTotal := 4, directorsConsenting := 3} == true)

-- 5 of 5 directors (P04): unanimous
#guard (hasMajorityConsent {directorsTotal := 5, directorsConsenting := 5} == true)

-- 0 of 5 directors (P04): no consent
#guard (hasMajorityConsent {directorsTotal := 5, directorsConsenting := 0} == false)

-- 6 of 11 directors (P04): 6 > 5.5
#guard (hasMajorityConsent {directorsTotal := 11, directorsConsenting := 6} == true)

-- 5 of 11 directors (P04): 5 < 5.5
#guard (hasMajorityConsent {directorsTotal := 11, directorsConsenting := 5} == false)

end CaliforniaLaw.BPC.S17550_53
