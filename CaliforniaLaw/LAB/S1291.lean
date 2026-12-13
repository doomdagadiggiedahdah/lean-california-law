/-!
# Labor Code § 1291

Status: **passed**

## The law

Stats. 2017, Ch. 561, Sec. 149 (AB 1516, 2017-18 session). In force from 2018-01-01.

**P01** Work is done for a manufacturing establishment within the meaning of this chapter whenever it is done at any place upon the work of a manufacturing establishment, or upon any of the materials entering into the products of a manufacturing establishment, whether under contract or arrangement with any person in charge of or connected with a manufacturing establishment directly or indirectly through contractors or third persons.
-/

/-!
## Choices made where the text is open

- "Whether under contract or arrangement ..." could be read as "regardless of whether there is a contract" (so the contract would not be required) or as requiring a contract or arrangement. I followed the header and required one (direct or indirect). Please confirm.
- Work upon the establishment's work or materials with no contract or arrangement of any kind with a person connected with the establishment: "whether under contract or arrangement ... directly or indirectly" can be read as a requirement (direct or indirect) or as "regardless of" the contract, so the result is not forced.
-/

/-!
## Points a checker marked as unclear or missing

- P01 'whenever it is done at any place upon the work ... whether under contract or arrangement with any person ... directly or indirectly' — 'whether' may mean the link with the establishment doesn't matter at all, so work on the establishment's work or materials would be enough. Or it may assume some contract or arrangement and only make direct vs indirect irrelevant. The code takes the second reading and requires a contract or arrangement. Under the first reading, { uponWorkOfEstablishment := true } would be true, but the second reading is a fair one.
-/

namespace CaliforniaLaw.LAB.S1291

/-- Facts about one piece of work (LAB 1291, P01). -/
structure Case where
  /-- The work is done, at any place, upon the work of a manufacturing establishment (P01). -/
  uponWorkOfEstablishment : Bool := false
  /-- The work is done upon any of the materials entering into the products of a manufacturing establishment (P01). -/
  uponMaterialsOfProducts : Bool := false
  /-- The work is done under a contract or arrangement with a person in charge of, or connected with, the manufacturing establishment. The link may be direct, or indirect through contractors or third persons; true if either kind exists, false if there is no contract or arrangement of any kind with such a person (P01). -/
  hasContractOrArrangementWithEstablishmentPerson : Bool := false
  deriving DecidableEq, Repr

/-- True if the work counts as done for a manufacturing establishment within the meaning of the chapter (P01): the work is upon the establishment's work or upon materials entering its products, and is done under a direct or indirect contract or arrangement with a person in charge of or connected with it.
Does NOT cover any other rule of the chapter. -/
-- "Work is done for a manufacturing establishment within the meaning of this chapter whenever
-- it is done at any place upon the work of a manufacturing establishment, or upon any of the
-- materials entering into the products of a manufacturing establishment, whether under contract
-- or arrangement with any person in charge of or connected with a manufacturing establishment
-- directly or indirectly through contractors or third persons."
-- Reading: "whether under contract or arrangement" is taken to require such a contract or
-- arrangement (as the header does), direct or indirect.
def isWorkForManufacturingEstablishment (c : Case) : Bool :=
  (c.uponWorkOfEstablishment || c.uponMaterialsOfProducts)
    && c.hasContractOrArrangementWithEstablishmentPerson

#guard isWorkForManufacturingEstablishment {} == false
#guard isWorkForManufacturingEstablishment { uponWorkOfEstablishment := true } == false
#guard isWorkForManufacturingEstablishment { uponMaterialsOfProducts := true } == false
#guard isWorkForManufacturingEstablishment { hasContractOrArrangementWithEstablishmentPerson := true } == false
#guard isWorkForManufacturingEstablishment { uponWorkOfEstablishment := true, hasContractOrArrangementWithEstablishmentPerson := true } == true
#guard isWorkForManufacturingEstablishment { uponMaterialsOfProducts := true, hasContractOrArrangementWithEstablishmentPerson := true } == true
#guard isWorkForManufacturingEstablishment { uponWorkOfEstablishment := true, uponMaterialsOfProducts := true, hasContractOrArrangementWithEstablishmentPerson := true } == true
#guard isWorkForManufacturingEstablishment { uponWorkOfEstablishment := true, uponMaterialsOfProducts := true } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- upon establishment's work, with contract (P01): work of establishment under arrangement
#guard (isWorkForManufacturingEstablishment {uponWorkOfEstablishment := true, hasContractOrArrangementWithEstablishmentPerson := true} == true)

-- upon materials, with contract (P01): materials entering products under arrangement
#guard (isWorkForManufacturingEstablishment {uponMaterialsOfProducts := true, hasContractOrArrangementWithEstablishmentPerson := true} == true)

-- both, with contract (P01): either suffices
#guard (isWorkForManufacturingEstablishment {uponWorkOfEstablishment := true, uponMaterialsOfProducts := true, hasContractOrArrangementWithEstablishmentPerson := true} == true)

-- neither, with contract (P01): not upon work or materials
#guard (isWorkForManufacturingEstablishment {hasContractOrArrangementWithEstablishmentPerson := true} == false)

-- all defaults (P01): nothing present
#guard (isWorkForManufacturingEstablishment {} == false)

-- all explicit false (P01): nothing present
#guard (isWorkForManufacturingEstablishment {uponWorkOfEstablishment := false, uponMaterialsOfProducts := false, hasContractOrArrangementWithEstablishmentPerson := false} == false)

-- upon work via indirect arrangement (flag true) (P01): indirect through contractors suffices
#guard (isWorkForManufacturingEstablishment {uponWorkOfEstablishment := true, uponMaterialsOfProducts := false, hasContractOrArrangementWithEstablishmentPerson := true} == true)

-- upon materials via third persons (flag true) (P01): indirect through third persons suffices
#guard (isWorkForManufacturingEstablishment {uponWorkOfEstablishment := false, uponMaterialsOfProducts := true, hasContractOrArrangementWithEstablishmentPerson := true} == true)

-- neither, explicit contract (P01): contract alone insufficient
#guard (isWorkForManufacturingEstablishment {uponWorkOfEstablishment := false, uponMaterialsOfProducts := false, hasContractOrArrangementWithEstablishmentPerson := true} == false)

-- neither, no contract explicit (P01): nothing present
#guard (decide (isWorkForManufacturingEstablishment {uponWorkOfEstablishment := false, uponMaterialsOfProducts := false} = false))

-- both with contract via decide (P01): both bases plus arrangement
#guard (decide (isWorkForManufacturingEstablishment {uponWorkOfEstablishment := true, uponMaterialsOfProducts := true, hasContractOrArrangementWithEstablishmentPerson := true} = true))

-- materials with contract via decide (P01): materials plus arrangement
#guard (decide (isWorkForManufacturingEstablishment {uponMaterialsOfProducts := true, hasContractOrArrangementWithEstablishmentPerson := true} = true))

end CaliforniaLaw.LAB.S1291
