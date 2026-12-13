/-!
# Commercial Code § 3419

Status: **passed**

## The law

Stats. 1992, Ch. 914, Sec. 6 (SB 833, 1991-92 session). In force from 1993-01-01.

**P01** (a) If an instrument is issued for value given for the benefit of a party to the instrument (“accommodated party”) and another party to the instrument (“accommodation party”) signs the instrument for the purpose of incurring liability on the instrument without being a direct beneficiary of the value given for the instrument, the instrument is signed by the accommodation party “for accommodation.”

**P02** (b) An accommodation party may sign the instrument as maker, drawer, acceptor, or
indorser and, subject to subdivision (d), is obliged to pay the instrument in the capacity in which the accommodation party signs.

**P03** The obligation of an accommodation party may be enforced notwithstanding any statute of frauds and whether or not the accommodation party receives consideration for the accommodation.

**P04** (c) A person signing an instrument is presumed to be an accommodation party and there is notice that the instrument is signed for accommodation if the signature is an anomalous indorsement or is accompanied by words indicating that the signer is acting as surety or guarantor with respect to the obligation of another party to the instrument.

**P05** Except as provided in Section 3605, the obligation of an accommodation party to pay the instrument is not affected by the fact that the person enforcing the obligation had notice when the instrument was taken by that person that the accommodation party signed the instrument for accommodation.

**P06** (d) If the signature of a party to an instrument is accompanied by words indicating unambiguously that the party is guaranteeing collection rather than payment of the obligation of another party to the instrument, the signer is obliged to pay the amount due on the instrument to a person entitled to enforce the instrument only if (1) execution of judgment against the other party has been returned unsatisfied, (2) the other party is insolvent or in an insolvency proceeding, (3) the other party cannot be served with process, or (4) it is otherwise apparent that payment cannot be obtained from the other party.

**P07** (e) An accommodation party who pays the instrument is entitled to reimbursement from the accommodated party and is entitled to enforce the instrument against the accommodated party.

**P08** An accommodated party who pays the instrument has no right of recourse against, and is not entitled
to contribution from, an accommodation party.
-/

/-!
## Choices made where the text is open

- The (c) presumption is not used by the obligation or reimbursement rules; those rely on the (a) test only. Should a presumed accommodation party be treated as obliged unless the presumption is rebutted?
- P05 refers to Section 3605 (discharge) which is not in this section; the exception is not modelled.
- For a collection-only guarantee I require that the enforcer is entitled to enforce AND at least one of the four conditions; for an ordinary accommodation party I do not require enforcerEntitledToEnforce. Confirm.
- Subdivision (d) says "a party" who guarantees collection, not only an accommodation party; I applied it only to signers who signed for accommodation, as the header describes.
- "Capacity" is not used: P02 says the obligation is in the capacity signed, but the signature fixes no numeric output.
- Header: no field says whether the accommodated party is another party to the instrument or whether the payer's payment was of the instrument; assumed implied.
- Accommodation party who did not guarantee collection, but the enforcer is not entitled to enforce the instrument: P02 says the party is obliged to pay "the instrument" without naming the enforcer, so whether `accommodationPartyObligedToPay` should give 1 or 0 is not settled by the words.
-/

/-!
## Points a checker marked as unclear or missing

- P06 applies to any 'party' whose signature carries collection-guarantee words, not only accommodation parties. The code applies it only to signers who are accommodation parties under (a). Its doc states this limit.
- enforcerEntitledToEnforce is required only on the collection-guarantee branch, matching P06's wording. P02 has no such words, so the ordinary branch ignores it.
- The P05 exception for Section 3605 and the effect of the enforcer's notice are not modeled.
-/

namespace CaliforniaLaw.COM.S3419

/-- The capacity in which a party signed (P02). -/
inductive Capacity where
  /-- Signed as maker. -/
  | maker
  /-- Signed as drawer. -/
  | drawer
  /-- Signed as acceptor. -/
  | acceptor
  /-- Signed as indorser. -/
  | indorser
  deriving DecidableEq, Repr

/-- Who paid the instrument (P07, P08). -/
inductive Payer where
  /-- The accommodation party paid. -/
  | accommodationParty
  /-- The accommodated party paid. -/
  | accommodatedParty
  /-- Nobody has paid. -/
  | nobody
  deriving DecidableEq, Repr

/-- Facts about a signer of an instrument (P01-P08). -/
structure Case where
  /-- The instrument was issued for value given for the benefit of another party (the accommodated party) (P01). -/
  issuedForValueForBenefitOfAnotherParty : Bool := false
  /-- The signer signed for the purpose of incurring liability on the instrument (P01). -/
  signedToIncurLiability : Bool := false
  /-- The signer is a direct beneficiary of the value given for the instrument (P01). -/
  signerIsDirectBeneficiary : Bool := false
  /-- The capacity in which the signer signed (P02). -/
  capacity : Capacity := Capacity.maker
  /-- The signature is an anomalous indorsement (P04). -/
  anomalousIndorsement : Bool := false
  /-- The signature is accompanied by words indicating the signer acts as surety or guarantor for another party (P04). -/
  wordsSuretyOrGuarantor : Bool := false
  /-- The signature is accompanied by words indicating unambiguously that the signer guarantees collection rather than payment (P06). -/
  guaranteesCollectionUnambiguously : Bool := false
  /-- Execution of judgment against the other party has been returned unsatisfied (P06(1)). -/
  judgmentReturnedUnsatisfied : Bool := false
  /-- The other party is insolvent or in an insolvency proceeding (P06(2)). -/
  otherPartyInsolvent : Bool := false
  /-- The other party cannot be served with process (P06(3)). -/
  otherPartyCannotBeServed : Bool := false
  /-- It is otherwise apparent that payment cannot be obtained from the other party (P06(4)). -/
  paymentApparentlyUnobtainable : Bool := false
  /-- The person seeking payment is entitled to enforce the instrument (P06). -/
  enforcerEntitledToEnforce : Bool := false
  /-- Who paid the instrument (P07, P08). -/
  payer : Payer := Payer.nobody
  deriving DecidableEq, Repr

/- (a) "If an instrument is issued for value given for the benefit of a party to the instrument
("accommodated party") and another party to the instrument ("accommodation party") signs the instrument
for the purpose of incurring liability on the instrument without being a direct beneficiary of the value
given for the instrument, the instrument is signed by the accommodation party "for accommodation."" -/
/-- Whether the signer signed "for accommodation" under (a): 1 = yes (an accommodation party), 0 = no. Does NOT use the presumption in (c). -/
def signedForAccommodation (c : Case) : Nat :=
  if c.issuedForValueForBenefitOfAnotherParty && c.signedToIncurLiability && !c.signerIsDirectBeneficiary then 1 else 0

/- (c) "A person signing an instrument is presumed to be an accommodation party and there is notice that
the instrument is signed for accommodation if the signature is an anomalous indorsement or is accompanied
by words indicating that the signer is acting as surety or guarantor with respect to the obligation of
another party to the instrument." ("or": either one suffices.) -/
/-- Whether (c) presumes the signer to be an accommodation party with notice of it: 1 = presumed, 0 = no presumption. Does NOT decide whether the presumption is rebutted. -/
def accommodationPresumed (c : Case) : Nat :=
  if c.anomalousIndorsement || c.wordsSuretyOrGuarantor then 1 else 0

/- (b) "An accommodation party may sign the instrument as maker, drawer, acceptor, or indorser and,
subject to subdivision (d), is obliged to pay the instrument in the capacity in which the accommodation
party signs. The obligation ... may be enforced notwithstanding any statute of frauds and whether or not
the accommodation party receives consideration for the accommodation."
(d) "If the signature ... is accompanied by words indicating unambiguously that the party is guaranteeing
collection rather than payment ..., the signer is obliged to pay the amount due on the instrument to a
person entitled to enforce the instrument only if (1) execution of judgment against the other party has
been returned unsatisfied, (2) the other party is insolvent or in an insolvency proceeding, (3) the other
party cannot be served with process, or (4) it is otherwise apparent that payment cannot be obtained."
Reading: the four conditions are alternatives ("or"); the enforcer must be entitled to enforce. For an
ordinary (payment) accommodation party the obligation is 1 without further conditions. -/
/-- Whether a signer who signed for accommodation (by (a)) is now obliged to pay the instrument to the enforcer: 1 = obliged, 0 = not (not an accommodation party, or collection-only guarantee with none of the four conditions). Receiving consideration or statute of frauds does not matter. Does NOT cover other signers or amount. -/
def accommodationPartyObligedToPay (c : Case) : Nat :=
  if signedForAccommodation c == 1 then
    if c.guaranteesCollectionUnambiguously then
      if c.enforcerEntitledToEnforce &&
          (c.judgmentReturnedUnsatisfied || c.otherPartyInsolvent ||
           c.otherPartyCannotBeServed || c.paymentApparentlyUnobtainable) then 1 else 0
    else 1
  else 0

/- (e) "An accommodation party who pays the instrument is entitled to reimbursement from the accommodated
party and is entitled to enforce the instrument against the accommodated party. An accommodated party who
pays the instrument has no right of recourse against, and is not entitled to contribution from, an
accommodation party." -/
/-- Whether the party who paid is entitled to reimbursement from the other party and to enforce the instrument against them: 1 = yes (accommodation party paid, signed for accommodation), 0 = no (accommodated party paid has no recourse or contribution; or no payment). -/
def payerEntitledToReimbursement (c : Case) : Nat :=
  if c.payer == Payer.accommodationParty && signedForAccommodation c == 1 then 1 else 0

#guard signedForAccommodation { issuedForValueForBenefitOfAnotherParty := true, signedToIncurLiability := true } == 1
#guard signedForAccommodation { issuedForValueForBenefitOfAnotherParty := true, signedToIncurLiability := true, signerIsDirectBeneficiary := true } == 0
#guard signedForAccommodation { signedToIncurLiability := true } == 0
#guard accommodationPresumed { anomalousIndorsement := true } == 1
#guard accommodationPresumed { wordsSuretyOrGuarantor := true } == 1
#guard accommodationPresumed {} == 0
#guard accommodationPartyObligedToPay { issuedForValueForBenefitOfAnotherParty := true, signedToIncurLiability := true } == 1
#guard accommodationPartyObligedToPay { issuedForValueForBenefitOfAnotherParty := true, signedToIncurLiability := true, guaranteesCollectionUnambiguously := true, enforcerEntitledToEnforce := true } == 0
#guard accommodationPartyObligedToPay { issuedForValueForBenefitOfAnotherParty := true, signedToIncurLiability := true, guaranteesCollectionUnambiguously := true, enforcerEntitledToEnforce := true, otherPartyInsolvent := true } == 1
#guard accommodationPartyObligedToPay { signedToIncurLiability := true, guaranteesCollectionUnambiguously := true, enforcerEntitledToEnforce := true, otherPartyInsolvent := true } == 0
#guard payerEntitledToReimbursement { issuedForValueForBenefitOfAnotherParty := true, signedToIncurLiability := true, payer := Payer.accommodationParty } == 1
#guard payerEntitledToReimbursement { issuedForValueForBenefitOfAnotherParty := true, signedToIncurLiability := true, payer := Payer.accommodatedParty } == 0
#guard payerEntitledToReimbursement { issuedForValueForBenefitOfAnotherParty := true, signedToIncurLiability := true } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- classic accommodation (P01): value for another, signed to incur liability, not a direct beneficiary
#guard (signedForAccommodation { issuedForValueForBenefitOfAnotherParty := true, signedToIncurLiability := true } == 1)

-- signer is direct beneficiary (P01): must be without being a direct beneficiary
#guard (signedForAccommodation { issuedForValueForBenefitOfAnotherParty := true, signedToIncurLiability := true, signerIsDirectBeneficiary := true } == 0)

-- not issued for another's benefit (P01): no accommodated party
#guard (signedForAccommodation { signedToIncurLiability := true } == 0)

-- not signed to incur liability (P01): purpose must be to incur liability
#guard (signedForAccommodation { issuedForValueForBenefitOfAnotherParty := true } == 0)

-- anomalous indorsement alone does not satisfy (a) (P01 P04): function does not use the (c) presumption
#guard (signedForAccommodation { anomalousIndorsement := true } == 0)

-- anomalous indorsement presumed (P04): anomalous indorsement triggers presumption
#guard (accommodationPresumed { anomalousIndorsement := true } == 1)

-- surety words presumed (P04): surety/guarantor words trigger presumption
#guard (accommodationPresumed { wordsSuretyOrGuarantor := true } == 1)

-- no presumption (P04): neither trigger present
#guard (accommodationPresumed { issuedForValueForBenefitOfAnotherParty := true, signedToIncurLiability := true } == 0)

-- both presumption triggers (P04): either suffices
#guard (accommodationPresumed { anomalousIndorsement := true, wordsSuretyOrGuarantor := true } == 1)

-- accommodation maker obliged (P02): obliged in capacity signed
#guard (accommodationPartyObligedToPay { issuedForValueForBenefitOfAnotherParty := true, signedToIncurLiability := true, enforcerEntitledToEnforce := true } == 1)

-- accommodation indorser obliged (P02): may sign as indorser and is obliged
#guard (accommodationPartyObligedToPay { issuedForValueForBenefitOfAnotherParty := true, signedToIncurLiability := true, capacity := Capacity.indorser, enforcerEntitledToEnforce := true } == 1)

-- collection guarantee, no condition (P06): collection guarantor obliged only if one of four conditions
#guard (accommodationPartyObligedToPay { issuedForValueForBenefitOfAnotherParty := true, signedToIncurLiability := true, guaranteesCollectionUnambiguously := true, enforcerEntitledToEnforce := true } == 0)

-- collection guarantee, judgment unsatisfied (P06): condition (1)
#guard (accommodationPartyObligedToPay { issuedForValueForBenefitOfAnotherParty := true, signedToIncurLiability := true, guaranteesCollectionUnambiguously := true, judgmentReturnedUnsatisfied := true, enforcerEntitledToEnforce := true } == 1)

-- collection guarantee, insolvent (P06): condition (2)
#guard (accommodationPartyObligedToPay { issuedForValueForBenefitOfAnotherParty := true, signedToIncurLiability := true, guaranteesCollectionUnambiguously := true, otherPartyInsolvent := true, enforcerEntitledToEnforce := true } == 1)

-- collection guarantee, cannot serve (P06): condition (3)
#guard (accommodationPartyObligedToPay { issuedForValueForBenefitOfAnotherParty := true, signedToIncurLiability := true, guaranteesCollectionUnambiguously := true, otherPartyCannotBeServed := true, enforcerEntitledToEnforce := true } == 1)

-- collection guarantee, otherwise apparent (P06): condition (4)
#guard (accommodationPartyObligedToPay { issuedForValueForBenefitOfAnotherParty := true, signedToIncurLiability := true, guaranteesCollectionUnambiguously := true, paymentApparentlyUnobtainable := true, enforcerEntitledToEnforce := true } == 1)

-- direct beneficiary not obliged under this function (P01 P02): not an accommodation party
#guard (accommodationPartyObligedToPay { issuedForValueForBenefitOfAnotherParty := true, signedToIncurLiability := true, signerIsDirectBeneficiary := true, enforcerEntitledToEnforce := true } == 0)

-- accommodation party paid (P07): entitled to reimbursement from accommodated party
#guard (payerEntitledToReimbursement { issuedForValueForBenefitOfAnotherParty := true, signedToIncurLiability := true, payer := Payer.accommodationParty } == 1)

-- accommodated party paid (P08): no recourse or contribution
#guard (payerEntitledToReimbursement { issuedForValueForBenefitOfAnotherParty := true, signedToIncurLiability := true, payer := Payer.accommodatedParty } == 0)

-- nobody paid (P07 P08): no payment
#guard (payerEntitledToReimbursement { issuedForValueForBenefitOfAnotherParty := true, signedToIncurLiability := true, payer := Payer.nobody } == 0)

-- non-accommodation signer paid (P01 P07): signer did not sign for accommodation
#guard (payerEntitledToReimbursement { issuedForValueForBenefitOfAnotherParty := true, signedToIncurLiability := true, signerIsDirectBeneficiary := true, payer := Payer.accommodationParty } == 0)

end CaliforniaLaw.COM.S3419
