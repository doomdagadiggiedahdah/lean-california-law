/-!
# Civil Code § 1786.22

Status: **passed**

## The law

Stats. 1976, Ch. 666. In force from between 1976-01-01 and 1978-01-01 (exact day not in files).

**P01** (a) An investigative consumer reporting agency shall supply files and information required under Section 1786.10 during normal business hours and on reasonable notice.

**P02** (b) Files maintained on a consumer shall be made available for the consumer’s visual inspection, as follows:

**P03** (1) In person, if he appears in person and furnishes proper identification.

**P04** A copy of his file shall also be available to the consumer for a fee not to exceed the actual costs of duplication services provided.

**P05** (2) By certified mail, if he makes a written request, with proper identification, for copies to be sent to a specified addressee.

**P06** Investigative consumer reporting agencies complying with requests for certified mailings under this section shall not be liable for disclosures to third parties caused by mishandling of mail after such mailings leave the investigative consumer reporting agencies.

**P07** (3) A summary of all information contained in files on a consumer and required to be provided by Section 1786.10 shall be provided by telephone, if the consumer has made a written request, with proper identification for telephone disclosure, and the toll charge, if any, for the telephone call is prepaid by or charged directly to the consumer.

**P08** (c) The term “proper identification” as used in subdivision (b) shall mean that information
generally deemed sufficient to identify a person.

**P09** Such information includes documents such as a valid driver’s license, social security account number, military identification card, and credit cards.

**P10** Only if the consumer is unable to reasonably identify himself with the information described above, may an investigative consumer reporting agency require additional information concerning the consumer’s employment and personal or family history in order to verify his identity.

**P11** (d) The investigative consumer reporting agency shall provide trained personnel to explain to the consumer any information furnished him pursuant to Section 1786.10.

**P12** (e) The investigative consumer reporting agency shall provide a written explanation of any coded information contained in files maintained on a consumer.

**P13** This written explanation shall be distributed whenever a file is provided to a consumer for
visual inspection as required under Section 1786.22.

**P14** (f) The consumer shall be permitted to be accompanied by one other person of his choosing, who shall furnish reasonable identification.

**P15** An investigative consumer reporting agency may require the consumer to furnish a written statement granting permission to the consumer reporting agency to discuss the consumer’s file in such person’s presence.
-/

/-!
## Choices made where the text is open

- P01: do business hours and reasonable notice apply to all three request kinds (assumed yes)?
- P07: "toll charge, if any": I treat tollPrepaidOrCharged as true when there is no charge. Please confirm the caller sets it that way.
- P04: the fee cap is stated for in-person requests only. I return 0 for the other kinds; should it be the actual cost for them as well?
- P08/P09: what counts as "proper identification" is left to the caller; the examples are not exhaustive.
- P10: if the consumer is unable to identify with ordinary information and then supplies the additional information, does properIdentification become true? I assumed the caller sets it.
- P14/P15: the header has no fact for the agency requiring a written statement granting permission to discuss the file; I did not model it.
- P03: "visual inspection" and "copy" are both mentioned; I treat the duty as met by making the file available in person.
- Whether a consumer who lacks ordinary proper identification but is unable to identify themself and supplies additional information (P10) must be given disclosure; left out.
- Whether the business-hours and reasonable-notice requirements of (a) apply to mail and telephone requests; only tested for in-person requests the failure of these conditions.
-/

/-!
## Points a checker marked as unclear or missing

- The P01 business-hours and reasonable-notice conditions are applied to all three request kinds.
- The P04 copy fee cap is stated only for in-person requests. For certified-mail copies (P05) the section names no fee, and the code returns 0.
- The P15 written permission statement the agency may require before discussing the file with a companion is not modeled in mustAllowCompanion.
-/

namespace CaliforniaLaw.CIV.S1786_22

/-- How the consumer asks for disclosure (P02-P07). -/
inductive RequestKind where
  /-- Consumer appears in person (P03). -/
  | inPerson
  /-- Written request for copies sent by certified mail to a specified addressee (P05). -/
  | certifiedMail
  /-- Request for a telephone summary (P07). -/
  | telephone
  deriving DecidableEq, Repr

/-- Facts about one consumer's request to an investigative consumer reporting agency (CIV 1786.22). -/
structure Case where
  /-- Kind of request (P03, P05, P07). -/
  kind : RequestKind := RequestKind.inPerson
  /-- The request is made during normal business hours (P01). -/
  duringBusinessHours : Bool := false
  /-- The consumer gave reasonable notice (P01). -/
  reasonableNotice : Bool := false
  /-- The consumer furnishes proper identification, such as a valid driver's license, social security number, military ID or credit card (P03, P08, P09). -/
  properIdentification : Bool := false
  /-- The consumer made a written request (needed for certified mail and telephone) (P05, P07). -/
  writtenRequest : Bool := false
  /-- The toll charge, if any, for a telephone call is prepaid by or charged directly to the consumer (P07). -/
  tollPrepaidOrCharged : Bool := false
  /-- The agency's actual cost of duplication for a copy, in cents (P04). -/
  actualDuplicationCostCents : Nat := 0
  /-- The consumer is unable to reasonably identify themself with the ordinary identification (P10). -/
  unableToIdentifyOrdinarily : Bool := false
  /-- The consumer wants to be accompanied by one other person (P14). -/
  bringsCompanion : Bool := false
  /-- The companion furnishes reasonable identification (P14). -/
  companionIdentified : Bool := false
  deriving DecidableEq, Repr

/-- True if the agency must make the file or summary available under the request (subdivisions (a),(b)). Does NOT cover explanation duties in (d),(e). -/
-- (a) "shall supply files and information ... during normal business hours and on reasonable notice."
-- (b)(1) "In person, if he appears in person and furnishes proper identification."
-- (b)(2) "By certified mail, if he makes a written request, with proper identification ..."
-- (b)(3) "... by telephone, if the consumer has made a written request, with proper identification
-- for telephone disclosure, and the toll charge, if any, ... is prepaid by or charged directly to the consumer."
-- Reading chosen: business hours and reasonable notice apply to all three kinds.
def mustDisclose (c : Case) : Bool :=
  c.duringBusinessHours && c.reasonableNotice &&
  (match c.kind with
   | RequestKind.inPerson => c.properIdentification
   | RequestKind.certifiedMail => c.writtenRequest && c.properIdentification
   | RequestKind.telephone => c.writtenRequest && c.properIdentification && c.tollPrepaidOrCharged)

/-- Maximum fee in cents the agency may charge for a copy of the file given to a consumer who appears in person (P04). -/
-- "A copy of his file shall also be available to the consumer for a fee not to exceed the actual costs
-- of duplication services provided."
-- Reading chosen: the cap is stated for the in-person case; other kinds get 0 (no fee authorised here).
def maxCopyFeeCents (c : Case) : Nat :=
  match c.kind with
  | RequestKind.inPerson => c.actualDuplicationCostCents
  | _ => 0

/-- True if the agency may require additional employment and personal or family history information to verify identity (P10). -/
-- "Only if the consumer is unable to reasonably identify himself with the information described above,
-- may an investigative consumer reporting agency require additional information concerning the
-- consumer's employment and personal or family history in order to verify his identity."
def mayRequireAdditionalIdInfo (c : Case) : Bool :=
  c.unableToIdentifyOrdinarily

/-- True if the agency must permit the consumer to be accompanied by one other person (P14). -/
-- "The consumer shall be permitted to be accompanied by one other person of his choosing, who shall
-- furnish reasonable identification."
def mustAllowCompanion (c : Case) : Bool :=
  c.bringsCompanion && c.companionIdentified

-- Tests
#guard mustDisclose { duringBusinessHours := true, reasonableNotice := true, properIdentification := true }
#guard !(mustDisclose { duringBusinessHours := true, reasonableNotice := true })
#guard !(mustDisclose { duringBusinessHours := false, reasonableNotice := true, properIdentification := true })
#guard !(mustDisclose { duringBusinessHours := true, reasonableNotice := false, properIdentification := true })
#guard mustDisclose { kind := RequestKind.certifiedMail, duringBusinessHours := true, reasonableNotice := true, properIdentification := true, writtenRequest := true }
#guard !(mustDisclose { kind := RequestKind.certifiedMail, duringBusinessHours := true, reasonableNotice := true, properIdentification := true })
#guard mustDisclose { kind := RequestKind.telephone, duringBusinessHours := true, reasonableNotice := true, properIdentification := true, writtenRequest := true, tollPrepaidOrCharged := true }
#guard !(mustDisclose { kind := RequestKind.telephone, duringBusinessHours := true, reasonableNotice := true, properIdentification := true, writtenRequest := true })
#guard maxCopyFeeCents { actualDuplicationCostCents := 250 } == 250
#guard maxCopyFeeCents { actualDuplicationCostCents := 0 } == 0
#guard maxCopyFeeCents { kind := RequestKind.telephone, actualDuplicationCostCents := 250 } == 0
#guard mayRequireAdditionalIdInfo { unableToIdentifyOrdinarily := true }
#guard !(mayRequireAdditionalIdInfo {})
#guard mustAllowCompanion { bringsCompanion := true, companionIdentified := true }
#guard !(mustAllowCompanion { bringsCompanion := true })
#guard !(mustAllowCompanion { companionIdentified := true })

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- in person, ID, hours, notice (P01 P03): in person with proper ID
#guard (mustDisclose {kind := RequestKind.inPerson, duringBusinessHours := true, reasonableNotice := true, properIdentification := true} == true)

-- in person without ID (P03): proper ID required
#guard (mustDisclose {kind := RequestKind.inPerson, duringBusinessHours := true, reasonableNotice := true, properIdentification := false} == false)

-- in person outside business hours (P01): during normal business hours
#guard (mustDisclose {kind := RequestKind.inPerson, duringBusinessHours := false, reasonableNotice := true, properIdentification := true} == false)

-- in person without reasonable notice (P01): on reasonable notice
#guard (mustDisclose {kind := RequestKind.inPerson, duringBusinessHours := true, reasonableNotice := false, properIdentification := true} == false)

-- certified mail, written, ID (P05): written request with proper ID
#guard (mustDisclose {kind := RequestKind.certifiedMail, duringBusinessHours := true, reasonableNotice := true, properIdentification := true, writtenRequest := true} == true)

-- certified mail, not written (P05): written request required
#guard (mustDisclose {kind := RequestKind.certifiedMail, duringBusinessHours := true, reasonableNotice := true, properIdentification := true, writtenRequest := false} == false)

-- certified mail, no ID (P05): proper ID required
#guard (mustDisclose {kind := RequestKind.certifiedMail, duringBusinessHours := true, reasonableNotice := true, properIdentification := false, writtenRequest := true} == false)

-- telephone, all conditions (P07): all telephone conditions
#guard (mustDisclose {kind := RequestKind.telephone, duringBusinessHours := true, reasonableNotice := true, properIdentification := true, writtenRequest := true, tollPrepaidOrCharged := true} == true)

-- telephone, toll not paid (P07): toll must be prepaid or charged
#guard (mustDisclose {kind := RequestKind.telephone, duringBusinessHours := true, reasonableNotice := true, properIdentification := true, writtenRequest := true, tollPrepaidOrCharged := false} == false)

-- telephone, not written (P07): written request required
#guard (mustDisclose {kind := RequestKind.telephone, duringBusinessHours := true, reasonableNotice := true, properIdentification := true, writtenRequest := false, tollPrepaidOrCharged := true} == false)

-- telephone, no ID (P07): proper ID required
#guard (mustDisclose {kind := RequestKind.telephone, duringBusinessHours := true, reasonableNotice := true, properIdentification := false, writtenRequest := true, tollPrepaidOrCharged := true} == false)

-- copy fee equals actual cost (P04): not to exceed actual costs
#guard (maxCopyFeeCents {actualDuplicationCostCents := 1234} == 1234)

-- copy fee zero cost (P04): actual cost 0
#guard (maxCopyFeeCents {actualDuplicationCostCents := 0} == 0)

-- additional ID info when unable (P10): only if unable
#guard (mayRequireAdditionalIdInfo {unableToIdentifyOrdinarily := true} == true)

-- no additional ID info when able (P10): only if unable
#guard (mayRequireAdditionalIdInfo {unableToIdentifyOrdinarily := false, properIdentification := true} == false)

-- companion identified (P14): one person with reasonable ID
#guard (mustAllowCompanion {bringsCompanion := true, companionIdentified := true} == true)

-- companion not identified (P14): companion must furnish ID
#guard (mustAllowCompanion {bringsCompanion := true, companionIdentified := false} == false)

-- no companion (P14): no companion
#guard (mustAllowCompanion {bringsCompanion := false, companionIdentified := true} == false)

end CaliforniaLaw.CIV.S1786_22
