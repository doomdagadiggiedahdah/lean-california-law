/-!
# Code of Civil Procedure § 431.50

Status: **passed**

## The law

Stats. 1971, Ch. 244. In force from between 1971-01-01 and 1973-01-01 (exact day not in files).

**P01** In an action to recover upon a contract of insurance wherein the defendant claims exemption from liability upon the ground that, although the proximate cause of the loss was a peril insured against, the loss was remotely caused by or would not have occurred but for a peril excepted in the contract of insurance, the defendant shall in his answer set forth and specify the peril which was the proximate cause of the loss, in what manner the peril excepted contributed to the loss or itself caused the peril insured against, and if he claims that the peril excepted caused the peril insured against, he shall in his answer set forth and specify upon what premises or at what place
the peril excepted caused the peril insured against.
-/

/-!
## Choices made where the text is open

- "in what manner the peril excepted contributed to the loss or itself caused the peril insured against": read as one requirement (specify the manner), satisfied by either description.
- "upon what premises or at what place": read as one requirement satisfied by stating either.
- Whether the answer is judged on its original or amended form is not stated; only the answer as given is checked.
-/

/-!
## Points a checker marked as unclear or missing

- the code returns true (complies) when the section does not apply. This is a reasonable convention for 'no requirement under this section'.
- the 'remotely caused by OR would not have occurred but for' alternatives are folded into claimsExemptionViaExceptedPeril.
-/

namespace CaliforniaLaw.CCP.S431_50

/-- Facts about an answer in an insurance action (CCP 431.50). -/
structure Case where
  /-- P01: the action is to recover upon a contract of insurance. -/
  insuranceContractAction : Bool := false
  /-- P01: the defendant claims exemption on the ground that the proximate cause of the loss was an insured peril but the loss was remotely caused by, or would not have occurred but for, an excepted peril. -/
  claimsExemptionViaExceptedPeril : Bool := false
  /-- P01: the answer sets forth and specifies the peril that was the proximate cause of the loss. -/
  answerSpecifiesProximatePeril : Bool := false
  /-- P01: the answer sets forth and specifies in what manner the excepted peril contributed to the loss or itself caused the insured peril. -/
  answerSpecifiesManner : Bool := false
  /-- P01: the defendant claims the excepted peril caused the insured peril. -/
  claimsExceptedCausedInsured : Bool := false
  /-- P01: the answer specifies upon what premises or at what place the excepted peril caused the insured peril. -/
  answerSpecifiesPlace : Bool := false
  deriving DecidableEq, Repr

/-- True if the answer meets the pleading requirements of this section (true also if the section's requirements do not apply). Does NOT cover other pleading rules or consequences of non-compliance. -/
/- P01: "In an action to recover upon a contract of insurance wherein the defendant claims exemption from liability upon the ground that, although the proximate cause of the loss was a peril insured against, the loss was remotely caused by or would not have occurred but for a peril excepted ..., the defendant shall in his answer set forth and specify the peril which was the proximate cause of the loss, in what manner the peril excepted contributed to the loss or itself caused the peril insured against, and if he claims that the peril excepted caused the peril insured against, he shall in his answer set forth and specify upon what premises or at what place the peril excepted caused the peril insured against." -/
def answerComplies (c : Case) : Bool :=
  if c.insuranceContractAction && c.claimsExemptionViaExceptedPeril then
    c.answerSpecifiesProximatePeril && c.answerSpecifiesManner
      && (!c.claimsExceptedCausedInsured || c.answerSpecifiesPlace)
  else true

-- Tests
#guard answerComplies {} = true
#guard answerComplies { insuranceContractAction := true } = true
#guard answerComplies { claimsExemptionViaExceptedPeril := true } = true
#guard answerComplies { insuranceContractAction := true, claimsExemptionViaExceptedPeril := true } = false
#guard answerComplies { insuranceContractAction := true, claimsExemptionViaExceptedPeril := true, answerSpecifiesProximatePeril := true } = false
#guard answerComplies { insuranceContractAction := true, claimsExemptionViaExceptedPeril := true, answerSpecifiesProximatePeril := true, answerSpecifiesManner := true } = true
#guard answerComplies { insuranceContractAction := true, claimsExemptionViaExceptedPeril := true, answerSpecifiesManner := true } = false
#guard answerComplies { insuranceContractAction := true, claimsExemptionViaExceptedPeril := true, answerSpecifiesProximatePeril := true, answerSpecifiesManner := true, claimsExceptedCausedInsured := true } = false
#guard answerComplies { insuranceContractAction := true, claimsExemptionViaExceptedPeril := true, answerSpecifiesProximatePeril := true, answerSpecifiesManner := true, claimsExceptedCausedInsured := true, answerSpecifiesPlace := true } = true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- nothing applies (P01): section does not apply
#guard (answerComplies ({} : Case) == true)

-- insurance action, no exemption claim (P01): no excepted-peril defense
#guard (answerComplies ({ insuranceContractAction := true } : Case) == true)

-- exemption claim outside insurance action (P01): not an insurance contract action
#guard (answerComplies ({ claimsExemptionViaExceptedPeril := true } : Case) == true)

-- applies, nothing specified (P01): must specify peril and manner
#guard (answerComplies ({ insuranceContractAction := true, claimsExemptionViaExceptedPeril := true } : Case) == false)

-- proximate peril and manner (P01): both required items
#guard (answerComplies ({ insuranceContractAction := true, claimsExemptionViaExceptedPeril := true, answerSpecifiesProximatePeril := true, answerSpecifiesManner := true } : Case) == true)

-- proximate peril only (P01): manner missing
#guard (answerComplies ({ insuranceContractAction := true, claimsExemptionViaExceptedPeril := true, answerSpecifiesProximatePeril := true } : Case) == false)

-- manner only (P01): proximate peril missing
#guard (answerComplies ({ insuranceContractAction := true, claimsExemptionViaExceptedPeril := true, answerSpecifiesManner := true } : Case) == false)

-- claims excepted caused insured, no place (P01): must specify premises or place
#guard (answerComplies ({ insuranceContractAction := true, claimsExemptionViaExceptedPeril := true, answerSpecifiesProximatePeril := true, answerSpecifiesManner := true, claimsExceptedCausedInsured := true } : Case) == false)

-- claims excepted caused insured, place given (P01): all requirements met
#guard (answerComplies ({ insuranceContractAction := true, claimsExemptionViaExceptedPeril := true, answerSpecifiesProximatePeril := true, answerSpecifiesManner := true, claimsExceptedCausedInsured := true, answerSpecifiesPlace := true } : Case) == true)

-- place given without causation claim (P01): place extra, harmless
#guard (answerComplies ({ insuranceContractAction := true, claimsExemptionViaExceptedPeril := true, answerSpecifiesProximatePeril := true, answerSpecifiesManner := true, answerSpecifiesPlace := true } : Case) == true)

-- causation claim, place and manner, no proximate (P01): proximate peril missing
#guard (answerComplies ({ insuranceContractAction := true, claimsExemptionViaExceptedPeril := true, answerSpecifiesManner := true, claimsExceptedCausedInsured := true, answerSpecifiesPlace := true } : Case) == false)

-- causation claim, place and proximate, no manner (P01): manner missing
#guard (answerComplies ({ insuranceContractAction := true, claimsExemptionViaExceptedPeril := true, answerSpecifiesProximatePeril := true, claimsExceptedCausedInsured := true, answerSpecifiesPlace := true } : Case) == false)

-- insurance action, causation claim, no exemption claim (P01): no excepted-peril exemption claimed
#guard (answerComplies ({ insuranceContractAction := true, claimsExceptedCausedInsured := true } : Case) == true)

end CaliforniaLaw.CCP.S431_50
