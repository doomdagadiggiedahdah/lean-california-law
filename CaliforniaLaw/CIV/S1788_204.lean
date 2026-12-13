/-!
# Civil Code § 1788.204

Status: **passed**

## The law

Stats. 2021, Ch. 559, Sec. 1 (AB 424, 2021-22 session). In force from 2022-07-01.

**P01** A private education lender or private education loan collector shall not bring suit or initiate an arbitration or other legal proceeding to collect a private education loan if the applicable statute of limitations for the private education lender’s or private education loan collector’s claim has expired.
-/

namespace CaliforniaLaw.CIV.S1788_204

/-- Who is acting and on what claim. -/
structure Case where
  /-- P01: the actor is a private education lender or private education loan collector. -/
  isPrivateEducationLenderOrCollector : Bool := false
  /-- P01: the proceeding is a suit, arbitration or other legal proceeding to collect a private education loan. -/
  proceedingToCollectPrivateEducationLoan : Bool := false
  /-- P01: the applicable statute of limitations for that claim has expired (determined by other law; one yes/no). -/
  limitationsPeriodExpired : Bool := false
  deriving DecidableEq, Repr

/-- True if bringing or initiating the proceeding is prohibited by this section (P01). Does NOT cover remedies for violation. -/
-- "A private education lender or private education loan collector shall not bring suit or initiate an
-- arbitration or other legal proceeding to collect a private education loan if the applicable statute of
-- limitations for the ... claim has expired."
def proceedingProhibited (c : Case) : Bool :=
  c.isPrivateEducationLenderOrCollector && c.proceedingToCollectPrivateEducationLoan &&
  c.limitationsPeriodExpired

#guard proceedingProhibited { isPrivateEducationLenderOrCollector := true, proceedingToCollectPrivateEducationLoan := true, limitationsPeriodExpired := true }
#guard !proceedingProhibited { isPrivateEducationLenderOrCollector := true, proceedingToCollectPrivateEducationLoan := true, limitationsPeriodExpired := false }
#guard !proceedingProhibited { isPrivateEducationLenderOrCollector := false, proceedingToCollectPrivateEducationLoan := true, limitationsPeriodExpired := true }
#guard !proceedingProhibited { isPrivateEducationLenderOrCollector := true, proceedingToCollectPrivateEducationLoan := false, limitationsPeriodExpired := true }
#guard !proceedingProhibited {}
#guard !proceedingProhibited { limitationsPeriodExpired := true }
#guard !proceedingProhibited { isPrivateEducationLenderOrCollector := true }
#guard !proceedingProhibited { proceedingToCollectPrivateEducationLoan := true }

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- lender, collection suit, expired (P01): all elements met
#guard (proceedingProhibited { isPrivateEducationLenderOrCollector := true, proceedingToCollectPrivateEducationLoan := true, limitationsPeriodExpired := true } == true)

-- limitations not expired (P01): bar only if limitations expired
#guard (proceedingProhibited { isPrivateEducationLenderOrCollector := true, proceedingToCollectPrivateEducationLoan := true, limitationsPeriodExpired := false } == false)

-- not a lender or collector (P01): applies only to private education lenders/collectors
#guard (proceedingProhibited { isPrivateEducationLenderOrCollector := false, proceedingToCollectPrivateEducationLoan := true, limitationsPeriodExpired := true } == false)

-- not a proceeding to collect private education loan (P01): applies only to proceedings to collect private education loan
#guard (proceedingProhibited { isPrivateEducationLenderOrCollector := true, proceedingToCollectPrivateEducationLoan := false, limitationsPeriodExpired := true } == false)

-- defaults (P01): no elements
#guard (proceedingProhibited {} == false)

-- only expired (P01): other elements missing
#guard (proceedingProhibited { limitationsPeriodExpired := true } == false)

-- only lender (P01): other elements missing
#guard (proceedingProhibited { isPrivateEducationLenderOrCollector := true } == false)

-- only proceeding (P01): other elements missing
#guard (proceedingProhibited { proceedingToCollectPrivateEducationLoan := true } == false)

-- all true, decide (P01): all elements met
#guard (decide (proceedingProhibited { isPrivateEducationLenderOrCollector := true, proceedingToCollectPrivateEducationLoan := true, limitationsPeriodExpired := true } = true))

-- lender and expired, no collection proceeding (P01): no proceeding to collect
#guard (decide (proceedingProhibited { isPrivateEducationLenderOrCollector := true, limitationsPeriodExpired := true } = false))

-- proceeding and expired, not lender (P01): actor not covered
#guard (decide (proceedingProhibited { proceedingToCollectPrivateEducationLoan := true, limitationsPeriodExpired := true } = false))

-- expiry decisive (P01): expiry changes the result
#guard (proceedingProhibited { isPrivateEducationLenderOrCollector := true, proceedingToCollectPrivateEducationLoan := true, limitationsPeriodExpired := true } != proceedingProhibited { isPrivateEducationLenderOrCollector := true, proceedingToCollectPrivateEducationLoan := true })

end CaliforniaLaw.CIV.S1788_204
