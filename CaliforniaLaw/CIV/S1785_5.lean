/-!
# Civil Code § 1785.5

Status: **passed**

## The law

Stats. 2001, Ch. 236, Sec. 1 (AB 488, 2001-02 session). In force from 2003-01-01.

**P01** Any person who, for monetary fees, dues, or on a cooperative nonprofit basis, regularly engages in whole or in part in the practice of assembling, evaluating, or disseminating information on the checking account experiences of consumer customers of banks or other financial institutions is, with the exception of compliance with the requirements of Section 1785.10, subdivisions (c), (d), and (e), only with regard to the provision of the address and telephone number, subject to the same laws which govern consumer credit reporting
agencies.
-/

/-!
## Choices made where the text is open

- "only with regard to the provision of the address and telephone number" could modify the exception (read this way) or the whole sentence; I read it as limiting the exception to requirements concerning only address and telephone number.
- Fees "or" cooperative nonprofit basis: I treated either as enough.
- A requirement of "other CRA law" that concerns only address and telephone: the exception names only 1785.10(c),(d),(e), but whether the address/phone flag could matter for other laws is not addressed; left out.
-/

/-!
## Points a checker marked as unclear or missing

- 'with the exception of compliance with ... (c), (d), and (e), only with regard to the provision of the address and telephone number' could also be read as exempting all of (c)-(e). The code takes the narrower reading, which the word 'only' supports.
-/

namespace CaliforniaLaw.CIV.S1785_5

/-- Which Civil Code requirement is being asked about. -/
inductive Requirement where
  /-- Section 1785.10, subdivision (c) (P01). -/
  | s1785_10_c
  /-- Section 1785.10, subdivision (d) (P01). -/
  | s1785_10_d
  /-- Section 1785.10, subdivision (e) (P01). -/
  | s1785_10_e
  /-- Any other law governing consumer credit reporting agencies (P01). -/
  | otherCraLaw
  deriving DecidableEq, Repr

/-- Facts about a person who handles checking account information, under CIV 1785.5. -/
structure Case where
  /-- The person regularly engages, in whole or in part, in assembling, evaluating, or disseminating information (P01). -/
  regularlyEngages : Bool := false
  /-- The information concerns the checking account experiences of consumer customers of banks or other financial institutions (P01). -/
  infoIsCheckingAccountExperiences : Bool := false
  /-- The person does this for monetary fees or dues (P01). -/
  forFeesOrDues : Bool := false
  /-- The person does this on a cooperative nonprofit basis (P01). -/
  cooperativeNonprofit : Bool := false
  /-- The requirement being asked about. -/
  requirement : Requirement := Requirement.otherCraLaw
  /-- The requirement concerns only the provision of the address and telephone number (P01). -/
  concernsOnlyAddressAndPhone : Bool := false
  deriving DecidableEq, Repr

/-- True if the person must comply with the asked requirement as a consumer credit reporting agency would. False if the person is outside this section or is excepted (1785.10(c),(d),(e) only as to address and telephone number). Does NOT decide whether the person is otherwise a consumer credit reporting agency. -/
-- "Any person who, for monetary fees, dues, or on a cooperative nonprofit basis, regularly
-- engages in whole or in part in the practice of assembling, evaluating, or disseminating
-- information on the checking account experiences of consumer customers of banks or other
-- financial institutions is, with the exception of compliance with the requirements of
-- Section 1785.10, subdivisions (c), (d), and (e), only with regard to the provision of the
-- address and telephone number, subject to the same laws which govern consumer credit
-- reporting agencies."
-- Reading: the exception applies only to (c), (d), (e), and only when the requirement
-- concerns just the address and telephone number.
def mustComply (c : Case) : Bool :=
  let inScope := c.regularlyEngages && c.infoIsCheckingAccountExperiences &&
    (c.forFeesOrDues || c.cooperativeNonprofit)
  let excepted :=
    match c.requirement with
    | Requirement.s1785_10_c => c.concernsOnlyAddressAndPhone
    | Requirement.s1785_10_d => c.concernsOnlyAddressAndPhone
    | Requirement.s1785_10_e => c.concernsOnlyAddressAndPhone
    | Requirement.otherCraLaw => false
  inScope && !excepted

#guard mustComply { regularlyEngages := true, infoIsCheckingAccountExperiences := true, forFeesOrDues := true } == true
#guard mustComply { regularlyEngages := true, infoIsCheckingAccountExperiences := true, cooperativeNonprofit := true } == true
#guard mustComply { regularlyEngages := true, infoIsCheckingAccountExperiences := true } == false
#guard mustComply { infoIsCheckingAccountExperiences := true, forFeesOrDues := true } == false
#guard mustComply { regularlyEngages := true, forFeesOrDues := true } == false
#guard mustComply { regularlyEngages := true, infoIsCheckingAccountExperiences := true, forFeesOrDues := true, requirement := Requirement.s1785_10_c, concernsOnlyAddressAndPhone := true } == false
#guard mustComply { regularlyEngages := true, infoIsCheckingAccountExperiences := true, forFeesOrDues := true, requirement := Requirement.s1785_10_d, concernsOnlyAddressAndPhone := true } == false
#guard mustComply { regularlyEngages := true, infoIsCheckingAccountExperiences := true, forFeesOrDues := true, requirement := Requirement.s1785_10_e, concernsOnlyAddressAndPhone := true } == false
#guard mustComply { regularlyEngages := true, infoIsCheckingAccountExperiences := true, forFeesOrDues := true, requirement := Requirement.s1785_10_c, concernsOnlyAddressAndPhone := false } == true
#guard mustComply { regularlyEngages := true, infoIsCheckingAccountExperiences := true, forFeesOrDues := true, requirement := Requirement.otherCraLaw, concernsOnlyAddressAndPhone := true } == true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- fees, checking info, other CRA law (P01): within the section; subject to the same laws as consumer credit reporting agencies
#guard (mustComply {regularlyEngages := true, infoIsCheckingAccountExperiences := true, forFeesOrDues := true} == true)

-- cooperative nonprofit basis (P01): cooperative nonprofit basis also qualifies
#guard (mustComply {regularlyEngages := true, infoIsCheckingAccountExperiences := true, cooperativeNonprofit := true} == true)

-- neither fees nor cooperative (P01): must be for fees, dues, or cooperative nonprofit basis
#guard (mustComply {regularlyEngages := true, infoIsCheckingAccountExperiences := true} == false)

-- not regularly engaged (P01): must regularly engage
#guard (mustComply {regularlyEngages := false, infoIsCheckingAccountExperiences := true, forFeesOrDues := true} == false)

-- not checking account info (P01): information must be on checking account experiences
#guard (mustComply {regularlyEngages := true, infoIsCheckingAccountExperiences := false, forFeesOrDues := true} == false)

-- 1785.10(c) address and phone (P01): excepted: 1785.10(c) as to address and telephone
#guard (mustComply {regularlyEngages := true, infoIsCheckingAccountExperiences := true, forFeesOrDues := true, requirement := Requirement.s1785_10_c, concernsOnlyAddressAndPhone := true} == false)

-- 1785.10(d) address and phone (P01): excepted: 1785.10(d) as to address and telephone
#guard (mustComply {regularlyEngages := true, infoIsCheckingAccountExperiences := true, forFeesOrDues := true, requirement := Requirement.s1785_10_d, concernsOnlyAddressAndPhone := true} == false)

-- 1785.10(e) address and phone, cooperative (P01): excepted: 1785.10(e) as to address and telephone
#guard (mustComply {regularlyEngages := true, infoIsCheckingAccountExperiences := true, cooperativeNonprofit := true, requirement := Requirement.s1785_10_e, concernsOnlyAddressAndPhone := true} == false)

-- 1785.10(c) other than address (P01): exception is only with regard to address and telephone
#guard (mustComply {regularlyEngages := true, infoIsCheckingAccountExperiences := true, forFeesOrDues := true, requirement := Requirement.s1785_10_c, concernsOnlyAddressAndPhone := false} == true)

-- 1785.10(e) other than address (P01): exception is only with regard to address and telephone
#guard (mustComply {regularlyEngages := true, infoIsCheckingAccountExperiences := true, forFeesOrDues := true, requirement := Requirement.s1785_10_e} == true)

-- both fees and coop, 1785.10(d) not address (P01): within section, not the excepted part
#guard (mustComply {regularlyEngages := true, infoIsCheckingAccountExperiences := true, forFeesOrDues := true, cooperativeNonprofit := true, requirement := Requirement.s1785_10_d} == true)

-- outside section, excepted requirement (P01): not regularly engaged, so outside section anyway
#guard (mustComply {regularlyEngages := false, infoIsCheckingAccountExperiences := true, forFeesOrDues := true, requirement := Requirement.s1785_10_c, concernsOnlyAddressAndPhone := true} == false)

-- outside section, 1785.10(d) not address (P01): not checking account info, so section does not apply
#guard (mustComply {regularlyEngages := true, infoIsCheckingAccountExperiences := false, cooperativeNonprofit := true, requirement := Requirement.s1785_10_d} == false)

end CaliforniaLaw.CIV.S1785_5
