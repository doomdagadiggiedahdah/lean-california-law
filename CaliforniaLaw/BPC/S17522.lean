/-!
# Business and Professions Code § 17522

Status: **passed**

## The law

Stats. 1983, Ch. 1092, Sec. 51. In force from 1984-01-01.

**P01** No goods or articles which are determined by label, symbol, trade name, or name of the manufacturer to indicate that they are made by blind workers shall be delivered or offered by any person, partnership, firm, corporation, institution, or association, for sale in this state unless at least 75 percent of the total hours of direct labor of producing such goods or articles purported to be made by the blind shall have been performed by the blind.

**P02** No goods or articles which do not have a label, symbol, or other printed matter indicating that at least 75 percent of the total hours of direct labor of producing such goods or articles
were made by the blind, as herein defined, shall be offered for sale directly or indirectly as being made by the blind unless such goods or articles were in fact so made by the blind as herein defined.

**P03** Any violation of this section is a misdemeanor, punishable by a fine of not more than one thousand dollars ($1,000) or imprisonment in the county jail for not more than one year, or by both the fine and imprisonment, and any such violation or threatened violation shall be actionable under Section 17535 of this chapter.
-/

/-!
## Choices made where the text is open

- P02 literally covers only goods without a 75 percent label. A labelled item offered as blind-made with under 75 percent blind labor is treated as a violation too, because a label that says so counts as an indication under P01. Please confirm.
- Goods with zero total direct labor hours are treated as meeting the 75 percent test, so no violation. The section does not say.
- "Made by the blind" and "the blind, as herein defined" are not defined in this section. Who counts as blind is left to a person.
- Imprisonment, the Section 17535 action, and "threatened violation" are not modelled.
- Goods offered as blind-made that carry a "75 percent" label but where the blind did less than 75 percent of the labor, and that are not otherwise flagged as indicated by label: P02 excludes labeled goods, and P01 depends on whether that label counts as an indication.
- Whether P02 requires the offer to be in this state (the P02 text does not say "in this state").
- Goods with zero total direct labor hours.
-/

/-!
## Points a checker marked as unclear or missing

- with zero total direct labor hours the 75 percent test is treated as met (vacuous), so no violation. The words do not settle a zero-hour case.
- P02 lacks the words 'in this state'; the code applies its in-state flag to P02 too. Reading the section as limited to sales in California is fair.
-/

namespace CaliforniaLaw.BPC.S17522

/-- Goods delivered or offered for sale in this state. -/
structure Case where
  /-- The goods are delivered or offered for sale in this state (P01). -/
  forSaleInState : Bool := true
  /-- A label, symbol, trade name or manufacturer name indicates the goods are made by blind
  workers (P01). -/
  indicatedBlindMadeByLabelEtc : Bool := false
  /-- The goods are offered for sale directly or indirectly as being made by the blind (P02). -/
  offeredAsBlindMade : Bool := false
  /-- The goods carry a label, symbol or printed matter stating at least 75 percent of direct labor
  hours were by the blind (P02). -/
  hasSeventyFivePercentLabel : Bool := false
  /-- Total hours of direct labor of producing the goods (P01, P02). -/
  totalDirectLaborHours : Nat := 0
  /-- Hours of that direct labor performed by the blind (P01, P02). -/
  blindDirectLaborHours : Nat := 0
  deriving DecidableEq, Repr

-- "at least 75 percent of the total hours of direct labor ... shall have been performed by the
-- blind" (P01). Integer test: 75 * total <= 100 * blind. Zero total counts as met (see questions).
def enoughBlind (c : Case) : Bool :=
  decide (75 * c.totalDirectLaborHours ≤ 100 * c.blindDirectLaborHours)

/-- Whether the sale or offer violates the section: blind-made is indicated or claimed but blind
workers did less than 75 percent of total direct labor hours (P01, P02). -/
-- "No goods or articles which are determined by label, symbol, trade name, or name of the
-- manufacturer to indicate that they are made by blind workers shall be delivered or offered ...
-- for sale in this state unless at least 75 percent of the total hours of direct labor ... shall
-- have been performed by the blind." (P01)
-- "No goods or articles which do not have a label ... indicating that at least 75 percent ... were
-- made by the blind ... shall be offered for sale directly or indirectly as being made by the blind
-- unless such goods or articles were in fact so made by the blind" (P02)
-- Reading: a 75 percent label itself counts as an indication under P01, so any of the three
-- claims plus under 75 percent blind labor is a violation.
def isViolation (c : Case) : Bool :=
  c.forSaleInState
    && (c.indicatedBlindMadeByLabelEtc || c.offeredAsBlindMade || c.hasSeventyFivePercentLabel)
    && !enoughBlind c

/-- Maximum fine in cents for a violation (P03): 100000 if a violation, else 0. Does not cover
imprisonment (up to one year) or the Section 17535 action. -/
-- "punishable by a fine of not more than one thousand dollars ($1,000)" (P03)
def maxFineCents (c : Case) : Nat :=
  if isViolation c then 100000 else 0

#guard isViolation { indicatedBlindMadeByLabelEtc := true, totalDirectLaborHours := 100, blindDirectLaborHours := 75 } == false
#guard isViolation { indicatedBlindMadeByLabelEtc := true, totalDirectLaborHours := 100, blindDirectLaborHours := 74 } == true
#guard isViolation { indicatedBlindMadeByLabelEtc := true, totalDirectLaborHours := 100, blindDirectLaborHours := 76 } == false
#guard isViolation { offeredAsBlindMade := true, totalDirectLaborHours := 100, blindDirectLaborHours := 50 } == true
#guard isViolation { offeredAsBlindMade := true, totalDirectLaborHours := 4, blindDirectLaborHours := 3 } == false
#guard isViolation { offeredAsBlindMade := true, totalDirectLaborHours := 4, blindDirectLaborHours := 2 } == true
#guard isViolation { hasSeventyFivePercentLabel := true, totalDirectLaborHours := 100, blindDirectLaborHours := 10 } == true
#guard isViolation { totalDirectLaborHours := 100, blindDirectLaborHours := 0 } == false
#guard isViolation { forSaleInState := false, offeredAsBlindMade := true, totalDirectLaborHours := 100 } == false
#guard isViolation { offeredAsBlindMade := true } == false
#guard maxFineCents { offeredAsBlindMade := true, totalDirectLaborHours := 100 } == 100000
#guard maxFineCents { totalDirectLaborHours := 100 } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- labeled blind-made, 74 of 100 (P01): below 75 percent
#guard (isViolation {indicatedBlindMadeByLabelEtc := true, totalDirectLaborHours := 100, blindDirectLaborHours := 74} == true)

-- labeled blind-made, 75 of 100 (P01): at least 75 percent
#guard (isViolation {indicatedBlindMadeByLabelEtc := true, totalDirectLaborHours := 100, blindDirectLaborHours := 75} == false)

-- labeled blind-made, 76 of 100 (P01): over 75 percent
#guard (isViolation {indicatedBlindMadeByLabelEtc := true, totalDirectLaborHours := 100, blindDirectLaborHours := 76} == false)

-- labeled, 3 of 4 hours (P01): exactly 75 percent
#guard (isViolation {indicatedBlindMadeByLabelEtc := true, totalDirectLaborHours := 4, blindDirectLaborHours := 3} == false)

-- labeled, 2 of 3 hours (P01): 66.7 percent, under 75
#guard (isViolation {indicatedBlindMadeByLabelEtc := true, totalDirectLaborHours := 3, blindDirectLaborHours := 2} == true)

-- labeled, 149 of 200 (P01): 74.5 percent
#guard (isViolation {indicatedBlindMadeByLabelEtc := true, totalDirectLaborHours := 200, blindDirectLaborHours := 149} == true)

-- labeled, 150 of 200 (P01): exactly 75 percent
#guard (isViolation {indicatedBlindMadeByLabelEtc := true, totalDirectLaborHours := 200, blindDirectLaborHours := 150} == false)

-- labeled, no blind labor (P01): 0 percent
#guard (isViolation {indicatedBlindMadeByLabelEtc := true, totalDirectLaborHours := 100, blindDirectLaborHours := 0} == true)

-- labeled, not for sale in state (P01): P01 covers only delivery or sale in this state
#guard (isViolation {forSaleInState := false, indicatedBlindMadeByLabelEtc := true, totalDirectLaborHours := 100, blindDirectLaborHours := 50} == false)

-- no blind claim at all (P01 P02): no indication or claim of blind-made
#guard (isViolation {totalDirectLaborHours := 100, blindDirectLaborHours := 0} == false)

-- offered as blind-made, no label, 74 of 100 (P02): not in fact made by the blind as defined
#guard (isViolation {offeredAsBlindMade := true, hasSeventyFivePercentLabel := false, totalDirectLaborHours := 100, blindDirectLaborHours := 74} == true)

-- offered as blind-made, no label, 75 of 100 (P02): in fact so made
#guard (isViolation {offeredAsBlindMade := true, hasSeventyFivePercentLabel := false, totalDirectLaborHours := 100, blindDirectLaborHours := 75} == false)

-- offered as blind-made, no label, 76 of 100 (P02): in fact so made
#guard (isViolation {offeredAsBlindMade := true, hasSeventyFivePercentLabel := false, totalDirectLaborHours := 100, blindDirectLaborHours := 76} == false)

-- fine, labeled 74 of 100 (P01 P03): violation, fine up to $1,000
#guard (maxFineCents {indicatedBlindMadeByLabelEtc := true, totalDirectLaborHours := 100, blindDirectLaborHours := 74} == 100000)

-- fine, labeled 75 of 100 (P01 P03): no violation
#guard (maxFineCents {indicatedBlindMadeByLabelEtc := true, totalDirectLaborHours := 100, blindDirectLaborHours := 75} == 0)

-- fine, offered unlabeled 0 of 10 (P02 P03): violation of P02
#guard (maxFineCents {offeredAsBlindMade := true, totalDirectLaborHours := 10, blindDirectLaborHours := 0} == 100000)

end CaliforniaLaw.BPC.S17522
