/-!
# Business and Professions Code § 17538.7

Status: **passed**

## The law

Stats. 1985, Ch. 734, Sec. 1. In force from between 1985-01-01 and 1987-01-01 (exact day not in files).

**P01** (a) It is unlawful for a seller to advertise any payment, number of payments, or period of repayment for any goods, property, or services purchased through an extension of consumer credit under an open-end credit plan accepted for purchases by more than one seller unless the seller clearly and conspicuously discloses all of the following:

**P02** (1) The cash price and the amount or percentage of a downpayment, if any.

**P03** (2) The monthly or other periodic payment, the number
of payments or the period of repayment, the total amount of all payments, and whether the monthly or other periodic payment is calculated on the assumption that the purchaser has no outstanding balance due under the open-end credit plan, if that is the case.

**P04** (3) The amount of the finance charge and any periodic rate that may be applied expressed as an annual percentage rate as described under subdivision (e).

**P05** If the open-end credit plan provides for a variable periodic rate, that fact shall be disclosed.

**P06** (4) Any minimum, fixed, transaction, activity, or similar charge and any membership or participation fee that could be imposed.

**P07** (5) The name of the creditor, if not the seller.

**P08** (6) Whether the advertised terms are available to the purchaser only after
the creditor’s approval, if that is the case.

**P09** (b) (1) A catalog or other multiple-page advertisement that gives information in a table or schedule in sufficient detail to permit determination of the disclosures required by subdivision (a) shall be considered a single advertisement if (A) the table or schedule is clearly and conspicuously set forth, and (B) any statement of the amount of any payment, the number of payments, or the period of repayment appearing anywhere else in the catalog or advertisement clearly refers to the page on which the table or schedule begins.

**P10** (2) A catalog or multiple-page advertisement complies with subdivision (a) if the table or schedule includes all appropriate disclosures for a representative scale of amounts up to the level of the more commonly sold higher-priced property or services offered.

**P11** (c) It is unlawful for a seller to advertise any payment, number of payments, or period of repayment for particular goods, property, or services purchased through an extension of consumer credit under any open-end credit plan unless the seller clearly and conspicuously discloses the cash price proximate to the advertised payment, number of payments, or period of repayment.

**P12** (d) It is unlawful for a seller to advertise terms that actually are not or will not be arranged or offered by the creditor.

**P13** (e) (1) For the purposes of this title, the terms “person,” “creditor,” “consumer credit,” “open-end credit,” “cash price,” “downpayment,” “finance charge,” “periodic rate,” and “annual percentage rate” have the same meaning as used in Regulation Z.

**P14** (2) The term “Regulation Z” shall mean any rule, regulation, or interpretation promulgated by the Board of Governors of the Federal Reserve System under the Federal Truth in Lending Act, (Public Law 90-321, as amended), and any interpretation or approval issued by an official or employee of the Federal Reserve System duly authorized by the board under the Truth in Lending Act, to issue those interpretations or approvals.
-/

/-!
## Choices made where the text is open

- Must the APR always be disclosed, or only when a periodic rate may be applied? The header has no field for whether a rate exists, so I required aprDisclosed always. A fact for "a periodic rate may be applied" may be missing from the header.
- Does (b)(2) (representative scale) work on its own, or only together with the (b)(1) conditions (conspicuous table and page references)? I required all of them.
- Does the catalog/table treatment of (b) also apply to subdivision (c)? I applied it to (a) only, as the header says.
- Does (d) require that payment terms be advertised or that the credit be open-end? I read it as applying to any advertised terms the creditor does not offer.
- A catalog table that includes disclosures for a representative scale (b)(2) but is not clearly and conspicuously set forth or is not referred to by other payment statements (b)(1): whether (b)(2) works on its own or only with (b)(1) is not settled.
- A conspicuous, referred-to table that does not cover a representative scale of amounts: whether that alone makes the ad unlawful is not settled.
-/

/-!
## Points a checker marked as unclear or missing

- The code requires both (b)(1) and (b)(2) for catalog compliance. That is a fair reading of how the two paragraphs fit together.
- P04 requires an APR disclosure for 'any periodic rate that may be applied'. There is no field for a plan with no periodic rate, and the code always requires aprDisclosed, which could wrongly make such an ad unlawful.
-/

namespace CaliforniaLaw.BPC.S17538_7

/-- A seller's advertisement for goods, property or services bought on open-end credit (BPC 17538.7). Every "disclosed" field means disclosed clearly and conspicuously in the advertisement. -/
structure Case where
  /-- The ad states any payment, number of payments, or period of repayment (P01, P11). -/
  advertisesPaymentTerms : Bool := false
  /-- The credit is an extension of consumer credit under an open-end credit plan accepted for purchases by more than one seller; the terms are as defined in Regulation Z (P01, P13). -/
  openEndPlanMultiSeller : Bool := false
  /-- The ad concerns an open-end credit plan (any, not necessarily multi-seller) and particular goods, property or services (P11). -/
  openEndParticularGoods : Bool := false
  /-- The cash price is disclosed (P02). -/
  cashPriceDisclosed : Bool := false
  /-- The cash price is disclosed proximate to the advertised payment, number of payments or period (P11). -/
  cashPriceProximate : Bool := false
  /-- There is a downpayment (P02). -/
  hasDownpayment : Bool := false
  /-- The amount or percentage of the downpayment is disclosed (P02). -/
  downpaymentDisclosed : Bool := false
  /-- The monthly or other periodic payment is disclosed (P03). -/
  periodicPaymentDisclosed : Bool := false
  /-- The number of payments or the period of repayment is disclosed (P03). -/
  numberOrPeriodDisclosed : Bool := false
  /-- The total amount of all payments is disclosed (P03). -/
  totalPaymentsDisclosed : Bool := false
  /-- The periodic payment is calculated on the assumption that the purchaser has no outstanding balance under the plan (P03). -/
  paymentAssumesNoBalance : Bool := false
  /-- The ad discloses that assumption (P03). -/
  noBalanceAssumptionDisclosed : Bool := false
  /-- The amount of the finance charge is disclosed (P04). -/
  financeChargeDisclosed : Bool := false
  /-- Any periodic rate that may be applied is disclosed as an annual percentage rate (P04). -/
  aprDisclosed : Bool := false
  /-- The plan provides for a variable periodic rate (P05). -/
  variableRate : Bool := false
  /-- The ad discloses that the rate is variable (P05). -/
  variableRateDisclosed : Bool := false
  /-- A minimum, fixed, transaction, activity or similar charge, or a membership or participation fee, could be imposed (P06). -/
  hasOtherCharges : Bool := false
  /-- Those charges and fees are disclosed (P06). -/
  otherChargesDisclosed : Bool := false
  /-- The creditor is not the seller (P07). -/
  creditorIsNotSeller : Bool := false
  /-- The creditor's name is disclosed (P07). -/
  creditorNameDisclosed : Bool := false
  /-- The advertised terms are available only after the creditor's approval (P08). -/
  termsRequireApproval : Bool := false
  /-- The ad discloses that approval is required (P08). -/
  approvalDisclosed : Bool := false
  /-- The ad is a catalog or multiple-page ad with a table or schedule detailed enough to determine the (a) disclosures (P09). -/
  hasDetailedTable : Bool := false
  /-- The table or schedule is clearly and conspicuously set forth (P09). -/
  tableConspicuous : Bool := false
  /-- Every other statement of a payment, number of payments or repayment period clearly refers to the page where the table begins (P09). -/
  otherStatementsReferToTable : Bool := false
  /-- The table includes all appropriate disclosures for a representative scale of amounts up to the more commonly sold higher-priced items (P10). -/
  tableRepresentativeScale : Bool := false
  /-- The seller advertises terms that are not or will not be arranged or offered by the creditor (P12). -/
  advertisesTermsNotOffered : Bool := false
  deriving DecidableEq, Repr

/-- Helper: every disclosure of subdivision (a)(1)-(6) that applies is made. -/
-- (a)(1) "The cash price and the amount or percentage of a downpayment, if any."
-- (a)(2) "The monthly or other periodic payment, the number of payments or the period of
-- repayment, the total amount of all payments, and whether the monthly or other periodic
-- payment is calculated on the assumption that the purchaser has no outstanding balance ...,
-- if that is the case."
-- (a)(3) "The amount of the finance charge and any periodic rate ... expressed as an annual
-- percentage rate"; "If the open-end credit plan provides for a variable periodic rate, that
-- fact shall be disclosed."
-- (a)(4) charges and fees; (a)(5) "The name of the creditor, if not the seller.";
-- (a)(6) "Whether the advertised terms are available ... only after the creditor's approval,
-- if that is the case."
-- Reading: the APR is required in every case (no field says whether a periodic rate exists).
def allDisclosuresMade (c : Case) : Bool :=
  c.cashPriceDisclosed &&
  (!c.hasDownpayment || c.downpaymentDisclosed) &&
  c.periodicPaymentDisclosed &&
  c.numberOrPeriodDisclosed &&
  c.totalPaymentsDisclosed &&
  (!c.paymentAssumesNoBalance || c.noBalanceAssumptionDisclosed) &&
  c.financeChargeDisclosed &&
  c.aprDisclosed &&
  (!c.variableRate || c.variableRateDisclosed) &&
  (!c.hasOtherCharges || c.otherChargesDisclosed) &&
  (!c.creditorIsNotSeller || c.creditorNameDisclosed) &&
  (!c.termsRequireApproval || c.approvalDisclosed)

/-- Helper: the table treatment of subdivision (b) is met. -/
-- (b)(1) "shall be considered a single advertisement if (A) the table or schedule is clearly
-- and conspicuously set forth, and (B) any statement of the amount of any payment ... clearly
-- refers to the page on which the table or schedule begins."
-- (b)(2) "complies with subdivision (a) if the table or schedule includes all appropriate
-- disclosures for a representative scale of amounts ..."
-- Reading: (b)(2) builds on (b)(1), so all of them are required.
def tableCompliant (c : Case) : Bool :=
  c.hasDetailedTable && c.tableConspicuous && c.otherStatementsReferToTable &&
  c.tableRepresentativeScale

/-- Whether the ad is unlawful under subdivision (a) (disclosure list, with the catalog/table treatment of (b)) (P01-P10). Does NOT cover (c) or (d). -/
-- (a) "It is unlawful for a seller to advertise any payment, number of payments, or period of
-- repayment ... under an open-end credit plan accepted for purchases by more than one seller
-- unless the seller clearly and conspicuously discloses all of the following"
def unlawfulUnderA (c : Case) : Bool :=
  c.advertisesPaymentTerms && c.openEndPlanMultiSeller &&
  !(allDisclosuresMade c || tableCompliant c)

/-- Whether the ad is unlawful under subdivision (c): cash price not disclosed proximate to the advertised payment terms (P11). -/
-- (c) "unlawful ... to advertise any payment, number of payments, or period of repayment for
-- particular goods ... under any open-end credit plan unless the seller clearly and
-- conspicuously discloses the cash price proximate to the advertised payment ..."
def unlawfulUnderC (c : Case) : Bool :=
  c.advertisesPaymentTerms && c.openEndParticularGoods && !c.cashPriceProximate

/-- Whether the ad is unlawful under subdivision (d): advertising terms not arranged or offered by the creditor (P12). -/
-- (d) "It is unlawful for a seller to advertise terms that actually are not or will not be
-- arranged or offered by the creditor."
def unlawfulUnderD (c : Case) : Bool := c.advertisesTermsNotOffered

def fullAd : Case :=
  { advertisesPaymentTerms := true, openEndPlanMultiSeller := true, openEndParticularGoods := true,
    cashPriceDisclosed := true, cashPriceProximate := true, periodicPaymentDisclosed := true,
    numberOrPeriodDisclosed := true, totalPaymentsDisclosed := true, financeChargeDisclosed := true,
    aprDisclosed := true }

#guard unlawfulUnderA fullAd = false
#guard unlawfulUnderA { fullAd with cashPriceDisclosed := false } = true
#guard unlawfulUnderA { fullAd with hasDownpayment := true } = true
#guard unlawfulUnderA { fullAd with hasDownpayment := true, downpaymentDisclosed := true } = false
#guard unlawfulUnderA { fullAd with variableRate := true } = true
#guard unlawfulUnderA { fullAd with creditorIsNotSeller := true } = true
#guard unlawfulUnderA { fullAd with termsRequireApproval := true, approvalDisclosed := true } = false
#guard unlawfulUnderA { fullAd with paymentAssumesNoBalance := true } = true
#guard unlawfulUnderA { fullAd with openEndPlanMultiSeller := false, cashPriceDisclosed := false } = false
#guard unlawfulUnderA { fullAd with advertisesPaymentTerms := false, cashPriceDisclosed := false } = false
#guard unlawfulUnderA { fullAd with periodicPaymentDisclosed := false, hasDetailedTable := true, tableConspicuous := true, otherStatementsReferToTable := true, tableRepresentativeScale := true } = false
#guard unlawfulUnderA { fullAd with periodicPaymentDisclosed := false, hasDetailedTable := true, tableConspicuous := true, otherStatementsReferToTable := true } = true
#guard unlawfulUnderC fullAd = false
#guard unlawfulUnderC { fullAd with cashPriceProximate := false } = true
#guard unlawfulUnderC { fullAd with cashPriceProximate := false, openEndParticularGoods := false } = false
#guard unlawfulUnderD { advertisesTermsNotOffered := true } = true
#guard unlawfulUnderD {} = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- all required disclosures made (P01 P02 P03 P04): every disclosure that applies is made; no downpayment, variable rate, extra charges, third-party creditor or approval condition
#guard (unlawfulUnderA {advertisesPaymentTerms := true, openEndPlanMultiSeller := true, cashPriceDisclosed := true, periodicPaymentDisclosed := true, numberOrPeriodDisclosed := true, totalPaymentsDisclosed := true, financeChargeDisclosed := true, aprDisclosed := true} == false)

-- cash price missing (P01 P02): cash price must be disclosed
#guard (unlawfulUnderA {advertisesPaymentTerms := true, openEndPlanMultiSeller := true, periodicPaymentDisclosed := true, numberOrPeriodDisclosed := true, totalPaymentsDisclosed := true, financeChargeDisclosed := true, aprDisclosed := true} == true)

-- total of payments missing (P01 P03): total amount of all payments required
#guard (unlawfulUnderA {advertisesPaymentTerms := true, openEndPlanMultiSeller := true, cashPriceDisclosed := true, periodicPaymentDisclosed := true, numberOrPeriodDisclosed := true, financeChargeDisclosed := true, aprDisclosed := true} == true)

-- downpayment exists, not disclosed (P01 P02): amount or percentage of downpayment, if any, must be disclosed
#guard (unlawfulUnderA {advertisesPaymentTerms := true, openEndPlanMultiSeller := true, cashPriceDisclosed := true, periodicPaymentDisclosed := true, numberOrPeriodDisclosed := true, totalPaymentsDisclosed := true, financeChargeDisclosed := true, aprDisclosed := true, hasDownpayment := true} == true)

-- no-balance assumption not disclosed (P01 P03): must disclose the no-outstanding-balance assumption if that is the case
#guard (unlawfulUnderA {advertisesPaymentTerms := true, openEndPlanMultiSeller := true, cashPriceDisclosed := true, periodicPaymentDisclosed := true, numberOrPeriodDisclosed := true, totalPaymentsDisclosed := true, financeChargeDisclosed := true, aprDisclosed := true, paymentAssumesNoBalance := true} == true)

-- variable rate not disclosed (P01 P05): variable periodic rate must be disclosed
#guard (unlawfulUnderA {advertisesPaymentTerms := true, openEndPlanMultiSeller := true, cashPriceDisclosed := true, periodicPaymentDisclosed := true, numberOrPeriodDisclosed := true, totalPaymentsDisclosed := true, financeChargeDisclosed := true, aprDisclosed := true, variableRate := true} == true)

-- variable rate disclosed (P01 P05): fact of variable rate disclosed
#guard (unlawfulUnderA {advertisesPaymentTerms := true, openEndPlanMultiSeller := true, cashPriceDisclosed := true, periodicPaymentDisclosed := true, numberOrPeriodDisclosed := true, totalPaymentsDisclosed := true, financeChargeDisclosed := true, aprDisclosed := true, variableRate := true, variableRateDisclosed := true} == false)

-- other charges not disclosed (P01 P06): membership/transaction etc. charges that could be imposed must be disclosed
#guard (unlawfulUnderA {advertisesPaymentTerms := true, openEndPlanMultiSeller := true, cashPriceDisclosed := true, periodicPaymentDisclosed := true, numberOrPeriodDisclosed := true, totalPaymentsDisclosed := true, financeChargeDisclosed := true, aprDisclosed := true, hasOtherCharges := true} == true)

-- third-party creditor not named (P01 P07): creditor name required if not the seller
#guard (unlawfulUnderA {advertisesPaymentTerms := true, openEndPlanMultiSeller := true, cashPriceDisclosed := true, periodicPaymentDisclosed := true, numberOrPeriodDisclosed := true, totalPaymentsDisclosed := true, financeChargeDisclosed := true, aprDisclosed := true, creditorIsNotSeller := true} == true)

-- approval required and disclosed (P01 P08): approval condition disclosed
#guard (unlawfulUnderA {advertisesPaymentTerms := true, openEndPlanMultiSeller := true, cashPriceDisclosed := true, periodicPaymentDisclosed := true, numberOrPeriodDisclosed := true, totalPaymentsDisclosed := true, financeChargeDisclosed := true, aprDisclosed := true, termsRequireApproval := true, approvalDisclosed := true} == false)

-- approval required, not disclosed (P01 P08): must disclose that terms are available only after approval
#guard (unlawfulUnderA {advertisesPaymentTerms := true, openEndPlanMultiSeller := true, cashPriceDisclosed := true, periodicPaymentDisclosed := true, numberOrPeriodDisclosed := true, totalPaymentsDisclosed := true, financeChargeDisclosed := true, aprDisclosed := true, termsRequireApproval := true} == true)

-- not a multi-seller plan (P01): (a) covers only open-end plans accepted by more than one seller
#guard (unlawfulUnderA {advertisesPaymentTerms := true} == false)

-- no payment terms advertised (P01): (a) is triggered by advertising a payment, number of payments, or period
#guard (unlawfulUnderA {openEndPlanMultiSeller := true} == false)

-- catalog with complete conspicuous table (P01 P09 P10): single advertisement under (b)(1) and complies with (a) under (b)(2)
#guard (unlawfulUnderA {advertisesPaymentTerms := true, openEndPlanMultiSeller := true, hasDetailedTable := true, tableConspicuous := true, otherStatementsReferToTable := true, tableRepresentativeScale := true} == false)

-- catalog table not conspicuous, not representative (P01 P09 P10): neither (b)(1) nor (b)(2) met and no disclosures made elsewhere
#guard (unlawfulUnderA {advertisesPaymentTerms := true, openEndPlanMultiSeller := true, hasDetailedTable := true, otherStatementsReferToTable := true} == true)

-- (c) cash price not proximate (P11): cash price must be disclosed proximate to advertised payment
#guard (unlawfulUnderC {advertisesPaymentTerms := true, openEndParticularGoods := true} == true)

-- (c) cash price proximate (P11): requirement met
#guard (unlawfulUnderC {advertisesPaymentTerms := true, openEndParticularGoods := true, cashPriceDisclosed := true, cashPriceProximate := true} == false)

-- (c) cash price disclosed but not proximate, (a) satisfied (P01 P11): (c) separately requires proximity
#guard (unlawfulUnderC {advertisesPaymentTerms := true, openEndPlanMultiSeller := true, openEndParticularGoods := true, cashPriceDisclosed := true, periodicPaymentDisclosed := true, numberOrPeriodDisclosed := true, totalPaymentsDisclosed := true, financeChargeDisclosed := true, aprDisclosed := true} == true)

-- (c) no payment terms advertised (P11): triggered only by advertising payment terms
#guard (unlawfulUnderC {openEndParticularGoods := true} == false)

-- (d) terms not offered by creditor (P12): unlawful to advertise terms not arranged or offered
#guard (unlawfulUnderD {advertisesTermsNotOffered := true} == true)

-- (d) terms offered (P12): terms actually offered
#guard (unlawfulUnderD {advertisesPaymentTerms := true, openEndPlanMultiSeller := true} == false)

end CaliforniaLaw.BPC.S17538_7
