/-!
# Labor Code § 1122

Status: **passed**

## The law

Stats. 1955, Ch. 1417. In force from between 1955-01-01 and 1957-01-01 (exact day not in files).

**P01** Any person who organizes an employee group which is financed in whole or in part, interfered with or dominated or controlled by the employer or any employer association, as well as such employer or employer association, shall be liable to suit by any person who is injured thereby.

**P02** Said injured party shall recover the damages sustained by him and the costs of suit.
-/

/-!
## Choices made where the text is open

- The section makes both the organizer and the employer or employer association liable. The header has no fact saying who is being sued or whether that person actually organized the group, so liability is decided only on the group's features and the injury. A fact for the defendant's role may be missing from the header.
- "financed in whole or in part, interfered with or dominated or controlled" is read as three alternatives; any one suffices.
- "injured thereby" is read as injury caused by the group.
- "the costs of suit" is read as costs only, not attorney fees.
-/

/-!
## Points a checker marked as unclear or missing

- The facts do not identify the defendant (organizer, employer, or employer association), or whether the financing or control came from the employer or an employer association rather than someone else. Both are folded into the boolean facts.
-/

namespace CaliforniaLaw.LAB.S1122

/-- Facts about an employee group and an injured person (Lab. Code 1122). -/
structure Case where
  /-- The employee group is financed in whole or in part by the employer or an employer association (P01). -/
  financedByEmployer : Bool := false
  /-- The group is interfered with by the employer or employer association (P01). -/
  interferedWith : Bool := false
  /-- The group is dominated or controlled by the employer or employer association (P01). -/
  dominatedOrControlled : Bool := false
  /-- The injured person was injured by the organizing/existence of the group (P01). -/
  injuredByGroup : Bool := false
  /-- Damages the injured person sustained, in cents (P02). -/
  damagesCents : Nat := 0
  /-- Costs of suit, in cents (P02). -/
  costsCents : Nat := 0
  deriving DecidableEq, Repr

/-- Whether the employer, employer association, or organizer is liable to suit by the injured person (P01). -/
-- "Any person who organizes an employee group which is financed in whole or in part, interfered with or
-- dominated or controlled by the employer or any employer association, as well as such employer or
-- employer association, shall be liable to suit by any person who is injured thereby."
-- Reading: any one of financed / interfered with / dominated or controlled is enough (or), and the
-- plaintiff must be injured by the group (thereby).
def liableToSuit (c : Case) : Bool :=
  (c.financedByEmployer || c.interferedWith || c.dominatedOrControlled) && c.injuredByGroup

/-- Amount in cents the injured party recovers (damages plus costs) if liable, else 0 (P02). Does NOT cover attorney fees. -/
-- "Said injured party shall recover the damages sustained by him and the costs of suit."
def recoveryCents (c : Case) : Nat :=
  if liableToSuit c then c.damagesCents + c.costsCents else 0

#guard liableToSuit ({ financedByEmployer := true, injuredByGroup := true } : Case) = true
#guard liableToSuit ({ interferedWith := true, injuredByGroup := true } : Case) = true
#guard liableToSuit ({ dominatedOrControlled := true, injuredByGroup := true } : Case) = true
#guard liableToSuit ({ financedByEmployer := true } : Case) = false
#guard liableToSuit ({ injuredByGroup := true } : Case) = false
#guard liableToSuit ({} : Case) = false
#guard recoveryCents ({ financedByEmployer := true, injuredByGroup := true, damagesCents := 10000, costsCents := 500 } : Case) = 10500
#guard recoveryCents ({ financedByEmployer := true, injuredByGroup := true, damagesCents := 0, costsCents := 500 } : Case) = 500
#guard recoveryCents ({ injuredByGroup := true, damagesCents := 10000, costsCents := 500 } : Case) = 0
#guard recoveryCents ({ financedByEmployer := true, damagesCents := 10000, costsCents := 500 } : Case) = 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- financed, injured (P01): financed in whole or part
#guard (liableToSuit {financedByEmployer := true, injuredByGroup := true} == true)

-- interfered, injured (P01): interfered with
#guard (liableToSuit {interferedWith := true, injuredByGroup := true} == true)

-- dominated, injured (P01): dominated or controlled
#guard (liableToSuit {dominatedOrControlled := true, injuredByGroup := true} == true)

-- no employer involvement (P01): group not of the described kind
#guard (liableToSuit {injuredByGroup := true} == false)

-- financed but nobody injured (P01): suit only by person injured thereby
#guard (liableToSuit {financedByEmployer := true} == false)

-- all three, injured (P01): any suffices
#guard (liableToSuit {financedByEmployer := true, interferedWith := true, dominatedOrControlled := true, injuredByGroup := true} == true)

-- recovery damages plus costs (P02): 500000 + 20000
#guard (recoveryCents {financedByEmployer := true, injuredByGroup := true, damagesCents := 500000, costsCents := 20000} == 520000)

-- recovery, not liable (P01 P02): no liability
#guard (recoveryCents {injuredByGroup := true, damagesCents := 500000, costsCents := 20000} == 0)

-- recovery, not injured (P01 P02): not injured
#guard (recoveryCents {dominatedOrControlled := true, damagesCents := 500000, costsCents := 20000} == 0)

-- recovery no costs (P02): damages only
#guard (recoveryCents {interferedWith := true, injuredByGroup := true, damagesCents := 12345} == 12345)

-- recovery costs only (P02): costs of suit recovered
#guard (recoveryCents {dominatedOrControlled := true, injuredByGroup := true, costsCents := 7500} == 7500)

-- recovery all factors (P02): 100001 + 99999, not multiplied per factor
#guard (recoveryCents {financedByEmployer := true, interferedWith := true, dominatedOrControlled := true, injuredByGroup := true, damagesCents := 100001, costsCents := 99999} == 200000)

end CaliforniaLaw.LAB.S1122
