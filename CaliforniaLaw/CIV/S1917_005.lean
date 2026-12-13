/-!
# Civil Code § 1917.005

Status: **passed**

## The law

Stats. 1987, Ch. 652, Sec. 1. In force from between 1987-01-01 and 1989-01-01 (exact day not in files).

**P01** Lenders shall be exempt from the usury provisions of Article XV of the California Constitution with respect to shared appreciation loan transactions.

**P02** This section is declaratory of existing law.
-/

/-!
## Choices made where the text is open

- What counts as a "shared appreciation loan transaction"? The term is not defined in this section; the header supplies one yes/no flag, so a person must decide it.
- Does the declaratory statement (P02) mean the exemption also applied to loans made before this section took effect? Not modelled.
-/

namespace CaliforniaLaw.CIV.S1917_005

/-- A loan transaction. -/
structure Case where
  /-- The party is a lender (P01). -/
  isLender : Bool := true
  /-- The transaction is a shared appreciation loan transaction (term defined elsewhere in law; one yes/no) (P01). -/
  isSharedAppreciationLoan : Bool := false
  deriving DecidableEq, Repr

/-- Whether the lender is exempt from Article XV (usury) of the California Constitution for this transaction. Does NOT cover other limits on lending. -/
/- P01: "Lenders shall be exempt from the usury provisions of Article XV of the California Constitution with respect to shared appreciation loan transactions." -/
def exemptFromUsury (c : Case) : Bool :=
  c.isLender && c.isSharedAppreciationLoan

#guard exemptFromUsury { isSharedAppreciationLoan := true } = true
#guard exemptFromUsury {} = false
#guard exemptFromUsury { isLender := false, isSharedAppreciationLoan := true } = false
#guard exemptFromUsury { isLender := false } = false
#guard exemptFromUsury { isLender := true, isSharedAppreciationLoan := false } = false
#guard exemptFromUsury { isLender := true, isSharedAppreciationLoan := true } = true
#guard exemptFromUsury { isLender := false, isSharedAppreciationLoan := false } = false
#guard (exemptFromUsury { isSharedAppreciationLoan := true } && !exemptFromUsury {}) = true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- lender, shared appreciation loan (P01): lenders exempt for shared appreciation loans
#guard (exemptFromUsury {isLender := true, isSharedAppreciationLoan := true} == true)

-- lender, ordinary loan (P01): exemption limited to shared appreciation loans
#guard (exemptFromUsury {isLender := true, isSharedAppreciationLoan := false} == false)

-- non-lender, shared appreciation loan (P01): exemption is for lenders
#guard (exemptFromUsury {isLender := false, isSharedAppreciationLoan := true} == false)

-- non-lender, ordinary loan (P01): neither condition
#guard (exemptFromUsury {isLender := false, isSharedAppreciationLoan := false} == false)

-- defaults (lender, not SAL) (P01): default is not a shared appreciation loan
#guard (exemptFromUsury {} == false)

-- lender SAL via decide (P01 P02): default lender; SAL exempt
#guard (decide (exemptFromUsury {isSharedAppreciationLoan := true} = true))

-- lender non-SAL negation (P01): not exempt
#guard (!exemptFromUsury {isSharedAppreciationLoan := false})

-- SAL status changes result for lender (P01): exempt only for SAL
#guard (exemptFromUsury {isSharedAppreciationLoan := true} && !exemptFromUsury {isSharedAppreciationLoan := false})

-- lender status changes result for SAL (P01): exempt only for lenders
#guard (exemptFromUsury {isSharedAppreciationLoan := true} && !exemptFromUsury {isLender := false, isSharedAppreciationLoan := true})

-- non-lender default via decide (P01): non-lender, not SAL
#guard (decide (exemptFromUsury {isLender := false} = false))

-- non-lender results equal (P01): both not exempt
#guard (exemptFromUsury {isLender := false, isSharedAppreciationLoan := true} == exemptFromUsury {isLender := false})

-- lender non-SAL via decide (P01): not a shared appreciation loan
#guard (decide (exemptFromUsury {isLender := true, isSharedAppreciationLoan := false} = false))

end CaliforniaLaw.CIV.S1917_005
