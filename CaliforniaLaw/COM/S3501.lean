/-!
# Commercial Code § 3501

Status: **passed**

## The law

Stats. 1992, Ch. 914, Sec. 6 (SB 833, 1991-92 session). In force from 1993-01-01.

**P01** (a) “Presentment” means a demand made by or on behalf of a person entitled to enforce an instrument (1) to pay the instrument made to the drawee or a party obliged to pay the instrument or, in the case of a note or accepted draft payable at a bank, to the bank, or (2) to accept a draft made to the drawee.

**P02** (b) The following rules are subject to Division 4 (commencing with Section 4101), agreement of the parties, and clearinghouse rules and the like:

**P03** (1) Presentment may be made at the place of payment of the instrument and shall be made at the place of payment if the instrument is payable at a bank in the United States; may be made by any commercially reasonable means, including an oral, written, or electronic communication; is effective when the demand for payment or acceptance is received by the person to whom presentment is made; and is effective if made to any one of two or more makers, acceptors, drawees, or other payors.

**P04** (2) Upon demand of the person to whom presentment is made, the person making presentment shall (A) exhibit the instrument, (B) give reasonable identification and, if presentment is made on behalf of another person, reasonable evidence of authority to do so, and (C) sign a receipt on the instrument for any payment made or surrender the instrument if full payment is made.

**P05** (3) Without dishonoring the instrument, the party to whom presentment is made may (A) return the instrument for lack of a necessary indorsement, or (B) refuse payment or acceptance for failure of the presentment to comply with the terms of the instrument, an agreement of the parties, or other applicable law or rule.

**P06** (4) The party to whom presentment is made may treat presentment as occurring on the next business day after the day of presentment if the party to whom presentment is made has established a cutoff hour not earlier than 2 p.m. for the receipt and processing of instruments presented for payment or acceptance and presentment is made after the cutoff hour.
-/

/-!
## Choices made where the text is open

- "After the cutoff hour" is read as strictly later than the cutoff minute; presentment exactly at the cutoff is not after it.
- "Not earlier than 2 p.m." is read as cutoff >= 840 minutes.
- Remaining sub-rules of (b)(1) (means of presentment, effective on receipt, any one of several makers) have no header field and are not modelled.
- Whether "subject to Division 4, agreement, clearinghouse rules" means any such rule displaces the whole rule or only a conflicting part is left to the single displacedByOtherRules flag.
-/

/-!
## Points a checker marked as unclear or missing

- When Division 4, an agreement or clearinghouse rules 'provide differently' (P02), the code returns false for both rules. What the other rule actually requires is unknown, so a single flag cannot capture it.
- P01 (definition), P04 and P05 are not modeled.
-/

namespace CaliforniaLaw.COM.S3501

/-- Facts about a presentment of an instrument (COM 3501). -/
structure Case where
  /-- The instrument is payable at a bank in the United States (P03). -/
  payableAtBankInUS : Bool := false
  /-- Division 4, an agreement of the parties, or clearinghouse rules and the like provide differently from the rules in subdivision (b) (P02). -/
  displacedByOtherRules : Bool := false
  /-- The party to whom presentment is made has established a cutoff hour for receipt and processing of instruments presented (P06). -/
  hasCutoffHour : Bool := false
  /-- The cutoff hour, in minutes after midnight (for example 2 p.m. = 840). Only meaningful if `hasCutoffHour` (P06). -/
  cutoffMinuteOfDay : Nat := 0
  /-- The time presentment was made, in minutes after midnight on the day of presentment (P06). -/
  presentedMinuteOfDay : Nat := 0
  deriving DecidableEq, Repr

/- (b) "The following rules are subject to Division 4 ..., agreement of the parties, and clearinghouse
rules and the like: (1) Presentment may be made at the place of payment of the instrument and shall be
made at the place of payment if the instrument is payable at a bank in the United States ..." -/
/-- Whether presentment must be made at the place of payment (P03): true when the instrument is payable at a bank in the United States and no other rule displaces subdivision (b). Does NOT cover where presentment may (but need not) be made. -/
def mustPresentAtPlaceOfPayment (c : Case) : Bool :=
  c.payableAtBankInUS && !c.displacedByOtherRules

/- (4) "The party to whom presentment is made may treat presentment as occurring on the next business day
after the day of presentment if the party ... has established a cutoff hour not earlier than 2 p.m. for
the receipt and processing of instruments presented for payment or acceptance and presentment is made
after the cutoff hour." Cutoff of exactly 840 qualifies ("not earlier than"); presented exactly at the
cutoff is not "after". -/
/-- Whether the party to whom presentment is made may treat presentment as occurring on the next business day (P06): a cutoff hour not earlier than 2 p.m. (840 minutes) is established, presentment is after the cutoff, and no other rule displaces subdivision (b). Does NOT say what that business day's date is. -/
def mayTreatAsNextBusinessDay (c : Case) : Bool :=
  !c.displacedByOtherRules && c.hasCutoffHour && decide (840 ≤ c.cutoffMinuteOfDay) &&
    decide (c.cutoffMinuteOfDay < c.presentedMinuteOfDay)

#guard mustPresentAtPlaceOfPayment { payableAtBankInUS := true } == true
#guard mustPresentAtPlaceOfPayment { payableAtBankInUS := true, displacedByOtherRules := true } == false
#guard mustPresentAtPlaceOfPayment {} == false
#guard mayTreatAsNextBusinessDay { hasCutoffHour := true, cutoffMinuteOfDay := 840, presentedMinuteOfDay := 841 } == true
#guard mayTreatAsNextBusinessDay { hasCutoffHour := true, cutoffMinuteOfDay := 840, presentedMinuteOfDay := 840 } == false
#guard mayTreatAsNextBusinessDay { hasCutoffHour := true, cutoffMinuteOfDay := 839, presentedMinuteOfDay := 900 } == false
#guard mayTreatAsNextBusinessDay { hasCutoffHour := true, cutoffMinuteOfDay := 900, presentedMinuteOfDay := 901 } == true
#guard mayTreatAsNextBusinessDay { hasCutoffHour := false, cutoffMinuteOfDay := 900, presentedMinuteOfDay := 1000 } == false
#guard mayTreatAsNextBusinessDay { hasCutoffHour := true, cutoffMinuteOfDay := 900, presentedMinuteOfDay := 1000, displacedByOtherRules := true } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- payable at US bank (P03): shall be made at place of payment
#guard (mustPresentAtPlaceOfPayment { payableAtBankInUS := true } == true)

-- not payable at bank (P03): may, not must
#guard (mustPresentAtPlaceOfPayment {} == false)

-- payable at bank but displaced (P02 P03): rules subject to Division 4, agreement, clearinghouse rules
#guard (mustPresentAtPlaceOfPayment { payableAtBankInUS := true, displacedByOtherRules := true } == false)

-- displaced, not at bank (P02 P03): neither
#guard (mustPresentAtPlaceOfPayment { displacedByOtherRules := true } == false)

-- bank, cutoff facts irrelevant (P03): place rule independent of cutoff
#guard (mustPresentAtPlaceOfPayment { payableAtBankInUS := true, hasCutoffHour := true, cutoffMinuteOfDay := 840, presentedMinuteOfDay := 900 } == true)

-- cutoff exactly 2 pm, presented 1 minute after (P06): cutoff not earlier than 2 pm; after cutoff
#guard (mayTreatAsNextBusinessDay { hasCutoffHour := true, cutoffMinuteOfDay := 840, presentedMinuteOfDay := 841 } == true)

-- cutoff 1:59 pm (P06): cutoff earlier than 2 pm
#guard (mayTreatAsNextBusinessDay { hasCutoffHour := true, cutoffMinuteOfDay := 839, presentedMinuteOfDay := 900 } == false)

-- cutoff 2:01 pm, presented after (P06): cutoff later than 2 pm
#guard (mayTreatAsNextBusinessDay { hasCutoffHour := true, cutoffMinuteOfDay := 841, presentedMinuteOfDay := 842 } == true)

-- presented one minute before cutoff (P06): not after the cutoff
#guard (mayTreatAsNextBusinessDay { hasCutoffHour := true, cutoffMinuteOfDay := 840, presentedMinuteOfDay := 839 } == false)

-- presented exactly at cutoff (P06): at the cutoff is not after it
#guard (mayTreatAsNextBusinessDay { hasCutoffHour := true, cutoffMinuteOfDay := 900, presentedMinuteOfDay := 900 } == false)

-- 3 pm cutoff, presented 3:01 (P06): after valid cutoff
#guard (mayTreatAsNextBusinessDay { hasCutoffHour := true, cutoffMinuteOfDay := 900, presentedMinuteOfDay := 901 } == true)

-- no cutoff established (P06): requires an established cutoff hour
#guard (mayTreatAsNextBusinessDay { cutoffMinuteOfDay := 900, presentedMinuteOfDay := 1000 } == false)

-- displaced by agreement (P02 P06): rules subject to other rules
#guard (mayTreatAsNextBusinessDay { displacedByOtherRules := true, hasCutoffHour := true, cutoffMinuteOfDay := 900, presentedMinuteOfDay := 1000 } == false)

-- early cutoff, late presentment (P06): noon cutoff is earlier than 2 pm
#guard (mayTreatAsNextBusinessDay { hasCutoffHour := true, cutoffMinuteOfDay := 720, presentedMinuteOfDay := 1000 } == false)

-- late cutoff, earlier presentment after 2 pm (P06): presented before cutoff
#guard (mayTreatAsNextBusinessDay { hasCutoffHour := true, cutoffMinuteOfDay := 1000, presentedMinuteOfDay := 950 } == false)

-- bank payable plus late presentment (P03 P06): valid cutoff, after it
#guard (mayTreatAsNextBusinessDay { payableAtBankInUS := true, hasCutoffHour := true, cutoffMinuteOfDay := 840, presentedMinuteOfDay := 1200 } == true)

end CaliforniaLaw.COM.S3501
