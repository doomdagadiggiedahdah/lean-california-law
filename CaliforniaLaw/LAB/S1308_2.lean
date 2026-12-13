/-!
# Labor Code § 1308.2

Status: **passed**

## The law

Stats. 1994, Ch. 1175, Sec. 20 (AB 1900, 1993-94 session). In force from 1995-01-01.

**P01** (a) Except as provided in subdivision (f), any person 18 years of age or older who transports, or provides direction or supervision during transportation of, a minor under 16 years of age to any location more than 10 miles from the minor’s residence, or directs or supervises a minor, for the purpose of facilitating the minor’s participation in door-to-door sales of any merchandise or commodity, shall register with the Labor Commissioner pursuant to this section.

**P02** Registration may be renewed on an annual basis.

**P03** (b) The Labor Commissioner shall not register or renew registration of any person pursuant to this section unless all of the following conditions are satisfied:

**P04** (1) The person has executed a written application on a form prescribed by the Labor Commissioner, including all of the following:

**P05** (A) The name, address, social security number, and California driver’s license number of the applicant and the name, address, and employer identification number of the organization from which the merchandise to be sold is purchased.

**P06** The information provided pursuant to this subparagraph shall be set forth in a declaration of the individual applicant under penalty of perjury.

**P07** (B) A statement by the applicant containing all facts required by the Labor Commissioner concerning the applicant’s character, competency, responsibility, and the manner and method by which the applicant proposes to transport the minor or minors, the number of minors to be transported, methods and levels of adult supervision to be provided, the nature of the merchandise to be sold, the content of any promotional statement to be delivered by any minor, and a description of how the merchandise or commodity to be sold would be represented to the public.

**P08** (2) The Labor Commissioner, following an investigation thereof, is satisfied as to the character, competency, and responsibility of the applicant.

**P09** (3) Each application for initial registration shall be accompanied by a fee determined by the Labor Commissioner in an amount sufficient in the aggregate to defray the division’s costs of administering the registration program, but which shall not exceed one hundred dollars ($100) for initial registration or fifty dollars ($50) for registration renewal.

**P10** (c) Any registrant under this section shall have proof of registration with the Labor Commissioner in his or her immediate possession at all times when engaged in any activity described in subdivision (a).

**P11** (d) Whenever an application for a registration or renewal is made, and application processing pursuant to this section has not been completed, the Labor Commissioner may, at his or her discretion, issue a temporary or provisional registration valid for a period not exceeding 90 days, and subject, where appropriate, to summary revocation by the Labor Commissioner.

**P12** Otherwise, the conditions for issuance or renewal of registration shall meet the requirements of subdivision (b).

**P13** (e) Any person who violates subdivision (a) or (c) is guilty of a misdemeanor, punishable by a fine of one thousand dollars ($1,000) per affected minor upon the first conviction for a violation, two thousand five hundred dollars ($2,500) per affected minor for the second conviction for a violation, and ten thousand dollars ($10,000) per affected minor for a third or subsequent conviction for a violation.

**P14** (f) The following persons are not required to register under this section:

**P15** (1) A parent or the guardian of the minor.

**P16** (2) A person solely providing transportation for hire, who is not otherwise subject to the registration requirements of subdivision (a).

**P17** (3) A person acting on behalf of a trustee or charitable corporation, as defined in Sections 12582 and 12582.1, respectively, of the Government Code, or of any entity described in Section 12583 of the Government Code.
-/

/-!
## Choices made where the text is open

- P01: does "for the purpose of facilitating ... door-to-door sales" apply to both the transport limb and the "directs or supervises a minor" limb? I assumed yes.
- P01: must the minor be under 16 in the "directs or supervises a minor" limb too? I assumed yes (header has one under-16 fact).
- P01: does "more than 10 miles" apply only to transport (assumed) and not to directing or supervising?
- P13: do convictions count by number of earlier convictions (assumed 0, 1, 2 or more)? The text does not say whether a "violation" under (a) and (c) count together; I assumed they do.
- P13: the fine is a ceiling or fixed amount? "punishable by a fine of" read as the fine amount.
- Whether "directs or supervises a minor" in P01 refers to a minor under 16 (the age qualifier sits only in the transport clause); left out the case of directing a minor without minorUnder16Involved.
- Conviction with 0 affected minors: fine of 0 by multiplication, but not tested.
-/

/-!
## Points a checker marked as unclear or missing

- The code requires a minor under 16 and the door-to-door purpose for both branches of P01 (transport over 10 miles, or direct/supervise). This is a fair reading of the single sentence.
- P13 conviction count: priorConvictions = 0 means a first conviction ($1,000/minor), 1 a second ($2,500), and 2 or more a third or later ($10,000). This matches the text.
- The (b) conditions for granting or renewing registration (P03-P09) and the temporary registration in (d) (P11) have no function here; the conditions are not modeled.
-/

namespace CaliforniaLaw.LAB.S1308_2

/-- Facts about one person and activity (LAB 1308.2). -/
structure Case where
  /-- The person's age in whole years (P01). -/
  personAge : Nat := 0
  /-- A minor under 16 years of age is involved (P01). -/
  minorUnder16Involved : Bool := false
  /-- The person transports, or directs or supervises during transportation of, the minor to a location more than 10 miles from the minor's residence (P01). -/
  transportsMoreThan10Miles : Bool := false
  /-- The person directs or supervises the minor (P01). -/
  directsOrSupervisesMinor : Bool := false
  /-- The activity is for the purpose of facilitating the minor's participation in door-to-door sales of merchandise or commodity (P01). -/
  purposeDoorToDoorSales : Bool := false
  /-- The person is a parent or guardian of the minor (P15). -/
  isParentOrGuardian : Bool := false
  /-- The person solely provides transportation for hire and is not otherwise subject to the registration requirement (P16). -/
  solelyTransportForHire : Bool := false
  /-- The person acts on behalf of a trustee, charitable corporation, or entity described in Gov. Code 12582, 12582.1, or 12583 (P17). -/
  actsForCharitableEntity : Bool := false
  /-- The registration being sought is a renewal rather than an initial registration (P03, P09). -/
  isRenewal : Bool := false
  /-- The person is convicted of violating subdivision (a) or (c) (P13). -/
  convictedOfViolation : Bool := false
  /-- Number of earlier convictions for violations of (a) or (c) (P13). -/
  priorConvictions : Nat := 0
  /-- Number of affected minors in the conviction (P13). -/
  affectedMinors : Nat := 0
  deriving DecidableEq, Repr

/-- True if the person must register with the Labor Commissioner under subdivision (a), after exceptions in (f). Does not cover whether registration is granted. -/
-- (a) "Except as provided in subdivision (f), any person 18 years of age or older who transports,
-- or provides direction or supervision during transportation of, a minor under 16 years of age to
-- any location more than 10 miles from the minor's residence, or directs or supervises a minor, for
-- the purpose of facilitating the minor's participation in door-to-door sales of any merchandise or
-- commodity, shall register with the Labor Commissioner"
-- (f) "The following persons are not required to register: (1) A parent or the guardian of the minor.
-- (2) A person solely providing transportation for hire ... (3) A person acting on behalf of a trustee
-- or charitable corporation ..."
-- Reading chosen (unclear): the purpose clause applies to both limbs (transport over 10 miles, or
-- directing/supervising), and the under-16 minor is required for both limbs.
def mustRegister (c : Case) : Bool :=
  decide (c.personAge ≥ 18) && c.minorUnder16Involved
    && (c.transportsMoreThan10Miles || c.directsOrSupervisesMinor)
    && c.purposeDoorToDoorSales
    && !(c.isParentOrGuardian || c.solelyTransportForHire || c.actsForCharitableEntity)

/-- Maximum registration fee in cents the Labor Commissioner may charge (initial or renewal per isRenewal) (P09). -/
-- "not exceed one hundred dollars ($100) for initial registration or fifty dollars ($50) for registration renewal."
def maxFeeCents (c : Case) : Nat :=
  if c.isRenewal then 5000 else 10000

-- Helper: per-minor fine in cents by number of earlier convictions.
-- "$1,000 per affected minor upon the first conviction ... $2,500 ... for the second conviction ...
-- and $10,000 per affected minor for a third or subsequent conviction"
def finePerMinorCents (c : Case) : Nat :=
  if c.priorConvictions == 0 then 100000
  else if c.priorConvictions == 1 then 250000
  else 1000000

/-- The fine in cents for a conviction under subdivision (a) or (c), per affected minor times number of affected minors, based on priorConvictions; 0 if no conviction (P13). Does not cover other punishment. -/
-- (e) "Any person who violates subdivision (a) or (c) is guilty of a misdemeanor, punishable by a fine
-- of ... per affected minor"
def fineCents (c : Case) : Nat :=
  if c.convictedOfViolation then finePerMinorCents c * c.affectedMinors else 0

-- Tests
#guard mustRegister { personAge := 18, minorUnder16Involved := true, transportsMoreThan10Miles := true, purposeDoorToDoorSales := true }
#guard !(mustRegister { personAge := 17, minorUnder16Involved := true, transportsMoreThan10Miles := true, purposeDoorToDoorSales := true })
#guard mustRegister { personAge := 40, minorUnder16Involved := true, directsOrSupervisesMinor := true, purposeDoorToDoorSales := true }
#guard !(mustRegister { personAge := 40, minorUnder16Involved := true, transportsMoreThan10Miles := true, purposeDoorToDoorSales := true, isParentOrGuardian := true })
#guard !(mustRegister { personAge := 40, minorUnder16Involved := true, transportsMoreThan10Miles := true, purposeDoorToDoorSales := true, actsForCharitableEntity := true })
#guard !(mustRegister { personAge := 40, minorUnder16Involved := true, transportsMoreThan10Miles := true, purposeDoorToDoorSales := true, solelyTransportForHire := true })
#guard !(mustRegister { personAge := 40, minorUnder16Involved := true, transportsMoreThan10Miles := true })
#guard !(mustRegister { personAge := 40, transportsMoreThan10Miles := true, purposeDoorToDoorSales := true })
#guard maxFeeCents {} == 10000
#guard maxFeeCents { isRenewal := true } == 5000
#guard fineCents { convictedOfViolation := true, priorConvictions := 0, affectedMinors := 3 } == 300000
#guard fineCents { convictedOfViolation := true, priorConvictions := 1, affectedMinors := 2 } == 500000
#guard fineCents { convictedOfViolation := true, priorConvictions := 2, affectedMinors := 1 } == 1000000
#guard fineCents { convictedOfViolation := true, priorConvictions := 7, affectedMinors := 1 } == 1000000
#guard fineCents { convictedOfViolation := false, priorConvictions := 0, affectedMinors := 3 } == 0
#guard fineCents { convictedOfViolation := true, priorConvictions := 0, affectedMinors := 0 } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- age 18 transports >10 miles for sales (P01): 18 or older
#guard (mustRegister {personAge := 18, minorUnder16Involved := true, transportsMoreThan10Miles := true, purposeDoorToDoorSales := true} == true)

-- age 17 (P01): under 18
#guard (mustRegister {personAge := 17, minorUnder16Involved := true, transportsMoreThan10Miles := true, purposeDoorToDoorSales := true} == false)

-- age 19 directs minor (P01): directs or supervises a minor
#guard (mustRegister {personAge := 19, minorUnder16Involved := true, directsOrSupervisesMinor := true, purposeDoorToDoorSales := true} == true)

-- no transport, no direction (P01): no covered activity
#guard (mustRegister {personAge := 30, minorUnder16Involved := true, purposeDoorToDoorSales := true} == false)

-- not for door-to-door sales (P01): purpose required
#guard (mustRegister {personAge := 30, minorUnder16Involved := true, transportsMoreThan10Miles := true, directsOrSupervisesMinor := true} == false)

-- no minor under 16 (P01): minor under 16 required
#guard (mustRegister {personAge := 30, minorUnder16Involved := false, transportsMoreThan10Miles := true, purposeDoorToDoorSales := true} == false)

-- parent (P01 P15): (f)(1)
#guard (mustRegister {personAge := 30, minorUnder16Involved := true, transportsMoreThan10Miles := true, purposeDoorToDoorSales := true, isParentOrGuardian := true} == false)

-- transport for hire (P01 P16): (f)(2)
#guard (mustRegister {personAge := 30, minorUnder16Involved := true, transportsMoreThan10Miles := true, purposeDoorToDoorSales := true, solelyTransportForHire := true} == false)

-- charitable entity (P01 P17): (f)(3)
#guard (mustRegister {personAge := 30, minorUnder16Involved := true, directsOrSupervisesMinor := true, purposeDoorToDoorSales := true, actsForCharitableEntity := true} == false)

-- initial fee (P09): $100 initial
#guard (maxFeeCents {isRenewal := false} == 10000)

-- renewal fee (P09): $50 renewal
#guard (maxFeeCents {isRenewal := true} == 5000)

-- first conviction 3 minors (P13): $1,000 x 3 = $3,000
#guard (fineCents {convictedOfViolation := true, priorConvictions := 0, affectedMinors := 3} == 300000)

-- second conviction 2 minors (P13): $2,500 x 2 = $5,000
#guard (fineCents {convictedOfViolation := true, priorConvictions := 1, affectedMinors := 2} == 500000)

-- third conviction 1 minor (P13): $10,000
#guard (fineCents {convictedOfViolation := true, priorConvictions := 2, affectedMinors := 1} == 1000000)

-- sixth conviction 2 minors (P13): subsequent: $10,000 x 2
#guard (fineCents {convictedOfViolation := true, priorConvictions := 5, affectedMinors := 2} == 2000000)

-- fourth conviction 1 minor (P13): subsequent
#guard (fineCents {convictedOfViolation := true, priorConvictions := 3, affectedMinors := 1} == 1000000)

-- first conviction 1 minor (P13): $1,000
#guard (fineCents {convictedOfViolation := true, priorConvictions := 0, affectedMinors := 1} == 100000)

-- no conviction (P13): no conviction
#guard (fineCents {convictedOfViolation := false, priorConvictions := 2, affectedMinors := 4} == 0)

end CaliforniaLaw.LAB.S1308_2
