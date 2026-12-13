/-!
# Commercial Code § 4201

Status: **passed**

## The law

Stats. 1992, Ch. 914, Sec. 18 (SB 833, 1991-92 session). In force from 1993-01-01.

**P01** (a) Unless a contrary intent clearly appears and before the time that a settlement given by a collecting bank for an item is or becomes final, the bank, with respect to the item, is an agent or subagent of the owner of the item and any settlement given for the item is provisional.

**P02** This provision applies regardless of the form of indorsement or lack of indorsement and even though credit given for the item is subject to immediate withdrawal as of right or is in fact withdrawn; but the continuance of ownership of an item by its owner and any rights of the owner to proceeds of the item are subject to rights of a collecting bank, such as those resulting from outstanding advances on the item and rights of recoupment or setoff.

**P03** If an item is handled by banks for purposes of presentment, payment, collection, or return, the relevant provisions of this division apply even though action of the parties clearly establishes that a particular bank has purchased the item and is the
owner of it.

**P04** (b) After an item has been indorsed with the words “pay any bank” or the like, only a bank may acquire the rights of a holder until the item has been either of the following:

**P05** (1) Returned to the customer initiating collection.

**P06** (2) Specially indorsed by a bank to a person who is not a bank.
-/

/-!
## Choices made where the text is open

- "Unless a contrary intent clearly appears" is read as qualifying the whole of the first sentence (agency and provisional settlement). Confirm.
- What counts as a settlement being "final", and what makes contrary intent "clearly appear", are left to a court; each is one header field.
- Is the restriction in (b) lifted for everyone once one of the two events occurs? Used: yes, it ends for all persons.
- "Pay any bank or the like": which indorsements count is left to the caller (header field).
- The agency rule in (a) only needs the bank to be a collecting bank; whether a bank that has bought the item is still "collecting" is left to the header field isCollectingBank.
-/

namespace CaliforniaLaw.COM.S4201

/-- Facts about a collecting bank and an item (COM 4201, in force from 1993-01-01). -/
structure Case where
  /-- The bank in question is a collecting bank for the item (P01). -/
  isCollectingBank : Bool := true
  /-- The settlement given by the collecting bank for the item has become final (P01). -/
  settlementFinal : Bool := false
  /-- A contrary intent clearly appears (P01). -/
  contraryIntentClearlyAppears : Bool := false
  /-- The item has been indorsed "pay any bank" or the like (P04). -/
  indorsedPayAnyBank : Bool := false
  /-- Since that indorsement, the item has been returned to the customer initiating collection (P05). -/
  returnedToCustomer : Bool := false
  /-- Since that indorsement, the item has been specially indorsed by a bank to a person who is not a bank (P06). -/
  speciallyIndorsedToNonBank : Bool := false
  /-- The person seeking to acquire the rights of a holder is a bank (P04). -/
  personIsBank : Bool := false
  deriving DecidableEq, Repr

/-- True if the bank, with respect to the item, is an agent or subagent of the owner and any settlement it gave is provisional (P01-P03): collecting bank, settlement not yet final, and no clearly appearing contrary intent. Does NOT cover the owner's rights to proceeds. -/
-- "Unless a contrary intent clearly appears and before the time that a settlement given by a
-- collecting bank for an item is or becomes final, the bank, with respect to the item, is an
-- agent or subagent of the owner of the item and any settlement given for the item is provisional."
-- "This provision applies regardless of the form of indorsement or lack of indorsement and
-- even though credit given for the item is subject to immediate withdrawal"
-- The indorsement form and credit withdrawal are deliberately not inputs.
def bankIsAgentAndSettlementProvisional (c : Case) : Bool :=
  c.isCollectingBank && !c.settlementFinal && !c.contraryIntentClearlyAppears

/-- True if the person may acquire the rights of a holder of the item (P04-P06): false for a non-bank while the item is indorsed "pay any bank" and has neither been returned to the customer nor specially indorsed by a bank to a non-bank; true otherwise as far as this section goes. -/
-- "After an item has been indorsed with the words 'pay any bank' or the like, only a bank may
-- acquire the rights of a holder until the item has been either of the following: (1)
-- Returned to the customer initiating collection. (2) Specially indorsed by a bank to a
-- person who is not a bank."
-- "either" means one event is enough to end the restriction.
def mayAcquireHolderRights (c : Case) : Bool :=
  if c.indorsedPayAnyBank && !c.personIsBank && !c.returnedToCustomer && !c.speciallyIndorsedToNonBank
  then false else true

#guard bankIsAgentAndSettlementProvisional {} = true
#guard bankIsAgentAndSettlementProvisional { settlementFinal := true } = false
#guard bankIsAgentAndSettlementProvisional { contraryIntentClearlyAppears := true } = false
#guard bankIsAgentAndSettlementProvisional { isCollectingBank := false } = false
#guard bankIsAgentAndSettlementProvisional { indorsedPayAnyBank := true } = true
#guard mayAcquireHolderRights {} = true
#guard mayAcquireHolderRights { indorsedPayAnyBank := true } = false
#guard mayAcquireHolderRights { indorsedPayAnyBank := true, personIsBank := true } = true
#guard mayAcquireHolderRights { indorsedPayAnyBank := true, returnedToCustomer := true } = true
#guard mayAcquireHolderRights { indorsedPayAnyBank := true, speciallyIndorsedToNonBank := true } = true
#guard mayAcquireHolderRights { indorsedPayAnyBank := true, returnedToCustomer := true, speciallyIndorsedToNonBank := true } = true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- collecting bank, settlement not final: agent (P01): before final settlement, agent and provisional
#guard (bankIsAgentAndSettlementProvisional {} == true)

-- settlement final (P01): only before final
#guard (bankIsAgentAndSettlementProvisional {settlementFinal := true} == false)

-- contrary intent clearly appears (P01): unless contrary intent
#guard (bankIsAgentAndSettlementProvisional {contraryIntentClearlyAppears := true} == false)

-- not a collecting bank (P01): applies to collecting bank
#guard (bankIsAgentAndSettlementProvisional {isCollectingBank := false} == false)

-- final and contrary intent (P01): both defeat
#guard (bankIsAgentAndSettlementProvisional {settlementFinal := true, contraryIntentClearlyAppears := true} == false)

-- agent regardless of indorsement facts (P01 P02): applies regardless of form of indorsement
#guard (bankIsAgentAndSettlementProvisional {indorsedPayAnyBank := true} == true)

-- no pay-any-bank indorsement: non-bank may (P04): restriction only after such indorsement
#guard (mayAcquireHolderRights {} == true)

-- pay any bank, non-bank (P04): only a bank may
#guard (mayAcquireHolderRights {indorsedPayAnyBank := true, personIsBank := false} == false)

-- pay any bank, bank (P04): bank may
#guard (mayAcquireHolderRights {indorsedPayAnyBank := true, personIsBank := true} == true)

-- pay any bank, returned to customer, non-bank (P04 P05): restriction ends on return
#guard (mayAcquireHolderRights {indorsedPayAnyBank := true, returnedToCustomer := true} == true)

-- pay any bank, specially indorsed to non-bank (P04 P06): restriction ends on special indorsement
#guard (mayAcquireHolderRights {indorsedPayAnyBank := true, speciallyIndorsedToNonBank := true} == true)

-- pay any bank, both events, non-bank (P05 P06): either ends it
#guard (mayAcquireHolderRights {indorsedPayAnyBank := true, returnedToCustomer := true, speciallyIndorsedToNonBank := true} == true)

-- pay any bank, bank, returned (P04 P05): bank always may
#guard (mayAcquireHolderRights {indorsedPayAnyBank := true, returnedToCustomer := true, personIsBank := true} == true)

-- no indorsement, bank (P04): no restriction
#guard (mayAcquireHolderRights {personIsBank := true} == true)

end CaliforniaLaw.COM.S4201
