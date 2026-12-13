/-!
# Code of Civil Procedure § 488.455

Status: **passed**

## The law

Stats. 2012, Ch. 484, Sec. 2 (AB 2364, 2011-12 session). In force from 2013-01-01.

**P01** (a) Subject to Sections 488.465 and 684.115, to attach a deposit account, the levying officer shall personally serve a copy of the writ of attachment and a notice of attachment on the financial institution with which the deposit account is maintained.

**P02** (b) The attachment lien that arises upon service of a writ of attachment and notice of
attachment reaches only amounts in a deposit account at the time of service on the financial institution, including the amount of any deposit not yet finally collected, unless the deposit is returned unpaid to the financial institution.

**P03** (c) The levying officer shall serve a copy of the writ of attachment and a notice of attachment on any third person in whose name any deposit account described therein stands.

**P04** That service shall be made personally or by mail as follows:

**P05** (1) At the time of levy or promptly thereafter, if the party seeking the levy informs the levying officer of that person and his, her, or its residence or business address.

**P06** (2) Promptly following the levying officer’s receipt of a garnishee’s memorandum if service was not accomplished pursuant to paragraph (1), if the garnishee’s memorandum identifies
that person and his, her, or its residence or business address.

**P07** (d) The financial institution shall not honor a withdrawal request or a check or other order for the payment of money from the deposit account if presentation of that withdrawal request or item to the financial institution occurs during the time the attachment lien is in effect unless, following that withdrawal or payment, sufficient funds are available to cover the levy.

**P08** For these purposes, a withdrawal from the deposit account to cover the financial institution’s standard fee or charge for processing the levy shall not be considered a payment of money from the account in violation of this subdivision.

**P09** (e) During the time the attachment lien is in effect, the financial institution is not liable to any person for any of the following:

**P10** (1) Performance of
the duties of a garnishee under the levy.

**P11** (2) Nonpayment of a check or other order for the payment or transfer of money drawn or presented against the deposit account if the nonpayment is pursuant to the requirements of subdivision (d).

**P12** (3) Refusal to pay a withdrawal from the deposit account if the refusal is pursuant to the requirements of subdivision (d).

**P13** (f) For the purposes of this section, none of the following is a third person in whose name the deposit account stands:

**P14** (1) A person who is only a person named as the beneficiary of a Totten trust account.

**P15** (2) A person who is only a payee designated in a pay-on-death provision in an account pursuant to Section 18318.5 of the Financial
Code or Section 5140 of the Probate Code, or other similar provision.

**P16** (3) A person who is only acting in a representative or custodial capacity with respect to benefits paid or payable by the United States government.

**P17** Rather, accounts maintained by the representative or custodian shall be deemed to stand in that beneficiary’s name, and the amounts therein shall be covered by a levy against that beneficiary.

**P18** (g) For purposes of this section, final payment of a deposit shall be deemed to have occurred in accordance with Section 4215 or 11210 of the Commercial Code or with automated clearinghouse or Federal Reserve System rule, regulation, operating circular, or similar governing document, as applicable to the deposit.

**P19** If, for any reason, a deposit is returned by the financial institution upon which it is drawn, that deposit shall not be deemed finally collected for purposes of this
subdivision regardless of any later payment by the financial institution upon which the deposit is drawn.

**P20** (h) When a deposit account has been attached, as an alternative to paying the amount of the deposit account that is attached to the levying officer as required by Section 488.600, the financial institution may continue to hold the deposit account until the deposit account is levied upon after judgment in the action or is earlier released, the deposit account to be held in one of the following manners:

**P21** (1) If the entire deposit account is attached, the financial institution may hold the deposit account on the terms applicable before the attachment, subject to the requirements of subdivision (d).

**P22** (2) If less than the entire deposit account is attached:

**P23** (A) With the consent of the defendant, and any third person in whose name the deposit account stands, the financial institution may hold in the deposit account on the same terms an amount larger than the attached amount as necessary to avoid a penalty or a reduction of the rate of interest.

**P24** (B) If the defendant, and any third person in whose name the deposit account stands, do not consent as provided in subparagraph (A), the financial institution may hold the attached amount on the same terms affecting the deposit account before the attachment, subject to the requirements of subdivision (d).

**P25** (3) The financial institution may hold the attached deposit account in any other manner agreed upon by the plaintiff, the defendant, and any third person in whose name the deposit account stands.

**P26** (i) Subdivision (h)
does not prevent a financial institution that is holding an attached deposit account as provided in subdivision (h) from paying the attached amount to the levying officer before the time the financial institution otherwise is required to pay the amount under subdivision (h).
-/

/-!
## Choices made where the text is open

- P05 and P06 "promptly" / "promptly thereafter": no time limit is given; the rule only says service is required once the officer is told or the memorandum names the person, not by when.
- P05/P06: I read the two triggers as alternatives (either informing or the memorandum is enough). P06 applies only "if service was not accomplished pursuant to paragraph (1)"; the header has no fact for whether service already happened, so that condition is not modelled.
- P07: the lien-in-effect period and what "sufficient funds ... to cover the levy" means are taken from the header numbers; I treated funds equal to the levy amount as sufficient.
- P07: when no lien is in effect I return true (honoring is not barred by this subdivision); other law might still bar it.
- P08: the fee exception is read as allowing a fee-only withdrawal even if funds then fall below the levy amount.
- P02: the lien reaches balance minus returned-unpaid deposits; deposits made after service are not reached. A person should confirm that a returned deposit is subtracted in full even if the balance was otherwise lower (floor at zero used).
- P13 to P17: for the federal-benefits representative (P16/P17) the account is deemed to stand in the beneficiary's name and is covered by a levy against the beneficiary; the header has no fact for that, so it is not modelled.
- P01 "Subject to Sections 488.465 and 684.115": those sections are not in the source and may change the service requirement.
- P18: the rules for when final payment occurs (Commercial Code 4215, 11210, ACH or Federal Reserve rules) are not in the source; the header gives the returned-unpaid amount directly.
- Whether a federal-benefits representative account requires service on the beneficiary as a third person (P17 deems the account to stand in the beneficiary's name); the header gives no beneficiary field, so not tested beyond the representative itself.
-/

/-!
## Points a checker marked as unclear or missing

- mustServeThirdPerson returns false for a named holder when neither the levying party nor the garnishee's memorandum identified the person and address. P03 states the duty without a condition, but P04-P06 only prescribe when service is made under those triggers; tying the duty to the triggers is a fair reading.
- Timing of third-person service (at levy/promptly vs. after garnishee's memo, P05-P06) and manner (personal or mail) are not modeled.
- Financial institution immunity (P09-P12), the holding alternatives (P20-P25), early payment (P26), and personal service on the institution (P01) are not modeled.
- A deposit returned by the drawee and later paid stays 'not finally collected' (P19); the code's returnedUnpaidDepositsCents depends on the caller treating such deposits correctly.
-/

namespace CaliforniaLaw.CCP.S488_455

/-- Capacity in which a person is connected to a deposit account (P03, P13-P17). -/
inductive ThirdPersonKind where
  /-- No third person's name on the account besides the defendant. -/
  | none
  /-- A person in whose name the account stands (an ordinary third person) (P03). -/
  | namedHolder
  /-- A person who is only the beneficiary of a Totten trust account (P14). -/
  | tottenBeneficiaryOnly
  /-- A person who is only a payee under a pay-on-death provision or similar (P15). -/
  | payOnDeathPayeeOnly
  /-- A person only acting in a representative or custodial capacity for US government benefits (P16). -/
  | federalBenefitsRepresentativeOnly
  deriving DecidableEq, Repr

/-- Facts about an attachment of a deposit account. -/
structure Case where
  /-- Third person connected to the account (P03, P13-P17). -/
  thirdPerson : ThirdPersonKind := ThirdPersonKind.none
  /-- True if the party seeking the levy informed the levying officer of that person and a residence or business address (P05). -/
  partyInformedOfThirdPerson : Bool := false
  /-- True if the garnishee's memorandum identifies that person and a residence or business address (P06). -/
  garnisheeMemoIdentifiesThirdPerson : Bool := false
  /-- Total amount in the account at the moment of service on the financial institution, in cents, including deposits not yet finally collected (P02). -/
  balanceAtServiceCents : Nat := 0
  /-- Part of that balance, in cents, that consists of deposits not yet finally collected which are later returned unpaid to the institution (P02, P19). -/
  returnedUnpaidDepositsCents : Nat := 0
  /-- True if the attachment lien is in effect when a withdrawal request or item is presented (P07). -/
  lienInEffect : Bool := false
  /-- True if the withdrawal is only to cover the institution's standard fee or charge for processing the levy (P08). -/
  isLevyProcessingFee : Bool := false
  /-- Funds available in the account, in cents, after the withdrawal or payment (P07). -/
  fundsAfterWithdrawalCents : Nat := 0
  /-- Amount needed to cover the levy, in cents (P07). -/
  levyAmountCents : Nat := 0
  deriving DecidableEq, Repr

/-- Amount, in cents, that the attachment lien reaches: the balance at service (including not-yet-finally-collected deposits) minus deposits returned unpaid (P02). Does NOT cover later deposits. -/
/- "(b) The attachment lien that arises upon service of a writ of attachment and notice of attachment reaches only amounts in a deposit account at the time of service on the financial institution, including the amount of any deposit not yet finally collected, unless the deposit is returned unpaid to the financial institution."
   "(g) ... If, for any reason, a deposit is returned by the financial institution upon which it is drawn, that deposit shall not be deemed finally collected ..." -/
def lienReachCents (c : Case) : Nat :=
  c.balanceAtServiceCents - c.returnedUnpaidDepositsCents

/-- Whether the levying officer must serve the writ and notice on a third person in whose name the account stands (P03-P06, P13-P17). True only if such a person exists and either the party informed the officer or the garnishee's memorandum identified the person. -/
/- "(c) The levying officer shall serve a copy of the writ of attachment and a notice of attachment on any third person in whose name any deposit account described therein stands. ... (1) At the time of levy or promptly thereafter, if the party seeking the levy informs the levying officer of that person and his, her, or its residence or business address. (2) Promptly following the levying officer's receipt of a garnishee's memorandum if service was not accomplished pursuant to paragraph (1), if the garnishee's memorandum identifies that person and ... address."
   "(f) ... none of the following is a third person in whose name the deposit account stands: (1) A person who is only a person named as the beneficiary of a Totten trust account. (2) A person who is only a payee designated in a pay-on-death provision ... (3) A person who is only acting in a representative or custodial capacity with respect to benefits paid or payable by the United States government."
   Reading: (1) and (2) are alternative triggers (either one). -/
def mustServeThirdPerson (c : Case) : Bool :=
  match c.thirdPerson with
  | ThirdPersonKind.namedHolder =>
      c.partyInformedOfThirdPerson || c.garnisheeMemoIdentifiesThirdPerson
  | _ => false

/-- Whether the financial institution may honor a withdrawal request or item presented (P07, P08). Does NOT cover the institution's liability (P09-P12) or holding alternatives (P20-P26). -/
/- "(d) The financial institution shall not honor a withdrawal request or a check or other order for the payment of money from the deposit account if presentation of that withdrawal request or item to the financial institution occurs during the time the attachment lien is in effect unless, following that withdrawal or payment, sufficient funds are available to cover the levy. For these purposes, a withdrawal from the deposit account to cover the financial institution's standard fee or charge for processing the levy shall not be considered a payment of money from the account in violation of this subdivision."
   Reading: funds exactly equal to the levy amount are sufficient. Without a lien in effect this subdivision does not bar honoring. -/
def mayHonorWithdrawal (c : Case) : Bool :=
  if c.lienInEffect then
    c.isLevyProcessingFee || decide (c.fundsAfterWithdrawalCents ≥ c.levyAmountCents)
  else true

#guard lienReachCents { balanceAtServiceCents := 10000, returnedUnpaidDepositsCents := 0 } == 10000
#guard lienReachCents { balanceAtServiceCents := 10000, returnedUnpaidDepositsCents := 3000 } == 7000
#guard lienReachCents { balanceAtServiceCents := 10000, returnedUnpaidDepositsCents := 10000 } == 0
#guard lienReachCents { balanceAtServiceCents := 1000, returnedUnpaidDepositsCents := 5000 } == 0
#guard lienReachCents { } == 0
#guard mustServeThirdPerson { } == false
#guard mustServeThirdPerson { thirdPerson := ThirdPersonKind.namedHolder } == false
#guard mustServeThirdPerson { thirdPerson := ThirdPersonKind.namedHolder, partyInformedOfThirdPerson := true } == true
#guard mustServeThirdPerson { thirdPerson := ThirdPersonKind.namedHolder, garnisheeMemoIdentifiesThirdPerson := true } == true
#guard mustServeThirdPerson { thirdPerson := ThirdPersonKind.tottenBeneficiaryOnly, partyInformedOfThirdPerson := true } == false
#guard mustServeThirdPerson { thirdPerson := ThirdPersonKind.payOnDeathPayeeOnly, garnisheeMemoIdentifiesThirdPerson := true } == false
#guard mustServeThirdPerson { thirdPerson := ThirdPersonKind.federalBenefitsRepresentativeOnly, partyInformedOfThirdPerson := true, garnisheeMemoIdentifiesThirdPerson := true } == false
#guard mustServeThirdPerson { thirdPerson := ThirdPersonKind.none, partyInformedOfThirdPerson := true } == false
#guard mayHonorWithdrawal { lienInEffect := false, fundsAfterWithdrawalCents := 0, levyAmountCents := 500 } == true
#guard mayHonorWithdrawal { lienInEffect := true, fundsAfterWithdrawalCents := 500, levyAmountCents := 500 } == true
#guard mayHonorWithdrawal { lienInEffect := true, fundsAfterWithdrawalCents := 499, levyAmountCents := 500 } == false
#guard mayHonorWithdrawal { lienInEffect := true, fundsAfterWithdrawalCents := 501, levyAmountCents := 500 } == true
#guard mayHonorWithdrawal { lienInEffect := true, isLevyProcessingFee := true, fundsAfterWithdrawalCents := 0, levyAmountCents := 500 } == true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- lien reaches whole balance, nothing returned (P02): lien reaches amounts in the account at time of service, including uncollected deposits
#guard (lienReachCents {balanceAtServiceCents := 10000, returnedUnpaidDepositsCents := 0} == 10000)

-- lien excludes deposit returned unpaid (P02 P19): 10000 - 2500 = 7500; returned deposit is excluded
#guard (lienReachCents {balanceAtServiceCents := 10000, returnedUnpaidDepositsCents := 2500} == 7500)

-- all of balance returned unpaid (P02): 5000 - 5000 = 0
#guard (lienReachCents {balanceAtServiceCents := 5000, returnedUnpaidDepositsCents := 5000} == 0)

-- empty account at service (P02): nothing in the account at time of service
#guard (lienReachCents {balanceAtServiceCents := 0} == 0)

-- named holder, party informed (P03 P04 P05): officer informed of third person and address
#guard (mustServeThirdPerson {thirdPerson := ThirdPersonKind.namedHolder, partyInformedOfThirdPerson := true} == true)

-- named holder, garnishee memo identifies (P03 P06): memorandum identifies person and address
#guard (mustServeThirdPerson {thirdPerson := ThirdPersonKind.namedHolder, garnisheeMemoIdentifiesThirdPerson := true} == true)

-- named holder, both sources (P03 P05 P06): either source suffices
#guard (mustServeThirdPerson {thirdPerson := ThirdPersonKind.namedHolder, partyInformedOfThirdPerson := true, garnisheeMemoIdentifiesThirdPerson := true} == true)

-- named holder, no identification (P04 P05 P06): neither paragraph (1) nor (2) is triggered
#guard (mustServeThirdPerson {thirdPerson := ThirdPersonKind.namedHolder} == false)

-- no third person (P03): no third person in whose name account stands
#guard (mustServeThirdPerson {thirdPerson := ThirdPersonKind.none, partyInformedOfThirdPerson := true, garnisheeMemoIdentifiesThirdPerson := true} == false)

-- Totten trust beneficiary only (P13 P14): not a third person in whose name account stands
#guard (mustServeThirdPerson {thirdPerson := ThirdPersonKind.tottenBeneficiaryOnly, partyInformedOfThirdPerson := true, garnisheeMemoIdentifiesThirdPerson := true} == false)

-- pay-on-death payee only (P13 P15): excluded by (f)(2)
#guard (mustServeThirdPerson {thirdPerson := ThirdPersonKind.payOnDeathPayeeOnly, partyInformedOfThirdPerson := true} == false)

-- federal benefits representative only (P13 P16 P17): excluded by (f)(3)
#guard (mustServeThirdPerson {thirdPerson := ThirdPersonKind.federalBenefitsRepresentativeOnly, garnisheeMemoIdentifiesThirdPerson := true} == false)

-- lien in effect, funds exactly cover levy (P07): sufficient funds remain to cover levy
#guard (mayHonorWithdrawal {lienInEffect := true, fundsAfterWithdrawalCents := 10000, levyAmountCents := 10000} == true)

-- lien in effect, one cent short (P07): insufficient funds after withdrawal
#guard (mayHonorWithdrawal {lienInEffect := true, fundsAfterWithdrawalCents := 9999, levyAmountCents := 10000} == false)

-- lien in effect, one cent over (P07): sufficient funds remain
#guard (mayHonorWithdrawal {lienInEffect := true, fundsAfterWithdrawalCents := 10001, levyAmountCents := 10000} == true)

-- lien in effect, nothing left (P07): insufficient funds
#guard (mayHonorWithdrawal {lienInEffect := true, fundsAfterWithdrawalCents := 0, levyAmountCents := 10000} == false)

-- levy processing fee despite insufficient funds (P07 P08): fee withdrawal is not a payment in violation
#guard (mayHonorWithdrawal {lienInEffect := true, isLevyProcessingFee := true, fundsAfterWithdrawalCents := 0, levyAmountCents := 10000} == true)

-- lien not in effect (P07): prohibition only applies while lien is in effect
#guard (mayHonorWithdrawal {lienInEffect := false, fundsAfterWithdrawalCents := 0, levyAmountCents := 10000} == true)

end CaliforniaLaw.CCP.S488_455
