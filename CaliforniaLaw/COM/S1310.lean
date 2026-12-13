/-!
# Commercial Code § 1310

Status: **passed**

## The law

Stats. 2006, Ch. 254, Sec. 28 (SB 1481, 2005-06 session). In force from 2007-01-01.

**P01** An obligation may be issued as subordinated to performance of another obligation of the person obligated, or a creditor may subordinate its right to performance of an obligation by agreement with either the person obligated or another creditor of the person obligated.

**P02** Subordination does not create a security interest as against either the common debtor or a subordinated creditor.
-/

/-!
## Choices made where the text is open

- P01 says an obligation "may" be subordinated in these ways. Does it exclude other ways (the Source "other" case)? I read it as a list of permitted ways and return false for other, but it may only be illustrative.
- P02 says subordination does not create a security interest. I return false in every case; a separate agreement that does create one is outside this function, as the header says.
- `createsSecurityInterest` for `Source.other`: P02 says "subordination" generally, but a subordination arising in a way P01 does not describe may or may not be within the section.
-/

/-!
## Points a checker marked as unclear or missing

- subordinationPermitted returns false for Source.other. The section authorizes the listed ways but does not expressly forbid others; reading false as 'not authorized by this section' is fair.
- createsSecurityInterest is always false. P02 only speaks of the common debtor and a subordinated creditor; the docstring limits the function to that scope, so this is consistent.
-/

namespace CaliforniaLaw.COM.S1310

/-- How a subordination of an obligation came about (COM 1310 P01). -/
inductive Source where
  /-- The obligation was issued as subordinated to performance of another obligation of the same obligated person (P01). -/
  | issuedSubordinated
  /-- A creditor subordinated its right by agreement with the person obligated (P01). -/
  | agreementWithObligor
  /-- A creditor subordinated its right by agreement with another creditor of the person obligated (P01). -/
  | agreementWithOtherCreditor
  /-- Some other way not described in the section. -/
  | other
  deriving DecidableEq, Repr

/-- Facts about a subordination. -/
structure Case where
  /-- P01: how the subordination arose. -/
  source : Source := Source.other
  deriving DecidableEq, Repr

/-- Whether the subordination, by itself, creates a security interest against the common debtor or a subordinated creditor (P02). True means it does. Does NOT cover whether some separate agreement creates a security interest, or whether the subordination is valid under other law. -/
-- P02: "Subordination does not create a security interest as against either the common debtor or a
-- subordinated creditor." So always false, whatever the source.
def createsSecurityInterest (c : Case) : Bool :=
  match c.source with
  | Source.issuedSubordinated => false
  | Source.agreementWithObligor => false
  | Source.agreementWithOtherCreditor => false
  | Source.other => false

/-- Whether the subordination is one of the ways P01 says may be made. Does NOT cover validity under other law or its effect on priority. -/
-- P01: "An obligation may be issued as subordinated to performance of another obligation of the person
-- obligated, or a creditor may subordinate its right to performance of an obligation by agreement with either
-- the person obligated or another creditor of the person obligated."
def subordinationPermitted (c : Case) : Bool :=
  match c.source with
  | Source.issuedSubordinated => true
  | Source.agreementWithObligor => true
  | Source.agreementWithOtherCreditor => true
  | Source.other => false

#guard createsSecurityInterest {} = false
#guard createsSecurityInterest { source := Source.issuedSubordinated } = false
#guard createsSecurityInterest { source := Source.agreementWithObligor } = false
#guard createsSecurityInterest { source := Source.agreementWithOtherCreditor } = false
#guard subordinationPermitted {} = false
#guard subordinationPermitted { source := Source.issuedSubordinated } = true
#guard subordinationPermitted { source := Source.agreementWithObligor } = true
#guard subordinationPermitted { source := Source.agreementWithOtherCreditor } = true
#guard subordinationPermitted { source := Source.other } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- issued subordinated: permitted (P01): obligation may be issued as subordinated
#guard (subordinationPermitted {source := Source.issuedSubordinated} == true)

-- agreement with obligor: permitted (P01): by agreement with the person obligated
#guard (subordinationPermitted {source := Source.agreementWithObligor} == true)

-- agreement with other creditor: permitted (P01): by agreement with another creditor
#guard (subordinationPermitted {source := Source.agreementWithOtherCreditor} == true)

-- other way: not listed (P01): not one of the P01 ways
#guard (subordinationPermitted {source := Source.other} == false)

-- default source not listed (P01): default is other
#guard (subordinationPermitted {} == false)

-- issued subordinated: no security interest (P02): subordination does not create a security interest
#guard (createsSecurityInterest {source := Source.issuedSubordinated} == false)

-- agreement with obligor: no security interest (P02): subordination does not create a security interest
#guard (createsSecurityInterest {source := Source.agreementWithObligor} == false)

-- agreement with other creditor: no security interest (P02): subordination does not create a security interest
#guard (createsSecurityInterest {source := Source.agreementWithOtherCreditor} == false)

-- issued subordinated: permitted and no SI (P01 P02): both rules
#guard ((subordinationPermitted {source := Source.issuedSubordinated} && !(createsSecurityInterest {source := Source.issuedSubordinated})) == true)

-- obligor agreement: permitted and no SI (P01 P02): both rules
#guard ((subordinationPermitted {source := Source.agreementWithObligor} && !(createsSecurityInterest {source := Source.agreementWithObligor})) == true)

-- creditor agreement: permitted and no SI (P01 P02): both rules
#guard ((subordinationPermitted {source := Source.agreementWithOtherCreditor} && !(createsSecurityInterest {source := Source.agreementWithOtherCreditor})) == true)

-- listed sources agree on no SI (P02): P02 applies to every subordination
#guard (createsSecurityInterest {source := Source.agreementWithObligor} == createsSecurityInterest {source := Source.agreementWithOtherCreditor})

end CaliforniaLaw.COM.S1310
