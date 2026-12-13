/-!
# Vehicle Code § 22851

Status: **passed**

## The law

Stats. 2001, Ch. 127, Sec. 8 (SB 46, 2001-02 session). In force from 2001-07-30.

**P01** (a) (1) Whenever a vehicle has been removed to a garage under this chapter and the keeper of the garage has received the notice or notices as provided herein, the keeper shall have a lien dependent upon possession for his or her compensation for towage and for caring for and keeping safe the vehicle for a period not exceeding 60 days or, if an application for an authorization to conduct a lien sale has been filed pursuant to Section 3068.1 of the Civil Code within 30 days after the removal of the vehicle to the garage, 120 days and, if the vehicle is not recovered by the owner within that period or the owner is unknown, the keeper of the garage may satisfy his or her lien in the manner prescribed in this article.

**P02** The lien shall not be assigned.

**P03** Possession of the vehicle is deemed to arise when a vehicle is removed and is in transit, or when vehicle recovery operations or load salvage operations that have been requested by a law enforcement agency have begun at the scene.

**P04** (2) Whenever a vehicle owner returns to a vehicle that is in possession of a towing company prior to the removal of the vehicle, the owner may regain possession of the vehicle from the towing company if the owner pays the towing company the towing charges.

**P05** (b) No lien shall attach to any personal property in or on the vehicle.

**P06** The personal property in or on the vehicle shall be given to the current registered owner or the owner’s authorized agent upon demand and without charge during normal business hours.

**P07** Notwithstanding any other provision of law, normal business hours are Monday to Friday, inclusive, from 8 a.m. to 5 p.m., inclusive, except state holidays.

**P08** A gate fee may be charged for returning property after normal business hours, weekends, and state holidays.

**P09** The maximum hourly charge for nonbusiness hours releases shall be one-half the hourly tow rate charged for initially towing the vehicle, or less.

**P10** The lienholder is not responsible for property after any vehicle has been disposed of pursuant to this chapter.
-/

/-!
## Choices made where the text is open

- Does the personal-property release duty (P05-P09) apply only to vehicles removed under this chapter? The text does not say so; I applied it regardless of removedUnderThisChapter.
- If the vehicle was disposed of and the requester is not the owner or agent, which result applies? I return notResponsible (disposal checked first).
- "within 30 days after the removal" is read as including day 30.
- P09 "one-half the hourly tow rate ... or less": I return exactly one-half rounded down as the cap.
- Possession deemed under P03 is treated as satisfying the possession requirement of P01 even if the vehicle never reaches the garage.
- Vehicle merely in transit (P03 deemed possession) while P01 speaks of a vehicle "removed to a garage": whether the lien period applies before arrival at the garage.
- Vehicle disposed of and requester not the owner or agent: which outcome takes priority.
-/

/-!
## Points a checker marked as unclear or missing

- P08 says a gate fee 'may be charged' after hours. The code treats release as still owed after hours with a capped fee; the text does not clearly require after-hours release.
- Half the hourly rate is rounded down to whole cents. This is consistent with 'or less' in P09.
- P02 (non-assignable), P04 (the owner may regain the vehicle before removal by paying towing charges) and the P01 lien-sale trigger (owner unknown or not recovered) are not modeled.
-/

namespace CaliforniaLaw.VEH.S22851

/-- Day of week. -/
inductive Weekday where
  | mon | tue | wed | thu | fri | sat | sun
  deriving DecidableEq, Repr

/-- What the section says about releasing personal property (P05-P10). -/
inductive ReleaseRule where
  /-- The section does not require release to this requester (not the registered owner or authorized agent). -/
  | notRequired
  /-- Release is owed upon demand without charge (normal business hours). -/
  | free
  /-- Release owed; a gate fee may be charged, with maximum hourly charge in cents (one-half the initial hourly tow rate, rounded down). -/
  | cappedHourlyCents (maxCents : Nat)
  /-- The vehicle was already disposed of under this chapter; the lienholder is not responsible for the property. -/
  | notResponsible
  deriving DecidableEq, Repr

/-- A garage keeper's lien and a personal-property release. -/
structure Case where
  /-- The vehicle was removed to a garage under this chapter (P01). False for e.g. a private consensual tow. -/
  removedUnderThisChapter : Bool := true
  /-- The keeper has received the required notice(s) (P01). -/
  noticesReceived : Bool := true
  /-- The keeper actually holds the vehicle at the garage (P01). -/
  keeperHoldsVehicleAtGarage : Bool := true
  /-- The vehicle has been removed and is in transit (deems possession to arise) (P03). -/
  vehicleRemovedAndInTransit : Bool := false
  /-- Vehicle recovery or load salvage operations, requested by a law enforcement agency, have begun at the scene (deems possession to arise) (P03). Operations the towing company began on its own do not count. -/
  lawEnforcementRequestedRecoveryBegun : Bool := false
  /-- Days between removal of the vehicle to the garage and filing of an application for lien-sale authorization under Civil Code 3068.1; none if no application was filed (P01). -/
  daysToLienSaleApplication : Option Nat := none
  /-- Hourly rate charged for initially towing the vehicle, in cents (P09). -/
  hourlyTowRateCents : Nat := 0
  /-- The person asking for the personal property is the current registered owner or the owner's authorized agent (P06). -/
  requesterIsOwnerOrAgent : Bool := true
  /-- Day of week on which personal property is requested to be returned (P07). -/
  releaseWeekday : Weekday := Weekday.mon
  /-- Minute of day (0-1439) of the release request; 8 a.m. is 480, 5 p.m. is 1020 (P07). -/
  releaseMinuteOfDay : Nat := 600
  /-- The release day is a state holiday (P07). -/
  releaseDayIsStateHoliday : Bool := false
  /-- The vehicle has already been disposed of under this chapter (P10). -/
  vehicleDisposed : Bool := false
  deriving DecidableEq, Repr

/- P03: "Possession of the vehicle is deemed to arise when a vehicle is removed and is in transit,
   or when vehicle recovery operations or load salvage operations that have been requested by a
   law enforcement agency have begun at the scene." Either deemed event counts as possession. -/
def hasPossession (c : Case) : Bool :=
  c.keeperHoldsVehicleAtGarage || c.vehicleRemovedAndInTransit || c.lawEnforcementRequestedRecoveryBegun

/- P01: "a lien dependent upon possession ... for a period not exceeding 60 days or, if an
   application for an authorization to conduct a lien sale has been filed pursuant to Section 3068.1
   of the Civil Code within 30 days after the removal of the vehicle to the garage, 120 days".
   "within 30 days" is read as inclusive of day 30. -/
/-- Maximum number of days (from removal) for which the keeper's lien for towage and storage runs: 0 if the vehicle was not removed under this chapter, notices not received, or the keeper has no possession (actual, or deemed under P03); otherwise 60, or 120 if the lien-sale application was filed within 30 days of removal (P01-P03). Does not cover the amount of the lien. -/
def lienMaxDays (c : Case) : Nat :=
  if c.removedUnderThisChapter && c.noticesReceived && hasPossession c then
    (match c.daysToLienSaleApplication with
     | some d => if d ≤ 30 then 120 else 60
     | none => 60)
  else 0

/- P07: "normal business hours are Monday to Friday, inclusive, from 8 a.m. to 5 p.m., inclusive,
   except state holidays." -/
def isBusinessHours (c : Case) : Bool :=
  c.releaseWeekday != Weekday.sat && c.releaseWeekday != Weekday.sun &&
  decide (480 ≤ c.releaseMinuteOfDay) && decide (c.releaseMinuteOfDay ≤ 1020) &&
  !c.releaseDayIsStateHoliday

/- P06: "The personal property in or on the vehicle shall be given to the current registered owner
   or the owner's authorized agent upon demand and without charge during normal business hours."
   P08/P09: gate fee after hours; "maximum hourly charge ... shall be one-half the hourly tow rate".
   P10: "The lienholder is not responsible for property after any vehicle has been disposed of".
   Disposal is checked first (flagged); the release duty is not tied to removedUnderThisChapter. -/
/-- What must be done about releasing the personal property in or on the vehicle (P05-P10). Business hours are Mon-Fri 8 a.m. to 5 p.m. inclusive, except state holidays. Does NOT cover tow charges. -/
def personalPropertyRelease (c : Case) : ReleaseRule :=
  if c.vehicleDisposed then ReleaseRule.notResponsible
  else if !c.requesterIsOwnerOrAgent then ReleaseRule.notRequired
  else if isBusinessHours c then ReleaseRule.free
  else ReleaseRule.cappedHourlyCents (c.hourlyTowRateCents / 2)

#guard lienMaxDays ({} : Case) = 60
#guard lienMaxDays { daysToLienSaleApplication := some 30 } = 120
#guard lienMaxDays { daysToLienSaleApplication := some 31 } = 60
#guard lienMaxDays { daysToLienSaleApplication := some 0 } = 120
#guard lienMaxDays { noticesReceived := false } = 0
#guard lienMaxDays { removedUnderThisChapter := false } = 0
#guard lienMaxDays { keeperHoldsVehicleAtGarage := false } = 0
#guard lienMaxDays { keeperHoldsVehicleAtGarage := false, vehicleRemovedAndInTransit := true } = 60
#guard lienMaxDays { keeperHoldsVehicleAtGarage := false, lawEnforcementRequestedRecoveryBegun := true } = 60
#guard personalPropertyRelease ({} : Case) = ReleaseRule.free
#guard personalPropertyRelease { releaseMinuteOfDay := 480 } = ReleaseRule.free
#guard personalPropertyRelease { releaseMinuteOfDay := 1020 } = ReleaseRule.free
#guard personalPropertyRelease { releaseMinuteOfDay := 1021, hourlyTowRateCents := 9001 } = ReleaseRule.cappedHourlyCents 4500
#guard personalPropertyRelease { releaseMinuteOfDay := 479, hourlyTowRateCents := 100 } = ReleaseRule.cappedHourlyCents 50
#guard personalPropertyRelease { releaseWeekday := Weekday.sat, hourlyTowRateCents := 100 } = ReleaseRule.cappedHourlyCents 50
#guard personalPropertyRelease { releaseDayIsStateHoliday := true, hourlyTowRateCents := 100 } = ReleaseRule.cappedHourlyCents 50
#guard personalPropertyRelease { requesterIsOwnerOrAgent := false } = ReleaseRule.notRequired
#guard personalPropertyRelease { vehicleDisposed := true } = ReleaseRule.notResponsible

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- no lien-sale application (P01): 60 days
#guard (lienMaxDays {} == 60)

-- application at day 29 (P01): within 30 days
#guard (lienMaxDays { daysToLienSaleApplication := some 29 } == 120)

-- application at day 30 (P01): within 30 days
#guard (lienMaxDays { daysToLienSaleApplication := some 30 } == 120)

-- application at day 31 (P01): not within 30 days
#guard (lienMaxDays { daysToLienSaleApplication := some 31 } == 60)

-- not removed under chapter (P01): no lien
#guard (lienMaxDays { removedUnderThisChapter := false, daysToLienSaleApplication := some 5 } == 0)

-- notices not received (P01): notice required
#guard (lienMaxDays { noticesReceived := false } == 0)

-- no possession at all (P01 P03): lien dependent upon possession
#guard (lienMaxDays { keeperHoldsVehicleAtGarage := false } == 0)

-- law-enforcement recovery begun (P03): possession deemed to arise
#guard (lienMaxDays { keeperHoldsVehicleAtGarage := false, lawEnforcementRequestedRecoveryBegun := true, daysToLienSaleApplication := some 10 } == 120)

-- property Monday 8:00 (P06 P07): 8 a.m. inclusive
#guard (personalPropertyRelease { releaseWeekday := Weekday.mon, releaseMinuteOfDay := 480, hourlyTowRateCents := 10000 } == ReleaseRule.free)

-- property Monday 7:59 (P07 P08 P09): before business hours; half of $100
#guard (personalPropertyRelease { releaseWeekday := Weekday.mon, releaseMinuteOfDay := 479, hourlyTowRateCents := 10000 } == ReleaseRule.cappedHourlyCents 5000)

-- property Friday 17:00 (P07): 5 p.m. inclusive
#guard (personalPropertyRelease { releaseWeekday := Weekday.fri, releaseMinuteOfDay := 1020, hourlyTowRateCents := 10000 } == ReleaseRule.free)

-- property Friday 17:01 (P07 P09): after hours
#guard (personalPropertyRelease { releaseWeekday := Weekday.fri, releaseMinuteOfDay := 1021, hourlyTowRateCents := 10000 } == ReleaseRule.cappedHourlyCents 5000)

-- property Saturday noon (P07 P08 P09): weekend; half of 5001 rounded down
#guard (personalPropertyRelease { releaseWeekday := Weekday.sat, releaseMinuteOfDay := 720, hourlyTowRateCents := 5001 } == ReleaseRule.cappedHourlyCents 2500)

-- property Sunday (P07 P09): weekend
#guard (personalPropertyRelease { releaseWeekday := Weekday.sun, releaseMinuteOfDay := 600, hourlyTowRateCents := 8000 } == ReleaseRule.cappedHourlyCents 4000)

-- property state holiday Wednesday (P07 P08 P09): state holidays excluded
#guard (personalPropertyRelease { releaseWeekday := Weekday.wed, releaseMinuteOfDay := 600, releaseDayIsStateHoliday := true, hourlyTowRateCents := 12000 } == ReleaseRule.cappedHourlyCents 6000)

-- property Thursday midday (P06 P07): business hours, no charge
#guard (personalPropertyRelease { releaseWeekday := Weekday.thu, releaseMinuteOfDay := 750, hourlyTowRateCents := 12000 } == ReleaseRule.free)

-- requester not owner (P06): only owner or agent
#guard (personalPropertyRelease { requesterIsOwnerOrAgent := false } == ReleaseRule.notRequired)

-- vehicle disposed (P10): lienholder not responsible after disposal
#guard (personalPropertyRelease { vehicleDisposed := true } == ReleaseRule.notResponsible)

end CaliforniaLaw.VEH.S22851
