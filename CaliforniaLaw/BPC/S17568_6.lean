/-!
# Business and Professions Code § 17568.6

Status: **passed**

## The law

Stats. 2023, Ch. 805, Sec. 1 (AB 537, 2023-24 session). In force from 2024-07-01.

**P01** (a) (1) A place of short-term lodging, an internet website, application, or other similar centralized platform, or any other person shall not advertise, display, or offer a room rate, as defined in Section 17561, that does not include all
fees or charges required to stay at the short-term lodging except taxes and fees imposed by a government on the stay.

**P02** (2) A place of short-term lodging, an internet website, application, or other similar centralized
platform, or any other person shall include in the total price to be paid, before the consumer reserves the stay, all taxes and fees imposed by a government on the stay.

**P03** (b) For purposes of this section, “short-term lodging” means any hotel, motel, bed and breakfast inn, or other transient lodging. “Short-term lodging” also includes a short-term rental, or a residential
property
that is rented to a visitor for 30 consecutive days or less through a centralized platform whereby the rental is advertised, displayed, or offered and payments for the rental are processed.

**P04** (c) For purposes of this section, assessments under Chapter 1 (commencing with Section 13995) of Part 4.7 of Division 3 of Title 2 of the Government Code or under Part 6 (commencing with Section 36500) or Part 7 (commencing with Section 36600) of
Division 18 of the Streets and Highways Code are fees imposed by a government on the stay.

**P05** (d) This section shall apply to any advertising, display, or offer before the public in this state, or from this state before the public in any state.

**P06** (e) (1) A person that knew or should have known that
it has advertised, displayed, or offered a room rate in violation of this section shall be subject to a civil penalty not exceeding ten thousand dollars ($10,000) for each violation.

**P07** (2) An action to enforce this section may be brought by a city attorney, district attorney, county counsel, or the Attorney General.

**P08** (f) The duties and obligations imposed by this section are cumulative with any other duties or obligations imposed under other law, and shall not be construed to relieve any party from any
duties or obligations imposed under other law.

**P09** (g) The provisions of this section are severable.

**P10** If any provision of this section or its application is held invalid, that invalidity shall not affect other provisions or applications that can be given effect without the invalid provision or application.

**P11** (h) This section shall become operative on July 1, 2024.
-/

/-!
## Choices made where the text is open

- An offer that breaks both (a)(1) and (a)(2): I count it as one violation (the header says each offer counts once). Is that right, or could it be two?
- "Room rate" is defined in Section 17561, which is not in this section. I relied on the header facts and did not model that definition.
- P03 says short-term lodging "also includes a short-term rental, or a residential property" rented 30 days or less. It is unclear whether "through a centralized platform" applies to both. That is left to the header fact isShortTermLodging.
- The civil penalty is "not exceeding" $10,000, so I return the maximum. The court's actual amount per violation is left to the court.
- Whether the "knew or should have known" test is judged per offer (as modelled) or once for the person is not clear.
- Whether the P06 civil penalty (for "a room rate in violation of this section") reaches an offer that only breaks P02 (government fees left out of the total price) while the room rate itself complies with P01; omitted from penalty tests.
-/

/-!
## Points a checker marked as unclear or missing

- P06 - an offer that breaks both (a)(1) and (a)(2) is counted as one violation. 'For each violation' could support two, but one is a fair reading.
- P06 - the penalty wording is 'offered a room rate in violation of this section'. The code applies it to (a)(2) total-price omissions too, which is a fair reading.
- P07-P10 - who may enforce, cumulative duties and severability are not modeled.
-/

namespace CaliforniaLaw.BPC.S17568_6

/-- One advertisement, display, or offer of a room rate (BPC 17568.6). -/
structure Offer where
  /-- P03: the lodging is short-term lodging (hotel, motel, B&B, other transient lodging, or a residential property rented to a visitor for 30 consecutive days or less through a centralized platform). -/
  isShortTermLodging : Bool := true
  /-- P05: the offer was made before the public in California, or from California before the public in any state. -/
  inScope : Bool := true
  /-- P11: the offer was made on or after July 1, 2024 (operative date). -/
  onOrAfterOperativeDate : Bool := true
  /-- P01: the advertised/displayed/offered room rate leaves out some fee or charge required to stay, other than taxes and fees imposed by a government on the stay. -/
  omitsRequiredNonGovernmentFees : Bool := false
  /-- P02/P04: the total price to be paid before the consumer reserves leaves out some tax or fee imposed by a government on the stay (including assessments listed in subdivision (c)). -/
  omitsGovernmentFeesFromTotal : Bool := false
  /-- P06: the person knew or should have known of the violation. -/
  knewOrShouldHaveKnown : Bool := false
  deriving DecidableEq, Repr

/-- Facts: all offers by the person in question (BPC 17568.6). -/
structure Case where
  /-- P01-P06: the offers. Each offer that violates P01 or P02 counts as one violation. -/
  offers : List Offer := []
  deriving DecidableEq, Repr

/- Helper: an offer is a violation if it is in scope, for short-term lodging, on or after the operative
   date, and breaks (a)(1) (omits required non-government fees) or (a)(2) (omits government fees from
   the total price). An offer breaking both counts once (plainest reading; see the open points above). -/
def isViolation (o : Offer) : Bool :=
  o.isShortTermLodging && o.inScope && o.onOrAfterOperativeDate &&
    (o.omitsRequiredNonGovernmentFees || o.omitsGovernmentFeesFromTotal)

/-- P01/P02/P05/P11: number of offers that are violations (in scope, short-term lodging, on/after operative date, and omitting required non-government fees or government fees from the total). Does NOT consider knowledge. -/
/- "(a)(1) A place of short-term lodging, an internet website, application, or other similar centralized
   platform, or any other person shall not advertise, display, or offer a room rate ... that does not
   include all fees or charges required to stay at the short-term lodging except taxes and fees imposed
   by a government on the stay."
   "(2) ... shall include in the total price to be paid, before the consumer reserves the stay, all taxes
   and fees imposed by a government on the stay."
   "(d) This section shall apply to any advertising, display, or offer before the public in this state,
   or from this state before the public in any state."
   "(h) This section shall become operative on July 1, 2024." -/
def violationCount (c : Case) : Nat :=
  (c.offers.filter isViolation).length

/-- P06: the maximum total civil penalty in cents: $10,000 (1,000,000 cents) per violation, counting only violations where the person knew or should have known. Does NOT cover other-law remedies. -/
/- "A person that knew or should have known that it has advertised, displayed, or offered a room rate in
   violation of this section shall be subject to a civil penalty not exceeding ten thousand dollars
   ($10,000) for each violation." -/
def maxCivilPenaltyCents (c : Case) : Nat :=
  (c.offers.filter (fun o => isViolation o && o.knewOrShouldHaveKnown)).length * 1000000

#guard violationCount {} = 0
#guard violationCount { offers := [{ omitsRequiredNonGovernmentFees := true }] } = 1
#guard violationCount { offers := [{ omitsGovernmentFeesFromTotal := true }] } = 1
#guard violationCount { offers := [{ omitsRequiredNonGovernmentFees := true, omitsGovernmentFeesFromTotal := true }] } = 1
#guard violationCount { offers := [{ omitsRequiredNonGovernmentFees := true, onOrAfterOperativeDate := false }] } = 0
#guard violationCount { offers := [{ omitsRequiredNonGovernmentFees := true, inScope := false }] } = 0
#guard violationCount { offers := [{ omitsRequiredNonGovernmentFees := true, isShortTermLodging := false }] } = 0
#guard violationCount { offers := [{ omitsRequiredNonGovernmentFees := true }, {}, { omitsGovernmentFeesFromTotal := true }] } = 2
#guard maxCivilPenaltyCents { offers := [{ omitsRequiredNonGovernmentFees := true, knewOrShouldHaveKnown := true }] } = 1000000
#guard maxCivilPenaltyCents { offers := [{ omitsRequiredNonGovernmentFees := true }] } = 0
#guard maxCivilPenaltyCents { offers := [{ knewOrShouldHaveKnown := true }] } = 0
#guard maxCivilPenaltyCents { offers := [{ omitsGovernmentFeesFromTotal := true, knewOrShouldHaveKnown := true }, { omitsRequiredNonGovernmentFees := true, knewOrShouldHaveKnown := true }] } = 2000000

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- no offers (P01 P02): nothing advertised
#guard (violationCount {} == 0)

-- omits non-government fee (P01): rate must include all required fees except government taxes/fees
#guard (violationCount {offers := [{omitsRequiredNonGovernmentFees := true}]} == 1)

-- omits government fee from total (P02 P04): total price must include government taxes and fees
#guard (violationCount {offers := [{omitsGovernmentFeesFromTotal := true}]} == 1)

-- omits both in one offer (P01 P02): one offer counts as one violation
#guard (violationCount {offers := [{omitsRequiredNonGovernmentFees := true, omitsGovernmentFeesFromTotal := true}]} == 1)

-- compliant offer (P01 P02): includes everything
#guard (violationCount {offers := [{}]} == 0)

-- not short-term lodging (P03): section limited to short-term lodging
#guard (violationCount {offers := [{isShortTermLodging := false, omitsRequiredNonGovernmentFees := true}]} == 0)

-- out of scope (P05): applies only before public in CA or from CA
#guard (violationCount {offers := [{inScope := false, omitsRequiredNonGovernmentFees := true}]} == 0)

-- before operative date (P11): operative July 1, 2024
#guard (violationCount {offers := [{onOrAfterOperativeDate := false, omitsRequiredNonGovernmentFees := true}]} == 0)

-- three offers mixed (P01 P02 P03): two qualifying violations
#guard (violationCount {offers := [{omitsRequiredNonGovernmentFees := true}, {}, {omitsGovernmentFeesFromTotal := true}, {isShortTermLodging := false, omitsRequiredNonGovernmentFees := true}]} == 2)

-- violation count ignores knowledge (P01 P06): violation exists regardless of knowledge
#guard (violationCount {offers := [{omitsRequiredNonGovernmentFees := true, knewOrShouldHaveKnown := false}]} == 1)

-- penalty no offers (P06): no violation
#guard (maxCivilPenaltyCents {} == 0)

-- penalty one knowing rate violation (P01 P06): $10,000 per violation
#guard (maxCivilPenaltyCents {offers := [{omitsRequiredNonGovernmentFees := true, knewOrShouldHaveKnown := true}]} == 1000000)

-- penalty without knowledge (P06): penalty only if knew or should have known
#guard (maxCivilPenaltyCents {offers := [{omitsRequiredNonGovernmentFees := true}]} == 0)

-- knowledge but compliant (P06): no violation
#guard (maxCivilPenaltyCents {offers := [{knewOrShouldHaveKnown := true}]} == 0)

-- knowledge, out of scope (P05 P06): not a violation of this section
#guard (maxCivilPenaltyCents {offers := [{inScope := false, omitsRequiredNonGovernmentFees := true, knewOrShouldHaveKnown := true}]} == 0)

-- knowledge, before operative date (P06 P11): not operative yet
#guard (maxCivilPenaltyCents {offers := [{onOrAfterOperativeDate := false, omitsRequiredNonGovernmentFees := true, knewOrShouldHaveKnown := true}]} == 0)

-- three knowing rate violations, one unknowing (P01 P06): 3 x $10,000
#guard (maxCivilPenaltyCents {offers := [{omitsRequiredNonGovernmentFees := true, knewOrShouldHaveKnown := true}, {omitsRequiredNonGovernmentFees := true, knewOrShouldHaveKnown := true}, {omitsRequiredNonGovernmentFees := true, knewOrShouldHaveKnown := true}, {omitsRequiredNonGovernmentFees := true}]} == 3000000)

-- knowing violation of both rules in one offer (P01 P02 P06): one offer is one violation
#guard (maxCivilPenaltyCents {offers := [{omitsRequiredNonGovernmentFees := true, omitsGovernmentFeesFromTotal := true, knewOrShouldHaveKnown := true}]} == 1000000)

end CaliforniaLaw.BPC.S17568_6
