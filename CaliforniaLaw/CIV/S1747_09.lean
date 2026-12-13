/-!
# Civil Code § 1747.09

Status: **passed**

## The law

Stats. 2006, Ch. 682, Sec. 1 (SB 1699, 2005-06 session). In force from 2007-01-01.

**P01** (a) Except as provided in this section, no person, firm, partnership, association, corporation, or limited liability company that accepts credit or debit cards for the transaction of business shall print more than the last five digits of the credit or debit card account number or the expiration date upon any of the following:

**P02** (1) Any receipt provided to the cardholder.

**P03** (2) Any receipt retained by the person, firm, partnership, association, corporation, or limited liability company, which is printed at the time of the purchase, exchange, refund, or return, and is signed by the cardholder.

**P04** (3) Any receipt retained by the person, firm, partnership, association, corporation, or limited liability company, which is printed at the time of the purchase, exchange, refund, or return, but is not signed by the cardholder, because the cardholder used a personal identification number to complete the transaction.

**P05** (b) This section shall apply only to receipts that include a credit or debit card account number that are electronically printed and shall not apply to transactions in which the sole means of recording the person’s credit or debit card account number is by handwriting or by an imprint or
copy of the credit or debit card.

**P06** (c) This section shall not apply to documents, other than the receipts described in paragraphs (1) to (3), inclusive, of subdivision (a), used for internal administrative purposes.

**P07** (d) Paragraphs (2) and (3) of subdivision (a) shall become operative on January 1, 2009.
-/

/-!
## Choices made where the text is open

- P01: I read "or the expiration date" as banning any printing of the expiration date. It could instead mean only the last five digits of the date.
- P02 (a)(1) has no operative-date limit in the text, so I apply it to any print date (no check against the 2007-01-01 in-force date).
- Header gap: digitsPrinted does not say whether the digits printed are the LAST digits. I treat any count over 5 as a violation.
- Cardholder receipts printed before 2007-01-01, the day the section came into force: the section does not say whether it reaches them.
-/

/-!
## Points a checker marked as unclear or missing

- electronicallyPrinted means both 'electronically printed' and 'includes an account number'. A receipt showing 0 digits plus the expiration date contains no account number, so (b) would exclude it. With the default electronicallyPrinted := true the code still reports a violation. The field's meaning makes that input combination contradictory, so it is not counted as a counterexample.
- cardholder receipts printed before the section took effect (2007-01-01) are treated as covered. The section's in-force date is not part of the model.
- retained receipts that are neither signed nor PIN-based, or not printed at the time of the transaction, cannot be represented as uncovered receipts.
-/

namespace CaliforniaLaw.CIV.S1747_09

/-- A calendar date. -/
structure Date where
  /-- Four-digit year. -/
  year : Nat := 2024
  /-- Month, 1 to 12. -/
  month : Nat := 1
  /-- Day of month, 1 to 31. -/
  day : Nat := 1
  deriving DecidableEq, Repr

/-- Which kind of document the card number or expiration date is printed on (P02-P04, P06). -/
inductive DocumentKind where
  /-- A receipt provided to the cardholder (P02, subdivision (a)(1)). -/
  | cardholderReceipt
  /-- A receipt kept by the business, printed at the time of purchase, exchange, refund or return, and signed by the cardholder (P03, (a)(2)). -/
  | retainedSignedReceipt
  /-- A receipt kept by the business, printed at the time of purchase, exchange, refund or return, not signed because the cardholder used a PIN (P04, (a)(3)). -/
  | retainedPinReceipt
  /-- A document other than the receipts in (a)(1) to (a)(3) that is used only for internal administrative purposes (P06, subdivision (c)). -/
  | internalAdministrativeDocument
  deriving DecidableEq, Repr

/-- One printing of card information by a business. -/
structure Case where
  /-- The printer is a person or business that accepts credit or debit cards for the transaction of business (P01). -/
  acceptsCards : Bool := true
  /-- The kind of document printed (P02-P04, P06). -/
  document : DocumentKind := DocumentKind.cardholderReceipt
  /-- The date the document was printed. Paragraphs (a)(2) and (a)(3) become operative on 2009-01-01 (P07). -/
  printDate : Date := {}
  /-- True if the receipt is electronically printed and includes a card account number. False if the sole means of recording the card number is handwriting or an imprint or copy of the card (P05, subdivision (b)). -/
  electronicallyPrinted : Bool := true
  /-- How many digits of the card account number are printed (P01). -/
  digitsPrinted : Nat := 4
  /-- True if the card expiration date is printed on the document (P01). -/
  expirationDatePrinted : Bool := false
  deriving DecidableEq, Repr

/-- True if the printing breaks the section: printing more than the last five digits of the card number, or the expiration date, on a covered document. Covers only this section's printing rule. It does not cover remedies or penalties. -/
/- "no person ... that accepts credit or debit cards for the transaction of business shall print more than the last five digits of the credit or debit card account number or the expiration date upon any of the following: (1) Any receipt provided to the cardholder. (2) Any receipt retained ... signed by the cardholder. (3) ... not signed ... because the cardholder used a personal identification number"
   "(b) This section shall apply only to receipts that include a credit or debit card account number that are electronically printed"
   "(c) This section shall not apply to documents, other than the receipts described in paragraphs (1) to (3) ... used for internal administrative purposes."
   "(d) Paragraphs (2) and (3) of subdivision (a) shall become operative on January 1, 2009." (2009-01-01 is the first day of 2009, so year >= 2009 suffices) -/
def violates (c : Case) : Bool :=
  let covered : Bool :=
    match c.document with
    | DocumentKind.cardholderReceipt => true
    | DocumentKind.retainedSignedReceipt => decide (2009 ≤ c.printDate.year)
    | DocumentKind.retainedPinReceipt => decide (2009 ≤ c.printDate.year)
    | DocumentKind.internalAdministrativeDocument => false
  c.acceptsCards
  && c.electronicallyPrinted
  && covered
  && (decide (5 < c.digitsPrinted) || c.expirationDatePrinted)

#guard violates ({} : Case) == false
#guard violates ({ digitsPrinted := 5 } : Case) == false
#guard violates ({ digitsPrinted := 6 } : Case) == true
#guard violates ({ expirationDatePrinted := true } : Case) == true
#guard violates ({ acceptsCards := false, digitsPrinted := 16 } : Case) == false
#guard violates ({ electronicallyPrinted := false, digitsPrinted := 16 } : Case) == false
#guard violates ({ document := DocumentKind.internalAdministrativeDocument, digitsPrinted := 16 } : Case) == false
#guard violates ({ document := DocumentKind.retainedSignedReceipt, digitsPrinted := 16, printDate := { year := 2008, month := 12, day := 31 } } : Case) == false
#guard violates ({ document := DocumentKind.retainedSignedReceipt, digitsPrinted := 16, printDate := { year := 2009, month := 1, day := 1 } } : Case) == true
#guard violates ({ document := DocumentKind.retainedPinReceipt, expirationDatePrinted := true, printDate := { year := 2008, month := 6, day := 1 } } : Case) == false
#guard violates ({ document := DocumentKind.retainedPinReceipt, expirationDatePrinted := true, printDate := { year := 2010, month := 6, day := 1 } } : Case) == true
#guard violates ({ digitsPrinted := 16, printDate := { year := 2008, month := 1, day := 1 } } : Case) == true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- 4 digits, no expiration date (P01 P02): not more than last five digits
#guard (violates {digitsPrinted := 4} == false)

-- exactly 5 digits (P01 P02): five digits is allowed
#guard (violates {digitsPrinted := 5} == false)

-- 6 digits on cardholder receipt (P01 P02): more than five digits
#guard (violates {digitsPrinted := 6} == true)

-- expiration date printed (P01 P02): expiration date may not be printed
#guard (violates {digitsPrinted := 4, expirationDatePrinted := true} == true)

-- no digits but expiration date (P01 P02): expiration date alone violates
#guard (violates {digitsPrinted := 0, expirationDatePrinted := true} == true)

-- does not accept cards (P01): rule only for those accepting cards
#guard (violates {acceptsCards := false, digitsPrinted := 16, expirationDatePrinted := true} == false)

-- handwritten or imprint (P05): applies only to electronically printed receipts
#guard (violates {electronicallyPrinted := false, digitsPrinted := 16, expirationDatePrinted := true} == false)

-- internal administrative document (P06): internal documents excluded
#guard (violates {document := DocumentKind.internalAdministrativeDocument, digitsPrinted := 16, expirationDatePrinted := true} == false)

-- retained signed receipt day before 2009 (P03 P07): (a)(2) not yet operative
#guard (violates {document := DocumentKind.retainedSignedReceipt, printDate := {year := 2008, month := 12, day := 31}, digitsPrinted := 16} == false)

-- retained signed receipt on 2009-01-01 (P03 P07): (a)(2) operative from that day
#guard (violates {document := DocumentKind.retainedSignedReceipt, printDate := {year := 2009, month := 1, day := 1}, digitsPrinted := 6} == true)

-- retained signed receipt 2009 with 5 digits (P03 P07): five digits allowed
#guard (violates {document := DocumentKind.retainedSignedReceipt, printDate := {year := 2009, month := 1, day := 1}, digitsPrinted := 5} == false)

-- retained PIN receipt 2009-01-02 with expiration (P04 P07): (a)(3) operative
#guard (violates {document := DocumentKind.retainedPinReceipt, printDate := {year := 2009, month := 1, day := 2}, expirationDatePrinted := true} == true)

-- retained PIN receipt 2008-12-31 with expiration (P04 P07): (a)(3) not yet operative
#guard (violates {document := DocumentKind.retainedPinReceipt, printDate := {year := 2008, month := 12, day := 31}, expirationDatePrinted := true} == false)

-- retained PIN receipt mid-2008 (P04 P07): (a)(3) not yet operative
#guard (violates {document := DocumentKind.retainedPinReceipt, printDate := {year := 2008, month := 6, day := 15}, digitsPrinted := 16} == false)

-- cardholder receipt in 2008 (P02 P07): delay applies only to (a)(2),(a)(3)
#guard (violates {printDate := {year := 2008, month := 6, day := 1}, digitsPrinted := 6} == true)

-- retained signed receipt 2024 handwritten (P03 P05): not electronically printed
#guard (violates {document := DocumentKind.retainedSignedReceipt, electronicallyPrinted := false, digitsPrinted := 16} == false)

end CaliforniaLaw.CIV.S1747_09
