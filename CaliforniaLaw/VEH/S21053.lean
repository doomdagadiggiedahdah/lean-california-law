/-!
# Vehicle Code § 21053

Status: **passed**

## The law

Stats. 1998, Ch. 877, Sec. 62 (AB 2132, 1997-98 session). In force from 1999-01-01.

**P01** This code, except Chapter 1 (commencing with Section 20000) of Division 10, Article 2 (commencing with Section 23152) of Chapter 12 of Division 11, and Sections 25268 and 25269, does not apply to public employees and publicly owned teams, motor vehicles, and other equipment while actually engaged in work upon the surface of a highway, or work of installation, removal, repairing, or maintaining official traffic control devices.

**P02** This code does apply to those persons and vehicles when traveling to or from their work.
-/

/-!
## Choices made where the text is open

- "Public employees and publicly owned ... equipment" is read as a single class (header flag), and the highway-surface and traffic-control-device work are alternatives (either exempts).
- If a subject is both in exempt work and travelling to or from work, P02 is read as winning (code applies).
- "Traveling to or from their work" is taken as given by the header flag; the text does not define it.
- A public subject flagged both as actually engaged in highway or traffic-device work and as traveling to or from that work at the same time, for a non-excepted provision: P01 says the code does not apply while actually working, and P02 says it does apply while traveling. The section doesn't say which rule wins when both flags are set.
-/

namespace CaliforniaLaw.VEH.S21053

/-- Which part of the Vehicle Code a question is about (P01). -/
inductive Provision where
  /-- Chapter 1 (commencing with Section 20000) of Division 10. -/
  | ch1Div10
  /-- Article 2 (commencing with Section 23152) of Chapter 12 of Division 11. -/
  | art2Ch12Div11
  /-- Section 25268 or Section 25269. -/
  | sec25268or25269
  /-- Any other part of the code. -/
  | other
  deriving DecidableEq, Repr

/-- Facts about a person or vehicle and a provision of the Vehicle Code (VEH 21053). -/
structure Case where
  /-- True if the subject is a public employee or a publicly owned team, motor vehicle, or other equipment (P01). -/
  isPublicEmployeeOrEquipment : Bool := false
  /-- True if the subject is actually engaged in work upon the surface of a highway (P01). -/
  workingOnHighwaySurface : Bool := false
  /-- True if the subject is actually engaged in installing, removing, repairing, or maintaining official traffic control devices (P01). -/
  workingOnTrafficControlDevices : Bool := false
  /-- True if the subject is traveling to or from that work (P02). -/
  travelingToOrFromWork : Bool := false
  /-- The provision of the code in question (P01). -/
  provision : Provision := Provision.other
  deriving DecidableEq, Repr

/-- Helper: the named provisions that are carved out of the exemption. -/
def isExceptedProvision (p : Provision) : Bool :=
  match p with
  | Provision.other => false
  | _ => true

/-- Helper: the subject is within the exemption's scope (public, and actually engaged in
highway-surface work OR traffic-control-device work). -/
def inExemptWork (c : Case) : Bool :=
  c.isPublicEmployeeOrEquipment && (c.workingOnHighwaySurface || c.workingOnTrafficControlDevices)

/-- True if the given provision of the Vehicle Code applies to the subject. It does NOT cover whether the subject violated it. -/
-- "This code, except Chapter 1 ..., Article 2 ..., and Sections 25268 and 25269, does not apply
-- to public employees and publicly owned ... equipment while actually engaged in work upon the
-- surface of a highway, or work of installation, removal, repairing, or maintaining official
-- traffic control devices." (P01)
-- "This code does apply to those persons and vehicles when traveling to or from their work." (P02)
-- Reading: the excepted provisions always apply; otherwise the code does not apply only while
-- in exempt work, and travelling to/from work restores application.
def provisionApplies (c : Case) : Bool :=
  isExceptedProvision c.provision || !inExemptWork c || c.travelingToOrFromWork

#guard provisionApplies { isPublicEmployeeOrEquipment := true, workingOnHighwaySurface := true } == false
#guard provisionApplies { isPublicEmployeeOrEquipment := true, workingOnTrafficControlDevices := true } == false
#guard provisionApplies { isPublicEmployeeOrEquipment := true, workingOnHighwaySurface := true, provision := Provision.ch1Div10 } == true
#guard provisionApplies { isPublicEmployeeOrEquipment := true, workingOnHighwaySurface := true, provision := Provision.art2Ch12Div11 } == true
#guard provisionApplies { isPublicEmployeeOrEquipment := true, workingOnHighwaySurface := true, provision := Provision.sec25268or25269 } == true
#guard provisionApplies { isPublicEmployeeOrEquipment := true, workingOnHighwaySurface := true, travelingToOrFromWork := true } == true
#guard provisionApplies { isPublicEmployeeOrEquipment := false, workingOnHighwaySurface := true } == true
#guard provisionApplies { isPublicEmployeeOrEquipment := true } == true
#guard provisionApplies {} == true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- public on highway, other provision (P01): code does not apply while engaged in highway surface work
#guard (provisionApplies {isPublicEmployeeOrEquipment := true, workingOnHighwaySurface := true, provision := Provision.other} == false)

-- public on traffic devices, other provision (P01): code does not apply while maintaining traffic control devices
#guard (provisionApplies {isPublicEmployeeOrEquipment := true, workingOnTrafficControlDevices := true, provision := Provision.other} == false)

-- public on both kinds of work, other (P01): either work triggers the exemption
#guard (provisionApplies {isPublicEmployeeOrEquipment := true, workingOnHighwaySurface := true, workingOnTrafficControlDevices := true, provision := Provision.other} == false)

-- public on highway, Ch 1 Div 10 (P01): Chapter 1 of Division 10 is excepted from the exemption
#guard (provisionApplies {isPublicEmployeeOrEquipment := true, workingOnHighwaySurface := true, provision := Provision.ch1Div10} == true)

-- public on highway, Art 2 Ch 12 Div 11 (P01): Article 2 of Chapter 12 of Division 11 is excepted
#guard (provisionApplies {isPublicEmployeeOrEquipment := true, workingOnHighwaySurface := true, provision := Provision.art2Ch12Div11} == true)

-- public on highway, 25268/25269 (P01): Sections 25268 and 25269 are excepted
#guard (provisionApplies {isPublicEmployeeOrEquipment := true, workingOnHighwaySurface := true, provision := Provision.sec25268or25269} == true)

-- public on devices, Art 2 Ch 12 Div 11 (P01): excepted provision applies during device work
#guard (provisionApplies {isPublicEmployeeOrEquipment := true, workingOnTrafficControlDevices := true, provision := Provision.art2Ch12Div11} == true)

-- public on devices, 25268/25269 (P01): excepted provision applies during device work
#guard (provisionApplies {isPublicEmployeeOrEquipment := true, workingOnTrafficControlDevices := true, provision := Provision.sec25268or25269} == true)

-- public traveling to work (P02): code applies when traveling to or from work
#guard (provisionApplies {isPublicEmployeeOrEquipment := true, travelingToOrFromWork := true, provision := Provision.other} == true)

-- public not working (P01): exemption only while actually engaged in the work
#guard (provisionApplies {isPublicEmployeeOrEquipment := true, provision := Provision.other} == true)

-- private on highway (P01): exemption is only for public employees and equipment
#guard (provisionApplies {isPublicEmployeeOrEquipment := false, workingOnHighwaySurface := true, provision := Provision.other} == true)

-- private on devices (P01): exemption is only for public employees and equipment
#guard (provisionApplies {isPublicEmployeeOrEquipment := false, workingOnTrafficControlDevices := true, provision := Provision.other} == true)

-- public traveling, excepted provision (P01 P02): applies on both counts
#guard (provisionApplies {isPublicEmployeeOrEquipment := true, travelingToOrFromWork := true, provision := Provision.ch1Div10} == true)

-- default (P01): no exemption facts
#guard (provisionApplies {} == true)

end CaliforniaLaw.VEH.S21053
