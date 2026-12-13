/-!
# Labor Code § 1043

Status: **passed**

## The law

Stats. 1991, Ch. 339, Sec. 2 (SB 647, 1991-92 session). In force from 1992-01-01.

**P01** Nothing in this chapter shall be construed to require an employer to provide time off with pay for an employee to enroll and participate in an adult literacy education program.
-/

/-!
## Choices made where the text is open

- For time off not for a literacy program, this section says nothing. The Bool signature forces an answer; I return true (as the header implies), but that does not mean this section requires pay. A person should decide whether "not decided" should be shown differently.
- Time off not for an adult literacy program: the section says nothing about whether paid time off is required, so the result for forLiteracyProgram := false is not forced.
-/

/-!
## Points a checker marked as unclear or missing

- For purposes other than adult literacy, paidTimeOffRequired returns true, although the section says nothing about whether paid time off is required for them. This is a placeholder convention ('this section decides nothing'), not a finding the words contradict. Users must not read true as 'paid leave is required'.
- The section only negates a requirement under 'this chapter'. Unpaid time off, voluntary payment and duties under other laws cannot be expressed.
-/

namespace CaliforniaLaw.LAB.S1043

/-- Facts about time off for adult literacy education (Lab. Code 1043). -/
structure Case where
  /-- The time off requested is for an employee to enroll and participate in an adult literacy education program (P01). -/
  forLiteracyProgram : Bool := false
  deriving DecidableEq, Repr

/-- Whether, under this chapter, the employer is required to provide time off WITH PAY for that purpose (P01): false when it is for a literacy program. Does NOT cover unpaid leave or duties under other laws. -/
-- P01: "Nothing in this chapter shall be construed to require an employer to provide time off with pay for an employee to enroll and participate in an adult literacy education program."
-- Reading: false for literacy program; otherwise this section decides nothing, shown as true (see the open points above).
def paidTimeOffRequired (c : Case) : Bool :=
  !c.forLiteracyProgram

#guard paidTimeOffRequired { forLiteracyProgram := true } == false
#guard paidTimeOffRequired { forLiteracyProgram := false } == true
#guard paidTimeOffRequired {} == true
#guard (paidTimeOffRequired { forLiteracyProgram := true } || false) == false
#guard !(paidTimeOffRequired { forLiteracyProgram := true }) == true
#guard paidTimeOffRequired { forLiteracyProgram := false } != false
#guard paidTimeOffRequired { forLiteracyProgram := true } != true
#guard (paidTimeOffRequired {} && !paidTimeOffRequired { forLiteracyProgram := true }) == true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- literacy program (P01): chapter does not require paid time off for literacy program
#guard (paidTimeOffRequired {forLiteracyProgram := true} == false)

-- literacy program, negated (P01): same rule
#guard (!paidTimeOffRequired {forLiteracyProgram := true})

-- literacy program, decide (P01): same rule
#guard (decide (paidTimeOffRequired {forLiteracyProgram := true} = false))

-- literacy program, not true (P01): same rule
#guard (paidTimeOffRequired {forLiteracyProgram := true} != true)

-- literacy program in a list (P01): same rule
#guard (([{forLiteracyProgram := true}] : List Case).all (fun c => !paidTimeOffRequired c))

-- literacy program via named case (P01): same rule
#guard ((let c : Case := {forLiteracyProgram := true}; paidTimeOffRequired c == false))

-- literacy program, and-check (P01): same rule
#guard ((paidTimeOffRequired {forLiteracyProgram := true} && true) == false)

-- literacy program, or-check (P01): same rule
#guard ((paidTimeOffRequired {forLiteracyProgram := true} || false) == false)

-- literacy program, anonymous constructor (P01): same rule
#guard (paidTimeOffRequired (⟨true⟩ : Case) == false)

-- literacy program, any (P01): same rule
#guard (([{forLiteracyProgram := true}] : List Case).any paidTimeOffRequired == false)

-- literacy program, decide not (P01): same rule
#guard (decide (paidTimeOffRequired {forLiteracyProgram := true} ≠ true))

-- literacy program, ite (P01): same rule
#guard ((if paidTimeOffRequired {forLiteracyProgram := true} then false else true))

end CaliforniaLaw.LAB.S1043
