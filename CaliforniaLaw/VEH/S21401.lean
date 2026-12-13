/-!
# Vehicle Code § 21401

Status: **passed**

## The law

Stats. 2004, Ch. 889, Sec. 6 (AB 2853, 2003-04 session). In force from 2004-09-29.

**P01** (a) Except as provided in Section 21374, only those official traffic control devices that conform to the uniform standards and specifications promulgated by the Department of Transportation shall be placed upon a street or highway.

**P02** (b) Any traffic signal controller that is newly installed or upgraded by the Department of Transportation shall be of a standard traffic signal communication protocol capable of two-way communications.

**P03** A local authority may follow this requirement.

**P04** (c) In recognition of the state and local interests served by the action made optional for a local authority in subdivision (b), the Legislature encourages local agencies to continue taking the action formerly mandated by this section.

**P05** However nothing in this subdivision may be construed to impose any liability on a local agency that does not continue to take the formerly mandated action.
-/

/-!
## Choices made where the text is open

- A signal controller is checked only against the protocol rule (b), not also as a traffic control device under (a). A person should confirm whether a controller is also an "official traffic control device".
- "Newly installed or upgraded" is taken as one yes/no (installedByCaltrans); the header has no separate fact for whether the work was a new installation or upgrade.
- A signal controller that does not conform to the uniform standards: unclear whether a controller is also an "official traffic control device" under subdivision (a).
-/

/-!
## Points a checker marked as unclear or missing

- installedByCaltrans merges 'newly installed' and 'upgraded' into one fact. A controller Caltrans neither installs nor upgrades has to be entered as false, and the answer is then correct.
- P04-P05 (encouragement to local agencies, no liability) are not modeled. They are non-binding and produce no requirement, so the compliance answer does not change.
-/

namespace CaliforniaLaw.VEH.S21401

/-- What is being installed (P01-P02). -/
inductive Subject where
  /-- An official traffic control device placed on a street or highway (P01). -/
  | controlDevice
  /-- A traffic signal controller (P02). -/
  | signalController
  deriving DecidableEq, Repr

/-- An installation to check. -/
structure Case where
  /-- What is being installed. -/
  subject : Subject := Subject.controlDevice
  /-- The device conforms to the uniform standards and specifications promulgated by the Department of Transportation (P01). -/
  conformsToStandards : Bool := false
  /-- An exception under Section 21374 applies to the device (P01). -/
  exceptedUnder21374 : Bool := false
  /-- The controller is newly installed or upgraded by the Department of Transportation itself (not a local authority) (P02-P03). -/
  installedByCaltrans : Bool := false
  /-- The controller uses a standard traffic signal communication protocol capable of two-way communications (P02). -/
  standardTwoWayProtocol : Bool := false
  deriving DecidableEq, Repr

/-- True if the installation meets what this section requires: a device must conform to standards or be excepted under 21374; a controller newly installed/upgraded by the Department must have a standard two-way protocol; a local authority's controller is not required (optional, P03-P05). Does NOT cover liability. -/
-- (a) "Except as provided in Section 21374, only those official traffic control devices
-- that conform to the uniform standards and specifications ... shall be placed upon a
-- street or highway."
-- (b) "Any traffic signal controller that is newly installed or upgraded by the Department
-- of Transportation shall be of a standard traffic signal communication protocol capable
-- of two-way communications. A local authority may follow this requirement."
def meetsRequirements (c : Case) : Bool :=
  match c.subject with
  | Subject.controlDevice => c.conformsToStandards || c.exceptedUnder21374
  | Subject.signalController => !c.installedByCaltrans || c.standardTwoWayProtocol

#guard meetsRequirements { subject := Subject.controlDevice, conformsToStandards := true }
#guard !meetsRequirements { subject := Subject.controlDevice }
#guard meetsRequirements { subject := Subject.controlDevice, exceptedUnder21374 := true }
#guard meetsRequirements { subject := Subject.controlDevice, conformsToStandards := true, exceptedUnder21374 := true }
#guard meetsRequirements { subject := Subject.signalController, installedByCaltrans := true, standardTwoWayProtocol := true }
#guard !meetsRequirements { subject := Subject.signalController, installedByCaltrans := true, standardTwoWayProtocol := false }
#guard meetsRequirements { subject := Subject.signalController, installedByCaltrans := false, standardTwoWayProtocol := false }
#guard meetsRequirements { subject := Subject.signalController, installedByCaltrans := false, standardTwoWayProtocol := true }

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- conforming device (P01): conforms to standards
#guard (meetsRequirements {subject := Subject.controlDevice, conformsToStandards := true} == true)

-- nonconforming device (P01): only conforming devices may be placed
#guard (meetsRequirements {subject := Subject.controlDevice, conformsToStandards := false, exceptedUnder21374 := false} == false)

-- excepted device (P01): except as provided in 21374
#guard (meetsRequirements {subject := Subject.controlDevice, conformsToStandards := false, exceptedUnder21374 := true} == true)

-- conforming and excepted (P01): conforms
#guard (meetsRequirements {subject := Subject.controlDevice, conformsToStandards := true, exceptedUnder21374 := true} == true)

-- device with protocol flags irrelevant (P01): protocol rule is for controllers
#guard (meetsRequirements {subject := Subject.controlDevice, conformsToStandards := true, installedByCaltrans := true, standardTwoWayProtocol := false} == true)

-- nonconforming device with protocol (P01): protocol does not cure nonconformity
#guard (meetsRequirements {subject := Subject.controlDevice, conformsToStandards := false, installedByCaltrans := true, standardTwoWayProtocol := true} == false)

-- Caltrans controller with protocol (P02): two-way protocol
#guard (meetsRequirements {subject := Subject.signalController, conformsToStandards := true, installedByCaltrans := true, standardTwoWayProtocol := true} == true)

-- Caltrans controller without protocol (P02): Department must use two-way protocol
#guard (meetsRequirements {subject := Subject.signalController, conformsToStandards := true, installedByCaltrans := true, standardTwoWayProtocol := false} == false)

-- Caltrans controller without protocol, excepted (P01 P02): 21374 exception is only to subdivision (a)
#guard (meetsRequirements {subject := Subject.signalController, conformsToStandards := true, exceptedUnder21374 := true, installedByCaltrans := true, standardTwoWayProtocol := false} == false)

-- local controller without protocol (P03 P05): optional for local authority
#guard (meetsRequirements {subject := Subject.signalController, conformsToStandards := true, installedByCaltrans := false, standardTwoWayProtocol := false} == true)

-- local controller with protocol (P03): may follow the requirement
#guard (meetsRequirements {subject := Subject.signalController, conformsToStandards := true, installedByCaltrans := false, standardTwoWayProtocol := true} == true)

-- device nothing (P01): default device neither conforms nor excepted
#guard (meetsRequirements {} == false)

end CaliforniaLaw.VEH.S21401
