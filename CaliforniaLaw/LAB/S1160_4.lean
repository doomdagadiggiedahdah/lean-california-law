/-!
# Labor Code § 1160.4

Status: **passed**

## The law

Stats. 2011, Ch. 697, Sec. 3 (SB 126, 2011-12 session). In force from 2012-01-01.

**P01** (a) The board may, upon finding reasonable cause to believe that any person has engaged in or is engaging in an unfair labor practice,
petition the superior court in any county wherein the unfair labor practice in question is alleged to have occurred, or wherein
the
person resides or transacts business, for appropriate temporary relief or restraining order.

**P02** Upon the filing of the petition, the board shall cause notice thereof to be served upon the person, and thereupon the court shall have jurisdiction to grant to the board such temporary relief or restraining order as the court deems just and proper.

**P03** (b) (1) In addition to any harm resulting directly from an adverse employment action or other allegedly unlawful action, the court shall
consider the indirect effect upon protected rights of all agricultural employees of the employer in determining whether temporary relief or a restraining order is just and proper.

**P04** (2) When the alleged unfair labor practice is such that, by its nature, it would interfere with the free choice of employees to choose or not choose an exclusive bargaining representative, appropriate temporary relief or a restraining order shall issue on a showing that reasonable cause exists to believe that the unfair labor practice has occurred.

**P05** The order shall remain in effect until an election has been held or for 30 days, whichever occurs first.

**P06** Thereafter, a preliminary injunction may issue if it is shown to be just and proper.

**P07** (c) Notwithstanding Section 916 of the Code of Civil Procedure, temporary relief or restraining orders granted pursuant to this section shall not be stayed pending appeal.
-/

/-!
## Choices made where the text is open

- "Until an election has been held": if the election is held on the day of issuance (0 days) I return 0 days. Please confirm how days are counted.
- Whether the practice "by its nature" interferes with free choice is a court finding; I take it as a given fact.
- Election held on day 0 (the same day the order issues): unclear whether the order is in effect for 0 days or some part of a day, so it is left out.
-/

/-!
## Points a checker marked as unclear or missing

- P04 says relief issues on a showing of reasonable cause the ULP 'has occurred'; the single reasonableCause flag does not distinguish past from ongoing conduct (P01 covers both). Fair reading.
- P01 venue (county of alleged ULP, residence, or business), P02 notice service, P03 indirect-effect consideration, P06 preliminary injunction and P07 no-stay-pending-appeal are not modeled; no function answers them.
-/

namespace CaliforniaLaw.LAB.S1160_4

/-- Facts about a board petition for temporary relief against an unfair labor practice. -/
structure Case where
  /-- P04: the board has shown reasonable cause to believe the unfair labor practice occurred. -/
  reasonableCause : Bool := false
  /-- P04: by its nature the practice would interfere with employees' free choice whether to choose an exclusive bargaining representative. -/
  interferesWithFreeChoice : Bool := false
  /-- P05: whether an election has been held; if so, `daysToElection` is the number of days from the order's issuance until it was held. -/
  electionHeld : Bool := false
  /-- P05: days from the order's issuance until the election (used only if `electionHeld`). -/
  daysToElection : Nat := 0
  deriving DecidableEq, Repr

/-- Number of days the mandatory temporary relief/restraining order under P04-P05 remains in effect: the earlier of the election or 30 days. Returns 0 if no order must issue under P04 (the court's discretionary relief under P02-P03, and any later preliminary injunction under P06, are NOT covered). -/
-- P05: "The order shall remain in effect until an election has been held or for 30 days,
-- whichever occurs first."
def mandatoryOrderDays (c : Case) : Nat :=
  if c.reasonableCause && c.interferesWithFreeChoice then
    (if c.electionHeld then Nat.min c.daysToElection 30 else 30)
  else
    0

/-- Whether temporary relief must issue on the showing of reasonable cause under P04 (true) rather than being left to the court's discretion. Does NOT cover whether discretionary relief is just and proper. -/
-- P04: "When the alleged unfair labor practice is such that, by its nature, it would interfere
-- with the free choice of employees ... appropriate temporary relief or a restraining order
-- shall issue on a showing that reasonable cause exists to believe that the unfair labor
-- practice has occurred."
def reliefMustIssue (c : Case) : Bool :=
  c.reasonableCause && c.interferesWithFreeChoice

#guard reliefMustIssue { reasonableCause := true, interferesWithFreeChoice := true } == true
#guard reliefMustIssue { reasonableCause := true } == false
#guard reliefMustIssue { interferesWithFreeChoice := true } == false
#guard reliefMustIssue {} == false
#guard mandatoryOrderDays { reasonableCause := true, interferesWithFreeChoice := true } == 30
#guard mandatoryOrderDays { reasonableCause := true, interferesWithFreeChoice := true, electionHeld := true, daysToElection := 29 } == 29
#guard mandatoryOrderDays { reasonableCause := true, interferesWithFreeChoice := true, electionHeld := true, daysToElection := 30 } == 30
#guard mandatoryOrderDays { reasonableCause := true, interferesWithFreeChoice := true, electionHeld := true, daysToElection := 31 } == 30
#guard mandatoryOrderDays { reasonableCause := true, interferesWithFreeChoice := true, electionHeld := true, daysToElection := 0 } == 0
#guard mandatoryOrderDays { reasonableCause := true, electionHeld := true, daysToElection := 5 } == 0
#guard mandatoryOrderDays { interferesWithFreeChoice := true } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- free-choice practice with reasonable cause (P04): P04: relief shall issue on showing of reasonable cause when the practice interferes with free choice
#guard (reliefMustIssue { reasonableCause := true, interferesWithFreeChoice := true } == true)

-- free-choice practice without reasonable cause (P04): P04 requires a showing of reasonable cause
#guard (reliefMustIssue { reasonableCause := false, interferesWithFreeChoice := true } == false)

-- reasonable cause but not a free-choice practice (P02 P03 P04): outside P04 relief is left to the court's just-and-proper judgment
#guard (reliefMustIssue { reasonableCause := true, interferesWithFreeChoice := false } == false)

-- neither condition (P04): neither P04 condition met
#guard (reliefMustIssue { } == false)

-- mandatory order, no election held (P04 P05): no election, so it lasts 30 days
#guard (mandatoryOrderDays { reasonableCause := true, interferesWithFreeChoice := true } == 30)

-- election held on day 29 (P05): election occurs first
#guard (mandatoryOrderDays { reasonableCause := true, interferesWithFreeChoice := true, electionHeld := true, daysToElection := 29 } == 29)

-- election held on day 30 (P05): both at 30; whichever first gives 30
#guard (mandatoryOrderDays { reasonableCause := true, interferesWithFreeChoice := true, electionHeld := true, daysToElection := 30 } == 30)

-- election held on day 31 (P05): 30 days occurs first
#guard (mandatoryOrderDays { reasonableCause := true, interferesWithFreeChoice := true, electionHeld := true, daysToElection := 31 } == 30)

-- election held on day 10 (P05): election first
#guard (mandatoryOrderDays { reasonableCause := true, interferesWithFreeChoice := true, electionHeld := true, daysToElection := 10 } == 10)

-- election held on day 1 (P05): election first
#guard (mandatoryOrderDays { reasonableCause := true, interferesWithFreeChoice := true, electionHeld := true, daysToElection := 1 } == 1)

-- election held day 90 (P05): 30 days occurs first
#guard (mandatoryOrderDays { reasonableCause := true, interferesWithFreeChoice := true, electionHeld := true, daysToElection := 90 } == 30)

-- days ignored when no election held (P05): daysToElection only used if an election was held
#guard (mandatoryOrderDays { reasonableCause := true, interferesWithFreeChoice := true, electionHeld := false, daysToElection := 10 } == 30)

-- not a free-choice practice gives no mandatory order (P04 P05): no order must issue under P04
#guard (mandatoryOrderDays { reasonableCause := true, interferesWithFreeChoice := false, electionHeld := true, daysToElection := 10 } == 0)

-- no reasonable cause gives no mandatory order (P04 P05): no order must issue under P04
#guard (mandatoryOrderDays { reasonableCause := false, interferesWithFreeChoice := true } == 0)

end CaliforniaLaw.LAB.S1160_4
