/-!
# Commercial Code § 2610

Status: **passed**

## The law

Stats. 1963, Ch. 819. In force from between 1963-01-01 and 1965-01-01 (exact day not in files).

**P01** When either party repudiates the contract with respect to a performance not yet due the loss of which will substantially impair the value of the contract to the other, the aggrieved party may

**P02** (a) For a commercially reasonable time await performance by the repudiating party; or

**P03** (b) Resort to any rememdy for breach (Section 2703 or Section 2711), even though he has notified the repudiating party that he would await the latter’s performance and has urged retraction; and

**P04** (c) In either case suspend his own performance or proceed
in accordance with the provisions of this division on the seller’s right to identify goods to the contract notwithstanding breach or to salvage unfinished goods (Section 2704).
-/

/-!
## Choices made where the text is open

- P04 "In either case": I read it as covering both (a) await and (b) remedy. "or" between suspending and proceeding under 2704 is read as alternatives. The 2704 route belongs to a seller, but I did not require the seller flag, since suspension is open to any aggrieved party.
- P02 and P03 are joined by "or" then "and" (a ... or; (b) ... and). Whether (a) and (b) are alternatives or may be combined is not clear. I treated each as separately available.
- P02 "commercially reasonable time": the length is not in the header, so I do not model when the waiting period ends.
- P01 "substantially impair": a question for a court. The header takes it as a fact.
- The section has no in-force day (between 1963-01-01 and 1965-01-01). Not modelled.
-/

/-!
## Points a checker marked as unclear or missing

- P02 lets the aggrieved party await performance only 'for a commercially reasonable time'. No field records how long it has waited, so mayAwaitPerformance stays true however long the wait has lasted.
- P04's 'proceed under Section 2704' is a seller's right. maySuspendOrProceed does not separate suspending (open to either party) from proceeding under 2704 (seller only), and it ignores sellerIdentifyingOrSalvaging. Because the function answers 'suspend OR proceed' and suspending is always available, the Bool result is still right.
-/

namespace CaliforniaLaw.COM.S2610

/-- A repudiation situation under a sales contract (P01-P04). -/
structure Case where
  /-- A party repudiated the contract (P01). -/
  repudiated : Bool := false
  /-- The repudiation concerns a performance not yet due (P01). -/
  performanceNotYetDue : Bool := true
  /-- The loss of that performance will substantially impair the value of the contract to the other party (P01). -/
  substantiallyImpairs : Bool := false
  /-- The aggrieved party has notified the repudiating party that it would await performance and urged retraction (P03). -/
  notifiedAwaitAndUrgedRetraction : Bool := false
  /-- The aggrieved party is a seller proceeding to identify goods to the contract or salvage unfinished goods under Section 2704 (P04). -/
  sellerIdentifyingOrSalvaging : Bool := false
  deriving DecidableEq, Repr

/-- Helper. "When either party repudiates the contract with respect to a performance not yet due the loss of which will substantially impair the value of the contract to the other, the aggrieved party may ..." -/
def aggrievedCondition (c : Case) : Bool :=
  c.repudiated && c.performanceNotYetDue && c.substantiallyImpairs

/-- True if the aggrieved party may resort to any remedy for breach (Section 2703 or 2711), even after notifying it would await performance (P03). Does NOT cover which remedy or its amount.
"(b) Resort to any rememdy for breach (Section 2703 or Section 2711), even though he has notified the repudiating party that he would await the latter's performance and has urged retraction" -/
def mayResortToRemedy (c : Case) : Bool := aggrievedCondition c

/-- True if the aggrieved party may wait for performance by the repudiating party for a commercially reasonable time (P02).
"(a) For a commercially reasonable time await performance by the repudiating party" -/
def mayAwaitPerformance (c : Case) : Bool := aggrievedCondition c

/-- True if the aggrieved party may suspend its own performance or proceed under Section 2704 (P04).
"(c) In either case suspend his own performance or proceed in accordance with the provisions of this division on the seller's right to identify goods ... or to salvage unfinished goods (Section 2704)."
Plainest reading: "In either case" means either (a) or (b), so the same condition applies. -/
def maySuspendOrProceed (c : Case) : Bool := aggrievedCondition c

#guard mayResortToRemedy { repudiated := true, substantiallyImpairs := true } = true
#guard mayResortToRemedy { repudiated := true, substantiallyImpairs := true, notifiedAwaitAndUrgedRetraction := true } = true
#guard mayResortToRemedy { repudiated := true } = false
#guard mayResortToRemedy { substantiallyImpairs := true } = false
#guard mayResortToRemedy { repudiated := true, substantiallyImpairs := true, performanceNotYetDue := false } = false
#guard mayAwaitPerformance { repudiated := true, substantiallyImpairs := true } = true
#guard mayAwaitPerformance { repudiated := false, substantiallyImpairs := true } = false
#guard mayAwaitPerformance { repudiated := true, substantiallyImpairs := false } = false
#guard maySuspendOrProceed { repudiated := true, substantiallyImpairs := true } = true
#guard maySuspendOrProceed { repudiated := true, substantiallyImpairs := true, sellerIdentifyingOrSalvaging := true } = true
#guard maySuspendOrProceed {} = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- remedy: all P01 conditions met (P01 P03): repudiation of performance not yet due that substantially impairs value: aggrieved party may resort to remedy
#guard (mayResortToRemedy {repudiated := true, performanceNotYetDue := true, substantiallyImpairs := true} == true)

-- await: all P01 conditions met (P01 P02): P02 option available
#guard (mayAwaitPerformance {repudiated := true, performanceNotYetDue := true, substantiallyImpairs := true} == true)

-- suspend: all P01 conditions met (P01 P04): in either case may suspend own performance
#guard (maySuspendOrProceed {repudiated := true, performanceNotYetDue := true, substantiallyImpairs := true} == true)

-- remedy: even after notifying would await and urging retraction (P01 P03): P03: even though he has notified he would await and urged retraction
#guard (mayResortToRemedy {repudiated := true, substantiallyImpairs := true, notifiedAwaitAndUrgedRetraction := true} == true)

-- suspend/proceed: seller identifying or salvaging (P01 P04): P04 allows proceeding under Section 2704
#guard (maySuspendOrProceed {repudiated := true, substantiallyImpairs := true, sellerIdentifyingOrSalvaging := true} == true)

-- await after notifying (P01 P02): notifying that it will await does not bar awaiting
#guard (mayAwaitPerformance {repudiated := true, substantiallyImpairs := true, notifiedAwaitAndUrgedRetraction := true} == true)

-- no repudiation: no remedy (P01): P01 requires a repudiation
#guard (mayResortToRemedy {repudiated := false, substantiallyImpairs := true} == false)

-- no repudiation: no await right under section (P01): P01 requires a repudiation
#guard (mayAwaitPerformance {repudiated := false, substantiallyImpairs := true} == false)

-- no repudiation: no suspension (P01): P01 requires a repudiation
#guard (maySuspendOrProceed {repudiated := false, substantiallyImpairs := true} == false)

-- performance already due: no remedy under section (P01): P01 covers only performance not yet due
#guard (mayResortToRemedy {repudiated := true, performanceNotYetDue := false, substantiallyImpairs := true} == false)

-- performance already due: no suspension under section (P01): P01 covers only performance not yet due
#guard (maySuspendOrProceed {repudiated := true, performanceNotYetDue := false, substantiallyImpairs := true} == false)

-- performance already due: await not under section (P01): P01 covers only performance not yet due
#guard (mayAwaitPerformance {repudiated := true, performanceNotYetDue := false, substantiallyImpairs := true} == false)

-- no substantial impairment: no remedy (P01): P01 requires substantial impairment of value
#guard (mayResortToRemedy {repudiated := true, substantiallyImpairs := false} == false)

-- no substantial impairment: no await (P01): P01 requires substantial impairment of value
#guard (mayAwaitPerformance {repudiated := true, substantiallyImpairs := false} == false)

-- no substantial impairment: no suspension even for seller (P01 P04): P01 requires substantial impairment of value
#guard (maySuspendOrProceed {repudiated := true, substantiallyImpairs := false, sellerIdentifyingOrSalvaging := true} == false)

-- defaults: nothing (P01): no repudiation by default
#guard (mayResortToRemedy {} == false)

end CaliforniaLaw.COM.S2610
