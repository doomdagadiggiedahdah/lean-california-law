/-!
# Business and Professions Code § 17510.25

Status: **passed**

## The law

Stats. 2007, Ch. 446, Sec. 2 (SB 582, 2007-08 session). In force from 2008-01-01.

**P01** (a) A charity, as defined in subdivision (e), may engage in a solicitation for charitable purposes that involves persons standing in a public roadway soliciting contributions from passing motorists, if both of the following requirements are met:

**P02** (1) The persons to be engaged in the solicitation are law enforcement personnel, firefighters, or other persons employed to protect the public safety of a local agency, as defined in subdivision (d), and that are soliciting solely in
an area that is within the service area of that local agency.

**P03** (2) The charity files an application with the city, county, or city and county, as applicable, having jurisdiction over the location or locations where the solicitation is to occur.

**P04** The application shall be filed not later than 10 business days before the date that the solicitation is to begin and shall include all of the following:

**P05** (A) The date or dates and times of day when the solicitation is to occur.

**P06** (B) The location or locations where the solicitation is to occur.

**P07** (C) The manner and conditions under which the solicitation is to occur.

**P08** (D) Proof of a valid liability insurance policy in the amount of at least one million
dollars ($1,000,000) insuring the charity, the local agency referenced in paragraph (1), and the city, county, or city and county referenced in this paragraph against bodily injury and property damage arising out of or in connection with the solicitation.

**P09** (b) The city, county, or city and county shall approve the application within five business days of the filing date of the application, but may impose reasonable conditions in writing that are consistent with the intent of this section and that are based on articulated public safety concerns.

**P10** (c) By acting under this section, a local agency referred to in paragraph (1) of subdivision (a) and a city, county, or city and county referred to in paragraph (2) of subdivision (a) do not waive or limit any immunity from liability provided by any other provision of law.

**P11** (d) For purposes of this section, “local agency” means a city, county, city and county, special district, joint powers authority, or other political subdivision of the state.

**P12** (e) For purposes of this section, “charity” means a charity subject to supervision by the Attorney General pursuant to Article 7 (commencing with Section 12580) of Chapter 6 of Part 2 of Division 3 of Title 2 of the Government Code.

**P13** (f) The Legislature finds and declares that the extraordinary liability insurance requirement contained in this section is necessary in order to protect the public safety due solely to the particular and unique circumstances governed by this section that involve charitable solicitations from passing motorists in a public roadway, where the activity of solicitation may present a recognizable potential safety hazard.

**P14** (g) This section is not intended to prevent a local agency from adopting an ordinance regulating the time, place, or manner of charitable solicitations in a public roadway by other persons or charities.
-/

/-!
## Choices made where the text is open

- "Not later than 10 business days before" was read as at least 10 business days (exactly 10 is allowed). Please confirm.
- The insurance minimum was read as at least $1,000,000 (100,000,000 cents), and the policy must cover all three named parties. Please confirm.
- I treated the roadway-solicitation fact as a requirement for the permission in (a). If it is false, this section gives no permission. Please confirm.
- The 5-business-day approval duty and written conditions in (b) are not modelled, because the header signature excludes them. Should a separate rule be added?
- Whether `mayEngageInSolicitation` should be true or false when the solicitation is not in a public roadway from motorists (inPublicRoadwayFromMotorists false): the section only authorizes roadway solicitation and says nothing about other solicitation.
- Whether "not later than 10 business days before" counts the filing day or the start day; the case is taken as given by businessDaysBeforeStart only.
-/

/-!
## Points a checker marked as unclear or missing

- P09 approval is not made a prerequisite of mayEngageInSolicitation. P01 lists only the two requirements in (a), so leaving approval out is a fair reading.
- P09 (the city/county must approve within 5 business days and may impose reasonable written conditions based on articulated public safety concerns) is not modeled. Neither are any conditions imposed by the city or county, which could affect whether the solicitation may proceed as proposed.
-/

namespace CaliforniaLaw.BPC.S17510_25

/-- Facts about one proposed roadway solicitation. Money in cents. -/
structure Case where
  /-- The charity is subject to Attorney General supervision under Gov. Code Art. 7 (§12580 etc.) (P12). A single yes/no from another section. -/
  charitySubjectToAGSupervision : Bool := false
  /-- The solicitation involves persons standing in a public roadway soliciting from passing motorists (P01). -/
  inPublicRoadwayFromMotorists : Bool := true
  /-- The solicitors are law enforcement personnel, firefighters, or other persons employed to protect the public safety of a local agency (P02). -/
  solicitorsArePublicSafetyEmployees : Bool := false
  /-- They solicit solely within the local agency's service area (P02). -/
  solelyWithinServiceArea : Bool := false
  /-- The charity filed an application with the city/county/city and county having jurisdiction over the location(s) (P03). -/
  applicationFiled : Bool := false
  /-- Business days between filing and the solicitation's start date (P04). -/
  businessDaysBeforeStart : Nat := 0
  /-- Application states date(s) and times of day (P05). -/
  hasDatesAndTimes : Bool := false
  /-- Application states locations (P06). -/
  hasLocations : Bool := false
  /-- Application states manner and conditions (P07). -/
  hasMannerAndConditions : Bool := false
  /-- Application includes proof of a valid liability insurance policy (P08). -/
  hasInsuranceProof : Bool := false
  /-- Policy amount in cents (P08). -/
  insuranceAmount : Nat := 0
  /-- The policy insures the charity, the local agency, and the city/county/city and county against bodily injury and property damage from the solicitation (P08). -/
  insuranceCoversAllThreeParties : Bool := false
  deriving DecidableEq, Repr

/-- Minimum insurance: $1,000,000 in cents (P08). -/
def minInsuranceCents : Nat := 100000000

/-- Whether the charity may engage in the roadway solicitation under (a) (P01-P08): all requirements met. Does NOT cover approval timing or conditions (P09), or local ordinances (P14). -/
-- (a) "A charity, as defined in subdivision (e), may engage in a solicitation ... if both of the following requirements are met:"
-- (1) "law enforcement personnel, firefighters, or other persons employed to protect the public safety of a local agency ... soliciting solely in an area that is within the service area of that local agency."
-- (2) "The charity files an application ... not later than 10 business days before the date that the solicitation is to begin and shall include all of the following:" dates/times, locations, manner and conditions, proof of insurance "of at least one million dollars" insuring the three parties.
-- Reading: "and" in the list means every item is required; "not later than 10" means >= 10; "at least" means >= $1,000,000.
def mayEngageInSolicitation (c : Case) : Bool :=
  c.charitySubjectToAGSupervision
  && c.inPublicRoadwayFromMotorists
  && c.solicitorsArePublicSafetyEmployees
  && c.solelyWithinServiceArea
  && c.applicationFiled
  && decide (10 ≤ c.businessDaysBeforeStart)
  && c.hasDatesAndTimes
  && c.hasLocations
  && c.hasMannerAndConditions
  && c.hasInsuranceProof
  && decide (minInsuranceCents ≤ c.insuranceAmount)
  && c.insuranceCoversAllThreeParties

def okCase : Case :=
  { charitySubjectToAGSupervision := true, inPublicRoadwayFromMotorists := true,
    solicitorsArePublicSafetyEmployees := true, solelyWithinServiceArea := true,
    applicationFiled := true, businessDaysBeforeStart := 10, hasDatesAndTimes := true,
    hasLocations := true, hasMannerAndConditions := true, hasInsuranceProof := true,
    insuranceAmount := 100000000, insuranceCoversAllThreeParties := true }

#guard mayEngageInSolicitation okCase = true
#guard mayEngageInSolicitation { okCase with businessDaysBeforeStart := 9 } = false
#guard mayEngageInSolicitation { okCase with businessDaysBeforeStart := 11 } = true
#guard mayEngageInSolicitation { okCase with insuranceAmount := 99999999 } = false
#guard mayEngageInSolicitation { okCase with insuranceAmount := 100000001 } = true
#guard mayEngageInSolicitation { okCase with charitySubjectToAGSupervision := false } = false
#guard mayEngageInSolicitation { okCase with insuranceCoversAllThreeParties := false } = false
#guard mayEngageInSolicitation { okCase with solelyWithinServiceArea := false } = false
#guard mayEngageInSolicitation { okCase with hasLocations := false } = false
#guard mayEngageInSolicitation {} = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- all requirements met, filed exactly 10 business days ahead, exactly $1,000,000 (P01 P02 P03 P04 P05 P06 P07 P08 P12): not later than 10 business days before; at least $1,000,000
#guard (mayEngageInSolicitation {charitySubjectToAGSupervision := true, solicitorsArePublicSafetyEmployees := true, solelyWithinServiceArea := true, applicationFiled := true, businessDaysBeforeStart := 10, hasDatesAndTimes := true, hasLocations := true, hasMannerAndConditions := true, hasInsuranceProof := true, insuranceAmount := 100000000, insuranceCoversAllThreeParties := true} == true)

-- filed 9 business days ahead (P04): later than 10 business days before start
#guard (mayEngageInSolicitation {charitySubjectToAGSupervision := true, solicitorsArePublicSafetyEmployees := true, solelyWithinServiceArea := true, applicationFiled := true, businessDaysBeforeStart := 9, hasDatesAndTimes := true, hasLocations := true, hasMannerAndConditions := true, hasInsuranceProof := true, insuranceAmount := 100000000, insuranceCoversAllThreeParties := true} == false)

-- filed 11 business days ahead (P04): earlier than the deadline is fine
#guard (mayEngageInSolicitation {charitySubjectToAGSupervision := true, solicitorsArePublicSafetyEmployees := true, solelyWithinServiceArea := true, applicationFiled := true, businessDaysBeforeStart := 11, hasDatesAndTimes := true, hasLocations := true, hasMannerAndConditions := true, hasInsuranceProof := true, insuranceAmount := 100000000, insuranceCoversAllThreeParties := true} == true)

-- filed same day as start (P04): too late
#guard (mayEngageInSolicitation {charitySubjectToAGSupervision := true, solicitorsArePublicSafetyEmployees := true, solelyWithinServiceArea := true, applicationFiled := true, businessDaysBeforeStart := 0, hasDatesAndTimes := true, hasLocations := true, hasMannerAndConditions := true, hasInsuranceProof := true, insuranceAmount := 100000000, insuranceCoversAllThreeParties := true} == false)

-- insurance one cent under $1,000,000 (P08): below at least $1,000,000
#guard (mayEngageInSolicitation {charitySubjectToAGSupervision := true, solicitorsArePublicSafetyEmployees := true, solelyWithinServiceArea := true, applicationFiled := true, businessDaysBeforeStart := 10, hasDatesAndTimes := true, hasLocations := true, hasMannerAndConditions := true, hasInsuranceProof := true, insuranceAmount := 99999999, insuranceCoversAllThreeParties := true} == false)

-- insurance one cent over $1,000,000 (P08): at least $1,000,000
#guard (mayEngageInSolicitation {charitySubjectToAGSupervision := true, solicitorsArePublicSafetyEmployees := true, solelyWithinServiceArea := true, applicationFiled := true, businessDaysBeforeStart := 10, hasDatesAndTimes := true, hasLocations := true, hasMannerAndConditions := true, hasInsuranceProof := true, insuranceAmount := 100000001, insuranceCoversAllThreeParties := true} == true)

-- not an AG-supervised charity (P01 P12): only a charity as defined in (e) may
#guard (mayEngageInSolicitation {charitySubjectToAGSupervision := false, solicitorsArePublicSafetyEmployees := true, solelyWithinServiceArea := true, applicationFiled := true, businessDaysBeforeStart := 10, hasDatesAndTimes := true, hasLocations := true, hasMannerAndConditions := true, hasInsuranceProof := true, insuranceAmount := 100000000, insuranceCoversAllThreeParties := true} == false)

-- solicitors not public safety employees (P02): requirement (1)
#guard (mayEngageInSolicitation {charitySubjectToAGSupervision := true, solicitorsArePublicSafetyEmployees := false, solelyWithinServiceArea := true, applicationFiled := true, businessDaysBeforeStart := 10, hasDatesAndTimes := true, hasLocations := true, hasMannerAndConditions := true, hasInsuranceProof := true, insuranceAmount := 100000000, insuranceCoversAllThreeParties := true} == false)

-- soliciting partly outside service area (P02): solely within the service area
#guard (mayEngageInSolicitation {charitySubjectToAGSupervision := true, solicitorsArePublicSafetyEmployees := true, solelyWithinServiceArea := false, applicationFiled := true, businessDaysBeforeStart := 10, hasDatesAndTimes := true, hasLocations := true, hasMannerAndConditions := true, hasInsuranceProof := true, insuranceAmount := 100000000, insuranceCoversAllThreeParties := true} == false)

-- no application filed (P03): requirement (2)
#guard (mayEngageInSolicitation {charitySubjectToAGSupervision := true, solicitorsArePublicSafetyEmployees := true, solelyWithinServiceArea := true, applicationFiled := false, businessDaysBeforeStart := 10, hasDatesAndTimes := true, hasLocations := true, hasMannerAndConditions := true, hasInsuranceProof := true, insuranceAmount := 100000000, insuranceCoversAllThreeParties := true} == false)

-- application missing dates and times (P05): shall include (A)
#guard (mayEngageInSolicitation {charitySubjectToAGSupervision := true, solicitorsArePublicSafetyEmployees := true, solelyWithinServiceArea := true, applicationFiled := true, businessDaysBeforeStart := 10, hasDatesAndTimes := false, hasLocations := true, hasMannerAndConditions := true, hasInsuranceProof := true, insuranceAmount := 100000000, insuranceCoversAllThreeParties := true} == false)

-- application missing locations (P06): shall include (B)
#guard (mayEngageInSolicitation {charitySubjectToAGSupervision := true, solicitorsArePublicSafetyEmployees := true, solelyWithinServiceArea := true, applicationFiled := true, businessDaysBeforeStart := 10, hasDatesAndTimes := true, hasLocations := false, hasMannerAndConditions := true, hasInsuranceProof := true, insuranceAmount := 100000000, insuranceCoversAllThreeParties := true} == false)

-- application missing manner and conditions (P07): shall include (C)
#guard (mayEngageInSolicitation {charitySubjectToAGSupervision := true, solicitorsArePublicSafetyEmployees := true, solelyWithinServiceArea := true, applicationFiled := true, businessDaysBeforeStart := 10, hasDatesAndTimes := true, hasLocations := true, hasMannerAndConditions := false, hasInsuranceProof := true, insuranceAmount := 100000000, insuranceCoversAllThreeParties := true} == false)

-- no proof of insurance (P08): shall include (D) proof
#guard (mayEngageInSolicitation {charitySubjectToAGSupervision := true, solicitorsArePublicSafetyEmployees := true, solelyWithinServiceArea := true, applicationFiled := true, businessDaysBeforeStart := 10, hasDatesAndTimes := true, hasLocations := true, hasMannerAndConditions := true, hasInsuranceProof := false, insuranceAmount := 100000000, insuranceCoversAllThreeParties := true} == false)

-- policy does not insure all three parties (P08): must insure charity, local agency, and city/county
#guard (mayEngageInSolicitation {charitySubjectToAGSupervision := true, solicitorsArePublicSafetyEmployees := true, solelyWithinServiceArea := true, applicationFiled := true, businessDaysBeforeStart := 10, hasDatesAndTimes := true, hasLocations := true, hasMannerAndConditions := true, hasInsuranceProof := true, insuranceAmount := 200000000, insuranceCoversAllThreeParties := false} == false)

-- late filing and low insurance together (P04 P08): two requirements fail
#guard (mayEngageInSolicitation {charitySubjectToAGSupervision := true, solicitorsArePublicSafetyEmployees := true, solelyWithinServiceArea := true, applicationFiled := true, businessDaysBeforeStart := 9, hasDatesAndTimes := true, hasLocations := true, hasMannerAndConditions := true, hasInsuranceProof := true, insuranceAmount := 50000000, insuranceCoversAllThreeParties := true} == false)

-- nothing done (P01): no requirement met
#guard (mayEngageInSolicitation {} == false)

end CaliforniaLaw.BPC.S17510_25
