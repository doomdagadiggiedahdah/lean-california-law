/-!
# Business and Professions Code § 17550.20

Status: **passed**

## The law

Stats. 2024, Ch. 853, Sec. 7 (AB 3281, 2023-24 session). In force from 2025-01-01.

**P01** (a) (1) Not less than 10 days before doing business in this state, a seller of travel shall apply for registration with the office of the Attorney General by filing with the Consumer Protection Section the information required by Section 17550.21 and paying the following fees, as applicable:

**P02** (A) A filing fee of one hundred dollars ($100) for each location from which the seller of travel conducts business.

**P03** (B) A late fee of five dollars ($5) per day, up to a maximum of five hundred dollars ($500), for each day after the time specified by this section until the filing fee and the information required by Section 17550.21 are received.

**P04** (2) A seller of travel may annually renew its registration by making the filing required by Section 17550.21 and paying the filing fees and late fees required by paragraph (1).

**P05** (3) A registration shall not be issued, approved, or renewed until the late fee, the filing and late fees for each year the seller of travel operated without being registered, and any outstanding assessments due to the Travel Consumer Restitution Corporation as required by Sections 17550.43 and 17550.44 have been paid.

**P06** (4) A seller of travel shall be deemed to do business in this state if the seller of travel solicits business from locations in this state regardless of the geographic location of the prospective purchaser including persons located outside of this state or the country or solicits prospective purchasers who are located in this
state.

**P07** (b) Registration shall be valid for one year from the effective date thereof shown on the registration issued by the office of the Attorney General.

**P08** (c) Whenever, before expiration of a seller of travel’s annual registration, there is a material change in the information required by Section 17550.21, the seller of travel shall, within 10 days, file an addendum updating the information with the Consumer Protection Section of the office of the Attorney General.

**P09** (d) (1) Not less than 10 days before the transfer or sale of any interest in a seller of travel, the selling or transferring owner shall file with the office of the Attorney General, Seller of Travel Program, a notice of encumbrance, sale, or transfer of ownership, using a form provided for that purpose by the office of the Attorney
General.

**P10** The notice shall provide the information required pursuant to subdivision (d) of Section 17550.21 as to each transferee.

**P11** (2) Until the time the notice of encumbrance, sale, or transfer of ownership required in paragraph (1) is filed as required, the selling, encumbering, or transferring owner is responsible for all acts of and obligations imposed by law on the transferee sellers of travel to the same extent as they would have been responsible had there been no transfer, sale, or encumbrance.

**P12** (e) (1) The office of the Attorney General shall suspend the registration of a seller of travel who does any of the following:

**P13** (A) Fails to make any payment required pursuant to Article 2.7 (commencing with Section 17550.35).

**P14** (B) Submits a check in payment of a registration fee or late fee required by this section that is not honored by the institution on which it is drawn.

**P15** (C) Fails to provide the file number assigned by the Secretary of State or the Franchise Tax Board to the seller of travel, as required by subdivision (m) of Section 17550.21.

**P16** (2) The Attorney General shall provide written notice to the seller of travel by first-class mail at the seller of travel’s place of business set forth in the registration statement that the seller of travel’s registration has been suspended until all fees that are due have been paid.

**P17** The registration of the seller of travel shall be suspended until all such payments due have been collected.

**P18** (f) The Attorney General may, at their discretion and subject to supervision by the Attorney
General or their delegate, contract out all or any part of the processing of registrations required by this section.

**P19** (g) This section does not apply to a person who is an individual, a single-member limited liability company whose sole member is an individual, or a single-shareholder “S” corporation whose sole shareholder is an individual, that meets all of the following:

**P20** (1) Has a written contract with a registered seller of travel to act on that registered seller of travel’s behalf in offering or selling air or sea transportation and other travel goods or services in connection with the transportation.

**P21** (2) Acts only on behalf of a registered seller of travel with whom the person has a written contract in the offer or sale to a passenger of air or sea transportation and other goods or services in connection with the
transportation and sells no other air or sea transportation or travel services to that passenger.

**P22** (3) Provides air or sea transportation or travel services that are offered or sold pursuant to the official agency appointment of the registered seller of travel with whom the person has a written contract.

**P23** (4) Does not receive any consideration for air or sea transportation or other travel services from the passenger.

**P24** (5) Requires the passenger to pay all consideration for air or sea transportation or other travel services directly to the air carrier or ocean carrier or to the registered seller of travel.

**P25** (6) Discloses both of the following:

**P26** (A) The person is acting on behalf of a registered
seller of travel.

**P27** (B) The name, address, telephone number, and registration number of the registered seller of travel on whose behalf the person is acting.

**P28** The person shall make the disclosures required by this paragraph in writing to the passenger at the same time the passenger receives notice under Section 17550.13.

**P29** If the person transacts business in this state on the internet, the disclosures also shall appear on the home page of the person’s internet website and shall be prominently set forth in the first electronic mail message sent to the passenger that refers to the passenger’s purchase of air or sea transportation or travel services.

**P30** (h) Whenever the Attorney General determines that a registration application is accurate and complete, the application shall be processed and a registration certificate shall be issued to the seller
of travel within 21 days.
-/

/-!
## Choices made where the text is open

- P06 only says when a seller is "deemed" to do business in California; a seller who solicits neither way might still do business here in another way. The header supplies two P06 facts but no rule uses them, so the fee functions do not depend on them. Should a seller who does no business in California owe no fee?
- Filing fee: P05 requires filing and late fees for each year operated unregistered to be paid before registration. The header has no fact for the amount of those fees, so only the flag priorFeesPaid is used.
- P04 renewal: the same fees apply on renewal; I did not model renewal separately.
- The header combines the entity types of P19 ("or") into one flag and the P21 two-part condition (acts only for that seller AND sells no other services to that passenger) into one flag, so I could not check those separately.
- P28 requires the disclosures at the same time the passenger gets notice under Section 17550.13; the header folds timing and website rules into makesRequiredDisclosures.
- The header has no fact for whether the seller is actually required to register (for example, whether it does business in California at all).
- Whether mayIssueRegistration should depend on exemption: an exempt person is outside the section, but the section does not say whether a registration may be issued to such a person with fees unpaid.
- Filing fee with 0 locations: the section does not address a seller with no location.
-/

/-!
## Points a checker marked as unclear or missing

- The P06 facts (solicitsFromLocationsInState, solicitsPurchasersInState) are never used. P06 is a deeming rule ('shall be deemed ... if'), not an exhaustive definition. So both flags being false does not prove the seller does not do business in the state, and the fee functions assume it does. A seller that does no business in the state at all would still get a $100-per-location fee.
- Suspension (P12-P17), the transfer notice (P09-P11), the addendum (P08), validity (P07) and the 21-day processing time (P30) are not modelled.
-/

namespace CaliforniaLaw.BPC.S17550_20

/-- Facts about one seller of travel (BPC 17550.20). -/
structure Case where
  /-- P06: the seller solicits business from locations in California. -/
  solicitsFromLocationsInState : Bool := true
  /-- P06: the seller solicits prospective purchasers located in California. -/
  solicitsPurchasersInState : Bool := false
  /-- P02: number of locations from which the seller conducts business. -/
  locations : Nat := 1
  /-- P03: days after the time specified (10 days before doing business) until the filing fee and information were received. 0 if on time. -/
  daysLate : Nat := 0
  /-- P05: the late fee, and filing and late fees for each year operated unregistered, have been paid. -/
  priorFeesPaid : Bool := true
  /-- P05: outstanding assessments due to the Travel Consumer Restitution Corporation have been paid. -/
  assessmentsPaid : Bool := true
  /-- P19: the person is an individual, a single-member LLC whose sole member is an individual, or a single-shareholder S corporation whose sole shareholder is an individual. -/
  isQualifyingEntity : Bool := false
  /-- P20: has a written contract with a registered seller of travel to act on its behalf. -/
  hasWrittenContract : Bool := false
  /-- P21: acts only for that registered seller in the sale to the passenger and sells no other air, sea or travel services to that passenger. -/
  actsOnlyForRegisteredSeller : Bool := false
  /-- P22: services are sold under the official agency appointment of that registered seller. -/
  underOfficialAppointment : Bool := false
  /-- P23: receives no consideration from the passenger. -/
  receivesNoConsiderationFromPassenger : Bool := false
  /-- P24: requires the passenger to pay all consideration directly to the carrier or the registered seller. -/
  requiresDirectPayment : Bool := false
  /-- P25-P29: makes all required disclosures (acting on behalf of the registered seller, its name, address, phone, registration number; in writing; on website home page and first email if online). -/
  makesRequiredDisclosures : Bool := false
  deriving DecidableEq, Repr

/-- True if this section does not apply to the person (P19-P29: all conditions met). -/
/- P19: "This section does not apply to a person who is an individual, a single-member limited liability
company whose sole member is an individual, or a single-shareholder "S" corporation whose sole
shareholder is an individual, that meets all of the following:" P20-P29: (1) written contract; (2) acts
only on behalf of the registered seller; (3) official agency appointment; (4) receives no consideration
from the passenger; (5) requires payment directly to the carrier or registered seller; (6) discloses both
of the following.
Reading: the "or" lists entity kinds (one of them suffices, folded into the header flag); "all" means
every other condition must hold. -/
def isExempt (c : Case) : Bool :=
  c.isQualifyingEntity && c.hasWrittenContract && c.actsOnlyForRegisteredSeller
    && c.underOfficialAppointment && c.receivesNoConsiderationFromPassenger
    && c.requiresDirectPayment && c.makesRequiredDisclosures

/-- Filing fee in cents owed on application (P02): $100 per location, 0 if exempt. Does not cover late fees. -/
/- P02: "A filing fee of one hundred dollars ($100) for each location from which the seller of travel
conducts business." -/
def filingFeeCents (c : Case) : Nat :=
  if isExempt c then 0 else 10000 * c.locations

/-- Late fee in cents (P03): 500 cents per day late, at most 50000 cents. 0 if exempt. -/
/- P03: "A late fee of five dollars ($5) per day, up to a maximum of five hundred dollars ($500), for
each day after the time specified by this section until the filing fee and the information required by
Section 17550.21 are received." -/
def lateFeeCents (c : Case) : Nat :=
  if isExempt c then 0 else min (500 * c.daysLate) 50000

/-- True if a registration may be issued, approved or renewed (P05): all prior fees and assessments paid. Does not cover the 21-day processing time or suspension. -/
/- P05: "A registration shall not be issued, approved, or renewed until the late fee, the filing and late
fees for each year the seller of travel operated without being registered, and any outstanding
assessments due to the Travel Consumer Restitution Corporation ... have been paid." -/
def mayIssueRegistration (c : Case) : Bool :=
  c.priorFeesPaid && c.assessmentsPaid

#guard isExempt { isQualifyingEntity := true, hasWrittenContract := true, actsOnlyForRegisteredSeller := true, underOfficialAppointment := true, receivesNoConsiderationFromPassenger := true, requiresDirectPayment := true, makesRequiredDisclosures := true } == true
#guard isExempt { isQualifyingEntity := true, hasWrittenContract := true, actsOnlyForRegisteredSeller := true, underOfficialAppointment := true, receivesNoConsiderationFromPassenger := true, requiresDirectPayment := true, makesRequiredDisclosures := false } == false
#guard isExempt { isQualifyingEntity := false, hasWrittenContract := true, actsOnlyForRegisteredSeller := true, underOfficialAppointment := true, receivesNoConsiderationFromPassenger := true, requiresDirectPayment := true, makesRequiredDisclosures := true } == false
#guard isExempt {} == false
#guard filingFeeCents {} == 10000
#guard filingFeeCents { locations := 3 } == 30000
#guard filingFeeCents { locations := 0 } == 0
#guard filingFeeCents { locations := 3, isQualifyingEntity := true, hasWrittenContract := true, actsOnlyForRegisteredSeller := true, underOfficialAppointment := true, receivesNoConsiderationFromPassenger := true, requiresDirectPayment := true, makesRequiredDisclosures := true } == 0
#guard lateFeeCents {} == 0
#guard lateFeeCents { daysLate := 1 } == 500
#guard lateFeeCents { daysLate := 99 } == 49500
#guard lateFeeCents { daysLate := 100 } == 50000
#guard lateFeeCents { daysLate := 101 } == 50000
#guard lateFeeCents { daysLate := 200, isQualifyingEntity := true, hasWrittenContract := true, actsOnlyForRegisteredSeller := true, underOfficialAppointment := true, receivesNoConsiderationFromPassenger := true, requiresDirectPayment := true, makesRequiredDisclosures := true } == 0
#guard mayIssueRegistration {} == true
#guard mayIssueRegistration { priorFeesPaid := false } == false
#guard mayIssueRegistration { assessmentsPaid := false } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- all exemption conditions met (P19 P20 P21 P22 P23 P24 P25): meets all of the conditions
#guard (isExempt {isQualifyingEntity := true, hasWrittenContract := true, actsOnlyForRegisteredSeller := true, underOfficialAppointment := true, receivesNoConsiderationFromPassenger := true, requiresDirectPayment := true, makesRequiredDisclosures := true} == true)

-- exemption missing disclosures (P19 P25): must meet all of the following
#guard (isExempt {isQualifyingEntity := true, hasWrittenContract := true, actsOnlyForRegisteredSeller := true, underOfficialAppointment := true, receivesNoConsiderationFromPassenger := true, requiresDirectPayment := true, makesRequiredDisclosures := false} == false)

-- exemption, not qualifying entity (P19): must be individual, single-member LLC or single-shareholder S corp
#guard (isExempt {isQualifyingEntity := false, hasWrittenContract := true, actsOnlyForRegisteredSeller := true, underOfficialAppointment := true, receivesNoConsiderationFromPassenger := true, requiresDirectPayment := true, makesRequiredDisclosures := true} == false)

-- exemption, receives consideration (P23): condition (4) fails
#guard (isExempt {isQualifyingEntity := true, hasWrittenContract := true, actsOnlyForRegisteredSeller := true, underOfficialAppointment := true, receivesNoConsiderationFromPassenger := false, requiresDirectPayment := true, makesRequiredDisclosures := true} == false)

-- filing fee 1 location (P02): $100 per location
#guard (filingFeeCents {locations := 1} == 10000)

-- filing fee 3 locations (P02): 3 x $100 = $300
#guard (filingFeeCents {locations := 3} == 30000)

-- filing fee exempt (P02 P19): section does not apply
#guard (filingFeeCents {locations := 3, isQualifyingEntity := true, hasWrittenContract := true, actsOnlyForRegisteredSeller := true, underOfficialAppointment := true, receivesNoConsiderationFromPassenger := true, requiresDirectPayment := true, makesRequiredDisclosures := true} == 0)

-- late fee on time (P03): no days late
#guard (lateFeeCents {daysLate := 0} == 0)

-- late fee 1 day (P03): $5 per day
#guard (lateFeeCents {daysLate := 1} == 500)

-- late fee 99 days (P03): 99 x $5 = $495, under the cap
#guard (lateFeeCents {daysLate := 99} == 49500)

-- late fee 100 days (P03): 100 x $5 = $500, exactly the cap
#guard (lateFeeCents {daysLate := 100} == 50000)

-- late fee 101 days (P03): capped at $500
#guard (lateFeeCents {daysLate := 101} == 50000)

-- late fee 365 days (P03): capped at $500
#guard (lateFeeCents {daysLate := 365} == 50000)

-- late fee exempt (P03 P19): section does not apply
#guard (lateFeeCents {daysLate := 50, isQualifyingEntity := true, hasWrittenContract := true, actsOnlyForRegisteredSeller := true, underOfficialAppointment := true, receivesNoConsiderationFromPassenger := true, requiresDirectPayment := true, makesRequiredDisclosures := true} == 0)

-- may issue: all paid (P05): nothing outstanding
#guard (mayIssueRegistration {priorFeesPaid := true, assessmentsPaid := true} == true)

-- may issue: prior fees unpaid (P05): not issued until late and prior-year fees paid
#guard (mayIssueRegistration {priorFeesPaid := false, assessmentsPaid := true} == false)

-- may issue: assessments unpaid (P05): not issued until restitution assessments paid
#guard (mayIssueRegistration {priorFeesPaid := true, assessmentsPaid := false} == false)

-- may issue: neither paid (P05): both outstanding
#guard (mayIssueRegistration {priorFeesPaid := false, assessmentsPaid := false} == false)

end CaliforniaLaw.BPC.S17550_20
