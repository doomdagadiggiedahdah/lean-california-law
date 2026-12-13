/-!
# Penal Code § 490.7

Status: **passed**

## The law

Stats. 2006, Ch. 228, Sec. 2 (AB 2612, 2005-06 session). In force from 2007-01-01.

**P01** (a) The Legislature finds that free newspapers provide a key source of information to the public, in many cases providing an important alternative to the news and ideas expressed in other local media sources.

**P02** The Legislature further finds that the unauthorized taking of multiple copies of free newspapers, whether done to sell them to recycling centers, to injure a business competitor, to deprive others of the opportunity to read them, or for any other reason, injures the rights of readers, writers, publishers, and advertisers, and impoverishes
the marketplace of ideas in California.

**P03** (b) No person shall take more than twenty-five (25) copies of the current issue of a free or complimentary newspaper if done with the intent to do one or more of the following:

**P04** (1) Recycle the newspapers for cash or other payment.

**P05** (2) Sell or barter the newspaper.

**P06** (3) Deprive others of the opportunity to read or enjoy the newspaper.

**P07** (4) Harm a business competitor.

**P08** (c) This section does not apply to the owner or operator of the newsrack in which the copies are placed, the owner or operator of the property on which the newsrack is placed, the publisher, the printer, the distributor, the
deliverer of the newspaper, or to any advertiser in that issue, or to any other person who has the express permission to do so from any of these entities.

**P09** (d) Any newspaper publisher may provide express permission to take more than twenty-five (25) copies of the current issue of a free or complimentary newspaper by indicating on the newsrack or in the newspaper itself, that people may take a greater number of copies if they wish.

**P10** (e) A first violation of subdivision (b) shall be an infraction punishable by a fine not exceeding two hundred fifty dollars ($250).

**P11** A second or subsequent violation shall be punishable as an infraction or a misdemeanor.

**P12** A misdemeanor conviction under this section is punishable by a fine not exceeding five hundred dollars ($500), imprisonment of up to 10 days in a county jail, or by both that fine and imprisonment.

**P13** The court may order community service in
lieu of the punishment otherwise provided for an infraction or misdemeanor in the amount of 20 hours for an infraction, and 40 hours for a misdemeanor.

**P14** A misdemeanor conviction under this section shall not constitute a conviction for petty theft.

**P15** (f) This section shall not be construed to repeal, modify, or weaken any existing legal prohibitions against the taking of private property.

**P16** (g) For purposes of this section, an issue is current if no more than half of the period of time until the distribution of the next issue has passed.
-/

/-!
## Choices made where the text is open

- P09: a publisher's indication that "people may take a greater number of copies" is read as permitting everyone to take any number. Does it set a higher cap or only apply to some people?
- P08 says "any of these entities" gives permission; the exempt-entity list includes advertisers "in that issue". Both are taken as given Bool facts.
- P11: a misdemeanor is only possible on a second or later violation (priorViolations > 0). If convictedAsMisdemeanor is true with no prior violations, I treat it as a first-violation infraction.
- P16: "no more than half of the period" is read as elapsed*2 <= total period (exactly half is still current). The header says minutesSinceCurrentIssueDistributed is measured from distribution of the issue; the doc text says "previous issue's", which I read as the same thing.
- P03: copies counted per case (one taking); whether several takings add up is not decided.
- P12/P13: community service in lieu of punishment is not modelled.
- Maximum fine for a second or subsequent violation punished as an infraction: the section sets $250 only for a "first violation" and is silent on the fine for a later infraction.
- How "current" works when minutesUntilNextIssue is 0.
-/

/-!
## Points a checker marked as unclear or missing

- P11 makes a second violation punishable as an infraction but sets no infraction fine for it. P10's $250 cap is stated only for a first violation. The code applies $250 to second infractions, which is a fair reading.
- P09's publisher indication is treated as permission for everyone with no cap on copies, which follows the text.
- P13's community-service alternative (20 or 40 hours) and P14 (not a petty-theft conviction) are not modelled.
-/

namespace CaliforniaLaw.PEN.S490_7

/-- Facts about one person's taking of free newspapers (PEN 490.7). -/
structure Case where
  /-- Number of copies taken of the issue (P03). -/
  copiesTaken : Nat := 0
  /-- The newspaper is a free or complimentary newspaper (P03). -/
  isFreeNewspaper : Bool := true
  /-- Minutes since the previous issue's distribution that have passed when copies were taken, relative to the next issue (P16). -/
  minutesSinceCurrentIssueDistributed : Nat := 0
  /-- Minutes from distribution of the issue until distribution of the next issue (P16). -/
  minutesUntilNextIssue : Nat := 1
  /-- Intent to recycle the newspapers for cash or other payment (P04). -/
  intentRecycleForPayment : Bool := false
  /-- Intent to sell or barter the newspapers (P05). -/
  intentSellOrBarter : Bool := false
  /-- Intent to deprive others of the opportunity to read or enjoy the newspaper (P06). -/
  intentDeprive : Bool := false
  /-- Intent to harm a business competitor (P07). -/
  intentHarmCompetitor : Bool := false
  /-- Person is owner or operator of the newsrack, owner or operator of the property, publisher, printer, distributor, deliverer, or an advertiser in that issue (P08). -/
  isExemptEntity : Bool := false
  /-- Person has express permission from any such entity (P08). -/
  hasExpressPermission : Bool := false
  /-- Publisher indicated on the newsrack or in the newspaper that people may take a greater number of copies (P09). -/
  publisherAllowsMoreCopies : Bool := false
  /-- Number of earlier violations of this section by the person (P10, P11). -/
  priorViolations : Nat := 0
  /-- For a second or later violation, the person is convicted of a misdemeanor rather than an infraction (P11, P12). -/
  convictedAsMisdemeanor : Bool := false
  deriving DecidableEq, Repr

-- "an issue is current if no more than half of the period of time until the distribution of the
-- next issue has passed."  Elapsed <= half of the period, i.e. 2 * elapsed <= period.
def isCurrentIssue (c : Case) : Bool :=
  2 * c.minutesSinceCurrentIssueDistributed ≤ c.minutesUntilNextIssue

/-- True iff the conduct violates subdivision (b): more than 25 copies of the current issue of a free newspaper, with at least one listed intent, and no exemption or permission (P03-P09, P16). -/
-- "No person shall take more than twenty-five (25) copies of the current issue of a free or
-- complimentary newspaper if done with the intent to do one or more of the following: (1) Recycle
-- the newspapers for cash or other payment. (2) Sell or barter the newspaper. (3) Deprive others of
-- the opportunity to read or enjoy the newspaper. (4) Harm a business competitor."
-- "(c) This section does not apply to the owner or operator of the newsrack ... or to any other
-- person who has the express permission to do so from any of these entities."
-- "(d) Any newspaper publisher may provide express permission to take more than twenty-five (25)
-- copies ... by indicating on the newsrack or in the newspaper itself, that people may take a
-- greater number of copies if they wish."
-- Plainest reading: a publisher indication permits everyone, with no cap on the number.
def isViolation (c : Case) : Bool :=
  c.isFreeNewspaper && decide (c.copiesTaken > 25) && isCurrentIssue c
    && (c.intentRecycleForPayment || c.intentSellOrBarter || c.intentDeprive || c.intentHarmCompetitor)
    && !c.isExemptEntity && !c.hasExpressPermission && !c.publisherAllowsMoreCopies

/-- Maximum fine in whole cents for this violation: 25000 for a first violation or infraction, 50000 for a misdemeanor conviction; 0 if no violation. Community service substitution not covered. -/
-- "A first violation of subdivision (b) shall be an infraction punishable by a fine not exceeding
-- two hundred fifty dollars ($250). A second or subsequent violation shall be punishable as an
-- infraction or a misdemeanor. A misdemeanor conviction under this section is punishable by a fine
-- not exceeding five hundred dollars ($500) ..."
def maxFineCents (c : Case) : Nat :=
  if !isViolation c then 0
  else if c.priorViolations > 0 && c.convictedAsMisdemeanor then 50000
  else 25000

/-- Maximum days in county jail: 10 for a misdemeanor conviction, otherwise 0 (P12). Does not cover community service. -/
-- "imprisonment of up to 10 days in a county jail, or by both that fine and imprisonment."
-- A misdemeanor is only possible for a second or subsequent violation.
def maxJailDays (c : Case) : Nat :=
  if isViolation c && c.priorViolations > 0 && c.convictedAsMisdemeanor then 10 else 0

#guard isViolation { copiesTaken := 26, intentSellOrBarter := true } == true
#guard isViolation { copiesTaken := 25, intentSellOrBarter := true } == false
#guard isViolation { copiesTaken := 24, intentSellOrBarter := true } == false
#guard isViolation { copiesTaken := 26 } == false
#guard isViolation { copiesTaken := 26, intentHarmCompetitor := true, isExemptEntity := true } == false
#guard isViolation { copiesTaken := 26, intentDeprive := true, hasExpressPermission := true } == false
#guard isViolation { copiesTaken := 26, intentRecycleForPayment := true, publisherAllowsMoreCopies := true } == false
#guard isViolation { copiesTaken := 26, intentSellOrBarter := true, isFreeNewspaper := false } == false
-- exactly half of the period has passed: still current
#guard isViolation { copiesTaken := 26, intentSellOrBarter := true, minutesSinceCurrentIssueDistributed := 1, minutesUntilNextIssue := 2 } == true
-- just over half: not current
#guard isViolation { copiesTaken := 26, intentSellOrBarter := true, minutesSinceCurrentIssueDistributed := 2, minutesUntilNextIssue := 3 } == false
#guard maxFineCents { copiesTaken := 26, intentSellOrBarter := true } == 25000
#guard maxFineCents { copiesTaken := 26, intentSellOrBarter := true, priorViolations := 1, convictedAsMisdemeanor := true } == 50000
#guard maxFineCents { copiesTaken := 26, intentSellOrBarter := true, priorViolations := 1 } == 25000
#guard maxFineCents { copiesTaken := 25, intentSellOrBarter := true, priorViolations := 1, convictedAsMisdemeanor := true } == 0
#guard maxJailDays { copiesTaken := 26, intentSellOrBarter := true, priorViolations := 1, convictedAsMisdemeanor := true } == 10
#guard maxJailDays { copiesTaken := 26, intentSellOrBarter := true } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- 26 copies to deprive (P03 P06): more than 25 with listed intent
#guard (isViolation {copiesTaken := 26, intentDeprive := true} == true)

-- exactly 25 copies (P03): not more than 25
#guard (isViolation {copiesTaken := 25, intentDeprive := true} == false)

-- 24 copies (P03): not more than 25
#guard (isViolation {copiesTaken := 24, intentSellOrBarter := true} == false)

-- 26 copies no intent (P03): requires one listed intent
#guard (isViolation {copiesTaken := 26} == false)

-- recycle intent (P03 P04): recycle for cash
#guard (isViolation {copiesTaken := 100, intentRecycleForPayment := true} == true)

-- sell intent (P03 P05): sell or barter
#guard (isViolation {copiesTaken := 30, intentSellOrBarter := true} == true)

-- harm competitor intent (P03 P07): harm competitor
#guard (isViolation {copiesTaken := 27, intentHarmCompetitor := true} == true)

-- not a free newspaper (P03): only free or complimentary newspapers
#guard (isViolation {copiesTaken := 26, intentDeprive := true, isFreeNewspaper := false} == false)

-- exactly half the period passed (P03 P16): no more than half passed: still current
#guard (isViolation {copiesTaken := 26, intentDeprive := true, minutesSinceCurrentIssueDistributed := 50, minutesUntilNextIssue := 100} == true)

-- one minute over half (P03 P16): more than half passed: not current
#guard (isViolation {copiesTaken := 26, intentDeprive := true, minutesSinceCurrentIssueDistributed := 51, minutesUntilNextIssue := 100} == false)

-- one minute under half (P03 P16): current
#guard (isViolation {copiesTaken := 26, intentDeprive := true, minutesSinceCurrentIssueDistributed := 49, minutesUntilNextIssue := 100} == true)

-- odd period, 50 of 101 (P16): 50 <= 50.5
#guard (isViolation {copiesTaken := 26, intentDeprive := true, minutesSinceCurrentIssueDistributed := 50, minutesUntilNextIssue := 101} == true)

-- odd period, 51 of 101 (P16): 51 > 50.5
#guard (isViolation {copiesTaken := 26, intentDeprive := true, minutesSinceCurrentIssueDistributed := 51, minutesUntilNextIssue := 101} == false)

-- exempt entity (P08): listed entities exempt
#guard (isViolation {copiesTaken := 26, intentDeprive := true, isExemptEntity := true} == false)

-- express permission (P08): permission from listed entity
#guard (isViolation {copiesTaken := 26, intentRecycleForPayment := true, hasExpressPermission := true} == false)

-- publisher allows more (P09): publisher's indicated permission
#guard (isViolation {copiesTaken := 200, intentSellOrBarter := true, publisherAllowsMoreCopies := true} == false)

-- first violation fine (P10): $250 infraction
#guard (maxFineCents {copiesTaken := 26, intentDeprive := true} == 25000)

-- second violation misdemeanor fine (P11 P12): $500 misdemeanor
#guard (maxFineCents {copiesTaken := 26, intentDeprive := true, priorViolations := 1, convictedAsMisdemeanor := true} == 50000)

-- first violation flagged misdemeanor still infraction (P10): first violation is an infraction
#guard (maxFineCents {copiesTaken := 26, intentDeprive := true, priorViolations := 0, convictedAsMisdemeanor := true} == 25000)

-- no violation no fine (P03 P10): no violation
#guard (maxFineCents {copiesTaken := 25, intentDeprive := true, priorViolations := 3, convictedAsMisdemeanor := true} == 0)

-- misdemeanor jail (P12): up to 10 days
#guard (maxJailDays {copiesTaken := 26, intentDeprive := true, priorViolations := 2, convictedAsMisdemeanor := true} == 10)

-- first violation no jail (P10 P12): first violation is infraction
#guard (maxJailDays {copiesTaken := 26, intentDeprive := true, priorViolations := 0, convictedAsMisdemeanor := true} == 0)

-- second violation infraction no jail (P11 P12): jail only for misdemeanor
#guard (maxJailDays {copiesTaken := 26, intentDeprive := true, priorViolations := 1, convictedAsMisdemeanor := false} == 0)

-- no violation no jail (P03 P12): no intent, no violation
#guard (maxJailDays {copiesTaken := 26, priorViolations := 1, convictedAsMisdemeanor := true} == 0)

end CaliforniaLaw.PEN.S490_7
