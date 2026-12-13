/-!
# Code of Civil Procedure § 413.40

Status: **passed**

## The law

Stats. 1971, Ch. 1661. In force from between 1971-01-01 and 1973-01-01 (exact day not in files).

**P01** Any service of summons which complies with the provisions of this chapter shall not be rendered invalid or ineffective because it was made by a person in violation of Chapter 16 (commencing with Section 22350) of Division 8 of the Business and Professions Code.
-/

/-!
## Points a checker marked as unclear or missing

- when there is no Ch. 16 violation, the output is still 1 if the service complies. The definition's doc reads 1 as 'not invalidated on that ground', and that holds trivially when there is no violation, so this is consistent.
-/

namespace CaliforniaLaw.CCP.S413_40

/-- A service of summons (P01). -/
structure Case where
  /-- The service of summons complies with the provisions of this chapter (Chapter of CCP containing 413.40) (P01). -/
  compliesWithChapter : Bool := false
  /-- The service was made by a person who is in violation of Chapter 16 (commencing with Section 22350) of Division 8 of the Business and Professions Code (P01). -/
  madeByPersonInViolationOfBPCChapter16 : Bool := false
  deriving DecidableEq, Repr

/-- Whether the service of summons is invalid or ineffective solely because it was made by a person in violation of BPC Chapter 16.
Answer 1 = it is NOT rendered invalid or ineffective on that ground (the service complies with the chapter);
0 = the section gives no such protection (the service does not comply with the chapter).
Does NOT cover other grounds of invalidity, or whether the service in fact complies with the chapter. -/
-- "Any service of summons which complies with the provisions of this chapter shall not be
-- rendered invalid or ineffective because it was made by a person in violation of Chapter 16
-- (commencing with Section 22350) of Division 8 of the Business and Professions Code."
def serviceSavedFromViolation (c : Case) : Nat :=
  if c.compliesWithChapter then 1 else 0

#guard serviceSavedFromViolation {} == 0
#guard serviceSavedFromViolation { compliesWithChapter := true } == 1
#guard serviceSavedFromViolation { compliesWithChapter := true, madeByPersonInViolationOfBPCChapter16 := true } == 1
#guard serviceSavedFromViolation { compliesWithChapter := false, madeByPersonInViolationOfBPCChapter16 := true } == 0
#guard serviceSavedFromViolation { compliesWithChapter := false, madeByPersonInViolationOfBPCChapter16 := false } == 0
#guard serviceSavedFromViolation { madeByPersonInViolationOfBPCChapter16 := true, compliesWithChapter := true } == 1
#guard serviceSavedFromViolation { compliesWithChapter := true, madeByPersonInViolationOfBPCChapter16 := false } == 1
#guard serviceSavedFromViolation { madeByPersonInViolationOfBPCChapter16 := false } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- complies, made by violator (P01): complying service not rendered invalid because made by a violator
#guard (serviceSavedFromViolation {compliesWithChapter := true, madeByPersonInViolationOfBPCChapter16 := true} == 1)

-- does not comply, made by violator (P01): protection only for service that complies with the chapter
#guard (serviceSavedFromViolation {compliesWithChapter := false, madeByPersonInViolationOfBPCChapter16 := true} == 0)

-- does not comply, no violation (P01): non-complying service gets no protection
#guard (serviceSavedFromViolation {compliesWithChapter := false, madeByPersonInViolationOfBPCChapter16 := false} == 0)

-- complies, no violation (P01): complying service is not invalid on the violation ground (header: 1 = complies)
#guard (serviceSavedFromViolation {compliesWithChapter := true, madeByPersonInViolationOfBPCChapter16 := false} == 1)

-- all defaults (P01): default is not complying
#guard (serviceSavedFromViolation {} == 0)

-- only complies set (P01): complying service
#guard (serviceSavedFromViolation {compliesWithChapter := true} == 1)

-- only violation set (P01): violation without compliance: no protection
#guard (serviceSavedFromViolation {madeByPersonInViolationOfBPCChapter16 := true} == 0)

-- violation does not change result when complying (P01): violation by the server does not render complying service invalid
#guard (serviceSavedFromViolation {compliesWithChapter := true, madeByPersonInViolationOfBPCChapter16 := true} == serviceSavedFromViolation {compliesWithChapter := true})

-- violation does not change result when not complying (P01): both lack compliance
#guard (serviceSavedFromViolation {madeByPersonInViolationOfBPCChapter16 := true} == serviceSavedFromViolation {})

-- compliance flips result for violator (P01): compliance is the deciding condition
#guard (serviceSavedFromViolation {compliesWithChapter := true, madeByPersonInViolationOfBPCChapter16 := true} != serviceSavedFromViolation {compliesWithChapter := false, madeByPersonInViolationOfBPCChapter16 := true})

-- decide form, complies violator (P01): saved
#guard (decide (serviceSavedFromViolation {compliesWithChapter := true, madeByPersonInViolationOfBPCChapter16 := true} = 1))

-- decide form, not complying violator (P01): not saved
#guard (decide (serviceSavedFromViolation {compliesWithChapter := false, madeByPersonInViolationOfBPCChapter16 := true} = 0))

end CaliforniaLaw.CCP.S413_40
