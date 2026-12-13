/-!
# Penal Code § 490.4

Status: **passed**

## The law

Stats. 2024, Ch. 171, Sec. 1 (SB 982, 2023-24 session). In force from 2025-01-01.

**P01** (a) A person who commits any of the following acts is guilty of organized retail theft and shall be punished pursuant to subdivision (b):

**P02** (1) Acts in concert with one or more persons to steal merchandise from one or more merchant’s premises or online marketplace with the intent to sell, exchange, or return the merchandise for value.

**P03** (2) Acts in concert with two or more persons to receive, purchase, or possess merchandise described in paragraph (1), knowing or believing it to have been stolen.

**P04** (3) Acts as an agent of another individual or group of individuals to
steal merchandise from one or more merchant’s premises or online marketplaces as part of an organized plan to commit theft.

**P05** (4) Recruits, coordinates, organizes, supervises, directs, manages, or finances another to undertake any of the acts described in paragraph (1) or (2) or any other statute defining theft of merchandise.

**P06** (b) Organized retail theft is punishable as follows:

**P07** (1) If violations of paragraph (1), (2), or (3) of subdivision (a) are committed on two or more separate occasions within a 12-month period, and if the aggregated value of the merchandise stolen, received, purchased, or possessed within that 12-month period exceeds nine hundred fifty dollars ($950), the offense is punishable by imprisonment in a
county jail not exceeding one year or pursuant to subdivision (h) of Section 1170.

**P08** (2) Any other violation of paragraph (1), (2), or (3) of subdivision (a) that is not described in paragraph (1) of this subdivision is punishable by imprisonment in a county jail not exceeding one year.

**P09** (3) A violation of paragraph (4) of subdivision (a) is punishable by imprisonment in a county jail not exceeding one year or pursuant to subdivision (h) of Section 1170.

**P10** (c) For the purpose of determining whether the defendant acted in concert with another person or persons in any proceeding, the trier of fact may consider any competent evidence, including, but not limited to, all of the following:

**P11** (1) The defendant has previously acted in concert with another person or persons in committing acts constituting theft, or any related offense, including any conduct that occurred in counties other than the county of the current offense, if relevant to demonstrate a fact other than the defendant’s disposition to commit the act.

**P12** (2) That the defendant used or possessed an artifice, instrument, container, device, or other article capable of facilitating the removal of merchandise from a retail establishment without paying the purchase price and use of the artifice, instrument, container, or device or other article is part of an organized plan to commit theft.

**P13** (3) The property involved in the offense is of a type or quantity that would not normally be purchased for personal
use or consumption, and the property is intended for resale.

**P14** (d) In a prosecution under this section, the prosecutor shall not be required to charge any other coparticipant of the organized retail theft.

**P15** (e) Upon conviction of an offense under this section, the court shall consider ordering, as a condition of probation, that the defendant stay away from retail establishments with a reasonable nexus to the crime committed.
-/

/-!
## Choices made where the text is open

- (a)(2) covers "merchandise described in paragraph (1)". Does that include paragraph (1)'s intent to sell, exchange or return? Modelled as only stolen merchandise from a merchant or online marketplace, with no intent element for the receiver.
- "within a 12-month period" in (b)(1): modelled as any window running from the date of one qualifying occasion up to but not including the same date a year later. Confirm how the period is measured.
- (b)(1) uses the aggregated value of merchandise "stolen, received, purchased, or possessed"; modelled as the sum of the values of all qualifying (a)(1)-(3) occasions in the window. The values of (a)(4) acts are not counted.
- If a defendant has both an (a)(4) violation and lesser violations, the most severe punishment is returned. The text does not say whether they are punished separately.
- (a)(1)-(3) values are one amount per occasion in the header; whether a single occasion could be split across windows is not addressed.
- Whether two occasions exactly 12 months apart (e.g. 2025-03-01 and 2026-03-01) fall "within a 12-month period".
- Whether the aggregated value in P07 may include merchandise from acts that are not themselves (a)(1)-(3) violations, when two qualifying occasions exist.
- Whether an (a)(3) agent theft requires any number of other persons, beyond being an agent of another individual or group.
-/

/-!
## Points a checker marked as unclear or missing

- P05 '(4) ... any other statute defining theft of merchandise' may reach directing an agent under (a)(3). The code folds this into the single flag directedOthers, so the outcome turns on how the fact is entered.
- P10-P15 (evidence of acting in concert, no duty to charge coparticipants, the probation stay-away condition) are not modeled. None of these change the punishment class.
-/

namespace CaliforniaLaw.PEN.S490_4

/-- A calendar date. -/
structure Date where
  /-- Year. -/
  year : Nat := 0
  /-- Month, 1-12. -/
  month : Nat := 1
  /-- Day of month. -/
  day : Nat := 1
  deriving DecidableEq, Repr

/-- Which paragraph of subdivision (a) the act is charged under. -/
inductive Kind where
  /-- Acting in concert to steal merchandise with intent to sell, exchange or return for value (P02). -/
  | stealInConcert
  /-- Acting in concert with two or more persons to receive, purchase or possess such merchandise knowing or believing it stolen (P03). -/
  | receiveInConcert
  /-- Acting as an agent of another to steal as part of an organized plan (P04). -/
  | agentTheft
  /-- Recruiting, coordinating, organizing, supervising, directing, managing or financing another to commit the acts in (a)(1), (a)(2) or any other theft-of-merchandise statute (P05). -/
  | recruitOrganize
  deriving DecidableEq, Repr

/-- One act (one occasion) by the defendant. -/
structure Act where
  /-- Which kind of act (P02-P05). -/
  kind : Kind := Kind.stealInConcert
  /-- Date of the occasion (P07). -/
  date : Date := {}
  /-- Value in cents of merchandise stolen, received, purchased or possessed on this occasion (P07). -/
  valueCents : Nat := 0
  /-- Number of other persons the defendant acted in concert with (P02: at least 1; P03: at least 2). -/
  personsActedWith : Nat := 0
  /-- True if intent to sell, exchange or return the merchandise for value (P02). -/
  intentToSellExchangeReturn : Bool := false
  /-- True if the defendant knew or believed the merchandise was stolen (P03). -/
  knewOrBelievedStolen : Bool := false
  /-- True if stealing was as an agent of another individual or group as part of an organized plan (P04). -/
  agentOfOrganizedPlan : Bool := false
  /-- True if merchandise was stolen from a merchant's premises or an online marketplace (P02, P04). -/
  fromMerchantOrOnlineMarketplace : Bool := true
  /-- True if the defendant recruited, coordinated, organized, supervised, directed, managed or financed another to commit such acts (P05). -/
  directedOthers : Bool := false
  deriving DecidableEq, Repr

/-- The defendant's conduct. -/
structure Case where
  /-- All the defendant's acts, each entry being one separate occasion (P07). -/
  acts : List Act := []
  deriving DecidableEq, Repr

/-- Punishment result. -/
inductive Punishment where
  /-- No organized retail theft offense is made out. -/
  | noOffense
  /-- County jail not exceeding one year (P08). -/
  | countyJailUpToOneYear
  /-- County jail not exceeding one year or under Section 1170(h) (P07, P09). -/
  | countyJailOrSection1170h
  deriving DecidableEq, Repr

/-- Whether one act is a violation of paragraph (1), (2) or (3) of subdivision (a). -/
/- (a)(1) "Acts in concert with one or more persons to steal merchandise from one or more
   merchant's premises or online marketplace with the intent to sell, exchange, or return the
   merchandise for value."
   (a)(2) "Acts in concert with two or more persons to receive, purchase, or possess merchandise
   described in paragraph (1), knowing or believing it to have been stolen."
   (a)(3) "Acts as an agent of another individual or group of individuals to steal merchandise
   from one or more merchant's premises or online marketplaces as part of an organized plan to
   commit theft."
   Reading chosen for (a)(2): "merchandise described in paragraph (1)" means merchandise from a
   merchant's premises or online marketplace; the intent to sell is not required of a receiver. -/
def violatesPara123 (a : Act) : Bool :=
  match a.kind with
  | Kind.stealInConcert =>
      decide (1 ≤ a.personsActedWith) && a.intentToSellExchangeReturn && a.fromMerchantOrOnlineMarketplace
  | Kind.receiveInConcert =>
      decide (2 ≤ a.personsActedWith) && a.knewOrBelievedStolen && a.fromMerchantOrOnlineMarketplace
  | Kind.agentTheft =>
      a.agentOfOrganizedPlan && a.fromMerchantOrOnlineMarketplace
  | Kind.recruitOrganize => false

/-- (a)(4) violation. -/
/- (a)(4) "Recruits, coordinates, organizes, supervises, directs, manages, or finances another to
   undertake any of the acts described in paragraph (1) or (2) or any other statute defining
   theft of merchandise." -/
def violatesPara4 (a : Act) : Bool :=
  match a.kind with
  | Kind.recruitOrganize => a.directedOthers
  | _ => false

/-- Date as a sortable number. -/
def dateKey (d : Date) : Nat := d.year * 10000 + d.month * 100 + d.day

/-- Acts in the 12-month window that starts on the date of `s` (from s's date up to, but not
including, the same calendar date one year later). -/
def windowActs (qs : List Act) (s : Act) : List Act :=
  qs.filter (fun a => decide (dateKey s.date ≤ dateKey a.date) && decide (dateKey a.date < dateKey s.date + 10000))

/-- Sum of values in cents. -/
def sumValue (l : List Act) : Nat := l.foldl (fun n a => n + a.valueCents) 0

/-- True if some 12-month window holds two or more qualifying occasions with total value over 95000 cents. -/
def aggregatedOver950 (qs : List Act) : Bool :=
  qs.any (fun s => decide (2 ≤ (windowActs qs s).length) && decide (95000 < sumValue (windowActs qs s)))

/-- The most severe punishment applicable: P07 (qualifying (a)(1)-(3) acts on two or more separate occasions within a 12-month period with aggregate value over 95000 cents), P08 (any other (a)(1)-(3) violation), P09 ((a)(4) violation). Does NOT cover probation stay-away conditions (P15) or the evidence rules in (c). -/
/- (b)(1) "If violations of paragraph (1), (2), or (3) of subdivision (a) are committed on two or
   more separate occasions within a 12-month period, and if the aggregated value of the
   merchandise stolen, received, purchased, or possessed within that 12-month period exceeds nine
   hundred fifty dollars ($950), the offense is punishable by imprisonment in a county jail not
   exceeding one year or pursuant to subdivision (h) of Section 1170."
   (b)(2) "Any other violation of paragraph (1), (2), or (3) ... is punishable by imprisonment in
   a county jail not exceeding one year."
   (b)(3) "A violation of paragraph (4) of subdivision (a) is punishable by imprisonment in a
   county jail not exceeding one year or pursuant to subdivision (h) of Section 1170." -/
def punishment (c : Case) : Punishment :=
  let qs := c.acts.filter violatesPara123
  if aggregatedOver950 qs || c.acts.any violatesPara4 then Punishment.countyJailOrSection1170h
  else if !qs.isEmpty then Punishment.countyJailUpToOneYear
  else Punishment.noOffense

/-- Helper for tests: a qualifying (a)(1) theft on a date with a value in cents. -/
def theft (y m d v : Nat) : Act :=
  { kind := Kind.stealInConcert, date := { year := y, month := m, day := d }, valueCents := v,
    personsActedWith := 1, intentToSellExchangeReturn := true }

-- Tests
#guard punishment ({} : Case) == Punishment.noOffense
#guard punishment ({ acts := [theft 2025 1 1 100000] } : Case) == Punishment.countyJailUpToOneYear
-- aggregate exactly 95000 does not exceed; one more cent does
#guard punishment ({ acts := [theft 2025 1 1 47500, theft 2025 6 1 47500] } : Case) == Punishment.countyJailUpToOneYear
#guard punishment ({ acts := [theft 2025 1 1 47501, theft 2025 6 1 47500] } : Case) == Punishment.countyJailOrSection1170h
-- window boundary: 2025-12-31 is inside the year starting 2025-01-01; 2026-01-01 is outside
#guard punishment ({ acts := [theft 2025 1 1 50000, theft 2025 12 31 50000] } : Case) == Punishment.countyJailOrSection1170h
#guard punishment ({ acts := [theft 2025 1 1 50000, theft 2026 1 1 50000] } : Case) == Punishment.countyJailUpToOneYear
-- one occasion alone, however large, is not enough for (b)(1)
#guard punishment ({ acts := [theft 2025 1 1 500000] } : Case) == Punishment.countyJailUpToOneYear
-- no persons acted with: not a violation
#guard punishment ({ acts := [{ kind := Kind.stealInConcert, personsActedWith := 0, intentToSellExchangeReturn := true }] } : Case) == Punishment.noOffense
-- receiving needs two or more others
#guard punishment ({ acts := [{ kind := Kind.receiveInConcert, personsActedWith := 1, knewOrBelievedStolen := true }] } : Case) == Punishment.noOffense
#guard punishment ({ acts := [{ kind := Kind.receiveInConcert, personsActedWith := 2, knewOrBelievedStolen := true }] } : Case) == Punishment.countyJailUpToOneYear
-- agent theft
#guard punishment ({ acts := [{ kind := Kind.agentTheft, agentOfOrganizedPlan := true }] } : Case) == Punishment.countyJailUpToOneYear
-- recruiting
#guard punishment ({ acts := [{ kind := Kind.recruitOrganize, directedOthers := true }] } : Case) == Punishment.countyJailOrSection1170h
#guard punishment ({ acts := [{ kind := Kind.recruitOrganize, directedOthers := false }] } : Case) == Punishment.noOffense

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- no acts (P01): nothing done
#guard (punishment {acts := []} == Punishment.noOffense)

-- single steal in concert with 1 (P02 P08): one or more persons; single occasion
#guard (punishment {acts := [{kind := Kind.stealInConcert, date := {year := 2025, month := 3, day := 1}, valueCents := 10000, personsActedWith := 1, intentToSellExchangeReturn := true}]} == Punishment.countyJailUpToOneYear)

-- steal alone (0 others) (P02): needs at least one other person
#guard (punishment {acts := [{kind := Kind.stealInConcert, date := {year := 2025, month := 3, day := 1}, valueCents := 10000, personsActedWith := 0, intentToSellExchangeReturn := true}]} == Punishment.noOffense)

-- steal in concert without intent (P02): intent to sell/exchange/return required
#guard (punishment {acts := [{kind := Kind.stealInConcert, date := {year := 2025, month := 3, day := 1}, valueCents := 10000, personsActedWith := 2, intentToSellExchangeReturn := false}]} == Punishment.noOffense)

-- steal not from merchant or online marketplace (P02): must be from merchant premises or online marketplace
#guard (punishment {acts := [{kind := Kind.stealInConcert, date := {year := 2025, month := 3, day := 1}, valueCents := 10000, personsActedWith := 2, intentToSellExchangeReturn := true, fromMerchantOrOnlineMarketplace := false}]} == Punishment.noOffense)

-- receive with 1 other (P03): two or more persons required
#guard (punishment {acts := [{kind := Kind.receiveInConcert, date := {year := 2025, month := 3, day := 1}, valueCents := 10000, personsActedWith := 1, knewOrBelievedStolen := true}]} == Punishment.noOffense)

-- receive with 2 others (P03 P08): two persons, knowing
#guard (punishment {acts := [{kind := Kind.receiveInConcert, date := {year := 2025, month := 3, day := 1}, valueCents := 10000, personsActedWith := 2, knewOrBelievedStolen := true}]} == Punishment.countyJailUpToOneYear)

-- receive with 2 others, not knowing (P03): knowledge or belief required
#guard (punishment {acts := [{kind := Kind.receiveInConcert, date := {year := 2025, month := 3, day := 1}, valueCents := 10000, personsActedWith := 2, knewOrBelievedStolen := false}]} == Punishment.noOffense)

-- agent theft (P04 P08): (a)(3) single occasion
#guard (punishment {acts := [{kind := Kind.agentTheft, date := {year := 2025, month := 3, day := 1}, valueCents := 10000, agentOfOrganizedPlan := true}]} == Punishment.countyJailUpToOneYear)

-- recruiter (P05 P09): (a)(4) punishable under 1170(h)
#guard (punishment {acts := [{kind := Kind.recruitOrganize, date := {year := 2025, month := 3, day := 1}, directedOthers := true}]} == Punishment.countyJailOrSection1170h)

-- recruit kind but did not direct (P05): no recruiting/directing
#guard (punishment {acts := [{kind := Kind.recruitOrganize, date := {year := 2025, month := 3, day := 1}, directedOthers := false}]} == Punishment.noOffense)

-- single act over $950 (P07 P08): P07 needs two or more occasions
#guard (punishment {acts := [{kind := Kind.stealInConcert, date := {year := 2025, month := 3, day := 1}, valueCents := 200000, personsActedWith := 1, intentToSellExchangeReturn := true}]} == Punishment.countyJailUpToOneYear)

-- two occasions total exactly $950 (P07 P08): 95000 does not exceed $950
#guard (punishment {acts := [{kind := Kind.stealInConcert, date := {year := 2025, month := 3, day := 1}, valueCents := 47500, personsActedWith := 1, intentToSellExchangeReturn := true}, {kind := Kind.stealInConcert, date := {year := 2025, month := 6, day := 1}, valueCents := 47500, personsActedWith := 1, intentToSellExchangeReturn := true}]} == Punishment.countyJailUpToOneYear)

-- two occasions total $950.01 (P07): 95001 exceeds 95000, within 12 months
#guard (punishment {acts := [{kind := Kind.stealInConcert, date := {year := 2025, month := 3, day := 1}, valueCents := 47500, personsActedWith := 1, intentToSellExchangeReturn := true}, {kind := Kind.stealInConcert, date := {year := 2025, month := 6, day := 1}, valueCents := 47501, personsActedWith := 1, intentToSellExchangeReturn := true}]} == Punishment.countyJailOrSection1170h)

-- two occasions 17 months apart (P07 P08): not within a 12-month period; each alone under P08
#guard (punishment {acts := [{kind := Kind.stealInConcert, date := {year := 2025, month := 1, day := 1}, valueCents := 60000, personsActedWith := 1, intentToSellExchangeReturn := true}, {kind := Kind.stealInConcert, date := {year := 2026, month := 6, day := 1}, valueCents := 60000, personsActedWith := 1, intentToSellExchangeReturn := true}]} == Punishment.countyJailUpToOneYear)

-- steal + receive mixed within months (P02 P03 P07): two (a)(1)-(3) violations, 100000 > 95000
#guard (punishment {acts := [{kind := Kind.stealInConcert, date := {year := 2025, month := 2, day := 1}, valueCents := 50000, personsActedWith := 1, intentToSellExchangeReturn := true}, {kind := Kind.receiveInConcert, date := {year := 2025, month := 4, day := 1}, valueCents := 50000, personsActedWith := 2, knewOrBelievedStolen := true}]} == Punishment.countyJailOrSection1170h)

-- three occasions 40000 each (P07): 120000 aggregated within 12 months
#guard (punishment {acts := [{kind := Kind.agentTheft, date := {year := 2025, month := 1, day := 10}, valueCents := 40000, agentOfOrganizedPlan := true}, {kind := Kind.agentTheft, date := {year := 2025, month := 2, day := 10}, valueCents := 40000, agentOfOrganizedPlan := true}, {kind := Kind.agentTheft, date := {year := 2025, month := 3, day := 10}, valueCents := 40000, agentOfOrganizedPlan := true}]} == Punishment.countyJailOrSection1170h)

-- one qualifying + one non-qualifying high value (P07 P08): only one occasion of a violation
#guard (punishment {acts := [{kind := Kind.stealInConcert, date := {year := 2025, month := 2, day := 1}, valueCents := 1000, personsActedWith := 1, intentToSellExchangeReturn := true}, {kind := Kind.stealInConcert, date := {year := 2025, month := 4, day := 1}, valueCents := 200000, personsActedWith := 0, intentToSellExchangeReturn := true}]} == Punishment.countyJailUpToOneYear)

-- recruiter plus one small theft (P08 P09): most severe applicable is P09
#guard (punishment {acts := [{kind := Kind.stealInConcert, date := {year := 2025, month := 2, day := 1}, valueCents := 1000, personsActedWith := 1, intentToSellExchangeReturn := true}, {kind := Kind.recruitOrganize, date := {year := 2025, month := 4, day := 1}, directedOthers := true}]} == Punishment.countyJailOrSection1170h)

end CaliforniaLaw.PEN.S490_4
