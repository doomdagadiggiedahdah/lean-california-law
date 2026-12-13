/-!
# Vehicle Code § 21114.5

Status: **passed**

## The law

Stats. 1996, Ch. 124, Sec. 125 (AB 3470, 1995-96 session). In force from 1997-01-01.

**P01** Notwithstanding Section 21663 or any other provision of this code, local authorities may, by ordinance, authorize the operation of electric carts by physically disabled persons, by persons 50 years of age or older, or, while in the course of their employment, by employees of the United States Postal Service, state and local governmental agencies, or utility companies, on public sidewalks.

**P02** Any ordinance shall, however, contain provisions requiring any disabled person or person 50 years of age or older who owns or leases an electric cart to apply to the local authority for a permit and an identification sticker to so operate the cart, and requiring the person to affix the sticker to the cart in order to operate it on the sidewalk.

**P03** The permit and sticker shall become invalid if the person ceases to operate, own, or lease the cart.

**P04** This section does not apply to devices described in subdivision (b) of Section 415.
-/

/-!
## Choices made where the text is open

- If the ordinance lacks the permit/sticker provisions P02 requires, I treat operation as not authorized by this section. The text says only that an ordinance "shall" contain them; whether a deficient ordinance is void is for a court.
- Permit, sticker and affixing are required only of disabled or 50+ persons who own or lease the cart (as P02 words it). A disabled or 50+ person who merely borrows a cart needs none. Confirm.
- P03 "ceases to operate, own, or lease": I treat any one of these ceasing (the header's single flag) as invalidating the permit. The "or" could mean all three must cease.
- Employees listed in P01 need no permit under my reading since P02 names only disabled and 50+ owners/lessees.
- A disabled or 50+ person who neither owns nor leases the cart: P02's permit/sticker duty is stated only for owners and lessees.
- An ordinance that lacks the provisions P02 says it "shall" contain: whether operation under it is still authorized.
-/

/-!
## Points a checker marked as unclear or missing

- P02 permit requirements are written as required ordinance contents, and the code treats them as conditions of lawful operation; P02's 'in order to operate it on the sidewalk' supports that reading.
- Operator is a single enum, so a person who is both a listed employee and 50 or older (or disabled) cannot be represented with both statuses. A 50+ employee who owns a cart and operates it on duty is authorized without a permit if coded as listedEmployee, but needs one if coded as age50Plus.
-/

namespace CaliforniaLaw.VEH.S21114_5

/-- Kind of person who wants to operate an electric cart on a public sidewalk (P01). -/
inductive Operator where
  /-- A physically disabled person (P01). -/
  | disabled
  /-- A person 50 years of age or older (P01). -/
  | age50Plus
  /-- An employee of the US Postal Service, a state or local governmental agency, or a utility company (P01). -/
  | listedEmployee
  /-- Anyone else. -/
  | other
  deriving DecidableEq, Repr

/-- Facts about one electric cart operated on a public sidewalk. -/
structure Case where
  /-- Kind of person operating the cart (P01). A disabled person aged 50+ is `disabled`. -/
  operator : Operator := Operator.other
  /-- True if the operator is operating the cart in the course of employment (P01). Matters only for `listedEmployee`. -/
  inCourseOfEmployment : Bool := false
  /-- True if the local authority has adopted an ordinance authorizing such operation (P01). -/
  ordinanceAdopted : Bool := false
  /-- True if that ordinance contains the permit, sticker and affixing provisions required by P02. -/
  ordinanceHasRequiredProvisions : Bool := true
  /-- True if the operator owns or leases the cart (P02). -/
  ownsOrLeasesCart : Bool := false
  /-- True if the operator has applied for and been issued a permit from the local authority (P02). -/
  hasPermit : Bool := false
  /-- True if the operator has been issued an identification sticker (P02). -/
  hasSticker : Bool := false
  /-- True if the sticker is affixed to the cart (P02). -/
  stickerAffixed : Bool := false
  /-- True if the person still operates, owns or leases the cart; false if they have ceased (P03). -/
  stillOperatesOwnsOrLeases : Bool := true
  /-- True if the device is one described in Vehicle Code 415(b); the section then does not apply (P04). Whether it is such a device is a yes/no fact. -/
  isSection415bDevice : Bool := false
  deriving DecidableEq, Repr

/- P01: "physically disabled persons, by persons 50 years of age or older, or, while in the course of their employment, by employees of the United States Postal Service, state and local governmental agencies, or utility companies".
   The "while in the course of their employment" attaches to the employees. -/
def eligibleOperator (c : Case) : Bool :=
  match c.operator with
  | Operator.disabled => true
  | Operator.age50Plus => true
  | Operator.listedEmployee => c.inCourseOfEmployment
  | Operator.other => false

/- P02: "requiring any disabled person or person 50 years of age or older who owns or leases an electric cart to apply ... for a permit and an identification sticker ... and requiring the person to affix the sticker". -/
def needsPermit (c : Case) : Bool :=
  (c.operator == Operator.disabled || c.operator == Operator.age50Plus) && c.ownsOrLeasesCart

/- P03: "The permit and sticker shall become invalid if the person ceases to operate, own, or lease the cart." -/
def permitOk (c : Case) : Bool :=
  c.hasPermit && c.hasSticker && c.stickerAffixed && c.stillOperatesOwnsOrLeases

/- P04: "This section does not apply to devices described in subdivision (b) of Section 415." -/
/-- Whether this section lets the local ordinance authorize this operation on the public sidewalk,
    so the operator may lawfully operate the cart there (P01-P04). True means permitted under this section.
    Does NOT cover other traffic rules, penalties, or the contents of Section 415. -/
def sidewalkOperationAuthorized (c : Case) : Bool :=
  !c.isSection415bDevice && c.ordinanceAdopted && c.ordinanceHasRequiredProvisions
    && eligibleOperator c && (!needsPermit c || permitOk c)

def base : Case := { ordinanceAdopted := true }

#guard sidewalkOperationAuthorized { base with operator := Operator.disabled } = true
#guard sidewalkOperationAuthorized { base with operator := Operator.other } = false
#guard sidewalkOperationAuthorized { base with operator := Operator.disabled, ordinanceAdopted := false } = false
#guard sidewalkOperationAuthorized { base with operator := Operator.disabled, ordinanceHasRequiredProvisions := false } = false
#guard sidewalkOperationAuthorized { base with operator := Operator.listedEmployee, inCourseOfEmployment := true } = true
#guard sidewalkOperationAuthorized { base with operator := Operator.listedEmployee, inCourseOfEmployment := false } = false
#guard sidewalkOperationAuthorized { base with operator := Operator.age50Plus, ownsOrLeasesCart := true } = false
#guard sidewalkOperationAuthorized { base with operator := Operator.age50Plus, ownsOrLeasesCart := true, hasPermit := true, hasSticker := true, stickerAffixed := true } = true
#guard sidewalkOperationAuthorized { base with operator := Operator.age50Plus, ownsOrLeasesCart := true, hasPermit := true, hasSticker := true, stickerAffixed := false } = false
#guard sidewalkOperationAuthorized { base with operator := Operator.age50Plus, ownsOrLeasesCart := true, hasPermit := true, hasSticker := true, stickerAffixed := true, stillOperatesOwnsOrLeases := false } = false
#guard sidewalkOperationAuthorized { base with operator := Operator.disabled, isSection415bDevice := true } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- disabled owner, all in order (P01 P02 P03): permit and affixed sticker
#guard (sidewalkOperationAuthorized {operator := Operator.disabled, ordinanceAdopted := true, ordinanceHasRequiredProvisions := true, ownsOrLeasesCart := true, hasPermit := true, hasSticker := true, stickerAffixed := true, stillOperatesOwnsOrLeases := true, isSection415bDevice := false} == true)

-- disabled, sticker not affixed (P02): must affix sticker
#guard (sidewalkOperationAuthorized {operator := Operator.disabled, ordinanceAdopted := true, ordinanceHasRequiredProvisions := true, ownsOrLeasesCart := true, hasPermit := true, hasSticker := true, stickerAffixed := false, stillOperatesOwnsOrLeases := true, isSection415bDevice := false} == false)

-- disabled, no permit (P02): permit required
#guard (sidewalkOperationAuthorized {operator := Operator.disabled, ordinanceAdopted := true, ordinanceHasRequiredProvisions := true, ownsOrLeasesCart := true, hasPermit := false, hasSticker := true, stickerAffixed := true, stillOperatesOwnsOrLeases := true, isSection415bDevice := false} == false)

-- disabled, no sticker (P02): sticker required
#guard (sidewalkOperationAuthorized {operator := Operator.disabled, ordinanceAdopted := true, ordinanceHasRequiredProvisions := true, ownsOrLeasesCart := true, hasPermit := true, hasSticker := false, stickerAffixed := false, stillOperatesOwnsOrLeases := true, isSection415bDevice := false} == false)

-- disabled, ceased (P03): permit and sticker invalid
#guard (sidewalkOperationAuthorized {operator := Operator.disabled, ordinanceAdopted := true, ordinanceHasRequiredProvisions := true, ownsOrLeasesCart := true, hasPermit := true, hasSticker := true, stickerAffixed := true, stillOperatesOwnsOrLeases := false, isSection415bDevice := false} == false)

-- age 50+, all in order (P01 P02): 50 or older
#guard (sidewalkOperationAuthorized {operator := Operator.age50Plus, ordinanceAdopted := true, ordinanceHasRequiredProvisions := true, ownsOrLeasesCart := true, hasPermit := true, hasSticker := true, stickerAffixed := true, stillOperatesOwnsOrLeases := true, isSection415bDevice := false} == true)

-- age 50+, no ordinance (P01): needs local ordinance
#guard (sidewalkOperationAuthorized {operator := Operator.age50Plus, ordinanceAdopted := false, ownsOrLeasesCart := true, hasPermit := true, hasSticker := true, stickerAffixed := true, stillOperatesOwnsOrLeases := true, isSection415bDevice := false} == false)

-- postal employee at work, no permit (P01 P02): permit rule only for disabled/50+
#guard (sidewalkOperationAuthorized {operator := Operator.listedEmployee, inCourseOfEmployment := true, ordinanceAdopted := true, ordinanceHasRequiredProvisions := true} == true)

-- listed employee off duty (P01): only in course of employment
#guard (sidewalkOperationAuthorized {operator := Operator.listedEmployee, inCourseOfEmployment := false, ordinanceAdopted := true, ordinanceHasRequiredProvisions := true} == false)

-- listed employee, no ordinance (P01): needs local ordinance
#guard (sidewalkOperationAuthorized {operator := Operator.listedEmployee, inCourseOfEmployment := true, ordinanceAdopted := false} == false)

-- other person, everything (P01): not a listed class
#guard (sidewalkOperationAuthorized {operator := Operator.other, inCourseOfEmployment := true, ordinanceAdopted := true, ordinanceHasRequiredProvisions := true, ownsOrLeasesCart := true, hasPermit := true, hasSticker := true, stickerAffixed := true, stillOperatesOwnsOrLeases := true, isSection415bDevice := false} == false)

-- disabled, 415(b) device (P04): section does not apply
#guard (sidewalkOperationAuthorized {operator := Operator.disabled, ordinanceAdopted := true, ordinanceHasRequiredProvisions := true, ownsOrLeasesCart := true, hasPermit := true, hasSticker := true, stickerAffixed := true, stillOperatesOwnsOrLeases := true, isSection415bDevice := true} == false)

-- employee, 415(b) device (P04): section does not apply
#guard (sidewalkOperationAuthorized {operator := Operator.listedEmployee, inCourseOfEmployment := true, ordinanceAdopted := true, ordinanceHasRequiredProvisions := true, isSection415bDevice := true} == false)

end CaliforniaLaw.VEH.S21114_5
