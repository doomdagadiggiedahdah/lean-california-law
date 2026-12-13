/-!
# Code of Civil Procedure § 1161.5

Status: **passed**

## The law

Stats. 1984, Ch. 174, Sec. 1. In force from between 1984-01-01 and 1986-01-01 (exact day not in files).

**P01** When the notice required by Section 1161 states that the lessor or the landlord may elect to declare the forfeiture of the lease or rental agreement, that declaration shall be nullified and the lease or rental agreement shall remain in effect if the lessee or tenant performs within three days after service of the notice or if the breach is waived by the lessor or the landlord after service of the notice.
-/

/-!
## Choices made where the text is open

- How "within three days after service" is counted (calendar days, whether day of service counts, weekends and holidays) is not stated here. I treated performance 0 to 3 days after service as in time.
- It is unclear whether the waiver must come before any declaration of forfeiture or whether it can come later. I allowed any waiver after service.
- "performs" is not defined (full cure or partial performance). It is a given yes/no input here.
-/

/-!
## Points a checker marked as unclear or missing

- 'within three days after service' is read as 0 to 3 whole days inclusive. That is a fair reading; how days are counted is left to other law.
-/

namespace CaliforniaLaw.CCP.S1161_5

/-- A landlord's notice under Section 1161 and the tenant's response (P01). -/
structure Case where
  /-- The notice required by Section 1161 states that the lessor or landlord may elect to declare forfeiture of the lease or rental agreement (P01). -/
  noticeStatesForfeitureElection : Bool := false
  /-- Whole days after service of the notice at which the tenant performed; none if tenant did not perform (P01). -/
  daysAfterServiceTenantPerformed : Option Nat := none
  /-- The lessor or landlord waived the breach after service of the notice (P01). -/
  breachWaivedAfterService : Bool := false
  deriving DecidableEq, Repr

/-- True if any declaration of forfeiture is nullified and the lease or rental agreement remains in effect: the notice states the
forfeiture election, and tenant performed within three days after service or the breach was waived after service (P01).
Does not cover how days are counted. -/
-- "When the notice required by Section 1161 states that the lessor or the landlord may elect to
-- declare the forfeiture of the lease or rental agreement, that declaration shall be nullified and
-- the lease or rental agreement shall remain in effect if the lessee or tenant performs within three
-- days after service of the notice or if the breach is waived by the lessor or the landlord after
-- service of the notice."
-- "within three days" is read as: performed 0 to 3 days after service, inclusive.
def forfeitureNullified (c : Case) : Bool :=
  let performed := (match c.daysAfterServiceTenantPerformed with
    | some d => decide (d ≤ 3)
    | none => false)
  c.noticeStatesForfeitureElection && (performed || c.breachWaivedAfterService)

#guard forfeitureNullified { noticeStatesForfeitureElection := true, daysAfterServiceTenantPerformed := some 3 } = true
#guard forfeitureNullified { noticeStatesForfeitureElection := true, daysAfterServiceTenantPerformed := some 4 } = false
#guard forfeitureNullified { noticeStatesForfeitureElection := true, daysAfterServiceTenantPerformed := some 2 } = true
#guard forfeitureNullified { noticeStatesForfeitureElection := true, daysAfterServiceTenantPerformed := some 0 } = true
#guard forfeitureNullified { noticeStatesForfeitureElection := true } = false
#guard forfeitureNullified { noticeStatesForfeitureElection := true, breachWaivedAfterService := true } = true
#guard forfeitureNullified { noticeStatesForfeitureElection := true, daysAfterServiceTenantPerformed := some 10, breachWaivedAfterService := true } = true
#guard forfeitureNullified { daysAfterServiceTenantPerformed := some 1 } = false
#guard forfeitureNullified { breachWaivedAfterService := true } = false
#guard forfeitureNullified { } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- no election in notice, performed day 1 (P01): rule only applies when notice states the forfeiture election
#guard (forfeitureNullified {noticeStatesForfeitureElection := false, daysAfterServiceTenantPerformed := some 1} == false)

-- no election, waived (P01): notice condition not met
#guard (forfeitureNullified {noticeStatesForfeitureElection := false, breachWaivedAfterService := true} == false)

-- no election, both (P01): notice condition not met
#guard (forfeitureNullified {noticeStatesForfeitureElection := false, daysAfterServiceTenantPerformed := some 0, breachWaivedAfterService := true} == false)

-- election, no performance, no waiver (P01): neither cure happened
#guard (forfeitureNullified {noticeStatesForfeitureElection := true} == false)

-- performed day 0 (P01): within three days
#guard (forfeitureNullified {noticeStatesForfeitureElection := true, daysAfterServiceTenantPerformed := some 0} == true)

-- performed day 1 (P01): within three days
#guard (forfeitureNullified {noticeStatesForfeitureElection := true, daysAfterServiceTenantPerformed := some 1} == true)

-- performed day 2 (P01): within three days
#guard (forfeitureNullified {noticeStatesForfeitureElection := true, daysAfterServiceTenantPerformed := some 2} == true)

-- performed day 3 (P01): at the limit, still within three days
#guard (forfeitureNullified {noticeStatesForfeitureElection := true, daysAfterServiceTenantPerformed := some 3} == true)

-- performed day 4 (P01): past three days, no waiver
#guard (forfeitureNullified {noticeStatesForfeitureElection := true, daysAfterServiceTenantPerformed := some 4} == false)

-- performed day 10 (P01): past three days
#guard (forfeitureNullified {noticeStatesForfeitureElection := true, daysAfterServiceTenantPerformed := some 10} == false)

-- waived, no performance (P01): breach waived after service
#guard (forfeitureNullified {noticeStatesForfeitureElection := true, breachWaivedAfterService := true} == true)

-- late performance but waived (P01): waiver alone suffices
#guard (forfeitureNullified {noticeStatesForfeitureElection := true, daysAfterServiceTenantPerformed := some 4, breachWaivedAfterService := true} == true)

-- timely and waived (P01): either cure suffices
#guard (forfeitureNullified {noticeStatesForfeitureElection := true, daysAfterServiceTenantPerformed := some 2, breachWaivedAfterService := true} == true)

end CaliforniaLaw.CCP.S1161_5
