/-!
# Civil Code § 1948

Status: **passed**

## The law

Enacted 1872.. In force from between 1872-01-01 and 1874-01-01 (exact day not in files).

**P01** The attornment of a tenant to a stranger is void, unless it is made with the consent of the landlord, or in consequence of a judgment of a Court of competent jurisdiction.
-/

/-!
## Choices made where the text is open

- "Unless it is made with the consent of the landlord, or in consequence of a judgment" is read as: either one alone saves the attornment. Confirm.
- Whether consent must come before or after the attornment is not stated; the rule only uses a yes/no.
- Whether a court has "competent jurisdiction" is a court question; taken as given in the fact.
- Attornment to someone who is not a stranger (attornedToStranger = false): the section only declares attornment to a stranger void and says nothing about other attornments, so whether the function should return false is not spelled out.
-/

namespace CaliforniaLaw.CIV.S1948

/-- Facts for CIV 1948 (P01): attornment of a tenant to a stranger. -/
structure Case where
  /-- The tenant attorned to a stranger, i.e. someone who is not the landlord (P01). -/
  attornedToStranger : Bool := true
  /-- The landlord consented to the attornment (P01). -/
  landlordConsented : Bool := false
  /-- The attornment was made in consequence of a judgment of a court of competent jurisdiction (P01). -/
  madeByCourtJudgment : Bool := false
  deriving DecidableEq, Repr

/-- True if the attornment is void (P01). Does NOT cover other effects of attornment or of a void one. -/
-- "The attornment of a tenant to a stranger is void, unless it is made with the consent of the
-- landlord, or in consequence of a judgment of a Court of competent jurisdiction."
-- "unless" covers both alternatives: void only if neither consent nor judgment.
def attornmentIsVoid (c : Case) : Bool :=
  c.attornedToStranger && !(c.landlordConsented || c.madeByCourtJudgment)

#guard attornmentIsVoid {} = true
#guard attornmentIsVoid { landlordConsented := true } = false
#guard attornmentIsVoid { madeByCourtJudgment := true } = false
#guard attornmentIsVoid { landlordConsented := true, madeByCourtJudgment := true } = false
#guard attornmentIsVoid { attornedToStranger := false } = false
#guard attornmentIsVoid { attornedToStranger := false, landlordConsented := true } = false
#guard attornmentIsVoid { attornedToStranger := true, landlordConsented := false, madeByCourtJudgment := false } = true
#guard attornmentIsVoid { attornedToStranger := false, madeByCourtJudgment := true } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- stranger, no consent, no judgment (P01): attornment to stranger is void unless an exception applies
#guard (attornmentIsVoid {} == true)

-- stranger, explicit, no exceptions (P01): void
#guard (attornmentIsVoid {attornedToStranger := true, landlordConsented := false, madeByCourtJudgment := false} == true)

-- stranger, landlord consented (P01): made with consent of landlord
#guard (attornmentIsVoid {landlordConsented := true} == false)

-- stranger, court judgment (P01): in consequence of a judgment
#guard (attornmentIsVoid {madeByCourtJudgment := true} == false)

-- stranger, consent and judgment (P01): either exception suffices
#guard (attornmentIsVoid {landlordConsented := true, madeByCourtJudgment := true} == false)

-- stranger explicit, consent (P01): consent exception
#guard (attornmentIsVoid {attornedToStranger := true, landlordConsented := true, madeByCourtJudgment := false} == false)

-- stranger explicit, judgment (P01): judgment exception
#guard (attornmentIsVoid {attornedToStranger := true, landlordConsented := false, madeByCourtJudgment := true} == false)

-- stranger explicit, both exceptions (P01): exceptions
#guard (attornmentIsVoid {attornedToStranger := true, landlordConsented := true, madeByCourtJudgment := true} == false)

-- stranger, consent, Bool via decide (P01): consent exception
#guard (decide (attornmentIsVoid {landlordConsented := true} = false))

-- stranger, no exceptions, via decide (P01): void
#guard (decide (attornmentIsVoid {attornedToStranger := true} = true))

-- stranger, judgment only, explicit consent false (P01): judgment exception
#guard (attornmentIsVoid {landlordConsented := false, madeByCourtJudgment := true} == false)

-- stranger, consent only, explicit judgment false (P01): consent exception
#guard (attornmentIsVoid {landlordConsented := true, madeByCourtJudgment := false} == false)

end CaliforniaLaw.CIV.S1948
