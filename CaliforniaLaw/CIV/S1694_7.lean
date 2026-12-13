/-!
# Civil Code § 1694.7

Status: **passed**

## The law

Stats. 1993, Ch. 359, Sec. 4 (AB 1323, 1993-94 session). In force from 1994-01-01.

**P01** (a) A weight loss contract shall be in writing.

**P02** A copy of the contract shall be provided to the buyer at the time he or she signs the contract.

**P03** (b) Every weight loss contract shall contain on its face, and in close proximity to the space reserved for the signature of the buyer, a conspicuous statement in a size equal to at least 10-point boldface type, as follows:
“You, the buyer, may cancel this agreement, without any
penalty or obligation, at any time prior to midnight of the original contract seller’s third business day following the date of this contract, excluding Sundays and holidays.

**P04** To cancel this agreement, mail or deliver a signed and dated notice, or send a telegram which states that you, the buyer, are canceling this agreement, or words of similar effect.

**P05** This notice shall be sent to:
(Name of the business that sold you the contract)
|
(Address of the business that sold you the contract) .”
|

**P06** (c) The weight loss contract shall contain on the first page, in a type size no smaller than that generally used in the body of the document, the name and address of the weight loss program operator to which the notice of cancellation is to be mailed; and the date the buyer signed the contract.

**P07** (d) No weight loss contract shall require payments or financing by the buyer over a period in excess of two years from the date the contract is entered into, nor shall the term of any such contract be measured by the life of the buyer.

**P08** The services to be rendered to the buyer under the contract shall not extend for more than three years after the date the contract is entered into.

**P09** (e) If a weight loss contract is not in compliance with this chapter, the buyer may, at any time, cancel the contract.
-/

/-!
## Choices made where the text is open

- P09 says "this chapter" not "this section": modelled as only the requirements of this section; other chapter provisions are not in the header.
- "Over a period in excess of two years" and "more than three years": exactly two or three years is allowed. A Feb 29 contract date has no anniversary two or three years later; modelled by date order.
- "Payments or financing ... over a period": the header gives only the last payment date, so the period is measured from contract date to that date.
- The statement checks (P03-P05) use the header's single flags; the "10-point boldface" is checked as statementPoints >= 10 plus the bold/worded flag.
- P01 "in writing" and P02 "copy at time of signing" are treated as plain facts.
- Header may be missing facts: whether the signing date on the first page matches the actual signing date, and whether the cancellation notice states the right three-business-day period.
- Contract dated February 29: what date is exactly two or three years later for the payment and service limits.
- Payment or service end date before the contract date (inconsistent facts).
-/

/-!
## Points a checker marked as unclear or missing

- for a contract entered into on Feb 29, addYears produces Feb 29 of a non-leap year. In practice Feb 28 is allowed and Mar 1 is not. Whether 'two years from' a Feb 29 date ends on Feb 28 or Mar 1 is genuinely ambiguous.
- 'conspicuous', 'boldface' and the required wording (P03-P05) are merged into one Bool, statementBoldAndWordedCorrectly. Each requirement is still conjunctive, so any failure gives non-compliance, which matches the text.
- the 10-point minimum is inclusive (10 passes, 9 fails), which matches 'at least 10-point'. The 2-year and 3-year limits are also inclusive, which matches 'in excess of' and 'more than'.
- P09 gives the cancel-at-any-time right for non-compliance with 'this chapter', not just this section. buyerMayCancelAnytime checks only P01-P08. A contract that breaks another section of the chapter would still give false, and the facts cannot express that breach.
- P07 limits 'payments or financing' over more than two years. The model has only lastPaymentDate. A financing arrangement that runs past the last scheduled buyer payment cannot be expressed separately.
-/

namespace CaliforniaLaw.CIV.S1694_7

/-- A calendar date. -/
structure Date where
  /-- Year. -/
  year : Nat := 2000
  /-- Month 1-12. -/
  month : Nat := 1
  /-- Day of month. -/
  day : Nat := 1
  deriving DecidableEq, Repr

structure Case where
  /-- Contract is in writing (P01). -/
  inWriting : Bool := true
  /-- Buyer was given a copy at the time of signing (P02). -/
  copyGivenAtSigning : Bool := true
  /-- The cancellation statement of P03-P05 appears on the face of the contract with the seller's name and address filled in (P03-P05). -/
  statementPresent : Bool := true
  /-- The statement is in close proximity to the buyer's signature space (P03). -/
  statementNearSignature : Bool := true
  /-- Boldface type size of the statement in points (P03). -/
  statementPoints : Nat := 10
  /-- The statement is in boldface and conspicuous, with the required wording (P03, P04). -/
  statementBoldAndWordedCorrectly : Bool := true
  /-- First page states the name and address of the program operator to which notice is mailed (P06). -/
  firstPageNameAddress : Bool := true
  /-- First page states the date the buyer signed (P06). -/
  firstPageSigningDate : Bool := true
  /-- Type of those first-page items is no smaller than that generally used in the body (P06). -/
  firstPageTypeSizeOk : Bool := true
  /-- Date the contract was entered into (P07, P08). -/
  contractDate : Date := {}
  /-- Date of the last required payment or financing payment (P07). -/
  lastPaymentDate : Date := {}
  /-- Contract term is measured by the life of the buyer (P07). -/
  termMeasuredByBuyerLife : Bool := false
  /-- Date the services end under the contract (P08). -/
  servicesEndDate : Date := {}
  deriving DecidableEq, Repr

/-- Helper: a is on or before b (lexicographic on year, month, day). -/
def dateLe (a b : Date) : Bool :=
  decide (a.year < b.year) ||
    (decide (a.year = b.year) &&
      (decide (a.month < b.month) || (decide (a.month = b.month) && decide (a.day ≤ b.day))))

/-- Helper: the same month and day, n years later. A Feb 29 anniversary is compared
    lexicographically, so it falls between Feb 28 and Mar 1. -/
def addYears (d : Date) (n : Nat) : Date := { d with year := d.year + n }

/-- Whether the weight loss contract complies with the requirements of this section (P01-P08). -/
-- P01: "A weight loss contract shall be in writing."
-- P02: "A copy of the contract shall be provided to the buyer at the time he or she signs the contract."
-- P03-P05: "Every weight loss contract shall contain on its face, and in close proximity to the space
-- reserved for the signature of the buyer, a conspicuous statement in a size equal to at least
-- 10-point boldface type ..."
-- P06: "shall contain on the first page, in a type size no smaller than that generally used in the
-- body of the document, the name and address of the weight loss program operator ...; and the date
-- the buyer signed the contract."
-- P07: "No weight loss contract shall require payments or financing by the buyer over a period in
-- excess of two years from the date the contract is entered into, nor shall the term of any such
-- contract be measured by the life of the buyer."
-- P08: "The services ... shall not extend for more than three years after the date the contract is entered into."
-- Exactly two years / three years is allowed ("in excess of", "more than").
def compliesWithSection (c : Case) : Bool :=
  c.inWriting && c.copyGivenAtSigning
    && c.statementPresent && c.statementNearSignature
    && decide (10 ≤ c.statementPoints) && c.statementBoldAndWordedCorrectly
    && c.firstPageNameAddress && c.firstPageSigningDate && c.firstPageTypeSizeOk
    && dateLe c.lastPaymentDate (addYears c.contractDate 2)
    && !c.termMeasuredByBuyerLife
    && dateLe c.servicesEndDate (addYears c.contractDate 3)

/-- Whether the buyer may cancel at any time because the contract does not comply with this section (P09).
    Does NOT cover the separate three-business-day right to cancel in Section 1694.6. -/
-- P09: "If a weight loss contract is not in compliance with this chapter, the buyer may, at any time,
-- cancel the contract."  Read "this chapter" as the requirements modelled here.
def buyerMayCancelAnytime (c : Case) : Bool := !compliesWithSection c

#guard compliesWithSection { contractDate := { year := 2020, month := 5, day := 1 }, lastPaymentDate := { year := 2020, month := 5, day := 1 }, servicesEndDate := { year := 2020, month := 5, day := 1 } } = true
-- exactly two years / three years: allowed
#guard compliesWithSection { contractDate := { year := 2020, month := 5, day := 1 }, lastPaymentDate := { year := 2022, month := 5, day := 1 }, servicesEndDate := { year := 2023, month := 5, day := 1 } } = true
-- one day over two years
#guard compliesWithSection { contractDate := { year := 2020, month := 5, day := 1 }, lastPaymentDate := { year := 2022, month := 5, day := 2 }, servicesEndDate := { year := 2020, month := 5, day := 1 } } = false
-- one day over three years
#guard compliesWithSection { contractDate := { year := 2020, month := 5, day := 1 }, lastPaymentDate := { year := 2020, month := 5, day := 1 }, servicesEndDate := { year := 2023, month := 5, day := 2 } } = false
-- one day under two years
#guard compliesWithSection { contractDate := { year := 2020, month := 5, day := 1 }, lastPaymentDate := { year := 2022, month := 4, day := 30 }, servicesEndDate := { year := 2020, month := 5, day := 1 } } = true
-- type size 9 vs 10
#guard compliesWithSection { statementPoints := 9 } = false
#guard compliesWithSection { statementPoints := 10 } = true
#guard compliesWithSection { termMeasuredByBuyerLife := true } = false
#guard compliesWithSection { inWriting := false } = false
#guard buyerMayCancelAnytime { copyGivenAtSigning := false } = true
#guard buyerMayCancelAnytime {} = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- fully compliant defaults (P01 P02 P03 P06 P07 P08): all requirements met, dates equal
#guard (compliesWithSection {} == true)

-- not in writing (P01): must be in writing
#guard (compliesWithSection {inWriting := false} == false)

-- no copy at signing (P02): copy required at signing
#guard (compliesWithSection {copyGivenAtSigning := false} == false)

-- statement 9 point (P03): at least 10-point
#guard (compliesWithSection {statementPoints := 9} == false)

-- statement 10 point (P03): exactly 10 ok
#guard (compliesWithSection {statementPoints := 10} == true)

-- statement 11 point (P03): over 10 ok
#guard (compliesWithSection {statementPoints := 11} == true)

-- statement missing (P03 P04 P05): statement required
#guard (compliesWithSection {statementPresent := false} == false)

-- statement far from signature (P03): close proximity required
#guard (compliesWithSection {statementNearSignature := false} == false)

-- statement not bold (P03 P04): boldface, conspicuous, wording
#guard (compliesWithSection {statementBoldAndWordedCorrectly := false} == false)

-- no signing date on first page (P06): (c)
#guard (compliesWithSection {firstPageSigningDate := false} == false)

-- no operator name/address on first page (P06): (c)
#guard (compliesWithSection {firstPageNameAddress := false} == false)

-- first page type too small (P06): (c) type size
#guard (compliesWithSection {firstPageTypeSizeOk := false} == false)

-- payments exactly two years (P07): not in excess of two years
#guard (compliesWithSection {contractDate := {year := 2020, month := 3, day := 15}, lastPaymentDate := {year := 2022, month := 3, day := 15}, servicesEndDate := {year := 2020, month := 3, day := 15}} == true)

-- payments two years and one day (P07): in excess of two years
#guard (compliesWithSection {contractDate := {year := 2020, month := 3, day := 15}, lastPaymentDate := {year := 2022, month := 3, day := 16}, servicesEndDate := {year := 2020, month := 3, day := 15}} == false)

-- payments two years less one day (P07): within two years
#guard (compliesWithSection {contractDate := {year := 2020, month := 3, day := 15}, lastPaymentDate := {year := 2022, month := 3, day := 14}, servicesEndDate := {year := 2020, month := 3, day := 15}} == true)

-- services exactly three years (P08): not more than three years
#guard (compliesWithSection {contractDate := {year := 2020, month := 3, day := 15}, lastPaymentDate := {year := 2020, month := 3, day := 15}, servicesEndDate := {year := 2023, month := 3, day := 15}} == true)

-- services three years and one day (P08): more than three years
#guard (compliesWithSection {contractDate := {year := 2020, month := 3, day := 15}, lastPaymentDate := {year := 2020, month := 3, day := 15}, servicesEndDate := {year := 2023, month := 3, day := 16}} == false)

-- services three years less one day (P08): within three years
#guard (compliesWithSection {contractDate := {year := 2020, month := 3, day := 15}, lastPaymentDate := {year := 2020, month := 3, day := 15}, servicesEndDate := {year := 2023, month := 3, day := 14}} == true)

-- payments 2 years 1 month, services 3 years less a month (P07 P08): payment period too long
#guard (compliesWithSection {contractDate := {year := 2020, month := 3, day := 15}, lastPaymentDate := {year := 2022, month := 4, day := 15}, servicesEndDate := {year := 2023, month := 2, day := 15}} == false)

-- both at limits (P07 P08): both exactly at limits
#guard (compliesWithSection {contractDate := {year := 2020, month := 3, day := 15}, lastPaymentDate := {year := 2022, month := 3, day := 15}, servicesEndDate := {year := 2023, month := 3, day := 15}} == true)

-- term measured by life (P07): prohibited
#guard (compliesWithSection {termMeasuredByBuyerLife := true} == false)

-- may not cancel compliant contract anytime (P09): complies
#guard (buyerMayCancelAnytime {} == false)

-- may cancel 9-point statement (P03 P09): noncompliant
#guard (buyerMayCancelAnytime {statementPoints := 9} == true)

-- may cancel services too long (P08 P09): noncompliant
#guard (buyerMayCancelAnytime {contractDate := {year := 2020, month := 3, day := 15}, lastPaymentDate := {year := 2020, month := 3, day := 15}, servicesEndDate := {year := 2023, month := 3, day := 16}} == true)

end CaliforniaLaw.CIV.S1694_7
