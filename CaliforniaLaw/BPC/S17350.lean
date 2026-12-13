/-!
# Business and Professions Code § 17350

Status: **passed**

## The law

Stats. 1979, Ch. 819. In force from between 1979-01-01 and 1981-01-01 (exact day not in files).

**P01** With respect to contracts entered into on or after the effective date of this chapter, no financial institution shall enter into a contract which provides for reassignment.
-/

/-!
## Choices made where the text is open

- The effective date of the chapter is not in the files (somewhere in 1979-1981), so `enteredOnOrAfterEffectiveDate` has to be supplied by the caller.
-/

/-!
## Points a checker marked as unclear or missing

- the chapter's effective date is not in the file (some time in 1979-1981). The code takes 'on or after effective date' as a Bool input, so it hardcodes no date.
-/

namespace CaliforniaLaw.BPC.S17350

/-- One contract and the party entering into it (BPC 17350). -/
structure Case where
  /-- P01: the party entering the contract is a "financial institution" (defined in another section; one yes/no). -/
  partyIsFinancialInstitution : Bool := false
  /-- P01: the contract was entered into on or after the effective date of this chapter. -/
  enteredOnOrAfterEffectiveDate : Bool := false
  /-- P01: the contract provides for "reassignment" (defined in another section; one yes/no). -/
  contractProvidesForReassignment : Bool := false
  deriving DecidableEq, Repr

/-- Answer (1 = yes, 0 = no): is the financial institution prohibited from entering into this contract (P01)? Does NOT cover penalties or remedies. -/
-- "With respect to contracts entered into on or after the effective date of this chapter, no
-- financial institution shall enter into a contract which provides for reassignment."
def entryProhibited (c : Case) : Nat :=
  if c.partyIsFinancialInstitution && c.enteredOnOrAfterEffectiveDate &&
     c.contractProvidesForReassignment then 1 else 0

#guard entryProhibited {} == 0
#guard entryProhibited { partyIsFinancialInstitution := true, enteredOnOrAfterEffectiveDate := true, contractProvidesForReassignment := true } == 1
#guard entryProhibited { enteredOnOrAfterEffectiveDate := true, contractProvidesForReassignment := true } == 0
#guard entryProhibited { partyIsFinancialInstitution := true, contractProvidesForReassignment := true } == 0
#guard entryProhibited { partyIsFinancialInstitution := true, enteredOnOrAfterEffectiveDate := true } == 0
#guard entryProhibited { partyIsFinancialInstitution := true } == 0
#guard entryProhibited { enteredOnOrAfterEffectiveDate := true } == 0
#guard entryProhibited { contractProvidesForReassignment := true } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- all three true (P01): financial institution, on or after date, reassignment
#guard (entryProhibited {partyIsFinancialInstitution := true, enteredOnOrAfterEffectiveDate := true, contractProvidesForReassignment := true} == 1)

-- not a financial institution (P01): applies only to financial institutions
#guard (entryProhibited {enteredOnOrAfterEffectiveDate := true, contractProvidesForReassignment := true} == 0)

-- before effective date (P01): only contracts on or after effective date
#guard (entryProhibited {partyIsFinancialInstitution := true, contractProvidesForReassignment := true} == 0)

-- no reassignment (P01): only contracts providing for reassignment
#guard (entryProhibited {partyIsFinancialInstitution := true, enteredOnOrAfterEffectiveDate := true} == 0)

-- nothing (P01): no condition met
#guard (entryProhibited {} == 0)

-- only financial institution (P01): other conditions missing
#guard (entryProhibited {partyIsFinancialInstitution := true} == 0)

-- only date (P01): other conditions missing
#guard (entryProhibited {enteredOnOrAfterEffectiveDate := true} == 0)

-- only reassignment (P01): other conditions missing
#guard (entryProhibited {contractProvidesForReassignment := true} == 0)

-- all true via decide (P01): prohibited
#guard (decide (entryProhibited {partyIsFinancialInstitution := true, enteredOnOrAfterEffectiveDate := true, contractProvidesForReassignment := true} = 1))

-- dropping the date flips the answer (P01): 1 + 0
#guard (entryProhibited {partyIsFinancialInstitution := true, enteredOnOrAfterEffectiveDate := true, contractProvidesForReassignment := true} + entryProhibited {partyIsFinancialInstitution := true, contractProvidesForReassignment := true} == 1)

-- dropping the institution flips the answer (P01): 1 + 0
#guard (entryProhibited {partyIsFinancialInstitution := true, enteredOnOrAfterEffectiveDate := true, contractProvidesForReassignment := true} + entryProhibited {enteredOnOrAfterEffectiveDate := true, contractProvidesForReassignment := true} == 1)

-- dropping reassignment flips the answer (P01): 1 + 0
#guard (entryProhibited {partyIsFinancialInstitution := true, enteredOnOrAfterEffectiveDate := true, contractProvidesForReassignment := true} + entryProhibited {partyIsFinancialInstitution := true, enteredOnOrAfterEffectiveDate := true} == 1)

end CaliforniaLaw.BPC.S17350
