/-!
# Vehicle Code § 21221

Status: **passed**

## The law

Stats. 1999, Ch. 722, Sec. 5 (SB 441, 1999-00 session). In force from 2000-01-01.

**P01** Every person operating a motorized scooter upon a highway has all the rights and is subject to all the provisions applicable to the driver of a vehicle by this division, including, but not limited to, provisions concerning driving under the influence of alcoholic beverages or drugs, and by Division 10 (commencing with Section 20000), Division 17 (commencing with Section 40000.1), and Division 18 (commencing with Section 42000), except those provisions which, by their very nature, can have no application.
-/

/-!
## Choices made where the text is open

- Does the law make provisions from outside this division and Divisions 10, 17 and 18 apply? Modelled: no ("other" sources are not covered by this section).
- Whether a given provision "by its very nature can have no application" is a court question; modelled as a yes/no input.
- "Upon a highway": modelled as required for the section to apply at all, including DUI provisions (the text says "including, but not limited to" them).
- Provisions from other laws (Source.other): the section does not extend them, but does not say they cannot apply.
- Scooter operated off a highway: the section does not apply, but whether the provision applies anyway is not decided by it.
- Person not operating a motorized scooter: outside the section; the answer depends on other law.
-/

/-!
## Points a checker marked as unclear or missing

- the 'except those provisions which, by their very nature, can have no application' is applied to every listed source, not only the last; this is the natural reading.
- whether a provision is inapplicable 'by its very nature' is a raw input; 'rights' and 'provisions' are not distinguished.
-/

namespace CaliforniaLaw.VEH.S21221

/-- Where a vehicle-law provision sits (P01). -/
inductive Source where
  /-- Provisions of this division (the Vehicle Code division containing this section), including DUI provisions. -/
  | thisDivision
  /-- Division 10 (from Section 20000). -/
  | division10
  /-- Division 17 (from Section 40000.1). -/
  | division17
  /-- Division 18 (from Section 42000). -/
  | division18
  /-- Any other law. -/
  | other
  deriving DecidableEq, Repr

/-- Whether a driver-of-a-vehicle provision applies to a scooter operator. -/
structure Case where
  /-- True if the person operates a motorized scooter (as defined in Section 407.5, not in file) (P01). -/
  isMotorizedScooter : Bool := true
  /-- True if the operation is upon a highway (P01). -/
  onHighway : Bool := true
  /-- Where the provision comes from (P01). -/
  source : Source := Source.thisDivision
  /-- True if by its very nature the provision can have no application to a scooter operator (P01). -/
  noApplicationByNature : Bool := false
  deriving DecidableEq, Repr

/-- Does the provision, written for drivers of vehicles, apply to this scooter operator (true) or not (false)? Does NOT cover whether the person violated it. -/
-- P01: "Every person operating a motorized scooter upon a highway has all the rights and is subject to all the provisions applicable to the driver of a vehicle by this division ... and by Division 10 ..., Division 17 ..., and Division 18 ..., except those provisions which, by their very nature, can have no application."
-- The "except" is applied to every listed source.
def provisionApplies (c : Case) : Bool :=
  let sourceListed :=
    match c.source with
    | Source.thisDivision => true
    | Source.division10 => true
    | Source.division17 => true
    | Source.division18 => true
    | Source.other => false
  c.isMotorizedScooter && c.onHighway && sourceListed && !c.noApplicationByNature

#guard provisionApplies {} == true
#guard provisionApplies { source := Source.division10 } == true
#guard provisionApplies { source := Source.division17 } == true
#guard provisionApplies { source := Source.division18 } == true
#guard provisionApplies { source := Source.other } == false
#guard provisionApplies { noApplicationByNature := true } == false
#guard provisionApplies { isMotorizedScooter := false } == false
#guard provisionApplies { onHighway := false } == false
#guard provisionApplies { source := Source.division18, noApplicationByNature := true } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- this division provision, on highway (P01): subject to all provisions of this division
#guard (provisionApplies {} == true)

-- Division 10 provision (P01): Division 10 expressly included
#guard (provisionApplies { source := Source.division10 } == true)

-- Division 17 provision (P01): Division 17 expressly included
#guard (provisionApplies { source := Source.division17 } == true)

-- Division 18 provision (P01): Division 18 expressly included
#guard (provisionApplies { source := Source.division18 } == true)

-- this division, no application by nature (P01): except provisions which by their very nature can have no application
#guard (provisionApplies { noApplicationByNature := true } == false)

-- Division 10, no application by nature (P01): exception covers all listed divisions
#guard (provisionApplies { source := Source.division10, noApplicationByNature := true } == false)

-- Division 18, no application by nature (P01): exception covers all listed divisions
#guard (provisionApplies { source := Source.division18, noApplicationByNature := true } == false)

-- Division 17, no application by nature (P01): exception covers all listed divisions
#guard (provisionApplies { source := Source.division17, noApplicationByNature := true } == false)

-- this division, explicitly applicable by nature (P01): scooter on highway; provision can apply
#guard (provisionApplies { source := Source.thisDivision, noApplicationByNature := false, onHighway := true, isMotorizedScooter := true } == true)

-- Division 10, scooter on highway, explicit (P01): Division 10 included
#guard (provisionApplies { source := Source.division10, onHighway := true, isMotorizedScooter := true } == true)

-- other law, no application by nature (P01): a provision that by nature cannot apply does not apply
#guard (provisionApplies { source := Source.other, noApplicationByNature := true } == false)

-- off highway, no application by nature (P01): neither the section nor the nature of the provision makes it apply
#guard (provisionApplies { onHighway := false, noApplicationByNature := true } == false)

end CaliforniaLaw.VEH.S21221
