/-!
# Civil Code § 1745

Status: **passed**

## The law

Stats. 1988, Ch. 819, Sec. 4. In force from between 1988-01-01 and 1990-01-01 (exact day not in files).

**P01** (a) An art dealer, including a dealer consignee, who offers or sells a multiple in, into or from this state without providing the certificate of authenticity required in Sections 1742 and 1744 of this title for any time period, or who provides information which is mistaken, erroneous or untrue, except for harmless errors, such as typographical errors, shall be liable to the purchaser of the multiple.

**P02** The art dealer’s liability shall consist of the consideration paid by the purchaser for the multiple, with interest at the legal rate thereon, upon the return of the multiple in the condition in which received by the purchaser.

**P03** (b) In any case in which an art dealer, including a dealer consignee, willfully offers or sells a multiple in violation of this title, the person purchasing such multiple may recover from the art dealer, including a dealer consignee, who offers or sells such multiple an amount equal to three times the amount required under subdivision (a).

**P04** (c) No action shall be maintained to enforce any liability under this section unless brought within one year after discovery of the violation upon which it is based and in no event more than three years after the multiple was sold.

**P05** (d) In any action to enforce any provision of this title, the court may allow the prevailing purchaser the costs of the action together with reasonable attorneys’ and expert witnesses’ fees.

**P06** In the event, however, the court determines that an action to
enforce was brought in bad faith, it may allow such expenses to the seller as it deems appropriate.

**P07** (e) These remedies shall not bar or be deemed inconsistent with a claim for damages or with the exercise of additional remedies otherwise available to the purchaser.

**P08** (f) In any proceeding in which an art dealer relies upon a disclaimer of knowledge as to any relevant information set forth in Section 1744 for any time period, such disclaimer shall be effective unless the claimant is able to establish that the art dealer failed to make reasonable inquiries, according to the custom and usage of the trade, to ascertain the relevant information or that such relevant information would have been ascertained as a result of such reasonable inquiries.
-/

/-!
## Choices made where the text is open

- P08: A disclaimer of knowledge concerns "information set forth in Section 1744". I applied it to both a missing certificate and wrong information (as the header describes). Should it excuse only wrong information? Please confirm.
- P01: "for any time period" is not defined in this section; I ignored it.
- P03: "three times the amount required under subdivision (a)" is read as three times (price + interest), not price plus three times. Please confirm.
- P04: "within one year after discovery" and "three years after the sale" are read as inclusive of the anniversary date (filing on the anniversary is timely). Please confirm.
- P02/P03: Treble damages depend on the multiple being returned; I applied the return condition to the tripled amount too.
- Header: no fact says whether the dealer actually knew of the wrong information, or whether a "harmless error" applies to a missing certificate; I assumed harmlessness only matters for wrong information.
- Header: the date of the dealer's reasonable inquiries and the date the section took effect (exact day not in files) are not modelled.
- Filing exactly on the one-year anniversary of discovery, or exactly on the three-year anniversary of sale: whether "within one year after" / "no more than three years after" includes that day.
- Whether a disclaimer of knowledge (P08) defeats liability for a missing certificate, as opposed to wrong information.
- Willful violation where there is no (a) liability (e.g. a different violation of the title): what amount is trebled.
-/

/-!
## Points a checker marked as unclear or missing

- P08 makes a disclaimer of knowledge 'effective'. The code lets an effective disclaimer wipe out liability for a missing certificate too, not just for wrong information. On a narrower reading, a disclaimer about a particular item of 1744 information can't excuse failing to provide the certificate at all. In that case dealerLiable {certificateMissing := true, dealerReliesOnDisclaimer := true} would be true, but the code returns false.
- addYears on Feb 29 produces a non-existent date. The ordering still treats Feb 28 as timely and Mar 1 as late.
- P05-P07 (costs and fees for the prevailing purchaser, expenses to the seller for bad-faith actions, other remedies preserved) are not modeled.
-/

namespace CaliforniaLaw.CIV.S1745

/-- A calendar date. -/
structure Date where
  /-- Year, e.g. 1990. -/
  year : Nat := 0
  /-- Month 1-12. -/
  month : Nat := 1
  /-- Day of month 1-31. -/
  day : Nat := 1
  deriving DecidableEq, Repr

/-- Facts about one sale of a multiple (art print) by an art dealer to a purchaser (P01-P08). -/
structure Case where
  /-- The seller is an art dealer, including a dealer consignee (P01). -/
  sellerIsArtDealer : Bool := true
  /-- The dealer offered or sold the multiple in, into or from California (P01). -/
  soldInOrFromCalifornia : Bool := true
  /-- The dealer failed to provide the certificate of authenticity required by Sections 1742 and 1744 (P01). -/
  certificateMissing : Bool := false
  /-- The dealer provided information that was mistaken, erroneous or untrue (P01). -/
  infoWrong : Bool := false
  /-- The wrong information is only a harmless error such as a typographical error (P01). -/
  errorIsHarmless : Bool := false
  /-- The dealer willfully offered or sold the multiple in violation of this title (P03). -/
  willfulViolation : Bool := false
  /-- Consideration the purchaser paid for the multiple, in cents (P02). -/
  pricePaidCents : Nat := 0
  /-- Interest at the legal rate on the price paid, accrued to the time of judgment, in cents (P02). -/
  legalInterestCents : Nat := 0
  /-- The purchaser returns the multiple in the condition in which it was received (P02). -/
  returnedInReceivedCondition : Bool := true
  /-- The dealer relies on a disclaimer of knowledge about information required by Section 1744 (P08). -/
  dealerReliesOnDisclaimer : Bool := false
  /-- The claimant establishes that the dealer failed to make reasonable inquiries per trade custom, or that reasonable inquiries would have found the information (P08). -/
  claimantShowsInadequateInquiry : Bool := false
  /-- Date the multiple was sold (P04). -/
  saleDate : Date := {}
  /-- Date the purchaser discovered the violation (P04). -/
  discoveryDate : Date := {}
  /-- Date the action was brought (P04). -/
  filingDate : Date := {}
  deriving DecidableEq, Repr

-- Helpers (not part of the law).
def dateKey (d : Date) : Nat := d.year * 10000 + d.month * 100 + d.day
def dateLe (a b : Date) : Bool := decide (dateKey a ≤ dateKey b)
def addYears (d : Date) (n : Nat) : Date := { d with year := d.year + n }
def mkDate (y m dd : Nat) : Date := { year := y, month := m, day := dd }

/-- Whether the dealer is liable under subdivision (a) at all: violation (missing certificate, or wrong information that is not a harmless error) and not excused by an effective disclaimer of knowledge (P08). Does not cover timeliness. -/
/- P01: "An art dealer, including a dealer consignee, who offers or sells a multiple in, into or from
   this state without providing the certificate of authenticity required in Sections 1742 and 1744 ...
   or who provides information which is mistaken, erroneous or untrue, except for harmless errors, such
   as typographical errors, shall be liable to the purchaser of the multiple."
   P08: "such disclaimer shall be effective unless the claimant is able to establish that the art dealer
   failed to make reasonable inquiries ... or that such relevant information would have been ascertained".
   Reading: harmless-error exception attaches only to wrong information; an effective disclaimer excuses
   liability (applied to both kinds of violation; see the open points above). -/
def dealerLiable (c : Case) : Bool :=
  c.sellerIsArtDealer && c.soldInOrFromCalifornia &&
  (c.certificateMissing || (c.infoWrong && !c.errorIsHarmless)) &&
  !(c.dealerReliesOnDisclaimer && !c.claimantShowsInadequateInquiry)

/-- Amount in cents the purchaser can recover from the dealer under (a) and (b): price plus legal interest (zero if the multiple is not returned in received condition or not liable), tripled if willful. Does not cover attorney fees, costs, other damages (P05-P07), or the time bar. -/
/- P02: "The art dealer's liability shall consist of the consideration paid by the purchaser for the
   multiple, with interest at the legal rate thereon, upon the return of the multiple in the condition
   in which received by the purchaser."
   P03: "the person purchasing such multiple may recover ... an amount equal to three times the amount
   required under subdivision (a)." Read as 3 x (price + interest). -/
def recoveryCents (c : Case) : Nat :=
  if dealerLiable c && c.returnedInReceivedCondition then
    (c.pricePaidCents + c.legalInterestCents) * (if c.willfulViolation then 3 else 1)
  else 0

/-- Whether the action was brought in time under (c): within one year after discovery and in no event more than three years after the sale. 1 = timely, 0 = barred. -/
/- P04: "No action shall be maintained to enforce any liability under this section unless brought within
   one year after discovery of the violation upon which it is based and in no event more than three
   years after the multiple was sold." Both limits must hold; anniversary day counts as in time. -/
def actionTimely (c : Case) : Nat :=
  if dateLe c.filingDate (addYears c.discoveryDate 1) && dateLe c.filingDate (addYears c.saleDate 3) then 1 else 0

#guard actionTimely { saleDate := mkDate 1990 1 1, discoveryDate := mkDate 1990 6 1, filingDate := mkDate 1991 6 1 } == 1
#guard actionTimely { saleDate := mkDate 1990 1 1, discoveryDate := mkDate 1990 6 1, filingDate := mkDate 1991 6 2 } == 0
#guard actionTimely { saleDate := mkDate 1990 1 1, discoveryDate := mkDate 1992 6 1, filingDate := mkDate 1993 1 1 } == 1
#guard actionTimely { saleDate := mkDate 1990 1 1, discoveryDate := mkDate 1992 6 1, filingDate := mkDate 1993 1 2 } == 0
#guard recoveryCents { pricePaidCents := 100000, legalInterestCents := 5000, certificateMissing := true } == 105000
#guard recoveryCents { pricePaidCents := 100000, legalInterestCents := 5000, certificateMissing := true, willfulViolation := true } == 315000
#guard recoveryCents { pricePaidCents := 100000, certificateMissing := true, returnedInReceivedCondition := false } == 0
#guard dealerLiable { infoWrong := true, errorIsHarmless := true } == false
#guard dealerLiable { infoWrong := true } == true
#guard dealerLiable { certificateMissing := true } == true
#guard dealerLiable { certificateMissing := true, dealerReliesOnDisclaimer := true } == false
#guard dealerLiable { certificateMissing := true, dealerReliesOnDisclaimer := true, claimantShowsInadequateInquiry := true } == true
#guard dealerLiable { certificateMissing := true, sellerIsArtDealer := false } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- no violation (P01): no missing certificate, no wrong info
#guard (dealerLiable {} == false)

-- certificate missing (P01): no certificate of authenticity
#guard (dealerLiable {certificateMissing := true} == true)

-- wrong info not harmless (P01): untrue information
#guard (dealerLiable {infoWrong := true} == true)

-- harmless typo (P01): harmless errors excepted
#guard (dealerLiable {infoWrong := true, errorIsHarmless := true} == false)

-- disclaimer, no showing (P01 P08): disclaimer effective
#guard (dealerLiable {infoWrong := true, dealerReliesOnDisclaimer := true, claimantShowsInadequateInquiry := false} == false)

-- disclaimer defeated (P01 P08): claimant shows inadequate inquiry
#guard (dealerLiable {infoWrong := true, dealerReliesOnDisclaimer := true, claimantShowsInadequateInquiry := true} == true)

-- not an art dealer (P01): only art dealers
#guard (dealerLiable {sellerIsArtDealer := false, certificateMissing := true} == false)

-- not in or from California (P01): in, into or from this state
#guard (dealerLiable {soldInOrFromCalifornia := false, certificateMissing := true} == false)

-- recovery price plus interest (P02): 100000 + 5000
#guard (recoveryCents {certificateMissing := true, pricePaidCents := 100000, legalInterestCents := 5000} == 105000)

-- willful treble (P02 P03): 3 x 105000
#guard (recoveryCents {certificateMissing := true, willfulViolation := true, pricePaidCents := 100000, legalInterestCents := 5000} == 315000)

-- not returned (P02): upon return of the multiple
#guard (recoveryCents {certificateMissing := true, pricePaidCents := 100000, legalInterestCents := 5000, returnedInReceivedCondition := false} == 0)

-- not liable no recovery (P01 P02): no violation
#guard (recoveryCents {pricePaidCents := 100000, legalInterestCents := 5000} == 0)

-- harmless error no recovery (P01 P02): harmless error
#guard (recoveryCents {infoWrong := true, errorIsHarmless := true, pricePaidCents := 100000} == 0)

-- timely well within both (P04): within one year of discovery and three of sale
#guard (actionTimely {saleDate := ⟨2000, 1, 1⟩, discoveryDate := ⟨2000, 6, 1⟩, filingDate := ⟨2001, 1, 15⟩} == 1)

-- one day under a year after discovery (P04): within one year
#guard (actionTimely {saleDate := ⟨2000, 1, 1⟩, discoveryDate := ⟨2000, 6, 1⟩, filingDate := ⟨2001, 5, 31⟩} == 1)

-- one day over a year after discovery (P04): more than one year after discovery
#guard (actionTimely {saleDate := ⟨2000, 1, 1⟩, discoveryDate := ⟨2000, 6, 1⟩, filingDate := ⟨2001, 6, 2⟩} == 0)

-- one day over three years after sale (P04): more than three years after sale
#guard (actionTimely {saleDate := ⟨2000, 3, 1⟩, discoveryDate := ⟨2002, 12, 1⟩, filingDate := ⟨2003, 3, 2⟩} == 0)

-- just under three years after sale (P04): within both limits
#guard (actionTimely {saleDate := ⟨2000, 3, 1⟩, discoveryDate := ⟨2002, 12, 1⟩, filingDate := ⟨2003, 2, 28⟩} == 1)

-- far too late (P04): both limits passed
#guard (actionTimely {saleDate := ⟨2000, 1, 1⟩, discoveryDate := ⟨2000, 6, 1⟩, filingDate := ⟨2003, 6, 1⟩} == 0)

end CaliforniaLaw.CIV.S1745
