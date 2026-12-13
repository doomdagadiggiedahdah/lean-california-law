/-!
# Commercial Code § 3409

Status: **passed**

## The law

Stats. 1992, Ch. 914, Sec. 6 (SB 833, 1991-92 session). In force from 1993-01-01.

**P01** (a) “Acceptance” means the drawee’s signed agreement to pay a draft as presented.

**P02** It shall be written on the draft and may consist of the drawee’s signature alone.

**P03** Acceptance may be made at any time and becomes effective when notification pursuant to instructions is given or the accepted draft is delivered for the purpose of giving rights on the acceptance to any person.

**P04** (b) A draft may be accepted although it has not been signed by the drawer, is otherwise incomplete, is overdue,
or has been dishonored.

**P05** (c) If a draft is payable at a fixed period after sight and the acceptor fails to date the acceptance, the holder may complete the acceptance by supplying a date in good faith.

**P06** (d) “Certified check” means a check accepted by the bank on which it is drawn.

**P07** Acceptance may be made as stated in subdivision (a) or by a writing on the check which indicates that the check is certified.

**P08** The drawee of a check has no obligation to certify the check, and refusal to certify is not dishonor of the check.
-/

/-!
## Choices made where the text is open

- P02 says acceptance "shall be written on the draft". I treat this as a requirement for isAcceptance. Is a signed but unwritten agreement not an acceptance?
- acceptanceEffective requires an acceptance to exist as well as notification or delivery. Confirm.
- isCertifiedCheck via a writing indicating certification (P07) does not require a drawee signature or that the bank is the drawee; I rely on isCheck for that.
- P08 refusal to certify: no rule uses drawEeRefusedToCertify; the facts are inconsistent if a check is both refused and certified, and I do not resolve that.
- Whether acceptanceEffective should be true when notification or delivery occurred but the facts do not amount to an acceptance (no signed agreement written on the draft).
- Whether isAcceptance depends on isDraft being true.
-/

/-!
## Points a checker marked as unclear or missing

- holderMayCompleteDate does not require isAcceptance. But acceptorFailedToDate already assumes an acceptance exists, so this only matters for inconsistent facts.
- P05's 'by supplying a date in good faith' is modelled as a fact that the holder supplied the date in good faith. It works as a precondition, which is a fair reading.
- isAcceptance requires isDraft. A case with isCheck=true and isDraft=false would fail P07's route through (a), but those facts are inconsistent because a check is a draft.
- P07's 'writing on the check which indicates that the check is certified' does not say who wrote it. The code accepts any such writing, and the words support that.
-/

namespace CaliforniaLaw.COM.S3409

/-- Facts about acceptance of a draft and certification of a check (COM 3409). -/
structure Case where
  /-- The instrument is a draft (P01). -/
  isDraft : Bool := true
  /-- The instrument is a check (a draft drawn on a bank) (P06). -/
  isCheck : Bool := false
  /-- The drawee signed an agreement to pay the draft as presented (P01). -/
  drawEeSignedAgreeToPayAsPresented : Bool := false
  /-- The drawee's signature/agreement is written on the draft itself (P02). -/
  writtenOnDraft : Bool := false
  /-- Notification of the acceptance was given pursuant to instructions (P03). -/
  notificationGivenPerInstructions : Bool := false
  /-- The accepted draft was delivered for the purpose of giving rights on the acceptance to any person (P03). -/
  deliveredToGiveRights : Bool := false
  /-- The check bears a writing on it indicating that it is certified (P07). -/
  writingIndicatesCertified : Bool := false
  /-- The drawee refused to certify the check (P08). -/
  drawEeRefusedToCertify : Bool := false
  /-- The draft is payable at a fixed period after sight (P05). -/
  payableFixedPeriodAfterSight : Bool := false
  /-- The acceptor failed to date the acceptance (P05). -/
  acceptorFailedToDate : Bool := false
  /-- The holder supplied a date in good faith to complete the acceptance (P05). -/
  holderSuppliedDateInGoodFaith : Bool := false
  deriving DecidableEq, Repr

-- "'Acceptance' means the drawee's signed agreement to pay a draft as presented. It shall
-- be written on the draft and may consist of the drawee's signature alone." and
-- "A draft may be accepted although it has not been signed by the drawer, is otherwise
-- incomplete, is overdue, or has been dishonored." (so those facts do not matter)
/-- True if the facts amount to an acceptance (P01, P02): the drawee signed an agreement to pay the draft as presented, written on the draft. It stays true even if the draft is unsigned by the drawer, incomplete, overdue or dishonored (P04). Does NOT cover when it takes effect. -/
def isAcceptance (c : Case) : Bool :=
  c.isDraft && c.drawEeSignedAgreeToPayAsPresented && c.writtenOnDraft

-- "Acceptance ... becomes effective when notification pursuant to instructions is given or
-- the accepted draft is delivered for the purpose of giving rights on the acceptance"
/-- True if an acceptance has become effective (P03): notification pursuant to instructions was given, or the accepted draft was delivered for the purpose of giving rights on the acceptance to any person. -/
def acceptanceEffective (c : Case) : Bool :=
  isAcceptance c && (c.notificationGivenPerInstructions || c.deliveredToGiveRights)

-- "'Certified check' means a check accepted by the bank on which it is drawn. Acceptance
-- may be made as stated in subdivision (a) or by a writing on the check which indicates
-- that the check is certified." Refusal to certify (P08) changes nothing here.
/-- True if the instrument is a certified check (P06, P07): a check accepted by the bank on which it is drawn, by acceptance as in P01-P02 or by a writing on the check indicating it is certified. Does NOT cover whether a drawee must certify (it need not; refusal is not dishonor, P08). -/
def isCertifiedCheck (c : Case) : Bool :=
  c.isCheck && (isAcceptance c || c.writingIndicatesCertified)

-- "If a draft is payable at a fixed period after sight and the acceptor fails to date the
-- acceptance, the holder may complete the acceptance by supplying a date in good faith."
/-- True if the holder may complete the acceptance by supplying a date (P05): the draft is payable at a fixed period after sight, the acceptor failed to date the acceptance, and the holder acts in good faith. -/
def holderMayCompleteDate (c : Case) : Bool :=
  c.payableFixedPeriodAfterSight && c.acceptorFailedToDate && c.holderSuppliedDateInGoodFaith

def signedAcc : Case :=
  { drawEeSignedAgreeToPayAsPresented := true, writtenOnDraft := true }

#guard isAcceptance signedAcc == true
#guard isAcceptance { signedAcc with writtenOnDraft := false } == false
#guard isAcceptance { signedAcc with drawEeSignedAgreeToPayAsPresented := false } == false
#guard isAcceptance { signedAcc with isDraft := false } == false
#guard acceptanceEffective signedAcc == false
#guard acceptanceEffective { signedAcc with notificationGivenPerInstructions := true } == true
#guard acceptanceEffective { signedAcc with deliveredToGiveRights := true } == true
#guard acceptanceEffective { deliveredToGiveRights := true } == false
#guard isCertifiedCheck { signedAcc with isCheck := true } == true
#guard isCertifiedCheck { isCheck := true, writingIndicatesCertified := true } == true
#guard isCertifiedCheck { writingIndicatesCertified := true } == false
#guard isCertifiedCheck { isCheck := true, drawEeRefusedToCertify := true } == false
#guard holderMayCompleteDate { payableFixedPeriodAfterSight := true, acceptorFailedToDate := true, holderSuppliedDateInGoodFaith := true } == true
#guard holderMayCompleteDate { payableFixedPeriodAfterSight := true, acceptorFailedToDate := true } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- signed and written on draft (P01 P02): signed agreement written on the draft
#guard (isAcceptance {drawEeSignedAgreeToPayAsPresented := true, writtenOnDraft := true} == true)

-- signed but not on draft (P02): it shall be written on the draft
#guard (isAcceptance {drawEeSignedAgreeToPayAsPresented := true} == false)

-- written but no signed agreement (P01): needs drawee's signed agreement
#guard (isAcceptance {writtenOnDraft := true} == false)

-- nothing (P01): no agreement
#guard (isAcceptance {} == false)

-- effective by notification (P03): notification per instructions
#guard (acceptanceEffective {drawEeSignedAgreeToPayAsPresented := true, writtenOnDraft := true, notificationGivenPerInstructions := true} == true)

-- effective by delivery (P03): delivered to give rights
#guard (acceptanceEffective {drawEeSignedAgreeToPayAsPresented := true, writtenOnDraft := true, deliveredToGiveRights := true} == true)

-- effective by both (P03): either suffices
#guard (acceptanceEffective {drawEeSignedAgreeToPayAsPresented := true, writtenOnDraft := true, notificationGivenPerInstructions := true, deliveredToGiveRights := true} == true)

-- acceptance not yet effective (P03): neither notification nor delivery
#guard (acceptanceEffective {drawEeSignedAgreeToPayAsPresented := true, writtenOnDraft := true} == false)

-- check accepted by signature on it (P06 P07): acceptance as in (a)
#guard (isCertifiedCheck {isCheck := true, drawEeSignedAgreeToPayAsPresented := true, writtenOnDraft := true} == true)

-- check with certified writing (P07): writing indicating certified
#guard (isCertifiedCheck {isCheck := true, writingIndicatesCertified := true} == true)

-- check, refusal to certify (P08): not accepted
#guard (isCertifiedCheck {isCheck := true, drawEeRefusedToCertify := true} == false)

-- check with nothing (P06): not accepted
#guard (isCertifiedCheck {isCheck := true} == false)

-- non-check draft accepted (P06): certified check must be a check
#guard (isCertifiedCheck {drawEeSignedAgreeToPayAsPresented := true, writtenOnDraft := true} == false)

-- holder completes date (P05): all conditions of (c)
#guard (holderMayCompleteDate {payableFixedPeriodAfterSight := true, acceptorFailedToDate := true, holderSuppliedDateInGoodFaith := true} == true)

-- no good faith (P05): date must be supplied in good faith
#guard (holderMayCompleteDate {payableFixedPeriodAfterSight := true, acceptorFailedToDate := true} == false)

-- not fixed period after sight (P05): only for drafts payable at fixed period after sight
#guard (holderMayCompleteDate {acceptorFailedToDate := true, holderSuppliedDateInGoodFaith := true} == false)

-- acceptor dated it (P05): acceptor did not fail to date
#guard (holderMayCompleteDate {payableFixedPeriodAfterSight := true, holderSuppliedDateInGoodFaith := true} == false)

end CaliforniaLaw.COM.S3409
