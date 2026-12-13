/-!
# Business and Professions Code § 17351

Status: **passed**

## The law

Stats. 1980, Ch. 423, Sec. 3. In force from 1980-07-11.

**P01** For the purposes of this chapter:

**P02** (a) “Financial institution” means a bank, savings and loan association, or credit union chartered under the laws of this state or the United States or any other person or organization making loans upon the security of real property.

**P03** (b) “Reassignment” means the exercise of a contractual right of a financial institution which is the assignee of a contract which is subject to the provisions of the Unruh Act (Chapter 1 (commencing with Section 1801) of Title 2 of Part 4 of Division 3 of the Civil Code) and which is secured by a mortgage as defined in Article 1 (commencing with Section 2920) of Chapter 2 of Title 14 of Part 4 of Division 3 of the Civil Code on real property to return the contract to the party assigning it to the financial institution, or to assign it to any other person, upon the default of one or more of the parties to the contract.
-/

/-!
## Choices made where the text is open

- "chartered ... or any other person or organization making loans upon the security of real property": I read it as (bank, savings and loan or credit union AND chartered) OR (makes real property loans). So an unchartered bank that makes real property loans still counts. The other reading is that "any other person" excludes the listed kinds. Please confirm.
- The Case has no field saying the contract was assigned to the institution by a "party" rather than otherwise. I rely on holderIsAssignee only.
- A bank, savings and loan or credit union that is not chartered under state or US law but makes loans on the security of real property: whether "any other person or organization" covers it.
-/

/-!
## Points a checker marked as unclear or missing

- P02 'or any other person or organization making loans upon the security of real property' is read as a separate branch: an unchartered bank, S&L or credit union qualifies if it makes real-property-secured loans. The code does this, and it fits the words.
-/

namespace CaliforniaLaw.BPC.S17351

/-- What kind of holder an entity is by its own description (P02). -/
inductive HolderKind where
  | bank
  | savingsAndLoan
  | creditUnion
  | otherPerson
deriving DecidableEq, Repr

/-- What was done with the contract after default (P03). -/
inductive Disposition where
  | none
  | returnedToAssignor
  | assignedToOtherPerson
deriving DecidableEq, Repr

/-- A holder of a contract and what it did with it (BPC 17351). -/
structure Case where
  /-- Kind of the holder (P02). -/
  holderKind : HolderKind := .otherPerson
  /-- The holder is chartered under the laws of this state or the United States (P02). -/
  holderChartered : Bool := false
  /-- The holder makes loans upon the security of real property (P02). -/
  holderMakesRealPropertyLoans : Bool := false
  /-- The holder holds the contract as assignee, not as original party (P03). -/
  holderIsAssignee : Bool := false
  /-- The contract is subject to the Unruh Act (P03). -/
  contractSubjectToUnruhAct : Bool := false
  /-- The contract is secured by a mortgage, as defined in Civ. Code 2920 and following, on real property (P03). -/
  securedByRealPropertyMortgage : Bool := false
  /-- One or more of the parties to the contract defaulted (P03). -/
  defaultOccurred : Bool := false
  /-- What the holder did with the contract (P03). -/
  disposition : Disposition := .none
  /-- The holder did it by exercising a contractual right (P03). -/
  actedUnderContractualRight : Bool := false
deriving DecidableEq, Repr

/-- Helper: the kinds named in P02 (bank, savings and loan, credit union). -/
def isListedKind (k : HolderKind) : Bool :=
  match k with
  | HolderKind.bank => true
  | HolderKind.savingsAndLoan => true
  | HolderKind.creditUnion => true
  | HolderKind.otherPerson => false

/-- Helper: something was actually done with the contract (returned or assigned). -/
def didDispose (d : Disposition) : Bool :=
  match d with
  | Disposition.none => false
  | Disposition.returnedToAssignor => true
  | Disposition.assignedToOtherPerson => true

/-- 1 if the holder is a "financial institution": a bank, savings and loan or credit union that is chartered under state or US law, or any other person or organization making loans upon the security of real property; else 0 (P02). -/
-- "“Financial institution” means a bank, savings and loan association, or credit union chartered
-- under the laws of this state or the United States or any other person or organization making
-- loans upon the security of real property."
-- Reading: (listed kind AND chartered) OR (makes real property loans). "any other person" is read
-- as anyone who makes such loans, so a non-chartered lender of that kind qualifies. See the open points above.
def isFinancialInstitution (c : Case) : Nat :=
  if (isListedKind c.holderKind && c.holderChartered) || c.holderMakesRealPropertyLoans then 1 else 0

/-- 1 if what happened is a "reassignment": a financial institution that is assignee of an Unruh Act contract secured by a real property mortgage exercises a contractual right, upon default, to return it to the assigning party or to assign it to another person; else 0 (P03). -/
-- "“Reassignment” means the exercise of a contractual right of a financial institution which is the
-- assignee of a contract which is subject to the provisions of the Unruh Act ... and which is
-- secured by a mortgage ... on real property to return the contract to the party assigning it to
-- the financial institution, or to assign it to any other person, upon the default of one or more
-- of the parties to the contract."
def isReassignment (c : Case) : Nat :=
  if isFinancialInstitution c == 1 && c.holderIsAssignee && c.contractSubjectToUnruhAct
      && c.securedByRealPropertyMortgage && c.defaultOccurred && didDispose c.disposition
      && c.actedUnderContractualRight then 1 else 0

#guard isFinancialInstitution { holderKind := .bank, holderChartered := true } == 1
#guard isFinancialInstitution { holderKind := .bank, holderChartered := false } == 0
#guard isFinancialInstitution { holderKind := .creditUnion, holderChartered := true } == 1
#guard isFinancialInstitution { holderKind := .savingsAndLoan, holderChartered := true } == 1
#guard isFinancialInstitution { holderKind := .otherPerson, holderMakesRealPropertyLoans := true } == 1
#guard isFinancialInstitution { holderKind := .otherPerson, holderChartered := true } == 0
#guard isFinancialInstitution {} == 0
/-- Test helper: a reassignment that meets every element. -/
def reCase : Case :=
  { holderKind := HolderKind.bank, holderChartered := true, holderIsAssignee := true,
    contractSubjectToUnruhAct := true, securedByRealPropertyMortgage := true,
    defaultOccurred := true, disposition := Disposition.returnedToAssignor,
    actedUnderContractualRight := true }

#guard isReassignment reCase == 1
#guard isReassignment { reCase with disposition := Disposition.assignedToOtherPerson } == 1
#guard isReassignment { reCase with defaultOccurred := false } == 0
#guard isReassignment { reCase with disposition := Disposition.none } == 0
#guard isReassignment { reCase with holderKind := HolderKind.otherPerson, holderChartered := false } == 0
#guard isReassignment { reCase with actedUnderContractualRight := false } == 0
#guard isReassignment { reCase with holderIsAssignee := false } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- chartered bank (P02): bank chartered under state or US law
#guard (isFinancialInstitution {holderKind := HolderKind.bank, holderChartered := true} == 1)

-- chartered savings and loan (P02): savings and loan association chartered
#guard (isFinancialInstitution {holderKind := HolderKind.savingsAndLoan, holderChartered := true} == 1)

-- chartered credit union (P02): credit union chartered
#guard (isFinancialInstitution {holderKind := HolderKind.creditUnion, holderChartered := true} == 1)

-- unchartered bank, no real property loans (P02): not chartered and not making real property loans
#guard (isFinancialInstitution {holderKind := HolderKind.bank, holderChartered := false, holderMakesRealPropertyLoans := false} == 0)

-- other person making real property loans (P02): any other person making loans on security of real property
#guard (isFinancialInstitution {holderKind := HolderKind.otherPerson, holderMakesRealPropertyLoans := true} == 1)

-- other person, no real property loans (P02): none of the listed kinds
#guard (isFinancialInstitution {holderKind := HolderKind.otherPerson, holderMakesRealPropertyLoans := false} == 0)

-- other person chartered, no loans (P02): charter only matters for bank, S&L, credit union
#guard (isFinancialInstitution {holderKind := HolderKind.otherPerson, holderChartered := true, holderMakesRealPropertyLoans := false} == 0)

-- full reassignment, returned (P02 P03): all elements met, returned to assignor
#guard (isReassignment {holderKind := HolderKind.bank, holderChartered := true, holderIsAssignee := true, contractSubjectToUnruhAct := true, securedByRealPropertyMortgage := true, defaultOccurred := true, disposition := Disposition.returnedToAssignor, actedUnderContractualRight := true} == 1)

-- full reassignment, assigned to other (P02 P03): assigned to any other person
#guard (isReassignment {holderKind := HolderKind.creditUnion, holderChartered := true, holderIsAssignee := true, contractSubjectToUnruhAct := true, securedByRealPropertyMortgage := true, defaultOccurred := true, disposition := Disposition.assignedToOtherPerson, actedUnderContractualRight := true} == 1)

-- other lender reassignment (P02 P03): real-property lender is financial institution
#guard (isReassignment {holderKind := HolderKind.otherPerson, holderMakesRealPropertyLoans := true, holderIsAssignee := true, contractSubjectToUnruhAct := true, securedByRealPropertyMortgage := true, defaultOccurred := true, disposition := Disposition.returnedToAssignor, actedUnderContractualRight := true} == 1)

-- not financial institution (P02 P03): must be a financial institution
#guard (isReassignment {holderKind := HolderKind.otherPerson, holderIsAssignee := true, contractSubjectToUnruhAct := true, securedByRealPropertyMortgage := true, defaultOccurred := true, disposition := Disposition.returnedToAssignor, actedUnderContractualRight := true} == 0)

-- not assignee (P03): must be assignee
#guard (isReassignment {holderKind := HolderKind.bank, holderChartered := true, holderIsAssignee := false, contractSubjectToUnruhAct := true, securedByRealPropertyMortgage := true, defaultOccurred := true, disposition := Disposition.returnedToAssignor, actedUnderContractualRight := true} == 0)

-- not Unruh contract (P03): contract must be subject to Unruh Act
#guard (isReassignment {holderKind := HolderKind.bank, holderChartered := true, holderIsAssignee := true, contractSubjectToUnruhAct := false, securedByRealPropertyMortgage := true, defaultOccurred := true, disposition := Disposition.returnedToAssignor, actedUnderContractualRight := true} == 0)

-- no mortgage (P03): must be secured by real property mortgage
#guard (isReassignment {holderKind := HolderKind.bank, holderChartered := true, holderIsAssignee := true, contractSubjectToUnruhAct := true, securedByRealPropertyMortgage := false, defaultOccurred := true, disposition := Disposition.returnedToAssignor, actedUnderContractualRight := true} == 0)

-- no default (P03): only upon default
#guard (isReassignment {holderKind := HolderKind.bank, holderChartered := true, holderIsAssignee := true, contractSubjectToUnruhAct := true, securedByRealPropertyMortgage := true, defaultOccurred := false, disposition := Disposition.returnedToAssignor, actedUnderContractualRight := true} == 0)

-- nothing done (P03): must return or assign
#guard (isReassignment {holderKind := HolderKind.bank, holderChartered := true, holderIsAssignee := true, contractSubjectToUnruhAct := true, securedByRealPropertyMortgage := true, defaultOccurred := true, disposition := Disposition.none, actedUnderContractualRight := true} == 0)

-- not under contractual right (P03): must be exercise of contractual right
#guard (isReassignment {holderKind := HolderKind.bank, holderChartered := true, holderIsAssignee := true, contractSubjectToUnruhAct := true, securedByRealPropertyMortgage := true, defaultOccurred := true, disposition := Disposition.returnedToAssignor, actedUnderContractualRight := false} == 0)

end CaliforniaLaw.BPC.S17351
