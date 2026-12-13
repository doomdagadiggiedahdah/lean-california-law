/-!
# Vehicle Code § 21461

Status: **passed**

## The law

Stats. 2004, Ch. 203, Sec. 1 (AB 1951, 2003-04 session). In force from 2005-01-01.

**P01** (a) It is unlawful for a driver of a vehicle to fail to obey a sign or signal defined as regulatory in the federal Manual on Uniform Traffic Control Devices, or a Department of Transportation approved supplement to that manual of a regulatory nature erected or maintained to enhance traffic safety and operations or to indicate and carry out the provisions of this code or a local traffic ordinance or resolution adopted pursuant to a local traffic ordinance, or to fail to obey a device erected or maintained by lawful authority of a public body or official.

**P02** (b) Subdivision (a) does not apply to acts constituting violations under Chapter 9 (commencing with Section 22500) of this division or to acts constituting violations of a local traffic ordinance adopted pursuant to Chapter 9 (commencing with Section 22500).
-/

/-!
## Choices made where the text is open

- (b) removes acts that are violations under Chapter 9 (or a local ordinance under it) from subdivision (a), even if a device was also disobeyed. I applied it to both device kinds, and returned false (not unlawful under this section).
- Whether a sign is "defined as regulatory" in the MUTCD, or a device was erected "by lawful authority", is decided by the DeviceKind field supplied; not checked here.
-/

/-!
## Points a checker marked as unclear or missing

- DeviceKind.regulatory folds the MUTCD-regulatory sign and the Caltrans regulatory supplement, with its purpose condition, into one tag. A supplement sign not erected for the listed purposes cannot be expressed apart from relabelling it as otherLawfulDevice or none.
-/

namespace CaliforniaLaw.VEH.S21461

/-- Kind of sign, signal or device the driver failed to obey (P01). -/
inductive DeviceKind where
  /-- A sign or signal defined as regulatory in the federal MUTCD or a Caltrans-approved regulatory supplement, erected or maintained to enhance traffic safety and operations or to carry out this code or a local traffic ordinance/resolution (P01). -/
  | regulatory
  /-- Any other device erected or maintained by lawful authority of a public body or official (P01). -/
  | otherLawfulDevice
  /-- Not a device covered by the section. -/
  | none
  deriving DecidableEq, Repr

/-- One driver's failure to obey a traffic device (Veh. Code 21461). -/
structure Case where
  /-- Kind of device involved (P01). -/
  device : DeviceKind := .regulatory
  /-- True if the person was driving a vehicle (P01). -/
  isDriver : Bool := true
  /-- True if the driver failed to obey the device (P01). -/
  failedToObey : Bool := false
  /-- True if the act is a violation under Chapter 9 (Section 22500 et seq.) of this division (P02). -/
  violatesChapter9 : Bool := false
  /-- True if the act violates a local traffic ordinance adopted pursuant to Chapter 9 (P02). -/
  violatesLocalOrdinanceUnderChapter9 : Bool := false
  deriving DecidableEq, Repr

-- Helper: the device is one the section covers.
def deviceCovered (d : DeviceKind) : Bool :=
  match d with
  | DeviceKind.regulatory => true
  | DeviceKind.otherLawfulDevice => true
  | DeviceKind.none => false

/-- True if the act is unlawful under subdivision (a) as limited by (b). Does NOT cover penalties or whether the device was validly erected beyond the DeviceKind field. -/
-- "(a) It is unlawful for a driver of a vehicle to fail to obey a sign or signal defined as
-- regulatory in the federal Manual on Uniform Traffic Control Devices, ... or to fail to obey a
-- device erected or maintained by lawful authority of a public body or official."
-- "(b) Subdivision (a) does not apply to acts constituting violations under Chapter 9 (commencing
-- with Section 22500) of this division or to acts constituting violations of a local traffic
-- ordinance adopted pursuant to Chapter 9."
def isUnlawful (c : Case) : Bool :=
  c.isDriver && c.failedToObey && deviceCovered c.device &&
    (!(c.violatesChapter9 || c.violatesLocalOrdinanceUnderChapter9))

-- Tests
#guard isUnlawful { failedToObey := true } == true
#guard isUnlawful { failedToObey := true, device := .otherLawfulDevice } == true
#guard isUnlawful { failedToObey := true, device := .none } == false
#guard isUnlawful { failedToObey := false } == false
#guard isUnlawful { failedToObey := true, isDriver := false } == false
#guard isUnlawful { failedToObey := true, violatesChapter9 := true } == false
#guard isUnlawful { failedToObey := true, violatesLocalOrdinanceUnderChapter9 := true } == false
#guard isUnlawful { failedToObey := true, device := .otherLawfulDevice, violatesChapter9 := true } == false
#guard isUnlawful {} == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- driver fails regulatory sign (P01): failing to obey regulatory sign is unlawful
#guard (isUnlawful {device := .regulatory, isDriver := true, failedToObey := true} == true)

-- driver fails other lawful device (P01): device erected by lawful authority
#guard (isUnlawful {device := .otherLawfulDevice, isDriver := true, failedToObey := true} == true)

-- device not covered (P01): not a covered sign or device
#guard (isUnlawful {device := .none, isDriver := true, failedToObey := true} == false)

-- driver obeyed (P01): no failure to obey
#guard (isUnlawful {device := .regulatory, isDriver := true, failedToObey := false} == false)

-- not a driver (P01): applies to driver of a vehicle
#guard (isUnlawful {device := .regulatory, isDriver := false, failedToObey := true} == false)

-- Chapter 9 violation excluded (P02): (a) does not apply to Chapter 9 violations
#guard (isUnlawful {device := .regulatory, isDriver := true, failedToObey := true, violatesChapter9 := true} == false)

-- local Chapter 9 ordinance excluded (P02): (a) does not apply to local ordinance under Chapter 9
#guard (isUnlawful {device := .regulatory, isDriver := true, failedToObey := true, violatesLocalOrdinanceUnderChapter9 := true} == false)

-- other device, Chapter 9 excluded (P01 P02): exclusion applies to all of (a)
#guard (isUnlawful {device := .otherLawfulDevice, isDriver := true, failedToObey := true, violatesChapter9 := true} == false)

-- both exclusions (P02): excluded
#guard (isUnlawful {device := .otherLawfulDevice, isDriver := true, failedToObey := true, violatesChapter9 := true, violatesLocalOrdinanceUnderChapter9 := true} == false)

-- obeyed, not driver (P01): nothing unlawful
#guard (isUnlawful {device := .otherLawfulDevice, isDriver := false, failedToObey := false} == false)

-- default case (P01): failedToObey defaults false
#guard (isUnlawful {} == false)

-- no device, not driver (P01): not covered
#guard (isUnlawful {device := .none, isDriver := false, failedToObey := true} == false)

end CaliforniaLaw.VEH.S21461
