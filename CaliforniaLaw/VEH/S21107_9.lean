/-!
# Vehicle Code § 21107.9

Status: **passed**

## The law

Stats. 2002, Ch. 284, Sec. 1 (SB 1556, 2001-02 session). In force from 2003-01-01.

**P01** (a) Any city or county, or city and county, may, by ordinance or resolution, find and declare that there are privately owned and maintained roads within a mobilehome park, as defined in Section 18214 of the Health and Safety Code, or within a manufactured housing community, as defined in Section 18801 of the Health and Safety Code, within the city or county, or city and county, that are generally not held open for use by the public for vehicular travel.

**P02** Upon enactment of the ordinance or resolution, the provisions of this code shall apply to the privately owned and maintained roads within a mobilehome park or manufactured housing community if appropriate signs are erected at the entrance or entrances to the mobilehome park or manufactured housing community of the size, shape, and color as to be readily legible during daylight hours from a distance of 100 feet, to the effect that the roads within the park or community are subject to the provisions of this code.

**P03** The city or county, or city and county, may impose reasonable conditions and may authorize the owners of the mobilehome park or manufactured housing community to erect traffic signs, markings, or devices which conform to the uniform standards and specifications adopted by the Department of Transportation.

**P04** (b) No ordinance or resolution shall be enacted unless there is first filed with the city or county a petition requested by the owner or owners of any privately owned and maintained roads within a mobilehome park or manufactured housing community, who are responsible for maintaining the roads.

**P05** (c) No ordinance or resolution shall be enacted without a public hearing thereon and 10 days’ prior written notice to all owners of the roads within a mobilehome park or manufactured housing community proposed to be subject to the ordinance or resolution.

**P06** At least seven days prior to the public hearing, the owner or manager of the mobilehome park or manufactured housing community shall post a written notice about the hearing in a conspicuous area in the park or community clubhouse, or if no clubhouse exists, in a conspicuous public place in the park or community.

**P07** (d) For purposes of this section, the prima facie speed limit on any road within a mobilehome park or manufactured housing community shall be 15 miles per hour.

**P08** This section does not preclude a mobilehome park or manufactured housing community from requesting a higher or lower speed limit if an engineering and traffic survey has been conducted within the community supporting that request.

**P09** (e) The department is not required to provide patrol or enforce any provision of this code on any privately owned and maintained road within a mobilehome park or manufactured housing community, except those provisions applicable to private property other than by action under this section.
-/

/-!
## Choices made where the text is open

- "10 days' prior written notice" is read as at least 10 days (10 passes, 9 fails). The text does not say how days are counted.
- "At least seven days" before the hearing, the owner or manager must post notice (P06). The header leaves it out as a fact, so a failure to post does not affect whether the code applies. The text does not say whether failing to post would make the ordinance invalid.
- Sign "size, shape, and color" is checked only through the single legibility distance (100 feet) in the header.
- The ordinance finding (P01) is not checked for the "generally not held open for use by the public" wording. It is taken as part of ordinanceEnacted.
- Reasonable conditions and Department of Transportation sign standards (P03) are optional ("may") and are not modelled.
- The text allows a survey-backed higher or lower limit but gives no bounds. Any value in force is accepted.
-/

/-!
## Points a checker marked as unclear or missing

- the 7-day clubhouse posting (P06) is left out of validity. The section imposes it as a duty on the owner or manager and does not tie it to enactment.
- a survey-backed limit 'in force' replaces 15 mph. The section only says such a request is not precluded, so modelling an adopted limit is a fair reading.
-/

namespace CaliforniaLaw.VEH.S21107_9

/-- Facts about a private road within a mobilehome park or manufactured housing community. -/
structure Case where
  /-- The road is privately owned and maintained and lies within a mobilehome park or manufactured housing community (as defined in the Health and Safety Code) in the city/county. Source: P01. -/
  roadInParkOrCommunity : Bool := false
  /-- The city/county enacted an ordinance or resolution finding the roads generally not held open to the public for vehicular travel. Source: P01, P02. -/
  ordinanceEnacted : Bool := false
  /-- Before enactment, a petition by the owner(s) responsible for maintaining the roads was filed. Source: P04. -/
  petitionFiledByOwner : Bool := false
  /-- A public hearing was held before enactment. Source: P05. -/
  publicHearingHeld : Bool := false
  /-- Days of prior written notice given to all owners of the roads before enactment. Source: P05. -/
  ownerNoticeDays : Nat := 0
  /-- Signs stating the roads are subject to the Vehicle Code are erected at all entrances. Source: P02. -/
  signsErectedAtEntrances : Bool := false
  /-- Distance in feet from which the signs are readily legible in daylight (size, shape, color). Source: P02. -/
  signLegibleFeet : Nat := 0
  /-- A different speed limit (mph) has actually been put in force for the road, on a request supported by an engineering and traffic survey that was conducted; none if no such limit is in force. A mere pending or denied request is none. Source: P07, P08. -/
  surveyBackedLimitInForceMph : Option Nat := none
  deriving DecidableEq, Repr

/-- True if the Vehicle Code applies to the private roads: ordinance enacted after a petition, a public hearing and at least 10 days' written notice to owners, and signs erected at entrances legible from at least 100 feet. The 7-day clubhouse posting duty (P06) is imposed on the owner/manager and the section does not say it affects validity, so it is not a fact here. Does NOT cover whether the Department must patrol/enforce (P09). -/
-- (a) "Upon enactment of the ordinance or resolution, the provisions of this code shall apply to the privately owned and maintained roads ... if appropriate signs are erected at the entrance or entrances ... readily legible during daylight hours from a distance of 100 feet"
-- (b) "No ordinance or resolution shall be enacted unless there is first filed with the city or county a petition requested by the owner or owners"
-- (c) "No ordinance or resolution shall be enacted without a public hearing thereon and 10 days' prior written notice to all owners of the roads"
def codeApplies (c : Case) : Bool :=
  c.roadInParkOrCommunity && c.ordinanceEnacted && c.petitionFiledByOwner
    && c.publicHearingHeld && decide (10 ≤ c.ownerNoticeDays)
    && c.signsErectedAtEntrances && decide (100 ≤ c.signLegibleFeet)

/-- Prima facie speed limit in miles per hour on the road: 15, unless a survey-backed different limit is in force. Meaningful only when the code applies. -/
-- (d) "the prima facie speed limit on any road within a mobilehome park or manufactured housing community shall be 15 miles per hour. This section does not preclude ... requesting a higher or lower speed limit if an engineering and traffic survey has been conducted"
def speedLimitMph (c : Case) : Nat :=
  match c.surveyBackedLimitInForceMph with
  | some n => n
  | none => 15

#guard codeApplies { roadInParkOrCommunity := true, ordinanceEnacted := true, petitionFiledByOwner := true, publicHearingHeld := true, ownerNoticeDays := 10, signsErectedAtEntrances := true, signLegibleFeet := 100 }
#guard !codeApplies { roadInParkOrCommunity := true, ordinanceEnacted := true, petitionFiledByOwner := true, publicHearingHeld := true, ownerNoticeDays := 9, signsErectedAtEntrances := true, signLegibleFeet := 100 }
#guard !codeApplies { roadInParkOrCommunity := true, ordinanceEnacted := true, petitionFiledByOwner := true, publicHearingHeld := true, ownerNoticeDays := 10, signsErectedAtEntrances := true, signLegibleFeet := 99 }
#guard codeApplies { roadInParkOrCommunity := true, ordinanceEnacted := true, petitionFiledByOwner := true, publicHearingHeld := true, ownerNoticeDays := 11, signsErectedAtEntrances := true, signLegibleFeet := 101 }
#guard !codeApplies { roadInParkOrCommunity := true, ordinanceEnacted := true, petitionFiledByOwner := false, publicHearingHeld := true, ownerNoticeDays := 10, signsErectedAtEntrances := true, signLegibleFeet := 100 }
#guard !codeApplies { roadInParkOrCommunity := true, ordinanceEnacted := true, petitionFiledByOwner := true, publicHearingHeld := false, ownerNoticeDays := 10, signsErectedAtEntrances := true, signLegibleFeet := 100 }
#guard !codeApplies { roadInParkOrCommunity := true, ordinanceEnacted := true, petitionFiledByOwner := true, publicHearingHeld := true, ownerNoticeDays := 10, signsErectedAtEntrances := false, signLegibleFeet := 100 }
#guard !codeApplies { roadInParkOrCommunity := true, ordinanceEnacted := false, petitionFiledByOwner := true, publicHearingHeld := true, ownerNoticeDays := 10, signsErectedAtEntrances := true, signLegibleFeet := 100 }
#guard !codeApplies { roadInParkOrCommunity := false, ordinanceEnacted := true, petitionFiledByOwner := true, publicHearingHeld := true, ownerNoticeDays := 10, signsErectedAtEntrances := true, signLegibleFeet := 100 }
#guard speedLimitMph {} == 15
#guard speedLimitMph { surveyBackedLimitInForceMph := some 25 } == 25
#guard speedLimitMph { surveyBackedLimitInForceMph := some 10 } == 10

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- all conditions met at limits (P01 P02 P04 P05): 10 days' notice and 100 feet legibility met exactly
#guard (codeApplies {roadInParkOrCommunity := true, ordinanceEnacted := true, petitionFiledByOwner := true, publicHearingHeld := true, ownerNoticeDays := 10, signsErectedAtEntrances := true, signLegibleFeet := 100} == true)

-- 9 days notice (P05): needs 10 days' prior notice
#guard (codeApplies {roadInParkOrCommunity := true, ordinanceEnacted := true, petitionFiledByOwner := true, publicHearingHeld := true, ownerNoticeDays := 9, signsErectedAtEntrances := true, signLegibleFeet := 100} == false)

-- 11 days notice (P05): more than 10 days
#guard (codeApplies {roadInParkOrCommunity := true, ordinanceEnacted := true, petitionFiledByOwner := true, publicHearingHeld := true, ownerNoticeDays := 11, signsErectedAtEntrances := true, signLegibleFeet := 100} == true)

-- signs legible at 99 feet (P02): must be legible from 100 feet
#guard (codeApplies {roadInParkOrCommunity := true, ordinanceEnacted := true, petitionFiledByOwner := true, publicHearingHeld := true, ownerNoticeDays := 10, signsErectedAtEntrances := true, signLegibleFeet := 99} == false)

-- signs legible at 101 feet (P02): legible beyond 100 feet
#guard (codeApplies {roadInParkOrCommunity := true, ordinanceEnacted := true, petitionFiledByOwner := true, publicHearingHeld := true, ownerNoticeDays := 10, signsErectedAtEntrances := true, signLegibleFeet := 101} == true)

-- no petition (P04): petition required first
#guard (codeApplies {roadInParkOrCommunity := true, ordinanceEnacted := true, petitionFiledByOwner := false, publicHearingHeld := true, ownerNoticeDays := 10, signsErectedAtEntrances := true, signLegibleFeet := 100} == false)

-- no public hearing (P05): hearing required
#guard (codeApplies {roadInParkOrCommunity := true, ordinanceEnacted := true, petitionFiledByOwner := true, publicHearingHeld := false, ownerNoticeDays := 10, signsErectedAtEntrances := true, signLegibleFeet := 100} == false)

-- no signs (P02): signs required
#guard (codeApplies {roadInParkOrCommunity := true, ordinanceEnacted := true, petitionFiledByOwner := true, publicHearingHeld := true, ownerNoticeDays := 10, signsErectedAtEntrances := false, signLegibleFeet := 100} == false)

-- no ordinance (P01 P02): applies upon enactment
#guard (codeApplies {roadInParkOrCommunity := true, ordinanceEnacted := false, petitionFiledByOwner := true, publicHearingHeld := true, ownerNoticeDays := 10, signsErectedAtEntrances := true, signLegibleFeet := 100} == false)

-- road not in park (P01): section covers roads within a park or community
#guard (codeApplies {roadInParkOrCommunity := false, ordinanceEnacted := true, petitionFiledByOwner := true, publicHearingHeld := true, ownerNoticeDays := 10, signsErectedAtEntrances := true, signLegibleFeet := 100} == false)

-- short notice and short sign distance (P02 P05): both fail
#guard (codeApplies {roadInParkOrCommunity := true, ordinanceEnacted := true, petitionFiledByOwner := true, publicHearingHeld := true, ownerNoticeDays := 9, signsErectedAtEntrances := true, signLegibleFeet := 99} == false)

-- default (P01): nothing done
#guard (codeApplies {} == false)

-- default speed limit (P07): prima facie 15 mph
#guard (speedLimitMph {} == 15)

-- full case, no survey limit (P07): 15 mph
#guard (speedLimitMph {roadInParkOrCommunity := true, ordinanceEnacted := true, petitionFiledByOwner := true, publicHearingHeld := true, ownerNoticeDays := 10, signsErectedAtEntrances := true, signLegibleFeet := 100, surveyBackedLimitInForceMph := none} == 15)

-- survey-backed higher limit (P08): higher limit supported by survey
#guard (speedLimitMph {surveyBackedLimitInForceMph := some 25} == 25)

-- survey-backed lower limit (P08): lower limit supported by survey
#guard (speedLimitMph {surveyBackedLimitInForceMph := some 10} == 10)

-- full case with survey limit 20 (P07 P08): limit in force
#guard (speedLimitMph {roadInParkOrCommunity := true, ordinanceEnacted := true, petitionFiledByOwner := true, publicHearingHeld := true, ownerNoticeDays := 10, signsErectedAtEntrances := true, signLegibleFeet := 100, surveyBackedLimitInForceMph := some 20} == 20)

end CaliforniaLaw.VEH.S21107_9
