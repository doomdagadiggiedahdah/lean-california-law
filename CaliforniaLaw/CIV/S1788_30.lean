/-!
# Civil Code § 1788.30

Status: **passed**

## The law

Stats. 1977, Ch. 907. In force from between 1977-01-01 and 1979-01-01 (exact day not in files).

**P01** (a) Any debt collector who violates this title with respect to any debtor shall be liable to that debtor only in an individual action, and his liability therein to that debtor shall be in an amount equal to the sum of any actual damages sustained by the debtor as a result of the violation.

**P02** (b) Any debt collector who willfully and knowingly violates this title with respect to any debtor shall, in addition to actual damages sustained by the debtor as a result of the violation, also be liable to the debtor only in an individual action, and his additional liability therein to that debtor
shall be for a penalty in such amount as the court may allow, which shall not be less than one hundred dollars ($100) nor greater than one thousand dollars ($1,000).

**P03** (c) In the case of any action to enforce any liability under this title, the prevailing party shall be entitled to costs of the action.

**P04** Reasonable attorney’s fees, which shall be based on time necessarily expended to enforce the liability, shall be awarded to a prevailing debtor; reasonable attorney’s fees may be awarded to a prevailing creditor upon a finding by the court that the debtor’s prosecution or defense of the action was not in good faith.

**P05** (d) A debt collector shall have no civil liability under this title if, within 15 days either after discovering a violation which is able to be cured, or after the receipt of a written notice of such violation, the debt collector notifies the debtor of the violation, and
makes whatever adjustments or corrections are necessary to cure the violation with respect to the debtor.

**P06** (e) A debt collector shall have no civil liability to which such debt collector might otherwise be subject for a violation of this title, if the debt collector shows by a preponderance of evidence that the violation was not intentional and resulted notwithstanding the maintenance of procedures reasonably adapted to avoid any such violation.

**P07** (f) Any action under this section may be brought in any appropriate court of competent jurisdiction in an individual capacity only, within one year from the date of the occurrence of the violation.

**P08** (g) Any intentional violation of the provisions of this title by the debtor may be raised as a defense by the debt collector, if such violation is pertinent or relevant to any claim
or action brought against the debt collector by or on behalf of the debtor.
-/

/-!
## Choices made where the text is open

- P08: does the debtor's intentional violation wholly bar the collector's liability, or is it only a defence the court weighs? I treated it as a complete bar when the fact is set.
- P07: "within one year from the date of the occurrence": I count exactly one year later (same month and day) as still in time.
- Is the penalty available only when liability otherwise exists (not cured, not bona fide error, in time)? I assumed yes.
- Costs to the prevailing party (P03) are not modelled because the header has no output for them.
- Is the prevailing creditor's fee a discretionary award only when the debtor lacked good faith (I read yes), and if both parties are marked prevailing does the debtor's mandatory award win (I read yes)?
- An action brought exactly one year (same calendar date) after the violation: unclear whether that is "within one year".
- The effect of the debtor's pertinent intentional violation (P08) on liability amounts: it "may be raised as a defense" but the section does not say whether it bars or reduces liability.
- Willful and knowing violation together with a bona fide error showing (P06): contradictory facts.
- Whether `attorneyFeeStatus` depends on the defenses in P05-P07 when the debtor is recorded as prevailing.
-/

/-!
## Points a checker marked as unclear or missing

- P08 says the debtor's intentional violation 'may be raised as a defense' and does not say it eliminates all liability. The code treats it as a complete bar to actual damages and penalty. That is one possible reading; the defense could also be partial or depend on the court's discretion.
- withinOneYear counts exactly one year later as timely. For a violation on Feb 29, the boundary is Feb 29 of the next year (an invalid date), so Feb 28 is in time and Mar 1 is not. The law does not settle this.
- P02 requires 'willfully and knowingly'. The single field willfulAndKnowing leaves the conjunction to the input.
- P03 (prevailing party entitled to costs) is not modeled. No function gives costs.
- the fee award is not tied to an action 'to enforce any liability under this title' in which the debtor prevails. attorneyFeeStatus takes debtorPrevailed as given, so the code cannot reflect that P05/P06 would stop a debtor from prevailing.
- curedWithin15Days folds together curability, discovery versus written-notice timing, the notification and the cure. The 15-day limit is not computed from dates.
-/

namespace CaliforniaLaw.CIV.S1788_30

/-- A calendar date. -/
structure Date where
  /-- Year. -/
  year : Nat := 2000
  /-- Month, 1 to 12. -/
  month : Nat := 1
  /-- Day of month. -/
  day : Nat := 1
  deriving DecidableEq, Repr

/-- A debtor's claim against a debt collector (P01-P08). -/
structure Case where
  /-- The debt collector violated this title with respect to the debtor (P01). -/
  violationOccurred : Bool := false
  /-- The action is brought by the debtor in an individual capacity only (P01, P07). -/
  individualAction : Bool := false
  /-- Date of the violation (P07). -/
  violationDate : Date := {}
  /-- Date the action was brought (P07). -/
  actionDate : Date := {}
  /-- Actual damages the debtor sustained as a result, in cents (P01). -/
  actualDamagesCents : Nat := 0
  /-- The violation was willful and knowing (P02). -/
  willfulAndKnowing : Bool := false
  /-- Violation was curable, and within 15 days after discovering it or receiving written notice
      the collector notified the debtor and made the adjustments needed to cure (P05). -/
  curedWithin15Days : Bool := false
  /-- The collector shows by a preponderance that the violation was not intentional and resulted
      despite procedures reasonably adapted to avoid it (P06). -/
  bonaFideError : Bool := false
  /-- The debtor committed an intentional violation of this title pertinent or relevant to the
      claim, raised by the collector as a defense (P08). -/
  debtorIntentionalViolationPertinent : Bool := false
  /-- The debtor is the prevailing party in the action (P03, P04). -/
  debtorPrevailed : Bool := false
  /-- The creditor/collector is the prevailing party (P03, P04). -/
  creditorPrevailed : Bool := false
  /-- The court finds the debtor's prosecution or defense was not in good faith (P04). -/
  debtorNotInGoodFaith : Bool := false
  deriving DecidableEq, Repr

/-- a is on or before b. -/
def dateLe (a b : Date) : Bool :=
  decide (a.year < b.year) ||
  (a.year == b.year &&
    (decide (a.month < b.month) || (a.month == b.month && decide (a.day ≤ b.day))))

/-- Action brought within one year from the violation (exactly one year later still counts). -/
def withinOneYear (c : Case) : Bool :=
  dateLe c.actionDate { c.violationDate with year := c.violationDate.year + 1 }

/-- The collector can be civilly liable: violation, individual action, in time, and none of the
    no-liability provisions (cure, bona fide error, debtor's intentional violation) applies. -/
def eligible (c : Case) : Bool :=
  c.violationOccurred && c.individualAction && withinOneYear c &&
  !c.curedWithin15Days && !c.bonaFideError && !c.debtorIntentionalViolationPertinent

/-- Debt collector's liability in cents for actual damages (P01, P05-P08). Does not cover the
    penalty, costs or fees; 0 if no liability. -/
/- "(a) Any debt collector who violates this title with respect to any debtor shall be liable to that debtor only in an individual action ... in an amount equal to the sum of any actual damages ... (d) A debt collector shall have no civil liability under this title if, within 15 days ... (e) ... no civil liability ... if the debt collector shows by a preponderance of evidence that the violation was not intentional and resulted notwithstanding the maintenance of procedures reasonably adapted ... (f) ... within one year from the date of the occurrence of the violation. (g) Any intentional violation of the provisions of this title by the debtor may be raised as a defense ..."
   Reading: (g) is treated as a complete bar (see the open points above). -/
def actualDamagesLiabilityCents (c : Case) : Nat :=
  if eligible c then c.actualDamagesCents else 0

/-- Minimum additional penalty in cents the court must allow (P02); 0 if no penalty is
    available. -/
/- "(b) Any debt collector who willfully and knowingly violates this title ... shall ... be liable ... for a penalty in such amount as the court may allow, which shall not be less than one hundred dollars ($100)" -/
def penaltyMinCents (c : Case) : Nat :=
  if eligible c && c.willfulAndKnowing then 10000 else 0

/-- Maximum additional penalty in cents the court may allow (P02); 0 if no penalty is
    available. -/
/- "nor greater than one thousand dollars ($1,000)" -/
def penaltyMaxCents (c : Case) : Nat :=
  if eligible c && c.willfulAndKnowing then 100000 else 0

/-- Whether a reasonable attorney's fee award to the prevailing party is mandatory (1) or
    discretionary (2) or not available (0) (P04). Does not cover the amount. -/
/- "Reasonable attorney's fees ... shall be awarded to a prevailing debtor; reasonable attorney's fees may be awarded to a prevailing creditor upon a finding by the court that the debtor's prosecution or defense of the action was not in good faith." -/
def attorneyFeeStatus (c : Case) : Nat :=
  if c.debtorPrevailed then 1
  else if c.creditorPrevailed && c.debtorNotInGoodFaith then 2
  else 0

def liableCase : Case :=
  { violationOccurred := true, individualAction := true, actualDamagesCents := 5000,
    violationDate := { year := 2020, month := 3, day := 1 },
    actionDate := { year := 2020, month := 6, day := 1 } }

#guard actualDamagesLiabilityCents liableCase = 5000
#guard actualDamagesLiabilityCents { liableCase with actionDate := { year := 2021, month := 3, day := 1 } } = 5000
#guard actualDamagesLiabilityCents { liableCase with actionDate := { year := 2021, month := 3, day := 2 } } = 0
#guard actualDamagesLiabilityCents { liableCase with actionDate := { year := 2021, month := 2, day := 28 } } = 5000
#guard actualDamagesLiabilityCents { liableCase with individualAction := false } = 0
#guard actualDamagesLiabilityCents { liableCase with violationOccurred := false } = 0
#guard actualDamagesLiabilityCents { liableCase with curedWithin15Days := true } = 0
#guard actualDamagesLiabilityCents { liableCase with bonaFideError := true } = 0
#guard actualDamagesLiabilityCents { liableCase with debtorIntentionalViolationPertinent := true } = 0
#guard penaltyMinCents { liableCase with willfulAndKnowing := true } = 10000
#guard penaltyMaxCents { liableCase with willfulAndKnowing := true } = 100000
#guard penaltyMinCents liableCase = 0
#guard penaltyMaxCents liableCase = 0
#guard penaltyMaxCents { liableCase with willfulAndKnowing := true, curedWithin15Days := true } = 0
#guard attorneyFeeStatus { debtorPrevailed := true } = 1
#guard attorneyFeeStatus { creditorPrevailed := true, debtorNotInGoodFaith := true } = 2
#guard attorneyFeeStatus { creditorPrevailed := true } = 0
#guard attorneyFeeStatus {} = 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- basic violation, actual damages (P01 P07): liable for actual damages
#guard (actualDamagesLiabilityCents {violationOccurred := true, individualAction := true, violationDate := {year := 2020, month := 3, day := 1}, actionDate := {year := 2020, month := 9, day := 1}, actualDamagesCents := 50000} == 50000)

-- no violation (P01): no violation, no liability
#guard (actualDamagesLiabilityCents {violationOccurred := false, individualAction := true, violationDate := {year := 2020, month := 3, day := 1}, actionDate := {year := 2020, month := 9, day := 1}, actualDamagesCents := 50000} == 0)

-- not individual action (P01 P07): only in an individual action
#guard (actualDamagesLiabilityCents {violationOccurred := true, individualAction := false, violationDate := {year := 2020, month := 3, day := 1}, actionDate := {year := 2020, month := 9, day := 1}, actualDamagesCents := 50000} == 0)

-- cured within 15 days (P05): no civil liability if cured
#guard (actualDamagesLiabilityCents {violationOccurred := true, individualAction := true, violationDate := {year := 2020, month := 3, day := 1}, actionDate := {year := 2020, month := 9, day := 1}, actualDamagesCents := 50000, curedWithin15Days := true} == 0)

-- bona fide error (P06): no civil liability for unintentional violation despite procedures
#guard (actualDamagesLiabilityCents {violationOccurred := true, individualAction := true, violationDate := {year := 2020, month := 3, day := 1}, actionDate := {year := 2020, month := 9, day := 1}, actualDamagesCents := 50000, bonaFideError := true} == 0)

-- action two years late (P07): must be brought within one year
#guard (actualDamagesLiabilityCents {violationOccurred := true, individualAction := true, violationDate := {year := 2020, month := 3, day := 1}, actionDate := {year := 2022, month := 3, day := 1}, actualDamagesCents := 50000} == 0)

-- action one day before one year (P07): within one year
#guard (actualDamagesLiabilityCents {violationOccurred := true, individualAction := true, violationDate := {year := 2020, month := 3, day := 1}, actionDate := {year := 2021, month := 2, day := 28}, actualDamagesCents := 1234} == 1234)

-- willful adds penalty but not to actual (P01 P02): actual damages unchanged
#guard (actualDamagesLiabilityCents {violationOccurred := true, individualAction := true, violationDate := {year := 2020, month := 3, day := 1}, actionDate := {year := 2020, month := 9, day := 1}, actualDamagesCents := 50000, willfulAndKnowing := true} == 50000)

-- willful penalty min (P02): not less than $100
#guard (penaltyMinCents {violationOccurred := true, individualAction := true, violationDate := {year := 2020, month := 3, day := 1}, actionDate := {year := 2020, month := 9, day := 1}, actualDamagesCents := 50000, willfulAndKnowing := true} == 10000)

-- willful penalty max (P02): not greater than $1,000
#guard (penaltyMaxCents {violationOccurred := true, individualAction := true, violationDate := {year := 2020, month := 3, day := 1}, actionDate := {year := 2020, month := 9, day := 1}, actualDamagesCents := 50000, willfulAndKnowing := true} == 100000)

-- not willful, no penalty min (P01 P02): penalty only for willful and knowing
#guard (penaltyMinCents {violationOccurred := true, individualAction := true, violationDate := {year := 2020, month := 3, day := 1}, actionDate := {year := 2020, month := 9, day := 1}, actualDamagesCents := 50000} == 0)

-- not willful, no penalty max (P01 P02): penalty only for willful and knowing
#guard (penaltyMaxCents {violationOccurred := true, individualAction := true, violationDate := {year := 2020, month := 3, day := 1}, actionDate := {year := 2020, month := 9, day := 1}, actualDamagesCents := 50000} == 0)

-- willful but cured (P02 P05): no civil liability under this title
#guard (penaltyMaxCents {violationOccurred := true, individualAction := true, violationDate := {year := 2020, month := 3, day := 1}, actionDate := {year := 2020, month := 9, day := 1}, actualDamagesCents := 50000, willfulAndKnowing := true, curedWithin15Days := true} == 0)

-- willful, class action (P02): penalty only in an individual action
#guard (penaltyMinCents {violationOccurred := true, individualAction := false, violationDate := {year := 2020, month := 3, day := 1}, actionDate := {year := 2020, month := 9, day := 1}, actualDamagesCents := 50000, willfulAndKnowing := true} == 0)

-- willful, filed late (P02 P07): beyond one year
#guard (penaltyMaxCents {violationOccurred := true, individualAction := true, violationDate := {year := 2020, month := 3, day := 1}, actionDate := {year := 2022, month := 3, day := 1}, actualDamagesCents := 50000, willfulAndKnowing := true} == 0)

-- willful with zero actual damages (P02): penalty is in addition to actual damages, not dependent on them
#guard (penaltyMinCents {violationOccurred := true, individualAction := true, violationDate := {year := 2020, month := 3, day := 1}, actionDate := {year := 2020, month := 9, day := 1}, actualDamagesCents := 0, willfulAndKnowing := true} == 10000)

-- debtor prevails, fees mandatory (P04): shall be awarded to prevailing debtor
#guard (attorneyFeeStatus {violationOccurred := true, individualAction := true, violationDate := {year := 2020, month := 3, day := 1}, actionDate := {year := 2020, month := 9, day := 1}, actualDamagesCents := 50000, debtorPrevailed := true} == 1)

-- creditor prevails, bad faith (P04): may be awarded upon finding of no good faith
#guard (attorneyFeeStatus {creditorPrevailed := true, debtorNotInGoodFaith := true} == 2)

-- creditor prevails, good faith (P04): no finding of bad faith
#guard (attorneyFeeStatus {creditorPrevailed := true} == 0)

-- nobody prevailed (P04): no prevailing party
#guard (attorneyFeeStatus {} == 0)

end CaliforniaLaw.CIV.S1788_30
