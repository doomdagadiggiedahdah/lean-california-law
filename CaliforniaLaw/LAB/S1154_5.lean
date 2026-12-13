/-!
# Labor Code § 1154.5

Status: **passed**

## The law

Stats. 1975, 3 Ex. Sess., Ch. 1. In force from between 1975-01-01 and 1977-01-01 (exact day not in files).

**P01** It shall be an unfair labor practice for any labor organization which represents the employees of the employer and such employer to enter into any contract or agreement, express or implied, whereby such employer ceases or refrains, or agrees to cease or refrain, from handling, using, selling, transporting, or otherwise dealing in any of the products of any other employer, or to cease doing business with any other person, and any contract or agreement entered into heretofore or hereafter containing such an agreement shall be, to such extent, unenforceable and void.

**P02** Nothing in this section shall apply to an agreement between a labor organization and an employer relating to a supplier of an ingredient or ingredients which are integrated into a product produced or distributed by such employer where the labor organization is certified as the representative of the employees of such supplier, but no collective-bargaining agreement between such supplier and such labor organization is in effect.

**P03** Further, nothing in this section shall apply to an agreement between a labor organization and an agricultural employer relating to the contracting or subcontracting of work to be done at the site of the farm and related operations.

**P04** Nothing in this part shall prohibit the enforcement of any agreement which is within the foregoing exceptions.

**P05** Nor shall anything in this section be construed to apply or be applicable to any labor organization in its representation of workers who are not agricultural employees.

**P06** Any such labor organization shall continue to be governed in its intrastate activities for nonagricultural workers by Section 923 and applicable judicial precedents.
-/

/-!
## Choices made where the text is open

- P05 says nothing in "this section" applies to a union's representation of nonagricultural workers. I read that as turning off the whole section (both the unfair labor practice and voidness) when workersAreAgricultural is false. Is that right, or does P01 still reach nonagricultural workers' unions in some way?
- P01 joins "ceases or refrains from handling ... products of any other employer" and "or to cease doing business with any other person". The header folds both into one flag, so I treated either as enough.
- The ingredient-supplier exception (P02) applies only when all three facts hold: the agreement is about an ingredient supplier, the union is certified for that supplier's employees, and no collective-bargaining agreement is in effect. I read "but" as "and".
- P01 ("represents the employees of the employer") is not limited by the P02 and P03 exceptions beyond what is modelled. Is the exception meant to remove the unfair labor practice, or only the voidness? I applied it to both, because it says "nothing in this section shall apply".
- Whether a cease-dealing term is void under P01 when the labor organization does NOT represent the employer's employees ("such an agreement" may or may not carry the representation requirement).
- P04 says "this part" while the exceptions are in "this section"; whether P04 reaches beyond the section's own exceptions is not clear.
- Whether P05 also removes the void effect for a mixed unit representing both agricultural and nonagricultural workers.
-/

/-!
## Points a checker marked as unclear or missing

- P05 is read as turning the whole section off when the represented workers are nonagricultural. Fact workersAreAgricultural defaults to true. This is a fair reading.
- the P02 element 'integrated into a product produced or distributed by such employer' is folded into the single fact aboutIngredientSupplier.
-/

namespace CaliforniaLaw.LAB.S1154_5

/-- Facts about one contract or agreement between a labor organization and an employer (LAB 1154.5). -/
structure Case where
  /-- The labor organization represents the employees of the employer that is party to the agreement (P01). -/
  orgRepresentsEmployerEmployees : Bool := false
  /-- The agreement (express or implied, made before or after the section) makes the employer cease, refrain, or agree to cease or refrain from handling, using, selling, transporting or dealing in another employer's products, or from doing business with any other person (P01). -/
  agreementRequiresCeasingDealings : Bool := false
  /-- The agreement relates to a supplier of an ingredient that is integrated into a product produced or distributed by the employer (P02). -/
  aboutIngredientSupplier : Bool := false
  /-- The labor organization is certified as the representative of that supplier's employees (P02). -/
  orgCertifiedForSupplierEmployees : Bool := false
  /-- A collective-bargaining agreement between that supplier and the labor organization is in effect (P02). -/
  supplierCbaInEffect : Bool := false
  /-- The employer party is an agricultural employer (P03). -/
  employerIsAgricultural : Bool := false
  /-- The agreement relates to contracting or subcontracting of work to be done at the site of the farm and related operations (P03). -/
  aboutFarmSiteSubcontracting : Bool := false
  /-- The workers the labor organization represents in this matter are agricultural employees; false means they are nonagricultural workers (P05, P06). -/
  workersAreAgricultural : Bool := true
  deriving DecidableEq, Repr

-- Helper: an exception removes the agreement from the section (P02, P03, P04, P05).
-- "Nothing in this section shall apply to an agreement between a labor organization and an employer
-- relating to a supplier of an ingredient ... where the labor organization is certified as the
-- representative of the employees of such supplier, but no collective-bargaining agreement between
-- such supplier and such labor organization is in effect." (all three conditions must hold)
def ingredientException (c : Case) : Bool :=
  c.aboutIngredientSupplier && c.orgCertifiedForSupplierEmployees && !c.supplierCbaInEffect

-- "nothing in this section shall apply to an agreement between a labor organization and an
-- agricultural employer relating to the contracting or subcontracting of work to be done at the
-- site of the farm and related operations."
def farmException (c : Case) : Bool :=
  c.employerIsAgricultural && c.aboutFarmSiteSubcontracting

-- "Nor shall anything in this section be construed to apply or be applicable to any labor
-- organization in its representation of workers who are not agricultural employees."
-- Plainest reading: the whole section is off when the workers are nonagricultural.
def sectionApplies (c : Case) : Bool :=
  c.workersAreAgricultural && !ingredientException c && !farmException c

/-- True if entering into the agreement is an unfair labor practice under this section (P01). Does not cover Section 923 or any remedy for nonagricultural workers (P06). -/
-- "It shall be an unfair labor practice for any labor organization which represents the employees
-- of the employer and such employer to enter into any contract or agreement, express or implied,
-- whereby such employer ceases or refrains, or agrees to cease or refrain, from handling, using,
-- selling, transporting, or otherwise dealing in any of the products of any other employer, or to
-- cease doing business with any other person"
def isUnfairLaborPractice (c : Case) : Bool :=
  c.orgRepresentsEmployerEmployees && c.agreementRequiresCeasingDealings && sectionApplies c

/-- True if the agreement is, to the extent of the cease-dealing term, unenforceable and void under this section (P01, P04). False if an exception applies. Does not cover Section 923. -/
-- "any contract or agreement entered into heretofore or hereafter containing such an agreement
-- shall be, to such extent, unenforceable and void." / "Nothing in this part shall prohibit the
-- enforcement of any agreement which is within the foregoing exceptions."
-- Void only when the agreement is the kind P01 covers (union represents the employer's employees).
def isVoidAndUnenforceable (c : Case) : Bool :=
  c.orgRepresentsEmployerEmployees && c.agreementRequiresCeasingDealings && sectionApplies c

#guard isUnfairLaborPractice ({ orgRepresentsEmployerEmployees := true, agreementRequiresCeasingDealings := true } : Case) == true
#guard isUnfairLaborPractice ({ orgRepresentsEmployerEmployees := false, agreementRequiresCeasingDealings := true } : Case) == false
#guard isUnfairLaborPractice ({ orgRepresentsEmployerEmployees := true, agreementRequiresCeasingDealings := false } : Case) == false
#guard isUnfairLaborPractice ({ orgRepresentsEmployerEmployees := true, agreementRequiresCeasingDealings := true, aboutIngredientSupplier := true, orgCertifiedForSupplierEmployees := true, supplierCbaInEffect := false } : Case) == false
#guard isUnfairLaborPractice ({ orgRepresentsEmployerEmployees := true, agreementRequiresCeasingDealings := true, aboutIngredientSupplier := true, orgCertifiedForSupplierEmployees := true, supplierCbaInEffect := true } : Case) == true
#guard isUnfairLaborPractice ({ orgRepresentsEmployerEmployees := true, agreementRequiresCeasingDealings := true, aboutIngredientSupplier := true, orgCertifiedForSupplierEmployees := false } : Case) == true
#guard isUnfairLaborPractice ({ orgRepresentsEmployerEmployees := true, agreementRequiresCeasingDealings := true, employerIsAgricultural := true, aboutFarmSiteSubcontracting := true } : Case) == false
#guard isUnfairLaborPractice ({ orgRepresentsEmployerEmployees := true, agreementRequiresCeasingDealings := true, employerIsAgricultural := true, aboutFarmSiteSubcontracting := false } : Case) == true
#guard isUnfairLaborPractice ({ orgRepresentsEmployerEmployees := true, agreementRequiresCeasingDealings := true, employerIsAgricultural := false, aboutFarmSiteSubcontracting := true } : Case) == true
#guard isUnfairLaborPractice ({ orgRepresentsEmployerEmployees := true, agreementRequiresCeasingDealings := true, workersAreAgricultural := false } : Case) == false
#guard isVoidAndUnenforceable ({ orgRepresentsEmployerEmployees := true, agreementRequiresCeasingDealings := true } : Case) == true
#guard isVoidAndUnenforceable ({ orgRepresentsEmployerEmployees := true, agreementRequiresCeasingDealings := true, employerIsAgricultural := true, aboutFarmSiteSubcontracting := true } : Case) == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- plain cease-dealing agreement is ULP (P01): union representing employer's employees agrees employer will cease dealing; no exception
#guard (isUnfairLaborPractice {orgRepresentsEmployerEmployees := true, agreementRequiresCeasingDealings := true} == true)

-- plain cease-dealing agreement is void (P01): contract containing such an agreement is unenforceable and void to that extent
#guard (isVoidAndUnenforceable {orgRepresentsEmployerEmployees := true, agreementRequiresCeasingDealings := true} == true)

-- union does not represent employer's employees (P01): P01 requires an organization which represents the employees of the employer
#guard (isUnfairLaborPractice {agreementRequiresCeasingDealings := true} == false)

-- no cease-dealing term, not ULP (P01): no agreement to cease or refrain from dealing
#guard (isUnfairLaborPractice {orgRepresentsEmployerEmployees := true} == false)

-- no cease-dealing term, not void (P01): nothing of the kind to void
#guard (isVoidAndUnenforceable {orgRepresentsEmployerEmployees := true} == false)

-- ingredient supplier exception, ULP (P01 P02): certified for supplier employees and no CBA in effect: section does not apply
#guard (isUnfairLaborPractice {orgRepresentsEmployerEmployees := true, agreementRequiresCeasingDealings := true, aboutIngredientSupplier := true, orgCertifiedForSupplierEmployees := true} == false)

-- ingredient supplier exception, not void (P02 P04): agreement within the exception may be enforced
#guard (isVoidAndUnenforceable {orgRepresentsEmployerEmployees := true, agreementRequiresCeasingDealings := true, aboutIngredientSupplier := true, orgCertifiedForSupplierEmployees := true} == false)

-- ingredient supplier but union not certified (P01 P02): exception requires certification as supplier employees' representative
#guard (isUnfairLaborPractice {orgRepresentsEmployerEmployees := true, agreementRequiresCeasingDealings := true, aboutIngredientSupplier := true} == true)

-- ingredient supplier, certified, CBA in effect (P01 P02): exception requires that no CBA be in effect
#guard (isUnfairLaborPractice {orgRepresentsEmployerEmployees := true, agreementRequiresCeasingDealings := true, aboutIngredientSupplier := true, orgCertifiedForSupplierEmployees := true, supplierCbaInEffect := true} == true)

-- ingredient supplier with CBA in effect, void (P01 P02): outside the exception, so void
#guard (isVoidAndUnenforceable {orgRepresentsEmployerEmployees := true, agreementRequiresCeasingDealings := true, aboutIngredientSupplier := true, orgCertifiedForSupplierEmployees := true, supplierCbaInEffect := true} == true)

-- certified, no CBA, but not about an ingredient supplier (P01 P02): exception only for agreements relating to an ingredient supplier
#guard (isUnfairLaborPractice {orgRepresentsEmployerEmployees := true, agreementRequiresCeasingDealings := true, orgCertifiedForSupplierEmployees := true} == true)

-- farm-site subcontracting exception, ULP (P01 P03): agricultural employer, subcontracting of work at farm site: section does not apply
#guard (isUnfairLaborPractice {orgRepresentsEmployerEmployees := true, agreementRequiresCeasingDealings := true, employerIsAgricultural := true, aboutFarmSiteSubcontracting := true} == false)

-- farm-site subcontracting exception, not void (P03 P04): agreement within exception is enforceable
#guard (isVoidAndUnenforceable {orgRepresentsEmployerEmployees := true, agreementRequiresCeasingDealings := true, employerIsAgricultural := true, aboutFarmSiteSubcontracting := true} == false)

-- agricultural employer but not farm-site subcontracting (P01 P03): P03 needs the agreement to relate to farm-site contracting
#guard (isUnfairLaborPractice {orgRepresentsEmployerEmployees := true, agreementRequiresCeasingDealings := true, employerIsAgricultural := true} == true)

-- agricultural employer, not farm-site, void (P01 P03): no exception applies
#guard (isVoidAndUnenforceable {orgRepresentsEmployerEmployees := true, agreementRequiresCeasingDealings := true, employerIsAgricultural := true} == true)

-- farm-site subcontracting but employer not agricultural (P01 P03): P03 applies only to agreements with an agricultural employer
#guard (isUnfairLaborPractice {orgRepresentsEmployerEmployees := true, agreementRequiresCeasingDealings := true, aboutFarmSiteSubcontracting := true} == true)

-- nonagricultural workers, not ULP (P01 P05): section does not apply to representation of non-agricultural workers
#guard (isUnfairLaborPractice {orgRepresentsEmployerEmployees := true, agreementRequiresCeasingDealings := true, workersAreAgricultural := false} == false)

-- nonagricultural workers, not void under section (P01 P05): nothing in the section applies to them
#guard (isVoidAndUnenforceable {orgRepresentsEmployerEmployees := true, agreementRequiresCeasingDealings := true, workersAreAgricultural := false} == false)

-- both exceptions at once (P02 P03): either exception alone excludes it
#guard (isUnfairLaborPractice {orgRepresentsEmployerEmployees := true, agreementRequiresCeasingDealings := true, aboutIngredientSupplier := true, orgCertifiedForSupplierEmployees := true, employerIsAgricultural := true, aboutFarmSiteSubcontracting := true} == false)

end CaliforniaLaw.LAB.S1154_5
