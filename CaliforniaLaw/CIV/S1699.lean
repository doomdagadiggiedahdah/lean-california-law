/-!
# Civil Code § 1699

Status: **passed**

## The law

Enacted 1872.. In force from between 1872-01-01 and 1874-01-01 (exact day not in files).

**P01** The destruction or cancellation of a written contract, or of the signature of the parties liable thereon, with intent to extinguish the obligation thereof, extinguishes it as to all the parties consenting to the act.
-/

/-!
## Choices made where the text is open

- Does a consenting party who is not liable on the contract also get the obligation extinguished? I followed the header and count only parties who are both liable and consenting.
- Must the intent to extinguish be that of the person doing the act, or of the consenting parties? I used the single intentToExtinguish flag.
- Whether destroying or cancelling the signature of only some of the liable parties (rather than "the signature of the parties liable") qualifies; left out.
-/

/-!
## Points a checker marked as unclear or missing

- the code counts only parties that are both liable and consenting. P01 extinguishes the obligation 'as to all the parties consenting', which could also include a consenting party who is not liable (an obligee). The docstring defines the count as liable parties, which is a fair way to frame the output.
- there is no field for whether the contract is written. P01 covers only written contracts, but the code treats every case as written.
-/

namespace CaliforniaLaw.CIV.S1699

/-- One party to the written contract (P01). -/
structure Party where
  /-- The party is liable on the contract's obligation (P01). -/
  liable : Bool := false
  /-- The party consented to the destruction or cancellation (P01). -/
  consented : Bool := false
  deriving DecidableEq, Repr

/-- The act done to the written contract (P01). -/
inductive Act where
  /-- The contract itself was destroyed. -/
  | destroyContract
  /-- The contract itself was cancelled. -/
  | cancelContract
  /-- The signature of the parties liable was destroyed. -/
  | destroySignature
  /-- The signature of the parties liable was cancelled. -/
  | cancelSignature
  /-- Any other act (not covered by P01). -/
  | other
  deriving DecidableEq, Repr

/-- Facts about the act on a written contract. -/
structure Case where
  /-- What was done to the written contract or signature (P01). -/
  act : Act := Act.other
  /-- The act was done with intent to extinguish the obligation (P01). -/
  intentToExtinguish : Bool := false
  /-- All parties to the contract (P01). -/
  parties : List Party := []
  deriving DecidableEq, Repr

-- "The destruction or cancellation of a written contract, or of the signature of the
-- parties liable thereon, ..."
def isQualifyingAct (a : Act) : Bool :=
  match a with
  | Act.other => false
  | _ => true

/-- Number of parties in `parties` who are liable and as to whom the obligation is extinguished (those who consented, when the act is a qualifying act done with intent). Counts parties, not money. Does not cover non-consenting parties (0 for them) or other ways of ending an obligation. -/
-- "... with intent to extinguish the obligation thereof, extinguishes it as to all the
-- parties consenting to the act."
-- Reading: only parties who are both liable and consenting are counted (header wording).
def extinguishedCount (c : Case) : Nat :=
  if isQualifyingAct c.act && c.intentToExtinguish then
    (c.parties.filter (fun p => p.liable && p.consented)).length
  else 0

#guard extinguishedCount { act := Act.destroyContract, intentToExtinguish := true, parties := [{ liable := true, consented := true }, { liable := true, consented := false }] } = 1
#guard extinguishedCount { act := Act.cancelContract, intentToExtinguish := true, parties := [{ liable := true, consented := true }] } = 1
#guard extinguishedCount { act := Act.destroySignature, intentToExtinguish := true, parties := [{ liable := true, consented := true }, { liable := true, consented := true }] } = 2
#guard extinguishedCount { act := Act.cancelSignature, intentToExtinguish := true, parties := [{ liable := true, consented := true }] } = 1
#guard extinguishedCount { act := Act.destroyContract, intentToExtinguish := false, parties := [{ liable := true, consented := true }] } = 0
#guard extinguishedCount { act := Act.other, intentToExtinguish := true, parties := [{ liable := true, consented := true }] } = 0
#guard extinguishedCount { act := Act.destroyContract, intentToExtinguish := true, parties := [] } = 0
#guard extinguishedCount { act := Act.destroyContract, intentToExtinguish := true, parties := [{ liable := true, consented := false }] } = 0
#guard extinguishedCount { act := Act.destroyContract, intentToExtinguish := true, parties := [{ liable := false, consented := true }] } = 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- destroy contract, one of two liable consents (P01): extinguished only as to consenting parties
#guard (extinguishedCount {act := Act.destroyContract, intentToExtinguish := true, parties := [({liable := true, consented := true} : Party), ({liable := true, consented := false} : Party)]} == 1)

-- destroy contract without intent (P01): intent to extinguish required
#guard (extinguishedCount {act := Act.destroyContract, intentToExtinguish := false, parties := [({liable := true, consented := true} : Party), ({liable := true, consented := true} : Party)]} == 0)

-- other act with intent (P01): only destruction or cancellation qualifies
#guard (extinguishedCount {act := Act.other, intentToExtinguish := true, parties := [({liable := true, consented := true} : Party)]} == 0)

-- cancel contract, two liable consent (P01): all consenting parties
#guard (extinguishedCount {act := Act.cancelContract, intentToExtinguish := true, parties := [({liable := true, consented := true} : Party), ({liable := true, consented := true} : Party)]} == 2)

-- destroy signature, non-liable consenting party not counted (P01): count is of liable parties
#guard (extinguishedCount {act := Act.destroySignature, intentToExtinguish := true, parties := [({liable := true, consented := true} : Party), ({liable := false, consented := true} : Party)]} == 1)

-- cancel signature, nobody consents (P01): only as to consenting parties
#guard (extinguishedCount {act := Act.cancelSignature, intentToExtinguish := true, parties := [({liable := true, consented := false} : Party), ({liable := true, consented := false} : Party)]} == 0)

-- no parties (P01): nobody to count
#guard (extinguishedCount {act := Act.cancelContract, intentToExtinguish := true, parties := []} == 0)

-- cancel signature, three liable consent (P01): cancellation of signature with intent, all consent
#guard (extinguishedCount {act := Act.cancelSignature, intentToExtinguish := true, parties := [({liable := true, consented := true} : Party), ({liable := true, consented := true} : Party), ({liable := true, consented := true} : Party)]} == 3)

-- cancel contract, only non-liable consents (P01): liable party did not consent
#guard (extinguishedCount {act := Act.cancelContract, intentToExtinguish := true, parties := [({liable := false, consented := true} : Party), ({liable := true, consented := false} : Party)]} == 0)

-- cancel signature without intent (P01): intent required
#guard (extinguishedCount {act := Act.cancelSignature, intentToExtinguish := false, parties := [({liable := true, consented := true} : Party)]} == 0)

-- other act without intent (P01): neither condition met
#guard (extinguishedCount {act := Act.other, intentToExtinguish := false, parties := [({liable := true, consented := true} : Party)]} == 0)

-- destroy signature, two of three consent (P01): consenting liable parties only
#guard (extinguishedCount {act := Act.destroySignature, intentToExtinguish := true, parties := [({liable := true, consented := true} : Party), ({liable := true, consented := false} : Party), ({liable := true, consented := true} : Party)]} == 2)

-- destroy contract, single consenting liable party (P01): qualifying act with intent and consent
#guard (extinguishedCount {act := Act.destroyContract, intentToExtinguish := true, parties := [({liable := true, consented := true} : Party)]} == 1)

end CaliforniaLaw.CIV.S1699
