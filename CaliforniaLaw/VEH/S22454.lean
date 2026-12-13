/-!
# Vehicle Code § 22454

Status: **passed**

## The law

Stats. 1999, Ch. 647, Sec. 3 (AB 1573, 1999-00 session). In force from 1999-10-10.

**P01** (a) The driver of any vehicle, upon meeting or overtaking, from either direction, any schoolbus equipped with signs as required in this code, that is stopped for the purpose of loading or unloading any schoolchildren and displays a flashing red light signal and stop signal arm, as defined in paragraph (4) of subdivision (b) of Section 25257, if equipped with a stop signal arm, visible from front or rear, shall bring the vehicle to a stop immediately before passing the schoolbus and shall not proceed past the schoolbus until the flashing red light signal and stop signal arm, if equipped with a stop signal arm, cease operation.

**P02** (b) (1) The driver of a vehicle upon a divided highway or multiple-lane highway need not stop upon meeting or passing a schoolbus that is upon the other roadway.

**P03** (2) For the purposes of this subdivision, a multiple-lane highway is any highway that has two or more lanes of travel in each direction.

**P04** (c) (1) If a vehicle was observed overtaking a schoolbus in violation of subdivision (a), and the driver of the schoolbus witnessed the violation, the driver may, within 24 hours, report the violation and furnish the vehicle license plate number and description and the time and place of the violation to the local law enforcement agency having jurisdiction of the offense.

**P05** That law enforcement agency shall issue a letter of warning prepared in accordance with paragraph (2) with respect to the alleged violation to the registered owner of the vehicle.

**P06** The issuance of a warning letter under this paragraph shall not be entered on the driving record of the person to whom it is issued, but does not preclude the imposition of any other applicable penalty.

**P07** (2) The Attorney General shall prepare and furnish to every law enforcement agency in the state a form letter for purposes of paragraph (1), and the law enforcement agency may issue those letters in the exact form prepared by the Attorney General.

**P08** The Attorney General may charge a fee to any law enforcement agency that requests a copy of the form letter to recover the costs of preparing and providing that copy.

**P09** (d) This section also applies to a roadway upon private property.
-/

/-!
## Choices made where the text is open

- P02: does the exception for a "multiple-lane highway" (two or more lanes each way) apply when the highway is undivided? An undivided road has no "other roadway", so the text can be read two ways. Plainest reading used: the exception applies when the highway is divided OR multiple-lane, AND the bus is on the other roadway (as the header field describes it).
- P04: "may, within 24 hours" is read as up to and including 24 hours.
- P04/P05: the warning letter is treated as required whenever a timely, complete report of a witnessed violation is made, even though the bus driver "may" report. Whether the agency must also check the violation itself is left to a person.
- The header has no field for whether the registered owner is known or identified, which the letter needs (P05). Not changed.
- Warning letter when the witnessed violation was by a vehicle meeting (not overtaking) the bus: P04 speaks only of "overtaking", so meeting-only violations are left out.
- Warning letter where the case facts would not themselves trigger the stop duty (e.g. bus on the other roadway of a divided highway) yet violationWitnessedByBusDriver is true: left out.
-/

/-!
## Points a checker marked as unclear or missing

- 'within 24 hours' is read as <= 24 whole hours. Partial hours cannot be expressed.
- warningLetterRequired requires the report to include plate, description, time and place. P04 lists these as things the driver furnishes, so a fair reading is that a report must include them for P05 to apply.
- when the driver may proceed (until the light and the arm cease operation), P06 (no driving-record entry), P07/P08 (the Attorney General's form letter and fee), and P09 (private property, which has no effect here) are not modeled as outputs.
-/

namespace CaliforniaLaw.VEH.S22454

/-- The encounter between a driver and a schoolbus. -/
structure Case where
  /-- True if the driver meets or overtakes the schoolbus, from either direction (P01). -/
  meetingOrOvertaking : Bool := true
  /-- True if the schoolbus is equipped with signs as required by the code (P01). -/
  busHasRequiredSigns : Bool := true
  /-- True if the bus is stopped for the purpose of loading or unloading schoolchildren (P01). -/
  stoppedForLoadingOrUnloading : Bool := false
  /-- True if the bus displays a flashing red light signal visible from front or rear (P01). -/
  flashingRedDisplayed : Bool := false
  /-- True if the bus is equipped with a stop signal arm (P01). -/
  busHasStopArm : Bool := false
  /-- True if the stop signal arm is displayed (matters only if the bus has one) (P01). -/
  stopArmDisplayed : Bool := false
  /-- True if the highway is a divided highway (P02). -/
  highwayIsDivided : Bool := false
  /-- Number of lanes of travel in each direction; two or more makes it a multiple-lane highway (P02, P03). -/
  lanesPerDirection : Nat := 1
  /-- True if the schoolbus is upon the other roadway (the one carrying opposing traffic) (P02). -/
  busOnOtherRoadway : Bool := false
  /-- True if the roadway is on private property (P09; the section still applies). -/
  onPrivateProperty : Bool := false
  /-- True if the driver actually overtook the bus in a violation of P01(a) and the schoolbus driver witnessed it (P04). -/
  violationWitnessedByBusDriver : Bool := false
  /-- Hours between the violation and the schoolbus driver's report to the local law enforcement agency; none if no report was made (P04). -/
  reportDelayHours : Option Nat := none
  /-- True if the report included the plate number, vehicle description, time and place (P04). -/
  reportHasPlateDescriptionTimePlace : Bool := false
  deriving DecidableEq, Repr

/-- True if the driver must stop immediately before the schoolbus and not proceed until the signals cease (P01), considering the other-roadway exception (P02, P03) and private property (P09). Does NOT cover penalties. -/
/- P01: "The driver of any vehicle, upon meeting or overtaking, from either direction, any schoolbus
   equipped with signs as required in this code, that is stopped for the purpose of loading or
   unloading any schoolchildren and displays a flashing red light signal and stop signal arm ...
   if equipped with a stop signal arm, visible from front or rear, shall bring the vehicle to a stop
   immediately before passing the schoolbus and shall not proceed past the schoolbus until the
   flashing red light signal and stop signal arm, if equipped with a stop signal arm, cease
   operation."
   P02: "The driver of a vehicle upon a divided highway or multiple-lane highway need not stop upon
   meeting or passing a schoolbus that is upon the other roadway."
   P03: "a multiple-lane highway is any highway that has two or more lanes of travel in each direction."
   P09: "This section also applies to a roadway upon private property." (no effect on the result)
   Plainest reading: the exception applies when the highway is divided OR has 2+ lanes each way,
   AND the bus is on the other roadway. The stop arm matters only if the bus has one. -/
def driverMustStop (c : Case) : Bool :=
  c.meetingOrOvertaking && c.busHasRequiredSigns && c.stoppedForLoadingOrUnloading
    && c.flashingRedDisplayed && (!c.busHasStopArm || c.stopArmDisplayed)
    && !((c.highwayIsDivided || decide (c.lanesPerDirection ≥ 2)) && c.busOnOtherRoadway)

/-- True if the law enforcement agency must issue a warning letter to the registered owner under P04-P05 (valid timely report of a witnessed violation). Does NOT cover other penalties or driving-record entry (P06). -/
/- P04: "If a vehicle was observed overtaking a schoolbus in violation of subdivision (a), and the
   driver of the schoolbus witnessed the violation, the driver may, within 24 hours, report the
   violation and furnish the vehicle license plate number and description and the time and place of
   the violation to the local law enforcement agency ..."
   P05: "That law enforcement agency shall issue a letter of warning ..."
   "Within 24 hours" is read as at most 24 hours. The violation fact is taken from the field
   violationWitnessedByBusDriver, which already means a real violation was witnessed. -/
def warningLetterRequired (c : Case) : Bool :=
  c.violationWitnessedByBusDriver && c.reportHasPlateDescriptionTimePlace
    && (match c.reportDelayHours with
        | some h => decide (h ≤ 24)
        | none => false)

#guard driverMustStop { stoppedForLoadingOrUnloading := true, flashingRedDisplayed := true } == true
#guard driverMustStop { stoppedForLoadingOrUnloading := true, flashingRedDisplayed := false } == false
#guard driverMustStop { stoppedForLoadingOrUnloading := false, flashingRedDisplayed := true } == false
#guard driverMustStop { stoppedForLoadingOrUnloading := true, flashingRedDisplayed := true, busHasStopArm := true, stopArmDisplayed := false } == false
#guard driverMustStop { stoppedForLoadingOrUnloading := true, flashingRedDisplayed := true, busHasStopArm := true, stopArmDisplayed := true } == true
#guard driverMustStop { stoppedForLoadingOrUnloading := true, flashingRedDisplayed := true, highwayIsDivided := true, busOnOtherRoadway := true } == false
#guard driverMustStop { stoppedForLoadingOrUnloading := true, flashingRedDisplayed := true, highwayIsDivided := true, busOnOtherRoadway := false } == true
#guard driverMustStop { stoppedForLoadingOrUnloading := true, flashingRedDisplayed := true, lanesPerDirection := 2, busOnOtherRoadway := true } == false
#guard driverMustStop { stoppedForLoadingOrUnloading := true, flashingRedDisplayed := true, lanesPerDirection := 1, busOnOtherRoadway := true } == true
#guard driverMustStop { stoppedForLoadingOrUnloading := true, flashingRedDisplayed := true, onPrivateProperty := true } == true
#guard warningLetterRequired { violationWitnessedByBusDriver := true, reportDelayHours := some 24, reportHasPlateDescriptionTimePlace := true } == true
#guard warningLetterRequired { violationWitnessedByBusDriver := true, reportDelayHours := some 25, reportHasPlateDescriptionTimePlace := true } == false
#guard warningLetterRequired { violationWitnessedByBusDriver := true, reportDelayHours := some 23, reportHasPlateDescriptionTimePlace := true } == true
#guard warningLetterRequired { violationWitnessedByBusDriver := true, reportDelayHours := none, reportHasPlateDescriptionTimePlace := true } == false
#guard warningLetterRequired { violationWitnessedByBusDriver := false, reportDelayHours := some 1, reportHasPlateDescriptionTimePlace := true } == false
#guard warningLetterRequired { violationWitnessedByBusDriver := true, reportDelayHours := some 1, reportHasPlateDescriptionTimePlace := false } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- stopped bus, flashing red, no stop arm (P01): stop arm only required if equipped
#guard (driverMustStop {stoppedForLoadingOrUnloading := true, flashingRedDisplayed := true} == true)

-- bus with stop arm displayed (P01): flashing red and stop arm displayed
#guard (driverMustStop {stoppedForLoadingOrUnloading := true, flashingRedDisplayed := true, busHasStopArm := true, stopArmDisplayed := true} == true)

-- bus has stop arm but not displayed (P01): an equipped bus must display flashing red and the stop arm
#guard (driverMustStop {stoppedForLoadingOrUnloading := true, flashingRedDisplayed := true, busHasStopArm := true, stopArmDisplayed := false} == false)

-- no flashing red (P01): flashing red light signal required
#guard (driverMustStop {stoppedForLoadingOrUnloading := true, flashingRedDisplayed := false} == false)

-- not stopped for loading (P01): must be stopped to load or unload schoolchildren
#guard (driverMustStop {stoppedForLoadingOrUnloading := false, flashingRedDisplayed := true} == false)

-- bus lacks required signs (P01): applies to schoolbus equipped with signs as required
#guard (driverMustStop {busHasRequiredSigns := false, stoppedForLoadingOrUnloading := true, flashingRedDisplayed := true} == false)

-- not meeting or overtaking (P01): duty arises upon meeting or overtaking
#guard (driverMustStop {meetingOrOvertaking := false, stoppedForLoadingOrUnloading := true, flashingRedDisplayed := true} == false)

-- two lanes each way, bus on other roadway (P02 P03): multiple-lane highway is two or more lanes each direction; exempt
#guard (driverMustStop {stoppedForLoadingOrUnloading := true, flashingRedDisplayed := true, lanesPerDirection := 2, busOnOtherRoadway := true} == false)

-- three lanes each way, bus on other roadway (P02 P03): over the limit, still multiple-lane
#guard (driverMustStop {stoppedForLoadingOrUnloading := true, flashingRedDisplayed := true, lanesPerDirection := 3, busOnOtherRoadway := true} == false)

-- one lane each way, undivided, bus on other side (P02 P03): one under the multiple-lane limit and not divided; no exception
#guard (driverMustStop {stoppedForLoadingOrUnloading := true, flashingRedDisplayed := true, lanesPerDirection := 1, busOnOtherRoadway := true} == true)

-- divided highway, one lane, bus on other roadway (P02): divided highway exception
#guard (driverMustStop {stoppedForLoadingOrUnloading := true, flashingRedDisplayed := true, highwayIsDivided := true, lanesPerDirection := 1, busOnOtherRoadway := true} == false)

-- multiple-lane, bus on same roadway (P01 P02): exception only when bus is upon the other roadway
#guard (driverMustStop {stoppedForLoadingOrUnloading := true, flashingRedDisplayed := true, highwayIsDivided := true, lanesPerDirection := 2, busOnOtherRoadway := false} == true)

-- private property roadway (P01 P09): section also applies on private property
#guard (driverMustStop {stoppedForLoadingOrUnloading := true, flashingRedDisplayed := true, onPrivateProperty := true} == true)

-- warning: report at 24 hours (P04 P05): within 24 hours, at the limit; agency shall issue
#guard (warningLetterRequired {stoppedForLoadingOrUnloading := true, flashingRedDisplayed := true, violationWitnessedByBusDriver := true, reportDelayHours := some 24, reportHasPlateDescriptionTimePlace := true} == true)

-- warning: report at 23 hours (P04 P05): under 24 hours
#guard (warningLetterRequired {stoppedForLoadingOrUnloading := true, flashingRedDisplayed := true, violationWitnessedByBusDriver := true, reportDelayHours := some 23, reportHasPlateDescriptionTimePlace := true} == true)

-- warning: report at 0 hours (P04 P05): immediate report
#guard (warningLetterRequired {stoppedForLoadingOrUnloading := true, flashingRedDisplayed := true, violationWitnessedByBusDriver := true, reportDelayHours := some 0, reportHasPlateDescriptionTimePlace := true} == true)

-- warning: report at 25 hours (P04 P05): over 24 hours
#guard (warningLetterRequired {stoppedForLoadingOrUnloading := true, flashingRedDisplayed := true, violationWitnessedByBusDriver := true, reportDelayHours := some 25, reportHasPlateDescriptionTimePlace := true} == false)

-- warning: no report (P04 P05): letter follows a report
#guard (warningLetterRequired {stoppedForLoadingOrUnloading := true, flashingRedDisplayed := true, violationWitnessedByBusDriver := true, reportDelayHours := (none : Option Nat), reportHasPlateDescriptionTimePlace := true} == false)

-- warning: not witnessed (P04): the schoolbus driver must have witnessed the violation
#guard (warningLetterRequired {stoppedForLoadingOrUnloading := true, flashingRedDisplayed := true, violationWitnessedByBusDriver := false, reportDelayHours := some 2, reportHasPlateDescriptionTimePlace := true} == false)

-- warning: report missing plate/description/time/place (P04 P05): report must furnish plate number, description, time and place
#guard (warningLetterRequired {stoppedForLoadingOrUnloading := true, flashingRedDisplayed := true, violationWitnessedByBusDriver := true, reportDelayHours := some 2, reportHasPlateDescriptionTimePlace := false} == false)

-- warning: late and incomplete (P04): two failures
#guard (warningLetterRequired {stoppedForLoadingOrUnloading := true, flashingRedDisplayed := true, violationWitnessedByBusDriver := true, reportDelayHours := some 48, reportHasPlateDescriptionTimePlace := false} == false)

end CaliforniaLaw.VEH.S22454
