/-!
# Labor Code § 1308.8

Status: **passed**

## The law

Stats. 2019, Ch. 632, Sec. 14.5 (AB 1622, 2019-20 session). In force from 2020-01-01.

**P01** (a) No infant under the age of one month may be employed in the entertainment industry unless a licensed physician and surgeon who is board certified in either pediatrics
or family medicine
provides written certification that the infant is at least 15 days old and, in their medical opinion, the infant was carried to full term, was of normal birth weight, is physically capable of handling the stress of working in the entertainment industry, and the infant’s lungs, eyes, heart, and immune system are sufficiently developed to withstand the potential risks.

**P02** (b) Any parent, guardian, or employer of a minor, and any officer or agent of an employer of a minor, who directly or indirectly violates subdivision (a), or who
causes or suffers a violation of subdivision (a), with respect to that minor, is guilty of a misdemeanor punishable by a fine of not less than two thousand five hundred dollars ($2,500) nor more than five thousand dollars ($5,000), by imprisonment in the county jail for not more than 60 days, or by both that fine and imprisonment.
-/

/-!
## Choices made where the text is open

- Must the infant actually be at least 15 days old, or only the certification say so? I required only the certification statement and did not check ageDays.
- "Under the age of one month" is taken from the underOneMonth flag; the section does not say how many days a month is.
- employmentAllowed does not depend on whether the infant is actually employed; only the fine does. Is that the right split?
- "Licensed physician and surgeon" is taken to be covered by the written-certification flag; the header has no separate flag for the license.
- An infant actually younger than 15 days whose certification nonetheless states at least 15 days: whether the actual age or the certification controls.
- Result when the infant is not employed (isEmployed false): no employment to allow or forbid.
-/

/-!
## Points a checker marked as unclear or missing

- P01 requires a written certification that the infant is at least 15 days old. The code checks what the certification says (certifiesAtLeast15Days), not the infant's actual ageDays. That matches the words 'provides written certification that'.
- underOneMonth and ageDays are separate inputs and are not checked against each other. ageDays is never used.
-/

namespace CaliforniaLaw.LAB.S1308_8

/-- Employment of an infant in the entertainment industry (LAB 1308.8). -/
structure Case where
  /-- The infant is under one month of age (P01). -/
  underOneMonth : Bool := true
  /-- The infant's age in days (P01). -/
  ageDays : Nat := 0
  /-- The infant is (or is being) employed in the entertainment industry (P01). -/
  isEmployed : Bool := true
  /-- There is a written certification from a licensed physician and surgeon (P01). -/
  hasWrittenCertification : Bool := false
  /-- The certifying physician is board certified in pediatrics or family medicine (P01). -/
  physicianBoardCertifiedPedsOrFamily : Bool := false
  /-- The certification states the infant is at least 15 days old (P01). -/
  certifiesAtLeast15Days : Bool := false
  /-- The certification states, in the physician's opinion, the infant was carried to full term (P01). -/
  certifiesFullTerm : Bool := false
  /-- The certification states normal birth weight (P01). -/
  certifiesNormalBirthWeight : Bool := false
  /-- The certification states the infant is physically capable of handling the stress of the work (P01). -/
  certifiesCapableOfStress : Bool := false
  /-- The certification states lungs, eyes, heart and immune system are sufficiently developed to withstand the risks (P01). -/
  certifiesOrgansDeveloped : Bool := false
  /-- The person asked about is a parent, guardian, employer, or officer or agent of an employer of the infant, and directly or indirectly violates or causes or suffers the violation (P02). -/
  personIsCoveredPerson : Bool := false
  deriving DecidableEq, Repr

-- Helper: the written certification is by a board certified physician and covers every item.
-- "a licensed physician and surgeon who is board certified in either pediatrics or family
-- medicine provides written certification that the infant is at least 15 days old and, in
-- their medical opinion, the infant was carried to full term, was of normal birth weight, is
-- physically capable of handling the stress ..., and the infant's lungs, eyes, heart, and
-- immune system are sufficiently developed"
-- Reading: all items are required; the certification must state them (the infant's actual
-- age in days is not separately checked).
def certificationComplete (c : Case) : Bool :=
  c.hasWrittenCertification && c.physicianBoardCertifiedPedsOrFamily
    && c.certifiesAtLeast15Days && c.certifiesFullTerm && c.certifiesNormalBirthWeight
    && c.certifiesCapableOfStress && c.certifiesOrgansDeveloped

/-- Whether employment of this infant is allowed under subdivision (a); true if not under one month. Does NOT cover penalties. -/
-- "No infant under the age of one month may be employed in the entertainment industry unless"
-- the certification above is provided.
def employmentAllowed (c : Case) : Bool :=
  !c.underOneMonth || certificationComplete c

/-- The maximum fine in cents the covered person faces under subdivision (b) for a violation of (a); 0 if there is no violation or the person is not covered. Does NOT cover jail (up to 60 days) or the minimum fine. -/
-- "guilty of a misdemeanor punishable by a fine of not less than two thousand five hundred
-- dollars ($2,500) nor more than five thousand dollars ($5,000)" -> 500000 cents.
-- A violation needs the infant to be employed without permission.
def maxFineCents (c : Case) : Nat :=
  if c.personIsCoveredPerson && c.isEmployed && !employmentAllowed c then 500000 else 0

#guard employmentAllowed { underOneMonth := false } == true
#guard employmentAllowed {} == false
#guard employmentAllowed { hasWrittenCertification := true, physicianBoardCertifiedPedsOrFamily := true, certifiesAtLeast15Days := true, certifiesFullTerm := true, certifiesNormalBirthWeight := true, certifiesCapableOfStress := true, certifiesOrgansDeveloped := true } == true
#guard employmentAllowed { hasWrittenCertification := true, physicianBoardCertifiedPedsOrFamily := false, certifiesAtLeast15Days := true, certifiesFullTerm := true, certifiesNormalBirthWeight := true, certifiesCapableOfStress := true, certifiesOrgansDeveloped := true } == false
#guard employmentAllowed { hasWrittenCertification := true, physicianBoardCertifiedPedsOrFamily := true, certifiesAtLeast15Days := false, certifiesFullTerm := true, certifiesNormalBirthWeight := true, certifiesCapableOfStress := true, certifiesOrgansDeveloped := true } == false
#guard employmentAllowed { hasWrittenCertification := true, physicianBoardCertifiedPedsOrFamily := true, certifiesAtLeast15Days := true, certifiesFullTerm := true, certifiesNormalBirthWeight := true, certifiesCapableOfStress := true, certifiesOrgansDeveloped := false } == false
#guard employmentAllowed { hasWrittenCertification := false, physicianBoardCertifiedPedsOrFamily := true, certifiesAtLeast15Days := true, certifiesFullTerm := true, certifiesNormalBirthWeight := true, certifiesCapableOfStress := true, certifiesOrgansDeveloped := true } == false
#guard maxFineCents { personIsCoveredPerson := true } == 500000
#guard maxFineCents { personIsCoveredPerson := false } == 0
#guard maxFineCents { personIsCoveredPerson := true, underOneMonth := false } == 0
#guard maxFineCents { personIsCoveredPerson := true, isEmployed := false } == 0
#guard maxFineCents { personIsCoveredPerson := true, hasWrittenCertification := true, physicianBoardCertifiedPedsOrFamily := true, certifiesAtLeast15Days := true, certifiesFullTerm := true, certifiesNormalBirthWeight := true, certifiesCapableOfStress := true, certifiesOrgansDeveloped := true } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- full certification, 15 days old (P01): all certification elements present
#guard (employmentAllowed {ageDays := 15, hasWrittenCertification := true, physicianBoardCertifiedPedsOrFamily := true, certifiesAtLeast15Days := true, certifiesFullTerm := true, certifiesNormalBirthWeight := true, certifiesCapableOfStress := true, certifiesOrgansDeveloped := true} == true)

-- 14 days old, cannot certify 15 days (P01): certification of at least 15 days missing
#guard (employmentAllowed {ageDays := 14, hasWrittenCertification := true, physicianBoardCertifiedPedsOrFamily := true, certifiesAtLeast15Days := false, certifiesFullTerm := true, certifiesNormalBirthWeight := true, certifiesCapableOfStress := true, certifiesOrgansDeveloped := true} == false)

-- no written certification (P01): certification required
#guard (employmentAllowed {ageDays := 20} == false)

-- physician not board certified (P01): must be pediatrics or family medicine board certified
#guard (employmentAllowed {ageDays := 20, hasWrittenCertification := true, physicianBoardCertifiedPedsOrFamily := false, certifiesAtLeast15Days := true, certifiesFullTerm := true, certifiesNormalBirthWeight := true, certifiesCapableOfStress := true, certifiesOrgansDeveloped := true} == false)

-- not full term (P01): full term required
#guard (employmentAllowed {ageDays := 20, hasWrittenCertification := true, physicianBoardCertifiedPedsOrFamily := true, certifiesAtLeast15Days := true, certifiesFullTerm := false, certifiesNormalBirthWeight := true, certifiesCapableOfStress := true, certifiesOrgansDeveloped := true} == false)

-- not normal birth weight (P01): normal birth weight required
#guard (employmentAllowed {ageDays := 20, hasWrittenCertification := true, physicianBoardCertifiedPedsOrFamily := true, certifiesAtLeast15Days := true, certifiesFullTerm := true, certifiesNormalBirthWeight := false, certifiesCapableOfStress := true, certifiesOrgansDeveloped := true} == false)

-- not capable of stress (P01): capability required
#guard (employmentAllowed {ageDays := 20, hasWrittenCertification := true, physicianBoardCertifiedPedsOrFamily := true, certifiesAtLeast15Days := true, certifiesFullTerm := true, certifiesNormalBirthWeight := true, certifiesCapableOfStress := false, certifiesOrgansDeveloped := true} == false)

-- organs not developed (P01): organ development required
#guard (employmentAllowed {ageDays := 20, hasWrittenCertification := true, physicianBoardCertifiedPedsOrFamily := true, certifiesAtLeast15Days := true, certifiesFullTerm := true, certifiesNormalBirthWeight := true, certifiesCapableOfStress := true, certifiesOrgansDeveloped := false} == false)

-- one month or older (P01): rule covers infants under one month
#guard (employmentAllowed {underOneMonth := false, ageDays := 40} == true)

-- fine for covered person, no certification (P02): maximum $5,000
#guard (maxFineCents {ageDays := 20, personIsCoveredPerson := true} == 500000)

-- no fine for uncovered person (P02): person not covered
#guard (maxFineCents {ageDays := 20, personIsCoveredPerson := false} == 0)

-- no fine when allowed (P01 P02): no violation
#guard (maxFineCents {ageDays := 15, hasWrittenCertification := true, physicianBoardCertifiedPedsOrFamily := true, certifiesAtLeast15Days := true, certifiesFullTerm := true, certifiesNormalBirthWeight := true, certifiesCapableOfStress := true, certifiesOrgansDeveloped := true, personIsCoveredPerson := true} == 0)

-- no fine when one month or older (P01 P02): no violation
#guard (maxFineCents {underOneMonth := false, ageDays := 35, personIsCoveredPerson := true} == 0)

-- fine when certification lacks board certification (P01 P02): violation by covered person
#guard (maxFineCents {ageDays := 20, hasWrittenCertification := true, physicianBoardCertifiedPedsOrFamily := false, certifiesAtLeast15Days := true, certifiesFullTerm := true, certifiesNormalBirthWeight := true, certifiesCapableOfStress := true, certifiesOrgansDeveloped := true, personIsCoveredPerson := true} == 500000)

end CaliforniaLaw.LAB.S1308_8
