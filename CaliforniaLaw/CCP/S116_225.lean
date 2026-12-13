/-!
# Code of Civil Procedure § 116.225

Status: **passed**

## The law

Stats. 2002, Ch. 247, Sec. 1 (AB 2949, 2001-02 session). In force from 2003-01-01.

**P01** An agreement entered into or renewed on or after January 1, 2003, establishing a forum outside of California for an action arising from an offer or provision of goods, services, property, or extensions of credit primarily for personal, family, or household purposes that is otherwise within the jurisdiction of a small claims court of this state is contrary to public policy and is void and unenforceable.
-/

/-!
## Choices made where the text is open

- If an agreement was entered into before 2003 and renewed on or after 2003, I treat it as void (either date qualifies). Please confirm.
-/

/-!
## Points a checker marked as unclear or missing

- renewedDate holds only the most recent renewal. That is enough, because any renewal on or after 2003 would be the most recent one or come before a later renewal that is also on or after 2003.
-/

namespace CaliforniaLaw.CCP.S116_225

/-- A calendar date. -/
structure Date where
  /-- Year. -/
  year : Nat := 0
  /-- Month, 1-12. -/
  month : Nat := 1
  /-- Day of month. -/
  day : Nat := 1
  deriving DecidableEq, Repr

/-- An agreement establishing a forum. -/
structure Case where
  /-- Date the agreement was entered into (P01). -/
  enteredDate : Date := {}
  /-- Date the agreement was most recently renewed, if ever (P01). -/
  renewedDate : Option Date := none
  /-- True if the agreement establishes a forum outside California (P01). -/
  forumOutsideCalifornia : Bool := false
  /-- True if the action arises from an offer or provision of goods, services, property, or extensions of credit primarily for personal, family, or household purposes (P01). -/
  primarilyPersonalFamilyHousehold : Bool := false
  /-- True if the action is otherwise within the jurisdiction of a California small claims court (P01). -/
  withinSmallClaimsJurisdiction : Bool := false
  deriving DecidableEq, Repr

/-- On or after January 1, 2003 (any date in year 2003 or later is on or after it). -/
def onOrAfter2003 (d : Date) : Bool := decide (2003 ≤ d.year)

/-- True if the forum agreement is void and unenforceable under P01 (entered into or renewed on or after January 1, 2003, and the other conditions hold). Does NOT cover other grounds of invalidity. -/
-- "An agreement entered into or renewed on or after January 1, 2003, establishing a forum
-- outside of California for an action arising from an offer or provision of goods, services,
-- property, or extensions of credit primarily for personal, family, or household purposes
-- that is otherwise within the jurisdiction of a small claims court of this state is contrary
-- to public policy and is void and unenforceable."
-- Entered OR renewed on/after the date suffices.
def forumAgreementVoid (c : Case) : Bool :=
  (onOrAfter2003 c.enteredDate ||
    (match c.renewedDate with
     | some r => onOrAfter2003 r
     | none => false)) &&
  c.forumOutsideCalifornia && c.primarilyPersonalFamilyHousehold && c.withinSmallClaimsJurisdiction

def d (y m dd : Nat) : Date := { year := y, month := m, day := dd }
def base : Case :=
  { forumOutsideCalifornia := true, primarilyPersonalFamilyHousehold := true,
    withinSmallClaimsJurisdiction := true }

#guard forumAgreementVoid { base with enteredDate := d 2003 1 1 } = true
#guard forumAgreementVoid { base with enteredDate := d 2002 12 31 } = false
#guard forumAgreementVoid { base with enteredDate := d 2002 12 31, renewedDate := some (d 2003 1 1) } = true
#guard forumAgreementVoid { base with enteredDate := d 2002 1 1, renewedDate := some (d 2002 12 31) } = false
#guard forumAgreementVoid { base with enteredDate := d 2010 5 5, forumOutsideCalifornia := false } = false
#guard forumAgreementVoid { base with enteredDate := d 2010 5 5, primarilyPersonalFamilyHousehold := false } = false
#guard forumAgreementVoid { base with enteredDate := d 2010 5 5, withinSmallClaimsJurisdiction := false } = false
#guard forumAgreementVoid { base with enteredDate := d 2010 5 5 } = true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- entered exactly 2003-01-01, all conditions (P01): on or after January 1, 2003
#guard (forumAgreementVoid {enteredDate := ⟨2003, 1, 1⟩, forumOutsideCalifornia := true, primarilyPersonalFamilyHousehold := true, withinSmallClaimsJurisdiction := true} == true)

-- entered 2002-12-31, never renewed (P01): one day before the cutoff, no renewal
#guard (forumAgreementVoid {enteredDate := ⟨2002, 12, 31⟩, forumOutsideCalifornia := true, primarilyPersonalFamilyHousehold := true, withinSmallClaimsJurisdiction := true} == false)

-- entered 2003-01-02 (P01): after the cutoff
#guard (forumAgreementVoid {enteredDate := ⟨2003, 1, 2⟩, forumOutsideCalifornia := true, primarilyPersonalFamilyHousehold := true, withinSmallClaimsJurisdiction := true} == true)

-- entered 2002-12-01, never renewed (P01): before the cutoff
#guard (forumAgreementVoid {enteredDate := ⟨2002, 12, 1⟩, forumOutsideCalifornia := true, primarilyPersonalFamilyHousehold := true, withinSmallClaimsJurisdiction := true} == false)

-- entered 2002, renewed exactly 2003-01-01 (P01): renewed on or after January 1, 2003
#guard (forumAgreementVoid {enteredDate := ⟨2002, 12, 31⟩, renewedDate := some ⟨2003, 1, 1⟩, forumOutsideCalifornia := true, primarilyPersonalFamilyHousehold := true, withinSmallClaimsJurisdiction := true} == true)

-- entered 2002, renewed 2003-02-01 (P01): renewed after the cutoff
#guard (forumAgreementVoid {enteredDate := ⟨2002, 1, 1⟩, renewedDate := some ⟨2003, 2, 1⟩, forumOutsideCalifornia := true, primarilyPersonalFamilyHousehold := true, withinSmallClaimsJurisdiction := true} == true)

-- entered 2001, renewed 2002-12-31 (P01): neither entered nor renewed on or after the cutoff
#guard (forumAgreementVoid {enteredDate := ⟨2001, 5, 5⟩, renewedDate := some ⟨2002, 12, 31⟩, forumOutsideCalifornia := true, primarilyPersonalFamilyHousehold := true, withinSmallClaimsJurisdiction := true} == false)

-- forum inside California (P01): only forums outside California are covered
#guard (forumAgreementVoid {enteredDate := ⟨2010, 6, 15⟩, forumOutsideCalifornia := false, primarilyPersonalFamilyHousehold := true, withinSmallClaimsJurisdiction := true} == false)

-- not primarily personal/family/household (P01): consumer purpose required
#guard (forumAgreementVoid {enteredDate := ⟨2010, 6, 15⟩, forumOutsideCalifornia := true, primarilyPersonalFamilyHousehold := false, withinSmallClaimsJurisdiction := true} == false)

-- outside small claims jurisdiction (P01): action must otherwise be within small claims jurisdiction
#guard (forumAgreementVoid {enteredDate := ⟨2010, 6, 15⟩, forumOutsideCalifornia := true, primarilyPersonalFamilyHousehold := true, withinSmallClaimsJurisdiction := false} == false)

-- 2004 agreement, no other conditions (P01): date alone is not enough
#guard (forumAgreementVoid {enteredDate := ⟨2004, 1, 1⟩} == false)

-- 2020 agreement renewed 2021, all conditions (P01): all conditions met
#guard (forumAgreementVoid {enteredDate := ⟨2020, 3, 3⟩, renewedDate := some ⟨2021, 3, 3⟩, forumOutsideCalifornia := true, primarilyPersonalFamilyHousehold := true, withinSmallClaimsJurisdiction := true} == true)

end CaliforniaLaw.CCP.S116_225
