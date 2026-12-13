/-!
# Civil Code § 1633.5

Status: **passed**

## The law

Stats. 1999, Ch. 428, Sec. 1 (SB 820, 1999-00 session). In force from 2000-01-01.

**P01** (a) This title does not require a record or signature to be created, generated, sent, communicated, received, stored, or otherwise processed or used by electronic means or in electronic form.

**P02** (b) This title applies only to a transaction between parties each of which has agreed to conduct the transaction by electronic means.

**P03** Whether the parties agree to conduct a transaction by electronic means is determined from the context and surrounding circumstances, including the parties’
conduct.

**P04** Except for a separate and optional agreement the primary purpose of which is to authorize a transaction to be conducted by electronic means, an agreement to conduct a transaction by electronic means may not be contained in a standard form contract that is not an electronic record.

**P05** An agreement in such a standard form contract may not be conditioned upon an agreement to conduct transactions by electronic means.

**P06** An agreement to conduct a transaction by electronic means may not be inferred solely from the fact that a party has used electronic means to pay an account or register a purchase or warranty.

**P07** This subdivision may not be varied by agreement.

**P08** (c) A party that agrees to conduct a transaction by electronic means may refuse to conduct other transactions by electronic means.

**P09** If a seller sells goods or services by both electronic and nonelectronic means and a buyer purchases the goods or services by conducting the transaction by
electronic means, the buyer may refuse to conduct further transactions regarding the goods or services by electronic means.

**P10** This subdivision may not be varied by agreement.

**P11** (d) Except as otherwise provided in this title, the effect of any of its provisions may be varied by agreement.

**P12** The presence in certain provisions of this title of the words “unless otherwise agreed,” or words of similar import, does not imply that the effect of other provisions may not be varied by agreement.
-/

/-!
## Choices made where the text is open

- P05 "such a standard form contract" is read as a standard form contract that is not an electronic record (as in P04); a conditioned agreement there defeats the finding of agreement. Is that the intended reach?
- P07 "This subdivision" follows the P06 sentence; I read it as covering all of subdivision (b), not only the last sentence. Header wording says "(b) last part"; please confirm.
- P08 and P09 overlap: the buyer in P09 is assumed to have agreed. I give 1 if either limb holds. Does P09 add anything when P08 already applies, and does P09 require that the seller offers both means?
- Whether a party who agreed to an electronic transaction may refuse only transactions other than that one (P08) is not modelled; the output does not distinguish the current transaction from other ones.
- P01 and P11-P12 (no duty to use electronic means; variation by agreement generally allowed) are not modelled; no header fact exists for them.
- agreementConditionedInStandardForm: P05 forbids conditioning a standard-form agreement on electronic dealing, but does not say whether that defeats the finding that the parties agreed to electronic means, so the effect on titleAppliesToTransaction is not forced.
-/

/-!
## Points a checker marked as unclear or missing

- P05 prohibits conditioning the paper standard form agreement on e-consent; it does not say this invalidates the e-agreement. The code treats it as defeating the (b) agreement. That is a fair reading for paper forms.
- mayRefuseFurtherElectronic does not track who is refusing; P09's right belongs to the buyer. With one flag per limb this is acceptable.
- P05 (an agreement in a paper standard form contract may not be conditioned on agreeing to electronic transactions) is not used in titleAppliesToTransaction. P05 limits the conditioning of the other agreement. It does not clearly say that a transaction agreed electronically falls outside the title, so leaving the flag unused is a fair reading.
- P06 is modeled as 'the only basis' for agreement. If payment or registration plus other facts show agreement, the model treats the agreement as valid through eachPartyAgreedFromContext. That matches 'solely'.
- P07/P10 make (b) and (c) non-variable. The code never reads triedToVaryByAgreementSubdivBorC, so any variation has no effect. That is consistent with those pieces.
- P11/P12 (other provisions of the title may be varied by agreement) concern other sections of the title that the facts do not describe.
-/

namespace CaliforniaLaw.CIV.S1633_5

/-- Facts about one transaction and one party's refusal (P01-P12). -/
structure Case where
  /-- True if the context and surrounding circumstances, including conduct, show that each party agreed to conduct this transaction electronically (P02, P03). -/
  eachPartyAgreedFromContext : Bool := false
  /-- True if the only basis for finding agreement is that a party used electronic means to pay an account or register a purchase or warranty (P06). -/
  agreementOnlyFromPaymentOrRegistration : Bool := false
  /-- True if the claimed agreement is in a standard form contract that is not an electronic record (P04). -/
  agreementInPaperStandardForm : Bool := false
  /-- True if that agreement is a separate and optional agreement whose primary purpose is to authorize electronic transactions (P04). -/
  separateOptionalAgreement : Bool := false
  /-- True if the claimed agreement is in a standard form contract and is conditioned upon agreeing to electronic transactions (P05). -/
  agreementConditionedInStandardForm : Bool := false
  /-- True if the parties tried to vary by agreement the rules of subdivision (b) last part or (c) (P07, P10). -/
  triedToVaryByAgreementSubdivBorC : Bool := false
  /-- True if the party asking to refuse has already agreed to conduct an electronic transaction (P08). -/
  partyAgreedToElectronicTransaction : Bool := false
  /-- True if the seller sells goods or services by both electronic and nonelectronic means and the buyer bought electronically (P09). -/
  sellerBothMeansBuyerBoughtElectronically : Bool := false
  deriving DecidableEq, Repr

/-- 1 if the title applies to the transaction, i.e. each party is found to have agreed to conduct it electronically under (b), else 0. Does not cover whether the record itself is valid. -/
/- (b) "This title applies only to a transaction between parties each of which has agreed to conduct the transaction by electronic means."
   "Whether the parties agree ... is determined from the context and surrounding circumstances, including the parties' conduct."
   "Except for a separate and optional agreement the primary purpose of which is to authorize a transaction to be conducted by electronic means, an agreement to conduct a transaction by electronic means may not be contained in a standard form contract that is not an electronic record."
   "An agreement to conduct a transaction by electronic means may not be inferred solely from the fact that a party has used electronic means to pay an account or register a purchase or warranty."
   "This subdivision may not be varied by agreement." (so triedToVaryByAgreementSubdivBorC is deliberately ignored)
   "An agreement in such a standard form contract may not be conditioned upon an agreement..." : "such" points back to a standard form
   contract that is not an electronic record. Plainest reading: it does not by itself wipe out an agreement, so the
   conditioned flag is not used (see the open points above). -/
def titleAppliesToTransaction (c : Case) : Nat :=
  if c.eachPartyAgreedFromContext
      && !c.agreementOnlyFromPaymentOrRegistration
      && !(c.agreementInPaperStandardForm && !c.separateOptionalAgreement)
  then 1 else 0

/-- 1 if the party may refuse to conduct further or other transactions electronically under (c), else 0. -/
/- (c) "A party that agrees to conduct a transaction by electronic means may refuse to conduct other transactions by electronic means."
   "If a seller sells goods or services by both electronic and nonelectronic means and a buyer purchases ... by conducting the
   transaction by electronic means, the buyer may refuse to conduct further transactions ... by electronic means."
   "This subdivision may not be varied by agreement." (attempt to vary is ignored) Either branch suffices. -/
def mayRefuseFurtherElectronic (c : Case) : Nat :=
  if c.partyAgreedToElectronicTransaction || c.sellerBothMeansBuyerBoughtElectronically then 1 else 0

#guard titleAppliesToTransaction {} == 0
#guard titleAppliesToTransaction { eachPartyAgreedFromContext := true } == 1
#guard titleAppliesToTransaction { eachPartyAgreedFromContext := true, agreementOnlyFromPaymentOrRegistration := true } == 0
#guard titleAppliesToTransaction { eachPartyAgreedFromContext := true, agreementInPaperStandardForm := true } == 0
#guard titleAppliesToTransaction { eachPartyAgreedFromContext := true, agreementInPaperStandardForm := true, separateOptionalAgreement := true } == 1
#guard titleAppliesToTransaction { eachPartyAgreedFromContext := true, agreementInPaperStandardForm := false, agreementConditionedInStandardForm := true } == 1
#guard titleAppliesToTransaction { agreementInPaperStandardForm := true, separateOptionalAgreement := true } == 0
#guard titleAppliesToTransaction { eachPartyAgreedFromContext := true, triedToVaryByAgreementSubdivBorC := true } == 1
#guard mayRefuseFurtherElectronic {} == 0
#guard mayRefuseFurtherElectronic { partyAgreedToElectronicTransaction := true } == 1
#guard mayRefuseFurtherElectronic { sellerBothMeansBuyerBoughtElectronically := true } == 1
#guard mayRefuseFurtherElectronic { partyAgreedToElectronicTransaction := true, triedToVaryByAgreementSubdivBorC := true } == 1

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- agreement shown by context (P02 P03): each party agreed, determined from context
#guard (titleAppliesToTransaction ({eachPartyAgreedFromContext := true} : Case) == 1)

-- no agreement (P02): title applies only where each party agreed
#guard (titleAppliesToTransaction ({} : Case) == 0)

-- only electronic payment (P06): agreement may not be inferred solely from electronic payment/registration
#guard (titleAppliesToTransaction ({eachPartyAgreedFromContext := true, agreementOnlyFromPaymentOrRegistration := true} : Case) == 0)

-- paper standard form, not separate (P04): agreement may not be in a non-electronic standard form contract
#guard (titleAppliesToTransaction ({eachPartyAgreedFromContext := true, agreementInPaperStandardForm := true, separateOptionalAgreement := false} : Case) == 0)

-- paper standard form, separate optional (P04): exception for separate and optional agreement
#guard (titleAppliesToTransaction ({eachPartyAgreedFromContext := true, agreementInPaperStandardForm := true, separateOptionalAgreement := true} : Case) == 1)

-- separate optional but no agreement (P02 P04): still need each party's agreement
#guard (titleAppliesToTransaction ({agreementInPaperStandardForm := true, separateOptionalAgreement := true} : Case) == 0)

-- vary attempt with payment-only basis (P06 P07): subdivision (b) may not be varied by agreement
#guard (titleAppliesToTransaction ({eachPartyAgreedFromContext := true, agreementOnlyFromPaymentOrRegistration := true, triedToVaryByAgreementSubdivBorC := true} : Case) == 0)

-- vary attempt with paper form (P04 P07): subdivision (b) may not be varied
#guard (titleAppliesToTransaction ({eachPartyAgreedFromContext := true, agreementInPaperStandardForm := true, triedToVaryByAgreementSubdivBorC := true} : Case) == 0)

-- vary attempt but genuine agreement (P02 P07): ineffective variation does not undo a valid agreement
#guard (titleAppliesToTransaction ({eachPartyAgreedFromContext := true, triedToVaryByAgreementSubdivBorC := true} : Case) == 1)

-- may refuse after agreeing (P08): party that agrees may refuse other transactions
#guard (mayRefuseFurtherElectronic ({partyAgreedToElectronicTransaction := true} : Case) == 1)

-- buyer from dual-channel seller (P09): buyer may refuse further electronic transactions
#guard (mayRefuseFurtherElectronic ({sellerBothMeansBuyerBoughtElectronically := true} : Case) == 1)

-- both grounds (P08 P09): either ground suffices
#guard (mayRefuseFurtherElectronic ({partyAgreedToElectronicTransaction := true, sellerBothMeansBuyerBoughtElectronically := true} : Case) == 1)

-- refusal right cannot be waived (P08 P10): subdivision (c) may not be varied by agreement
#guard (mayRefuseFurtherElectronic ({partyAgreedToElectronicTransaction := true, triedToVaryByAgreementSubdivBorC := true} : Case) == 1)

-- buyer refusal cannot be waived (P09 P10): subdivision (c) may not be varied
#guard (mayRefuseFurtherElectronic ({sellerBothMeansBuyerBoughtElectronically := true, triedToVaryByAgreementSubdivBorC := true} : Case) == 1)

-- no ground to refuse (P08 P09): neither ground of (c) present
#guard (mayRefuseFurtherElectronic ({} : Case) == 0)

-- audit 1 case 0 (whole section): The other side would say any standard form conditioned on e-agreement defeats the agreement. But 'such' points back to a standard form contract 'that is not an electronic record', and here the agreement is not in a paper standard form, so P05 does not reach it. P05 also does not say a breach wipes out the agreement. Each party agreed from context (P02, P03), so the title applies.
#guard (titleAppliesToTransaction { eachPartyAgreedFromContext := true, agreementInPaperStandardForm := false, agreementConditionedInStandardForm := true } == 1)

end CaliforniaLaw.CIV.S1633_5
