/-!
# Civil Code § 1788.201

Status: **passed**

## The law

Stats. 2021, Ch. 559, Sec. 1 (AB 424, 2021-22 session). In force from 2022-07-01.

**P01** For purposes of this title, the following definitions apply:

**P02** (a) “Borrower” or “student loan borrower” means a person who has received or agreed to pay a private education loan.

**P03** (b) “Consumer report” and “consumer reporting agency” shall each have the same meaning that these terms have under the federal Fair Credit Reporting Act (15 U.S.C.

**P04** Sec. 1681 et seq.).
(c) (1) “Cosigner” means any individual who is liable for the obligation of another without compensation, regardless of how the individual is designated in the contract or instrument with
respect
to that obligation, including an obligation under a private education loan extended to consolidate a borrower’s preexisting private education loans, and shall include any person whose signature is requested as a condition to grant credit or to forbear on collection.

**P05** (2) “Cosigner” does not include a spouse of an individual described in paragraph (1), the signature of whom is needed to perfect the security interest in a loan.

**P06** (d) “Creditor” means any of the following:

**P07** (1) The original creditor, where ownership of a private education loan has not been sold, assigned, or transferred.

**P08** (2) The person or entity that owned the private education loan at
the time the private education loan defaulted, even if that person or entity did not originate the private education loan, and where such a private education loan has not subsequently been sold, transferred, or assigned.

**P09** (3) A person or entity that purchased a defaulted private education loan, whether it collects the private education loan itself or hires a third party for collection, or hires an attorney for collection litigation.

**P10** (e) “Debtor” means a borrower, cosigner, or other person that owes or is alleged to owe an unpaid amount on a private education loan.

**P11** (f) (1) “Exempt entity” means an entity that meets both of the
following requirements:

**P12** (A) It is a depository institution as defined in Section 1420 of the Financial Code.

**P13** (B) It, together with its affiliates, will be, in the aggregate, a plaintiff in 35 or fewer private student loan collection actions in the current calendar year.

**P14** Private education loans assigned to a third party for the purposes of collection shall count towards the numerical limit set forth in this subparagraph.

**P15** (2) For purposes of this subdivision, an entity is an “affiliate” of another specified entity if it directly, or indirectly through one or more intermediaries, controls, is controlled by, or is under common control with, the other specified entity.

**P16** (g) “Original creditor” means the private education lender identified in a promissory note, loan agreement, or loan contract entered into with a student loan borrower or cosigner.

**P17** (h) “Private education lender” means either of the following:

**P18** (1) Any person or entity engaged in the business of securing, making, or extending private education loans.

**P19** (2) Any holder of a private education loan.

**P20** (i) “Private education loan” means an extension of credit that meets all of the following conditions:

**P21** (1) Is not made, insured, or guaranteed under Title IV of the Higher Education Act of 1965 (20 U.S.C.

**P22** Sec. 1070 et seq.).
(2) Is extended to a consumer expressly, in whole or in part, for postsecondary educational expenses, regardless of whether the loan is provided by the educational institution that the student attends.

**P23** (3) Does not include open-end credit or any loan that is secured
by real property or a dwelling.

**P24** (4) Does not include an extension of credit in which the covered educational institution is the original creditor if either:

**P25** (A) The term of the extension of credit is 90 days or less.

**P26** (B) An interest rate will not be applied to the credit balance and the term of the extension of credit is one year or less, even if the credit is payable in more than four installments.

**P27** (j) “Private education loan collection action” means any suit, arbitration, or other legal proceeding in which a claim is asserted to collect a private education loan.

**P28** (k) “Private education loan collector” means a person, other than a private education lender, collecting or attempting to collect on a defaulted private education loan.
-/

/-!
## Choices made where the text is open

- P23: "Does not include open-end credit or any loan secured by real property or a dwelling" is read as two separate exclusions (either one removes the loan from the definition).
- P24: "covered educational institution" is not defined in this section; the header supplies a yes/no field for it.
- P24-P26: the exclusion needs the institution to be the original creditor AND either (A) 90 days or less OR (B) no interest and one year or less. I read "even if the credit is payable in more than four installments" as having no effect.
- P13: "35 or fewer" is read as 35 qualifying; 36 does not. The count is the whole-year total including planned actions (as the header states).
- P15 (affiliates) is not modelled separately; the header field already aggregates affiliates. Confirm that the caller must do that aggregation.
- The header has no fields for the other definitions (borrower, cosigner, creditor, debtor, collector), so they are marked out.
-/

/-!
## Points a checker marked as unclear or missing

- P13 says 'will be' a plaintiff in 35 or fewer actions. The code counts actions already filed plus those projected for the year, with 35 inclusive. That is a fair reading.
- The term is held in two separate fields, termDays for the 90-day test and termOneYearOrLess for the one-year test. They could be filled in inconsistently, but each matches its own test.
- These definitions are not modelled: borrower (P02), consumer report (P03), cosigner and the spouse exclusion (P04-P05), creditor (P06-P09), debtor (P10), affiliate (P15), original creditor (P16), private education lender (P17-P19), collection action (P27) and private education loan collector (P28). Only 'private education loan' and 'exempt entity' are decided.
-/

namespace CaliforniaLaw.CIV.S1788_201

/-- Facts about one extension of credit. -/
structure Loan where
  /-- Made, insured, or guaranteed under Title IV of the Higher Education Act of 1965 (P21). -/
  titleIV : Bool := false
  /-- Extended to a consumer expressly, in whole or in part, for postsecondary educational expenses (P22). -/
  forPostsecondaryExpenses : Bool := true
  /-- The credit is open-end credit (P23). -/
  openEnd : Bool := false
  /-- The loan is secured by real property or a dwelling (P23). -/
  securedByRealPropertyOrDwelling : Bool := false
  /-- The covered educational institution is the original creditor (P24). -/
  institutionIsOriginalCreditor : Bool := false
  /-- Term of the credit in days (P25). Used only for the 90-day test. -/
  termDays : Nat := 365
  /-- The term of the credit is one year or less, by calendar reckoning (so a one-year term spanning a leap day, 366 days, is true) (P26). -/
  termOneYearOrLess : Bool := true
  /-- An interest rate will be applied to the credit balance (P26). -/
  interestApplied : Bool := true
  deriving DecidableEq, Repr

/-- Facts about an entity that might be an "exempt entity" (P11-P15). -/
structure Entity where
  /-- It is a depository institution as defined in Financial Code Section 1420 (P12). -/
  depositoryInstitution : Bool := false
  /-- Total number of private student loan collection actions in which the entity together with its affiliates is, or will be, a plaintiff in the whole current calendar year: those already filed plus those expected or planned for the rest of the year, including loans assigned to a third party for collection (P13, P14). -/
  totalActionsAsPlaintiffThisYear : Nat := 0
  deriving DecidableEq, Repr

/-- The case: one loan and one entity. -/
structure Case where
  /-- The loan in question (P20-P26). -/
  loan : Loan := {}
  /-- The entity in question (P11-P15). -/
  entity : Entity := {}
  deriving DecidableEq, Repr

/-- Helper: the P24 carve-out for credit from the educational institution itself. -/
def institutionCreditExcluded (l : Loan) : Bool :=
  l.institutionIsOriginalCreditor
  && (decide (l.termDays ≤ 90) || (!l.interestApplied && l.termOneYearOrLess))

/-- Whether the loan is a "private education loan" under subdivision (i) (P20-P26). Does NOT cover who is a creditor, debtor or collector. -/
/- P20: "means an extension of credit that meets all of the following conditions:"
   P21: "(1) Is not made, insured, or guaranteed under Title IV of the Higher Education Act"
   P22: "(2) Is extended to a consumer expressly, in whole or in part, for postsecondary educational expenses"
   P23: "(3) Does not include open-end credit or any loan that is secured by real property or a dwelling."
   P24-P26: "(4) Does not include an extension of credit in which the covered educational institution is the original creditor if either:
   (A) The term ... is 90 days or less. (B) An interest rate will not be applied ... and the term ... is one year or less". -/
def isPrivateEducationLoan (c : Case) : Bool :=
  !c.loan.titleIV
  && c.loan.forPostsecondaryExpenses
  && !c.loan.openEnd
  && !c.loan.securedByRealPropertyOrDwelling
  && !institutionCreditExcluded c.loan

/-- Whether the entity is an "exempt entity" under subdivision (f) (P11-P15). Does NOT cover what exemption results. -/
/- P11: "an entity that meets both of the following requirements"
   P12: depository institution as defined in Financial Code 1420.
   P13: "in the aggregate, a plaintiff in 35 or fewer private student loan collection actions in the current calendar year" (35 itself qualifies).
   P14: loans assigned to a third party for collection count; the header field already includes them (and affiliates). -/
def isExemptEntity (c : Case) : Bool :=
  c.entity.depositoryInstitution && decide (c.entity.totalActionsAsPlaintiffThisYear ≤ 35)

#guard isPrivateEducationLoan ({} : Case) == true
#guard isPrivateEducationLoan ({ loan := { titleIV := true } } : Case) == false
#guard isPrivateEducationLoan ({ loan := { forPostsecondaryExpenses := false } } : Case) == false
#guard isPrivateEducationLoan ({ loan := { openEnd := true } } : Case) == false
#guard isPrivateEducationLoan ({ loan := { securedByRealPropertyOrDwelling := true } } : Case) == false
#guard isPrivateEducationLoan ({ loan := { institutionIsOriginalCreditor := true, termDays := 90 } } : Case) == false
#guard isPrivateEducationLoan ({ loan := { institutionIsOriginalCreditor := true, termDays := 91 } } : Case) == true
#guard isPrivateEducationLoan ({ loan := { institutionIsOriginalCreditor := true, termDays := 200, interestApplied := false, termOneYearOrLess := true } } : Case) == false
#guard isPrivateEducationLoan ({ loan := { institutionIsOriginalCreditor := true, termDays := 400, interestApplied := false, termOneYearOrLess := false } } : Case) == true
#guard isPrivateEducationLoan ({ loan := { institutionIsOriginalCreditor := false, termDays := 30 } } : Case) == true
#guard isExemptEntity ({ entity := { depositoryInstitution := true, totalActionsAsPlaintiffThisYear := 35 } } : Case) == true
#guard isExemptEntity ({ entity := { depositoryInstitution := true, totalActionsAsPlaintiffThisYear := 36 } } : Case) == false
#guard isExemptEntity ({ entity := { depositoryInstitution := true, totalActionsAsPlaintiffThisYear := 34 } } : Case) == true
#guard isExemptEntity ({ entity := { depositoryInstitution := false, totalActionsAsPlaintiffThisYear := 0 } } : Case) == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- ordinary private loan (P20 P21 P22 P23): not Title IV, for postsecondary, not open-end or secured
#guard (isPrivateEducationLoan {} == true)

-- Title IV loan (P21): P21
#guard (isPrivateEducationLoan {loan := {titleIV := true}} == false)

-- not for postsecondary expenses (P22): P22
#guard (isPrivateEducationLoan {loan := {forPostsecondaryExpenses := false}} == false)

-- open-end credit (P23): P23
#guard (isPrivateEducationLoan {loan := {openEnd := true}} == false)

-- secured by dwelling (P23): P23
#guard (isPrivateEducationLoan {loan := {securedByRealPropertyOrDwelling := true}} == false)

-- institution creditor, 90 days (P24 P25): 90 days or less excluded
#guard (isPrivateEducationLoan {loan := {institutionIsOriginalCreditor := true, termDays := 90, termOneYearOrLess := true, interestApplied := true}} == false)

-- institution creditor, 91 days with interest (P24 P25): over 90 days and interest applied
#guard (isPrivateEducationLoan {loan := {institutionIsOriginalCreditor := true, termDays := 91, termOneYearOrLess := true, interestApplied := true}} == true)

-- institution creditor, 89 days (P25): under 90 days
#guard (isPrivateEducationLoan {loan := {institutionIsOriginalCreditor := true, termDays := 89}} == false)

-- third-party lender, 30 days (P24): P24 exclusion only when institution is original creditor
#guard (isPrivateEducationLoan {loan := {termDays := 30}} == true)

-- institution, no interest, one year (P26): P26 no interest and one year or less
#guard (isPrivateEducationLoan {loan := {institutionIsOriginalCreditor := true, termDays := 365, termOneYearOrLess := true, interestApplied := false}} == false)

-- institution, no interest, over one year (P26): term over one year
#guard (isPrivateEducationLoan {loan := {institutionIsOriginalCreditor := true, termDays := 400, termOneYearOrLess := false, interestApplied := false}} == true)

-- institution, interest, one year (P26): interest applied so P26 fails, P25 fails
#guard (isPrivateEducationLoan {loan := {institutionIsOriginalCreditor := true, termDays := 365, termOneYearOrLess := true, interestApplied := true}} == true)

-- third-party lender, no interest, short (P24 P26): institution not original creditor
#guard (isPrivateEducationLoan {loan := {termDays := 200, interestApplied := false}} == true)

-- depository, 35 actions (P12 P13): 35 or fewer
#guard (isExemptEntity {entity := {depositoryInstitution := true, totalActionsAsPlaintiffThisYear := 35}} == true)

-- depository, 36 actions (P13): over 35
#guard (isExemptEntity {entity := {depositoryInstitution := true, totalActionsAsPlaintiffThisYear := 36}} == false)

-- depository, 34 actions (P13): under 35
#guard (isExemptEntity {entity := {depositoryInstitution := true, totalActionsAsPlaintiffThisYear := 34}} == true)

-- non-depository, 0 actions (P12): must be depository institution
#guard (isExemptEntity {entity := {depositoryInstitution := false, totalActionsAsPlaintiffThisYear := 0}} == false)

end CaliforniaLaw.CIV.S1788_201
