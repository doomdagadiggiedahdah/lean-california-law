/-!
# Vehicle Code § 21400

Status: **passed**

## The law

Stats. 2021, Ch. 690, Sec. 2 (AB 43, 2021-22 session). In force from 2022-01-01.

**P01** (a) The Department of Transportation shall, after consultation with local agencies and public hearings, adopt rules and regulations prescribing uniform standards and specifications for all official traffic control devices placed pursuant to this code, including, but not limited to, stop signs, yield right-of-way signs, speed restriction signs, railroad warning approach signs, street name signs, lines and markings on the roadway, and stock crossing signs placed pursuant to Section 21364.

**P02** (b) The Department of Transportation shall, after notice and public hearing, determine and publicize the specifications for uniform types of warning signs, lights, and devices to be placed upon a
highway by a person engaged in performing work that interferes with or endangers the safe movement of traffic upon that highway.

**P03** (c) Only those signs, lights, and devices as are provided for in this section shall be placed upon a highway to warn traffic of work that is being performed on the highway.

**P04** (d) Control devices or markings installed upon traffic barriers on or after January 1, 1984, shall conform to the uniform standards and specifications required by this section.
-/

/-!
## Choices made where the text is open

- P03: "Only those signs, lights, and devices as are provided for in this section" — I read this as work-warning devices that conform to the Department's published specifications. Is that right?
- P03: should mayWarnOfWork be 0 for devices of kind official or barrierMarking? I returned 0 because the question is about devices warning of work.
- P01 and P04: a barrier device installed before 1984-01-01 is an "official traffic control device" under P01 only if it is of kind official. I treated barrier devices solely under P04's date rule.
- mustConform for a work-warning device: the doc says it "does not cover" work-warning devices yet says "else 0"; P02 specifications arguably bind them too.
- mayWarnOfWork for an official or barrier device: whether devices provided for under P01 count as "provided for in this section" for warning of work (P03).
-/

/-!
## Points a checker marked as unclear or missing

- mustConform returns 1 for official devices. (a) literally only directs Caltrans to adopt standards for them; it does not say in words that the devices must conform. Reading it as a conformance requirement is fair.
- mayWarnOfWork returns 0 for any device not of kind workWarning. A device 'provided for in this section' under (a) used to warn of work might arguably qualify under (c). The enum's single 'kind' makes this a modeling choice.
- the process requirements on Caltrans (consultation, hearings, notice, publication; P01-P02) are not modeled.
-/

namespace CaliforniaLaw.VEH.S21400

/-- A calendar date. -/
structure CalDate where
  /-- Year. -/
  year : Nat := 0
  /-- Month 1-12. -/
  month : Nat := 1
  /-- Day of month. -/
  day : Nat := 1
  deriving DecidableEq, Repr

/-- What the device is for. -/
inductive Kind where
  /-- An official traffic control device placed pursuant to the Vehicle Code, e.g. stop sign, markings (P01). -/
  | official
  /-- A sign, light or device warning traffic of work being performed on a highway (P02, P03). -/
  | workWarning
  /-- A control device or marking installed upon a traffic barrier (P04). -/
  | barrierMarking
  deriving DecidableEq, Repr

/-- A traffic control device (VEH-21400). -/
structure Case where
  /-- Kind of device (P01-P04). -/
  kind : Kind := Kind.official
  /-- Date the device was installed (P04). -/
  installDate : CalDate := {}
  /-- Device matches the uniform standards/specifications adopted or published by the Department of Transportation (P01, P02). -/
  conformsToSpecs : Bool := false
  deriving DecidableEq, Repr

/-- 1 if the device must conform to the Department's uniform standards under this section (official devices; barrier devices installed on or after 1984-01-01), else 0. Does not cover work-warning devices (see next). -/
-- "(a) The Department of Transportation shall ... adopt rules and regulations prescribing
-- uniform standards and specifications for all official traffic control devices placed pursuant
-- to this code ..." and "(d) Control devices or markings installed upon traffic barriers on or
-- after January 1, 1984, shall conform to the uniform standards and specifications required by
-- this section." Barrier devices before 1984-01-01 are not required to conform.
-- Since 1 January is the first day of the year, "on or after" means year >= 1984.
def mustConform (c : Case) : Nat :=
  match c.kind with
  | Kind.official => 1
  | Kind.barrierMarking => if c.installDate.year >= 1984 then 1 else 0
  | Kind.workWarning => 0

/-- 1 if the device may be placed on a highway to warn of work being performed (only devices provided for in the section), else 0. -/
-- "(c) Only those signs, lights, and devices as are provided for in this section shall be placed
-- upon a highway to warn traffic of work that is being performed on the highway."
-- Reading: "provided for" means a work-warning device that conforms to the published specs.
def mayWarnOfWork (c : Case) : Nat :=
  match c.kind with
  | Kind.workWarning => if c.conformsToSpecs then 1 else 0
  | _ => 0

#guard mustConform { kind := Kind.official } = 1
#guard mustConform { kind := Kind.workWarning } = 0
#guard mustConform { kind := Kind.barrierMarking, installDate := { year := 1984, month := 1, day := 1 } } = 1
#guard mustConform { kind := Kind.barrierMarking, installDate := { year := 1983, month := 12, day := 31 } } = 0
#guard mustConform { kind := Kind.barrierMarking, installDate := { year := 1985, month := 6, day := 1 } } = 1
#guard mustConform { kind := Kind.barrierMarking, installDate := { year := 1970, month := 1, day := 1 } } = 0
#guard mayWarnOfWork { kind := Kind.workWarning, conformsToSpecs := true } = 1
#guard mayWarnOfWork { kind := Kind.workWarning, conformsToSpecs := false } = 0
#guard mayWarnOfWork { kind := Kind.official, conformsToSpecs := true } = 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- official device not conforming (P01): standards cover all official traffic control devices; requirement does not depend on current conformity
#guard (mustConform {kind := Kind.official, conformsToSpecs := false} == 1)

-- official device old date (P01): the 1984 date limit applies only to barrier devices
#guard (mustConform {kind := Kind.official, installDate := ⟨1950, 6, 1⟩} == 1)

-- barrier on 1984-01-01 (P04): installed on January 1, 1984
#guard (mustConform {kind := Kind.barrierMarking, installDate := ⟨1984, 1, 1⟩} == 1)

-- barrier 1983-12-31 (P04): one day before January 1, 1984
#guard (mustConform {kind := Kind.barrierMarking, installDate := ⟨1983, 12, 31⟩} == 0)

-- barrier 1984-01-02 (P04): after January 1, 1984
#guard (mustConform {kind := Kind.barrierMarking, installDate := ⟨1984, 1, 2⟩} == 1)

-- barrier 1983-01-01 (P04): before 1984
#guard (mustConform {kind := Kind.barrierMarking, installDate := ⟨1983, 1, 1⟩} == 0)

-- barrier 1983-12-01 (P04): before 1984
#guard (mustConform {kind := Kind.barrierMarking, installDate := ⟨1983, 12, 1⟩} == 0)

-- barrier 1984-12-31 (P04): after January 1, 1984
#guard (mustConform {kind := Kind.barrierMarking, installDate := ⟨1984, 12, 31⟩} == 1)

-- barrier 2020 non-conforming (P04): after 1984; must conform
#guard (mustConform {kind := Kind.barrierMarking, installDate := ⟨2020, 5, 10⟩, conformsToSpecs := false} == 1)

-- work warning conforming (P02 P03): device provided for under the published specifications
#guard (mayWarnOfWork {kind := Kind.workWarning, conformsToSpecs := true} == 1)

-- work warning non-conforming (P03): only devices provided for in this section may be placed
#guard (mayWarnOfWork {kind := Kind.workWarning, conformsToSpecs := false} == 0)

-- work warning conforming old date (P02 P03): date is irrelevant to work warnings
#guard (mayWarnOfWork {kind := Kind.workWarning, installDate := ⟨1970, 1, 1⟩, conformsToSpecs := true} == 1)

end CaliforniaLaw.VEH.S21400
