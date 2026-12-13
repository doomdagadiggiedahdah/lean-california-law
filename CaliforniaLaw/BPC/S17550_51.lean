/-!
# Business and Professions Code § 17550.51

Status: **passed**

## The law

Stats. 1994, Ch. 1123, Sec. 3 (AB 918, 1993-94 session). In force from 1995-01-01.

**P01** The Travel Consumer Restitution Corporation shall not be liable for any consequential damages, or for any punitive damages, in connection with the performance of its restitution function.
-/

/-!
## Choices made where the text is open

- Consequential damages against the Corporation outside its restitution function: "in connection with the performance of its restitution function" may modify only "punitive damages" (it follows that phrase) or both kinds.
-/

namespace CaliforniaLaw.BPC.S17550_51

/-- The kind of damages claimed. -/
inductive DamageKind where
  /-- Consequential damages (P01). -/
  | consequential
  /-- Punitive damages (P01). -/
  | punitive
  /-- Any other kind of damages or relief, such as direct restitution (not named in P01). -/
  | other
  deriving DecidableEq, Repr

/-- Facts about one claim against the Travel Consumer Restitution Corporation. -/
structure Case where
  /-- The defendant is the Travel Consumer Restitution Corporation (P01). -/
  defendantIsCorporation : Bool := true
  /-- The claim arises in connection with the corporation's performance of its restitution function (P01). -/
  inRestitutionFunction : Bool := true
  /-- The kind of damages claimed (P01). -/
  damageKind : DamageKind := DamageKind.other
  deriving DecidableEq, Repr

/- "The Travel Consumer Restitution Corporation shall not be liable for any consequential damages, or for any punitive damages, in connection with the performance of its restitution function."
The "or" joins the two damage kinds: either kind is barred. Both the corporation and the restitution function are required. -/
/-- 1 if this section bars the claimed damages (the corporation is not liable for them); 0 if this section does not bar them. 0 does NOT mean the corporation is liable; liability is decided elsewhere. -/
def barredByThisSection (c : Case) : Nat :=
  if c.defendantIsCorporation && c.inRestitutionFunction
      && (c.damageKind == DamageKind.consequential || c.damageKind == DamageKind.punitive)
  then 1 else 0

#guard barredByThisSection { damageKind := DamageKind.consequential } = 1
#guard barredByThisSection { damageKind := DamageKind.punitive } = 1
#guard barredByThisSection { damageKind := DamageKind.other } = 0
#guard barredByThisSection {} = 0
#guard barredByThisSection { damageKind := DamageKind.consequential, defendantIsCorporation := false } = 0
#guard barredByThisSection { damageKind := DamageKind.punitive, inRestitutionFunction := false } = 0
#guard barredByThisSection { damageKind := DamageKind.other, inRestitutionFunction := false } = 0
#guard barredByThisSection { damageKind := DamageKind.punitive, defendantIsCorporation := false, inRestitutionFunction := false } = 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- consequential in restitution function (P01): not liable for consequential damages
#guard (barredByThisSection {damageKind := DamageKind.consequential} == 1)

-- punitive in restitution function (P01): not liable for punitive damages
#guard (barredByThisSection {damageKind := DamageKind.punitive} == 1)

-- other damages (P01): only consequential and punitive named
#guard (barredByThisSection {damageKind := DamageKind.other} == 0)

-- punitive outside restitution function (P01): punitive bar is in connection with restitution function
#guard (barredByThisSection {damageKind := DamageKind.punitive, inRestitutionFunction := false} == 0)

-- punitive, other defendant (P01): section covers only the Corporation
#guard (barredByThisSection {damageKind := DamageKind.punitive, defendantIsCorporation := false} == 0)

-- consequential, other defendant (P01): section covers only the Corporation
#guard (barredByThisSection {damageKind := DamageKind.consequential, defendantIsCorporation := false} == 0)

-- other, other defendant (P01): neither condition
#guard (barredByThisSection {damageKind := DamageKind.other, defendantIsCorporation := false} == 0)

-- other outside function (P01): not named
#guard (barredByThisSection {damageKind := DamageKind.other, inRestitutionFunction := false} == 0)

-- punitive, other defendant, outside function (P01): not the Corporation
#guard (barredByThisSection {damageKind := DamageKind.punitive, defendantIsCorporation := false, inRestitutionFunction := false} == 0)

-- consequential, other defendant, outside function (P01): not the Corporation
#guard (barredByThisSection {damageKind := DamageKind.consequential, defendantIsCorporation := false, inRestitutionFunction := false} == 0)

-- other everything false (P01): nothing applies
#guard (barredByThisSection {damageKind := DamageKind.other, defendantIsCorporation := false, inRestitutionFunction := false} == 0)

-- punitive explicit (P01): all conditions
#guard (barredByThisSection {damageKind := DamageKind.punitive, defendantIsCorporation := true, inRestitutionFunction := true} == 1)

-- consequential explicit (P01): all conditions
#guard (barredByThisSection {damageKind := DamageKind.consequential, defendantIsCorporation := true, inRestitutionFunction := true} == 1)

end CaliforniaLaw.BPC.S17550_51
