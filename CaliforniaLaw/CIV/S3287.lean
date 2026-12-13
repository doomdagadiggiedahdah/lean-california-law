/-!
# Civil Code § 3287

Status: **passed**

## The law

Stats. 2013, Ch. 424, Sec. 1 (AB 748, 2013-14 session). In force from 2014-01-01.

**P01** (a) A person who is entitled to recover damages certain, or capable of being made certain by calculation, and the right to recover which is vested in the person upon a particular day, is entitled also to recover interest thereon from that day, except when the debtor is prevented by law, or by the act of the creditor from paying the debt.

**P02** This section is applicable to recovery of damages and interest
from any debtor, including the state or any county, city, city and county, municipal corporation, public district, public agency, or any political subdivision of the state.

**P03** (b) Every person who is entitled under any judgment to receive damages based upon a cause of action in contract where the claim was unliquidated, may also recover interest thereon from a date prior to the entry of judgment as the court may, in its discretion, fix, but in no event earlier than the date the action was filed.

**P04** (c) Unless another statute provides a different interest rate, in a tax or fee claim against a public entity that results in a judgment against the public entity, interest shall accrue at a rate equal to the weekly average one year constant maturity United States Treasury yield, but shall not exceed 7 percent per annum.

**P05** That rate shall control until the judgment becomes enforceable under
Section 965.5 or 970.1 of the Government Code, at which time interest shall accrue at an annual rate equal to the weekly average one year constant maturity United States Treasury yield at the time of the judgment plus 2 percent, but shall not exceed 7 percent per annum.
-/

/-!
## Choices made where the text is open

- P05 has no "unless another statute" wording of its own. I applied P04's exception to P05 as well (the header comment says so), so `otherStatuteRate` replaces the rate after enforceability too. Please confirm.
- P01 and P03 can both apply. The header says to use the earlier start day, and I did. The text does not say this. Please confirm.
- P03 says the court may fix a date "prior to the entry of judgment". I did not check this, and a court-fixed day is only floored at the filing day. The header has no judgment-entry day.
- The P04 rate also needs `debtorIsPublicEntity`. I require both it and `taxOrFeeJudgmentAgainstPublicEntity`, which may be redundant.
- P01 "except when the debtor is prevented by law, or by the act of the creditor": I read this as either prevention blocking interest. This is the plainest reading.
- P04 says the Treasury yield applies "before the judgment becomes enforceable" and P05 says "at the time of the judgment". I take both yields as given in the header. Both are separate inputs, so the header would need a fact if they should be linked.
- The header has no field for "the right to recover is vested" apart from `vestedDay`. A vested day of `none` gives no P01 interest.
- P03: if the court fixes a day earlier than the filing day, the words ("in no event earlier than the date the action was filed") could mean interest starts on the filing day instead, or that the fixed day doesn't count and no (b) interest is owed. Left out.
- P04/P05: when another statute provides a different rate and the judgment has become enforceable, it is unclear whether "Unless another statute provides a different interest rate" (in P04) also overrides the P05 rate, and if it does, what rate applies. Left out.
- P04: it is unclear whether the 7 percent cap also limits a rate set by another statute that is above 7 percent. Left out; the other-statute test uses 300.
- P04: a tax or fee claim where `debtorIsPublicEntity` is false contradicts itself, so no such case was written.
-/

/-!
## Points a checker marked as unclear or missing

- P04/P05 - taxFeeRateAfterEnforceable lets otherStatuteRate override the post-enforceability 'Treasury yield at judgment + 2%, max 7%' rate. P05 contains no 'unless another statute' clause of its own, so on a strict reading the P05 rate applies even if another statute sets a rate. But 'That rate shall control' points back to the P04 rate, which may itself be the other statute's rate, and the 'unless' can fairly be read as covering all of (c). Example where the readings differ: {taxOrFeeJudgmentAgainstPublicEntity := true, debtorIsPublicEntity := true, judgmentEnforceable := true, otherStatuteRate := some 500, treasuryYieldAtJudgmentBp := 100} gives 500 under the code and 300 under the strict reading.
- P03 - when the court fixes a day earlier than the filing day, the code moves it up to the filing day (maxNat). Another reading is that the fixed day is invalid and the court must fix a new one. Moving it to the filing day is a fair reading of 'in no event earlier than the date the action was filed'.
- P01+P03 - when both apply, the code uses the earlier start day. The section does not say how (a) and (b) combine. Taking the earlier day (the larger entitlement) is a fair reading.
- P03 - the date must be 'prior to the entry of judgment', but there is no judgment-entry date field, so a court-fixed day on or after entry of judgment is still accepted.
- P01 - prevention by law or by the creditor is a single Bool that removes all (a) interest. The facts cannot express prevention that lasted only part of the time, which could limit interest to the periods when the debtor was not prevented.
- P04 - the 'weekly average' Treasury yield changes week by week while interest accrues, but treasuryYieldBp is one number, so a rate that changes over time cannot be expressed.
- P04/P05 - the rate functions also require debtorIsPublicEntity, which defaults to false. taxOrFeeJudgmentAgainstPublicEntity := true alone already means the debtor is a public entity. Leaving debtorIsPublicEntity at false is therefore an inconsistent input, not a misreading, but it silently gives rate 0 (e.g. taxFeeRateBeforeEnforceable {taxOrFeeJudgmentAgainstPublicEntity := true, treasuryYieldBp := 300} == 0).
-/

namespace CaliforniaLaw.CIV.S3287

/-- Facts about one claim for money against a debtor (California Civil Code section 3287).
All days are day numbers on one common calendar count (a larger number is a later date).
All rates are in basis points per year (100 basis points = 1 percent). -/
structure Case where
  /-- P01(a): true if the damages are certain, or capable of being made certain by calculation. -/
  damagesCertainOrCalculable : Bool := false
  /-- P01(a): the day on which the creditor's right to recover became vested; `none` if it has not vested. -/
  vestedDay : Option Nat := none
  /-- P01(a): true if the debtor was prevented by law from paying the debt. -/
  debtorPreventedByLaw : Bool := false
  /-- P01(a): true if the debtor was prevented from paying the debt by the act of the creditor.
  Separate from `debtorPreventedByLaw`. -/
  debtorPreventedByCreditor : Bool := false
  /-- P02: true if the debtor is the state or a county, city, city and county, municipal
  corporation, public district, public agency or other political subdivision of the state
  (a public entity). P02 makes (a) apply to any debtor; this field matters for P04 and P05. -/
  debtorIsPublicEntity : Bool := false
  /-- P03(b): true if the person is entitled under a judgment to damages based on a cause of
  action in contract where the claim was unliquidated. -/
  contractUnliquidatedJudgment : Bool := false
  /-- P03(b): the day the action was filed. Only relevant when `contractUnliquidatedJudgment` is true. -/
  actionFiledDay : Nat := 0
  /-- P03(b): the earlier-than-judgment day the court, in its discretion, fixed as the start of
  interest; `none` if the court fixed no such day. -/
  courtFixedStartDay : Option Nat := none
  /-- P04: true if this is a tax or fee claim against a public entity that results in a judgment
  against the public entity. -/
  taxOrFeeJudgmentAgainstPublicEntity : Bool := false
  /-- P04: the interest rate (basis points per year) set by another statute for this claim,
  if another statute provides a different rate; `none` if no other statute does. -/
  otherStatuteRate : Option Nat := none
  /-- P04: the weekly average one year constant maturity United States Treasury yield
  (basis points) that applies to the claim before the judgment becomes enforceable. -/
  treasuryYieldBp : Nat := 0
  /-- P05: the weekly average one year constant maturity United States Treasury yield
  (basis points) at the time of the judgment. -/
  treasuryYieldAtJudgmentBp : Nat := 0
  /-- P05: true if the judgment has become enforceable under Government Code section 965.5
  or 970.1 (a question for those sections; take it as given). -/
  judgmentEnforceable : Bool := false
  deriving DecidableEq, Repr

/-- Smaller of two naturals. -/
def minNat (a b : Nat) : Nat := if a ≤ b then a else b

/-- Larger of two naturals. -/
def maxNat (a b : Nat) : Nat := if a ≤ b then b else a

-- P01: "is entitled also to recover interest thereon from that day, except when the debtor is
-- prevented by law, or by the act of the creditor from paying the debt."
-- The exception applies if either prevention holds.
def p01Start (c : Case) : Option Nat :=
  if c.damagesCertainOrCalculable && !c.debtorPreventedByLaw && !c.debtorPreventedByCreditor then
    c.vestedDay
  else
    none

-- P03: "may also recover interest thereon from a date prior to the entry of judgment as the court
-- may, in its discretion, fix, but in no event earlier than the date the action was filed."
-- P02: "applicable to recovery ... from any debtor", so debtor type is not consulted here.
def p03Start (c : Case) : Option Nat :=
  if c.contractUnliquidatedJudgment then
    match c.courtFixedStartDay with
    | some d => some (maxNat d c.actionFiledDay)
    | none => none
  else
    none

/-- The day from which interest starts to run on the damages, or `none` if the section gives no
entitlement to interest on them. If both P01 and P03 apply, the earlier start day. -/
def interestStartDay (c : Case) : Option Nat :=
  match p01Start c, p03Start c with
  | some a, some b => some (minNat a b)
  | some a, none => some a
  | none, some b => some b
  | none, none => none

-- P04: "Unless another statute provides a different interest rate, in a tax or fee claim against
-- a public entity that results in a judgment against the public entity, interest shall accrue at
-- a rate equal to the weekly average one year constant maturity United States Treasury yield,
-- but shall not exceed 7 percent per annum."
-- P05: "That rate shall control until the judgment becomes enforceable".
/-- Rate before the judgment is enforceable. 0 if not such a claim or already enforceable. -/
def taxFeeRateBeforeEnforceable (c : Case) : Nat :=
  if c.taxOrFeeJudgmentAgainstPublicEntity && c.debtorIsPublicEntity && !c.judgmentEnforceable then
    match c.otherStatuteRate with
    | some r => r
    | none => minNat c.treasuryYieldBp 700
  else
    0

-- P05: "at which time interest shall accrue at an annual rate equal to the weekly average one year
-- constant maturity United States Treasury yield at the time of the judgment plus 2 percent, but
-- shall not exceed 7 percent per annum."
-- Plainest reading: the "unless another statute" of P04 also applies here (see the open points above).
/-- Rate once the judgment is enforceable. 0 if not such a claim or not yet enforceable. -/
def taxFeeRateAfterEnforceable (c : Case) : Nat :=
  if c.taxOrFeeJudgmentAgainstPublicEntity && c.debtorIsPublicEntity && c.judgmentEnforceable then
    match c.otherStatuteRate with
    | some r => r
    | none => minNat (c.treasuryYieldAtJudgmentBp + 200) 700
  else
    0

-- Tests
#guard interestStartDay { damagesCertainOrCalculable := true, vestedDay := some 100 } == some 100
#guard interestStartDay { damagesCertainOrCalculable := true, vestedDay := some 100, debtorPreventedByLaw := true } == none
#guard interestStartDay { damagesCertainOrCalculable := true, vestedDay := some 100, debtorPreventedByCreditor := true } == none
#guard interestStartDay { damagesCertainOrCalculable := false, vestedDay := some 100 } == none
#guard interestStartDay { contractUnliquidatedJudgment := true, actionFiledDay := 50, courtFixedStartDay := some 50 } == some 50
#guard interestStartDay { contractUnliquidatedJudgment := true, actionFiledDay := 50, courtFixedStartDay := some 49 } == some 50
#guard interestStartDay { contractUnliquidatedJudgment := true, actionFiledDay := 50, courtFixedStartDay := some 51 } == some 51
#guard interestStartDay { contractUnliquidatedJudgment := true, actionFiledDay := 50, courtFixedStartDay := none } == none
#guard interestStartDay { damagesCertainOrCalculable := true, vestedDay := some 100, contractUnliquidatedJudgment := true, actionFiledDay := 60, courtFixedStartDay := some 70 } == some 70
#guard taxFeeRateBeforeEnforceable { taxOrFeeJudgmentAgainstPublicEntity := true, debtorIsPublicEntity := true, treasuryYieldBp := 700 } == 700
#guard taxFeeRateBeforeEnforceable { taxOrFeeJudgmentAgainstPublicEntity := true, debtorIsPublicEntity := true, treasuryYieldBp := 701 } == 700
#guard taxFeeRateBeforeEnforceable { taxOrFeeJudgmentAgainstPublicEntity := true, debtorIsPublicEntity := true, treasuryYieldBp := 699 } == 699
#guard taxFeeRateBeforeEnforceable { taxOrFeeJudgmentAgainstPublicEntity := true, debtorIsPublicEntity := true, treasuryYieldBp := 300, otherStatuteRate := some 500 } == 500
#guard taxFeeRateAfterEnforceable { taxOrFeeJudgmentAgainstPublicEntity := true, debtorIsPublicEntity := true, judgmentEnforceable := true, treasuryYieldAtJudgmentBp := 500 } == 700
#guard taxFeeRateAfterEnforceable { taxOrFeeJudgmentAgainstPublicEntity := true, debtorIsPublicEntity := true, judgmentEnforceable := true, treasuryYieldAtJudgmentBp := 499 } == 699
#guard taxFeeRateAfterEnforceable { taxOrFeeJudgmentAgainstPublicEntity := true, debtorIsPublicEntity := true, judgmentEnforceable := true, treasuryYieldAtJudgmentBp := 501 } == 700
#guard taxFeeRateAfterEnforceable { taxOrFeeJudgmentAgainstPublicEntity := true, debtorIsPublicEntity := true, treasuryYieldAtJudgmentBp := 100 } == 0
#guard taxFeeRateBeforeEnforceable { taxOrFeeJudgmentAgainstPublicEntity := true, debtorIsPublicEntity := true, judgmentEnforceable := true, treasuryYieldBp := 300 } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- certain damages vested day 100 (P01): interest from the day the right vested
#guard (interestStartDay ({damagesCertainOrCalculable := true, vestedDay := some 100} : Case) == some 100)

-- damages not certain (P01): (a) needs damages certain or calculable; (b) not in play
#guard (interestStartDay ({damagesCertainOrCalculable := false, vestedDay := some 100} : Case) == (none : Option Nat))

-- right not vested (P01): (a) needs a vested day
#guard (interestStartDay ({damagesCertainOrCalculable := true, vestedDay := none} : Case) == (none : Option Nat))

-- debtor prevented by law (P01): exception: prevented by law
#guard (interestStartDay ({damagesCertainOrCalculable := true, vestedDay := some 100, debtorPreventedByLaw := true} : Case) == (none : Option Nat))

-- debtor prevented by creditor (P01): exception: act of the creditor
#guard (interestStartDay ({damagesCertainOrCalculable := true, vestedDay := some 100, debtorPreventedByCreditor := true} : Case) == (none : Option Nat))

-- public entity debtor still owes interest (P01 P02): section applies to any debtor including public entities
#guard (interestStartDay ({damagesCertainOrCalculable := true, vestedDay := some 50, debtorIsPublicEntity := true} : Case) == some 50)

-- unliquidated contract, court fixes day after filing (P03): court-fixed day, not earlier than filing
#guard (interestStartDay ({contractUnliquidatedJudgment := true, actionFiledDay := 200, courtFixedStartDay := some 250} : Case) == some 250)

-- court fixes day equal to filing day (P03): filing day itself is allowed (not earlier)
#guard (interestStartDay ({contractUnliquidatedJudgment := true, actionFiledDay := 200, courtFixedStartDay := some 200} : Case) == some 200)

-- court fixes day one after filing (P03): one day over the floor
#guard (interestStartDay ({contractUnliquidatedJudgment := true, actionFiledDay := 200, courtFixedStartDay := some 201} : Case) == some 201)

-- court fixes no day (P03): discretionary; no day fixed, no (b) interest
#guard (interestStartDay ({contractUnliquidatedJudgment := true, actionFiledDay := 200, courtFixedStartDay := none} : Case) == (none : Option Nat))

-- both apply, vested day earlier (P01 P03): earlier of 100 and 250
#guard (interestStartDay ({damagesCertainOrCalculable := true, vestedDay := some 100, contractUnliquidatedJudgment := true, actionFiledDay := 200, courtFixedStartDay := some 250} : Case) == some 100)

-- both apply, court day earlier (P01 P03): earlier of 300 and 250
#guard (interestStartDay ({damagesCertainOrCalculable := true, vestedDay := some 300, contractUnliquidatedJudgment := true, actionFiledDay := 200, courtFixedStartDay := some 250} : Case) == some 250)

-- (a) blocked by law, (b) still applies (P01 P03): the exception is only in (a)
#guard (interestStartDay ({damagesCertainOrCalculable := true, vestedDay := some 100, debtorPreventedByLaw := true, contractUnliquidatedJudgment := true, actionFiledDay := 200, courtFixedStartDay := some 250} : Case) == some 250)

-- tax claim yield 699 (P04): under the 7 percent cap
#guard (taxFeeRateBeforeEnforceable ({debtorIsPublicEntity := true, taxOrFeeJudgmentAgainstPublicEntity := true, treasuryYieldBp := 699} : Case) == 699)

-- tax claim yield 700 (P04): exactly 7 percent is not exceeding it
#guard (taxFeeRateBeforeEnforceable ({debtorIsPublicEntity := true, taxOrFeeJudgmentAgainstPublicEntity := true, treasuryYieldBp := 700} : Case) == 700)

-- tax claim yield 701 (P04): capped at 7 percent
#guard (taxFeeRateBeforeEnforceable ({debtorIsPublicEntity := true, taxOrFeeJudgmentAgainstPublicEntity := true, treasuryYieldBp := 701} : Case) == 700)

-- tax claim, other statute rate (P04): unless another statute provides a different rate
#guard (taxFeeRateBeforeEnforceable ({debtorIsPublicEntity := true, taxOrFeeJudgmentAgainstPublicEntity := true, treasuryYieldBp := 500, otherStatuteRate := some 300} : Case) == 300)

-- not a tax claim, before rate (P04): P04 only covers tax or fee claims
#guard (taxFeeRateBeforeEnforceable ({debtorIsPublicEntity := true, taxOrFeeJudgmentAgainstPublicEntity := false, treasuryYieldBp := 500} : Case) == 0)

-- enforceable, before rate stops (P04 P05): P04 rate controls only until enforceable
#guard (taxFeeRateBeforeEnforceable ({debtorIsPublicEntity := true, taxOrFeeJudgmentAgainstPublicEntity := true, treasuryYieldBp := 500, judgmentEnforceable := true} : Case) == 0)

-- enforceable, yield at judgment 499 (P05): 499 + 200 = 699, under cap
#guard (taxFeeRateAfterEnforceable ({debtorIsPublicEntity := true, taxOrFeeJudgmentAgainstPublicEntity := true, treasuryYieldAtJudgmentBp := 499, judgmentEnforceable := true} : Case) == 699)

-- enforceable, yield at judgment 500 (P05): 500 + 200 = 700, exactly the cap
#guard (taxFeeRateAfterEnforceable ({debtorIsPublicEntity := true, taxOrFeeJudgmentAgainstPublicEntity := true, treasuryYieldAtJudgmentBp := 500, judgmentEnforceable := true} : Case) == 700)

-- enforceable, yield at judgment 501 (P05): 501 + 200 = 701, capped at 700
#guard (taxFeeRateAfterEnforceable ({debtorIsPublicEntity := true, taxOrFeeJudgmentAgainstPublicEntity := true, treasuryYieldAtJudgmentBp := 501, judgmentEnforceable := true} : Case) == 700)

-- not yet enforceable, after rate (P05): P05 rate starts only when enforceable
#guard (taxFeeRateAfterEnforceable ({debtorIsPublicEntity := true, taxOrFeeJudgmentAgainstPublicEntity := true, treasuryYieldAtJudgmentBp := 300, judgmentEnforceable := false} : Case) == 0)

-- enforceable but not a tax claim (P05): P05 only covers tax or fee claims
#guard (taxFeeRateAfterEnforceable ({debtorIsPublicEntity := true, taxOrFeeJudgmentAgainstPublicEntity := false, treasuryYieldAtJudgmentBp := 300, judgmentEnforceable := true} : Case) == 0)

end CaliforniaLaw.CIV.S3287
