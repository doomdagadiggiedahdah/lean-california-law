/-!
# Civil Code § 1947.1

Status: **passed**

## The law

Stats. 2024, Ch. 420, Sec. 1 (AB 2898, 2023-24 session). In force from 2025-01-01.

**P01** (a) If an owner of a qualifying residential property provides parking with the qualifying residential property, they shall unbundle parking from the price of rent.

**P02** (b) (1) Off-street parking accessory to a qualifying residential property shall not be included in any residential rental agreement and shall be subject to a rental agreement addendum or provided in a separate rental agreement.

**P03** (2) All off-street parking spaces shall be unbundled from the qualifying residential property for the life of the property.

**P04** (c) (1) A tenant
of a qualifying residential property shall have the right of first refusal to parking spaces built for their property.

**P05** Remaining residential unbundled parking spaces that are not leased to tenants of the residential dwelling may be leased by the owner of the qualifying residential property to other on-site users or to off-site residential users on a month-to-month basis.

**P06** (2) If there are unavailable parking spaces on the residential property upon the occupancy of a new tenant, and parking spaces are subsequently built for the residential dwelling or otherwise becomes available on the qualifying residential property, the new tenant shall receive a right of first refusal to an available parking space.

**P07** (d) (1) A tenant’s failure to pay the parking fee pursuant to a separately
leased parking agreement shall not form the basis of any unlawful detainer action against the tenant.

**P08** (2) If a tenant fails to pay by the 45th day following the date payment is owed for a separately leased parking space, the property owner may revoke that tenant’s right to lease that parking spot.

**P09** (e) For purposes of this section:

**P10** (1) “Owner of qualifying residential property” includes any person, acting as principal or through an agent, having the right to offer qualifying residential property for rent, and includes a predecessor in interest to the owner.

**P11** (2) (A) “Qualifying residential property” means any dwelling or unit that is intended for
human habitation that meets all of the following criteria:

**P12** (i) The property is issued a certificate of occupancy on or after January 1, 2025.

**P13** (ii) The property consists of 16 or more residential units.

**P14** (iii) The property is located in one of the following counties:

**P15** (I) Alameda.
(II) Fresno.

**P16** (III) Los Angeles.
(IV) Riverside.

**P17** (V) Sacramento.
(VI) San Bernardino.

**P18** (VII) San Joaquin.
(VIII) Santa Clara.

**P19** (IX) Shasta.
(X) Ventura.

**P20** (B) “Qualifying residential property” does not include any of the following:

**P21** (i) A residential property or unit with an individual garage that is functionally a part of the property or unit, including, but not limited to, townhouses and row houses.

**P22** (ii) A housing development of which 100 percent of its units, exclusive of any manager’s unit or units, are restricted by deed, regulatory
restriction contained in an agreement with a governmental agency, or other recorded document as affordable housing for persons and families of low or moderate income, as defined in Section 50093 of the Health and Safety Code.

**P23** (iii) A housing development that receives low-income housing tax credits pursuant to Section 42 of the Internal Revenue Code (26 U.S.C.

**P24** Sec. 42).
(iv) A housing development that is financed with tax-exempt bonds pursuant to a program administered by the California Housing Finance Agency.

**P25** (v) A residential unit that is leased to a tenant who receives a federal housing assistance voucher issued under Section 8 of the United States Housing Act of 1937 (42 U.S.C.

**P26** Sec.
1437f), including a federal Department of Housing and Urban Development Veterans Affairs Supportive Housing voucher.

**P27** (3) “Unbundled parking” means the practice of selling or leasing parking spaces separate from the lease of the residential property.
-/

/-!
## Choices made where the text is open

- "Fails to pay by the 45th day": read as revocation allowed only when more than 45 days have passed unpaid (day 45 itself is still timely). Confirm.
- The P07 bar on unlawful detainer is modelled only for qualifying properties with a separate parking lease, as the header describes.
- The main duties (unbundling, first refusal, month-to-month leasing of leftover spaces; P01-P06) have no fact fields in the header, so they are not modelled.
- Header may lack facts: whether the owner provides parking at all, whether a space was "built for" the property, and whether a "new tenant" right applies. Not added.
- "Property" vs "dwelling or unit": the 16-unit, county and certificate tests are applied to the property, while the voucher exclusion applies per unit, as the header says. Whether a voucher unit removes only that unit or the whole property is left to a court.
- Certificate of occupancy date "on or after January 1, 2025" read as year >= 2025.
- Exactly 45 days overdue: "fails to pay by the 45th day" may mean the 45th day has already ended (revocation allowed) or is still running (not yet allowed).
-/

/-!
## Points a checker marked as unclear or missing

- 'Fails to pay by the 45th day' is modeled as revocation allowed only when more than 45 days have passed. A payment on day 45 counts as on time, which is a fair reading.
- The Section 8 voucher exclusion (P25) is per unit, and the code applies it to the unit in question in isQualifying. That fits the text.
- The code does not model the duties in P01-P06 (unbundling, the addendum or separate agreement, right of first refusal, month-to-month leasing to others).
-/

namespace CaliforniaLaw.CIV.S1947_1

/-- Counties listed in the section (P14-P19), or another county. -/
inductive County where
  | alameda | fresno | losAngeles | riverside | sacramento
  | sanBernardino | sanJoaquin | santaClara | shasta | ventura
  /-- Any county not listed. -/
  | other
  deriving DecidableEq, Repr

/-- Calendar date. -/
structure Date where
  /-- Year. -/
  year : Nat
  /-- Month 1-12. -/
  month : Nat
  /-- Day. -/
  day : Nat
  deriving DecidableEq, Repr

/-- Facts about one residential property and, where relevant, one tenant's parking lease. -/
structure Case where
  /-- Date the certificate of occupancy was issued (P12). -/
  certificateOfOccupancy : Date := ⟨0, 1, 1⟩
  /-- Number of residential units in the property (P13). -/
  units : Nat := 0
  /-- County where the property is located (P14-P19). -/
  county : County := County.other
  /-- True if the property or unit has an individual garage functionally part of it, e.g. townhouses and row houses (P21). -/
  hasIndividualGarage : Bool := false
  /-- True if 100 percent of units (excluding manager's units) are deed/agreement-restricted as affordable for low or moderate income households (P22). -/
  allUnitsAffordableRestricted : Bool := false
  /-- True if the development receives low-income housing tax credits under IRC Section 42 (P23). -/
  receivesLIHTC : Bool := false
  /-- True if the development is financed with tax-exempt bonds under a California Housing Finance Agency program (P24). -/
  calHFATaxExemptBonds : Bool := false
  /-- True if the unit is leased to a tenant with a federal Section 8 voucher, including HUD-VASH (P25-P26). -/
  unitLeasedToVoucherHolder : Bool := false
  /-- True if the tenant leases a parking space under a separate parking agreement (P07-P08). -/
  separateParkingLease : Bool := false
  /-- Days elapsed since the date the parking payment was owed with it remaining unpaid; 0 if paid (P08). -/
  daysParkingPaymentOverdue : Nat := 0
  deriving DecidableEq, Repr

/-- True if the property is a "qualifying residential property" (P11-P26). The voucher exclusion applies to the unit in question. -/
-- "meets all of the following criteria: (i) ... certificate of occupancy on or after January 1,
-- 2025. (ii) ... 16 or more residential units. (iii) ... located in one of the following counties"
-- "does not include any of the following: (i) individual garage ... (ii) 100 percent affordable
-- ... (iii) low-income housing tax credits (iv) tax-exempt bonds CalHFA (v) Section 8 voucher unit"
-- Criteria are all required; exclusions are any-one-removes.
-- The date is on or after 2025-01-01 exactly when year >= 2025.
def isQualifying (c : Case) : Bool :=
  (c.certificateOfOccupancy.year ≥ 2025)
  && (c.units ≥ 16)
  && (match c.county with
      | County.other => false
      | _ => true)
  && !c.hasIndividualGarage
  && !c.allUnitsAffordableRestricted
  && !c.receivesLIHTC
  && !c.calHFATaxExemptBonds
  && !c.unitLeasedToVoucherHolder

/-- True if the owner may revoke the tenant's right to lease the parking spot: qualifying property, separate parking lease, and payment not made by the 45th day after it was owed (P08). Does NOT cover other remedies. -/
-- "If a tenant fails to pay by the 45th day following the date payment is owed for a separately
-- leased parking space, the property owner may revoke that tenant's right to lease that parking spot."
-- Plainest reading: unpaid after day 45, so overdue days > 45.
def mayRevokeParkingRight (c : Case) : Bool :=
  isQualifying c && c.separateParkingLease && c.daysParkingPaymentOverdue > 45

/-- Returns 1 if the section bars an unlawful detainer action based on the tenant's failure to pay a separately leased parking fee (qualifying property with a separate parking lease, P07); returns 0 otherwise (meaning this section does not bar it; it does not say it is allowed). -/
-- "A tenant's failure to pay the parking fee pursuant to a separately leased parking agreement
-- shall not form the basis of any unlawful detainer action against the tenant."
def unlawfulDetainerBarredForParkingNonpayment (c : Case) : Nat :=
  if isQualifying c && c.separateParkingLease then 1 else 0

def okCase : Case :=
  { certificateOfOccupancy := ⟨2025, 1, 1⟩, units := 16, county := County.alameda }

#guard isQualifying okCase == true
#guard isQualifying { okCase with certificateOfOccupancy := ⟨2024, 12, 31⟩ } == false
#guard isQualifying { okCase with units := 15 } == false
#guard isQualifying { okCase with county := County.other } == false
#guard isQualifying { okCase with hasIndividualGarage := true } == false
#guard isQualifying { okCase with unitLeasedToVoucherHolder := true } == false
#guard mayRevokeParkingRight { okCase with separateParkingLease := true, daysParkingPaymentOverdue := 45 } == false
#guard mayRevokeParkingRight { okCase with separateParkingLease := true, daysParkingPaymentOverdue := 46 } == true
#guard mayRevokeParkingRight { okCase with daysParkingPaymentOverdue := 46 } == false
#guard unlawfulDetainerBarredForParkingNonpayment { okCase with separateParkingLease := true } == 1
#guard unlawfulDetainerBarredForParkingNonpayment okCase == 0
#guard unlawfulDetainerBarredForParkingNonpayment { units := 20, separateParkingLease := true } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- base qualifying (P11 P12 P13 P15): certificate on Jan 1 2025, 16 units, Alameda
#guard (isQualifying {certificateOfOccupancy := ⟨2025, 1, 1⟩, units := 16, county := County.alameda} == true)

-- certificate day before (P12): certificate before January 1, 2025
#guard (isQualifying {certificateOfOccupancy := ⟨2024, 12, 31⟩, units := 16, county := County.alameda} == false)

-- certificate day after (P12): on or after January 1, 2025
#guard (isQualifying {certificateOfOccupancy := ⟨2025, 1, 2⟩, units := 16, county := County.alameda} == true)

-- 15 units (P13): fewer than 16 units
#guard (isQualifying {certificateOfOccupancy := ⟨2025, 1, 1⟩, units := 15, county := County.alameda} == false)

-- 17 units (P13): 16 or more
#guard (isQualifying {certificateOfOccupancy := ⟨2025, 1, 1⟩, units := 17, county := County.alameda} == true)

-- unlisted county (P14): county not listed
#guard (isQualifying {certificateOfOccupancy := ⟨2025, 1, 1⟩, units := 16, county := County.other} == false)

-- Ventura (P19): Ventura listed
#guard (isQualifying {certificateOfOccupancy := ⟨2025, 6, 1⟩, units := 40, county := County.ventura} == true)

-- Shasta (P19): Shasta listed
#guard (isQualifying {certificateOfOccupancy := ⟨2026, 3, 1⟩, units := 20, county := County.shasta} == true)

-- individual garage (P21): excluded: individual garage
#guard (isQualifying {certificateOfOccupancy := ⟨2025, 1, 1⟩, units := 16, county := County.alameda, hasIndividualGarage := true} == false)

-- 100 percent affordable (P22): excluded: all units affordable
#guard (isQualifying {certificateOfOccupancy := ⟨2025, 1, 1⟩, units := 16, county := County.losAngeles, allUnitsAffordableRestricted := true} == false)

-- LIHTC (P23): excluded: tax credits
#guard (isQualifying {certificateOfOccupancy := ⟨2025, 1, 1⟩, units := 16, county := County.fresno, receivesLIHTC := true} == false)

-- CalHFA bonds (P24): excluded: tax-exempt bonds
#guard (isQualifying {certificateOfOccupancy := ⟨2025, 1, 1⟩, units := 16, county := County.sacramento, calHFATaxExemptBonds := true} == false)

-- voucher holder unit (P25 P26): excluded: Section 8 voucher unit
#guard (isQualifying {certificateOfOccupancy := ⟨2025, 1, 1⟩, units := 16, county := County.santaClara, unitLeasedToVoucherHolder := true} == false)

-- revoke after 46 days (P08): not paid by the 45th day
#guard (mayRevokeParkingRight {certificateOfOccupancy := ⟨2025, 1, 1⟩, units := 16, county := County.alameda, separateParkingLease := true, daysParkingPaymentOverdue := 46} == true)

-- no revoke at 44 days (P08): 45th day not yet reached
#guard (mayRevokeParkingRight {certificateOfOccupancy := ⟨2025, 1, 1⟩, units := 16, county := County.alameda, separateParkingLease := true, daysParkingPaymentOverdue := 44} == false)

-- no revoke when paid (P08): paid
#guard (mayRevokeParkingRight {certificateOfOccupancy := ⟨2025, 1, 1⟩, units := 16, county := County.alameda, separateParkingLease := true, daysParkingPaymentOverdue := 0} == false)

-- no revoke without separate lease (P08): requires separately leased space
#guard (mayRevokeParkingRight {certificateOfOccupancy := ⟨2025, 1, 1⟩, units := 16, county := County.alameda, separateParkingLease := false, daysParkingPaymentOverdue := 46} == false)

-- no revoke non-qualifying (P08 P13): property not qualifying
#guard (mayRevokeParkingRight {certificateOfOccupancy := ⟨2025, 1, 1⟩, units := 15, county := County.alameda, separateParkingLease := true, daysParkingPaymentOverdue := 46} == false)

-- UD barred (P07): nonpayment of parking fee cannot ground unlawful detainer
#guard (unlawfulDetainerBarredForParkingNonpayment {certificateOfOccupancy := ⟨2025, 1, 1⟩, units := 16, county := County.alameda, separateParkingLease := true, daysParkingPaymentOverdue := 10} == 1)

-- UD barred even long overdue (P07 P08): bar does not depend on days overdue
#guard (unlawfulDetainerBarredForParkingNonpayment {certificateOfOccupancy := ⟨2025, 1, 1⟩, units := 16, county := County.alameda, separateParkingLease := true, daysParkingPaymentOverdue := 100} == 1)

-- UD no separate lease (P07): no separately leased parking agreement
#guard (unlawfulDetainerBarredForParkingNonpayment {certificateOfOccupancy := ⟨2025, 1, 1⟩, units := 16, county := County.alameda, separateParkingLease := false, daysParkingPaymentOverdue := 10} == 0)

-- UD non-qualifying (P07 P14): property not qualifying
#guard (unlawfulDetainerBarredForParkingNonpayment {certificateOfOccupancy := ⟨2025, 1, 1⟩, units := 16, county := County.other, separateParkingLease := true, daysParkingPaymentOverdue := 10} == 0)

end CaliforniaLaw.CIV.S1947_1
