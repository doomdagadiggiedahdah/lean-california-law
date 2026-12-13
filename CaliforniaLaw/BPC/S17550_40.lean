/-!
# Business and Professions Code § 17550.40

Status: **passed**

## The law

Stats. 1994, Ch. 1123, Sec. 3 (AB 918, 1993-94 session). In force from 1995-01-01.

**P01** Each participant is required to comply with the provisions of this article and shall abide by the rules and decisions of the Travel Consumer Restitution Corporation adopted in accordance with this article.
-/

/-!
## Choices made where the text is open

- Who counts as a "participant" is defined elsewhere in the article; the rules take it as a given fact (isParticipant).
- Whether a rule or decision was "adopted in accordance with this article" is taken as a given fact; a person must decide it.
- Dates before 1995-01-01 are treated as not covered (the section was not yet in force).
- Dates before 1995-01-01 (when the section came into force): the section does not say what result applies then.
-/

namespace CaliforniaLaw.BPC.S17550_40

/-- A calendar date. -/
structure Date where
  /-- Year. -/
  year : Nat := 0
  /-- Month 1-12. -/
  month : Nat := 1
  /-- Day 1-31. -/
  day : Nat := 1
  deriving DecidableEq, Repr

/-- One question about a participant's duties. -/
structure Case where
  /-- Date in question. In force from 1995-01-01. -/
  date : Date := {}
  /-- The person is a "participant" under the article (left to the article's definition). -/
  isParticipant : Bool := false
  /-- The rule or decision is of the Travel Consumer Restitution Corporation and was adopted in accordance with the article. -/
  ruleAdoptedInAccordance : Bool := false
  deriving DecidableEq, Repr

/-- Helper: a is on or after b (lexicographic on year, month, day). -/
def dateGe (a b : Date) : Bool :=
  a.year > b.year || (a.year == b.year && (a.month > b.month || (a.month == b.month && a.day >= b.day)))

/-- Helper: the section is in force on the date (from 1995-01-01). -/
def inForce (c : Case) : Bool := dateGe c.date { year := 1995, month := 1, day := 1 }

/-- True if the participant is required to comply with the article. Does NOT cover penalties. -/
/- "Each participant is required to comply with the provisions of this article" -/
def mustComplyWithArticle (c : Case) : Bool :=
  inForce c && c.isParticipant

/-- True if the participant must abide by the particular rule or decision of the Corporation. -/
/- "shall abide by the rules and decisions of the Travel Consumer Restitution Corporation adopted in accordance with this article." -/
def mustAbideByRuleOrDecision (c : Case) : Bool :=
  inForce c && c.isParticipant && c.ruleAdoptedInAccordance

#guard mustComplyWithArticle { date := { year := 1995, month := 1, day := 1 }, isParticipant := true } = true
#guard mustComplyWithArticle { date := { year := 1994, month := 12, day := 31 }, isParticipant := true } = false
#guard mustComplyWithArticle { date := { year := 2000 }, isParticipant := false } = false
#guard mustComplyWithArticle { date := { year := 1995, month := 1, day := 2 }, isParticipant := true } = true
#guard mustAbideByRuleOrDecision { date := { year := 2000 }, isParticipant := true, ruleAdoptedInAccordance := true } = true
#guard mustAbideByRuleOrDecision { date := { year := 2000 }, isParticipant := true, ruleAdoptedInAccordance := false } = false
#guard mustAbideByRuleOrDecision { date := { year := 2000 }, isParticipant := false, ruleAdoptedInAccordance := true } = false
#guard mustAbideByRuleOrDecision { date := { year := 1994, month := 12, day := 31 }, isParticipant := true, ruleAdoptedInAccordance := true } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- participant must comply (P01): each participant must comply
#guard (mustComplyWithArticle {date := {year := 2024, month := 6, day := 1}, isParticipant := true} == true)

-- non-participant (P01): duty is on participants
#guard (mustComplyWithArticle {date := {year := 2024, month := 6, day := 1}, isParticipant := false} == false)

-- participant, rule adopted per article (P01): must abide by rules adopted in accordance
#guard (mustAbideByRuleOrDecision {date := {year := 2024, month := 6, day := 1}, isParticipant := true, ruleAdoptedInAccordance := true} == true)

-- participant, rule not adopted per article (P01): only rules adopted in accordance with article
#guard (mustAbideByRuleOrDecision {date := {year := 2024, month := 6, day := 1}, isParticipant := true, ruleAdoptedInAccordance := false} == false)

-- non-participant, rule adopted (P01): duty is on participants
#guard (mustAbideByRuleOrDecision {date := {year := 2024, month := 6, day := 1}, isParticipant := false, ruleAdoptedInAccordance := true} == false)

-- non-participant, rule not adopted (P01): neither condition
#guard (mustAbideByRuleOrDecision {date := {year := 2024, month := 6, day := 1}} == false)

-- participant comply regardless of rule (P01): article compliance does not depend on rule
#guard (mustComplyWithArticle {date := {year := 2024, month := 6, day := 1}, isParticipant := true, ruleAdoptedInAccordance := false} == true)

-- non-participant comply with rule adopted (P01): duty is on participants
#guard (mustComplyWithArticle {date := {year := 2024, month := 6, day := 1}, isParticipant := false, ruleAdoptedInAccordance := true} == false)

-- in-force day comply (P01): in force from 1995-01-01
#guard (mustComplyWithArticle {date := {year := 1995, month := 1, day := 1}, isParticipant := true} == true)

-- in-force day abide (P01): in force from 1995-01-01
#guard (mustAbideByRuleOrDecision {date := {year := 1995, month := 1, day := 1}, isParticipant := true, ruleAdoptedInAccordance := true} == true)

-- day after in force (P01): in force
#guard (mustAbideByRuleOrDecision {date := {year := 1995, month := 1, day := 2}, isParticipant := true, ruleAdoptedInAccordance := true} == true)

-- later year, not adopted (P01): only rules adopted in accordance
#guard (mustAbideByRuleOrDecision {date := {year := 2030, month := 12, day := 31}, isParticipant := true, ruleAdoptedInAccordance := false} == false)

end CaliforniaLaw.BPC.S17550_40
