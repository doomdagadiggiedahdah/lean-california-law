/-!
# Commercial Code § 3410

Status: **passed**

## The law

Stats. 1992, Ch. 914, Sec. 6 (SB 833, 1991-92 session). In force from 1993-01-01.

**P01** (a) If the terms of a drawee’s acceptance vary from the terms of the draft as presented, the holder may refuse the acceptance and treat the draft as dishonored.

**P02** In that case, the drawee may cancel the acceptance.

**P03** (b) The terms of a draft are not varied by an acceptance to pay at a particular bank or place in the United States, unless the acceptance states that the draft is to be paid only at that bank or place.

**P04** (c) If the holder assents to an acceptance varying the terms of a draft, the obligation of each drawer and indorser that does not expressly assent to the acceptance is discharged.
-/

/-!
## Choices made where the text is open

- "In that case, the drawee may cancel the acceptance" (P02): I read "that case" as a varied acceptance that the holder has actually refused (holderRefused). It could also mean any varied acceptance, whether or not the holder has refused yet.
- "Unless the acceptance states that the draft is to be paid only at that bank or place": I read it as attaching to the place-of-payment rule. An "only at" statement makes the acceptance a variance.
- Discharge under (c): I count parties that did not expressly assent, only when the acceptance is varied and the holder assented. A holder assenting to an acceptance that is not a variance discharges no one.
- The header does not say if a party who is both drawer and indorser is counted once or twice. I count each Party entry once.
- Holder both refused and assented to a varying acceptance (contradictory facts): effect on discharge and cancellation not settled.
-/

/-!
## Points a checker marked as unclear or missing

- P02 'In that case' read as requiring the holder to have actually refused; fair.
- P03 safe harbor applies only when the place-of-payment term is the only difference; if an acceptance has another variance too, it is varied anyway, consistent with P01.
-/

namespace CaliforniaLaw.COM.S3410

/-- A drawer or indorser of the draft (P04). -/
structure Party where
  /-- This drawer or indorser expressly assented to the varying acceptance (P04). -/
  expresslyAssented : Bool := false
  deriving DecidableEq, Repr

/-- Facts about a drawee's acceptance of a draft (Commercial Code 3410). -/
structure Case where
  /-- The acceptance differs in any way from the terms of the draft as presented, including a stated place of payment (P01). -/
  acceptanceDiffersFromDraft : Bool := false
  /-- The only difference is an acceptance to pay at a particular bank or place in the United States (P03). -/
  differenceIsOnlyPaymentPlaceInUS : Bool := false
  /-- The acceptance states that the draft is to be paid only at that bank or place (P03). -/
  statesPaidOnlyAtThatPlace : Bool := false
  /-- The holder refused the acceptance and treated the draft as dishonored (P01, P02). -/
  holderRefused : Bool := false
  /-- The holder assented to the acceptance (P04). -/
  holderAssented : Bool := false
  /-- All drawers and indorsers of the draft (P04). -/
  parties : List Party := []
  deriving DecidableEq, Repr

/-- The terms of the draft are varied by the acceptance. -/
/- "(b) The terms of a draft are not varied by an acceptance to pay at a particular bank or place in the
   United States, unless the acceptance states that the draft is to be paid only at that bank or place."
   The "unless" attaches to the place-of-payment rule: such an acceptance is a variance only if it says
   "only at". -/
def isVaried (c : Case) : Bool :=
  c.acceptanceDiffersFromDraft
    && !(c.differenceIsOnlyPaymentPlaceInUS && !c.statesPaidOnlyAtThatPlace)

/-- Whether the holder may refuse the acceptance and treat the draft as dishonored (P01, P03). 1 = yes, 0 = no. -/
/- "(a) If the terms of a drawee's acceptance vary from the terms of the draft as presented, the holder may
   refuse the acceptance and treat the draft as dishonored." -/
def holderMayRefuse (c : Case) : Nat :=
  if isVaried c then 1 else 0

/-- Whether the drawee may cancel the acceptance (P02): 1 = yes, 0 = no. -/
/- "In that case, the drawee may cancel the acceptance."
   Reading (unclear): "that case" is where the holder has actually refused a varied acceptance. -/
def draweeMayCancel (c : Case) : Nat :=
  if isVaried c && c.holderRefused then 1 else 0

/-- How many drawers and indorsers are discharged from their obligation under (c). Count of parties; does not cover other discharge rules. -/
/- "(c) If the holder assents to an acceptance varying the terms of a draft, the obligation of each drawer
   and indorser that does not expressly assent to the acceptance is discharged." -/
def dischargedPartyCount (c : Case) : Nat :=
  if isVaried c && c.holderAssented then
    (c.parties.filter (fun p => !p.expresslyAssented)).length
  else 0

#guard holderMayRefuse { acceptanceDiffersFromDraft := true } == 1
#guard holderMayRefuse {} == 0
#guard holderMayRefuse { acceptanceDiffersFromDraft := true, differenceIsOnlyPaymentPlaceInUS := true } == 0
#guard holderMayRefuse { acceptanceDiffersFromDraft := true, differenceIsOnlyPaymentPlaceInUS := true, statesPaidOnlyAtThatPlace := true } == 1
#guard holderMayRefuse { acceptanceDiffersFromDraft := true, statesPaidOnlyAtThatPlace := true } == 1
#guard draweeMayCancel { acceptanceDiffersFromDraft := true, holderRefused := true } == 1
#guard draweeMayCancel { acceptanceDiffersFromDraft := true } == 0
#guard draweeMayCancel { holderRefused := true } == 0
#guard dischargedPartyCount { acceptanceDiffersFromDraft := true, holderAssented := true, parties := [{}, { expresslyAssented := true }, {}] } == 2
#guard dischargedPartyCount { acceptanceDiffersFromDraft := true, parties := [{}, {}] } == 0
#guard dischargedPartyCount { holderAssented := true, parties := [{}, {}] } == 0
#guard dischargedPartyCount { acceptanceDiffersFromDraft := true, holderAssented := true, parties := [{ expresslyAssented := true }] } == 0
#guard dischargedPartyCount { acceptanceDiffersFromDraft := true, holderAssented := true } == 0
#guard dischargedPartyCount { acceptanceDiffersFromDraft := true, differenceIsOnlyPaymentPlaceInUS := true, holderAssented := true, parties := [{}] } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- acceptance varies (P01): holder may refuse varying acceptance
#guard (holderMayRefuse {acceptanceDiffersFromDraft := true} == 1)

-- acceptance matches (P01): no variation
#guard (holderMayRefuse {acceptanceDiffersFromDraft := false} == 0)

-- only US place of payment (P03): terms not varied by place of payment
#guard (holderMayRefuse {acceptanceDiffersFromDraft := true, differenceIsOnlyPaymentPlaceInUS := true} == 0)

-- US place stated as only place (P03): unless acceptance states paid only there
#guard (holderMayRefuse {acceptanceDiffersFromDraft := true, differenceIsOnlyPaymentPlaceInUS := true, statesPaidOnlyAtThatPlace := true} == 1)

-- drawee cancels after refusal (P01 P02): in that case drawee may cancel
#guard (draweeMayCancel {acceptanceDiffersFromDraft := true, holderRefused := true} == 1)

-- no refusal, no cancel (P02): only in that case
#guard (draweeMayCancel {acceptanceDiffersFromDraft := true, holderRefused := false} == 0)

-- refused but no variation (P01 P02): holder had no right to refuse
#guard (draweeMayCancel {acceptanceDiffersFromDraft := false, holderRefused := true} == 0)

-- refused place-only acceptance (P02 P03): terms not varied
#guard (draweeMayCancel {acceptanceDiffersFromDraft := true, differenceIsOnlyPaymentPlaceInUS := true, holderRefused := true} == 0)

-- refused only-at-place acceptance (P02 P03): varied, refused
#guard (draweeMayCancel {acceptanceDiffersFromDraft := true, differenceIsOnlyPaymentPlaceInUS := true, statesPaidOnlyAtThatPlace := true, holderRefused := true} == 1)

-- assent discharges non-assenting (P04): two did not expressly assent
#guard (dischargedPartyCount {acceptanceDiffersFromDraft := true, holderAssented := true, parties := [({expresslyAssented := false} : Party), ({expresslyAssented := true} : Party), ({expresslyAssented := false} : Party)]} == 2)

-- holder did not assent (P04): requires holder assent
#guard (dischargedPartyCount {acceptanceDiffersFromDraft := true, holderAssented := false, parties := [({} : Party), ({} : Party)]} == 0)

-- assent to non-varying acceptance (P04): acceptance must vary
#guard (dischargedPartyCount {acceptanceDiffersFromDraft := false, holderAssented := true, parties := [({} : Party), ({} : Party)]} == 0)

-- all parties expressly assent (P04): assenting parties not discharged
#guard (dischargedPartyCount {acceptanceDiffersFromDraft := true, holderAssented := true, parties := [({expresslyAssented := true} : Party), ({expresslyAssented := true} : Party)]} == 0)

-- no parties (P04): nobody to discharge
#guard (dischargedPartyCount {acceptanceDiffersFromDraft := true, holderAssented := true, parties := []} == 0)

-- assent to place-only acceptance (P03 P04): terms not varied
#guard (dischargedPartyCount {acceptanceDiffersFromDraft := true, differenceIsOnlyPaymentPlaceInUS := true, holderAssented := true, parties := [({} : Party)]} == 0)

-- assent to only-at-place acceptance (P03 P04): terms varied
#guard (dischargedPartyCount {acceptanceDiffersFromDraft := true, differenceIsOnlyPaymentPlaceInUS := true, statesPaidOnlyAtThatPlace := true, holderAssented := true, parties := [({} : Party)]} == 1)

-- three non-assenting (P04): each discharged
#guard (dischargedPartyCount {acceptanceDiffersFromDraft := true, holderAssented := true, parties := [({} : Party), ({} : Party), ({} : Party)]} == 3)

end CaliforniaLaw.COM.S3410
