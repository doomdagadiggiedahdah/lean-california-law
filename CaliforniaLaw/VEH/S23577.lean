/-!
# Vehicle Code § 23577

Status: **passed**

## The law

Stats. 2018, Ch. 177, Sec. 1 (AB 2717, 2017-18 session). In force from 2019-01-01.

**P01** (a) If a person is convicted of a violation of Section 23152 or 23153, and at the time of the arrest leading to that conviction that person willfully refused a peace officer’s request to submit to, or willfully failed to complete, the breath or urine tests pursuant to Section 23612, the court shall impose the following penalties:

**P02** (1) If the person is convicted of a first violation of Section 23152, notwithstanding any other provision of subdivision (a) of Section 23538, the terms and conditions of probation shall include the conditions in paragraph (1) of subdivision (a) of Section 23538.

**P03** (2) If the person is convicted of a first violation of Section 23153, the punishment shall be enhanced by an imprisonment of 48 continuous hours in the county jail, whether or not probation is granted and no part of which may be stayed, unless the person is sentenced to, and incarcerated in, the state prison and the execution of that sentence is not stayed.

**P04** (3) If the person is convicted of a second violation of Section 23152, punishable under Section 23540, or a second violation of Section 23153, punishable under Section 23560, the punishment shall be enhanced by an imprisonment of 96 hours in the county
jail, whether or not probation is granted and no part of which may be stayed, unless the person is sentenced to, and incarcerated in, the state prison and execution of that sentence is not stayed.

**P05** (4) If the person is convicted of a third violation of Section 23152, punishable under Section 23546, the punishment shall be enhanced by an imprisonment of 10 days in the county jail, whether or not probation is granted and no part of which may be stayed.

**P06** (5) If the person is convicted of a fourth or subsequent violation of Section 23152, punishable under Section 23550 or 23550.5, the punishment shall be enhanced by imprisonment of 18 days in the county jail, whether or not probation is granted and no part of which may be stayed.

**P07** (b) The willful refusal or failure to complete the
breath or urine test required pursuant to Section 23612 shall be pled and proven.

**P08** (c) The penalties in this section do not apply to a person who refused to submit to or complete a blood test pursuant to Section 23612.

**P09** This section does not prohibit imposition of administrative actions involving driving privileges.
-/

/-!
## Choices made where the text is open

- P08: if a person refused a blood test AND also refused breath or urine, do the penalties apply? I took the plainest reading: any blood-test refusal removes them (refusalQualifies is false).
- P05 and P06 have no state-prison "unless" clause, so I did not let state prison displace the 10-day and 18-day enhancements (only P03 and P04 have it). Confirm.
- P04: the state-prison "unless" is applied to both a second 23152 and a second 23153, as the sentence is worded.
- "10 days" and "18 days" are read as 24-hour days (14400 and 25920 minutes).
- P03-P06 minimums: I return the stated fixed amount as the minimum added jail time; the section gives no range.
- P03: a third or later 23153 gets no enhancement because the section names none.
- P07 "pled and proven" is required before any penalty (including the P02 probation conditions).
- A person who willfully refused the breath or urine test and also refused or failed a blood test: P08 excludes "a person who refused ... a blood test", but it is unclear whether that excludes someone who also refused breath/urine.
-/

/-!
## Points a checker marked as unclear or missing

- P08 excludes 'a person who refused to submit to or complete a blood test'. The code removes the penalties whenever a blood-test refusal is present, even if a breath or urine test was also refused. That is a fair literal reading.
- For a second violation, the code applies 'punishable under' 23540/23560 through one Bool, without checking which section matches which offense. This relies on the facts being entered correctly.
- P09 (administrative actions on driving privileges) has no effect on the computed answers, and none is needed.
-/

namespace CaliforniaLaw.VEH.S23577

/-- Which offense the conviction is for (P01). -/
inductive Offense where
  | s23152
  | s23153
  deriving DecidableEq, Repr

/-- Facts about one conviction under Vehicle Code 23152 or 23153. -/
structure Case where
  /-- The offense of conviction (P01). -/
  offense : Offense := Offense.s23152
  /-- Which violation this is, counting the current one together with prior qualifying violations: 1 = first, 2 = second, 3 = third, 4 = fourth or later (P02-P06). -/
  violationNumber : Nat := 1
  /-- For a second or later violation: the conviction is punishable under the section named for its tier, i.e. 23540 (second 23152), 23560 (second 23153), 23546 (third 23152), or 23550 / 23550.5 (fourth or later 23152) (P04-P06). Leave true for a first violation. If false for a second or later violation, paragraphs (3)-(5) do not apply. -/
  punishableUnderNamedSection : Bool := true
  /-- At the arrest leading to the conviction, the person willfully refused an officer's request to submit to, or willfully failed to complete, the breath or urine test under Section 23612 (P01). -/
  willfulRefusalBreathOrUrine : Bool := false
  /-- The refusal or failure was pled and proven (P07). -/
  pledAndProven : Bool := false
  /-- At that arrest the person also refused to submit to or failed to complete a blood test under Section 23612, whether or not they also refused breath or urine (P08). P08 excludes a person who refused a blood test; the section does not say what happens if they also refused breath or urine. -/
  refusedOrFailedBloodTest : Bool := false
  /-- The person is sentenced to and incarcerated in state prison and that sentence is not stayed (P03, P04). -/
  statePrisonNotStayed : Bool := false
  deriving DecidableEq, Repr

/-- Helper: the refusal conditions are met (willful refusal, pled and proven, no blood-test refusal). -/
/- P01: "willfully refused a peace officer's request to submit to, or willfully failed to complete, the breath or urine tests"
   P07: "shall be pled and proven."
   P08: "The penalties in this section do not apply to a person who refused to submit to or complete a blood test".
   Plainest reading: any blood-test refusal removes the penalties, even if breath or urine was also refused (see the open points above). -/
def refusalQualifies (c : Case) : Bool :=
  c.willfulRefusalBreathOrUrine && c.pledAndProven && !c.refusedOrFailedBloodTest

/-- Minimum added county jail imprisonment, in minutes, that the court must impose under this section
(P03-P06: 48 hours, 96 hours, 10 days, 18 days; none, 0, if no enhancement applies, including a first 23152, a third or later 23153,
or where state prison displaces it). Does NOT cover other penalties, probation conditions, or administrative driving-privilege actions. -/
/- P03: first 23153: "enhanced by an imprisonment of 48 continuous hours in the county jail ... unless the person is sentenced to, and incarcerated in, the state prison"
   P04: second violation (23152 under 23540, or 23153 under 23560): 96 hours, same state prison "unless".
   P05: third 23152 under 23546: 10 days, no state prison exception.
   P06: fourth or subsequent 23152 under 23550 or 23550.5: 18 days, no state prison exception.
   Days are read as 24 hours each. -/
def jailEnhancementMinutes (c : Case) : Nat :=
  if !refusalQualifies c then 0
  else if c.violationNumber == 1 then
    if c.offense == Offense.s23153 && !c.statePrisonNotStayed then 48 * 60 else 0
  else if c.violationNumber == 2 then
    if c.punishableUnderNamedSection && !c.statePrisonNotStayed then 96 * 60 else 0
  else if c.violationNumber == 3 then
    if c.offense == Offense.s23152 && c.punishableUnderNamedSection then 10 * 24 * 60 else 0
  else if c.violationNumber ≥ 4 then
    if c.offense == Offense.s23152 && c.punishableUnderNamedSection then 18 * 24 * 60 else 0
  else 0

/-- Whether, for a first violation of 23152 with a qualifying refusal, the probation terms must include the conditions in paragraph (1) of subdivision (a) of Section 23538 (P02).
Does NOT cover what those conditions are. -/
/- P02: "If the person is convicted of a first violation of Section 23152, notwithstanding any other provision of subdivision (a) of Section 23538,
   the terms and conditions of probation shall include the conditions in paragraph (1) of subdivision (a) of Section 23538." -/
def mustAddProbationConditions (c : Case) : Bool :=
  refusalQualifies c && c.offense == Offense.s23152 && c.violationNumber == 1

/-- Test helper: a qualifying refusal. -/
def refuser : Case :=
  { willfulRefusalBreathOrUrine := true, pledAndProven := true }

#guard jailEnhancementMinutes { refuser with offense := Offense.s23153 } == 2880
#guard jailEnhancementMinutes { refuser with offense := Offense.s23153, statePrisonNotStayed := true } == 0
#guard jailEnhancementMinutes refuser == 0
#guard jailEnhancementMinutes { refuser with violationNumber := 2 } == 5760
#guard jailEnhancementMinutes { refuser with violationNumber := 2, offense := Offense.s23153, statePrisonNotStayed := true } == 0
#guard jailEnhancementMinutes { refuser with violationNumber := 2, punishableUnderNamedSection := false } == 0
#guard jailEnhancementMinutes { refuser with violationNumber := 3 } == 14400
#guard jailEnhancementMinutes { refuser with violationNumber := 3, offense := Offense.s23153 } == 0
#guard jailEnhancementMinutes { refuser with violationNumber := 4 } == 25920
#guard jailEnhancementMinutes { refuser with violationNumber := 4, statePrisonNotStayed := true } == 25920
#guard jailEnhancementMinutes { refuser with violationNumber := 4, offense := Offense.s23153 } == 0
#guard jailEnhancementMinutes { refuser with offense := Offense.s23153, pledAndProven := false } == 0
#guard jailEnhancementMinutes { refuser with offense := Offense.s23153, refusedOrFailedBloodTest := true } == 0
#guard mustAddProbationConditions refuser == true
#guard mustAddProbationConditions { refuser with offense := Offense.s23153 } == false
#guard mustAddProbationConditions { refuser with violationNumber := 2 } == false
#guard mustAddProbationConditions { refuser with pledAndProven := false } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- first 23152 refusal: no jail enhancement (P02): P02 gives probation conditions, not jail
#guard (jailEnhancementMinutes {offense := Offense.s23152, violationNumber := 1, willfulRefusalBreathOrUrine := true, pledAndProven := true} == 0)

-- first 23152 refusal: probation conditions (P02): P02
#guard (mustAddProbationConditions {offense := Offense.s23152, violationNumber := 1, willfulRefusalBreathOrUrine := true, pledAndProven := true} == true)

-- first 23153 refusal: probation conditions not required (P02): P02 only for 23152
#guard (mustAddProbationConditions {offense := Offense.s23153, violationNumber := 1, willfulRefusalBreathOrUrine := true, pledAndProven := true} == false)

-- second 23152 refusal: no probation conditions under P02 (P02): P02 only first violation
#guard (mustAddProbationConditions {offense := Offense.s23152, violationNumber := 2, willfulRefusalBreathOrUrine := true, pledAndProven := true} == false)

-- first 23152 no refusal (P01 P02): needs willful refusal
#guard (mustAddProbationConditions {offense := Offense.s23152, violationNumber := 1} == false)

-- first 23153 refusal: 48 hours (P03): 48 h x 60 = 2880
#guard (jailEnhancementMinutes {offense := Offense.s23153, violationNumber := 1, willfulRefusalBreathOrUrine := true, pledAndProven := true} == 2880)

-- first 23153 refusal, state prison not stayed (P03): unless incarcerated in state prison
#guard (jailEnhancementMinutes {offense := Offense.s23153, violationNumber := 1, willfulRefusalBreathOrUrine := true, pledAndProven := true, statePrisonNotStayed := true} == 0)

-- second 23152 refusal: 96 hours (P04): 96 h x 60 = 5760
#guard (jailEnhancementMinutes {offense := Offense.s23152, violationNumber := 2, willfulRefusalBreathOrUrine := true, pledAndProven := true} == 5760)

-- second 23153 refusal: 96 hours (P04): P04 covers second 23153 under 23560
#guard (jailEnhancementMinutes {offense := Offense.s23153, violationNumber := 2, willfulRefusalBreathOrUrine := true, pledAndProven := true} == 5760)

-- second 23153 refusal, state prison (P04): P04 state prison exception
#guard (jailEnhancementMinutes {offense := Offense.s23153, violationNumber := 2, willfulRefusalBreathOrUrine := true, pledAndProven := true, statePrisonNotStayed := true} == 0)

-- second 23152 not punishable under 23540 (P04): P04 requires punishable under 23540
#guard (jailEnhancementMinutes {offense := Offense.s23152, violationNumber := 2, punishableUnderNamedSection := false, willfulRefusalBreathOrUrine := true, pledAndProven := true} == 0)

-- third 23152 refusal: 10 days (P05): 10 x 1440 = 14400
#guard (jailEnhancementMinutes {offense := Offense.s23152, violationNumber := 3, willfulRefusalBreathOrUrine := true, pledAndProven := true} == 14400)

-- third 23152, state prison does not displace (P05): P05 has no state prison exception
#guard (jailEnhancementMinutes {offense := Offense.s23152, violationNumber := 3, willfulRefusalBreathOrUrine := true, pledAndProven := true, statePrisonNotStayed := true} == 14400)

-- fourth 23152 refusal: 18 days (P06): 18 x 1440 = 25920
#guard (jailEnhancementMinutes {offense := Offense.s23152, violationNumber := 4, willfulRefusalBreathOrUrine := true, pledAndProven := true} == 25920)

-- fourth 23152, state prison (P06): P06 has no state prison exception
#guard (jailEnhancementMinutes {offense := Offense.s23152, violationNumber := 4, willfulRefusalBreathOrUrine := true, pledAndProven := true, statePrisonNotStayed := true} == 25920)

-- third 23153 refusal: none (P05): no paragraph covers third 23153
#guard (jailEnhancementMinutes {offense := Offense.s23153, violationNumber := 3, willfulRefusalBreathOrUrine := true, pledAndProven := true} == 0)

-- no refusal (P01): needs willful refusal of breath or urine
#guard (jailEnhancementMinutes {offense := Offense.s23153, violationNumber := 1, pledAndProven := true} == 0)

-- refusal not pled and proven (P07): P07 refusal must be pled and proven
#guard (jailEnhancementMinutes {offense := Offense.s23153, violationNumber := 1, willfulRefusalBreathOrUrine := true} == 0)

-- blood test refusal only (P08): P08 penalties do not apply to blood refusal
#guard (jailEnhancementMinutes {offense := Offense.s23153, violationNumber := 1, pledAndProven := true, refusedOrFailedBloodTest := true} == 0)

end CaliforniaLaw.VEH.S23577
