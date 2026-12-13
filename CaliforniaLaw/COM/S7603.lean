/-!
# Commercial Code § 7603

Status: **passed**

## The law

Stats. 2006, Ch. 254, Sec. 49 (SB 1481, 2005-06 session). In force from 2007-01-01.

**P01** If more than one person claims title to or possession of the goods, the bailee is excused from delivery until the bailee has a reasonable time to ascertain the validity of the adverse claims or to commence an action for interpleader.

**P02** The bailee may assert an interpleader either in defending an action for nondelivery of the goods or by original action.
-/

/-!
## Choices made where the text is open

- Is the bailee's interpleader right in P02 limited to cases where more than one person claims the goods? The text does not say; modelled as not required.
- "Reasonable time" in P01 is a court question; taken as a given yes/no fact.
- Whether interpleader under P02 requires more than one claimant (multipleClaimants false with an interpleader manner true); P02 does not say.
-/

/-!
## Points a checker marked as unclear or missing

- P02 does not say interpleader requires multiple claimants. The code does not require it, which is a fair reading.
- the reasonable time is one Bool. It does not separate ascertaining validity from commencing interpleader.
-/

namespace CaliforniaLaw.COM.S7603

/-- Facts about a bailee faced with adverse claims to goods. -/
structure Case where
  /-- P01: more than one person claims title to or possession of the goods. -/
  multipleClaimants : Bool := false
  /-- P01: the bailee has had a reasonable time to ascertain the validity of the adverse claims or to commence an interpleader action (one yes/no). -/
  reasonableTimeElapsed : Bool := false
  /-- P02: the bailee is asserting interpleader in defending an action for nondelivery of the goods. -/
  interpleaderInDefense : Bool := false
  /-- P02: the bailee is asserting interpleader by original action. -/
  interpleaderByOriginalAction : Bool := false
  deriving DecidableEq, Repr

/-- True when the bailee is excused from delivery (P01). -/
-- "If more than one person claims title to or possession of the goods, the bailee is excused
-- from delivery until the bailee has a reasonable time to ascertain the validity of the
-- adverse claims or to commence an action for interpleader."
-- Excused while multiple claimants exist and a reasonable time has not yet elapsed.
def excusedFromDelivery (c : Case) : Bool :=
  c.multipleClaimants && !c.reasonableTimeElapsed

/-- True when the bailee may assert interpleader in the manner indicated (P02). -/
-- "The bailee may assert an interpleader either in defending an action for nondelivery of the
-- goods or by original action."
-- Either manner suffices. Multiple claimants is not required by the text of P02 (plainest reading).
def interpleaderAllowed (c : Case) : Bool :=
  c.interpleaderInDefense || c.interpleaderByOriginalAction

#guard excusedFromDelivery { multipleClaimants := true } = true
#guard excusedFromDelivery { multipleClaimants := true, reasonableTimeElapsed := true } = false
#guard excusedFromDelivery { multipleClaimants := false } = false
#guard excusedFromDelivery { multipleClaimants := false, reasonableTimeElapsed := true } = false
#guard interpleaderAllowed { interpleaderInDefense := true } = true
#guard interpleaderAllowed { interpleaderByOriginalAction := true } = true
#guard interpleaderAllowed { interpleaderInDefense := true, interpleaderByOriginalAction := true } = true
#guard interpleaderAllowed {} = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- multiple claimants, no reasonable time yet (P01): excused until reasonable time
#guard (excusedFromDelivery {multipleClaimants := true, reasonableTimeElapsed := false} == true)

-- multiple claimants, reasonable time elapsed (P01): excuse ends after reasonable time
#guard (excusedFromDelivery {multipleClaimants := true, reasonableTimeElapsed := true} == false)

-- single claimant (P01): requires more than one claimant
#guard (excusedFromDelivery {multipleClaimants := false, reasonableTimeElapsed := false} == false)

-- single claimant, time elapsed (P01): requires more than one claimant
#guard (excusedFromDelivery {multipleClaimants := false, reasonableTimeElapsed := true} == false)

-- multiple claimants, interpleader still pending (P01 P02): interpleader flags do not change P01
#guard (excusedFromDelivery {multipleClaimants := true, reasonableTimeElapsed := false, interpleaderByOriginalAction := true} == true)

-- interpleader in defense (P02): defending action for nondelivery
#guard (interpleaderAllowed {multipleClaimants := true, interpleaderInDefense := true} == true)

-- interpleader by original action (P02): by original action
#guard (interpleaderAllowed {multipleClaimants := true, interpleaderByOriginalAction := true} == true)

-- both manners (P02): either manner allowed
#guard (interpleaderAllowed {multipleClaimants := true, interpleaderInDefense := true, interpleaderByOriginalAction := true} == true)

-- neither manner (P02): only these two manners
#guard (interpleaderAllowed {multipleClaimants := true} == false)

-- original action after reasonable time (P02): P02 has no time limit
#guard (interpleaderAllowed {multipleClaimants := true, reasonableTimeElapsed := true, interpleaderByOriginalAction := true} == true)

-- defense after reasonable time (P02): P02 has no time limit
#guard (interpleaderAllowed {multipleClaimants := true, reasonableTimeElapsed := true, interpleaderInDefense := true} == true)

-- neither manner, time elapsed (P02): no manner asserted
#guard (interpleaderAllowed {multipleClaimants := true, reasonableTimeElapsed := true} == false)

end CaliforniaLaw.COM.S7603
