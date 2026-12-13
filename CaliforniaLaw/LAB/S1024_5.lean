/-!
# Labor Code § 1024.5

Status: **passed**

## The law

Stats. 2011, Ch. 724, Sec. 2 (AB 22, 2011-12 session). In force from 2012-01-01.

**P01** (a) An employer or prospective employer shall not use a consumer credit report for employment purposes unless the position of the person for whom the report is sought is any of the following:

**P02** (1) A managerial position.

**P03** (2) A position in the state Department of Justice.

**P04** (3) That of a sworn peace officer or other law enforcement position.

**P05** (4) A position for which the information contained in the report is required by law to be disclosed or obtained.

**P06** (5) A position that involves regular access, for any purpose other than the routine solicitation and processing of credit card applications in a retail establishment, to all of the following types of information of any one person:

**P07** (A) Bank or credit card account information.

**P08** (B) Social security number.

**P09** (C) Date of birth.
(6) A position in which the person is, or would be, any of the following:

**P10** (A) A named signatory on the bank or credit card account of the employer.

**P11** (B) Authorized to transfer money on behalf of the employer.

**P12** (C) Authorized to enter
into financial contracts on behalf of the employer.

**P13** (7) A position that involves access to confidential or proprietary information, including a formula, pattern, compilation, program, device, method, technique, process or trade secret that (i) derives independent economic value, actual or potential, from not being generally known to, and not being readily ascertainable by proper means by, other persons who may obtain economic value from the disclosure or use of the information, and (ii) is the subject of an effort that is reasonable under the circumstances to maintain secrecy of the information.

**P14** (8) A position that involves regular access to cash totaling ten thousand dollars ($10,000) or more of the employer, a customer, or client, during the workday.

**P15** (b) This section does not apply to a person or business subject
to Sections 6801 to 6809, inclusive, of Title 15 of the United States Code and state and federal statutes or regulations implementing those sections if the person or business is subject to compliance oversight by a state or federal regulatory agency with respect to those laws.

**P16** (c) The following definitions apply to this section:

**P17** (1) “Consumer credit report” has the same meaning as defined in subdivision (c) of Section 1785.3 of the Civil Code, but does not include a report that (A) verifies income or employment, and (B) does not include credit-related information, such as credit history, credit score, or credit record.

**P18** (2) “Managerial position” means an employee covered by the executive exemption set forth in subparagraph (1) of paragraph (A) of Section 1 of Wage Order 4 of the
Industrial Welfare Commission (8 Cal.

**P19** Code Regs. 11040).
-/

/-!
## Choices made where the text is open

- Paragraph (5): "all of the following types of information of any one person" is read as all three (account info, SSN, date of birth) for one person; paragraph (6) is read as any one of its three items.
- Whether a use not for employment purposes, or a report that is not a "consumer credit report", yields 1 (section does not restrict) is my reading of what the 0/1 output means.
- The text of P18 and P19 is split mid-citation; I treated them as a single definition of "managerial position", given as the `managerial` fact.
- Whether a position meets the Wage Order 4 executive exemption, the trade-secret test, and "regular access" are court or fact questions; the header supplies them as facts.
- When the report is not used for employment purposes (usedForEmployment false), whether the result should be 1 (not prohibited by this section) or 0 (no use for employment is at issue) is not settled by the words.
-/

/-!
## Points a checker marked as unclear or missing

- P06 requires regular access to all three information types of the SAME one person. The three Bool fields are each described as 'of any one person', so they can't express access to account info of person A, SSN of person B and DOB of person C. That case would wrongly count as a listed position.
-/

namespace CaliforniaLaw.LAB.S1024_5

/-- Facts about an employer's use of a consumer credit report for a position. -/
structure Case where
  /-- The employer uses (or would use) a report for employment purposes (P01). -/
  usedForEmployment : Bool := false
  /-- The report is a "consumer credit report" under Civil Code 1785.3(c). Set false if it only verifies income or employment and has no credit-related information such as credit history, score or record (P17). -/
  isConsumerCreditReport : Bool := true
  /-- Employer is a person or business subject to 15 U.S.C. 6801-6809 and implementing laws, and under compliance oversight by a state or federal regulator (P15). -/
  exemptFinancialInstitution : Bool := false
  /-- Position is managerial: employee covered by the executive exemption of Wage Order 4 (P02, P18). -/
  managerial : Bool := false
  /-- Position is in the state Department of Justice (P03). -/
  stateDOJ : Bool := false
  /-- Position is a sworn peace officer or other law enforcement position (P04). -/
  lawEnforcement : Bool := false
  /-- Law requires the report information to be disclosed or obtained for the position (P05). -/
  requiredByLaw : Bool := false
  /-- Position involves regular access to bank or credit card account information of any one person, for a purpose other than routine solicitation and processing of credit card applications in a retail establishment (P06, P07). -/
  accessAccountInfo : Bool := false
  /-- Same access (as above) to social security number of any one person (P08). -/
  accessSSN : Bool := false
  /-- Same access (as above) to date of birth of any one person (P09). -/
  accessDOB : Bool := false
  /-- Person is or would be a named signatory on the employer's bank or credit card account (P10). -/
  namedSignatory : Bool := false
  /-- Person is or would be authorized to transfer money on behalf of the employer (P11). -/
  authorizedTransfer : Bool := false
  /-- Person is or would be authorized to enter into financial contracts for the employer (P12). -/
  authorizedContracts : Bool := false
  /-- Position involves access to confidential or proprietary information (trade secret type: independent economic value from secrecy and reasonable secrecy efforts) (P13). -/
  accessTradeSecrets : Bool := false
  /-- Position involves regular access during the workday to cash totaling $10,000 or more of the employer, a customer or client (P14). -/
  regularCashAccess10k : Bool := false
  deriving DecidableEq, Repr

/-- Helper: the position is one of the listed positions (a)(1)-(8). -/
-- (5) requires ALL of account info, SSN and date of birth ("all of the following types").
-- (6) requires ANY of signatory, transfer authority, contract authority ("any of the following").
def listedPosition (c : Case) : Bool :=
  c.managerial || c.stateDOJ || c.lawEnforcement || c.requiredByLaw
  || (c.accessAccountInfo && c.accessSSN && c.accessDOB)
  || (c.namedSignatory || c.authorizedTransfer || c.authorizedContracts)
  || c.accessTradeSecrets || c.regularCashAccess10k

/-- 1 if the employer may use the consumer credit report for this position, 0 if it may not (P01-P19). Does NOT cover other laws such as federal credit-reporting rules. -/
-- "An employer or prospective employer shall not use a consumer credit report for employment purposes unless the position ... is any of the following:" (1)-(8)
-- "This section does not apply to a person or business subject to Sections 6801 to 6809 ..."
-- Not employment use, not a "consumer credit report" (P17), or the P15 exemption: the section does not restrict, so 1.
def mayUseCreditReport (c : Case) : Nat :=
  if !c.usedForEmployment || !c.isConsumerCreditReport || c.exemptFinancialInstitution then 1
  else if listedPosition c then 1
  else 0

#guard mayUseCreditReport {} = 1
#guard mayUseCreditReport { usedForEmployment := true } = 0
#guard mayUseCreditReport { usedForEmployment := true, managerial := true } = 1
#guard mayUseCreditReport { usedForEmployment := true, stateDOJ := true } = 1
#guard mayUseCreditReport { usedForEmployment := true, lawEnforcement := true } = 1
#guard mayUseCreditReport { usedForEmployment := true, requiredByLaw := true } = 1
#guard mayUseCreditReport { usedForEmployment := true, accessAccountInfo := true, accessSSN := true } = 0
#guard mayUseCreditReport { usedForEmployment := true, accessAccountInfo := true, accessSSN := true, accessDOB := true } = 1
#guard mayUseCreditReport { usedForEmployment := true, authorizedTransfer := true } = 1
#guard mayUseCreditReport { usedForEmployment := true, accessTradeSecrets := true } = 1
#guard mayUseCreditReport { usedForEmployment := true, regularCashAccess10k := true } = 1
#guard mayUseCreditReport { usedForEmployment := true, isConsumerCreditReport := false } = 1
#guard mayUseCreditReport { usedForEmployment := true, exemptFinancialInstitution := true } = 1

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- no listed position (P01): no exception applies
#guard (mayUseCreditReport {usedForEmployment := true} == 0)

-- managerial (P02 P18): managerial position
#guard (mayUseCreditReport {usedForEmployment := true, managerial := true} == 1)

-- state DOJ (P03): state Department of Justice
#guard (mayUseCreditReport {usedForEmployment := true, stateDOJ := true} == 1)

-- law enforcement (P04): peace officer or law enforcement
#guard (mayUseCreditReport {usedForEmployment := true, lawEnforcement := true} == 1)

-- required by law (P05): information required by law
#guard (mayUseCreditReport {usedForEmployment := true, requiredByLaw := true} == 1)

-- access to all three info types (P06 P07 P08 P09): all of the following types
#guard (mayUseCreditReport {usedForEmployment := true, accessAccountInfo := true, accessSSN := true, accessDOB := true} == 1)

-- account and SSN only (P06): all three needed, DOB missing
#guard (mayUseCreditReport {usedForEmployment := true, accessAccountInfo := true, accessSSN := true} == 0)

-- SSN and DOB only (P06): account info missing
#guard (mayUseCreditReport {usedForEmployment := true, accessSSN := true, accessDOB := true} == 0)

-- account and DOB only (P06): SSN missing
#guard (mayUseCreditReport {usedForEmployment := true, accessAccountInfo := true, accessDOB := true} == 0)

-- named signatory (P10): any of (6)
#guard (mayUseCreditReport {usedForEmployment := true, namedSignatory := true} == 1)

-- authorized to transfer money (P11): any of (6)
#guard (mayUseCreditReport {usedForEmployment := true, authorizedTransfer := true} == 1)

-- authorized financial contracts (P12): any of (6)
#guard (mayUseCreditReport {usedForEmployment := true, authorizedContracts := true} == 1)

-- trade secrets (P13): confidential or proprietary information
#guard (mayUseCreditReport {usedForEmployment := true, accessTradeSecrets := true} == 1)

-- cash 10k (P14): regular access to $10,000 or more cash
#guard (mayUseCreditReport {usedForEmployment := true, regularCashAccess10k := true} == 1)

-- not a consumer credit report (P17): income/employment verification only is not a consumer credit report, so the ban does not reach it
#guard (mayUseCreditReport {usedForEmployment := true, isConsumerCreditReport := false} == 1)

-- exempt financial institution (P15): section does not apply
#guard (mayUseCreditReport {usedForEmployment := true, exemptFinancialInstitution := true} == 1)

-- exempt and managerial (P15 P02): both permit
#guard (mayUseCreditReport {usedForEmployment := true, exemptFinancialInstitution := true, managerial := true} == 1)

-- partial info access plus signatory (P06 P10): signatory alone suffices
#guard (mayUseCreditReport {usedForEmployment := true, accessAccountInfo := true, namedSignatory := true} == 1)

-- partial info access plus cash (P06 P14): cash exception suffices
#guard (mayUseCreditReport {usedForEmployment := true, accessSSN := true, regularCashAccess10k := true} == 1)

end CaliforniaLaw.LAB.S1024_5
