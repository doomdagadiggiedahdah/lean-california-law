/-!
# Labor Code § 1044

Status: **passed**

## The law

Stats. 1991, Ch. 339, Sec. 2 (SB 647, 1991-92 session). In force from 1992-01-01.

**P01** An employee who reveals a problem of illiteracy and who satisfactorily performs his or her work shall not be subject to termination of employment because of the disclosure of illiteracy.
-/

/-!
## Choices made where the text is open

- "Satisfactorily performs" is given as a fact; whether it is judged at the time of termination is not stated.
- "Because of the disclosure" (causation, e.g. mixed motives) is left to a court; it is one input fact.
-/

/-!
## Points a checker marked as unclear or missing

- P01 does not say what happens when an employee is fired for mixed motives (partly the disclosure). The code reduces causation to one Bool, which is a fair reading.
-/

namespace CaliforniaLaw.LAB.S1044

/-- Facts about firing an employee who disclosed illiteracy (Lab. Code 1044). -/
structure Case where
  /-- The employee revealed a problem of illiteracy (P01). -/
  revealedIlliteracy : Bool := false
  /-- The employee satisfactorily performs his or her work (P01). -/
  performsSatisfactorily : Bool := false
  /-- The termination of employment is because of the disclosure of illiteracy (P01). -/
  terminationBecauseOfDisclosure : Bool := false
  deriving DecidableEq, Repr

/-- Whether the termination is prohibited by this section (P01): true when the employee revealed illiteracy, performs satisfactorily, and is terminated because of the disclosure. Does NOT cover remedies or other reasons for termination. -/
-- P01: "An employee who reveals a problem of illiteracy and who satisfactorily performs his or her work shall not be subject to termination of employment because of the disclosure of illiteracy."
-- Reading: "and" joins the two employee conditions; all three facts are needed.
def terminationProhibited (c : Case) : Bool :=
  c.revealedIlliteracy && c.performsSatisfactorily && c.terminationBecauseOfDisclosure

#guard terminationProhibited { revealedIlliteracy := true, performsSatisfactorily := true, terminationBecauseOfDisclosure := true } == true
#guard terminationProhibited { revealedIlliteracy := false, performsSatisfactorily := true, terminationBecauseOfDisclosure := true } == false
#guard terminationProhibited { revealedIlliteracy := true, performsSatisfactorily := false, terminationBecauseOfDisclosure := true } == false
#guard terminationProhibited { revealedIlliteracy := true, performsSatisfactorily := true, terminationBecauseOfDisclosure := false } == false
#guard terminationProhibited {} == false
#guard terminationProhibited { revealedIlliteracy := true } == false
#guard terminationProhibited { performsSatisfactorily := true, terminationBecauseOfDisclosure := true } == false
#guard terminationProhibited { revealedIlliteracy := true, terminationBecauseOfDisclosure := true } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- all three conditions (P01): shall not be terminated because of disclosure
#guard (terminationProhibited {revealedIlliteracy := true, performsSatisfactorily := true, terminationBecauseOfDisclosure := true} == true)

-- did not reveal (P01): protection is for employees who reveal illiteracy
#guard (terminationProhibited {revealedIlliteracy := false, performsSatisfactorily := true, terminationBecauseOfDisclosure := true} == false)

-- unsatisfactory work (P01): protection requires satisfactory performance
#guard (terminationProhibited {revealedIlliteracy := true, performsSatisfactorily := false, terminationBecauseOfDisclosure := true} == false)

-- fired for another reason (P01): only termination because of disclosure
#guard (terminationProhibited {revealedIlliteracy := true, performsSatisfactorily := true, terminationBecauseOfDisclosure := false} == false)

-- revealed only (P01): two conditions missing
#guard (terminationProhibited {revealedIlliteracy := true, performsSatisfactorily := false, terminationBecauseOfDisclosure := false} == false)

-- satisfactory only (P01): two conditions missing
#guard (terminationProhibited {revealedIlliteracy := false, performsSatisfactorily := true, terminationBecauseOfDisclosure := false} == false)

-- because of disclosure only (P01): two conditions missing
#guard (terminationProhibited {revealedIlliteracy := false, performsSatisfactorily := false, terminationBecauseOfDisclosure := true} == false)

-- none (P01): no condition met
#guard (terminationProhibited {revealedIlliteracy := false, performsSatisfactorily := false, terminationBecauseOfDisclosure := false} == false)

-- all defaults (P01): defaults are all false
#guard (terminationProhibited {} == false)

-- all three, decide form (P01): same as first case
#guard (decide (terminationProhibited {revealedIlliteracy := true, performsSatisfactorily := true, terminationBecauseOfDisclosure := true} = true))

-- performance flips the result (P01): satisfactory performance is required
#guard ((terminationProhibited {revealedIlliteracy := true, performsSatisfactorily := true, terminationBecauseOfDisclosure := true} == true) && (terminationProhibited {revealedIlliteracy := true, performsSatisfactorily := false, terminationBecauseOfDisclosure := true} == false))

-- cause flips the result (P01): termination must be because of disclosure
#guard ((terminationProhibited {revealedIlliteracy := true, performsSatisfactorily := true, terminationBecauseOfDisclosure := true} == true) && (terminationProhibited {revealedIlliteracy := true, performsSatisfactorily := true} == false))

end CaliforniaLaw.LAB.S1044
