/-!
# Civil Code § 1942.6

Status: **passed**

## The law

Stats. 1999, Ch. 590, Sec. 1 (SB 1098, 1999-00 session). In force from 2000-01-01.

**P01** Any person entering onto residential real property, upon the invitation of an occupant, during reasonable hours or because of emergency circumstances, for the purpose of providing information regarding tenants’ rights or to participate in a lessees’ association or association of tenants or an association that advocates tenants’ rights shall not be liable in any criminal or civil action for trespass.

**P02** The Legislature finds and declares that this section is declaratory of existing law.

**P03** Nothing in this section shall be
construed to enlarge or diminish the rights of any person under existing law.
-/

/-!
## Choices made where the text is open

- Entry without an occupant's invitation but during reasonable hours or in an emergency: "upon the invitation of an occupant, during reasonable hours or because of emergency circumstances" can be read as invitation AND (hours OR emergency), or as three alternatives (invitation OR hours OR emergency). So uninvited cases with hours or emergency are left out.
-/

/-!
## Points a checker marked as unclear or missing

- P02/P03 declare the section declaratory of existing law and say it neither enlarges nor diminishes rights. The code models only the P01 immunity, which is a fair choice.
- A 0 result means only that this section gives no protection. Liability under other law is not modeled.
-/

namespace CaliforniaLaw.CIV.S1942_6

/-- A person's entry onto residential real property (P01). -/
structure Case where
  /-- The property is residential real property (P01). -/
  residential : Bool := true
  /-- An occupant invited the person to enter (P01). -/
  invitedByOccupant : Bool := false
  /-- Entry was during reasonable hours (P01). -/
  reasonableHours : Bool := false
  /-- Entry was because of emergency circumstances (P01). -/
  emergency : Bool := false
  /-- Purpose was providing information regarding tenants' rights (P01). -/
  purposeInfoTenantsRights : Bool := false
  /-- Purpose was to participate in a lessees' association, association of tenants, or association that advocates tenants' rights (P01). -/
  purposeAssociation : Bool := false
  deriving DecidableEq, Repr

/-- Whether this section protects the person from criminal and civil trespass liability for the entry. 1 = protected, 0 = not protected by this section. Does NOT cover other defenses or rights under other law (P02, P03). -/
/- P01: "Any person entering onto residential real property, upon the invitation of an occupant,
   during reasonable hours or because of emergency circumstances, for the purpose of providing
   information regarding tenants' rights or to participate in a lessees' association or association
   of tenants or an association that advocates tenants' rights shall not be liable in any criminal
   or civil action for trespass."
   P02/P03 add no rule: not enlarging or diminishing existing law. -/
def protectedFromTrespass (c : Case) : Nat :=
  if c.residential && c.invitedByOccupant && (c.reasonableHours || c.emergency)
      && (c.purposeInfoTenantsRights || c.purposeAssociation) then 1 else 0

#guard protectedFromTrespass { invitedByOccupant := true, reasonableHours := true, purposeInfoTenantsRights := true } = 1
#guard protectedFromTrespass { invitedByOccupant := true, emergency := true, purposeAssociation := true } = 1
#guard protectedFromTrespass { invitedByOccupant := false, reasonableHours := true, purposeInfoTenantsRights := true } = 0
#guard protectedFromTrespass { invitedByOccupant := true, purposeInfoTenantsRights := true } = 0
#guard protectedFromTrespass { invitedByOccupant := true, reasonableHours := true } = 0
#guard protectedFromTrespass { residential := false, invitedByOccupant := true, reasonableHours := true, purposeAssociation := true } = 0
#guard protectedFromTrespass { invitedByOccupant := true, reasonableHours := true, emergency := true, purposeInfoTenantsRights := true, purposeAssociation := true } = 1
#guard protectedFromTrespass {} = 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- invited, reasonable hours, info (P01): all elements met
#guard (protectedFromTrespass {invitedByOccupant := true, reasonableHours := true, purposeInfoTenantsRights := true} == 1)

-- invited, emergency, association (P01): emergency is an alternative to reasonable hours
#guard (protectedFromTrespass {invitedByOccupant := true, emergency := true, purposeAssociation := true} == 1)

-- invited, emergency, info (P01): all elements met
#guard (protectedFromTrespass {invitedByOccupant := true, emergency := true, purposeInfoTenantsRights := true} == 1)

-- invited, reasonable hours, association (P01): all elements met
#guard (protectedFromTrespass {invitedByOccupant := true, reasonableHours := true, purposeAssociation := true} == 1)

-- everything true (P01): all elements met
#guard (protectedFromTrespass {invitedByOccupant := true, reasonableHours := true, emergency := true, purposeInfoTenantsRights := true, purposeAssociation := true} == 1)

-- invited, unreasonable hours, no emergency (P01): needs reasonable hours or emergency
#guard (protectedFromTrespass {invitedByOccupant := true, purposeInfoTenantsRights := true} == 0)

-- invited, reasonable hours, no qualifying purpose (P01): purpose must be tenants' rights info or association
#guard (protectedFromTrespass {invitedByOccupant := true, reasonableHours := true} == 0)

-- invited, emergency, no qualifying purpose (P01): purpose missing
#guard (protectedFromTrespass {invitedByOccupant := true, emergency := true} == 0)

-- not residential property (P01): section covers residential real property only
#guard (protectedFromTrespass {residential := false, invitedByOccupant := true, reasonableHours := true, purposeInfoTenantsRights := true} == 0)

-- not residential, emergency, association (P01): not residential
#guard (protectedFromTrespass {residential := false, invitedByOccupant := true, emergency := true, purposeAssociation := true} == 0)

-- default nothing (P01): no elements met
#guard (protectedFromTrespass {} == 0)

-- uninvited, no hours, no emergency (P01): fails under any reading: no invitation, hours or emergency
#guard (protectedFromTrespass {purposeInfoTenantsRights := true, purposeAssociation := true} == 0)

end CaliforniaLaw.CIV.S1942_6
