/-!
# Civil Code § 1952.7

Status: **passed**

## The law

Stats. 2016, Ch. 714, Sec. 4 (SB 944, 2015-16 session). In force from 2017-01-01.

**P01** (a) (1) Any term in a lease that is executed, renewed, or extended on or after January 1, 2015, that conveys any possessory interest in commercial property that either prohibits or unreasonably restricts the installation or use of an electric vehicle charging station in a parking space associated with the commercial property, or that is otherwise in conflict with the provisions of this section, is void and unenforceable.

**P02** (2) This subdivision does not apply to provisions that impose reasonable restrictions on the installation of electric vehicle charging stations.

**P03** However, it is the policy of the state to promote, encourage, and remove obstacles to the use of electric vehicle charging stations.

**P04** (3) This subdivision shall not grant the holder of a possessory interest under the lease described in paragraph (1) the right to install electric vehicle charging stations in more parking spaces than are allotted to the leaseholder in his or her lease, or, if no parking spaces are allotted, a number of parking spaces determined by multiplying the total number of parking spaces located at the commercial property by a fraction, the denominator of which is the total rentable square feet at the property, and the numerator of which is the number of total square feet rented by the leaseholder.

**P05** (4) If the installation of an electric vehicle charging station has the effect of granting the leaseholder a reserved parking space and a reserved parking space is not allotted to the leaseholder in the lease, the owner of the commercial property may charge a reasonable monthly rental amount for the parking space.

**P06** (b) This section shall not apply to any of the following:

**P07** (1) A commercial property where charging stations already exist for use by tenants in a ratio that is equal to or greater than 2 available parking spaces for every 100 parking spaces at the commercial property.

**P08** (2) A commercial property where there are less than 50 parking spaces.

**P09** (c) For purposes of this section:

**P10** (1) “Electric vehicle charging station” or “charging station” means a station that is designed in compliance with Article 625 of the California Electrical Code, as it reads on the effective date of this section, and delivers electricity from a source outside an electric vehicle into one or more electric vehicles.

**P11** (2) “Reasonable costs” includes, but is not limited to, costs associated with those items specified in the “Permitting Checklist” of the “Zero-Emission Vehicles in California:

**P12** Community Readiness Guidebook” published by the Office of Planning and Research.

**P13** (3) “Reasonable restrictions” or “reasonable standards” are restrictions or standards that do not significantly increase the cost of the electric vehicle charging station or its installation or significantly decrease the charging station’s efficiency or
specified performance.

**P14** (d) An electric vehicle charging station shall meet applicable health and safety standards and requirements imposed by state and local authorities as well as all other applicable zoning, land use, or other ordinances, or land use permit requirements.

**P15** (e) If lessor approval is required for the installation or use of an electric vehicle charging station, the application for approval shall not be willfully avoided or delayed.

**P16** The approval or denial of an application shall be in writing.

**P17** (f) An electric vehicle charging station installed by a lessee shall satisfy the following provisions:

**P18** (1) If lessor approval is required, the lessee first shall obtain approval from the lessor to install the electric vehicle charging station and the
lessor shall approve the installation if the lessee complies with the applicable provisions of the lease consistent with the provisions of this section and agrees in writing to do all of the following:

**P19** (A) Comply with the lessor’s reasonable standards for the installation of the charging station.

**P20** (B) Engage a licensed contractor to install the charging station.

**P21** (C) Within 14 days of approval, provide a certificate of insurance that names the lessor as an additional insured under the lessee’s insurance policy in the amount set forth in paragraph (3).

**P22** (2) The lessee shall be responsible for all of the following:

**P23** (A) Costs for damage to property and the charging station resulting from the
installation, maintenance, repair, removal, or replacement of the charging station.

**P24** (B) Costs for the maintenance, repair, and replacement of the charging station.

**P25** (C) The cost of electricity associated with the charging station.

**P26** (3) The lessee at all times, shall maintain a lessee liability coverage policy in the amount of one million dollars ($1,000,000), and shall name the lessor as a named additional insured under the policy with a right to notice of cancellation and property insurance covering any damage or destruction caused by the charging station, naming the lessor as its interests may appear.

**P27** (g) A lessor may, in its sole discretion, create a new parking space where one did not previously exist to facilitate the installation of an electric
vehicle charging station, in compliance with all applicable laws.

**P28** (h) Any installation by a lessor or a lessee of an electric vehicle charging station in a common interest development is also subject to all of the requirements of subdivision (f) of Section 4745.
-/

/-!
## Choices made where the text is open

- P01 voids terms that restrict unreasonably "or that [are] otherwise in conflict with" the section; P02 excepts reasonable restrictions. I void a term only if it restricts or conflicts and is not a reasonable restriction (per header). Whether a non-restriction conflict that is "reasonable" is still void is unclear.
- P07 says "available parking spaces" for the 2-per-100 ratio; I use the header's count of existing charging spaces and compare existing*100 >= 2*total.
- P04 numerator/denominator rounding: header rounds down; the statute is silent on rounding.
- P04: if allotted spaces is 0, I use the fraction formula; the statute says "if no parking spaces are allotted".
- "Reasonable" (P13) is a fact supplied by the caller; whether a restriction "significantly" raises cost is for a court.
- The P05 rent right applies only if no reserved space is allotted in the lease; I take the header fact as already capturing both conditions.
- Whether the exemption in P06-P08 also exempts the property from the P05 rent rule and P04 cap is unclear; I apply it only to sectionApplies and termVoid.
- P14-P28 (safety standards, approval process, lessee insurance and cost duties) are not modelled; header has no facts for them.
- P04 proportional count when the product does not divide evenly: the section does not say whether to round down, round up, or round to nearest.
- P04 when no spaces are allotted and total rentable square feet is 0: the fraction is undefined; the section gives no answer.
- P05 when the section does not apply under P06-P08 (fewer than 50 spaces or 2 per 100 chargers): whether the owner's right to charge rent still holds is not stated.
- P04 when the section does not apply under P06-P08: whether a maximum still exists is not stated.
-/

/-!
## Points a checker marked as unclear or missing

- ownerMayChargeParkingRent (P05) and maxChargingSpaces (P04) do not check sectionApplies. When subdivision (b) exempts the property, the section grants neither the cap nor the permission to charge. However, the section does not forbid charging either, so 'may charge' being true independently of the section is a fair reading.
- The P04 fraction for leaseholders with no allotted spaces is rounded down. The section does not say how to round.
- termRestrictsOrConflicts merges three things: an outright prohibition, a restriction, and a conflict with the section. restrictionIsReasonable then takes the term out of the voiding rule. That carve-out is only meaningful for restrictions on installation (P02); a prohibition cannot be a reasonable restriction. If the facts are entered consistently, the result is correct.
- The lease date and commercial possessory interest are merged into one flag, leaseOnOrAfter2015. Subdivisions (d) through (h) are not modeled: approval duties, lessee costs, and insurance.
-/

namespace CaliforniaLaw.CIV.S1952_7

/-- Facts about one commercial lease term and one leaseholder's electric vehicle charging station request (P01-P08). -/
structure Case where
  /-- The lease was executed, renewed, or extended on or after January 1, 2015 and conveys a possessory interest in commercial property (P01). -/
  leaseOnOrAfter2015 : Bool := true
  /-- Total number of parking spaces at the commercial property (P04, P08). -/
  totalParkingSpaces : Nat := 0
  /-- Number of parking spaces at the property where charging stations already exist for use by tenants (P07). -/
  existingChargingSpaces : Nat := 0
  /-- A lease term prohibits or restricts installation or use of a charging station in a parking space associated with the property, or otherwise conflicts with this section (P01). -/
  termRestrictsOrConflicts : Bool := false
  /-- The restriction is a reasonable restriction, i.e. it does not significantly increase the cost of the station or its installation or significantly decrease its efficiency or specified performance (P02, P13). -/
  restrictionIsReasonable : Bool := false
  /-- Number of parking spaces allotted to the leaseholder in the lease (P04). -/
  allottedSpaces : Nat := 0
  /-- Total rentable square feet at the property (P04). -/
  totalRentableSqFt : Nat := 0
  /-- Total square feet rented by the leaseholder (P04). -/
  leaseholderSqFt : Nat := 0
  /-- The installation gives the leaseholder a reserved parking space and the lease allots no reserved space (P05). -/
  installationCreatesReservedSpace : Bool := false
  deriving DecidableEq, Repr

/-- Whether this section applies to the property at all (P06-P08): it does not apply if existing charging spaces are at least 2 per 100 parking spaces (existing*100 >= 2*total... i.e. ratio of 2 per 100 or more), or if there are fewer than 50 parking spaces. -/
-- "(b) This section shall not apply to any of the following: (1) A commercial property where
-- charging stations already exist for use by tenants in a ratio that is equal to or greater than 2
-- available parking spaces for every 100 parking spaces ... (2) ... less than 50 parking spaces."
-- Either exemption is enough to switch the section off.
def sectionApplies (c : Case) : Bool :=
  !(decide (c.existingChargingSpaces * 100 ≥ 2 * c.totalParkingSpaces)) &&
    !(decide (c.totalParkingSpaces < 50))

/-- Whether the lease term is void and unenforceable (P01-P02, P06-P08): the section applies, the lease is dated on or after 2015-01-01, the term restricts or conflicts, and the restriction is not a reasonable restriction. Does NOT cover other terms or remedies. -/
-- "Any term in a lease that is executed, renewed, or extended on or after January 1, 2015 ...
-- that either prohibits or unreasonably restricts the installation or use of an electric vehicle
-- charging station ... is void and unenforceable. ... This subdivision does not apply to
-- provisions that impose reasonable restrictions"
def termVoid (c : Case) : Bool :=
  sectionApplies c && c.leaseOnOrAfter2015 && c.termRestrictsOrConflicts && !c.restrictionIsReasonable

/-- Maximum number of parking spaces in which the leaseholder may install charging stations under this section (P04): the allotted spaces if any are allotted, otherwise total spaces times leaseholder square feet divided by total rentable square feet, rounded down (0 if rentable square feet is 0). Unit: parking spaces. -/
-- "...more parking spaces than are allotted to the leaseholder in his or her lease, or, if no
-- parking spaces are allotted, a number of parking spaces determined by multiplying the total
-- number of parking spaces ... by a fraction, the denominator of which is the total rentable
-- square feet ..., and the numerator ... the number of total square feet rented by the leaseholder."
-- Rounding down is the header's choice.
def maxChargingSpaces (c : Case) : Nat :=
  if c.allottedSpaces > 0 then c.allottedSpaces
  else if c.totalRentableSqFt = 0 then 0
  else c.totalParkingSpaces * c.leaseholderSqFt / c.totalRentableSqFt

/-- Whether the property owner may charge a reasonable monthly rental amount for the parking space (P05): true when the installation creates a reserved space not allotted in the lease. Does NOT cover the amount. -/
-- "the owner of the commercial property may charge a reasonable monthly rental amount for the parking space."
def ownerMayChargeParkingRent (c : Case) : Bool :=
  c.installationCreatesReservedSpace

#guard sectionApplies {} = false
#guard sectionApplies { totalParkingSpaces := 49 } = false
#guard sectionApplies { totalParkingSpaces := 50 } = true
#guard sectionApplies { totalParkingSpaces := 100, existingChargingSpaces := 1 } = true
#guard sectionApplies { totalParkingSpaces := 100, existingChargingSpaces := 2 } = false
#guard sectionApplies { totalParkingSpaces := 50, existingChargingSpaces := 1 } = false
#guard termVoid { totalParkingSpaces := 50, termRestrictsOrConflicts := true } = true
#guard termVoid { totalParkingSpaces := 50, termRestrictsOrConflicts := true, restrictionIsReasonable := true } = false
#guard termVoid { totalParkingSpaces := 50, termRestrictsOrConflicts := true, leaseOnOrAfter2015 := false } = false
#guard termVoid { totalParkingSpaces := 50 } = false
#guard termVoid { totalParkingSpaces := 49, termRestrictsOrConflicts := true } = false
#guard maxChargingSpaces { allottedSpaces := 3, totalParkingSpaces := 100, totalRentableSqFt := 1000, leaseholderSqFt := 500 } = 3
#guard maxChargingSpaces { totalParkingSpaces := 100, totalRentableSqFt := 1000, leaseholderSqFt := 250 } = 25
#guard maxChargingSpaces { totalParkingSpaces := 10, totalRentableSqFt := 3, leaseholderSqFt := 1 } = 3
#guard maxChargingSpaces { totalParkingSpaces := 100, leaseholderSqFt := 250 } = 0
#guard ownerMayChargeParkingRent { installationCreatesReservedSpace := true } = true
#guard ownerMayChargeParkingRent {} = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- exactly 50 spaces, no chargers (P06 P08): 50 is not less than 50
#guard (sectionApplies {totalParkingSpaces := 50} == true)

-- 49 spaces (P06 P08): less than 50 parking spaces
#guard (sectionApplies {totalParkingSpaces := 49} == false)

-- 51 spaces (P06 P08): over 50, no chargers
#guard (sectionApplies {totalParkingSpaces := 51} == true)

-- 100 spaces, 2 chargers (P06 P07): ratio equal to 2 per 100
#guard (sectionApplies {totalParkingSpaces := 100, existingChargingSpaces := 2} == false)

-- 100 spaces, 1 charger (P06 P07): 1 per 100 is below 2 per 100
#guard (sectionApplies {totalParkingSpaces := 100, existingChargingSpaces := 1} == true)

-- 100 spaces, 3 chargers (P06 P07): above 2 per 100
#guard (sectionApplies {totalParkingSpaces := 100, existingChargingSpaces := 3} == false)

-- 150 spaces, 3 chargers (P07): 3/150 = 2/100 exactly
#guard (sectionApplies {totalParkingSpaces := 150, existingChargingSpaces := 3} == false)

-- 150 spaces, 2 chargers (P07): 2/150 below 2/100
#guard (sectionApplies {totalParkingSpaces := 150, existingChargingSpaces := 2} == true)

-- 101 spaces, 2 chargers (P07): 2/101 is just below 2/100
#guard (sectionApplies {totalParkingSpaces := 101, existingChargingSpaces := 2} == true)

-- 50 spaces, 1 charger (P07 P08): 1/50 = 2/100, equal ratio excludes
#guard (sectionApplies {totalParkingSpaces := 50, existingChargingSpaces := 1} == false)

-- 49 spaces with ratio low (P08): under 50 even with no chargers
#guard (sectionApplies {totalParkingSpaces := 49, existingChargingSpaces := 0} == false)

-- unreasonable restriction void (P01 P02): post-2015 lease term unreasonably restricts charging station
#guard (termVoid {totalParkingSpaces := 100, termRestrictsOrConflicts := true, restrictionIsReasonable := false} == true)

-- reasonable restriction not void (P01 P02 P13): subdivision does not apply to reasonable restrictions
#guard (termVoid {totalParkingSpaces := 100, termRestrictsOrConflicts := true, restrictionIsReasonable := true} == false)

-- pre-2015 lease (P01): only leases executed, renewed or extended on/after 2015-01-01
#guard (termVoid {leaseOnOrAfter2015 := false, totalParkingSpaces := 100, termRestrictsOrConflicts := true} == false)

-- no restricting term (P01): nothing to void
#guard (termVoid {totalParkingSpaces := 100, termRestrictsOrConflicts := false} == false)

-- restriction at small property (P01 P08): section does not apply under 50 spaces
#guard (termVoid {totalParkingSpaces := 49, termRestrictsOrConflicts := true} == false)

-- restriction at property with enough chargers (P01 P07): section does not apply at 2 per 100
#guard (termVoid {totalParkingSpaces := 100, existingChargingSpaces := 2, termRestrictsOrConflicts := true} == false)

-- restriction at exactly 50 spaces (P01 P08): section applies at 50
#guard (termVoid {totalParkingSpaces := 50, termRestrictsOrConflicts := true} == true)

-- allotted spaces cap (P04): allotted spaces govern when allotted
#guard (maxChargingSpaces {totalParkingSpaces := 100, allottedSpaces := 5, totalRentableSqFt := 10000, leaseholderSqFt := 5000} == 5)

-- no allotment, proportional (P04): 100 * 2500 / 10000 = 25
#guard (maxChargingSpaces {totalParkingSpaces := 100, allottedSpaces := 0, totalRentableSqFt := 10000, leaseholderSqFt := 2500} == 25)

-- no allotment, whole property (P04): 80 * 40000 / 40000 = 80
#guard (maxChargingSpaces {totalParkingSpaces := 80, totalRentableSqFt := 40000, leaseholderSqFt := 40000} == 80)

-- no allotment, one fifth (P04): 200 * 10000 / 50000 = 40
#guard (maxChargingSpaces {totalParkingSpaces := 200, totalRentableSqFt := 50000, leaseholderSqFt := 10000} == 40)

-- reserved space created (P05): owner may charge reasonable monthly rent
#guard (ownerMayChargeParkingRent {totalParkingSpaces := 100, installationCreatesReservedSpace := true} == true)

-- no reserved space created (P05): no unallotted reserved space
#guard (ownerMayChargeParkingRent {totalParkingSpaces := 100, installationCreatesReservedSpace := false} == false)

end CaliforniaLaw.CIV.S1952_7
