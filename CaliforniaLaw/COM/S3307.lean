/-!
# Commercial Code § 3307

Status: **passed**

## The law

Stats. 1994, Ch. 1200, Sec. 8 (SB 469, 1993-94 session). In force from 1994-09-30.

**P01** (a) In this section:
(1) “Fiduciary” means an agent, trustee, partner, corporate officer or director, limited liability company manager, or other representative owing a fiduciary duty with respect to an instrument.

**P02** (2) “Represented person” means the principal, beneficiary, partnership, corporation, limited liability company, or other person to whom the duty stated in paragraph (1) is owed.

**P03** (b) If (i) an instrument is taken from a fiduciary for payment or collection or for value, (ii) the taker has knowledge of the fiduciary status of the fiduciary, and (iii) the represented person makes a claim to the instrument or its proceeds on the basis that the transaction of the fiduciary is a breach of fiduciary duty, the following rules apply:

**P04** (1) Notice of breach of fiduciary duty by the fiduciary is notice of the claim of the represented person.

**P05** (2) In the case of an instrument payable to the represented person or the fiduciary as such, the taker has notice of the breach of fiduciary duty if the instrument is (A) taken in payment of or as security for a debt known by the taker to be the personal debt of the fiduciary, (B) taken in a transaction known by the taker to be for the personal benefit of the fiduciary,
or (C) deposited to an account other than an account of the fiduciary, as such, or an account of the represented person.

**P06** (3) If an instrument is issued by the represented person or the fiduciary as such, and made payable to the fiduciary personally, the taker does not have notice of the breach of fiduciary duty unless the taker knows of the breach of fiduciary duty.

**P07** (4) If an instrument is issued by the represented person or the fiduciary as such, to the taker as payee, the taker has notice of the breach of fiduciary duty if the instrument is (A) taken in payment of or as security for a debt known by the taker to be the personal debt of the fiduciary, (B) taken in a transaction known by the taker to be for the personal benefit of the fiduciary, or (C) deposited to an account other than an account of the fiduciary, as such, or an account of the represented
person.
-/

/-!
## Choices made where the text is open

- P05/P07: when none of (A), (B), (C) applies, the section does not say the taker lacks notice, so the result is notDetermined. Also, a taker who actually knows of the breach in cases (2) and (4) is not given hasNotice unless (A)-(C) applies. Please confirm.
- P06: "does not have notice ... unless the taker knows of the breach" is read as: noNotice when the taker does not know, hasNotice when the taker knows. The text states only the first half.
- P04: notice of the claim is not a separate result in the header, so it is not modelled.
- The "(A) known by the taker to be" wording means the knowledge test is built into the header facts takenForPersonalDebt and takenForPersonalBenefit; this was assumed.
- Paragraph (3) (payable to fiduciary personally) where the taker knows of the breach: the section only says "does not have notice unless the taker knows"; it does not expressly say the taker then has notice, so hasNotice vs notDetermined is open.
- Other-kind instruments where the taker actually knows of the breach: paragraph (1) and general notice rules are not spelled out here.
-/

/-!
## Points a checker marked as unclear or missing

- P04 (notice of breach is notice of the claim) is not a separate output; hasNotice implicitly covers both. That is acceptable.
- the definitions in P01/P02 (who counts as a fiduciary or represented person) are taken as given through takenFromFiduciary.
-/

namespace CaliforniaLaw.COM.S3307

/-- How the instrument relates to the represented person, fiduciary and taker. P05-P07. -/
inductive InstrumentKind where
  /-- Payable to the represented person or to the fiduciary as such. P05. -/
  | payableToRepresentedOrFiduciary
  /-- Issued by the represented person or the fiduciary as such, and made payable to the fiduciary personally. P06. -/
  | payableToFiduciaryPersonally
  /-- Issued by the represented person or the fiduciary as such, to the taker as payee. P07. -/
  | payableToTaker
  /-- None of the above. -/
  | otherKind
  deriving DecidableEq, Repr

/-- Result of the notice rules. -/
inductive NoticeResult where
  /-- Conditions (i)-(iii) of subdivision (b) are not all met, so these rules do not apply. -/
  | rulesDoNotApply
  /-- The taker has notice of the breach of fiduciary duty. -/
  | hasNotice
  /-- The taker does not have notice (paragraph (3) with no knowledge of the breach). -/
  | noNotice
  /-- Rules apply but the section does not decide notice. -/
  | notDetermined
  deriving DecidableEq, Repr

/-- Facts about an instrument taken from a fiduciary. -/
structure Case where
  /-- The instrument was taken from a fiduciary for payment or collection or for value. P03(i). -/
  takenFromFiduciary : Bool := false
  /-- The taker has knowledge of the fiduciary status of the fiduciary. P03(ii). -/
  takerKnowsFiduciaryStatus : Bool := false
  /-- The represented person claims the instrument or proceeds on the basis that the fiduciary's transaction is a breach of fiduciary duty. P03(iii). -/
  representedPersonClaims : Bool := false
  /-- How the instrument was payable/issued. P05-P07. -/
  kind : InstrumentKind := .otherKind
  /-- (A) Taken in payment of or as security for a debt known by the taker to be the fiduciary's personal debt. P05, P07. -/
  takenForPersonalDebt : Bool := false
  /-- (B) Taken in a transaction known by the taker to be for the fiduciary's personal benefit. P05, P07. -/
  takenForPersonalBenefit : Bool := false
  /-- (C) Deposited to an account other than an account of the fiduciary as such or of the represented person. P05, P07. -/
  depositedToOtherAccount : Bool := false
  /-- The taker actually knows of the breach of fiduciary duty. P06. -/
  takerKnowsBreach : Bool := false
  deriving DecidableEq, Repr

-- Helper. Items (A), (B), (C) of paragraphs (2) and (4) are alternatives ("or").
def anyListedCircumstance (c : Case) : Bool :=
  c.takenForPersonalDebt || c.takenForPersonalBenefit || c.depositedToOtherAccount

/-- Whether the taker is deemed to have notice of the breach of fiduciary duty (and so of the claim) under subdivision (b). Does NOT cover whether there was in fact a breach, or holder-in-due-course consequences. -/
-- (b) "If (i) an instrument is taken from a fiduciary for payment or collection or for value, (ii) the
-- taker has knowledge of the fiduciary status of the fiduciary, and (iii) the represented person makes
-- a claim ..., the following rules apply:" -- all three are required (and).
-- (2) payable to the represented person or the fiduciary as such: notice "if the instrument is (A) taken
-- in payment of or as security for a debt known by the taker to be the personal debt of the fiduciary,
-- (B) taken in a transaction known by the taker to be for the personal benefit of the fiduciary, or
-- (C) deposited to an account other than ..." -- any one is enough.
-- (3) issued by the represented person or fiduciary, payable to the fiduciary personally: "the taker does
-- not have notice of the breach of fiduciary duty unless the taker knows of the breach".
-- (4) issued to the taker as payee: same (A)-(C) test as (2).
-- Where the listed circumstances are absent in (2) and (4), the section does not decide notice.
def noticeOutcome (c : Case) : NoticeResult :=
  if !(c.takenFromFiduciary && c.takerKnowsFiduciaryStatus && c.representedPersonClaims) then
    NoticeResult.rulesDoNotApply
  else
    match c.kind with
    | InstrumentKind.payableToRepresentedOrFiduciary =>
        if anyListedCircumstance c then NoticeResult.hasNotice else NoticeResult.notDetermined
    | InstrumentKind.payableToFiduciaryPersonally =>
        if c.takerKnowsBreach then NoticeResult.hasNotice else NoticeResult.noNotice
    | InstrumentKind.payableToTaker =>
        if anyListedCircumstance c then NoticeResult.hasNotice else NoticeResult.notDetermined
    | InstrumentKind.otherKind => NoticeResult.notDetermined

def applies : Case :=
  { takenFromFiduciary := true, takerKnowsFiduciaryStatus := true, representedPersonClaims := true }

#guard noticeOutcome ({} : Case) = NoticeResult.rulesDoNotApply
#guard noticeOutcome { applies with takenFromFiduciary := false } = NoticeResult.rulesDoNotApply
#guard noticeOutcome { applies with takerKnowsFiduciaryStatus := false } = NoticeResult.rulesDoNotApply
#guard noticeOutcome { applies with representedPersonClaims := false } = NoticeResult.rulesDoNotApply
#guard noticeOutcome { applies with kind := .payableToRepresentedOrFiduciary, takenForPersonalDebt := true } = NoticeResult.hasNotice
#guard noticeOutcome { applies with kind := .payableToRepresentedOrFiduciary, takenForPersonalBenefit := true } = NoticeResult.hasNotice
#guard noticeOutcome { applies with kind := .payableToRepresentedOrFiduciary, depositedToOtherAccount := true } = NoticeResult.hasNotice
#guard noticeOutcome { applies with kind := .payableToRepresentedOrFiduciary } = NoticeResult.notDetermined
#guard noticeOutcome { applies with kind := .payableToFiduciaryPersonally } = NoticeResult.noNotice
#guard noticeOutcome { applies with kind := .payableToFiduciaryPersonally, takenForPersonalDebt := true } = NoticeResult.noNotice
#guard noticeOutcome { applies with kind := .payableToFiduciaryPersonally, takerKnowsBreach := true } = NoticeResult.hasNotice
#guard noticeOutcome { applies with kind := .payableToTaker, takenForPersonalDebt := true } = NoticeResult.hasNotice
#guard noticeOutcome { applies with kind := .payableToTaker } = NoticeResult.notDetermined
#guard noticeOutcome { applies with kind := .otherKind, takenForPersonalDebt := true } = NoticeResult.notDetermined

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- payable to represented, personal debt (P03 P05): (2)(A)
#guard (noticeOutcome {takenFromFiduciary := true, takerKnowsFiduciaryStatus := true, representedPersonClaims := true, kind := InstrumentKind.payableToRepresentedOrFiduciary, takenForPersonalDebt := true} == NoticeResult.hasNotice)

-- payable to represented, personal benefit (P03 P05): (2)(B)
#guard (noticeOutcome {takenFromFiduciary := true, takerKnowsFiduciaryStatus := true, representedPersonClaims := true, kind := InstrumentKind.payableToRepresentedOrFiduciary, takenForPersonalBenefit := true} == NoticeResult.hasNotice)

-- payable to represented, other account (P03 P05): (2)(C)
#guard (noticeOutcome {takenFromFiduciary := true, takerKnowsFiduciaryStatus := true, representedPersonClaims := true, kind := InstrumentKind.payableToRepresentedOrFiduciary, depositedToOtherAccount := true} == NoticeResult.hasNotice)

-- payable to represented, none of A-C (P03 P05): paragraph (2) only states when notice exists
#guard (noticeOutcome {takenFromFiduciary := true, takerKnowsFiduciaryStatus := true, representedPersonClaims := true, kind := InstrumentKind.payableToRepresentedOrFiduciary} == NoticeResult.notDetermined)

-- not taken from fiduciary (P03): condition (i) fails
#guard (noticeOutcome {takenFromFiduciary := false, takerKnowsFiduciaryStatus := true, representedPersonClaims := true, kind := InstrumentKind.payableToRepresentedOrFiduciary, takenForPersonalDebt := true} == NoticeResult.rulesDoNotApply)

-- taker unaware of fiduciary status (P03): condition (ii) fails
#guard (noticeOutcome {takenFromFiduciary := true, takerKnowsFiduciaryStatus := false, representedPersonClaims := true, kind := InstrumentKind.payableToTaker, depositedToOtherAccount := true} == NoticeResult.rulesDoNotApply)

-- no claim by represented person (P03): condition (iii) fails
#guard (noticeOutcome {takenFromFiduciary := true, takerKnowsFiduciaryStatus := true, representedPersonClaims := false, kind := InstrumentKind.payableToFiduciaryPersonally} == NoticeResult.rulesDoNotApply)

-- payable to fiduciary personally, no knowledge (P03 P06): (3): no notice unless taker knows of breach
#guard (noticeOutcome {takenFromFiduciary := true, takerKnowsFiduciaryStatus := true, representedPersonClaims := true, kind := InstrumentKind.payableToFiduciaryPersonally} == NoticeResult.noNotice)

-- payable to fiduciary personally, A-C facts but no knowledge (P03 P06): (3) has no A-C triggers; only knowledge matters
#guard (noticeOutcome {takenFromFiduciary := true, takerKnowsFiduciaryStatus := true, representedPersonClaims := true, kind := InstrumentKind.payableToFiduciaryPersonally, takenForPersonalDebt := true, takenForPersonalBenefit := true, depositedToOtherAccount := true} == NoticeResult.noNotice)

-- payable to taker, personal debt (P03 P07): (4)(A)
#guard (noticeOutcome {takenFromFiduciary := true, takerKnowsFiduciaryStatus := true, representedPersonClaims := true, kind := InstrumentKind.payableToTaker, takenForPersonalDebt := true} == NoticeResult.hasNotice)

-- payable to taker, personal benefit (P03 P07): (4)(B)
#guard (noticeOutcome {takenFromFiduciary := true, takerKnowsFiduciaryStatus := true, representedPersonClaims := true, kind := InstrumentKind.payableToTaker, takenForPersonalBenefit := true} == NoticeResult.hasNotice)

-- payable to taker, other account (P03 P07): (4)(C)
#guard (noticeOutcome {takenFromFiduciary := true, takerKnowsFiduciaryStatus := true, representedPersonClaims := true, kind := InstrumentKind.payableToTaker, depositedToOtherAccount := true} == NoticeResult.hasNotice)

-- payable to taker, none of A-C (P03 P07): paragraph (4) only states when notice exists
#guard (noticeOutcome {takenFromFiduciary := true, takerKnowsFiduciaryStatus := true, representedPersonClaims := true, kind := InstrumentKind.payableToTaker} == NoticeResult.notDetermined)

-- other kind with personal debt (P03): paragraphs (2)-(4) cover only their instrument kinds
#guard (noticeOutcome {takenFromFiduciary := true, takerKnowsFiduciaryStatus := true, representedPersonClaims := true, kind := InstrumentKind.otherKind, takenForPersonalDebt := true} == NoticeResult.notDetermined)

-- all conditions false (P03): none of (i)-(iii)
#guard (noticeOutcome {} == NoticeResult.rulesDoNotApply)

end CaliforniaLaw.COM.S3307
