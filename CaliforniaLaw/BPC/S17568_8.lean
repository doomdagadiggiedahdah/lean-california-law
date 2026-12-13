/-!
# Business and Professions Code § 17568.8

Status: **passed**

## The law

Stats. 2024, Ch. 510, Sec. 1 (AB 2202, 2023-24 session). In force from 2025-07-01.

**P01** (a) A place of short-term lodging or any other person that advertises or lists a place of short-term lodging as available to rent on an internet website, application, or other similar centralized platform shall include in their short-term lodging listing on the internet website, application, or other similar centralized platform, for the purposes of its compliance with subdivision (b), the following information:

**P02** (1) Any additional fees or charges that it will add to the total price to be paid to stay at the short-term lodging, or other penalty that it will impose, if the consumer fails to perform certain cleaning tasks at the end of the stay.

**P03** (2) An explicit description of the
cleaning tasks required to be performed by the consumer that, if not performed, will make the consumer subject to the additional fees, charges, or penalties described in paragraph (1).

**P04** (b) A place of short-term lodging, an internet website, application, or other similar centralized platform, or any other person shall include both of the following in a notice that is affirmatively acknowledged by the consumer before the consumer reserves a stay at a place of short-term lodging it advertises or lists as available to rent:

**P05** (1) A disclosure of any additional fees or charges that will be added to the total price to be paid to stay at the short-term lodging, or other penalty that will be imposed by the place of short-term lodging or by the website, application, or other similar centralized platform, or any other person if the consumer fails to perform certain cleaning tasks at the end
of the stay.

**P06** (2) An explicit description of the cleaning tasks required to be performed by the consumer that, if not performed, will make the consumer subject to the additional fees, charges, or penalties described in paragraph (1), required by either the place of short-term lodging, by the website, application, or other similar centralized platform, or by any other person.

**P07** (c) For purposes of this section, the following definitions apply:

**P08** (1) “Notice” means a written or electronic statement that is presented to the consumer in a font size that is at least as large as the standard or default font size of the other text in the advertisement or that is displayed on the internet website, platform, application, or other centralized platform and requires that the consumer interact with the internet website, application,
or platform to affirmatively acknowledge that they have read the notice.

**P09** Affirmative acknowledgment may be accomplished by including a statement in the notice that the consumer acknowledges having read the notice before the internet website, application, or platform functions to allow the consumer to reserve the stay.

**P10** (2) “Penalty” means subjecting a consumer to inferior terms, privileges, or conditions in comparison to other consumers, including, but not limited to, designating or threatening to designate the consumer as a less favorable guest, decreasing or threatening to decrease the consumer’s status with or on the short-term lodging, internet website, application, or other similar centralized platform, or hindering or barring the consumer from reserving a stay at a place of short-term lodging that would otherwise be advertised or available to the consumer to view and reserve on the internet website, application, or platform.

**P11** (3) “Short-term lodging” means a short-term rental, or a residential property in this state that is rented to a visitor for 30 consecutive days or less through a centralized platform whereby the rental is advertised, displayed, or offered and payments for the rental are processed, but does not include a hotel, motel, bed and breakfast inn, or other similar transient lodging establishment located in this state, nor does it include a residential hotel, as defined in Section 50519 of the Health and Safety Code.

**P12** (d) This section shall apply to any advertising, display, or offer before the public in this state, or from this state before the public in any state.

**P13** (e) (1) A person that knew or should have known that it has advertised, displayed, or offered a place of short-term lodging in violation of this
section shall be subject to a civil penalty not exceeding ten thousand dollars ($10,000) for each violation.

**P14** (2) An action to enforce this section may be brought by a city attorney, district attorney, county counsel, or the Attorney General.

**P15** (f) The duties and obligations imposed by this section are cumulative with any other duties or obligations imposed under other law, and shall not be construed to relieve any party from any duties or obligations imposed under other law.

**P16** (g) The provisions of this section are severable.

**P17** If any provision of this section or its application is held invalid, that invalidity shall not affect other provisions or applications that can be given effect without the invalid provision or application.

**P18** (h) This section shall become
operative on July 1, 2025.
-/

/-!
## Choices made where the text is open

- P11: "a short-term rental, or a residential property ... rented for 30 consecutive days or less" can be read as two separate categories. The header fuses them; the rule requires a residential property on a platform, stay of 30 days or less, and not an excluded type.
- P13: "for each violation": counted as one violation per offer, per the header. A listing both lacking fees and lacking tasks is still one violation.
- P01-P06: a violation is read as missing any one of (listing fees, listing tasks, acknowledged notice). (a) says the listing information is "for purposes of its compliance with (b)", so it is unclear whether a missing listing alone, with a good acknowledged notice, is a violation. The plainest reading (all three required) is used. Please confirm.
- P13: the penalty is a ceiling ("not exceeding"), and the court sets the actual amount.
- P13: "knew or should have known" is taken as one yes/no fact per offer.
- P09: the acknowledgment statement must come before the platform lets the consumer reserve; taken as the single fact noticeAcknowledgedBeforeReserving.
- P12: "before the public in this state, or from this state before the public in any state" is a single yes/no fact.
- Offers with no cleaning fee or penalty are treated as having nothing to disclose; the text does not say so directly. A header fact for who the person is (host or platform) is not provided; not needed here.
- Whether a listing with no cleaning fees or penalties at all must still carry a notice or description (hasCleaningFeeOrPenalty false).
- Whether a stay over 30 days, or a property that is not a residential property on a platform in this state, can still be a "short-term rental" (undefined term in P11).
- Whether P12 limits the section to offers in or from this state, or only extends it (offeredInOrFromState false).
-/

/-!
## Points a checker marked as unclear or missing

- Each offer counts as at most one violation. An offer failing both (a) and (b) might be two violations under 'each violation' in P13.
- P11 defines short-term lodging as 'a short-term rental, OR a residential property in this state rented for 30 days or less through a platform'. The model requires residentialOnPlatformInState together with stayThirtyDaysOrLess. A 'short-term rental' that is not an in-state residential property on a platform (for example, offered from California under P12 for an out-of-state rental) cannot be expressed as covered.
- noticeAcknowledgedBeforeReserving cannot distinguish 'no reservation has happened yet' from 'reserved without an acknowledged notice'. A complete listing with no reservation yet is counted as a violation.
- Font size and the acknowledgment mechanics (P08-P09) are folded into one Bool.
-/

namespace CaliforniaLaw.BPC.S17568_8

/-- Calendar date. -/
structure Date where
  year : Nat := 2000
  month : Nat := 1
  day : Nat := 1
  deriving DecidableEq, Repr

/-- One advertisement, display or offer of a place of lodging. -/
structure Offer where
  /-- Date of the advertising, display or offer. The section is operative on 2025-07-01 (P18). -/
  date : Date := {}
  /-- Rented to a visitor for 30 consecutive days or less (P11). -/
  stayThirtyDaysOrLess : Bool := true
  /-- A residential property in this state, through a centralized platform that advertises
      it and processes payments (P11). -/
  residentialOnPlatformInState : Bool := true
  /-- A hotel, motel, bed and breakfast inn, similar transient lodging, or a residential
      hotel under Health and Safety Code 50519 (P11). -/
  isExcludedLodgingType : Bool := false
  /-- Offered before the public in this state or from this state before the public in any
      state (P12). -/
  offeredInOrFromState : Bool := true
  /-- The stay carries added fees, charges or a penalty if the consumer fails to do
      cleaning tasks (P02, P05). -/
  hasCleaningFeeOrPenalty : Bool := false
  /-- The listing shows those fees/charges/penalties (P02). -/
  listingDisclosesFees : Bool := false
  /-- The listing explicitly describes the required cleaning tasks (P03). -/
  listingDescribesTasks : Bool := false
  /-- A notice containing both the fee disclosure and explicit task description was
      affirmatively acknowledged by the consumer before reserving (P04-P06, P08-P09). -/
  noticeAcknowledgedBeforeReserving : Bool := false
  /-- The person knew or should have known the offer broke this section (P13). -/
  knewOrShouldHaveKnown : Bool := false
  deriving DecidableEq, Repr

/-- Facts about one person's offers. -/
structure Case where
  /-- The offers made, each counted as at most one violation (P13). -/
  offers : List Offer := []
  deriving DecidableEq, Repr

/-- a is strictly earlier than b. -/
def dateLt (a b : Date) : Bool :=
  decide (a.year < b.year) ||
    (a.year == b.year && (decide (a.month < b.month) ||
      (a.month == b.month && decide (a.day < b.day))))

/-- The offer is covered by the section: on or after 2025-07-01 (P18), short-term
    lodging (P11, not an excluded type) and offered in or from this state (P12). -/
def offerCovered (o : Offer) : Bool :=
  !dateLt o.date { year := 2025, month := 7, day := 1 }
    && o.stayThirtyDaysOrLess && o.residentialOnPlatformInState
    && !o.isExcludedLodgingType && o.offeredInOrFromState

/-- The offer is a violation made knowingly or with reason to know. -/
def offerViolation (o : Offer) : Bool :=
  offerCovered o && o.hasCleaningFeeOrPenalty
    && !(o.listingDisclosesFees && o.listingDescribesTasks && o.noticeAcknowledgedBeforeReserving)
    && o.knewOrShouldHaveKnown

/-- Largest total civil penalty, in cents, for the offers: 1000000 cents for each offer
    that is covered, on or after 2025-07-01, lacks the required listing information or
    acknowledged notice, and was made knowing or with reason to know (P13, P18). It
    does not cover who may sue or other law's duties (P14, P15). -/
-- (a) listing must include fees/penalties (1) and "an explicit description of the
-- cleaning tasks" (2). (b) a notice "affirmatively acknowledged by the consumer before
-- the consumer reserves" must include both (1) the disclosure of fees and (2) the
-- explicit description of tasks.
-- (e)(1) "A person that knew or should have known that it has advertised, displayed, or
-- offered a place of short-term lodging in violation of this section shall be subject
-- to a civil penalty not exceeding ten thousand dollars ($10,000) for each violation."
-- (h) "This section shall become operative on July 1, 2025."
-- Reading: a listing or notice missing either the fees or the tasks, or the
-- acknowledgment, is a violation (the three are ANDed to comply). Only offers with
-- a cleaning fee or penalty have anything to disclose.
def maxCivilPenaltyCents (c : Case) : Nat :=
  1000000 * (c.offers.filter offerViolation).length

def bad : Offer :=
  { date := { year := 2025, month := 7, day := 1 }, hasCleaningFeeOrPenalty := true, knewOrShouldHaveKnown := true }

#guard maxCivilPenaltyCents {} = 0
#guard maxCivilPenaltyCents { offers := [bad] } = 1000000
#guard maxCivilPenaltyCents { offers := [bad, bad] } = 2000000
#guard maxCivilPenaltyCents { offers := [{ bad with date := { year := 2025, month := 6, day := 30 } }] } = 0
#guard maxCivilPenaltyCents { offers := [{ bad with knewOrShouldHaveKnown := false }] } = 0
#guard maxCivilPenaltyCents { offers := [{ bad with hasCleaningFeeOrPenalty := false }] } = 0
#guard maxCivilPenaltyCents { offers := [{ bad with listingDisclosesFees := true, listingDescribesTasks := true, noticeAcknowledgedBeforeReserving := true }] } = 0
#guard maxCivilPenaltyCents { offers := [{ bad with listingDisclosesFees := true, listingDescribesTasks := true }] } = 1000000
#guard maxCivilPenaltyCents { offers := [{ bad with listingDisclosesFees := true, noticeAcknowledgedBeforeReserving := true }] } = 1000000
#guard maxCivilPenaltyCents { offers := [{ bad with stayThirtyDaysOrLess := false }] } = 0
#guard maxCivilPenaltyCents { offers := [{ bad with isExcludedLodgingType := true }] } = 0
#guard maxCivilPenaltyCents { offers := [{ bad with offeredInOrFromState := false }, bad] } = 1000000

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- no offers (P13): no violations
#guard (maxCivilPenaltyCents {offers := []} == 0)

-- one bad offer on operative date (P02 P03 P13 P18): $10,000 per violation
#guard (maxCivilPenaltyCents {offers := [{date := {year := 2025, month := 7, day := 1}, hasCleaningFeeOrPenalty := true, knewOrShouldHaveKnown := true}]} == 1000000)

-- bad offer day before operative date (P18): operative July 1, 2025
#guard (maxCivilPenaltyCents {offers := [{date := {year := 2025, month := 6, day := 30}, hasCleaningFeeOrPenalty := true, knewOrShouldHaveKnown := true}]} == 0)

-- bad offer day after operative date (P13 P18): after operative date
#guard (maxCivilPenaltyCents {offers := [{date := {year := 2025, month := 7, day := 2}, hasCleaningFeeOrPenalty := true, knewOrShouldHaveKnown := true}]} == 1000000)

-- bad offer, did not know and no reason to know (P13): penalty requires knew or should have known
#guard (maxCivilPenaltyCents {offers := [{date := {year := 2025, month := 8, day := 1}, hasCleaningFeeOrPenalty := true, knewOrShouldHaveKnown := false}]} == 0)

-- fully compliant offer (P01 P04): no violation
#guard (maxCivilPenaltyCents {offers := [{date := {year := 2025, month := 8, day := 1}, hasCleaningFeeOrPenalty := true, listingDisclosesFees := true, listingDescribesTasks := true, noticeAcknowledgedBeforeReserving := true, knewOrShouldHaveKnown := true}]} == 0)

-- listing complete, no acknowledged notice (P04): (b) notice missing
#guard (maxCivilPenaltyCents {offers := [{date := {year := 2025, month := 8, day := 1}, hasCleaningFeeOrPenalty := true, listingDisclosesFees := true, listingDescribesTasks := true, noticeAcknowledgedBeforeReserving := false, knewOrShouldHaveKnown := true}]} == 1000000)

-- notice given, listing lacks task description (P03): (a)(2) not met
#guard (maxCivilPenaltyCents {offers := [{date := {year := 2025, month := 8, day := 1}, hasCleaningFeeOrPenalty := true, listingDisclosesFees := true, listingDescribesTasks := false, noticeAcknowledgedBeforeReserving := true, knewOrShouldHaveKnown := true}]} == 1000000)

-- notice given, listing lacks fees (P02): (a)(1) not met
#guard (maxCivilPenaltyCents {offers := [{date := {year := 2025, month := 8, day := 1}, hasCleaningFeeOrPenalty := true, listingDisclosesFees := false, listingDescribesTasks := true, noticeAcknowledgedBeforeReserving := true, knewOrShouldHaveKnown := true}]} == 1000000)

-- notice given, listing has neither (P01): listing info missing; still one violation per offer
#guard (maxCivilPenaltyCents {offers := [{date := {year := 2025, month := 8, day := 1}, hasCleaningFeeOrPenalty := true, noticeAcknowledgedBeforeReserving := true, knewOrShouldHaveKnown := true}]} == 1000000)

-- hotel excluded (P11): hotels are not short-term lodging
#guard (maxCivilPenaltyCents {offers := [{date := {year := 2025, month := 8, day := 1}, isExcludedLodgingType := true, hasCleaningFeeOrPenalty := true, knewOrShouldHaveKnown := true}]} == 0)

-- two bad offers (P13): $10,000 for each violation
#guard (maxCivilPenaltyCents {offers := [{date := {year := 2025, month := 8, day := 1}, hasCleaningFeeOrPenalty := true, knewOrShouldHaveKnown := true}, {date := {year := 2026, month := 1, day := 1}, hasCleaningFeeOrPenalty := true, knewOrShouldHaveKnown := true}]} == 2000000)

-- mixed offers (P11 P13 P18): only the first offer is a counted violation
#guard (maxCivilPenaltyCents {offers := [{date := {year := 2025, month := 8, day := 1}, hasCleaningFeeOrPenalty := true, knewOrShouldHaveKnown := true}, {date := {year := 2025, month := 8, day := 1}, hasCleaningFeeOrPenalty := true, listingDisclosesFees := true, listingDescribesTasks := true, noticeAcknowledgedBeforeReserving := true, knewOrShouldHaveKnown := true}, {date := {year := 2025, month := 8, day := 1}, isExcludedLodgingType := true, hasCleaningFeeOrPenalty := true, knewOrShouldHaveKnown := true}, {date := {year := 2024, month := 12, day := 31}, hasCleaningFeeOrPenalty := true, knewOrShouldHaveKnown := true}]} == 1000000)

-- bad offer in later year (P13): after operative date
#guard (maxCivilPenaltyCents {offers := [{date := {year := 2026, month := 1, day := 1}, hasCleaningFeeOrPenalty := true, knewOrShouldHaveKnown := true}]} == 1000000)

-- bad offer, earlier month in operative year+1 (P18): 2026-03-01 is after 2025-07-01 even though month is lower
#guard (maxCivilPenaltyCents {offers := [{date := {year := 2026, month := 3, day := 1}, hasCleaningFeeOrPenalty := true, knewOrShouldHaveKnown := true}]} == 1000000)

end CaliforniaLaw.BPC.S17568_8
