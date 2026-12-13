/-!
# Vehicle Code § 21455.6

Status: **passed**

## The law

Stats. 2003, Ch. 511, Sec. 2 (AB 1022, 2003-04 session). In force from 2004-01-01.

**P01** (a) A city council or county board of supervisors shall conduct a public hearing on the proposed use of an automated enforcement system authorized under Section 21455.5 prior to authorizing the city or county to enter into a contract for the use of the system.

**P02** (b) (1) The activities listed in subdivision (c) of Section 21455.5 that relate to the operation of an automated enforcement system may be contracted out by the city or county, except that the activities listed in paragraph (1) of, and subparagraphs (A), (D), (E), or (F) of paragraph (2) of, subdivision (c) of Section 21455.5 may not be contracted out to the manufacturer or supplier of the automated enforcement system.

**P03** (2) Paragraph (1) does not apply to a contract that was entered into by a city or county and a manufacturer or supplier of automated enforcement equipment before January 1, 2004, unless that contract is renewed, extended, or amended on or after January 1, 2004.

**P04** (c) The authorization in Section 21455.5 to use automated enforcement systems does not authorize the use of photo radar for speed enforcement purposes by any jurisdiction.
-/

/-!
## Points a checker marked as unclear or missing

- only the LAST renewal/extension/amendment date is recorded. If the last one is before 2004, none happened on or after it, so this is sufficient.
- P03 refers to a contract 'with a manufacturer or supplier of automated enforcement equipment'. The code uses one contractorIsManufacturerOrSupplier flag for both P02 and P03, which is a fair merge.
- P04 (photo radar not authorized for speed enforcement) has no fact or output.
-/

namespace CaliforniaLaw.VEH.S21455_6

/-- A calendar date. -/
structure Date where
  /-- Year. -/
  year : Nat := 0
  /-- Month, 1-12. -/
  month : Nat := 1
  /-- Day of month. -/
  day : Nat := 1
  deriving DecidableEq, Repr

/-- Which activity listed in Section 21455.5(c) is being contracted out (P02). -/
inductive Activity where
  /-- Paragraph (1) of subdivision (c) of Section 21455.5. -/
  | para1
  /-- Subparagraph (A) of paragraph (2). -/
  | para2A
  /-- Subparagraph (B) of paragraph (2). -/
  | para2B
  /-- Subparagraph (C) of paragraph (2). -/
  | para2C
  /-- Subparagraph (D) of paragraph (2). -/
  | para2D
  /-- Subparagraph (E) of paragraph (2). -/
  | para2E
  /-- Subparagraph (F) of paragraph (2). -/
  | para2F
  /-- Any other activity listed in subdivision (c) that relates to operating the system. -/
  | otherListed
  deriving DecidableEq, Repr

/-- A city or county automated enforcement system matter. -/
structure Case where
  /-- True if the city council or county board of supervisors held a public hearing on the proposed use before authorizing the contract (P01). -/
  publicHearingHeld : Bool := false
  /-- The activity proposed to be contracted out (P02). -/
  activity : Activity := Activity.otherListed
  /-- True if the contractor is the manufacturer or supplier of the automated enforcement system (P02). -/
  contractorIsManufacturerOrSupplier : Bool := false
  /-- Date the contract was entered into (P03). -/
  contractDate : Date := {}
  /-- Date the contract was last renewed, extended or amended, if ever (P03). -/
  lastRenewedExtendedAmended : Option Date := none
  deriving DecidableEq, Repr

/-- True if the city or county may authorize entering into a contract for the system: only after a public hearing (P01). Does NOT cover other requirements of Section 21455.5. -/
/- (a) "A city council or county board of supervisors shall conduct a public hearing on the
   proposed use of an automated enforcement system ... prior to authorizing the city or county
   to enter into a contract for the use of the system." -/
def mayAuthorizeContract (c : Case) : Bool := c.publicHearingHeld

/-- Activities that may not go to the manufacturer or supplier: paragraph (1) and
subparagraphs (A), (D), (E), (F) of paragraph (2). -/
def isRestrictedActivity (a : Activity) : Bool :=
  match a with
  | Activity.para1 => true
  | Activity.para2A => true
  | Activity.para2D => true
  | Activity.para2E => true
  | Activity.para2F => true
  | Activity.para2B => false
  | Activity.para2C => false
  | Activity.otherListed => false

/-- Contract entered before 2004-01-01 and not renewed, extended or amended on or after it. -/
def grandfathered (c : Case) : Bool :=
  decide (c.contractDate.year < 2004) &&
    (match c.lastRenewedExtendedAmended with
     | none => true
     | some d => decide (d.year < 2004))

/-- True if the activity may be contracted out to this contractor: allowed generally, but para (1) and (2)(A),(D),(E),(F) activities may not go to the manufacturer or supplier, unless the contract was entered into before January 1, 2004 and not renewed, extended or amended on or after that date (P02, P03). Does NOT cover photo radar, which P04 says is not authorized for speed enforcement. -/
/- (b)(1) "The activities listed in subdivision (c) of Section 21455.5 ... may be contracted out
   by the city or county, except that the activities listed in paragraph (1) of, and
   subparagraphs (A), (D), (E), or (F) of paragraph (2) of, subdivision (c) ... may not be
   contracted out to the manufacturer or supplier".
   (2) "Paragraph (1) does not apply to a contract that was entered into ... before January 1,
   2004, unless that contract is renewed, extended, or amended on or after January 1, 2004." -/
def mayContractOut (c : Case) : Bool :=
  !(c.contractorIsManufacturerOrSupplier && isRestrictedActivity c.activity && !grandfathered c)

-- Tests
#guard mayAuthorizeContract ({ publicHearingHeld := true } : Case) == true
#guard mayAuthorizeContract ({} : Case) == false
#guard mayContractOut ({ activity := Activity.para1, contractorIsManufacturerOrSupplier := true, contractDate := { year := 2004, month := 1, day := 1 } } : Case) == false
#guard mayContractOut ({ activity := Activity.para1, contractorIsManufacturerOrSupplier := true, contractDate := { year := 2003, month := 12, day := 31 } } : Case) == true
#guard mayContractOut ({ activity := Activity.para1, contractorIsManufacturerOrSupplier := true, contractDate := { year := 2003, month := 12, day := 31 }, lastRenewedExtendedAmended := some { year := 2004, month := 1, day := 1 } } : Case) == false
#guard mayContractOut ({ activity := Activity.para1, contractorIsManufacturerOrSupplier := true, contractDate := { year := 2003, month := 6, day := 1 }, lastRenewedExtendedAmended := some { year := 2003, month := 12, day := 31 } } : Case) == true
#guard mayContractOut ({ activity := Activity.para2B, contractorIsManufacturerOrSupplier := true, contractDate := { year := 2005, month := 1, day := 1 } } : Case) == true
#guard mayContractOut ({ activity := Activity.para2F, contractorIsManufacturerOrSupplier := true, contractDate := { year := 2005, month := 1, day := 1 } } : Case) == false
#guard mayContractOut ({ activity := Activity.para1, contractorIsManufacturerOrSupplier := false, contractDate := { year := 2005, month := 1, day := 1 } } : Case) == true
#guard mayContractOut ({ activity := Activity.otherListed, contractorIsManufacturerOrSupplier := true, contractDate := { year := 2005, month := 1, day := 1 } } : Case) == true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- hearing held (P01): public hearing held before authorizing
#guard (mayAuthorizeContract {publicHearingHeld := true} == true)

-- no hearing (P01): hearing required before authorizing
#guard (mayAuthorizeContract {publicHearingHeld := false} == false)

-- other listed activity to manufacturer (P02): not one of the restricted activities
#guard (mayContractOut {activity := Activity.otherListed, contractorIsManufacturerOrSupplier := true, contractDate := {year := 2010, month := 5, day := 1}} == true)

-- para (1) to manufacturer, 2010 (P02): para (1) may not go to manufacturer
#guard (mayContractOut {activity := Activity.para1, contractorIsManufacturerOrSupplier := true, contractDate := {year := 2010, month := 5, day := 1}} == false)

-- 2A to manufacturer (P02): (A) restricted
#guard (mayContractOut {activity := Activity.para2A, contractorIsManufacturerOrSupplier := true, contractDate := {year := 2010, month := 5, day := 1}} == false)

-- 2B to manufacturer (P02): (B) not restricted
#guard (mayContractOut {activity := Activity.para2B, contractorIsManufacturerOrSupplier := true, contractDate := {year := 2010, month := 5, day := 1}} == true)

-- 2C to manufacturer (P02): (C) not restricted
#guard (mayContractOut {activity := Activity.para2C, contractorIsManufacturerOrSupplier := true, contractDate := {year := 2010, month := 5, day := 1}} == true)

-- 2D to manufacturer (P02): (D) restricted
#guard (mayContractOut {activity := Activity.para2D, contractorIsManufacturerOrSupplier := true, contractDate := {year := 2010, month := 5, day := 1}} == false)

-- 2E to manufacturer (P02): (E) restricted
#guard (mayContractOut {activity := Activity.para2E, contractorIsManufacturerOrSupplier := true, contractDate := {year := 2010, month := 5, day := 1}} == false)

-- 2F to manufacturer (P02): (F) restricted
#guard (mayContractOut {activity := Activity.para2F, contractorIsManufacturerOrSupplier := true, contractDate := {year := 2010, month := 5, day := 1}} == false)

-- para (1) to non-manufacturer (P02): restriction only bars the manufacturer or supplier
#guard (mayContractOut {activity := Activity.para1, contractorIsManufacturerOrSupplier := false, contractDate := {year := 2010, month := 5, day := 1}} == true)

-- para (1) to manufacturer, contract 2003-12-31, never changed (P02 P03): one day before Jan 1 2004; grandfathered
#guard (mayContractOut {activity := Activity.para1, contractorIsManufacturerOrSupplier := true, contractDate := {year := 2003, month := 12, day := 31}, lastRenewedExtendedAmended := (none : Option Date)} == true)

-- para (1) to manufacturer, contract 2004-01-01 (P02 P03): on Jan 1 2004 is not before it
#guard (mayContractOut {activity := Activity.para1, contractorIsManufacturerOrSupplier := true, contractDate := {year := 2004, month := 1, day := 1}} == false)

-- 2E to manufacturer, contract 2004-01-02 (P02 P03): after the cutoff
#guard (mayContractOut {activity := Activity.para2E, contractorIsManufacturerOrSupplier := true, contractDate := {year := 2004, month := 1, day := 2}} == false)

-- old contract renewed on 2004-01-01 (P03): renewed on or after Jan 1 2004 loses grandfathering
#guard (mayContractOut {activity := Activity.para1, contractorIsManufacturerOrSupplier := true, contractDate := {year := 2003, month := 6, day := 1}, lastRenewedExtendedAmended := some ({year := 2004, month := 1, day := 1} : Date)} == false)

-- old contract amended 2003-12-31 (P03): change was before Jan 1 2004
#guard (mayContractOut {activity := Activity.para2D, contractorIsManufacturerOrSupplier := true, contractDate := {year := 2003, month := 6, day := 1}, lastRenewedExtendedAmended := some ({year := 2003, month := 12, day := 31} : Date)} == true)

-- old contract extended 2010 (P03): extended after cutoff
#guard (mayContractOut {activity := Activity.para2F, contractorIsManufacturerOrSupplier := true, contractDate := {year := 2002, month := 3, day := 15}, lastRenewedExtendedAmended := some ({year := 2010, month := 7, day := 1} : Date)} == false)

-- old contract, unrestricted activity, renewed later (P02 P03): (B) never restricted
#guard (mayContractOut {activity := Activity.para2B, contractorIsManufacturerOrSupplier := true, contractDate := {year := 2002, month := 3, day := 15}, lastRenewedExtendedAmended := some ({year := 2010, month := 7, day := 1} : Date)} == true)

end CaliforniaLaw.VEH.S21455_6
