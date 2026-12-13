/-!
# Labor Code § 1434

Status: **passed**

## The law

Stats. 2019, Ch. 24, Sec. 32 (SB 83, 2019-20 session). In force from 2019-06-27.

**P01** A successor employer is liable for any wages, damages, and penalties its predecessor employer owes to any of the predecessor employer’s former workforce if the successor employer meets any of the following criteria:

**P02** (a) Uses substantially the same workforce to offer substantially the same services as the predecessor employer.

**P03** This factor does not apply to employers who maintain the same workforce pursuant to Chapter 4.5 (commencing with Section 1060) of Part 3.

**P04** (b) Shares in the ownership, management, control of the labor relations, or interrelations of business operations with the predecessor employer.

**P05** (c) Employs in a managerial capacity any person who
directly or indirectly controlled the wages, hours, or working conditions of the affected workforce of the predecessor employer.

**P06** (d) Is an immediate family member of any owner, partner, officer, or director of the predecessor employer of any person who had a financial interest in the predecessor employer.
-/

/-!
## Choices made where the text is open

- P06: The text reads "immediate family member of any owner, partner, officer, or director of the predecessor employer of any person who had a financial interest". I read it as two alternatives joined by "or" (family of an owner/partner/officer/director, or family of anyone with a financial interest). Please confirm.
- P02/P03: "does not apply to employers who maintain the same workforce pursuant to Chapter 4.5" is read as removing only criterion (a), not the other criteria.
- P04: Sharing any one of ownership, management, control of labor relations, or business interrelations is read as enough.
- Successor that is only an immediate family member of a person with a financial interest in the predecessor (P06): the text reads "director of the predecessor employer of any person who had a financial interest" with no "or", so it is unclear whether this is a separate criterion.
-/

/-!
## Points a checker marked as unclear or missing

- P06 is garbled ('director of the predecessor employer of any person who had a financial interest'). The code treats being family of an owner/partner/officer/director OR of any person with a financial interest as enough. That is a fair reading.
- P03 switches off only factor (a) for Chapter 4.5 employers. The code does the same, so factors (b)-(d) still apply.
-/

namespace CaliforniaLaw.LAB.S1434

/-- Facts about a successor employer and its predecessor. -/
structure Case where
  /-- True if the successor uses substantially the same workforce to offer substantially the same services as the predecessor (P02). -/
  sameWorkforceSameServices : Bool := false
  /-- True if the successor maintains the same workforce pursuant to Chapter 4.5 (commencing with Section 1060) of Part 3 (P03). -/
  maintainsWorkforceUnderChapter4_5 : Bool := false
  /-- True if the successor shares in ownership with the predecessor (P04). -/
  sharesOwnership : Bool := false
  /-- True if the successor shares in management or control of labor relations with the predecessor (P04). -/
  sharesManagementOrLaborRelationsControl : Bool := false
  /-- True if the successor shares interrelations of business operations with the predecessor (P04). -/
  sharesBusinessOperationInterrelations : Bool := false
  /-- True if the successor employs in a managerial capacity any person who directly or indirectly controlled the wages, hours or working conditions of the predecessor's affected workforce (P05). -/
  employsFormerControllerAsManager : Bool := false
  /-- True if the successor is an immediate family member of an owner, partner, officer or director of the predecessor (P06). -/
  familyOfOwnerPartnerOfficerDirector : Bool := false
  /-- True if the successor is an immediate family member of any person who had a financial interest in the predecessor (P06). -/
  familyOfPersonWithFinancialInterest : Bool := false
  deriving DecidableEq, Repr

/-- Whether the successor employer is liable for the predecessor's wages, damages and penalties owed to its former workforce (P01). Does NOT cover the amount owed. -/
/- "A successor employer is liable ... if the successor employer meets any of the following criteria:"
(a) "Uses substantially the same workforce to offer substantially the same services ... This factor
does not apply to employers who maintain the same workforce pursuant to Chapter 4.5";
(b) "Shares in the ownership, management, control of the labor relations, or interrelations of
business operations"; (c) "Employs in a managerial capacity any person who directly or indirectly
controlled the wages, hours, or working conditions"; (d) "Is an immediate family member of any owner,
partner, officer, or director of the predecessor employer of any person who had a financial interest"
(garbled; read as "or" between the two family tests). Any one criterion suffices. -/
def successorLiable (c : Case) : Bool :=
  (c.sameWorkforceSameServices && !c.maintainsWorkforceUnderChapter4_5) ||
  c.sharesOwnership || c.sharesManagementOrLaborRelationsControl ||
  c.sharesBusinessOperationInterrelations ||
  c.employsFormerControllerAsManager ||
  c.familyOfOwnerPartnerOfficerDirector || c.familyOfPersonWithFinancialInterest

#guard successorLiable {} = false
#guard successorLiable { sameWorkforceSameServices := true } = true
#guard successorLiable { sameWorkforceSameServices := true, maintainsWorkforceUnderChapter4_5 := true } = false
#guard successorLiable { sameWorkforceSameServices := true, maintainsWorkforceUnderChapter4_5 := true, sharesOwnership := true } = true
#guard successorLiable { sharesOwnership := true } = true
#guard successorLiable { sharesManagementOrLaborRelationsControl := true } = true
#guard successorLiable { sharesBusinessOperationInterrelations := true } = true
#guard successorLiable { employsFormerControllerAsManager := true } = true
#guard successorLiable { familyOfOwnerPartnerOfficerDirector := true } = true
#guard successorLiable { familyOfPersonWithFinancialInterest := true } = true
#guard successorLiable { maintainsWorkforceUnderChapter4_5 := true } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- no criteria (P01): meets none of the criteria
#guard (successorLiable {} == false)

-- same workforce same services (P01 P02): criterion (a)
#guard (successorLiable {sameWorkforceSameServices := true} == true)

-- same workforce under Chapter 4.5 (P02 P03): factor (a) does not apply under Chapter 4.5
#guard (successorLiable {sameWorkforceSameServices := true, maintainsWorkforceUnderChapter4_5 := true} == false)

-- Chapter 4.5 alone (P03): no criterion met
#guard (successorLiable {maintainsWorkforceUnderChapter4_5 := true} == false)

-- Chapter 4.5 but shares ownership (P03 P04): (b) still applies
#guard (successorLiable {sameWorkforceSameServices := true, maintainsWorkforceUnderChapter4_5 := true, sharesOwnership := true} == true)

-- shares ownership (P04): criterion (b)
#guard (successorLiable {sharesOwnership := true} == true)

-- shares management or labor relations control (P04): criterion (b)
#guard (successorLiable {sharesManagementOrLaborRelationsControl := true} == true)

-- shares business interrelations (P04): criterion (b)
#guard (successorLiable {sharesBusinessOperationInterrelations := true} == true)

-- employs former controller as manager (P05): criterion (c)
#guard (successorLiable {employsFormerControllerAsManager := true} == true)

-- family of owner/officer (P06): criterion (d)
#guard (successorLiable {familyOfOwnerPartnerOfficerDirector := true} == true)

-- Chapter 4.5 and former controller manager (P03 P05): (c) unaffected by Chapter 4.5
#guard (successorLiable {maintainsWorkforceUnderChapter4_5 := true, employsFormerControllerAsManager := true} == true)

-- Chapter 4.5 same workforce and family (P03 P06): (d) unaffected by Chapter 4.5
#guard (successorLiable {sameWorkforceSameServices := true, maintainsWorkforceUnderChapter4_5 := true, familyOfOwnerPartnerOfficerDirector := true} == true)

-- all criteria (P01-P06): any criterion suffices
#guard (successorLiable {sameWorkforceSameServices := true, sharesOwnership := true, sharesManagementOrLaborRelationsControl := true, sharesBusinessOperationInterrelations := true, employsFormerControllerAsManager := true, familyOfOwnerPartnerOfficerDirector := true} == true)

end CaliforniaLaw.LAB.S1434
