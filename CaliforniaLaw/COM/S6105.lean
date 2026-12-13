/-!
# Commercial Code § 6105

Status: **passed**

## The law

Stats. 2016, Ch. 703, Sec. 10 (AB 2881, 2015-16 session). In force from 2017-01-01.

**P01** (a) A notice that is governed by this section shall comply with each of the following:

**P02** (1) State that a bulk sale is about to be made.

**P03** (2) State the name and business address of the seller together with any other business name and address listed by the seller (subdivision (a) of Section 6104) and the name and business address of the buyer.

**P04** (3) State the location and general description of the assets.

**P05** (4) State the place and the anticipated date of the bulk sale.

**P06** (5) State whether or not the bulk sale is subject to Section 6106.2 and, if so subject, the matters required by subdivision (f) of Section 6106.2.

**P07** (b) At least 12 business days before the date of the bulk sale, a notice that is governed by this section shall be:

**P08** (1) Recorded in the office of the county recorder in the county or counties in this state in which the tangible assets are located and, if different, in the county in which the seller is located (paragraph (2) of subdivision (a) of Section 6103).

**P09** (2) Published at least once in a newspaper of general circulation published in the public notice district in this state in which the tangible assets are located
and in the public notice district, if different, in which the seller is located (paragraph (2) of subdivision (a) of Section 6103), if in either case there is one, and
if there is none, then in a newspaper of general circulation in the county in which the public notice district is located.

**P10** If the tangible assets are located in more than one public notice district in this state, the publication shall be in a newspaper of general circulation published in the public notice district in this state in which a greater portion of the tangible assets are located, on the date the notice is published, than in any other public notice district in this state and, if different, in the public notice district in which the seller is located (paragraph (2) of subdivision (a) of Section 6103).

**P11** (3) Delivered or sent by registered or certified mail to the county tax collector in the county or counties in this state in which the tangible assets are located.

**P12** If delivered during the period from January 1 to May 7,
inclusive, the notice shall be accompanied by a completed business property statement with respect to property involved in the bulk sale pursuant to Section 441 of the Revenue and Taxation Code.

**P13** (c) For the purposes of this section, publication of notice in a public notice district is governed by Chapter 1.1 (commencing with Section 6080) of Division 7 of Title 1 of the Government Code.

**P14** (d) As used in this section, “business day” means any day other than a Saturday, Sunday, or day observed as a holiday by the state government.
-/

/-!
## Choices made where the text is open

- The header gives one number per step (recorded, published, mailed) even though several counties or public notice districts may be involved; I assume the caller gives the latest (worst) step across all required places.
- (b)(3) says "delivered or sent by registered or certified mail", but the header has one mailing field and one delivery date. Is the January 1 to May 7 test applied to the date of delivery, the date of mailing, or the date the collector received it? I used the header's taxCollectorDeliveryDate. The header also has no field showing the mail was registered or certified; a field may be missing.
- "Business day" counting (P14, state holidays) is left to the caller; the rules take counts already made.
- The "greater portion of the tangible assets" publication test (P10) is left to whoever fills the publication field.
- The header has no field for whether the notice was actually recorded in both the asset county and the seller's county; I assume the recording field covers all required counties.
- When the notice is sent by registered or certified mail rather than delivered, whether the January 1 to May 7 rule in P12 ("If delivered") applies, and which date counts.
-/

/-!
## Points a checker marked as unclear or missing

- P12 says 'If delivered' between January 1 and May 7. The code uses the delivery date for both personal delivery and mailing. That is a fair reading.
- The county and district rules in P08-P10 (every county where assets are located, plus the seller's county if different; choosing the district with the greater share of assets; the county-newspaper fallback) and the business-day count in P14 are all folded into Option Nat inputs. Mistakes in those rules cannot be expressed.
- P11 requires delivery to the tax collector in each county where assets are located. Only one taxCollectorDeliveryDate is modeled, so when deliveries happen on different dates in several counties, the P12 business property statement requirement cannot be checked for each one.
-/

namespace CaliforniaLaw.COM.S6105

/-- A calendar date (P07, P12). -/
structure Date where
  /-- Year. -/
  year : Nat := 2017
  /-- Month 1-12. -/
  month : Nat := 1
  /-- Day of month. -/
  day : Nat := 1
  deriving DecidableEq, Repr

/-- A bulk sale notice governed by Section 6105 and how it was given (P01-P14). -/
structure Case where
  /-- Notice states that a bulk sale is about to be made (P02). -/
  statesBulkSaleAboutToBeMade : Bool := false
  /-- Notice states seller's name and business address, any other business names/addresses listed under 6104(a), and buyer's name and business address (P03). -/
  statesPartiesAndAddresses : Bool := false
  /-- Notice states location and general description of the assets (P04). -/
  statesAssets : Bool := false
  /-- Notice states place and anticipated date of the sale (P05). -/
  statesPlaceAndDate : Bool := false
  /-- Notice states whether the sale is subject to Section 6106.2 (P06). -/
  statesWhether6106_2Applies : Bool := false
  /-- The sale is subject to Section 6106.2 (P06). -/
  subjectTo6106_2 : Bool := false
  /-- If subject, notice states the matters required by 6106.2(f) (P06). -/
  states6106_2fMatters : Bool := false
  /-- Business days (not Saturday, Sunday, or state-observed holiday) before the sale date on which the notice was recorded with the county recorder in each required county; none if not recorded (P07, P08, P14). -/
  recordedBusinessDaysBefore : Option Nat := none
  /-- Business days before the sale on which the notice was published as required (right public notice district or county newspaper, P09-P10, P13); none if not published. -/
  publishedBusinessDaysBefore : Option Nat := none
  /-- Business days before the sale on which the notice was delivered or sent by registered or certified mail to the county tax collector of each county where tangible assets are located; none if not (P11). -/
  mailedToTaxCollectorBusinessDaysBefore : Option Nat := none
  /-- Date the notice was delivered to the tax collector (P12). -/
  taxCollectorDeliveryDate : Date := {}
  /-- A completed business property statement under Revenue and Taxation Code 441 for the property in the sale accompanied the notice (P12). -/
  accompaniedByBusinessPropertyStatement : Bool := false
  deriving DecidableEq, Repr

/- Helpers -/

/- (b) "At least 12 business days before the date of the bulk sale" -/
def atLeast12 (o : Option Nat) : Bool :=
  match o with
  | none => false
  | some n => decide (n ≥ 12)

/- (b)(3) "If delivered during the period from January 1 to May 7, inclusive" (any year). -/
def inJanToMay7 (d : Date) : Bool :=
  decide (d.month ≤ 4) || (d.month == 5 && decide (d.day ≤ 7))

/-- Whether the notice content meets (a) (P01-P06). -/
/- (a) "A notice that is governed by this section shall comply with each of the following:
   (1) State that a bulk sale is about to be made. (2) State the name and business address of the
   seller together with any other business name and address listed by the seller ... and the name
   and business address of the buyer. (3) State the location and general description of the assets.
   (4) State the place and the anticipated date of the bulk sale. (5) State whether or not the bulk
   sale is subject to Section 6106.2 and, if so subject, the matters required by subdivision (f) of
   Section 6106.2."
   "each of" means all five. In (5) the 6106.2(f) matters are needed only if subject. -/
def contentComplies (c : Case) : Bool :=
  c.statesBulkSaleAboutToBeMade && c.statesPartiesAndAddresses && c.statesAssets &&
  c.statesPlaceAndDate && c.statesWhether6106_2Applies &&
  (!c.subjectTo6106_2 || c.states6106_2fMatters)

/-- Whether the recording, publication and tax collector delivery all happened at least 12 business days before the sale, and the business property statement accompanied the delivery if it was made from January 1 to May 7 inclusive (P07-P12). Does NOT cover content. -/
/- (b) "At least 12 business days before the date of the bulk sale, a notice ... shall be:
   (1) Recorded in the office of the county recorder ... (2) Published at least once in a newspaper
   of general circulation ... (3) Delivered or sent by registered or certified mail to the county tax
   collector ... If delivered during the period from January 1 to May 7, inclusive, the notice shall
   be accompanied by a completed business property statement ..."
   All three steps are required (the list is a conjunction). -/
def timingAndDeliveryComplies (c : Case) : Bool :=
  atLeast12 c.recordedBusinessDaysBefore && atLeast12 c.publishedBusinessDaysBefore &&
  atLeast12 c.mailedToTaxCollectorBusinessDaysBefore &&
  (!inJanToMay7 c.taxCollectorDeliveryDate || c.accompaniedByBusinessPropertyStatement)

/- Tests -/
def contentC : Case :=
  { statesBulkSaleAboutToBeMade := true, statesPartiesAndAddresses := true, statesAssets := true,
    statesPlaceAndDate := true, statesWhether6106_2Applies := true }

def timingC : Case :=
  { recordedBusinessDaysBefore := some 12, publishedBusinessDaysBefore := some 12,
    mailedToTaxCollectorBusinessDaysBefore := some 12,
    taxCollectorDeliveryDate := { year := 2017, month := 6, day := 1 } }

#guard contentComplies contentC = true
#guard contentComplies {} = false
#guard contentComplies { contentC with statesAssets := false } = false
#guard contentComplies { contentC with subjectTo6106_2 := true } = false
#guard contentComplies { contentC with subjectTo6106_2 := true, states6106_2fMatters := true } = true
#guard contentComplies { contentC with statesWhether6106_2Applies := false } = false
#guard timingAndDeliveryComplies timingC = true
#guard timingAndDeliveryComplies { timingC with recordedBusinessDaysBefore := some 11 } = false
#guard timingAndDeliveryComplies { timingC with publishedBusinessDaysBefore := some 11 } = false
#guard timingAndDeliveryComplies { timingC with mailedToTaxCollectorBusinessDaysBefore := some 11 } = false
#guard timingAndDeliveryComplies { timingC with recordedBusinessDaysBefore := some 13 } = true
#guard timingAndDeliveryComplies { timingC with publishedBusinessDaysBefore := none } = false
#guard timingAndDeliveryComplies { timingC with taxCollectorDeliveryDate := { month := 5, day := 7 } } = false
#guard timingAndDeliveryComplies { timingC with taxCollectorDeliveryDate := { month := 5, day := 7 }, accompaniedByBusinessPropertyStatement := true } = true
#guard timingAndDeliveryComplies { timingC with taxCollectorDeliveryDate := { month := 5, day := 8 } } = true
#guard timingAndDeliveryComplies { timingC with taxCollectorDeliveryDate := { month := 1, day := 1 } } = false
#guard timingAndDeliveryComplies { timingC with taxCollectorDeliveryDate := { month := 12, day := 31 } } = true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- content complete, not subject to 6106.2 (P01 P02 P03 P04 P05 P06): all items stated
#guard (contentComplies {statesBulkSaleAboutToBeMade := true, statesPartiesAndAddresses := true, statesAssets := true, statesPlaceAndDate := true, statesWhether6106_2Applies := true} == true)

-- subject to 6106.2 without (f) matters (P06): must state (f) matters if subject
#guard (contentComplies {statesBulkSaleAboutToBeMade := true, statesPartiesAndAddresses := true, statesAssets := true, statesPlaceAndDate := true, statesWhether6106_2Applies := true, subjectTo6106_2 := true} == false)

-- subject to 6106.2 with (f) matters (P06): complete
#guard (contentComplies {statesBulkSaleAboutToBeMade := true, statesPartiesAndAddresses := true, statesAssets := true, statesPlaceAndDate := true, statesWhether6106_2Applies := true, subjectTo6106_2 := true, states6106_2fMatters := true} == true)

-- missing assets (P04): assets required
#guard (contentComplies {statesBulkSaleAboutToBeMade := true, statesPartiesAndAddresses := true, statesAssets := false, statesPlaceAndDate := true, statesWhether6106_2Applies := true} == false)

-- missing whether 6106.2 applies (P06): must state whether or not
#guard (contentComplies {statesBulkSaleAboutToBeMade := true, statesPartiesAndAddresses := true, statesAssets := true, statesPlaceAndDate := true, statesWhether6106_2Applies := false} == false)

-- missing bulk sale statement (P02): required
#guard (contentComplies {statesPartiesAndAddresses := true, statesAssets := true, statesPlaceAndDate := true, statesWhether6106_2Applies := true} == false)

-- all at exactly 12 days, June delivery (P07 P08 P09 P11 P12): at least 12; outside Jan 1-May 7
#guard (timingAndDeliveryComplies {recordedBusinessDaysBefore := some 12, publishedBusinessDaysBefore := some 12, mailedToTaxCollectorBusinessDaysBefore := some 12, taxCollectorDeliveryDate := {year := 2020, month := 6, day := 1}} == true)

-- recorded 11 days (P07 P08): under 12
#guard (timingAndDeliveryComplies {recordedBusinessDaysBefore := some 11, publishedBusinessDaysBefore := some 12, mailedToTaxCollectorBusinessDaysBefore := some 12, taxCollectorDeliveryDate := {year := 2020, month := 6, day := 1}} == false)

-- published 11 days (P07 P09): under 12
#guard (timingAndDeliveryComplies {recordedBusinessDaysBefore := some 13, publishedBusinessDaysBefore := some 11, mailedToTaxCollectorBusinessDaysBefore := some 13, taxCollectorDeliveryDate := {year := 2020, month := 6, day := 1}} == false)

-- mailed 11 days (P07 P11): under 12
#guard (timingAndDeliveryComplies {recordedBusinessDaysBefore := some 13, publishedBusinessDaysBefore := some 13, mailedToTaxCollectorBusinessDaysBefore := some 11, taxCollectorDeliveryDate := {year := 2020, month := 6, day := 1}} == false)

-- all 13 days (P07): over 12
#guard (timingAndDeliveryComplies {recordedBusinessDaysBefore := some 13, publishedBusinessDaysBefore := some 13, mailedToTaxCollectorBusinessDaysBefore := some 13, taxCollectorDeliveryDate := {year := 2020, month := 6, day := 1}} == true)

-- not published (P09): publication required
#guard (timingAndDeliveryComplies {recordedBusinessDaysBefore := some 20, publishedBusinessDaysBefore := none, mailedToTaxCollectorBusinessDaysBefore := some 20, taxCollectorDeliveryDate := {year := 2020, month := 6, day := 1}} == false)

-- May 7 without statement (P12): May 7 inclusive needs statement
#guard (timingAndDeliveryComplies {recordedBusinessDaysBefore := some 20, publishedBusinessDaysBefore := some 20, mailedToTaxCollectorBusinessDaysBefore := some 20, taxCollectorDeliveryDate := {year := 2020, month := 5, day := 7}} == false)

-- May 8 without statement (P12): outside period
#guard (timingAndDeliveryComplies {recordedBusinessDaysBefore := some 20, publishedBusinessDaysBefore := some 20, mailedToTaxCollectorBusinessDaysBefore := some 20, taxCollectorDeliveryDate := {year := 2020, month := 5, day := 8}} == true)

-- May 6 without statement (P12): inside period
#guard (timingAndDeliveryComplies {recordedBusinessDaysBefore := some 20, publishedBusinessDaysBefore := some 20, mailedToTaxCollectorBusinessDaysBefore := some 20, taxCollectorDeliveryDate := {year := 2020, month := 5, day := 6}} == false)

-- January 1 without statement (P12): Jan 1 inclusive
#guard (timingAndDeliveryComplies {recordedBusinessDaysBefore := some 20, publishedBusinessDaysBefore := some 20, mailedToTaxCollectorBusinessDaysBefore := some 20, taxCollectorDeliveryDate := {year := 2021, month := 1, day := 1}} == false)

-- December 31 without statement (P12): outside period
#guard (timingAndDeliveryComplies {recordedBusinessDaysBefore := some 20, publishedBusinessDaysBefore := some 20, mailedToTaxCollectorBusinessDaysBefore := some 20, taxCollectorDeliveryDate := {year := 2020, month := 12, day := 31}} == true)

-- March with statement (P12): statement provided
#guard (timingAndDeliveryComplies {recordedBusinessDaysBefore := some 12, publishedBusinessDaysBefore := some 12, mailedToTaxCollectorBusinessDaysBefore := some 12, taxCollectorDeliveryDate := {year := 2020, month := 3, day := 15}, accompaniedByBusinessPropertyStatement := true} == true)

-- March with statement but recorded 11 (P08 P12): recording late
#guard (timingAndDeliveryComplies {recordedBusinessDaysBefore := some 11, publishedBusinessDaysBefore := some 12, mailedToTaxCollectorBusinessDaysBefore := some 12, taxCollectorDeliveryDate := {year := 2020, month := 3, day := 15}, accompaniedByBusinessPropertyStatement := true} == false)

end CaliforniaLaw.COM.S6105
