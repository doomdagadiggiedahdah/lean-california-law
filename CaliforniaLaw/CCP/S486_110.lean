/-!
# Code of Civil Procedure § 486.110

Status: **passed**

## The law

Stats. 1984, Ch. 538, Sec. 2.5. In force from between 1984-01-01 and 1986-01-01 (exact day not in files).

**P01** (a) The service upon the defendant of a temporary protective order pursuant to Section 486.080 creates a lien upon any property, or the proceeds thereof, which is described in the order, is owned by the defendant at the time of such service, and is subject to attachment pursuant to this title.

**P02** The lien continues on property subject to the lien, notwithstanding the transfer or encumbrance of the property subject to the lien, unless the person receiving the property, whether real or personal, is a person listed in Section 697.740.

**P03** (b) The lien terminates upon the
date of expiration of the temporary protective order except with respect to property levied upon while the temporary protective order is in effect under a writ of attachment issued upon application of the plaintiff.
-/

/-!
## Choices made where the text is open

- If the property goes to a person listed in Section 697.740, I read the lien as ending on that property. The text only says it does not continue. Please confirm.
- For property levied on under a writ before the order expired, I treat the lien as still existing after expiry. Its later life is the writ lien, which the header does not cover.
- "Terminates upon the date of expiration": I treat the lien as ended once the order has expired (the orderExpired flag), including on the expiration date itself.
- Property transferred to a person listed in Section 697.740 and also levied upon under a writ while the order was in effect, after expiration: the order of the transfer and levy is not given, so whether the lien survives is not determined.
-/

/-!
## Points a checker marked as unclear or missing

- P02 — after a transfer to a person listed in 697.740 the code ends the lien completely. The words 'continues ... unless' support that reading.
- P01 says the lien also reaches the 'proceeds' of described property. The facts don't model proceeds separately; the lienExists question is per property.
-/

namespace CaliforniaLaw.CCP.S486_110

/-- Facts about a lien from a temporary protective order. -/
structure Case where
  /-- A temporary protective order under Section 486.080 was served on the defendant (P01). -/
  orderServed : Bool := false
  /-- The property is described in the order (P01). -/
  describedInOrder : Bool := false
  /-- The defendant owned the property at the time of service (P01). -/
  ownedByDefendantAtService : Bool := false
  /-- The property is subject to attachment under this title (P01). -/
  subjectToAttachment : Bool := false
  /-- The property was transferred or encumbered after service (P02). -/
  transferredOrEncumbered : Bool := false
  /-- The person receiving the property is a person listed in Section 697.740 (P02); a question left to that section. -/
  recipientListedIn697740 : Bool := false
  /-- The date of expiration of the temporary protective order has passed (P03). -/
  orderExpired : Bool := false
  /-- The property was levied upon, while the order was in effect, under a writ of attachment issued on the plaintiff's application (P03). -/
  leviedUnderWritWhileOrderInEffect : Bool := false
  deriving DecidableEq, Repr

/-- Whether the lien on the property exists now (true = exists). Covers creation, continuation after transfer or encumbrance, and termination at expiration. Does not cover the lien's priority or the writ lien itself. -/
/- (a) "The service upon the defendant of a temporary protective order ... creates a lien upon any property ... which is
   described in the order, is owned by the defendant at the time of such service, and is subject to attachment".
   "The lien continues on property subject to the lien, notwithstanding the transfer or encumbrance ..., unless the
   person receiving the property ... is a person listed in Section 697.740."
   (b) "The lien terminates upon the date of expiration of the temporary protective order except with respect to
   property levied upon while the temporary protective order is in effect under a writ of attachment ..." -/
def lienExists (c : Case) : Bool :=
  let created := c.orderServed && c.describedInOrder && c.ownedByDefendantAtService && c.subjectToAttachment
  let continues := !(c.transferredOrEncumbered && c.recipientListedIn697740)
  let notTerminated := !c.orderExpired || c.leviedUnderWritWhileOrderInEffect
  created && continues && notTerminated

def baseLien : Case :=
  { orderServed := true, describedInOrder := true, ownedByDefendantAtService := true, subjectToAttachment := true }

#guard lienExists {} == false
#guard lienExists baseLien == true
#guard lienExists { baseLien with orderServed := false } == false
#guard lienExists { baseLien with describedInOrder := false } == false
#guard lienExists { baseLien with ownedByDefendantAtService := false } == false
#guard lienExists { baseLien with subjectToAttachment := false } == false
#guard lienExists { baseLien with transferredOrEncumbered := true } == true
#guard lienExists { baseLien with transferredOrEncumbered := true, recipientListedIn697740 := true } == false
#guard lienExists { baseLien with orderExpired := true } == false
#guard lienExists { baseLien with orderExpired := true, leviedUnderWritWhileOrderInEffect := true } == true
#guard lienExists { baseLien with recipientListedIn697740 := true } == true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- lien created (P01): all creation elements met
#guard (lienExists {orderServed := true, describedInOrder := true, ownedByDefendantAtService := true, subjectToAttachment := true} == true)

-- order not served (P01): service creates the lien
#guard (lienExists {orderServed := false, describedInOrder := true, ownedByDefendantAtService := true, subjectToAttachment := true} == false)

-- not described (P01): property must be described
#guard (lienExists {orderServed := true, describedInOrder := false, ownedByDefendantAtService := true, subjectToAttachment := true} == false)

-- not owned at service (P01): must be owned by defendant at service
#guard (lienExists {orderServed := true, describedInOrder := true, ownedByDefendantAtService := false, subjectToAttachment := true} == false)

-- not subject to attachment (P01): must be subject to attachment
#guard (lienExists {orderServed := true, describedInOrder := true, ownedByDefendantAtService := true, subjectToAttachment := false} == false)

-- transferred to unlisted person (P02): lien continues notwithstanding transfer
#guard (lienExists {orderServed := true, describedInOrder := true, ownedByDefendantAtService := true, subjectToAttachment := true, transferredOrEncumbered := true, recipientListedIn697740 := false} == true)

-- transferred to listed person (P02): unless recipient is listed in 697.740
#guard (lienExists {orderServed := true, describedInOrder := true, ownedByDefendantAtService := true, subjectToAttachment := true, transferredOrEncumbered := true, recipientListedIn697740 := true} == false)

-- order expired, not levied (P03): terminates at expiration
#guard (lienExists {orderServed := true, describedInOrder := true, ownedByDefendantAtService := true, subjectToAttachment := true, orderExpired := true} == false)

-- order expired, levied (P03): exception for property levied while order in effect
#guard (lienExists {orderServed := true, describedInOrder := true, ownedByDefendantAtService := true, subjectToAttachment := true, orderExpired := true, leviedUnderWritWhileOrderInEffect := true} == true)

-- levied, not expired (P01 P03): order still in effect
#guard (lienExists {orderServed := true, describedInOrder := true, ownedByDefendantAtService := true, subjectToAttachment := true, leviedUnderWritWhileOrderInEffect := true} == true)

-- transferred unlisted, expired, levied (P02 P03): continues after transfer; levied exception
#guard (lienExists {orderServed := true, describedInOrder := true, ownedByDefendantAtService := true, subjectToAttachment := true, transferredOrEncumbered := true, orderExpired := true, leviedUnderWritWhileOrderInEffect := true} == true)

-- transferred unlisted, expired, not levied (P02 P03): terminates at expiration
#guard (lienExists {orderServed := true, describedInOrder := true, ownedByDefendantAtService := true, subjectToAttachment := true, transferredOrEncumbered := true, orderExpired := true} == false)

-- not served but levied (P01): no lien ever created
#guard (lienExists {orderServed := false, describedInOrder := true, ownedByDefendantAtService := true, subjectToAttachment := true, leviedUnderWritWhileOrderInEffect := true} == false)

-- default (P01): nothing served
#guard (lienExists {} == false)

end CaliforniaLaw.CCP.S486_110
