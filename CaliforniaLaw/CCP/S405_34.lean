/-!
# Code of Civil Procedure § 405.34

Status: **passed**

## The law

Stats. 1992, Ch. 883, Sec. 2 (AB 3620, 1991-92 session). In force from 1993-01-01.

**P01** Subject to the provisions of Sections 405.31 and 405.32, at any time after a notice of pendency of action has been recorded, and regardless of whether a motion to expunge has been filed, the court may, upon motion by any person with an interest in the property, require the claimant to give the moving party an undertaking as a condition of maintaining the notice in the record title.

**P02** However, a person who is not a party to the action shall obtain leave to intervene from the court at or before the time the person moves to require an undertaking.

**P03** The court may permit evidence to be received in the form of oral testimony and may make any orders it deems just to
provide for discovery by any affected party.

**P04** An undertaking required pursuant to this section shall be of such nature and in such amount as the court may determine to be just.

**P05** In its order requiring an undertaking, the court shall set a return date for the claimant to show compliance and if the claimant fails to show compliance on the return date, the court shall order the notice of pendency of action expunged without further notice or hearing.

**P06** Recovery on an undertaking required pursuant to this section may be had in an amount not to exceed the undertaking, pursuant to Section 996.440, upon a showing (a) that the claimant did not prevail on the real property claim and (b) that the person seeking recovery suffered damages as a result of the maintenance of the notice.

**P07** In assessing these damages, the court shall not consider the claimant’s intent or the presence or absence of probable cause.
-/

/-!
## Choices made where the text is open

- The undertaking's nature and amount are left to the court (P04); the rules take the amount as a given fact.
- Recovery cap: the rule uses the lesser of damages and the undertaking amount, and does not check `undertakingOrdered` (it follows the header formula).
- Recovery when no undertaking was ordered or given but an amount field is nonzero.
- Whether the expungement duty (P05) depends on the notice still being recorded or on the original motion being proper.
-/

/-!
## Points a checker marked as unclear or missing

- The code reads P05's 'fails to show compliance on the return date' as 'the return date has passed without compliance'. That is a fair reading.
- In recoverableOnUndertakingCents, P06(b) is covered by min(damages, undertaking): zero damages gives zero recovery. P06 says recovery 'may be had', and the code returns the most that can be recovered.
- P03 (oral testimony, discovery orders) and P04 (the court sets a just nature and amount) are discretionary and not modeled.
-/

namespace CaliforniaLaw.CCP.S405_34

/-- A motion about a recorded notice of pendency of action (CCP 405.34). -/
structure Case where
  /-- A notice of pendency of action has been recorded (P01). -/
  noticeRecorded : Bool := true
  /-- Sections 405.31 or 405.32 bar or limit requiring an undertaking here. One yes/no left to those sections (P01). -/
  barredBy405_31_or_32 : Bool := false
  /-- The moving person has an interest in the property (P01). -/
  moverHasInterestInProperty : Bool := true
  /-- The moving person is a party to the action (P02). -/
  moverIsParty : Bool := true
  /-- A non-party mover obtained leave to intervene at or before the time of the motion (P02). -/
  leaveToInterveneObtained : Bool := false
  /-- The court has ordered an undertaking (P04, P05). -/
  undertakingOrdered : Bool := false
  /-- Amount of the undertaking the court set, in cents (P04). -/
  undertakingAmountCents : Nat := 0
  /-- The return date set in the order has passed (P05). -/
  returnDatePassed : Bool := false
  /-- By the return date the claimant showed compliance (gave the undertaking) (P05). -/
  claimantShowedCompliance : Bool := false
  /-- The claimant did not prevail on the real property claim (P06a). -/
  claimantDidNotPrevail : Bool := false
  /-- Damages in cents the person seeking recovery suffered because the notice was maintained. Intent and probable cause are irrelevant (P06b, P07). -/
  damagesFromNoticeCents : Nat := 0
  deriving DecidableEq, Repr

/-- True when the court may, on motion, require the claimant to give an undertaking as a condition of keeping the notice (P01, P02). Does not set the amount. -/
-- "Subject to the provisions of Sections 405.31 and 405.32, at any time after a notice of pendency
-- of action has been recorded, and regardless of whether a motion to expunge has been filed, the
-- court may, upon motion by any person with an interest in the property, require the claimant to
-- give the moving party an undertaking ..."
-- "However, a person who is not a party to the action shall obtain leave to intervene from the
-- court at or before the time the person moves to require an undertaking."
def courtMayRequireUndertaking (c : Case) : Bool :=
  c.noticeRecorded && !c.barredBy405_31_or_32 && c.moverHasInterestInProperty
    && (c.moverIsParty || c.leaveToInterveneObtained)

/-- True when the court must order the notice expunged without further notice or hearing because the claimant failed to show compliance on the return date (P05). -/
-- "if the claimant fails to show compliance on the return date, the court shall order the notice
-- of pendency of action expunged without further notice or hearing."
def mustExpungeNotice (c : Case) : Bool :=
  c.undertakingOrdered && c.returnDatePassed && !c.claimantShowedCompliance

/-- Most that may be recovered on the undertaking, in cents (P06): the lesser of damages and the undertaking amount if the claimant did not prevail, else 0. -/
-- "Recovery on an undertaking ... may be had in an amount not to exceed the undertaking ... upon a
-- showing (a) that the claimant did not prevail on the real property claim and (b) that the person
-- seeking recovery suffered damages as a result of the maintenance of the notice."
-- "(a) and (b)" are both required. Intent and probable cause are not considered (P07).
def recoverableOnUndertakingCents (c : Case) : Nat :=
  if c.claimantDidNotPrevail then min c.damagesFromNoticeCents c.undertakingAmountCents else 0

#guard courtMayRequireUndertaking {} = true
#guard courtMayRequireUndertaking { barredBy405_31_or_32 := true } = false
#guard courtMayRequireUndertaking { moverIsParty := false } = false
#guard courtMayRequireUndertaking { moverIsParty := false, leaveToInterveneObtained := true } = true
#guard courtMayRequireUndertaking { noticeRecorded := false } = false
#guard courtMayRequireUndertaking { moverHasInterestInProperty := false } = false
#guard mustExpungeNotice { undertakingOrdered := true, returnDatePassed := true } = true
#guard mustExpungeNotice { undertakingOrdered := true, returnDatePassed := true, claimantShowedCompliance := true } = false
#guard mustExpungeNotice { undertakingOrdered := true, returnDatePassed := false } = false
#guard mustExpungeNotice { returnDatePassed := true } = false
#guard recoverableOnUndertakingCents { claimantDidNotPrevail := true, damagesFromNoticeCents := 500, undertakingAmountCents := 300 } = 300
#guard recoverableOnUndertakingCents { claimantDidNotPrevail := true, damagesFromNoticeCents := 200, undertakingAmountCents := 300 } = 200
#guard recoverableOnUndertakingCents { claimantDidNotPrevail := true, damagesFromNoticeCents := 300, undertakingAmountCents := 300 } = 300
#guard recoverableOnUndertakingCents { damagesFromNoticeCents := 500, undertakingAmountCents := 300 } = 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- party with interest moves (P01): notice recorded, party with interest
#guard (courtMayRequireUndertaking {} == true)

-- no notice recorded (P01): only after notice recorded
#guard (courtMayRequireUndertaking {noticeRecorded := false} == false)

-- barred by 405.31/405.32 (P01): subject to 405.31 and 405.32
#guard (courtMayRequireUndertaking {barredBy405_31_or_32 := true} == false)

-- mover without interest (P01): motion by person with interest in property
#guard (courtMayRequireUndertaking {moverHasInterestInProperty := false} == false)

-- non-party without leave (P02): non-party must obtain leave to intervene
#guard (courtMayRequireUndertaking {moverIsParty := false, leaveToInterveneObtained := false} == false)

-- non-party with leave (P01 P02): leave obtained
#guard (courtMayRequireUndertaking {moverIsParty := false, leaveToInterveneObtained := true} == true)

-- non-party with leave but no interest (P01 P02): still needs interest in property
#guard (courtMayRequireUndertaking {moverIsParty := false, leaveToInterveneObtained := true, moverHasInterestInProperty := false} == false)

-- fails to show compliance (P05): court shall order expunged
#guard (mustExpungeNotice {undertakingOrdered := true, undertakingAmountCents := 1000000, returnDatePassed := true, claimantShowedCompliance := false} == true)

-- showed compliance (P05): complied
#guard (mustExpungeNotice {undertakingOrdered := true, undertakingAmountCents := 1000000, returnDatePassed := true, claimantShowedCompliance := true} == false)

-- return date not reached (P05): failure judged on return date
#guard (mustExpungeNotice {undertakingOrdered := true, undertakingAmountCents := 1000000, returnDatePassed := false, claimantShowedCompliance := false} == false)

-- no undertaking ordered (P05): no order, no compliance needed
#guard (mustExpungeNotice {undertakingOrdered := false, returnDatePassed := true, claimantShowedCompliance := false} == false)

-- damages below undertaking (P06): damages suffered
#guard (recoverableOnUndertakingCents {undertakingOrdered := true, undertakingAmountCents := 500000, claimantShowedCompliance := true, claimantDidNotPrevail := true, damagesFromNoticeCents := 100000} == 100000)

-- damages equal undertaking (P06): not to exceed undertaking
#guard (recoverableOnUndertakingCents {undertakingOrdered := true, undertakingAmountCents := 500000, claimantShowedCompliance := true, claimantDidNotPrevail := true, damagesFromNoticeCents := 500000} == 500000)

-- damages one over undertaking (P06): capped at undertaking
#guard (recoverableOnUndertakingCents {undertakingOrdered := true, undertakingAmountCents := 500000, claimantShowedCompliance := true, claimantDidNotPrevail := true, damagesFromNoticeCents := 500001} == 500000)

-- damages one under undertaking (P06): below cap
#guard (recoverableOnUndertakingCents {undertakingOrdered := true, undertakingAmountCents := 500000, claimantShowedCompliance := true, claimantDidNotPrevail := true, damagesFromNoticeCents := 499999} == 499999)

-- damages far over (P06): capped
#guard (recoverableOnUndertakingCents {undertakingOrdered := true, undertakingAmountCents := 500000, claimantShowedCompliance := true, claimantDidNotPrevail := true, damagesFromNoticeCents := 2000000} == 500000)

-- claimant prevailed (P06): requires claimant did not prevail
#guard (recoverableOnUndertakingCents {undertakingOrdered := true, undertakingAmountCents := 500000, claimantShowedCompliance := true, claimantDidNotPrevail := false, damagesFromNoticeCents := 100000} == 0)

-- no damages (P06): must show damages
#guard (recoverableOnUndertakingCents {undertakingOrdered := true, undertakingAmountCents := 500000, claimantShowedCompliance := true, claimantDidNotPrevail := true, damagesFromNoticeCents := 0} == 0)

end CaliforniaLaw.CCP.S405_34
