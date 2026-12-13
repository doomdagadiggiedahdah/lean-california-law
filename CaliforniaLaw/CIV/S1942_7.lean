/-!
# Civil Code § 1942.7

Status: **passed**

## The law

Stats. 2012, Ch. 596, Sec. 2 (SB 1229, 2011-12 session). In force from 2013-01-01.

**P01** (a) A person or corporation that occupies, owns, manages, or provides services in connection with any real property, including the individual’s or corporation’s agents or successors in interest, and that allows an animal on the premises, shall not do any of the following:

**P02** (1) Advertise, through any means, the availability of real property for occupancy in a manner designed to discourage application
for occupancy of that real property because an applicant’s animal has not been declawed or devocalized.

**P03** (2) Refuse to allow the occupancy of any real property, refuse to negotiate the occupancy of any real property, or otherwise make unavailable or deny to any other person the occupancy of any real property because of that person’s refusal to declaw or devocalize any animal.

**P04** (3) Require any tenant or occupant of real property to declaw or devocalize any animal allowed on the premises.

**P05** (b) For purposes of this section, the following definitions apply:

**P06** (1) “Animal” means any mammal, bird, reptile, or amphibian.

**P07** (2) “Application for occupancy” means all phases of the process of applying for
the right to occupy real property, including, but not limited to, filling out applications, interviewing, and submitting references.

**P08** (3) “Claw” means a hardened keratinized modification of the epidermis, or a hardened keratinized growth, that extends from the end of the digits of certain mammals, birds, reptiles, and amphibians, often commonly referred to as a “claw,” “talon,” or “nail.”

**P09** (4) “Declawing” means performing, procuring, or arranging for any procedure, such as an onychectomy, tendonectomy, or phalangectomy, to remove or to prevent the normal function of an animal’s claw or claws.

**P10** (5) “Devocalizing” means performing, procuring, or arranging for any surgical procedure such as a vocal cordectomy, to remove an animal’s vocal cords or to prevent the normal function of an animal’s vocal cords.

**P11** (6) “Owner” means any person who has any right, title, or interest in real property.

**P12** (c) (1) A city attorney, district attorney, or other law enforcement prosecutorial entity has standing to enforce this section and may sue for declaratory relief or injunctive relief for a violation of this section, and to enforce the civil penalties provided in paragraphs (2) and (3).

**P13** (2) In addition to any other penalty allowed by law, a violation of paragraph (1) of subdivision (a) shall result in a civil penalty of not more than one thousand dollars ($1,000) per advertisement, to be paid to the entity that is authorized to bring the action under this section.

**P14** (3) In addition to any other penalty allowed by law, a violation of paragraph (2) or (3)
of subdivision (a) shall result in a civil penalty of not more than one thousand dollars ($1,000) per animal, to be paid to the entity that is authorized to bring the action under this section.
-/

/-!
## Choices made where the text is open

- "Not more than $1,000" is a cap; the function returns the cap only. The actual penalty amount is for the court.
- If an animal is both refused occupancy and required to be declawed, the header counts each animal once; I rely on that.
- (a)(3) "require any tenant ... to declaw" is counted under the per-animal penalty because (c)(3) covers paragraph (3). Please confirm.
- Whether "per advertisement" counts each republication separately is left to the count given in the header.
-/

/-!
## Points a checker marked as unclear or missing

- P14 sets the penalty 'per animal' for a violation of (a)(2) OR (a)(3). If the same animal is the subject of both an (a)(2) refusal and an (a)(3) requirement, the field counts that animal once, so the cap is $1,000. Treating them as two violations would allow $2,000. The code picked a fair reading.
- P01 requires that the person 'allows an animal on the premises', and the code folds this into coveredPerson. The penalty counts depend on the 'animal' definition in P06 (mammal, bird, reptile, amphibian), which is left to whoever fills in the counts.
-/

namespace CaliforniaLaw.CIV.S1942_7

/-- Facts about one person's conduct regarding declawing/devocalizing (CIV 1942.7). -/
structure Case where
  /-- The person or corporation occupies, owns, manages, or provides services in connection with the real property (including agents or successors) AND allows an animal on the premises. P01 -/
  coveredPerson : Bool := false
  /-- Number of advertisements of real property for occupancy designed to discourage applications because an applicant's animal has not been declawed or devocalized. P02 -/
  discouragingAdvertisements : Nat := 0
  /-- Number of animals for which the person refused/negotiated/denied occupancy because of someone's refusal to declaw or devocalize, or required a tenant/occupant to declaw or devocalize. Each animal counted once. P03, P04 -/
  animalsRefusedOrRequired : Nat := 0
  deriving DecidableEq, Repr

/-- Maximum total civil penalty in cents recoverable under subdivision (c)(2) and (c)(3): $1,000 (100000 cents) per advertisement plus $1,000 per animal. It does NOT cover other penalties allowed by law or injunctive relief. -/
/- P01: "A person or corporation that occupies, owns, manages, or provides services ... and that allows an animal on the premises, shall not do any of the following"
   P02/P03/P04: the prohibited acts (counted in the case fields).
   P13: "a civil penalty of not more than one thousand dollars ($1,000) per advertisement"
   P14: "a civil penalty of not more than one thousand dollars ($1,000) per animal" -/
def maxCivilPenaltyCents (c : Case) : Nat :=
  if c.coveredPerson then 100000 * c.discouragingAdvertisements + 100000 * c.animalsRefusedOrRequired else 0

#guard maxCivilPenaltyCents { coveredPerson := true, discouragingAdvertisements := 1 } == 100000
#guard maxCivilPenaltyCents { coveredPerson := true, animalsRefusedOrRequired := 1 } == 100000
#guard maxCivilPenaltyCents { coveredPerson := true, discouragingAdvertisements := 2, animalsRefusedOrRequired := 3 } == 500000
#guard maxCivilPenaltyCents { coveredPerson := true } == 0
#guard maxCivilPenaltyCents { discouragingAdvertisements := 2, animalsRefusedOrRequired := 3 } == 0
#guard maxCivilPenaltyCents {} == 0
#guard maxCivilPenaltyCents { coveredPerson := true, discouragingAdvertisements := 0, animalsRefusedOrRequired := 2 } == 200000
#guard maxCivilPenaltyCents { coveredPerson := true, discouragingAdvertisements := 10 } == 1000000

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- covered, no violations (P01 P13 P14): no advertisement and no animal, so nothing to multiply
#guard (maxCivilPenaltyCents {coveredPerson := true} == 0)

-- covered, one advertisement (P02 P13): $1,000 per advertisement
#guard (maxCivilPenaltyCents {coveredPerson := true, discouragingAdvertisements := 1} == 100000)

-- covered, two advertisements (P02 P13): 2 x $1,000
#guard (maxCivilPenaltyCents {coveredPerson := true, discouragingAdvertisements := 2} == 200000)

-- covered, ten advertisements (P02 P13): 10 x $1,000 = $10,000
#guard (maxCivilPenaltyCents {coveredPerson := true, discouragingAdvertisements := 10} == 1000000)

-- covered, one animal (P03 P04 P14): $1,000 per animal
#guard (maxCivilPenaltyCents {coveredPerson := true, animalsRefusedOrRequired := 1} == 100000)

-- covered, three animals (P03 P04 P14): 3 x $1,000
#guard (maxCivilPenaltyCents {coveredPerson := true, animalsRefusedOrRequired := 3} == 300000)

-- covered, one ad and one animal (P13 P14): penalties under (c)(2) and (c)(3) add
#guard (maxCivilPenaltyCents {coveredPerson := true, discouragingAdvertisements := 1, animalsRefusedOrRequired := 1} == 200000)

-- covered, two ads and three animals (P13 P14): 2 x $1,000 + 3 x $1,000 = $5,000
#guard (maxCivilPenaltyCents {coveredPerson := true, discouragingAdvertisements := 2, animalsRefusedOrRequired := 3} == 500000)

-- not covered, two ads and three animals (P01): prohibitions apply only to persons who occupy/own/manage/serve the property and allow animals; no violation
#guard (maxCivilPenaltyCents {coveredPerson := false, discouragingAdvertisements := 2, animalsRefusedOrRequired := 3} == 0)

-- not covered, one ad (P01): not a covered person, so no violation of (a)(1)
#guard (maxCivilPenaltyCents {discouragingAdvertisements := 1} == 0)

-- not covered, one animal (P01): not a covered person, so no violation of (a)(2)/(3)
#guard (maxCivilPenaltyCents {animalsRefusedOrRequired := 1} == 0)

-- not covered, nothing (P01): nothing at all
#guard (maxCivilPenaltyCents {} == 0)

-- covered, zero ads, five animals (P14): 5 x $1,000
#guard (maxCivilPenaltyCents {coveredPerson := true, animalsRefusedOrRequired := 5} == 500000)

end CaliforniaLaw.CIV.S1942_7
