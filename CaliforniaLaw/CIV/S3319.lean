/-!
# Civil Code § 3319

Status: **passed**

## The law

Stats. 2010, Ch. 697, Sec. 17 (SB 189, 2009-10 session). In force from 2012-07-01.

**P01** (a) In each written contract for private works of improvement entered into on or after January 1, 1996, the contracting party and the design professional may agree to contractual provisions that include a late payment penalty, in lieu of any interest otherwise due.

**P02** The terms of the late payment penalty shall be specifically set forth in the written contract.

**P03** (b) The penalty authorized pursuant to subdivision (a) shall be separate from, and in addition to, the design professionals liens provided by Chapter 3 (commencing with Section 8300) of Title 2 of Part 6 of Division 4, mechanics liens provided by Chapter 4 (commencing with Section 8400) of Title 2 of Part 6 of Division 4, and stop payment notices provided by Chapter 5 (commencing with Section 8500) of Title 2 of Part 6 of Division 4.

**P04** (c) None of the rights or obligations created or permitted by this section between design professionals and contracting parties shall apply to construction loan funds held by a lender pursuant to a construction loan agreement.

**P05** (d) For purposes of this section, the following definitions apply:

**P06** (1) “Contracting party” means any
person or entity entering into a written contract with a design professional for professional design services for a private work of improvement.

**P07** (2) “Design professional” means a person licensed as an architect pursuant to Chapter 3 (commencing with Section 5500) of Division 3 of the Business and Professions Code, registered as a professional engineer pursuant to Chapter 7 (commencing with Section 6700) of Division 3 of the Business and Professions Code, or licensed as a land surveyor pursuant to Chapter 15 (commencing with Section 8700) of Division 3 of the Business and Professions Code.
-/

/-!
## Choices made where the text is open

- The section allows the penalty "in lieu of any interest otherwise due"; the model does not track the interest, only whether the penalty is authorized.
- Subdivision (c) is read as: if the right or obligation concerns construction loan funds held by a lender, the penalty is not authorized. A person should confirm.
- The header only has the contract year, so "on or after January 1, 1996" is modelled as year >= 1996.
- The section took effect 2012-07-01 in its current form; the model does not check that date.
- Whether a "contracting party" must be a different person from the design professional is not stated beyond the header fact.
-/

/-!
## Points a checker marked as unclear or missing

- P04 bars the section's rights only as against construction loan funds held by a lender. The code turns this into 'penalty not authorized' when the right concerns those funds. That is a fair coarse model.
- The 'in lieu of any interest otherwise due' rule (P01) is not modeled, so the facts cannot show that interest stops being owed once a penalty is agreed. The lien and stop-payment cumulation in P03 is not modeled either.
-/

namespace CaliforniaLaw.CIV.S3319

structure Case where
  /-- The contract is in writing (P01). -/
  isWritten : Bool := true
  /-- Year the contract was entered into (P01: on or after January 1, 1996). -/
  contractYear : Nat := 2000
  /-- The contract is for professional design services for a private work of improvement (P01, P06). -/
  privateWorkOfImprovement : Bool := true
  /-- The contract is between a contracting party and a design professional (P01, P06). -/
  betweenContractingPartyAndDesignProfessional : Bool := true
  /-- The design professional is a licensed architect, registered professional engineer, or licensed land surveyor (P07). -/
  designProfessionalLicensed : Bool := true
  /-- The contract includes a late payment penalty provision agreed by both parties (P01). -/
  penaltyAgreed : Bool := false
  /-- The terms of the late payment penalty are specifically set forth in the written contract (P02). -/
  penaltyTermsInContract : Bool := false
  /-- The right or obligation concerns construction loan funds held by a lender under a construction loan agreement (P04). -/
  concernsConstructionLoanFunds : Bool := false
  deriving DecidableEq, Repr

/-- True if a late payment penalty (in lieu of interest otherwise due) is validly authorized by this section for this contract. Does NOT cover the penalty amount. -/
-- "In each written contract for private works of improvement entered into on or after
-- January 1, 1996, the contracting party and the design professional may agree to
-- contractual provisions that include a late payment penalty ... The terms of the late
-- payment penalty shall be specifically set forth in the written contract." and
-- "None of the rights or obligations created or permitted by this section ... shall apply
-- to construction loan funds held by a lender pursuant to a construction loan agreement."
def penaltyAuthorized (c : Case) : Bool :=
  c.isWritten
  && decide (c.contractYear ≥ 1996)
  && c.privateWorkOfImprovement
  && c.betweenContractingPartyAndDesignProfessional
  && c.designProfessionalLicensed
  && c.penaltyAgreed
  && c.penaltyTermsInContract
  && !c.concernsConstructionLoanFunds

#guard penaltyAuthorized ({ penaltyAgreed := true, penaltyTermsInContract := true } : Case)
#guard !penaltyAuthorized ({} : Case)
#guard !penaltyAuthorized ({ penaltyAgreed := true } : Case)
#guard !penaltyAuthorized ({ penaltyTermsInContract := true } : Case)
#guard penaltyAuthorized ({ contractYear := 1996, penaltyAgreed := true, penaltyTermsInContract := true } : Case)
#guard !penaltyAuthorized ({ contractYear := 1995, penaltyAgreed := true, penaltyTermsInContract := true } : Case)
#guard !penaltyAuthorized ({ isWritten := false, penaltyAgreed := true, penaltyTermsInContract := true } : Case)
#guard !penaltyAuthorized ({ privateWorkOfImprovement := false, penaltyAgreed := true, penaltyTermsInContract := true } : Case)
#guard !penaltyAuthorized ({ designProfessionalLicensed := false, penaltyAgreed := true, penaltyTermsInContract := true } : Case)
#guard !penaltyAuthorized ({ betweenContractingPartyAndDesignProfessional := false, penaltyAgreed := true, penaltyTermsInContract := true } : Case)
#guard !penaltyAuthorized ({ concernsConstructionLoanFunds := true, penaltyAgreed := true, penaltyTermsInContract := true } : Case)

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- all conditions met (P01 P02): written private design contract after 1996 with terms set forth
#guard (penaltyAuthorized {penaltyAgreed := true, penaltyTermsInContract := true} == true)

-- contract in 1996 (P01): on or after January 1, 1996
#guard (penaltyAuthorized {contractYear := 1996, penaltyAgreed := true, penaltyTermsInContract := true} == true)

-- contract in 1995 (P01): before 1996
#guard (penaltyAuthorized {contractYear := 1995, penaltyAgreed := true, penaltyTermsInContract := true} == false)

-- contract in 1997 (P01): after 1996
#guard (penaltyAuthorized {contractYear := 1997, penaltyAgreed := true, penaltyTermsInContract := true} == true)

-- contract in 2012 (P01): after 1996
#guard (penaltyAuthorized {contractYear := 2012, penaltyAgreed := true, penaltyTermsInContract := true} == true)

-- oral contract (P01 P02): only written contracts
#guard (penaltyAuthorized {isWritten := false, penaltyAgreed := true, penaltyTermsInContract := true} == false)

-- public work (P01 P06): private works only
#guard (penaltyAuthorized {privateWorkOfImprovement := false, penaltyAgreed := true, penaltyTermsInContract := true} == false)

-- not between contracting party and design professional (P01 P06): parties must be contracting party and design professional
#guard (penaltyAuthorized {betweenContractingPartyAndDesignProfessional := false, penaltyAgreed := true, penaltyTermsInContract := true} == false)

-- unlicensed designer (P07): not a design professional
#guard (penaltyAuthorized {designProfessionalLicensed := false, penaltyAgreed := true, penaltyTermsInContract := true} == false)

-- no penalty agreed (P01): parties must agree
#guard (penaltyAuthorized {penaltyAgreed := false, penaltyTermsInContract := true} == false)

-- terms not set forth (P02): terms must be specifically set forth
#guard (penaltyAuthorized {penaltyAgreed := true, penaltyTermsInContract := false} == false)

-- construction loan funds (P04): rights do not apply to construction loan funds
#guard (penaltyAuthorized {penaltyAgreed := true, penaltyTermsInContract := true, concernsConstructionLoanFunds := true} == false)

-- defaults (P01): no penalty agreed
#guard (penaltyAuthorized {} == false)

-- 1995 and loan funds (P01 P04): both fail
#guard (penaltyAuthorized {contractYear := 1995, penaltyAgreed := true, penaltyTermsInContract := true, concernsConstructionLoanFunds := true} == false)

end CaliforniaLaw.CIV.S3319
