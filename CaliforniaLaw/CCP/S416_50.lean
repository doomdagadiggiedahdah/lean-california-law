/-!
# Code of Civil Procedure § 416.50

Status: **passed**

## The law

Stats. 1969, Ch. 1610. In force from between 1969-01-01 and 1971-01-01 (exact day not in files).

**P01** (a) A summons may be served on a public entity by delivering a copy of the summons and of the complaint to the clerk, secretary, president, presiding officer, or other head of its governing body.

**P02** (b) As used in this section, “public entity” includes the state and any office, department, division, bureau, board, commission, or agency of the state, the Regents of the University of California, a county, city, district, public authority, public agency, and any other political subdivision or public corporation in this state.
-/

/-!
## Choices made where the text is open

- P01: "clerk, secretary, president, presiding officer, or other head of its governing body" could mean each listed officer is of the governing body, or only the last is. Followed the header: all count as the recipient kind headOfGoverningBody.
- P01: "may be served" is read as sufficient, not exclusive; other methods are outside this rule.
- P02: "includes" is not exhaustive, so other entities might qualify; the header offers only the four kinds.
-/

/-!
## Points a checker marked as unclear or missing

- P02 'includes' is non-exhaustive. The model relies on the user to classify an unlisted public body, and the enum's localPublicEntity bucket can hold it. That is acceptable.
-/

namespace CaliforniaLaw.CCP.S416_50

/-- Kind of entity served (P02). -/
inductive EntityKind where
  /-- The state or any office, department, division, bureau, board, commission, or agency of the state. -/
  | stateOrStateAgency
  /-- The Regents of the University of California. -/
  | uc_regents
  /-- A county, city, district, public authority, public agency, or other political subdivision or public corporation in this state. -/
  | localPublicEntity
  /-- Not a public entity as defined in P02. -/
  | notPublicEntity
  deriving DecidableEq, Repr

/-- Who received the papers (P01). -/
inductive Recipient where
  /-- Clerk, secretary, president, presiding officer, or other head of the entity's governing body. -/
  | headOfGoverningBody
  /-- Anyone else. -/
  | someoneElse
  deriving DecidableEq, Repr

/-- Facts about one attempted service of summons (P01-P02). -/
structure Case where
  /-- P02: kind of entity being served. -/
  entity : EntityKind := EntityKind.localPublicEntity
  /-- P01: who the papers were delivered to. -/
  recipient : Recipient := Recipient.someoneElse
  /-- P01: a copy of the summons was delivered. -/
  summonsDelivered : Bool := false
  /-- P01: a copy of the complaint was delivered. -/
  complaintDelivered : Bool := false
  deriving DecidableEq, Repr

/-- Is the entity a public entity as defined in P02? -/
def isPublicEntity (c : Case) : Bool :=
  match c.entity with
  | EntityKind.notPublicEntity => false
  | _ => true

/-- 1 if the delivery is service of summons on a public entity under this section, else 0. Does NOT cover other methods of service. -/
-- P01: "A summons may be served on a public entity by delivering a copy of the summons and of the
-- complaint to the clerk, secretary, president, presiding officer, or other head of its governing body."
-- P02: "'public entity' includes the state and any office, department, ... or public corporation in this state."
-- Both the summons and the complaint must be delivered ("and"), to the head of the governing body.
def validServiceOnPublicEntity (c : Case) : Nat :=
  if isPublicEntity c && c.recipient == Recipient.headOfGoverningBody
      && c.summonsDelivered && c.complaintDelivered
  then 1 else 0

#guard validServiceOnPublicEntity { recipient := Recipient.headOfGoverningBody, summonsDelivered := true, complaintDelivered := true } = 1
#guard validServiceOnPublicEntity { recipient := Recipient.headOfGoverningBody, summonsDelivered := true, complaintDelivered := false } = 0
#guard validServiceOnPublicEntity { recipient := Recipient.headOfGoverningBody, summonsDelivered := false, complaintDelivered := true } = 0
#guard validServiceOnPublicEntity { recipient := Recipient.someoneElse, summonsDelivered := true, complaintDelivered := true } = 0
#guard validServiceOnPublicEntity { entity := EntityKind.notPublicEntity, recipient := Recipient.headOfGoverningBody, summonsDelivered := true, complaintDelivered := true } = 0
#guard validServiceOnPublicEntity { entity := EntityKind.stateOrStateAgency, recipient := Recipient.headOfGoverningBody, summonsDelivered := true, complaintDelivered := true } = 1
#guard validServiceOnPublicEntity { entity := EntityKind.uc_regents, recipient := Recipient.headOfGoverningBody, summonsDelivered := true, complaintDelivered := true } = 1
#guard validServiceOnPublicEntity {} = 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- local entity, head, both delivered (P01 P02): county/city etc. is a public entity; delivered to clerk or head
#guard (validServiceOnPublicEntity {entity := EntityKind.localPublicEntity, recipient := Recipient.headOfGoverningBody, summonsDelivered := true, complaintDelivered := true} == 1)

-- state agency, head, both delivered (P01 P02): state agencies included
#guard (validServiceOnPublicEntity {entity := EntityKind.stateOrStateAgency, recipient := Recipient.headOfGoverningBody, summonsDelivered := true, complaintDelivered := true} == 1)

-- UC Regents, head, both delivered (P01 P02): Regents included
#guard (validServiceOnPublicEntity {entity := EntityKind.uc_regents, recipient := Recipient.headOfGoverningBody, summonsDelivered := true, complaintDelivered := true} == 1)

-- not a public entity (P02): section applies only to public entities
#guard (validServiceOnPublicEntity {entity := EntityKind.notPublicEntity, recipient := Recipient.headOfGoverningBody, summonsDelivered := true, complaintDelivered := true} == 0)

-- local entity, someone else (P01): must be clerk, secretary, president, presiding officer or head
#guard (validServiceOnPublicEntity {entity := EntityKind.localPublicEntity, recipient := Recipient.someoneElse, summonsDelivered := true, complaintDelivered := true} == 0)

-- state, someone else (P01): wrong recipient
#guard (validServiceOnPublicEntity {entity := EntityKind.stateOrStateAgency, recipient := Recipient.someoneElse, summonsDelivered := true, complaintDelivered := true} == 0)

-- summons not delivered (P01): copy of summons required
#guard (validServiceOnPublicEntity {entity := EntityKind.localPublicEntity, recipient := Recipient.headOfGoverningBody, summonsDelivered := false, complaintDelivered := true} == 0)

-- complaint not delivered (P01): copy of complaint required
#guard (validServiceOnPublicEntity {entity := EntityKind.localPublicEntity, recipient := Recipient.headOfGoverningBody, summonsDelivered := true, complaintDelivered := false} == 0)

-- UC Regents, complaint missing (P01): both copies required
#guard (validServiceOnPublicEntity {entity := EntityKind.uc_regents, recipient := Recipient.headOfGoverningBody, summonsDelivered := true, complaintDelivered := false} == 0)

-- nothing delivered to head (P01): no delivery
#guard (validServiceOnPublicEntity {entity := EntityKind.localPublicEntity, recipient := Recipient.headOfGoverningBody, summonsDelivered := false, complaintDelivered := false} == 0)

-- non-public, someone else (P01 P02): fails both
#guard (validServiceOnPublicEntity {entity := EntityKind.notPublicEntity, recipient := Recipient.someoneElse, summonsDelivered := true, complaintDelivered := true} == 0)

-- all defaults (P01): nothing delivered, wrong recipient
#guard (validServiceOnPublicEntity ({} : Case) == 0)

end CaliforniaLaw.CCP.S416_50
