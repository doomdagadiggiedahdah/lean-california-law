/-!
# Vehicle Code § 22853

Status: **passed**

## The law

Stats. 1983, Ch. 913, Sec. 6. In force from between 1983-01-01 and 1985-01-01 (exact day not in files).

**P01** (a) Whenever an officer or an employee removing a California registered vehicle from a highway or from public property for storage under this chapter does not know and is not able to ascertain the name of the owner or for any other reason is unable to give notice to the owner as required by Section 22852, the officer or employee shall immediately notify, or cause to be notified, the Department of Justice, Stolen Vehicle System, of its removal.

**P02** The officer or employee shall file a notice with the proprietor of any public garage in which the vehicle may be stored.

**P03** The notice shall include a complete description of the vehicle, the date, time, and place from which removed, the amount of mileage on the vehicle at the time of removal, and the name of the garage or place where the vehicle is stored.

**P04** (b) Whenever an officer or an employee removing a vehicle not registered in California from a highway or from public property for storage under this chapter does not know and is not able to ascertain the owner or for any other reason is unable to give the notice to the owner as required by Section 22852, the officer or employee shall immediately notify, or cause to be notified, the Department of Justice, Stolen Vehicle System.

**P05** If the vehicle is not returned to the owner within 120 hours, the officer or employee shall immediately send, or cause to be sent, a written report of the removal by mail to the Department of Justice at Sacramento and shall file a copy of the notice with the proprietor of any public garage in which the vehicle may be stored.

**P06** The report shall be made on a form furnished by that department and shall include a complete description of the vehicle, the date, time, and place from which the vehicle was removed, the amount of mileage on the vehicle at the time of removal, the grounds for removal, and the name of the garage or place where the vehicle is stored.

**P07** (c) Whenever an officer or employee or private party removing a vehicle from private property for storage under this chapter does not know and is not able to ascertain the name of the owner or for any other reason is unable to give the notice to the owner as required by Section 22852 and if the vehicle is not returned to the owner within a period of 120 hours, the officer or employee or private party shall immediately send, or cause to be sent, a written report of the removal by mail to the Department of Justice at Sacramento and shall file a copy of the notice with the proprietor of any public garage in which the vehicle may be stored.

**P08** The report shall be made on a form furnished by that department and shall include a complete description of the vehicle, the date, time, and place from which the vehicle was removed, the amount of mileage on the vehicle at the time of removal, the grounds for removal, and the name of the garage or place where the vehicle is stored.
-/

/-!
## Choices made where the text is open

- (a) garage notice (P02) is read as owed only when the P01 trigger applies (owner unknown or cannot be notified) and the vehicle is in a public garage, with no 120-hour wait. Another reading: always owed on removal.
- For California-registered vehicles removed from highways, no written report is required (only (a) duties). The text is silent; plainest reading used.
- In (c) the DOJ Stolen Vehicle System notice is not required; only the written report and garage notice after 120 hours. Confirm that is intended.
- A private party removing from a highway or public property is not covered by (a) or (b); the functions return false. Confirm.
- "Immediately" is not given a time limit; not modelled.
- 120 hours is counted from removal, and "within 120 hours" includes exactly 120 (as stated in the header). Where the clock starts is not stated in the text.
- A private party removing a vehicle from a highway or public property: (a) and (b) name only officers or employees, so whether any duty applies is not addressed.
- Whether the garage notice in P02 and the report/garage copy in P05 require that the remover was unable to notify the owner, or apply independently of the "whenever" clause of the subdivision.
-/

/-!
## Points a checker marked as unclear or missing

- hoursUntilReturned counts whole hours, so a return at 120.5 hours may be recorded as 120 and treated as within 120 hours. This depends on how the input is rounded, not on the rule.
-/

namespace CaliforniaLaw.VEH.S22853

/-- Where the vehicle was removed from (P01, P04, P07). -/
inductive Origin where
  /-- A highway or public property (P01, P04). -/
  | highwayOrPublic
  /-- Private property (P07). -/
  | privateProperty
  deriving DecidableEq, Repr

/-- Who removed the vehicle (P01, P07). -/
inductive Remover where
  /-- An officer or employee (P01, P04, P07). -/
  | officerOrEmployee
  /-- A private party (only appears in P07, private property removals). -/
  | privateParty
  deriving DecidableEq, Repr

/-- A vehicle removed for storage under this chapter. -/
structure Case where
  /-- Where it was removed from (P01, P04, P07). -/
  origin : Origin := Origin.highwayOrPublic
  /-- Who removed it (P01, P07). -/
  remover : Remover := Remover.officerOrEmployee
  /-- The vehicle is registered in California (P01 vs P04). -/
  californiaRegistered : Bool := true
  /-- The remover does not know and cannot ascertain the owner's name, or for any other
  reason cannot give the notice to the owner required by Section 22852 (P01, P04, P07). -/
  unableToNotifyOwner : Bool := false
  /-- Whole hours from removal until the vehicle was returned to the owner; none if it has
  not been returned. Returned at 120 hours or fewer counts as returned within 120 hours
  (P05, P07). -/
  hoursUntilReturned : Option Nat := none
  /-- The vehicle is stored in a public garage (P02, P05, P07). -/
  storedInPublicGarage : Bool := false
  deriving DecidableEq, Repr

/-- True if the vehicle was not returned to the owner within 120 hours (never returned, or returned after more than 120 hours). -/
def notReturnedWithin120 (c : Case) : Bool :=
  match c.hoursUntilReturned with
  | none => true
  | some n => decide (n > 120)

/-- True if an officer or employee removed the vehicle from a highway or public property ((a) and (b)). -/
def isPublicRemovalByOfficer (c : Case) : Bool :=
  decide (c.origin = Origin.highwayOrPublic) && decide (c.remover = Remover.officerOrEmployee)

/-- True when the remover must immediately notify (or cause notice to) the Department of
Justice, Stolen Vehicle System (P01, P04). Does NOT cover the later written report or
contents of the notice. -/
-- (a) "the officer or employee shall immediately notify, or cause to be notified, the
-- Department of Justice, Stolen Vehicle System, of its removal."
-- (b) same duty for a vehicle not registered in California.
-- Private-property removals (c) have no such duty; only a written report.
def mustNotifyStolenVehicleSystem (c : Case) : Bool :=
  c.unableToNotifyOwner && isPublicRemovalByOfficer c

/-- True when the remover must immediately mail a written report of the removal to the
Department of Justice at Sacramento (P05, P07). Does NOT cover the report's contents. -/
-- (b) "If the vehicle is not returned to the owner within 120 hours, the officer or employee
-- shall immediately send ... a written report" (vehicle not registered in California).
-- (c) "if the vehicle is not returned to the owner within a period of 120 hours, the officer
-- or employee or private party shall immediately send ... a written report" (private property).
-- (a) (California registered, highway or public) has no written report.
def mustSendWrittenReport (c : Case) : Bool :=
  c.unableToNotifyOwner && notReturnedWithin120 c
    && ((isPublicRemovalByOfficer c && !c.californiaRegistered)
        || decide (c.origin = Origin.privateProperty))

/-- True when the remover must file a notice (or copy of the notice) with the proprietor of
a public garage where the vehicle is stored (P02, P05, P07). Does NOT cover contents. -/
-- (a) "The officer or employee shall file a notice with the proprietor of any public garage
-- in which the vehicle may be stored." (read as tied to the (a) trigger, no 120-hour wait)
-- (b), (c) "shall file a copy of the notice with the proprietor of any public garage" after 120 hours.
def mustFileGarageNotice (c : Case) : Bool :=
  c.unableToNotifyOwner && c.storedInPublicGarage
    && ((isPublicRemovalByOfficer c && (c.californiaRegistered || notReturnedWithin120 c))
        || (decide (c.origin = Origin.privateProperty) && notReturnedWithin120 c))

#guard mustNotifyStolenVehicleSystem { unableToNotifyOwner := true } = true
#guard mustNotifyStolenVehicleSystem {} = false
#guard mustNotifyStolenVehicleSystem { unableToNotifyOwner := true, californiaRegistered := false } = true
#guard mustNotifyStolenVehicleSystem { unableToNotifyOwner := true, origin := Origin.privateProperty } = false
#guard mustSendWrittenReport { unableToNotifyOwner := true } = false
#guard mustSendWrittenReport { unableToNotifyOwner := true, californiaRegistered := false } = true
#guard mustSendWrittenReport { unableToNotifyOwner := true, californiaRegistered := false, hoursUntilReturned := some 120 } = false
#guard mustSendWrittenReport { unableToNotifyOwner := true, californiaRegistered := false, hoursUntilReturned := some 121 } = true
#guard mustSendWrittenReport { unableToNotifyOwner := true, origin := Origin.privateProperty, remover := Remover.privateParty, hoursUntilReturned := some 121 } = true
#guard mustSendWrittenReport { unableToNotifyOwner := true, origin := Origin.privateProperty, remover := Remover.privateParty, hoursUntilReturned := some 120 } = false
#guard mustSendWrittenReport { origin := Origin.privateProperty } = false
#guard mustFileGarageNotice { unableToNotifyOwner := true, storedInPublicGarage := true } = true
#guard mustFileGarageNotice { unableToNotifyOwner := true } = false
#guard mustFileGarageNotice { unableToNotifyOwner := true, storedInPublicGarage := true, californiaRegistered := false, hoursUntilReturned := some 120 } = false
#guard mustFileGarageNotice { unableToNotifyOwner := true, storedInPublicGarage := true, californiaRegistered := false, hoursUntilReturned := some 121 } = true
#guard mustFileGarageNotice { unableToNotifyOwner := true, storedInPublicGarage := true, origin := Origin.privateProperty, hoursUntilReturned := some 100 } = false
#guard mustFileGarageNotice { unableToNotifyOwner := true, storedInPublicGarage := true, origin := Origin.privateProperty, remover := Remover.privateParty } = true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- CA reg, highway, officer unable: notify SVS (P01): (a)
#guard (mustNotifyStolenVehicleSystem {unableToNotifyOwner := true} == true)

-- CA reg, highway, able to notify (P01): only when unable
#guard (mustNotifyStolenVehicleSystem {unableToNotifyOwner := false} == false)

-- non-CA, highway, unable: notify SVS (P04): (b)
#guard (mustNotifyStolenVehicleSystem {californiaRegistered := false, unableToNotifyOwner := true} == true)

-- non-CA, able (P04): only when unable
#guard (mustNotifyStolenVehicleSystem {californiaRegistered := false, unableToNotifyOwner := false} == false)

-- private property, officer, unable: no SVS notice (P07): (c) requires report, not SVS notice
#guard (mustNotifyStolenVehicleSystem {origin := Origin.privateProperty, unableToNotifyOwner := true} == false)

-- private property, private party, unable: no SVS notice (P07): (c)
#guard (mustNotifyStolenVehicleSystem {origin := Origin.privateProperty, remover := Remover.privateParty, unableToNotifyOwner := true} == false)

-- CA reg highway: no written report (P01): (a) has no written report
#guard (mustSendWrittenReport {unableToNotifyOwner := true, hoursUntilReturned := (none : Option Nat)} == false)

-- non-CA 121 hours: report (P05): not returned within 120
#guard (mustSendWrittenReport {californiaRegistered := false, unableToNotifyOwner := true, hoursUntilReturned := some 121} == true)

-- non-CA exactly 120 hours: no report (P05): returned within 120
#guard (mustSendWrittenReport {californiaRegistered := false, unableToNotifyOwner := true, hoursUntilReturned := some 120} == false)

-- non-CA 119 hours: no report (P05): returned within 120
#guard (mustSendWrittenReport {californiaRegistered := false, unableToNotifyOwner := true, hoursUntilReturned := some 119} == false)

-- non-CA never returned: report (P05): not returned
#guard (mustSendWrittenReport {californiaRegistered := false, unableToNotifyOwner := true, hoursUntilReturned := (none : Option Nat)} == true)

-- private property, private party, 121 hours: report (P07): (c)
#guard (mustSendWrittenReport {origin := Origin.privateProperty, remover := Remover.privateParty, unableToNotifyOwner := true, hoursUntilReturned := some 121} == true)

-- private property, officer, 120 hours: no report (P07): returned within 120
#guard (mustSendWrittenReport {origin := Origin.privateProperty, unableToNotifyOwner := true, hoursUntilReturned := some 120} == false)

-- private property, able to notify, 200 hours (P07): (c) needs inability
#guard (mustSendWrittenReport {origin := Origin.privateProperty, remover := Remover.privateParty, unableToNotifyOwner := false, hoursUntilReturned := some 200} == false)

-- private property non-CA unable 121: report (P07): registration irrelevant in (c)
#guard (mustSendWrittenReport {origin := Origin.privateProperty, californiaRegistered := false, unableToNotifyOwner := true, hoursUntilReturned := some 121} == true)

-- CA highway garage notice (P01 P02): (a) notice to garage, no 120-hour wait
#guard (mustFileGarageNotice {unableToNotifyOwner := true, storedInPublicGarage := true, hoursUntilReturned := some 5} == true)

-- CA highway not in public garage (P02): no public garage
#guard (mustFileGarageNotice {unableToNotifyOwner := true, storedInPublicGarage := false} == false)

-- non-CA garage 121 hours (P05): not returned within 120
#guard (mustFileGarageNotice {californiaRegistered := false, unableToNotifyOwner := true, storedInPublicGarage := true, hoursUntilReturned := some 121} == true)

-- non-CA garage 120 hours (P05): returned within 120
#guard (mustFileGarageNotice {californiaRegistered := false, unableToNotifyOwner := true, storedInPublicGarage := true, hoursUntilReturned := some 120} == false)

-- private property garage never returned (P07): (c)
#guard (mustFileGarageNotice {origin := Origin.privateProperty, remover := Remover.privateParty, unableToNotifyOwner := true, storedInPublicGarage := true, hoursUntilReturned := (none : Option Nat)} == true)

-- private property garage 119 hours (P07): returned within 120
#guard (mustFileGarageNotice {origin := Origin.privateProperty, unableToNotifyOwner := true, storedInPublicGarage := true, hoursUntilReturned := some 119} == false)

-- private property not in public garage (P07): no public garage
#guard (mustFileGarageNotice {origin := Origin.privateProperty, unableToNotifyOwner := true, storedInPublicGarage := false, hoursUntilReturned := some 200} == false)

end CaliforniaLaw.VEH.S22853
