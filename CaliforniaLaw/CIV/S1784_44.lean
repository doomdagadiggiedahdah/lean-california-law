/-!
# Civil Code § 1784.44

Status: **passed**

## The law

Stats. 2025, Ch. 354, Sec. 1 (SB 766, 2025-26 session). In force from 2026-10-01.

**P01** (a) A dealer subject to this title shall create and retain, for a period of two years from the date the record is created, all records necessary to demonstrate compliance with this title, including the following records:

**P02** (1) Records demonstrating that communications and advertisements of a vehicle’s total price meet the requirements of subdivision (a) of Section 1784.41.

**P03** For purposes of this paragraph, “advertisement” includes internet-based listings that display a vehicle’s total price, features, or financing terms disseminated by the dealer.

**P04** This paragraph shall not require retention of records generated solely by interactive tools that allow consumers to adjust variables
such as downpayment, credit tier, interest rate, or loan term to receive personalized financing estimates, provided the tools do not alter or misrepresent the vehicle’s total price as advertised.

**P05** (2) Copies of all purchase orders, financing and lease documents with the dealer signed by the consumer, whether or not final approval or assignment of the contract is received from a financing or lease transaction, and all written communications relating to sales, financing, or leasing between the dealer and any car buyer or lessee who signs a purchase order or financing or lease contract with the dealer.

**P06** (3) Records demonstrating that add-ons in a consumer’s contract meet the requirements of Section 1784.42, including copies of all service contracts, GAP agreements, proof of timely
payment for add-ons, and calculations of loan-to-value ratios in contracts including GAP agreements.

**P07** (4) Copies of all cancellation requests, proof of refunds of downpayments or other consideration provided in the purchase of a vehicle, and proof of return of trade-in vehicles.

**P08** (5) Copies of all written complaints sent by car buyers or lessees to the dealer relating to sales, financing, leasing, or cancellation requests under Section 1784.43, written inquiries related to add-ons, and written inquiries and responses about vehicles referenced in Section 1784.41.

**P09** For the purposes of this paragraph, “complaints” does not include responses to customer surveys or reviews, or testimonials posted on the internet.

**P10** (b) A
dealer subject to this part may keep the records required by subdivision (a) in any legible form, and in the same manner, format, or place as they already keep records in the ordinary course of business.

**P11** Failure to keep all records required under subdivision

**P12** (a) is a violation of this title.

**P13** (c) This section does not limit the requirements imposed by Section 2984.5.
-/

/-!
## Choices made where the text is open

- "Retain for a period of two years from the date the record is created": read as kept through the second anniversary of the creation date (inclusive). 29 February creation maps to 28 February.
- P04's interactive-tool exclusion is applied only to advertisement records, and P09's survey/review exclusion only to complaint/inquiry records, since each says "this paragraph".
- P04 "provided the tools do not alter or misrepresent" is read as: excluded only if the tool did not misrepresent the price.
- The title is in force from 2026-10-01. The header has no field for records created before that date, so every record in the Case is treated as covered. Header may be missing a fact (record created before the law took effect).
- P03 (internet listings count as advertisements) is left to whoever sets the record Kind.
- Whether a dealer that simply never created a record counted under "failure to keep" is read yes (via neverCreated), because P01 requires creating as well as retaining.
- Interaction with Section 2984.5 (P13) is not modelled.
- A record kept until exactly the two-year anniversary of its creation date (or the day before): whether "for a period of two years from the date the record is created" is satisfied.
- A record generated solely by an interactive financing tool but of a kind other than an advertisement record: P04 only relieves "this paragraph" (paragraph (1)), so whether it may still be required under P01's general "all records necessary" is unclear.
- A record created before the section's operative date (2026-10-01): whether the retention duty applies.
-/

/-!
## Points a checker marked as unclear or missing

- The code counts a record as kept for two years only if it is kept through the second anniversary of creation, with that day included. A record discarded the day before the anniversary is counted as missing. Both readings of 'two years from the date' are plausible.
- The section header says it is in force from 2026-10-01, but the code has no operative-date check. A required record created and discarded before that date is still counted as missing. The text of the section itself sets no operative date, so this was not treated as a counterexample.
- Whether a record is 'necessary to demonstrate compliance' (otherNecessaryForCompliance / notRequired) is left entirely to the caller.
-/

namespace CaliforniaLaw.CIV.S1784_44

/-- A calendar date. -/
structure Date where
  /-- Year. -/
  year : Nat := 0
  /-- Month, 1-12. -/
  month : Nat := 1
  /-- Day of month. -/
  day : Nat := 1
  deriving DecidableEq, Repr

/-- Kind of record (P01-P08). -/
inductive Kind where
  /-- Record showing a total-price communication or advertisement meets Section 1784.41(a), including internet listings (P02, P03). -/
  | advertisement
  /-- Purchase order, financing or lease document signed by the consumer, or written communications with a buyer/lessee who signed (P05). -/
  | transactionDocument
  /-- Record showing add-ons meet Section 1784.42 (P06). -/
  | addOnRecord
  /-- Cancellation request, proof of refund, or proof of trade-in return (P07). -/
  | cancellationRecord
  /-- Written complaint or inquiry listed in P08. -/
  | complaintOrInquiry
  /-- Any other record that is necessary to demonstrate compliance with this title, though not listed in P02-P08 (P01 "including"). -/
  | otherNecessaryForCompliance
  /-- A record not necessary to demonstrate compliance with this title; never required. -/
  | notRequired
  deriving DecidableEq, Repr

/-- One record the dealer created. -/
structure Record where
  /-- Kind of record. -/
  kind : Kind := Kind.notRequired
  /-- Date the record was created; the two-year retention runs from it (P01). -/
  createdOn : Date := {}
  /-- Last date through which the dealer kept the record in legible form (P10: any legible form; an illegible copy does not count as kept). none means the dealer still keeps it legibly today. If never kept or never legible, use the creation date. -/
  keptLegiblyUntil : Option Date := none
  /-- Record generated solely by an interactive consumer tool for personalized financing estimates (P04). -/
  solelyFromInteractiveTool : Bool := false
  /-- That tool altered or misrepresented the advertised total price (P04). -/
  toolMisrepresentsPrice : Bool := false
  /-- The "complaint" is only a customer survey response, review, or testimonial posted online (P09). -/
  isSurveyReviewOrTestimonial : Bool := false
  deriving DecidableEq, Repr

/-- Facts about a dealer's records (CIV 1784.44). -/
structure Case where
  /-- The dealer is subject to this title (P01). If false, no duty applies and the count is 0. -/
  dealerSubjectToTitle : Bool := true
  /-- The dealer's records that were created. -/
  records : List Record := []
  /-- One entry per required record the dealer never created at all (P01 duty to create, P06 e.g. a missing loan-to-value calculation). Use the kind of the record that should exist; kinds notRequired are ignored. -/
  neverCreated : List Kind := []
  deriving DecidableEq, Repr

/-- a is on or before b (helper). -/
def dateLe (a b : Date) : Bool :=
  decide (a.year < b.year ∨ (a.year = b.year ∧ (a.month < b.month ∨ (a.month = b.month ∧ a.day ≤ b.day))))

/-- Date two years after d; 29 February becomes 28 February if the later year is not a leap year (helper). -/
def addTwoYears (d : Date) : Date :=
  let y := d.year + 2
  let leap := (y % 4 == 0 && y % 100 != 0) || y % 400 == 0
  { year := y, month := d.month,  day := if d.month == 2 && d.day == 29 && !leap then 28 else d.day }

-- P01-P09: which created records count as "required".
-- P04: "This paragraph shall not require retention of records generated solely by interactive tools
-- ... provided the tools do not alter or misrepresent the vehicle's total price as advertised."
-- P09: "'complaints' does not include responses to customer surveys or reviews, or testimonials
-- posted on the internet."
-- The P04 exclusion is applied only to advertisement records and the P09 exclusion only to
-- complaint/inquiry records, since each is limited to "this paragraph".
/-- A created record that the dealer must keep (helper). -/
def requiredRec (r : Record) : Bool :=
  r.kind != Kind.notRequired
  && !(r.kind == Kind.advertisement && r.solelyFromInteractiveTool && !r.toolMisrepresentsPrice)
  && !(r.kind == Kind.complaintOrInquiry && r.isSurveyReviewOrTestimonial)

-- P01: "create and retain, for a period of two years from the date the record is created"
-- P10: "may keep the records ... in any legible form"
-- Read: kept for the full period if still kept (none) or kept through the second anniversary of creation.
/-- The record was kept legibly for the whole two years (helper). -/
def keptFull (r : Record) : Bool :=
  match r.keptLegiblyUntil with
  | none => true
  | some d => dateLe (addTwoYears r.createdOn) d

/-- Number of required records (kind other than notRequired, not excluded by P04 or P09) that the dealer failed to create, or failed to keep legibly for the full two years from creation (P01-P12). 0 if the dealer is not subject to the title. Any nonzero count is a violation. Does NOT cover Section 2984.5. -/
-- P01: "A dealer subject to this title shall create and retain ... all records necessary to demonstrate compliance"
-- P11-P12: "Failure to keep all records required under subdivision (a) is a violation of this title."
def missingRequiredRecords (c : Case) : Nat :=
  if c.dealerSubjectToTitle then
    (c.records.filter (fun r => requiredRec r && !keptFull r)).length
      + (c.neverCreated.filter (fun k => k != Kind.notRequired)).length
  else 0

#guard missingRequiredRecords {} = 0
#guard missingRequiredRecords { dealerSubjectToTitle := false,neverCreated := [Kind.addOnRecord] } = 0
#guard missingRequiredRecords { neverCreated := [Kind.addOnRecord, Kind.notRequired] } = 1
-- kept exactly two years: fine; one day short: missing
#guard missingRequiredRecords { records := [{ kind := Kind.transactionDocument,createdOn := { year := 2026, month := 10, day := 5 },keptLegiblyUntil := some { year := 2028, month := 10, day := 5 } }] } = 0
#guard missingRequiredRecords { records := [{ kind := Kind.transactionDocument,createdOn := { year := 2026, month := 10, day := 5 },keptLegiblyUntil := some { year := 2028, month := 10, day := 4 } }] } = 1
-- still kept today
#guard missingRequiredRecords { records := [{ kind := Kind.cancellationRecord,createdOn := { year := 2026, month := 10, day := 5 } }] } = 0
-- notRequired kind never counts
#guard missingRequiredRecords { records := [{ kind := Kind.notRequired,createdOn := { year := 2026, month := 10, day := 5 },keptLegiblyUntil := some { year := 2026, month := 10, day := 5 } }] } = 0
-- interactive tool exclusion, and its exception when the price is misrepresented
#guard missingRequiredRecords { records := [{ kind := Kind.advertisement,createdOn := { year := 2026, month := 10, day := 5 },keptLegiblyUntil := some { year := 2026, month := 10, day := 5 },solelyFromInteractiveTool := true }] } = 0
#guard missingRequiredRecords { records := [{ kind := Kind.advertisement,createdOn := { year := 2026, month := 10, day := 5 },keptLegiblyUntil := some { year := 2026, month := 10, day := 5 },solelyFromInteractiveTool := true, toolMisrepresentsPrice := true }] } = 1
-- survey/review exclusion
#guard missingRequiredRecords { records := [{ kind := Kind.complaintOrInquiry,createdOn := { year := 2026, month := 10, day := 5 },keptLegiblyUntil := some { year := 2026, month := 10, day := 5 },isSurveyReviewOrTestimonial := true }] } = 0
#guard missingRequiredRecords { records := [{ kind := Kind.complaintOrInquiry,createdOn := { year := 2026, month := 10, day := 5 },keptLegiblyUntil := some { year := 2026, month := 10, day := 5 } }] } = 1
-- 29 February creation: two years later is 28 February
#guard addTwoYears { year := 2028, month := 2, day := 29 } = { year := 2030, month := 2, day := 28 }

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- no records, nothing missing (P01): nothing required was missed
#guard (missingRequiredRecords {} == 0)

-- dealer not subject to title (P01): duty only on a dealer subject to this title
#guard (missingRequiredRecords { dealerSubjectToTitle := false, neverCreated := [Kind.advertisement, Kind.addOnRecord] } == 0)

-- add-on record never created (P01 P06): duty to create add-on records
#guard (missingRequiredRecords { neverCreated := [Kind.addOnRecord] } == 1)

-- never-created not-required kind ignored (P01): only records necessary to demonstrate compliance are required
#guard (missingRequiredRecords { neverCreated := [Kind.notRequired] } == 0)

-- two never-created required records (P01 P07): all records necessary to demonstrate compliance, including cancellation records
#guard (missingRequiredRecords { neverCreated := [Kind.otherNecessaryForCompliance, Kind.cancellationRecord] } == 2)

-- transaction document still kept (P01 P05): still kept, so retention satisfied
#guard (missingRequiredRecords { records := [{ kind := Kind.transactionDocument, createdOn := ⟨2027, 1, 10⟩, keptLegiblyUntil := none }] } == 0)

-- transaction document kept only one year (P01 P05): must be retained two years from creation
#guard (missingRequiredRecords { records := [{ kind := Kind.transactionDocument, createdOn := ⟨2027, 1, 10⟩, keptLegiblyUntil := some ⟨2028, 1, 10⟩ }] } == 1)

-- transaction document kept 2.5 years (P01): kept more than two years
#guard (missingRequiredRecords { records := [{ kind := Kind.transactionDocument, createdOn := ⟨2027, 1, 10⟩, keptLegiblyUntil := some ⟨2029, 6, 1⟩ }] } == 0)

-- kept until 1 year 11 months (P01): short of the two-year period
#guard (missingRequiredRecords { records := [{ kind := Kind.complaintOrInquiry, createdOn := ⟨2027, 1, 10⟩, keptLegiblyUntil := some ⟨2028, 12, 10⟩ }] } == 1)

-- cancellation record never kept legibly (P01 P07 P10): must keep records in legible form for two years
#guard (missingRequiredRecords { records := [{ kind := Kind.cancellationRecord, createdOn := ⟨2027, 3, 1⟩, keptLegiblyUntil := some ⟨2027, 3, 1⟩ }] } == 1)

-- not-required record discarded (P01): not necessary to demonstrate compliance
#guard (missingRequiredRecords { records := [{ kind := Kind.notRequired, createdOn := ⟨2027, 3, 1⟩, keptLegiblyUntil := some ⟨2027, 3, 1⟩ }] } == 0)

-- interactive tool output discarded (P02 P04): P04: no retention required for interactive tool records that do not misrepresent price
#guard (missingRequiredRecords { records := [{ kind := Kind.advertisement, createdOn := ⟨2027, 3, 1⟩, keptLegiblyUntil := some ⟨2027, 3, 2⟩, solelyFromInteractiveTool := true, toolMisrepresentsPrice := false }] } == 0)

-- interactive tool that misrepresents price, discarded (P02 P04): P04 proviso fails, so the advertisement record must be kept
#guard (missingRequiredRecords { records := [{ kind := Kind.advertisement, createdOn := ⟨2027, 3, 1⟩, keptLegiblyUntil := some ⟨2027, 3, 2⟩, solelyFromInteractiveTool := true, toolMisrepresentsPrice := true }] } == 1)

-- internet listing discarded (P02 P03): internet listing is an advertisement and must be kept two years
#guard (missingRequiredRecords { records := [{ kind := Kind.advertisement, createdOn := ⟨2027, 3, 1⟩, keptLegiblyUntil := some ⟨2027, 9, 1⟩ }] } == 1)

-- online review discarded (P08 P09): complaints do not include surveys, reviews, testimonials
#guard (missingRequiredRecords { records := [{ kind := Kind.complaintOrInquiry, createdOn := ⟨2027, 3, 1⟩, keptLegiblyUntil := some ⟨2027, 3, 2⟩, isSurveyReviewOrTestimonial := true }] } == 0)

-- written complaint discarded (P08): written complaints must be kept
#guard (missingRequiredRecords { records := [{ kind := Kind.complaintOrInquiry, createdOn := ⟨2027, 3, 1⟩, keptLegiblyUntil := some ⟨2027, 3, 2⟩, isSurveyReviewOrTestimonial := false }] } == 1)

-- mixed: one kept, one discarded, one never created (P01 P05 P06 P07): one discarded early plus one never created
#guard (missingRequiredRecords { records := [{ kind := Kind.transactionDocument, createdOn := ⟨2027, 1, 10⟩, keptLegiblyUntil := none }, { kind := Kind.addOnRecord, createdOn := ⟨2027, 1, 10⟩, keptLegiblyUntil := some ⟨2027, 6, 1⟩ }], neverCreated := [Kind.cancellationRecord] } == 2)

-- not subject, records discarded (P01): no duty for a dealer not subject to the title
#guard (missingRequiredRecords { dealerSubjectToTitle := false, records := [{ kind := Kind.addOnRecord, createdOn := ⟨2027, 1, 10⟩, keptLegiblyUntil := some ⟨2027, 2, 1⟩ }] } == 0)

end CaliforniaLaw.CIV.S1784_44
