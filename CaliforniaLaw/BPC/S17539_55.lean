/-!
# Business and Professions Code § 17539.55

Status: **passed**

## The law

Stats. 2009, Ch. 88, Sec. 5 (AB 176, 2009-10 session). In force from 2010-01-01.

**P01** (a) It shall be unlawful to operate a sweepstakes in this state through the use of a 900 number, unless the information provider registers with the Department of Justice as provided in this section within 10 days after causing any advertisement for the sweepstakes to be directed to any person in this state.

**P02** (b) The registration shall include the following information:

**P03** (1) Each 900 number to be used in the sweepstakes.

**P04** (2) The name and address of the information provider including corporate identity, if any, and the name and address for the information provider’s agent for service of process within the state.

**P05** (3) A copy of the information provider’s audio text, prerecorded, or live operator scripts.

**P06** (4) A copy of the official rules for the sweepstakes.

**P07** (5) For television, video, or any on-screen advertisements, a copy of the storyboard and video recording.

**P08** (6) For radio advertisements, a copy of the script and audio recording.

**P09** (7) For print or electronic form transmitted over the Internet, a copy of all advertisements.

**P10** (8) For direct mail solicitations, a copy of all principal solicitations.

**P11** (9) For telephone solicitations, a copy of the script.

**P12** (10) The names of the carriers that the information provider plans to utilize to carry the 900 number calls.

**P13** (c) The information provider shall pay an annual registration fee of fifty dollars ($50) for each 900 number used for sweepstakes purposes.

**P14** (d) It shall be unlawful for any information provider that operates a sweepstakes to make reference, in any contact with the public, to the fact that the information provider is registered with the Department of
Justice, as required by this section, or in any other manner imply that that registration represents approval of the sweepstakes by the Department of Justice.
-/

/-!
## Choices made where the text is open

- If a provider operates a 900-number sweepstakes in California but no ad has been directed to anyone in the state, I treat the operation as not unlawful (the 10-day clock has not started). Confirm, or say it should be unlawful without registration.
- "Within 10 days after" is read as day 10 being in time. Confirm.
- A registration that is late or missing any item in (b) is treated as not satisfying the exception, so the operation stays unlawful. Confirm that a late registration does not cure it.
- (d) is read as two separate bans: mentioning the registration at all, or implying approval. Confirm that merely mentioning registration is itself unlawful.
- The list of facts has no flag for "the provider operates a sweepstakes" for (d) (the only flag is for a 900-number sweepstakes in the state), so referenceUnlawful does not test that. The caller must supply only sweepstakes providers.
- The annual fee is computed from the number of 900 numbers only; when it falls due and renewals are not modelled.
- Operating a 900-number sweepstakes in the state with no advertisement yet directed to a person in the state and no registration: the 10-day clock has not started, so whether operation is unlawful is unclear.
- Reference to registration by a provider that operates a sweepstakes but not via a 900 number in California: whether (d) reaches it.
-/

/-!
## Points a checker marked as unclear or missing

- with no advertisement directed into CA, the 10-day clock never starts. The code treats operation as not unlawful under (a), which is a fair reading.
- treating an incomplete registration as no registration is a fair reading of 'registers ... as provided in this section'.
- referenceUnlawful does not check that the provider 'operates a sweepstakes' (P14). The only operation fact is 900-in-CA specific, so the condition cannot be expressed.
-/

namespace CaliforniaLaw.BPC.S17539_55

/-- Facts about one information provider and one sweepstakes (BPC 17539.55). -/
structure Case where
  /-- The provider operates a sweepstakes in California through a 900 number (P01). -/
  operatesSweepstakesBy900InState : Bool := false
  /-- Advertising for the sweepstakes has been directed to a person in California (P01). -/
  adDirectedToPersonInState : Bool := false
  /-- Days from the first such advertisement to the provider's registration with the Department of Justice; `none` if never registered (P01). -/
  daysFromFirstAdToRegistration : Option Nat := none
  /-- The registration contained all items required by subdivision (b), P02-P12 (applies only if registered). -/
  registrationComplete : Bool := true
  /-- Number of distinct 900 numbers used for sweepstakes purposes (P13). -/
  numbers900Used : Nat := 0
  /-- In some contact with the public, the provider referred to being registered with the Department of Justice (P14). -/
  refersToRegistration : Bool := false
  /-- In some contact with the public, the provider otherwise implied registration means the Department of Justice approved the sweepstakes (P14). -/
  impliesDojApproval : Bool := false
  deriving DecidableEq, Repr

/-- True if the provider's operation of the sweepstakes is unlawful under subdivision (a): it operates through a 900 number in the state and has not registered, completely, within 10 days after the first ad was directed to a person in the state. Does NOT cover subdivision (d) or penalties. -/
/-
(a) "It shall be unlawful to operate a sweepstakes in this state through the use of a 900
number, unless the information provider registers with the Department of Justice as provided
in this section within 10 days after causing any advertisement for the sweepstakes to be
directed to any person in this state."
(b) "The registration shall include the following information: ..."
Reading (plainest): the 10-day clock starts with the first ad, so with no ad directed in the
state the provider is not unlawful under this subdivision. Day 10 is in time; day 11 is late.
A late or incomplete registration does not satisfy the exception. (Listed in the open points above.)
-/
def operationUnlawful (c : Case) : Bool :=
  c.operatesSweepstakesBy900InState && c.adDirectedToPersonInState &&
  !(match c.daysFromFirstAdToRegistration with
    | some d => decide (d ≤ 10) && c.registrationComplete
    | none => false)

/-- Annual registration fee owed, in cents: $50 (5000 cents) per 900 number used. Does NOT cover any other cost. -/
/-
(c) "The information provider shall pay an annual registration fee of fifty dollars ($50) for
each 900 number used for sweepstakes purposes."
-/
def annualFeeCents (c : Case) : Nat :=
  5000 * c.numbers900Used

/-- True if the provider's public statements violate subdivision (d) (reference to registration or implied approval). Does NOT cover registration duties. -/
/-
(d) "It shall be unlawful for any information provider that operates a sweepstakes to make
reference, in any contact with the public, to the fact that the information provider is
registered with the Department of Justice ... or in any other manner imply that that
registration represents approval of the sweepstakes by the Department of Justice."
Reading: two separate limbs joined by "or".
-/
def referenceUnlawful (c : Case) : Bool :=
  c.refersToRegistration || c.impliesDojApproval

def liveCase : Case :=
  { operatesSweepstakesBy900InState := true, adDirectedToPersonInState := true }

#guard operationUnlawful ({} : Case) == false
#guard operationUnlawful liveCase == true
#guard operationUnlawful { liveCase with daysFromFirstAdToRegistration := some 0 } == false
#guard operationUnlawful { liveCase with daysFromFirstAdToRegistration := some 10 } == false
#guard operationUnlawful { liveCase with daysFromFirstAdToRegistration := some 11 } == true
#guard operationUnlawful { liveCase with daysFromFirstAdToRegistration := some 10, registrationComplete := false } == true
#guard operationUnlawful { liveCase with adDirectedToPersonInState := false } == false
#guard operationUnlawful { liveCase with operatesSweepstakesBy900InState := false } == false
#guard annualFeeCents ({} : Case) == 0
#guard annualFeeCents ({ numbers900Used := 1 } : Case) == 5000
#guard annualFeeCents ({ numbers900Used := 3 } : Case) == 15000
#guard referenceUnlawful ({} : Case) == false
#guard referenceUnlawful ({ refersToRegistration := true } : Case) == true
#guard referenceUnlawful ({ impliesDojApproval := true } : Case) == true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- never registered (P01): no registration
#guard (operationUnlawful {operatesSweepstakesBy900InState := true, adDirectedToPersonInState := true, daysFromFirstAdToRegistration := (none : Option Nat)} == true)

-- registered on day 10 (P01): within 10 days
#guard (operationUnlawful {operatesSweepstakesBy900InState := true, adDirectedToPersonInState := true, daysFromFirstAdToRegistration := some 10} == false)

-- registered on day 11 (P01): late
#guard (operationUnlawful {operatesSweepstakesBy900InState := true, adDirectedToPersonInState := true, daysFromFirstAdToRegistration := some 11} == true)

-- registered on day 9 (P01): within 10 days
#guard (operationUnlawful {operatesSweepstakesBy900InState := true, adDirectedToPersonInState := true, daysFromFirstAdToRegistration := some 9} == false)

-- registered same day (P01): within 10 days
#guard (operationUnlawful {operatesSweepstakesBy900InState := true, adDirectedToPersonInState := true, daysFromFirstAdToRegistration := some 0} == false)

-- timely but incomplete registration (P01 P02): must register as provided in this section, which requires the (b) items
#guard (operationUnlawful {operatesSweepstakesBy900InState := true, adDirectedToPersonInState := true, daysFromFirstAdToRegistration := some 5, registrationComplete := false} == true)

-- no 900 sweepstakes operated (P01): subdivision (a) covers only operating a 900-number sweepstakes in state
#guard (operationUnlawful {operatesSweepstakesBy900InState := false, adDirectedToPersonInState := true, daysFromFirstAdToRegistration := (none : Option Nat)} == false)

-- fee for 0, 1, 3 numbers (P13): $50 per number
#guard (annualFeeCents {numbers900Used := 0} == 0 && annualFeeCents {numbers900Used := 1} == 5000 && annualFeeCents {numbers900Used := 3} == 15000)

-- fee for 10 numbers (P13): 10 x 5000
#guard (annualFeeCents {numbers900Used := 10, operatesSweepstakesBy900InState := true} == 50000)

-- refers to registration (P14): reference to registration is unlawful
#guard (referenceUnlawful {operatesSweepstakesBy900InState := true, refersToRegistration := true} == true)

-- implies DOJ approval (P14): implying approval is unlawful
#guard (referenceUnlawful {operatesSweepstakesBy900InState := true, impliesDojApproval := true} == true)

-- both reference and implication (P14): either suffices
#guard (referenceUnlawful {operatesSweepstakesBy900InState := true, refersToRegistration := true, impliesDojApproval := true} == true)

-- no reference (P14): nothing said about registration
#guard (referenceUnlawful {operatesSweepstakesBy900InState := true, adDirectedToPersonInState := true, daysFromFirstAdToRegistration := some 3} == false)

end CaliforniaLaw.BPC.S17539_55
