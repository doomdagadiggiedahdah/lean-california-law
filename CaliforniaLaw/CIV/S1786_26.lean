/-!
# Civil Code § 1786.26

Status: **passed**

## The law

Stats. 2001, Ch. 354, Sec. 14 (AB 655, 2001-02 session). In force from 2002-01-01.

**P01** (a) Except as otherwise provided in subdivision (c), an investigative consumer reporting agency may charge a consumer a fee not exceeding eight dollars ($8) for making disclosures to the consumer pursuant to Sections 1786.10, 1786.11, and 1786.22.

**P02** Any charges shall be indicated to the consumer prior to disclosure.

**P03** (b) An investigative consumer reporting agency shall not impose any charge for providing notice to a consumer required under Section 1786.24, furnishing an
investigative consumer report pursuant to Section 1786.24, or notifying a person pursuant to subdivision (k) of Section 1786.24 of the deletion of information that is found to be inaccurate or that cannot be verified.

**P04** (c) Upon the request of the consumer, an investigative consumer reporting agency shall make all disclosures pursuant to Section 1786.10 and 1786.22 once during any 12-month period without charge to that consumer if the consumer certifies in writing that he or she (1) is unemployed and intends to apply for employment in the 60-day period beginning on the date the certification is made, (2) is a recipient of public welfare assistance, or (3) has reason to believe that the file on the consumer at the investigative consumer reporting agency contains inaccurate information due to fraud.

**P05** (d) An investigative consumer reporting agency shall not impose any charge on a
consumer for providing any notification or making any disclosure required by this title, except as authorized by this section.
-/

/-!
## Choices made where the text is open

- P04 "once during any 12-month period": if the free disclosure was already used, the consumer is charged up to $8. Confirm.
- P04 free disclosure covers 1786.10 and 1786.22 but not 1786.11; the 1786.11 disclosure is modelled as always chargeable up to $8.
- The 60-day intent window in P04(1) is taken as already checked in certUnemployedIntendsToApply.
- The header lumps 1786.10 and 1786.22 into one service; "all disclosures" in P04 is modelled per request, not as a bundle.
- P01 says "not exceeding $8"; the rule returns the maximum (800) and does not set the actual fee.
- A ground flag (e.g. certPublicWelfare) is true but consumerCertifiedInWriting is false: whether the individual "certifies" flags already imply a written certification is unclear from the header, so this case is left out.
-/

/-!
## Points a checker marked as unclear or missing

- 'once during any 12-month period' is modeled as 'a free disclosure was already made in the preceding 12 months'. That is a fair reading of a rolling window.
- the P02 rule that a charge must be indicated before disclosure is not modeled. An unindicated charge would still show as 800 allowed.
- consumerCertifiedInWriting combines the consumer's request with the written certification. The 60-day intent to apply is folded into certUnemployedIntendsToApply, so an unemployed person with no intent to apply cannot be expressed separately.
-/

namespace CaliforniaLaw.CIV.S1786_26

/-- Which service the investigative consumer reporting agency is providing. -/
inductive Service where
  /-- Disclosures under Section 1786.10 or 1786.22 (P01, P04). -/
  | disclosure1786_10or22
  /-- Disclosure under Section 1786.11 (P01). -/
  | disclosure1786_11
  /-- Notice under 1786.24, furnishing a report under 1786.24, or notifying under 1786.24(k) of deletion of inaccurate or unverifiable information (P03). -/
  | notice1786_24
  /-- Any other notification or disclosure required by this title (P05). -/
  | otherRequired
  deriving DecidableEq, Repr

/-- Facts about one request to an investigative consumer reporting agency. -/
structure Case where
  /-- P01-P05: the service being provided. -/
  service : Service := Service.disclosure1786_10or22
  /-- P04: the consumer requested the free disclosure and certified in writing. -/
  consumerCertifiedInWriting : Bool := false
  /-- P04 (1): the consumer certifies being unemployed and intending to apply for employment within 60 days of the certification. -/
  certUnemployedIntendsToApply : Bool := false
  /-- P04 (2): the consumer certifies being a recipient of public welfare assistance. -/
  certPublicWelfare : Bool := false
  /-- P04 (3): the consumer certifies reason to believe the file has inaccurate information due to fraud. -/
  certFraudBelief : Bool := false
  /-- P04: a disclosure under 1786.10 or 1786.22 was already made without charge to this consumer in the preceding 12 months. -/
  freeDisclosureAlreadyInLast12Months : Bool := false
  deriving DecidableEq, Repr

/-- Maximum fee in cents the agency may charge the consumer for this service (P01-P05); 0 means no charge allowed. Does NOT cover whether the charge was indicated before disclosure (P02). -/
-- P01: "Except as otherwise provided in subdivision (c), an investigative consumer reporting
-- agency may charge a consumer a fee not exceeding eight dollars ($8) for making disclosures
-- ... pursuant to Sections 1786.10, 1786.11, and 1786.22."
-- P03: "shall not impose any charge for providing notice ... required under Section 1786.24,
-- furnishing an investigative consumer report pursuant to Section 1786.24, or notifying ..."
-- P04: "Upon the request of the consumer, ... shall make all disclosures pursuant to Section
-- 1786.10 and 1786.22 once during any 12-month period without charge ... if the consumer
-- certifies in writing that he or she (1) is unemployed and intends to apply ..., (2) is a
-- recipient of public welfare assistance, or (3) has reason to believe ... fraud."
-- P05: "shall not impose any charge ... except as authorized by this section."
-- The free-disclosure exception covers 1786.10 and 1786.22 only, not 1786.11. The "or" joins the
-- three certifications (any one suffices); the written certification is also required.
def maxFeeCents (c : Case) : Nat :=
  match c.service with
  | Service.notice1786_24 => 0
  | Service.otherRequired => 0
  | Service.disclosure1786_11 => 800
  | Service.disclosure1786_10or22 =>
      if c.consumerCertifiedInWriting
          && (c.certUnemployedIntendsToApply || c.certPublicWelfare || c.certFraudBelief)
          && !c.freeDisclosureAlreadyInLast12Months then 0
      else 800

#guard maxFeeCents {} = 800
#guard maxFeeCents { service := Service.disclosure1786_11 } = 800
#guard maxFeeCents { service := Service.notice1786_24 } = 0
#guard maxFeeCents { service := Service.otherRequired } = 0
#guard maxFeeCents { consumerCertifiedInWriting := true, certUnemployedIntendsToApply := true } = 0
#guard maxFeeCents { consumerCertifiedInWriting := true, certPublicWelfare := true } = 0
#guard maxFeeCents { consumerCertifiedInWriting := true, certFraudBelief := true } = 0
#guard maxFeeCents { consumerCertifiedInWriting := true, certFraudBelief := true, freeDisclosureAlreadyInLast12Months := true } = 800
#guard maxFeeCents { consumerCertifiedInWriting := true } = 800
#guard maxFeeCents { certPublicWelfare := true } = 800
#guard maxFeeCents { service := Service.disclosure1786_11, consumerCertifiedInWriting := true, certPublicWelfare := true } = 800
#guard maxFeeCents { service := Service.notice1786_24, consumerCertifiedInWriting := true } = 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- 1786.10/22 disclosure, no certification (P01): fee not exceeding $8
#guard (maxFeeCents {service := Service.disclosure1786_10or22} == 800)

-- 1786.11 disclosure (P01): fee not exceeding $8
#guard (maxFeeCents {service := Service.disclosure1786_11} == 800)

-- 1786.24 notice (P03): no charge for 1786.24 notices/reports
#guard (maxFeeCents {service := Service.notice1786_24} == 0)

-- other required notification (P05): no charge except as authorized by this section
#guard (maxFeeCents {service := Service.otherRequired} == 0)

-- certified unemployed, first free in 12 months (P04): (c)(1) free once per 12 months
#guard (maxFeeCents {service := Service.disclosure1786_10or22, consumerCertifiedInWriting := true, certUnemployedIntendsToApply := true} == 0)

-- certified welfare (P04): (c)(2)
#guard (maxFeeCents {service := Service.disclosure1786_10or22, consumerCertifiedInWriting := true, certPublicWelfare := true} == 0)

-- certified fraud (P04): (c)(3)
#guard (maxFeeCents {service := Service.disclosure1786_10or22, consumerCertifiedInWriting := true, certFraudBelief := true} == 0)

-- certified welfare, already free this year (P01 P04): free only once in 12 months; otherwise $8 cap
#guard (maxFeeCents {service := Service.disclosure1786_10or22, consumerCertifiedInWriting := true, certPublicWelfare := true, freeDisclosureAlreadyInLast12Months := true} == 800)

-- written certification with no ground (P01 P04): needs one of the three grounds
#guard (maxFeeCents {service := Service.disclosure1786_10or22, consumerCertifiedInWriting := true} == 800)

-- 1786.11 with fraud certification (P01 P04): (c) covers only 1786.10 and 1786.22 disclosures
#guard (maxFeeCents {service := Service.disclosure1786_11, consumerCertifiedInWriting := true, certFraudBelief := true} == 800)

-- 1786.24 notice with certification, already free (P03): 1786.24 notices never charged
#guard (maxFeeCents {service := Service.notice1786_24, consumerCertifiedInWriting := true, certFraudBelief := true, freeDisclosureAlreadyInLast12Months := true} == 0)

-- other required, all grounds (P05): no charge
#guard (maxFeeCents {service := Service.otherRequired, consumerCertifiedInWriting := true, certUnemployedIntendsToApply := true} == 0)

-- all three grounds (P04): free
#guard (maxFeeCents {service := Service.disclosure1786_10or22, consumerCertifiedInWriting := true, certUnemployedIntendsToApply := true, certPublicWelfare := true, certFraudBelief := true} == 0)

end CaliforniaLaw.CIV.S1786_26
