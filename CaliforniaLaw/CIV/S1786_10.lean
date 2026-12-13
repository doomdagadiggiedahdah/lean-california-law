/-!
# Civil Code § 1786.10

Status: **passed**

## The law

Stats. 2006, Ch. 538, Sec. 45 (SB 1852, 2005-06 session). In force from 2007-01-01.

**P01** (a) Every investigative consumer reporting agency shall, upon request and proper identification of any consumer, allow the consumer to visually inspect all files maintained regarding the consumer at the time of the request.

**P02** (b) (1) All items of information shall be available for inspection, except that the sources of information, other than public records and records from databases available for sale, acquired solely for use in preparing an
investigative consumer report and actually used for no other purpose need not be disclosed.

**P03** However, if an action is brought under this title, those sources shall be available to the consumer under appropriate discovery procedures in the court in which the action is brought.

**P04** (2) This title shall not be interpreted to mean that investigative consumer reporting agencies are required to divulge to consumers the sources of investigative consumer reports, except in appropriate discovery procedures as outlined in this title.

**P05** (c) The investigative consumer reporting agency shall also identify the recipients of any investigative consumer report on the consumer that the investigative consumer reporting agency has furnished for either of the following purposes:

**P06** (1) For employment or insurance purposes within the three-year
period preceding the request.

**P07** (2) For any other purpose within the three-year period preceding the request.

**P08** (d) The identification of a recipient under subdivision (c) shall include the name of the recipient or, if applicable, the trade name (written in full) under which the recipient conducts business and, upon request of the consumer, the address and telephone number of the recipient.

**P09** (e) The investigative consumer reporting agency shall also disclose the dates, original payees, and amounts of any checks or charges upon which is based any adverse characterization of the consumer, included in the file at the time of the disclosure.
-/

/-!
## Choices made where the text is open

- Is a report furnished exactly three years before the request date inside the "three-year period preceding the request"? I included it.
- The (b)(1) exception: do "acquired solely for use in preparing an investigative consumer report" and "actually used for no other purpose" both have to hold, and does "other than public records and sale databases" qualify the sources? I required all of them.
- Does the check-details duty in (e) require the request and identification of (a)? I assumed yes.
- Does the "same purpose" split in (c)(1) and (c)(2) matter? Both use three years, so I ignored purpose.
- Does the (b)(1) discovery access (value 2) depend on any other condition than an action being brought? I assumed not.
- Report furnished exactly three years before the request date (same month and day): whether that day is inside the "three-year period preceding the request" is not stated.
- Exempt source with an action brought but no inspection request/identification: whether discovery availability (2) depends on the P01 request is unclear.
- Check-detail disclosure (P09) without a request or proper identification: not addressed.
- Report furnished after the request date: not addressed.
-/

/-!
## Points a checker marked as unclear or missing

- a report furnished on exactly the same calendar date three years before the request is counted as within the period. This is a fair boundary choice.
- withinThreeYears uses Nat subtraction on the year and does not check that dates are valid (for example a Feb 29 request gives a cutoff of Feb 29 in a non-leap year). For valid dates the ordering still works.
-/

namespace CaliforniaLaw.CIV.S1786_10

/-- A calendar date. -/
structure Date where
  /-- Year. -/
  year : Nat := 0
  /-- Month, 1 to 12. -/
  month : Nat := 1
  /-- Day of month. -/
  day : Nat := 1
  deriving DecidableEq, Repr

/-- Facts about one consumer's request to an investigative consumer reporting agency, concerning one item in the file, one report furnished, and one check. -/
structure Case where
  /-- The consumer requested to inspect the file (P01). -/
  requestMade : Bool := true
  /-- The consumer gave proper identification (P01). -/
  properIdentification : Bool := true
  /-- Date of the consumer's request (P06-P07). -/
  requestDate : Date := {}
  /-- The item of information is a source of information (P02). -/
  itemIsSource : Bool := false
  /-- The source is a public record (P02). -/
  sourceIsPublicRecord : Bool := false
  /-- The source is a record from a database available for sale (P02). -/
  sourceIsSaleDatabase : Bool := false
  /-- The source was acquired solely for use in preparing an investigative consumer report (P02). -/
  acquiredSolelyForReport : Bool := false
  /-- The source was actually used for no other purpose (P02). -/
  usedForNoOtherPurpose : Bool := false
  /-- An action is brought under this title (the Investigative Consumer Reporting Agencies Act) (P03). -/
  actionBroughtUnderTitle : Bool := false
  /-- The agency furnished an investigative consumer report on the consumer to a recipient (P05). -/
  reportFurnished : Bool := false
  /-- Date the report was furnished (P06-P07). -/
  furnishedDate : Date := {}
  /-- The consumer asked for the recipient's address and telephone number (P08). -/
  consumerRequestedRecipientContact : Bool := false
  /-- The item is a check or charge upon which an adverse characterization of the consumer is based, included in the file at the time of disclosure (P09). -/
  itemIsCheckBasisForAdverseCharacterization : Bool := false
  deriving DecidableEq, Repr

/-- Helper: a valid request with proper identification. -/
def validRequest (c : Case) : Bool :=
  c.requestMade && c.properIdentification

/-- Helper: a date as a comparable number (year, month, day). -/
def dateKey (d : Date) : Nat :=
  d.year * 10000 + d.month * 100 + d.day

/-- Helper: the furnishing date is within the three-year period preceding the request
(on or after the same date three years earlier, and not after the request date). -/
def withinThreeYears (c : Case) : Bool :=
  let cutoff := dateKey { year := c.requestDate.year - 3, month := c.requestDate.month, day := c.requestDate.day }
  decide (cutoff ≤ dateKey c.furnishedDate) && decide (dateKey c.furnishedDate ≤ dateKey c.requestDate)

/-- Whether the item must be shown to the consumer for inspection: 0 = need not be disclosed now (including no valid request or identification); 1 = must be available for inspection on request; 2 = a source that need not be disclosed on inspection but is available through discovery in the court action (P02-P04). Does not cover recipients or checks. -/
-- "(a) Every investigative consumer reporting agency shall, upon request and proper
-- identification of any consumer, allow the consumer to visually inspect all files maintained
-- regarding the consumer at the time of the request."
-- "(b)(1) All items of information shall be available for inspection, except that the sources
-- of information, other than public records and records from databases available for sale,
-- acquired solely for use in preparing an investigative consumer report and actually used for
-- no other purpose need not be disclosed. However, if an action is brought under this title,
-- those sources shall be available to the consumer under appropriate discovery procedures
-- in the court in which the action is brought."
-- (2) "This title shall not be interpreted to mean that investigative consumer reporting
-- agencies are required to divulge to consumers the sources of investigative consumer
-- reports, except in appropriate discovery procedures as outlined in this title."
def itemDisclosure (c : Case) : Nat :=
  if !validRequest c then 0
  else if c.itemIsSource && !c.sourceIsPublicRecord && !c.sourceIsSaleDatabase &&
      c.acquiredSolelyForReport && c.usedForNoOtherPurpose then
    (if c.actionBroughtUnderTitle then 2 else 0)
  else 1

/-- What the agency must say about the recipient of the report: 0 = nothing (no valid request, no report, or the report was furnished more than three years before the request date); 1 = recipient's name (or full trade name); 2 = name plus address and telephone number (consumer requested them) (P05-P08). -/
-- "(c) The investigative consumer reporting agency shall also identify the recipients of any
-- investigative consumer report on the consumer that the investigative consumer reporting
-- agency has furnished for either of the following purposes: (1) For employment or insurance
-- purposes within the three-year period preceding the request. (2) For any other purpose
-- within the three-year period preceding the request."
-- "(d) The identification of a recipient under subdivision (c) shall include the name of the
-- recipient or, if applicable, the trade name (written in full) under which the recipient
-- conducts business and, upon request of the consumer, the address and telephone number of
-- the recipient."
-- Both purposes have the same three-year period, so purpose does not matter. A report
-- furnished exactly three years before the request date counts as within the period.
def recipientDisclosure (c : Case) : Nat :=
  if validRequest c && c.reportFurnished && withinThreeYears c then
    (if c.consumerRequestedRecipientContact then 2 else 1)
  else 0

/-- 1 if the agency must disclose the date, original payee and amount of this check or charge (P09); else 0. -/
-- "(e) The investigative consumer reporting agency shall also disclose the dates, original
-- payees, and amounts of any checks or charges upon which is based any adverse
-- characterization of the consumer, included in the file at the time of the disclosure."
def mustDiscloseCheckDetails (c : Case) : Nat :=
  if validRequest c && c.itemIsCheckBasisForAdverseCharacterization then 1 else 0

#guard itemDisclosure {} == 1
#guard itemDisclosure { requestMade := false } == 0
#guard itemDisclosure { properIdentification := false } == 0
#guard itemDisclosure { itemIsSource := true, acquiredSolelyForReport := true, usedForNoOtherPurpose := true } == 0
#guard itemDisclosure { itemIsSource := true, acquiredSolelyForReport := true, usedForNoOtherPurpose := true, actionBroughtUnderTitle := true } == 2
#guard itemDisclosure { itemIsSource := true, sourceIsPublicRecord := true, acquiredSolelyForReport := true, usedForNoOtherPurpose := true } == 1
#guard itemDisclosure { itemIsSource := true, sourceIsSaleDatabase := true, acquiredSolelyForReport := true, usedForNoOtherPurpose := true } == 1
#guard itemDisclosure { itemIsSource := true, acquiredSolelyForReport := true, usedForNoOtherPurpose := false } == 1
#guard recipientDisclosure { reportFurnished := true, requestDate := { year := 2024, month := 6, day := 15 }, furnishedDate := { year := 2022, month := 1, day := 1 } } == 1
#guard recipientDisclosure { reportFurnished := true, requestDate := { year := 2024, month := 6, day := 15 }, furnishedDate := { year := 2021, month := 6, day := 15 } } == 1
#guard recipientDisclosure { reportFurnished := true, requestDate := { year := 2024, month := 6, day := 15 }, furnishedDate := { year := 2021, month := 6, day := 14 } } == 0
#guard recipientDisclosure { reportFurnished := true, consumerRequestedRecipientContact := true, requestDate := { year := 2024, month := 6, day := 15 }, furnishedDate := { year := 2023, month := 6, day := 15 } } == 2
#guard recipientDisclosure { reportFurnished := false, requestDate := { year := 2024, month := 6, day := 15 }, furnishedDate := { year := 2023, month := 6, day := 15 } } == 0
#guard recipientDisclosure { reportFurnished := true, requestMade := false, requestDate := { year := 2024, month := 6, day := 15 }, furnishedDate := { year := 2023, month := 6, day := 15 } } == 0
#guard mustDiscloseCheckDetails { itemIsCheckBasisForAdverseCharacterization := true } == 1
#guard mustDiscloseCheckDetails {} == 0
#guard mustDiscloseCheckDetails { itemIsCheckBasisForAdverseCharacterization := true, requestMade := false } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- ordinary item (P01 P02): all items available for inspection
#guard (itemDisclosure {} == 1)

-- no request (P01): only upon request
#guard (itemDisclosure {requestMade := false} == 0)

-- no identification (P01): proper identification required
#guard (itemDisclosure {properIdentification := false} == 0)

-- exempt source, no action (P02): source need not be disclosed
#guard (itemDisclosure {itemIsSource := true, acquiredSolelyForReport := true, usedForNoOtherPurpose := true} == 0)

-- exempt source, action brought (P02 P03): available through discovery
#guard (itemDisclosure {itemIsSource := true, acquiredSolelyForReport := true, usedForNoOtherPurpose := true, actionBroughtUnderTitle := true} == 2)

-- public record source (P02): public records are not withheld
#guard (itemDisclosure {itemIsSource := true, sourceIsPublicRecord := true, acquiredSolelyForReport := true, usedForNoOtherPurpose := true} == 1)

-- sale database source (P02): databases for sale are not withheld
#guard (itemDisclosure {itemIsSource := true, sourceIsSaleDatabase := true, acquiredSolelyForReport := true, usedForNoOtherPurpose := true} == 1)

-- source used for other purposes (P02): exemption requires no other use
#guard (itemDisclosure {itemIsSource := true, acquiredSolelyForReport := true, usedForNoOtherPurpose := false} == 1)

-- source not acquired solely (P02): exemption requires sole acquisition
#guard (itemDisclosure {itemIsSource := true, acquiredSolelyForReport := false, usedForNoOtherPurpose := true} == 1)

-- recipient within 3 years (P05 P06 P07 P08): name of recipient
#guard (recipientDisclosure {requestDate := {year := 2023, month := 3, day := 15}, reportFurnished := true, furnishedDate := {year := 2022, month := 1, day := 10}} == 1)

-- recipient with contact request (P08): address and phone on request
#guard (recipientDisclosure {requestDate := {year := 2023, month := 3, day := 15}, reportFurnished := true, furnishedDate := {year := 2022, month := 1, day := 10}, consumerRequestedRecipientContact := true} == 2)

-- report from 2019 (P06 P07): older than three years
#guard (recipientDisclosure {requestDate := {year := 2023, month := 3, day := 15}, reportFurnished := true, furnishedDate := {year := 2019, month := 1, day := 1}} == 0)

-- one day inside three years (P06 P07): within three-year period
#guard (recipientDisclosure {requestDate := {year := 2023, month := 3, day := 15}, reportFurnished := true, furnishedDate := {year := 2020, month := 3, day := 16}} == 1)

-- one day outside three years (P06 P07): outside three-year period
#guard (recipientDisclosure {requestDate := {year := 2023, month := 3, day := 15}, reportFurnished := true, furnishedDate := {year := 2020, month := 3, day := 14}} == 0)

-- no report furnished (P05): no recipient
#guard (recipientDisclosure {requestDate := {year := 2023, month := 3, day := 15}, reportFurnished := false, consumerRequestedRecipientContact := true} == 0)

-- no identification, recent report (P01 P05): no valid request
#guard (recipientDisclosure {properIdentification := false, requestDate := {year := 2023, month := 3, day := 15}, reportFurnished := true, furnishedDate := {year := 2022, month := 1, day := 10}} == 0)

-- old report with contact request (P06 P08): outside three years
#guard (recipientDisclosure {requestDate := {year := 2023, month := 3, day := 15}, reportFurnished := true, furnishedDate := {year := 2019, month := 6, day := 1}, consumerRequestedRecipientContact := true} == 0)

-- check basis for adverse (P09): must disclose date, payee, amount
#guard (mustDiscloseCheckDetails {itemIsCheckBasisForAdverseCharacterization := true} == 1)

-- not a check basis (P09): not covered
#guard (mustDiscloseCheckDetails {itemIsCheckBasisForAdverseCharacterization := false} == 0)

end CaliforniaLaw.CIV.S1786_10
