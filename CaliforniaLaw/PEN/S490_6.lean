/-!
# Penal Code § 490.6

Status: **passed**

## The law

Stats. 1996, Ch. 731, Sec. 1 (AB 2482, 1995-96 session). In force from 1997-01-01.

**P01** (a) A person employed by an amusement park may detain a person for a reasonable time for the purpose of conducting an investigation in a reasonable manner whenever the person employed by the amusement park has probable cause to believe the person to be detained is violating lawful amusement park rules.

**P02** (b) If any person admitted to an amusement park refuses or fails to follow lawful amusement park rules, after being so informed, then an amusement park employee may request that the
person either comply or leave the premises.

**P03** If the person refuses to leave the premises or comply with lawful park rules, then the person shall be deemed to be intentionally interfering with and obstructing those attempting to carry on a lawful business within the meaning of Section 602.1.

**P04** (c) In any civil action brought by any person resulting from a detention or an arrest by a person employed by an amusement park, it shall be a defense to that action that the amusement park employee detaining or arresting the person had probable cause to believe that the person was not following lawful amusement park rules and that the amusement park employee acted reasonably under all the circumstances.
-/

/-!
## Choices made where the text is open

- "Reasonable time" and "reasonable manner" in P01, and "acted reasonably under all the circumstances" in P04, are left to a court; they are taken as given Bool facts.
- P03 deems obstruction on refusal "to leave or comply"; I read it as also needing the P02 conditions (admitted, informed refusal, employee request). Is that right, or can the deeming arise without a request?
- P04 covers "detention or arrest"; the defense is modelled with the same probable cause fact as P01. Should the arrest case have a separate fact?
- Whether hasDefense should be true when no civil action has been brought (civilActionBrought = false); the defense exists only "in any civil action".
- Whether deemedObstructing depends on the actor being a park employee (employedByPark = false), since the request in (b) is made by "an amusement park employee".
-/

/-!
## Points a checker marked as unclear or missing

- P03 'refuses to leave the premises or comply' is captured by a single refusedRequest flag; whether refusing either option suffices or refusing both is needed is left to the fact-finder. That is a fair encoding.
- P02 covers 'refuses or fails' while P03 says only 'refuses'. The code uses one flag for P03's refusal, which is fair.
- hasDefense reuses the P01 probableCause flag ('is violating') for P04 ('was not following'). These are substantively the same belief.
-/

namespace CaliforniaLaw.PEN.S490_6

/-- Facts about an incident at an amusement park. Source: PEN 490.6. -/
structure Case where
  /-- The actor is employed by the amusement park. P01, P02, P04 -/
  employedByPark : Bool := true
  /-- The employee has probable cause to believe the person is violating park rules. P01 -/
  probableCause : Bool := false
  /-- The park rules concerned are lawful. P01, P02 -/
  rulesLawful : Bool := true
  /-- The detention is for a reasonable time, for the purpose of an investigation. P01 -/
  detentionReasonableTime : Bool := true
  /-- The investigation is conducted in a reasonable manner. P01 -/
  investigationReasonableManner : Bool := true
  /-- The person was admitted to the park. P02 -/
  admitted : Bool := true
  /-- The person refused or failed to follow park rules after being informed of them. P02 -/
  refusedAfterInformed : Bool := false
  /-- An employee requested that the person comply or leave. P02 -/
  requestedComplyOrLeave : Bool := false
  /-- The person refused to leave or comply after the request. P03 -/
  refusedRequest : Bool := false
  /-- A civil action was brought over a detention or arrest by the employee. P04 -/
  civilActionBrought : Bool := false
  /-- The employee acted reasonably under all the circumstances. P04 -/
  actedReasonably : Bool := true
  deriving DecidableEq, Repr

/-- Whether the employee is authorized under (a) to detain the person (for investigation). Does NOT cover arrests or other detention law. -/
-- "A person employed by an amusement park may detain a person for a reasonable time for the
-- purpose of conducting an investigation in a reasonable manner whenever the person employed by
-- the amusement park has probable cause to believe the person to be detained is violating lawful
-- amusement park rules."
def mayDetain (c : Case) : Bool :=
  c.employedByPark && c.probableCause && c.rulesLawful
    && c.detentionReasonableTime && c.investigationReasonableManner

/-- Whether the person is deemed under (b) to be intentionally interfering with and obstructing a lawful business within Section 602.1. Does NOT decide criminal liability beyond that deeming. -/
-- "If any person admitted to an amusement park refuses or fails to follow lawful amusement park
-- rules, after being so informed, then an amusement park employee may request that the person
-- either comply or leave the premises. If the person refuses to leave the premises or comply with
-- lawful park rules, then the person shall be deemed to be intentionally interfering with and
-- obstructing those attempting to carry on a lawful business within the meaning of Section 602.1."
-- Plainest reading: all of admission, informed refusal, an employee's request and a refusal of
-- that request are needed.
def deemedObstructing (c : Case) : Bool :=
  c.admitted && c.refusedAfterInformed && c.rulesLawful && c.employedByPark
    && c.requestedComplyOrLeave && c.refusedRequest

/-- Whether the (c) defense is available in the civil action: probable cause to believe the person was not following lawful rules, and reasonable action under all circumstances. Does NOT say who wins the case. -/
-- "In any civil action brought by any person resulting from a detention or an arrest by a person
-- employed by an amusement park, it shall be a defense to that action that the amusement park
-- employee detaining or arresting the person had probable cause to believe that the person was not
-- following lawful amusement park rules and that the amusement park employee acted reasonably
-- under all the circumstances."
def hasDefense (c : Case) : Bool :=
  c.civilActionBrought && c.employedByPark && c.probableCause && c.rulesLawful && c.actedReasonably

#guard mayDetain { probableCause := true } == true
#guard mayDetain { probableCause := false } == false
#guard mayDetain { probableCause := true, detentionReasonableTime := false } == false
#guard mayDetain { probableCause := true, investigationReasonableManner := false } == false
#guard mayDetain { probableCause := true, rulesLawful := false } == false
#guard deemedObstructing { refusedAfterInformed := true, requestedComplyOrLeave := true, refusedRequest := true } == true
#guard deemedObstructing { refusedAfterInformed := true, requestedComplyOrLeave := true, refusedRequest := false } == false
#guard deemedObstructing { refusedAfterInformed := true, requestedComplyOrLeave := false, refusedRequest := true } == false
#guard deemedObstructing { admitted := false, refusedAfterInformed := true, requestedComplyOrLeave := true, refusedRequest := true } == false
#guard hasDefense { civilActionBrought := true, probableCause := true } == true
#guard hasDefense { civilActionBrought := true, probableCause := true, actedReasonably := false } == false
#guard hasDefense { civilActionBrought := false, probableCause := true } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- detain: all conditions met (P01): employee with probable cause, reasonable time and manner, lawful rules
#guard (mayDetain {probableCause := true} == true)

-- detain: no probable cause (P01): probable cause is required
#guard (mayDetain {probableCause := false} == false)

-- detain: not park employee (P01): only a person employed by the park
#guard (mayDetain {employedByPark := false, probableCause := true} == false)

-- detain: rules not lawful (P01): must be lawful park rules
#guard (mayDetain {probableCause := true, rulesLawful := false} == false)

-- detain: unreasonable time (P01): only for a reasonable time
#guard (mayDetain {probableCause := true, detentionReasonableTime := false} == false)

-- detain: unreasonable manner (P01): investigation in a reasonable manner
#guard (mayDetain {probableCause := true, investigationReasonableManner := false} == false)

-- detain: person not admitted (P01): (a) applies to any person, admission not required
#guard (mayDetain {probableCause := true, admitted := false} == true)

-- obstructing: full chain (P02 P03): failed after informed, asked to comply or leave, refused
#guard (deemedObstructing {refusedAfterInformed := true, requestedComplyOrLeave := true, refusedRequest := true} == true)

-- obstructing: did not refuse request (P02 P03): must refuse to leave or comply
#guard (deemedObstructing {refusedAfterInformed := true, requestedComplyOrLeave := true, refusedRequest := false} == false)

-- obstructing: no request made (P02 P03): refusal follows a request
#guard (deemedObstructing {refusedAfterInformed := true, requestedComplyOrLeave := false, refusedRequest := true} == false)

-- obstructing: not informed/failing first (P02 P03): request only authorized after failure following being informed
#guard (deemedObstructing {refusedAfterInformed := false, requestedComplyOrLeave := true, refusedRequest := true} == false)

-- obstructing: not admitted (P02 P03): (b) covers persons admitted to the park
#guard (deemedObstructing {admitted := false, refusedAfterInformed := true, requestedComplyOrLeave := true, refusedRequest := true} == false)

-- obstructing: rules not lawful (P02 P03): only lawful park rules
#guard (deemedObstructing {rulesLawful := false, refusedAfterInformed := true, requestedComplyOrLeave := true, refusedRequest := true} == false)

-- defense: probable cause and reasonable (P04): both elements present
#guard (hasDefense {civilActionBrought := true, probableCause := true, actedReasonably := true} == true)

-- defense: no probable cause (P04): probable cause required
#guard (hasDefense {civilActionBrought := true, probableCause := false} == false)

-- defense: acted unreasonably (P04): must act reasonably under all circumstances
#guard (hasDefense {civilActionBrought := true, probableCause := true, actedReasonably := false} == false)

-- defense: rules not lawful (P04): probable cause of not following lawful rules
#guard (hasDefense {civilActionBrought := true, probableCause := true, rulesLawful := false} == false)

-- defense: not park employee (P04): detention by a person employed by the park
#guard (hasDefense {civilActionBrought := true, probableCause := true, employedByPark := false} == false)

-- defense: detention time element not required (P04): (c) lists only probable cause and acting reasonably
#guard (hasDefense {civilActionBrought := true, probableCause := true, actedReasonably := true, detentionReasonableTime := false} == true)

end CaliforniaLaw.PEN.S490_6
