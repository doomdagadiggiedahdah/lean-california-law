/-!
# Business and Professions Code § 17501

Status: **passed**

## The law

Stats. 1941, Ch. 63. In force from between 1941-01-01 and 1943-01-01 (exact day not in files).

**P01** For the purpose of this article the worth or value of any thing advertised is the prevailing market price, wholesale if the offer is at wholesale, retail if the offer is at retail, at the time of publication of such advertisement in the locality wherein the advertisement is published.

**P02** No price shall be advertised as a former price of any advertised thing, unless the alleged former price was the prevailing market price as above defined within three months next immediately preceding the publication of the advertisement or unless the date when the alleged former price did prevail is clearly, exactly and conspicuously stated in the
advertisement.
-/

/-!
## Choices made where the text is open

- "Within three months next immediately preceding" is read as: from the same day of the month three months earlier up to the publication date, with the boundary day counting as within. Month-end cases (e.g. publication on 31 May) are not clamped, so Feb 28 would be outside. Please confirm.
- The "prevailing market price" and "locality" are given as facts through lastDatePrevailing; the rule does not decide them.
- The header says 1/0 but the signature returns Bool; we return true for permitted.
- Last prevailing exactly three calendar months before publication (e.g. 2024-01-15 for publication 2024-04-15): whether "within three months" includes that day.
- Last prevailing on the publication date itself: whether that is "preceding the publication".
- Three months back from a day missing in the earlier month (e.g. publication 2024-05-31): how to count.
- Date stated in the ad when the price never actually prevailed (lastDatePrevailing none).
-/

/-!
## Points a checker marked as unclear or missing

- threeMonthsBefore does not clamp short months. For publication on 2001-05-31 the cutoff is the nonexistent 2001-02-31, so a price last prevailing on 2001-02-28 is excluded. With end-of-month clamping, Feb 28 would be the boundary day and would count. The section does not say how months are counted.
- Wholesale versus retail level and locality (P01) are not checked by the code. They are delegated to whoever fills in `lastDatePrevailing`. `offerLevel` is never used.
- 'Clearly, exactly and conspicuously' is one flag. A date that is stated but not conspicuous cannot be told apart, except by setting the flag to false.
-/

namespace CaliforniaLaw.BPC.S17501

/-- A calendar date. -/
structure Date where
  /-- Year. -/
  year : Nat := 2000
  /-- Month, 1 to 12. -/
  month : Nat := 1
  /-- Day of month, 1 to 31. -/
  day : Nat := 1
  deriving DecidableEq, Repr

/-- Level of the advertised offer (P01). -/
inductive OfferLevel where
  | wholesale
  | retail
  deriving DecidableEq, Repr

/-- Facts about one advertisement that states a former price. -/
structure Case where
  /-- P02: the advertisement presents a price as a former price of an advertised thing. -/
  advertisesFormerPrice : Bool := true
  /-- P01: whether the offer is at wholesale or at retail. -/
  offerLevel : OfferLevel := OfferLevel.retail
  /-- Date the advertisement was published (P01, P02). -/
  publicationDate : Date := {}
  /-- P01, P02: the most recent date on or before publication on which the alleged former price was the prevailing market price (wholesale price if the offer is wholesale, retail price if retail) in the locality where the advertisement is published. `none` if it never was. -/
  lastDatePrevailing : Option Date := none
  /-- P02: the advertisement clearly, exactly and conspicuously states the date when the alleged former price did prevail. -/
  prevailingDateStatedInAd : Bool := false
  deriving DecidableEq, Repr

/-- Helper: sortable number for a date. -/
def dateKey (d : Date) : Nat := d.year * 10000 + d.month * 100 + d.day

/-- Helper: the same day of the month, three calendar months earlier (no clamping of short months). -/
def threeMonthsBefore (d : Date) : Date :=
  if d.month > 3 then { d with month := d.month - 3 }
  else { year := d.year - 1, month := d.month + 9, day := d.day }

/-- Whether the former price prevailed within three months before publication; the boundary day itself counts as within. -/
def prevailedWithinThreeMonths (c : Case) : Bool :=
  match c.lastDatePrevailing with
  | none => false
  | some d =>
    decide (dateKey d ≥ dateKey (threeMonthsBefore c.publicationDate))
      && decide (dateKey d ≤ dateKey c.publicationDate)

/-- Whether the former-price advertisement is permitted under P02: true if no former price is advertised, or the alleged former price was the prevailing market price at some time within the three calendar months immediately before publication, or the ad clearly, exactly and conspicuously states the date it prevailed. 1 = permitted, 0 = not. Does NOT cover truth of the stated date, other advertising rules, or penalties. -/
/- "No price shall be advertised as a former price of any advertised thing, unless the alleged former price was the prevailing market price as above defined within three months next immediately preceding the publication of the advertisement or unless the date when the alleged former price did prevail is clearly, exactly and conspicuously stated in the advertisement."
   The wholesale/retail level is already reflected in lastDatePrevailing. -/
def formerPriceAllowed (c : Case) : Bool :=
  !c.advertisesFormerPrice || prevailedWithinThreeMonths c || c.prevailingDateStatedInAd

#guard formerPriceAllowed { advertisesFormerPrice := false } == true
#guard formerPriceAllowed { publicationDate := { year := 2000, month := 6, day := 15 }, lastDatePrevailing := some { year := 2000, month := 3, day := 15 } } == true
#guard formerPriceAllowed { publicationDate := { year := 2000, month := 6, day := 15 }, lastDatePrevailing := some { year := 2000, month := 3, day := 14 } } == false
#guard formerPriceAllowed { publicationDate := { year := 2000, month := 6, day := 15 }, lastDatePrevailing := some { year := 2000, month := 3, day := 16 } } == true
#guard formerPriceAllowed { publicationDate := { year := 2000, month := 6, day := 15 }, lastDatePrevailing := some { year := 2000, month := 6, day := 15 } } == true
#guard formerPriceAllowed { publicationDate := { year := 2000, month := 2, day := 10 }, lastDatePrevailing := some { year := 1999, month := 11, day := 10 } } == true
#guard formerPriceAllowed { publicationDate := { year := 2000, month := 2, day := 10 }, lastDatePrevailing := some { year := 1999, month := 11, day := 9 } } == false
#guard formerPriceAllowed { publicationDate := { year := 2000, month := 6, day := 15 }, lastDatePrevailing := some { year := 1999, month := 1, day := 1 }, prevailingDateStatedInAd := true } == true
#guard formerPriceAllowed { publicationDate := { year := 2000, month := 6, day := 15 } } == false
#guard formerPriceAllowed { publicationDate := { year := 2000, month := 6, day := 15 }, prevailingDateStatedInAd := true } == true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- no former price advertised (P02): rule only covers former prices
#guard (formerPriceAllowed {advertisesFormerPrice := false} == true)

-- prevailed the day before publication (P02): within three months preceding
#guard (formerPriceAllowed {publicationDate := {year := 2024, month := 4, day := 15}, lastDatePrevailing := some {year := 2024, month := 4, day := 14}} == true)

-- prevailed three months less a day before (P02): inside three months
#guard (formerPriceAllowed {publicationDate := {year := 2024, month := 4, day := 15}, lastDatePrevailing := some {year := 2024, month := 1, day := 16}} == true)

-- prevailed three months and a day before (P02): outside three months, no date stated
#guard (formerPriceAllowed {publicationDate := {year := 2024, month := 4, day := 15}, lastDatePrevailing := some {year := 2024, month := 1, day := 14}} == false)

-- prevailed two months before (P02): inside three months
#guard (formerPriceAllowed {publicationDate := {year := 2024, month := 4, day := 15}, lastDatePrevailing := some {year := 2024, month := 2, day := 15}} == true)

-- long ago, no date stated (P02): outside three months, no date stated
#guard (formerPriceAllowed {publicationDate := {year := 2024, month := 4, day := 15}, lastDatePrevailing := some {year := 2023, month := 6, day := 1}} == false)

-- long ago, date stated (P02): date clearly stated
#guard (formerPriceAllowed {publicationDate := {year := 2024, month := 4, day := 15}, lastDatePrevailing := some {year := 2023, month := 6, day := 1}, prevailingDateStatedInAd := true} == true)

-- never prevailed, not stated (P02): never the prevailing price, no date stated
#guard (formerPriceAllowed {publicationDate := {year := 2024, month := 4, day := 15}, lastDatePrevailing := (none : Option Date)} == false)

-- recent and stated (P02): both grounds
#guard (formerPriceAllowed {publicationDate := {year := 2024, month := 4, day := 15}, lastDatePrevailing := some {year := 2024, month := 3, day := 1}, prevailingDateStatedInAd := true} == true)

-- wholesale, recent (P01 P02): prevailing wholesale price within three months
#guard (formerPriceAllowed {offerLevel := OfferLevel.wholesale, publicationDate := {year := 2024, month := 4, day := 15}, lastDatePrevailing := some {year := 2024, month := 3, day := 1}} == true)

-- wholesale, old (P01 P02): outside three months, no date stated
#guard (formerPriceAllowed {offerLevel := OfferLevel.wholesale, publicationDate := {year := 2024, month := 4, day := 15}, lastDatePrevailing := some {year := 2023, month := 12, day := 1}} == false)

-- across year end, inside (P02): three months back is 2023-11-10; 11-11 is inside
#guard (formerPriceAllowed {publicationDate := {year := 2024, month := 2, day := 10}, lastDatePrevailing := some {year := 2023, month := 11, day := 11}} == true)

-- across year end, outside (P02): before 2023-11-10, outside
#guard (formerPriceAllowed {publicationDate := {year := 2024, month := 2, day := 10}, lastDatePrevailing := some {year := 2023, month := 11, day := 9}} == false)

-- across year end, a year out (P02): a year earlier, outside
#guard (formerPriceAllowed {publicationDate := {year := 2024, month := 2, day := 10}, lastDatePrevailing := some {year := 2023, month := 2, day := 10}} == false)

-- no former price, never prevailed (P02): rule only covers former prices
#guard (formerPriceAllowed {advertisesFormerPrice := false, lastDatePrevailing := (none : Option Date)} == true)

end CaliforniaLaw.BPC.S17501
