/-!
# Labor Code § 1177

Status: **passed**

## The law

Stats. 1998, Ch. 150, Sec. 2 (AB 1307, 1997-98 session). In force from 1999-01-01.

**P01** (a) The commission may make and enforce rules of practice and procedure and shall not be bound by the rules of evidence.

**P02** Each order of the commission shall be concurred in by a majority of the commissioners.

**P03** (b) The commission shall prepare a statement as to the basis upon which an adopted or amended order is predicated.

**P04** The statement shall be concurred in by a majority of the commissioners.

**P05** The commission shall publish a copy of the statement with the order in the California Regulatory Notice Register.

**P06** The commission also shall provide a copy of the statement to any interested party upon request.
-/

/-!
## Choices made where the text is open

- "A majority of the commissioners": all seats, or only those in office or present? I used the total number of commissioners given in the case.
- The text gives no deadline for preparing, publishing or providing the statement ("upon request"); I only check that it happened.
- P01 (rule-making power, not bound by rules of evidence) is not modelled as the header has no facts for it.
- A commission with zero commissioners, or concurrence counts above the total: not addressed.
-/

/-!
## Points a checker marked as unclear or missing

- 'majority of the commissioners' read as more than half of all commissioners, not of those present; fair reading.
- P01 (power to make rules; not bound by rules of evidence) is not modeled; it decides no yes/no outcome in these functions.
-/

namespace CaliforniaLaw.LAB.S1177

/-- Facts about one order of the commission and its basis statement (LAB 1177). -/
structure Case where
  /-- Total number of commissioners (P02). -/
  totalCommissioners : Nat := 0
  /-- Number of commissioners who concurred in the order (P02). -/
  orderConcurrences : Nat := 0
  /-- Number of commissioners who concurred in the basis statement (P04). -/
  statementConcurrences : Nat := 0
  /-- The order is an adopted or amended order, so a basis statement is required (P03). -/
  isAdoptedOrAmendedOrder : Bool := true
  /-- A basis statement was prepared (P03). -/
  statementPrepared : Bool := false
  /-- A copy of the statement was published with the order in the California Regulatory Notice Register (P05). -/
  statementPublishedWithOrder : Bool := false
  /-- An interested party requested a copy of the statement (P06). -/
  copyRequested : Bool := false
  /-- A copy of the statement was provided to the requesting party (P06). -/
  copyProvided : Bool := false
  deriving DecidableEq, Repr

/-- True iff the order has been concurred in by a majority (more than half) of all commissioners (P02). Does not cover the statement. -/
-- "Each order of the commission shall be concurred in by a majority of the commissioners."
-- Reading: majority of all commissioners (not just those present).
def orderConcurrenceMet (c : Case) : Bool :=
  decide (c.totalCommissioners < 2 * c.orderConcurrences)

-- P04: "The statement shall be concurred in by a majority of the commissioners."
def statementConcurrenceMet (c : Case) : Bool :=
  decide (c.totalCommissioners < 2 * c.statementConcurrences)

/-- True iff all statement duties are met for an adopted or amended order: statement prepared, concurred in by a majority of commissioners, published with the order, and provided on request if requested (P03-P06). True if the order is not an adopted or amended order. Does not cover the order's own validity. -/
-- P03: "The commission shall prepare a statement as to the basis upon which an adopted or amended
-- order is predicated." P05: "shall publish a copy of the statement with the order in the
-- California Regulatory Notice Register." P06: "shall provide a copy of the statement to any
-- interested party upon request."
def statementDutiesMet (c : Case) : Bool :=
  !c.isAdoptedOrAmendedOrder
    || (c.statementPrepared && statementConcurrenceMet c && c.statementPublishedWithOrder
        && (!c.copyRequested || c.copyProvided))

#guard orderConcurrenceMet { totalCommissioners := 5, orderConcurrences := 3 } = true
#guard orderConcurrenceMet { totalCommissioners := 5, orderConcurrences := 2 } = false
#guard orderConcurrenceMet { totalCommissioners := 4, orderConcurrences := 2 } = false
#guard orderConcurrenceMet { totalCommissioners := 4, orderConcurrences := 3 } = true
#guard orderConcurrenceMet {} = false
#guard statementDutiesMet { isAdoptedOrAmendedOrder := false } = true
#guard statementDutiesMet { totalCommissioners := 5, statementConcurrences := 3, statementPrepared := true, statementPublishedWithOrder := true } = true
#guard statementDutiesMet { totalCommissioners := 5, statementConcurrences := 2, statementPrepared := true, statementPublishedWithOrder := true } = false
#guard statementDutiesMet { totalCommissioners := 5, statementConcurrences := 3, statementPrepared := false, statementPublishedWithOrder := true } = false
#guard statementDutiesMet { totalCommissioners := 5, statementConcurrences := 3, statementPrepared := true, statementPublishedWithOrder := false } = false
#guard statementDutiesMet { totalCommissioners := 5, statementConcurrences := 3, statementPrepared := true, statementPublishedWithOrder := true, copyRequested := true, copyProvided := false } = false
#guard statementDutiesMet { totalCommissioners := 5, statementConcurrences := 3, statementPrepared := true, statementPublishedWithOrder := true, copyRequested := true, copyProvided := true } = true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- order 3 of 5 (P02): more than half
#guard (orderConcurrenceMet {totalCommissioners := 5, orderConcurrences := 3} == true)

-- order 2 of 5 (P02): not a majority
#guard (orderConcurrenceMet {totalCommissioners := 5, orderConcurrences := 2} == false)

-- order 2 of 4 (P02): exactly half is not a majority
#guard (orderConcurrenceMet {totalCommissioners := 4, orderConcurrences := 2} == false)

-- order 3 of 4 (P02): more than half
#guard (orderConcurrenceMet {totalCommissioners := 4, orderConcurrences := 3} == true)

-- order 4 of 7 (P02): more than half
#guard (orderConcurrenceMet {totalCommissioners := 7, orderConcurrences := 4} == true)

-- order 3 of 7 (P02): less than half
#guard (orderConcurrenceMet {totalCommissioners := 7, orderConcurrences := 3} == false)

-- order unanimous 5 of 5 (P02): all concur
#guard (orderConcurrenceMet {totalCommissioners := 5, orderConcurrences := 5} == true)

-- not adopted or amended order (P03): no statement required
#guard (statementDutiesMet {totalCommissioners := 5, isAdoptedOrAmendedOrder := false} == true)

-- all duties met, no request (P03 P04 P05 P06): prepared, majority, published; no request
#guard (statementDutiesMet {totalCommissioners := 5, statementConcurrences := 3, statementPrepared := true, statementPublishedWithOrder := true} == true)

-- statement 2 of 5 (P04): statement lacks majority
#guard (statementDutiesMet {totalCommissioners := 5, statementConcurrences := 2, statementPrepared := true, statementPublishedWithOrder := true} == false)

-- statement 2 of 4 (P04): half is not a majority
#guard (statementDutiesMet {totalCommissioners := 4, statementConcurrences := 2, statementPrepared := true, statementPublishedWithOrder := true} == false)

-- statement 3 of 4 (P04): majority
#guard (statementDutiesMet {totalCommissioners := 4, statementConcurrences := 3, statementPrepared := true, statementPublishedWithOrder := true} == true)

-- statement not prepared (P03): must prepare statement
#guard (statementDutiesMet {totalCommissioners := 5, statementConcurrences := 3, statementPrepared := false, statementPublishedWithOrder := true} == false)

-- not published (P05): must publish with order
#guard (statementDutiesMet {totalCommissioners := 5, statementConcurrences := 3, statementPrepared := true, statementPublishedWithOrder := false} == false)

-- requested, not provided (P06): must provide on request
#guard (statementDutiesMet {totalCommissioners := 5, statementConcurrences := 3, statementPrepared := true, statementPublishedWithOrder := true, copyRequested := true, copyProvided := false} == false)

-- requested and provided (P06): all duties met
#guard (statementDutiesMet {totalCommissioners := 5, statementConcurrences := 3, statementPrepared := true, statementPublishedWithOrder := true, copyRequested := true, copyProvided := true} == true)

-- order majority does not satisfy statement (P02 P04): statement needs its own majority
#guard (statementDutiesMet {totalCommissioners := 5, orderConcurrences := 5, statementConcurrences := 2, statementPrepared := true, statementPublishedWithOrder := true} == false)

end CaliforniaLaw.LAB.S1177
