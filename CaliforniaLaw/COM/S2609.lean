/-!
# Commercial Code § 2609

Status: **passed**

## The law

Stats. 1963, Ch. 819. In force from between 1963-01-01 and 1965-01-01 (exact day not in files).

**P01** (1) A contract for sale imposes an obligation on each party that the other’s expectation of receiving due performance will not be impaired.

**P02** When reasonable grounds for insecurity arise with respect to the performance of either party the other may in writing demand adequate assurance of due performance and until he receives such assurance may if commercially reasonable suspend any performance for which he has not already received the agreed return.

**P03** (2) Between merchants the reasonableness of grounds for insecurity and the adequacy of any assurance offered shall be determined according to commercial standards.

**P04** (3) Acceptance of any improper delivery or payment does not prejudice the aggrieved party’s right to demand adequate assurance of future performance.

**P05** (4) After receipt of a justified demand failure to provide within a reasonable time not exceeding 30 days such assurance of due performance as is adequate under the circumstances of the particular case is a repudiation of the contract.
-/

/-!
## Choices made where the text is open

- P01 and P03: whether grounds for insecurity are reasonable, and whether assurance is adequate, is decided by commercial standards (between merchants) or by a court. The header takes these as input facts. Only a person or court can decide them.
- P02 "until he receives such assurance": I read this as ending the right to suspend once adequate assurance is received. Is that right?
- P02 requires a written demand to suspend. P05 says "justified demand" and I took that to mean reasonable grounds plus a written demand.
- Header: the agreed-return rule is modelled per performance (one flag). If several performances are involved, the header cannot tell them apart. This may be a missing fact.
- P05: if the party gives assurance after the reasonable time has passed, I treat the failure as already a repudiation. Whether late assurance cures it is not stated.
- P05: "reasonable time" could also be shorter than the time to the next performance. The header gives reasonableTimeDays as a fact.
- The section has no in-force day (it is between 1963-01-01 and 1965-01-01). Not modelled.
- Assurance provided exactly on the last day of the reasonable time (e.g. day 10 of 10, or day 30 under the cap): whether that is "within" the time depends on day-counting the section does not specify.
-/

/-!
## Points a checker marked as unclear or missing

- adequacy of the assurance given at assuranceProvidedAfterDays is assumed; an inadequate assurance can only be expressed as none.
-/

namespace CaliforniaLaw.COM.S2609

/-- Facts about a contract for sale and a demand for assurance (COM 2609). -/
structure Case where
  /-- P02: reasonable grounds for insecurity have arisen about the other party's performance (between merchants, judged by commercial standards, P03). -/
  reasonableGroundsForInsecurity : Bool := false
  /-- P02: the party demanded adequate assurance of due performance in writing. -/
  demandInWriting : Bool := false
  /-- P02: suspending performance is commercially reasonable. -/
  suspensionCommerciallyReasonable : Bool := false
  /-- P02: the suspending party has already received the agreed return for the performance to be suspended. -/
  agreedReturnAlreadyReceived : Bool := false
  /-- P02: the party has received adequate assurance. -/
  adequateAssuranceReceived : Bool := false
  /-- P05: days since the demand was received. -/
  daysSinceDemand : Nat := 0
  /-- P05: days that are a reasonable time to give assurance under the circumstances of the case (the section caps the time at 30 days). -/
  reasonableTimeDays : Nat := 30
  /-- P05: day count after the demand at which adequate assurance was provided, or none if never provided. -/
  assuranceProvidedAfterDays : Option Nat := none
  deriving DecidableEq, Repr

/-- True if the demanding party may suspend performance for which it has not yet received the agreed return (P02): reasonable grounds exist, a written demand was made, suspension is commercially reasonable, the agreed return has not been received for that performance, and adequate assurance has not been received. Acceptance of an improper delivery does not affect this (P04).
"When reasonable grounds for insecurity arise ... the other may in writing demand adequate assurance of due performance and until he receives such assurance may if commercially reasonable suspend any performance for which he has not already received the agreed return."
"Acceptance of any improper delivery or payment does not prejudice the aggrieved party's right to demand adequate assurance of future performance." -/
def maySuspendPerformance (c : Case) : Bool :=
  c.reasonableGroundsForInsecurity && c.demandInWriting &&
    c.suspensionCommerciallyReasonable && !c.agreedReturnAlreadyReceived &&
    !c.adequateAssuranceReceived

/-- Helper. "a reasonable time not exceeding 30 days": the reasonable time, capped at 30. -/
def reasonableCap (c : Case) : Nat := if c.reasonableTimeDays > 30 then 30 else c.reasonableTimeDays

/-- True if the other party's failure to give adequate assurance is a repudiation (P05): the demand is justified (reasonable grounds and written demand), and no adequate assurance was provided within the reasonable time, which is `reasonableTimeDays` but never over 30 days, and that time has already passed (daysSinceDemand exceeds it).
"After receipt of a justified demand failure to provide within a reasonable time not exceeding 30 days such assurance of due performance as is adequate under the circumstances of the particular case is a repudiation of the contract." -/
def isRepudiation (c : Case) : Bool :=
  c.reasonableGroundsForInsecurity && c.demandInWriting &&
    decide (c.daysSinceDemand > reasonableCap c) &&
    (match c.assuranceProvidedAfterDays with
     | none => true
     | some d => decide (d > reasonableCap c))

def j : Case := { reasonableGroundsForInsecurity := true, demandInWriting := true, suspensionCommerciallyReasonable := true }

#guard maySuspendPerformance j = true
#guard maySuspendPerformance { j with agreedReturnAlreadyReceived := true } = false
#guard maySuspendPerformance { j with adequateAssuranceReceived := true } = false
#guard maySuspendPerformance { j with demandInWriting := false } = false
#guard maySuspendPerformance { j with suspensionCommerciallyReasonable := false } = false
#guard maySuspendPerformance { j with reasonableGroundsForInsecurity := false } = false
#guard isRepudiation { j with daysSinceDemand := 31 } = true
#guard isRepudiation { j with daysSinceDemand := 30 } = false
#guard isRepudiation { j with daysSinceDemand := 31, reasonableTimeDays := 45 } = true
#guard isRepudiation { j with daysSinceDemand := 30, reasonableTimeDays := 45 } = false
#guard isRepudiation { j with daysSinceDemand := 11, reasonableTimeDays := 10 } = true
#guard isRepudiation { j with daysSinceDemand := 10, reasonableTimeDays := 10 } = false
#guard isRepudiation { j with daysSinceDemand := 31, assuranceProvidedAfterDays := some 30 } = false
#guard isRepudiation { j with daysSinceDemand := 40, assuranceProvidedAfterDays := some 31 } = true
#guard isRepudiation { j with daysSinceDemand := 31, demandInWriting := false } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- may suspend (P02): all conditions met
#guard (maySuspendPerformance {reasonableGroundsForInsecurity := true, demandInWriting := true, suspensionCommerciallyReasonable := true} == true)

-- oral demand (P02): demand must be in writing
#guard (maySuspendPerformance {reasonableGroundsForInsecurity := true, demandInWriting := false, suspensionCommerciallyReasonable := true} == false)

-- no grounds (P02): needs reasonable grounds
#guard (maySuspendPerformance {reasonableGroundsForInsecurity := false, demandInWriting := true, suspensionCommerciallyReasonable := true} == false)

-- not commercially reasonable (P02): if commercially reasonable
#guard (maySuspendPerformance {reasonableGroundsForInsecurity := true, demandInWriting := true, suspensionCommerciallyReasonable := false} == false)

-- agreed return received (P02): only performance not yet paid for
#guard (maySuspendPerformance {reasonableGroundsForInsecurity := true, demandInWriting := true, suspensionCommerciallyReasonable := true, agreedReturnAlreadyReceived := true} == false)

-- assurance received (P02): until he receives assurance
#guard (maySuspendPerformance {reasonableGroundsForInsecurity := true, demandInWriting := true, suspensionCommerciallyReasonable := true, adequateAssuranceReceived := true} == false)

-- repudiation after reasonable time (P05): no assurance within 10 days
#guard (isRepudiation {reasonableGroundsForInsecurity := true, demandInWriting := true, reasonableTimeDays := 10, daysSinceDemand := 11} == true)

-- reasonable time just reached (P05): time not yet passed
#guard (isRepudiation {reasonableGroundsForInsecurity := true, demandInWriting := true, reasonableTimeDays := 10, daysSinceDemand := 10} == false)

-- within reasonable time (P05): time not passed
#guard (isRepudiation {reasonableGroundsForInsecurity := true, demandInWriting := true, reasonableTimeDays := 10, daysSinceDemand := 9} == false)

-- reasonable 45 capped, day 31 (P05): not exceeding 30 days
#guard (isRepudiation {reasonableGroundsForInsecurity := true, demandInWriting := true, reasonableTimeDays := 45, daysSinceDemand := 31} == true)

-- reasonable 45 capped, day 30 (P05): 30 days not yet passed
#guard (isRepudiation {reasonableGroundsForInsecurity := true, demandInWriting := true, reasonableTimeDays := 45, daysSinceDemand := 30} == false)

-- default 30, day 29 (P05): within 30
#guard (isRepudiation {reasonableGroundsForInsecurity := true, demandInWriting := true, daysSinceDemand := 29} == false)

-- assurance given in time (P05): assurance within reasonable time
#guard (isRepudiation {reasonableGroundsForInsecurity := true, demandInWriting := true, reasonableTimeDays := 10, daysSinceDemand := 20, assuranceProvidedAfterDays := some 5} == false)

-- assurance given late (P05): failure to provide within reasonable time
#guard (isRepudiation {reasonableGroundsForInsecurity := true, demandInWriting := true, reasonableTimeDays := 10, daysSinceDemand := 20, assuranceProvidedAfterDays := some 12} == true)

-- assurance late under cap (P05): 40 exceeds 30-day cap
#guard (isRepudiation {reasonableGroundsForInsecurity := true, demandInWriting := true, reasonableTimeDays := 60, daysSinceDemand := 50, assuranceProvidedAfterDays := some 40} == true)

-- oral demand no repudiation (P02 P05): demand not justified
#guard (isRepudiation {reasonableGroundsForInsecurity := true, demandInWriting := false, reasonableTimeDays := 10, daysSinceDemand := 40} == false)

-- no grounds no repudiation (P05): demand not justified
#guard (isRepudiation {reasonableGroundsForInsecurity := false, demandInWriting := true, reasonableTimeDays := 10, daysSinceDemand := 40} == false)

end CaliforniaLaw.COM.S2609
