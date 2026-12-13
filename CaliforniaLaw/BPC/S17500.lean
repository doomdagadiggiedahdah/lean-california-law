/-!
# Business and Professions Code § 17500

Status: **passed**

## The law

Stats. 1998, Ch. 599, Sec. 2.5 (SB 597, 1997-98 session). In force from 1999-01-01.

**P01** It is unlawful for any person, firm, corporation or association, or any employee thereof with intent directly or indirectly to dispose of real or personal property or to perform services, professional or otherwise, or anything of any nature whatsoever or to induce the public to enter into any obligation relating thereto, to make or disseminate or cause to be made or disseminated before the public in this state, or to make or disseminate or cause to be made or disseminated from this state before the public in any state, in any newspaper or other publication, or
any advertising device, or by public outcry or proclamation, or in any other manner or means whatever, including over the Internet, any statement, concerning that real or personal property or those services, professional or otherwise, or concerning any circumstance or matter of fact connected with the proposed performance or disposition thereof, which is untrue or misleading, and which is known, or which by the exercise of reasonable care should be known, to be untrue or misleading, or for any person, firm, or corporation to so make or disseminate or cause to be so made or disseminated any such statement as part of a plan or scheme with the intent not to sell that personal property or those services, professional or otherwise, so advertised at the price stated therein, or as so advertised.

**P02** Any violation of the provisions of this section is a misdemeanor punishable by imprisonment in the county jail not exceeding six months, or by a fine not exceeding two thousand five hundred dollars ($2,500), or by both
that imprisonment and fine.
-/

/-!
## Choices made where the text is open

- The scheme branch ("any such statement as part of a plan or scheme") may or may not require the statement to be untrue/misleading and known to be so. I chose: it does not (only scheme, California dissemination, statement concerning the property or services). Please confirm.
- The scheme branch names only "person, firm, or corporation" (not "association" or "employee"). I used the same covered-speaker fact for both branches.
- "Intent directly or indirectly to dispose of..." is required in the first branch only; in the scheme branch I did not require hasSellingIntent separately.
- P02 says fine "or" jail "or both"; I report both maxima independently for any violation.
- Scheme ground ("as part of a plan or scheme with the intent not to sell ... as advertised") when the statement is not untrue/misleading or not known to be: "any such statement" may mean any statement concerning the property/services, or only an untrue-and-known one.
- Scheme ground without separate selling intent (hasSellingIntent false): unclear whether "so make or disseminate" carries over the intent-to-dispose requirement.
-/

/-!
## Points a checker marked as unclear or missing

- The code requires concernsPropertyOrServices and California dissemination for the scheme prong too. That fits 'so make or disseminate ... any such statement', so it is a fair reading.
- P01's second prong (plan or scheme not to sell as advertised) names only 'any person, firm, or corporation'. It leaves out 'association' and 'employee thereof', which the first prong lists. isCoveredSpeaker is one Bool for both prongs. So an association, or an employee, that runs a bait scheme with a true statement is unlawful in the code, but is arguably outside the scheme prong's words. The facts cannot tell the two speaker classes apart.
-/

namespace CaliforniaLaw.BPC.S17500

/-- Facts about one advertising statement (P01). -/
structure Case where
  /-- Whether the speaker is a person, firm, corporation, association, or an employee of one (P01). -/
  isCoveredSpeaker : Bool := true
  /-- Whether the speaker acted with intent, direct or indirect, to dispose of real or personal property, perform services, or induce the public to enter an obligation relating thereto (P01). -/
  hasSellingIntent : Bool := false
  /-- Whether the statement was made or disseminated (or caused to be) before the public in California, or from California before the public in any state, by any means including the Internet (P01). -/
  disseminatedInOrFromCalifornia : Bool := false
  /-- Whether the statement concerns the property or services, or a circumstance or fact connected with their proposed performance or disposition (P01). -/
  concernsPropertyOrServices : Bool := true
  /-- Whether the statement is untrue or misleading (P01). -/
  untrueOrMisleading : Bool := false
  /-- Whether the speaker knew, or by reasonable care should have known, it was untrue or misleading (P01). -/
  knewOrShouldHaveKnown : Bool := false
  /-- Whether the statement was made as part of a plan or scheme with intent not to sell the advertised property or services at the advertised price or as advertised (P01, alternative ground). -/
  partOfSchemeNotToSellAsAdvertised : Bool := false
  deriving DecidableEq, Repr

/-- Whether the statement is unlawful under P01. Does not cover civil remedies or other statutes. -/
-- "It is unlawful for any person, firm, corporation or association, or any employee thereof with
-- intent ... to dispose of real or personal property or to perform services ... to make or
-- disseminate ... any statement, concerning that real or personal property or those services ...
-- which is untrue or misleading, and which is known, or which by the exercise of reasonable care
-- should be known, to be untrue or misleading, or for any person, firm, or corporation to so make
-- or disseminate ... any such statement as part of a plan or scheme with the intent not to sell
-- that personal property or those services ... at the price stated therein, or as so advertised."
-- Reading chosen: first branch needs intent + untrue + knowledge; second branch (scheme) needs
-- only the scheme (not untruth or knowledge). Both need a covered speaker, California
-- dissemination, and a statement concerning the property/services.
def isUnlawful (c : Case) : Bool :=
  c.isCoveredSpeaker && c.disseminatedInOrFromCalifornia && c.concernsPropertyOrServices &&
    ((c.hasSellingIntent && c.untrueOrMisleading && c.knewOrShouldHaveKnown) ||
      c.partOfSchemeNotToSellAsAdvertised)

/-- Maximum fine in cents (P02: $2,500 = 250000) for a violation; 0 if the statement is not unlawful. -/
-- "a fine not exceeding two thousand five hundred dollars ($2,500)"
def maxFineCents (c : Case) : Nat :=
  if isUnlawful c then 250000 else 0

/-- Maximum county jail term in months (P02: six months) for a violation; 0 if the statement is not unlawful. -/
-- "imprisonment in the county jail not exceeding six months"
def maxJailMonths (c : Case) : Nat :=
  if isUnlawful c then 6 else 0

#guard isUnlawful { hasSellingIntent := true, disseminatedInOrFromCalifornia := true, untrueOrMisleading := true, knewOrShouldHaveKnown := true } = true
#guard isUnlawful { hasSellingIntent := true, disseminatedInOrFromCalifornia := true, untrueOrMisleading := true, knewOrShouldHaveKnown := false } = false
#guard isUnlawful { hasSellingIntent := true, disseminatedInOrFromCalifornia := true, untrueOrMisleading := false, knewOrShouldHaveKnown := true } = false
#guard isUnlawful { hasSellingIntent := false, disseminatedInOrFromCalifornia := true, untrueOrMisleading := true, knewOrShouldHaveKnown := true } = false
#guard isUnlawful { hasSellingIntent := true, disseminatedInOrFromCalifornia := false, untrueOrMisleading := true, knewOrShouldHaveKnown := true } = false
#guard isUnlawful { disseminatedInOrFromCalifornia := true, partOfSchemeNotToSellAsAdvertised := true } = true
#guard isUnlawful { partOfSchemeNotToSellAsAdvertised := true } = false
#guard isUnlawful { isCoveredSpeaker := false, disseminatedInOrFromCalifornia := true, partOfSchemeNotToSellAsAdvertised := true } = false
#guard maxFineCents { disseminatedInOrFromCalifornia := true, partOfSchemeNotToSellAsAdvertised := true } = 250000
#guard maxJailMonths { disseminatedInOrFromCalifornia := true, partOfSchemeNotToSellAsAdvertised := true } = 6
#guard maxFineCents { } = 0
#guard maxJailMonths { } = 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- untrue, known, intent, disseminated (P01): all elements of the false-statement ground present
#guard (isUnlawful {hasSellingIntent := true, disseminatedInOrFromCalifornia := true, untrueOrMisleading := true, knewOrShouldHaveKnown := true} == true)

-- untrue but not known nor should be known (P01): must be known or knowable by reasonable care to be untrue
#guard (isUnlawful {hasSellingIntent := true, disseminatedInOrFromCalifornia := true, untrueOrMisleading := true, knewOrShouldHaveKnown := false} == false)

-- true statement, knowledge flag set (P01): statement must be untrue or misleading
#guard (isUnlawful {hasSellingIntent := true, disseminatedInOrFromCalifornia := true, untrueOrMisleading := false, knewOrShouldHaveKnown := true} == false)

-- no selling intent (P01): requires intent to dispose of property/perform services/induce obligation
#guard (isUnlawful {hasSellingIntent := false, disseminatedInOrFromCalifornia := true, untrueOrMisleading := true, knewOrShouldHaveKnown := true} == false)

-- not disseminated in or from California (P01): must be made before the public in this state or from this state
#guard (isUnlawful {hasSellingIntent := true, disseminatedInOrFromCalifornia := false, untrueOrMisleading := true, knewOrShouldHaveKnown := true} == false)

-- statement not about the property or services (P01): statement must concern the property/services or connected facts
#guard (isUnlawful {hasSellingIntent := true, disseminatedInOrFromCalifornia := true, concernsPropertyOrServices := false, untrueOrMisleading := true, knewOrShouldHaveKnown := true} == false)

-- speaker not person/firm/corporation/association/employee (P01): both grounds apply only to the listed speakers
#guard (isUnlawful {isCoveredSpeaker := false, hasSellingIntent := true, disseminatedInOrFromCalifornia := true, untrueOrMisleading := true, knewOrShouldHaveKnown := true, partOfSchemeNotToSellAsAdvertised := true} == false)

-- nothing (P01): no untrue statement, no scheme, no intent
#guard (isUnlawful {} == false)

-- scheme plus all other elements (P01): unlawful on either ground
#guard (isUnlawful {hasSellingIntent := true, disseminatedInOrFromCalifornia := true, untrueOrMisleading := true, knewOrShouldHaveKnown := true, partOfSchemeNotToSellAsAdvertised := true} == true)

-- scheme but not disseminated (P01): scheme ground requires the statement to be 'so' made or disseminated
#guard (isUnlawful {hasSellingIntent := true, disseminatedInOrFromCalifornia := false, untrueOrMisleading := true, knewOrShouldHaveKnown := true, partOfSchemeNotToSellAsAdvertised := true} == false)

-- fine for violation (P01 P02): fine not exceeding $2,500
#guard (maxFineCents {hasSellingIntent := true, disseminatedInOrFromCalifornia := true, untrueOrMisleading := true, knewOrShouldHaveKnown := true} == 250000)

-- jail for violation (P01 P02): county jail not exceeding six months
#guard (maxJailMonths {hasSellingIntent := true, disseminatedInOrFromCalifornia := true, untrueOrMisleading := true, knewOrShouldHaveKnown := true} == 6)

-- fine when not unlawful (P01 P02): no violation, no penalty
#guard (maxFineCents {hasSellingIntent := true, disseminatedInOrFromCalifornia := true, untrueOrMisleading := true, knewOrShouldHaveKnown := false} == 0)

-- jail when not unlawful (P01 P02): no violation, no penalty
#guard (maxJailMonths {hasSellingIntent := true, disseminatedInOrFromCalifornia := true, untrueOrMisleading := false, knewOrShouldHaveKnown := true} == 0)

-- fine on scheme violation (P01 P02): any violation of the section
#guard (maxFineCents {hasSellingIntent := true, disseminatedInOrFromCalifornia := true, untrueOrMisleading := true, knewOrShouldHaveKnown := true, partOfSchemeNotToSellAsAdvertised := true} == 250000)

-- jail when nothing (P02): no violation
#guard (maxJailMonths {} == 0)

end CaliforniaLaw.BPC.S17500
