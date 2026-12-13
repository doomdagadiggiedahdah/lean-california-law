/-!
# Vehicle Code § 23573

Status: **passed**

## The law

Stats. 2025, Ch. 689, Sec. 22 (AB 366, 2025-26 session). In force from 2026-01-01.

**P01** (a) The Department of Motor Vehicles, upon receipt of the court’s abstract of conviction for a violation listed in subdivision (j), shall inform the convicted person of the requirements of this section and the term for which the person is required to have a functioning, certified ignition interlock device installed.

**P02** The records of the department shall reflect the mandatory use of the device for the term required and the time when the device is required to be installed pursuant to this code.

**P03** (b) The department shall advise the person that installation of a functioning, certified ignition interlock device on a vehicle does not allow the person to drive without a valid driver’s license.

**P04** (c) A person who
is notified by the department pursuant to subdivision (a) shall, within 30 days of notification, complete all of the following:

**P05** (1) Arrange for each vehicle operated by the person to be fitted with a functioning, certified ignition interlock device by a certified ignition interlock device provider under Section 13386.

**P06** (2) Notify the department and provide to the department proof of installation by submitting the “Verification of Installation” form described in paragraph (2) of subdivision (g) of Section 13386.

**P07** (3) Pay to the department a fee sufficient to cover the costs of administration of this section, including startup costs, as determined by the department.

**P08** (d) The department shall place a restriction on the driver’s license record of the convicted
person that states the driver is restricted to driving only vehicles equipped with a functioning, certified ignition interlock device.

**P09** (e) (1) A person who is notified by the department pursuant to subdivision (a) shall arrange for each vehicle with an ignition interlock device to be serviced by the installer at least once every 60 days in order for the installer to recalibrate and monitor the operation of the device.

**P10** (2) The installer shall notify the department if the device is removed or indicates that the person has attempted to remove, bypass, or tamper with the device, or if the person fails three or more times to comply with any requirement for the maintenance or calibration of the ignition interlock device.

**P11** (f) The department shall monitor the installation and maintenance of the
functioning, certified ignition interlock device installed pursuant to subdivision (a).

**P12** (g) (1) A person who is notified by the department, pursuant to subdivision (a), is exempt from the requirements of subdivision (c) if all of the following circumstances occur:

**P13** (A) Within 30 days of the notification, the person certifies to the department all of the following:

**P14** (i) The person does not own a vehicle.

**P15** (ii) The person does not have access to a vehicle at their residence.

**P16** (iii) The person no longer has access to the vehicle being driven by the person when the person was arrested for a violation that subsequently resulted in a conviction for a violation listed in subdivision (j).

**P17** (iv) The person acknowledges that
they are only allowed to drive a vehicle that is fitted with a functioning, certified ignition interlock device and that
they are required to have a valid driver’s license before they can drive.

**P18** (v) The person is subject to the requirements of this section when the person purchases or has access to a vehicle.

**P19** (B) The person’s driver’s license record has been restricted pursuant to subdivision (d).

**P20** (C) The person complies with this section immediately upon commencing operation of a vehicle subject to
the required installation of a functioning, certified ignition interlock device.

**P21** (2) A person who has been granted an exemption pursuant to this subdivision and who subsequently drives a vehicle in violation of the exemption is subject to the penalties of subdivision (i) in addition to any other applicable penalties in law.

**P22** (h) This section does not permit a person to drive without a valid driver’s license.

**P23** (i) A person who is required under subdivision (c) to install a functioning, certified ignition interlock device who willfully fails to install the ignition interlock device within the time period required under subdivision (c) is guilty of a misdemeanor and shall be punished by imprisonment in a county jail for not more than six months or by a fine of not more than five thousand dollars ($5,000), or by both that
fine and imprisonment.

**P24** (j) In addition to all other requirements of this code, a person convicted of any of the following violations shall be punished as follows:

**P25** (1) Upon a conviction of a violation of Section 14601.2, 14601.4, or 14601.5 subsequent to one prior conviction of a violation of Section 23103.5, 23152, or 23153, within a 10-year period, the person shall immediately install a functioning, certified ignition interlock device, pursuant to this section, in all vehicles operated by that person for a term of one year.

**P26** (2) Upon a conviction of a violation of Section 14601.2, 14601.4, or 14601.5 subsequent to two prior convictions of a violation of Section 23103.5, 23152, or 23153, within a 10-year period, or one prior conviction of Section 14601.2, 14601.4, or 14601.5, within a 10-year period, the person shall
immediately install a functioning, certified ignition interlock device, pursuant to this section, in all vehicles operated by that person for a term of two years.

**P27** (3) Upon a conviction of a violation of Section 14601.2, 14601.4, or 14601.5 subsequent to three or more prior convictions of a violation of Section 23103.5, 23152, or 23153, within a 10-year period, or two or more prior convictions of Section 14601.2, 14601.4, or 14601.5, within a 10-year period, the person shall immediately install a functioning, certified ignition interlock device, pursuant to this section, in all vehicles operated by that person for a term of three years.

**P28** (k) The department shall notify the court if a person subject to this section has failed to show proof of installation within 30 days of the department informing the person
that the person is required to install a functioning, certified ignition interlock device.

**P29** (l) Subdivisions (g), (h), (j), (k), and (l) of Section 23575 apply to this section.

**P30** (m) The requirements of this section are in addition to any other requirements of law.

**P31** (n) This section shall become operative on January 1, 2019.

**P32** (o) This section shall remain in effect only until January 1, 2033, and as of that date is repealed, unless a later enacted statute, that is enacted before January 1,
2033, deletes or extends that date.
-/

/-!
## Choices made where the text is open

- Header has no date fact, so the operative date (2019-01-01) and repeal date (2033-01-01) are not modelled. Add one if wanted.
- Tier (j)(1) says "one prior" DUI conviction. I read it as exactly one DUI prior and no 14601.x prior. A person with only one prior 14601.x gets two years under (j)(2).
- A person with one DUI prior plus one 14601.x prior gets two years (longest tier met).
- Exemption (g) does not check that the person was actually notified; I assume the facts describe a notified person.
- "Within the time period" for the misdemeanor: I treat day 30 as still in time and day 31 as late.
- Does the misdemeanor also need a notice fact? Header has only days since notice, so none is checked.
- (j)(2) and (j)(3) say "within a 10-year period" after an "or": does the period cover both alternatives? Header gives counts already inside the period.
- Mixed prior counts (e.g. 1 DUI prior and 1 suspended-license prior, or 1 DUI and 2 suspended-license priors): P25 and P26/P27 both literally apply; the section does not say whether the longest term wins or whether counts combine.
- Whether P25 "one prior conviction" means exactly one or at least one is moot only if the highest matching tier is used; assumed graded tiers.
- Whether the misdemeanor in P23 applies to a person who later loses an exemption (P21 refers to (i) penalties for driving in violation of the exemption, not for failure to install).
-/

/-!
## Points a checker marked as unclear or missing

- P25-P27 - where the tiers overlap (for example 1 DUI prior plus 1 suspended-license prior), the code applies the longest term. The section does not say how overlapping tiers combine, and this is a fair reading. Priors in the two categories are not added together, which matches the text.
- P23 - the misdemeanor covers only willful failure to install. completedInstallRequirements bundles three things: installation, proof to the department, and payment of the fee. A person who installed the device but did not pay the fee or send proof cannot be told apart from one who never installed, and the code would find them guilty if willfulFailure is set.
- P31/P32 - the operative window (2019-01-01 to 2033-01-01) is not modelled. There is no date field.
-/

namespace CaliforniaLaw.VEH.S23573

/-- Facts about a person convicted under the listed Vehicle Code sections. -/
structure Case where
  /-- P25-P27: the current conviction is for a violation of Section 14601.2, 14601.4, or 14601.5. -/
  convictedListedViolation : Bool := false
  /-- P25-P27: number of prior convictions of Section 23103.5, 23152, or 23153 within the 10-year period. -/
  priorDuiConvictions : Nat := 0
  /-- P26-P27: number of prior convictions of Section 14601.2, 14601.4, or 14601.5 within the 10-year period. -/
  priorSuspendedLicenseConvictions : Nat := 0
  /-- P04: days since the department notified the person of the requirement. -/
  daysSinceNotice : Nat := 0
  /-- P05-P06: the person had each vehicle fitted and gave the department proof of installation and paid the fee. -/
  completedInstallRequirements : Bool := false
  /-- P14: certified within 30 days that the person does not own a vehicle. -/
  certifiedNoVehicleOwned : Bool := false
  /-- P15: certified no access to a vehicle at their residence. -/
  certifiedNoVehicleAtResidence : Bool := false
  /-- P16: certified no longer has access to the vehicle driven at arrest. -/
  certifiedNoAccessToArrestVehicle : Bool := false
  /-- P17: certified acknowledgment that they may drive only an interlock-equipped vehicle and need a valid license. -/
  certifiedAcknowledgment : Bool := false
  /-- P18: certified they are subject to this section on purchasing or gaining access to a vehicle. -/
  certifiedSubjectWhenVehicleAcquired : Bool := false
  /-- P12-P13: all of those certifications were made to the department within 30 days of notification. -/
  certifiedWithin30Days : Bool := false
  /-- P19: the person's driver's license record has been restricted under subdivision (d). -/
  licenseRestricted : Bool := false
  /-- P20: the person complies immediately upon commencing operation of a vehicle. -/
  complyOnOperatingVehicle : Bool := true
  /-- P23: the person willfully failed to install the device. -/
  willfulFailure : Bool := false
  deriving DecidableEq, Repr

/-- Required ignition interlock term in years (1, 2, or 3) under P25-P27; 0 if none. Does not cover the 10-year lookback computation, which is given as counts. -/
/- (j)(1) "subsequent to one prior conviction of a violation of Section 23103.5, 23152, or 23153 ... a term of one year."
   (j)(2) "subsequent to two prior convictions of [DUI], or one prior conviction of Section 14601.2, 14601.4, or 14601.5 ... two years."
   (j)(3) "three or more prior convictions of [DUI], or two or more prior convictions of [14601.x] ... three years."
   Reading: the longest tier whose condition is met applies. Tier 1 is "one prior" DUI; with no DUI prior and no
   14601.x prior there is no term. Tier 1 with a 14601.x prior falls to tier 2. -/
def interlockTermYears (c : Case) : Nat :=
  if !c.convictedListedViolation then 0
  else if Nat.ble 3 c.priorDuiConvictions || Nat.ble 2 c.priorSuspendedLicenseConvictions then 3
  else if Nat.ble 2 c.priorDuiConvictions || Nat.ble 1 c.priorSuspendedLicenseConvictions then 2
  else if c.priorDuiConvictions == 1 then 1
  else 0

/-- 1 if the person is exempt from the installation requirements of subdivision (c) under P12-P20; 0 if not. -/
/- (g)(1) "is exempt from the requirements of subdivision (c) if all of the following circumstances occur:
   (A) Within 30 days of the notification, the person certifies ... (i) does not own a vehicle. (ii) no access to a
   vehicle at their residence. (iii) no longer has access to the vehicle [driven at arrest]. (iv) acknowledges ...
   (v) is subject to the requirements ... (B) The person's driver's license record has been restricted ...
   (C) The person complies with this section immediately upon commencing operation of a vehicle". -/
def exemptFromInstall (c : Case) : Nat :=
  if c.certifiedWithin30Days && c.certifiedNoVehicleOwned && c.certifiedNoVehicleAtResidence
      && c.certifiedNoAccessToArrestVehicle && c.certifiedAcknowledgment && c.certifiedSubjectWhenVehicleAcquired
      && c.licenseRestricted && c.complyOnOperatingVehicle then 1 else 0

/-- 1 if the person is guilty of the misdemeanor in P23 (required to install, willfully failed within 30 days, not exempt); 0 if not. -/
/- (i) "A person who is required under subdivision (c) to install ... who willfully fails to install the ignition
   interlock device within the time period required under subdivision (c) is guilty of a misdemeanor".
   Reading: required = convicted with a term > 0; the 30 days run out when more than 30 days have passed. -/
def guiltyOfFailureToInstall (c : Case) : Nat :=
  if Nat.blt 0 (interlockTermYears c) && c.willfulFailure && Nat.blt 30 c.daysSinceNotice
      && !c.completedInstallRequirements && exemptFromInstall c == 0 then 1 else 0

/-- Maximum days between the P04 notification and the deadline to install and report (30). -/
/- (c) "shall, within 30 days of notification, complete all of the following" -/
def installDeadlineDays (c : Case) : Nat :=
  30

/-- Helper for tests: every exemption condition met. -/
def fullExempt : Case :=
  { certifiedNoVehicleOwned := true, certifiedNoVehicleAtResidence := true, certifiedNoAccessToArrestVehicle := true,
    certifiedAcknowledgment := true, certifiedSubjectWhenVehicleAcquired := true, certifiedWithin30Days := true,
    licenseRestricted := true }

#guard interlockTermYears {} == 0
#guard interlockTermYears { convictedListedViolation := true } == 0
#guard interlockTermYears { convictedListedViolation := true, priorDuiConvictions := 1 } == 1
#guard interlockTermYears { convictedListedViolation := true, priorDuiConvictions := 2 } == 2
#guard interlockTermYears { convictedListedViolation := true, priorSuspendedLicenseConvictions := 1 } == 2
#guard interlockTermYears { convictedListedViolation := true, priorDuiConvictions := 3 } == 3
#guard interlockTermYears { convictedListedViolation := true, priorSuspendedLicenseConvictions := 2 } == 3
#guard interlockTermYears { convictedListedViolation := true, priorDuiConvictions := 1, priorSuspendedLicenseConvictions := 1 } == 2
#guard interlockTermYears { priorDuiConvictions := 3 } == 0
#guard exemptFromInstall fullExempt == 1
#guard exemptFromInstall { fullExempt with licenseRestricted := false } == 0
#guard exemptFromInstall { fullExempt with certifiedWithin30Days := false } == 0
#guard exemptFromInstall { fullExempt with complyOnOperatingVehicle := false } == 0
#guard guiltyOfFailureToInstall { convictedListedViolation := true, priorDuiConvictions := 1, willfulFailure := true, daysSinceNotice := 31 } == 1
#guard guiltyOfFailureToInstall { convictedListedViolation := true, priorDuiConvictions := 1, willfulFailure := true, daysSinceNotice := 30 } == 0
#guard guiltyOfFailureToInstall { convictedListedViolation := true, priorDuiConvictions := 1, willfulFailure := false, daysSinceNotice := 31 } == 0
#guard guiltyOfFailureToInstall { fullExempt with convictedListedViolation := true, priorDuiConvictions := 1, willfulFailure := true, daysSinceNotice := 31 } == 0
#guard installDeadlineDays {} == 30

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- one prior DUI gives one year (P25): one prior 23103.5/23152/23153 conviction: term of one year
#guard (interlockTermYears {convictedListedViolation := true, priorDuiConvictions := 1} == 1)

-- two prior DUIs give two years (P26): two prior DUI convictions: two years
#guard (interlockTermYears {convictedListedViolation := true, priorDuiConvictions := 2} == 2)

-- three prior DUIs give three years (P27): three or more prior DUI convictions: three years
#guard (interlockTermYears {convictedListedViolation := true, priorDuiConvictions := 3} == 3)

-- five prior DUIs still three years (P27): three or more: three years, no higher tier
#guard (interlockTermYears {convictedListedViolation := true, priorDuiConvictions := 5} == 3)

-- one prior suspended-license conviction gives two years (P26): one prior 14601.x conviction: two years
#guard (interlockTermYears {convictedListedViolation := true, priorSuspendedLicenseConvictions := 1} == 2)

-- two prior suspended-license convictions give three years (P27): two or more prior 14601.x convictions: three years
#guard (interlockTermYears {convictedListedViolation := true, priorSuspendedLicenseConvictions := 2} == 3)

-- four prior suspended-license convictions give three years (P27): two or more: three years
#guard (interlockTermYears {convictedListedViolation := true, priorSuspendedLicenseConvictions := 4} == 3)

-- no priors gives no term (P25 P26 P27): every tier needs at least one prior conviction
#guard (interlockTermYears {convictedListedViolation := true} == 0)

-- priors but current conviction not listed (P25 P27): the tiers apply only on conviction of 14601.2, 14601.4 or 14601.5
#guard (interlockTermYears {convictedListedViolation := false, priorDuiConvictions := 3} == 0)

-- deadline is 30 days (P04): within 30 days of notification
#guard (installDeadlineDays {} == 30)

-- all exemption conditions met (P12 P13 P14 P15 P16 P17 P18 P19 P20): every certification within 30 days, license restricted, complies on operating
#guard (exemptFromInstall {convictedListedViolation := true, priorDuiConvictions := 1, daysSinceNotice := 10, certifiedNoVehicleOwned := true, certifiedNoVehicleAtResidence := true, certifiedNoAccessToArrestVehicle := true, certifiedAcknowledgment := true, certifiedSubjectWhenVehicleAcquired := true, certifiedWithin30Days := true, licenseRestricted := true, complyOnOperatingVehicle := true} == 1)

-- exemption fails: owns a vehicle (P12 P14): all of the certifications are required
#guard (exemptFromInstall {convictedListedViolation := true, priorDuiConvictions := 1, daysSinceNotice := 10, certifiedNoVehicleOwned := false, certifiedNoVehicleAtResidence := true, certifiedNoAccessToArrestVehicle := true, certifiedAcknowledgment := true, certifiedSubjectWhenVehicleAcquired := true, certifiedWithin30Days := true, licenseRestricted := true, complyOnOperatingVehicle := true} == 0)

-- exemption fails: no acknowledgment (P12 P17): all of the certifications are required
#guard (exemptFromInstall {convictedListedViolation := true, priorDuiConvictions := 1, daysSinceNotice := 10, certifiedNoVehicleOwned := true, certifiedNoVehicleAtResidence := true, certifiedNoAccessToArrestVehicle := true, certifiedAcknowledgment := false, certifiedSubjectWhenVehicleAcquired := true, certifiedWithin30Days := true, licenseRestricted := true, complyOnOperatingVehicle := true} == 0)

-- exemption fails: certified late (P13): certification must be within 30 days of notification
#guard (exemptFromInstall {convictedListedViolation := true, priorDuiConvictions := 1, daysSinceNotice := 40, certifiedNoVehicleOwned := true, certifiedNoVehicleAtResidence := true, certifiedNoAccessToArrestVehicle := true, certifiedAcknowledgment := true, certifiedSubjectWhenVehicleAcquired := true, certifiedWithin30Days := false, licenseRestricted := true, complyOnOperatingVehicle := true} == 0)

-- exemption fails: license not restricted (P19): license record must be restricted under (d)
#guard (exemptFromInstall {convictedListedViolation := true, priorDuiConvictions := 1, daysSinceNotice := 10, certifiedNoVehicleOwned := true, certifiedNoVehicleAtResidence := true, certifiedNoAccessToArrestVehicle := true, certifiedAcknowledgment := true, certifiedSubjectWhenVehicleAcquired := true, certifiedWithin30Days := true, licenseRestricted := false, complyOnOperatingVehicle := true} == 0)

-- exemption fails: does not comply on operating (P20): must comply immediately on commencing operation
#guard (exemptFromInstall {convictedListedViolation := true, priorDuiConvictions := 1, daysSinceNotice := 10, certifiedNoVehicleOwned := true, certifiedNoVehicleAtResidence := true, certifiedNoAccessToArrestVehicle := true, certifiedAcknowledgment := true, certifiedSubjectWhenVehicleAcquired := true, certifiedWithin30Days := true, licenseRestricted := true, complyOnOperatingVehicle := false} == 0)

-- willful failure past day 30 (P04 P23): required, not exempt, willfully failed to install within 30 days
#guard (guiltyOfFailureToInstall {convictedListedViolation := true, priorDuiConvictions := 1, daysSinceNotice := 31, completedInstallRequirements := false, willfulFailure := true} == 1)

-- no willfulness (P23): misdemeanor needs willful failure
#guard (guiltyOfFailureToInstall {convictedListedViolation := true, priorDuiConvictions := 1, daysSinceNotice := 31, completedInstallRequirements := false, willfulFailure := false} == 0)

-- day 30 not yet past the period (P04 P23): still within the 30 days; failure within the period not yet complete
#guard (guiltyOfFailureToInstall {convictedListedViolation := true, priorDuiConvictions := 1, daysSinceNotice := 30, completedInstallRequirements := false, willfulFailure := true} == 0)

-- installed in time (P04 P23): installed; no failure
#guard (guiltyOfFailureToInstall {convictedListedViolation := true, priorDuiConvictions := 1, daysSinceNotice := 45, completedInstallRequirements := true, willfulFailure := false} == 0)

-- exempt person not guilty (P12 P23): exempt from (c), so not required under (c) to install
#guard (guiltyOfFailureToInstall {convictedListedViolation := true, priorDuiConvictions := 1, daysSinceNotice := 31, certifiedNoVehicleOwned := true, certifiedNoVehicleAtResidence := true, certifiedNoAccessToArrestVehicle := true, certifiedAcknowledgment := true, certifiedSubjectWhenVehicleAcquired := true, certifiedWithin30Days := true, licenseRestricted := true, complyOnOperatingVehicle := true, willfulFailure := true} == 0)

-- no term, not guilty (P23 P25): not a person required under (c) to install
#guard (guiltyOfFailureToInstall {convictedListedViolation := false, daysSinceNotice := 31, willfulFailure := true} == 0)

end CaliforniaLaw.VEH.S23573
