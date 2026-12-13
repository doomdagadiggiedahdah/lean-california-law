/-!
# Business and Professions Code § 17550.19

Status: **passed**

## The law

Stats. 2011, Ch. 15, Sec. 28 (AB 109, 2011-12 session). In force from 2011-10-01.

**P01** In addition to any civil penalties provided in this division, violation of this article is punishable as follows:

**P02** (a) As a misdemeanor by a fine of not more than ten thousand dollars ($10,000), by imprisonment in a county jail for not more than one year, or by both that fine and imprisonment for each violation.

**P03** (b) In addition, any violation of Section 17550.14 or subdivision (b) or (c) of Section 17550.15 where money or real or personal property received or obtained by a seller of travel for transportation or travel services from any and all persons aggregates two thousand three hundred fifty dollars ($2,350) or more in any consecutive 12-month period, or the payment or
payments by or on behalf of any one passenger exceeds in the aggregate nine hundred fifty dollars ($950) in any 12-month period, is punishable either as a misdemeanor or as a felony by imprisonment pursuant to subdivision (h) of Section 1170 of the Penal Code for 16 months, or two or three years, by a fine of not more than twenty-five thousand dollars ($25,000), or by both that fine and imprisonment for each violation.

**P04** (c) In addition, any intentional use for any purpose of a false seller of travel registration number, with intent to defraud, by an unregistered seller of travel is punishable as a misdemeanor or felony as provided in this section.

**P05** (d) Any violation of Section 17550.15 shall be a misdemeanor and shall be punished as provided in this section.

**P06** Every act in violation of Section 17550.15 may be prosecuted as a separate and distinct violation and consecutive sentences
may be imposed for each violation.

**P07** (e) Sellers of travel shall also comply with Sections 17537, 17537.1, and 17537.2 of the Business and Professions Code and all other applicable laws.

**P08** This section shall not be construed to preclude the applicability of any other provision of the criminal law of this state that applies or may apply to any transaction.
-/

/-!
## Choices made where the text is open

- P05 says any violation of 17550.15 "shall be a misdemeanor", but P03 makes violations of 17550.15(b) and (c) punishable as misdemeanor or felony. I let (b) and (c) be felony-eligible when the P03 thresholds are met, and all other 17550.15 violations misdemeanor only. Is that right?
- P04 says "punishable as a misdemeanor or felony as provided in this section". I used the $25,000 felony fine cap with no dollar threshold for the false registration number offense. Should the P03 thresholds also apply?
- P03 "or the payment or payments ... exceeds" was read as an alternative to the $2,350 test (either one triggers). Confirm.
- The two 12-month dollar totals are treated as already measured over the right 12-month window; the header has no field for that window.
- P04 false registration number: the section says it is punishable "as provided in this section" without saying whether the fine cap is the $10,000 of (a) or the $25,000 of (b); left out of maxFineCents tests.
-/

/-!
## Points a checker marked as unclear or missing

- P04 says 'as provided in this section' without naming a fine; the code applies the $25,000 cap from P03. Applying $10,000 from P02 would also be a fair reading.
- P05 makes any 17550.15 violation a misdemeanor; the code reads this as not removing the P03 felony option for (b)/(c) above the threshold. That is a fair reading of 'In addition' in P03.
- Jail terms (1 year under P02; 16 months, 2 or 3 years under P03), the P06 separate-violation and consecutive-sentence rule, and the P04 elements (intent, unregistered status) are not separate facts. The P04 elements are folded into the enum value.
-/

namespace CaliforniaLaw.BPC.S17550_19

/-- Which provision was violated (P02-P06). -/
inductive ViolationKind where
  /-- A violation of this article other than the ones below. -/
  | otherArticle
  /-- A violation of Section 17550.14 (P03). -/
  | sec17550_14
  /-- A violation of subdivision (b) of Section 17550.15 (P03, P05). -/
  | sec17550_15b
  /-- A violation of subdivision (c) of Section 17550.15 (P03, P05). -/
  | sec17550_15c
  /-- A violation of any other part of Section 17550.15 (P05). -/
  | sec17550_15other
  /-- Intentional use of a false seller of travel registration number with intent to defraud, by an unregistered seller (P04). -/
  | falseRegistrationNumber
  deriving DecidableEq, Repr

/-- Facts about one violation by a seller of travel (BPC 17550.19). -/
structure Case where
  /-- P02-P05: which kind of violation. -/
  kind : ViolationKind := ViolationKind.otherArticle
  /-- P03: total money or property received by the seller of travel from all persons in any consecutive 12-month period, in cents. -/
  receivedAllPersons12MonthCents : Nat := 0
  /-- P03: aggregate payments by or on behalf of any one passenger in a 12-month period, in cents. -/
  onePassenger12MonthCents : Nat := 0
  deriving DecidableEq, Repr

/- P03: "aggregates two thousand three hundred fifty dollars ($2,350) or more in any
   consecutive 12-month period, or the payment or payments by or on behalf of any one
   passenger exceeds in the aggregate nine hundred fifty dollars ($950) in any 12-month period".
   Plain reading: the two tests are alternatives; first is "or more" (>= 235000 cents),
   second is "exceeds" (> 95000 cents). -/
def meetsThreshold (c : Case) : Bool :=
  decide (235000 ≤ c.receivedAllPersons12MonthCents) || decide (95000 < c.onePassenger12MonthCents)

/- P03: "any violation of Section 17550.14 or subdivision (b) or (c) of Section 17550.15 where ...
   is punishable either as a misdemeanor or as a felony".
   P04: "any intentional use for any purpose of a false seller of travel registration number,
   with intent to defraud, by an unregistered seller of travel is punishable as a misdemeanor or felony".
   P05: "Any violation of Section 17550.15 shall be a misdemeanor" - read as not removing the P03
   felony option for (b) and (c) (flagged in the open points above). -/
def isFelonyEligible (c : Case) : Bool :=
  match c.kind with
  | ViolationKind.falseRegistrationNumber => true
  | ViolationKind.sec17550_14 => meetsThreshold c
  | ViolationKind.sec17550_15b => meetsThreshold c
  | ViolationKind.sec17550_15c => meetsThreshold c
  | ViolationKind.sec17550_15other => false
  | ViolationKind.otherArticle => false

/- P02: "As a misdemeanor by a fine of not more than ten thousand dollars ($10,000)".
   P03: "by a fine of not more than twenty-five thousand dollars ($25,000)".
   P04 says "as provided in this section"; read as the $25,000 felony-level fine (flagged). -/
/-- Highest fine in cents that may be imposed for this one violation (P02-P05): $10,000 for a plain misdemeanor; $25,000 when the felony-eligible thresholds of P03 are met or the P04 false-number offense applies. Does not cover jail terms, civil penalties, or the number of separate violations. -/
def maxFineCents (c : Case) : Nat :=
  if isFelonyEligible c then 2500000 else 1000000

/- P03/P04: "punishable either as a misdemeanor or as a felony". -/
/-- 1 if the violation may be punished as a felony (wobbler) under P03 or P04, 0 if only as a misdemeanor. Does not cover sentence length. -/
def felonyEligible (c : Case) : Nat :=
  if isFelonyEligible c then 1 else 0

#guard maxFineCents ({} : Case) = 1000000
#guard maxFineCents { kind := ViolationKind.sec17550_14, receivedAllPersons12MonthCents := 235000 } = 2500000
#guard maxFineCents { kind := ViolationKind.sec17550_14, receivedAllPersons12MonthCents := 234999 } = 1000000
#guard maxFineCents { kind := ViolationKind.sec17550_15b, onePassenger12MonthCents := 95000 } = 1000000
#guard maxFineCents { kind := ViolationKind.sec17550_15b, onePassenger12MonthCents := 95001 } = 2500000
#guard felonyEligible { kind := ViolationKind.sec17550_15c, onePassenger12MonthCents := 95001 } = 1
#guard felonyEligible { kind := ViolationKind.sec17550_15other, receivedAllPersons12MonthCents := 999999999 } = 0
#guard felonyEligible { kind := ViolationKind.otherArticle, receivedAllPersons12MonthCents := 999999999 } = 0
#guard felonyEligible { kind := ViolationKind.falseRegistrationNumber } = 1
#guard maxFineCents { kind := ViolationKind.falseRegistrationNumber } = 2500000

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- plain article violation (P01 P02): misdemeanor fine up to $10,000
#guard (maxFineCents { kind := ViolationKind.otherArticle } == 1000000)

-- plain article violation not felony (P02): only misdemeanor under (a)
#guard (felonyEligible { kind := ViolationKind.otherArticle } == 0)

-- other article violation with large sums (P02 P03): P03 covers only 17550.14 and 17550.15(b)/(c)
#guard (maxFineCents { kind := ViolationKind.otherArticle, receivedAllPersons12MonthCents := 500000, onePassenger12MonthCents := 200000 } == 1000000 && felonyEligible { kind := ViolationKind.otherArticle, receivedAllPersons12MonthCents := 500000, onePassenger12MonthCents := 200000 } == 0)

-- 17550.14 at exactly $2,350 (P03): $2,350 or more triggers P03
#guard (maxFineCents { kind := ViolationKind.sec17550_14, receivedAllPersons12MonthCents := 235000 } == 2500000 && felonyEligible { kind := ViolationKind.sec17550_14, receivedAllPersons12MonthCents := 235000 } == 1)

-- 17550.14 one cent under $2,350 (P02 P03): below threshold, no passenger excess
#guard (maxFineCents { kind := ViolationKind.sec17550_14, receivedAllPersons12MonthCents := 234999 } == 1000000 && felonyEligible { kind := ViolationKind.sec17550_14, receivedAllPersons12MonthCents := 234999 } == 0)

-- 15(b) one cent over $2,350 (P03): over threshold
#guard (maxFineCents { kind := ViolationKind.sec17550_15b, receivedAllPersons12MonthCents := 235001 } == 2500000)

-- 15(c) passenger exactly $950 (P03 P05): must exceed $950
#guard (maxFineCents { kind := ViolationKind.sec17550_15c, onePassenger12MonthCents := 95000 } == 1000000 && felonyEligible { kind := ViolationKind.sec17550_15c, onePassenger12MonthCents := 95000 } == 0)

-- 15(c) passenger $950.01 (P03): exceeds $950
#guard (maxFineCents { kind := ViolationKind.sec17550_15c, onePassenger12MonthCents := 95001 } == 2500000 && felonyEligible { kind := ViolationKind.sec17550_15c, onePassenger12MonthCents := 95001 } == 1)

-- 15(b) passenger $949.99 (P03): under passenger threshold
#guard (felonyEligible { kind := ViolationKind.sec17550_15b, onePassenger12MonthCents := 94999 } == 0)

-- 15(b) both just under (P03): neither threshold met
#guard (maxFineCents { kind := ViolationKind.sec17550_15b, receivedAllPersons12MonthCents := 234999, onePassenger12MonthCents := 95000 } == 1000000)

-- 17550.14 both met (P03): either suffices
#guard (maxFineCents { kind := ViolationKind.sec17550_14, receivedAllPersons12MonthCents := 300000, onePassenger12MonthCents := 100000 } == 2500000 && felonyEligible { kind := ViolationKind.sec17550_14, receivedAllPersons12MonthCents := 300000, onePassenger12MonthCents := 100000 } == 1)

-- 17550.14 only passenger over (P03): passenger alone exceeds $950
#guard (felonyEligible { kind := ViolationKind.sec17550_14, receivedAllPersons12MonthCents := 100000, onePassenger12MonthCents := 95100 } == 1)

-- other 17550.15 violation with large sums (P03 P05): P03 lists only (b) and (c) of 17550.15; P05 makes the rest a misdemeanor
#guard (maxFineCents { kind := ViolationKind.sec17550_15other, receivedAllPersons12MonthCents := 300000, onePassenger12MonthCents := 100000 } == 1000000 && felonyEligible { kind := ViolationKind.sec17550_15other, receivedAllPersons12MonthCents := 300000, onePassenger12MonthCents := 100000 } == 0)

-- false registration number (P04): misdemeanor or felony
#guard (felonyEligible { kind := ViolationKind.falseRegistrationNumber } == 1)

-- 15(c) default zero sums (P05): misdemeanor
#guard (maxFineCents { kind := ViolationKind.sec17550_15c } == 1000000)

end CaliforniaLaw.BPC.S17550_19
