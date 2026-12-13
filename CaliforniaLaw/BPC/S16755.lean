/-!
# Business and Professions Code § 16755

Status: **passed**

## The law

Stats. 2025, Ch. 426, Sec. 1 (SB 763, 2025-26 session). In force from 2026-01-01.

**P01** (a) Any violation of this chapter is a conspiracy against trade, and any person who engages in any such conspiracy or takes part therein, or aids or advises in its commission, or who as principal, manager, director, agent, servant or employee, or in any other capacity, knowingly carries out any of the stipulations, purposes, prices, rates, or furnishes any information to assist in carrying out those purposes, or orders thereunder or in pursuance thereof, is punishable, as follows:

**P02** (1) If the violator is a corporation, by a fine of not more than
six million dollars ($6,000,000) or the applicable amount under paragraph (3), whichever is greater.

**P03** (2) If the violator is an individual, by imprisonment pursuant to subdivision (h) of Section 1170 of the Penal Code for one, two, or three years, by imprisonment for not more than one year in a county jail, by a fine of not more than the greater of one million dollars ($1,000,000) and a fine of the applicable amount under paragraph (3), or by both a fine and imprisonment.

**P04** (3) If any
person derives pecuniary gain from a violation of this chapter, or the violation results in pecuniary loss to a person other than the violator, the violator may be fined not more than an amount equal to the amount of the gross gain multiplied by two or an amount equal to the amount of the gross loss multiplied by two, whichever is applicable.

**P05** (b) Any action pursuant to this section may be commenced at any time within four years after the commission of the last act comprising a part of any violation.

**P06** No cause of action barred under existing law on the effective date of the amendment of this section at the 1977–78 Regular Session of the Legislature shall be revived by that amendment.

**P07** (c) All moneys received by any court in payment of any fine or civil penalty imposed
pursuant to this section shall, as soon as practicable after receipt thereof, be deposited with the county treasurer of the county in which the court is situated.

**P08** Amounts so deposited shall be paid as soon as practicable as follows: 100 percent to the Treasurer by warrant of the county auditor drawn upon the requisition of the clerk or judge of said court to be deposited in the Attorney General antitrust account within the General Fund of the State
Treasury, as established under Section 12526 of the Government Code, on order of the Controller if the moneys received resulted from an action initiated and prosecuted by the Attorney General.

**P09** If the action was initiated and prosecuted by a district attorney, then 100 percent shall be paid as soon as practicable to the treasurer of the county in which the prosecution is conducted.

**P10** If the action was initiated and prosecuted jointly by the Attorney General and a district attorney or jointly by more than one district attorney, those amounts shall be paid to the State Treasurer and to the treasurer or treasurers of the county or counties participating in the prosecution in a proportion agreed upon by the agencies jointly prosecuting the case and as approved by the court.
-/

/-!
## Choices made where the text is open

- "Knowingly" is read as applying to both carrying out the purposes and furnishing information (not to engaging, taking part, aiding or advising).
- "One million dollars and a fine of the applicable amount ... the greater of" is read as the greater of $1,000,000 and the P04 amount.
- Other entities (partnerships, LLCs, associations) are not mentioned in P02 or P03; they are read as limited only by the P04 amount, and `some 0` if there is no gain or loss. A person may want to decide whether they should get another cap.
- When both a gain and a loss exist, which is "applicable" is left to the case fact measureIfBoth; the text does not say who chooses.
- The four-year period is read as ending on the same calendar date four years after the last act (Feb 29 edge not handled specially).
- P06 is read as a fact supplied by the case (barredBefore1978Amendment); the amendment's effective date is not in the files.
- Imprisonment under P03 is not modelled; the fine is "not more than" so no minimum is set.
- P07 deposit to the county treasurer is not separately modelled; only the final recipient by prosecutor is.
- The header has no fact for the case where the money is a civil penalty versus a criminal fine; both are treated the same.
- An action commenced exactly on the fourth anniversary of the last act (e.g. 2020-03-15 to 2024-03-15): whether "within four years after" includes the anniversary day is not settled by the words.
- Last act on February 29 with no February 29 four years later: the section does not say which day ends the period.
-/

/-!
## Points a checker marked as unclear or missing

- P04 'whichever is applicable' when both gain and loss exist is left to the input measureIfBoth; a fair way to handle an open question.
- P02/P03 cover only corporations and individuals; for other entities the code applies P04 alone (some 0 when there is no gain/loss). The text gives no other cap, so this is a fair reading.
- P05 'within four years after' — the code counts the same calendar date four years later as timely. Fair reading.
- Imprisonment options (P03), the P07 first deposit with the county treasurer, and the actual P10 proportion are not modelled.
-/

namespace CaliforniaLaw.BPC.S16755

/-- A calendar date. -/
structure Date where
  /-- Year. -/
  year : Nat := 0
  /-- Month 1-12. -/
  month : Nat := 1
  /-- Day of month. -/
  day : Nat := 1
  deriving DecidableEq, Repr

/-- What kind of person the violator is (P02, P03, P04). -/
inductive ViolatorKind where
  /-- A corporation (P02). -/
  | corporation
  /-- An individual (P03). -/
  | individual
  /-- Any other entity (partnership, LLC, association): only P04 gives it a fine limit. -/
  | otherEntity
  deriving DecidableEq, Repr

/-- Which P04 measure is applicable when both a gain and a loss exist (P04). -/
inductive Measure where
  /-- Twice the gross gain. -/
  | gain
  /-- Twice the gross loss. -/
  | loss
  deriving DecidableEq, Repr

/-- Who initiated and prosecuted the action (P08-P10). -/
inductive Prosecutor where
  /-- The Attorney General alone (P08). -/
  | attorneyGeneral
  /-- A district attorney alone (P09). -/
  | districtAttorney
  /-- The Attorney General with a district attorney, or more than one district attorney, jointly (P10). -/
  | joint
  /-- Anyone else. -/
  | other
  deriving DecidableEq, Repr

/-- Where fine money goes (P08-P10). -/
inductive Recipient where
  /-- 100 percent to the Attorney General antitrust account in the General Fund via the State Treasurer (P08). -/
  | attorneyGeneralAntitrustAccount
  /-- 100 percent to the treasurer of the county where the prosecution is conducted (P09). -/
  | prosecutingCountyTreasurer
  /-- Split between the State Treasurer and the participating county treasurers in a proportion the agencies agree and the court approves (P10). -/
  | splitByAgreement
  deriving DecidableEq, Repr

/-- Facts about a violation of the antitrust chapter (BPC 16755). -/
structure Case where
  /-- P01: there was a violation of the chapter. -/
  violationOccurred : Bool := true
  /-- P01: the person engaged in the conspiracy or took part in it. -/
  engagedOrTookPart : Bool := false
  /-- P01: the person aided or advised in its commission. -/
  aidedOrAdvised : Bool := false
  /-- P01: the person carried out the stipulations, purposes, prices, rates or orders, in any capacity. -/
  carriedOutPurposes : Bool := false
  /-- P01: the person furnished information to assist in carrying out those purposes. -/
  furnishedInformation : Bool := false
  /-- P01: the person acted knowingly. The section requires it only for carrying out purposes and furnishing information. -/
  actedKnowingly : Bool := false
  /-- P02-P04: kind of the person charged. -/
  violatorKind : ViolatorKind := ViolatorKind.individual
  /-- P04: gross gain in cents derived by any person from the violation; 0 if none. -/
  grossGainCents : Nat := 0
  /-- P04: gross pecuniary loss in cents to persons other than the violator; 0 if none. -/
  grossLossCents : Nat := 0
  /-- P04: used only when both gain and loss are above 0 (which measure is applicable). If only one is above 0, that one applies. -/
  measureIfBoth : Measure := Measure.gain
  /-- P05: date of the last act comprising a part of the violation. -/
  lastActDate : Date := {}
  /-- P05: date the action is commenced. -/
  actionDate : Date := {}
  /-- P06: the claim was already barred under law on the effective date of the 1977-78 amendment. -/
  barredBefore1978Amendment : Bool := false
  /-- P08-P10: who initiated and prosecuted the action. -/
  prosecutor : Prosecutor := Prosecutor.attorneyGeneral
  deriving DecidableEq, Repr

/- P01: "any person who engages in any such conspiracy or takes part therein, or aids or
   advises in its commission, or who ... knowingly carries out any of the stipulations,
   purposes, prices, rates, or furnishes any information to assist in carrying out those
   purposes ... is punishable". "Knowingly" is read as attaching to both carrying out and
   furnishing information (as the header says). -/
def hasRole (c : Case) : Bool :=
  c.engagedOrTookPart || c.aidedOrAdvised ||
    (c.actedKnowingly && (c.carriedOutPurposes || c.furnishedInformation))

/- P04: "the violator may be fined not more than an amount equal to the amount of the gross gain
   multiplied by two or an amount equal to the amount of the gross loss multiplied by two,
   whichever is applicable." Only one positive: that one; both: measureIfBoth; neither: 0. -/
def gainLossAmount (c : Case) : Nat :=
  if c.grossGainCents > 0 && c.grossLossCents > 0 then
    (match c.measureIfBoth with
     | Measure.gain => 2 * c.grossGainCents
     | Measure.loss => 2 * c.grossLossCents)
  else if c.grossGainCents > 0 then 2 * c.grossGainCents
  else if c.grossLossCents > 0 then 2 * c.grossLossCents
  else 0

/-- Maximum fine in cents (P02-P04), as `some`, or `none` if the person is not punishable under P01 (no violation, or no role: engaged or took part, aided or advised, or knowingly carried out or furnished information). The P04 amount is twice the gross gain, or twice the gross loss, as applicable (the only positive one, else measureIfBoth), and 0 if both are 0. Corporation: the greater of 600000000 and the P04 amount. Individual: the greater of 100000000 and the P04 amount. Other entity: the P04 amount alone (`some 0` if none). Does NOT cover imprisonment, timeliness, or distribution of fines. -/
/- P02: "If the violator is a corporation, by a fine of not more than six million dollars
   ($6,000,000) or the applicable amount under paragraph (3), whichever is greater."
   P03: "by a fine of not more than the greater of one million dollars ($1,000,000) and a fine
   of the applicable amount under paragraph (3)". -/
def maxFineCents (c : Case) : Option Nat :=
  if c.violationOccurred && hasRole c then
    some (match c.violatorKind with
          | ViolatorKind.corporation => Nat.max 600000000 (gainLossAmount c)
          | ViolatorKind.individual => Nat.max 100000000 (gainLossAmount c)
          | ViolatorKind.otherEntity => gainLossAmount c)
  else none

/- Helper: a date as a number that orders correctly (year, then month, then day). -/
def dateKey (d : Date) : Nat := d.year * 10000 + d.month * 100 + d.day

/-- Whether the action is timely (P05, P06): commenced within four years after the last act, and not barred before the 1977-78 amendment. Does NOT cover the amount of any penalty. -/
/- P05: "Any action ... may be commenced at any time within four years after the commission of
   the last act comprising a part of any violation."
   P06: "No cause of action barred under existing law on the effective date of the amendment ...
   shall be revived by that amendment." The last day is the same calendar date four years on. -/
def actionTimely (c : Case) : Bool :=
  !c.barredBefore1978Amendment &&
    decide (dateKey c.actionDate ≤ dateKey { c.lastActDate with year := c.lastActDate.year + 4 })

/-- Who receives money paid as a fine or civil penalty (P07-P10), by who prosecuted. `none` if the prosecutor is `other`. Does NOT cover the amount. -/
/- P08: "100 percent to the Treasurer ... Attorney General antitrust account ..."; P09: "100
   percent shall be paid ... to the treasurer of the county in which the prosecution is
   conducted"; P10: "paid to the State Treasurer and to the treasurer or treasurers ... in a
   proportion agreed upon ... and as approved by the court." -/
def fineRecipient (c : Case) : Option Recipient :=
  match c.prosecutor with
  | Prosecutor.attorneyGeneral => some Recipient.attorneyGeneralAntitrustAccount
  | Prosecutor.districtAttorney => some Recipient.prosecutingCountyTreasurer
  | Prosecutor.joint => some Recipient.splitByAgreement
  | Prosecutor.other => none

#guard maxFineCents {} = none
#guard maxFineCents { violatorKind := ViolatorKind.corporation, engagedOrTookPart := true } = some 600000000
#guard maxFineCents { violatorKind := ViolatorKind.corporation, engagedOrTookPart := true, grossGainCents := 300000000 } = some 600000000
#guard maxFineCents { violatorKind := ViolatorKind.corporation, engagedOrTookPart := true, grossGainCents := 300000001 } = some 600000002
#guard maxFineCents { violatorKind := ViolatorKind.individual, aidedOrAdvised := true } = some 100000000
#guard maxFineCents { violatorKind := ViolatorKind.individual, aidedOrAdvised := true, grossLossCents := 60000000 } = some 120000000
#guard maxFineCents { violatorKind := ViolatorKind.individual, aidedOrAdvised := true, grossLossCents := 50000000 } = some 100000000
#guard maxFineCents { violatorKind := ViolatorKind.otherEntity, engagedOrTookPart := true } = some 0
#guard maxFineCents { violatorKind := ViolatorKind.otherEntity, engagedOrTookPart := true, grossGainCents := 10, grossLossCents := 20, measureIfBoth := Measure.loss } = some 40
#guard maxFineCents { violatorKind := ViolatorKind.otherEntity, engagedOrTookPart := true, grossGainCents := 10, grossLossCents := 20, measureIfBoth := Measure.gain } = some 20
#guard maxFineCents { carriedOutPurposes := true } = none
#guard maxFineCents { carriedOutPurposes := true, actedKnowingly := true } = some 100000000
#guard maxFineCents { furnishedInformation := true, actedKnowingly := true } = some 100000000
#guard maxFineCents { engagedOrTookPart := true, violationOccurred := false } = none
#guard actionTimely { lastActDate := { year := 2020, month := 3, day := 1 }, actionDate := { year := 2024, month := 3, day := 1 } } = true
#guard actionTimely { lastActDate := { year := 2020, month := 3, day := 1 }, actionDate := { year := 2024, month := 3, day := 2 } } = false
#guard actionTimely { lastActDate := { year := 2020, month := 3, day := 1 }, actionDate := { year := 2024, month := 2, day := 29 } } = true
#guard actionTimely { lastActDate := { year := 2020, month := 3, day := 1 }, actionDate := { year := 2024, month := 3, day := 1 }, barredBefore1978Amendment := true } = false
#guard fineRecipient {} = some Recipient.attorneyGeneralAntitrustAccount
#guard fineRecipient { prosecutor := Prosecutor.districtAttorney } = some Recipient.prosecutingCountyTreasurer
#guard fineRecipient { prosecutor := Prosecutor.joint } = some Recipient.splitByAgreement
#guard fineRecipient { prosecutor := Prosecutor.other } = none

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- no role (P01): not one of the listed roles
#guard (maxFineCents {violationOccurred := true} == (none : Option Nat))

-- no violation (P01): punishment requires a violation
#guard (maxFineCents {violationOccurred := false, engagedOrTookPart := true} == (none : Option Nat))

-- individual engaged, no gain (P01 P03): $1,000,000
#guard (maxFineCents {engagedOrTookPart := true, violatorKind := ViolatorKind.individual} == some 100000000)

-- corporation engaged, no gain (P01 P02): $6,000,000
#guard (maxFineCents {engagedOrTookPart := true, violatorKind := ViolatorKind.corporation} == some 600000000)

-- corporation gain exactly half of cap (P02 P04): 2 x 300000000 = 600000000, equal
#guard (maxFineCents {engagedOrTookPart := true, violatorKind := ViolatorKind.corporation, grossGainCents := 300000000} == some 600000000)

-- corporation gain one cent over (P02 P04): double gain greater
#guard (maxFineCents {engagedOrTookPart := true, violatorKind := ViolatorKind.corporation, grossGainCents := 300000001} == some 600000002)

-- corporation gain one cent under (P02 P04): 599999998 < cap
#guard (maxFineCents {engagedOrTookPart := true, violatorKind := ViolatorKind.corporation, grossGainCents := 299999999} == some 600000000)

-- individual loss larger (P03 P04): 2 x 60000000 > 100000000
#guard (maxFineCents {engagedOrTookPart := true, violatorKind := ViolatorKind.individual, grossLossCents := 60000000} == some 120000000)

-- individual gain at cap (P03 P04): equal
#guard (maxFineCents {aidedOrAdvised := true, violatorKind := ViolatorKind.individual, grossGainCents := 50000000} == some 100000000)

-- other entity no gain (P04): only P04 applies
#guard (maxFineCents {engagedOrTookPart := true, violatorKind := ViolatorKind.otherEntity} == some 0)

-- both gain and loss, loss applies (P04): twice loss
#guard (maxFineCents {engagedOrTookPart := true, violatorKind := ViolatorKind.otherEntity, grossGainCents := 100, grossLossCents := 500, measureIfBoth := Measure.loss} == some 1000)

-- both gain and loss, gain applies (P04): twice gain
#guard (maxFineCents {engagedOrTookPart := true, violatorKind := ViolatorKind.otherEntity, grossGainCents := 100, grossLossCents := 500, measureIfBoth := Measure.gain} == some 200)

-- carried out purposes without knowledge (P01): knowingly required
#guard (maxFineCents {carriedOutPurposes := true, actedKnowingly := false} == (none : Option Nat))

-- carried out purposes knowingly (P01 P03): knowingly carries out
#guard (maxFineCents {carriedOutPurposes := true, actedKnowingly := true} == some 100000000)

-- furnished information knowingly corporation (P01 P02): knowingly furnishes info
#guard (maxFineCents {furnishedInformation := true, actedKnowingly := true, violatorKind := ViolatorKind.corporation} == some 600000000)

-- aided without knowledge flag (P01): aiding has no knowingly requirement
#guard (maxFineCents {aidedOrAdvised := true, actedKnowingly := false} == some 100000000)

-- action within four years (P05): one day short of four years
#guard (actionTimely {lastActDate := {year := 2020, month := 3, day := 15}, actionDate := {year := 2024, month := 3, day := 14}} == true)

-- action after four years (P05): past four years
#guard (actionTimely {lastActDate := {year := 2020, month := 3, day := 15}, actionDate := {year := 2024, month := 3, day := 16}} == false)

-- action same day, barred before 1978 (P06): not revived
#guard (actionTimely {lastActDate := {year := 1970, month := 5, day := 1}, actionDate := {year := 1971, month := 5, day := 1}, barredBefore1978Amendment := true} == false)

-- action two years after (P05): within four years
#guard (actionTimely {lastActDate := {year := 2020, month := 6, day := 1}, actionDate := {year := 2022, month := 6, day := 1}} == true)

-- AG prosecutes (P08): AG antitrust account
#guard (fineRecipient {prosecutor := Prosecutor.attorneyGeneral} == some Recipient.attorneyGeneralAntitrustAccount)

-- DA prosecutes (P09): county treasurer
#guard (fineRecipient {prosecutor := Prosecutor.districtAttorney} == some Recipient.prosecutingCountyTreasurer)

-- joint prosecution (P10): split by agreement
#guard (fineRecipient {prosecutor := Prosecutor.joint} == some Recipient.splitByAgreement)

-- other prosecutor (P08 P09 P10): no rule
#guard (fineRecipient {prosecutor := Prosecutor.other} == (none : Option Recipient))

end CaliforniaLaw.BPC.S16755
