/-!
# Vehicle Code § 21054

Status: **passed**

## The law

Stats. 1959, Ch. 3. In force from between 1959-01-01 and 1961-01-01 (exact day not in files).

**P01** The provisions of this division do not apply to the duly authorized representatives of any public agency while actually engaged in performing any of the work described in Section 21053 but apply to such persons when traveling to and from such work.
-/

/-!
## Choices made where the text is open

- If a person is both actually performing Section 21053 work and traveling to or from it, I let "traveling" win, so the division applies. Is that right?
- A representative flagged both as actually performing Section 21053 work and as traveling to or from it at the same time: the exemption and the "traveling" rule collide, and the section does not say which wins.
-/

/-!
## Points a checker marked as unclear or missing

- The code treats travelingToOrFromWork=true as overriding actuallyPerformingSection21053Work=true. The two are close to mutually exclusive in fact, so letting 'apply when traveling' win is a fair reading.
- 'duly authorized' and 'public agency' are merged into one Bool. A non-public agency representative cannot be modelled separately, but the result is the same because the caller sets the Bool to false.
-/

namespace CaliforniaLaw.VEH.S21054

/-- Facts about a public agency representative and the Vehicle Code division (VEH 21054). -/
structure Case where
  /-- True if the person is a duly authorized representative of a public agency (P01). -/
  isAuthorizedAgencyRepresentative : Bool := false
  /-- True if the person is actually engaged in performing work described in Section 21053 (P01). -/
  actuallyPerformingSection21053Work : Bool := false
  /-- True if the person is traveling to or from such work (P01). -/
  travelingToOrFromWork : Bool := false
  deriving DecidableEq, Repr

/-- True if the provisions of this division apply to the person. It does NOT cover exceptions in other sections or whether a violation occurred. -/
-- "The provisions of this division do not apply to the duly authorized representatives of any
-- public agency while actually engaged in performing any of the work described in Section 21053
-- but apply to such persons when traveling to and from such work."
-- Reading: exempt only if representative AND actually performing the work; traveling restores
-- application (if both are true, traveling wins - plainest reading).
def divisionApplies (c : Case) : Bool :=
  !(c.isAuthorizedAgencyRepresentative && c.actuallyPerformingSection21053Work && !c.travelingToOrFromWork)

#guard divisionApplies {} == true
#guard divisionApplies { isAuthorizedAgencyRepresentative := true, actuallyPerformingSection21053Work := true } == false
#guard divisionApplies { isAuthorizedAgencyRepresentative := true, actuallyPerformingSection21053Work := true, travelingToOrFromWork := true } == true
#guard divisionApplies { isAuthorizedAgencyRepresentative := true } == true
#guard divisionApplies { actuallyPerformingSection21053Work := true } == true
#guard divisionApplies { isAuthorizedAgencyRepresentative := true, travelingToOrFromWork := true } == true
#guard divisionApplies { travelingToOrFromWork := true } == true
#guard divisionApplies { isAuthorizedAgencyRepresentative := true, actuallyPerformingSection21053Work := false, travelingToOrFromWork := false } == true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- rep actually performing 21053 work (P01): division does not apply to authorized representatives while actually engaged in the work
#guard (divisionApplies {isAuthorizedAgencyRepresentative := true, actuallyPerformingSection21053Work := true} == false)

-- rep performing, traveling explicitly false (P01): exemption while actually performing the work
#guard (divisionApplies {isAuthorizedAgencyRepresentative := true, actuallyPerformingSection21053Work := true, travelingToOrFromWork := false} == false)

-- rep traveling to or from work (P01): applies to such persons when traveling to and from such work
#guard (divisionApplies {isAuthorizedAgencyRepresentative := true, travelingToOrFromWork := true} == true)

-- rep traveling, performing explicitly false (P01): traveling is expressly covered
#guard (divisionApplies {isAuthorizedAgencyRepresentative := true, actuallyPerformingSection21053Work := false, travelingToOrFromWork := true} == true)

-- rep neither performing nor traveling (P01): exemption only while actually engaged in the work
#guard (divisionApplies {isAuthorizedAgencyRepresentative := true} == true)

-- non-rep performing the work (P01): exemption is only for duly authorized representatives of a public agency
#guard (divisionApplies {actuallyPerformingSection21053Work := true} == true)

-- non-rep traveling (P01): no exemption for non-representatives
#guard (divisionApplies {travelingToOrFromWork := true} == true)

-- non-rep performing and traveling (P01): no exemption for non-representatives
#guard (divisionApplies {actuallyPerformingSection21053Work := true, travelingToOrFromWork := true} == true)

-- default case (P01): not a representative, no exemption
#guard (divisionApplies {} == true)

-- non-rep neither explicit (P01): no exemption applies
#guard (divisionApplies {isAuthorizedAgencyRepresentative := false, actuallyPerformingSection21053Work := false, travelingToOrFromWork := false} == true)

-- performing vs traveling differ for rep (P01): exempt while working, covered while traveling
#guard (divisionApplies {isAuthorizedAgencyRepresentative := true, actuallyPerformingSection21053Work := true} != divisionApplies {isAuthorizedAgencyRepresentative := true, travelingToOrFromWork := true})

-- rep vs non-rep both performing differ (P01): only the representative is exempt
#guard (decide (divisionApplies {isAuthorizedAgencyRepresentative := true, actuallyPerformingSection21053Work := true} = false) && decide (divisionApplies {isAuthorizedAgencyRepresentative := false, actuallyPerformingSection21053Work := true} = true))

end CaliforniaLaw.VEH.S21054
