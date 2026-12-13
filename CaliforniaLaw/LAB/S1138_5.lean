/-!
# Labor Code § 1138.5

Status: **passed**

## The law

Stats. 1999, Ch. 616, Sec. 1 (AB 1268, 1999-00 session). In force from 2000-01-01.

**P01** Sections 1138.1, 1138.2, and 1138.3 shall not apply to any peace officer as defined in Chapter 4.5 (commencing with Section 830) of Title 3 of Part 2 of the Penal Code.
-/

/-!
## Points a checker marked as unclear or missing

- For a non-peace-officer, the code returns true, meaning sections 1138.1-1138.3 apply. P01 only removes peace officers from their scope. Whether those sections actually reach a given non-officer depends on the sections themselves. 'Not excluded by this section' is a fair reading of the output.
- The model has no way to ask about any section other than 1138.1-1138.3, such as 1138.4. Those sections are unaffected by P01. The model simply does not cover them, so no wrong answer results.
-/

namespace CaliforniaLaw.LAB.S1138_5

structure Case where
  /-- True if the person is a peace officer as defined in Chapter 4.5 (commencing with Section 830) of Title 3 of Part 2 of the Penal Code (P01). Decided by that chapter; one yes/no field. -/
  isPeaceOfficer : Bool := false
  deriving DecidableEq, Repr

/-- True if Labor Code Sections 1138.1, 1138.2 and 1138.3 apply to this person (P01). Does NOT cover what those sections require. -/
-- "Sections 1138.1, 1138.2, and 1138.3 shall not apply to any peace officer as defined in Chapter 4.5 ..."
def sectionsApply (c : Case) : Bool := !c.isPeaceOfficer

#guard sectionsApply {} == true
#guard sectionsApply { isPeaceOfficer := true } == false
#guard sectionsApply { isPeaceOfficer := false } == true
#guard (sectionsApply { isPeaceOfficer := true }) != (sectionsApply {})
#guard sectionsApply { isPeaceOfficer := true } == !(sectionsApply {})
#guard (sectionsApply { isPeaceOfficer := false }) == (sectionsApply {})
#guard sectionsApply { isPeaceOfficer := true } == false
#guard sectionsApply { isPeaceOfficer := false } == true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- peace officer (P01): sections shall not apply to any peace officer
#guard (sectionsApply {isPeaceOfficer := true} == false)

-- not a peace officer (P01): exclusion only covers peace officers
#guard (sectionsApply {isPeaceOfficer := false} == true)

-- default case (P01): default is not a peace officer
#guard (sectionsApply {} == true)

-- peace officer via decide (P01): excluded
#guard (decide (sectionsApply {isPeaceOfficer := true} = false))

-- non-officer via decide (P01): not excluded
#guard (decide (sectionsApply {isPeaceOfficer := false} = true))

-- peace officer negated (P01): excluded
#guard (!(sectionsApply {isPeaceOfficer := true}))

-- non-officer direct (P01): not excluded
#guard (sectionsApply {isPeaceOfficer := false})

-- peace officer not true (P01): excluded
#guard (sectionsApply ({isPeaceOfficer := true} : Case) != true)

-- both together (P01): only peace officers excluded
#guard ((sectionsApply {isPeaceOfficer := true} == false) && (sectionsApply {isPeaceOfficer := false} == true))

-- results differ (P01): status as peace officer decides
#guard (sectionsApply {isPeaceOfficer := true} != sectionsApply {isPeaceOfficer := false})

-- default is negation of status (P01): applies exactly when not a peace officer
#guard (sectionsApply ({} : Case) == !(({} : Case).isPeaceOfficer))

-- officer is negation of status (P01): applies exactly when not a peace officer
#guard (sectionsApply ({isPeaceOfficer := true} : Case) == !(({isPeaceOfficer := true} : Case).isPeaceOfficer))

end CaliforniaLaw.LAB.S1138_5
