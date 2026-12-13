/-!
# Business and Professions Code § 16600.1

Status: **passed**

## The law

Stats. 2023, Ch. 828, Sec. 2 (AB 1076, 2023-24 session). In force from 2024-01-01.

**P01** (a) It shall be unlawful to include a noncompete clause in an employment contract, or to require an employee to enter a noncompete agreement, that does not satisfy an exception in this chapter.

**P02** (b) (1) For current employees, and for former employees who were employed after January 1, 2022, whose contracts include a noncompete clause, or who were required to enter a noncompete agreement, that does not satisfy an exception to this chapter, the employer shall, by February 14, 2024, notify the employee that the noncompete clause or noncompete agreement is void.

**P03** (2) Notice made under this
subdivision shall be in the form of a written individualized communication to the employee or former employee, and shall be delivered to the last known address and the email address of the employee or former employee.

**P04** (c) A violation of this section constitutes an act of unfair competition within the meaning of Chapter 5 (commencing with Section 17200).
-/

/-!
## Choices made where the text is open

- P03 says the notice goes to "the last known address and the email address". I read "and" as both being required, not either one.
- "By February 14, 2024" is read as including February 14 itself.
-/

/-!
## Points a checker marked as unclear or missing

- P04 (violation is unfair competition) is not modelled. It is a consequence and does not change any answer the model gives.
-/

namespace CaliforniaLaw.BPC.S16600_1

/-- The employee's employment status relative to the notice rule (P02). -/
inductive EmployeeStatus where
  /-- A current employee (P02). -/
  | current
  /-- A former employee who was employed after January 1, 2022 (P02). -/
  | formerEmployedAfter2022
  /-- Any other former employee (not covered by the notice duty). -/
  | otherFormer
  deriving DecidableEq, Repr

/-- One employee's contract and the employer's notice (BPC 16600.1). -/
structure Case where
  /-- The employment contract includes a noncompete clause, or the employee was required to enter a noncompete agreement (P01, P02). -/
  hasNoncompete : Bool := false
  /-- That noncompete clause or agreement satisfies an exception in the chapter (Chapter 1 of Division 7, BPC 16600 et seq.) (P01, P02). Decided elsewhere; one yes/no. -/
  satisfiesException : Bool := false
  /-- The employee's status (P02). -/
  status : EmployeeStatus := EmployeeStatus.current
  /-- The employer sent a notice that the noncompete is void (P02). -/
  noticeSent : Bool := false
  /-- The notice was delivered on or before February 14, 2024 (P02). -/
  noticeByFeb14_2024 : Bool := false
  /-- The notice was a written, individualized communication to the employee or former employee (P03). -/
  noticeWrittenIndividualized : Bool := false
  /-- The notice was delivered to the last known (postal) address (P03). -/
  noticeToLastKnownAddress : Bool := false
  /-- The notice was delivered to the email address of the employee or former employee (P03). -/
  noticeToEmail : Bool := false
  deriving DecidableEq, Repr

/-- True if including the noncompete clause, or requiring the noncompete agreement, is unlawful: there is a noncompete that does not satisfy an exception (P01). Does NOT cover the unfair competition consequences (P04). -/
/-
"It shall be unlawful to include a noncompete clause in an employment contract, or to require an
employee to enter a noncompete agreement, that does not satisfy an exception in this chapter."
-/
def noncompeteUnlawful (c : Case) : Bool :=
  c.hasNoncompete && !c.satisfiesException

/-- True if the employer was required to notify the employee that the noncompete is void: the employee is current or a former employee employed after January 1, 2022, and the noncompete does not satisfy an exception (P02). -/
/-
"For current employees, and for former employees who were employed after January 1, 2022, whose
contracts include a noncompete clause, or who were required to enter a noncompete agreement, that
does not satisfy an exception to this chapter, the employer shall, by February 14, 2024, notify the
employee that the noncompete clause or noncompete agreement is void."
-/
def noticeRequired (c : Case) : Bool :=
  noncompeteUnlawful c &&
  (match c.status with
   | EmployeeStatus.current => true
   | EmployeeStatus.formerEmployedAfter2022 => true
   | EmployeeStatus.otherFormer => false)

/-- True if a notice was required and the employer met the notice duty: sent by February 14, 2024, as a written individualized communication delivered to both the last known address and the email address (P02, P03). False if no notice was required or the notice was deficient. -/
/-
"Notice made under this subdivision shall be in the form of a written individualized communication
to the employee or former employee, and shall be delivered to the last known address and the email
address of the employee or former employee."
"and" is read as both addresses being required.
-/
def noticeDutyMet (c : Case) : Bool :=
  noticeRequired c && c.noticeSent && c.noticeByFeb14_2024 &&
  c.noticeWrittenIndividualized && c.noticeToLastKnownAddress && c.noticeToEmail

def goodNotice : Case :=
  { hasNoncompete := true, noticeSent := true, noticeByFeb14_2024 := true,
    noticeWrittenIndividualized := true, noticeToLastKnownAddress := true,
    noticeToEmail := true }

#guard noncompeteUnlawful { hasNoncompete := true } = true
#guard noncompeteUnlawful { hasNoncompete := true, satisfiesException := true } = false
#guard noncompeteUnlawful {} = false
#guard noticeRequired { hasNoncompete := true } = true
#guard noticeRequired { hasNoncompete := true, status := EmployeeStatus.formerEmployedAfter2022 } = true
#guard noticeRequired { hasNoncompete := true, status := EmployeeStatus.otherFormer } = false
#guard noticeRequired { hasNoncompete := true, satisfiesException := true } = false
#guard noticeRequired {} = false
#guard noticeDutyMet goodNotice = true
#guard noticeDutyMet { goodNotice with noticeToEmail := false } = false
#guard noticeDutyMet { goodNotice with noticeToLastKnownAddress := false } = false
#guard noticeDutyMet { goodNotice with noticeByFeb14_2024 := false } = false
#guard noticeDutyMet { goodNotice with noticeWrittenIndividualized := false } = false
#guard noticeDutyMet { goodNotice with noticeSent := false } = false
#guard noticeDutyMet { goodNotice with satisfiesException := true } = false
#guard noticeDutyMet { goodNotice with status := EmployeeStatus.otherFormer } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- noncompete without exception unlawful (P01): no exception
#guard (noncompeteUnlawful {hasNoncompete := true} == true)

-- noncompete with exception lawful (P01): exception satisfied
#guard (noncompeteUnlawful {hasNoncompete := true, satisfiesException := true} == false)

-- no noncompete (P01): nothing to be unlawful
#guard (noncompeteUnlawful {} == false)

-- unlawful also for other former (P01): P01 not limited by status
#guard (noncompeteUnlawful {hasNoncompete := true, status := EmployeeStatus.otherFormer} == true)

-- notice required current (P02): current employee
#guard (noticeRequired {hasNoncompete := true, status := EmployeeStatus.current} == true)

-- notice required former after 2022 (P02): former employed after 1/1/2022
#guard (noticeRequired {hasNoncompete := true, status := EmployeeStatus.formerEmployedAfter2022} == true)

-- no notice other former (P02): not covered
#guard (noticeRequired {hasNoncompete := true, status := EmployeeStatus.otherFormer} == false)

-- no notice when exception (P02): exception satisfied
#guard (noticeRequired {hasNoncompete := true, satisfiesException := true} == false)

-- no notice without noncompete (P02): no clause
#guard (noticeRequired {} == false)

-- full compliant notice (P02 P03): all elements
#guard (noticeDutyMet {hasNoncompete := true, noticeSent := true, noticeByFeb14_2024 := true, noticeWrittenIndividualized := true, noticeToLastKnownAddress := true, noticeToEmail := true} == true)

-- late notice (P02): after deadline
#guard (noticeDutyMet {hasNoncompete := true, noticeSent := true, noticeByFeb14_2024 := false, noticeWrittenIndividualized := true, noticeToLastKnownAddress := true, noticeToEmail := true} == false)

-- email only (P03): needs both address and email
#guard (noticeDutyMet {hasNoncompete := true, noticeSent := true, noticeByFeb14_2024 := true, noticeWrittenIndividualized := true, noticeToLastKnownAddress := false, noticeToEmail := true} == false)

-- address only (P03): needs both
#guard (noticeDutyMet {hasNoncompete := true, noticeSent := true, noticeByFeb14_2024 := true, noticeWrittenIndividualized := true, noticeToLastKnownAddress := true, noticeToEmail := false} == false)

-- not individualized (P03): must be written individualized
#guard (noticeDutyMet {hasNoncompete := true, noticeSent := true, noticeByFeb14_2024 := true, noticeWrittenIndividualized := false, noticeToLastKnownAddress := true, noticeToEmail := true} == false)

-- not sent (P02): no notice
#guard (noticeDutyMet {hasNoncompete := true, noticeSent := false} == false)

-- notice not required so not met (P02): doc: false if not required
#guard (noticeDutyMet {hasNoncompete := true, satisfiesException := true, noticeSent := true, noticeByFeb14_2024 := true, noticeWrittenIndividualized := true, noticeToLastKnownAddress := true, noticeToEmail := true} == false)

-- former after 2022 compliant (P02 P03): covered and complete
#guard (noticeDutyMet {hasNoncompete := true, status := EmployeeStatus.formerEmployedAfter2022, noticeSent := true, noticeByFeb14_2024 := true, noticeWrittenIndividualized := true, noticeToLastKnownAddress := true, noticeToEmail := true} == true)

end CaliforniaLaw.BPC.S16600_1
