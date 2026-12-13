/-!
# Civil Code § 1941.9

Status: **passed**

## The law

Stats. 2025, Ch. 547, Sec. 3 (SB 610, 2025-26 session). In force from 2026-01-01.

**P01** (a) (1) When the hiring of residential real property is terminated pursuant to paragraph (2) of Section 1932 or paragraph (4) of Section 1933, the landlord shall return to the tenant any advance rental payments made by the tenant that cover any period after the date of the termination.

**P02** (2) Any payment from the landlord to the tenant required pursuant to paragraph (1) shall be made within 21 days of the date of the termination and shall be sent to the address provided by the tenant.

**P03** If the hirer does not provide an address, mailings pursuant to this subdivision shall be sent to the address of the unit that was the subject of the terminated
hiring.

**P04** (3) For purposes of this subdivision, the date of the termination shall be either of the following, as applicable:

**P05** (A) The date that the tenant informs the landlord or the landlord’s agent of the tenant’s intent to terminate the hiring pursuant to paragraph (2) of Section 1932.

**P06** (B) The date that the residential real property was destroyed, if the termination happened pursuant to paragraph (4) of Section 1933.

**P07** (b) During any period during which a tenant in residential real property is unable to occupy their rental unit due to a mandatory evacuation order pursuant to a disaster, as defined in Section
1941.8, the tenant’s obligation to pay rent shall be discharged for the period during which the tenant must be evacuated.

**P08** If the tenant already paid rent for the period of an evacuation, the landlord shall return the rent within 10 calendar days after the evacuation order is lifted or the tenant may deduct the amount from the next month’s rent.
-/

/-!
## Choices made where the text is open

- P08: the landlord returns the rent "or the tenant may deduct" it from the next month's rent. Who chooses is not said; the rule gives one amount for either route.
- P08: the 10-calendar-day deadline runs from the lifting of the order; no fact for that date, so it is not computed.
- P02: "within 21 days of the date of the termination" is taken as 21 days, counted from the date of termination (P04-P06), with no extra day rules.
- P07: "period during which the tenant must be evacuated" is taken as the header's evacuation period; the rule discharges the whole of that period's rent.
- P08 refund is the rent already paid; it is not capped at the evacuation-period rent. Confirm whether it should be.
- Header may be missing a fact: the address the tenant gave (P02-P03) and the dates of termination, payment and lifting of the order.
- Whether "advance rental payments" for P01 can also include deposits or other charges is not said.
- terminationRefundDeadlineDays for a qualifying termination with zero advance rent: whether a "payment required" exists and the deadline is 21 or 0 is not clear.
- evacuationRentPaidCents greater than rentForEvacuationPeriodCents: whether the refund caps at the period's rent is not stated.
-/

/-!
## Points a checker marked as unclear or missing

- the 10-day return deadline and the tenant's choice between return and deduction are not modelled as outputs. The amount is correct either way.
- the delivery address (P02, P03) has no fields or output.
- the residential-property requirement is assumed by the structure and not tested.
-/

namespace CaliforniaLaw.CIV.S1941_9

/-- How a hiring of residential real property ended (P01). -/
inductive TerminationKind where
  /-- Not terminated under either provision. -/
  | none
  /-- Terminated under paragraph (2) of Section 1932 (tenant informs landlord of intent to terminate) (P05). -/
  | tenantNotice
  /-- Terminated under paragraph (4) of Section 1933 (property destroyed) (P06). -/
  | destroyed
  deriving DecidableEq, Repr

/-- Facts about one residential tenancy (CIV 1941.9). -/
structure Case where
  /-- How the hiring was terminated (P01). -/
  termination : TerminationKind := TerminationKind.none
  /-- Cents of advance rent paid by the tenant that cover any period after the date of termination (P01). The date of termination is the date of tenant notice or the date of destruction (P04-P06). -/
  advanceRentAfterTerminationCents : Nat := 0
  /-- The tenant is unable to occupy the unit due to a mandatory evacuation order pursuant to a disaster as defined in Section 1941.8 (P07). Single yes/no; defined elsewhere. -/
  mandatoryEvacuation : Bool := false
  /-- Cents of rent attributable to the evacuation period (P07). -/
  rentForEvacuationPeriodCents : Nat := 0
  /-- Cents of that evacuation-period rent the tenant already paid (P08). -/
  evacuationRentPaidCents : Nat := 0
  deriving DecidableEq, Repr

/-- Cents of advance rent the landlord must return to the tenant upon termination (P01). 0 if no qualifying termination. Does NOT cover evacuation refunds. -/
-- "(1) When the hiring of residential real property is terminated pursuant to paragraph (2) of
-- Section 1932 or paragraph (4) of Section 1933, the landlord shall return to the tenant any
-- advance rental payments made by the tenant that cover any period after the date of the
-- termination."
def terminationRefundCents (c : Case) : Nat :=
  match c.termination with
  | TerminationKind.none => 0
  | TerminationKind.tenantNotice => c.advanceRentAfterTerminationCents
  | TerminationKind.destroyed => c.advanceRentAfterTerminationCents

/-- Days after the date of termination within which the termination refund must be paid (P02): 21 if a qualifying termination happened, else 0. -/
-- "Any payment from the landlord to the tenant required pursuant to paragraph (1) shall be made
-- within 21 days of the date of the termination ..."
def terminationRefundDeadlineDays (c : Case) : Nat :=
  match c.termination with
  | TerminationKind.none => 0
  | TerminationKind.tenantNotice => 21
  | TerminationKind.destroyed => 21

/-- Cents of rent for the evacuation period that the tenant still owes (P07): 0 if under a mandatory evacuation (discharged), otherwise the rent for that period. Does NOT cover refunds of rent already paid. -/
-- "the tenant's obligation to pay rent shall be discharged for the period during which the
-- tenant must be evacuated."
def evacuationRentOwedCents (c : Case) : Nat :=
  if c.mandatoryEvacuation then 0 else c.rentForEvacuationPeriodCents

/-- Cents of already-paid evacuation-period rent the landlord must return, or that the tenant may deduct from next month's rent (P08). 0 if no mandatory evacuation. The return is due within 10 calendar days after the order is lifted. -/
-- "If the tenant already paid rent for the period of an evacuation, the landlord shall return
-- the rent within 10 calendar days after the evacuation order is lifted or the tenant may
-- deduct the amount from the next month's rent."
-- The amount is the rent already paid for the period; return versus deduction is a choice not
-- modelled here.
def evacuationRefundCents (c : Case) : Nat :=
  if c.mandatoryEvacuation then c.evacuationRentPaidCents else 0

#guard terminationRefundCents { termination := TerminationKind.tenantNotice, advanceRentAfterTerminationCents := 50000 } = 50000
#guard terminationRefundCents { termination := TerminationKind.destroyed, advanceRentAfterTerminationCents := 1 } = 1
#guard terminationRefundCents { advanceRentAfterTerminationCents := 50000 } = 0
#guard terminationRefundCents { termination := TerminationKind.tenantNotice } = 0
#guard terminationRefundDeadlineDays { termination := TerminationKind.tenantNotice } = 21
#guard terminationRefundDeadlineDays { termination := TerminationKind.destroyed } = 21
#guard terminationRefundDeadlineDays {} = 0
#guard evacuationRentOwedCents { mandatoryEvacuation := true, rentForEvacuationPeriodCents := 30000 } = 0
#guard evacuationRentOwedCents { rentForEvacuationPeriodCents := 30000 } = 30000
#guard evacuationRentOwedCents { mandatoryEvacuation := true } = 0
#guard evacuationRefundCents { mandatoryEvacuation := true, rentForEvacuationPeriodCents := 30000, evacuationRentPaidCents := 30000 } = 30000
#guard evacuationRefundCents { mandatoryEvacuation := true, rentForEvacuationPeriodCents := 30000, evacuationRentPaidCents := 10000 } = 10000
#guard evacuationRefundCents { evacuationRentPaidCents := 30000 } = 0
#guard evacuationRefundCents { mandatoryEvacuation := true } = 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- tenant notice termination refund (P01 P05): return advance rent after termination date
#guard (terminationRefundCents {termination := TerminationKind.tenantNotice, advanceRentAfterTerminationCents := 150000} == 150000)

-- destroyed termination refund (P01 P06): return advance rent after destruction
#guard (terminationRefundCents {termination := TerminationKind.destroyed, advanceRentAfterTerminationCents := 80000} == 80000)

-- no qualifying termination refund (P01): only terminations under 1932(2) or 1933(4)
#guard (terminationRefundCents {termination := TerminationKind.none, advanceRentAfterTerminationCents := 80000} == 0)

-- tenant notice, no advance rent (P01): nothing to return
#guard (terminationRefundCents {termination := TerminationKind.tenantNotice} == 0)

-- tenant notice deadline (P02): within 21 days
#guard (terminationRefundDeadlineDays {termination := TerminationKind.tenantNotice, advanceRentAfterTerminationCents := 1000} == 21)

-- destroyed deadline (P02): within 21 days
#guard (terminationRefundDeadlineDays {termination := TerminationKind.destroyed, advanceRentAfterTerminationCents := 1000} == 21)

-- no termination deadline (P02): no qualifying termination
#guard (terminationRefundDeadlineDays {} == 0)

-- termination refund ignores evacuation (P01 P07): termination refund is the advance rent after termination
#guard (terminationRefundCents {termination := TerminationKind.destroyed, advanceRentAfterTerminationCents := 5000, mandatoryEvacuation := true, rentForEvacuationPeriodCents := 9000, evacuationRentPaidCents := 9000} == 5000)

-- evacuation rent discharged (P07): obligation to pay rent discharged during evacuation
#guard (evacuationRentOwedCents {mandatoryEvacuation := true, rentForEvacuationPeriodCents := 120000} == 0)

-- no evacuation rent owed (P07): no mandatory evacuation, rent not discharged
#guard (evacuationRentOwedCents {mandatoryEvacuation := false, rentForEvacuationPeriodCents := 120000} == 120000)

-- evacuation, rent already paid, owed (P07 P08): discharged
#guard (evacuationRentOwedCents {mandatoryEvacuation := true, rentForEvacuationPeriodCents := 120000, evacuationRentPaidCents := 120000} == 0)

-- evacuation refund full (P08): landlord returns rent already paid for evacuation period
#guard (evacuationRefundCents {mandatoryEvacuation := true, rentForEvacuationPeriodCents := 120000, evacuationRentPaidCents := 120000} == 120000)

-- evacuation refund partial (P08): returns what was paid
#guard (evacuationRefundCents {mandatoryEvacuation := true, rentForEvacuationPeriodCents := 120000, evacuationRentPaidCents := 40000} == 40000)

-- evacuation nothing paid (P08): nothing paid, nothing to return
#guard (evacuationRefundCents {mandatoryEvacuation := true, rentForEvacuationPeriodCents := 120000} == 0)

-- no evacuation refund (P08): no mandatory evacuation
#guard (evacuationRefundCents {mandatoryEvacuation := false, rentForEvacuationPeriodCents := 120000, evacuationRentPaidCents := 120000} == 0)

-- evacuation refund unaffected by termination (P08): evacuation refund is the paid evacuation-period rent
#guard (evacuationRefundCents {termination := TerminationKind.tenantNotice, advanceRentAfterTerminationCents := 7000, mandatoryEvacuation := true, rentForEvacuationPeriodCents := 3000, evacuationRentPaidCents := 3000} == 3000)

-- termination none with evacuation (P01 P07): no qualifying termination
#guard (terminationRefundCents {mandatoryEvacuation := true, rentForEvacuationPeriodCents := 3000, evacuationRentPaidCents := 3000, advanceRentAfterTerminationCents := 3000} == 0)

end CaliforniaLaw.CIV.S1941_9
