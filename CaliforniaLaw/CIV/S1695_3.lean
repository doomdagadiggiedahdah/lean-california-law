/-!
# Civil Code § 1695.3

Status: **passed**

## The law

Stats. 1980, Ch. 423, Sec. 5. In force from 1980-07-11.

**P01** Every contract shall contain the entire agreement of the parties and shall include the following terms:

**P02** (a) The name, business address, and the telephone number of the equity purchaser.

**P03** (b) The address of the residence in foreclosure.

**P04** (c) The total consideration to be given by the equity purchaser in connection with or incident to the sale.

**P05** (d) A complete description
of the terms of payment or other consideration including, but not limited to, any services of any nature which the equity purchaser represents he will perform for the equity seller before or after the sale.

**P06** (e) The time at which possession is to be transferred to the equity purchaser.

**P07** (f) The terms of any rental agreement.

**P08** (g) A notice of cancellation as provided in subdivision (b) of Section 1695.5.

**P09** (h) The following notice in at least 14-point boldface type, if the contract is printed or in capital letters if the contract is typed, and completed with the name of the equity purchaser, immediately above the statement required by Section 1695.5(a):
“NOTICE REQUIRED BY CALIFORNIA LAW
|
Until your right to cancel this contract has ended,
|
(Name)
|
or anyone working for (Name)
|
CANNOT ask you to sign or have you sign any deed or any other document.”
The contract required by this section shall survive delivery of any instrument of conveyance of the residence in foreclosure, and shall have no effect on persons other than the parties to the contract.
-/

/-!
## Choices made where the text is open

- P09: "in at least 14-point boldface type" is read as one combined test for printed contracts (header field noticeBoldAtLeast14pt); the text could mean 14-point and boldface separately.
- P09: the closing sentence (contract survives delivery of any conveyance and binds only the parties) is not modelled; it is not a content term.
- P09: the notice's wording is checked only as the single flag hasRequiredNoticeText; the header has no fact for each line of the notice.
- P01: "entire agreement" is treated as one required item alongside the listed terms.
-/

/-!
## Points a checker marked as unclear or missing

- P07 'terms of any rental agreement' when there is no rental agreement. The code treats the item as met by default (hasRentalTerms := true). This is a fair reading of 'any'.
- The closing sentence (the contract survives delivery of the conveyance and has no effect on non-parties) is not modeled. It does not change the compliance answer.
-/

namespace CaliforniaLaw.CIV.S1695_3

/-- Whether a notice's required type treatment was used (P09). -/
inductive ContractForm where
  /-- Contract is printed (notice must be at least 14-point boldface). -/
  | printed
  /-- Contract is typed (notice must be in capital letters). -/
  | typed
  deriving DecidableEq, Repr

/-- Facts about one equity purchase contract (P01-P09). -/
structure Case where
  /-- P01: the contract contains the entire agreement of the parties. -/
  entireAgreement : Bool := false
  /-- P02(a): the equity purchaser's name is stated. -/
  hasPurchaserName : Bool := false
  /-- P02(a): the equity purchaser's business address is stated. -/
  hasPurchaserAddress : Bool := false
  /-- P02(a): the equity purchaser's telephone number is stated. -/
  hasPurchaserPhone : Bool := false
  /-- P03(b): the address of the residence in foreclosure is stated. -/
  hasResidenceAddress : Bool := false
  /-- P04(c): the total consideration to be given by the equity purchaser is stated. -/
  hasTotalConsideration : Bool := false
  /-- P05(d): a complete description of the terms of payment or other consideration, including any services the purchaser represents he will perform before or after the sale. -/
  hasPaymentTermsDescription : Bool := false
  /-- P06(e): the time at which possession is to be transferred is stated. -/
  hasPossessionTime : Bool := false
  /-- P07(f): the terms of any rental agreement are stated. Set true also if there is no rental agreement. -/
  hasRentalTerms : Bool := true
  /-- P08(g): contains a notice of cancellation as provided in Section 1695.5(b). -/
  hasCancellationNotice : Bool := false
  /-- P09(h): the "NOTICE REQUIRED BY CALIFORNIA LAW" text is included. -/
  hasRequiredNoticeText : Bool := false
  /-- P09(h): the notice is completed with the equity purchaser's name. -/
  noticeNameFilledIn : Bool := false
  /-- P09(h): whether the contract is printed or typed. -/
  form : ContractForm := ContractForm.printed
  /-- P09(h): printed contract only: notice is in boldface type of at least 14 points. -/
  noticeBoldAtLeast14pt : Bool := false
  /-- P09(h): typed contract only: notice is in capital letters. -/
  noticeInCapitals : Bool := false
  /-- P09(h): notice is placed immediately above the statement required by Section 1695.5(a). -/
  noticeImmediatelyAbove1695_5a : Bool := false
  deriving DecidableEq, Repr

/-- Type treatment of the notice: printed needs 14-point boldface, typed needs capitals (P09). -/
def noticeFormOk (c : Case) : Bool :=
  match c.form with
  | ContractForm.printed => c.noticeBoldAtLeast14pt
  | ContractForm.typed => c.noticeInCapitals

/-- 1 if the contract contains every term required by P01-P09 (all of (a) to (h), including the form of the notice), else 0.
Does NOT cover other chapter requirements (e.g. Section 1695.5 content), or the effect of a noncompliant contract. -/
-- P01: "Every contract shall contain the entire agreement of the parties and shall include the following terms:"
-- (a) name, business address and telephone number; (b) address of the residence; (c) total consideration;
-- (d) complete description of terms of payment; (e) time possession is transferred; (f) terms of any rental
-- agreement; (g) notice of cancellation; (h) the notice "in at least 14-point boldface type, if the contract is
-- printed or in capital letters if the contract is typed, and completed with the name of the equity purchaser,
-- immediately above the statement required by Section 1695.5(a)".
-- All terms are required together ("and").
def contractComplies (c : Case) : Nat :=
  if c.entireAgreement && c.hasPurchaserName && c.hasPurchaserAddress && c.hasPurchaserPhone
      && c.hasResidenceAddress && c.hasTotalConsideration && c.hasPaymentTermsDescription
      && c.hasPossessionTime && c.hasRentalTerms && c.hasCancellationNotice
      && c.hasRequiredNoticeText && c.noticeNameFilledIn && noticeFormOk c
      && c.noticeImmediatelyAbove1695_5a
  then 1 else 0

/-- A fully compliant printed contract, used in tests. -/
def goodPrinted : Case :=
  { entireAgreement := true, hasPurchaserName := true, hasPurchaserAddress := true,
    hasPurchaserPhone := true, hasResidenceAddress := true, hasTotalConsideration := true,
    hasPaymentTermsDescription := true, hasPossessionTime := true, hasRentalTerms := true,
    hasCancellationNotice := true, hasRequiredNoticeText := true, noticeNameFilledIn := true,
    form := ContractForm.printed, noticeBoldAtLeast14pt := true,
    noticeImmediatelyAbove1695_5a := true }

#guard contractComplies goodPrinted = 1
#guard contractComplies { goodPrinted with entireAgreement := false } = 0
#guard contractComplies { goodPrinted with hasPurchaserPhone := false } = 0
#guard contractComplies { goodPrinted with hasPurchaserAddress := false } = 0
#guard contractComplies { goodPrinted with hasRentalTerms := false } = 0
#guard contractComplies { goodPrinted with noticeBoldAtLeast14pt := false } = 0
#guard contractComplies { goodPrinted with noticeInCapitals := true, noticeBoldAtLeast14pt := false } = 0
#guard contractComplies { goodPrinted with form := ContractForm.typed } = 0
#guard contractComplies { goodPrinted with form := ContractForm.typed, noticeInCapitals := true, noticeBoldAtLeast14pt := false } = 1
#guard contractComplies { goodPrinted with noticeNameFilledIn := false } = 0
#guard contractComplies { goodPrinted with noticeImmediatelyAbove1695_5a := false } = 0
#guard contractComplies { goodPrinted with hasCancellationNotice := false } = 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- printed, everything present, bold 14pt (P01 P02 P03 P04 P05 P06 P07 P08 P09): all terms (a)-(h) present and printed notice in 14-point bold
#guard (contractComplies ({entireAgreement := true, hasPurchaserName := true, hasPurchaserAddress := true, hasPurchaserPhone := true, hasResidenceAddress := true, hasTotalConsideration := true, hasPaymentTermsDescription := true, hasPossessionTime := true, hasRentalTerms := true, hasCancellationNotice := true, hasRequiredNoticeText := true, noticeNameFilledIn := true, form := ContractForm.printed, noticeBoldAtLeast14pt := true, noticeImmediatelyAbove1695_5a := true} : Case) == 1)

-- typed, everything present, capitals, not bold (P09): typed contract needs capital letters, not boldface
#guard (contractComplies ({entireAgreement := true, hasPurchaserName := true, hasPurchaserAddress := true, hasPurchaserPhone := true, hasResidenceAddress := true, hasTotalConsideration := true, hasPaymentTermsDescription := true, hasPossessionTime := true, hasRentalTerms := true, hasCancellationNotice := true, hasRequiredNoticeText := true, noticeNameFilledIn := true, form := ContractForm.typed, noticeBoldAtLeast14pt := false, noticeInCapitals := true, noticeImmediatelyAbove1695_5a := true} : Case) == 1)

-- printed, capitals but not bold 14pt (P09): printed contract requires at least 14-point boldface
#guard (contractComplies ({entireAgreement := true, hasPurchaserName := true, hasPurchaserAddress := true, hasPurchaserPhone := true, hasResidenceAddress := true, hasTotalConsideration := true, hasPaymentTermsDescription := true, hasPossessionTime := true, hasRentalTerms := true, hasCancellationNotice := true, hasRequiredNoticeText := true, noticeNameFilledIn := true, form := ContractForm.printed, noticeBoldAtLeast14pt := false, noticeInCapitals := true, noticeImmediatelyAbove1695_5a := true} : Case) == 0)

-- typed, bold but not capitals (P09): typed contract requires capital letters
#guard (contractComplies ({entireAgreement := true, hasPurchaserName := true, hasPurchaserAddress := true, hasPurchaserPhone := true, hasResidenceAddress := true, hasTotalConsideration := true, hasPaymentTermsDescription := true, hasPossessionTime := true, hasRentalTerms := true, hasCancellationNotice := true, hasRequiredNoticeText := true, noticeNameFilledIn := true, form := ContractForm.typed, noticeBoldAtLeast14pt := true, noticeInCapitals := false, noticeImmediatelyAbove1695_5a := true} : Case) == 0)

-- not the entire agreement (P01): contract shall contain the entire agreement
#guard (contractComplies { ({entireAgreement := true, hasPurchaserName := true, hasPurchaserAddress := true, hasPurchaserPhone := true, hasResidenceAddress := true, hasTotalConsideration := true, hasPaymentTermsDescription := true, hasPossessionTime := true, hasRentalTerms := true, hasCancellationNotice := true, hasRequiredNoticeText := true, noticeNameFilledIn := true, form := ContractForm.printed, noticeBoldAtLeast14pt := true, noticeImmediatelyAbove1695_5a := true} : Case) with entireAgreement := false } == 0)

-- purchaser name missing (P02): (a) name required
#guard (contractComplies { ({entireAgreement := true, hasPurchaserName := true, hasPurchaserAddress := true, hasPurchaserPhone := true, hasResidenceAddress := true, hasTotalConsideration := true, hasPaymentTermsDescription := true, hasPossessionTime := true, hasRentalTerms := true, hasCancellationNotice := true, hasRequiredNoticeText := true, noticeNameFilledIn := true, form := ContractForm.printed, noticeBoldAtLeast14pt := true, noticeImmediatelyAbove1695_5a := true} : Case) with hasPurchaserName := false } == 0)

-- purchaser business address missing (P02): (a) business address required
#guard (contractComplies { ({entireAgreement := true, hasPurchaserName := true, hasPurchaserAddress := true, hasPurchaserPhone := true, hasResidenceAddress := true, hasTotalConsideration := true, hasPaymentTermsDescription := true, hasPossessionTime := true, hasRentalTerms := true, hasCancellationNotice := true, hasRequiredNoticeText := true, noticeNameFilledIn := true, form := ContractForm.printed, noticeBoldAtLeast14pt := true, noticeImmediatelyAbove1695_5a := true} : Case) with hasPurchaserAddress := false } == 0)

-- purchaser phone missing (P02): (a) telephone number required
#guard (contractComplies { ({entireAgreement := true, hasPurchaserName := true, hasPurchaserAddress := true, hasPurchaserPhone := true, hasResidenceAddress := true, hasTotalConsideration := true, hasPaymentTermsDescription := true, hasPossessionTime := true, hasRentalTerms := true, hasCancellationNotice := true, hasRequiredNoticeText := true, noticeNameFilledIn := true, form := ContractForm.printed, noticeBoldAtLeast14pt := true, noticeImmediatelyAbove1695_5a := true} : Case) with hasPurchaserPhone := false } == 0)

-- residence address missing (P03): (b) required
#guard (contractComplies { ({entireAgreement := true, hasPurchaserName := true, hasPurchaserAddress := true, hasPurchaserPhone := true, hasResidenceAddress := true, hasTotalConsideration := true, hasPaymentTermsDescription := true, hasPossessionTime := true, hasRentalTerms := true, hasCancellationNotice := true, hasRequiredNoticeText := true, noticeNameFilledIn := true, form := ContractForm.printed, noticeBoldAtLeast14pt := true, noticeImmediatelyAbove1695_5a := true} : Case) with hasResidenceAddress := false } == 0)

-- total consideration missing (P04): (c) required
#guard (contractComplies { ({entireAgreement := true, hasPurchaserName := true, hasPurchaserAddress := true, hasPurchaserPhone := true, hasResidenceAddress := true, hasTotalConsideration := true, hasPaymentTermsDescription := true, hasPossessionTime := true, hasRentalTerms := true, hasCancellationNotice := true, hasRequiredNoticeText := true, noticeNameFilledIn := true, form := ContractForm.printed, noticeBoldAtLeast14pt := true, noticeImmediatelyAbove1695_5a := true} : Case) with hasTotalConsideration := false } == 0)

-- payment terms description missing (P05): (d) required
#guard (contractComplies { ({entireAgreement := true, hasPurchaserName := true, hasPurchaserAddress := true, hasPurchaserPhone := true, hasResidenceAddress := true, hasTotalConsideration := true, hasPaymentTermsDescription := true, hasPossessionTime := true, hasRentalTerms := true, hasCancellationNotice := true, hasRequiredNoticeText := true, noticeNameFilledIn := true, form := ContractForm.printed, noticeBoldAtLeast14pt := true, noticeImmediatelyAbove1695_5a := true} : Case) with hasPaymentTermsDescription := false } == 0)

-- possession time missing (P06): (e) required
#guard (contractComplies { ({entireAgreement := true, hasPurchaserName := true, hasPurchaserAddress := true, hasPurchaserPhone := true, hasResidenceAddress := true, hasTotalConsideration := true, hasPaymentTermsDescription := true, hasPossessionTime := true, hasRentalTerms := true, hasCancellationNotice := true, hasRequiredNoticeText := true, noticeNameFilledIn := true, form := ContractForm.printed, noticeBoldAtLeast14pt := true, noticeImmediatelyAbove1695_5a := true} : Case) with hasPossessionTime := false } == 0)

-- rental agreement terms missing (P07): (f) terms of rental agreement required
#guard (contractComplies { ({entireAgreement := true, hasPurchaserName := true, hasPurchaserAddress := true, hasPurchaserPhone := true, hasResidenceAddress := true, hasTotalConsideration := true, hasPaymentTermsDescription := true, hasPossessionTime := true, hasRentalTerms := true, hasCancellationNotice := true, hasRequiredNoticeText := true, noticeNameFilledIn := true, form := ContractForm.printed, noticeBoldAtLeast14pt := true, noticeImmediatelyAbove1695_5a := true} : Case) with hasRentalTerms := false } == 0)

-- cancellation notice missing (P08): (g) required
#guard (contractComplies { ({entireAgreement := true, hasPurchaserName := true, hasPurchaserAddress := true, hasPurchaserPhone := true, hasResidenceAddress := true, hasTotalConsideration := true, hasPaymentTermsDescription := true, hasPossessionTime := true, hasRentalTerms := true, hasCancellationNotice := true, hasRequiredNoticeText := true, noticeNameFilledIn := true, form := ContractForm.printed, noticeBoldAtLeast14pt := true, noticeImmediatelyAbove1695_5a := true} : Case) with hasCancellationNotice := false } == 0)

-- required notice text missing (P09): (h) notice required
#guard (contractComplies { ({entireAgreement := true, hasPurchaserName := true, hasPurchaserAddress := true, hasPurchaserPhone := true, hasResidenceAddress := true, hasTotalConsideration := true, hasPaymentTermsDescription := true, hasPossessionTime := true, hasRentalTerms := true, hasCancellationNotice := true, hasRequiredNoticeText := true, noticeNameFilledIn := true, form := ContractForm.printed, noticeBoldAtLeast14pt := true, noticeImmediatelyAbove1695_5a := true} : Case) with hasRequiredNoticeText := false } == 0)

-- notice name not filled in (P09): notice must be completed with purchaser's name
#guard (contractComplies { ({entireAgreement := true, hasPurchaserName := true, hasPurchaserAddress := true, hasPurchaserPhone := true, hasResidenceAddress := true, hasTotalConsideration := true, hasPaymentTermsDescription := true, hasPossessionTime := true, hasRentalTerms := true, hasCancellationNotice := true, hasRequiredNoticeText := true, noticeNameFilledIn := true, form := ContractForm.printed, noticeBoldAtLeast14pt := true, noticeImmediatelyAbove1695_5a := true} : Case) with noticeNameFilledIn := false } == 0)

-- notice not immediately above 1695.5(a) statement (P09): placement immediately above is required
#guard (contractComplies { ({entireAgreement := true, hasPurchaserName := true, hasPurchaserAddress := true, hasPurchaserPhone := true, hasResidenceAddress := true, hasTotalConsideration := true, hasPaymentTermsDescription := true, hasPossessionTime := true, hasRentalTerms := true, hasCancellationNotice := true, hasRequiredNoticeText := true, noticeNameFilledIn := true, form := ContractForm.printed, noticeBoldAtLeast14pt := true, noticeImmediatelyAbove1695_5a := true} : Case) with noticeImmediatelyAbove1695_5a := false } == 0)

-- empty contract (P01): nothing required is present
#guard (contractComplies ({} : Case) == 0)

end CaliforniaLaw.CIV.S1695_3
