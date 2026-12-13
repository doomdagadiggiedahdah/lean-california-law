/-!
# Code of Civil Procedure § 349.05

Status: **passed**

## The law

Stats. 2020, Ch. 370, Sec. 34 (SB 1371, 2019-20 session). In force from 2021-01-01.

**P01** Within one hundred eighty days:

**P02** (a) An action to enjoin, abate, or for damages on account of, an underground trespass, use or occupancy, by means of a well drilled for oil or gas or both from a surface location on land other than real property in which the aggrieved party has some right, title or interest or in respect to which the aggrieved party has some right, title or interest.

**P03** (b) An action for conversion or for the taking or removing of oil, gas or other liquid, or fluids by means of any such well.

**P04** When any of said acts is by means of a new well the actual drilling of which is commenced after this section becomes effective, and such
act was knowingly committed with actual intent to commit such act, the cause of action in such case shall not be deemed to have accrued until the discovery, by the aggrieved party, of the act or acts complained of; but in all other cases, and as to wells heretofore or hereafter drilled, the cause of action shall be deemed to have accrued ten days after the time when the well which is the subject of the cause of action was first placed on production.

**P05** Notwithstanding the continuing character of any such act, there shall be but one cause of action for any such act, and the cause of action shall accrue as aforesaid.

**P06** In all cases where oil or gas has been heretofore or is hereafter extracted from any existing or subsequently drilled well in this state, by a person without right but asserting a claim of right in good faith or acting under an honest mistake of law or fact, the measure of damages, if there be any right of recovery
under existing law, shall be the value of the oil or gas at the time of extraction, without interest, after deducting all costs of development, operation and production, which costs shall include taxes and interest on all expenditures from the date thereof.

**P07** This section applies to causes of action existing when this section becomes effective.

**P08** The time for commencement of existing causes of action which would be barred by this section within the first one hundred eighty days after this section becomes effective, shall be the said first one hundred eighty days.

**P09** Whenever the term “oil” is used in this section it shall be taken to include “petroleum,” and the term “gas” shall mean natural gas coming from the earth.

**P10** The limitations prescribed by this section do not apply to rights of action or actions to be brought in the name of or for the benefit of the people of this State, or of any
county, city and county, city or other political subdivision of this State.
-/

/-!
## Choices made where the text is open

- "Within one hundred eighty days" of accrual: I treat accrual day + 180 as the last day to file (inclusive).
- P04 "any of said acts ... by means of a new well ... and such act was knowingly committed with actual intent": I require both a new well and knowing intent for the discovery rule; any other case accrues 10 days after first production.
- For a pre-existing cause (P07, P08), I take the later of the normal last day and effective day + 180. The text only says a cause barred within the first 180 days gets that 180 days.
- P05 says there is but one cause of action for a continuing act, accruing as stated; I do not model repeated acts (header has a single accrual).
- "Within" in P01 could mean the period starts at accrual (an action filed before accrual is fine); not tested.
- P06 asks for damages only "if there be any right of recovery under existing law"; the function assumes it exists.
- P10 exempts actions for the State or a local public body; I use the header flag for who brings the action.
- If accrual by discovery has not happened, the answer is `none`, which also stands for "no limit from this section"; the two meanings cannot be told apart in the result.
- Existing cause whose ordinary deadline falls after the first 180 days post-effective date: P08 does not say whether the later ordinary deadline survives (assumed, but not tested).
- Action that is not a covered well action: whether lastDayToFile should be none (not tested).
-/

/-!
## Points a checker marked as unclear or missing

- for an existing cause, the code gives max(accrual + 180, effective + 180). That includes causes already time-barred before the effective date, read as 'would be barred within the first 180 days'. This is a fair reading of P08.
- day 180 after accrual is treated as the last timely day (inclusive).
- goodFaithDamagesCents returns 0 when the extractor was not in good faith. The section gives no measure in that case, so 0 means 'not set by this section', not 'no damages'. The P06 condition 'if there be any right of recovery under existing law' is assumed rather than modeled.
-/

namespace CaliforniaLaw.CCP.S349_05

/-- Facts about one oil/gas well claim (CCP 349.05). All dates are day numbers: a count of days on one common calendar, so later dates are larger. -/
structure Case where
  /-- P02-P03: the action is for underground trespass/use/occupancy, or for conversion or taking of oil, gas or fluids, by means of a well drilled from a surface location on other land. -/
  isCoveredWellAction : Bool := false
  /-- P10: the action is brought in the name of or for the benefit of the State or a county, city, or other political subdivision. -/
  isBroughtForPublicEntity : Bool := false
  /-- P04: the well is new, with actual drilling commenced after this section became effective. -/
  newWellDrilledAfterEffective : Bool := false
  /-- P04: the act was knowingly committed with actual intent to commit it. -/
  knowinglyCommittedWithIntent : Bool := false
  /-- P04: day the aggrieved party discovered the act, if discovered. -/
  discoveryDay : Option Nat := none
  /-- P04: day the well was first placed on production. -/
  firstProductionDay : Nat := 0
  /-- P07-P08: the cause of action already existed when the section became effective. -/
  causeExistedAtEffectiveDate : Bool := false
  /-- P08: day number on which the section became effective. -/
  effectiveDay : Nat := 0
  /-- P06: the extractor had no right but asserted a claim of right in good faith or acted under an honest mistake of law or fact. -/
  extractorGoodFaith : Bool := false
  /-- P06: value of the oil or gas at the time of extraction, in cents, without interest. -/
  extractedValueCents : Nat := 0
  /-- P06: total costs of development, operation and production including taxes and interest on expenditures, in cents. -/
  costsCents : Nat := 0
  deriving DecidableEq, Repr

-- Helper: accrual day. "When any of said acts is by means of a new well the actual drilling of which is commenced
-- after this section becomes effective, and such act was knowingly committed with actual intent to commit such act,
-- the cause of action in such case shall not be deemed to have accrued until the discovery ...; but in all other
-- cases ... the cause of action shall be deemed to have accrued ten days after the time when the well ... was first
-- placed on production." Both conditions (new well AND knowing intent) are needed for the discovery rule.
def accrualDay (c : Case) : Option Nat :=
  if c.newWellDrilledAfterEffective && c.knowinglyCommittedWithIntent then c.discoveryDay
  else some (c.firstProductionDay + 10)

/-- Last day number on which suit may be filed, counting the 180 days (P01) from accrual (discovery under P04 for intentional new wells, otherwise 10 days after first production), and for pre-existing causes no earlier than 180 days after the effective day (P08). `none` means no limit from this section applies (public-entity action, P10) or the accrual date is not yet fixed (discovery not yet happened where discovery governs). Does NOT cover other limitation statutes. -/
-- "Within one hundred eighty days: (a) An action to enjoin, abate, or for damages on account of, an underground trespass
-- ... (b) An action for conversion or for the taking or removing of oil, gas ..."
-- "The time for commencement of existing causes of action which would be barred by this section within the first one
-- hundred eighty days after this section becomes effective, shall be the said first one hundred eighty days."
-- "The limitations prescribed by this section do not apply to rights of action ... brought in the name of or for the
-- benefit of the people of this State, or of any county, city ... or other political subdivision ..."
-- Plainest reading: the last day is accrual + 180 (inclusive); an existing cause gets at least effectiveDay + 180.
def lastDayToFile (c : Case) : Option Nat :=
  if !c.isCoveredWellAction || c.isBroughtForPublicEntity then none
  else
    match accrualDay c with
    | none => none
    | some a =>
      if c.causeExistedAtEffectiveDate then some (max (a + 180) (c.effectiveDay + 180))
      else some (a + 180)

/-- Damages in cents for a good-faith extractor (P06): value at extraction minus all costs, never below 0. 0 if the extractor was not in good faith (this section gives no measure then). Assumes a right of recovery exists. -/
-- "In all cases where oil or gas has been ... extracted ... by a person without right but asserting a claim of right in
-- good faith or acting under an honest mistake of law or fact, the measure of damages ... shall be the value of the oil
-- or gas at the time of extraction, without interest, after deducting all costs of development, operation and production,
-- which costs shall include taxes and interest on all expenditures from the date thereof."
def goodFaithDamagesCents (c : Case) : Nat :=
  if c.extractorGoodFaith then c.extractedValueCents - c.costsCents else 0

#guard lastDayToFile { isCoveredWellAction := true, firstProductionDay := 100 } = some 290
#guard lastDayToFile { isCoveredWellAction := true, newWellDrilledAfterEffective := true, firstProductionDay := 100 } = some 290
#guard lastDayToFile { isCoveredWellAction := true, newWellDrilledAfterEffective := true, knowinglyCommittedWithIntent := true, discoveryDay := some 1000, firstProductionDay := 100 } = some 1180
#guard lastDayToFile { isCoveredWellAction := true, newWellDrilledAfterEffective := true, knowinglyCommittedWithIntent := true, firstProductionDay := 100 } = none
#guard lastDayToFile { isCoveredWellAction := true, knowinglyCommittedWithIntent := true, discoveryDay := some 1000, firstProductionDay := 100 } = some 290
#guard lastDayToFile { isCoveredWellAction := true, causeExistedAtEffectiveDate := true, effectiveDay := 1000, firstProductionDay := 100 } = some 1180
#guard lastDayToFile { isCoveredWellAction := true, causeExistedAtEffectiveDate := true, effectiveDay := 1000, firstProductionDay := 2000 } = some 2190
#guard lastDayToFile { isCoveredWellAction := true, causeExistedAtEffectiveDate := true, effectiveDay := 100, firstProductionDay := 100 } = some 290
#guard lastDayToFile { isCoveredWellAction := true, isBroughtForPublicEntity := true, firstProductionDay := 100 } = none
#guard lastDayToFile { firstProductionDay := 100 } = none
#guard goodFaithDamagesCents { extractorGoodFaith := true, extractedValueCents := 500, costsCents := 300 } = 200
#guard goodFaithDamagesCents { extractorGoodFaith := true, extractedValueCents := 300, costsCents := 300 } = 0
#guard goodFaithDamagesCents { extractorGoodFaith := true, extractedValueCents := 300, costsCents := 301 } = 0
#guard goodFaithDamagesCents { extractorGoodFaith := false, extractedValueCents := 500, costsCents := 300 } = 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- old well, ten days after production (P01 P04): accrual 1010, plus 180
#guard (lastDayToFile {isCoveredWellAction := true, firstProductionDay := 1000} == some 1190)

-- new well intentional, discovery rule (P01 P04): accrues on discovery 2000, plus 180
#guard (lastDayToFile {isCoveredWellAction := true, newWellDrilledAfterEffective := true, knowinglyCommittedWithIntent := true, discoveryDay := some 2000, firstProductionDay := 1000} == some 2180)

-- new well intentional, not discovered (P04): not deemed accrued until discovery
#guard (lastDayToFile {isCoveredWellAction := true, newWellDrilledAfterEffective := true, knowinglyCommittedWithIntent := true, discoveryDay := none, firstProductionDay := 1000} == (none : Option Nat))

-- new well not intentional (P04): all other cases: production plus 10
#guard (lastDayToFile {isCoveredWellAction := true, newWellDrilledAfterEffective := true, knowinglyCommittedWithIntent := false, discoveryDay := some 2000, firstProductionDay := 1000} == some 1190)

-- old well intentional (P04): discovery rule only for new wells
#guard (lastDayToFile {isCoveredWellAction := true, newWellDrilledAfterEffective := false, knowinglyCommittedWithIntent := true, discoveryDay := some 2000, firstProductionDay := 1000} == some 1190)

-- public entity (P10): limitations do not apply to public entities
#guard (lastDayToFile {isCoveredWellAction := true, isBroughtForPublicEntity := true, firstProductionDay := 1000} == (none : Option Nat))

-- existing cause, grace period (P07 P08): would be barred at 690; gets first 180 days after effective
#guard (lastDayToFile {isCoveredWellAction := true, firstProductionDay := 500, causeExistedAtEffectiveDate := true, effectiveDay := 1000} == some 1180)

-- existing cause, long ago (P07 P08): already barred cause gets 180 days after effective
#guard (lastDayToFile {isCoveredWellAction := true, firstProductionDay := 100, causeExistedAtEffectiveDate := true, effectiveDay := 1000} == some 1180)

-- not existing cause, no grace (P04 P08): 110 plus 180; P08 only for existing causes
#guard (lastDayToFile {isCoveredWellAction := true, firstProductionDay := 100, causeExistedAtEffectiveDate := false, effectiveDay := 1000} == some 290)

-- good faith damages (P06): value minus costs
#guard (goodFaithDamagesCents {extractorGoodFaith := true, extractedValueCents := 500000, costsCents := 200000} == 300000)

-- good faith costs exceed value (P06): never below zero
#guard (goodFaithDamagesCents {extractorGoodFaith := true, extractedValueCents := 100000, costsCents := 200000} == 0)

-- good faith costs equal value (P06): 200000 minus 200000
#guard (goodFaithDamagesCents {extractorGoodFaith := true, extractedValueCents := 200000, costsCents := 200000} == 0)

-- good faith costs one under value (P06): difference 1
#guard (goodFaithDamagesCents {extractorGoodFaith := true, extractedValueCents := 200000, costsCents := 199999} == 1)

-- not good faith (P06): measure applies only to good-faith extractors
#guard (goodFaithDamagesCents {extractorGoodFaith := false, extractedValueCents := 500000, costsCents := 200000} == 0)

end CaliforniaLaw.CCP.S349_05
