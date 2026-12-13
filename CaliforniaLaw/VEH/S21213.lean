/-!
# Vehicle Code § 21213

Status: **passed**

## The law

Stats. 2015, Ch. 568, Sec. 6 (AB 1096, 2015-16 session). In force from 2016-01-01.

**P01** (a) A person under 16 years of age shall not operate a class 3 electric bicycle.

**P02** (b) A person shall not operate a class 3 electric bicycle, or ride upon a class 3 electric bicycle as a passenger, upon a street, bikeway, as defined in Section 890.4 of the Streets and Highways Code, or any other public bicycle path or trail, unless that person is wearing a properly fitted and fastened bicycle helmet that meets the standards of either the American Society for Testing and Materials (ASTM) or the United States Consumer Product Safety Commission (CPSC), or standards subsequently established by those entities.

**P03** This helmet requirement also applies to a person who rides upon a class 3 electric bicycle while in a
restraining seat that is attached to the bicycle or in a trailer towed by the bicycle.
-/

/-!
## Choices made where the text is open

- P03: I assumed riders in a restraining seat or trailer are subject to the helmet rule at the same places as in P02 (street, bikeway, other public bicycle path or trail).
- P01: the age limit is applied only to the operator; a child under 16 riding as a passenger is not covered by P01.
- P02 "bikeway, as defined in Section 890.4": the definition is outside this section; the header supplies the place.
- P02 "standards subsequently established by those entities": taken as the single header fact helmetMeetsStandards.
-/

namespace CaliforniaLaw.VEH.S21213

/-- The person's role on the bicycle (P02, P03). -/
inductive Role where
  | operator
  | passenger
  /-- Riding in a restraining seat attached to the bicycle (P03). -/
  | inRestrainingSeat
  /-- Riding in a trailer towed by the bicycle (P03). -/
  | inTrailer
  deriving DecidableEq, Repr

/-- Where the bicycle is being used (P02). -/
inductive Place where
  | street
  /-- A bikeway as defined in Streets and Highways Code 890.4. -/
  | bikeway
  /-- Any other public bicycle path or trail. -/
  | otherPublicBicyclePathOrTrail
  /-- Anywhere else. -/
  | other
  deriving DecidableEq, Repr

/-- One person on a bicycle (Veh. Code 21213). -/
structure Case where
  /-- True if the bicycle is a class 3 electric bicycle (P01, P02). -/
  isClass3 : Bool := true
  /-- The person's age in years (P01). -/
  ageYears : Nat := 16
  /-- The person's role (P02, P03). -/
  role : Role := .operator
  /-- Where the bicycle is (P02). -/
  place : Place := .street
  /-- True if the person wears a helmet that is properly fitted and fastened (P02). -/
  helmetFittedAndFastened : Bool := false
  /-- True if the helmet meets ASTM or CPSC standards, or standards later established by them (P02). -/
  helmetMeetsStandards : Bool := false
  deriving DecidableEq, Repr

/-- True if the person is allowed to operate the bicycle with respect to age (P01): false for a person under 16 operating a class 3 electric bicycle. Does NOT cover helmet rules. -/
/- P01 "A person under 16 years of age shall not operate a class 3 electric bicycle." -/
def ageAllowsOperation (c : Case) : Bool :=
  !(c.isClass3 && c.role == Role.operator && decide (c.ageYears < 16))

/-- True if a helmet is required for this person at this place (P02, P03). -/
/- P02 "A person shall not operate a class 3 electric bicycle, or ride upon a class 3 electric bicycle as a passenger, upon a street, bikeway ... or any other public bicycle path or trail, unless that person is wearing a properly fitted and fastened bicycle helmet ..."
   P03 "This helmet requirement also applies to a person who rides upon a class 3 electric bicycle while in a restraining seat ... or in a trailer towed by the bicycle." -/
def helmetRequired (c : Case) : Bool :=
  c.isClass3 &&
  (match c.place with
   | Place.other => false
   | _ => true)

/-- True if the person violates the helmet requirement (required and not wearing a proper helmet) (P02). -/
/- "... unless that person is wearing a properly fitted and fastened bicycle helmet that meets the standards of either [ASTM] or [CPSC] ..." (both fitted/fastened and standards needed) -/
def helmetViolation (c : Case) : Bool :=
  helmetRequired c && !(c.helmetFittedAndFastened && c.helmetMeetsStandards)

#guard !ageAllowsOperation { ageYears := 15 }
#guard ageAllowsOperation { ageYears := 16 }
#guard ageAllowsOperation { ageYears := 17 }
#guard ageAllowsOperation { ageYears := 15, isClass3 := false }
#guard ageAllowsOperation { ageYears := 10, role := .passenger }
#guard helmetRequired { }
#guard helmetRequired { role := .inTrailer, place := .bikeway }
#guard helmetRequired { role := .inRestrainingSeat, place := .otherPublicBicyclePathOrTrail }
#guard !helmetRequired { place := .other }
#guard !helmetRequired { isClass3 := false }
#guard helmetViolation { }
#guard !helmetViolation { helmetFittedAndFastened := true, helmetMeetsStandards := true }
#guard helmetViolation { helmetFittedAndFastened := true, helmetMeetsStandards := false }
#guard helmetViolation { helmetFittedAndFastened := false, helmetMeetsStandards := true }
#guard !helmetViolation { place := .other }

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- operator age 15 (P01): under 16
#guard (ageAllowsOperation { ageYears := 15 } == false)

-- operator age 16 (P01): not under 16
#guard (ageAllowsOperation { ageYears := 16 } == true)

-- operator age 17 (P01): not under 16
#guard (ageAllowsOperation { ageYears := 17 } == true)

-- age 12 on non-class-3 bicycle (P01): rule covers only class 3
#guard (ageAllowsOperation { isClass3 := false, ageYears := 12 } == true)

-- passenger age 10 (P01): age rule restricts operating only
#guard (ageAllowsOperation { ageYears := 10, role := Role.passenger } == true)

-- helmet required: operator on street (P02): operator on a street
#guard (helmetRequired { role := Role.operator, place := Place.street } == true)

-- helmet required: passenger on bikeway (P02): passenger on a bikeway
#guard (helmetRequired { role := Role.passenger, place := Place.bikeway } == true)

-- helmet required: restraining seat on trail (P03): applies to restraining seat riders
#guard (helmetRequired { role := Role.inRestrainingSeat, place := Place.otherPublicBicyclePathOrTrail } == true)

-- helmet required: trailer on street (P03): applies to trailer riders
#guard (helmetRequired { role := Role.inTrailer, place := Place.street } == true)

-- no helmet requirement elsewhere (P02): not a street, bikeway, or public path or trail
#guard (helmetRequired { place := Place.other } == false)

-- no helmet requirement not class 3 (P02): rule covers only class 3
#guard (helmetRequired { isClass3 := false, place := Place.street } == false)

-- violation: no helmet on street (P02): required and not worn
#guard (helmetViolation { place := Place.street } == true)

-- no violation: proper helmet (P02): fitted, fastened, meets standards
#guard (helmetViolation { place := Place.street, helmetFittedAndFastened := true, helmetMeetsStandards := true } == false)

-- violation: fitted helmet not meeting standards (P02): helmet must meet ASTM or CPSC
#guard (helmetViolation { place := Place.street, helmetFittedAndFastened := true, helmetMeetsStandards := false } == true)

-- violation: standard helmet not fastened (P02): must be fitted and fastened
#guard (helmetViolation { place := Place.bikeway, helmetFittedAndFastened := false, helmetMeetsStandards := true } == true)

-- no violation elsewhere (P02): not required there
#guard (helmetViolation { place := Place.other } == false)

-- trailer rider without helmet (P03): requirement applies to trailer riders
#guard (helmetViolation { role := Role.inTrailer, place := Place.otherPublicBicyclePathOrTrail } == true)

-- age 14 operator with proper helmet: age (P01 P02): under 16 regardless of helmet
#guard (ageAllowsOperation { ageYears := 14, helmetFittedAndFastened := true, helmetMeetsStandards := true } == false)

-- age 14 operator with proper helmet: helmet (P01 P02): helmet rule met
#guard (helmetViolation { ageYears := 14, helmetFittedAndFastened := true, helmetMeetsStandards := true } == false)

end CaliforniaLaw.VEH.S21213
