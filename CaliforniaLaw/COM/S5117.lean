/-!
# Commercial Code § 5117

Status: **passed**

## The law

Stats. 1996, Ch. 176, Sec. 7 (SB 1599, 1995-96 session). In force from 1997-01-01.

**P01** (a) An issuer that honors a beneficiary’s presentation is subrogated to the rights of the beneficiary to the same extent as if the issuer were a secondary obligor of the underlying obligation owed to the beneficiary and of the applicant to the same extent as if the issuer were the secondary obligor of the underlying obligation owed to the applicant.

**P02** (b) An applicant that reimburses an issuer is subrogated to the rights of the issuer against any beneficiary, presenter, or nominated person to the same extent as if the applicant were the secondary obligor of the obligations owed to the issuer and has the rights of subrogation of the issuer to the rights of the beneficiary stated in subdivision (a).

**P03** (c) A nominated person who pays or gives value against a draft or demand presented under a letter of credit is subrogated to the rights of:

**P04** (1) the issuer against the applicant to the same
extent as if the nominated person were a secondary obligor of the obligation owed to the issuer by the applicant;

**P05** (2) the beneficiary to the same extent as if the nominated person were a secondary obligor of the underlying obligation owed to the beneficiary; and

**P06** (3) the applicant to the same extent as if the nominated person were a secondary obligor of the underlying obligation owed to the applicant.

**P07** (d) Notwithstanding any agreement or term to the contrary, the rights of subrogation stated in subdivisions (a) and (b) do not arise until the issuer honors the letter of credit or otherwise pays and the rights in subdivision (c) do not arise until the nominated person pays or otherwise gives value.

**P08** Until then, the issuer, nominated person, and the applicant do not derive under this section present or prospective rights forming the basis of a claim, defense, or excuse.
-/

/-!
## Choices made where the text is open

- Applicant's subrogation (b) with (d): read as requiring both that the applicant reimbursed the issuer and that the issuer has honored or paid. If reimbursement alone should suffice, applicantSubrogated changes.
- P08 ("Until then ... do not derive under this section present or prospective rights forming the basis of a claim, defense, or excuse") is modelled only by the rights being false before the triggering event; its wider meaning (which claims, defenses or excuses are barred) is for a court.
- Whether the nominated person's payment must be "against a draft or demand presented under a letter of credit" is taken as already true in the fact nominatedPersonPaidOrGaveValue.
-/

/-!
## Points a checker marked as unclear or missing

- honoring 'a beneficiary's presentation' (P01) and 'otherwise pays' (P07) are merged into one field, so they cannot be distinguished; under P07 both trigger the rights anyway.
-/

namespace CaliforniaLaw.COM.S5117

/-- Facts about one letter of credit transaction (P01-P08). -/
structure Case where
  /-- The issuer has honored the beneficiary's presentation or otherwise paid (P01, P07). -/
  issuerHonoredOrPaid : Bool := false
  /-- The applicant has reimbursed the issuer (P02). -/
  applicantReimbursedIssuer : Bool := false
  /-- A nominated person has paid or given value against a draft or demand presented under the letter of credit (P03, P07). -/
  nominatedPersonPaidOrGaveValue : Bool := false
  /-- An agreement or term purports to say otherwise about when subrogation arises; it has no effect on the timing (P07). -/
  contraryAgreementExists : Bool := false
  deriving DecidableEq, Repr

/-- True when the issuer has subrogation rights under subdivision (a) (to the beneficiary's and applicant's rights as secondary obligor). Does not describe the content of those rights. -/
/- (a) "An issuer that honors a beneficiary's presentation is subrogated to the rights of the beneficiary ..."
   (d) "Notwithstanding any agreement or term to the contrary, the rights of subrogation stated in
   subdivisions (a) and (b) do not arise until the issuer honors the letter of credit or otherwise pays"
   (contraryAgreementExists is therefore ignored.) -/
def issuerSubrogated (c : Case) : Bool := c.issuerHonoredOrPaid

/-- True when the applicant has subrogation rights under subdivision (b) (against beneficiary, presenter or nominated person, and the issuer's rights under (a)). Does not describe the content of those rights. -/
/- (b) "An applicant that reimburses an issuer is subrogated to the rights of the issuer ..."
   (d) "the rights of subrogation stated in subdivisions (a) and (b) do not arise until the issuer honors
   the letter of credit or otherwise pays". Reading: the applicant needs both the reimbursement and
   the issuer's honor or payment. -/
def applicantSubrogated (c : Case) : Bool :=
  c.applicantReimbursedIssuer && c.issuerHonoredOrPaid

/-- True when a nominated person has subrogation rights under subdivision (c) (to the issuer's, beneficiary's and applicant's rights). Does not describe the content of those rights. -/
/- (c) "A nominated person who pays or gives value against a draft or demand presented under a letter of
   credit is subrogated to the rights of: (1) the issuer ... (2) the beneficiary ... (3) the applicant ..."
   (d) "the rights in subdivision (c) do not arise until the nominated person pays or otherwise gives value." -/
def nominatedPersonSubrogated (c : Case) : Bool := c.nominatedPersonPaidOrGaveValue

#guard issuerSubrogated {} == false
#guard issuerSubrogated { issuerHonoredOrPaid := true } == true
#guard issuerSubrogated { contraryAgreementExists := true } == false
#guard issuerSubrogated { issuerHonoredOrPaid := true, contraryAgreementExists := true } == true
#guard applicantSubrogated { applicantReimbursedIssuer := true } == false
#guard applicantSubrogated { applicantReimbursedIssuer := true, issuerHonoredOrPaid := true } == true
#guard applicantSubrogated { issuerHonoredOrPaid := true } == false
#guard applicantSubrogated { applicantReimbursedIssuer := true, contraryAgreementExists := true } == false
#guard nominatedPersonSubrogated {} == false
#guard nominatedPersonSubrogated { nominatedPersonPaidOrGaveValue := true } == true
#guard nominatedPersonSubrogated { issuerHonoredOrPaid := true } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- issuer honored (P01 P07): issuer honoring is subrogated
#guard (issuerSubrogated {issuerHonoredOrPaid := true} == true)

-- issuer not yet honored (P07 P08): rights do not arise until honor
#guard (issuerSubrogated {} == false)

-- issuer not honored, contrary agreement (P07): notwithstanding any agreement
#guard (issuerSubrogated {contraryAgreementExists := true} == false)

-- issuer honored, contrary agreement (P01 P07): agreement does not change timing
#guard (issuerSubrogated {issuerHonoredOrPaid := true, contraryAgreementExists := true} == true)

-- applicant reimbursed after honor (P02 P07): reimbursed and issuer honored
#guard (applicantSubrogated {issuerHonoredOrPaid := true, applicantReimbursedIssuer := true} == true)

-- applicant reimbursed, issuer not honored (P02 P07): (b) rights do not arise until issuer honors or pays
#guard (applicantSubrogated {applicantReimbursedIssuer := true} == false)

-- applicant reimbursed, not honored, contrary agreement (P07): agreement cannot accelerate
#guard (applicantSubrogated {applicantReimbursedIssuer := true, contraryAgreementExists := true} == false)

-- issuer honored, applicant not reimbursed (P02): applicant must reimburse
#guard (applicantSubrogated {issuerHonoredOrPaid := true} == false)

-- nominated person paid (P03 P07): paid or gave value
#guard (nominatedPersonSubrogated {nominatedPersonPaidOrGaveValue := true} == true)

-- nominated person not paid (P03 P07): (c) rights arise only when nominated person pays
#guard (nominatedPersonSubrogated {issuerHonoredOrPaid := true, applicantReimbursedIssuer := true} == false)

-- nominated person not paid, contrary agreement (P07): notwithstanding agreement
#guard (nominatedPersonSubrogated {contraryAgreementExists := true} == false)

-- nominated paid, issuer did not (P01 P03): issuer's rights need issuer honor
#guard (issuerSubrogated {nominatedPersonPaidOrGaveValue := true} == false)

end CaliforniaLaw.COM.S5117
