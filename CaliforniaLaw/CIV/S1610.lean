/-!
# Civil Code § 1610

Status: **passed**

## The law

Enacted 1872.. In force from between 1872-01-01 and 1874-01-01 (exact day not in files).

**P01** When a consideration is executory, it is not indispensable that the contract should specify its amount or the means of ascertaining it.

**P02** It may be left to the decision of a third person, or regulated by any specified standard.
-/

/-!
## Choices made where the text is open

- P02 ("It may be left to the decision of a third person, or regulated by any specified standard") is read as applying only to executory consideration, and as not adding any condition. Should non-executory consideration left to a third person or standard also get 1?
- Should the result for executory consideration require that the amount be fixed in one of the P02 ways (third person, standard) when neither amount nor means is specified? Plainest reading used: no.
- Non-executory consideration where the amount or means is specified, left to a third person, or regulated by a standard: the section only speaks to executory consideration (and P02's "it" refers back to that), but whether the result is 0 ("section does not so provide") or 1 (nothing is missing) is not forced.
-/

namespace CaliforniaLaw.CIV.S1610

/-- Facts about a contract's consideration term (Civil Code 1610). -/
structure Case where
  /-- The consideration is executory (P01). -/
  isExecutory : Bool := false
  /-- The contract specifies the amount of consideration (P01). -/
  amountSpecified : Bool := false
  /-- The contract specifies the means of ascertaining the amount (P01). -/
  meansSpecified : Bool := false
  /-- The amount is left to the decision of a third person (P02). -/
  leftToThirdPerson : Bool := false
  /-- The amount is regulated by a specified standard (P02). -/
  regulatedByStandard : Bool := false
  deriving DecidableEq, Repr

/-- Whether the contract can be treated as not defective merely for failing to specify the
amount of consideration or means of ascertaining it (1 = yes, 0 = this section does not so provide).
Does NOT cover other validity requirements. -/
/- "When a consideration is executory, it is not indispensable that the contract should specify
its amount or the means of ascertaining it. It may be left to the decision of a third person,
or regulated by any specified standard."
Plainest reading: whenever the consideration is executory the result is 1, whether or not the
amount or means is specified, and whether or not it is left to a third person or a standard
(P02 only illustrates acceptable ways). Not executory: this section does not so provide (0). -/
def amountTermNotRequired (c : Case) : Nat :=
  if c.isExecutory then 1 else 0

#guard amountTermNotRequired { isExecutory := true } = 1
#guard amountTermNotRequired { isExecutory := false } = 0
#guard amountTermNotRequired {} = 0
#guard amountTermNotRequired { isExecutory := true, amountSpecified := true } = 1
#guard amountTermNotRequired { isExecutory := true, meansSpecified := true } = 1
#guard amountTermNotRequired { isExecutory := true, leftToThirdPerson := true } = 1
#guard amountTermNotRequired { isExecutory := true, regulatedByStandard := true } = 1
#guard amountTermNotRequired { isExecutory := false, leftToThirdPerson := true, regulatedByStandard := true, amountSpecified := true } = 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- executory, nothing specified (P01): executory consideration need not specify amount or means
#guard (amountTermNotRequired ({isExecutory := true} : Case) == 1)

-- executory, amount specified (P01): executory; specification not indispensable
#guard (amountTermNotRequired ({isExecutory := true, amountSpecified := true} : Case) == 1)

-- executory, means specified (P01): executory
#guard (amountTermNotRequired ({isExecutory := true, meansSpecified := true} : Case) == 1)

-- executory, left to third person (P01 P02): may be left to a third person
#guard (amountTermNotRequired ({isExecutory := true, leftToThirdPerson := true} : Case) == 1)

-- executory, specified standard (P01 P02): may be regulated by a specified standard
#guard (amountTermNotRequired ({isExecutory := true, regulatedByStandard := true} : Case) == 1)

-- executory, third person and standard (P01 P02): executory
#guard (amountTermNotRequired ({isExecutory := true, leftToThirdPerson := true, regulatedByStandard := true} : Case) == 1)

-- executory, all flags (P01 P02): executory
#guard (amountTermNotRequired ({isExecutory := true, amountSpecified := true, meansSpecified := true, leftToThirdPerson := true, regulatedByStandard := true} : Case) == 1)

-- executory, amount and means (P01): executory
#guard (amountTermNotRequired ({isExecutory := true, amountSpecified := true, meansSpecified := true} : Case) == 1)

-- not executory, nothing specified (P01): section only provides for executory consideration
#guard (amountTermNotRequired ({} : Case) == 0)

-- not executory, nothing, decide (P01): section does not so provide for non-executory
#guard (decide (amountTermNotRequired ({isExecutory := false} : Case) = 0))

-- executory nothing is not 0 (P01): executory
#guard (amountTermNotRequired ({isExecutory := true} : Case) != 0)

-- executory, means and standard (P01 P02): executory
#guard (amountTermNotRequired ({isExecutory := true, meansSpecified := true, regulatedByStandard := true} : Case) == 1)

end CaliforniaLaw.CIV.S1610
