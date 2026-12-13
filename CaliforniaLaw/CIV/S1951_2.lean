/-!
# Civil Code § 1951.2

Status: **passed**

## The law

Stats. 1970, Ch. 89. In force from between 1970-01-01 and 1972-01-01 (exact day not in files).

**P01** (a) Except as otherwise provided in Section 1951.4, if a lessee of real property breaches the lease and abandons the property before the end of the term or if his right to possession is terminated by the lessor because of a breach of the lease, the lease terminates.

**P02** Upon such termination, the lessor may recover from the lessee:

**P03** (1) The worth at the time of award of the unpaid rent which had been earned at the time of termination;

**P04** (2) The worth at the time of award of the amount
by which the unpaid rent which would have been earned after termination until the time of award exceeds the amount of such rental loss that the lessee proves could have been reasonably avoided;

**P05** (3) Subject to subdivision (c), the worth at the time of award of the amount by which the unpaid rent for the balance of the term after the time of award exceeds the amount of such rental loss that the lessee proves could be reasonably avoided; and

**P06** (4) Any other amount necessary to compensate the lessor for all the detriment proximately caused by the lessee’s failure to perform his obligations under the lease or which in the ordinary course of things would be likely to result therefrom.

**P07** (b) The “worth at the time of award” of the amounts referred to in paragraphs (1) and (2) of subdivision (a) is computed by allowing interest
at such lawful rate as may be specified in the lease or, if no such rate is specified in the lease, at the legal rate.

**P08** The worth at the time of award of the amount referred to in paragraph (3) of subdivision (a) is computed by discounting such amount at the discount rate of the Federal Reserve Bank of San Francisco at the time of award plus 1 percent.

**P09** (c) The lessor may recover damages under paragraph (3) of subdivision (a) only if:

**P10** (1) The lease provides that the damages he may recover include the worth at the time of award of the amount by which the unpaid rent for the balance of the term after the time of award, or for any shorter period of time specified in the lease, exceeds the amount of such rental loss for the same period that the lessee proves could be reasonably avoided; or

**P11** (2) The lessor relet the property
prior to the time of award and proves that in reletting the property he acted reasonably and in a good-faith effort to mitigate the damages, but the recovery of damages under this paragraph is subject to any limitations specified in the lease.

**P12** (d) Efforts by the lessor to mitigate the damages caused by the lessee’s breach of the lease do not waive the lessor’s right to recover damages under this section.

**P13** (e) Nothing in this section affects the right of the lessor under a lease of real property to indemnification for liability arising prior to the termination of the lease for personal injuries or property damage where the lease provides for such indemnification.
-/

/-!
## Choices made where the text is open

- If the lease route (c)(1) and reletting route (c)(2) both apply, the header says use the larger; the text does not say this. Confirm.
- Does the lease limit in (c)(2) cap only item (3), or also other items? Read as a cap on item (3) only.
- Interest (b) and discounting to present worth are not modelled; the header gives nominal amounts only.
- Whether (c)(1) lease-route recovery can apply when the lease says nothing about a shorter period but the term is long: read plainly as whole balance.
- Whether, on the reletting route, a lease limit can be applied to the whole-balance figure or to some shorter-period figure the lease names.
-/

/-!
## Points a checker marked as unclear or missing

- when both (c)(1) and (c)(2) apply, the code takes the larger item-3 amount. If the lease specifies a shorter period under (c)(1), it is arguable that this is also a 'limitation specified in the lease' that caps (c)(2) recovery; the code relies on leaseLimitOnReletRecoveryCents to express such a cap, which is a fair reading.
- the code computes nominal amounts only; the 'worth at the time of award' rules of P07 (interest at the lease rate or legal rate for items 1 and 2) and P08 (discount at the FRB San Francisco rate + 1% for item 3) are not applied, so the real recoverable figures differ from recoverableNominalCents.
- P13 indemnification and P12 (mitigation is not a waiver) are not modelled; P12 is consistent with the code since nothing reduces recovery for mitigation efforts beyond the proven avoidable loss.
-/

namespace CaliforniaLaw.CIV.S1951_2

/-- A lessor's claim against a lessee of real property after breach. All money in cents, nominal amounts (no interest or discounting applied). -/
structure Case where
  /-- The lessee breached and abandoned the property before the end of the term (P01). -/
  lesseeAbandoned : Bool := false
  /-- The lessee's right to possession was terminated by the lessor because of a breach (P01). -/
  possessionTerminatedForBreach : Bool := false
  /-- Section 1951.4 provides otherwise (the section is displaced) (P01). -/
  section1951_4Applies : Bool := false
  /-- Unpaid rent earned at the time of termination (P03). -/
  unpaidRentAtTerminationCents : Nat := 0
  /-- Unpaid rent that would have been earned from termination until the time of award (P04). -/
  rentTerminationToAwardCents : Nat := 0
  /-- Part of that rental loss the lessee proves could have been reasonably avoided (P04). -/
  avoidableLossToAwardCents : Nat := 0
  /-- Unpaid rent for the WHOLE balance of the term after the time of award (P05, P11). -/
  rentAfterAwardCents : Nat := 0
  /-- Part of that whole-balance rental loss the lessee proves could be reasonably avoided (P05, P11). -/
  avoidableLossAfterAwardCents : Nat := 0
  /-- The lease provides that recoverable damages include the amount for the balance of the term after award less avoidable loss (P10). -/
  leaseProvidesFutureRentDamages : Bool := false
  /-- The lease limits that future-rent recovery to a shorter period than the whole balance of the term (P10). Only meaningful if leaseProvidesFutureRentDamages. -/
  leaseSpecifiesShorterPeriod : Bool := false
  /-- Unpaid rent after award for only that shorter period specified in the lease (P10). -/
  rentShorterPeriodCents : Nat := 0
  /-- Part of the rental loss for that same shorter period the lessee proves could be reasonably avoided (P10). -/
  avoidableLossShorterPeriodCents : Nat := 0
  /-- The lessor relet the property before the time of award (P11). -/
  lessorReletBeforeAward : Bool := false
  /-- The lessor proves that in reletting it acted reasonably and in a good-faith effort to mitigate (P11). -/
  provesReasonableReletting : Bool := false
  /-- A limit the lease places, in cents, on recovery of item (3) when recovery rests on reletting (P11). None means the lease sets no limit. -/
  leaseLimitOnReletRecoveryCents : Option Nat := none
  /-- Any other amount necessary to compensate the lessor for detriment proximately caused by, or ordinarily resulting from, the lessee's failure to perform (P06). -/
  otherDetrimentCents : Nat := 0
  deriving DecidableEq, Repr

/-- Whether the lease terminated under subdivision (a) so that the lessor may recover under it (breach and abandonment or termination of possession, and 1951.4 does not apply). -/
-- (a) "Except as otherwise provided in Section 1951.4, if a lessee of real property breaches
-- the lease and abandons the property before the end of the term or if his right to possession
-- is terminated by the lessor because of a breach of the lease, the lease terminates."
def leaseTerminatedUnderSection (c : Case) : Bool :=
  (c.lesseeAbandoned || c.possessionTerminatedForBreach) && !c.section1951_4Applies

-- (c)(1) "The lease provides that the damages he may recover include the worth ... of the
-- amount by which the unpaid rent for the balance of the term after the time of award, or for
-- any shorter period of time specified in the lease, exceeds the amount of such rental loss
-- for the same period that the lessee proves could be reasonably avoided"
def leaseRouteAmount (c : Case) : Option Nat :=
  if c.leaseProvidesFutureRentDamages then
    if c.leaseSpecifiesShorterPeriod then
      some (c.rentShorterPeriodCents - c.avoidableLossShorterPeriodCents)
    else
      some (c.rentAfterAwardCents - c.avoidableLossAfterAwardCents)
  else none

-- (c)(2) "The lessor relet the property prior to the time of award and proves that in
-- reletting the property he acted reasonably and in a good-faith effort to mitigate the
-- damages, but the recovery of damages under this paragraph is subject to any limitations
-- specified in the lease."
def reletRouteAmount (c : Case) : Option Nat :=
  if c.lessorReletBeforeAward && c.provesReasonableReletting then
    let net := c.rentAfterAwardCents - c.avoidableLossAfterAwardCents
    match c.leaseLimitOnReletRecoveryCents with
    | none => some net
    | some l => some (if net < l then net else l)
  else none

-- (a)(3) "Subject to subdivision (c), ... the amount by which the unpaid rent for the balance
-- of the term after the time of award ... exceeds the amount of such rental loss that the
-- lessee proves could be reasonably avoided"; (c) "only if" either route applies.
-- If both routes apply the larger is used (per header).
def item3Amount (c : Case) : Nat :=
  match leaseRouteAmount c, reletRouteAmount c with
  | none, none => 0
  | some a, none => a
  | none, some b => b
  | some a, some b => if a < b then b else a

/-- Total recoverable by the lessor in cents: items (1), (2) and (4), each net of avoidable loss, plus item (3) only if subdivision (c) permits. Item (3) via the lease route (P10) uses the shorter-period figures if the lease specifies a shorter period, otherwise the whole-balance figures; via the reletting route (P11) uses the whole-balance figures capped by any lease limit. If both routes apply, use the larger item (3) amount.
Nominal amounts: does NOT include the interest or discounting of subdivision (b), and does NOT cover indemnification (e). Zero if the lease did not terminate under the section. -/
-- (a) "the lessor may recover from the lessee: (1) ... unpaid rent which had been earned at the
-- time of termination; (2) ... unpaid rent which would have been earned after termination until
-- the time of award exceeds the amount of such rental loss that the lessee proves could have been
-- reasonably avoided; (3) ...; and (4) Any other amount necessary to compensate the lessor"
def recoverableNominalCents (c : Case) : Nat :=
  if leaseTerminatedUnderSection c then
    c.unpaidRentAtTerminationCents
      + (c.rentTerminationToAwardCents - c.avoidableLossToAwardCents)
      + item3Amount c
      + c.otherDetrimentCents
  else 0

#guard leaseTerminatedUnderSection { lesseeAbandoned := true }
#guard leaseTerminatedUnderSection { possessionTerminatedForBreach := true }
#guard !leaseTerminatedUnderSection {}
#guard !leaseTerminatedUnderSection { lesseeAbandoned := true, section1951_4Applies := true }
#guard recoverableNominalCents { unpaidRentAtTerminationCents := 100 } == 0
#guard recoverableNominalCents { lesseeAbandoned := true, unpaidRentAtTerminationCents := 100, otherDetrimentCents := 7 } == 107
-- avoidable equals rent: zero; avoidable exceeds rent: still zero
#guard recoverableNominalCents { lesseeAbandoned := true, rentTerminationToAwardCents := 50, avoidableLossToAwardCents := 50 } == 0
#guard recoverableNominalCents { lesseeAbandoned := true, rentTerminationToAwardCents := 50, avoidableLossToAwardCents := 60 } == 0
#guard recoverableNominalCents { lesseeAbandoned := true, rentTerminationToAwardCents := 50, avoidableLossToAwardCents := 49 } == 1
-- item 3 needs a route
#guard recoverableNominalCents { lesseeAbandoned := true, rentAfterAwardCents := 1000 } == 0
#guard recoverableNominalCents { lesseeAbandoned := true, rentAfterAwardCents := 1000, avoidableLossAfterAwardCents := 300, leaseProvidesFutureRentDamages := true } == 700
#guard recoverableNominalCents { lesseeAbandoned := true, rentAfterAwardCents := 1000, leaseProvidesFutureRentDamages := true, leaseSpecifiesShorterPeriod := true, rentShorterPeriodCents := 400, avoidableLossShorterPeriodCents := 100 } == 300
-- reletting route with lease limit: at, over, under
#guard recoverableNominalCents { lesseeAbandoned := true, rentAfterAwardCents := 1000, lessorReletBeforeAward := true, provesReasonableReletting := true, leaseLimitOnReletRecoveryCents := some 1000 } == 1000
#guard recoverableNominalCents { lesseeAbandoned := true, rentAfterAwardCents := 1000, lessorReletBeforeAward := true, provesReasonableReletting := true, leaseLimitOnReletRecoveryCents := some 999 } == 999
#guard recoverableNominalCents { lesseeAbandoned := true, rentAfterAwardCents := 1000, lessorReletBeforeAward := true, provesReasonableReletting := true, leaseLimitOnReletRecoveryCents := some 1001 } == 1000
#guard recoverableNominalCents { lesseeAbandoned := true, rentAfterAwardCents := 1000, lessorReletBeforeAward := true } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- no breach event (P01): no abandonment or termination
#guard (leaseTerminatedUnderSection {} == false)

-- abandoned (P01): breach and abandon
#guard (leaseTerminatedUnderSection {lesseeAbandoned := true} == true)

-- possession terminated (P01): lessor terminated
#guard (leaseTerminatedUnderSection {possessionTerminatedForBreach := true} == true)

-- 1951.4 applies (P01): except as provided
#guard (leaseTerminatedUnderSection {lesseeAbandoned := true, section1951_4Applies := true} == false)

-- not terminated recovers 0 (P01 P02): no termination
#guard (recoverableNominalCents {unpaidRentAtTerminationCents := 1000, otherDetrimentCents := 100} == 0)

-- 1951.4 recovers 0 (P01): displaced
#guard (recoverableNominalCents {lesseeAbandoned := true, section1951_4Applies := true, unpaidRentAtTerminationCents := 1000} == 0)

-- items 1,2,4 only (P03 P04 P06 P09): 1000+300+100; no (c) route
#guard (recoverableNominalCents {lesseeAbandoned := true, unpaidRentAtTerminationCents := 1000, rentTerminationToAwardCents := 500, avoidableLossToAwardCents := 200, rentAfterAwardCents := 5000, avoidableLossAfterAwardCents := 1000, otherDetrimentCents := 100} == 1400)

-- lease route whole balance (P05 P10): 1400+4000
#guard (recoverableNominalCents {lesseeAbandoned := true, unpaidRentAtTerminationCents := 1000, rentTerminationToAwardCents := 500, avoidableLossToAwardCents := 200, rentAfterAwardCents := 5000, avoidableLossAfterAwardCents := 1000, otherDetrimentCents := 100, leaseProvidesFutureRentDamages := true} == 5400)

-- lease route shorter period (P10): 1400+1500
#guard (recoverableNominalCents {lesseeAbandoned := true, unpaidRentAtTerminationCents := 1000, rentTerminationToAwardCents := 500, avoidableLossToAwardCents := 200, rentAfterAwardCents := 5000, avoidableLossAfterAwardCents := 1000, otherDetrimentCents := 100, leaseProvidesFutureRentDamages := true, leaseSpecifiesShorterPeriod := true, rentShorterPeriodCents := 2000, avoidableLossShorterPeriodCents := 500} == 2900)

-- relet route no limit (P11): 1400+4000
#guard (recoverableNominalCents {lesseeAbandoned := true, unpaidRentAtTerminationCents := 1000, rentTerminationToAwardCents := 500, avoidableLossToAwardCents := 200, rentAfterAwardCents := 5000, avoidableLossAfterAwardCents := 1000, otherDetrimentCents := 100, lessorReletBeforeAward := true, provesReasonableReletting := true} == 5400)

-- relet without proof (P11): must prove reasonable
#guard (recoverableNominalCents {lesseeAbandoned := true, unpaidRentAtTerminationCents := 1000, rentTerminationToAwardCents := 500, avoidableLossToAwardCents := 200, rentAfterAwardCents := 5000, avoidableLossAfterAwardCents := 1000, otherDetrimentCents := 100, lessorReletBeforeAward := true, provesReasonableReletting := false} == 1400)

-- proof without reletting (P11): no relet
#guard (recoverableNominalCents {lesseeAbandoned := true, unpaidRentAtTerminationCents := 1000, rentAfterAwardCents := 5000, avoidableLossAfterAwardCents := 1000, lessorReletBeforeAward := false, provesReasonableReletting := true} == 1000)

-- relet limit 3000 (P11): 1400+3000
#guard (recoverableNominalCents {lesseeAbandoned := true, unpaidRentAtTerminationCents := 1000, rentTerminationToAwardCents := 500, avoidableLossToAwardCents := 200, rentAfterAwardCents := 5000, avoidableLossAfterAwardCents := 1000, otherDetrimentCents := 100, lessorReletBeforeAward := true, provesReasonableReletting := true, leaseLimitOnReletRecoveryCents := some 3000} == 4400)

-- relet limit exactly 4000 (P11): cap equals amount
#guard (recoverableNominalCents {lesseeAbandoned := true, rentAfterAwardCents := 5000, avoidableLossAfterAwardCents := 1000, lessorReletBeforeAward := true, provesReasonableReletting := true, leaseLimitOnReletRecoveryCents := some 4000} == 4000)

-- relet limit 3999 (P11): cap one under
#guard (recoverableNominalCents {lesseeAbandoned := true, rentAfterAwardCents := 5000, avoidableLossAfterAwardCents := 1000, lessorReletBeforeAward := true, provesReasonableReletting := true, leaseLimitOnReletRecoveryCents := some 3999} == 3999)

-- relet limit 4001 (P11): cap above amount
#guard (recoverableNominalCents {lesseeAbandoned := true, rentAfterAwardCents := 5000, avoidableLossAfterAwardCents := 1000, lessorReletBeforeAward := true, provesReasonableReletting := true, leaseLimitOnReletRecoveryCents := some 4001} == 4000)

-- both routes, larger (P10 P11): max(1500,3000)=3000; 1400+3000
#guard (recoverableNominalCents {lesseeAbandoned := true, unpaidRentAtTerminationCents := 1000, rentTerminationToAwardCents := 500, avoidableLossToAwardCents := 200, rentAfterAwardCents := 5000, avoidableLossAfterAwardCents := 1000, otherDetrimentCents := 100, leaseProvidesFutureRentDamages := true, leaseSpecifiesShorterPeriod := true, rentShorterPeriodCents := 2000, avoidableLossShorterPeriodCents := 500, lessorReletBeforeAward := true, provesReasonableReletting := true, leaseLimitOnReletRecoveryCents := some 3000} == 4400)

-- avoidable exceeds rent to award (P04): no excess, item 2 zero
#guard (recoverableNominalCents {possessionTerminatedForBreach := true, unpaidRentAtTerminationCents := 1000, rentTerminationToAwardCents := 500, avoidableLossToAwardCents := 800} == 1000)

-- avoidable exceeds future rent (P05): item 3 zero
#guard (recoverableNominalCents {possessionTerminatedForBreach := true, rentAfterAwardCents := 1000, avoidableLossAfterAwardCents := 1500, leaseProvidesFutureRentDamages := true, otherDetrimentCents := 250} == 250)

-- other detriment only (P06): item 4
#guard (recoverableNominalCents {lesseeAbandoned := true, otherDetrimentCents := 777} == 777)

end CaliforniaLaw.CIV.S1951_2
