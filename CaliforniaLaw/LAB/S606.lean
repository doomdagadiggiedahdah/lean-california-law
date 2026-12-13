/-!
# Labor Code § 606

Status: **passed**

## The law

Stats. 1983, Ch. 1092, Sec. 193. In force from 1984-01-01.

**P01** Any officer, agent or representative of any railroad corporation who violates any of the provisions of this chapter is guilty of a misdemeanor, punishable by a fine of not less than one hundred dollars ($100) nor more than one thousand dollars ($1,000) for each offense, or confinement in the county jail for not less than 10 nor more than 60 days, or both.

**P02** Such person so offending may be prosecuted under this section, either in the county where he is at the time of commission of the offense, or in any county where such employee has been permitted or required to work in violation of this chapter.
-/

/-!
## Choices made where the text is open

- P01 "fine ... or confinement ... or both": the minimum jail term of 10 days is not in any function. The header says it is outside the signatures.
- P02 "Such person so offending": venue may apply only to a covered railroad official. The header's venue signature has no such condition, so `venueProper` does not test `isRailroadOfficial`. Please confirm.
- The fine totals multiply the per-offense amounts by the offense count. The text says "for each offense" and does not say that the fines add up.
- The header has no fact for whether the offenses were charged together or separately, or for the person's county being unknown. I did not model them.
- Whether maximum jail time is 60 days in total or 60 days per offense when there are several offenses ("for each offense" may attach only to the fine).
- Whether maxJailDays is 60 for a covered person with zero offenses.
- Whether venueProper depends on the person being a railroad officer, agent or representative.
-/

/-!
## Points a checker marked as unclear or missing

- 'for each offense' clearly scales the fine. Whether it also scales jail (10 to 60 days per offense) is ambiguous. The code uses a flat 60 days.
- venueProper does not check that the person is a railroad official or that an offense occurred. P02 applies to 'such person so offending', so venue presupposes coverage.
- P01 attaches 'for each offense' to the fine range. The jail range of 10 to 60 days comes after 'or' without that phrase. The code caps jail at 60 days in total no matter how many offenses there are, which is a fair reading, though per-offense jail is also arguable.
- P02 venue applies to 'such person so offending', meaning a covered railroad officer, agent or representative who violated the chapter. venueProper ignores isRailroadOfficial and offenseCount, so it returns true for a non-covered person or when there is no offense. As a pure venue predicate that is a scope choice, not a wrong answer about venue.
- the 'or both' combination (a fine plus jail) and the 10-day jail minimum are not exposed as outputs. Only min/max fine and max jail are. These omissions don't make any modelled answer wrong.
- 'violates any of the provisions of this chapter' is captured only as offenseCount. The chapter's substantive provisions are outside this section.
-/

namespace CaliforniaLaw.LAB.S606

/-- Facts about a violation of the railroad labor chapter (LAB 606). -/
structure Case where
  /-- P01: the person is an officer, agent or representative of a railroad corporation. -/
  isRailroadOfficial : Bool := false
  /-- P01: number of offenses (violations of the chapter) committed. -/
  offenseCount : Nat := 0
  /-- P02: county where the person was at the time of the offense. -/
  countyAtOffense : String := ""
  /-- P02: counties where the employee was permitted or required to work in violation of the chapter. -/
  countiesWorked : List String := []
  /-- P02: county where prosecution is brought. -/
  prosecutionCounty : String := ""
  deriving DecidableEq, Repr

/-- Minimum fine in cents for all offenses together (P01: $100 per offense); 0 if not a covered person. Does NOT cover the jail alternative. -/
/- P01: "punishable by a fine of not less than one hundred dollars ($100) nor more than one thousand dollars ($1,000) for each offense" -/
def minFineCents (c : Case) : Nat :=
  if c.isRailroadOfficial then c.offenseCount * 10000 else 0

/-- Maximum fine in cents for all offenses together (P01: $1,000 per offense); 0 if not a covered person. Does NOT cover the jail alternative. -/
def maxFineCents (c : Case) : Nat :=
  if c.isRailroadOfficial then c.offenseCount * 100000 else 0

/-- Maximum county jail confinement in days (P01: 60); 0 if not a covered person. Minimum is 10 days. Does NOT cover fines. -/
/- P01: "who violates any of the provisions of this chapter is guilty of a misdemeanor, punishable by ... confinement in the county jail for not less than 10 nor more than 60 days". With no offense there is no misdemeanor, so 0. The 60 days is read as a total, not per offense. -/
def maxJailDays (c : Case) : Nat :=
  if c.isRailroadOfficial && c.offenseCount > 0 then 60 else 0

/-- Whether the prosecution county is a proper venue (P02). -/
/- P02: "may be prosecuted under this section, either in the county where he is at the time of commission of the offense, or in any county where such employee has been permitted or required to work in violation of this chapter." An empty prosecution county is never proper (my guard). -/
def venueProper (c : Case) : Bool :=
  c.prosecutionCounty != ""
    && (c.prosecutionCounty == c.countyAtOffense || c.countiesWorked.contains c.prosecutionCounty)

#guard minFineCents { isRailroadOfficial := true, offenseCount := 1 } == 10000
#guard maxFineCents { isRailroadOfficial := true, offenseCount := 1 } == 100000
#guard minFineCents { isRailroadOfficial := true, offenseCount := 3 } == 30000
#guard maxFineCents { isRailroadOfficial := true, offenseCount := 3 } == 300000
#guard minFineCents { isRailroadOfficial := true, offenseCount := 0 } == 0
#guard maxFineCents { isRailroadOfficial := false, offenseCount := 5 } == 0
#guard maxJailDays { isRailroadOfficial := true, offenseCount := 1 } == 60
#guard maxJailDays { isRailroadOfficial := true, offenseCount := 0 } == 0
#guard maxJailDays { isRailroadOfficial := false, offenseCount := 2 } == 0
#guard venueProper { countyAtOffense := "Kern", prosecutionCounty := "Kern" } == true
#guard venueProper { countyAtOffense := "Kern", countiesWorked := ["Inyo", "Mono"], prosecutionCounty := "Mono" } == true
#guard venueProper { countyAtOffense := "Kern", countiesWorked := ["Inyo"], prosecutionCounty := "Fresno" } == false
#guard venueProper {} == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- min fine, one offense (P01): $100 per offense
#guard (minFineCents {isRailroadOfficial := true, offenseCount := 1} == 10000)

-- max fine, one offense (P01): $1,000 per offense
#guard (maxFineCents {isRailroadOfficial := true, offenseCount := 1} == 100000)

-- min fine, three offenses (P01): 3 x $100
#guard (minFineCents {isRailroadOfficial := true, offenseCount := 3} == 30000)

-- max fine, three offenses (P01): 3 x $1,000
#guard (maxFineCents {isRailroadOfficial := true, offenseCount := 3} == 300000)

-- min fine, zero offenses (P01): per offense
#guard (minFineCents {isRailroadOfficial := true, offenseCount := 0} == 0)

-- max fine, zero offenses (P01): per offense
#guard (maxFineCents {isRailroadOfficial := true, offenseCount := 0} == 0)

-- not official, min (P01): only officers, agents, representatives
#guard (minFineCents {isRailroadOfficial := false, offenseCount := 2} == 0)

-- not official, max (P01): not covered
#guard (maxFineCents {isRailroadOfficial := false, offenseCount := 2} == 0)

-- max jail, one offense (P01): not more than 60 days
#guard (maxJailDays {isRailroadOfficial := true, offenseCount := 1} == 60)

-- max jail, not official (P01): not covered
#guard (maxJailDays {isRailroadOfficial := false, offenseCount := 1} == 0)

-- max fine, ten offenses (P01): 10 x $1,000
#guard (maxFineCents {isRailroadOfficial := true, offenseCount := 10} == 1000000)

-- venue where person was (P02): county where he is at time of offense
#guard (venueProper {isRailroadOfficial := true, offenseCount := 1, countyAtOffense := "Kern", countiesWorked := ["Fresno"], prosecutionCounty := "Kern"} == true)

-- venue where employee worked (P02): any county where employee was required to work in violation
#guard (venueProper {isRailroadOfficial := true, offenseCount := 1, countyAtOffense := "Kern", countiesWorked := ["Fresno", "Tulare"], prosecutionCounty := "Tulare"} == true)

-- venue elsewhere (P02): neither permitted county
#guard (venueProper {isRailroadOfficial := true, offenseCount := 1, countyAtOffense := "Kern", countiesWorked := ["Fresno"], prosecutionCounty := "Inyo"} == false)

-- venue elsewhere, no worked counties (P02): not county of offense
#guard (venueProper {isRailroadOfficial := true, offenseCount := 1, countyAtOffense := "Kern", countiesWorked := [], prosecutionCounty := "Fresno"} == false)

-- audit 1 case 0 (whole section): The penalty applies only to an official who commits a violation. With zero offenses there is no misdemeanor, so no jail time can be imposed and the maximum is 0.
#guard (maxJailDays { isRailroadOfficial := true, offenseCount := 0 } == 0)

end CaliforniaLaw.LAB.S606
