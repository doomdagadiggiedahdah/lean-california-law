/-!
# Civil Code § 1914

Status: **passed**

## The law

Amended by Code Amendments 1873-74, Ch. 612.. In force from between 0001-01-01 and 1990-01-01 (exact day not in files).

**P01** Section Nineteen Hundred and Fourteen.

**P02** Whenever a loan of money is made, it is presumed to be made upon interest, unless it is otherwise expressly stipulated at the time in writing.
-/

/-!
## Choices made where the text is open

- "otherwise expressly stipulated at the time in writing": I read "expressly", "at the time" and "in writing" as three separate requirements that must all hold (plainest reading). A court could read "in writing" as satisfied by a later written confirmation of an oral term; not modelled.
- The header has no fact for whether the stipulation was made "at the time" of a loan that was later renewed or extended; I assumed the header's flag already covers this.
- A stipulation made in writing at the time but whose meaning is only implied from the written terms (not stated outright): the section requires "expressly", so it is treated here as not meeting the exception (included as a case). Whether a writing can ever be "implied" is a fine point; the header's flags make it decidable.
- Non-money loans: the section says nothing about them. The `false` answer comes from the header's definition ("false = ... not a loan of money"), not from the section itself.
- A written stipulation made shortly before or after the loan (e.g. in a separate document the same day): whether that counts as "at the time" is not settled by the words; left out.
-/

/-!
## Points a checker marked as unclear or missing

- P02 does not say what happens when the transaction is not a loan of money. The code returns false ('not presumed'). That is a fair reading because the presumption is only triggered by a loan of money, but the section itself does not decide this case.
- 'at the time' is read as 'at the time the loan was made'. That is the natural reading of 'Whenever a loan of money is made ... at the time'.
- 'Otherwise' is modelled as one Bool meaning 'stipulated NOT upon interest'. It cannot express a written stipulation that only partly departs from interest, for example interest-free for a period. P02 does not address that case either.
-/

namespace CaliforniaLaw.CIV.S1914

/-- Facts about one transaction under CIV 1914 (P02). -/
structure Case where
  /-- P02: the transaction is a loan of money (not a loan of other things, and not a gift). -/
  isLoanOfMoney : Bool := true
  /-- P02: the parties stipulated (agreed) that the loan is NOT made upon interest
      ("otherwise" than the presumption). False if nothing was said or the agreement
      only concerned something else. -/
  hasStipulationOtherwise : Bool := false
  /-- P02: that stipulation was express (stated outright, not merely implied from conduct
      or circumstances). Only matters if `hasStipulationOtherwise` is true. -/
  stipulationExpress : Bool := false
  /-- P02: that stipulation was made at the time the loan was made (not later).
      Only matters if `hasStipulationOtherwise` is true. -/
  stipulationAtTimeOfLoan : Bool := false
  /-- P02: that stipulation was made in writing (not only orally).
      Only matters if `hasStipulationOtherwise` is true. -/
  stipulationInWriting : Bool := false
  deriving DecidableEq, Repr

/-- Whether, under CIV 1914, the loan is presumed to be made upon interest:
    true = the presumption applies; false = it does not (not a loan of money, or
    it was otherwise expressly stipulated at the time in writing).
    It does NOT cover the interest rate, the amount of interest, or whether the
    presumption can be rebutted in any other way. -/
-- P02: "Whenever a loan of money is made, it is presumed to be made upon interest,
-- unless it is otherwise expressly stipulated at the time in writing."
-- "unless" attaches to the presumption; the exception needs ALL of: a stipulation
-- otherwise, express, at the time of the loan, in writing. If any is missing,
-- the presumption stands. Not a loan of money: the presumption does not apply.
def interestPresumed (c : Case) : Bool :=
  c.isLoanOfMoney &&
    !(c.hasStipulationOtherwise && c.stipulationExpress &&
      c.stipulationAtTimeOfLoan && c.stipulationInWriting)

-- Tests
#guard interestPresumed {} = true
#guard interestPresumed { isLoanOfMoney := false } = false
#guard interestPresumed { hasStipulationOtherwise := true, stipulationExpress := true, stipulationAtTimeOfLoan := true, stipulationInWriting := true } = false
#guard interestPresumed { hasStipulationOtherwise := true, stipulationExpress := false, stipulationAtTimeOfLoan := true, stipulationInWriting := true } = true
#guard interestPresumed { hasStipulationOtherwise := true, stipulationExpress := true, stipulationAtTimeOfLoan := false, stipulationInWriting := true } = true
#guard interestPresumed { hasStipulationOtherwise := true, stipulationExpress := true, stipulationAtTimeOfLoan := true, stipulationInWriting := false } = true
#guard interestPresumed { hasStipulationOtherwise := false, stipulationExpress := true, stipulationAtTimeOfLoan := true, stipulationInWriting := true } = true
#guard interestPresumed { isLoanOfMoney := false, hasStipulationOtherwise := true, stipulationExpress := true, stipulationAtTimeOfLoan := true, stipulationInWriting := true } = false
#guard interestPresumed { hasStipulationOtherwise := true } = true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- plain money loan, nothing said (P02): loan of money is presumed made upon interest
#guard (interestPresumed {} == true)

-- money loan, full exception met (P02): otherwise expressly stipulated at the time in writing
#guard (interestPresumed {hasStipulationOtherwise := true, stipulationExpress := true, stipulationAtTimeOfLoan := true, stipulationInWriting := true} == false)

-- stipulation express, at time, but oral (P02): exception needs writing
#guard (interestPresumed {hasStipulationOtherwise := true, stipulationExpress := true, stipulationAtTimeOfLoan := true, stipulationInWriting := false} == true)

-- stipulation express, in writing, but made later (P02): exception needs stipulation at the time
#guard (interestPresumed {hasStipulationOtherwise := true, stipulationExpress := true, stipulationAtTimeOfLoan := false, stipulationInWriting := true} == true)

-- stipulation at time, in writing, but only implied (P02): exception needs an express stipulation
#guard (interestPresumed {hasStipulationOtherwise := true, stipulationExpress := false, stipulationAtTimeOfLoan := true, stipulationInWriting := true} == true)

-- implied, oral, later (P02): none of express, at the time, in writing
#guard (interestPresumed {hasStipulationOtherwise := true} == true)

-- oral and later, but express (P02): missing time and writing
#guard (interestPresumed {hasStipulationOtherwise := true, stipulationExpress := true} == true)

-- written only (P02): missing express and at the time
#guard (interestPresumed {hasStipulationOtherwise := true, stipulationInWriting := true} == true)

-- at time only (P02): missing express and writing
#guard (interestPresumed {hasStipulationOtherwise := true, stipulationAtTimeOfLoan := true} == true)

-- flags set but no stipulation otherwise (P02): no stipulation that the loan is not upon interest, so presumption stands
#guard (interestPresumed {hasStipulationOtherwise := false, stipulationExpress := true, stipulationAtTimeOfLoan := true, stipulationInWriting := true} == true)

-- not a loan of money, nothing said (P02): presumption only arises when a loan of money is made
#guard (interestPresumed {isLoanOfMoney := false} == false)

-- not a loan of money, full stipulation (P02): not a loan of money, so no presumption
#guard (interestPresumed {isLoanOfMoney := false, hasStipulationOtherwise := true, stipulationExpress := true, stipulationAtTimeOfLoan := true, stipulationInWriting := true} == false)

-- not a loan of money, oral stipulation (P02): not a loan of money, so no presumption regardless of stipulation
#guard (interestPresumed {isLoanOfMoney := false, hasStipulationOtherwise := true, stipulationExpress := true, stipulationAtTimeOfLoan := true} == false)

-- explicit money loan, full exception, structure literal (P02): all exception conditions met
#guard (interestPresumed ({isLoanOfMoney := true, hasStipulationOtherwise := true, stipulationExpress := true, stipulationAtTimeOfLoan := true, stipulationInWriting := true} : Case) == false)

end CaliforniaLaw.CIV.S1914
