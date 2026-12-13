/-!
# Labor Code § 1308.6

Status: **passed**

## The law

Stats. 1988, Ch. 96, Sec. 9. In force from between 1988-01-01 and 1990-01-01 (exact day not in files).

**P01** No consent shall be given at any time unless the officer giving it is satisfied that all of the following conditions are met:

**P02** (a) The environment in which the performance, concert, or entertainment is to be produced is proper for the minor.

**P03** (b) The conditions of employment are not detrimental to the health of the minor.

**P04** (c) The minor’s education will not be neglected or hampered by his or her participation in the performance, concert, or entertainment.

**P05** The Labor Commissioner may require the authority charged with the issuance of age and schooling certificates to make the necessary investigation into the conditions covered by this section.
-/

/-!
## Choices made where the text is open

- P01: The three conditions are necessary ("No consent ... unless"). Whether other sections add more conditions is not known here, so "may be given" is read as all three met.
- P05: Whether the Labor Commissioner required an investigation is not modelled.
-/

namespace CaliforniaLaw.LAB.S1308_6

/-- Facts about whether an officer may give consent for a minor's performance (LAB 1308.6). -/
structure Case where
  /-- True if the officer is satisfied the environment in which the performance, concert or entertainment is to be produced is proper for the minor (P02). -/
  environmentProper : Bool := false
  /-- True if the officer is satisfied the conditions of employment are not detrimental to the minor's health (P03). -/
  conditionsNotDetrimentalToHealth : Bool := false
  /-- True if the officer is satisfied the minor's education will not be neglected or hampered (P04). -/
  educationNotHampered : Bool := false
  deriving DecidableEq, Repr

/-- True if consent may be given (P01-P04): all three conditions are satisfied. Does NOT cover whether an investigation was required (P05). -/
-- "No consent shall be given at any time unless the officer giving it is satisfied that all of
--  the following conditions are met: (a) ... environment ... proper for the minor. (b) ... not
--  detrimental to the health of the minor. (c) ... education will not be neglected or hampered"
-- The three are necessary conditions; this section does not say they are enough (see the open points above).
def consentMayBeGiven (c : Case) : Bool :=
  c.environmentProper && c.conditionsNotDetrimentalToHealth && c.educationNotHampered

#guard consentMayBeGiven { environmentProper := true, conditionsNotDetrimentalToHealth := true, educationNotHampered := true }
#guard !consentMayBeGiven {}
#guard !consentMayBeGiven { conditionsNotDetrimentalToHealth := true, educationNotHampered := true }
#guard !consentMayBeGiven { environmentProper := true, educationNotHampered := true }
#guard !consentMayBeGiven { environmentProper := true, conditionsNotDetrimentalToHealth := true }
#guard !consentMayBeGiven { environmentProper := true }
#guard !consentMayBeGiven { conditionsNotDetrimentalToHealth := true }
#guard !consentMayBeGiven { educationNotHampered := true }

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- all three satisfied (P01 P02 P03 P04): all conditions met
#guard (consentMayBeGiven { environmentProper := true, conditionsNotDetrimentalToHealth := true, educationNotHampered := true } == true)

-- environment improper (P02): (a) not met
#guard (consentMayBeGiven { environmentProper := false, conditionsNotDetrimentalToHealth := true, educationNotHampered := true } == false)

-- health detriment (P03): (b) not met
#guard (consentMayBeGiven { environmentProper := true, conditionsNotDetrimentalToHealth := false, educationNotHampered := true } == false)

-- education hampered (P04): (c) not met
#guard (consentMayBeGiven { environmentProper := true, conditionsNotDetrimentalToHealth := true, educationNotHampered := false } == false)

-- only environment (P01): two missing
#guard (consentMayBeGiven { environmentProper := true } == false)

-- only health (P01): two missing
#guard (consentMayBeGiven { conditionsNotDetrimentalToHealth := true } == false)

-- only education (P01): two missing
#guard (consentMayBeGiven { educationNotHampered := true } == false)

-- none (P01): none met
#guard (consentMayBeGiven {} == false)

-- all three, decide form (P01): all conditions met
#guard (decide (consentMayBeGiven { environmentProper := true, conditionsNotDetrimentalToHealth := true, educationNotHampered := true } = true))

-- environment improper, others met (explicit) (P01 P02): all of the conditions required
#guard (decide (consentMayBeGiven { conditionsNotDetrimentalToHealth := true, educationNotHampered := true } = false))

-- health missing (explicit) (P01 P03): all of the conditions required
#guard (decide (consentMayBeGiven { environmentProper := true, educationNotHampered := true } = false))

-- education missing (explicit) (P01 P04): all of the conditions required
#guard (decide (consentMayBeGiven { environmentProper := true, conditionsNotDetrimentalToHealth := true } = false))

end CaliforniaLaw.LAB.S1308_6
