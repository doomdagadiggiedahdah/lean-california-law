/-!
# Civil Code § 1572

Status: **passed**

## The law

Enacted 1872.. In force from between 1872-01-01 and 1874-01-01 (exact day not in files).

**P01** Actual fraud, within the meaning of this Chapter, consists in any of the following acts, committed by a party to the contract, or with his connivance, with intent to deceive another party thereto, or to induce him to enter into the contract:
1.

**P02** The suggestion, as a fact, of that which is not true, by one who does not believe it to be true;
2.

**P03** The positive assertion, in a manner not warranted by the information of the person making it, of that which is not true, though he believes it to be true;
3.

**P04** The suppression of that which is true, by one having knowledge or belief of the fact;
4.

**P05** A promise made without any intention of performing it; or,
5.

**P06** Any other act fitted to deceive.
-/

namespace CaliforniaLaw.CIV.S1572

/-- Facts about an act alleged to be actual fraud in a contract (Civil Code 1572). -/
structure Case where
  /-- The act was committed by a party to the contract, or with that party's connivance (P01). -/
  byPartyOrWithConnivance : Bool := false
  /-- The act was done with intent to deceive another party, or to induce that party to enter the contract (P01). -/
  intentToDeceiveOrInduce : Bool := false
  /-- Item 1: suggested as a fact something not true, by one who does not believe it true (P02). -/
  suggestedUntrueFactDisbelieved : Bool := false
  /-- Item 2: positively asserted something not true, in a manner not warranted by the asserter's information, though believing it true (P03). -/
  unwarrantedPositiveAssertionOfUntruth : Bool := false
  /-- Item 3: suppressed something true, by one having knowledge or belief of the fact (P04). -/
  suppressedTruthKnown : Bool := false
  /-- Item 4: made a promise without any intention of performing it (P05). -/
  promiseWithoutIntentToPerform : Bool := false
  /-- Item 5: any other act fitted to deceive (P06). -/
  otherActFittedToDeceive : Bool := false
  deriving DecidableEq, Repr

/-- True if the facts amount to actual fraud under this section: committed by a party or with connivance, with intent to deceive or induce, and at least one of the five listed acts. Does NOT cover remedies, constructive fraud, or proof. -/
/- "Actual fraud ... consists in any of the following acts, committed by a party to the contract, or with
   his connivance, with intent to deceive another party thereto, or to induce him to enter into the
   contract: 1. The suggestion, as a fact, of that which is not true, by one who does not believe it to be
   true; 2. The positive assertion, in a manner not warranted by the information of the person making it,
   of that which is not true, though he believes it to be true; 3. The suppression of that which is true,
   by one having knowledge or belief of the fact; 4. A promise made without any intention of performing
   it; or, 5. Any other act fitted to deceive."
   The party/connivance and intent conditions apply to every item. -/
def isActualFraud (c : Case) : Bool :=
  c.byPartyOrWithConnivance && c.intentToDeceiveOrInduce &&
  (c.suggestedUntrueFactDisbelieved || c.unwarrantedPositiveAssertionOfUntruth ||
   c.suppressedTruthKnown || c.promiseWithoutIntentToPerform || c.otherActFittedToDeceive)

#guard isActualFraud {} == false
#guard isActualFraud { byPartyOrWithConnivance := true, intentToDeceiveOrInduce := true } == false
#guard isActualFraud { byPartyOrWithConnivance := true, intentToDeceiveOrInduce := true, suggestedUntrueFactDisbelieved := true } == true
#guard isActualFraud { byPartyOrWithConnivance := true, intentToDeceiveOrInduce := true, unwarrantedPositiveAssertionOfUntruth := true } == true
#guard isActualFraud { byPartyOrWithConnivance := true, intentToDeceiveOrInduce := true, suppressedTruthKnown := true } == true
#guard isActualFraud { byPartyOrWithConnivance := true, intentToDeceiveOrInduce := true, promiseWithoutIntentToPerform := true } == true
#guard isActualFraud { byPartyOrWithConnivance := true, intentToDeceiveOrInduce := true, otherActFittedToDeceive := true } == true
#guard isActualFraud { intentToDeceiveOrInduce := true, otherActFittedToDeceive := true } == false
#guard isActualFraud { byPartyOrWithConnivance := true, otherActFittedToDeceive := true } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- item 1 (P01 P02): suggestion of untruth
#guard (isActualFraud {byPartyOrWithConnivance := true, intentToDeceiveOrInduce := true, suggestedUntrueFactDisbelieved := true} == true)

-- item 2 (P01 P03): unwarranted assertion
#guard (isActualFraud {byPartyOrWithConnivance := true, intentToDeceiveOrInduce := true, unwarrantedPositiveAssertionOfUntruth := true} == true)

-- item 3 (P01 P04): suppression
#guard (isActualFraud {byPartyOrWithConnivance := true, intentToDeceiveOrInduce := true, suppressedTruthKnown := true} == true)

-- item 4 (P01 P05): promise without intent
#guard (isActualFraud {byPartyOrWithConnivance := true, intentToDeceiveOrInduce := true, promiseWithoutIntentToPerform := true} == true)

-- item 5 (P01 P06): other act
#guard (isActualFraud {byPartyOrWithConnivance := true, intentToDeceiveOrInduce := true, otherActFittedToDeceive := true} == true)

-- no listed act (P01): needs one of the acts
#guard (isActualFraud {byPartyOrWithConnivance := true, intentToDeceiveOrInduce := true} == false)

-- no intent (P01): intent required
#guard (isActualFraud {byPartyOrWithConnivance := true, intentToDeceiveOrInduce := false, suggestedUntrueFactDisbelieved := true} == false)

-- not party or connivance (P01): by party or with connivance required
#guard (isActualFraud {byPartyOrWithConnivance := false, intentToDeceiveOrInduce := true, promiseWithoutIntentToPerform := true} == false)

-- act only (P01): missing party and intent
#guard (isActualFraud {otherActFittedToDeceive := true} == false)

-- several acts (P01 P02 P04): any act suffices
#guard (isActualFraud {byPartyOrWithConnivance := true, intentToDeceiveOrInduce := true, suggestedUntrueFactDisbelieved := true, suppressedTruthKnown := true} == true)

-- all acts, no intent (P01): intent still required
#guard (isActualFraud {byPartyOrWithConnivance := true, suggestedUntrueFactDisbelieved := true, unwarrantedPositiveAssertionOfUntruth := true, suppressedTruthKnown := true, promiseWithoutIntentToPerform := true, otherActFittedToDeceive := true} == false)

-- nothing (P01): nothing met
#guard (isActualFraud {} == false)

end CaliforniaLaw.CIV.S1572
