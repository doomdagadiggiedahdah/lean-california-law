/-!
# Code of Civil Procedure § 486.090

Status: **passed**

## The law

Stats. 1976, Ch. 437. In force from between 1976-01-01 and 1978-01-01 (exact day not in files).

**P01** Except as otherwise provided in this title, the temporary protective order shall expire at the earliest of the following times:

**P02** (a) Forty days after the issuance of the order or, if an earlier date is prescribed by the court in the order, on such earlier date.

**P03** (b) As to specific property described in the order, when a levy of attachment upon that property is made by the plaintiff.
-/

/-!
## Choices made where the text is open

- "Except as otherwise provided in this title" refers to other expiry rules not in this section; they are not modelled.
- A court-prescribed day later than 40 is ignored (minimum taken), and a levy on a later day than the earlier limit does not extend the order.
- Whether the levy day itself counts as the expiry day (order expires on the day of levy) is read as yes: expiry day equals levy day.
-/

/-!
## Points a checker marked as unclear or missing

- P02/P03 - the expiry time is counted in whole days after issuance. A levy on day 0 makes the order expire on day 0 for that property, which matches 'when a levy ... is made'.
- P01 'Except as otherwise provided in this title' - the facts can't express other provisions in the title that could change the expiry time.
- P03 - 'property described in the order' and 'levy made by the plaintiff' are combined into one Bool, levyMadeOnProperty. The model can't show a levy by someone other than the plaintiff, or a levy on property not described in the order, though the user is expected to set the flag to false in those cases.
-/

namespace CaliforniaLaw.CCP.S486_090

/-- Facts about a temporary protective order (TPO) in an attachment action. -/
structure Case where
  /-- If the court prescribed in the order an expiry date earlier than forty days, the number of days after issuance of that date; None if it prescribed none or a later one (P02). -/
  courtPrescribedDays : Option Nat := none
  /-- The question is about specific property described in the order, and the plaintiff made a levy of attachment on it (P03). -/
  levyMadeOnProperty : Bool := false
  /-- Days after issuance of the order on which that levy was made (P03). Ignored if no levy. -/
  levyDaysAfterIssuance : Nat := 0
  deriving DecidableEq, Repr

/-- Days after issuance when the order expires, as to the property in question: the earliest of forty days, any earlier court-prescribed day, and (if levied) the levy day. Does not cover other expiry provisions elsewhere in the title. -/
/- "the temporary protective order shall expire at the earliest of the following times:
   (a) Forty days after the issuance of the order or, if an earlier date is prescribed by the court in the order, on such earlier date.
   (b) As to specific property described in the order, when a levy of attachment upon that property is made by the plaintiff." -/
def expiryDaysAfterIssuance (c : Case) : Nat :=
  let a := match c.courtPrescribedDays with
    | some d => Nat.min 40 d
    | none => 40
  if c.levyMadeOnProperty then Nat.min a c.levyDaysAfterIssuance else a

-- Tests
#guard expiryDaysAfterIssuance {} == 40
#guard expiryDaysAfterIssuance { courtPrescribedDays := some 39 } == 39
#guard expiryDaysAfterIssuance { courtPrescribedDays := some 40 } == 40
#guard expiryDaysAfterIssuance { courtPrescribedDays := some 41 } == 40
#guard expiryDaysAfterIssuance { levyMadeOnProperty := true, levyDaysAfterIssuance := 10 } == 10
#guard expiryDaysAfterIssuance { levyMadeOnProperty := true, levyDaysAfterIssuance := 40 } == 40
#guard expiryDaysAfterIssuance { levyMadeOnProperty := true, levyDaysAfterIssuance := 41 } == 40
#guard expiryDaysAfterIssuance { courtPrescribedDays := some 20, levyMadeOnProperty := true, levyDaysAfterIssuance := 25 } == 20
#guard expiryDaysAfterIssuance { courtPrescribedDays := some 20, levyMadeOnProperty := true, levyDaysAfterIssuance := 5 } == 5
#guard expiryDaysAfterIssuance { courtPrescribedDays := some 20, levyMadeOnProperty := false, levyDaysAfterIssuance := 5 } == 20

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- no earlier date, no levy (P01 P02): forty days after issuance
#guard (expiryDaysAfterIssuance {} == 40)

-- court prescribed 30 days (P02): earlier court date
#guard (expiryDaysAfterIssuance {courtPrescribedDays := some 30} == 30)

-- court prescribed 39 days (P02): one under forty
#guard (expiryDaysAfterIssuance {courtPrescribedDays := some 39} == 39)

-- court prescribed a later 45 days (P02): only an earlier date replaces forty days; earliest is 40
#guard (expiryDaysAfterIssuance {courtPrescribedDays := some 45} == 40)

-- levy on day 10 (P01 P03): levy is earliest
#guard (expiryDaysAfterIssuance {levyMadeOnProperty := true, levyDaysAfterIssuance := 10} == 10)

-- levy on day 39 (P01 P03): one under forty
#guard (expiryDaysAfterIssuance {levyMadeOnProperty := true, levyDaysAfterIssuance := 39} == 39)

-- levy on day 40 (P01 P03): both at 40
#guard (expiryDaysAfterIssuance {levyMadeOnProperty := true, levyDaysAfterIssuance := 40} == 40)

-- levy on day 41 (P01 P03): forty days is earliest
#guard (expiryDaysAfterIssuance {levyMadeOnProperty := true, levyDaysAfterIssuance := 41} == 40)

-- levy on day 50 (P01 P03): forty days is earliest
#guard (expiryDaysAfterIssuance {levyMadeOnProperty := true, levyDaysAfterIssuance := 50} == 40)

-- no levy flag, days given (P03): levy day ignored without a levy
#guard (expiryDaysAfterIssuance {levyMadeOnProperty := false, levyDaysAfterIssuance := 5} == 40)

-- court 20, levy 25 (P01 P02 P03): court date earliest
#guard (expiryDaysAfterIssuance {courtPrescribedDays := some 20, levyMadeOnProperty := true, levyDaysAfterIssuance := 25} == 20)

-- court 20, levy 15 (P01 P02 P03): levy earliest
#guard (expiryDaysAfterIssuance {courtPrescribedDays := some 20, levyMadeOnProperty := true, levyDaysAfterIssuance := 15} == 15)

-- court 20, levy 20 (P01 P02 P03): tie
#guard (expiryDaysAfterIssuance {courtPrescribedDays := some 20, levyMadeOnProperty := true, levyDaysAfterIssuance := 20} == 20)

-- levy on day 0 (P01 P03): levy same day is earliest
#guard (expiryDaysAfterIssuance {levyMadeOnProperty := true, levyDaysAfterIssuance := 0} == 0)

end CaliforniaLaw.CCP.S486_090
