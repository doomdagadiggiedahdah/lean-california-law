/-!
# Vehicle Code § 21950.5

Status: **passed**

## The law

Stats. 2000, Ch. 833, Sec. 9 (AB 2522, 1999-00 session). In force from 2001-01-01.

**P01** (a) An existing marked crosswalk may not be removed unless notice and opportunity to be heard is provided to the public not less than 30 days prior to the scheduled date of removal.

**P02** In addition to any other public notice requirements, the notice of proposed removal shall be posted at the crosswalk identified for removal.

**P03** (b) The notice required by subdivision (a) shall include, but is not limited to, notification to the public of both of the following:

**P04** (1) That the public may provide input relating to the scheduled removal.

**P05** (2) The form and method of providing the input authorized by paragraph (1).
-/

/-!
## Choices made where the text is open

- If the crosswalk is not an existing marked crosswalk, I return true, because this section then restricts nothing. Is that the intended meaning of the result?
- The text does not say how the 30 days are counted (calendar days, whether the notice day counts). I use the supplied day count and require at least 30.
- What counts as a real "opportunity to be heard" is left to a court; I rely on the yes/no field noticeAndOpportunityProvided.
- "In addition to any other public notice requirements" means other laws may add more conditions; those are not modelled.
-/

/-!
## Points a checker marked as unclear or missing

- The 30-day test is 30 <= days, so exactly 30 days is enough. That matches 'not less than 30 days'.
- noticeDaysBeforeRemoval is one number for both the notice and the opportunity to be heard. P01 attaches the 30-day timing to both.
-/

namespace CaliforniaLaw.VEH.S21950_5

/-- A proposed removal of a marked crosswalk (P01-P05). -/
structure Case where
  /-- The crosswalk is an existing marked crosswalk (P01). -/
  existingMarkedCrosswalk : Bool := true
  /-- Public notice and opportunity to be heard were provided (P01). -/
  noticeAndOpportunityProvided : Bool := false
  /-- Days between the notice and the scheduled removal date (P01). -/
  noticeDaysBeforeRemoval : Nat := 0
  /-- The notice of proposed removal was posted at the crosswalk (P02). -/
  noticePostedAtCrosswalk : Bool := false
  /-- The notice tells the public it may give input on the removal (P04). -/
  noticeSaysPublicMayGiveInput : Bool := false
  /-- The notice states the form and method of giving that input (P05). -/
  noticeStatesFormAndMethod : Bool := false
  deriving DecidableEq, Repr

/-- True if the crosswalk may be removed as far as this section goes: notice and opportunity to be heard given at least 30 days
before the scheduled removal, posted at the crosswalk, and including both required items (P01-P05). Does not cover other laws. -/
/- "An existing marked crosswalk may not be removed unless notice and opportunity to be heard is provided
   to the public not less than 30 days prior to the scheduled date of removal. ... the notice of proposed
   removal shall be posted at the crosswalk ... The notice ... shall include ... (1) That the public may
   provide input ... (2) The form and method of providing the input."
   Reading: if the crosswalk is not an existing marked crosswalk, this section restricts nothing (true). -/
def removalAllowed (c : Case) : Bool :=
  !c.existingMarkedCrosswalk
  || (c.noticeAndOpportunityProvided
      && decide (30 ≤ c.noticeDaysBeforeRemoval)
      && c.noticePostedAtCrosswalk
      && c.noticeSaysPublicMayGiveInput
      && c.noticeStatesFormAndMethod)

#guard removalAllowed { noticeAndOpportunityProvided := true, noticeDaysBeforeRemoval := 30, noticePostedAtCrosswalk := true, noticeSaysPublicMayGiveInput := true, noticeStatesFormAndMethod := true }
#guard !(removalAllowed { noticeAndOpportunityProvided := true, noticeDaysBeforeRemoval := 29, noticePostedAtCrosswalk := true, noticeSaysPublicMayGiveInput := true, noticeStatesFormAndMethod := true })
#guard removalAllowed { noticeAndOpportunityProvided := true, noticeDaysBeforeRemoval := 31, noticePostedAtCrosswalk := true, noticeSaysPublicMayGiveInput := true, noticeStatesFormAndMethod := true }
#guard !(removalAllowed { noticeAndOpportunityProvided := false, noticeDaysBeforeRemoval := 60, noticePostedAtCrosswalk := true, noticeSaysPublicMayGiveInput := true, noticeStatesFormAndMethod := true })
#guard !(removalAllowed { noticeAndOpportunityProvided := true, noticeDaysBeforeRemoval := 60, noticePostedAtCrosswalk := false, noticeSaysPublicMayGiveInput := true, noticeStatesFormAndMethod := true })
#guard !(removalAllowed { noticeAndOpportunityProvided := true, noticeDaysBeforeRemoval := 60, noticePostedAtCrosswalk := true, noticeSaysPublicMayGiveInput := false, noticeStatesFormAndMethod := true })
#guard !(removalAllowed { noticeAndOpportunityProvided := true, noticeDaysBeforeRemoval := 60, noticePostedAtCrosswalk := true, noticeSaysPublicMayGiveInput := true, noticeStatesFormAndMethod := false })
#guard removalAllowed { existingMarkedCrosswalk := false }
#guard !(removalAllowed {})

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- all met, exactly 30 days (P01 P02 P04 P05): not less than 30 days
#guard (removalAllowed {noticeAndOpportunityProvided := true, noticeDaysBeforeRemoval := 30, noticePostedAtCrosswalk := true, noticeSaysPublicMayGiveInput := true, noticeStatesFormAndMethod := true} == true)

-- 29 days (P01): less than 30 days
#guard (removalAllowed {noticeAndOpportunityProvided := true, noticeDaysBeforeRemoval := 29, noticePostedAtCrosswalk := true, noticeSaysPublicMayGiveInput := true, noticeStatesFormAndMethod := true} == false)

-- 31 days (P01): more than 30 days
#guard (removalAllowed {noticeAndOpportunityProvided := true, noticeDaysBeforeRemoval := 31, noticePostedAtCrosswalk := true, noticeSaysPublicMayGiveInput := true, noticeStatesFormAndMethod := true} == true)

-- 90 days (P01): well over 30 days
#guard (removalAllowed {noticeAndOpportunityProvided := true, noticeDaysBeforeRemoval := 90, noticePostedAtCrosswalk := true, noticeSaysPublicMayGiveInput := true, noticeStatesFormAndMethod := true} == true)

-- no notice provided (P01): notice and hearing required
#guard (removalAllowed {noticeAndOpportunityProvided := false, noticeDaysBeforeRemoval := 30, noticePostedAtCrosswalk := true, noticeSaysPublicMayGiveInput := true, noticeStatesFormAndMethod := true} == false)

-- not posted at crosswalk (P02): must be posted at crosswalk
#guard (removalAllowed {noticeAndOpportunityProvided := true, noticeDaysBeforeRemoval := 30, noticePostedAtCrosswalk := false, noticeSaysPublicMayGiveInput := true, noticeStatesFormAndMethod := true} == false)

-- no input statement (P04): item (1) missing
#guard (removalAllowed {noticeAndOpportunityProvided := true, noticeDaysBeforeRemoval := 30, noticePostedAtCrosswalk := true, noticeSaysPublicMayGiveInput := false, noticeStatesFormAndMethod := true} == false)

-- no form and method (P05): item (2) missing
#guard (removalAllowed {noticeAndOpportunityProvided := true, noticeDaysBeforeRemoval := 30, noticePostedAtCrosswalk := true, noticeSaysPublicMayGiveInput := true, noticeStatesFormAndMethod := false} == false)

-- defaults (P01): no notice at all
#guard (removalAllowed {} == false)

-- 29 days and not posted (P01 P02): two failures
#guard (removalAllowed {noticeAndOpportunityProvided := true, noticeDaysBeforeRemoval := 29, noticePostedAtCrosswalk := false, noticeSaysPublicMayGiveInput := true, noticeStatesFormAndMethod := true} == false)

-- not an existing marked crosswalk (P01): section restricts only removal of existing marked crosswalks
#guard (removalAllowed {existingMarkedCrosswalk := false} == true)

-- 30 days, both items missing (P03 P04 P05): both items required
#guard (removalAllowed {noticeAndOpportunityProvided := true, noticeDaysBeforeRemoval := 30, noticePostedAtCrosswalk := true} == false)

end CaliforniaLaw.VEH.S21950_5
