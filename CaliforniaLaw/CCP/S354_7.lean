/-!
# Code of Civil Procedure § 354.7

Status: **passed**

## The law

Stats. 2002, Ch. 1070, Sec. 2 (AB 2913, 2001-02 session). In force from 2002-09-29.

**P01** (a) The following definitions govern the construction of this section:

**P02** (1) “Bracero” means any person who participated in the labor importation program known as the Bracero program between January 1, 1942, and January 1, 1950, pursuant to agreements between the United States and Mexico.

**P03** (2) “Savings fund” means funds withheld from the wages of braceros as savings to be paid to braceros upon their return to
Mexico.

**P04** (b) Notwithstanding any other provision of law, any bracero, or heir or beneficiary of a bracero, who has a claim arising out of a failure to pay or turn over savings fund amounts may bring a legal action or may continue a pending legal action to recover on that claim in any court of competent jurisdiction in this state, which court shall be deemed a proper forum for that action until its completion or resolution.

**P05** (c) Notwithstanding any other provision of law, any action brought by a bracero, or heir or beneficiary of a bracero, arising out of a failure to pay or turn over savings fund amounts shall not be dismissed for failure to comply with the otherwise applicable statute of limitations, provided the action is filed on or before December 31, 2005.

**P06** (d) The provisions of this section are severable.

**P07** If any
provision of this section or its application is held invalid, that invalidity shall not affect other provisions or applications that can be given effect without the invalid provision or application.
-/

/-!
## Choices made where the text is open

- Subdivision (c) does not mention a California court; protectedFromLimitationsDismissal does not require courtInCaliforniaCompetent. Confirm.
- The bracero definition (P02) is applied to the underlying bracero even when the plaintiff is an heir or beneficiary.
- "filed on or before December 31, 2005" is inclusive of that date.
- Subdivision (c): whether the action must be in a competent California court to be protected.
-/

namespace CaliforniaLaw.CCP.S354_7

/-- Calendar date. -/
structure Date where
  /-- Year. -/
  year : Nat := 0
  /-- Month 1-12. -/
  month : Nat := 1
  /-- Day of month. -/
  day : Nat := 1
  deriving DecidableEq, Repr

/-- Who is bringing the action (P04). -/
inductive Claimant where
  /-- The bracero personally. -/
  | bracero
  /-- An heir of a bracero. -/
  | heir
  /-- A beneficiary of a bracero. -/
  | beneficiary
  /-- Anyone else. -/
  | other
  deriving DecidableEq, Repr

/-- Facts about one action under CCP 354.7. -/
structure Case where
  /-- Who the plaintiff is (P04, P05). -/
  claimant : Claimant := Claimant.other
  /-- The bracero participated in the Bracero program between 1942-01-01 and 1950-01-01 under US-Mexico agreements (P02). -/
  braceroInProgram : Bool := false
  /-- The claim arises out of a failure to pay or turn over savings fund amounts, i.e. funds withheld from bracero wages as savings payable upon return to Mexico (P03, P04). -/
  claimIsSavingsFund : Bool := false
  /-- The action is in a court of competent jurisdiction in California (P04). -/
  courtInCaliforniaCompetent : Bool := false
  /-- Date the action was filed (P05). -/
  filingDate : Date := {}
  deriving DecidableEq, Repr

/-- True if the action may be brought or continued in California courts under subdivision (b). Does not cover the merits. -/
-- P04: "any bracero, or heir or beneficiary of a bracero, who has a claim arising out of a failure to pay or turn over savings fund amounts may bring a legal action or may continue a pending legal action ... in any court of competent jurisdiction in this state"
def canBringAction (c : Case) : Bool :=
  (match c.claimant with
    | Claimant.other => false
    | _ => true)
  && c.braceroInProgram && c.claimIsSavingsFund && c.courtInCaliforniaCompetent

/-- True if the action cannot be dismissed for failing the otherwise applicable statute of limitations under subdivision (c). Does not cover other grounds for dismissal. -/
-- P05: "any action brought by a bracero, or heir or beneficiary of a bracero, arising out of a failure to pay or turn over savings fund amounts shall not be dismissed for failure to comply with the otherwise applicable statute of limitations, provided the action is filed on or before December 31, 2005."
-- Plainest reading: (c) does not itself require a California court.
def protectedFromLimitationsDismissal (c : Case) : Bool :=
  (match c.claimant with
    | Claimant.other => false
    | _ => true)
  && c.braceroInProgram && c.claimIsSavingsFund
  && decide (c.filingDate.year * 10000 + c.filingDate.month * 100 + c.filingDate.day ≤ 20051231)

def ok : Case := { claimant := Claimant.bracero, braceroInProgram := true, claimIsSavingsFund := true, courtInCaliforniaCompetent := true, filingDate := { year := 2005, month := 12, day := 31 } }

#guard canBringAction ok = true
#guard canBringAction { ok with claimant := Claimant.heir } = true
#guard canBringAction { ok with claimant := Claimant.beneficiary } = true
#guard canBringAction { ok with claimant := Claimant.other } = false
#guard canBringAction { ok with braceroInProgram := false } = false
#guard canBringAction { ok with claimIsSavingsFund := false } = false
#guard canBringAction { ok with courtInCaliforniaCompetent := false } = false
#guard protectedFromLimitationsDismissal ok = true
#guard protectedFromLimitationsDismissal { ok with filingDate := { year := 2006, month := 1, day := 1 } } = false
#guard protectedFromLimitationsDismissal { ok with filingDate := { year := 2005, month := 12, day := 30 } } = true
#guard protectedFromLimitationsDismissal { ok with claimant := Claimant.other } = false
#guard protectedFromLimitationsDismissal { ok with courtInCaliforniaCompetent := false } = true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- bracero, all met (P02 P03 P04): all (b) conditions
#guard (canBringAction {claimant := Claimant.bracero, braceroInProgram := true, claimIsSavingsFund := true, courtInCaliforniaCompetent := true} == true)

-- heir (P04): heir qualifies
#guard (canBringAction {claimant := Claimant.heir, braceroInProgram := true, claimIsSavingsFund := true, courtInCaliforniaCompetent := true} == true)

-- beneficiary (P04): beneficiary qualifies
#guard (canBringAction {claimant := Claimant.beneficiary, braceroInProgram := true, claimIsSavingsFund := true, courtInCaliforniaCompetent := true} == true)

-- other claimant (P04): not bracero, heir or beneficiary
#guard (canBringAction {claimant := Claimant.other, braceroInProgram := true, claimIsSavingsFund := true, courtInCaliforniaCompetent := true} == false)

-- not in Bracero program (P02): not a bracero
#guard (canBringAction {claimant := Claimant.bracero, braceroInProgram := false, claimIsSavingsFund := true, courtInCaliforniaCompetent := true} == false)

-- not a savings fund claim (P03 P04): claim must be savings fund
#guard (canBringAction {claimant := Claimant.bracero, braceroInProgram := true, claimIsSavingsFund := false, courtInCaliforniaCompetent := true} == false)

-- not competent CA court (P04): court of competent jurisdiction in state
#guard (canBringAction {claimant := Claimant.bracero, braceroInProgram := true, claimIsSavingsFund := true, courtInCaliforniaCompetent := false} == false)

-- (b) no deadline (P04): (b) has no date
#guard (canBringAction {claimant := Claimant.heir, braceroInProgram := true, claimIsSavingsFund := true, courtInCaliforniaCompetent := true, filingDate := {year := 2010, month := 3, day := 1}} == true)

-- filed Dec 31 2005 (P05): on or before deadline
#guard (protectedFromLimitationsDismissal {claimant := Claimant.bracero, braceroInProgram := true, claimIsSavingsFund := true, courtInCaliforniaCompetent := true, filingDate := {year := 2005, month := 12, day := 31}} == true)

-- filed Jan 1 2006 (P05): after deadline
#guard (protectedFromLimitationsDismissal {claimant := Claimant.bracero, braceroInProgram := true, claimIsSavingsFund := true, courtInCaliforniaCompetent := true, filingDate := {year := 2006, month := 1, day := 1}} == false)

-- heir filed Dec 30 2005 (P05): before deadline
#guard (protectedFromLimitationsDismissal {claimant := Claimant.heir, braceroInProgram := true, claimIsSavingsFund := true, courtInCaliforniaCompetent := true, filingDate := {year := 2005, month := 12, day := 30}} == true)

-- (c) other claimant (P05): wrong plaintiff
#guard (protectedFromLimitationsDismissal {claimant := Claimant.other, braceroInProgram := true, claimIsSavingsFund := true, courtInCaliforniaCompetent := true, filingDate := {year := 2004, month := 1, day := 1}} == false)

-- (c) not savings fund (P05): must arise from savings fund
#guard (protectedFromLimitationsDismissal {claimant := Claimant.bracero, braceroInProgram := true, claimIsSavingsFund := false, courtInCaliforniaCompetent := true, filingDate := {year := 2004, month := 1, day := 1}} == false)

-- (c) not in program (P02 P05): not a bracero
#guard (protectedFromLimitationsDismissal {claimant := Claimant.beneficiary, braceroInProgram := false, claimIsSavingsFund := true, courtInCaliforniaCompetent := true, filingDate := {year := 2004, month := 1, day := 1}} == false)

end CaliforniaLaw.CCP.S354_7
