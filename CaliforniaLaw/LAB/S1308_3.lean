/-!
# Labor Code § 1308.3

Status: **passed**

## The law

Stats. 2017, Ch. 561, Sec. 157 (AB 1516, 2017-18 session). In force from 2018-01-01.

**P01** (a) Except as provided in subdivision (g), any individual, association, corporation, or other entity that employs or uses, either directly or indirectly through third persons, minors under 16 years of age in door-to-door sales at any location more than 10 miles from the minor’s residence shall register with the Labor Commissioner pursuant to this section.

**P02** Registration may be renewed on an annual basis.

**P03** (b) The Labor Commissioner shall not register or renew registration of any applicant pursuant to this section unless all of the following conditions are satisfied:

**P04** (1) The organization has executed a written application therefor on a form prescribed by the Labor
Commissioner, including all of the following:

**P05** (A) The company’s name, address, and employer identification number, and the names, addresses, and social security numbers of all adults employed to supervise, accompany, or transport minors who would be engaged in door-to-door sales.

**P06** The information provided pursuant to this subparagraph shall be set forth in a declaration under penalty of perjury by the applicant if an individual, or an officer of an applicant that is an association, corporation, or other entity.

**P07** (B) A statement of all the facts required by the Labor Commissioner concerning the nature of the merchandise to be sold and a plan detailing the level and nature of adult supervision to be provided minors engaged in door-to-door sales.

**P08** The information provided pursuant to this subparagraph shall be by declaration under penalty of perjury by the individual, or an officer of
the association, corporation, or other entity.

**P09** (C) A copy of any written contract or other written agreement to be offered by the applicant to minors employed or used by the applicant in door-to-door sales.

**P10** (2) The Labor Commissioner, following an investigation thereof, is satisfied that the employer has not previously violated this chapter and does not propose to expose minors in its employ to hazardous or unsafe working conditions.

**P11** (3) Each application for initial registration shall be accompanied by a fee determined by the Labor Commissioner in an amount sufficient in the aggregate to defray the division’s costs of administering the registration program, but which shall not exceed three hundred fifty dollars ($350) for initial registration or two hundred dollars ($200) for registration renewal.

**P12** (c) Any registrant under this section shall, upon request, make available for inspection by the Labor Commissioner all of its payroll records for any period.

**P13** (d) Any registrant under this section, or person acting on behalf of a registrant, shall have proof of registration with the Labor Commissioner in his or her immediate possession at all times when engaged in any activity described in subdivision (a).

**P14** (e) Whenever an application for a registration or renewal is made, and application processing pursuant to this section has not been completed, the Labor Commissioner may, at his or her discretion, issue a temporary or provisional registration valid for a period not exceeding 90 days, and subject, where appropriate, to summary revocation by the Labor Commissioner.

**P15** Otherwise, the conditions for issuance or renewal of
registration shall meet the requirements of subdivision (a).

**P16** (f) Any person or entity, or any agent or officer thereof, who violates subdivision (a) or (d), and any parent or guardian who knowingly permits a minor in his or her custody to be employed in door-to-door sales specified in subdivision (a) by an unregistered person or entity, or permits any minor to be employed in violation hereof, is guilty of a misdemeanor, punishable by a fine of one thousand dollars ($1,000) per affected minor for the first conviction for a violation, two thousand five hundred dollars ($2,500) per affected minor for the second conviction for a violation, and ten thousand dollars ($10,000) per affected minor for a third or subsequent conviction for a violation.

**P17** (g) This section does not apply to any trustee or charitable corporation, as defined in Sections 12582 and 12582.1, respectively, of the
Government Code, or to any entity described in Section 12583 of the Government Code.
-/

/-!
## Choices made where the text is open

- Subdivision (e) says conditions for issuance "shall meet the requirements of subdivision (a)". (a) is the duty to register; this probably means (b). Not modelled; needs a person.
- Is the fine in (f) a fixed amount or a maximum? "Punishable by a fine of" is read as fixed.
- Is the (a)/(d) fine charged per affected minor even where no minor is identified? Read as affectedMinors times the amount.
- Violation of (a) is read as: registration required and not held. A registration that is expired or revoked is assumed folded into isRegistered = false.
- Violation of (d) is read as applying only to a registrant covered by (a); an exempt entity (g) is never in violation.
- Header gap: no fact separates a violation of (a) from a violation of (d) in one case; if both occur the fine is computed once.
- "Permits any minor to be employed in violation hereof" and parent or guardian liability are not modelled.
- Whether a registrant without proof of registration violates (d) when not engaged in the activity of subdivision (a) (e.g. sales within 10 miles).
- Whether an exempt charitable entity that happens to be registered violates (d) by lacking proof of registration.
- Fine where a violation affects zero minors.
-/

/-!
## Points a checker marked as unclear or missing

- P16 — the fine is read as a fixed amount per affected minor, not a maximum. 'Punishable by a fine of $X per affected minor' supports this.
- P16 — parent/guardian misdemeanor liability is not modelled; fineCents covers only violations of (a) and (d) by the entity or its agents.
- P03-P10, P14 — the conditions for granting registration (application contents, investigation finding, temporary registration of at most 90 days) are not modelled. isRegistered is an input.
-/

namespace CaliforniaLaw.LAB.S1308_3

/-- Facts for Labor Code 1308.3 (registration for minors in door-to-door sales). -/
structure Case where
  /-- P01: the entity employs or uses, directly or through third persons, minors under 16 in door-to-door sales. -/
  usesMinorsUnder16DoorToDoor : Bool := false
  /-- P01: some of the sales are at a location more than 10 miles from the minor's residence. -/
  beyondTenMilesFromResidence : Bool := false
  /-- P17: the entity is a trustee or charitable corporation (Gov. Code 12582, 12582.1) or an entity under Gov. Code 12583. -/
  exemptCharitableEntity : Bool := false
  /-- P01, P16: the entity holds a valid registration (incl. a temporary one under P14) with the Labor Commissioner. -/
  isRegistered : Bool := false
  /-- P13, P16: the registrant or person acting for it had proof of registration in immediate possession while engaged in the activity. -/
  hadProofInPossession : Bool := true
  /-- P11: the fee question concerns a renewal (true) rather than an initial registration (false). -/
  isRenewal : Bool := false
  /-- P16: number of earlier convictions of this person for a violation (0 means this is the first). -/
  priorConvictions : Nat := 0
  /-- P16: number of minors affected by the violation. -/
  affectedMinors : Nat := 0
  deriving DecidableEq, Repr

/-- Whether the entity must register with the Labor Commissioner (P01, P17). -/
-- (a) "Except as provided in subdivision (g), any individual, association, corporation, or
-- other entity that employs or uses ... minors under 16 years of age in door-to-door sales at
-- any location more than 10 miles from the minor's residence shall register". (g) "This
-- section does not apply to any trustee or charitable corporation ...".
def registrationRequired (c : Case) : Bool :=
  c.usesMinorsUnder16DoorToDoor && c.beyondTenMilesFromResidence && !c.exemptCharitableEntity

-- Violation of (a): registration required but not held.
def violatesA (c : Case) : Bool :=
  registrationRequired c && !c.isRegistered

-- Violation of (d): "Any registrant ... shall have proof of registration ... in his or her
-- immediate possession at all times when engaged in any activity described in subdivision (a)."
def violatesD (c : Case) : Bool :=
  registrationRequired c && c.isRegistered && !c.hadProofInPossession

/-- Fine in whole US cents on conviction under P16 for violating (a) or (d): $1,000 (100000), $2,500 (250000), or $10,000 (1000000) per affected minor for first, second, third-or-later conviction, times affectedMinors. 0 if no violation. Does NOT cover other penalties or parent/guardian liability. -/
-- "punishable by a fine of one thousand dollars ($1,000) per affected minor for the first
-- conviction ..., two thousand five hundred dollars ($2,500) ... for the second conviction
-- ..., and ten thousand dollars ($10,000) ... for a third or subsequent conviction".
-- Read as a fixed amount, not a maximum.
def fineCents (c : Case) : Nat :=
  if violatesA c || violatesD c then
    (match c.priorConvictions with
      | 0 => 100000
      | 1 => 250000
      | _ => 1000000) * c.affectedMinors
  else 0

/-- Maximum registration fee in cents the Commissioner may set (P11): 35000 initial, 20000 renewal. -/
-- "shall not exceed three hundred fifty dollars ($350) for initial registration or two
-- hundred dollars ($200) for registration renewal."
def maxFeeCents (c : Case) : Nat :=
  if c.isRenewal then 20000 else 35000

def violator : Case :=
  { usesMinorsUnder16DoorToDoor := true, beyondTenMilesFromResidence := true, affectedMinors := 1 }

#guard registrationRequired { usesMinorsUnder16DoorToDoor := true, beyondTenMilesFromResidence := true }
#guard !(registrationRequired { usesMinorsUnder16DoorToDoor := true })
#guard !(registrationRequired { beyondTenMilesFromResidence := true })
#guard !(registrationRequired { usesMinorsUnder16DoorToDoor := true, beyondTenMilesFromResidence := true, exemptCharitableEntity := true })
#guard fineCents violator == 100000
#guard fineCents { violator with affectedMinors := 3 } == 300000
#guard fineCents { violator with priorConvictions := 1 } == 250000
#guard fineCents { violator with priorConvictions := 2 } == 1000000
#guard fineCents { violator with priorConvictions := 5, affectedMinors := 2 } == 2000000
#guard fineCents { violator with affectedMinors := 0 } == 0
#guard fineCents { violator with isRegistered := true } == 0
#guard fineCents { violator with isRegistered := true, hadProofInPossession := false } == 100000
#guard fineCents { violator with exemptCharitableEntity := true } == 0
#guard maxFeeCents {} == 35000
#guard maxFeeCents { isRenewal := true } == 20000

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- under-16 seller beyond 10 miles must register (P01): uses minors under 16 in door-to-door sales more than 10 miles from residence
#guard (registrationRequired {usesMinorsUnder16DoorToDoor := true, beyondTenMilesFromResidence := true} == true)

-- within 10 miles no registration (P01): duty only for locations more than 10 miles away
#guard (registrationRequired {usesMinorsUnder16DoorToDoor := true, beyondTenMilesFromResidence := false} == false)

-- no minors under 16 used (P01): duty only for entities using minors under 16
#guard (registrationRequired {usesMinorsUnder16DoorToDoor := false, beyondTenMilesFromResidence := true} == false)

-- charitable entity exempt (P01 P17): subdivision (g) excludes trustees and charitable corporations
#guard (registrationRequired {usesMinorsUnder16DoorToDoor := true, beyondTenMilesFromResidence := true, exemptCharitableEntity := true} == false)

-- already registered still required (P01): duty to register exists regardless of whether met
#guard (registrationRequired {usesMinorsUnder16DoorToDoor := true, beyondTenMilesFromResidence := true, isRegistered := true} == true)

-- first conviction 3 minors unregistered (P01 P16): $1,000 x 3 = $3,000
#guard (fineCents {usesMinorsUnder16DoorToDoor := true, beyondTenMilesFromResidence := true, affectedMinors := 3} == 300000)

-- second conviction 2 minors (P01 P16): $2,500 x 2 = $5,000
#guard (fineCents {usesMinorsUnder16DoorToDoor := true, beyondTenMilesFromResidence := true, priorConvictions := 1, affectedMinors := 2} == 500000)

-- third conviction 1 minor (P01 P16): third conviction $10,000 per minor
#guard (fineCents {usesMinorsUnder16DoorToDoor := true, beyondTenMilesFromResidence := true, priorConvictions := 2, affectedMinors := 1} == 1000000)

-- fifth conviction 2 minors (P01 P16): subsequent conviction $10,000 x 2 = $20,000
#guard (fineCents {usesMinorsUnder16DoorToDoor := true, beyondTenMilesFromResidence := true, priorConvictions := 4, affectedMinors := 2} == 2000000)

-- registered with proof no fine (P01 P13 P16): no violation of (a) or (d)
#guard (fineCents {usesMinorsUnder16DoorToDoor := true, beyondTenMilesFromResidence := true, isRegistered := true, hadProofInPossession := true, affectedMinors := 3} == 0)

-- registered without proof first conviction 4 minors (P13 P16): violates (d); $1,000 x 4
#guard (fineCents {usesMinorsUnder16DoorToDoor := true, beyondTenMilesFromResidence := true, isRegistered := true, hadProofInPossession := false, affectedMinors := 4} == 400000)

-- within 10 miles unregistered no fine (P01 P16): no registration duty so no violation of (a)
#guard (fineCents {usesMinorsUnder16DoorToDoor := true, beyondTenMilesFromResidence := false, affectedMinors := 3} == 0)

-- exempt charity unregistered no fine (P16 P17): section does not apply to the charity
#guard (fineCents {usesMinorsUnder16DoorToDoor := true, beyondTenMilesFromResidence := true, exemptCharitableEntity := true, affectedMinors := 3} == 0)

-- max initial fee (P11): initial fee capped at $350
#guard (maxFeeCents {isRenewal := false} == 35000)

-- max renewal fee (P11): renewal fee capped at $200
#guard (maxFeeCents {isRenewal := true} == 20000)

end CaliforniaLaw.LAB.S1308_3
