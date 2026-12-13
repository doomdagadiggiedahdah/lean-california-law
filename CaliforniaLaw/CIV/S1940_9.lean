/-!
# Civil Code § 1940.9

Status: **passed**

## The law

Stats. 1989, Ch. 861, Sec. 1 (SB 696, 1989-90 session). In force from 1990-01-01.

**P01** (a) If the landlord does not provide separate gas and electric meters for each tenant’s dwelling unit so that each tenant’s meter measures only the electric or gas service to that tenant’s dwelling unit and the landlord or his or her agent has knowledge that gas or electric service provided through a tenant’s meter serves an area outside the tenant’s dwelling unit, the landlord, prior to the inception of the tenancy or upon discovery, shall explicitly disclose that condition to the tenant and shall do either of the following:

**P02** (1) Execute a mutual written agreement with the tenant for payment by the tenant of the cost of the gas or electric service provided through the tenant’s meter to serve areas outside the tenant’s dwelling unit.

**P03** (2) Make other arrangements, as are mutually agreed in writing, for payment for the gas or electric service provided through the tenant’s meter to serve areas outside the tenant’s dwelling unit.

**P04** These arrangements may include, but are not limited to, the landlord becoming the customer of record for the tenant’s meter, or the landlord separately metering and becoming the customer of record for the area outside the tenant’s dwelling unit.

**P05** (b) If a landlord fails to comply with subdivision (a), the aggrieved tenant may bring an action in a court of competent jurisdiction.

**P06** The remedies the court may order shall include, but are not limited to, the following:

**P07** (1) Requiring the landlord to be made the customer of record with the utility for the tenant’s meter.

**P08** (2) Ordering the landlord to reimburse the tenant for payments made by the tenant to the utility for service to areas outside of the tenant’s dwelling unit.

**P09** Payments to be reimbursed pursuant to this paragraph shall commence from the date the obligation to disclose arose under subdivision (a).

**P10** (c) Nothing in this section limits any remedies available to a landlord or tenant under other provisions of this chapter, the rental agreement, or applicable statutory or common law.
-/

/-!
## Choices made where the text is open

- If the condition was discovered after the tenancy began but no discovery date is given, I used the tenancy start date as the start of reimbursable payments. Should the amount be 0 instead?
- Does the written agreement or arrangement have to be made at the same time as the disclosure (before tenancy or upon discovery)? The text sets no separate deadline, so I required only that it exists.
- Header gap: no field says the written agreement/arrangement was actually executed by both parties; I rely on the flags.
- Reimbursement is modelled as an upper bound ("may order"); the court's discretion and other remedies are left out.
- Landlord knew the condition but did not know before tenancy and no discovery date is given: from which date reimbursement runs.
- Whether "prior to the inception of the tenancy" makes the obligation arise on some date before the tenancy start rather than on the start date itself.
-/

/-!
## Points a checker marked as unclear or missing

- When the condition was discovered after the tenancy began but no discovery date is given, reimbursement counts from tenancy start. This is an assumption about missing data, not about the rule.
- The 'knew before tenancy' and 'discovery date' facts can contradict each other (for example, a discovery date before tenancy start with knewBeforeTenancy = false). The code then uses the discovery date.
- Remedies are non-exhaustive (P06, P10). Only the reimbursement amount and the violation are modeled.
-/

namespace CaliforniaLaw.CIV.S1940_9

/-- A calendar date. -/
structure Date where
  /-- Year. -/
  year : Nat := 0
  /-- Month, 1 to 12. -/
  month : Nat := 1
  /-- Day of month. -/
  day : Nat := 1
  deriving DecidableEq, Repr

/-- A payment the tenant made to the utility. -/
structure Payment where
  /-- Date the tenant paid. -/
  date : Date := {}
  /-- Part of the payment, in cents, that was for gas or electric service to areas outside the tenant's dwelling unit (P08). -/
  outsideAreaCents : Nat := 0
  deriving DecidableEq, Repr

structure Case where
  /-- The landlord provides separate gas and electric meters for the tenant's unit, each measuring only that unit's service (P01). -/
  separateMeters : Bool := true
  /-- The landlord or the landlord's agent knows that service through the tenant's meter serves an area outside the tenant's unit (P01). -/
  landlordKnowsOutsideService : Bool := false
  /-- The landlord knew this before the tenancy began (otherwise it was discovered later) (P01). -/
  knewBeforeTenancy : Bool := false
  /-- Date the tenancy began (P01). -/
  tenancyStart : Date := {}
  /-- Date the landlord discovered the condition, if after the tenancy began (P01). -/
  discoveryDate : Option Date := none
  /-- The landlord explicitly disclosed the condition to the tenant at the required time (before the tenancy began, or upon discovery) (P01). -/
  disclosedExplicitly : Bool := false
  /-- A mutual written agreement exists for the tenant to pay for outside-area service (P02). -/
  mutualWrittenAgreement : Bool := false
  /-- Other arrangements for payment for the outside-area service were mutually agreed in writing, e.g. landlord became customer of record or separately metered (P03, P04). -/
  otherWrittenArrangement : Bool := false
  /-- Payments the tenant made to the utility (P08). -/
  payments : List Payment := []
  deriving DecidableEq, Repr

/-- True if the landlord failed to comply with subdivision (a), so the tenant may bring an action (P01, P05). Does not cover other remedies (P10). -/
-- "(a) If the landlord does not provide separate gas and electric meters ... and the landlord or
-- his or her agent has knowledge that gas or electric service provided through a tenant's meter
-- serves an area outside the tenant's dwelling unit, the landlord ... shall explicitly disclose
-- that condition to the tenant and shall do either of the following: (1) Execute a mutual written
-- agreement ... (2) Make other arrangements, as are mutually agreed in writing ..."
-- "disclose" AND "either (1) or (2)": violated if no disclosure, or neither arrangement.
def landlordViolated (c : Case) : Bool :=
  !c.separateMeters && c.landlordKnowsOutsideService
    && !(c.disclosedExplicitly && (c.mutualWrittenAgreement || c.otherWrittenArrangement))

/-- Helper: first date is on or after the second. -/
-- Used for "Payments to be reimbursed ... shall commence from the date the obligation to
-- disclose arose" (P09); the start date itself is included.
def dateGe (a b : Date) : Bool :=
  a.year > b.year
    || (a.year == b.year && (a.month > b.month || (a.month == b.month && a.day ≥ b.day)))

/-- The most, in cents, a court may order the landlord to reimburse the tenant for the tenant's payments for outside-area service, counting only payments from the date the disclosure obligation arose (tenancy start if known before, else discovery date) (P08, P09). 0 if no violation. Does not include other remedies or damages. -/
-- "(2) Ordering the landlord to reimburse the tenant for payments made by the tenant to the
-- utility for service to areas outside of the tenant's dwelling unit. Payments to be reimbursed
-- pursuant to this paragraph shall commence from the date the obligation to disclose arose"
-- If the condition was not known before the tenancy and no discovery date is given, the
-- tenancy start is used (assumption; see the open points above).
def reimbursementCents (c : Case) : Nat :=
  if landlordViolated c then
    let start : Date :=
      if c.knewBeforeTenancy then c.tenancyStart
      else match c.discoveryDate with
        | some d => d
        | none => c.tenancyStart
    (c.payments.filter (fun p => dateGe p.date start)).foldl (fun acc p => acc + p.outsideAreaCents) 0
  else 0

#guard landlordViolated ({ separateMeters := false, landlordKnowsOutsideService := true } : Case) == true
#guard landlordViolated ({ separateMeters := false, landlordKnowsOutsideService := true, disclosedExplicitly := true, mutualWrittenAgreement := true } : Case) == false
#guard landlordViolated ({ separateMeters := false, landlordKnowsOutsideService := true, disclosedExplicitly := true, otherWrittenArrangement := true } : Case) == false
#guard landlordViolated ({ separateMeters := false, landlordKnowsOutsideService := true, disclosedExplicitly := true } : Case) == true
#guard landlordViolated ({ separateMeters := false, landlordKnowsOutsideService := true, disclosedExplicitly := false, mutualWrittenAgreement := true } : Case) == true
#guard landlordViolated ({ separateMeters := true, landlordKnowsOutsideService := true } : Case) == false
#guard landlordViolated ({ separateMeters := false, landlordKnowsOutsideService := false } : Case) == false
#guard reimbursementCents ({ separateMeters := false, landlordKnowsOutsideService := true, knewBeforeTenancy := true, tenancyStart := { year := 2020, month := 3, day := 1 }, payments := [{ date := { year := 2020, month := 2, day := 28 }, outsideAreaCents := 100 }, { date := { year := 2020, month := 3, day := 1 }, outsideAreaCents := 200 }, { date := { year := 2020, month := 4, day := 1 }, outsideAreaCents := 300 }] } : Case) == 500
#guard reimbursementCents ({ separateMeters := false, landlordKnowsOutsideService := true, knewBeforeTenancy := false, tenancyStart := { year := 2020, month := 3, day := 1 }, discoveryDate := some { year := 2020, month := 4, day := 1 }, payments := [{ date := { year := 2020, month := 3, day := 15 }, outsideAreaCents := 100 }, { date := { year := 2020, month := 4, day := 1 }, outsideAreaCents := 200 }, { date := { year := 2021, month := 1, day := 1 }, outsideAreaCents := 300 }] } : Case) == 500
#guard reimbursementCents ({ separateMeters := true, payments := [{ date := { year := 2020, month := 3, day := 15 }, outsideAreaCents := 100 }] } : Case) == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- shared meter, known, no disclosure (P01 P05): failed to disclose and arrange
#guard (landlordViolated {separateMeters := false, landlordKnowsOutsideService := true, knewBeforeTenancy := true, tenancyStart := ⟨2021, 3, 1⟩} == true)

-- separate meters (P01): duty arises only without separate meters
#guard (landlordViolated {separateMeters := true, landlordKnowsOutsideService := true, knewBeforeTenancy := true, tenancyStart := ⟨2021, 3, 1⟩} == false)

-- landlord lacks knowledge (P01): knowledge required
#guard (landlordViolated {separateMeters := false, landlordKnowsOutsideService := false, tenancyStart := ⟨2021, 3, 1⟩} == false)

-- disclosed and mutual written agreement (P01 P02): complied with (a)(1)
#guard (landlordViolated {separateMeters := false, landlordKnowsOutsideService := true, knewBeforeTenancy := true, tenancyStart := ⟨2021, 3, 1⟩, disclosedExplicitly := true, mutualWrittenAgreement := true} == false)

-- disclosed and other written arrangement (P01 P03 P04): complied with (a)(2)
#guard (landlordViolated {separateMeters := false, landlordKnowsOutsideService := true, knewBeforeTenancy := true, tenancyStart := ⟨2021, 3, 1⟩, disclosedExplicitly := true, otherWrittenArrangement := true} == false)

-- disclosed, no arrangement (P01): must also do one of (1) or (2)
#guard (landlordViolated {separateMeters := false, landlordKnowsOutsideService := true, knewBeforeTenancy := true, tenancyStart := ⟨2021, 3, 1⟩, disclosedExplicitly := true} == true)

-- agreement but no disclosure (P01): must explicitly disclose as well
#guard (landlordViolated {separateMeters := false, landlordKnowsOutsideService := true, knewBeforeTenancy := true, tenancyStart := ⟨2021, 3, 1⟩, mutualWrittenAgreement := true} == true)

-- reimburse from tenancy start, inclusive (P08 P09): 1000 + 2000, from the date the obligation arose
#guard (reimbursementCents {separateMeters := false, landlordKnowsOutsideService := true, knewBeforeTenancy := true, tenancyStart := ⟨2021, 3, 1⟩, payments := [{date := ⟨2021, 3, 1⟩, outsideAreaCents := 1000}, {date := ⟨2021, 4, 1⟩, outsideAreaCents := 2000}]} == 3000)

-- payment before tenancy start excluded (P09): only payments from obligation date
#guard (reimbursementCents {separateMeters := false, landlordKnowsOutsideService := true, knewBeforeTenancy := true, tenancyStart := ⟨2021, 3, 1⟩, payments := [{date := ⟨2021, 2, 28⟩, outsideAreaCents := 500}, {date := ⟨2021, 3, 15⟩, outsideAreaCents := 1000}]} == 1000)

-- payment across year boundary (P09): 2020-12-31 is before 2021-01-01
#guard (reimbursementCents {separateMeters := false, landlordKnowsOutsideService := true, knewBeforeTenancy := true, tenancyStart := ⟨2021, 1, 1⟩, payments := [{date := ⟨2020, 12, 31⟩, outsideAreaCents := 900}, {date := ⟨2021, 1, 2⟩, outsideAreaCents := 100}]} == 100)

-- reimburse from discovery date (P01 P09): obligation arose upon discovery; 300 + 450
#guard (reimbursementCents {separateMeters := false, landlordKnowsOutsideService := true, knewBeforeTenancy := false, tenancyStart := ⟨2020, 1, 1⟩, discoveryDate := some ⟨2022, 6, 15⟩, payments := [{date := ⟨2021, 12, 31⟩, outsideAreaCents := 700}, {date := ⟨2022, 6, 15⟩, outsideAreaCents := 300}, {date := ⟨2022, 7, 1⟩, outsideAreaCents := 450}]} == 750)

-- no violation, no reimbursement (P05 P08): landlord complied
#guard (reimbursementCents {separateMeters := false, landlordKnowsOutsideService := true, knewBeforeTenancy := true, tenancyStart := ⟨2021, 3, 1⟩, disclosedExplicitly := true, mutualWrittenAgreement := true, payments := [{date := ⟨2021, 4, 1⟩, outsideAreaCents := 2000}]} == 0)

-- separate meters, no reimbursement (P01 P08): no duty, no violation
#guard (reimbursementCents {separateMeters := true, landlordKnowsOutsideService := true, knewBeforeTenancy := true, tenancyStart := ⟨2021, 3, 1⟩, payments := [{date := ⟨2021, 4, 1⟩, outsideAreaCents := 2000}]} == 0)

-- violation with no payments (P08): nothing paid
#guard (reimbursementCents {separateMeters := false, landlordKnowsOutsideService := true, knewBeforeTenancy := true, tenancyStart := ⟨2021, 3, 1⟩} == 0)

end CaliforniaLaw.CIV.S1940_9
