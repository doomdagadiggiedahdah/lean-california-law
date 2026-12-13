/-!
# Vehicle Code § 23575

Status: **passed with doubts**

## The law

Stats. 2025, Ch. 689, Sec. 24 (AB 366, 2025-26 session). In force from 2026-01-01.

**P01** (a) The court shall require a person convicted of a violation of Section 14601.2 to install a functioning, certified ignition interlock device on any vehicle that the person operates and prohibit the person from operating a motor vehicle unless the vehicle is equipped with a functioning, certified ignition interlock device.

**P02** The term of the restriction shall be determined by the court for a period not to exceed three years from the date of conviction.

**P03** The court shall notify the Department of Motor Vehicles, as specified in subdivision (a) of Section 1803, of the terms of the restrictions in accordance with subdivision (a) of Section 1804.

**P04** The Department of Motor Vehicles shall place the restriction in the person’s records in the Department of Motor Vehicles.

**P05** (b) The
court shall include on the abstract of conviction or violation submitted to the Department of Motor Vehicles under Section 1803 or 1816 the requirement and term for the use of a functioning, certified ignition interlock device.

**P06** The records of the department shall reflect mandatory use of the device for the term ordered by the court.

**P07** (c) The court shall advise the person that installation of an ignition interlock device on a vehicle does not allow the person to drive without a valid driver’s license.

**P08** (d) A person whose driving privilege is restricted by the court pursuant to this section shall arrange for each vehicle with a functioning, certified ignition interlock device to be serviced by the installer at least once every 60 days in order for the installer to recalibrate and monitor the operation of the device.

**P09** The installer shall notify the court if the device is removed or
indicates that the person has attempted to remove, bypass, or tamper with the device, or if the person fails three or more times to comply with any requirement for the maintenance or calibration of the ignition interlock device.

**P10** There is no obligation for the installer to notify the court if the person has complied with all of the requirements of this article.

**P11** (e) The court shall monitor the installation and maintenance of a functioning, certified ignition interlock device restriction ordered pursuant to subdivision (a) or (i).

**P12** If a person fails to comply with the court order, the court shall give notice of the fact to the department pursuant to Section 40509.1.

**P13** (f) Nothing in this section permits a person to drive without a valid driver’s license.

**P14** (g) Pursuant to this section, an out-of-state resident who otherwise
would qualify for an ignition interlock device restricted license in California shall be prohibited from operating a motor vehicle in California unless that vehicle is equipped with a functioning, certified ignition interlock device.

**P15** An ignition interlock device is not required to be installed on any vehicle owned by the defendant that is not driven in California.

**P16** (h) If a medical problem does not permit a person to breathe with sufficient strength to activate the device, that person shall only have the suspension option.

**P17** (i) This section does not restrict a court from requiring installation of a functioning, certified ignition interlock device and prohibiting operation of a motor vehicle unless that vehicle is equipped with a functioning, certified ignition interlock device for a person to whom subdivision (a) does not apply.

**P18** The term of the restriction shall be determined by the
court for a period not to exceed three years from the date of conviction.

**P19** The court shall notify the Department of Motor Vehicles, as specified in subdivision (a) of Section 1803, of the terms of the restrictions in accordance with subdivision (a) of Section 1804.

**P20** The Department of Motor Vehicles shall place the restriction in the person’s records in the Department of Motor Vehicles.

**P21** (j) For the purposes of this section, “vehicle” does not include a motorcycle until the state certifies an ignition interlock device that can be installed on a motorcycle.

**P22** Any person subject to an ignition interlock device restriction shall not operate a motorcycle for the duration of the ignition interlock device restriction period.

**P23** (k) (1) For the purposes of this section, “owned” means solely owned or owned in conjunction with another person or legal entity.

**P24** (2) For purposes of this section, “operates” includes operating a vehicle that is not owned by the person subject to this section.
( l ) For the purposes of this section, “bypass” means either of the following:

**P25** (1) Failure to take any random retest.

**P26** (2) Failure to pass any random retest with a breath alcohol concentration not exceeding 0.03 percent breath alcohol concentration.

**P27** (m) The department shall adopt regulations specifying the intervals between random retests.

**P28** (n) For purposes of this section, “random retest” means a breath test performed by the driver upon a certified ignition interlock device at random intervals
after the initial engine startup breath test and while the vehicle’s motor is running.

**P29** (o) This section shall become operative on January 1, 2019.

**P30** (p) This section shall remain in effect only until January 1, 2033, and as of that date is repealed, unless a later enacted statute, that is enacted before January 1,
2033, deletes or extends that date.
-/

/-!
## Doubts

- The restriction lasts only for the term the court ordered, counted from the date of conviction, and the motorcycle ban runs 'for the duration of the ... restriction period'. The facts hold courtOrderedTermMonths and asOf but no conviction date, so vehicleRule cannot tell whether the restriction is still running. The doc comment says term length is not covered, but leaving it out changes the answer vehicleRule gives. For example: Person convicted under 14601.2 on 2021-03-01 with a 24-month restriction; question asked 2026-06-01. The restriction ended in 2023, so the section imposes no device requirement and no motorcycle ban. With basis = convictedUnder14601_2, the facts force deviceRequired (or mayNotOperate for a motorcycle).
-/

/-!
## Choices made where the text is open

- Term boundary (P02, P18): I treat the restriction as running while months since conviction is less than the ordered term (capped at 36). Is operation at exactly 36 months still restricted?
- P16 "only the suspension option": I read it as operating is prohibited, for both mandatory and discretionary restrictions. Is that right?
- P15 exemption: I apply it only when the person owns the vehicle and it is not driven in California; a non-owned vehicle never gets it. Motorcycle and medical prohibitions are not lifted by P15.
- P21 and P22: I assume the state has not certified a motorcycle device, so a motorcycle is prohibited for anyone with a running restriction. Does P22 apply to discretionary (subdivision (i)) restrictions too? I assumed yes.
- P29 and P30: the year is the only date used, so "operative 2019-01-01" and "repealed 2033-01-01" are tested by calendar year alone.
- P21 says "vehicle" excludes motorcycles, but P22 bans them; I let P22 control.
- Header may be missing a fact: whether the person has a valid license (P07, P13) and whether the person is convicted under 14601.2 versus discretionary only partly distinguishes P01 from P17; no fact needed beyond that.
- Months since conviction exactly equal to the ordered term (e.g. 36 of 36): whether the restriction still applies on that day is not stated.
- California resident (not out-of-state) with a vehicle not driven in California: P15 sits in the out-of-state subdivision, so whether it applies to residents is unclear.
- Out-of-state resident with a vehicle not owned and not driven in California: P15 speaks only of vehicles owned by the defendant.
- Installer notice or service duty when no restriction was ordered (basis none): P08/P09 assume a restricted person.
- Medical problem combined with no restriction or with an expired term: whether the "suspension option" still applies.
-/

/-!
## Points a checker marked as unclear or missing

- P16 says the person 'shall only have the suspension option'. The code reads this as operating being prohibited. That is a fair reading of the words.
- The 'three years from the date of conviction' term (P02, P18) is counted as 36 whole months, and the restriction ends when monthsSinceConviction reaches the term. This is a reasonable granularity choice.
- P15's exemption applies only to vehicles 'owned by the defendant' that are not driven in California. A non-owned vehicle driven only outside California still gets deviceRequired. That follows the literal words.
- P14 covers an out-of-state resident who 'otherwise would qualify for an ignition interlock device restricted license in California'. That status does not depend on a court order. The model only applies a rule when basis != none, and it has no fact for 'would qualify for a restricted license', so this prohibition can't be expressed for a person with no ordered restriction. The outOfStateResident field is never read.
- P21 says motorcycles are not a 'vehicle' only until the state certifies a motorcycle device. The model assumes no certification and has no fact for it. P22 bans operating a motorcycle during the restriction in any case, so the result is the same today.
- P25/P26 define 'bypass' with a 0.03 percent breath alcohol threshold, but there is no numeric retest field. Bypass is folded into tamperIndicated, so the 0.03 boundary can't be tested.
-/

namespace CaliforniaLaw.VEH.S23575

/-- How the person came to be restricted (P01, P17). -/
inductive Basis where
  /-- Convicted of a violation of Section 14601.2; the court must order the restriction (P01). -/
  | convictedUnder14601_2
  /-- Court ordered the restriction in its discretion for a person to whom subdivision (a) does not apply (P17). -/
  | discretionary
  /-- No restriction was ordered. -/
  | none
  deriving DecidableEq, Repr

/-- The facts about one person and one vehicle they want to operate. -/
structure Case where
  /-- Basis of the restriction (P01, P17). -/
  basis : Basis := Basis.none
  /-- Calendar year of the operation or event in question (P29, P30: operative 2019-01-01, repealed 2033-01-01). -/
  year : Nat := 2026
  /-- True if a later statute enacted before 2033-01-01 deleted or extended the repeal date (P30). -/
  repealExtended : Bool := false
  /-- Months from the date of conviction to the day of operation (P02, P18). -/
  monthsSinceConviction : Nat := 0
  /-- Term of the restriction the court ordered, in months from conviction (P02, P18; the court may not exceed 36). -/
  orderedTermMonths : Nat := 36
  /-- True if the vehicle is a motorcycle (P21, P22). Assume the state has not certified a motorcycle device. -/
  vehicleIsMotorcycle : Bool := false
  /-- True if the vehicle will be driven in California (P15). -/
  drivenInCalifornia : Bool := true
  /-- True if the person is an out-of-state resident (P14). -/
  outOfStateResident : Bool := false
  /-- True if a medical problem prevents the person from breathing hard enough to activate the device (P16). -/
  medicalCannotActivate : Bool := false
  /-- True if the vehicle is already equipped with a functioning, certified interlock device (P01). -/
  vehicleHasDevice : Bool := false
  /-- True if the person owns the vehicle, alone or with another (P23). Ownership does not matter for operating a vehicle (P24). -/
  personOwnsVehicle : Bool := true
  /-- Days since the device was last serviced by the installer (P08). -/
  daysSinceLastService : Nat := 0
  /-- True if the device was removed (P09). -/
  deviceRemoved : Bool := false
  /-- True if the device indicates the person attempted to remove, bypass or tamper with it (P09). Bypass means failing or missing a random retest above 0.03 percent (P25, P26). -/
  tamperIndicated : Bool := false
  /-- Number of times the person failed to comply with a maintenance or calibration requirement (P09). -/
  maintenanceFailures : Nat := 0
  deriving DecidableEq, Repr

/-- What the person may do with the vehicle. -/
inductive OperationRule where
  /-- Operating is allowed only if the vehicle has a functioning, certified device. -/
  | deviceRequired
  /-- Operating is prohibited outright (motorcycle, or medical suspension-only option). -/
  | prohibited
  /-- This section places no interlock condition on operating this vehicle. -/
  | noCondition
  deriving DecidableEq, Repr

/-- True if the section is operative on the year in question. -/
def inForce (c : Case) : Bool :=
  decide (c.year ≥ 2019) && (decide (c.year < 2033) || c.repealExtended)

/-- True if a restriction was ordered and its term (capped at 36 months) has not run out.
Reading: the term ends when the months since conviction reach the ordered term. -/
def restrictionRunning (c : Case) : Bool :=
  (c.basis != Basis.none) && decide (c.monthsSinceConviction < Nat.min c.orderedTermMonths 36)

/-- Which rule this section applies to the person operating this vehicle on the day in question (P01, P14-P18, P21-P22, P29-P30).
Does NOT cover the need for a valid driver's license (P07, P13) or any other law. -/
/- "The court shall require a person convicted ... to install a functioning, certified ignition interlock device on any vehicle that the person operates and prohibit the person from operating a motor vehicle unless the vehicle is equipped..." (P01)
   "The term ... not to exceed three years from the date of conviction." (P02, P18)
   "An ignition interlock device is not required to be installed on any vehicle owned by the defendant that is not driven in California." (P15)
   "If a medical problem does not permit a person to breathe with sufficient strength ... that person shall only have the suspension option." (P16) -- read as: operating prohibited.
   "Any person subject to an ignition interlock device restriction shall not operate a motorcycle for the duration..." (P22)
   "This section shall become operative on January 1, 2019." / "remain in effect only until January 1, 2033" (P29, P30)
   Out-of-state residents (P14) get the same device rule. -/
def operationRule (c : Case) : OperationRule :=
  if !inForce c || !restrictionRunning c then OperationRule.noCondition
  else if c.vehicleIsMotorcycle then OperationRule.prohibited
  else if c.medicalCannotActivate then OperationRule.prohibited
  else if c.personOwnsVehicle && !c.drivenInCalifornia then OperationRule.noCondition
  else OperationRule.deviceRequired

/-- 1 if the installer must notify the court under P09 (device removed, tamper/bypass indicated, or three or more maintenance/calibration failures), else 0.
Does NOT cover the court's duty to notify the DMV. -/
/- "The installer shall notify the court if the device is removed or indicates that the person has attempted to remove, bypass, or tamper with the device, or if the person fails three or more times to comply..." (P09)
   "There is no obligation ... if the person has complied with all of the requirements" (P10) -/
def installerMustNotifyCourt (c : Case) : Nat :=
  if c.deviceRemoved || c.tamperIndicated || decide (c.maintenanceFailures ≥ 3) then 1 else 0

/-- 1 if the person has gone more than 60 days since the last installer service (P08), else 0. -/
/- "serviced by the installer at least once every 60 days" (P08) -/
def serviceOverdue (c : Case) : Nat :=
  if decide (c.daysSinceLastService > 60) then 1 else 0

#guard operationRule { basis := Basis.convictedUnder14601_2 } == OperationRule.deviceRequired
#guard operationRule {} == OperationRule.noCondition
#guard operationRule { basis := Basis.discretionary } == OperationRule.deviceRequired
#guard operationRule { basis := Basis.convictedUnder14601_2, monthsSinceConviction := 35 } == OperationRule.deviceRequired
#guard operationRule { basis := Basis.convictedUnder14601_2, monthsSinceConviction := 36 } == OperationRule.noCondition
#guard operationRule { basis := Basis.convictedUnder14601_2, orderedTermMonths := 12, monthsSinceConviction := 12 } == OperationRule.noCondition
#guard operationRule { basis := Basis.convictedUnder14601_2, year := 2018 } == OperationRule.noCondition
#guard operationRule { basis := Basis.convictedUnder14601_2, year := 2033 } == OperationRule.noCondition
#guard operationRule { basis := Basis.convictedUnder14601_2, year := 2033, repealExtended := true } == OperationRule.deviceRequired
#guard operationRule { basis := Basis.convictedUnder14601_2, vehicleIsMotorcycle := true } == OperationRule.prohibited
#guard operationRule { basis := Basis.convictedUnder14601_2, medicalCannotActivate := true } == OperationRule.prohibited
#guard operationRule { basis := Basis.convictedUnder14601_2, drivenInCalifornia := false } == OperationRule.noCondition
#guard operationRule { basis := Basis.convictedUnder14601_2, drivenInCalifornia := false, personOwnsVehicle := false } == OperationRule.deviceRequired
#guard installerMustNotifyCourt { maintenanceFailures := 2 } == 0
#guard installerMustNotifyCourt { maintenanceFailures := 3 } == 1
#guard installerMustNotifyCourt { deviceRemoved := true } == 1
#guard installerMustNotifyCourt { tamperIndicated := true } == 1
#guard serviceOverdue { daysSinceLastService := 60 } == 0
#guard serviceOverdue { daysSinceLastService := 61 } == 1

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- convicted, in term, no device yet (P01 P02): court must require device on any vehicle operated
#guard (operationRule { basis := Basis.convictedUnder14601_2, monthsSinceConviction := 10 } == OperationRule.deviceRequired)

-- no restriction (P01 P17): no order, no condition
#guard (operationRule { basis := Basis.none } == OperationRule.noCondition)

-- discretionary order (P17 P18): court may order device for others
#guard (operationRule { basis := Basis.discretionary, monthsSinceConviction := 5 } == OperationRule.deviceRequired)

-- vehicle not owned (P24): operates includes vehicles not owned
#guard (operationRule { basis := Basis.convictedUnder14601_2, personOwnsVehicle := false } == OperationRule.deviceRequired)

-- one month past ordered term (P02): term ended
#guard (operationRule { basis := Basis.convictedUnder14601_2, orderedTermMonths := 12, monthsSinceConviction := 13 } == OperationRule.noCondition)

-- 37 months, 36 month term (P02): past three years
#guard (operationRule { basis := Basis.convictedUnder14601_2, orderedTermMonths := 36, monthsSinceConviction := 37 } == OperationRule.noCondition)

-- 35 months, 36 month term (P02): within three years
#guard (operationRule { basis := Basis.convictedUnder14601_2, orderedTermMonths := 36, monthsSinceConviction := 35 } == OperationRule.deviceRequired)

-- ordered 48 months, at month 40 (P02): term may not exceed three years
#guard (operationRule { basis := Basis.convictedUnder14601_2, orderedTermMonths := 48, monthsSinceConviction := 40 } == OperationRule.noCondition)

-- motorcycle while restricted (P21 P22): may not operate a motorcycle during restriction
#guard (operationRule { basis := Basis.convictedUnder14601_2, vehicleIsMotorcycle := true } == OperationRule.prohibited)

-- motorcycle, no restriction (P22): only restricted persons barred
#guard (operationRule { basis := Basis.none, vehicleIsMotorcycle := true } == OperationRule.noCondition)

-- medical problem (P16): suspension option only
#guard (operationRule { basis := Basis.convictedUnder14601_2, medicalCannotActivate := true } == OperationRule.prohibited)

-- out-of-state resident in California (P14): may operate in CA only with device
#guard (operationRule { basis := Basis.convictedUnder14601_2, outOfStateResident := true, drivenInCalifornia := true } == OperationRule.deviceRequired)

-- out-of-state resident, owned car not driven in CA (P14 P15): device not required on owned vehicle not driven in CA
#guard (operationRule { basis := Basis.convictedUnder14601_2, outOfStateResident := true, drivenInCalifornia := false, personOwnsVehicle := true } == OperationRule.noCondition)

-- year 2018 before operative (P29): operative 2019-01-01
#guard (operationRule { basis := Basis.convictedUnder14601_2, year := 2018 } == OperationRule.noCondition)

-- year 2032 still in effect (P30): before repeal
#guard (operationRule { basis := Basis.convictedUnder14601_2, year := 2032 } == OperationRule.deviceRequired)

-- year 2033 repealed (P30): repealed as of 2033-01-01
#guard (operationRule { basis := Basis.convictedUnder14601_2, year := 2033 } == OperationRule.noCondition)

-- year 2033 repeal extended (P30): later statute extended the date
#guard (operationRule { basis := Basis.convictedUnder14601_2, year := 2033, repealExtended := true } == OperationRule.deviceRequired)

-- three maintenance failures (P09): three or more
#guard (installerMustNotifyCourt { basis := Basis.convictedUnder14601_2, maintenanceFailures := 3 } == 1)

-- two maintenance failures (P09 P10): under three
#guard (installerMustNotifyCourt { basis := Basis.convictedUnder14601_2, maintenanceFailures := 2 } == 0)

-- device removed (P09): removal must be reported
#guard (installerMustNotifyCourt { basis := Basis.convictedUnder14601_2, deviceRemoved := true } == 1)

-- tamper indicated (P09): tamper/bypass must be reported
#guard (installerMustNotifyCourt { basis := Basis.convictedUnder14601_2, tamperIndicated := true } == 1)

-- fully compliant (P10): no obligation when compliant
#guard (installerMustNotifyCourt { basis := Basis.convictedUnder14601_2 } == 0)

-- service 60 days (P08): at least once every 60 days
#guard (serviceOverdue { basis := Basis.convictedUnder14601_2, daysSinceLastService := 60 } == 0)

-- service 61 days (P08): more than 60
#guard (serviceOverdue { basis := Basis.convictedUnder14601_2, daysSinceLastService := 61 } == 1)

end CaliforniaLaw.VEH.S23575
