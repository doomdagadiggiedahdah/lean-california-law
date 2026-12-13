/-!
# Civil Code § 1785.30

Status: **passed**

## The law

Stats. 2004, Ch. 183, Sec. 31 (AB 3082, 2003-04 session). In force from 2005-01-01.

**P01** Upon notification of the results of a consumer credit reporting agency’s reinvestigation pursuant to Section 1785.16, a consumer may make a written demand on any person furnishing information to the consumer credit reporting agency to correct any information that the consumer believes to be inaccurate.

**P02** The person upon whom the written demand is made shall acknowledge the demand within 30 days.

**P03** The consumer may require the consumer credit reporting agency to indicate on any subsequent reports issued during the dispute that the item or items of information
are in dispute.

**P04** If upon investigation the information is found to be inaccurate or incorrect, the consumer may require the consumer credit reporting agency to delete or correct the item or items of information within a reasonable time.

**P05** If within 90 days the consumer credit reporting agency does not receive any information from the person requested to furnish the same or any communication relative to this information from this person, the consumer credit reporting agency shall delete the information from the report.
-/

/-!
## Choices made where the text is open

- Is the 30-day acknowledgment period counted so that day 30 is on time (I read "within 30 days" that way) and day 31 is late?
- Does "within 90 days" in P05 run from the agency's request to the furnisher, and is day 90 still within it (I read deletion as due after more than 90 days)?
- Must a written demand under P01 exist before the P05 deletion duty applies? I did not require it, because the header gives P05 its own day count.
- What is a "reasonable time" for correcting or deleting under P04? It is left to a court and is not modelled.
- Deletion at exactly 90 days with no response: whether the 90-day period has run on day 90 or only after it.
- Whether the P05 deletion duty depends on a written demand under P01 having been made.
-/

/-!
## Points a checker marked as unclear or missing

- P05 does not say when the 90 days starts or whether day 90 counts. The code measures from the agency's request and requires more than 90 days.
- agencyReceivedAnyResponse has no timing. A response that arrives after the 90 days cannot be told apart from one within them, though P05 requires deletion if nothing arrived within 90 days.
- mustDeleteForNoResponse does not require that a written demand or dispute exists. The request is assumed by daysSinceAgencyRequest.
- the dispute-flag right (P03) and the correction-within-a-reasonable-time right (P04) are not modelled.
-/

namespace CaliforniaLaw.CIV.S1785_30

/-- Facts about a consumer's written demand to a furnisher of credit information (CIV 1785.30). -/
structure Case where
  /-- The consumer made a written demand, after notice of reinvestigation results, on a person furnishing information to the agency, to correct information (P01). -/
  writtenDemandMade : Bool := false
  /-- Days elapsed from the demand to the furnisher's acknowledgment; none if not acknowledged (P02). -/
  acknowledgedAfterDays : Option Nat := none
  /-- Days elapsed since the demand, as of the date asked about (P02). -/
  daysSinceDemand : Nat := 0
  /-- The agency has received from the person requested to furnish the information any information or any communication about it (P05). -/
  agencyReceivedAnyResponse : Bool := false
  /-- Days elapsed since the agency requested the information from that person (P05). -/
  daysSinceAgencyRequest : Nat := 0
  deriving DecidableEq, Repr

/-- True if the furnisher failed to acknowledge the written demand within 30 days (P02): either acknowledged after more than 30 days, or not acknowledged and more than 30 days have passed. False if no written demand was made.
Does NOT cover the dispute-flag or correction rights (P03, P04). -/
-- Law (P01, P02): "a consumer may make a written demand on any person furnishing information ..."
-- "The person upon whom the written demand is made shall acknowledge the demand within 30 days."
-- "Within 30 days" includes day 30; late means more than 30 days.
def acknowledgmentLate (c : Case) : Bool :=
  c.writtenDemandMade &&
    (match c.acknowledgedAfterDays with
     | some d => decide (d > 30)
     | none => decide (c.daysSinceDemand > 30))

/-- True if the agency must delete the information from the report because within 90 days it received no information or communication from the person asked to furnish it (P05).
Does NOT cover the "reasonable time" correction after a finding of inaccuracy (P04). -/
-- Law (P05): "If within 90 days the consumer credit reporting agency does not receive any information
-- from the person requested to furnish the same or any communication relative to this information from this person,
-- the consumer credit reporting agency shall delete the information from the report."
-- Plainest reading: deletion is due once more than 90 days have passed with nothing received.
def mustDeleteForNoResponse (c : Case) : Bool :=
  !c.agencyReceivedAnyResponse && decide (c.daysSinceAgencyRequest > 90)

#guard acknowledgmentLate { writtenDemandMade := true, acknowledgedAfterDays := some 30 } = false
#guard acknowledgmentLate { writtenDemandMade := true, acknowledgedAfterDays := some 31 } = true
#guard acknowledgmentLate { writtenDemandMade := true, acknowledgedAfterDays := some 29 } = false
#guard acknowledgmentLate { writtenDemandMade := true, daysSinceDemand := 30 } = false
#guard acknowledgmentLate { writtenDemandMade := true, daysSinceDemand := 31 } = true
#guard acknowledgmentLate { daysSinceDemand := 60 } = false
#guard mustDeleteForNoResponse { daysSinceAgencyRequest := 90 } = false
#guard mustDeleteForNoResponse { daysSinceAgencyRequest := 91 } = true
#guard mustDeleteForNoResponse { daysSinceAgencyRequest := 89 } = false
#guard mustDeleteForNoResponse { agencyReceivedAnyResponse := true, daysSinceAgencyRequest := 200 } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- acknowledged day 30 (P02): within 30 days
#guard (acknowledgmentLate {writtenDemandMade := true, acknowledgedAfterDays := some 30, daysSinceDemand := 40} == false)

-- acknowledged day 31 (P02): after 30 days
#guard (acknowledgmentLate {writtenDemandMade := true, acknowledgedAfterDays := some 31, daysSinceDemand := 40} == true)

-- acknowledged day 29 (P02): within 30 days
#guard (acknowledgmentLate {writtenDemandMade := true, acknowledgedAfterDays := some 29, daysSinceDemand := 40} == false)

-- not acknowledged, 30 days (P02): time not yet up
#guard (acknowledgmentLate {writtenDemandMade := true, acknowledgedAfterDays := none, daysSinceDemand := 30} == false)

-- not acknowledged, 31 days (P02): 30 days passed
#guard (acknowledgmentLate {writtenDemandMade := true, acknowledgedAfterDays := none, daysSinceDemand := 31} == true)

-- not acknowledged, 29 days (P02): time not up
#guard (acknowledgmentLate {writtenDemandMade := true, acknowledgedAfterDays := none, daysSinceDemand := 29} == false)

-- no demand (P01 P02): no demand to acknowledge
#guard (acknowledgmentLate {writtenDemandMade := false, acknowledgedAfterDays := none, daysSinceDemand := 45} == false)

-- acknowledged day 0 (P02): immediate
#guard (acknowledgmentLate {writtenDemandMade := true, acknowledgedAfterDays := some 0, daysSinceDemand := 45} == false)

-- no response 91 days (P05): 90 days passed with no response
#guard (mustDeleteForNoResponse {writtenDemandMade := true, agencyReceivedAnyResponse := false, daysSinceAgencyRequest := 91} == true)

-- no response 89 days (P05): 90 days not passed
#guard (mustDeleteForNoResponse {writtenDemandMade := true, agencyReceivedAnyResponse := false, daysSinceAgencyRequest := 89} == false)

-- response, 120 days (P05): received communication
#guard (mustDeleteForNoResponse {writtenDemandMade := true, agencyReceivedAnyResponse := true, daysSinceAgencyRequest := 120} == false)

-- response, 91 days (P05): received communication
#guard (mustDeleteForNoResponse {writtenDemandMade := true, agencyReceivedAnyResponse := true, daysSinceAgencyRequest := 91} == false)

-- no response 200 days (P05): well past 90 days
#guard (mustDeleteForNoResponse {writtenDemandMade := true, agencyReceivedAnyResponse := false, daysSinceAgencyRequest := 200} == true)

-- no response day 0 (P05): time not up
#guard (mustDeleteForNoResponse {writtenDemandMade := true, agencyReceivedAnyResponse := false, daysSinceAgencyRequest := 0} == false)

end CaliforniaLaw.CIV.S1785_30
