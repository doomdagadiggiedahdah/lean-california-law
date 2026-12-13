/-!
# Civil Code § 1633.9

Status: **passed**

## The law

Stats. 1999, Ch. 428, Sec. 1 (SB 820, 1999-00 session). In force from 2000-01-01.

**P01** (a) An electronic record or electronic signature is attributable to a person if it was the act of the person.

**P02** The act of the person may be shown in any manner, including a showing of the efficacy of any security procedure applied to determine the person to which the electronic record or electronic signature was attributable.

**P03** (b) The effect of an electronic record or electronic signature attributed to a person under subdivision (a) is determined from the context and surrounding
circumstances at the time of its creation, execution, or adoption, including the parties’ agreement, if any, and otherwise as provided by law.
-/

/-!
## Choices made where the text is open

- P01 says attributable "if" it was the act of the person; I read this as also "only if" (no other route to attribution). A person should confirm.
- P03: the legal effect of an attributed record is a matter of context and circumstances for a court; not modelled.
-/

/-!
## Points a checker marked as unclear or missing

- P01 is phrased 'if' (sufficient condition); the code treats it as 'if and only if', returning false when the record was not the person's act. The section names no other basis for attribution, so this is a fair reading.
- P03 (effect determined from context, circumstances, and the parties' agreement) is not modelled; the code states it does not cover effect.
-/

namespace CaliforniaLaw.CIV.S1633_9

/-- Facts about an electronic record or signature (CIV 1633.9). -/
structure Case where
  /-- P01, P02: the electronic record or electronic signature was the act of the person, shown in any manner (including the efficacy of a security procedure). -/
  wasActOfPerson : Bool := false
  deriving DecidableEq, Repr

/-- Whether the electronic record or signature is attributable to the person (P01). Does NOT cover its legal effect, which depends on context, circumstances and the parties' agreement (P03). -/
/- P01: "An electronic record or electronic signature is attributable to a person if it was
   the act of the person."
   P02: "The act of the person may be shown in any manner" - proof is not restricted, so the
   single fact wasActOfPerson already covers it. -/
def isAttributable (c : Case) : Bool :=
  c.wasActOfPerson

#guard isAttributable { wasActOfPerson := true } == true
#guard isAttributable { wasActOfPerson := false } == false
#guard isAttributable {} == false
#guard (isAttributable { wasActOfPerson := true } && !isAttributable {}) == true
#guard isAttributable { wasActOfPerson := true } != isAttributable { wasActOfPerson := false }
#guard (isAttributable { wasActOfPerson := false }) == false
#guard (isAttributable { wasActOfPerson := true }) == true
#guard (!isAttributable {}) == true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- act of person (P01): attributable if it was the act of the person
#guard (isAttributable {wasActOfPerson := true} == true)

-- not act of person (P01): not shown to be the person's act
#guard (isAttributable {wasActOfPerson := false} == false)

-- default not attributable (P01): default is not the person's act
#guard (isAttributable {} == false)

-- act shown via security procedure (P01 P02): act may be shown in any manner including security procedure
#guard (decide (isAttributable {wasActOfPerson := true} = true))

-- no act shown, decide form (P01): no act of person
#guard (decide (isAttributable {wasActOfPerson := false} = false))

-- negation of no act (P01): default not attributable
#guard ((!(isAttributable {})) == true)

-- act gives attribution regardless of effect (P01 P03): effect under P03 does not change attribution
#guard (isAttributable {wasActOfPerson := true} != false)

-- differs between act and no act (P01): attribution turns on the act
#guard (isAttributable {wasActOfPerson := true} != isAttributable {wasActOfPerson := false})

-- equals act fact (true) (P01): act of person
#guard (isAttributable {wasActOfPerson := true} == (true : Bool))

-- equals act fact (false) (P01): no act
#guard (isAttributable {wasActOfPerson := false} == (false : Bool))

-- act shown any manner, and-form (P01 P02): attributable
#guard ((isAttributable {wasActOfPerson := true} && true) == true)

-- no act, or-form (P01): not attributable
#guard ((isAttributable {} || false) == false)

end CaliforniaLaw.CIV.S1633_9
