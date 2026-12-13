/-!
# Civil Code § 3337

Status: **passed**

## The law

Enacted 1872.. In force from between 1872-01-01 and 1874-01-01 (exact day not in files).

**P01** The presumption declared by the last section cannot be repelled, in favor of one whose possession was wrongful from the beginning, by his subsequent application of the property to the benefit of the owner, without his consent.
-/

/-!
## Choices made where the text is open

- "without his consent": "his" could mean the possessor or the owner. Read as the owner (as the header says). Please confirm.
- When the bar's conditions are not met, the function returns true ("can repel") although this section by itself does not say the presumption is rebutted; it only does not bar it.
- Cases where the property was not applied to the owner's benefit at all (appliedToOwnersBenefit = false): the section says nothing about whether an application that never happened "can repel" the presumption.
-/

/-!
## Points a checker marked as unclear or missing

- 'without his consent' is read as the owner's consent; 'his' could grammatically refer to the possessor, but the owner reading is the natural one.
- the content of the presumption in the preceding section is not in the file; the code only answers whether this section bars repelling it by application.
-/

namespace CaliforniaLaw.CIV.S3337

/-- Facts about a presumption (declared in the preceding section, not in this one) in favor of a possessor of property. -/
structure Case where
  /-- The possessor's possession was wrongful from the beginning (P01). -/
  wrongfulFromBeginning : Bool := false
  /-- After taking possession, the possessor applied the property to the benefit of the owner (P01). -/
  appliedToOwnersBenefit : Bool := false
  /-- The owner consented to that application of the property (P01: the bar applies to application "without his consent"). -/
  ownerConsented : Bool := false
  deriving DecidableEq, Repr

/-- Whether the possessor's later application of the property to the owner's benefit CAN repel (rebut) the presumption
in the possessor's favor. `true` means it can repel it; `false` means it cannot (P01).
Does NOT cover what the presumption itself is, or whether it can be repelled by other means. -/
-- "The presumption declared by the last section cannot be repelled, in favor of one whose possession was wrongful
-- from the beginning, by his subsequent application of the property to the benefit of the owner, without his consent."
-- Reading: the bar applies only when possession was wrongful from the start, the property was applied to the
-- owner's benefit, and the owner did not consent. Otherwise this section does not bar repelling (true).
-- "without his consent" is read as the owner's consent (the header says so).
def canRepelByApplication (c : Case) : Bool :=
  !(c.wrongfulFromBeginning && c.appliedToOwnersBenefit && !c.ownerConsented)

#guard canRepelByApplication { wrongfulFromBeginning := true, appliedToOwnersBenefit := true } == false
#guard canRepelByApplication { wrongfulFromBeginning := true, appliedToOwnersBenefit := true, ownerConsented := true } == true
#guard canRepelByApplication { appliedToOwnersBenefit := true } == true
#guard canRepelByApplication { wrongfulFromBeginning := true } == true
#guard canRepelByApplication {} == true
#guard canRepelByApplication { appliedToOwnersBenefit := true, ownerConsented := true } == true
#guard canRepelByApplication { wrongfulFromBeginning := true, ownerConsented := true } == true
#guard canRepelByApplication { wrongfulFromBeginning := true, appliedToOwnersBenefit := true, ownerConsented := false } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- wrongful, applied, no consent (P01): cannot be repelled
#guard (canRepelByApplication { wrongfulFromBeginning := true, appliedToOwnersBenefit := true, ownerConsented := false } == false)

-- wrongful, applied, with consent (P01): bar is only for application without consent
#guard (canRepelByApplication { wrongfulFromBeginning := true, appliedToOwnersBenefit := true, ownerConsented := true } == true)

-- not wrongful from start, applied, no consent (P01): bar is only for possession wrongful from the beginning
#guard (canRepelByApplication { wrongfulFromBeginning := false, appliedToOwnersBenefit := true, ownerConsented := false } == true)

-- not wrongful from start, applied, with consent (P01): neither bar condition
#guard (canRepelByApplication { wrongfulFromBeginning := false, appliedToOwnersBenefit := true, ownerConsented := true } == true)

-- barred case negated (P01): consent defaults false; cannot repel
#guard (!(canRepelByApplication { wrongfulFromBeginning := true, appliedToOwnersBenefit := true }))

-- barred case via decide (P01): cannot be repelled
#guard (decide (canRepelByApplication { wrongfulFromBeginning := true, appliedToOwnersBenefit := true, ownerConsented := false } = false))

-- consent default case with consent true (P01): owner consent takes it outside the bar
#guard (canRepelByApplication { wrongfulFromBeginning := true, appliedToOwnersBenefit := true, ownerConsented := true })

-- lawful start default consent (P01): not wrongful from the beginning
#guard (canRepelByApplication { appliedToOwnersBenefit := true })

-- consent vs no consent differ when wrongful (P01): consent decides the outcome
#guard (canRepelByApplication { wrongfulFromBeginning := true, appliedToOwnersBenefit := true, ownerConsented := true } != canRepelByApplication { wrongfulFromBeginning := true, appliedToOwnersBenefit := true, ownerConsented := false })

-- wrongful vs lawful differ without consent (P01): wrongful start decides the outcome
#guard (canRepelByApplication { wrongfulFromBeginning := false, appliedToOwnersBenefit := true } != canRepelByApplication { wrongfulFromBeginning := true, appliedToOwnersBenefit := true })

-- lawful start, consent, via decide (P01): neither bar condition
#guard (decide (canRepelByApplication { wrongfulFromBeginning := false, appliedToOwnersBenefit := true, ownerConsented := true } = true))

-- barred case equals false (P01): cannot be repelled
#guard ((canRepelByApplication { wrongfulFromBeginning := true, appliedToOwnersBenefit := true, ownerConsented := false } == true) == false)

end CaliforniaLaw.CIV.S3337
