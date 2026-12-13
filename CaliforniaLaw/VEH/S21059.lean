/-!
# Vehicle Code § 21059

Status: **passed**

## The law

Stats. 1999, Ch. 1007, Sec. 20 (SB 532, 1999-00 session). In force from 2000-01-01.

**P01** Sections 21211, 21650, 21660, 22502, 22504, and subdivision (h) of Section 22500 do not apply to the operation of a rubbish or garbage truck while actually engaged in the collection of rubbish or garbage within a business or residence district, if the front turn signal lamps at each side of the vehicle are being flashed simultaneously and the rear turn signal lamps at each side of the vehicle are being flashed simultaneously.

**P02** This provision does not apply when the vehicle is being driven to and from work, and it does not relieve the driver of the vehicle from the duty to drive with due regard for the safety of all persons using the highway or protect him or her from the consequences of an arbitrary exercise of the privilege granted.
-/

/-!
## Choices made where the text is open

- P02 "to and from work": I read it as "to or from" (either one removes the exemption). Please confirm.
- P02 due-regard duty and "arbitrary exercise of the privilege" are left to a court and are not modelled; the function only answers whether the listed provision is disapplied.
- "Business or residence district" and "actually engaged in the collection" are taken as given facts (definitions are in other sections).
-/

/-!
## Points a checker marked as unclear or missing

- P02 says 'driven to and from work'. The code reads this as 'to or from'. That is a fair reading, since a single trip cannot go both ways.
- The due-regard duty and the consequences of arbitrary exercise of the privilege (P02) are not modelled. They do not change whether the listed sections apply.
-/

namespace CaliforniaLaw.VEH.S21059

/-- The Vehicle Code provision in question. -/
inductive Provision where
  /-- Section 21211 (P01). -/
  | s21211
  /-- Section 21650 (P01). -/
  | s21650
  /-- Section 21660 (P01). -/
  | s21660
  /-- Section 22502 (P01). -/
  | s22502
  /-- Section 22504 (P01). -/
  | s22504
  /-- Subdivision (h) of Section 22500 (P01). -/
  | s22500h
  /-- Any other provision, including other parts of Section 22500 (not named in P01). -/
  | other
  deriving DecidableEq, Repr

/-- Facts about one operation of a vehicle (Vehicle Code 21059). -/
structure Case where
  /-- The provision the driver is alleged to have violated. -/
  provision : Provision := Provision.other
  /-- The vehicle is a rubbish or garbage truck (P01). -/
  isRubbishOrGarbageTruck : Bool := false
  /-- It is actually engaged in collecting rubbish or garbage (P01). -/
  actuallyCollecting : Bool := false
  /-- It is within a business or residence district (P01). -/
  inBusinessOrResidenceDistrict : Bool := false
  /-- The front turn signal lamps at each side are being flashed simultaneously (P01). -/
  frontSignalsFlashing : Bool := false
  /-- The rear turn signal lamps at each side are being flashed simultaneously (P01). -/
  rearSignalsFlashing : Bool := false
  /-- The vehicle is being driven to or from work (P02). -/
  drivenToOrFromWork : Bool := false
  deriving DecidableEq, Repr

/-- Whether the listed provision does not apply to this operation because of this section (P01, P02). Does NOT cover the driver's duty of due regard for safety or consequences of arbitrary exercise of the privilege (P02). -/
/- "Sections 21211, 21650, 21660, 22502, 22504, and subdivision (h) of Section 22500 do not apply
   to the operation of a rubbish or garbage truck while actually engaged in the collection of rubbish
   or garbage within a business or residence district, if the front turn signal lamps ... are being
   flashed simultaneously and the rear turn signal lamps ... are being flashed simultaneously."
   "This provision does not apply when the vehicle is being driven to and from work".
   Reading: "to and from" is treated as "to or from" (header flag). -/
def provisionDoesNotApply (c : Case) : Bool :=
  (c.provision != Provision.other) &&
  c.isRubbishOrGarbageTruck && c.actuallyCollecting && c.inBusinessOrResidenceDistrict &&
  c.frontSignalsFlashing && c.rearSignalsFlashing && !c.drivenToOrFromWork

#guard provisionDoesNotApply { provision := Provision.s21650, isRubbishOrGarbageTruck := true, actuallyCollecting := true, inBusinessOrResidenceDistrict := true, frontSignalsFlashing := true, rearSignalsFlashing := true } == true
#guard provisionDoesNotApply { provision := Provision.s22500h, isRubbishOrGarbageTruck := true, actuallyCollecting := true, inBusinessOrResidenceDistrict := true, frontSignalsFlashing := true, rearSignalsFlashing := true } == true
#guard provisionDoesNotApply { provision := Provision.other, isRubbishOrGarbageTruck := true, actuallyCollecting := true, inBusinessOrResidenceDistrict := true, frontSignalsFlashing := true, rearSignalsFlashing := true } == false
#guard provisionDoesNotApply { provision := Provision.s21211, isRubbishOrGarbageTruck := true, actuallyCollecting := true, inBusinessOrResidenceDistrict := true, frontSignalsFlashing := true, rearSignalsFlashing := false } == false
#guard provisionDoesNotApply { provision := Provision.s21211, isRubbishOrGarbageTruck := true, actuallyCollecting := true, inBusinessOrResidenceDistrict := true, frontSignalsFlashing := false, rearSignalsFlashing := true } == false
#guard provisionDoesNotApply { provision := Provision.s22502, isRubbishOrGarbageTruck := true, actuallyCollecting := false, inBusinessOrResidenceDistrict := true, frontSignalsFlashing := true, rearSignalsFlashing := true } == false
#guard provisionDoesNotApply { provision := Provision.s22504, isRubbishOrGarbageTruck := true, actuallyCollecting := true, inBusinessOrResidenceDistrict := false, frontSignalsFlashing := true, rearSignalsFlashing := true } == false
#guard provisionDoesNotApply { provision := Provision.s21660, isRubbishOrGarbageTruck := false, actuallyCollecting := true, inBusinessOrResidenceDistrict := true, frontSignalsFlashing := true, rearSignalsFlashing := true } == false
#guard provisionDoesNotApply { provision := Provision.s21660, isRubbishOrGarbageTruck := true, actuallyCollecting := true, inBusinessOrResidenceDistrict := true, frontSignalsFlashing := true, rearSignalsFlashing := true, drivenToOrFromWork := true } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- all conditions, 21211 (P01): listed section, all P01 conditions met
#guard (provisionDoesNotApply {provision := Provision.s21211, isRubbishOrGarbageTruck := true, actuallyCollecting := true, inBusinessOrResidenceDistrict := true, frontSignalsFlashing := true, rearSignalsFlashing := true} == true)

-- all conditions, 21650 (P01): listed section
#guard (provisionDoesNotApply {provision := Provision.s21650, isRubbishOrGarbageTruck := true, actuallyCollecting := true, inBusinessOrResidenceDistrict := true, frontSignalsFlashing := true, rearSignalsFlashing := true} == true)

-- all conditions, 21660 (P01): listed section
#guard (provisionDoesNotApply {provision := Provision.s21660, isRubbishOrGarbageTruck := true, actuallyCollecting := true, inBusinessOrResidenceDistrict := true, frontSignalsFlashing := true, rearSignalsFlashing := true} == true)

-- all conditions, 22502 (P01): listed section
#guard (provisionDoesNotApply {provision := Provision.s22502, isRubbishOrGarbageTruck := true, actuallyCollecting := true, inBusinessOrResidenceDistrict := true, frontSignalsFlashing := true, rearSignalsFlashing := true} == true)

-- all conditions, 22504 (P01): listed section
#guard (provisionDoesNotApply {provision := Provision.s22504, isRubbishOrGarbageTruck := true, actuallyCollecting := true, inBusinessOrResidenceDistrict := true, frontSignalsFlashing := true, rearSignalsFlashing := true} == true)

-- all conditions, 22500(h) (P01): subdivision (h) of 22500 listed
#guard (provisionDoesNotApply {provision := Provision.s22500h, isRubbishOrGarbageTruck := true, actuallyCollecting := true, inBusinessOrResidenceDistrict := true, frontSignalsFlashing := true, rearSignalsFlashing := true} == true)

-- other provision (P01): provision not listed
#guard (provisionDoesNotApply {provision := Provision.other, isRubbishOrGarbageTruck := true, actuallyCollecting := true, inBusinessOrResidenceDistrict := true, frontSignalsFlashing := true, rearSignalsFlashing := true} == false)

-- not a garbage truck (P01): only rubbish or garbage trucks
#guard (provisionDoesNotApply {provision := Provision.s22502, isRubbishOrGarbageTruck := false, actuallyCollecting := true, inBusinessOrResidenceDistrict := true, frontSignalsFlashing := true, rearSignalsFlashing := true} == false)

-- not actually collecting (P01): must be actually engaged in collection
#guard (provisionDoesNotApply {provision := Provision.s22502, isRubbishOrGarbageTruck := true, actuallyCollecting := false, inBusinessOrResidenceDistrict := true, frontSignalsFlashing := true, rearSignalsFlashing := true} == false)

-- outside district (P01): must be within business or residence district
#guard (provisionDoesNotApply {provision := Provision.s22502, isRubbishOrGarbageTruck := true, actuallyCollecting := true, inBusinessOrResidenceDistrict := false, frontSignalsFlashing := true, rearSignalsFlashing := true} == false)

-- front signals not flashing (P01): front lamps must flash
#guard (provisionDoesNotApply {provision := Provision.s21211, isRubbishOrGarbageTruck := true, actuallyCollecting := true, inBusinessOrResidenceDistrict := true, frontSignalsFlashing := false, rearSignalsFlashing := true} == false)

-- rear signals not flashing (P01): rear lamps must flash
#guard (provisionDoesNotApply {provision := Provision.s21211, isRubbishOrGarbageTruck := true, actuallyCollecting := true, inBusinessOrResidenceDistrict := true, frontSignalsFlashing := true, rearSignalsFlashing := false} == false)

-- no signals flashing (P01): both front and rear required
#guard (provisionDoesNotApply {provision := Provision.s21650, isRubbishOrGarbageTruck := true, actuallyCollecting := true, inBusinessOrResidenceDistrict := true} == false)

-- driven to or from work (P01 P02): P02: provision does not apply when driven to and from work
#guard (provisionDoesNotApply {provision := Provision.s22502, isRubbishOrGarbageTruck := true, actuallyCollecting := true, inBusinessOrResidenceDistrict := true, frontSignalsFlashing := true, rearSignalsFlashing := true, drivenToOrFromWork := true} == false)

-- defaults (P01): nothing met
#guard (provisionDoesNotApply {} == false)

end CaliforniaLaw.VEH.S21059
