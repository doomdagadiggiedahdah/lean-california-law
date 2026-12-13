/-!
# Vehicle Code § 23582

Status: **passed**

## The law

Stats. 1998, Ch. 118, Sec. 84 (SB 1186, 1997-98 session). In force from 1999-07-01.

**P01** (a) Any person who drives a vehicle 30 or more miles per hour over the maximum, prima facie, or posted speed limit on a freeway, or 20 or more miles per hour over the maximum, prima facie, or posted speed limit on any other street or highway, and in a manner prohibited by Section 23103 during the commission of a violation of Section 23152 or 23153 shall, in addition to the punishment prescribed for that person upon conviction of a violation of Section 23152 or 23153, be punished by
an additional and consecutive term of 60 days in the county jail.

**P02** (b) If the court grants probation or suspends the execution of sentence, it shall require as a condition of probation or suspension that the defendant serve 60 days in the county jail, in addition and consecutive to any other sentence prescribed by this chapter.

**P03** (c) On a first conviction under this section, the court shall order the driver to participate in, and successfully complete, an alcohol or drug education and counseling program, or both an alcohol and a drug education and counseling program.

**P04** Except in unusual cases where the interests of justice would be served, a finding making this section applicable to a defendant shall not be stricken pursuant to Section 1385 of the Penal Code or any other provision of law.

**P05** If the court decides not to impose the additional and consecutive term, it shall specify on the
court record the reasons for that order.

**P06** (d) The additional term provided in this section shall not be imposed unless the facts of driving in a manner prohibited by Section 23103 and driving the vehicle 30 or more miles per hour over the maximum, prima facie, or posted speed limit on a freeway, or 20 or more miles per hour over the maximum, prima facie, or posted speed limit on any other street or highway, are charged in the accusatory pleading and admitted or found to be true by the trier of fact.

**P07** A finding of driving in that manner shall be based on facts in addition to the fact that the defendant was driving while under the influence of alcohol, any drug, or both, or with a specified percentage of alcohol in the blood.
-/

/-!
## Choices made where the text is open

- What is an "unusual case where the interests of justice would be served"? I take the court's decision as the given Bool courtStrikesInInterestsOfJustice.
- Does striking the finding (P04) mean there is no "conviction under this section", so no education program? Or only the jail term is dropped when the court declines to impose it (P05)? I treated a strike as removing both.
- Does "first conviction under this section" count only earlier convictions under this section? I used priorConvictionsUnderThisSection = 0 as given.
- The requirement to state reasons on the record (P05) is not modelled.
- educationProgramRequired when the section's elements are not met (e.g. no DUI conviction, speed under threshold, not charged/found true) but priorConvictionsUnderThisSection = 0: P03 speaks of "a first conviction under this section", and whether the function should check that a conviction under this section exists or only count priors is not clear from the header.
- educationProgramRequired when the court strikes the finding / declines the term in an unusual case (P04-P05): unclear whether there is still a "conviction under this section" triggering P03.
-/

/-!
## Points a checker marked as unclear or missing

- courtStrikesInInterestsOfJustice merges two things: striking the finding (P04) and deciding not to impose the term (P05). If the court only declines the term but the finding stands, one could argue there is still a 'first conviction under this section' requiring the P03 program. The code then says no program. Both readings are fair given how the facts are modelled.
-/

namespace CaliforniaLaw.VEH.S23582

/-- Facts about a defendant convicted of Vehicle Code 23152 or 23153. -/
structure Case where
  /-- P01: convicted of a violation of Section 23152 or 23153. -/
  convictedDuiOffense : Bool := false
  /-- P01: the driving was on a freeway (true) rather than another street or highway (false). -/
  onFreeway : Bool := false
  /-- P01: miles per hour over the maximum, prima facie or posted speed limit. -/
  mphOverLimit : Nat := 0
  /-- P01/P07: the defendant also drove in a manner prohibited by Section 23103, shown by facts beyond mere intoxication. -/
  drovePer23103Manner : Bool := false
  /-- P06: the speed and 23103-manner facts were charged in the accusatory pleading. -/
  chargedInPleading : Bool := false
  /-- P06: the trier of fact found, or the defendant admitted, those facts to be true. -/
  admittedOrFoundTrue : Bool := false
  /-- P04-P05: the court decided, in an unusual case where the interests of justice are served, to strike the finding / not impose the term. -/
  courtStrikesInInterestsOfJustice : Bool := false
  /-- P03: number of earlier convictions of the defendant under this section (0 means this is a first conviction). -/
  priorConvictionsUnderThisSection : Nat := 0
  deriving DecidableEq, Repr

/-- Helper: the section applies (before any striking by the court).
"30 or more miles per hour over the ... limit on a freeway, or 20 or more ... on any other street or highway, and
in a manner prohibited by Section 23103 during the commission of a violation of Section 23152 or 23153"
"shall not be imposed unless the facts ... are charged in the accusatory pleading and admitted or found to be true". -/
def elementsMet (c : Case) : Bool :=
  c.convictedDuiOffense && c.drovePer23103Manner &&
  decide (c.mphOverLimit ≥ (if c.onFreeway then 30 else 20)) &&
  c.chargedInPleading && c.admittedOrFoundTrue

/-- Number of days of additional consecutive county jail term (60 or 0), including as a required probation condition (P01-P02, P06). 0 if the section does not apply or the court strikes it. Does NOT include the underlying sentence for 23152/23153. -/
-- "... shall, in addition to the punishment ... be punished by an additional and consecutive term of 60 days
-- in the county jail." (b) probation must include the same 60 days.
-- "Except in unusual cases where the interests of justice would be served, a finding ... shall not be
-- stricken": the court's decision is taken from courtStrikesInInterestsOfJustice.
def additionalJailDays (c : Case) : Nat :=
  if elementsMet c && !c.courtStrikesInInterestsOfJustice then 60 else 0

/-- True if the court must order an alcohol/drug education and counseling program under P03: first conviction under this section. Does NOT cover other program requirements. -/
-- "On a first conviction under this section, the court shall order the driver to participate in, and
-- successfully complete, an alcohol or drug education and counseling program, or both ..."
-- Plainest reading: a conviction under this section needs the section to apply and not be struck.
def educationProgramRequired (c : Case) : Bool :=
  elementsMet c && !c.courtStrikesInInterestsOfJustice && decide (c.priorConvictionsUnderThisSection = 0)

def full : Case :=
  { convictedDuiOffense := true, onFreeway := true, mphOverLimit := 30, drovePer23103Manner := true,
    chargedInPleading := true, admittedOrFoundTrue := true }

#guard additionalJailDays full == 60
#guard additionalJailDays { full with mphOverLimit := 29 } == 0
#guard additionalJailDays { full with onFreeway := false, mphOverLimit := 20 } == 60
#guard additionalJailDays { full with onFreeway := false, mphOverLimit := 19 } == 0
#guard additionalJailDays { full with mphOverLimit := 31 } == 60
#guard additionalJailDays { full with drovePer23103Manner := false } == 0
#guard additionalJailDays { full with chargedInPleading := false } == 0
#guard additionalJailDays { full with admittedOrFoundTrue := false } == 0
#guard additionalJailDays { full with convictedDuiOffense := false } == 0
#guard additionalJailDays { full with courtStrikesInInterestsOfJustice := true } == 0
#guard educationProgramRequired full
#guard !educationProgramRequired { full with priorConvictionsUnderThisSection := 1 }
#guard !educationProgramRequired { full with mphOverLimit := 29 }

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- freeway exactly 30 over, all facts (P01 P06): 30 or more over on freeway, charged and found true
#guard (additionalJailDays { convictedDuiOffense := true, onFreeway := true, mphOverLimit := 30, drovePer23103Manner := true, chargedInPleading := true, admittedOrFoundTrue := true } == 60)

-- freeway 29 over (P01): under 30 on freeway
#guard (additionalJailDays { convictedDuiOffense := true, onFreeway := true, mphOverLimit := 29, drovePer23103Manner := true, chargedInPleading := true, admittedOrFoundTrue := true } == 0)

-- freeway 31 over (P01): over 30 on freeway
#guard (additionalJailDays { convictedDuiOffense := true, onFreeway := true, mphOverLimit := 31, drovePer23103Manner := true, chargedInPleading := true, admittedOrFoundTrue := true } == 60)

-- freeway 25 over (street threshold met but not freeway) (P01): freeway needs 30
#guard (additionalJailDays { convictedDuiOffense := true, onFreeway := true, mphOverLimit := 25, drovePer23103Manner := true, chargedInPleading := true, admittedOrFoundTrue := true } == 0)

-- street exactly 20 over (P01 P06): 20 or more on other street
#guard (additionalJailDays { convictedDuiOffense := true, onFreeway := false, mphOverLimit := 20, drovePer23103Manner := true, chargedInPleading := true, admittedOrFoundTrue := true } == 60)

-- street 19 over (P01): under 20
#guard (additionalJailDays { convictedDuiOffense := true, onFreeway := false, mphOverLimit := 19, drovePer23103Manner := true, chargedInPleading := true, admittedOrFoundTrue := true } == 0)

-- street 21 over (P01): over 20
#guard (additionalJailDays { convictedDuiOffense := true, onFreeway := false, mphOverLimit := 21, drovePer23103Manner := true, chargedInPleading := true, admittedOrFoundTrue := true } == 60)

-- no 23103 manner (P01 P06): 23103 manner is required
#guard (additionalJailDays { convictedDuiOffense := true, onFreeway := true, mphOverLimit := 40, drovePer23103Manner := false, chargedInPleading := true, admittedOrFoundTrue := true } == 0)

-- no DUI conviction (P01): must be during a 23152/23153 violation and added on conviction
#guard (additionalJailDays { convictedDuiOffense := false, onFreeway := true, mphOverLimit := 40, drovePer23103Manner := true, chargedInPleading := true, admittedOrFoundTrue := true } == 0)

-- not charged in pleading (P06): facts must be charged
#guard (additionalJailDays { convictedDuiOffense := true, onFreeway := true, mphOverLimit := 40, drovePer23103Manner := true, chargedInPleading := false, admittedOrFoundTrue := true } == 0)

-- not admitted or found true (P06): facts must be admitted or found true
#guard (additionalJailDays { convictedDuiOffense := true, onFreeway := false, mphOverLimit := 25, drovePer23103Manner := true, chargedInPleading := true, admittedOrFoundTrue := false } == 0)

-- court strikes in unusual case (P04 P05): court decided not to impose the term
#guard (additionalJailDays { convictedDuiOffense := true, onFreeway := true, mphOverLimit := 35, drovePer23103Manner := true, chargedInPleading := true, admittedOrFoundTrue := true, courtStrikesInInterestsOfJustice := true } == 0)

-- prior convictions do not change jail term (P01): term is 60 days regardless of priors
#guard (additionalJailDays { convictedDuiOffense := true, onFreeway := false, mphOverLimit := 50, drovePer23103Manner := true, chargedInPleading := true, admittedOrFoundTrue := true, priorConvictionsUnderThisSection := 2 } == 60)

-- defaults (P01): nothing established
#guard (additionalJailDays {} == 0)

-- education: first conviction (P03): first conviction under this section
#guard (educationProgramRequired { convictedDuiOffense := true, onFreeway := true, mphOverLimit := 30, drovePer23103Manner := true, chargedInPleading := true, admittedOrFoundTrue := true, priorConvictionsUnderThisSection := 0 } == true)

-- education: second conviction (P03): not a first conviction
#guard (educationProgramRequired { convictedDuiOffense := true, onFreeway := true, mphOverLimit := 30, drovePer23103Manner := true, chargedInPleading := true, admittedOrFoundTrue := true, priorConvictionsUnderThisSection := 1 } == false)

-- education: third conviction (P03): not a first conviction
#guard (educationProgramRequired { convictedDuiOffense := true, onFreeway := false, mphOverLimit := 20, drovePer23103Manner := true, chargedInPleading := true, admittedOrFoundTrue := true, priorConvictionsUnderThisSection := 2 } == false)

-- education: first conviction on street (P03): first conviction under this section
#guard (educationProgramRequired { convictedDuiOffense := true, onFreeway := false, mphOverLimit := 22, drovePer23103Manner := true, chargedInPleading := true, admittedOrFoundTrue := true } == true)

end CaliforniaLaw.VEH.S23582
