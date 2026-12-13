/-!
# Civil Code § 1951.4

Status: **passed**

## The law

Stats. 1991, Ch. 67, Sec. 1 (SB 256, 1991-92 session). In force from 1992-01-01.

**P01** (a) The remedy described in this section is available only if the lease provides for this remedy.

**P02** In addition to any other type of provision used in a lease to provide for the remedy described in this section, a provision in the lease in substantially the following form satisfies this subdivision:
“The lessor has the remedy described in California Civil Code Section 1951.4 (lessor may continue lease in effect after lessee’s breach and abandonment and recover rent as it becomes due, if lessee has right to sublet or assign, subject only to
reasonable limitations).”

**P03** (b) Even though a lessee of real property has breached the lease and abandoned the property, the lease continues in effect for so long as the lessor does not terminate the lessee’s right to possession, and the lessor may enforce all the lessor’s rights and remedies under the lease, including the right to recover the rent as it becomes due under the lease, if any of the following conditions is satisfied:

**P04** (1) The lease permits the lessee, or does not prohibit or otherwise restrict the right of the lessee, to sublet the property, assign the lessee’s interest in the lease, or both.

**P05** (2) The lease permits the lessee to sublet the property, assign the lessee’s interest in the lease, or both, subject to express standards or conditions, provided the standards and conditions are reasonable at the
time the lease is executed and the lessor does not require compliance with any standard or condition that has become unreasonable at the time the lessee seeks to sublet or assign.

**P06** For purposes of this paragraph, an express standard or condition is presumed to be reasonable; this presumption is a presumption affecting the burden of proof.

**P07** (3) The lease permits the lessee to sublet the property, assign the lessee’s interest in the lease, or both, with the consent of the lessor, and the lease provides that the consent shall not be unreasonably withheld or the lease includes a standard implied by law that consent shall not be unreasonably withheld.

**P08** (c) For the purposes of subdivision (b), the following do not constitute a termination of the lessee’s right to possession:

**P09** (1) Acts of maintenance or preservation or
efforts to relet the property.

**P10** (2) The appointment of a receiver upon initiative of the lessor to protect the lessor’s interest under the lease.

**P11** (3) Withholding consent to a subletting or assignment, or terminating a subletting or assignment, if the withholding or termination does not violate the rights of the lessee specified in subdivision (b).
-/

/-!
## Choices made where the text is open

- Is a lease provision "substantially" in the quoted form (P02)? Decided by a court; the model just reads leaseProvidesRemedy.
- Were express standards reasonable at execution, or have they become unreasonable (P05)? Left to a court; the model reads the input fields. The presumption of reasonableness (P06) is the default value only.
- The text says the lease continues "for so long as" the lessor does not terminate possession; the model treats this as a yes/no check on lessorTerminatedPossession at the time asked.
- Whether the result should be 1 or 0 when the lessee has not breached and abandoned (breachedAndAbandoned = false): the lease continues in effect anyway, but the section's remedy only addresses the breach-and-abandonment case.
-/

/-!
## Points a checker marked as unclear or missing

- P11 only protects withholding/terminating a sublet that does not violate the lessee's (b) rights. If it does violate them, the section does not say that this is automatically a termination of possession. The code leaves that to the caller through lessorTerminatedPossession, which is a fair reading.
- P02 says any provision works, with the quoted text as one safe form. Collapsing P01/P02 into one Bool, leaseProvidesRemedy, is fair.
- The output covers whether the lease continues and the lessor may recover rent as it becomes due. Under P03 the lessor may also enforce all other rights and remedies under the lease. The code says it does not model those, which is a scope choice and not an error.
-/

namespace CaliforniaLaw.CIV.S1951_4

/-- What the lease says about subletting or assigning (P04, P05, P07). -/
inductive SubletTerms where
  /-- The lease permits sublet/assignment, or does not prohibit or restrict it (P04). -/
  | freelyPermitted
  /-- Permitted subject to express standards or conditions (P05). -/
  | expressStandards
  /-- Permitted with the lessor's consent (P07). -/
  | consentRequired
  /-- Prohibited or otherwise restricted in some other way. -/
  | prohibitedOrRestricted
  deriving DecidableEq, Repr

/-- Facts about a lease of real property after the lessee breached and abandoned it (CIV 1951.4). -/
structure Case where
  /-- True if the lease provides for this remedy, for example by the quoted provision (P01, P02). -/
  leaseProvidesRemedy : Bool := false
  /-- True if the lessee has breached the lease and abandoned the property (P03). -/
  breachedAndAbandoned : Bool := true
  /-- What the lease says about sublet/assignment (P04, P05, P07). -/
  subletTerms : SubletTerms := SubletTerms.prohibitedOrRestricted
  /-- For expressStandards: true if the standards and conditions were reasonable when the lease was executed. They are presumed reasonable, so this is true unless shown otherwise (P05, P06). -/
  standardsReasonableAtExecution : Bool := true
  /-- For expressStandards: true if the lessor requires compliance with a standard or condition that has become unreasonable when the lessee seeks to sublet or assign (P05). -/
  lessorRequiresUnreasonableStandard : Bool := false
  /-- For consentRequired: true if the lease says consent shall not be unreasonably withheld, or includes the implied-by-law standard that it shall not be (P07). -/
  consentNotUnreasonablyWithheld : Bool := false
  /-- True if the lessor has terminated the lessee's right to possession. Acts in subdivision (c) (maintenance, preservation, efforts to relet, a receiver appointed at lessor's initiative, withholding consent or terminating a sublet or assignment without violating the lessee's rights) do NOT count as termination, so this is false for them (P03, P08-P11). -/
  lessorTerminatedPossession : Bool := false
  deriving DecidableEq, Repr

/-- Whether the lease continues in effect so the lessor may recover rent as it becomes due: 1 yes, 0 no. It does NOT cover the amount of rent or other remedies. -/
/-
  P01: "The remedy described in this section is available only if the lease provides for this remedy."
  P03: "Even though a lessee of real property has breached the lease and abandoned the property, the
  lease continues in effect for so long as the lessor does not terminate the lessee's right to
  possession ... if any of the following conditions is satisfied:"
  P04: "(1) The lease permits the lessee, or does not prohibit or otherwise restrict the right of the
  lessee, to sublet the property, assign the lessee's interest in the lease, or both."
  P05: "(2) ... subject to express standards or conditions, provided the standards and conditions are
  reasonable at the time the lease is executed and the lessor does not require compliance with any
  standard or condition that has become unreasonable at the time the lessee seeks to sublet or assign."
  P07: "(3) ... with the consent of the lessor, and the lease provides that the consent shall not be
  unreasonably withheld or the lease includes a standard implied by law ..."
  The three conditions are alternatives ("any of the following"); the remedy clause (P01) and the
  non-termination (P03) are required in addition.
-/
def leaseContinues (c : Case) : Nat :=
  let sublet : Bool :=
    (match c.subletTerms with
      | SubletTerms.freelyPermitted => true
      | SubletTerms.expressStandards =>
          c.standardsReasonableAtExecution && !c.lessorRequiresUnreasonableStandard
      | SubletTerms.consentRequired => c.consentNotUnreasonablyWithheld
      | SubletTerms.prohibitedOrRestricted => false)
  if c.leaseProvidesRemedy && c.breachedAndAbandoned && !c.lessorTerminatedPossession && sublet
  then 1 else 0

-- Tests
#guard leaseContinues { leaseProvidesRemedy := true, subletTerms := SubletTerms.freelyPermitted } = 1
#guard leaseContinues { subletTerms := SubletTerms.freelyPermitted } = 0
#guard leaseContinues { leaseProvidesRemedy := true } = 0
#guard leaseContinues { leaseProvidesRemedy := true, subletTerms := SubletTerms.freelyPermitted, lessorTerminatedPossession := true } = 0
#guard leaseContinues { leaseProvidesRemedy := true, subletTerms := SubletTerms.freelyPermitted, breachedAndAbandoned := false } = 0
#guard leaseContinues { leaseProvidesRemedy := true, subletTerms := SubletTerms.expressStandards } = 1
#guard leaseContinues { leaseProvidesRemedy := true, subletTerms := SubletTerms.expressStandards, standardsReasonableAtExecution := false } = 0
#guard leaseContinues { leaseProvidesRemedy := true, subletTerms := SubletTerms.expressStandards, lessorRequiresUnreasonableStandard := true } = 0
#guard leaseContinues { leaseProvidesRemedy := true, subletTerms := SubletTerms.consentRequired } = 0
#guard leaseContinues { leaseProvidesRemedy := true, subletTerms := SubletTerms.consentRequired, consentNotUnreasonablyWithheld := true } = 1

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- freely permitted, remedy in lease (P01 P03 P04): lease provides remedy and condition (1) met
#guard (leaseContinues {leaseProvidesRemedy := true, subletTerms := SubletTerms.freelyPermitted} == 1)

-- freely permitted, remedy not in lease (P01 P04): remedy available only if lease provides for it
#guard (leaseContinues {leaseProvidesRemedy := false, subletTerms := SubletTerms.freelyPermitted} == 0)

-- prohibited, remedy in lease (P03 P04): no condition of (b) satisfied
#guard (leaseContinues {leaseProvidesRemedy := true, subletTerms := SubletTerms.prohibitedOrRestricted} == 0)

-- prohibited, no remedy (P01 P03): both fail
#guard (leaseContinues {leaseProvidesRemedy := false, subletTerms := SubletTerms.prohibitedOrRestricted} == 0)

-- express standards reasonable, not enforcing unreasonable (P05 P06): condition (2) met
#guard (leaseContinues {leaseProvidesRemedy := true, subletTerms := SubletTerms.expressStandards, standardsReasonableAtExecution := true, lessorRequiresUnreasonableStandard := false} == 1)

-- express standards unreasonable at execution (P05): proviso of (2) fails
#guard (leaseContinues {leaseProvidesRemedy := true, subletTerms := SubletTerms.expressStandards, standardsReasonableAtExecution := false} == 0)

-- express standards, lessor requires now-unreasonable standard (P05): proviso of (2) fails
#guard (leaseContinues {leaseProvidesRemedy := true, subletTerms := SubletTerms.expressStandards, lessorRequiresUnreasonableStandard := true} == 0)

-- express standards, both proviso failures (P05): proviso of (2) fails
#guard (leaseContinues {leaseProvidesRemedy := true, subletTerms := SubletTerms.expressStandards, standardsReasonableAtExecution := false, lessorRequiresUnreasonableStandard := true} == 0)

-- express standards fine but no remedy in lease (P01 P05): P01 requires lease provision
#guard (leaseContinues {leaseProvidesRemedy := false, subletTerms := SubletTerms.expressStandards} == 0)

-- consent, not unreasonably withheld (P07): condition (3) met
#guard (leaseContinues {leaseProvidesRemedy := true, subletTerms := SubletTerms.consentRequired, consentNotUnreasonablyWithheld := true} == 1)

-- consent without reasonableness standard (P07): condition (3) not met, consent requirement is a restriction so (1) not met
#guard (leaseContinues {leaseProvidesRemedy := true, subletTerms := SubletTerms.consentRequired, consentNotUnreasonablyWithheld := false} == 0)

-- consent standard, no remedy in lease (P01 P07): P01
#guard (leaseContinues {leaseProvidesRemedy := false, subletTerms := SubletTerms.consentRequired, consentNotUnreasonablyWithheld := true} == 0)

-- lessor terminated possession, freely permitted (P03): continues only so long as lessor does not terminate
#guard (leaseContinues {leaseProvidesRemedy := true, subletTerms := SubletTerms.freelyPermitted, lessorTerminatedPossession := true} == 0)

-- lessor terminated possession, consent standard (P03 P07): termination ends it
#guard (leaseContinues {leaseProvidesRemedy := true, subletTerms := SubletTerms.consentRequired, consentNotUnreasonablyWithheld := true, lessorTerminatedPossession := true} == 0)

-- lessor terminated possession, express standards (P03 P05): termination ends it
#guard (leaseContinues {leaseProvidesRemedy := true, subletTerms := SubletTerms.expressStandards, lessorTerminatedPossession := true} == 0)

-- express-standards fields irrelevant for freely permitted (P04): condition (1) met regardless
#guard (leaseContinues {leaseProvidesRemedy := true, subletTerms := SubletTerms.freelyPermitted, standardsReasonableAtExecution := false, lessorRequiresUnreasonableStandard := true} == 1)

-- consent flag does not rescue prohibition (P04 P07): lease does not permit with consent
#guard (leaseContinues {leaseProvidesRemedy := true, subletTerms := SubletTerms.prohibitedOrRestricted, consentNotUnreasonablyWithheld := true} == 0)

-- defaults (P01): lease does not provide remedy by default
#guard (leaseContinues {} == 0)

end CaliforniaLaw.CIV.S1951_4
