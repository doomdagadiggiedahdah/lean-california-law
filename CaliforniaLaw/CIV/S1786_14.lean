/-!
# Civil Code § 1786.14

Status: **passed**

## The law

Stats. 1975, Ch. 1272. In force from between 1975-01-01 and 1977-01-01 (exact day not in files).

**P01** Notwithstanding the provisions of Section 1786.12 an investigative consumer reporting agency may furnish to a governmental agency a consumer’s name, address, former address, places of employment, or former places of employment.
-/

/-!
## Points a checker marked as unclear or missing

- when the discloser is not an investigative consumer reporting agency, the code returns false. That is reasonable because the section only speaks to such agencies.
-/

namespace CaliforniaLaw.CIV.S1786_14

/-- A kind of information about a consumer (P01). -/
inductive InfoItem where
  /-- Consumer's name. -/
  | name
  /-- Consumer's address. -/
  | address
  /-- Consumer's former address. -/
  | formerAddress
  /-- Consumer's places of employment. -/
  | placesOfEmployment
  /-- Consumer's former places of employment. -/
  | formerPlacesOfEmployment
  /-- Any other information (for example the report's other contents). -/
  | other
  deriving DecidableEq, Repr

/-- Facts about one proposed disclosure (P01). -/
structure Case where
  /-- The discloser is an investigative consumer reporting agency (P01). -/
  isInvestigativeAgency : Bool := false
  /-- The recipient is a governmental agency (P01). -/
  recipientIsGovernmentAgency : Bool := false
  /-- The kind of information being furnished (P01). -/
  item : InfoItem := InfoItem.other
  deriving DecidableEq, Repr

/-- Whether this section permits the furnishing, notwithstanding Section 1786.12. True means this section allows it; false means this section does not allow it (other law, including 1786.12, may still apply). -/
-- "Notwithstanding the provisions of Section 1786.12 an investigative consumer reporting
-- agency may furnish to a governmental agency a consumer's name, address, former address,
-- places of employment, or former places of employment."
def mayFurnish (c : Case) : Bool :=
  c.isInvestigativeAgency && c.recipientIsGovernmentAgency &&
  (match c.item with
   | InfoItem.name => true
   | InfoItem.address => true
   | InfoItem.formerAddress => true
   | InfoItem.placesOfEmployment => true
   | InfoItem.formerPlacesOfEmployment => true
   | InfoItem.other => false)

#guard mayFurnish { isInvestigativeAgency := true, recipientIsGovernmentAgency := true, item := InfoItem.name } == true
#guard mayFurnish { isInvestigativeAgency := true, recipientIsGovernmentAgency := true, item := InfoItem.address } == true
#guard mayFurnish { isInvestigativeAgency := true, recipientIsGovernmentAgency := true, item := InfoItem.formerAddress } == true
#guard mayFurnish { isInvestigativeAgency := true, recipientIsGovernmentAgency := true, item := InfoItem.placesOfEmployment } == true
#guard mayFurnish { isInvestigativeAgency := true, recipientIsGovernmentAgency := true, item := InfoItem.formerPlacesOfEmployment } == true
#guard mayFurnish { isInvestigativeAgency := true, recipientIsGovernmentAgency := true, item := InfoItem.other } == false
#guard mayFurnish { isInvestigativeAgency := false, recipientIsGovernmentAgency := true, item := InfoItem.name } == false
#guard mayFurnish { isInvestigativeAgency := true, recipientIsGovernmentAgency := false, item := InfoItem.name } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- name to government (P01): name listed
#guard (mayFurnish {isInvestigativeAgency := true, recipientIsGovernmentAgency := true, item := InfoItem.name} == true)

-- address to government (P01): address listed
#guard (mayFurnish {isInvestigativeAgency := true, recipientIsGovernmentAgency := true, item := InfoItem.address} == true)

-- former address to government (P01): former address listed
#guard (mayFurnish {isInvestigativeAgency := true, recipientIsGovernmentAgency := true, item := InfoItem.formerAddress} == true)

-- places of employment (P01): listed
#guard (mayFurnish {isInvestigativeAgency := true, recipientIsGovernmentAgency := true, item := InfoItem.placesOfEmployment} == true)

-- former places of employment (P01): listed
#guard (mayFurnish {isInvestigativeAgency := true, recipientIsGovernmentAgency := true, item := InfoItem.formerPlacesOfEmployment} == true)

-- other info to government (P01): not in the list
#guard (mayFurnish {isInvestigativeAgency := true, recipientIsGovernmentAgency := true, item := InfoItem.other} == false)

-- name to private party (P01): recipient must be governmental agency
#guard (mayFurnish {isInvestigativeAgency := true, recipientIsGovernmentAgency := false, item := InfoItem.name} == false)

-- not an investigative agency (P01): only investigative consumer reporting agency
#guard (mayFurnish {isInvestigativeAgency := false, recipientIsGovernmentAgency := true, item := InfoItem.address} == false)

-- neither (P01): neither condition
#guard (mayFurnish {isInvestigativeAgency := false, recipientIsGovernmentAgency := false, item := InfoItem.name} == false)

-- former employment to private (P01): recipient must be governmental
#guard (mayFurnish {isInvestigativeAgency := true, recipientIsGovernmentAgency := false, item := InfoItem.formerPlacesOfEmployment} == false)

-- all defaults (P01): nothing met
#guard (mayFurnish {} == false)

-- other info, non-agency to private (P01): nothing met
#guard (mayFurnish {isInvestigativeAgency := false, recipientIsGovernmentAgency := false, item := InfoItem.other} == false)

end CaliforniaLaw.CIV.S1786_14
