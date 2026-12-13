/-!
# Code of Civil Procedure § 426.30

Status: **passed**

## The law

Stats. 1971, Ch. 244. In force from between 1971-01-01 and 1973-01-01 (exact day not in files).

**P01** (a) Except as otherwise provided by statute, if a party against whom a complaint has been filed and served fails to allege in a cross-complaint any related cause of action which (at the time of serving his answer to the complaint) he has against the plaintiff, such party may not thereafter in any other action assert against the plaintiff the related cause of action not pleaded.

**P02** (b) This section does not apply if either of the following are established:

**P03** (1) The court in which the action is pending does not have
jurisdiction to render a personal judgment against the person who failed to plead the related cause of action.

**P04** (2) The person who failed to plead the related cause of action did not file an answer to the complaint against him.
-/

/-!
## Choices made where the text is open

- If the party filed no answer, I treat the bar as off (P04), as the text says. Please confirm that "established" only means the fact is true, and who has the burden of proof is not modelled.
- The bar is modelled only for "any other action"; the header fact assertingInOtherAction is required for the bar.
- When all elements are met but the party is not (yet) asserting the claim in another action (`assertingInOtherAction = false`): whether the party is "barred" (the bar exists) or not (nothing to bar) is not settled by the words.
-/

/-!
## Points a checker marked as unclear or missing

- 'related cause of action' and the time the claim arose are reduced to single booleans, so their underlying definitions cannot be checked here.
-/

namespace CaliforniaLaw.CCP.S426_30

/-- Facts about a party who did not plead a cross-complaint (CCP 426.30). -/
structure Case where
  /-- P01: a complaint was filed against this party and served on them. -/
  complaintFiledAndServed : Bool := false
  /-- P01: the party failed to allege the claim in a cross-complaint. -/
  failedToCrossComplain : Bool := false
  /-- P01: the claim is a "related cause of action" (court-decided question; one yes/no). -/
  causeIsRelated : Bool := false
  /-- P01: the party already had the claim when serving the answer. -/
  hadClaimAtAnswerTime : Bool := false
  /-- P01: the claim is against the plaintiff of the complaint. -/
  claimAgainstPlaintiff : Bool := false
  /-- P01: another statute provides otherwise ("except as otherwise provided by statute"). -/
  statuteProvidesOtherwise : Bool := false
  /-- P03: the court where the action is pending lacks jurisdiction to render a personal judgment against the party. -/
  courtLacksPersonalJurisdiction : Bool := false
  /-- P04: the party filed an answer to the complaint. -/
  filedAnswer : Bool := false
  /-- P01: the party now tries to assert the claim in another action against the plaintiff. -/
  assertingInOtherAction : Bool := false
  deriving DecidableEq, Repr

/-- Answer: 1 if the party is barred from asserting the unpleaded claim in the other action, 0 otherwise.
Does NOT cover other bars (e.g. CCP 426.40 exceptions) or any remedy. -/
-- P01 "(a) Except as otherwise provided by statute, if a party against whom a complaint has been filed and served
-- fails to allege in a cross-complaint any related cause of action which (at the time of serving his answer to the
-- complaint) he has against the plaintiff, such party may not thereafter in any other action assert against the
-- plaintiff the related cause of action not pleaded."
-- P02 "(b) This section does not apply if either of the following are established:"
-- P03 "(1) The court in which the action is pending does not have jurisdiction to render a personal judgment against
-- the person who failed to plead the related cause of action."
-- P04 "(2) The person who failed to plead the related cause of action did not file an answer to the complaint against him."
-- Reading: either exception alone switches the bar off. Absence of an answer also means there was no
-- "time of serving his answer", so the bar is off in that case too.
def barred (c : Case) : Nat :=
  if c.complaintFiledAndServed && c.failedToCrossComplain && c.causeIsRelated
      && c.hadClaimAtAnswerTime && c.claimAgainstPlaintiff && c.assertingInOtherAction
      && !c.statuteProvidesOtherwise
      && !c.courtLacksPersonalJurisdiction && c.filedAnswer
  then 1 else 0

def fullCase : Case :=
  { complaintFiledAndServed := true, failedToCrossComplain := true, causeIsRelated := true,
    hadClaimAtAnswerTime := true, claimAgainstPlaintiff := true, assertingInOtherAction := true,
    filedAnswer := true }

#guard barred fullCase == 1
#guard barred {} == 0
#guard barred { fullCase with courtLacksPersonalJurisdiction := true } == 0
#guard barred { fullCase with filedAnswer := false } == 0
#guard barred { fullCase with statuteProvidesOtherwise := true } == 0
#guard barred { fullCase with causeIsRelated := false } == 0
#guard barred { fullCase with claimAgainstPlaintiff := false } == 0
#guard barred { fullCase with hadClaimAtAnswerTime := false } == 0
#guard barred { fullCase with failedToCrossComplain := false } == 0
#guard barred { fullCase with complaintFiledAndServed := false } == 0
#guard barred { fullCase with assertingInOtherAction := false } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- all elements met, answer filed (P01): every element of (a) present, no exception
#guard (barred {complaintFiledAndServed := true, failedToCrossComplain := true, causeIsRelated := true, hadClaimAtAnswerTime := true, claimAgainstPlaintiff := true, assertingInOtherAction := true, filedAnswer := true} == 1)

-- another statute provides otherwise (P01): except as otherwise provided by statute
#guard (barred {complaintFiledAndServed := true, failedToCrossComplain := true, causeIsRelated := true, hadClaimAtAnswerTime := true, claimAgainstPlaintiff := true, assertingInOtherAction := true, filedAnswer := true, statuteProvidesOtherwise := true} == 0)

-- court lacks personal jurisdiction (P02 P03): exception (b)(1)
#guard (barred {complaintFiledAndServed := true, failedToCrossComplain := true, causeIsRelated := true, hadClaimAtAnswerTime := true, claimAgainstPlaintiff := true, assertingInOtherAction := true, filedAnswer := true, courtLacksPersonalJurisdiction := true} == 0)

-- no answer filed (P02 P04): exception (b)(2)
#guard (barred {complaintFiledAndServed := true, failedToCrossComplain := true, causeIsRelated := true, hadClaimAtAnswerTime := true, claimAgainstPlaintiff := true, assertingInOtherAction := true, filedAnswer := false} == 0)

-- both exceptions (P02 P03 P04): either exception suffices
#guard (barred {complaintFiledAndServed := true, failedToCrossComplain := true, causeIsRelated := true, hadClaimAtAnswerTime := true, claimAgainstPlaintiff := true, assertingInOtherAction := true, filedAnswer := false, courtLacksPersonalJurisdiction := true} == 0)

-- cause not related (P01): only related causes of action are barred
#guard (barred {complaintFiledAndServed := true, failedToCrossComplain := true, causeIsRelated := false, hadClaimAtAnswerTime := true, claimAgainstPlaintiff := true, assertingInOtherAction := true, filedAnswer := true} == 0)

-- claim arose after answer (P01): must have had the claim at time of serving answer
#guard (barred {complaintFiledAndServed := true, failedToCrossComplain := true, causeIsRelated := true, hadClaimAtAnswerTime := false, claimAgainstPlaintiff := true, assertingInOtherAction := true, filedAnswer := true} == 0)

-- claim not against plaintiff (P01): bar is only against the plaintiff
#guard (barred {complaintFiledAndServed := true, failedToCrossComplain := true, causeIsRelated := true, hadClaimAtAnswerTime := true, claimAgainstPlaintiff := false, assertingInOtherAction := true, filedAnswer := true} == 0)

-- complaint not filed and served (P01): applies to a party against whom a complaint has been filed and served
#guard (barred {complaintFiledAndServed := false, failedToCrossComplain := true, causeIsRelated := true, hadClaimAtAnswerTime := true, claimAgainstPlaintiff := true, assertingInOtherAction := true, filedAnswer := true} == 0)

-- claim was cross-complained (P01): no failure to plead
#guard (barred {complaintFiledAndServed := true, failedToCrossComplain := false, causeIsRelated := true, hadClaimAtAnswerTime := true, claimAgainstPlaintiff := true, assertingInOtherAction := true, filedAnswer := true} == 0)

-- nothing true (P01): no elements
#guard (barred {} == 0)

-- statute otherwise and no answer (P01 P04): two escapes at once
#guard (barred {complaintFiledAndServed := true, failedToCrossComplain := true, causeIsRelated := true, hadClaimAtAnswerTime := true, claimAgainstPlaintiff := true, assertingInOtherAction := true, statuteProvidesOtherwise := true} == 0)

end CaliforniaLaw.CCP.S426_30
