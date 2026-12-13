/-!
# Civil Code § 1695.5

Status: **passed**

## The law

Stats. 1997, Ch. 50, Sec. 2 (AB 669, 1997-98 session). In force from 1998-01-01.

**P01** (a) The contract shall contain in immediate proximity to the space reserved for the equity seller’s signature a conspicuous statement in a size equal to at least 12-point bold type, if the contract is printed or in capital letters if the contract is typed, as follows:
“You may cancel this
contract for the sale of your house with­out any penalty or obligation at any time before
|
(Date and time of day) .
|
See the attached notice of cancellation form for an explanation of this right.”
The equity purchaser shall accurately enter the date and time of day on which the rescission right ends.

**P02** (b) The contract shall be accompanied by a completed form in duplicate, captioned “notice of cancellation” in a size equal to 12-point bold type, if the contract is printed or in capital letters if the contract is typed, followed by a space in which the equity purchaser shall enter the date on which the equity seller executes any contract.

**P03** This form shall be attached to the contract, shall be easily detachable, and shall
contain in type of at least 10-point, if the contract is printed or in capital letters if the contract is typed, the following statement written in the same language as used in the contract:
|
“NOTICE OF CANCELLATION
|
(Enter date contract signed)
|
You may cancel this contract for the sale of your house, without any penalty or obligation, at any time before
|
(Enter date and time of day) .
|
To cancel this transaction, personally deliver a signed and dated copy of this cancellation notice, or send a telegram
|
to (Name of purchaser) ,
|
at (Street address of purchaser’s place of business)
|
NOT LATER THAN (Enter date and time of day) .
|
I hereby cancel this transaction (Date) .
|
(Seller’s signature) ”
|

**P04** (c) The equity purchaser shall provide the equity seller with a copy of the contract and the attached notice of cancellation.

**P05** (d) Until the equity purchaser has complied with this section, the
equity seller may cancel the contract.
-/

/-!
## Choices made where the text is open

- (d) "Until the equity purchaser has complied" is read as: the seller may cancel whenever any single requirement is unmet. The text does not say whether late compliance (after the seller cancels) matters or whether the right ends after compliance, so the model is a snapshot of the facts.
- P03: the form text must be "the following statement"; whether small wording differences break compliance is left to the noticeTextOk fact.
-/

/-!
## Points a checker marked as unclear or missing

- P02 says the caption must be 'in a size equal to 12-point bold', not 'at least'. The code's field says 'at least 12-point'. It is a single Bool supplied as input, so this does not change any output.
- printed versus typed (point size versus capital letters) and the exact wording are folded into Bool facts and not checked separately.
-/

namespace CaliforniaLaw.CIV.S1695_5

/-- Facts about an equity purchase contract and its cancellation papers. -/
structure Case where
  /-- The contract has the required cancellation statement conspicuously placed in immediate proximity to the equity seller's signature space. P01. -/
  statementNearSignature : Bool := false
  /-- The statement is at least 12-point bold if printed, or in capital letters if typed. P01. -/
  statementSizeOk : Bool := false
  /-- The equity purchaser accurately entered the date and time of day on which the rescission right ends. P01. -/
  endDateTimeEntered : Bool := false
  /-- The contract is accompanied by a completed notice of cancellation form in duplicate. P02. -/
  noticeFormInDuplicate : Bool := false
  /-- The form is captioned "notice of cancellation" in at least 12-point bold (printed) or capital letters (typed), with the date of execution entered. P02. -/
  noticeCaptionAndDateOk : Bool := false
  /-- The form is attached to the contract and easily detachable. P03. -/
  noticeAttachedDetachable : Bool := false
  /-- The form's required statement is in at least 10-point type (printed) or capital letters (typed), in the same language as the contract, and has the prescribed content. P03. -/
  noticeTextOk : Bool := false
  /-- The equity purchaser gave the equity seller a copy of the contract and the attached notice of cancellation. P04. -/
  copyProvided : Bool := false
  deriving DecidableEq, Repr

/-- Whether the equity purchaser has complied with this section, i.e. every field of the case is true. -/
-- (a) "The contract shall contain in immediate proximity to the space reserved for the equity seller's
-- signature a conspicuous statement in a size equal to at least 12-point bold type ..."; "The equity
-- purchaser shall accurately enter the date and time of day on which the rescission right ends."
-- (b) "The contract shall be accompanied by a completed form in duplicate, captioned 'notice of
-- cancellation' ..."; "This form shall be attached to the contract, shall be easily detachable, and
-- shall contain in type of at least 10-point ... the following statement ..."
-- (c) "The equity purchaser shall provide the equity seller with a copy of the contract and the attached
-- notice of cancellation." All of these duties are cumulative.
def purchaserComplied (c : Case) : Bool :=
  c.statementNearSignature && c.statementSizeOk && c.endDateTimeEntered
  && c.noticeFormInDuplicate && c.noticeCaptionAndDateOk
  && c.noticeAttachedDetachable && c.noticeTextOk && c.copyProvided

/-- Whether the equity seller may cancel the contract under subdivision (d): true while the purchaser has not complied. Does NOT cover the cancellation deadline stated in the notice when compliance occurred. -/
-- (d) "Until the equity purchaser has complied with this section, the equity seller may cancel the contract."
def sellerMayCancelRegardlessOfDeadline (c : Case) : Bool :=
  !(purchaserComplied c)

def allOk : Case :=
  { statementNearSignature := true, statementSizeOk := true, endDateTimeEntered := true,
    noticeFormInDuplicate := true, noticeCaptionAndDateOk := true,
    noticeAttachedDetachable := true, noticeTextOk := true, copyProvided := true }

#guard purchaserComplied allOk = true
#guard purchaserComplied ({} : Case) = false
#guard purchaserComplied { allOk with statementNearSignature := false } = false
#guard purchaserComplied { allOk with statementSizeOk := false } = false
#guard purchaserComplied { allOk with endDateTimeEntered := false } = false
#guard purchaserComplied { allOk with noticeFormInDuplicate := false } = false
#guard purchaserComplied { allOk with noticeCaptionAndDateOk := false } = false
#guard purchaserComplied { allOk with noticeAttachedDetachable := false } = false
#guard purchaserComplied { allOk with noticeTextOk := false } = false
#guard purchaserComplied { allOk with copyProvided := false } = false
#guard sellerMayCancelRegardlessOfDeadline allOk = false
#guard sellerMayCancelRegardlessOfDeadline { allOk with copyProvided := false } = true
#guard sellerMayCancelRegardlessOfDeadline ({} : Case) = true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- everything done (P01 P02 P03 P04): all requirements met
#guard (purchaserComplied {statementNearSignature := true, statementSizeOk := true, endDateTimeEntered := true, noticeFormInDuplicate := true, noticeCaptionAndDateOk := true, noticeAttachedDetachable := true, noticeTextOk := true, copyProvided := true} == true)

-- everything done, seller cannot cancel under (d) (P05): purchaser has complied
#guard (sellerMayCancelRegardlessOfDeadline {statementNearSignature := true, statementSizeOk := true, endDateTimeEntered := true, noticeFormInDuplicate := true, noticeCaptionAndDateOk := true, noticeAttachedDetachable := true, noticeTextOk := true, copyProvided := true} == false)

-- no copy provided (P04): copy must be provided
#guard (purchaserComplied {statementNearSignature := true, statementSizeOk := true, endDateTimeEntered := true, noticeFormInDuplicate := true, noticeCaptionAndDateOk := true, noticeAttachedDetachable := true, noticeTextOk := true, copyProvided := false} == false)

-- no copy provided, seller may cancel (P04 P05): until compliance seller may cancel
#guard (sellerMayCancelRegardlessOfDeadline {statementNearSignature := true, statementSizeOk := true, endDateTimeEntered := true, noticeFormInDuplicate := true, noticeCaptionAndDateOk := true, noticeAttachedDetachable := true, noticeTextOk := true, copyProvided := false} == true)

-- end date not entered (P01): purchaser shall accurately enter date and time
#guard (purchaserComplied {statementNearSignature := true, statementSizeOk := true, endDateTimeEntered := false, noticeFormInDuplicate := true, noticeCaptionAndDateOk := true, noticeAttachedDetachable := true, noticeTextOk := true, copyProvided := true} == false)

-- end date not entered, may cancel (P01 P05): noncompliance
#guard (sellerMayCancelRegardlessOfDeadline {statementNearSignature := true, statementSizeOk := true, endDateTimeEntered := false, noticeFormInDuplicate := true, noticeCaptionAndDateOk := true, noticeAttachedDetachable := true, noticeTextOk := true, copyProvided := true} == true)

-- statement too small (P01): 12-point bold / capitals required
#guard (purchaserComplied {statementNearSignature := true, statementSizeOk := false, endDateTimeEntered := true, noticeFormInDuplicate := true, noticeCaptionAndDateOk := true, noticeAttachedDetachable := true, noticeTextOk := true, copyProvided := true} == false)

-- statement not near signature (P01): must be in immediate proximity to signature space
#guard (purchaserComplied {statementNearSignature := false, statementSizeOk := true, endDateTimeEntered := true, noticeFormInDuplicate := true, noticeCaptionAndDateOk := true, noticeAttachedDetachable := true, noticeTextOk := true, copyProvided := true} == false)

-- form not in duplicate (P02): form required in duplicate
#guard (purchaserComplied {statementNearSignature := true, statementSizeOk := true, endDateTimeEntered := true, noticeFormInDuplicate := false, noticeCaptionAndDateOk := true, noticeAttachedDetachable := true, noticeTextOk := true, copyProvided := true} == false)

-- caption wrong (P02): caption and date required
#guard (purchaserComplied {statementNearSignature := true, statementSizeOk := true, endDateTimeEntered := true, noticeFormInDuplicate := true, noticeCaptionAndDateOk := false, noticeAttachedDetachable := true, noticeTextOk := true, copyProvided := true} == false)

-- form not detachable (P03): form must be attached and easily detachable
#guard (purchaserComplied {statementNearSignature := true, statementSizeOk := true, endDateTimeEntered := true, noticeFormInDuplicate := true, noticeCaptionAndDateOk := true, noticeAttachedDetachable := false, noticeTextOk := true, copyProvided := true} == false)

-- form text wrong (P03): 10-point, same language, prescribed text
#guard (purchaserComplied {statementNearSignature := true, statementSizeOk := true, endDateTimeEntered := true, noticeFormInDuplicate := true, noticeCaptionAndDateOk := true, noticeAttachedDetachable := true, noticeTextOk := false, copyProvided := true} == false)

-- form text wrong, may cancel (P03 P05): noncompliance
#guard (sellerMayCancelRegardlessOfDeadline {statementNearSignature := true, statementSizeOk := true, endDateTimeEntered := true, noticeFormInDuplicate := true, noticeCaptionAndDateOk := true, noticeAttachedDetachable := true, noticeTextOk := false, copyProvided := true} == true)

-- nothing done (P05): no compliance at all
#guard (sellerMayCancelRegardlessOfDeadline {} == true)

-- nothing done, not complied (P01 P02 P03 P04): no requirement met
#guard (purchaserComplied {} == false)

end CaliforniaLaw.CIV.S1695_5
