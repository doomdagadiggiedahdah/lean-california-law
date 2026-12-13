/-!
# Civil Code § 3308

Status: **passed**

## The law

Stats. 1988, Ch. 1368, Sec. 2. In force from 1990-01-01.

**P01** The parties to any lease of real or personal property may agree therein that if the lease shall be terminated by the lessor by reason of any breach thereof by the lessee, the lessor shall thereupon be entitled to recover from the lessee the worth at the time of the termination, of the excess, if any, of the amount of rent and charges equivalent to rent reserved in the lease for the balance of the stated term or any shorter period of time over the then reasonable rental value of the property for the same period.

**P02** The rights of the lessor under the agreement shall be cumulative to all other rights or remedies
now or hereafter given to the lessor by law or by the terms of the lease; provided, however, that the election of the lessor to exercise the remedy hereinabove permitted shall be binding upon him or her and exclude recourse thereafter to any other remedy for rental or charges equivalent to rental or damages for breach of the covenant to pay the rent or charges accruing subsequent to the time of the termination.

**P03** The parties to the lease may further agree therein that unless the remedy provided by this section is exercised by the lessor within a specified time the right thereto shall be barred.

**P04** This section does not apply to a lease of real property unless (a) the lease was executed before July 1, 1971, or (b) the terms of the lease were fixed by a lease, option, or other agreement executed before July 1, 1971.

**P05** This section does not apply to leases subject to Division 10 (commencing
with Section 10101) of the Commercial Code.
-/

/-!
## Choices made where the text is open

- P02 speaks of the lessor's "election" to use the remedy. The header has no election fact, so I treat the remedy being available (applies, agreed, terminated for breach, within any time limit) as the election. Should a separate "lessor elected" fact be added?
- Real property in P04 is read as applying only to leases of real property; personal-property leases are not limited by date.
- P04(b) "terms fixed by a lease, option, or other agreement executed before July 1, 1971" is taken as given by the header fact.
- P03 time limit: if exercised outside the time, the right is barred, so recovery is 0. I read "exercised" as a single yes/no fact.
- P02 says the section's rights are cumulative with other remedies until the lessor elects. I only model the exclusion after election, not the cumulative rights.
- Which "shorter period" is chosen is left to the lessor; the header supplies the worth amounts for the chosen period.
- Whether otherRentRemediesExcluded is true when the remedy is available but the excess is zero (nothing to recover): the section speaks of an "election" to exercise the remedy, which the facts do not record.
-/

/-!
## Points a checker marked as unclear or missing

- P02 makes the exclusion of other post-termination rent remedies depend on the lessor's *election* to exercise the remedy. There is no election fact, so otherRentRemediesExcluded returns true whenever the remedy is merely available. A lessor who has not elected would be wrongly reported as barred. The facts cannot express this distinction.
- the P02 exclusion covers only remedies for rent/charges accruing after termination. Other remedies remain cumulative, and a single Bool cannot express that scope.
-/

namespace CaliforniaLaw.CIV.S3308

/-- Whether the leased property is real or personal (P01, P04). -/
inductive PropertyKind where
  /-- Real property: P04 limits the section to older leases. -/
  | real
  /-- Personal property. -/
  | personal
  deriving DecidableEq, Repr

/-- A lease terminated by the lessor, and the lessor's claim under the lease's agreed remedy. -/
structure Case where
  /-- Kind of property leased (P01, P04). -/
  kind : PropertyKind := PropertyKind.personal
  /-- The lease was executed before July 1, 1971 (P04(a)). -/
  executedBeforeJuly1971 : Bool := false
  /-- The lease terms were fixed by a lease, option, or other agreement executed before July 1, 1971 (P04(b)). -/
  termsFixedBeforeJuly1971 : Bool := false
  /-- The lease is subject to Division 10 (Section 10101 on) of the Commercial Code (P05). -/
  subjectToCommercialCodeDiv10 : Bool := false
  /-- The lease itself contains an agreement giving this remedy (P01). -/
  leaseAgreesToRemedy : Bool := false
  /-- The lessor terminated the lease because of the lessee's breach (P01). -/
  terminatedByLessorForBreach : Bool := false
  /-- The lease sets a time within which the remedy must be exercised or be barred (P03). -/
  leaseHasTimeLimit : Bool := false
  /-- The lessor exercised the remedy within that time; ignored if there is no time limit (P03). -/
  exercisedWithinTimeLimit : Bool := true
  /-- Worth at the time of termination, in cents, of the rent and charges equivalent to rent reserved for the balance of the stated term or any shorter period chosen (P01). -/
  reservedRentWorthCents : Nat := 0
  /-- Worth at the time of termination, in cents, of the then reasonable rental value of the property for the same period (P01). -/
  reasonableRentalValueWorthCents : Nat := 0
  deriving DecidableEq, Repr

/- P04: "This section does not apply to a lease of real property unless (a) the lease was executed
   before July 1, 1971, or (b) the terms of the lease were fixed by a lease, option, or other
   agreement executed before July 1, 1971."
   P05: "This section does not apply to leases subject to Division 10 ... of the Commercial Code."
   The P04 restriction attaches to real property only; P05 applies to every lease. -/
def remedyApplies (c : Case) : Bool :=
  let ageOk := match c.kind with
    | .real => c.executedBeforeJuly1971 || c.termsFixedBeforeJuly1971
    | .personal => true
  ageOk && !c.subjectToCommercialCodeDiv10

/- P01: "The parties to any lease ... may agree therein that if the lease shall be terminated by the
   lessor by reason of any breach thereof by the lessee, the lessor shall thereupon be entitled to
   recover ..."
   P03: "... unless the remedy provided by this section is exercised by the lessor within a
   specified time the right thereto shall be barred." -/
def remedyAvailable (c : Case) : Bool :=
  remedyApplies c && c.leaseAgreesToRemedy && c.terminatedByLessorForBreach &&
    (!c.leaseHasTimeLimit || c.exercisedWithinTimeLimit)

/-- Amount in cents the lessor may recover under this section: the excess, if any, of reserved rent worth over reasonable rental value worth, or 0 if the section does not apply or the remedy is unavailable. Does NOT cover other remedies. -/
/- P01: "the worth at the time of the termination, of the excess, if any, of the amount of rent and
   charges equivalent to rent reserved in the lease for the balance of the stated term or any
   shorter period of time over the then reasonable rental value of the property for the same
   period." Natural subtraction gives 0 when there is no excess. -/
def recoverableCents (c : Case) : Nat :=
  if remedyAvailable c then c.reservedRentWorthCents - c.reasonableRentalValueWorthCents else 0

/-- True if the lessor, having elected this remedy, is barred from other remedies for rent or damages for breach of the covenant to pay rent accruing after termination (P02). Meaningful only when the remedy applies; false otherwise. -/
/- P02: "the election of the lessor to exercise the remedy hereinabove permitted shall be binding
   upon him or her and exclude recourse thereafter to any other remedy for rental or charges
   equivalent to rental or damages for breach of the covenant to pay the rent or charges accruing
   subsequent to the time of the termination."
   The header has no election fact; I take the remedy being available as the election. -/
def otherRentRemediesExcluded (c : Case) : Bool :=
  remedyAvailable c

#guard recoverableCents { leaseAgreesToRemedy := true, terminatedByLessorForBreach := true, reservedRentWorthCents := 1000, reasonableRentalValueWorthCents := 400 } = 600
#guard recoverableCents { leaseAgreesToRemedy := true, terminatedByLessorForBreach := true, reservedRentWorthCents := 400, reasonableRentalValueWorthCents := 1000 } = 0
#guard recoverableCents { leaseAgreesToRemedy := true, terminatedByLessorForBreach := true, reservedRentWorthCents := 500, reasonableRentalValueWorthCents := 500 } = 0
#guard recoverableCents { leaseAgreesToRemedy := true, terminatedByLessorForBreach := true, reservedRentWorthCents := 501, reasonableRentalValueWorthCents := 500 } = 1
#guard recoverableCents { kind := .real, leaseAgreesToRemedy := true, terminatedByLessorForBreach := true, reservedRentWorthCents := 1000 } = 0
#guard recoverableCents { kind := .real, executedBeforeJuly1971 := true, leaseAgreesToRemedy := true, terminatedByLessorForBreach := true, reservedRentWorthCents := 1000 } = 1000
#guard recoverableCents { kind := .real, termsFixedBeforeJuly1971 := true, leaseAgreesToRemedy := true, terminatedByLessorForBreach := true, reservedRentWorthCents := 1000 } = 1000
#guard recoverableCents { subjectToCommercialCodeDiv10 := true, leaseAgreesToRemedy := true, terminatedByLessorForBreach := true, reservedRentWorthCents := 1000 } = 0
#guard recoverableCents { leaseAgreesToRemedy := false, terminatedByLessorForBreach := true, reservedRentWorthCents := 1000 } = 0
#guard recoverableCents { leaseAgreesToRemedy := true, terminatedByLessorForBreach := false, reservedRentWorthCents := 1000 } = 0
#guard recoverableCents { leaseAgreesToRemedy := true, terminatedByLessorForBreach := true, leaseHasTimeLimit := true, exercisedWithinTimeLimit := false, reservedRentWorthCents := 1000 } = 0
#guard recoverableCents { leaseAgreesToRemedy := true, terminatedByLessorForBreach := true, leaseHasTimeLimit := true, exercisedWithinTimeLimit := true, reservedRentWorthCents := 1000 } = 1000
#guard otherRentRemediesExcluded { leaseAgreesToRemedy := true, terminatedByLessorForBreach := true } = true
#guard otherRentRemediesExcluded {} = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- personal lease, basic excess (P01): excess of reserved over reasonable
#guard (recoverableCents {leaseAgreesToRemedy := true, terminatedByLessorForBreach := true, reservedRentWorthCents := 500000, reasonableRentalValueWorthCents := 300000} == 200000)

-- reasonable exceeds reserved (P01): excess if any; none here
#guard (recoverableCents {leaseAgreesToRemedy := true, terminatedByLessorForBreach := true, reservedRentWorthCents := 300000, reasonableRentalValueWorthCents := 500000} == 0)

-- equal values (P01): no excess
#guard (recoverableCents {leaseAgreesToRemedy := true, terminatedByLessorForBreach := true, reservedRentWorthCents := 300000, reasonableRentalValueWorthCents := 300000} == 0)

-- one cent excess (P01): excess 1
#guard (recoverableCents {leaseAgreesToRemedy := true, terminatedByLessorForBreach := true, reservedRentWorthCents := 300001, reasonableRentalValueWorthCents := 300000} == 1)

-- no agreement in lease (P01): remedy exists only if agreed in lease
#guard (recoverableCents {leaseAgreesToRemedy := false, terminatedByLessorForBreach := true, reservedRentWorthCents := 500000, reasonableRentalValueWorthCents := 300000} == 0)

-- not terminated for breach (P01): requires termination by lessor for lessee breach
#guard (recoverableCents {leaseAgreesToRemedy := true, terminatedByLessorForBreach := false, reservedRentWorthCents := 500000, reasonableRentalValueWorthCents := 300000} == 0)

-- real property, new lease (P04): real property lease not pre-July 1971
#guard (recoverableCents {kind := PropertyKind.real, leaseAgreesToRemedy := true, terminatedByLessorForBreach := true, reservedRentWorthCents := 500000, reasonableRentalValueWorthCents := 300000} == 0)

-- real property executed before 1971 (P04): P04(a) exception
#guard (recoverableCents {kind := PropertyKind.real, executedBeforeJuly1971 := true, leaseAgreesToRemedy := true, terminatedByLessorForBreach := true, reservedRentWorthCents := 500000, reasonableRentalValueWorthCents := 300000} == 200000)

-- real property terms fixed before 1971 (P04): P04(b) exception
#guard (recoverableCents {kind := PropertyKind.real, termsFixedBeforeJuly1971 := true, leaseAgreesToRemedy := true, terminatedByLessorForBreach := true, reservedRentWorthCents := 500000, reasonableRentalValueWorthCents := 300000} == 200000)

-- personal subject to Div 10 (P05): P05 excludes Div 10 leases
#guard (recoverableCents {subjectToCommercialCodeDiv10 := true, leaseAgreesToRemedy := true, terminatedByLessorForBreach := true, reservedRentWorthCents := 500000, reasonableRentalValueWorthCents := 300000} == 0)

-- old real lease but Div 10 (P04 P05): P05 excludes regardless
#guard (recoverableCents {kind := PropertyKind.real, executedBeforeJuly1971 := true, subjectToCommercialCodeDiv10 := true, leaseAgreesToRemedy := true, terminatedByLessorForBreach := true, reservedRentWorthCents := 500000, reasonableRentalValueWorthCents := 300000} == 0)

-- time limit missed (P03): right barred
#guard (recoverableCents {leaseAgreesToRemedy := true, terminatedByLessorForBreach := true, leaseHasTimeLimit := true, exercisedWithinTimeLimit := false, reservedRentWorthCents := 500000, reasonableRentalValueWorthCents := 300000} == 0)

-- time limit met (P03): exercised in time
#guard (recoverableCents {leaseAgreesToRemedy := true, terminatedByLessorForBreach := true, leaseHasTimeLimit := true, exercisedWithinTimeLimit := true, reservedRentWorthCents := 500000, reasonableRentalValueWorthCents := 300000} == 200000)

-- no time limit, flag false ignored (P03): no bar without agreed time limit
#guard (recoverableCents {leaseAgreesToRemedy := true, terminatedByLessorForBreach := true, leaseHasTimeLimit := false, exercisedWithinTimeLimit := false, reservedRentWorthCents := 500000, reasonableRentalValueWorthCents := 300000} == 200000)

-- defaults (P01): no agreement, no termination
#guard (recoverableCents {} == 0)

-- excluded: remedy applies (P02): election is binding and excludes other rent remedies
#guard (otherRentRemediesExcluded {leaseAgreesToRemedy := true, terminatedByLessorForBreach := true, reservedRentWorthCents := 500000, reasonableRentalValueWorthCents := 300000} == true)

-- excluded: Div 10 (P02 P05): section does not apply
#guard (otherRentRemediesExcluded {subjectToCommercialCodeDiv10 := true, leaseAgreesToRemedy := true, terminatedByLessorForBreach := true, reservedRentWorthCents := 500000, reasonableRentalValueWorthCents := 300000} == false)

-- excluded: new real lease (P02 P04): section does not apply
#guard (otherRentRemediesExcluded {kind := PropertyKind.real, leaseAgreesToRemedy := true, terminatedByLessorForBreach := true, reservedRentWorthCents := 500000, reasonableRentalValueWorthCents := 300000} == false)

-- excluded: no agreement (P02): no remedy to elect
#guard (otherRentRemediesExcluded {leaseAgreesToRemedy := false, terminatedByLessorForBreach := true, reservedRentWorthCents := 500000, reasonableRentalValueWorthCents := 300000} == false)

-- excluded: time limit missed (P02 P03): remedy barred, cannot be elected
#guard (otherRentRemediesExcluded {leaseAgreesToRemedy := true, terminatedByLessorForBreach := true, leaseHasTimeLimit := true, exercisedWithinTimeLimit := false, reservedRentWorthCents := 500000, reasonableRentalValueWorthCents := 300000} == false)

-- excluded: old real lease (P02 P04): section applies; election binding
#guard (otherRentRemediesExcluded {kind := PropertyKind.real, termsFixedBeforeJuly1971 := true, leaseAgreesToRemedy := true, terminatedByLessorForBreach := true, reservedRentWorthCents := 500000, reasonableRentalValueWorthCents := 300000} == true)

end CaliforniaLaw.CIV.S3308
