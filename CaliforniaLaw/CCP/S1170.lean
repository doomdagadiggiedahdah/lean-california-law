/-!
# Code of Civil Procedure § 1170

Status: **passed**

## The law

Stats. 2025, Ch. 299, Sec. 1 (AB 1384, 2025-26 session). In force from 2026-01-01.

**P01** (a) On or before the day fixed for their appearance, the defendant may appear and answer, demur, or move to strike any portion of the complaint.

**P02** (b) (1) Notwithstanding any other law, in any action under this chapter in which the defendant demurs or moves to strike the complaint or any portion thereof, the hearing on the motion shall be not less than five court days nor more than seven court days after the filing of the notice of motion.

**P03** All moving and supporting papers shall accompany the notice of the motion and shall be served in compliance with this section and Section 1010.6 or 1013.

**P04** (2) Notwithstanding paragraph (1), the court may order the hearing held on a later date upon the written stipulation of the parties.

**P05** In the case of a residential tenancy, the court, for good cause shown, may order the hearing held on a later date on notice prescribed by the court.

**P06** In the case of a commercial tenancy, the court, for good cause shown, may order the hearing held on a later date not to exceed 10 court days after the first date set for a hearing on the motion.

**P07** (c) An opposition and reply to an opposition may be made orally at the time of the hearing.

**P08** If a party seeks to have a written opposition considered in advance of the hearing, the written opposition shall be filed and served on or before the court day before the hearing.

**P09** Service shall be by personal delivery, electronic service, fax transmission, express mail, or other means consistent with Sections 1010, 1010.6, 1011, 1012, and 1013, and reasonably calculated to ensure delivery to the other party or parties no later than the close of business on the court day before the hearing.

**P10** The court, in its discretion, may consider written opposition filed later.
-/

/-!
## Choices made where the text is open

- Residential good cause: the court may set a later date with no stated limit; modelled as no fixed latest date (`none`).
- A stipulation is read as lifting the upper limit for both kinds of tenancy, even though the text says the court "may order" the later date; whether the court must approve is left open.
- Commercial good cause: "10 court days after the first date set" is read as first set date plus 10, counted from the filing of the notice of motion, so latest = firstHearingCourtDays + 10.
- Earliest date is always 5 court days, including where a later date is ordered; the text does not say whether a later order can also change the earliest date.
- If both a stipulation and good cause apply, the stipulation is taken to control (no limit).
- Whether the court may consider a late written opposition (P10) is a matter of court discretion and is not modelled.
- earliestHearingCourtDays when there is no demurrer or motion to strike: the five-day rule does not apply, and the header gives no "none" value for this function.
- Commercial good cause when the first hearing was set outside the 5-7 court day window (e.g. 8): whether the 10-day extension is counted from that improper date.
-/

/-!
## Points a checker marked as unclear or missing

- TenancyKind has only residential and commercial. A good-cause continuance in an action under the chapter that involves neither kind cannot be expressed. The text gives good-cause authority only for those two kinds.
-/

namespace CaliforniaLaw.CCP.S1170

/-- Kind of tenancy (P05, P06). -/
inductive TenancyKind where
  /-- Residential tenancy (P05). -/
  | residential
  /-- Commercial tenancy (P06). -/
  | commercial
  deriving DecidableEq, Repr

/-- Facts about a demurrer or motion to strike in an unlawful detainer action (CCP 1170). -/
structure Case where
  /-- True if the defendant demurs or moves to strike the complaint or a portion (P02). -/
  demurrerOrMotionToStrike : Bool := true
  /-- Kind of tenancy (P05, P06). -/
  tenancy : TenancyKind := .residential
  /-- True if the parties filed a written stipulation to a later hearing date (P04). -/
  writtenStipulationLater : Bool := false
  /-- True if the court found good cause to order a later hearing date (P05, P06). -/
  goodCauseLater : Bool := false
  /-- Court days after filing of the notice of motion on which the first hearing was set (P02, P06). -/
  firstHearingCourtDays : Nat := 5
  deriving DecidableEq, Repr

/-- Earliest permitted hearing, in court days after filing the notice of motion, when no later date was ordered (P02). -/
-- "the hearing on the motion shall be not less than five court days nor more than seven court
-- days after the filing of the notice of motion."
-- The earliest date is 5 in every case (a later ordered date only moves the upper limit).
def earliestHearingCourtDays (c : Case) : Nat := 5

/-- Latest permitted hearing, in court days after filing the notice of motion. `none` means no fixed limit in the section (stipulation, or residential good cause where the court sets the date; also if no demurrer/motion). Commercial good cause: 10 court days after the first set date (P06). Does NOT cover opposition deadlines. -/
-- "(2) Notwithstanding paragraph (1), the court may order the hearing held on a later date upon
-- the written stipulation of the parties." "In the case of a residential tenancy, the court, for
-- good cause shown, may order the hearing held on a later date on notice prescribed by the
-- court." "In the case of a commercial tenancy, the court, for good cause shown, may order the
-- hearing held on a later date not to exceed 10 court days after the first date set ..."
-- Stipulation (either tenancy) is checked first: no fixed limit.
def latestHearingCourtDays (c : Case) : Option Nat :=
  if !c.demurrerOrMotionToStrike then none
  else if c.writtenStipulationLater then none
  else if c.goodCauseLater then
    (match c.tenancy with
     | .residential => none
     | .commercial => some (c.firstHearingCourtDays + 10))
  else some 7

#guard earliestHearingCourtDays {} == 5
#guard latestHearingCourtDays {} == some 7
#guard latestHearingCourtDays { demurrerOrMotionToStrike := false } == none
#guard latestHearingCourtDays { writtenStipulationLater := true } == none
#guard latestHearingCourtDays { goodCauseLater := true } == none
#guard latestHearingCourtDays { tenancy := .commercial, goodCauseLater := true } == some 15
#guard latestHearingCourtDays { tenancy := .commercial, goodCauseLater := true, firstHearingCourtDays := 7 } == some 17
#guard latestHearingCourtDays { tenancy := .commercial } == some 7
#guard latestHearingCourtDays { tenancy := .commercial, writtenStipulationLater := true, goodCauseLater := true } == none
#guard earliestHearingCourtDays { tenancy := .commercial, goodCauseLater := true } == 5

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- earliest residential (P02): not less than five court days
#guard (earliestHearingCourtDays {} == 5)

-- earliest commercial (P02): not less than five court days
#guard (earliestHearingCourtDays {tenancy := TenancyKind.commercial} == 5)

-- earliest first set at 7 (P02): minimum does not depend on chosen date
#guard (earliestHearingCourtDays {firstHearingCourtDays := 7} == 5)

-- latest residential plain (P02): nor more than seven court days
#guard (latestHearingCourtDays {} == (some 7 : Option Nat))

-- latest commercial plain (P02): nor more than seven court days
#guard (latestHearingCourtDays {tenancy := TenancyKind.commercial} == (some 7 : Option Nat))

-- residential stipulation (P04): later date on written stipulation, no limit stated
#guard (latestHearingCourtDays {writtenStipulationLater := true} == (none : Option Nat))

-- commercial stipulation (P04): later date on written stipulation, no limit stated
#guard (latestHearingCourtDays {tenancy := TenancyKind.commercial, writtenStipulationLater := true} == (none : Option Nat))

-- residential good cause (P05): court sets notice, no fixed limit
#guard (latestHearingCourtDays {goodCauseLater := true} == (none : Option Nat))

-- commercial good cause first 5 (P06): 5 + 10
#guard (latestHearingCourtDays {tenancy := TenancyKind.commercial, goodCauseLater := true, firstHearingCourtDays := 5} == (some 15 : Option Nat))

-- commercial good cause first 6 (P06): 6 + 10
#guard (latestHearingCourtDays {tenancy := TenancyKind.commercial, goodCauseLater := true, firstHearingCourtDays := 6} == (some 16 : Option Nat))

-- commercial good cause first 7 (P06): 7 + 10
#guard (latestHearingCourtDays {tenancy := TenancyKind.commercial, goodCauseLater := true, firstHearingCourtDays := 7} == (some 17 : Option Nat))

-- commercial good cause plus stipulation (P04 P06): stipulation alone permits any later date
#guard (latestHearingCourtDays {tenancy := TenancyKind.commercial, goodCauseLater := true, writtenStipulationLater := true, firstHearingCourtDays := 5} == (none : Option Nat))

-- residential plain, first set 6 (P02): seven-day cap without later order
#guard (latestHearingCourtDays {firstHearingCourtDays := 6} == (some 7 : Option Nat))

-- commercial no good cause, first 6 (P02 P06): no good cause, seven-day cap
#guard (latestHearingCourtDays {tenancy := TenancyKind.commercial, goodCauseLater := false, firstHearingCourtDays := 6} == (some 7 : Option Nat))

-- no demurrer (P02): no motion hearing rule applies
#guard (latestHearingCourtDays {demurrerOrMotionToStrike := false} == (none : Option Nat))

end CaliforniaLaw.CCP.S1170
