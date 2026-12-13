/-!
# Code of Civil Procedure § 430.10

Status: **passed**

## The law

Stats. 2020, Ch. 370, Sec. 35 (SB 1371, 2019-20 session). In force from 2021-01-01.

**P01** The party against whom a complaint or cross-complaint has been filed may object, by demurrer or answer as provided in Section 430.30, to the pleading on any one or more of the following grounds:

**P02** (a) The court has no jurisdiction of the subject of the cause of action alleged in the pleading.

**P03** (b) The person who filed the pleading does not have the legal capacity to sue.

**P04** (c) There is another action pending between the same parties on the same cause of action.

**P05** (d) There is a defect or misjoinder of parties.

**P06** (e) The pleading does not state facts sufficient to constitute a cause of action.

**P07** (f) The pleading is uncertain.

**P08** As used in this subdivision, “uncertain” includes ambiguous and unintelligible.

**P09** (g) In an action founded upon a contract, it cannot be ascertained from the pleading whether the contract is written, is oral, or is implied by conduct.

**P10** (h) No certificate was filed as required by Section 411.35.
-/

namespace CaliforniaLaw.CCP.S430_10

/-- Facts about a complaint or cross-complaint and the party objecting to it (P01-P10). -/
structure Case where
  /-- The objector is the party against whom the complaint or cross-complaint was filed (P01). -/
  objectorIsFiledAgainst : Bool := true
  /-- The court has no jurisdiction of the subject of the cause of action alleged (P02). -/
  noSubjectJurisdiction : Bool := false
  /-- The person who filed the pleading lacks legal capacity to sue (P03). -/
  noCapacityToSue : Bool := false
  /-- Another action is pending between the same parties on the same cause of action (P04). -/
  anotherActionPending : Bool := false
  /-- There is a defect or misjoinder of parties (P05). -/
  defectOrMisjoinder : Bool := false
  /-- The pleading does not state facts sufficient to constitute a cause of action (P06). -/
  noCauseOfAction : Bool := false
  /-- The pleading is uncertain, including ambiguous or unintelligible (P07-P08). -/
  uncertain : Bool := false
  /-- The action is founded upon a contract (P09). -/
  foundedOnContract : Bool := false
  /-- It cannot be ascertained from the pleading whether the contract is written, oral, or implied by conduct (P09). Relevant only if founded on a contract. -/
  contractTypeUnascertainable : Bool := false
  /-- A certificate required by Section 411.35 was not filed (P10). -/
  requiredCertificateNotFiled : Bool := false
  deriving DecidableEq, Repr

/-- Helper: 1 if true, else 0. -/
def b2n (b : Bool) : Nat := if b then 1 else 0

/-- Number of the listed grounds (a)-(h) on which the objector may object by demurrer or answer (P01-P10); 0 if the objector is not the party filed against. Does NOT cover timing under Section 430.30 or whether the objection succeeds. -/
/- "The party against whom a complaint or cross-complaint has been filed may object ... on any
   one or more of the following grounds: (a) no jurisdiction ... (b) no legal capacity to sue
   (c) another action pending ... (d) defect or misjoinder of parties (e) does not state facts
   sufficient ... (f) The pleading is uncertain ... (g) In an action founded upon a contract, it
   cannot be ascertained from the pleading whether the contract is written, is oral, or is
   implied by conduct. (h) No certificate was filed as required by Section 411.35."
   Ground (g) needs both founded-on-contract and unascertainable. -/
def groundsAvailable (c : Case) : Nat :=
  if c.objectorIsFiledAgainst then
    b2n c.noSubjectJurisdiction + b2n c.noCapacityToSue + b2n c.anotherActionPending +
    b2n c.defectOrMisjoinder + b2n c.noCauseOfAction + b2n c.uncertain +
    b2n (c.foundedOnContract && c.contractTypeUnascertainable) +
    b2n c.requiredCertificateNotFiled
  else 0

#guard groundsAvailable {} == 0
#guard groundsAvailable { noSubjectJurisdiction := true } == 1
#guard groundsAvailable { noCapacityToSue := true, anotherActionPending := true } == 2
#guard groundsAvailable { contractTypeUnascertainable := true } == 0
#guard groundsAvailable { foundedOnContract := true } == 0
#guard groundsAvailable { foundedOnContract := true, contractTypeUnascertainable := true } == 1
#guard groundsAvailable { objectorIsFiledAgainst := false, noSubjectJurisdiction := true } == 0
def allOn : Case :=
  { noSubjectJurisdiction := true, noCapacityToSue := true, anotherActionPending := true,
    defectOrMisjoinder := true, noCauseOfAction := true, uncertain := true, foundedOnContract := true,
    contractTypeUnascertainable := true, requiredCertificateNotFiled := true }

#guard groundsAvailable allOn == 8
#guard groundsAvailable { uncertain := true, requiredCertificateNotFiled := true } == 2

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- no grounds (P01): nothing listed applies
#guard (groundsAvailable {} == 0)

-- no jurisdiction (P02): ground (a)
#guard (groundsAvailable {noSubjectJurisdiction := true} == 1)

-- no capacity (P03): ground (b)
#guard (groundsAvailable {noCapacityToSue := true} == 1)

-- another action pending (P04): ground (c)
#guard (groundsAvailable {anotherActionPending := true} == 1)

-- defect or misjoinder (P05): ground (d)
#guard (groundsAvailable {defectOrMisjoinder := true} == 1)

-- no cause of action (P06): ground (e)
#guard (groundsAvailable {noCauseOfAction := true} == 1)

-- uncertain (P07 P08): ground (f)
#guard (groundsAvailable {uncertain := true} == 1)

-- contract type unascertainable (P09): ground (g)
#guard (groundsAvailable {foundedOnContract := true, contractTypeUnascertainable := true} == 1)

-- unascertainable but not contract action (P09): (g) only in action founded on contract
#guard (groundsAvailable {contractTypeUnascertainable := true} == 0)

-- contract action, type clear (P09): type can be ascertained
#guard (groundsAvailable {foundedOnContract := true} == 0)

-- no certificate (P10): ground (h)
#guard (groundsAvailable {requiredCertificateNotFiled := true} == 1)

-- all eight (P01 P02 P03 P04 P05 P06 P07 P09 P10): one or more grounds; all 8
#guard (groundsAvailable {noSubjectJurisdiction := true, noCapacityToSue := true, anotherActionPending := true, defectOrMisjoinder := true, noCauseOfAction := true, uncertain := true, foundedOnContract := true, contractTypeUnascertainable := true, requiredCertificateNotFiled := true} == 8)

-- all but objector not filed against (P01): only the party filed against may object
#guard (groundsAvailable {objectorIsFiledAgainst := false, noSubjectJurisdiction := true, noCapacityToSue := true, anotherActionPending := true, defectOrMisjoinder := true, noCauseOfAction := true, uncertain := true, foundedOnContract := true, contractTypeUnascertainable := true, requiredCertificateNotFiled := true} == 0)

-- two grounds (P06 P07): (e) and (f)
#guard (groundsAvailable {noCauseOfAction := true, uncertain := true} == 2)

-- all but contract not founded (P01 P09): (g) unavailable without contract action
#guard (groundsAvailable {noSubjectJurisdiction := true, noCapacityToSue := true, anotherActionPending := true, defectOrMisjoinder := true, noCauseOfAction := true, uncertain := true, contractTypeUnascertainable := true, requiredCertificateNotFiled := true} == 7)

end CaliforniaLaw.CCP.S430_10
