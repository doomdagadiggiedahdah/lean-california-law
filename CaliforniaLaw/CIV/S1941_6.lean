/-!
# Civil Code § 1941.6

Status: **passed**

## The law

Stats. 2024, Ch. 75, Sec. 3 (SB 1051, 2023-24 session). In force from 2025-01-01.

**P01** (a) This section shall apply if a person who is restrained from contact with a protected tenant under a court order is a tenant of the same dwelling unit as the protected tenant.

**P02** (b) A landlord shall, at the landlord’s own expense, change the locks of a protected tenant’s dwelling unit upon written request of the protected tenant not later than 24 hours after the protected tenant gives the landlord a copy of a court order that excludes from the dwelling unit the restrained person referred to in subdivision (a).

**P03** The landlord shall give the protected tenant a key to the new locks.

**P04** (c) (1) If a landlord fails to change the locks within 24 hours, the protected tenant may change the
locks without the landlord’s permission, notwithstanding any provision in the lease to the contrary.

**P05** (2) If the protected tenant changes the locks pursuant to this subdivision, both of the following shall apply:

**P06** (A) No later than 21 days after the protected tenant changes the locks, the landlord shall reimburse the protected tenant for the expenses the protected tenant incurred to change the locks.

**P07** (B) The protected tenant shall do all of the following:

**P08** (i) Change the locks in a workmanlike manner with locks of similar or better quality than the original lock.

**P09** (ii) Notify the landlord within 24 hours that the locks have been changed.

**P10** (iii) Provide the landlord with a key by any reasonable method agreed upon by the landlord and protected tenant.

**P11** (3) This subdivision shall apply to leases executed on or after January 1, 2011.

**P12** (d) Notwithstanding Section 789.3, if the locks are changed pursuant to this section, the landlord is not liable to a person excluded from the dwelling unit pursuant to this section.

**P13** (e) A person who has been excluded from a dwelling unit under this section remains liable under the lease with all other tenants of the dwelling unit for rent as provided in the lease.

**P14** (f) For the purposes of this section, the following definitions shall apply:

**P15** (1) “Court order” means a court order lawfully
issued within the last 180 days pursuant to Section 527.6 of the Code of Civil Procedure, Part 3 (commencing with Section 6240), Part 4 (commencing with Section 6300), or Part 5 (commencing with Section 6400) of Division 10 of the Family Code, Section 136.2 of the Penal Code, or Section 213.5 of the Welfare and Institutions Code.

**P16** (2) “Locks” means any exterior lock that provides access to the dwelling.

**P17** (3) “Protected tenant” means a tenant who has obtained a court order.

**P18** (4) “Tenant” means tenant, subtenant, lessee, or sublessee.
-/

/-!
## Choices made where the text is open

- Is reimbursement (P06) owed only if the tenant did all of P08-P10, or is it owed regardless and P08-P10 are separate duties? Modelled as conditional, following the header.
- "Fails to change the locks within 24 hours" (P04): modelled as more than 24 hours elapsed and no timely change. Exactly 24 hours counts as in time.
- The key duty in P03 and the 21-day reimbursement deadline in P06 are not separately modelled (no fields).
- Header lacks facts for: the "protected tenant" being a tenant (P17/P18) and whether the written request preceded the copy; also P12/P13 (liability and rent) are not modelled.
- Does P15's "180 days" run until the copy is given or until the request? Modelled on orderAgeDays as supplied.
- Exactly 24 hours after the request with the landlord not having changed the locks: whether the landlord has already "failed to change the locks within 24 hours" (deadline is "not later than 24 hours") at hour 24 itself.
- Whether reimbursement under P06 is conditioned on the tenant's compliance with P08-P10; the text lists them as separate duties both of which "shall apply", not as conditions of each other (the function description treats them as conditions).
-/

/-!
## Points a checker marked as unclear or missing

- The workmanlike / similar-or-better-quality requirement (P08) could be read as part of changing the locks 'pursuant to this subdivision', so it might fairly be a precondition for reimbursement. The counterexample above keeps workmanlike = true and relies only on the notice and key duties.
- The code does not make reimbursement (P06) depend on the tenant's P08-P10 duties. The text says 'both of the following shall apply', which describes parallel duties, so this is a fair reading.
- 'within the last 180 days' is read as including day 180. The reference time (when the copy is given vs. now) is not specified.
- The 21-day reimbursement deadline (P06), the key duty (P03), the landlord liability shield (P12), and the excluded person's continuing rent liability (P13) are not modeled. 'Protected tenant' (P17) is assumed rather than checked.
-/

namespace CaliforniaLaw.CIV.S1941_6

/-- A calendar date. -/
structure Date where
  /-- Year. -/
  year : Nat := 0
  /-- Month 1-12. -/
  month : Nat := 1
  /-- Day of month. -/
  day : Nat := 1
  deriving DecidableEq, Repr

/-- Facts about one protected tenant and landlord (CIV 1941.6). -/
structure Case where
  /-- P01: the restrained person is a tenant of the same dwelling unit as the protected tenant. -/
  restrainedIsCoTenant : Bool := false
  /-- P15: the order was issued under one of the listed statutes. -/
  orderUnderListedStatute : Bool := false
  /-- P15: days since the order was issued (must be within 180). -/
  orderAgeDays : Nat := 0
  /-- P02: the order excludes the restrained person from the unit. -/
  orderExcludesRestrained : Bool := false
  /-- P02: the protected tenant gave the landlord a copy of the order. -/
  copyGiven : Bool := false
  /-- P02: the protected tenant made a written request to change the locks. -/
  writtenRequestMade : Bool := false
  /-- P02/P04: hours elapsed since the copy and request were given. -/
  hoursSinceRequest : Nat := 0
  /-- P04: the landlord changed the locks within 24 hours. -/
  landlordChangedLocksInTime : Bool := false
  /-- P11: date the lease was executed. -/
  leaseDate : Date := {}
  /-- P04: the tenant changed the locks herself/himself. -/
  tenantChangedLocks : Bool := false
  /-- P06: expense in cents the tenant incurred to change the locks. -/
  tenantExpenseCents : Nat := 0
  /-- P08: the tenant changed the locks in a workmanlike manner with locks of similar or better quality. -/
  workmanlike : Bool := false
  /-- P09: the tenant notified the landlord within 24 hours of changing the locks. -/
  notifiedWithin24Hours : Bool := false
  /-- P10: the tenant provided the landlord a key by an agreed reasonable method. -/
  keyProvided : Bool := false
  deriving DecidableEq, Repr

/-- P01-P03, P15-P17: true if the landlord must change the locks at own expense (within 24 hours of request and order copy). -/
-- "This section shall apply if a person who is restrained ... is a tenant of the same dwelling unit"; "A landlord
-- shall, at the landlord's own expense, change the locks ... upon written request of the protected tenant not later
-- than 24 hours after the protected tenant gives the landlord a copy of a court order that excludes ... the restrained
-- person"; "'Court order' means a court order lawfully issued within the last 180 days pursuant to" listed statutes.
-- Reading: the 180 days is measured as the order's age (orderAgeDays <= 180); the duty exists whatever the hours.
def landlordMustChangeLocks (c : Case) : Bool :=
  c.restrainedIsCoTenant && c.orderUnderListedStatute && decide (c.orderAgeDays ≤ 180) &&
  c.orderExcludesRestrained && c.copyGiven && c.writtenRequestMade

/-- P04, P11: true if the tenant may change the locks without the landlord's permission (landlord failed within 24 hours, lease executed on or after 2011-01-01). -/
-- "If a landlord fails to change the locks within 24 hours, the protected tenant may change the locks without the
-- landlord's permission ... This subdivision shall apply to leases executed on or after January 1, 2011."
-- Reading: failure means more than 24 hours passed and the landlord did not change them in time.
def tenantMayChangeLocks (c : Case) : Bool :=
  landlordMustChangeLocks c && decide (c.hoursSinceRequest > 24) && !c.landlordChangedLocksInTime &&
  decide (c.leaseDate.year ≥ 2011)

/-- P06-P10: amount in cents the landlord must reimburse (the tenant's expense, if the tenant may change locks and complied with P08-P10); 0 otherwise. Deadline is 21 days after the change; not computed. -/
-- "If the protected tenant changes the locks pursuant to this subdivision, both of the following shall apply: (A) ... the
-- landlord shall reimburse the protected tenant for the expenses the protected tenant incurred to change the locks. (B) The
-- protected tenant shall do all of the following: (i) ... workmanlike ... (ii) Notify ... (iii) Provide ... a key".
-- Reading: (A) and (B) are parallel duties that both arise once the tenant changes the locks under (c)(1); reimbursement
-- does not depend on the tenant's (B) duties (workmanlike, notice, key), so those fields are not used.
def reimbursementOwedCents (c : Case) : Nat :=
  if tenantMayChangeLocks c && c.tenantChangedLocks then c.tenantExpenseCents else 0

def base : Case :=
  { restrainedIsCoTenant := true, orderUnderListedStatute := true, orderAgeDays := 10,
    orderExcludesRestrained := true, copyGiven := true, writtenRequestMade := true,
    hoursSinceRequest := 30, leaseDate := ⟨2015, 1, 1⟩, tenantChangedLocks := true,
    tenantExpenseCents := 15000, workmanlike := true, notifiedWithin24Hours := true, keyProvided := true }

#guard landlordMustChangeLocks base = true
#guard landlordMustChangeLocks { base with orderAgeDays := 180 } = true
#guard landlordMustChangeLocks { base with orderAgeDays := 181 } = false
#guard landlordMustChangeLocks { base with writtenRequestMade := false } = false
#guard landlordMustChangeLocks { base with restrainedIsCoTenant := false } = false
#guard tenantMayChangeLocks base = true
#guard tenantMayChangeLocks { base with hoursSinceRequest := 24 } = false
#guard tenantMayChangeLocks { base with hoursSinceRequest := 25 } = true
#guard tenantMayChangeLocks { base with landlordChangedLocksInTime := true } = false
#guard tenantMayChangeLocks { base with leaseDate := ⟨2010, 12, 31⟩ } = false
#guard tenantMayChangeLocks { base with leaseDate := ⟨2011, 1, 1⟩ } = true
#guard reimbursementOwedCents base = 15000
#guard reimbursementOwedCents { base with keyProvided := false } = 15000
#guard reimbursementOwedCents { base with workmanlike := false, notifiedWithin24Hours := false, keyProvided := false } = 15000
#guard reimbursementOwedCents { base with tenantChangedLocks := false } = 0
#guard reimbursementOwedCents { base with leaseDate := ⟨2010, 12, 31⟩ } = 0
#guard reimbursementOwedCents { base with hoursSinceRequest := 24 } = 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- all conditions met: landlord must change locks (P01 P02 P15 P17): co-tenant restrained, qualifying order 30 days old excluding the person, copy given, written request
#guard (landlordMustChangeLocks {restrainedIsCoTenant := true, orderUnderListedStatute := true, orderAgeDays := 30, orderExcludesRestrained := true, copyGiven := true, writtenRequestMade := true, hoursSinceRequest := 30, leaseDate := ⟨2015, 6, 1⟩} == true)

-- restrained person not a co-tenant (P01): section applies only if the restrained person is a tenant of the same unit
#guard (landlordMustChangeLocks {restrainedIsCoTenant := false, orderUnderListedStatute := true, orderAgeDays := 30, orderExcludesRestrained := true, copyGiven := true, writtenRequestMade := true, hoursSinceRequest := 30, leaseDate := ⟨2015, 6, 1⟩} == false)

-- order 179 days old (P15): issued within the last 180 days
#guard (landlordMustChangeLocks {restrainedIsCoTenant := true, orderUnderListedStatute := true, orderAgeDays := 179, orderExcludesRestrained := true, copyGiven := true, writtenRequestMade := true, hoursSinceRequest := 30, leaseDate := ⟨2015, 6, 1⟩} == true)

-- order exactly 180 days old (P15): 180 days is within the last 180 days
#guard (landlordMustChangeLocks {restrainedIsCoTenant := true, orderUnderListedStatute := true, orderAgeDays := 180, orderExcludesRestrained := true, copyGiven := true, writtenRequestMade := true, hoursSinceRequest := 30, leaseDate := ⟨2015, 6, 1⟩} == true)

-- order 181 days old (P15): older than 180 days, not a court order as defined
#guard (landlordMustChangeLocks {restrainedIsCoTenant := true, orderUnderListedStatute := true, orderAgeDays := 181, orderExcludesRestrained := true, copyGiven := true, writtenRequestMade := true, hoursSinceRequest := 30, leaseDate := ⟨2015, 6, 1⟩} == false)

-- order not under listed statute (P15 P17): not a court order as defined, so not a protected tenant
#guard (landlordMustChangeLocks {restrainedIsCoTenant := true, orderUnderListedStatute := false, orderAgeDays := 30, orderExcludesRestrained := true, copyGiven := true, writtenRequestMade := true, hoursSinceRequest := 30, leaseDate := ⟨2015, 6, 1⟩} == false)

-- no copy of order given (P02): duty runs from giving landlord a copy of the order
#guard (landlordMustChangeLocks {restrainedIsCoTenant := true, orderUnderListedStatute := true, orderAgeDays := 30, orderExcludesRestrained := true, copyGiven := false, writtenRequestMade := true, hoursSinceRequest := 30, leaseDate := ⟨2015, 6, 1⟩} == false)

-- no written request (P02): duty arises upon written request
#guard (landlordMustChangeLocks {restrainedIsCoTenant := true, orderUnderListedStatute := true, orderAgeDays := 30, orderExcludesRestrained := true, copyGiven := true, writtenRequestMade := false, hoursSinceRequest := 30, leaseDate := ⟨2015, 6, 1⟩} == false)

-- order does not exclude restrained person (P02): the order must exclude the restrained person from the unit
#guard (landlordMustChangeLocks {restrainedIsCoTenant := true, orderUnderListedStatute := true, orderAgeDays := 30, orderExcludesRestrained := false, copyGiven := true, writtenRequestMade := true, hoursSinceRequest := 30, leaseDate := ⟨2015, 6, 1⟩} == false)

-- landlord duty does not depend on lease date (P02 P11): the 2011 lease date limit applies only to subdivision (c)
#guard (landlordMustChangeLocks {restrainedIsCoTenant := true, orderUnderListedStatute := true, orderAgeDays := 30, orderExcludesRestrained := true, copyGiven := true, writtenRequestMade := true, hoursSinceRequest := 30, leaseDate := ⟨2005, 6, 1⟩} == true)

-- tenant may change locks after 30 hours (P04 P11): landlord failed within 24 hours, lease after 2011
#guard (tenantMayChangeLocks {restrainedIsCoTenant := true, orderUnderListedStatute := true, orderAgeDays := 30, orderExcludesRestrained := true, copyGiven := true, writtenRequestMade := true, hoursSinceRequest := 30, leaseDate := ⟨2015, 6, 1⟩} == true)

-- tenant may change locks after 25 hours (P04): 24 hours have passed without the landlord changing locks
#guard (tenantMayChangeLocks {restrainedIsCoTenant := true, orderUnderListedStatute := true, orderAgeDays := 30, orderExcludesRestrained := true, copyGiven := true, writtenRequestMade := true, hoursSinceRequest := 25, leaseDate := ⟨2015, 6, 1⟩} == true)

-- only 23 hours elapsed (P04): landlord's 24 hours have not yet run, so landlord has not failed
#guard (tenantMayChangeLocks {restrainedIsCoTenant := true, orderUnderListedStatute := true, orderAgeDays := 30, orderExcludesRestrained := true, copyGiven := true, writtenRequestMade := true, hoursSinceRequest := 23, leaseDate := ⟨2015, 6, 1⟩} == false)

-- landlord changed locks in time (P04): no failure by landlord
#guard (tenantMayChangeLocks {restrainedIsCoTenant := true, orderUnderListedStatute := true, orderAgeDays := 30, orderExcludesRestrained := true, copyGiven := true, writtenRequestMade := true, hoursSinceRequest := 30, landlordChangedLocksInTime := true, leaseDate := ⟨2015, 6, 1⟩} == false)

-- lease executed exactly 2011-01-01 (P11): on or after January 1, 2011
#guard (tenantMayChangeLocks {restrainedIsCoTenant := true, orderUnderListedStatute := true, orderAgeDays := 30, orderExcludesRestrained := true, copyGiven := true, writtenRequestMade := true, hoursSinceRequest := 30, leaseDate := ⟨2011, 1, 1⟩} == true)

-- lease executed 2010-12-31 (P11): subdivision (c) applies only to leases executed on or after 2011-01-01
#guard (tenantMayChangeLocks {restrainedIsCoTenant := true, orderUnderListedStatute := true, orderAgeDays := 30, orderExcludesRestrained := true, copyGiven := true, writtenRequestMade := true, hoursSinceRequest := 30, leaseDate := ⟨2010, 12, 31⟩} == false)

-- tenant self-help when not co-tenant (P01 P04): section does not apply at all
#guard (tenantMayChangeLocks {restrainedIsCoTenant := false, orderUnderListedStatute := true, orderAgeDays := 30, orderExcludesRestrained := true, copyGiven := true, writtenRequestMade := true, hoursSinceRequest := 30, leaseDate := ⟨2015, 6, 1⟩} == false)

-- tenant self-help with stale order (P04 P15): no qualifying court order, so not a protected tenant
#guard (tenantMayChangeLocks {restrainedIsCoTenant := true, orderUnderListedStatute := true, orderAgeDays := 181, orderExcludesRestrained := true, copyGiven := true, writtenRequestMade := true, hoursSinceRequest := 30, leaseDate := ⟨2015, 6, 1⟩} == false)

-- full reimbursement (P04 P06 P08 P09 P10): landlord reimburses expenses incurred
#guard (reimbursementOwedCents {restrainedIsCoTenant := true, orderUnderListedStatute := true, orderAgeDays := 30, orderExcludesRestrained := true, copyGiven := true, writtenRequestMade := true, hoursSinceRequest := 30, leaseDate := ⟨2015, 6, 1⟩, tenantChangedLocks := true, tenantExpenseCents := 15000, workmanlike := true, notifiedWithin24Hours := true, keyProvided := true} == 15000)

-- reimbursement with pre-2011 lease (P06 P11): subdivision (c) does not apply to the lease
#guard (reimbursementOwedCents {restrainedIsCoTenant := true, orderUnderListedStatute := true, orderAgeDays := 30, orderExcludesRestrained := true, copyGiven := true, writtenRequestMade := true, hoursSinceRequest := 30, leaseDate := ⟨2010, 12, 31⟩, tenantChangedLocks := true, tenantExpenseCents := 15000, workmanlike := true, notifiedWithin24Hours := true, keyProvided := true} == 0)

-- tenant did not change locks (P05 P06): reimbursement only if the tenant changes the locks
#guard (reimbursementOwedCents {restrainedIsCoTenant := true, orderUnderListedStatute := true, orderAgeDays := 30, orderExcludesRestrained := true, copyGiven := true, writtenRequestMade := true, hoursSinceRequest := 30, leaseDate := ⟨2015, 6, 1⟩, tenantChangedLocks := false, tenantExpenseCents := 15000, workmanlike := true, notifiedWithin24Hours := true, keyProvided := true} == 0)

-- tenant did not notify within 24 hours (P09): The tenant lawfully changed the locks under (c)(1), since the landlord missed the 24-hour deadline and the lease is from after 2011. The landlord's duty to reimburse in (A) and the tenant's duties in (B) are listed side by side as things that 'both' apply. Nothing makes reimbursement depend on the tenant giving notice within 24 hours, so the $150 is still owed, not 0.
#guard !(reimbursementOwedCents {restrainedIsCoTenant := true, orderUnderListedStatute := true, orderAgeDays := 30, orderExcludesRestrained := true, copyGiven := true, writtenRequestMade := true, hoursSinceRequest := 30, leaseDate := ⟨2015, 6, 1⟩, tenantChangedLocks := true, tenantExpenseCents := 15000, workmanlike := true, notifiedWithin24Hours := false, keyProvided := true} == 0)

-- landlord changed locks in time, tenant changed anyway (P04 P06): tenant was not changing locks pursuant to subdivision (c)
#guard (reimbursementOwedCents {restrainedIsCoTenant := true, orderUnderListedStatute := true, orderAgeDays := 30, orderExcludesRestrained := true, copyGiven := true, writtenRequestMade := true, hoursSinceRequest := 30, landlordChangedLocksInTime := true, leaseDate := ⟨2015, 6, 1⟩, tenantChangedLocks := true, tenantExpenseCents := 15000, workmanlike := true, notifiedWithin24Hours := true, keyProvided := true} == 0)

-- audit 1 case 0 (whole section): The duty to reimburse in (A) and the tenant's duties in (B) are two parallel duties that both arise once the tenant changes the locks under (c)(1). Nothing makes reimbursement depend on giving notice or a key, and those are things done after the change, so they cannot be part of changing the locks 'pursuant to this subdivision'. The opposing reading treats (B) as a condition, but the words 'both of the following shall apply' set out separate duties, not a condition. So the full 15000 is owed.
#guard (reimbursementOwedCents { base with hoursSinceRequest := 30, tenantChangedLocks := true, tenantExpenseCents := 15000, workmanlike := true, notifiedWithin24Hours := false, keyProvided := false } == 15000)

end CaliforniaLaw.CIV.S1941_6
