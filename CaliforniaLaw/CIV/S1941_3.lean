/-!
# Civil Code § 1941.3

Status: **passed with doubts**

## The law

Stats. 1997, Ch. 537, Sec. 1 (SB 548, 1997-98 session). In force from 1998-01-01.

**P01** (a) On and after July 1, 1998, the landlord, or his or her agent, of a building intended for human habitation shall do all of the following:

**P02** (1) Install and maintain an operable dead bolt lock on each main swinging entry door of a dwelling unit.

**P03** The dead bolt lock shall be installed in conformance with the manufacturer’s specifications and shall comply with applicable state and local codes including, but not limited to, those provisions relating to fire and life safety and
accessibility for the disabled.

**P04** When in the locked position, the bolt shall extend a minimum of 13 16 of an inch in length beyond the strike edge of the door and protrude into the doorjamb.

**P05** This section shall not apply to horizontal sliding doors.

**P06** Existing dead bolts of at least one-half inch in length shall satisfy the requirements of this section.

**P07** Existing locks with a thumb-turn deadlock that have a strike plate attached to the doorjamb and a latch bolt that is held in a vertical position by a guard bolt, a plunger, or an auxiliary mechanism shall also satisfy the requirements of this section.

**P08** These locks, however, shall be replaced with a dead bolt at least 13 16 of an inch in length the first time after July 1, 1998, that the lock requires repair or replacement.

**P09** Existing doors which cannot be equipped with dead bolt locks shall satisfy the requirements of this section if the door is equipped with a metal strap affixed horizontally across the midsection of the door with a dead bolt which extends 13 16 of an inch in length beyond the strike edge of the door and protrudes into the doorjamb.

**P10** Locks and security devices other than those described herein which are inspected and approved by an appropriate state or local government agency as providing adequate security shall satisfy the requirements of this section.

**P11** (2) Install and maintain operable window security or locking devices for windows that are designed to be opened.

**P12** Louvered windows, casement windows, and all windows more than 12 feet vertically or six feet horizontally from the ground, a roof, or any other
platform are excluded from this subdivision.

**P13** (3) Install locking mechanisms that comply with applicable fire and safety codes on the exterior doors that provide ingress or egress to common areas with access to dwelling units in multifamily developments.

**P14** This paragraph does not require the installation of a door or gate where none exists on January 1, 1998.

**P15** (b) The tenant shall be responsible for notifying the owner or his or her authorized agent when the tenant becomes aware of an inoperable dead bolt lock or window security or locking device in the dwelling unit.

**P16** The landlord, or his or her authorized agent, shall not be liable for a violation of subdivision (a) unless he or she fails to correct the violation within a reasonable time after he or she either has actual notice of a deficiency or receives notice of a deficiency.

**P17** (c) On and after July 1, 1998, the rights and remedies of tenant for a violation of this section by the landlord shall include those available pursuant to Sections 1942, 1942.4, and 1942.5, an action for breach of contract, and an action for injunctive relief pursuant to Section 526 of the Code of Civil Procedure.

**P18** Additionally, in an unlawful detainer action, after a default in the payment of rent, a tenant may raise the violation of this section as an affirmative defense and shall have a right to the remedies provided by Section 1174.2 of the Code of Civil Procedure.

**P19** (d) A violation of this section shall not broaden, limit, or otherwise affect the duty of care owed by a landlord pursuant to existing law, including any duty that may exist pursuant to Section 1714.

**P20** The delayed applicability of the requirements of subdivision (a) shall not affect a landlord’s duty to maintain the premises in safe condition.

**P21** (e) Nothing in this section shall be construed to affect any authority of any public entity that may otherwise exist to impose any additional security requirements upon a landlord.

**P22** (f) This section shall not apply to any building which has been designated as historically significant by an appropriate local, state, or federal governmental jurisdiction.

**P23** (g) Subdivisions (a) and (b) shall not apply to any building intended for human habitation which is managed, directly or indirectly, and controlled by the Department of Transportation.

**P24** This exemption shall not be construed to affect the duty of the Department of Transportation to maintain the premises of these buildings in a safe condition or abrogate any express or implied statement or promise of the Department of Transportation to provide secure premises.

**P25** Additionally,
this exemption shall not apply to residential dwellings acquired prior to July 1, 1997, by the Department of Transportation to complete construction of state highway routes 710 and 238 and related interchanges.
-/

/-!
## Doubts

- landlordLiable rests on the boolean hadViolation ('this item did not meet subdivision (a)') for each door, window and common door. Whether an item violates (a) is exactly what P02-P14 decide: bolt length, existing-lock grandfathering, the P08 replacement trigger, sliding-door, louvered/casement/height exclusions, the multifamily requirement for common doors, and P14. The field hands that conclusion to whoever fills it. landlordLiable then does not re-check the item-level rules that deficiencyCount applies. For example: A tenant reports that a casement window has no lock. The filler marks hadViolation=true, landlordNotified=true, correctedWithinReasonableTime=false. landlordLiable returns true, although P12 excludes casement windows, so there is no violation and no liability. The same happens with a horizontal sliding door (P05), or with a common door in a non-multifamily building.
-/

/-!
## Choices made where the text is open

- P08 "These locks": does it cover only the P07 thumb-turn deadlocks (modelled) or also the P06 existing dead bolts of half an inch?
- P12 "more than 12 feet vertically or six feet horizontally": modelled as excluded if EITHER distance is exceeded. Is that right?
- P07 thumb-turn deadlocks: modelled as needing deadBoltOperable (the maintain-operable duty) but not conformsToSpecsAndCodes. Is that right?
- P08 "first time after July 1, 1998 that the lock requires repair or replacement": after that, the thumb-turn lock is treated as needing a 13/16 inch bolt. Confirm.
- P09/P10: modelled as needing no operability or code-conformance check beyond the stated facts.
- P16: "reasonable time" and "receives notice" are supplied as a yes/no fact; a court decides them.
- Header may lack: whether P09 applies only to "existing" doors (no such field), and a field for whether the landlord had notice separate from the failure to correct.
- Window more than 12 feet vertically but within 6 feet horizontally (or the reverse): whether one distance over the limit excludes it, or both must be.
- Common-area door that did not exist on January 1, 1998 but exists now: whether P14 removes the locking duty for it.
- Existing dead bolt of 1/2 inch that is inoperable, or not installed to specs/codes: whether P06 still satisfies.
- Thumb-turn lock that needed repair: whether a violation exists before the replacement is done, or only once repaired without replacing.
-/

/-!
## Points a checker marked as unclear or missing

- window distances are whole feet, so a window 12.5 ft up cannot be expressed; boundary values at exactly 12 and 6 ft are handled correctly (not excluded).
- P08 'These locks' is applied only to the P07 thumb-turn locks, not to P06 existing dead bolts of at least 1/2 inch. That is a fair reading because of where the sentence sits.
- The P07 thumb-turn route does not require the lock to be operable. The text says such locks 'shall also satisfy' without saying more.
- Window distances are whole feet (Nat). For example, 12.5 feet vertically, which is excluded, cannot be expressed; the nearest values are 12 (covered) and 13 (excluded).
- The facts have no exemption for horizontal sliding doors beyond the door flag, and P05 says 'This section shall not apply', which the model treats as door-level. That is consistent.
-/

namespace CaliforniaLaw.CIV.S1941_3

/-- A calendar date. -/
structure Date where
  /-- Year. -/
  year : Nat := 0
  /-- Month 1-12. -/
  month : Nat := 1
  /-- Day 1-31. -/
  day : Nat := 1
  deriving DecidableEq, Repr

/-- One entry door of a dwelling unit (P02-P10). -/
structure Door where
  /-- P02: this is a main swinging entry door of a dwelling unit. -/
  isMainSwingingEntry : Bool := true
  /-- P05: this is a horizontal sliding door (exempt). -/
  isHorizontalSliding : Bool := false
  /-- P02: a dead bolt exists and is operable. -/
  deadBoltOperable : Bool := false
  /-- P03: installed per manufacturer's specifications and state/local codes (fire, life safety, disabled access). -/
  conformsToSpecsAndCodes : Bool := true
  /-- P04: length the bolt extends beyond the strike edge into the doorjamb, in sixteenths of an inch (13/16 inch = 13). -/
  boltLengthSixteenths : Nat := 0
  /-- P06: the dead bolt existed before July 1, 1998 (an "existing" dead bolt). -/
  existingDeadBolt : Bool := false
  /-- P07: an existing lock is a thumb-turn deadlock with strike plate on the jamb and latch bolt held vertical by a guard bolt, plunger or auxiliary mechanism. -/
  existingThumbTurnDeadlock : Bool := false
  /-- P08: the lock has required repair or replacement after July 1, 1998. -/
  lockRequiredRepairOrReplacementSinceJuly1998 : Bool := false
  /-- P09: the door cannot be equipped with a dead bolt lock. -/
  cannotTakeDeadBolt : Bool := false
  /-- P09: the door has a metal strap affixed horizontally across the midsection with a dead bolt extending at least 13/16 inch beyond the strike edge into the jamb. -/
  hasQualifyingMetalStrap : Bool := false
  /-- P10: another lock or security device approved by a state or local agency as providing adequate security. -/
  hasAgencyApprovedAlternative : Bool := false
  /-- P16: the landlord had actual notice (or received notice) of a deficiency and did not correct it within a reasonable time (a yes/no for the "reasonable time" question). -/
  notCorrectedWithinReasonableTimeAfterNotice : Bool := false
  deriving DecidableEq, Repr

/-- One window of a dwelling unit (P11-P12). -/
structure Window where
  /-- P11: the window is designed to be opened. -/
  designedToOpen : Bool := true
  /-- P12: louvered window (excluded). -/
  isLouvered : Bool := false
  /-- P12: casement window (excluded). -/
  isCasement : Bool := false
  /-- P12: vertical distance in feet from the ground, a roof or other platform (smallest such). -/
  verticalFeetFromPlatform : Nat := 0
  /-- P12: horizontal distance in feet from the ground, a roof or other platform (smallest such). -/
  horizontalFeetFromPlatform : Nat := 0
  /-- P11: operable security or locking device present. -/
  hasOperableLock : Bool := false
  /-- P16: landlord had notice and did not correct within a reasonable time (yes/no). -/
  notCorrectedWithinReasonableTimeAfterNotice : Bool := false
  deriving DecidableEq, Repr

/-- An exterior door giving ingress/egress to common areas with access to dwelling units, in a multifamily development (P13-P14). -/
structure CommonDoor where
  /-- P14: the door or gate existed on January 1, 1998. -/
  existedJan1998 : Bool := true
  /-- P13: it has a locking mechanism complying with applicable fire and safety codes. -/
  hasCompliantLock : Bool := false
  /-- P16: landlord had notice and did not correct within a reasonable time (yes/no). -/
  notCorrectedWithinReasonableTimeAfterNotice : Bool := false
  deriving DecidableEq, Repr

/-- Facts about one building and its landlord. -/
structure Case where
  /-- The date at which compliance is judged (P01: on and after July 1, 1998). -/
  asOf : Date := {}
  /-- P01: building intended for human habitation. -/
  intendedForHabitation : Bool := true
  /-- P22: designated historically significant by a local, state or federal government. -/
  historicallySignificant : Bool := false
  /-- P23: managed directly or indirectly and controlled by the Department of Transportation. -/
  managedByCaltrans : Bool := false
  /-- P25: dwelling acquired before July 1, 1997 by Caltrans to complete state routes 710 and 238 and related interchanges (removes the Caltrans exemption). -/
  caltransAcquiredForRoutes710And238 : Bool := false
  /-- P13: the building is a multifamily development. -/
  multifamily : Bool := false
  /-- P02-P10: main entry doors of dwelling units. -/
  doors : List Door := []
  /-- P11-P12: windows of dwelling units. -/
  windows : List Window := []
  /-- P13-P14: exterior common-area doors. -/
  commonDoors : List CommonDoor := []
  deriving DecidableEq, Repr

/- "(a) On and after July 1, 1998, the landlord ... of a building intended for human habitation shall do all of the following"
   "(f) This section shall not apply to any building which has been designated as historically significant"
   "(g) Subdivisions (a) and (b) shall not apply to any building ... managed ... and controlled by the Department of Transportation. ... this exemption shall not apply to residential dwellings acquired prior to July 1, 1997, by the Department of Transportation to complete construction of state highway routes 710 and 238" -/
def sectionApplies (c : Case) : Bool :=
  (decide (1998 < c.asOf.year) || (c.asOf.year == 1998 && decide (7 ≤ c.asOf.month)))
    && c.intendedForHabitation && !c.historicallySignificant
    && !(c.managedByCaltrans && !c.caltransAcquiredForRoutes710And238)

/- Doors. "Install and maintain an operable dead bolt lock on each main swinging entry door ... installed in conformance with the manufacturer's specifications and ... codes ... the bolt shall extend a minimum of 13/16 of an inch ... This section shall not apply to horizontal sliding doors. Existing dead bolts of at least one-half inch in length shall satisfy ... Existing locks with a thumb-turn deadlock ... shall also satisfy ... These locks, however, shall be replaced with a dead bolt at least 13/16 ... the first time after July 1, 1998, that the lock requires repair or replacement. Existing doors which cannot be equipped with dead bolt locks shall satisfy ... if ... metal strap ... Locks and security devices other than those described herein which are inspected and approved by an appropriate state or local government agency ... shall satisfy"
   One-half inch = 8 sixteenths. Any one of the satisfying routes is enough. -/
def doorOk (d : Door) : Bool :=
  (d.deadBoltOperable && d.conformsToSpecsAndCodes && decide (13 ≤ d.boltLengthSixteenths))
    || (d.existingDeadBolt && d.deadBoltOperable && decide (8 ≤ d.boltLengthSixteenths))
    || (d.existingThumbTurnDeadlock && !d.lockRequiredRepairOrReplacementSinceJuly1998)
    || (d.cannotTakeDeadBolt && d.hasQualifyingMetalStrap)
    || d.hasAgencyApprovedAlternative

def doorViolates (d : Door) : Bool :=
  d.isMainSwingingEntry && !d.isHorizontalSliding && !doorOk d

/- Windows. "(2) Install and maintain operable window security or locking devices for windows that are designed to be opened. Louvered windows, casement windows, and all windows more than 12 feet vertically or six feet horizontally from the ground, a roof, or any other platform are excluded"
   "or" read as either distance suffices to exclude; exactly 12 or exactly 6 is not "more than". -/
def windowViolates (w : Window) : Bool :=
  w.designedToOpen && !w.isLouvered && !w.isCasement
    && !(decide (12 < w.verticalFeetFromPlatform) || decide (6 < w.horizontalFeetFromPlatform))
    && !w.hasOperableLock

/- Common doors. "(3) Install locking mechanisms that comply with applicable fire and safety codes on the exterior doors that provide ingress or egress to common areas ... in multifamily developments. This paragraph does not require the installation of a door or gate where none exists on January 1, 1998."
   P14 only says no new door or gate need be added; a door that exists in the list still needs a compliant lock, so existedJan1998 does not change the count. -/
def commonDoorViolates (d : CommonDoor) : Bool :=
  !d.hasCompliantLock

/-- Number of doors, windows and common-area doors that fail the requirements of subdivision (a) (P01-P14, exemptions P22-P25), ignoring the notice rule of P16.
0 if the section does not apply (before July 1, 1998 or exempt building). -/
def violationCount (c : Case) : Nat :=
  if sectionApplies c then
    c.doors.countP doorViolates + c.windows.countP windowViolates
      + (if c.multifamily then c.commonDoors.countP commonDoorViolates else 0)
  else 0

/-- Number of those violations for which the landlord is liable under P16 (landlord failed to correct within a reasonable time after notice).
Does not cover remedies or tenant defenses (P17-P21). -/
/- "The landlord ... shall not be liable for a violation of subdivision (a) unless he or she fails to correct the violation within a reasonable time after he or she either has actual notice of a deficiency or receives notice of a deficiency." -/
def liableViolationCount (c : Case) : Nat :=
  if sectionApplies c then
    c.doors.countP (fun d => doorViolates d && d.notCorrectedWithinReasonableTimeAfterNotice)
      + c.windows.countP (fun w => windowViolates w && w.notCorrectedWithinReasonableTimeAfterNotice)
      + (if c.multifamily then
          c.commonDoors.countP (fun d => commonDoorViolates d && d.notCorrectedWithinReasonableTimeAfterNotice)
         else 0)
  else 0

def jul1998 : Date := { year := 1998, month := 7, day := 1 }

#guard violationCount { asOf := jul1998, doors := [{}] } = 1
#guard violationCount { asOf := { year := 1998, month := 6, day := 30 }, doors := [{}] } = 0
#guard violationCount { asOf := jul1998, doors := [{ deadBoltOperable := true, boltLengthSixteenths := 13 }] } = 0
#guard violationCount { asOf := jul1998, doors := [{ deadBoltOperable := true, boltLengthSixteenths := 12 }] } = 1
#guard violationCount { asOf := jul1998, doors := [{ deadBoltOperable := true, boltLengthSixteenths := 8, existingDeadBolt := true }] } = 0
#guard violationCount { asOf := jul1998, doors := [{ deadBoltOperable := true, boltLengthSixteenths := 7, existingDeadBolt := true }] } = 1
#guard violationCount { asOf := jul1998, doors := [{ isHorizontalSliding := true }] } = 0
#guard violationCount { asOf := jul1998, doors := [{ existingThumbTurnDeadlock := true }] } = 0
#guard violationCount { asOf := jul1998, doors := [{ existingThumbTurnDeadlock := true, lockRequiredRepairOrReplacementSinceJuly1998 := true }] } = 1
#guard violationCount { asOf := jul1998, historicallySignificant := true, doors := [{}] } = 0
#guard violationCount { asOf := jul1998, managedByCaltrans := true, doors := [{}] } = 0
#guard violationCount { asOf := jul1998, managedByCaltrans := true, caltransAcquiredForRoutes710And238 := true, doors := [{}] } = 1
#guard violationCount { asOf := jul1998, windows := [{ verticalFeetFromPlatform := 12 }] } = 1
#guard violationCount { asOf := jul1998, windows := [{ verticalFeetFromPlatform := 13 }] } = 0
#guard violationCount { asOf := jul1998, windows := [{ horizontalFeetFromPlatform := 7 }] } = 0
#guard violationCount { asOf := jul1998, windows := [{ horizontalFeetFromPlatform := 6 }] } = 1
#guard violationCount { asOf := jul1998, windows := [{ isCasement := true }] } = 0
#guard violationCount { asOf := jul1998, multifamily := true, commonDoors := [{}] } = 1
#guard violationCount { asOf := { year := 2000, month := 1, day := 1 }, multifamily := true, commonDoors := [{ existedJan1998 := false }] } = 1
#guard violationCount { asOf := jul1998, commonDoors := [{}] } = 0
#guard liableViolationCount { asOf := jul1998, doors := [{ notCorrectedWithinReasonableTimeAfterNotice := true }] } = 1
#guard liableViolationCount { asOf := jul1998, doors := [{}] } = 0
#guard liableViolationCount { asOf := jul1998, doors := [{ deadBoltOperable := true, boltLengthSixteenths := 13, notCorrectedWithinReasonableTimeAfterNotice := true }] } = 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- door with no dead bolt (P01 P02): main swinging entry door needs an operable dead bolt
#guard (violationCount {asOf := {year := 2000}, doors := [{}]} == 1)

-- new bolt exactly 13/16 (P02 P03 P04): minimum 13/16 inch met
#guard (violationCount {asOf := {year := 2000}, doors := [{deadBoltOperable := true, boltLengthSixteenths := 13}]} == 0)

-- new bolt 12/16 (P04): under 13/16 and not an existing bolt
#guard (violationCount {asOf := {year := 2000}, doors := [{deadBoltOperable := true, boltLengthSixteenths := 12}]} == 1)

-- new bolt 14/16 (P04): over the minimum
#guard (violationCount {asOf := {year := 2000}, doors := [{deadBoltOperable := true, boltLengthSixteenths := 14}]} == 0)

-- bolt not to specs/codes (P03): must be installed per specs and codes
#guard (violationCount {asOf := {year := 2000}, doors := [{deadBoltOperable := true, conformsToSpecsAndCodes := false, boltLengthSixteenths := 13}]} == 1)

-- existing bolt half inch (P06): existing dead bolts of at least 1/2 inch satisfy
#guard (violationCount {asOf := {year := 2000}, doors := [{deadBoltOperable := true, existingDeadBolt := true, boltLengthSixteenths := 8}]} == 0)

-- existing bolt 7/16 (P04 P06): under 1/2 inch, under 13/16
#guard (violationCount {asOf := {year := 2000}, doors := [{deadBoltOperable := true, existingDeadBolt := true, boltLengthSixteenths := 7}]} == 1)

-- horizontal sliding door (P05): section does not apply to horizontal sliding doors
#guard (violationCount {asOf := {year := 2000}, doors := [{isHorizontalSliding := true}]} == 0)

-- existing thumb-turn deadlock (P07): An existing thumb-turn deadlock satisfies the door requirement on its own. It only has to be replaced the first time it needs repair or replacement after July 1, 1998 (P08), and that has not happened. So the door is not a violation, even though it has no separate operable dead bolt.
#guard (violationCount {asOf := {year := 2000}, doors := [{existingThumbTurnDeadlock := true}]} == 0)

-- thumb-turn needed repair, not replaced (P07 P08): must be replaced with 13/16 dead bolt on first repair
#guard (violationCount {asOf := {year := 2000}, doors := [{existingThumbTurnDeadlock := true, lockRequiredRepairOrReplacementSinceJuly1998 := true}]} == 1)

-- metal strap on door that cannot take bolt (P09): metal strap alternative satisfies
#guard (violationCount {asOf := {year := 2000}, doors := [{cannotTakeDeadBolt := true, hasQualifyingMetalStrap := true}]} == 0)

-- agency-approved alternative (P10): approved alternative device satisfies
#guard (violationCount {asOf := {year := 2000}, doors := [{hasAgencyApprovedAlternative := true}]} == 0)

-- June 30 1998 (P01): duties start July 1, 1998
#guard (violationCount {asOf := {year := 1998, month := 6, day := 30}, doors := [{}], windows := [{}]} == 0)

-- July 1 1998 (P01): on and after July 1, 1998
#guard (violationCount {asOf := {year := 1998, month := 7, day := 1}, doors := [{}]} == 1)

-- historic building (P22): section does not apply
#guard (violationCount {asOf := {year := 2000}, historicallySignificant := true, doors := [{}], windows := [{}]} == 0)

-- Caltrans building (P23): (a) and (b) do not apply
#guard (violationCount {asOf := {year := 2000}, managedByCaltrans := true, doors := [{}], windows := [{}]} == 0)

-- Caltrans 710/238 acquisition (P23 P25): exemption does not apply to these dwellings
#guard (violationCount {asOf := {year := 2000}, managedByCaltrans := true, caltransAcquiredForRoutes710And238 := true, doors := [{}]} == 1)

-- ground-level window without lock (P11): openable window needs operable lock
#guard (violationCount {asOf := {year := 2000}, windows := [{}]} == 1)

-- window at 12 ft and 6 ft (P11 P12): not more than 12 / 6 feet
#guard (violationCount {asOf := {year := 2000}, windows := [{verticalFeetFromPlatform := 12, horizontalFeetFromPlatform := 6}]} == 1)

-- window at 13 ft and 7 ft (P12): more than both limits, excluded
#guard (violationCount {asOf := {year := 2000}, windows := [{verticalFeetFromPlatform := 13, horizontalFeetFromPlatform := 7}]} == 0)

-- excluded window kinds (P11 P12): louvered, casement, non-opening excluded
#guard (violationCount {asOf := {year := 2000}, windows := [{isLouvered := true}, {isCasement := true}, {designedToOpen := false}]} == 0)

-- common door multifamily vs not (P13): only multifamily developments
#guard (violationCount {asOf := {year := 2000}, multifamily := true, commonDoors := [{}]} == 1 && violationCount {asOf := {year := 2000}, multifamily := false, commonDoors := [{}]} == 0)

-- mixed building and liability (P02 P11 P13 P16): 3 failures, only the noticed uncorrected one is liable
#guard (let c : Case := {asOf := {year := 2000}, multifamily := true, doors := [{notCorrectedWithinReasonableTimeAfterNotice := true}, {deadBoltOperable := true, boltLengthSixteenths := 13}], windows := [{}, {hasOperableLock := true}], commonDoors := [{}]}; violationCount c == 3 && liableViolationCount c == 1)

-- flag on compliant door (P16): no violation on flagged door; unflagged violation not liable
#guard (liableViolationCount {asOf := {year := 2000}, doors := [{deadBoltOperable := true, boltLengthSixteenths := 13, notCorrectedWithinReasonableTimeAfterNotice := true}, {}]} == 0)

-- audit 1 case 0 (whole section): P14 only says the landlord need not add a door that did not exist in 1998. It does not exempt a door that now exists from P13's duty to install a compliant locking mechanism. So this multifamily common-area door with no compliant lock is one violation in 2000.
#guard (violationCount ({ asOf := { year := 2000, month := 1, day := 1 }, multifamily := true, commonDoors := [{ existedJan1998 := false }] } : Case) == 1)

end CaliforniaLaw.CIV.S1941_3
