/-!
# Business and Professions Code § 17529.8

Status: **passed**

## The law

Stats. 2003, Ch. 487, Sec. 1 (SB 186, 2003-04 session). In force from 2004-01-01.

**P01** (a) (1) In addition to any other remedies provided by this article or by any other provisions of law, a recipient of an unsolicited commercial e-mail advertisement transmitted in violation of this article, an electronic mail service provider, or the Attorney General may bring an action against an entity that violates any provision of this article to recover either or both of the following:

**P02** (A) Actual damages.
(B) Liquidated damages of one thousand dollars ($1,000) for each unsolicited commercial e-mail advertisement transmitted in violation of Section 17529.2, up to one million dollars ($1,000,000) per incident.

**P03** (2) The recipient, an electronic mail service provider, or the Attorney General, if the prevailing plaintiff, may also recover reasonable attorney’s fees and costs.

**P04** (3) However, there shall not be a cause of action against an electronic mail service provider that is only involved in the routine transmission of the unsolicited commercial e-mail advertisement over its computer network.

**P05** (b) If the court finds that the defendant established and implemented, with due care, practices and procedures reasonably designed to effectively prevent unsolicited
commercial e-mail advertisements that are in violation of this article, the court shall reduce the liquidated damages recoverable under subdivision (a) to a maximum of one hundred dollars ($100) for each unsolicited commercial e-mail advertisement, or a maximum of one hundred thousand dollars ($100,000) per incident.
-/

/-!
## Choices made where the text is open

- In (b), "$100 for each ... advertisement, or a maximum of $100,000 per incident" could mean either limit alone or both together. I applied both, so the smaller one binds.
- "Incident" is not defined. I used the header's list of incidents, each capped on its own.
- Liquidated damages apply only to e-mails sent in violation of Section 17529.2. I took the header's count of violating e-mails as already limited to those.
- The section says "may reduce ... to a maximum", which sets a ceiling and not a fixed award. The result is a maximum, as the header says.
-/

/-!
## Points a checker marked as unclear or missing

- P05 says '$100 per ad, or $100,000 per incident'. The code treats the 'or' as two limits that both apply, i.e. the lower of the two. That is the natural reading.
- Actual damages (P02(A)) and attorney's fees and costs for a prevailing plaintiff (P03) are not modeled. The function covers only maximum liquidated damages.
- There is no fact for whether the defendant violated some provision of the article other than 17529.2. Such a violation supports an action for actual damages under P01 but no liquidated damages. The model handles this only indirectly, by setting violatingEmails to 0.
- The routine-transmission flag is not tied to the defendant actually being an e-mail service provider. The field's documentation assumes it is one.
-/

namespace CaliforniaLaw.BPC.S17529_8

/-- One incident of unsolicited commercial e-mail advertisements (P02, P05). -/
structure Incident where
  /-- Number of e-mail advertisements in this incident transmitted in violation of Section 17529.2 (P02). -/
  violatingEmails : Nat := 0
  deriving DecidableEq, Repr

/-- Who is suing (P01, P04). -/
inductive Plaintiff where
  /-- A recipient of the unsolicited advertisement (P01). -/
  | recipient
  /-- An electronic mail service provider (P01). -/
  | emailServiceProvider
  /-- The Attorney General (P01). -/
  | attorneyGeneral
  /-- Anyone else, who has no action under P01. -/
  | other
  deriving DecidableEq, Repr

structure Case where
  /-- Who brings the action (P01). -/
  plaintiff : Plaintiff := Plaintiff.recipient
  /-- The incidents sued on; liquidated damages are capped per incident (P02, P05). -/
  incidents : List Incident := []
  /-- True if the defendant is an e-mail service provider only involved in routine transmission over its network (P04). -/
  defendantOnlyRoutineTransmission : Bool := false
  /-- True if the court finds the defendant established and implemented, with due care, practices and procedures reasonably designed to effectively prevent violating e-mails (P05). -/
  dueCarePractices : Bool := false
  deriving DecidableEq, Repr

/-- Helper: maximum liquidated damages in cents for one incident. -/
-- "(B) Liquidated damages of one thousand dollars ($1,000) for each unsolicited commercial e-mail advertisement
-- transmitted in violation of Section 17529.2, up to one million dollars ($1,000,000) per incident."
-- "(b) ... the court shall reduce the liquidated damages ... to a maximum of one hundred dollars ($100) for each
-- unsolicited commercial e-mail advertisement, or a maximum of one hundred thousand dollars ($100,000) per incident."
-- Reading: "or" in (b) means both limits apply, so the smaller of the two is the maximum.
def incidentMaxCents (due : Bool) (i : Incident) : Nat :=
  if due then min (i.violatingEmails * 10000) 10000000
  else min (i.violatingEmails * 100000) 100000000

/-- Maximum liquidated damages recoverable, in cents, under (a)(1)(B) and (b): $1,000 per e-mail, capped at $1,000,000 per incident; or $100 per e-mail, capped $100,000 per incident if due-care practices were found. Zero if there is no cause of action (wrong plaintiff or routine-transmission provider). Does NOT cover actual damages, attorney's fees or costs. -/
-- "a recipient ..., an electronic mail service provider, or the Attorney General may bring an action"
-- "there shall not be a cause of action against an electronic mail service provider that is only involved in the routine
-- transmission of the unsolicited commercial e-mail advertisement over its computer network."
def maxLiquidatedDamagesCents (c : Case) : Nat :=
  if c.plaintiff == Plaintiff.other || c.defendantOnlyRoutineTransmission then 0
  else (c.incidents.map (incidentMaxCents c.dueCarePractices)).foldl (· + ·) 0

#guard maxLiquidatedDamagesCents {} == 0
#guard maxLiquidatedDamagesCents { incidents := [{ violatingEmails := 1 }] } == 100000
#guard maxLiquidatedDamagesCents { incidents := [{ violatingEmails := 1000 }] } == 100000000
#guard maxLiquidatedDamagesCents { incidents := [{ violatingEmails := 1001 }] } == 100000000
#guard maxLiquidatedDamagesCents { incidents := [{ violatingEmails := 999 }] } == 99900000
#guard maxLiquidatedDamagesCents { dueCarePractices := true, incidents := [{ violatingEmails := 1 }] } == 10000
#guard maxLiquidatedDamagesCents { dueCarePractices := true, incidents := [{ violatingEmails := 1000 }] } == 10000000
#guard maxLiquidatedDamagesCents { dueCarePractices := true, incidents := [{ violatingEmails := 1001 }] } == 10000000
#guard maxLiquidatedDamagesCents { plaintiff := Plaintiff.other, incidents := [{ violatingEmails := 5 }] } == 0
#guard maxLiquidatedDamagesCents { defendantOnlyRoutineTransmission := true, incidents := [{ violatingEmails := 5 }] } == 0
#guard maxLiquidatedDamagesCents { plaintiff := Plaintiff.attorneyGeneral, incidents := [{ violatingEmails := 2 }, { violatingEmails := 3000 }] } == 100000000 + 200000
#guard maxLiquidatedDamagesCents { plaintiff := Plaintiff.emailServiceProvider, incidents := [{ violatingEmails := 0 }] } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- recipient, 5 emails (P01 P02): 5 x $1,000 = $5,000 = 500,000 cents
#guard (maxLiquidatedDamagesCents {plaintiff := .recipient, incidents := [{violatingEmails := 5}]} == 500000)

-- exactly 1000 emails (P02): 1000 x $1,000 = $1,000,000, exactly the cap
#guard (maxLiquidatedDamagesCents {incidents := [{violatingEmails := 1000}]} == 100000000)

-- 999 emails (P02): $999,000 under the cap
#guard (maxLiquidatedDamagesCents {incidents := [{violatingEmails := 999}]} == 99900000)

-- 1001 emails capped (P02): capped at $1,000,000 per incident
#guard (maxLiquidatedDamagesCents {incidents := [{violatingEmails := 1001}]} == 100000000)

-- two incidents, one capped (P02): $1,000,000 + $3,000; cap is per incident
#guard (maxLiquidatedDamagesCents {incidents := [{violatingEmails := 1001}, {violatingEmails := 3}]} == 100300000)

-- two incidents both capped (P02): $1,000,000 each
#guard (maxLiquidatedDamagesCents {incidents := [{violatingEmails := 5000}, {violatingEmails := 2000}]} == 200000000)

-- due care, 5 emails (P05): 5 x $100 = $500
#guard (maxLiquidatedDamagesCents {dueCarePractices := true, incidents := [{violatingEmails := 5}]} == 50000)

-- due care, 1000 emails (P05): $100,000 exactly at reduced cap
#guard (maxLiquidatedDamagesCents {dueCarePractices := true, incidents := [{violatingEmails := 1000}]} == 10000000)

-- due care, 999 emails (P05): $99,900
#guard (maxLiquidatedDamagesCents {dueCarePractices := true, incidents := [{violatingEmails := 999}]} == 9990000)

-- due care, 1001 emails (P05): capped at $100,000
#guard (maxLiquidatedDamagesCents {dueCarePractices := true, incidents := [{violatingEmails := 1001}]} == 10000000)

-- due care, two incidents (P05): $100,000 + $5,000
#guard (maxLiquidatedDamagesCents {dueCarePractices := true, incidents := [{violatingEmails := 1500}, {violatingEmails := 50}]} == 10500000)

-- other plaintiff (P01): only recipient, provider or AG may sue
#guard (maxLiquidatedDamagesCents {plaintiff := .other, incidents := [{violatingEmails := 5}]} == 0)

-- routine transmission provider defendant (P04): no cause of action
#guard (maxLiquidatedDamagesCents {defendantOnlyRoutineTransmission := true, incidents := [{violatingEmails := 5}]} == 0)

-- Attorney General, 2 emails (P01 P02): $2,000
#guard (maxLiquidatedDamagesCents {plaintiff := .attorneyGeneral, incidents := [{violatingEmails := 2}]} == 200000)

-- provider plaintiff, 2 emails (P01 P02): $2,000
#guard (maxLiquidatedDamagesCents {plaintiff := .emailServiceProvider, incidents := [{violatingEmails := 2}]} == 200000)

-- no incidents (P02): nothing transmitted
#guard (maxLiquidatedDamagesCents {incidents := []} == 0)

-- incident with zero emails (P02): 0 x $1,000
#guard (maxLiquidatedDamagesCents {incidents := [{violatingEmails := 0}]} == 0)

-- other plaintiff with due care and many emails (P01 P05): no cause of action
#guard (maxLiquidatedDamagesCents {plaintiff := .other, dueCarePractices := true, incidents := [{violatingEmails := 2000}]} == 0)

-- routine transmission, AG suing (P04): no cause of action against routine-transmission provider
#guard (maxLiquidatedDamagesCents {plaintiff := .attorneyGeneral, defendantOnlyRoutineTransmission := true, incidents := [{violatingEmails := 10}]} == 0)

-- one email (P02): $1,000
#guard (maxLiquidatedDamagesCents {incidents := [{violatingEmails := 1}]} == 100000)

end CaliforniaLaw.BPC.S17529_8
