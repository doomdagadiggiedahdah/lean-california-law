/-!
# Code of Civil Procedure § 425.30

Status: **passed**

## The law

Stats. 2023, Ch. 688, Sec. 2 (AB 1414, 2023-24 session). In force from 2024-01-01.

**P01** (a) In an action for collection of consumer debt, common counts may not be used.

**P02** For purposes of this section, a “common count” includes, but is not limited to, a claim for recovery of any of the following:

**P03** (1) An open book account for money due.

**P04** (2) An account stated in writing by and between plaintiff and defendant in which it was agreed that defendant was indebted to plaintiff.

**P05** (3) Money had and received by defendant for the use and benefit of plaintiff.

**P06** (4) Work, labor, services,
and materials rendered at the special instance and request of defendant and for which defendant promised to pay plaintiff.

**P07** (5) Goods, wares, and merchandise sold and delivered to defendant and for which defendant promised to pay plaintiff.

**P08** (6) Money lent by plaintiff to defendant at defendant’s request.

**P09** (7) Money paid out, laid out, and expended to or for defendant at defendant’s special instance and request.

**P10** (b) For purposes of this section, “consumer debt” means any obligation or alleged obligation, incurred on or after
July 1, 2024, of a consumer to pay money arising out of a transaction in which the money, property, insurance, or services that are the subject of the transaction are primarily for personal, family, or household purposes and where the obligation to pay appears on the face of a note or in a written contract.

**P11** (c) In an action under this section for the collection of consumer debt brought by a debt buyer, as defined in Section 1788.50 of the Civil Code, the debt
buyer shall also comply with Section 1788.58 of the Civil Code and the remaining provisions of Title 1.6C.5 (commencing with Section 1788.50) of Part 4 of Division 3 of the Civil Code.
-/

/-!
## Choices made where the text is open

- "Incurred on or after July 1, 2024": for an open book account or running account, is the date the first charge, each charge, or the last? The rule just uses the single incurredDate given.
- Does the ban apply to a count pleaded alongside a valid non-common count? The rule counts every common-count kind in the complaint as barred and leaves other counts alone.
- Whether a debt buyer's compliance with Civil Code 1788.58 and Title 1.6C.5 is met is not modelled; the rule only says when it must comply.
- Whether the same common-count kind pleaded twice in the list counts once or twice toward barredCountNumber.
-/

/-!
## Points a checker marked as unclear or missing

- Whether a given unlisted claim is a common count is supplied as a fact (otherCommonCount vs notCommonCount); the section gives no test for unlisted claims.
-/

namespace CaliforniaLaw.CCP.S425_30

/-- A calendar date. -/
structure Date where
  /-- Year. -/
  year : Nat := 2024
  /-- Month 1-12. -/
  month : Nat := 1
  /-- Day of month. -/
  day : Nat := 1
  deriving DecidableEq, Repr

/-- Kind of a cause of action (count) in the complaint (P02-P09). -/
inductive CountKind where
  /-- Open book account for money due (P03). -/
  | openBookAccount
  /-- Account stated in writing between plaintiff and defendant agreeing defendant is indebted (P04). -/
  | accountStated
  /-- Money had and received by defendant for plaintiff's use and benefit (P05). -/
  | moneyHadAndReceived
  /-- Work, labor, services and materials rendered at defendant's request, defendant promised to pay (P06). -/
  | workLaborServices
  /-- Goods, wares, and merchandise sold and delivered, defendant promised to pay (P07). -/
  | goodsSold
  /-- Money lent by plaintiff at defendant's request (P08). -/
  | moneyLent
  /-- Money paid out for defendant at defendant's special request (P09). -/
  | moneyPaidOut
  /-- Some other claim that is a common count though not listed ("includes, but is not limited to", P02). -/
  | otherCommonCount
  /-- Any claim that is not a common count (e.g. breach of written contract). -/
  | notCommonCount
  deriving DecidableEq, Repr

/-- Facts about one civil action by a plaintiff against a defendant. -/
structure Case where
  /-- The action is for collection of an obligation or alleged obligation (P01, P10). -/
  collectionAction : Bool := false
  /-- The debtor is a consumer (P10). -/
  debtorIsConsumer : Bool := false
  /-- Date the obligation was incurred (P10: must be on or after 2024-07-01). -/
  incurredDate : Date := {}
  /-- The money, property, insurance, or services in the transaction were primarily for personal, family, or household purposes (P10). -/
  primarilyPersonalFamilyHousehold : Bool := false
  /-- The obligation to pay appears on the face of a note or in a written contract (P10). -/
  obligationAppearsInWriting : Bool := false
  /-- The plaintiff is a debt buyer as defined in Civil Code 1788.50 (P11). -/
  plaintiffIsDebtBuyer : Bool := false
  /-- The kinds of counts the complaint pleads (P01-P09). -/
  counts : List CountKind := []
  deriving DecidableEq, Repr

/-- Helper: a date as a comparable number (year, month, day). -/
def dateNum (d : Date) : Nat := d.year * 10000 + d.month * 100 + d.day

/-- Whether the obligation is a "consumer debt" (P10): consumer obligor, incurred on or after 2024-07-01, primarily personal/family/household, and appearing on the face of a note or written contract. -/
/- "consumer debt" means any obligation or alleged obligation, incurred on or after July 1, 2024, of a consumer to pay money arising out of a transaction in which the money, property, insurance, or services that are the subject of the transaction are primarily for personal, family, or household purposes and where the obligation to pay appears on the face of a note or in a written contract. -/
def isConsumerDebt (c : Case) : Bool :=
  c.debtorIsConsumer
    && decide (20240701 ≤ dateNum c.incurredDate)
    && c.primarilyPersonalFamilyHousehold
    && c.obligationAppearsInWriting

/-- Helper: every kind except notCommonCount is a common count (the list is "includes, but is not limited to"). -/
def isCommonCount (k : CountKind) : Bool :=
  match k with
  | CountKind.notCommonCount => false
  | _ => true

/-- How many of the pleaded counts are barred as common counts: all common-count kinds in the list if this is an action for collection of consumer debt, else 0 (P01-P09). -/
/- "In an action for collection of consumer debt, common counts may not be used." -/
def barredCountNumber (c : Case) : Nat :=
  if c.collectionAction && isConsumerDebt c then
    (c.counts.filter isCommonCount).length
  else 0

/-- Whether the plaintiff must also comply with Civil Code 1788.58 and Title 1.6C.5 (1788.50 ff.): a collection action of consumer debt brought by a debt buyer (P11). -/
/- "In an action under this section for the collection of consumer debt brought by a debt buyer ... the debt buyer shall also comply with Section 1788.58 ..." -/
def mustFollowDebtBuyerRules (c : Case) : Bool :=
  c.collectionAction && isConsumerDebt c && c.plaintiffIsDebtBuyer

-- Tests
#guard isConsumerDebt { debtorIsConsumer := true, incurredDate := { year := 2024, month := 7, day := 1 }, primarilyPersonalFamilyHousehold := true, obligationAppearsInWriting := true } == true
#guard isConsumerDebt { debtorIsConsumer := true, incurredDate := { year := 2024, month := 6, day := 30 }, primarilyPersonalFamilyHousehold := true, obligationAppearsInWriting := true } == false
#guard isConsumerDebt { debtorIsConsumer := true, incurredDate := { year := 2025, month := 1, day := 1 }, primarilyPersonalFamilyHousehold := true, obligationAppearsInWriting := false } == false
#guard isConsumerDebt { debtorIsConsumer := false, incurredDate := { year := 2025, month := 1, day := 1 }, primarilyPersonalFamilyHousehold := true, obligationAppearsInWriting := true } == false
#guard barredCountNumber { collectionAction := true, debtorIsConsumer := true, incurredDate := { year := 2024, month := 7, day := 2 }, primarilyPersonalFamilyHousehold := true, obligationAppearsInWriting := true, counts := [CountKind.openBookAccount, CountKind.notCommonCount, CountKind.otherCommonCount] } == 2
#guard barredCountNumber { collectionAction := false, debtorIsConsumer := true, incurredDate := { year := 2024, month := 7, day := 2 }, primarilyPersonalFamilyHousehold := true, obligationAppearsInWriting := true, counts := [CountKind.openBookAccount] } == 0
#guard barredCountNumber { collectionAction := true, debtorIsConsumer := true, incurredDate := { year := 2024, month := 6, day := 30 }, primarilyPersonalFamilyHousehold := true, obligationAppearsInWriting := true, counts := [CountKind.goodsSold] } == 0
#guard barredCountNumber { collectionAction := true, debtorIsConsumer := true, incurredDate := { year := 2024, month := 7, day := 2 }, primarilyPersonalFamilyHousehold := true, obligationAppearsInWriting := true, counts := [] } == 0
#guard mustFollowDebtBuyerRules { collectionAction := true, debtorIsConsumer := true, incurredDate := { year := 2024, month := 7, day := 1 }, primarilyPersonalFamilyHousehold := true, obligationAppearsInWriting := true, plaintiffIsDebtBuyer := true } == true
#guard mustFollowDebtBuyerRules { collectionAction := true, debtorIsConsumer := true, incurredDate := { year := 2024, month := 7, day := 1 }, primarilyPersonalFamilyHousehold := true, obligationAppearsInWriting := true, plaintiffIsDebtBuyer := false } == false
#guard mustFollowDebtBuyerRules { collectionAction := true, debtorIsConsumer := false, plaintiffIsDebtBuyer := true } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- consumer debt on 2024-07-01 (P10): incurred on July 1, 2024 counts
#guard (isConsumerDebt {debtorIsConsumer := true, incurredDate := ⟨2024, 7, 1⟩, primarilyPersonalFamilyHousehold := true, obligationAppearsInWriting := true} == true)

-- incurred 2024-06-30 (P10): one day before July 1, 2024
#guard (isConsumerDebt {debtorIsConsumer := true, incurredDate := ⟨2024, 6, 30⟩, primarilyPersonalFamilyHousehold := true, obligationAppearsInWriting := true} == false)

-- incurred 2024-07-02 (P10): after July 1, 2024
#guard (isConsumerDebt {debtorIsConsumer := true, incurredDate := ⟨2024, 7, 2⟩, primarilyPersonalFamilyHousehold := true, obligationAppearsInWriting := true} == true)

-- incurred 2023-12-31 (P10): before cutoff (higher month/day, earlier year)
#guard (isConsumerDebt {debtorIsConsumer := true, incurredDate := ⟨2023, 12, 31⟩, primarilyPersonalFamilyHousehold := true, obligationAppearsInWriting := true} == false)

-- incurred 2025-01-01 (P10): later year, lower month
#guard (isConsumerDebt {debtorIsConsumer := true, incurredDate := ⟨2025, 1, 1⟩, primarilyPersonalFamilyHousehold := true, obligationAppearsInWriting := true} == true)

-- not a consumer (P10): obligation of a consumer
#guard (isConsumerDebt {debtorIsConsumer := false, incurredDate := ⟨2025, 1, 1⟩, primarilyPersonalFamilyHousehold := true, obligationAppearsInWriting := true} == false)

-- business purpose (P10): must be primarily personal, family or household
#guard (isConsumerDebt {debtorIsConsumer := true, incurredDate := ⟨2025, 1, 1⟩, primarilyPersonalFamilyHousehold := false, obligationAppearsInWriting := true} == false)

-- oral obligation (P10): must appear on note or written contract
#guard (isConsumerDebt {debtorIsConsumer := true, incurredDate := ⟨2025, 1, 1⟩, primarilyPersonalFamilyHousehold := true, obligationAppearsInWriting := false} == false)

-- all listed common counts barred (P01 P03 P04 P05 P06 P07 P08 P09): each of the seven listed is a common count
#guard (barredCountNumber {collectionAction := true, debtorIsConsumer := true, incurredDate := ⟨2024, 7, 1⟩, primarilyPersonalFamilyHousehold := true, obligationAppearsInWriting := true, counts := [CountKind.openBookAccount, CountKind.accountStated, CountKind.moneyHadAndReceived, CountKind.workLaborServices, CountKind.goodsSold, CountKind.moneyLent, CountKind.moneyPaidOut]} == 7)

-- unlisted common count plus non-common count (P01 P02): includes but not limited to; breach of contract not barred
#guard (barredCountNumber {collectionAction := true, debtorIsConsumer := true, incurredDate := ⟨2025, 3, 1⟩, primarilyPersonalFamilyHousehold := true, obligationAppearsInWriting := true, counts := [CountKind.otherCommonCount, CountKind.notCommonCount]} == 1)

-- only non-common count (P01): no common counts
#guard (barredCountNumber {collectionAction := true, debtorIsConsumer := true, incurredDate := ⟨2025, 3, 1⟩, primarilyPersonalFamilyHousehold := true, obligationAppearsInWriting := true, counts := [CountKind.notCommonCount]} == 0)

-- pre-cutoff debt, common counts allowed (P01 P10): not consumer debt
#guard (barredCountNumber {collectionAction := true, debtorIsConsumer := true, incurredDate := ⟨2024, 6, 30⟩, primarilyPersonalFamilyHousehold := true, obligationAppearsInWriting := true, counts := [CountKind.openBookAccount, CountKind.moneyLent]} == 0)

-- not a collection action (P01): only actions for collection of consumer debt
#guard (barredCountNumber {collectionAction := false, debtorIsConsumer := true, incurredDate := ⟨2025, 3, 1⟩, primarilyPersonalFamilyHousehold := true, obligationAppearsInWriting := true, counts := [CountKind.openBookAccount, CountKind.goodsSold]} == 0)

-- business debt, common counts allowed (P01 P10): not consumer debt
#guard (barredCountNumber {collectionAction := true, debtorIsConsumer := true, incurredDate := ⟨2025, 3, 1⟩, primarilyPersonalFamilyHousehold := false, obligationAppearsInWriting := true, counts := [CountKind.accountStated]} == 0)

-- debt buyer collecting consumer debt (P11): debt buyer must also comply
#guard (mustFollowDebtBuyerRules {collectionAction := true, debtorIsConsumer := true, incurredDate := ⟨2024, 7, 1⟩, primarilyPersonalFamilyHousehold := true, obligationAppearsInWriting := true, plaintiffIsDebtBuyer := true} == true)

-- original creditor (P11): not a debt buyer
#guard (mustFollowDebtBuyerRules {collectionAction := true, debtorIsConsumer := true, incurredDate := ⟨2024, 7, 1⟩, primarilyPersonalFamilyHousehold := true, obligationAppearsInWriting := true, plaintiffIsDebtBuyer := false} == false)

-- debt buyer, pre-cutoff debt (P10 P11): not consumer debt under this section
#guard (mustFollowDebtBuyerRules {collectionAction := true, debtorIsConsumer := true, incurredDate := ⟨2024, 6, 30⟩, primarilyPersonalFamilyHousehold := true, obligationAppearsInWriting := true, plaintiffIsDebtBuyer := true} == false)

-- debt buyer, not collection action (P11): applies to collection actions
#guard (mustFollowDebtBuyerRules {collectionAction := false, debtorIsConsumer := true, incurredDate := ⟨2024, 8, 1⟩, primarilyPersonalFamilyHousehold := true, obligationAppearsInWriting := true, plaintiffIsDebtBuyer := true} == false)

end CaliforniaLaw.CCP.S425_30
