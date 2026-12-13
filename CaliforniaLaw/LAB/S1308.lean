/-!
# Labor Code § 1308

Status: **passed**

## The law

Stats. 2017, Ch. 561, Sec. 156 (AB 1516, 2017-18 session). In force from 2018-01-01.

**P01** (a) Any person is guilty of a misdemeanor and is punishable by a fine of not less than one thousand dollars ($1,000) and not more than five thousand dollars ($5,000), imprisonment for not exceeding six months, or both, who, as parent, relative, guardian, employer, or otherwise having the care, custody, or control of any minor under the age of 16 years, exhibits, uses, or employs, or in any manner or under any pretense, sells, apprentices, gives away, lets out, or disposes of the minor to any person, under any name, title, or pretense for, or who causes, procures, or encourages the minor to engage in any of the following:

**P02** (1) Any business, exhibition, or vocation injurious to the health or dangerous to the life or limb of the
minor.

**P03** (2) The vocation, occupation, service, or purpose of singing, playing on musical instruments, rope or wire walking, dancing, begging, or peddling, or as a gymnast, acrobat, contortionist, or rider, in any place whatsoever.

**P04** (3) Any obscene, indecent, or immoral purposes, exhibition, or practice whatsoever.

**P05** Notwithstanding any other law, this paragraph applies to a person with respect to any minor under the age of 18 years.

**P06** (4) Any mendicant or wandering business.

**P07** Any person who willfully violates this section shall, upon conviction, be subject to a fine of not more than ten thousand dollars ($10,000), or to imprisonment in the county jail for not more than six months, or both.

**P08** No person shall be imprisoned under this section, except for an offense committed after the
conviction of that person for a prior offense under this chapter.

**P09** (b) This section does not apply to or affect any of the following:

**P10** (1) The employment or use of any minor as a singer or musician in any church, school, or academy, or the teaching or learning of the science or practice of music.

**P11** (2) The employment of any minor as a musician at any concert or other musical entertainment, or as a performer in any form of entertainment, on the written consent of the Labor Commissioner pursuant to Section 1308.5.

**P12** (3) The participation by any minor of any age, whether or not the minor receives payment for his or her services or receives money prizes, in any horseback riding exhibition, contest, or event other than a rough stock rodeo event, circus, or race.

**P13** As used in this paragraph, “rough stock rodeo event” means any rodeo event operated for profit or operated by other than a nonprofit organization in which unbroken, little-trained, or imperfectly trained animals are ridden or handled by the participant, and shall include, but not be limited to, saddle bronc riding, bareback riding, and bull riding.

**P14** As used in this paragraph, “race” means any speed contest between two or more animals that are on a course at the same time and that is operated for profit or operated other than by a nonprofit organization.

**P15** (4) The leading of livestock by a minor in nonprofit fairs, stock parades, livestock shows and exhibitions.
-/

/-!
## Choices made where the text is open

- P05 (age 18) sits after paragraph (3) and says "this paragraph". Read as applying to paragraph (3) only (obscene activity); is it meant to cover (4) or the whole section?
- P01 sets a fine of $1,000-$5,000 and P07 a fine of up to $10,000 for willful violations. Read as: willful -> $10,000 cap, otherwise $5,000 cap. The $1,000 minimum is not modelled. Is that right, and how do the two fine provisions fit together?
- P08 bars imprisonment except for offenses after a prior conviction, yet P01 and P07 allow imprisonment. Read as P08 controlling; `imprisonmentAllowed` is just the prior-conviction fact.
- Does each subdivision (b) exception remove the whole offense, or only the conduct it describes (e.g. does church music exempt a dangerous activity)? Read as removing the whole offense.
- A nonprofit-run rodeo event or speed contest is not a "rough stock rodeo event" or "race"; read as then falling in the ordinary horseback exception (exempt). Is a non-horse animal contest covered?
- The circus wording in P12 ("other than ... circus") is read as excluding circuses from the horseback exception.
- Is the Labor Commissioner consent in P11 required to be for this specific employment? Taken as given in the header.
- "Imprisoned" in P08 vs "county jail" in P07 and "imprisonment not exceeding six months" in P01: durations not modelled.
- Whether a person who "causes, procures, or encourages" the minor must also have care, custody or control (P01 sentence structure).
- Nonprofit-run rodeo events with unbroken animals, or nonprofit speed contests: they are not "rough stock rodeo events"/"races", but P12 only exempts horseback riding events, and bull riding or non-horse contests may not be horseback riding.
- Whether a willful violator under P07 is capped at $10,000 or whether P01's $5,000 cap also governs (P01 vs P07 overlap); tested only on the reading that P07 governs willful violations.
- Whether subdivision (b) exceptions (e.g. church music) reach the obscene-purposes paragraph.
-/

/-!
## Points a checker marked as unclear or missing

- P15 reads 'nonprofit fairs, stock parades, livestock shows and exhibitions'. The code makes the livestock-leading exception depend on nonprofitOperated for every venue. 'Nonprofit' could instead modify only 'fairs'. The code picked a fair reading.
- P01 reads 'or who causes, procures, or encourages'. The code reads this as a separate branch that does not need care, custody or control. That is a fair reading of the second 'who'.
- the $1,000 minimum fine (P01) is not modeled. Only the maximums are, so no answer from the code is wrong.
-/

namespace CaliforniaLaw.LAB.S1308

/-- Kind of horseback-related or animal event the minor takes part in (P12-P15). Classify by the NATURE of the event only; whether a nonprofit runs it is the separate field `nonprofitOperated`. -/
inductive EventKind where
  /-- Not an event in the exceptions. -/
  | none
  /-- A horseback riding exhibition, contest or event that is not a rodeo event with unbroken/little-trained animals, a circus, or a race (P12). -/
  | horsebackOrdinary
  /-- A rodeo event in which unbroken, little-trained or imperfectly trained animals are ridden or handled by the participant, e.g. saddle bronc, bareback, bull riding (P13). It is a "rough stock rodeo event" only if `nonprofitOperated` is false. -/
  | roughStockStyleRodeo
  /-- A circus (P12). -/
  | circus
  /-- A speed contest between two or more animals on a course at the same time (P14). It is a "race" only if `nonprofitOperated` is false. -/
  | speedContest
  /-- Leading of livestock by a minor in fairs, stock parades, livestock shows and exhibitions (P15); the exception needs `nonprofitOperated` true. -/
  | livestockLeading
  deriving DecidableEq, Repr

/-- Facts about one person's dealing with one minor (LAB 1308). -/
structure Case where
  /-- The minor's age in whole years (P01, P05). -/
  minorAgeYears : Nat := 0
  /-- The person is a parent, relative, guardian, employer, or otherwise has care, custody or control of the minor (P01). -/
  hasCareCustodyControl : Bool := false
  /-- The person exhibits, uses, employs, sells, apprentices, gives away, lets out or disposes of the minor (P01 first branch, which is stated for a person with care, custody or control). -/
  dealsWithMinor : Bool := false
  /-- The person causes, procures or encourages the minor to engage in the activity (P01 second branch, "or who causes, procures, or encourages"). Independent of `dealsWithMinor`. -/
  causesProcuresEncourages : Bool := false
  /-- Activity is a business, exhibition or vocation injurious to health or dangerous to life or limb of the minor (P02). -/
  dangerousActivity : Bool := false
  /-- Activity is singing, playing musical instruments, rope or wire walking, dancing, begging, peddling, or work as gymnast, acrobat, contortionist or rider, anywhere (P03). -/
  performingOrPeddlingActivity : Bool := false
  /-- Activity is for obscene, indecent or immoral purposes, exhibition or practice (P04). P05 (age 18 limit) is read as applying to this paragraph (3). -/
  obsceneActivity : Bool := false
  /-- Activity is a mendicant or wandering business (P06). -/
  mendicantActivity : Bool := false
  /-- The special event type involved, for exceptions in subdivision (b) (P12-P15). -/
  event : EventKind := EventKind.none
  /-- The event is operated by a nonprofit organization (P13, P14, P15). -/
  nonprofitOperated : Bool := false
  /-- Minor is employed or used as singer or musician in a church, school or academy, or is teaching or learning music (P10). -/
  churchSchoolMusic : Bool := false
  /-- Minor is employed as musician at a concert or musical entertainment, or as performer in any form of entertainment (P11). -/
  musicianOrPerformerEmployment : Bool := false
  /-- The Labor Commissioner gave written consent under Section 1308.5 for that employment (P11). -/
  laborCommissionerWrittenConsent : Bool := false
  /-- The violation was willful (P07). -/
  willful : Bool := false
  /-- The person was previously convicted of an offense under this chapter, before the present offense was committed (P08). -/
  priorConvictionUnderChapter : Bool := false
  deriving DecidableEq, Repr

-- "who, as parent, relative, guardian, employer, or otherwise having the care, custody, or control
--  of any minor ..., exhibits, uses, or employs, or ... sells, apprentices, gives away, lets out,
--  or disposes of the minor ..., or who causes, procures, or encourages the minor to engage in..."
-- Two branches: (care/custody/control AND dealing) OR (causes/procures/encourages).
def conductCovered (c : Case) : Bool :=
  (c.hasCareCustodyControl && c.dealsWithMinor) || c.causesProcuresEncourages

-- "under the age of 16 years" for paragraphs (1), (2), (4); P05: "Notwithstanding any other law,
-- this paragraph applies to a person with respect to any minor under the age of 18 years."
-- P05 follows paragraph (3), so it is read as raising the age to 18 for paragraph (3) only.
def activityCovered (c : Case) : Bool :=
  (decide (c.minorAgeYears < 16)
      && (c.dangerousActivity || c.performingOrPeddlingActivity || c.mendicantActivity))
  || (decide (c.minorAgeYears < 18) && c.obsceneActivity)

-- (b) "This section does not apply to or affect any of the following:" (1) church/school/academy
-- music; (2) musician/performer "on the written consent of the Labor Commissioner"; (3) horseback
-- riding "other than a rough stock rodeo event, circus, or race" ("rough stock rodeo event" and
-- "race" exist only when NOT run by a nonprofit); (4) leading livestock in nonprofit fairs etc.
-- Each exception is read as removing the whole offense. A nonprofit rodeo or speed contest is
-- not a "rough stock rodeo event" / "race", so is read as an ordinary horseback event (exempt).
-- A circus is excluded from the horseback exception, so it is never exempt under (3).
def horsebackExempt (c : Case) : Bool :=
  match c.event with
  | EventKind.horsebackOrdinary => true
  | EventKind.roughStockStyleRodeo => c.nonprofitOperated
  | EventKind.speedContest => c.nonprofitOperated
  | _ => false

def exceptionApplies (c : Case) : Bool :=
  c.churchSchoolMusic
  || (c.musicianOrPerformerEmployment && c.laborCommissionerWrittenConsent)
  || horsebackExempt c
  || (c.event == EventKind.livestockLeading && c.nonprofitOperated)

/-- True if the person commits the offense in P01 (age limit, conduct, activity) and no exception in subdivision (b) applies. Does NOT cover the penalty. -/
def isOffense (c : Case) : Bool :=
  conductCovered c && activityCovered c && !exceptionApplies c

/-- True if imprisonment may be imposed for the offense (P08: only for an offense committed after a prior conviction under this chapter). Does NOT decide guilt. -/
-- "No person shall be imprisoned under this section, except for an offense committed after the
--  conviction of that person for a prior offense under this chapter."
def imprisonmentAllowed (c : Case) : Bool :=
  c.priorConvictionUnderChapter

/-- Maximum fine in cents for a person who commits the offense (P01 / P07). Returns 0 if there is no offense. -/
-- P01: fine "not more than five thousand dollars ($5,000)"; P07: "willfully violates ... fine of not
-- more than ten thousand dollars ($10,000)". Read: willful -> $10,000 cap, otherwise $5,000 cap.
def maxFineCents (c : Case) : Nat :=
  if isOffense c then (if c.willful then 1000000 else 500000) else 0

def base : Case :=
  { minorAgeYears := 15, hasCareCustodyControl := true, dealsWithMinor := true, dangerousActivity := true }

#guard isOffense base == true
#guard isOffense { base with minorAgeYears := 16 } == false
#guard isOffense { base with minorAgeYears := 0 } == true
#guard isOffense { base with hasCareCustodyControl := false } == false
#guard isOffense { base with hasCareCustodyControl := false, causesProcuresEncourages := true } == true
#guard isOffense { base with dangerousActivity := false } == false
#guard isOffense { base with dangerousActivity := false, obsceneActivity := true, minorAgeYears := 17 } == true
#guard isOffense { base with dangerousActivity := false, obsceneActivity := true, minorAgeYears := 18 } == false
#guard isOffense { base with churchSchoolMusic := true } == false
#guard isOffense { base with musicianOrPerformerEmployment := true } == true
#guard isOffense { base with musicianOrPerformerEmployment := true, laborCommissionerWrittenConsent := true } == false
#guard isOffense { base with event := EventKind.horsebackOrdinary } == false
#guard isOffense { base with event := EventKind.circus, nonprofitOperated := true } == true
#guard isOffense { base with event := EventKind.roughStockStyleRodeo } == true
#guard isOffense { base with event := EventKind.roughStockStyleRodeo, nonprofitOperated := true } == false
#guard isOffense { base with event := EventKind.speedContest } == true
#guard isOffense { base with event := EventKind.livestockLeading } == true
#guard isOffense { base with event := EventKind.livestockLeading, nonprofitOperated := true } == false
#guard maxFineCents base == 500000
#guard maxFineCents { base with willful := true } == 1000000
#guard maxFineCents { base with minorAgeYears := 16 } == 0
#guard imprisonmentAllowed base == false
#guard imprisonmentAllowed { base with priorConvictionUnderChapter := true } == true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- 15-year-old employed as dancer by parent (P01 P03): under 16, listed activity, no exception
#guard (isOffense {minorAgeYears := 15, hasCareCustodyControl := true, dealsWithMinor := true, performingOrPeddlingActivity := true} == true)

-- 16-year-old dancer: at age limit (P01 P03): paragraph (2) limited to minors under 16
#guard (isOffense {minorAgeYears := 16, hasCareCustodyControl := true, dealsWithMinor := true, performingOrPeddlingActivity := true} == false)

-- 15-year-old in dangerous work (P01 P02): under 16, injurious business
#guard (isOffense {minorAgeYears := 15, hasCareCustodyControl := true, dealsWithMinor := true, dangerousActivity := true} == true)

-- 17-year-old in dangerous work (P01 P02): 18 limit only for obscene paragraph
#guard (isOffense {minorAgeYears := 17, hasCareCustodyControl := true, dealsWithMinor := true, dangerousActivity := true} == false)

-- 17-year-old obscene exhibition (P01 P04 P05): obscene paragraph covers minors under 18
#guard (isOffense {minorAgeYears := 17, hasCareCustodyControl := true, dealsWithMinor := true, obsceneActivity := true} == true)

-- 18-year-old obscene exhibition (P04 P05): 18 is not under 18
#guard (isOffense {minorAgeYears := 18, hasCareCustodyControl := true, dealsWithMinor := true, obsceneActivity := true} == false)

-- 15-year-old mendicant business (P01 P06): wandering business, under 16
#guard (isOffense {minorAgeYears := 15, hasCareCustodyControl := true, dealsWithMinor := true, mendicantActivity := true} == true)

-- no listed activity (P01): none of paragraphs (1)-(4)
#guard (isOffense {minorAgeYears := 10, hasCareCustodyControl := true, dealsWithMinor := true} == false)

-- no conduct (P01): no exhibiting/employing and no causing
#guard (isOffense {minorAgeYears := 10, hasCareCustodyControl := true, performingOrPeddlingActivity := true} == false)

-- church choir exception (P03 P10): singer in church excluded
#guard (isOffense {minorAgeYears := 12, hasCareCustodyControl := true, dealsWithMinor := true, performingOrPeddlingActivity := true, churchSchoolMusic := true} == false)

-- performer with commissioner consent (P11): written consent exception
#guard (isOffense {minorAgeYears := 12, hasCareCustodyControl := true, dealsWithMinor := true, performingOrPeddlingActivity := true, musicianOrPerformerEmployment := true, laborCommissionerWrittenConsent := true} == false)

-- performer without consent (P03 P11): exception needs written consent
#guard (isOffense {minorAgeYears := 12, hasCareCustodyControl := true, dealsWithMinor := true, performingOrPeddlingActivity := true, musicianOrPerformerEmployment := true} == true)

-- ordinary horseback contest (P03 P12): horseback event exception, any age
#guard (isOffense {minorAgeYears := 12, hasCareCustodyControl := true, dealsWithMinor := true, performingOrPeddlingActivity := true, event := EventKind.horsebackOrdinary} == false)

-- for-profit bull riding (P02 P12 P13): rough stock rodeo event excluded from exception
#guard (isOffense {minorAgeYears := 12, hasCareCustodyControl := true, dealsWithMinor := true, dangerousActivity := true, event := EventKind.roughStockStyleRodeo} == true)

-- circus rider (P03 P12): circus excluded from exception
#guard (isOffense {minorAgeYears := 12, hasCareCustodyControl := true, dealsWithMinor := true, performingOrPeddlingActivity := true, event := EventKind.circus} == true)

-- for-profit race (P02 P12 P14): race excluded from exception
#guard (isOffense {minorAgeYears := 12, hasCareCustodyControl := true, dealsWithMinor := true, dangerousActivity := true, event := EventKind.speedContest} == true)

-- livestock leading at nonprofit fair (P15): nonprofit livestock leading exception
#guard (isOffense {minorAgeYears := 12, hasCareCustodyControl := true, dealsWithMinor := true, dangerousActivity := true, event := EventKind.livestockLeading, nonprofitOperated := true} == false)

-- livestock leading at for-profit show (P02 P15): exception only for nonprofit
#guard (isOffense {minorAgeYears := 12, hasCareCustodyControl := true, dealsWithMinor := true, dangerousActivity := true, event := EventKind.livestockLeading} == true)

-- no prior conviction: no jail (P08): imprisonment only after prior conviction
#guard (imprisonmentAllowed {minorAgeYears := 12, hasCareCustodyControl := true, dealsWithMinor := true, dangerousActivity := true, willful := true} == false)

-- prior conviction: jail allowed (P08): offense after prior conviction
#guard (imprisonmentAllowed {minorAgeYears := 12, hasCareCustodyControl := true, dealsWithMinor := true, dangerousActivity := true, priorConvictionUnderChapter := true} == true)

-- fine non-willful (P01): $5,000 maximum
#guard (maxFineCents {minorAgeYears := 12, hasCareCustodyControl := true, dealsWithMinor := true, dangerousActivity := true} == 500000)

-- fine willful (P07): $10,000 for willful violation
#guard (maxFineCents {minorAgeYears := 12, hasCareCustodyControl := true, dealsWithMinor := true, dangerousActivity := true, willful := true} == 1000000)

-- fine no offense (P01): no offense at 16
#guard (maxFineCents {minorAgeYears := 16, hasCareCustodyControl := true, dealsWithMinor := true, dangerousActivity := true, willful := true} == 0)

end CaliforniaLaw.LAB.S1308
