/-!
# Vehicle Code § 21107

Status: **passed**

## The law

Stats. 1959, Ch. 3. In force from between 1959-01-01 and 1961-01-01 (exact day not in files).

**P01** The provisions of this code shall not prevent any city from adopting rules and regulations by ordinance or resolution, regulating vehicular traffic on privately owned and maintained roads located within the boundary of such city, except that no such ordinance or resolution shall be effective until signs giving notice thereof are posted on the roads affected.

**P02** The provisions of this section shall not apply to any city in which there are publicly maintained city streets.
-/

/-!
## Choices made where the text is open

- P02 says the section does not apply to a city with publicly maintained streets. I read this as: no permission under this section, so the result is false. Almost every city has such streets, so the section would rarely apply. Is that the intended reading?
- P02 says "this section" while P01 says "this code". I treated them as the same rule set.
- P01 allows an ordinance or resolution but the header has one flag for signs. I assumed signs are needed for both.
-/

/-!
## Points a checker marked as unclear or missing

- P01 says the Vehicle Code does not prevent adoption, so adoption is allowed. P01 then says the rule is not effective until signs are posted. The code combines both into one 'effective' Bool. That is a fair reading because the code has no separate 'may adopt' output.
- The facts do not say whether the regulation was adopted by ordinance or resolution, or by a city as opposed to a county (P01). The function assumes a city adopted one. A county could not use this section.
-/

namespace CaliforniaLaw.VEH.S21107

/-- Facts about a city ordinance regulating vehicular traffic on a road (VEH 21107). -/
structure Case where
  /-- P01: the road is privately owned and maintained. -/
  roadPrivate : Bool := false
  /-- P01: the road is within the city's boundary. -/
  roadInCity : Bool := false
  /-- P01: signs giving notice of the ordinance or resolution are posted on the affected roads. -/
  signsPosted : Bool := false
  /-- P02: the city has publicly maintained city streets. -/
  cityHasPublicStreets : Bool := false
  deriving DecidableEq, Repr

/-- Whether this section lets the city adopt the traffic regulation and have it be effective now (P01, P02). Does NOT cover validity of the ordinance's content. -/
-- P01: "The provisions of this code shall not prevent any city from adopting rules and regulations
-- by ordinance or resolution, regulating vehicular traffic on privately owned and maintained roads
-- located within the boundary of such city, except that no such ordinance or resolution shall be
-- effective until signs giving notice thereof are posted on the roads affected."
-- P02: "The provisions of this section shall not apply to any city in which there are publicly
-- maintained city streets."
-- Plainest reading: if the city has any public streets, the section gives no permission (false).
def regulationEffective (c : Case) : Bool :=
  c.roadPrivate && c.roadInCity && c.signsPosted && !c.cityHasPublicStreets

#guard regulationEffective { roadPrivate := true, roadInCity := true, signsPosted := true } == true
#guard regulationEffective { roadPrivate := true, roadInCity := true, signsPosted := false } == false
#guard regulationEffective { roadPrivate := false, roadInCity := true, signsPosted := true } == false
#guard regulationEffective { roadPrivate := true, roadInCity := false, signsPosted := true } == false
#guard regulationEffective { roadPrivate := true, roadInCity := true, signsPosted := true, cityHasPublicStreets := true } == false
#guard regulationEffective {} == false
#guard regulationEffective { roadPrivate := true, roadInCity := true, cityHasPublicStreets := true } == false
#guard regulationEffective { signsPosted := true } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- all conditions met (P01 P02): private road in city, signs posted, city has no public streets
#guard (regulationEffective {roadPrivate := true, roadInCity := true, signsPosted := true, cityHasPublicStreets := false} == true)

-- signs not posted (P01): not effective until signs are posted
#guard (regulationEffective {roadPrivate := true, roadInCity := true, signsPosted := false, cityHasPublicStreets := false} == false)

-- city has public streets (P02): section does not apply to cities with publicly maintained streets
#guard (regulationEffective {roadPrivate := true, roadInCity := true, signsPosted := true, cityHasPublicStreets := true} == false)

-- public streets and no signs (P01 P02): both bars
#guard (regulationEffective {roadPrivate := true, roadInCity := true, signsPosted := false, cityHasPublicStreets := true} == false)

-- road not private (P01): section covers only privately owned and maintained roads
#guard (regulationEffective {roadPrivate := false, roadInCity := true, signsPosted := true, cityHasPublicStreets := false} == false)

-- road outside city (P01): road must be within the city boundary
#guard (regulationEffective {roadPrivate := true, roadInCity := false, signsPosted := true, cityHasPublicStreets := false} == false)

-- all defaults (P01): nothing satisfied
#guard (regulationEffective {} == false)

-- private only (P01): not in city, no signs
#guard (regulationEffective {roadPrivate := true} == false)

-- not private, not in city, signs (P01): road not covered
#guard (regulationEffective {roadPrivate := false, roadInCity := false, signsPosted := true} == false)

-- private in city no signs no public streets defaults (P01): signs not posted
#guard (regulationEffective {roadPrivate := true, roadInCity := true} == false)

-- public road in city with public streets (P01 P02): not private and P02 excludes
#guard (regulationEffective {roadPrivate := false, roadInCity := true, signsPosted := true, cityHasPublicStreets := true} == false)

-- outside city, public streets (P01 P02): outside city and P02 excludes
#guard (regulationEffective {roadPrivate := true, roadInCity := false, signsPosted := true, cityHasPublicStreets := true} == false)

end CaliforniaLaw.VEH.S21107
