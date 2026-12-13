/-!
# Vehicle Code § 23304

Status: **passed**

## The law

Stats. 2022, Ch. 969, Sec. 4 (AB 2594, 2021-22 session). In force from 2024-07-01.

**P01** (a) With respect to a toll bridge, an issuing agency that permits pay-by-plate toll payment as described in subdivision (e) of Section 23302 or that permits payment by a transponder or other electronic toll payment device shall send an invoice by mail for any unpaid toll to the registered vehicle owner.

**P02** The invoice shall include a notice to the registered owner that, unless the registered owner pays the toll by the due date shown on the invoice, a toll evasion penalty will be assessed.

**P03** The invoice due date shall not be less than 30 days from the invoice date.

**P04** (b) If a toll invoice is not paid by the due date shown on the invoice, the nonpayment shall be deemed an evasion of tolls and the issuing agency, or processing agency as the case may be,
shall mail a notice of toll evasion violation to the registered owner pursuant to subdivision (a) of Section 40254.

**P05** (c) This section shall become operative on July 1, 2024.
-/

/-!
## Choices made where the text is open

- If an invoice shows a due date less than 30 days after the invoice date, is nonpayment still deemed evasion? I applied P04 literally (yes), since it only mentions the due date shown; a person may want to decide otherwise.
- The header has no date or toll-bridge fact, so the July 1, 2024 operative date (P05) and the "toll bridge" limit in P01 are not checked; callers must supply only qualifying cases.
- The header has no field for whether an invoice was actually mailed; I assume it was. If the agency never sent the invoice, the text does not say whether evasion can be deemed.
- The invoice notice content (P02) and the mailing of the notice of violation under Section 40254 (P04) are not modelled.
- What happens when the invoice's due date is set less than 30 days after the invoice date (which breaks P03): is nonpayment by that date still evasion?
-/

/-!
## Points a checker marked as unclear or missing

- an invoice with a due date under 30 days (violating P03) still leads to evasion under the code. The text does not say whether a defective invoice prevents P04.
- P01 limits the section to toll bridges, but Case has no toll-bridge field. For a non-bridge toll facility, evasionDeemed would still return 1.
- P05 makes the section operative from 2024-07-01, but Case uses abstract day numbers with no calendar date. Pre-operative events cannot be excluded.
-/

namespace CaliforniaLaw.VEH.S23304

/-- Facts about a toll bridge invoice (VEH 23304, operative July 1, 2024). Days are day numbers on one shared calendar count. -/
structure Case where
  /-- P01: the issuing agency permits pay-by-plate payment or payment by transponder/electronic device. -/
  agencyPermitsPayByPlateOrTransponder : Bool := true
  /-- P01: a toll was left unpaid. -/
  tollUnpaid : Bool := true
  /-- P01: day the invoice was dated/mailed to the registered owner. -/
  invoiceDay : Nat := 0
  /-- P03: due date shown on the invoice. -/
  dueDay : Nat := 0
  /-- P04: day the toll was paid, if ever. -/
  paidDay : Option Nat := none
  /-- P04: the day being evaluated (today). -/
  currentDay : Nat := 0
  deriving DecidableEq, Repr

/-- P03: the earliest permitted invoice due day (30 days after invoiceDay). -/
/- P03: "The invoice due date shall not be less than 30 days from the invoice date." -/
def earliestDueDay (c : Case) : Nat :=
  c.invoiceDay + 30

/-- P04: whether nonpayment is deemed toll evasion on currentDay, so the agency must mail a notice of toll evasion violation: 1 = yes (an invoice was required, the toll is unpaid past dueDay, with no payment on or before dueDay), 0 = no. Does NOT cover the penalty amount. -/
/- P01: "an issuing agency that permits pay-by-plate toll payment ... or that permits payment by a transponder ... shall send an invoice by mail for any unpaid toll to the registered vehicle owner."
   P04: "If a toll invoice is not paid by the due date shown on the invoice, the nonpayment shall be deemed an evasion of tolls ..."
   Paying on the due day is in time; evasion starts the day after. A due date shorter than 30 days does not stop the deeming (literal reading; see questions). -/
def evasionDeemed (c : Case) : Nat :=
  let paidInTime :=
    match c.paidDay with
    | none => false
    | some d => decide (d ≤ c.dueDay)
  if c.agencyPermitsPayByPlateOrTransponder && c.tollUnpaid && decide (c.currentDay > c.dueDay) && !paidInTime then 1 else 0

#guard earliestDueDay { invoiceDay := 10 } = 40
#guard earliestDueDay {} = 30
#guard evasionDeemed { dueDay := 40, currentDay := 41 } = 1
#guard evasionDeemed { dueDay := 40, currentDay := 40 } = 0
#guard evasionDeemed { dueDay := 40, currentDay := 39 } = 0
#guard evasionDeemed { dueDay := 40, currentDay := 50, paidDay := some 40 } = 0
#guard evasionDeemed { dueDay := 40, currentDay := 50, paidDay := some 41 } = 1
#guard evasionDeemed { dueDay := 40, currentDay := 50, paidDay := some 10 } = 0
#guard evasionDeemed { dueDay := 40, currentDay := 50, agencyPermitsPayByPlateOrTransponder := false } = 0
#guard evasionDeemed { dueDay := 40, currentDay := 50, tollUnpaid := false } = 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- earliest due from day 0 (P03): not less than 30 days
#guard (earliestDueDay {invoiceDay := 0} == 30)

-- earliest due from day 100 (P03): 100+30
#guard (earliestDueDay {invoiceDay := 100} == 130)

-- on due day, unpaid (P04): can still pay by the due date
#guard (evasionDeemed {invoiceDay := 0, dueDay := 30, currentDay := 30} == 0)

-- day after due, unpaid (P04): not paid by the due date
#guard (evasionDeemed {invoiceDay := 0, dueDay := 30, currentDay := 31} == 1)

-- before due (P04): not due yet
#guard (evasionDeemed {invoiceDay := 0, dueDay := 30, currentDay := 29} == 0)

-- paid on due day (P04): paid by the due date
#guard (evasionDeemed {invoiceDay := 0, dueDay := 30, paidDay := some 30, currentDay := 40} == 0)

-- paid day after due (P04): not paid by the due date
#guard (evasionDeemed {invoiceDay := 0, dueDay := 30, paidDay := some 31, currentDay := 40} == 1)

-- paid early (P04): paid before the due date
#guard (evasionDeemed {invoiceDay := 0, dueDay := 30, paidDay := some 29, currentDay := 40} == 0)

-- toll not unpaid (P01 P04): no unpaid toll, so no invoice
#guard (evasionDeemed {tollUnpaid := false, invoiceDay := 0, dueDay := 30, currentDay := 40} == 0)

-- agency without pay-by-plate or transponder (P01): the section doesn't apply
#guard (evasionDeemed {agencyPermitsPayByPlateOrTransponder := false, invoiceDay := 0, dueDay := 30, currentDay := 40} == 0)

-- later due date (P03 P04): past the due date shown
#guard (evasionDeemed {invoiceDay := 0, dueDay := 45, currentDay := 46} == 1)

-- later due date, not yet passed (P04): before the due date shown
#guard (evasionDeemed {invoiceDay := 0, dueDay := 45, currentDay := 40} == 0)

-- paid day after due, checked on that day (P04): not paid by the due date
#guard (evasionDeemed {invoiceDay := 0, dueDay := 30, paidDay := some 31, currentDay := 31} == 1)

end CaliforniaLaw.VEH.S23304
