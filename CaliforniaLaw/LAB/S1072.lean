/-!
# Labor Code § 1072

Status: **passed**

## The law

Stats. 2017, Ch. 561, Sec. 143 (AB 1516, 2017-18 session). In force from 2018-01-01.

**P01** (a) A bidder shall declare as part of the bid for a service contract whether or not the bidder will retain the employees of the prior contractor or subcontractor for a period of not less than 90 days, as provided in this chapter, if awarded the service contract.

**P02** (b) An awarding authority letting a service contract out to bid shall give a 10-percent preference to any bidder who agrees to retain the employees of the prior contractor or subcontractor pursuant to subdivision (a).

**P03** (c) (1) If the awarding authority announces that it intends to let a service contract out to bid, the existing service contractor, within a reasonable time, shall provide to the awarding authority the number
of employees who are performing services under the service contract and the wage rates, benefits, and job classifications of those employees.

**P04** In addition, the existing service contractor shall make this information available to any entity that the awarding authority has identified as a bona fide bidder.

**P05** This information shall be made available to each bona fide bidder in writing at least 30 days before bids for the service contract are due, whether by inclusion of the information in the request for bids or otherwise.

**P06** If the successor service contract is awarded to a new contractor, the existing contractor shall provide the names, addresses, dates of hire, wages, benefit levels, and job classifications of employees to the successor contractor.

**P07** The duties imposed by this subdivision shall be contained in all service contracts.

**P08** (2) A successor contractor or subcontractor who agrees to retain employees pursuant to subdivision (a) shall retain
employees who have been employed by the prior contractor or subcontractors, except for reasonable and substantiated cause.

**P09** That cause is limited to the particular employee’s performance or conduct while working under the prior contract or the employee’s failure of any controlled substances and alcohol test, physical examination, criminal background check required by law as a condition of employment, or other standard hiring qualification lawfully required by the successor contractor or subcontractor.

**P10** (3) The successor contractor or subcontractor shall make a written offer of employment to each employee to be retained pursuant to subdivision (a).

**P11** That offer shall state the time within which the employee must accept that offer, but in no case less than 10 days.

**P12** This section does not require the successor contractor or subcontractor to pay the same wages or offer the same benefits provided by the prior contractor or subcontractor.

**P13** (4) If, at any time, the successor contractor or subcontractor determines that fewer employees are required than were required under the prior contract or subcontract, the successor contractor or subcontractor shall retain qualified employees by seniority within the job classification.

**P14** In determining those employees who are qualified, the successor contractor or subcontractor may require an employee to possess any license that is required by law to operate the equipment that the employee will operate as an employee of the successor contractor or subcontractor.
-/

/-!
## Choices made where the text is open

- mayDeclineToRetain ignores bidderAgreesToRetain: P08 only binds a successor that agreed to retain, so the function assumes that is already true. Is that right?
- P09 "criminal background check required by law as a condition of employment": I read "required by law" as attaching only to the background check, and "lawfully required by the successor" only to other hiring qualifications. Confirm.
- Whether a cause is "reasonable and substantiated" is a court question; the header gives one yes/no field (causeSubstantiated), and I require it even for listed causes.
- P01 says retention "for a period of not less than 90 days"; the 90-day term is not modelled beyond the agree/not-agree flag.
- Header may be missing: whether the bidder is a qualifying bidder for the preference or whether the prior contractor's employees exist; not modelled.
- Whether mayDeclineToRetain should return 1 or 0 when the successor never agreed to retain (bidderAgreesToRetain = false): P08 only binds successors who agreed, so the duty does not arise, but the function is described only for successors that agreed.
- A cause of kind `none` marked as substantiated is contradictory; I tested `none` only with causeSubstantiated false.
-/

/-!
## Points a checker marked as unclear or missing

- P13-P14: if the successor decides fewer employees are needed, it retains qualified employees by seniority within the job classification. It may then decline to retain a junior employee who has no P09 cause, or one lacking a license required by law. The Case cannot express a reduction in force, seniority, or a license. mayDeclineToRetain returns 0 there, and the code says it does not cover P13.
- The P01 90-day duration, the P03-P07 information duties (including the 30-day writing deadline), and the P10-P11 written offer with at least 10 days to accept are not modelled.
-/

namespace CaliforniaLaw.LAB.S1072

/-- Ground a successor contractor relies on to decline retaining a prior employee (P08-P09). -/
inductive CauseKind where
  /-- No cause. -/
  | none
  /-- The employee's performance or conduct under the prior contract. -/
  | performanceOrConduct
  /-- Failure of a controlled substances/alcohol test, physical exam, legally required background check. -/
  | failedRequiredTest
  /-- Failure of another standard hiring qualification lawfully required by the successor. -/
  | failedHiringQualification
  /-- Any other reason, such as preference for own staff. -/
  | other
  deriving DecidableEq, Repr

/-- Facts for a service contract bid and the retention of a prior contractor's employee. -/
structure Case where
  /-- P01-P02: the bidder declared in its bid that it will retain the prior contractor's employees for at least 90 days. -/
  bidderAgreesToRetain : Bool := false
  /-- P08-P09: the reason the successor offers for not retaining a particular prior employee. -/
  cause : CauseKind := CauseKind.none
  /-- P08: the cause is reasonable and substantiated. -/
  causeSubstantiated : Bool := false
  deriving DecidableEq, Repr

/-- The bid preference in percent that the awarding authority must give this bidder (P02): 10 if it agrees to retain, else 0. Does not cover any other bid factor. -/
/- "An awarding authority letting a service contract out to bid shall give a 10-percent
   preference to any bidder who agrees to retain the employees of the prior contractor or
   subcontractor pursuant to subdivision (a)." -/
def bidPreferencePercent (c : Case) : Nat :=
  if c.bidderAgreesToRetain then 10 else 0

/-- Whether a successor that agreed to retain may decline to retain this particular prior employee (1 = may, 0 = may not) (P08-P09). The cause must be one of the listed kinds and be reasonable and substantiated. Does not cover seniority layoffs (P13). -/
/- "A successor contractor or subcontractor who agrees to retain employees pursuant to
   subdivision (a) shall retain employees who have been employed by the prior contractor or
   subcontractors, except for reasonable and substantiated cause. That cause is limited to the
   particular employee's performance or conduct while working under the prior contract or the
   employee's failure of any controlled substances and alcohol test, physical examination,
   criminal background check required by law ..., or other standard hiring qualification
   lawfully required by the successor ..."
   The duty applies only to a successor that agreed; one that did not agree may decline (1). -/
def mayDeclineToRetain (c : Case) : Nat :=
  if !c.bidderAgreesToRetain then 1
  else
    let listed :=
      match c.cause with
      | CauseKind.performanceOrConduct => true
      | CauseKind.failedRequiredTest => true
      | CauseKind.failedHiringQualification => true
      | CauseKind.none => false
      | CauseKind.other => false
    if listed && c.causeSubstantiated then 1 else 0

#guard bidPreferencePercent { bidderAgreesToRetain := true } == 10
#guard bidPreferencePercent { bidderAgreesToRetain := false } == 0
#guard mayDeclineToRetain ({ bidderAgreesToRetain := false } : Case) == 1
#guard mayDeclineToRetain ({ bidderAgreesToRetain := true } : Case) == 0
#guard mayDeclineToRetain ({ bidderAgreesToRetain := true, cause := CauseKind.performanceOrConduct, causeSubstantiated := true } : Case) == 1
#guard mayDeclineToRetain ({ bidderAgreesToRetain := true, cause := CauseKind.performanceOrConduct, causeSubstantiated := false } : Case) == 0
#guard mayDeclineToRetain ({ bidderAgreesToRetain := true, cause := CauseKind.failedRequiredTest, causeSubstantiated := true } : Case) == 1
#guard mayDeclineToRetain ({ bidderAgreesToRetain := true, cause := CauseKind.failedHiringQualification, causeSubstantiated := true } : Case) == 1
#guard mayDeclineToRetain ({ bidderAgreesToRetain := true, cause := CauseKind.other, causeSubstantiated := true } : Case) == 0
#guard mayDeclineToRetain ({ bidderAgreesToRetain := true, cause := CauseKind.none, causeSubstantiated := true } : Case) == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- bidder agrees to retain gets 10 percent (P01 P02): P02: 10-percent preference to a bidder who agrees to retain
#guard (bidPreferencePercent {bidderAgreesToRetain := true} == 10)

-- bidder does not agree gets no preference (P02): preference only for bidders who agree to retain
#guard (bidPreferencePercent {bidderAgreesToRetain := false} == 0)

-- preference unaffected by cause fields (P02): preference depends only on the agreement to retain
#guard (bidPreferencePercent {bidderAgreesToRetain := true, cause := CauseKind.other, causeSubstantiated := true} == 10)

-- substantiated performance or conduct cause (P08 P09): performance or conduct under the prior contract is a listed cause, and it is substantiated
#guard (mayDeclineToRetain {bidderAgreesToRetain := true, cause := CauseKind.performanceOrConduct, causeSubstantiated := true} == 1)

-- unsubstantiated performance cause (P08): cause must be reasonable and substantiated
#guard (mayDeclineToRetain {bidderAgreesToRetain := true, cause := CauseKind.performanceOrConduct, causeSubstantiated := false} == 0)

-- substantiated failed required test (P08 P09): failure of drug/alcohol test, physical, or legally required background check is listed
#guard (mayDeclineToRetain {bidderAgreesToRetain := true, cause := CauseKind.failedRequiredTest, causeSubstantiated := true} == 1)

-- unsubstantiated failed required test (P08 P09): listed kind but not substantiated
#guard (mayDeclineToRetain {bidderAgreesToRetain := true, cause := CauseKind.failedRequiredTest, causeSubstantiated := false} == 0)

-- substantiated failed hiring qualification (P08 P09): other standard hiring qualification lawfully required is listed
#guard (mayDeclineToRetain {bidderAgreesToRetain := true, cause := CauseKind.failedHiringQualification, causeSubstantiated := true} == 1)

-- unsubstantiated failed hiring qualification (P08 P09): not substantiated
#guard (mayDeclineToRetain {bidderAgreesToRetain := true, cause := CauseKind.failedHiringQualification, causeSubstantiated := false} == 0)

-- other reason even if substantiated (P09): cause is limited to the listed kinds
#guard (mayDeclineToRetain {bidderAgreesToRetain := true, cause := CauseKind.other, causeSubstantiated := true} == 0)

-- other reason not substantiated (P09): not a listed kind
#guard (mayDeclineToRetain {bidderAgreesToRetain := true, cause := CauseKind.other, causeSubstantiated := false} == 0)

-- no cause at all (P08): must retain except for cause
#guard (mayDeclineToRetain {bidderAgreesToRetain := true, cause := CauseKind.none, causeSubstantiated := false} == 0)

-- audit 1 case 0 (whole section): The duty to retain, and the limits on cause for not retaining, apply only to a successor that agreed to retain. A successor that did not agree has no duty, so it may decline to retain the employee.
#guard (mayDeclineToRetain ({ bidderAgreesToRetain := false } : Case) == 1)

end CaliforniaLaw.LAB.S1072
