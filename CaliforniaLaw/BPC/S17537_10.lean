/-!
# Business and Professions Code § 17537.10

Status: **passed**

## The law

Stats. 2010, Ch. 533, Sec. 1 (AB 1373, 2009-10 session). In force from 2011-01-01.

**P01** (a) It is unlawful for any person, firm, corporation, association, or any other business entity to make any untrue or misleading statements in any manner in connection with the offering or performance of a grant deed copy service.

**P02** For the purpose of this section, an “untrue or misleading statement” includes, but is not limited to, any representation, with regard to property identified by its address or assessor’s parcel number, that any of the following is true:

**P03** (1) That due to property foreclosures and loan modifications in the county where the property is located, the property owner should obtain a copy of his or her grant deed or other record of title.

**P04** (2) That a governmental entity, or any other entity that includes in its name words that could lead a person to reasonably believe that the entity is affiliated with government, has recommended that a property owner should have a copy of his or her grant deed or other record of title.

**P05** (3) That the offeror of the grant deed copy service is, or is affiliated with, any governmental entity.

**P06** A violation of this paragraph includes, but is not limited to, the following:

**P07** (A) The misleading use of any governmental seal, emblem, or other similar symbol.

**P08** (B) The use of a business name including the words “title” or “grant deed” or “public record” and the word “agency,” “bureau,” “department,” “division,” “federal,” “state,” “county,” “city,” or “municipal,” or the name of any city, county, city and county, or any governmental entity.

**P09** (C) The use of an envelope that simulates an envelope containing a government check, tax bill, or government notice or an envelope that otherwise has the capacity to be confused with, or mistaken for, an envelope sent by a governmental entity.

**P10** (D) The use of an envelope or outside cover or wrapper in which a solicitation is mailed that does not bear on its face in capital letters and in conspicuous and legible type the following notice: “THIS IS NOT A GOVERNMENT APPROVED OR AUTHORIZED DOCUMENT.”

**P11** (4) That there is a fee payment deadline to obtain a copy of a property owner’s grant deed or other record of title.

**P12** (b) (1) It is unlawful to offer to perform a grant deed copy service without making the following disclosure:
“THIS SERVICE TO OBTAIN A COPY OF YOUR GRANT DEED OR OTHER RECORD OF TITLE IS NOT ASSOCIATED WITH ANY GOVERNMENTAL AGENCY.

**P13** YOU CAN OBTAIN A COPY OF YOUR GRANT DEED OR OTHER RECORD OF TITLE FROM THE COUNTY RECORDER IN THE COUNTY WHERE YOUR PROPERTY IS LOCATED FOR [AMOUNT OF FEE FOR THE COPY OF A GRANT DEED OR OTHER RECORD OF TITLE IN THAT COUNTY].”

**P14** (2) The disclosure specified in paragraph (1) shall be placed at the top of each page of every advertisement
or promotional material disseminated by an offeror of a grant deed copy service and shall be printed in 14-point boldface type enclosed in a box formed by a heavy line.

**P15** (3) The disclosure specified in paragraph (1) shall be recited at the beginning of every oral solicitation and every broadcast advertisement and shall be delivered in printed form as prescribed by paragraph (2) before the time each person who responds to the oral solicitation or broadcast advertisement is obligated to pay for the service.

**P16** (c) For purposes of this section, “grant deed copy service” means a service offered by a person, firm, corporation, association, or any other business entity, through a mailed solicitation to a property owner, to obtain, for compensation, a copy of the property owner’s grant deed or other record of title.
-/

/-!
## Choices made where the text is open

- P08: the name rule can be read as (title / grant deed / public record) AND (a government word or a government name), or as those words plus a government name standing alone. I rely on the header's nameSuggestsGovernment flag.
- P02: the listed representations are about "property identified by its address or assessor's parcel number"; the header has no flag for that, so it is assumed.
- P10: the missing envelope notice is listed under paragraph (3) (government affiliation); I treat it as a violation of (a) by itself, and only for a mailed solicitation (always true for a grant deed copy service).
- P12: a person who offers the service but uses no ads and no oral or broadcast solicitation is treated as not violating (b); the header has no fact for that case.
- P14: "every page of every advertisement" is taken as the single header flag writtenDisclosureCompliant.
- P15: for oral/broadcast, both recital and prior printed delivery are required.
- A grant deed copy service that uses neither written ads nor oral/broadcast solicitation: whether the mailed solicitation itself must carry the disclosure under (b)(1).
- Whether (a)(2)-(a)(4) representations need the property to be identified by address or parcel number (only the P03 field says so).
-/

/-!
## Points a checker marked as unclear or missing

- P02 limits the listed representations to ones about property identified by address or parcel number. Only the P03 input mentions this. The general otherMisleadingStatement input covers any other untrue statement anyway, so this changes no answer.
- Under P16 a grant deed copy service is always offered through a mailed solicitation, which is promotional material that needs the disclosure (P12, P14). Yet the inputs allow isGrantDeedCopyService = true with usesWrittenAds = false and usesOralOrBroadcast = false, and then disclosureViolated returns 0 even if no disclosure was ever made. That combination of facts is inconsistent with P16, so the code is only right if the user sets usesWrittenAds correctly.
- Whether the disclosure states the correct county fee (P13) is folded into writtenDisclosureCompliant. For oral and broadcast solicitations, the content of the recited disclosure is not checked.
-/

namespace CaliforniaLaw.BPC.S17537_10

/-- Facts about one business entity and its offering of a service to obtain a copy of a property owner's grant deed or other record of title. -/
structure Case where
  /-- The service is a "grant deed copy service": offered by a person or business entity through a mailed solicitation to a property owner to obtain, for compensation, a copy of the owner's grant deed or other record of title (P16). -/
  isGrantDeedCopyService : Bool := false
  /-- The entity represented, regarding property identified by address or parcel number, that because of foreclosures and loan modifications in the county the owner should get a copy of the deed (P03). -/
  claimedForeclosureReason : Bool := false
  /-- The entity represented that a governmental entity (or one whose name suggests government affiliation) recommended the owner get a copy (P04). -/
  claimedGovernmentRecommended : Bool := false
  /-- The entity represented that the offeror is, or is affiliated with, a governmental entity (P05). -/
  claimedGovernmentAffiliation : Bool := false
  /-- The entity misleadingly used a governmental seal, emblem, or similar symbol (P07). -/
  usedGovernmentSeal : Bool := false
  /-- The business name includes "title", "grant deed" or "public record" together with a listed government word or a government entity name (P08). -/
  nameSuggestsGovernment : Bool := false
  /-- The entity used an envelope simulating or capable of being confused with a government envelope (P09). -/
  confusingEnvelope : Bool := false
  /-- The mailed solicitation's envelope, cover, or wrapper lacks on its face the capital-letter notice "THIS IS NOT A GOVERNMENT APPROVED OR AUTHORIZED DOCUMENT." (P10). -/
  envelopeLacksNotice : Bool := false
  /-- The entity represented that there is a fee payment deadline to obtain a copy (P11). -/
  claimedFeeDeadline : Bool := false
  /-- The entity used any other untrue or misleading statement in connection with offering or performing the service (P01). -/
  otherMisleadingStatement : Bool := false
  /-- The entity distributes advertisements or promotional material (P14). -/
  usesWrittenAds : Bool := false
  /-- Every page of every ad carries the required disclosure (with the correct county fee amount) at the top, in 14-point boldface in a box of heavy line (P12-P14). -/
  writtenDisclosureCompliant : Bool := false
  /-- The entity makes oral solicitations or broadcast advertisements (P15). -/
  usesOralOrBroadcast : Bool := false
  /-- The disclosure is recited at the beginning of every oral solicitation and broadcast ad (P15). -/
  disclosureRecited : Bool := false
  /-- For each responding person, the disclosure was delivered in printed form per P14 before that person is obligated to pay (P15). -/
  printedDisclosureBeforeObligation : Bool := false
  deriving DecidableEq, Repr

/-- 1 if the entity made an unlawful untrue or misleading statement under subdivision (a) in connection with a grant deed copy service, else 0. Does not cover penalties. -/
/- "It is unlawful for any person ... to make any untrue or misleading statements in any manner in connection
   with the offering or performance of a grant deed copy service." (P01) "includes, but is not limited to"
   representations (1) foreclosure reason (P03), (2) government recommended (P04), (3) government affiliation
   (P05) including seal (P07), name (P08), envelope (P09), missing envelope notice (P10), and (4) fee payment
   deadline (P11). Requires a grant deed copy service (P16). -/
def statementUnlawful (c : Case) : Nat :=
  if c.isGrantDeedCopyService
     && (c.claimedForeclosureReason
         || c.claimedGovernmentRecommended
         || c.claimedGovernmentAffiliation
         || c.usedGovernmentSeal
         || c.nameSuggestsGovernment
         || c.confusingEnvelope
         || c.envelopeLacksNotice
         || c.claimedFeeDeadline
         || c.otherMisleadingStatement)
  then 1 else 0

/-- 1 if the entity violated the disclosure requirements of subdivision (b) (missing, misplaced, wrongly formatted, not recited, or not delivered in print before obligation), else 0. Does not cover subdivision (a). -/
/- "(2) The disclosure ... shall be placed at the top of each page of every advertisement or promotional
   material ... in 14-point boldface type enclosed in a box formed by a heavy line. (3) The disclosure ...
   shall be recited at the beginning of every oral solicitation and every broadcast advertisement and shall be
   delivered in printed form ... before the time each person ... is obligated to pay for the service." (P14, P15)
   Oral/broadcast requires both recital AND printed delivery. -/
def disclosureViolated (c : Case) : Nat :=
  if c.isGrantDeedCopyService
     && ((c.usesWrittenAds && !c.writtenDisclosureCompliant)
         || (c.usesOralOrBroadcast && (!c.disclosureRecited || !c.printedDisclosureBeforeObligation)))
  then 1 else 0

-- Tests
def svc : Case := { isGrantDeedCopyService := true }

#guard statementUnlawful svc == 0
#guard statementUnlawful { svc with claimedFeeDeadline := true } == 1
#guard statementUnlawful { svc with claimedForeclosureReason := true } == 1
#guard statementUnlawful { svc with claimedGovernmentRecommended := true } == 1
#guard statementUnlawful { svc with usedGovernmentSeal := true } == 1
#guard statementUnlawful { svc with envelopeLacksNotice := true } == 1
#guard statementUnlawful { svc with otherMisleadingStatement := true } == 1
#guard statementUnlawful { claimedFeeDeadline := true } == 0
#guard disclosureViolated svc == 0
#guard disclosureViolated { svc with usesWrittenAds := true } == 1
#guard disclosureViolated { svc with usesWrittenAds := true, writtenDisclosureCompliant := true } == 0
#guard disclosureViolated { svc with usesOralOrBroadcast := true, disclosureRecited := true } == 1
#guard disclosureViolated { svc with usesOralOrBroadcast := true, disclosureRecited := true, printedDisclosureBeforeObligation := true } == 0
#guard disclosureViolated { svc with usesOralOrBroadcast := true, printedDisclosureBeforeObligation := true } == 1
#guard disclosureViolated { usesWrittenAds := true } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- stmt: service, nothing (P01): no statement
#guard (statementUnlawful {isGrantDeedCopyService := true} == 0)

-- stmt: foreclosure reason (P02 P03): (a)(1)
#guard (statementUnlawful {isGrantDeedCopyService := true, claimedForeclosureReason := true} == 1)

-- stmt: government recommended (P04): (a)(2)
#guard (statementUnlawful {isGrantDeedCopyService := true, claimedGovernmentRecommended := true} == 1)

-- stmt: government affiliation (P05): (a)(3)
#guard (statementUnlawful {isGrantDeedCopyService := true, claimedGovernmentAffiliation := true} == 1)

-- stmt: seal (P06 P07): (a)(3)(A)
#guard (statementUnlawful {isGrantDeedCopyService := true, usedGovernmentSeal := true} == 1)

-- stmt: name (P06 P08): (a)(3)(B)
#guard (statementUnlawful {isGrantDeedCopyService := true, nameSuggestsGovernment := true} == 1)

-- stmt: envelope (P06 P09): (a)(3)(C)
#guard (statementUnlawful {isGrantDeedCopyService := true, confusingEnvelope := true} == 1)

-- stmt: missing envelope notice (P06 P10): (a)(3)(D)
#guard (statementUnlawful {isGrantDeedCopyService := true, envelopeLacksNotice := true} == 1)

-- stmt: fee deadline (P11): (a)(4)
#guard (statementUnlawful {isGrantDeedCopyService := true, claimedFeeDeadline := true} == 1)

-- stmt: other misleading (P01): includes but not limited to
#guard (statementUnlawful {isGrantDeedCopyService := true, otherMisleadingStatement := true} == 1)

-- stmt: not a service (P01 P16): must be in connection with grant deed copy service
#guard (statementUnlawful {isGrantDeedCopyService := false, claimedFeeDeadline := true, usedGovernmentSeal := true} == 0)

-- stmt: disclosure failures alone (P01 P12): disclosure is (b), not (a)
#guard (statementUnlawful {isGrantDeedCopyService := true, usesWrittenAds := true, writtenDisclosureCompliant := false} == 0)

-- disc: written compliant (P12 P14): compliant
#guard (disclosureViolated {isGrantDeedCopyService := true, usesWrittenAds := true, writtenDisclosureCompliant := true} == 0)

-- disc: written not compliant (P12 P14): (b)(2)
#guard (disclosureViolated {isGrantDeedCopyService := true, usesWrittenAds := true, writtenDisclosureCompliant := false} == 1)

-- disc: oral full (P15): recited and printed
#guard (disclosureViolated {isGrantDeedCopyService := true, usesOralOrBroadcast := true, disclosureRecited := true, printedDisclosureBeforeObligation := true} == 0)

-- disc: oral not recited (P15): must recite at beginning
#guard (disclosureViolated {isGrantDeedCopyService := true, usesOralOrBroadcast := true, disclosureRecited := false, printedDisclosureBeforeObligation := true} == 1)

-- disc: oral no print (P15): must deliver printed before obligation
#guard (disclosureViolated {isGrantDeedCopyService := true, usesOralOrBroadcast := true, disclosureRecited := true, printedDisclosureBeforeObligation := false} == 1)

-- disc: both channels fine (P14 P15): all compliant
#guard (disclosureViolated {isGrantDeedCopyService := true, usesWrittenAds := true, writtenDisclosureCompliant := true, usesOralOrBroadcast := true, disclosureRecited := true, printedDisclosureBeforeObligation := true} == 0)

-- disc: written fine, oral not recited (P14 P15): oral failure
#guard (disclosureViolated {isGrantDeedCopyService := true, usesWrittenAds := true, writtenDisclosureCompliant := true, usesOralOrBroadcast := true, disclosureRecited := false, printedDisclosureBeforeObligation := true} == 1)

-- disc: written bad, oral fine (P14 P15): written failure
#guard (disclosureViolated {isGrantDeedCopyService := true, usesWrittenAds := true, writtenDisclosureCompliant := false, usesOralOrBroadcast := true, disclosureRecited := true, printedDisclosureBeforeObligation := true} == 1)

-- disc: written only, oral flags false (P14 P15): no oral solicitation, so recital not needed
#guard (disclosureViolated {isGrantDeedCopyService := true, usesWrittenAds := true, writtenDisclosureCompliant := true, usesOralOrBroadcast := false} == 0)

-- disc: not a service (P12 P16): applies only to grant deed copy service
#guard (disclosureViolated {isGrantDeedCopyService := false, usesWrittenAds := true, writtenDisclosureCompliant := false} == 0)

-- disc: misleading statement alone (P01 P12): (a) is separate from (b)
#guard (disclosureViolated {isGrantDeedCopyService := true, claimedFeeDeadline := true, usesWrittenAds := true, writtenDisclosureCompliant := true} == 0)

end CaliforniaLaw.BPC.S17537_10
