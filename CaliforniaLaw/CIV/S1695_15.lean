/-!
# Civil Code § 1695.15

Status: **passed**

## The law

Stats. 1990, Ch. 1537, Sec. 1 (SB 2641, 1989-90 session). In force from 1991-01-01.

**P01** (a) An equity purchaser is liable for all damages resulting from any statement made or act committed by the equity purchaser’s representative in any manner connected with the equity purchaser’s acquisition of a residence in foreclosure, receipt of any consideration or property from or on behalf of the equity seller, or the performance of any act prohibited by this chapter.

**P02** (b) “Representative” for the purposes of this section means a person who in any manner solicits, induces, or causes any property owner to transfer title or solicits any member of the property
owner’s family or household to induce or cause any property owner to transfer title to the residence in foreclosure to the equity purchaser.
-/

/-!
## Choices made where the text is open

- P01: "any statement made or act committed ... in any manner connected with": how close the connection must be is left to a court; taken as the given fact connectedToAcquisition.
- P01: "all damages resulting from": causation and amount are given facts (damagesCents); no cap or reduction is modelled.
- P02: Whether a person who did the soliciting must also be acting for the equity purchaser to be a "representative" is not stated; I did not require it.
-/

namespace CaliforniaLaw.CIV.S1695_15

/-- Facts about a statement or act by a person, and the damages that followed. -/
structure Case where
  /-- The person who made the statement or committed the act solicited, induced or caused a property owner to transfer title of the residence in foreclosure to the equity purchaser (P02). -/
  solicitedOwnerTransfer : Bool := false
  /-- The person solicited a member of the owner's family or household to induce or cause the owner to transfer title to the equity purchaser (P02). -/
  solicitedFamilyToInduce : Bool := false
  /-- The statement or act was connected with the equity purchaser's acquisition of a residence in foreclosure, receipt of consideration or property from or for the equity seller, or performance of an act prohibited by this chapter (P01). -/
  connectedToAcquisition : Bool := false
  /-- Damages resulting from the statement or act, in cents (P01). -/
  damagesCents : Nat := 0
  deriving DecidableEq, Repr

-- Helper: P02 "'Representative' ... means a person who in any manner solicits, induces, or
-- causes any property owner to transfer title or solicits any member of the property owner's
-- family or household to induce or cause any property owner to transfer title to the residence
-- in foreclosure to the equity purchaser."
def isRepresentative (c : Case) : Bool :=
  c.solicitedOwnerTransfer || c.solicitedFamilyToInduce

/-- Damages in cents for which the equity purchaser is liable for the person's statement or act (P01, P02); 0 if the person is not a "representative" or the act is not connected. Does NOT cover penalties under other sections or voiding of contract terms. -/
-- P01: "An equity purchaser is liable for all damages resulting from any statement made or act
-- committed by the equity purchaser's representative in any manner connected with the equity
-- purchaser's acquisition of a residence in foreclosure, receipt of any consideration or
-- property from or on behalf of the equity seller, or the performance of any act prohibited by
-- this chapter."
def purchaserLiabilityCents (c : Case) : Nat :=
  if isRepresentative c && c.connectedToAcquisition then c.damagesCents else 0

#guard purchaserLiabilityCents {} = 0
#guard purchaserLiabilityCents { solicitedOwnerTransfer := true, connectedToAcquisition := true, damagesCents := 1000 } = 1000
#guard purchaserLiabilityCents { solicitedFamilyToInduce := true, connectedToAcquisition := true, damagesCents := 1 } = 1
#guard purchaserLiabilityCents { solicitedOwnerTransfer := true, solicitedFamilyToInduce := true, connectedToAcquisition := true, damagesCents := 500 } = 500
#guard purchaserLiabilityCents { solicitedOwnerTransfer := true, connectedToAcquisition := false, damagesCents := 1000 } = 0
#guard purchaserLiabilityCents { connectedToAcquisition := true, damagesCents := 1000 } = 0
#guard purchaserLiabilityCents { solicitedOwnerTransfer := true, connectedToAcquisition := true, damagesCents := 0 } = 0
#guard purchaserLiabilityCents { solicitedFamilyToInduce := true, connectedToAcquisition := false, damagesCents := 7 } = 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- nothing (P01): not a representative, not connected
#guard (purchaserLiabilityCents {} == 0)

-- solicited owner, connected (P01 P02): liable for all damages
#guard (purchaserLiabilityCents {solicitedOwnerTransfer := true, connectedToAcquisition := true, damagesCents := 500000} == 500000)

-- solicited family, connected (P01 P02): family solicitation makes a representative
#guard (purchaserLiabilityCents {solicitedFamilyToInduce := true, connectedToAcquisition := true, damagesCents := 500000} == 500000)

-- both ways, connected (P01 P02): representative, all damages
#guard (purchaserLiabilityCents {solicitedOwnerTransfer := true, solicitedFamilyToInduce := true, connectedToAcquisition := true, damagesCents := 250000} == 250000)

-- representative, not connected (P01): act must be connected
#guard (purchaserLiabilityCents {solicitedOwnerTransfer := true, damagesCents := 500000} == 0)

-- family rep, not connected (P01): act must be connected
#guard (purchaserLiabilityCents {solicitedFamilyToInduce := true, damagesCents := 500000} == 0)

-- not representative, connected (P02): not a representative
#guard (purchaserLiabilityCents {connectedToAcquisition := true, damagesCents := 500000} == 0)

-- representative, zero damages (P01): no damages
#guard (purchaserLiabilityCents {solicitedOwnerTransfer := true, connectedToAcquisition := true, damagesCents := 0} == 0)

-- one cent (P01): all damages
#guard (purchaserLiabilityCents {solicitedOwnerTransfer := true, connectedToAcquisition := true, damagesCents := 1} == 1)

-- large damages (P01): no cap
#guard (purchaserLiabilityCents {solicitedFamilyToInduce := true, connectedToAcquisition := true, damagesCents := 123456789} == 123456789)

-- neither, not connected (P01): nothing met
#guard (purchaserLiabilityCents {damagesCents := 500000} == 0)

-- both, not connected (P01): connection required
#guard (purchaserLiabilityCents {solicitedOwnerTransfer := true, solicitedFamilyToInduce := true, damagesCents := 500000} == 0)

end CaliforniaLaw.CIV.S1695_15
