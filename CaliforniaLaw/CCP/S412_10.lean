/-!
# Code of Civil Procedure § 412.10

Status: **passed**

## The law

Stats. 2005, Ch. 300, Sec. 2 (AB 496, 2005-06 session). In force from 2006-01-01.

**P01** After payment of all applicable fees, the plaintiff may have the clerk issue one or more summons for any defendant.

**P02** The clerk shall keep each original summons in the court records and provide a copy of each summons issued to the plaintiff who requested issuance of the summons.
-/

namespace CaliforniaLaw.CCP.S412_10

/-- Facts about a plaintiff's request for summons (CCP 412.10). -/
structure Case where
  /-- P01: the plaintiff has paid all applicable fees. -/
  allApplicableFeesPaid : Bool := false
  /-- P01: number of summons the plaintiff asks the clerk to issue (for any defendant or defendants). -/
  summonsRequested : Nat := 0
  deriving DecidableEq, Repr

/-- Number of summons the clerk may issue to the plaintiff on this request (P01). It is the number requested if all applicable fees are paid, otherwise 0. Does NOT cover service or contents of the summons. -/
/- P01: "After payment of all applicable fees, the plaintiff may have the clerk issue one or more
   summons for any defendant." -/
def summonsIssuable (c : Case) : Nat :=
  if c.allApplicableFeesPaid then c.summonsRequested else 0

/-- Number of copies of issued summons the clerk must give to the requesting plaintiff (P02): one copy of each summons actually issued. The clerk also keeps the same number of originals in the court records. -/
/- P02: "The clerk shall keep each original summons in the court records and provide a copy of each
   summons issued to the plaintiff who requested issuance of the summons." -/
def copiesToPlaintiff (c : Case) : Nat :=
  summonsIssuable c

#guard summonsIssuable { allApplicableFeesPaid := true, summonsRequested := 3 } = 3
#guard summonsIssuable { allApplicableFeesPaid := false, summonsRequested := 3 } = 0
#guard summonsIssuable { allApplicableFeesPaid := true, summonsRequested := 0 } = 0
#guard summonsIssuable { allApplicableFeesPaid := true, summonsRequested := 1 } = 1
#guard copiesToPlaintiff { allApplicableFeesPaid := true, summonsRequested := 3 } = 3
#guard copiesToPlaintiff { allApplicableFeesPaid := false, summonsRequested := 3 } = 0
#guard copiesToPlaintiff { allApplicableFeesPaid := true, summonsRequested := 1 } = 1
#guard copiesToPlaintiff { allApplicableFeesPaid := true, summonsRequested := 0 } = 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- fees paid, one summons (P01): after payment, clerk may issue one
#guard (summonsIssuable {allApplicableFeesPaid := true, summonsRequested := 1} == 1)

-- fees paid, three summons (P01): one or more summons
#guard (summonsIssuable {allApplicableFeesPaid := true, summonsRequested := 3} == 3)

-- fees paid, zero requested (P01): nothing requested
#guard (summonsIssuable {allApplicableFeesPaid := true, summonsRequested := 0} == 0)

-- fees unpaid, one requested (P01): issuance only after payment of all fees
#guard (summonsIssuable {allApplicableFeesPaid := false, summonsRequested := 1} == 0)

-- fees unpaid, five requested (P01): issuance only after payment
#guard (summonsIssuable {allApplicableFeesPaid := false, summonsRequested := 5} == 0)

-- fees paid, ten summons (P01): one or more, any number of defendants
#guard (summonsIssuable {allApplicableFeesPaid := true, summonsRequested := 10} == 10)

-- copies: one issued (P02): copy of each summons issued
#guard (copiesToPlaintiff {allApplicableFeesPaid := true, summonsRequested := 1} == 1)

-- copies: three issued (P02): copy of each summons issued
#guard (copiesToPlaintiff {allApplicableFeesPaid := true, summonsRequested := 3} == 3)

-- copies: fees unpaid (P01 P02): none issued, so no copies
#guard (copiesToPlaintiff {allApplicableFeesPaid := false, summonsRequested := 2} == 0)

-- copies: none requested (P02): none issued
#guard (copiesToPlaintiff {allApplicableFeesPaid := true, summonsRequested := 0} == 0)

-- copies: seven issued (P02): copy of each
#guard (copiesToPlaintiff {allApplicableFeesPaid := true, summonsRequested := 7} == 7)

-- copies equal issued (P01 P02): one copy per summons issued
#guard (copiesToPlaintiff {allApplicableFeesPaid := true, summonsRequested := 4} == summonsIssuable {allApplicableFeesPaid := true, summonsRequested := 4})

end CaliforniaLaw.CCP.S412_10
