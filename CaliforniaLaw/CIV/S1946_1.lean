/-!
# Civil Code § 1946.1

Status: **passed**

## The law

Stats. 2024, Ch. 1015, Sec. 3.5 (SB 1103, 2023-24 session). In force from 2025-01-01.

**P01** (a) Notwithstanding Section 1946, a hiring of residential real property or commercial real property by a qualified commercial tenant for a term not specified by the parties, is deemed to be renewed as stated in Section 1945, at the end of the term implied by law unless one of the parties gives written notice to the other of the party’s intention to terminate the tenancy, as provided in this section.

**P02** (b) An owner of a residential dwelling or commercial real property hired by a qualified commercial tenant giving notice pursuant to this section shall give notice at least 60 days prior to the proposed date of termination.

**P03** A tenant giving notice pursuant to this section shall give notice for a period at least as long as the term of the periodic tenancy prior to the
proposed date of termination.

**P04** (c) Notwithstanding subdivision (b), an owner of a residential dwelling or commercial real property hired by a qualified commercial tenant giving notice pursuant to this section shall give notice at least 30 days prior to the proposed date of termination if a tenant or resident has resided in the dwelling or occupied the property for less than one year.

**P05** (d) Notwithstanding subdivision (b), an owner of a residential dwelling giving notice pursuant to this section shall give notice at least 30 days prior to the proposed date of termination if all of the following apply:

**P06** (1) The dwelling or unit is alienable separate from the title to any other dwelling unit.

**P07** (2) The owner has contracted to sell the dwelling or unit to a bona
fide purchaser for value, and has established an escrow with a title insurer or an underwritten title company, as defined in Sections 12340.4 and 12340.5 of the Insurance Code, respectively, a licensed escrow agent, as defined in Sections 17004 and 17200 of the Financial Code, or a licensed real estate broker, as defined in Section 10131 of the Business and Professions Code.

**P08** (3) The purchaser is a natural person or persons.

**P09** (4) The notice is given no more than 120 days after the escrow has been established.

**P10** (5) Notice was not previously given to the tenant pursuant to this section.

**P11** (6) The purchaser in good faith intends to reside in the property for at least one full year after the termination of the tenancy.

**P12** (e) After an owner has given notice of the owner’s intention to terminate the tenancy pursuant to this section, a tenant may also give notice of the tenant’s intention to terminate the tenancy pursuant to this section, provided that the tenant’s notice is for a period at least as long as the term of the periodic tenancy and the proposed date of termination occurs before the owner’s proposed date of termination.

**P13** (f) The notices required by this section shall be given in the manner prescribed in Section 1162 of the Code of Civil Procedure or by sending a copy by certified or registered mail.

**P14** (g) This section may not be construed to affect the authority of a public entity that otherwise exists to regulate or monitor the basis for eviction.

**P15** (h) A notice given by
an owner pursuant to this section shall contain, in substantially the same form, the following:
“State law permits former tenants to reclaim abandoned personal property left at the former address of the tenant, subject to certain conditions.

**P16** You may or may not be able to reclaim property without incurring additional costs, depending on the cost of storing the property and the length of time before it is reclaimed.

**P17** In general, these costs will be lower the sooner you contact your former landlord after being notified that property belonging to you was left behind after you moved out.”

**P18** (i) A landlord or its agent shall not charge a tenant a fee for serving, posting, or otherwise delivering any notice, as described in this section.

**P19** (j) A landlord of a
commercial real property shall include in the notice required by this section information on the provisions of this section.

**P20** (k) For the purposes of this section, the following definitions apply:

**P21** (1) “Commercial real property” means all real property in this state, except dwelling units subject to this chapter, mobilehomes as defined in Section 798.3, and recreational vehicles as defined in Section 799.29.

**P22** (2) “Microenterprise” has the same meaning as that term is defined in subdivision (a) of Section 18000 of the Business and Professions Code.

**P23** (3) “Nonprofit organization” means any private, nonprofit organization that qualifies under Section 501(c)(3) of the United States Internal Revenue Code of 1986.

**P24** (4) “Qualified commercial tenant” means a tenant of commercial real property that meets both of the following requirements:

**P25** (A) The tenant is a microenterprise, a restaurant with fewer than 10 employees, or a nonprofit organization with fewer than 20 employees.

**P26** (B) (i) Subject to clause (ii), the tenant has provided the landlord, within the previous 12 months, a written notice that the tenant is a qualified commercial tenant and a self-attestation regarding the number of employees, at such time the protections under this section come into place.

**P27** (ii) Unless the tenancy is from week to week, month to month, or other period less than a month, the tenant provided the notice and self-attestation described in clause (i) before or upon
execution of the lease, and annually thereafter, at such time the protections under this section come into place.
-/

/-!
## Choices made where the text is open

- P04 "a tenant or resident has resided ... for less than one year": I read it as ANY listed occupant (not all, not only the lead tenant). Is that right?
- P04 one year: an occupant who started exactly one year before the notice date has NOT resided less than one year (60 days applies). Confirm.
- P26(i) "within the previous 12 months": I count a notice dated exactly 12 months before the notice date as within. Confirm.
- P27: I treat `months 1` as month to month (exempt from the annual-renewal rule); only `months n` for n of 2 or more needs notice before/at lease and annual renewal. Also, P27 is applied as: every period of a month or more needs both facts true.
- P02/P04: a rented mobilehome or RV that counts as residential real property (per the case flag) is not a "residential dwelling" in the text. I still give it 60 days (30 under P04) and no sale exception (P05 says "residential dwelling"). Confirm.
- P05-P11: "dwelling or unit" in the sale exception is applied only to property kind residentialDwelling.
- P09: "no more than 120 days after the escrow" is applied as days <= 120 (120 qualifies, 121 does not).
- P12: tenantMinNotice covers only the length. The rule that the tenant's date must fall before the owner's proposed date is not modelled, since the header does not carry the dates.
- P01/P27: a tenancy with a specified term (termNotSpecified false) is treated as outside the section.
- Header: the section does not say how the period is compared for a tenant whose lease is "months n" with n = 1; header has no separate case, so see P27 above.
- Occupancy of exactly one year (P04): whether "less than one year" is counted by calendar anniversary or by number of days (e.g. 365 days across a leap year).
- Several occupants, some there less than a year and some longer (P04, "a tenant or resident"): does one recent occupant bring the notice down to 30 days, or must every occupant be recent?
- No occupant start dates given (P04): the section gives no way to tell how long anyone has been there.
- Qualified-commercial-tenant notice given exactly 12 months before the termination notice (P26, "within the previous 12 months").
- Mobilehome/RV marked as residential real property (P01, P02): whether its owner counts as "an owner of a residential dwelling" for the 60/30-day rules and the sale exception.
- P26/P27 "at such time the protections under this section come into place": whether protection starts only once the qualified-tenant notice is given, and what that means for an owner's notice given before it.
- P27 "annually thereafter": whether `qualifiedNoticeRenewedAnnually` is needed when the lease is less than a year old.
- P25 with a tenant that fits more than one kind (e.g. a restaurant with 15 employees that is also a nonprofit): the plain "or" suggests any one branch is enough, but the section does not deal with mixed status directly.
-/

/-!
## Points a checker marked as unclear or missing

- P12 (tenant counter-notice after an owner's notice must end before the owner's proposed termination date) is not modeled; tenantMinNotice gives only the P03 length. The docstring says so openly.
- P13 (delivery method), P15-P17 (required abandoned-property statement), P18 (no fee for serving notice) and P19 (commercial notice must describe this section) are not modeled. A notice that fails these can still be invalid even though ownerMinNoticeDays returns a number.
- RentalPeriod.otherDays d is documented as 'shorter than a month', but nothing enforces it. A value such as otherDays 60 is a period of at least a month, yet periodNeedsAnnual returns false, which skips the P27 annual-notice requirement. That input breaks the type's stated meaning, so I did not count it as a counterexample.
- if occupantStartDates is empty, shortOccupancy is false and the owner gets 60 days. This depends on the caller listing every tenant and resident.
-/

namespace CaliforniaLaw.CIV.S1946_1

/-- A calendar date (Gregorian). Used where the section counts months or years (P04, P26). -/
structure Date where
  /-- Four-digit year, e.g. 2025. -/
  year : Nat := 0
  /-- Month number 1-12. -/
  month : Nat := 1
  /-- Day of month 1-31. -/
  day : Nat := 1
  deriving DecidableEq, Repr

/-- Kind of property hired (P01, P21). -/
inductive PropertyKind where
  /-- A residential dwelling / dwelling unit subject to the chapter (P01, P02, P05). -/
  | residentialDwelling
  /-- "Commercial real property" (P21): any real property in California that is not a
      dwelling unit subject to the chapter, a mobilehome (CIV 798.3) or a recreational vehicle (CIV 799.29). -/
  | commercialRealProperty
  /-- A mobilehome or recreational vehicle. P21 only excludes these from "commercial real property".
      The section does NOT say whether a rented one is "residential real property" under P01; that is
      recorded separately in `Case.mobilehomeOrRVIsResidentialRealProperty`. -/
  | mobilehomeOrRV
  deriving DecidableEq, Repr

/-- Length of the rental period of the periodic tenancy, i.e. "the term of the periodic tenancy" (P03, P12, P26, P27).
    Kept as a unit and a count, not a fixed day count, because a calendar month is not a fixed number of days. -/
inductive RentalPeriod where
  /-- Week to week (7 days; less than a month, P27). -/
  | weekToWeek
  /-- Month to month (one calendar month, P27). -/
  | monthToMonth
  /-- Some other fixed period shorter than a month, in days (P27). -/
  | otherDays (days : Nat)
  /-- A period of the given number of calendar months, 2 or more (e.g. 12 for year to year); not less than a month (P27). -/
  | months (n : Nat)
  deriving DecidableEq, Repr

/-- A length of notice: either a number of days or a number of calendar months. -/
inductive NoticeLength where
  /-- This many days. -/
  | days (n : Nat)
  /-- This many full calendar months. -/
  | months (n : Nat)
  deriving DecidableEq, Repr

/-- Who gives the termination notice being asked about. -/
inductive Giver where
  /-- The owner/landlord (P02, P04, P05). -/
  | owner
  /-- The tenant (P03, P12). -/
  | tenant
  deriving DecidableEq, Repr

/-- Facts for the owner's sale-to-purchaser exception, subdivision (d) (P05-P11). Only matters for a residential dwelling. -/
structure SaleFacts where
  /-- P06: the dwelling or unit is alienable separate from the title to any other dwelling unit. -/
  separatelyAlienable : Bool := false
  /-- P07: the owner has contracted to sell the dwelling to a bona fide purchaser for value. -/
  contractedToSellToBonaFidePurchaser : Bool := false
  /-- P07: an escrow has been established with a title insurer, underwritten title company,
      licensed escrow agent, or licensed real estate broker (as defined in the cited codes; yes/no). -/
  escrowEstablishedWithQualifiedEntity : Bool := false
  /-- P08: the purchaser is a natural person or persons. -/
  purchaserIsNaturalPerson : Bool := false
  /-- P09: whole days from establishing the escrow to the day notice is given. -/
  daysFromEscrowToNotice : Nat := 0
  /-- P10: notice was previously given to the tenant pursuant to this section. -/
  noticePreviouslyGiven : Bool := false
  /-- P11: the purchaser in good faith intends to reside in the property at least one full year after the tenancy ends. -/
  purchaserIntendsToResideOneYear : Bool := false
  deriving DecidableEq, Repr

/-- The facts of one tenancy and one termination notice. -/
structure Case where
  /-- Who is giving the notice (owner or tenant). -/
  giver : Giver := Giver.owner
  /-- Kind of property (P01, P21). -/
  property : PropertyKind := PropertyKind.residentialDwelling
  /-- Only used when `property = mobilehomeOrRV`: yes/no, whether that rented mobilehome/RV counts as
      "residential real property" under P01 (the section leaves this open; decided outside it). -/
  mobilehomeOrRVIsResidentialRealProperty : Bool := false
  /-- True if the parties did NOT specify a term, i.e. a periodic hiring (P01). -/
  termNotSpecified : Bool := true
  /-- The rental period of the periodic tenancy; this is the only record of "the term of the periodic tenancy" (P03, P12, P27). -/
  period : RentalPeriod := RentalPeriod.monthToMonth
  /-- P25, P22: the tenant meets the Bus. & Prof. Code 18000(a) definition of "microenterprise" (defined elsewhere; yes/no).
      Independent of the next two fields: a tenant can be several of these at once. -/
  tenantIsMicroenterprise : Bool := false
  /-- P25: the tenant is a restaurant. Independent of the other kind fields. -/
  tenantIsRestaurant : Bool := false
  /-- P25, P23: the tenant is a private nonprofit qualifying under IRC 501(c)(3). Independent of the other kind fields. -/
  tenantIsNonprofit501c3 : Bool := false
  /-- P25: the tenant's ACTUAL number of employees on the date the termination notice is given
      (not the number in any earlier self-attestation). -/
  tenantEmployees : Nat := 0
  /-- P26(i): the dates of EVERY written notice of qualified-commercial-tenant status with self-attestation of
      employee count that the tenant gave the landlord (empty if none). The 12-month test looks at whether any is
      within 12 months before `noticeDate`. -/
  qualifiedNoticeDates : List Date := []
  /-- P27: the first such notice and self-attestation was given before or upon execution of the lease. -/
  qualifiedNoticeBeforeOrAtLease : Bool := false
  /-- P27: the notice and self-attestation has been renewed annually since the lease. -/
  qualifiedNoticeRenewedAnnually : Bool := false
  /-- Date the termination notice is given. -/
  noticeDate : Date := {}
  /-- P04: the date each tenant or resident began residing in or occupying the property, one entry per
      tenant or resident currently there (include roommates and other residents, not only the lead tenant).
      The section says "a tenant or resident", so the rule writer decides how to combine them. -/
  occupantStartDates : List Date := []
  /-- Facts for the owner's sale exception (P05-P11). -/
  sale : SaleFacts := {}
  deriving DecidableEq, Repr

/-- Helper: a date as a number that orders dates (year, then month, then day). -/
def dateKey (d : Date) : Nat := d.year * 10000 + d.month * 100 + d.day

/-- Helper: the same month and day one year earlier, as a `dateKey`-style number. -/
def yearAgoKey (d : Date) : Nat := (d.year - 1) * 10000 + d.month * 100 + d.day

/-- P26(i): "within the previous 12 months, a written notice ... and a self-attestation".
    Plainest reading: some notice dated on or after the same day one year before the notice date,
    and not after the notice date. Exactly 12 months earlier counts (the open points above). -/
def noticeWithin12Months (c : Case) : Bool :=
  c.qualifiedNoticeDates.any (fun d =>
    decide (yearAgoKey c.noticeDate ≤ dateKey d) && decide (dateKey d ≤ dateKey c.noticeDate))

/-- P27: "Unless the tenancy is from week to week, month to month, or other period less than a month".
    Only a period of two or more months needs the before-or-at-lease and annual notices.
    `months 1` is treated as month to month. -/
def periodNeedsAnnual (p : RentalPeriod) : Bool :=
  match p with
  | RentalPeriod.weekToWeek => false
  | RentalPeriod.monthToMonth => false
  | RentalPeriod.otherDays _ => false
  | RentalPeriod.months n => decide (2 ≤ n)

/-- P24: "'Qualified commercial tenant' means a tenant of commercial real property that meets both of the following requirements".
    P25 (A): "The tenant is a microenterprise, a restaurant with fewer than 10 employees, or a nonprofit
    organization with fewer than 20 employees." (P22, P23 give the microenterprise and nonprofit meanings; they come in as facts.)
    The employee limits attach to the restaurant and the nonprofit only, not to the microenterprise.
    P26 (B)(i): "within the previous 12 months, a written notice ... and a self-attestation".
    P27 (B)(ii): "Unless the tenancy is from week to week, month to month, or other period less than a month,
    the tenant provided the notice and self-attestation ... before or upon execution of the lease, and annually thereafter." -/
def qualifiedCommercialTenant (c : Case) : Bool :=
  let kindOk :=
    c.tenantIsMicroenterprise
    || (c.tenantIsRestaurant && decide (c.tenantEmployees < 10))
    || (c.tenantIsNonprofit501c3 && decide (c.tenantEmployees < 20))
  let clauseI := noticeWithin12Months c
  let clauseII :=
    !(periodNeedsAnnual c.period)
    || (c.qualifiedNoticeBeforeOrAtLease && c.qualifiedNoticeRenewedAnnually)
  kindOk && clauseI && clauseII

/-- P04: "if a tenant or resident has resided in the dwelling or occupied the property for less than one year."
    Plainest reading: ANY listed occupant who began after the same day one year before the notice date.
    Exactly one year is not "less than one year" (the open points above). -/
def shortOccupancy (c : Case) : Bool :=
  c.occupantStartDates.any (fun d => decide (yearAgoKey c.noticeDate < dateKey d))

/-- P05-P11: "(d) ... an owner of a residential dwelling ... at least 30 days ... if all of the following apply:
    (1) alienable separate ... (2) contracted to sell to a bona fide purchaser for value, and has established an escrow
    with [qualified entity] (3) The purchaser is a natural person or persons. (4) The notice is given no more than
    120 days after the escrow has been established. (5) Notice was not previously given to the tenant pursuant to
    this section. (6) The purchaser in good faith intends to reside in the property for at least one full year
    after the termination of the tenancy." Only for property kind residentialDwelling. -/
def saleExceptionApplies (c : Case) : Bool :=
  match c.property with
  | PropertyKind.residentialDwelling =>
    c.sale.separatelyAlienable
    && c.sale.contractedToSellToBonaFidePurchaser
    && c.sale.escrowEstablishedWithQualifiedEntity
    && c.sale.purchaserIsNaturalPerson
    && decide (c.sale.daysFromEscrowToNotice ≤ 120)
    && !c.sale.noticePreviouslyGiven
    && c.sale.purchaserIntendsToResideOneYear
  | _ => false

/-- Does this section's notice rule govern the hiring (P01, P24-P27)? True if the hiring is a periodic tenancy
    of residential real property or of commercial real property by a qualified commercial tenant, with the
    qualification conditions met as of the notice date. It does NOT cover notice form, delivery (P13), or fees (P18). -/
-- P01: "a hiring of residential real property or commercial real property by a qualified commercial tenant
-- for a term not specified by the parties". P21: commercial real property excludes dwelling units,
-- mobilehomes and RVs; a mobilehome/RV counts only if the case flag says it is residential real property.
def sectionApplies (c : Case) : Bool :=
  c.termNotSpecified &&
  (match c.property with
   | PropertyKind.residentialDwelling => true
   | PropertyKind.mobilehomeOrRV => c.mobilehomeOrRVIsResidentialRealProperty
   | PropertyKind.commercialRealProperty => qualifiedCommercialTenant c)

/-- Minimum number of whole days before the proposed termination date that the OWNER's notice must be given
    (P02: 60; P04: 30; P05-P11: 30). `none` if the section's owner-notice rule does not apply or the giver is the tenant.
    It does NOT cover notice content (P15, P19), delivery method (P13), or local-law limits (P14). -/
-- P02: "shall give notice at least 60 days prior to the proposed date of termination."
-- P04: "Notwithstanding subdivision (b) ... at least 30 days ... if a tenant or resident has resided ... less than one year."
-- P05: "Notwithstanding subdivision (b) ... at least 30 days ... if all of the following apply".
-- The two exceptions are each enough on their own (separate "notwithstanding" subdivisions).
def ownerMinNoticeDays (c : Case) : Option Nat :=
  match c.giver with
  | Giver.tenant => none
  | Giver.owner =>
    if sectionApplies c then
      if shortOccupancy c || saleExceptionApplies c then some 30 else some 60
    else none

/-- Minimum length of the TENANT's notice before the proposed termination date (P03, P12): at least as long
    as the term of the periodic tenancy, in the same unit as `period` (weekToWeek = days 7, monthToMonth = months 1,
    otherDays d = days d, months n = months n). `none` if the section does not apply or the giver is the owner.
    It does NOT cover the P12 requirement about the owner's proposed date, or delivery (P13). -/
-- P03: "A tenant giving notice pursuant to this section shall give notice for a period at least as long
-- as the term of the periodic tenancy prior to the proposed date of termination."
def tenantMinNotice (c : Case) : Option NoticeLength :=
  match c.giver with
  | Giver.owner => none
  | Giver.tenant =>
    if sectionApplies c then
      match c.period with
      | RentalPeriod.weekToWeek => some (NoticeLength.days 7)
      | RentalPeriod.monthToMonth => some (NoticeLength.months 1)
      | RentalPeriod.otherDays d => some (NoticeLength.days d)
      | RentalPeriod.months n => some (NoticeLength.months n)
    else none

-- Tests

/-- Test helper: build a date. -/
def dt (y m d : Nat) : Date := { year := y, month := m, day := d }

/-- Test helper: a commercial case with the notice on 2025-06-15 and one qualified notice date. -/
def comm (nd : Date) : Case :=
  { property := PropertyKind.commercialRealProperty, tenantIsMicroenterprise := true,
    noticeDate := dt 2025 6 15, qualifiedNoticeDates := [nd] }

/-- Test helper: a residential case with a sale and the given days since escrow. -/
def saleCase (n : Nat) : Case :=
  { noticeDate := dt 2025 6 15,
    sale := { separatelyAlienable := true, contractedToSellToBonaFidePurchaser := true,
              escrowEstablishedWithQualifiedEntity := true, purchaserIsNaturalPerson := true,
              daysFromEscrowToNotice := n, noticePreviouslyGiven := false,
              purchaserIntendsToResideOneYear := true } }

-- Plain residential, no occupants listed: 60 days.
#guard ownerMinNoticeDays { noticeDate := dt 2025 6 15 } = some 60

-- Occupant for exactly one year: still 60.
#guard ownerMinNoticeDays { noticeDate := dt 2025 6 15, occupantStartDates := [dt 2024 6 15] } = some 60

-- Occupant one day short of a year: 30.
#guard ownerMinNoticeDays { noticeDate := dt 2025 6 15, occupantStartDates := [dt 2024 6 16] } = some 30

-- Sale exception at exactly 120 days: 30.
#guard ownerMinNoticeDays (saleCase 120) = some 30

-- Sale exception at 121 days: back to 60.
#guard ownerMinNoticeDays (saleCase 121) = some 60

-- Commercial microenterprise, notice exactly 12 months before: qualifies, 60 days.
#guard ownerMinNoticeDays (comm (dt 2024 6 15)) = some 60

-- Same, notice one day older than 12 months: section does not apply.
#guard ownerMinNoticeDays (comm (dt 2024 6 14)) = none

-- Restaurant: 9 employees qualifies, 10 does not.
#guard sectionApplies { comm (dt 2025 1 1) with tenantIsMicroenterprise := false, tenantIsRestaurant := true, tenantEmployees := 9 } = true
#guard sectionApplies { comm (dt 2025 1 1) with tenantIsMicroenterprise := false, tenantIsRestaurant := true, tenantEmployees := 10 } = false

-- Nonprofit: 19 qualifies, 20 does not.
#guard sectionApplies { comm (dt 2025 1 1) with tenantIsMicroenterprise := false, tenantIsNonprofit501c3 := true, tenantEmployees := 19 } = true
#guard sectionApplies { comm (dt 2025 1 1) with tenantIsMicroenterprise := false, tenantIsNonprofit501c3 := true, tenantEmployees := 20 } = false

-- Year-to-year commercial lease needs before-or-at-lease and annual notices.
#guard sectionApplies { comm (dt 2025 1 1) with period := RentalPeriod.months 12 } = false
#guard sectionApplies { comm (dt 2025 1 1) with period := RentalPeriod.months 12, qualifiedNoticeBeforeOrAtLease := true, qualifiedNoticeRenewedAnnually := true } = true

-- Tenant notice lengths.
#guard tenantMinNotice ({ giver := Giver.tenant, period := RentalPeriod.weekToWeek } : Case) = some (NoticeLength.days 7)
#guard tenantMinNotice ({ giver := Giver.tenant, period := RentalPeriod.months 12 } : Case) = some (NoticeLength.months 12)
#guard tenantMinNotice ({ giver := Giver.owner } : Case) = none

-- Mobilehome not treated as residential: section does not apply.
#guard sectionApplies ({ property := PropertyKind.mobilehomeOrRV } : Case) = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- residential periodic tenancy applies (P01): hiring of residential real property for a term not specified
#guard (sectionApplies ({occupantStartDates := [⟨2020, 1, 1⟩], noticeDate := ⟨2025, 6, 1⟩} : Case) == true)

-- residential fixed term does not apply (P01): P01 covers only hirings for a term not specified by the parties
#guard (sectionApplies ({termNotSpecified := false, occupantStartDates := [⟨2020, 1, 1⟩], noticeDate := ⟨2025, 6, 1⟩} : Case) == false)

-- commercial microenterprise with recent notice applies (P01 P21 P24 P25 P26): microenterprise, notice 3 months before, month to month so clause (ii) excluded
#guard (sectionApplies ({property := PropertyKind.commercialRealProperty, tenantIsMicroenterprise := true, qualifiedNoticeDates := [⟨2025, 3, 1⟩], noticeDate := ⟨2025, 6, 1⟩, occupantStartDates := [⟨2020, 1, 1⟩]} : Case) == true)

-- commercial tenant of no listed kind (P24 P25): not a microenterprise, restaurant or nonprofit, so not a qualified commercial tenant
#guard (sectionApplies ({property := PropertyKind.commercialRealProperty, qualifiedNoticeDates := [⟨2025, 3, 1⟩], noticeDate := ⟨2025, 6, 1⟩, occupantStartDates := [⟨2020, 1, 1⟩]} : Case) == false)

-- restaurant 9 employees (P25): fewer than 10 employees
#guard (sectionApplies ({property := PropertyKind.commercialRealProperty, tenantIsRestaurant := true, tenantEmployees := 9, qualifiedNoticeDates := [⟨2025, 3, 1⟩], noticeDate := ⟨2025, 6, 1⟩, occupantStartDates := [⟨2020, 1, 1⟩]} : Case) == true)

-- restaurant 10 employees (P25): 10 is not fewer than 10
#guard (sectionApplies ({property := PropertyKind.commercialRealProperty, tenantIsRestaurant := true, tenantEmployees := 10, qualifiedNoticeDates := [⟨2025, 3, 1⟩], noticeDate := ⟨2025, 6, 1⟩, occupantStartDates := [⟨2020, 1, 1⟩]} : Case) == false)

-- nonprofit 19 employees (P23 P25): fewer than 20 employees
#guard (sectionApplies ({property := PropertyKind.commercialRealProperty, tenantIsNonprofit501c3 := true, tenantEmployees := 19, qualifiedNoticeDates := [⟨2025, 3, 1⟩], noticeDate := ⟨2025, 6, 1⟩, occupantStartDates := [⟨2020, 1, 1⟩]} : Case) == true)

-- nonprofit 20 employees (P23 P25): 20 is not fewer than 20
#guard (sectionApplies ({property := PropertyKind.commercialRealProperty, tenantIsNonprofit501c3 := true, tenantEmployees := 20, qualifiedNoticeDates := [⟨2025, 3, 1⟩], noticeDate := ⟨2025, 6, 1⟩, occupantStartDates := [⟨2020, 1, 1⟩]} : Case) == false)

-- commercial qualified notice 17 months old (P26): not within the previous 12 months
#guard (sectionApplies ({property := PropertyKind.commercialRealProperty, tenantIsMicroenterprise := true, qualifiedNoticeDates := [⟨2024, 1, 1⟩], noticeDate := ⟨2025, 6, 1⟩, occupantStartDates := [⟨2020, 1, 1⟩]} : Case) == false)

-- year-to-year commercial with lease and annual notices (P26 P27): period not less than a month and clause (ii) met
#guard (sectionApplies ({property := PropertyKind.commercialRealProperty, period := RentalPeriod.months 12, tenantIsMicroenterprise := true, qualifiedNoticeDates := [⟨2025, 3, 1⟩], qualifiedNoticeBeforeOrAtLease := true, qualifiedNoticeRenewedAnnually := true, noticeDate := ⟨2025, 6, 1⟩, occupantStartDates := [⟨2020, 1, 1⟩]} : Case) == true)

-- year-to-year commercial without notice at lease (P27): clause (ii) needs notice before or upon execution of the lease
#guard (sectionApplies ({property := PropertyKind.commercialRealProperty, period := RentalPeriod.months 12, tenantIsMicroenterprise := true, qualifiedNoticeDates := [⟨2025, 3, 1⟩], qualifiedNoticeBeforeOrAtLease := false, qualifiedNoticeRenewedAnnually := true, noticeDate := ⟨2025, 6, 1⟩, occupantStartDates := [⟨2020, 1, 1⟩]} : Case) == false)

-- owner residential over one year (P02 P04): resided one year and one day, so 60 days
#guard (ownerMinNoticeDays ({occupantStartDates := [⟨2024, 5, 31⟩], noticeDate := ⟨2025, 6, 1⟩} : Case) == some 60)

-- owner residential one day under a year (P04): resided less than one year
#guard (ownerMinNoticeDays ({occupantStartDates := [⟨2024, 6, 2⟩], noticeDate := ⟨2025, 6, 1⟩} : Case) == some 30)

-- owner commercial qualified under one year (P04): occupied less than one year
#guard (ownerMinNoticeDays ({property := PropertyKind.commercialRealProperty, tenantIsMicroenterprise := true, qualifiedNoticeDates := [⟨2025, 3, 1⟩], noticeDate := ⟨2025, 6, 1⟩, occupantStartDates := [⟨2025, 1, 1⟩]} : Case) == some 30)

-- ownerMinNoticeDays when tenant gives (P02 P03): giver is the tenant
#guard (ownerMinNoticeDays ({giver := Giver.tenant, occupantStartDates := [⟨2020, 1, 1⟩], noticeDate := ⟨2025, 6, 1⟩} : Case) == (none : Option Nat))

-- sale exception all met, escrow 120 days (P05 P06 P07 P08 P09 P10 P11): no more than 120 days after escrow, all conditions met
#guard (ownerMinNoticeDays ({occupantStartDates := [⟨2020, 1, 1⟩], noticeDate := ⟨2025, 6, 1⟩, sale := {separatelyAlienable := true, contractedToSellToBonaFidePurchaser := true, escrowEstablishedWithQualifiedEntity := true, purchaserIsNaturalPerson := true, daysFromEscrowToNotice := 120, noticePreviouslyGiven := false, purchaserIntendsToResideOneYear := true}} : Case) == some 30)

-- sale exception escrow 121 days (P09 P02): more than 120 days, exception fails, back to 60
#guard (ownerMinNoticeDays ({occupantStartDates := [⟨2020, 1, 1⟩], noticeDate := ⟨2025, 6, 1⟩, sale := {separatelyAlienable := true, contractedToSellToBonaFidePurchaser := true, escrowEstablishedWithQualifiedEntity := true, purchaserIsNaturalPerson := true, daysFromEscrowToNotice := 121, noticePreviouslyGiven := false, purchaserIntendsToResideOneYear := true}} : Case) == some 60)

-- sale exception purchaser not natural person (P08 P02): all conditions must apply
#guard (ownerMinNoticeDays ({occupantStartDates := [⟨2020, 1, 1⟩], noticeDate := ⟨2025, 6, 1⟩, sale := {separatelyAlienable := true, contractedToSellToBonaFidePurchaser := true, escrowEstablishedWithQualifiedEntity := true, purchaserIsNaturalPerson := false, daysFromEscrowToNotice := 30, noticePreviouslyGiven := false, purchaserIntendsToResideOneYear := true}} : Case) == some 60)

-- sale facts on commercial property (P05 P02): subdivision (d) is only for an owner of a residential dwelling
#guard (ownerMinNoticeDays ({property := PropertyKind.commercialRealProperty, tenantIsMicroenterprise := true, qualifiedNoticeDates := [⟨2025, 3, 1⟩], noticeDate := ⟨2025, 6, 1⟩, occupantStartDates := [⟨2020, 1, 1⟩], sale := {separatelyAlienable := true, contractedToSellToBonaFidePurchaser := true, escrowEstablishedWithQualifiedEntity := true, purchaserIsNaturalPerson := true, daysFromEscrowToNotice := 30, noticePreviouslyGiven := false, purchaserIntendsToResideOneYear := true}} : Case) == some 60)

-- tenant month to month (P03): at least as long as the term of the periodic tenancy
#guard (tenantMinNotice ({giver := Giver.tenant, occupantStartDates := [⟨2020, 1, 1⟩], noticeDate := ⟨2025, 6, 1⟩} : Case) == some (NoticeLength.months 1))

-- tenant week to week (P03): one week term
#guard (tenantMinNotice ({giver := Giver.tenant, period := RentalPeriod.weekToWeek, occupantStartDates := [⟨2020, 1, 1⟩], noticeDate := ⟨2025, 6, 1⟩} : Case) == some (NoticeLength.days 7))

-- tenant commercial year to year qualified (P03 P27): term is 12 months
#guard (tenantMinNotice ({giver := Giver.tenant, property := PropertyKind.commercialRealProperty, period := RentalPeriod.months 12, tenantIsMicroenterprise := true, qualifiedNoticeDates := [⟨2025, 3, 1⟩], qualifiedNoticeBeforeOrAtLease := true, qualifiedNoticeRenewedAnnually := true, noticeDate := ⟨2025, 6, 1⟩, occupantStartDates := [⟨2020, 1, 1⟩]} : Case) == some (NoticeLength.months 12))

-- tenantMinNotice when owner gives (P03): giver is the owner
#guard (tenantMinNotice ({occupantStartDates := [⟨2020, 1, 1⟩], noticeDate := ⟨2025, 6, 1⟩} : Case) == (none : Option NoticeLength))

-- tenant fixed term not covered (P01 P03): section does not apply
#guard (tenantMinNotice ({giver := Giver.tenant, termNotSpecified := false, occupantStartDates := [⟨2020, 1, 1⟩], noticeDate := ⟨2025, 6, 1⟩} : Case) == (none : Option NoticeLength))

end CaliforniaLaw.CIV.S1946_1
