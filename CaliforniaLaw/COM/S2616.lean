/-!
# Commercial Code § 2616

Status: **passed**

## The law

Stats. 1963, Ch. 819. In force from between 1963-01-01 and 1965-01-01 (exact day not in files).

**P01** (1) Where the buyer receives notification of a material or indefinite delay or an allocation justified under the preceding section he may by written notification to the seller as to any delivery concerned, and where the prospective deficiency substantially impairs the value of the whole contract under the provisions of this division relating to breach of installment contracts (Section 2612), then also as to the whole,

**P02** (a) Terminate and thereby discharge any unexecuted portion of the contract; or

**P03** (b) Modify the contract by agreeing to take his available quota in
substitution.

**P04** (2) If after receipt of such notification from the seller the buyer fails so to modify the contract within a reasonable time not exceeding 30 days the contract lapses with respect to any deliveries affected.

**P05** (3) The provisions of this section may not be negated by agreement except insofar as the seller has assumed a greater obligation under the preceding section.
-/

/-!
## Choices made where the text is open

- P04 "not exceeding 30 days": I treat day 30 as still within time and lapse from day 31 (daysSinceNotice > 30) unless a shorter reasonable time has elapsed. A court may read it otherwise.
- P05 "except insofar as the seller has assumed a greater obligation": I treat a negation limited to that greater obligation as switching off the buyer's termination right and lapse; other negations are ignored. "Insofar as" may mean only partial displacement, which the header cannot express.
- P01 "where the prospective deficiency substantially impairs the value of the whole contract": left to the caller as one yes/no (deficiencyImpairsWhole).
- P03 modification option: no output models it (only a buyerModified input); who decides whether a purported modification is valid is not modelled.
- Termination and lapse are independent in my model (a buyer who terminated may also be flagged as lapsed if the notice date passes); a person should decide if lapse should be excluded after termination.
- terminationScope when the buyer has not given written notice or has elected to modify rather than terminate: unclear whether the function reports the available right or the right actually exercised.
- terminationScope when the buyer has already modified the contract.
- Agreement negating the section limited to the seller's greater obligation under the preceding section: effect depends on that other section.
- Exactly 30 days with reasonableTimeElapsed false: whether the 30-day cap has already "passed" at day 30.
- contractLapses when the buyer has already given written notice terminating: whether lapse still applies.
-/

/-!
## Points a checker marked as unclear or missing

- P05 'except insofar as the seller has assumed a greater obligation' allows a partial effect ('insofar'). The code treats a qualifying agreement as removing all of the buyer's rights under the section. With only a yes/no fact, this is a coarse but fair reading.
- The modify option (P03) has no scope output. Lapse is limited to 'deliveries affected', but the model returns only a Bool and does not say which deliveries lapse.
-/

namespace CaliforniaLaw.COM.S2616

/-- Which part of the contract the buyer may terminate (P01, P02). -/
inductive Scope where
  | none
  | deliveriesConcerned
  | wholeContract
  deriving DecidableEq, Repr

/-- Facts about a buyer's rights after a seller's notice of delay or allocation. -/
structure Case where
  /-- Buyer received notification of a material or indefinite delay, or an allocation justified under the preceding section; one yes/no left to that section (P01). -/
  receivedQualifyingNotice : Bool := false
  /-- Buyer gave the seller written notification of its election (P01). -/
  buyerGaveWrittenNotice : Bool := false
  /-- Buyer elected to terminate (true) as opposed to modify (false) in its notice (P02, P03). -/
  buyerElectsTerminate : Bool := false
  /-- The prospective deficiency substantially impairs the value of the whole contract under Section 2612; one yes/no (P01). -/
  deficiencyImpairsWhole : Bool := false
  /-- Buyer modified the contract by agreeing to take its available quota (P03, P04). -/
  buyerModified : Bool := false
  /-- Days elapsed since buyer received the seller's notification (P04). -/
  daysSinceNotice : Nat := 0
  /-- A reasonable time for the buyer to modify has passed (a reasonable time, never more than 30 days) (P04). -/
  reasonableTimeElapsed : Bool := false
  /-- An agreement purports to negate this section (P05). -/
  agreementNegatesSection : Bool := false
  /-- The agreement only negates it insofar as the seller assumed a greater obligation under the preceding section (P05). -/
  negationLimitedToGreaterObligation : Bool := false
  deriving DecidableEq, Repr

-- P05: "The provisions of this section may not be negated by agreement except insofar as
-- the seller has assumed a greater obligation under the preceding section."
-- Plainest reading: a negation is effective only if limited to the greater obligation;
-- then the section's rights do not apply. Any other negation is ineffective.
def negationEffective (c : Case) : Bool :=
  c.agreementNegatesSection && c.negationLimitedToGreaterObligation

/-- The part of the contract the buyer may terminate by written notice (P01, P02): none, the deliveries concerned, or the whole contract. Does not cover lapse. -/
-- P01: "he may by written notification to the seller as to any delivery concerned, and
-- where the prospective deficiency substantially impairs the value of the whole contract
-- ..., then also as to the whole,"
-- P02: "(a) Terminate and thereby discharge any unexecuted portion of the contract"
def terminationScope (c : Case) : Scope :=
  if c.receivedQualifyingNotice && c.buyerGaveWrittenNotice && c.buyerElectsTerminate
      && !negationEffective c then
    (if c.deficiencyImpairsWhole then Scope.wholeContract else Scope.deliveriesConcerned)
  else Scope.none

/-- True if the contract lapses with respect to affected deliveries because the buyer failed to modify within a reasonable time not exceeding 30 days (P04). -/
-- P04: "If after receipt of such notification from the seller the buyer fails so to modify
-- the contract within a reasonable time not exceeding 30 days the contract lapses with
-- respect to any deliveries affected."
-- Lapse when a reasonable time has elapsed, or more than 30 days have passed.
def contractLapses (c : Case) : Bool :=
  c.receivedQualifyingNotice && !c.buyerModified
    && (c.reasonableTimeElapsed || decide (c.daysSinceNotice > 30))
    && !negationEffective c

#guard terminationScope {} == Scope.none
#guard terminationScope { receivedQualifyingNotice := true, buyerGaveWrittenNotice := true, buyerElectsTerminate := true } == Scope.deliveriesConcerned
#guard terminationScope { receivedQualifyingNotice := true, buyerGaveWrittenNotice := true, buyerElectsTerminate := true, deficiencyImpairsWhole := true } == Scope.wholeContract
#guard terminationScope { receivedQualifyingNotice := true, buyerGaveWrittenNotice := false, buyerElectsTerminate := true } == Scope.none
#guard terminationScope { receivedQualifyingNotice := true, buyerGaveWrittenNotice := true, buyerElectsTerminate := false } == Scope.none
#guard terminationScope { receivedQualifyingNotice := false, buyerGaveWrittenNotice := true, buyerElectsTerminate := true } == Scope.none
#guard terminationScope { receivedQualifyingNotice := true, buyerGaveWrittenNotice := true, buyerElectsTerminate := true, agreementNegatesSection := true, negationLimitedToGreaterObligation := true } == Scope.none
#guard terminationScope { receivedQualifyingNotice := true, buyerGaveWrittenNotice := true, buyerElectsTerminate := true, agreementNegatesSection := true, negationLimitedToGreaterObligation := false } == Scope.deliveriesConcerned
#guard contractLapses { receivedQualifyingNotice := true, daysSinceNotice := 30 } == false
#guard contractLapses { receivedQualifyingNotice := true, daysSinceNotice := 31 } == true
#guard contractLapses { receivedQualifyingNotice := true, daysSinceNotice := 10, reasonableTimeElapsed := true } == true
#guard contractLapses { receivedQualifyingNotice := true, daysSinceNotice := 40, buyerModified := true } == false
#guard contractLapses { receivedQualifyingNotice := false, daysSinceNotice := 40 } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- terminate deliveries concerned (P01 P02): qualifying notice; may terminate as to delivery concerned
#guard (terminationScope {receivedQualifyingNotice := true, buyerGaveWrittenNotice := true, buyerElectsTerminate := true} == Scope.deliveriesConcerned)

-- terminate whole contract (P01 P02): substantial impairment of whole under 2612, then also as to the whole
#guard (terminationScope {receivedQualifyingNotice := true, buyerGaveWrittenNotice := true, buyerElectsTerminate := true, deficiencyImpairsWhole := true} == Scope.wholeContract)

-- no qualifying notice (P01): right arises only on qualifying notice
#guard (terminationScope {receivedQualifyingNotice := false, buyerGaveWrittenNotice := true, buyerElectsTerminate := true} == Scope.none)

-- no qualifying notice but impairs whole (P01): impairment alone does not trigger this section
#guard (terminationScope {receivedQualifyingNotice := false, buyerGaveWrittenNotice := true, buyerElectsTerminate := true, deficiencyImpairsWhole := true} == Scope.none)

-- agreement purports to negate (P01 P05): section may not be negated by agreement
#guard (terminationScope {receivedQualifyingNotice := true, buyerGaveWrittenNotice := true, buyerElectsTerminate := true, agreementNegatesSection := true} == Scope.deliveriesConcerned)

-- agreement negates, whole impaired (P01 P05): negating agreement ineffective
#guard (terminationScope {receivedQualifyingNotice := true, buyerGaveWrittenNotice := true, buyerElectsTerminate := true, deficiencyImpairsWhole := true, agreementNegatesSection := true} == Scope.wholeContract)

-- lapse reasonable time passed (P04): failed to modify within reasonable time
#guard (contractLapses {receivedQualifyingNotice := true, daysSinceNotice := 10, reasonableTimeElapsed := true} == true)

-- lapse at 31 days (P04): reasonable time cannot exceed 30 days
#guard (contractLapses {receivedQualifyingNotice := true, daysSinceNotice := 31, reasonableTimeElapsed := false} == true)

-- lapse at 30 days time passed (P04): reasonable time passed, no modification
#guard (contractLapses {receivedQualifyingNotice := true, daysSinceNotice := 30, reasonableTimeElapsed := true} == true)

-- no lapse at 29 days within reasonable time (P04): still within reasonable time
#guard (contractLapses {receivedQualifyingNotice := true, daysSinceNotice := 29, reasonableTimeElapsed := false} == false)

-- no lapse day 0 (P04): no time has passed
#guard (contractLapses {receivedQualifyingNotice := true, daysSinceNotice := 0} == false)

-- modified, no lapse (P03 P04): buyer modified so did not fail to modify
#guard (contractLapses {receivedQualifyingNotice := true, buyerModified := true, daysSinceNotice := 5, reasonableTimeElapsed := true} == false)

-- modified, 40 days (P03 P04): modification made, no lapse
#guard (contractLapses {receivedQualifyingNotice := true, buyerModified := true, daysSinceNotice := 40, reasonableTimeElapsed := true} == false)

-- no notice, no lapse (P04): lapse runs only after receipt of such notification
#guard (contractLapses {receivedQualifyingNotice := false, daysSinceNotice := 40, reasonableTimeElapsed := true} == false)

-- agreement negates lapse rule (P04 P05): section may not be negated by agreement
#guard (contractLapses {receivedQualifyingNotice := true, daysSinceNotice := 45, reasonableTimeElapsed := true, agreementNegatesSection := true} == true)

end CaliforniaLaw.COM.S2616
