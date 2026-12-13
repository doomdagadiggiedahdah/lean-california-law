/-!
# Penal Code § 490.2

Status: **passed**

## The law

Amended November 8, 2016, by initiative Proposition 63, Sec. 11.1. Note: This section was added on Nov. 4, 2014, by initiative Prop. 47.. In force from between 2016-11-08 and 2016-12-28 (exact day not in files).

**P01** (a) Notwithstanding Section 487 or any other provision of law defining grand theft, obtaining any property by theft where the value of the money, labor, real or personal property taken does not exceed nine hundred fifty dollars
($950) shall be considered petty theft and shall be punished as a misdemeanor, except that such person may instead be punished pursuant to subdivision (h) of Section 1170 if that person has one or more prior convictions for an offense specified in clause (iv) of subparagraph (C) of paragraph (2) of subdivision (e) of Section 667 or for an offense requiring registration pursuant to subdivision (c) of Section 290.

**P02** (b) This section shall not be applicable to any theft that may be charged as an infraction pursuant to any other provision of law.

**P03** (c) This section shall not apply to theft of a firearm.
-/

/-!
## Choices made where the text is open

- P01: "may instead be punished" under 1170(h) is a court/prosecutor choice; I only report that the option is open (pettyMisdemeanorOrSec1170h), not that it is used.
- P01: "or" between the two prior-conviction kinds read as either one is enough.
- P02/P03: read as overriding the 1170(h) option, so an infraction-chargeable or firearm theft with a listed prior is sectionNotApplicable. Please confirm.
- P01: "Notwithstanding Section 487" is not modelled beyond the $950 test; a firearm theft or other special-category theft is handled only via P03.
- Header: no missing fact found. The section text carries no exact in-force date (between 2016-11-08 and 2016-12-28), which does not affect the rule.
-/

namespace CaliforniaLaw.PEN.S490_2

/-- One theft, as described for California Penal Code section 490.2.
    The case is assumed to be an act of obtaining property by theft. -/
structure Case where
  /-- P01(a): total value of the money, labor, real or personal property taken,
      in US cents (so $950 = 95000). -/
  valueCents : Nat := 0
  /-- P01(a): the person has one or more prior convictions for an offense specified in
      clause (iv) of subparagraph (C) of paragraph (2) of subdivision (e) of Section 667.
      Yes/no; the content of that clause is decided elsewhere. -/
  priorSec667e2Civ : Bool := false
  /-- P01(a): the person has one or more prior convictions for an offense requiring
      registration under subdivision (c) of Section 290. Yes/no; decided elsewhere.
      This is a separate condition from `priorSec667e2Civ`. -/
  priorSec290cRegistrable : Bool := false
  /-- P02: the theft may be charged as an infraction under some other provision of law
      (other than this section). Yes/no. -/
  chargeableAsInfractionElsewhere : Bool := false
  /-- P03: the theft is theft of a firearm. Yes/no. -/
  theftOfFirearm : Bool := false
  deriving DecidableEq, Repr

/-- What section 490.2 says about the theft. -/
inductive Treatment where
  /-- Section 490.2 applies: the theft is petty theft, punished as a misdemeanor only
      (P01(a)); no 1170(h) option arises. -/
  | pettyMisdemeanorOnly
  /-- Section 490.2 applies: the theft is petty theft punished as a misdemeanor, but the
      person MAY instead be punished under subdivision (h) of Section 1170 (P01(a)). -/
  | pettyMisdemeanorOrSec1170h
  /-- Section 490.2 does not apply (value over $950 (P01), infraction-chargeable (P02),
      or firearm theft (P03)); this section gives no answer. -/
  | sectionNotApplicable
  deriving DecidableEq, Repr

/-- How section 490.2 treats this theft: whether it is petty theft punished as a
    misdemeanor (and whether the 1170(h) alternative is open because of a listed prior
    conviction), or whether the section does not apply at all. It does NOT say which
    punishment a court actually imposes, nor what the sentence is, nor how a theft
    outside this section is classified. -/

-- P01(a): "obtaining any property by theft where the value of the money, labor, real or
-- personal property taken does not exceed nine hundred fifty dollars ($950) shall be
-- considered petty theft and shall be punished as a misdemeanor, except that such person
-- may instead be punished pursuant to subdivision (h) of Section 1170 if that person has
-- one or more prior convictions for an offense specified in clause (iv) of subparagraph (C)
-- of paragraph (2) of subdivision (e) of Section 667 or for an offense requiring
-- registration pursuant to subdivision (c) of Section 290."
-- Value at or below 95000 cents qualifies ("does not exceed"). Either prior suffices ("or").
-- P02(b): "This section shall not be applicable to any theft that may be charged as an
-- infraction pursuant to any other provision of law."
-- P03(c): "This section shall not apply to theft of a firearm."
-- Plainest reading: (b) and (c) take the theft out of the section entirely, even for a
-- case with a listed prior. The 1170(h) "may" is reported as the option being open.
def classify (c : Case) : Treatment :=
  if c.theftOfFirearm || c.chargeableAsInfractionElsewhere || decide (c.valueCents > 95000) then
    Treatment.sectionNotApplicable
  else if c.priorSec667e2Civ || c.priorSec290cRegistrable then
    Treatment.pettyMisdemeanorOrSec1170h
  else
    Treatment.pettyMisdemeanorOnly

#guard classify { valueCents := 95000 } == Treatment.pettyMisdemeanorOnly
#guard classify { valueCents := 95001 } == Treatment.sectionNotApplicable
#guard classify { valueCents := 94999 } == Treatment.pettyMisdemeanorOnly
#guard classify { valueCents := 0 } == Treatment.pettyMisdemeanorOnly
#guard classify { valueCents := 95000, priorSec667e2Civ := true } == Treatment.pettyMisdemeanorOrSec1170h
#guard classify { valueCents := 95000, priorSec290cRegistrable := true } == Treatment.pettyMisdemeanorOrSec1170h
#guard classify { valueCents := 95001, priorSec290cRegistrable := true } == Treatment.sectionNotApplicable
#guard classify { valueCents := 100, chargeableAsInfractionElsewhere := true } == Treatment.sectionNotApplicable
#guard classify { valueCents := 100, theftOfFirearm := true } == Treatment.sectionNotApplicable
#guard classify { valueCents := 100, theftOfFirearm := true, priorSec667e2Civ := true } == Treatment.sectionNotApplicable

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- exactly $950, no priors (P01): does not exceed $950: petty theft, misdemeanor
#guard (classify {valueCents := 95000} == Treatment.pettyMisdemeanorOnly)

-- $949.99, no priors (P01): under $950
#guard (classify {valueCents := 94999} == Treatment.pettyMisdemeanorOnly)

-- $950.01, no priors (P01): exceeds $950, section does not cover it
#guard (classify {valueCents := 95001} == Treatment.sectionNotApplicable)

-- zero value (P01): 0 does not exceed $950
#guard (classify {valueCents := 0} == Treatment.pettyMisdemeanorOnly)

-- $100 with 667(e)(2)(C)(iv) prior (P01): listed prior opens 1170(h)
#guard (classify {valueCents := 10000, priorSec667e2Civ := true} == Treatment.pettyMisdemeanorOrSec1170h)

-- $100 with 290(c) prior (P01): registrable prior opens 1170(h)
#guard (classify {valueCents := 10000, priorSec290cRegistrable := true} == Treatment.pettyMisdemeanorOrSec1170h)

-- $100 with both priors (P01): either prior suffices; both still 1170(h) option
#guard (classify {valueCents := 10000, priorSec667e2Civ := true, priorSec290cRegistrable := true} == Treatment.pettyMisdemeanorOrSec1170h)

-- exactly $950 with 667 prior (P01): at limit, prior gives 1170(h) option
#guard (classify {valueCents := 95000, priorSec667e2Civ := true} == Treatment.pettyMisdemeanorOrSec1170h)

-- $949.99 with 290 prior (P01): under limit with prior
#guard (classify {valueCents := 94999, priorSec290cRegistrable := true} == Treatment.pettyMisdemeanorOrSec1170h)

-- $950.01 with 667 prior (P01): over $950; prior does not bring it into section
#guard (classify {valueCents := 95001, priorSec667e2Civ := true} == Treatment.sectionNotApplicable)

-- $950.01 with 290 prior (P01): over $950
#guard (classify {valueCents := 95001, priorSec290cRegistrable := true} == Treatment.sectionNotApplicable)

-- infraction elsewhere, $50 (P01 P02): (b) excludes infraction-chargeable theft
#guard (classify {valueCents := 5000, chargeableAsInfractionElsewhere := true} == Treatment.sectionNotApplicable)

-- infraction elsewhere with prior (P01 P02): (b) overrides 1170(h) option
#guard (classify {valueCents := 5000, chargeableAsInfractionElsewhere := true, priorSec667e2Civ := true} == Treatment.sectionNotApplicable)

-- infraction elsewhere at exactly $950 (P01 P02): (b) exclusion at the limit
#guard (classify {valueCents := 95000, chargeableAsInfractionElsewhere := true} == Treatment.sectionNotApplicable)

-- firearm $200 (P01 P03): (c) excludes firearm theft
#guard (classify {valueCents := 20000, theftOfFirearm := true} == Treatment.sectionNotApplicable)

-- firearm exactly $950 (P01 P03): (c) at limit
#guard (classify {valueCents := 95000, theftOfFirearm := true} == Treatment.sectionNotApplicable)

-- firearm $0.01 with 290 prior (P01 P03): (c) overrides 1170(h) option
#guard (classify {valueCents := 1, theftOfFirearm := true, priorSec290cRegistrable := true} == Treatment.sectionNotApplicable)

-- firearm and infraction (P02 P03): both exclusions apply
#guard (classify {valueCents := 1000, theftOfFirearm := true, chargeableAsInfractionElsewhere := true} == Treatment.sectionNotApplicable)

-- firearm over $950 (P01 P03): over limit and firearm
#guard (classify {valueCents := 100000, theftOfFirearm := true} == Treatment.sectionNotApplicable)

-- no exclusions, $500 not 1170h (P01): 1170(h) only with a listed prior
#guard (classify {valueCents := 50000} != Treatment.pettyMisdemeanorOrSec1170h)

end CaliforniaLaw.PEN.S490_2
