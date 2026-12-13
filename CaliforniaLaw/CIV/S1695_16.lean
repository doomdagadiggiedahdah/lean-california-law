/-!
# Civil Code § 1695.16

Status: **passed**

## The law

Stats. 1990, Ch. 1537, Sec. 2 (SB 2641, 1989-90 session). In force from 1991-01-01.

**P01** (a) Any provision of a contract which attempts or purports to limit the liability of the equity purchaser under Section 1695.15 shall be void and shall at the option of the equity seller render the equity purchase contract void.

**P02** The equity purchaser shall be liable to the equity seller for all damages proximately caused by that provision.

**P03** Any provision in a contract which attempts or purports to require arbitration of any dispute arising under this chapter shall be void at the option of the equity seller only upon grounds as exist for the revocation of any contract.

**P04** (b) This section shall apply to any contract entered into on or after January 1, 1991.
-/

/-!
## Choices made where the text is open

- Which "grounds for revocation" count for the arbitration clause: grounds to revoke the whole contract, or any ordinary contract ground against the clause itself? I use the single yes/no fact in the header.
- The text says the arbitration clause is "void at the option of the equity seller only upon grounds as exist for the revocation of any contract"; I read this as requiring such grounds before the seller's option exists.
- The purchaser's liability for damages caused by a limiting provision (P02) is not modelled; no amount is in the header.
- Whether the 1991 date applies to the arbitration sentence as well as the liability sentence: I applied it to both, since (b) says "this section".
- Whether a liability-limiting provision makes the contract voidable as a "ground for revocation" that would in turn let the seller void the arbitration clause (both clauses present, groundsForRevocation false).
-/

/-!
## Points a checker marked as unclear or missing

- P01 makes the limiting provision itself void automatically, and P02 makes the purchaser liable for all damages proximately caused by it. Neither consequence is modeled. Only the seller's option to void the contract and the arbitration option are computed.
- the Date type allows invalid dates such as month 0 or day 0. The date test is correct for valid dates, including the 1990-12-31 and 1991-01-01 boundary.
-/

namespace CaliforniaLaw.CIV.S1695_16

/-- A calendar date. -/
structure Date where
  year : Nat := 2000
  month : Nat := 1
  day : Nat := 1
  deriving DecidableEq, Repr

structure Case where
  /-- Date the contract was entered into (P04). -/
  contractDate : Date := {}
  /-- True if the contract has a provision that attempts or purports to limit the equity purchaser's liability under Section 1695.15 (P01). -/
  hasLiabilityLimit : Bool := false
  /-- True if the contract has a provision that attempts or purports to require arbitration of a dispute arising under this chapter (P03). -/
  hasArbitrationClause : Bool := false
  /-- True if grounds exist for revocation of the contract (P03). -/
  groundsForRevocation : Bool := false
  deriving DecidableEq, Repr

/-- True if the equity seller has the option to void the whole equity purchase contract (P01, P04). Zero effect if the contract predates 1991-01-01. -/
/- "(a) Any provision of a contract which attempts or purports to limit the liability of the
   equity purchaser under Section 1695.15 shall be void and shall at the option of the equity
   seller render the equity purchase contract void." "(b) This section shall apply to any
   contract entered into on or after January 1, 1991."
   Date test: on or after 1991-01-01 (compared year, then month, then day). -/
def sellerMayVoidContract (c : Case) : Bool :=
  let d := c.contractDate
  let onOrAfter : Bool :=
    decide (d.year > 1991) || (d.year == 1991 && (decide (d.month > 1) || (d.month == 1 && decide (d.day ≥ 1))))
  onOrAfter && c.hasLiabilityLimit

/-- True if the arbitration provision is void at the equity seller's option (P03-P04); requires grounds for revocation. -/
/- "Any provision in a contract which attempts or purports to require arbitration of any dispute
   arising under this chapter shall be void at the option of the equity seller only upon grounds
   as exist for the revocation of any contract." Read: needs an arbitration clause, and grounds
   for revocation; and the contract is on or after 1991-01-01 (subdivision (b)). -/
def arbitrationVoidAtSellerOption (c : Case) : Bool :=
  let d := c.contractDate
  let onOrAfter : Bool :=
    decide (d.year > 1991) || (d.year == 1991 && (decide (d.month > 1) || (d.month == 1 && decide (d.day ≥ 1))))
  onOrAfter && c.hasArbitrationClause && c.groundsForRevocation

#guard sellerMayVoidContract ({ contractDate := { year := 1991, month := 1, day := 1 }, hasLiabilityLimit := true } : Case) == true
#guard sellerMayVoidContract ({ contractDate := { year := 1990, month := 12, day := 31 }, hasLiabilityLimit := true } : Case) == false
#guard sellerMayVoidContract ({ contractDate := { year := 1991, month := 1, day := 2 }, hasLiabilityLimit := true } : Case) == true
#guard sellerMayVoidContract ({ contractDate := { year := 1991, month := 2, day := 1 }, hasLiabilityLimit := true } : Case) == true
#guard sellerMayVoidContract ({ contractDate := { year := 2020, month := 6, day := 15 }, hasLiabilityLimit := true } : Case) == true
#guard sellerMayVoidContract ({ contractDate := { year := 2020, month := 6, day := 15 }, hasLiabilityLimit := false } : Case) == false
#guard sellerMayVoidContract ({ contractDate := { year := 1985, month := 6, day := 15 }, hasLiabilityLimit := true } : Case) == false
#guard arbitrationVoidAtSellerOption ({ contractDate := { year := 1991, month := 1, day := 1 }, hasArbitrationClause := true, groundsForRevocation := true } : Case) == true
#guard arbitrationVoidAtSellerOption ({ contractDate := { year := 1991, month := 1, day := 1 }, hasArbitrationClause := true, groundsForRevocation := false } : Case) == false
#guard arbitrationVoidAtSellerOption ({ contractDate := { year := 1990, month := 12, day := 31 }, hasArbitrationClause := true, groundsForRevocation := true } : Case) == false
#guard arbitrationVoidAtSellerOption ({ contractDate := { year := 2000, month := 1, day := 1 }, hasArbitrationClause := false, groundsForRevocation := true } : Case) == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- liability limit, on 1991-01-01 (P01 P04): on or after January 1, 1991
#guard (sellerMayVoidContract {contractDate := {year := 1991, month := 1, day := 1}, hasLiabilityLimit := true} == true)

-- liability limit, 1990-12-31 (P04): before effective date
#guard (sellerMayVoidContract {contractDate := {year := 1990, month := 12, day := 31}, hasLiabilityLimit := true} == false)

-- liability limit, 1991-01-02 (P01 P04): after effective date
#guard (sellerMayVoidContract {contractDate := {year := 1991, month := 1, day := 2}, hasLiabilityLimit := true} == true)

-- liability limit, 2005 (P01): seller option to void whole contract
#guard (sellerMayVoidContract {contractDate := {year := 2005, month := 6, day := 15}, hasLiabilityLimit := true} == true)

-- no liability limit (P01): no provision
#guard (sellerMayVoidContract {contractDate := {year := 2005, month := 6, day := 15}} == false)

-- arbitration clause alone does not void contract (P01 P03): P03 voids only the clause
#guard (sellerMayVoidContract {contractDate := {year := 2005, month := 6, day := 15}, hasArbitrationClause := true, groundsForRevocation := true} == false)

-- liability limit, 1990 mid-year (P04): before 1991
#guard (sellerMayVoidContract {contractDate := {year := 1990, month := 6, day := 1}, hasLiabilityLimit := true} == false)

-- arbitration, grounds, 2005 (P03): void at seller option on revocation grounds
#guard (arbitrationVoidAtSellerOption {contractDate := {year := 2005, month := 6, day := 15}, hasArbitrationClause := true, groundsForRevocation := true} == true)

-- arbitration, no grounds (P03): only upon grounds for revocation
#guard (arbitrationVoidAtSellerOption {contractDate := {year := 2005, month := 6, day := 15}, hasArbitrationClause := true, groundsForRevocation := false} == false)

-- no arbitration clause (P03): no clause
#guard (arbitrationVoidAtSellerOption {contractDate := {year := 2005, month := 6, day := 15}, groundsForRevocation := true} == false)

-- arbitration, 1990-12-31 (P03 P04): before effective date
#guard (arbitrationVoidAtSellerOption {contractDate := {year := 1990, month := 12, day := 31}, hasArbitrationClause := true, groundsForRevocation := true} == false)

-- arbitration, 1991-01-01 (P03 P04): on effective date
#guard (arbitrationVoidAtSellerOption {contractDate := {year := 1991, month := 1, day := 1}, hasArbitrationClause := true, groundsForRevocation := true} == true)

-- arbitration with liability limit, no grounds (P01 P03): liability limit does not supply revocation grounds for P03
#guard (arbitrationVoidAtSellerOption {contractDate := {year := 2005, month := 6, day := 15}, hasArbitrationClause := true, hasLiabilityLimit := true} == false)

-- both clauses: contract voidable (P01): liability limit present
#guard (sellerMayVoidContract {contractDate := {year := 2005, month := 6, day := 15}, hasArbitrationClause := true, hasLiabilityLimit := true} == true)

end CaliforniaLaw.CIV.S1695_16
