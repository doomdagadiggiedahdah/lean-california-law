/-!
# Labor Code § 1127

Status: **passed**

## The law

Stats. 1976, Ch. 1057. In force from between 1976-01-01 and 1978-01-01 (exact day not in files).

**P01** (a) Where a collective bargaining agreement between an employer and a labor organization contains a successor clause, such clause shall be binding upon and enforceable against any successor employer who succeeds to the contracting employer’s business until the expiration date of the agreement stated in the agreement.

**P02** No such successor clause shall be binding upon or enforceable against any successor employer for more than three years from the effective date of the collective bargaining agreement between the contracting employer and the labor organization.

**P03** (b) As used in this section, “successor employer” means any purchaser, assignee, or transferee of a business the employees of which are subject to a collective bargaining agreement, if such purchaser, assignee, or transferee conducts or will conduct substantially the same business operation, or offer the same service, and use the same physical facilities, as the contracting employer.

**P04** (c) This section shall not apply to a receiver or trustee in bankruptcy of any contracting employer who has gone into receivership or bankruptcy, or to any employer who acquires a business from a receiver or trustee in bankruptcy, or to any employer which is a public entity, or to any employer who is subject to the National Labor Relations Act, Agricultural Labor Relations Act of 1975, or the Railway Labor Act.

**P05** (d) An employer who is a party to a collective bargaining agreement containing a successor clause has the affirmative duty to disclose the existence of such agreement and such clause to any successor employer.

**P06** Such disclosure requirement shall be satisfied by including in any contract of sale, agreement to purchase, or any similar instrument of conveyance, a statement that the successor employer is bound by such successor clause as provided for in the collective bargaining agreement.
-/

/-!
## Choices made where the text is open

- P03: "conducts or will conduct substantially the same business operation, or offer the same service, and use the same physical facilities". I read it as (same operation OR same service) AND same facilities, matching the header. Another reading is (same operation) OR (same service AND same facilities).
- P04: "any employer who is a public entity" and "subject to the NLRA, ALRA or RLA" do not say whether they mean the contracting employer or the successor. I use the single employer facts in the header as the exclusion for the person tested.
- P06: "shall be satisfied by including ... a statement". I treat the contract statement as the only way to satisfy disclosure (not merely a sufficient way). Could some other disclosure also satisfy the duty?
- P05: I treat the duty to disclose as existing only when the section applies (clause present, successor employer, no (c) exclusion). If the exclusions are meant to cover only enforcement and not the disclosure duty, this should change.
- P02: "three years" is turned into 36 months from the effective date. The header's agreementTermMonths is used as given.
- Disclosure duty when the acquirer is not a "successor employer" (e.g. different facilities): P05 says disclose "to any successor employer", but whether a duty to such a buyer exists is not stated explicitly.
- Whether an exclusion for a receiver/trustee (as opposed to the acquirer) affects disclosure owed by a non-excluded contracting employer.
-/

/-!
## Points a checker marked as unclear or missing

- P06 says the disclosure duty 'shall be satisfied' by a statement in the contract of sale. That reads as a safe harbor, and disclosure by other means (for example a separate written notice) may also meet the duty in P05. disclosureSatisfied accepts only the contract statement. The facts have no field for other disclosure.
- The P04 exclusions are one set of flags 'for the person in the Case'. P04 can exclude based on the *contracting* employer (it is a public entity or covered by the NLRA, ALRA, or Railway Labor Act) as well as on the successor. With a single set of flags, a case where only one of the two employers is excluded cannot be described exactly.
- Term length is counted in whole months. A term that is, for example, 3 years plus a few days cannot be represented exactly. The 36-month cap still gives the right answer for the cap itself.
-/

namespace CaliforniaLaw.LAB.S1127

/-- A collective bargaining agreement and a business transfer. -/
structure Case where
  /-- The collective bargaining agreement contains a successor clause (P01). -/
  hasSuccessorClause : Bool := false
  /-- Months from the agreement's effective date to its stated expiration date (P01, P02). -/
  agreementTermMonths : Nat := 0
  /-- The person is a purchaser, assignee, or transferee of a business whose employees are subject to the agreement (P03). -/
  acquiredBusiness : Bool := false
  /-- The acquirer conducts or will conduct substantially the same business operation or offer the same service (P03). -/
  sameOperationOrService : Bool := false
  /-- The acquirer uses the same physical facilities (P03). -/
  sameFacilities : Bool := false
  /-- The person is a receiver or trustee in bankruptcy of a contracting employer in receivership or bankruptcy (P04). -/
  isReceiverOrTrustee : Bool := false
  /-- The acquirer acquired the business from a receiver or trustee in bankruptcy (P04). -/
  acquiredFromReceiverOrTrustee : Bool := false
  /-- The employer is a public entity (P04). -/
  isPublicEntity : Bool := false
  /-- The employer is subject to the National Labor Relations Act, Agricultural Labor Relations Act of 1975, or Railway Labor Act (P04). -/
  subjectToFederalOrAgriculturalLaborAct : Bool := false
  /-- The sale contract, purchase agreement, or similar instrument includes a statement that the successor employer is bound by the successor clause as provided in the agreement (P06). -/
  contractHasBoundStatement : Bool := false
  deriving DecidableEq, Repr

-- (b) "'successor employer' means any purchaser, assignee, or transferee of a business the
-- employees of which are subject to a collective bargaining agreement, if such purchaser,
-- assignee, or transferee conducts or will conduct substantially the same business operation,
-- or offer the same service, and use the same physical facilities, as the contracting employer."
-- Reading: (same operation OR same service) AND same facilities.
def isSuccessor (c : Case) : Bool :=
  c.acquiredBusiness && c.sameOperationOrService && c.sameFacilities

-- (c) "This section shall not apply to a receiver or trustee in bankruptcy ..., or to any
-- employer who acquires a business from a receiver or trustee in bankruptcy, or to any employer
-- which is a public entity, or to any employer who is subject to the National Labor Relations
-- Act, Agricultural Labor Relations Act of 1975, or the Railway Labor Act."
-- Each "or" is an independent exclusion. Read as applying to the person in the Case.
def excluded (c : Case) : Bool :=
  c.isReceiverOrTrustee || c.acquiredFromReceiverOrTrustee || c.isPublicEntity ||
  c.subjectToFederalOrAgriculturalLaborAct

-- The section applies: clause present, person is a successor employer, no (c) exclusion.
def applies (c : Case) : Bool :=
  c.hasSuccessorClause && isSuccessor c && !excluded c

/-- Number of months, counted from the agreement's effective date, during which the successor clause binds this successor employer: the lesser of the agreement term and 36; 0 if the section does not make it binding. Does not cover disclosure. -/
-- (a) "such clause shall be binding upon and enforceable against any successor employer ...
-- until the expiration date of the agreement stated in the agreement. No such successor clause
-- shall be binding upon or enforceable against any successor employer for more than three years
-- from the effective date of the collective bargaining agreement"
def bindingMonths (c : Case) : Nat :=
  if applies c then min c.agreementTermMonths 36 else 0

/-- True if the employer's duty to disclose the agreement and clause to the successor exists and has been satisfied by the contract statement. False if the duty exists and is unmet, or if no duty exists. -/
-- (d) "An employer who is a party to a collective bargaining agreement containing a successor
-- clause has the affirmative duty to disclose ... to any successor employer. Such disclosure
-- requirement shall be satisfied by including in any contract of sale ... a statement that the
-- successor employer is bound by such successor clause ..."
-- Duty exists when the section applies. Satisfied only by the contract statement (see questions).
def disclosureSatisfied (c : Case) : Bool :=
  applies c && c.contractHasBoundStatement

def okCase : Case :=
  { hasSuccessorClause := true, agreementTermMonths := 24, acquiredBusiness := true,
    sameOperationOrService := true, sameFacilities := true, contractHasBoundStatement := true }

#guard bindingMonths okCase == 24
#guard bindingMonths { okCase with agreementTermMonths := 36 } == 36
#guard bindingMonths { okCase with agreementTermMonths := 37 } == 36
#guard bindingMonths { okCase with agreementTermMonths := 35 } == 35
#guard bindingMonths { okCase with agreementTermMonths := 120 } == 36
#guard bindingMonths { okCase with hasSuccessorClause := false } == 0
#guard bindingMonths { okCase with sameFacilities := false } == 0
#guard bindingMonths { okCase with sameOperationOrService := false } == 0
#guard bindingMonths { okCase with acquiredBusiness := false } == 0
#guard bindingMonths { okCase with isReceiverOrTrustee := true } == 0
#guard bindingMonths { okCase with acquiredFromReceiverOrTrustee := true } == 0
#guard bindingMonths { okCase with isPublicEntity := true } == 0
#guard bindingMonths { okCase with subjectToFederalOrAgriculturalLaborAct := true } == 0
#guard disclosureSatisfied okCase == true
#guard disclosureSatisfied { okCase with contractHasBoundStatement := false } == false
#guard disclosureSatisfied { okCase with hasSuccessorClause := false } == false
#guard disclosureSatisfied { okCase with isPublicEntity := true } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- 24-month agreement (P01 P03): binding until expiration
#guard (bindingMonths {hasSuccessorClause := true, agreementTermMonths := 24, acquiredBusiness := true, sameOperationOrService := true, sameFacilities := true} == 24)

-- 35 months (P01 P02): under three-year cap
#guard (bindingMonths {hasSuccessorClause := true, agreementTermMonths := 35, acquiredBusiness := true, sameOperationOrService := true, sameFacilities := true} == 35)

-- exactly 36 months (P02): at the cap
#guard (bindingMonths {hasSuccessorClause := true, agreementTermMonths := 36, acquiredBusiness := true, sameOperationOrService := true, sameFacilities := true} == 36)

-- 37 months capped (P02): not more than three years
#guard (bindingMonths {hasSuccessorClause := true, agreementTermMonths := 37, acquiredBusiness := true, sameOperationOrService := true, sameFacilities := true} == 36)

-- 60 months capped (P02): capped at 36
#guard (bindingMonths {hasSuccessorClause := true, agreementTermMonths := 60, acquiredBusiness := true, sameOperationOrService := true, sameFacilities := true} == 36)

-- no successor clause (P01): no clause to bind
#guard (bindingMonths {hasSuccessorClause := false, agreementTermMonths := 24, acquiredBusiness := true, sameOperationOrService := true, sameFacilities := true} == 0)

-- different facilities (P03): not a successor employer
#guard (bindingMonths {hasSuccessorClause := true, agreementTermMonths := 24, acquiredBusiness := true, sameOperationOrService := true, sameFacilities := false} == 0)

-- different operation (P03): not a successor employer
#guard (bindingMonths {hasSuccessorClause := true, agreementTermMonths := 24, acquiredBusiness := true, sameOperationOrService := false, sameFacilities := true} == 0)

-- not an acquirer (P03): not purchaser/assignee/transferee
#guard (bindingMonths {hasSuccessorClause := true, agreementTermMonths := 24, acquiredBusiness := false, sameOperationOrService := true, sameFacilities := true} == 0)

-- public entity (P04): section does not apply to public entity
#guard (bindingMonths {hasSuccessorClause := true, agreementTermMonths := 24, acquiredBusiness := true, sameOperationOrService := true, sameFacilities := true, isPublicEntity := true} == 0)

-- subject to NLRA (P04): excluded
#guard (bindingMonths {hasSuccessorClause := true, agreementTermMonths := 24, acquiredBusiness := true, sameOperationOrService := true, sameFacilities := true, subjectToFederalOrAgriculturalLaborAct := true} == 0)

-- acquired from trustee in bankruptcy (P04): excluded
#guard (bindingMonths {hasSuccessorClause := true, agreementTermMonths := 24, acquiredBusiness := true, sameOperationOrService := true, sameFacilities := true, acquiredFromReceiverOrTrustee := true} == 0)

-- receiver itself (P04): excluded
#guard (bindingMonths {hasSuccessorClause := true, agreementTermMonths := 24, acquiredBusiness := true, sameOperationOrService := true, sameFacilities := true, isReceiverOrTrustee := true} == 0)

-- disclosure made (P05 P06): statement in contract satisfies duty
#guard (disclosureSatisfied {hasSuccessorClause := true, agreementTermMonths := 24, acquiredBusiness := true, sameOperationOrService := true, sameFacilities := true, contractHasBoundStatement := true} == true)

-- disclosure missing (P05 P06): duty unmet
#guard (disclosureSatisfied {hasSuccessorClause := true, agreementTermMonths := 24, acquiredBusiness := true, sameOperationOrService := true, sameFacilities := true, contractHasBoundStatement := false} == false)

-- no clause, no duty (P05): duty only with successor clause
#guard (disclosureSatisfied {hasSuccessorClause := false, acquiredBusiness := true, sameOperationOrService := true, sameFacilities := true, contractHasBoundStatement := true} == false)

-- public entity, no duty (P04 P05): section does not apply
#guard (disclosureSatisfied {hasSuccessorClause := true, agreementTermMonths := 24, acquiredBusiness := true, sameOperationOrService := true, sameFacilities := true, isPublicEntity := true, contractHasBoundStatement := true} == false)

end CaliforniaLaw.LAB.S1127
