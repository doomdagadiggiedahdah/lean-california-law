/-!
# Civil Code § 1747.20

Status: **passed**

## The law

Stats. 1982, Ch. 545, Sec. 7. In force from between 1982-01-01 and 1984-01-01 (exact day not in files).

**P01** If 10 or more credit cards are issued by one card issuer for use by the employees of an organization, Section 1747.10 does not prohibit the card issuer and the organization from agreeing to liability for unauthorized use without regard to Section 1747.10.

**P02** However, liability for unauthorized use may be imposed on an employee of the organization, by either the card issuer or the organization, only in accordance with Section 1747.10.
-/

/-!
## Choices made where the text is open

- P02: does the "However" sentence apply only where 10 or more cards were issued, or to every case? I applied it to every case.
- Whether `agreementAllowed` should be false when 10+ cards are issued but no agreement has actually been made (the section speaks only of not prohibiting agreement).
- Whether `agreementAllowed` is affected when the liability at issue is on an employee (P02 "However").
- Whether `employeeLiabilityAllowed` applies at all with fewer than 10 cards issued and liability imposed per 1747.10 (the section is silent; 1747.10 governs directly).
-/

/-!
## Points a checker marked as unclear or missing

- employeeLiabilityAllowed returns false when liability is not on an employee. This is documented as 'nothing to impose' and is not a wrong answer about P02.
- the 'one card issuer' condition is carried only by the meaning of the cardsIssued field (cards from this one issuer). Cards from several issuers cannot be represented separately.
-/

namespace CaliforniaLaw.CIV.S1747_20

/-- Facts about a card issuer, an organization and an employee's liability for unauthorized card use (P01, P02). -/
structure Case where
  /-- Number of credit cards issued by this one card issuer for use by the employees of the organization (P01). -/
  cardsIssued : Nat := 0
  /-- The issuer and the organization have agreed on liability of the organization for unauthorized use that differs from Section 1747.10 (P01). -/
  agreementMadeWithoutRegardTo1747_10 : Bool := false
  /-- The liability in question is to be imposed on an employee of the organization, by the issuer or the organization (P02). -/
  liabilityOnEmployee : Bool := false
  /-- The liability on the employee is imposed in accordance with Section 1747.10 (P02). Whether that is so is decided under that other section; one yes/no field. -/
  imposedPerSection1747_10 : Bool := false
  deriving DecidableEq, Repr

/-- True if Section 1747.10 does not bar the issuer and organization from agreeing on liability for unauthorized use without regard to 1747.10 (needs 10 or more cards). Does NOT cover employee liability. -/
/- P01: "If 10 or more credit cards are issued by one card issuer for use by the employees of an
   organization, Section 1747.10 does not prohibit the card issuer and the organization from agreeing
   to liability for unauthorized use without regard to Section 1747.10."
   "10 or more" is 10 or greater. Whether an agreement was actually made is not needed. -/
def agreementAllowed (c : Case) : Bool :=
  decide (10 ≤ c.cardsIssued)

/-- True if the liability described in the case may be imposed on the employee: only if it is imposed in accordance with Section 1747.10. Returns false when the liability is not on an employee and there is nothing to impose on one. Does NOT cover validity of the organization's own liability. -/
/- P02: "However, liability for unauthorized use may be imposed on an employee of the organization, by
   either the card issuer or the organization, only in accordance with Section 1747.10." -/
def employeeLiabilityAllowed (c : Case) : Bool :=
  c.liabilityOnEmployee && c.imposedPerSection1747_10

#guard agreementAllowed ({ cardsIssued := 10 } : Case) = true
#guard agreementAllowed ({ cardsIssued := 9 } : Case) = false
#guard agreementAllowed ({ cardsIssued := 11 } : Case) = true
#guard agreementAllowed ({ cardsIssued := 0 } : Case) = false
#guard agreementAllowed ({ cardsIssued := 10, agreementMadeWithoutRegardTo1747_10 := true } : Case) = true
#guard employeeLiabilityAllowed ({ liabilityOnEmployee := true, imposedPerSection1747_10 := true } : Case) = true
#guard employeeLiabilityAllowed ({ liabilityOnEmployee := true, imposedPerSection1747_10 := false } : Case) = false
#guard employeeLiabilityAllowed ({ liabilityOnEmployee := false, imposedPerSection1747_10 := true } : Case) = false
#guard employeeLiabilityAllowed ({ cardsIssued := 50, liabilityOnEmployee := true, imposedPerSection1747_10 := false } : Case) = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- 10 cards, agreement (P01): 10 or more cards: exactly at limit
#guard (agreementAllowed {cardsIssued := 10, agreementMadeWithoutRegardTo1747_10 := true} == true)

-- 9 cards, agreement (P01): one under 10 cards
#guard (agreementAllowed {cardsIssued := 9, agreementMadeWithoutRegardTo1747_10 := true} == false)

-- 11 cards, agreement (P01): one over 10 cards
#guard (agreementAllowed {cardsIssued := 11, agreementMadeWithoutRegardTo1747_10 := true} == true)

-- 500 cards, agreement (P01): well over 10 cards
#guard (agreementAllowed {cardsIssued := 500, agreementMadeWithoutRegardTo1747_10 := true} == true)

-- 0 cards (P01): no cards, under 10
#guard (agreementAllowed {cardsIssued := 0, agreementMadeWithoutRegardTo1747_10 := true} == false)

-- 1 card (P01): under 10
#guard (agreementAllowed {cardsIssued := 1, agreementMadeWithoutRegardTo1747_10 := true} == false)

-- employee, per 1747.10, 10 cards (P01 P02): employee liability in accordance with 1747.10 may be imposed
#guard (employeeLiabilityAllowed {cardsIssued := 10, agreementMadeWithoutRegardTo1747_10 := true, liabilityOnEmployee := true, imposedPerSection1747_10 := true} == true)

-- employee, not per 1747.10, 10 cards (P01 P02): employee liability only in accordance with 1747.10, even with 10+ card agreement
#guard (employeeLiabilityAllowed {cardsIssued := 10, agreementMadeWithoutRegardTo1747_10 := true, liabilityOnEmployee := true, imposedPerSection1747_10 := false} == false)

-- employee, not per 1747.10, 50 cards (P02): agreement cannot extend to employees
#guard (employeeLiabilityAllowed {cardsIssued := 50, agreementMadeWithoutRegardTo1747_10 := true, liabilityOnEmployee := true, imposedPerSection1747_10 := false} == false)

-- employee, per 1747.10, 11 cards (P02): in accordance with 1747.10
#guard (employeeLiabilityAllowed {cardsIssued := 11, agreementMadeWithoutRegardTo1747_10 := true, liabilityOnEmployee := true, imposedPerSection1747_10 := true} == true)

-- employee, not per 1747.10, 9 cards (P02): not in accordance with 1747.10
#guard (employeeLiabilityAllowed {cardsIssued := 9, liabilityOnEmployee := true, imposedPerSection1747_10 := false} == false)

-- not on employee (P02): nothing to impose on an employee (per function definition)
#guard (employeeLiabilityAllowed {cardsIssued := 10, agreementMadeWithoutRegardTo1747_10 := true, liabilityOnEmployee := false, imposedPerSection1747_10 := false} == false)

-- not on employee, flag true (P02): no liability on employee, returns false per definition
#guard (employeeLiabilityAllowed {cardsIssued := 10, liabilityOnEmployee := false, imposedPerSection1747_10 := true} == false)

end CaliforniaLaw.CIV.S1747_20
