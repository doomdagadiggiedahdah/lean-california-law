/-!
# Vehicle Code § 22854.5

Status: **passed**

## The law

Stats. 2003, Ch. 622, Sec. 1 (AB 616, 2003-04 session). In force from 2004-01-01.

**P01** Whenever an officer or employee of a public agency directs the storage of a vehicle under this chapter, the officer, employee, or agency directing that storage may notify the National Law Enforcement Telecommunication System by transmitting by any means available, including, but not limited to, electronic means, the vehicle identification number, the information listed in paragraphs (1), (2), and (3) of subdivision (b) of Section 22852, and the information described under Section 22853.
-/

/-!
## Choices made where the text is open

- "Directs the storage ... under this chapter": the header's two facts are taken as both required. The "chapter" is not named in the section text.
- The section says "may", so it is modelled only as a permission, never as a duty.
-/

namespace CaliforniaLaw.VEH.S22854_5

/-- Facts about a vehicle storage. -/
structure Case where
  /-- The storage was directed by an officer or employee of a public agency (P01). -/
  directedByPublicAgencyOfficial : Bool := false
  /-- The storage was directed under this chapter (P01). -/
  directedUnderThisChapter : Bool := false
  deriving DecidableEq, Repr

/-- True if the officer, employee or agency directing the storage is permitted (not required) to notify the National Law Enforcement Telecommunication System with the VIN and the Section 22852(b)(1)-(3) and 22853 information (P01). Does NOT say any duty exists or what happens if it is not done. -/
-- "Whenever an officer or employee of a public agency directs the storage of a vehicle under this
-- chapter, the officer, employee, or agency directing that storage may notify the National Law
-- Enforcement Telecommunication System ..."
def mayNotifyNLETS (c : Case) : Bool :=
  c.directedByPublicAgencyOfficial && c.directedUnderThisChapter

#guard mayNotifyNLETS { directedByPublicAgencyOfficial := true, directedUnderThisChapter := true } = true
#guard mayNotifyNLETS { directedByPublicAgencyOfficial := true, directedUnderThisChapter := false } = false
#guard mayNotifyNLETS { directedByPublicAgencyOfficial := false, directedUnderThisChapter := true } = false
#guard mayNotifyNLETS {} = false
#guard mayNotifyNLETS { directedUnderThisChapter := true } = false
#guard mayNotifyNLETS { directedByPublicAgencyOfficial := true } = false
#guard mayNotifyNLETS { directedByPublicAgencyOfficial := true, directedUnderThisChapter := true } != false
#guard (mayNotifyNLETS {} || mayNotifyNLETS { directedByPublicAgencyOfficial := true, directedUnderThisChapter := true }) = true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- public official directs storage under chapter (P01): both conditions of 'whenever' clause met; may notify
#guard (mayNotifyNLETS {directedByPublicAgencyOfficial := true, directedUnderThisChapter := true} == true)

-- not public official (P01): storage must be directed by public agency officer or employee
#guard (mayNotifyNLETS {directedByPublicAgencyOfficial := false, directedUnderThisChapter := true} == false)

-- not under this chapter (P01): storage must be under this chapter
#guard (mayNotifyNLETS {directedByPublicAgencyOfficial := true, directedUnderThisChapter := false} == false)

-- neither condition (P01): no condition met
#guard (mayNotifyNLETS {} == false)

-- both met, decide form (P01): permission granted
#guard (decide (mayNotifyNLETS {directedByPublicAgencyOfficial := true, directedUnderThisChapter := true} = true))

-- neither met, explicit false fields (P01): no condition met
#guard (mayNotifyNLETS {directedByPublicAgencyOfficial := false, directedUnderThisChapter := false} == false)

-- official only, negated (P01): chapter condition missing
#guard (!mayNotifyNLETS {directedByPublicAgencyOfficial := true})

-- chapter only, negated (P01): official condition missing
#guard (!mayNotifyNLETS {directedUnderThisChapter := true})

-- both met vs official only differ (P01): chapter condition matters
#guard (mayNotifyNLETS {directedByPublicAgencyOfficial := true, directedUnderThisChapter := true} != mayNotifyNLETS {directedByPublicAgencyOfficial := true})

-- both met vs chapter only differ (P01): official condition matters
#guard (mayNotifyNLETS {directedByPublicAgencyOfficial := true, directedUnderThisChapter := true} != mayNotifyNLETS {directedUnderThisChapter := true})

-- single-condition cases agree (P01): both lack a required condition, both false
#guard (mayNotifyNLETS {directedByPublicAgencyOfficial := true} == mayNotifyNLETS {directedUnderThisChapter := true})

-- both met, and-form (P01): permission only when both met
#guard (mayNotifyNLETS {directedByPublicAgencyOfficial := true, directedUnderThisChapter := true} && !mayNotifyNLETS {})

end CaliforniaLaw.VEH.S22854_5
