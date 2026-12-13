/-!
# Civil Code § 1786.12

Status: **passed**

## The law

Stats. 1998, Ch. 988, Sec. 4 (SB 1454, 1997-98 session). In force from 1999-01-01.

**P01** An investigative consumer reporting agency shall only furnish an investigative consumer report under the following circumstances:

**P02** (a) In response to the order of a court having jurisdiction to issue the order.

**P03** (b) In compliance with a lawful subpoena issued by a court of competent jurisdiction.

**P04** (c) In accordance with the written instructions of the consumer to whom
it relates.

**P05** (d) To a person that it has reason to believe:

**P06** (1) Intends to use the information for employment purposes; or

**P07** (2) Intends to use the information serving as a factor in determining a consumer’s eligibility for insurance or the rate for any insurance; or

**P08** (3) Intends to use the information in connection with a determination of the consumer’s eligibility for a license or other benefit granted by a governmental instrumentality required by law to consider the applicant’s financial responsibility or status; or

**P09** (4) Intends to use the information in connection with an order of a court of competent jurisdiction to provide support where the imposition or enforcement of the order involves
the consumer; or

**P10** (5) Intends to use the information in connection with the hiring of a dwelling unit, as defined in subdivision (c) of Section 1940.

**P11** (e) An investigative consumer reporting agency shall not prepare or furnish an investigative consumer report to a person described in subdivision (d) unless the agency has received the certification under paragraph (4) of subdivision (a) of Section 1786.16 from the person requesting the report.

**P12** (f) An investigative consumer reporting agency shall not furnish an investigative consumer report to a person described in subdivision (d) if that report contains medical information about a consumer, unless the consumer consents to the furnishing of the report.
-/

/-!
## Choices made where the text is open

- (e) and (f) say "a person described in subdivision (d)". If the recipient has a (d) purpose and the report is also furnished by court order, subpoena or consumer instruction, are certification and medical consent still required? The header treats the routes as independent and I followed it.
- Does medical information need consumer consent on the court order and subpoena routes? I said no.
- Is the certification only required for the (d) route, or also for "prepare" (not just furnish) under (e)? I only modelled furnishing.
- Court order, subpoena or consumer written instructions where the recipient is also a (d) person (a (d) purpose flag is true) but no certification was received: (e) forbids furnishing to "a person described in (d)" without certification, which may or may not override (a)-(c).
- Same, where the report contains medical information and the consumer has not consented: (f) may or may not override (a)-(c).
- Furnishing on the consumer's written instructions where the report contains medical information: whether the instructions themselves count as consent.
-/

/-!
## Points a checker marked as unclear or missing

- whether a court order or subpoena (routes (a)/(b)) overrides the (e)/(f) limits when the recipient is also a (d) person is less clear; no counterexample is claimed for those routes.
- whether a consumer's written instructions also count as 'consent' under (f) is arguable; the first counterexample (missing certification) does not depend on that question.
- When the recipient fits subdivision (d) and the report is also requested under (a), (b) or (c), the code still requires the (e) certification and the (f) medical consent. These are fair readings because (e) and (f) refer to 'a person described in subdivision (d)'.
- audit 1 case 1: One reading: consumerConsents is false, so (f) bars furnishing a report that contains medical information (claim true). Other reading: the consumer's written instructions to furnish this report are themselves consent 'to the furnishing of the report', so (f) is satisfied and furnishing is allowed (claim false). Both readings are fair.
-/

namespace CaliforniaLaw.CIV.S1786_12

/-- A proposed furnishing of an investigative consumer report. -/
structure Case where
  /-- Furnished in response to an order of a court having jurisdiction to issue it (P02). -/
  courtOrder : Bool := false
  /-- Furnished in compliance with a lawful subpoena from a court of competent jurisdiction (P03). -/
  subpoena : Bool := false
  /-- Furnished in accordance with the written instructions of the consumer the report relates to (P04). -/
  consumerWrittenInstructions : Bool := false
  /-- The agency has reason to believe the recipient intends to use it for employment purposes (P06). -/
  reasonEmployment : Bool := false
  /-- ... as a factor in eligibility for insurance or its rate (P07). -/
  reasonInsurance : Bool := false
  /-- ... for eligibility for a license or governmental benefit requiring consideration of financial responsibility or status (P08). -/
  reasonGovernmentLicenseOrBenefit : Bool := false
  /-- ... in connection with a court support order involving the consumer (P09). -/
  reasonSupportOrder : Bool := false
  /-- ... in connection with hiring a dwelling unit as defined in Section 1940(c) (P10). -/
  reasonDwellingHire : Bool := false
  /-- The agency has received the certification under Section 1786.16(a)(4) from the person requesting the report (P11). -/
  certificationReceived : Bool := false
  /-- The report contains medical information about the consumer (P12). -/
  containsMedicalInfo : Bool := false
  /-- The consumer consents to furnishing the report (P12). -/
  consumerConsents : Bool := false
  deriving DecidableEq, Repr

-- Helper: a person described in (d): the agency has reason to believe any one of the five uses ("or").
def describedInD (c : Case) : Bool :=
  c.reasonEmployment || c.reasonInsurance || c.reasonGovernmentLicenseOrBenefit
    || c.reasonSupportOrder || c.reasonDwellingHire

/-- Whether the agency may furnish the report. Court order, subpoena and consumer instructions are independent routes; the (d) purposes route (a person described in (d)) also needs the certification (P11) and, if medical information is in the report, the consumer's consent (P12). Does NOT cover the content of the certification. -/
-- "shall only furnish an investigative consumer report under the following circumstances: (a) court
-- order. (b) lawful subpoena. (c) written instructions of the consumer. (d) To a person that it has
-- reason to believe [any of five uses]."
-- (e) "shall not prepare or furnish ... to a person described in subdivision (d) unless the agency has
-- received the certification"; (f) "shall not furnish ... to a person described in subdivision (d) if
-- that report contains medical information ..., unless the consumer consents".
-- (e) and (f) attach to the recipient ("a person described in subdivision (d)"), not to the route:
-- if the recipient is described in (d), certification (and consent for medical information) is
-- required even when the report is also asked for under (a), (b) or (c).
def mayFurnishReport (c : Case) : Bool :=
  (c.courtOrder || c.subpoena || c.consumerWrittenInstructions || describedInD c) &&
  (!describedInD c || (c.certificationReceived && (!c.containsMedicalInfo || c.consumerConsents)))

-- Tests
#guard mayFurnishReport { courtOrder := true }
#guard mayFurnishReport { subpoena := true }
#guard mayFurnishReport { consumerWrittenInstructions := true }
#guard mayFurnishReport { courtOrder := true, containsMedicalInfo := true }
#guard !(mayFurnishReport {})
#guard !(mayFurnishReport { consumerWrittenInstructions := true, reasonEmployment := true })
#guard mayFurnishReport { consumerWrittenInstructions := true, reasonEmployment := true, certificationReceived := true }
#guard !(mayFurnishReport { courtOrder := true, reasonInsurance := true, certificationReceived := true, containsMedicalInfo := true })
#guard mayFurnishReport { reasonEmployment := true, certificationReceived := true }
#guard mayFurnishReport { reasonDwellingHire := true, certificationReceived := true }
#guard !(mayFurnishReport { reasonInsurance := true })
#guard !(mayFurnishReport { certificationReceived := true })
#guard !(mayFurnishReport { reasonSupportOrder := true, certificationReceived := true, containsMedicalInfo := true })
#guard mayFurnishReport { reasonSupportOrder := true, certificationReceived := true, containsMedicalInfo := true, consumerConsents := true }
#guard mayFurnishReport { reasonGovernmentLicenseOrBenefit := true, certificationReceived := true, consumerConsents := true }

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- court order (P02): (a)
#guard (mayFurnishReport {courtOrder := true} == true)

-- subpoena (P03): (b)
#guard (mayFurnishReport {subpoena := true} == true)

-- consumer written instructions (P04): (c)
#guard (mayFurnishReport {consumerWrittenInstructions := true} == true)

-- nothing (P01): only under listed circumstances
#guard (mayFurnishReport {} == false)

-- employment with certification (P06 P11): (d)(1) with certification
#guard (mayFurnishReport {reasonEmployment := true, certificationReceived := true} == true)

-- employment without certification (P06 P11): (e)
#guard (mayFurnishReport {reasonEmployment := true} == false)

-- insurance with certification (P07 P11): (d)(2)
#guard (mayFurnishReport {reasonInsurance := true, certificationReceived := true} == true)

-- government license with certification (P08 P11): (d)(3)
#guard (mayFurnishReport {reasonGovernmentLicenseOrBenefit := true, certificationReceived := true} == true)

-- support order with certification (P09 P11): (d)(4)
#guard (mayFurnishReport {reasonSupportOrder := true, certificationReceived := true} == true)

-- dwelling with certification (P10 P11): (d)(5)
#guard (mayFurnishReport {reasonDwellingHire := true, certificationReceived := true} == true)

-- dwelling without certification (P10 P11): (e)
#guard (mayFurnishReport {reasonDwellingHire := true} == false)

-- certification but no purpose (P05 P11): no listed circumstance
#guard (mayFurnishReport {certificationReceived := true} == false)

-- medical info, no consent (P06 P11 P12): (f)
#guard (mayFurnishReport {reasonEmployment := true, certificationReceived := true, containsMedicalInfo := true} == false)

-- medical info with consent (P06 P11 P12): unless consumer consents
#guard (mayFurnishReport {reasonEmployment := true, certificationReceived := true, containsMedicalInfo := true, consumerConsents := true} == true)

-- consent without medical info (P07 P11 P12): consent harmless
#guard (mayFurnishReport {reasonInsurance := true, certificationReceived := true, consumerConsents := true} == true)

-- medical consented but no certification (P07 P11 P12): (e) still needs certification
#guard (mayFurnishReport {reasonInsurance := true, containsMedicalInfo := true, consumerConsents := true} == false)

-- court order with medical info, no (d) purpose (P02 P12): (f) only for persons described in (d)
#guard (mayFurnishReport {courtOrder := true, containsMedicalInfo := true} == true)

-- subpoena, no certification, no (d) purpose (P03 P11): (e) only for (d) persons
#guard (mayFurnishReport {subpoena := true, certificationReceived := false} == true)

-- audit 1 case 0 (whole section): The agency has reason to believe the recipient intends employment use, so the recipient is a person described in (d). Subdivision (e) is a flat ban without the certification, and the consumer's written instructions under (c) do not override it. So the agency may not furnish the report.
#guard (mayFurnishReport { consumerWrittenInstructions := true, reasonEmployment := true } == false)

end CaliforniaLaw.CIV.S1786_12
