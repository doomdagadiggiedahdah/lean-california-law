/-!
# Code of Civil Procedure § 415.95

Status: **passed**

## The law

Stats. 2003, Ch. 128, Sec. 2 (AB 418, 2003-04 session). In force from 2004-01-01.

**P01** (a) A summons may be served on a business organization, form unknown, by leaving a copy of the summons and complaint during usual office hours with the person who is apparently in charge of the office of that business organization, and by thereafter mailing a copy of the summons and complaint by first-class mail, postage prepaid, to the person to be served at the place where a copy of the summons and complaint was left.

**P02** Service of a summons in this manner is deemed complete on the 10th day after the mailing.

**P03** (b) Service of a summons pursuant to this section is not valid for a corporation with a registered agent for service of process listed with the Secretary of State.
-/

/-!
## Choices made where the text is open

- P03: "not valid for a corporation with a registered agent" is read as applying only when the party served is such a corporation. Other parties are not affected.
- P01: the section says service is by leaving a copy AND mailing. Both facts are required for validity. The order ("thereafter") and the mailing address matching are taken as already in the fact mailedFirstClassToSamePlace.
- P02: "deemed complete on the 10th day after the mailing" gives 10. The function returns 10 even when service is not valid, as the header says it is meaningful only if valid.
- P01: "apparently in charge of the office" and "usual office hours" are taken as already decided in leftWithPersonInChargeDuringHours.
- daysUntilComplete for invalid service: the section gives no completion day.
-/

/-!
## Points a checker marked as unclear or missing

- P01 applies only to a 'business organization, form unknown'. The Case has no field for whether the defendant is a business organization or whether its form is unknown, so serviceValid returns 1 even where the form is known and the section would not apply.
- daysUntilComplete returns an offset (10) rather than a date. It does not check that service is valid, as its doc comment says.
-/

namespace CaliforniaLaw.CCP.S415_95

/-- Facts about one attempted service on a business organization of unknown form. -/
structure Case where
  /-- P01: a copy of summons and complaint was left during usual office hours with the person apparently in charge of the office. -/
  leftWithPersonInChargeDuringHours : Bool := false
  /-- P01: a copy was thereafter mailed first-class, postage prepaid, to the person to be served at the place where it was left. -/
  mailedFirstClassToSamePlace : Bool := false
  /-- P03: the party served is a corporation with a registered agent for service of process listed with the Secretary of State. -/
  corporationWithRegisteredAgent : Bool := false
  deriving DecidableEq, Repr

/-- Whether service under this section is valid (P01, P03): 1 yes, 0 no. Does NOT cover other methods of service. -/
-- "A summons may be served on a business organization, form unknown, by leaving a copy of the
-- summons and complaint during usual office hours with the person who is apparently in charge of
-- the office ..., and by thereafter mailing a copy ... by first-class mail, postage prepaid, to the
-- person to be served at the place where a copy of the summons and complaint was left."
-- "Service of a summons pursuant to this section is not valid for a corporation with a registered
-- agent for service of process listed with the Secretary of State."
def serviceValid (c : Case) : Nat :=
  if c.leftWithPersonInChargeDuringHours && c.mailedFirstClassToSamePlace
      && !c.corporationWithRegisteredAgent then 1 else 0

/-- Number of days after the mailing on which valid service is complete (P02): 10. Meaningful only if service is valid. -/
-- "Service of a summons in this manner is deemed complete on the 10th day after the mailing."
def daysUntilComplete (c : Case) : Nat :=
  10

-- Tests
#guard serviceValid { leftWithPersonInChargeDuringHours := true, mailedFirstClassToSamePlace := true } == 1
#guard serviceValid { leftWithPersonInChargeDuringHours := true } == 0
#guard serviceValid { mailedFirstClassToSamePlace := true } == 0
#guard serviceValid {} == 0
#guard serviceValid { leftWithPersonInChargeDuringHours := true, mailedFirstClassToSamePlace := true, corporationWithRegisteredAgent := true } == 0
#guard serviceValid { corporationWithRegisteredAgent := true } == 0
#guard daysUntilComplete {} == 10
#guard daysUntilComplete { leftWithPersonInChargeDuringHours := true, mailedFirstClassToSamePlace := true } == 10
#guard daysUntilComplete { corporationWithRegisteredAgent := true } == 10

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- left and mailed (P01): both steps done
#guard (serviceValid {leftWithPersonInChargeDuringHours := true, mailedFirstClassToSamePlace := true} == 1)

-- left only (P01): must thereafter mail
#guard (serviceValid {leftWithPersonInChargeDuringHours := true, mailedFirstClassToSamePlace := false} == 0)

-- mailed only (P01): must leave copy with person in charge
#guard (serviceValid {leftWithPersonInChargeDuringHours := false, mailedFirstClassToSamePlace := true} == 0)

-- nothing done (P01): no steps
#guard (serviceValid {} == 0)

-- corporation with registered agent (P01 P03): not valid for corporation with registered agent
#guard (serviceValid {leftWithPersonInChargeDuringHours := true, mailedFirstClassToSamePlace := true, corporationWithRegisteredAgent := true} == 0)

-- corporation, left only (P01 P03): both defects
#guard (serviceValid {leftWithPersonInChargeDuringHours := true, corporationWithRegisteredAgent := true} == 0)

-- corporation, mailed only (P01 P03): both defects
#guard (serviceValid {mailedFirstClassToSamePlace := true, corporationWithRegisteredAgent := true} == 0)

-- corporation, nothing done (P03): invalid
#guard (serviceValid {corporationWithRegisteredAgent := true} == 0)

-- complete on 10th day (P02): 10th day after mailing
#guard (daysUntilComplete {leftWithPersonInChargeDuringHours := true, mailedFirstClassToSamePlace := true} == 10)

-- not 9th day (P02): one under
#guard (daysUntilComplete {leftWithPersonInChargeDuringHours := true, mailedFirstClassToSamePlace := true} != 9)

-- not 11th day (P02): one over
#guard (daysUntilComplete {leftWithPersonInChargeDuringHours := true, mailedFirstClassToSamePlace := true} != 11)

-- valid and 10 days together (P01 P02): valid service complete on 10th day
#guard (serviceValid {leftWithPersonInChargeDuringHours := true, mailedFirstClassToSamePlace := true} == 1 && daysUntilComplete {leftWithPersonInChargeDuringHours := true, mailedFirstClassToSamePlace := true} == 10)

end CaliforniaLaw.CCP.S415_95
