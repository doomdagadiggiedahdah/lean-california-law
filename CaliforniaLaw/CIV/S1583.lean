/-!
# Civil Code § 1583

Status: **passed**

## The law

Enacted 1872.. In force from between 1872-01-01 and 1874-01-01 (exact day not in files).

**P01** Consent is deemed to be fully communicated between the parties as soon as the party accepting a proposal has put his acceptance in the course of transmission to the proposer, in conformity to the last section.
-/

/-!
## Choices made where the text is open

- "in conformity to the last section" is read as conformity to Section 1582 (as the header says). Whether "the last section" is 1582 in the code's numbering is for a person to confirm.
- The rule says consent is deemed communicated only when both transmission and conformity hold; the text does not say what happens to a non-conforming acceptance under this section (the function returns false, i.e. not deemed communicated).
- Acceptance that did not conform to Section 1582 (or was not counted as put in transmission) but actually reached the proposer: the section only says when consent is deemed communicated by dispatch; it does not say whether actual receipt counts.
-/

/-!
## Points a checker marked as unclear or missing

- the code returns false when the acceptance was not dispatched or does not conform. The section only says when consent IS deemed communicated. Treating false as 'not deemed communicated under this section' is fair.
-/

namespace CaliforniaLaw.CIV.S1583

/-- Facts about the acceptance of a proposal (P01). -/
structure Case where
  /-- The accepting party has put the acceptance in the course of transmission to the proposer (e.g. dispatched it). -/
  acceptancePutInTransmission : Bool := false
  /-- The acceptance was transmitted in conformity with Section 1582 (any conditions the proposal prescribed, or otherwise a reasonable and usual mode). -/
  conformsToSection1582 : Bool := false
  /-- The acceptance has actually reached the proposer. Not required by this section. -/
  reachedProposer : Bool := false
  deriving DecidableEq, Repr

/-- Whether consent is deemed fully communicated between the parties (true = yes). Does NOT cover other contract requirements. -/
-- "Consent is deemed to be fully communicated between the parties as soon as the party
-- accepting a proposal has put his acceptance in the course of transmission to the proposer,
-- in conformity to the last section."
-- Receipt by the proposer is not required.
def consentCommunicated (c : Case) : Bool :=
  c.acceptancePutInTransmission && c.conformsToSection1582

#guard consentCommunicated { acceptancePutInTransmission := true, conformsToSection1582 := true } = true
#guard consentCommunicated { acceptancePutInTransmission := true, conformsToSection1582 := true, reachedProposer := true } = true
#guard consentCommunicated { acceptancePutInTransmission := true, conformsToSection1582 := false } = false
#guard consentCommunicated { acceptancePutInTransmission := false, conformsToSection1582 := true } = false
#guard consentCommunicated { reachedProposer := true } = false
#guard consentCommunicated {} = false
#guard consentCommunicated { acceptancePutInTransmission := true, conformsToSection1582 := false, reachedProposer := true } = false
#guard consentCommunicated { acceptancePutInTransmission := false, conformsToSection1582 := true, reachedProposer := true } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- dispatched in conformity (P01): acceptance in course of transmission in conformity with the last section
#guard (consentCommunicated {acceptancePutInTransmission := true, conformsToSection1582 := true} == true)

-- dispatched in conformity, not yet received (P01): communicated as soon as put in transmission; receipt not needed
#guard (consentCommunicated {acceptancePutInTransmission := true, conformsToSection1582 := true, reachedProposer := false} == true)

-- dispatched in conformity and received (P01): conditions met; receipt does no harm
#guard (consentCommunicated {acceptancePutInTransmission := true, conformsToSection1582 := true, reachedProposer := true} == true)

-- not dispatched, conforming mode, not received (P01): acceptance not yet put in course of transmission
#guard (consentCommunicated {acceptancePutInTransmission := false, conformsToSection1582 := true, reachedProposer := false} == false)

-- dispatched but not in conformity, not received (P01): dispatch must be in conformity to the last section
#guard (consentCommunicated {acceptancePutInTransmission := true, conformsToSection1582 := false, reachedProposer := false} == false)

-- nothing done (P01): no transmission
#guard (consentCommunicated {} == false)

-- only conformity flag, explicit false others (P01): conforming mode chosen but nothing yet put in transmission
#guard (consentCommunicated {conformsToSection1582 := true} == false)

-- only transmission flag (P01): transmission not in conformity to section 1582
#guard (consentCommunicated {acceptancePutInTransmission := true} == false)

-- neither, not received, explicit (P01): no qualifying transmission
#guard (consentCommunicated {acceptancePutInTransmission := false, conformsToSection1582 := false, reachedProposer := false} == false)

-- receipt irrelevant: same result either way when conforming dispatch (P01): communication is complete on dispatch, receipt adds nothing
#guard (consentCommunicated {acceptancePutInTransmission := true, conformsToSection1582 := true, reachedProposer := false} == consentCommunicated {acceptancePutInTransmission := true, conformsToSection1582 := true, reachedProposer := true})

-- lost in transit after conforming dispatch (P01): deemed communicated as soon as put in course of transmission
#guard (decide (consentCommunicated {acceptancePutInTransmission := true, conformsToSection1582 := true, reachedProposer := false} = true))

-- not dispatched, nonconforming (P01): no transmission at all
#guard (decide (consentCommunicated {acceptancePutInTransmission := false, conformsToSection1582 := false} = false))

end CaliforniaLaw.CIV.S1583
