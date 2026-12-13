/-!
# Labor Code § 1309.5

Status: **passed**

## The law

Stats. 1989, Ch. 806, Sec. 5 (SB 1511, 1989-90 session). In force from 1990-01-01.

**P01** (a) Every person who, with knowledge that a person is a minor under 18 years of age, or who, while in possession of these facts that he or she should reasonably know that the person is a minor under 18 years of age, knowingly sells or distributes for resale films, photographs, slides, or magazines which depict a minor under 18 years of age engaged in sexual conduct as defined in Section 311.4 of the Penal Code, shall determine the names and addresses of persons from whom this material is obtained, and shall keep a record of these names and addresses.

**P02** These records shall be kept for a period of three years after the material is obtained, and shall be kept confidential except that they shall be available to law enforcement officers as described in Section 830.1 and subdivision (h) of Section 830.3 of the Penal Code upon request.

**P03** (b) Every retailer who knows or reasonably should know that films, photographs, slides, or magazines depict a minor under the age of 18 years engaged in sexual conduct as defined in Section 311.4 of the Penal Code, shall keep a record of the names and addresses of persons from whom this material is acquired.

**P04** These records shall be kept for a period of three years after the material is acquired, and shall be kept confidential except that they shall be available to law enforcement officers as described in Section 830.1 and subdivision (h) of Section 830.3 of the Penal Code upon request.

**P05** (c) The failure to keep and maintain the records described in subdivisions (a) and (b) for a period of three years after the obtaining or acquisition of this material is a misdemeanor.

**P06** Disclosure of these records by law enforcement officers, except in the performance of their duties, is a misdemeanor.
-/

/-!
## Choices made where the text is open

- "Kept for three years" is read as kept through the third anniversary of the obtained date (kept through exactly that date is enough). For an obtained date of 29 February the third anniversary does not exist; my date comparison then treats the record as kept long enough only if it is kept past 28 February.
- Under (a) I required the person to sell or distribute for resale and to know or reasonably be expected to know the depicted person is a minor. Under (b) I required a retailer with the same knowledge standard. A retailer who also sells is covered by either.
- Whether keeping the record confidential (P02, P04) is a duty for anyone other than law enforcement is not modelled.
- Does a record that was never made but is not yet three years old count as a "failure to keep" now, or only once three years have passed? I treated it as failure immediately.
- Record kept through the day before the third anniversary (obtained 2020-03-15, kept through 2023-03-14): whether "a period of three years after the material is obtained" counts the obtaining day (period ends 2023-03-14) or starts the next day (ends 2023-03-15).
-/

/-!
## Points a checker marked as unclear or missing

- for material obtained on Feb 29, the 'third anniversary' is computed as Feb 29 of a non-leap year. Keeping through Feb 28 then counts as a failure. Whether three years end on Feb 28 or Mar 1 is genuinely ambiguous.
-/

namespace CaliforniaLaw.LAB.S1309_5

/-- A calendar date. -/
structure Date where
  /-- Year. -/
  year : Nat := 2000
  /-- Month 1-12. -/
  month : Nat := 1
  /-- Day 1-31. -/
  day : Nat := 1
  deriving DecidableEq, Repr

/-- Facts about a seller, distributor or retailer of material depicting minors. -/
structure Case where
  /-- P01: person knowingly sells or distributes for resale the material. -/
  sellsOrDistributesForResale : Bool := false
  /-- P03: person is a retailer. -/
  isRetailer : Bool := false
  /-- P01/P03: the films, photographs, slides or magazines depict a minor under 18 engaged in sexual conduct as defined in Penal Code 311.4. -/
  depictsMinorSexualConduct : Bool := false
  /-- P01: person has knowledge that the person depicted is a minor under 18. -/
  knowsMinor : Bool := false
  /-- P01/P03: person knows, or, in possession of the facts, reasonably should know, that a minor is depicted. -/
  shouldReasonablyKnowMinor : Bool := false
  /-- P02/P04: date the material was obtained or acquired. -/
  obtainedDate : Date := {}
  /-- P01/P03: a record of the names and addresses of persons from whom the material was obtained was ever made. -/
  recordMade : Bool := false
  /-- P05: the last date through which the record was kept; none if still kept. -/
  recordKeptThroughDate : Option Date := none
  /-- P06: a law enforcement officer disclosed these records. -/
  officerDisclosedRecords : Bool := false
  /-- P06: the disclosure was in the performance of the officer's duties. -/
  disclosureInDuties : Bool := false
  deriving DecidableEq, Repr

/-- True if the person must determine and keep a record of names and addresses of suppliers, under (a) or (b) (P01, P03), to be kept three years. Does NOT cover disclosure. -/
-- "(a) Every person who, with knowledge that a person is a minor under 18 years of age, or who, while in
-- possession of these facts that he or she should reasonably know ..., knowingly sells or distributes for
-- resale films, photographs, slides, or magazines which depict a minor ... engaged in sexual conduct ...
-- shall determine the names and addresses of persons from whom this material is obtained, and shall keep a
-- record"
-- "(b) Every retailer who knows or reasonably should know that [the material depicts a minor] ... shall keep
-- a record of the names and addresses of persons from whom this material is acquired."
def mustKeepRecord (c : Case) : Bool :=
  c.depictsMinorSexualConduct && (c.knowsMinor || c.shouldReasonablyKnowMinor) &&
  (c.sellsOrDistributesForResale || c.isRetailer)

/-- Helper: strict date order. -/
def dateLt (a b : Date) : Bool :=
  decide (a.year < b.year) ||
  (decide (a.year = b.year) &&
    (decide (a.month < b.month) || (decide (a.month = b.month) && decide (a.day < b.day))))

/-- True if the person committed the misdemeanor in P05 by failing to keep required records for three years after obtaining/acquisition. -/
-- "These records shall be kept for a period of three years after the material is obtained ... The failure
-- to keep and maintain the records ... for a period of three years after the obtaining or acquisition of this
-- material is a misdemeanor."
-- Failure = no record made, or the record was kept only through a date before the third anniversary of the
-- obtained date (keeping through exactly the third anniversary is enough).
def recordFailureMisdemeanor (c : Case) : Bool :=
  mustKeepRecord c &&
  (!c.recordMade ||
    (match c.recordKeptThroughDate with
     | some d => dateLt d { c.obtainedDate with year := c.obtainedDate.year + 3 }
     | none => false))

/-- True if a law enforcement officer committed the misdemeanor of P06 by disclosing records outside the performance of duties. -/
-- "Disclosure of these records by law enforcement officers, except in the performance of their duties, is a
-- misdemeanor."
def officerDisclosureMisdemeanor (c : Case) : Bool :=
  c.officerDisclosedRecords && !c.disclosureInDuties

def base : Case :=
  { sellsOrDistributesForResale := true, depictsMinorSexualConduct := true, knowsMinor := true,
    obtainedDate := { year := 2022, month := 6, day := 15 }, recordMade := true }

#guard mustKeepRecord base
#guard mustKeepRecord { base with knowsMinor := false, shouldReasonablyKnowMinor := true }
#guard !mustKeepRecord { base with knowsMinor := false }
#guard !mustKeepRecord { base with depictsMinorSexualConduct := false }
#guard mustKeepRecord { base with sellsOrDistributesForResale := false, isRetailer := true }
#guard !mustKeepRecord { base with sellsOrDistributesForResale := false }
#guard !recordFailureMisdemeanor base
#guard recordFailureMisdemeanor { base with recordMade := false }
#guard !recordFailureMisdemeanor { base with recordKeptThroughDate := some { year := 2025, month := 6, day := 15 } }
#guard recordFailureMisdemeanor { base with recordKeptThroughDate := some { year := 2025, month := 6, day := 14 } }
#guard !recordFailureMisdemeanor { base with recordKeptThroughDate := some { year := 2025, month := 6, day := 16 } }
#guard recordFailureMisdemeanor { base with recordKeptThroughDate := some { year := 2024, month := 12, day := 31 } }
#guard !recordFailureMisdemeanor { base with recordMade := false, depictsMinorSexualConduct := false }
#guard officerDisclosureMisdemeanor { officerDisclosedRecords := true }
#guard !officerDisclosureMisdemeanor { officerDisclosedRecords := true, disclosureInDuties := true }
#guard !officerDisclosureMisdemeanor { disclosureInDuties := false }

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- distributor knowing minor (P01): (a) with knowledge
#guard (mustKeepRecord { sellsOrDistributesForResale := true, depictsMinorSexualConduct := true, knowsMinor := true } == true)

-- distributor should reasonably know (P01): (a) should reasonably know
#guard (mustKeepRecord { sellsOrDistributesForResale := true, depictsMinorSexualConduct := true, shouldReasonablyKnowMinor := true } == true)

-- distributor no knowledge (P01): knowledge element missing
#guard (mustKeepRecord { sellsOrDistributesForResale := true, depictsMinorSexualConduct := true } == false)

-- retailer knows (P03): (b) retailer knows
#guard (mustKeepRecord { isRetailer := true, depictsMinorSexualConduct := true, knowsMinor := true } == true)

-- retailer reasonably should know (P03): (b) reasonably should know
#guard (mustKeepRecord { isRetailer := true, depictsMinorSexualConduct := true, shouldReasonablyKnowMinor := true } == true)

-- retailer no knowledge (P03): knowledge element missing
#guard (mustKeepRecord { isRetailer := true, depictsMinorSexualConduct := true } == false)

-- no depiction (P01 P03): material must depict minor sexual conduct
#guard (mustKeepRecord { sellsOrDistributesForResale := true, isRetailer := true, depictsMinorSexualConduct := false, knowsMinor := true } == false)

-- neither seller nor retailer (P01 P03): not a covered person
#guard (mustKeepRecord { depictsMinorSexualConduct := true, knowsMinor := true } == false)

-- misdemeanor: no record made (P05): failure to keep required records
#guard (recordFailureMisdemeanor { isRetailer := true, depictsMinorSexualConduct := true, knowsMinor := true, recordMade := false } == true)

-- no misdemeanor: record made and still kept (P05): record still kept
#guard (recordFailureMisdemeanor { isRetailer := true, depictsMinorSexualConduct := true, knowsMinor := true, recordMade := true, recordKeptThroughDate := none } == false)

-- kept through exactly three years (P04 P05): kept through the third anniversary
#guard (recordFailureMisdemeanor { isRetailer := true, depictsMinorSexualConduct := true, knowsMinor := true, obtainedDate := { year := 2020, month := 3, day := 15 }, recordMade := true, recordKeptThroughDate := some ({ year := 2023, month := 3, day := 15 } : Date) } == false)

-- kept through one day past three years (P02 P05): more than three years
#guard (recordFailureMisdemeanor { sellsOrDistributesForResale := true, depictsMinorSexualConduct := true, knowsMinor := true, obtainedDate := { year := 2020, month := 3, day := 15 }, recordMade := true, recordKeptThroughDate := some ({ year := 2023, month := 3, day := 16 } : Date) } == false)

-- kept two days short of three years (P02 P05): discarded before three years
#guard (recordFailureMisdemeanor { sellsOrDistributesForResale := true, depictsMinorSexualConduct := true, knowsMinor := true, obtainedDate := { year := 2020, month := 3, day := 15 }, recordMade := true, recordKeptThroughDate := some ({ year := 2023, month := 3, day := 13 } : Date) } == true)

-- kept only one year (P04 P05): far short of three years
#guard (recordFailureMisdemeanor { isRetailer := true, depictsMinorSexualConduct := true, shouldReasonablyKnowMinor := true, obtainedDate := { year := 2020, month := 3, day := 15 }, recordMade := true, recordKeptThroughDate := some ({ year := 2021, month := 3, day := 15 } : Date) } == true)

-- kept five years (P04 P05): over three years
#guard (recordFailureMisdemeanor { isRetailer := true, depictsMinorSexualConduct := true, knowsMinor := true, obtainedDate := { year := 2020, month := 3, day := 15 }, recordMade := true, recordKeptThroughDate := some ({ year := 2025, month := 1, day := 1 } : Date) } == false)

-- no duty, no record (P05): no record required without knowledge
#guard (recordFailureMisdemeanor { isRetailer := true, depictsMinorSexualConduct := true, recordMade := false } == false)

-- no duty, not covered person (P05): neither seller nor retailer
#guard (recordFailureMisdemeanor { depictsMinorSexualConduct := true, knowsMinor := true, recordMade := false } == false)

-- officer discloses outside duties (P06): disclosure except in performance of duties
#guard (officerDisclosureMisdemeanor { officerDisclosedRecords := true, disclosureInDuties := false } == true)

-- officer discloses in duties (P06): within duties
#guard (officerDisclosureMisdemeanor { officerDisclosedRecords := true, disclosureInDuties := true } == false)

-- no disclosure (P06): no disclosure
#guard (officerDisclosureMisdemeanor {} == false)

end CaliforniaLaw.LAB.S1309_5
