/-!
# Commercial Code § 2205

Status: **passed**

## The law

Stats. 2023, Ch. 210, Sec. 9 (SB 95, 2023-24 session). In force from 2024-01-01.

**P01** (a) An offer by a merchant to buy or sell goods in a signed record which by its terms gives assurance that it will be held open is not revocable, for lack of consideration, during the time stated or if no time is stated for a reasonable time, but in no event may such period of irrevocability exceed three months; but any such term of assurance on a form supplied by the offeree must be separately signed by the offeror.

**P02** (b) Notwithstanding subdivision (a), when a merchant renders an offer, oral or written, to supply goods to a contractor licensed pursuant to the provisions of Chapter 9 (commencing with Section 7000) of Division 3 of the Business and
Professions Code or a similar contractor’s licensing law of another state, and the merchant has actual or imputed knowledge that the contractor is so licensed, and that the offer will be relied upon by the contractor in the submission of its bid for a construction contract with a third party, the offer relied upon shall be irrevocable, notwithstanding lack of consideration, for 10 days after the awarding of the contract to the prime contractor, but in no event for more than 90 days after the date the bid or offer was rendered by the merchant; except that an oral bid or offer, when for a price of two thousand five hundred dollars ($2,500) or more, shall be confirmed in a record by the contractor or the contractor’s agent within 48 hours after it is rendered.

**P03** Failure by the contractor to confirm the offer in a record shall release the merchant from the merchant’s offer.

**P04** Nothing in this subdivision
shall prevent a merchant from providing that the bid or offer will be held open for less than the time provided for herein.
-/

/-!
## Choices made where the text is open

- (a) "three months" is read as the same calendar day three months later (day clamped to month end), and the last day is inclusive. A person may want to confirm.
- (a) "a reasonable time" is taken from the header flag withinReasonableTime. What is reasonable is left to a court.
- (b) The 10 days after award and the 90 days after the offer are counted as calendar days, inclusive of the last day. The offer is irrevocable until the earlier of the two.
- (b) If the contract has not yet been awarded, I read the offer as irrevocable until 90 days after it was rendered. The text does not say.
- (b) The text says the offer must be "relied upon". I required contractorRelied to be true, together with the merchant's knowledge of licensing and of reliance.
- (b) P03 ("Failure by the contractor to confirm ... shall release the merchant") could apply to every offer or only to oral offers of $2,500 or more. I read it as the second. The confirmation window is taken as the header flag.
- (b) P04 is modelled by letting a shorter statedHeldOpenUntil cap the (b) period. A longer stated date does not extend it.
- (b) "Offer" there covers oral or written offers. I did not require a signed record for (b).
- (b) is not limited to the 3-month cap of (a), but is limited to 90 days. 90 days is shorter than three months, so this looks consistent.
- The header has no fact for whether the contractor's licence is a Chapter 9 licence or another state's. The single flag offereeIsLicensedContractor covers both.
- Query date exactly three months after the offer (e.g. offer Jan 15, query Apr 15): unclear whether that day is inside or outside the three-month limit.
- Query date exactly 10 days after the award, or exactly 90 days after the offer: the section does not say how to count the days.
- Under (b), a query date after the offer but before any award (or with no award): unclear whether the offer is irrevocable before the award.
- How the stated time and 3-month cap work when the query date comes before the offer date.
-/

/-!
## Points a checker marked as unclear or missing

- The code ORs (a) and (b). Subdivision (b) applies 'notwithstanding subdivision (a)'. That could mean (b)'s shorter window (award + 10 days) replaces (a)'s stated period for a signed written firm offer made to a licensed contractor. The code lets (a) extend irrevocability past the end of (b). Either reading is arguable.
- The three-month cap in (a) is computed as on or before the same calendar day three months later. For an offer of 2024-01-01, the last day is 2024-04-01. Whether the end day should be included is not fixed by the text.
- Before the contract is awarded (awardDate = none), the code treats the offer as irrevocable up to the 90-day cap. That is a fair reading of 'for 10 days after the awarding ... but in no event for more than 90 days'.
- Date has no time of day. The 48-hour confirmation window cannot be compared with the query moment. confirmedInRecordWithin48Hours is a single fact, with no way to say the window is still open.
-/

namespace CaliforniaLaw.COM.S2205

/-- A calendar date. -/
structure Date where
  /-- Year. -/
  year : Nat := 2024
  /-- Month, 1-12. -/
  month : Nat := 1
  /-- Day of month. -/
  day : Nat := 1
  deriving DecidableEq, Repr

/-- Facts about a merchant's offer. -/
structure Case where
  /-- Date the offer or bid was rendered. P01, P02 -/
  offerDate : Date := {}
  /-- Date on which we ask whether the offer is still irrevocable. P01, P02 -/
  queryDate : Date := {}
  /-- True if the offeror is a merchant. P01, P02 -/
  offerorIsMerchant : Bool := false
  /-- True if the offer is to buy or sell goods. P01 -/
  offerIsForGoods : Bool := true
  /-- True if the offer is in a signed record. P01 -/
  inSignedRecord : Bool := false
  /-- True if by its terms the offer gives assurance that it will be held open. P01 -/
  assuranceItWillBeHeldOpen : Bool := false
  /-- Last date until which the offer is stated to be held open; none if no time is stated. P01, P04 -/
  statedHeldOpenUntil : Option Date := none
  /-- If no time is stated: true if queryDate is within a reasonable time after the offer. P01 -/
  withinReasonableTime : Bool := false
  /-- True if the assurance term is on a form supplied by the offeree. P01 -/
  assuranceOnOffereeForm : Bool := false
  /-- True if the offeror separately signed the assurance term. P01 -/
  assuranceSeparatelySigned : Bool := false
  /-- True if the offer is to supply goods to a licensed contractor (California Chapter 9 license or similar law of another state). P02 -/
  offereeIsLicensedContractor : Bool := false
  /-- True if the merchant has actual or imputed knowledge that the contractor is so licensed. P02 -/
  merchantKnowsLicensed : Bool := false
  /-- True if the merchant has actual or imputed knowledge that the offer will be relied upon in the contractor's bid for a construction contract with a third party. P02 -/
  merchantKnowsReliance : Bool := false
  /-- True if the contractor actually relied on the offer in its bid. P02 -/
  contractorRelied : Bool := false
  /-- True if the offer was oral (false if written). P02 -/
  offerIsOral : Bool := false
  /-- Offer price in cents. P02 -/
  priceCents : Nat := 0
  /-- True if the contractor or its agent confirmed the offer in a record within 48 hours after it was rendered. P02, P03 -/
  confirmedInRecordWithin48Hours : Bool := false
  /-- Date the construction contract was awarded to the prime contractor; none if not awarded. P02 -/
  awardDate : Option Date := none
  deriving DecidableEq, Repr

/-- Helper: Gregorian leap year. -/
def isLeapYear (y : Nat) : Bool := (y % 4 == 0 && y % 100 != 0) || y % 400 == 0

/-- Helper: days in a month. -/
def monthLen (y m : Nat) : Nat :=
  if m == 2 then (if isLeapYear y then 29 else 28)
  else if m == 4 || m == 6 || m == 9 || m == 11 then 30
  else 31

/-- Helper: days in the months of year y before month m. -/
def daysBeforeMonth (y m : Nat) : Nat :=
  (List.range (m - 1)).foldl (fun acc i => acc + monthLen y (i + 1)) 0

/-- Helper: days in all years before year y (counting from year 1). -/
def daysBeforeYear (y : Nat) : Nat :=
  365 * (y - 1) + (y - 1) / 4 - (y - 1) / 100 + (y - 1) / 400

/-- Helper: a running day number, so dates can be compared and day counts added. -/
def dayNum (d : Date) : Nat := daysBeforeYear d.year + daysBeforeMonth d.year d.month + d.day

/-- Helper: add whole calendar months, clamping the day to the end of the month. -/
def addMonths (d : Date) (n : Nat) : Date :=
  let t := d.month - 1 + n
  let y := d.year + t / 12
  let m := t % 12 + 1
  { year := y, month := m, day := Nat.min d.day (monthLen y m) }

/-- Helper: a is on or before b. -/
def dateLe (a b : Date) : Bool := Nat.ble (dayNum a) (dayNum b)

/-- Helper: subdivision (a) irrevocability. -/
def firmOfferA (c : Case) : Bool :=
  c.offerorIsMerchant && c.offerIsForGoods && c.inSignedRecord && c.assuranceItWillBeHeldOpen
    && (!c.assuranceOnOffereeForm || c.assuranceSeparatelySigned)
    && dateLe c.offerDate c.queryDate
    && dateLe c.queryDate (addMonths c.offerDate 3)
    && (match c.statedHeldOpenUntil with
        | some d => dateLe c.queryDate d
        | none => c.withinReasonableTime)

/-- Helper: subdivision (b) irrevocability (contractor bids). -/
def firmOfferB (c : Case) : Bool :=
  let needsConfirm := c.offerIsOral && Nat.ble 250000 c.priceCents
  c.offerorIsMerchant && c.offerIsForGoods && c.offereeIsLicensedContractor
    && c.merchantKnowsLicensed && c.merchantKnowsReliance && c.contractorRelied
    && dateLe c.offerDate c.queryDate
    && (!needsConfirm || c.confirmedInRecordWithin48Hours)
    && Nat.ble (dayNum c.queryDate) (dayNum c.offerDate + 90)
    && (match c.awardDate with
        | some a => Nat.ble (dayNum c.queryDate) (dayNum a + 10)
        | none => true)
    && (match c.statedHeldOpenUntil with
        | some d => dateLe c.queryDate d
        | none => true)

/-- Whether the offer is irrevocable for lack of consideration on queryDate: under (a) up to the stated time or a reasonable time, never more than three months; or under (b) for 10 days after award of the contract but no more than 90 days after the offer, subject to the oral-offer confirmation rule and any shorter period stated by the merchant (P04). Does NOT cover other ways an offer can be made irrevocable. -/
/- (a) "An offer by a merchant to buy or sell goods in a signed record which by its terms gives
   assurance that it will be held open is not revocable, for lack of consideration, during the
   time stated or if no time is stated for a reasonable time, but in no event may such period of
   irrevocability exceed three months; but any such term of assurance on a form supplied by the
   offeree must be separately signed by the offeror."
   (b) "... the offer relied upon shall be irrevocable, notwithstanding lack of consideration,
   for 10 days after the awarding of the contract to the prime contractor, but in no event for
   more than 90 days after the date the bid or offer was rendered by the merchant; except that
   an oral bid or offer, when for a price of two thousand five hundred dollars ($2,500) or more,
   shall be confirmed in a record by the contractor ... within 48 hours after it is rendered."
   P03 "Failure by the contractor to confirm the offer in a record shall release the merchant"
   (read as applying to the oral offers of $2,500 or more only).
   P04 "Nothing in this subdivision shall prevent a merchant from providing that the bid or
   offer will be held open for less than the time provided for herein." (stated date caps (b)).
   Reading: if the contract has not yet been awarded, (b) lasts until 90 days after the offer. -/
def offerIrrevocable (c : Case) : Bool :=
  firmOfferA c || firmOfferB c

def baseA : Case :=
  { offerorIsMerchant := true, inSignedRecord := true, assuranceItWillBeHeldOpen := true,
    offerDate := { year := 2024, month := 1, day := 1 },
    queryDate := { year := 2024, month := 2, day := 1 },
    statedHeldOpenUntil := some { year := 2024, month := 2, day := 1 } }

def baseB : Case :=
  { offerorIsMerchant := true, offereeIsLicensedContractor := true, merchantKnowsLicensed := true,
    merchantKnowsReliance := true, contractorRelied := true,
    offerDate := { year := 2024, month := 1, day := 1 },
    awardDate := some { year := 2024, month := 1, day := 5 },
    queryDate := { year := 2024, month := 1, day := 15 } }

-- (a): exactly on the stated date, one day past it
#guard offerIrrevocable baseA == true
#guard offerIrrevocable { baseA with queryDate := { year := 2024, month := 2, day := 2 } } == false
-- (a): three-month cap: 2024-04-01 is the last day, 2024-04-02 is one over
#guard offerIrrevocable { baseA with statedHeldOpenUntil := some { year := 2024, month := 12, day := 31 }, queryDate := { year := 2024, month := 4, day := 1 } } == true
#guard offerIrrevocable { baseA with statedHeldOpenUntil := some { year := 2024, month := 12, day := 31 }, queryDate := { year := 2024, month := 4, day := 2 } } == false
-- (a): no time stated, reasonable time
#guard offerIrrevocable { baseA with statedHeldOpenUntil := none, withinReasonableTime := true } == true
#guard offerIrrevocable { baseA with statedHeldOpenUntil := none, withinReasonableTime := false } == false
-- (a): form supplied by offeree needs separate signature
#guard offerIrrevocable { baseA with assuranceOnOffereeForm := true } == false
#guard offerIrrevocable { baseA with assuranceOnOffereeForm := true, assuranceSeparatelySigned := true } == true
-- (b): 10 days after award: day 10 is in, day 11 is out
#guard offerIrrevocable baseB == true
#guard offerIrrevocable { baseB with queryDate := { year := 2024, month := 1, day := 16 } } == false
-- (b): 90 day cap (2024-03-31 is day 90 after 2024-01-01)
#guard offerIrrevocable { baseB with awardDate := some { year := 2024, month := 3, day := 25 }, queryDate := { year := 2024, month := 3, day := 31 } } == true
#guard offerIrrevocable { baseB with awardDate := some { year := 2024, month := 3, day := 25 }, queryDate := { year := 2024, month := 4, day := 1 } } == false
-- (b): oral offers of $2,500 or more need confirmation; $2,499.99 does not
#guard offerIrrevocable { baseB with offerIsOral := true, priceCents := 250000 } == false
#guard offerIrrevocable { baseB with offerIsOral := true, priceCents := 250000, confirmedInRecordWithin48Hours := true } == true
#guard offerIrrevocable { baseB with offerIsOral := true, priceCents := 249999 } == true
-- (b): merchant states a shorter period
#guard offerIrrevocable { baseB with statedHeldOpenUntil := some { year := 2024, month := 1, day := 10 } } == false
-- (b): not awarded yet
#guard offerIrrevocable { baseB with awardDate := none } == true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- (b) base: 4 days after award, 64 after offer (P02): within 10 days after award and 90 days after offer
#guard (offerIrrevocable {offerorIsMerchant := true, offereeIsLicensedContractor := true, merchantKnowsLicensed := true, merchantKnowsReliance := true, contractorRelied := true, offerDate := ⟨2024, 1, 1⟩, awardDate := some ⟨2024, 3, 1⟩, queryDate := ⟨2024, 3, 5⟩} == true)

-- (b) 12 days after award (P02): more than 10 days after award
#guard (offerIrrevocable {offerorIsMerchant := true, offereeIsLicensedContractor := true, merchantKnowsLicensed := true, merchantKnowsReliance := true, contractorRelied := true, offerDate := ⟨2024, 1, 1⟩, awardDate := some ⟨2024, 3, 1⟩, queryDate := ⟨2024, 3, 13⟩} == false)

-- (b) 84 days after offer, 5 after award (P02): under 90-day cap
#guard (offerIrrevocable {offerorIsMerchant := true, offereeIsLicensedContractor := true, merchantKnowsLicensed := true, merchantKnowsReliance := true, contractorRelied := true, offerDate := ⟨2024, 1, 1⟩, awardDate := some ⟨2024, 3, 20⟩, queryDate := ⟨2024, 3, 25⟩} == true)

-- (b) 95 days after offer, 6 after award (P02): beyond 90 days after offer
#guard (offerIrrevocable {offerorIsMerchant := true, offereeIsLicensedContractor := true, merchantKnowsLicensed := true, merchantKnowsReliance := true, contractorRelied := true, offerDate := ⟨2024, 1, 1⟩, awardDate := some ⟨2024, 3, 30⟩, queryDate := ⟨2024, 4, 5⟩} == false)

-- (b) oral $2,500 unconfirmed (P02 P03): $2,500 or more oral must be confirmed
#guard (offerIrrevocable {offerorIsMerchant := true, offereeIsLicensedContractor := true, merchantKnowsLicensed := true, merchantKnowsReliance := true, contractorRelied := true, offerDate := ⟨2024, 1, 1⟩, awardDate := some ⟨2024, 3, 1⟩, queryDate := ⟨2024, 3, 5⟩, offerIsOral := true, priceCents := 250000, confirmedInRecordWithin48Hours := false} == false)

-- (b) oral $2,499.99 unconfirmed (P02): under $2,500 no confirmation needed
#guard (offerIrrevocable {offerorIsMerchant := true, offereeIsLicensedContractor := true, merchantKnowsLicensed := true, merchantKnowsReliance := true, contractorRelied := true, offerDate := ⟨2024, 1, 1⟩, awardDate := some ⟨2024, 3, 1⟩, queryDate := ⟨2024, 3, 5⟩, offerIsOral := true, priceCents := 249999, confirmedInRecordWithin48Hours := false} == true)

-- (b) oral $2,500 confirmed (P02): confirmed
#guard (offerIrrevocable {offerorIsMerchant := true, offereeIsLicensedContractor := true, merchantKnowsLicensed := true, merchantKnowsReliance := true, contractorRelied := true, offerDate := ⟨2024, 1, 1⟩, awardDate := some ⟨2024, 3, 1⟩, queryDate := ⟨2024, 3, 5⟩, offerIsOral := true, priceCents := 250000, confirmedInRecordWithin48Hours := true} == true)

-- (b) written $10,000 unconfirmed (P02): confirmation rule only for oral
#guard (offerIrrevocable {offerorIsMerchant := true, offereeIsLicensedContractor := true, merchantKnowsLicensed := true, merchantKnowsReliance := true, contractorRelied := true, offerDate := ⟨2024, 1, 1⟩, awardDate := some ⟨2024, 3, 1⟩, queryDate := ⟨2024, 3, 5⟩, offerIsOral := false, priceCents := 1000000, confirmedInRecordWithin48Hours := false} == true)

-- (b) merchant lacks knowledge of license (P02): knowledge of license required
#guard (offerIrrevocable {offerorIsMerchant := true, offereeIsLicensedContractor := true, merchantKnowsLicensed := false, merchantKnowsReliance := true, contractorRelied := true, offerDate := ⟨2024, 1, 1⟩, awardDate := some ⟨2024, 3, 1⟩, queryDate := ⟨2024, 3, 5⟩} == false)

-- (b) contractor did not rely (P02): only the offer relied upon
#guard (offerIrrevocable {offerorIsMerchant := true, offereeIsLicensedContractor := true, merchantKnowsLicensed := true, merchantKnowsReliance := true, contractorRelied := false, offerDate := ⟨2024, 1, 1⟩, awardDate := some ⟨2024, 3, 1⟩, queryDate := ⟨2024, 3, 5⟩} == false)

-- (b) merchant stated shorter period, passed (P02 P04): merchant may provide shorter time
#guard (offerIrrevocable {offerorIsMerchant := true, offereeIsLicensedContractor := true, merchantKnowsLicensed := true, merchantKnowsReliance := true, contractorRelied := true, offerDate := ⟨2024, 1, 1⟩, awardDate := some ⟨2024, 3, 1⟩, queryDate := ⟨2024, 3, 5⟩, statedHeldOpenUntil := some ⟨2024, 3, 3⟩} == false)

-- (b) merchant stated period not yet passed (P02 P04): within both periods
#guard (offerIrrevocable {offerorIsMerchant := true, offereeIsLicensedContractor := true, merchantKnowsLicensed := true, merchantKnowsReliance := true, contractorRelied := true, offerDate := ⟨2024, 1, 1⟩, awardDate := some ⟨2024, 3, 1⟩, queryDate := ⟨2024, 3, 5⟩, statedHeldOpenUntil := some ⟨2024, 3, 7⟩} == true)

-- (a) base firm offer (P01): during stated time
#guard (offerIrrevocable {offerorIsMerchant := true, inSignedRecord := true, assuranceItWillBeHeldOpen := true, offerDate := ⟨2024, 1, 15⟩, statedHeldOpenUntil := some ⟨2024, 2, 1⟩, queryDate := ⟨2024, 1, 20⟩} == true)

-- (a) on last stated date (P01): last date of stated time
#guard (offerIrrevocable {offerorIsMerchant := true, inSignedRecord := true, assuranceItWillBeHeldOpen := true, offerDate := ⟨2024, 1, 15⟩, statedHeldOpenUntil := some ⟨2024, 2, 1⟩, queryDate := ⟨2024, 2, 1⟩} == true)

-- (a) day after stated date (P01): stated time over
#guard (offerIrrevocable {offerorIsMerchant := true, inSignedRecord := true, assuranceItWillBeHeldOpen := true, offerDate := ⟨2024, 1, 15⟩, statedHeldOpenUntil := some ⟨2024, 2, 1⟩, queryDate := ⟨2024, 2, 2⟩} == false)

-- (a) long stated time, inside 3 months (P01): under three months
#guard (offerIrrevocable {offerorIsMerchant := true, inSignedRecord := true, assuranceItWillBeHeldOpen := true, offerDate := ⟨2024, 1, 15⟩, statedHeldOpenUntil := some ⟨2024, 12, 31⟩, queryDate := ⟨2024, 4, 10⟩} == true)

-- (a) long stated time, past 3 months (P01): three-month cap exceeded
#guard (offerIrrevocable {offerorIsMerchant := true, inSignedRecord := true, assuranceItWillBeHeldOpen := true, offerDate := ⟨2024, 1, 15⟩, statedHeldOpenUntil := some ⟨2024, 12, 31⟩, queryDate := ⟨2024, 4, 20⟩} == false)

-- (a) no time, within reasonable time (P01): reasonable time
#guard (offerIrrevocable {offerorIsMerchant := true, inSignedRecord := true, assuranceItWillBeHeldOpen := true, offerDate := ⟨2024, 1, 15⟩, withinReasonableTime := true, queryDate := ⟨2024, 3, 1⟩} == true)

-- (a) no time, beyond reasonable time (P01): reasonable time passed
#guard (offerIrrevocable {offerorIsMerchant := true, inSignedRecord := true, assuranceItWillBeHeldOpen := true, offerDate := ⟨2024, 1, 15⟩, withinReasonableTime := false, queryDate := ⟨2024, 3, 1⟩} == false)

-- (a) reasonable time but past 3 months (P01): never more than three months
#guard (offerIrrevocable {offerorIsMerchant := true, inSignedRecord := true, assuranceItWillBeHeldOpen := true, offerDate := ⟨2024, 1, 15⟩, withinReasonableTime := true, queryDate := ⟨2024, 5, 1⟩} == false)

-- (a) not in signed record (P01): signed record required
#guard (offerIrrevocable {offerorIsMerchant := true, inSignedRecord := false, assuranceItWillBeHeldOpen := true, offerDate := ⟨2024, 1, 15⟩, statedHeldOpenUntil := some ⟨2024, 2, 1⟩, queryDate := ⟨2024, 1, 20⟩} == false)

-- (a) offeree form, not separately signed (P01): must be separately signed
#guard (offerIrrevocable {offerorIsMerchant := true, inSignedRecord := true, assuranceItWillBeHeldOpen := true, assuranceOnOffereeForm := true, assuranceSeparatelySigned := false, offerDate := ⟨2024, 1, 15⟩, statedHeldOpenUntil := some ⟨2024, 2, 1⟩, queryDate := ⟨2024, 1, 20⟩} == false)

-- (a) offeree form, separately signed (P01): separately signed
#guard (offerIrrevocable {offerorIsMerchant := true, inSignedRecord := true, assuranceItWillBeHeldOpen := true, assuranceOnOffereeForm := true, assuranceSeparatelySigned := true, offerDate := ⟨2024, 1, 15⟩, statedHeldOpenUntil := some ⟨2024, 2, 1⟩, queryDate := ⟨2024, 1, 20⟩} == true)

-- (a) offeror not a merchant (P01): merchant only
#guard (offerIrrevocable {offerorIsMerchant := false, inSignedRecord := true, assuranceItWillBeHeldOpen := true, offerDate := ⟨2024, 1, 15⟩, statedHeldOpenUntil := some ⟨2024, 2, 1⟩, queryDate := ⟨2024, 1, 20⟩} == false)

-- audit 1 case 0 (whole section): A price of exactly $2,500 falls within "$2,500 or more", so this oral offer had to be confirmed in a record. No confirmation is given, so P03 releases the merchant and the offer is not irrevocable. The opposing view is that the 48 hours had not yet run on the query date, but the facts record that the offer was never confirmed within that window, so the release applies.
#guard !(offerIrrevocable { baseB with offerIsOral := true, priceCents := 250000, queryDate := { year := 2024, month := 1, day := 1 } } == true)

end CaliforniaLaw.COM.S2205
