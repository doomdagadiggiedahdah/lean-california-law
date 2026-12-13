/-!
# Commercial Code § 1305

Status: **passed**

## The law

Stats. 2006, Ch. 254, Sec. 11 (SB 1481, 2005-06 session). In force from 2007-01-01.

**P01** (a) The remedies provided by this code shall be liberally administered to the end that the aggrieved party may be put in as good a position as if the other party had fully performed but neither consequential or special damages nor penal damages may be had except as specifically provided in this code or by other rule of law.

**P02** (b) Any right or obligation declared by this code is enforceable by action unless the provision declaring it specifies a different and limited effect.
-/

/-!
## Choices made where the text is open

- The "liberally administered" direction and the "as good a position as if the other party had fully performed" goal are not modelled as computable rules; only the bar on consequential, special and penal damages is. A person should confirm this is acceptable.
- "specifically provided in this code" is modelled by providedByCode; "by other rule of law" by providedByOtherRule. Whether "specifically" also qualifies "other rule of law" is unclear; the plainest reading (either source suffices) is used.
- The text does not say who decides whether damages are ordinary or consequential; the model takes the kind as given.
- Whether a provision specifying a different and limited effect (P02) also bars damages that would otherwise be available under P01.
-/

/-!
## Points a checker marked as unclear or missing

- enforceableByAction returns false whenever the declaring provision specifies a different and limited effect. P02 only removes the default; what the effect then is depends on that provision. Reading false as 'not enforceable by action under this default rule' is fair.
- the 'liberally administered' instruction in P01 is a rule of approach and has no Bool output.
-/

namespace CaliforniaLaw.COM.S1305

/-- Kind of damages claimed. -/
inductive DamageKind where
  /-- Ordinary damages putting the aggrieved party in as good a position as full performance. -/
  | ordinary
  | consequential
  | special
  | penal
  deriving DecidableEq, Repr

/-- Facts about a remedy claim (COM 1305). -/
structure Case where
  /-- P01: kind of damages claimed. -/
  kind : DamageKind := DamageKind.ordinary
  /-- P01: this code specifically provides for those damages. -/
  providedByCode : Bool := false
  /-- P01: another rule of law provides for those damages. -/
  providedByOtherRule : Bool := false
  /-- P02: the provision declaring the right or obligation specifies a different and limited effect. -/
  provisionLimitsEffect : Bool := false
  deriving DecidableEq, Repr

/-- True if the damages of this kind may be had (P01). Ordinary damages are allowed; consequential, special, penal only if provided by this code or other rule of law. -/
-- "...neither consequential or special damages nor penal damages may be had except as
-- specifically provided in this code or by other rule of law."
-- "or" between code and other rule of law: either suffices.
def damagesAvailable (c : Case) : Bool :=
  match c.kind with
  | DamageKind.ordinary => true
  | _ => c.providedByCode || c.providedByOtherRule

/-- True if a right or obligation declared by this code is enforceable by action (P02). -/
-- "Any right or obligation declared by this code is enforceable by action unless the provision
-- declaring it specifies a different and limited effect."
def enforceableByAction (c : Case) : Bool :=
  !c.provisionLimitsEffect

#guard damagesAvailable {} = true
#guard damagesAvailable { kind := DamageKind.consequential } = false
#guard damagesAvailable { kind := DamageKind.special } = false
#guard damagesAvailable { kind := DamageKind.penal } = false
#guard damagesAvailable { kind := DamageKind.penal, providedByCode := true } = true
#guard damagesAvailable { kind := DamageKind.special, providedByOtherRule := true } = true
#guard damagesAvailable { kind := DamageKind.consequential, providedByCode := true, providedByOtherRule := true } = true
#guard enforceableByAction {} = true
#guard enforceableByAction { provisionLimitsEffect := true } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- ordinary damages (P01): put in as good a position as full performance
#guard (damagesAvailable {kind := DamageKind.ordinary} == true)

-- consequential, not provided (P01): not unless specifically provided
#guard (damagesAvailable {kind := DamageKind.consequential} == false)

-- special, not provided (P01): not unless specifically provided
#guard (damagesAvailable {kind := DamageKind.special} == false)

-- penal, not provided (P01): not unless specifically provided
#guard (damagesAvailable {kind := DamageKind.penal} == false)

-- consequential provided by code (P01): specifically provided in this code
#guard (damagesAvailable {kind := DamageKind.consequential, providedByCode := true} == true)

-- special provided by other rule (P01): provided by other rule of law
#guard (damagesAvailable {kind := DamageKind.special, providedByOtherRule := true} == true)

-- penal provided by code (P01): specifically provided in this code
#guard (damagesAvailable {kind := DamageKind.penal, providedByCode := true} == true)

-- penal provided by other rule (P01): provided by other rule of law
#guard (damagesAvailable {kind := DamageKind.penal, providedByOtherRule := true} == true)

-- consequential provided by both (P01): provided
#guard (damagesAvailable {kind := DamageKind.consequential, providedByCode := true, providedByOtherRule := true} == true)

-- enforceable by default (P02): enforceable by action unless limited
#guard (enforceableByAction {} == true)

-- limited effect (P02): provision specifies different and limited effect
#guard (enforceableByAction {provisionLimitsEffect := true} == false)

-- enforceable with penal kind (P02): kind of damages does not affect enforceability
#guard (enforceableByAction {kind := DamageKind.penal} == true)

end CaliforniaLaw.COM.S1305
