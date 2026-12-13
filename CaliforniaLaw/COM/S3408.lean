/-!
# Commercial Code § 3408

Status: **passed**

## The law

Stats. 1992, Ch. 914, Sec. 6 (SB 833, 1991-92 session). In force from 1993-01-01.

**P01** A check or other draft does not of itself operate as an assignment of funds in the hands of the drawee available for its payment, and the drawee is not liable on the instrument until the drawee accepts it.
-/

/-!
## Choices made where the text is open

- "Not liable ... until the drawee accepts it" only bars liability before acceptance; it does not itself say the drawee is liable after. I read it as liable on the instrument once accepted.
- For an instrument that is not a check or draft the section does not apply; I return false for both functions.
- The section says nothing about instruments that are not checks or drafts (isCheckOrDraft = false); neither function's result is forced there.
-/

/-!
## Points a checker marked as unclear or missing

- P01 makes acceptance a necessary condition ('not liable ... until'). The code treats acceptance as sufficient for liability on the instrument, which is the plain implication.
-/

namespace CaliforniaLaw.COM.S3408

/-- Facts about a check or draft (Commercial Code 3408). -/
structure Case where
  /-- (P01) The instrument is a check or other draft. -/
  isCheckOrDraft : Bool := true
  /-- (P01) The drawee has accepted the instrument. -/
  accepted : Bool := false
  deriving DecidableEq, Repr

/-- Whether the drawee is liable on the instrument. Does NOT cover liability on other grounds outside this section. -/
-- P01: "the drawee is not liable on the instrument until the drawee accepts it."
-- Plainest reading: for a check or draft, liable on the instrument exactly when accepted.
-- For something that is not a check or draft this section says nothing, so false here.
def draweeLiableOnInstrument (c : Case) : Bool :=
  c.isCheckOrDraft && c.accepted

/-- Whether the instrument by itself operates as an assignment of funds in the drawee's hands. -/
-- P01: "A check or other draft does not of itself operate as an assignment of funds in the hands
-- of the drawee available for its payment". Never, by itself.
def operatesAsAssignment (c : Case) : Bool :=
  c.isCheckOrDraft && false

#guard draweeLiableOnInstrument { accepted := true } = true
#guard draweeLiableOnInstrument { accepted := false } = false
#guard draweeLiableOnInstrument {} = false
#guard draweeLiableOnInstrument { isCheckOrDraft := false, accepted := true } = false
#guard operatesAsAssignment {} = false
#guard operatesAsAssignment { accepted := true } = false
#guard operatesAsAssignment { isCheckOrDraft := false } = false
#guard operatesAsAssignment { isCheckOrDraft := true, accepted := false } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- check not accepted, drawee not liable (P01): drawee not liable until it accepts
#guard (draweeLiableOnInstrument {isCheckOrDraft := true, accepted := false} == false)

-- check accepted, drawee liable (P01): liability begins on acceptance
#guard (draweeLiableOnInstrument {isCheckOrDraft := true, accepted := true} == true)

-- check not accepted, no assignment (P01): a check does not of itself operate as an assignment
#guard (operatesAsAssignment {isCheckOrDraft := true, accepted := false} == false)

-- check accepted, still no assignment of itself (P01): the instrument of itself never operates as an assignment
#guard (operatesAsAssignment {isCheckOrDraft := true, accepted := true} == false)

-- default case liability (P01): default check, not accepted
#guard (draweeLiableOnInstrument {} == false)

-- default case assignment (P01): default check
#guard (operatesAsAssignment {} == false)

-- accepted with default kind (P01): default is a check; accepted
#guard (draweeLiableOnInstrument {accepted := true} == true)

-- accepted: liable but no assignment (P01): acceptance creates liability but not assignment
#guard (draweeLiableOnInstrument {accepted := true} && !operatesAsAssignment {accepted := true})

-- acceptance changes liability (P01): acceptance is the dividing line
#guard (draweeLiableOnInstrument {accepted := true} != draweeLiableOnInstrument {accepted := false})

-- acceptance does not change assignment (P01): both false
#guard (operatesAsAssignment {accepted := true} == operatesAsAssignment {accepted := false})

-- unaccepted: neither liable nor assignment (P01): drawee has no obligation on the instrument
#guard (!draweeLiableOnInstrument {accepted := false} && !operatesAsAssignment {accepted := false})

-- other draft not accepted (P01): drafts treated same as checks
#guard (draweeLiableOnInstrument {isCheckOrDraft := true} == false)

end CaliforniaLaw.COM.S3408
