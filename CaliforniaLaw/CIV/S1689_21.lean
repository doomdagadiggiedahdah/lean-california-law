/-!
# Civil Code § 1689.21

Status: **passed**

## The law

Stats. 2025, Ch. 348, Sec. 6 (AB 1327, 2025-26 session). In force from 2026-01-01.

**P01** (a) In a seminar sales solicitation contract or offer, the buyer’s agreement or offer to purchase shall be written in the same language, e.g., Spanish, as principally used in the oral sales presentation, shall be dated, signed by the buyer, and shall contain in immediate proximity to the space reserved for the buyer’s signature, a conspicuous statement in a size equal to at least 10-point bold type, as follows:

**P02** (1) For a buyer who is a senior citizen: “You, the buyer, may cancel this transaction at any time prior to midnight of the fifth business day after the date of this transaction.

**P03** See the attached notice of cancellation form for an explanation of this right.”

**P04** (2) For all
other buyers: “You, the buyer, may cancel this transaction at any time prior to midnight of the third business day after the date of this transaction.

**P05** See the attached notice of cancellation form for an explanation of this right.”

**P06** (b) The agreement or offer to purchase shall contain on the first page, in a type size no smaller than that generally used in the body of the document, each of the following:

**P07** (1) The name, address, and email address of the seller to which the notice is to be sent.

**P08** (2) The date the buyer signed the agreement or offer to purchase.

**P09** (3) The telephone number of the seller, or the seller’s representative, to assist the buyer with locating and filling out the “Notice of Cancellation.”

**P10** (c) (1) The agreement or offer to purchase shall be accompanied by a completed form in duplicate, captioned “Notice of Cancellation,” which shall be attached to the agreement or offer to purchase and be easily detachable, and which shall contain in type of at least 10-point, the following statement written in the same language, e.g., Spanish, as used in the contract:
“Notice of Cancellation”
|
/enter date of transaction/
(Date)
|
You may cancel this transaction, without any penalty or obligation, within three business days from the above date.

**P11** If you cancel, any property traded in, any payments made by you under the contract or sale, and any negotiable instrument executed by you will be returned within 10 days following receipt by the seller of your cancellation notice, and any security interest arising out of the transaction will be canceled.

**P12** If you cancel, you must make available to the seller at your residence, in substantially as good condition as when received, any goods delivered to you under this contract or sale, or you
may, if you wish, comply with the instructions of the seller regarding the return shipment of the goods at the seller’s expense and risk.

**P13** If you do make the goods available to the seller and the seller does not pick them up within 20 days of the date of your notice of cancellation, you may retain or dispose of the goods without any further obligation.

**P14** If you fail to make the goods available to the seller, or if you agree to return the goods to the seller and fail to do so, then you remain liable for performance of all obligations under the contract.

**P15** To cancel this transaction, email, mail, or deliver a signed and dated copy of this cancellation notice, or any other written notice, or send a telegram to
___________________ at
|
/name of seller/ /Address of sellers place of business/
|
not later than midnight of
|
(Date)
|
I hereby cancel this transaction
|
(Date)
|
(Buyer’s signature)
|

**P16** (2) The reference to “three” in the statement set forth in paragraph (1) shall be changed to “five” for a buyer who is a senior citizen.

**P17** (d) The seller shall provide the buyer with a copy of the contract or offer to purchase and the attached notice of cancellation, and shall inform the buyer orally of the buyer’s right to cancel at the time the seminar sales solicitation contract or offer is executed.

**P18** (e) Until the seller has complied with this section, the buyer may cancel the seminar sales solicitation contract or offer.

**P19** (f) “Contract or sale” as used in subdivision (c), means “seminar sales solicitation contract or offer” as defined by Section 1689.24.

**P20** (g) The five-day right to cancel added
by the act that added paragraph (1) to subdivision (a) and added paragraph (2) to subdivision (c) shall apply to contracts entered into or offers to purchase conveyed on or after January 1, 2021.
-/

/-!
## Choices made where the text is open

- P16 says "three" becomes "five" for a senior citizen with no date limit, while P20 limits the five-day right to contracts on or after 2021-01-01. I followed the header: senior and on or after 2021-01-01 gives 5, otherwise 3.
- P01: "conspicuous" is left to a court; I used the header's yes/no fact (statementNearSignature) and did not judge it.
- P10: whether the form is "completed" and "easily detachable" is taken as one given fact.
- P01 "a size equal to at least 10-point bold type": I required size at least 10 and bold.
- P01/P17: the "senior citizen" definition is not in this section; I took buyerIsSenior as given.
- P18: the buyer may cancel until the seller complies; the header has no separate function, so it is only the negation of sellerComplied.
- A non-senior buyer's statement or form naming 5 days (more generous than the required 3): the text is prescribed "as follows", but whether a more generous period still complies is not stated.
- A senior buyer with a contract before 2021-01-01: whether compliance is measured against the pre-amendment 3-day text under this (2026) version of the section.
-/

/-!
## Points a checker marked as unclear or missing

- A seller who states more days than required (e.g. 5 for a non-senior) is treated as non-compliant. The text prescribes exact wording ('third'), so this strict reading is fair.
- The actual cancellation deadline (before midnight of the Nth business day) and the business-day calendar are not computed. Only compliance is modeled, so the model cannot say whether a given cancellation was timely.
- The notice-form contents in P11-P15 are collapsed into one Bool (noticeFormSameLanguageAndContent).
-/

namespace CaliforniaLaw.CIV.S1689_21

/-- A calendar date. -/
structure Date where
  /-- Year. -/
  year : Nat := 0
  /-- Month, 1-12. -/
  month : Nat := 1
  /-- Day of month. -/
  day : Nat := 1
  deriving DecidableEq, Repr

/-- Facts about one seminar sales solicitation contract or offer and the seller's paperwork. -/
structure Case where
  /-- The buyer is a senior citizen (P02, P04, P16). -/
  buyerIsSenior : Bool := false
  /-- Date the contract was entered into or offer conveyed (P20: five-day rule applies on or after 2021-01-01). -/
  contractDate : Date := {}
  /-- The agreement is written in the same language as principally used in the oral sales presentation (P01). -/
  agreementSameLanguageAsPresentation : Bool := true
  /-- The agreement is dated (P01). -/
  agreementDated : Bool := true
  /-- The agreement is signed by the buyer (P01). -/
  signedByBuyer : Bool := true
  /-- A conspicuous cancellation statement is in immediate proximity to the buyer's signature space (P01). -/
  statementNearSignature : Bool := true
  /-- Type size of that statement in points (P01; at least 10, bold). -/
  statementPointSize : Nat := 10
  /-- That statement is in bold type (P01). -/
  statementBold : Bool := true
  /-- The number of business days named in the statement (3 or 5) (P02, P04). -/
  statementDays : Nat := 3
  /-- The statement includes the sentence referring to the attached notice of cancellation form (P03, P05). -/
  statementReferencesForm : Bool := true
  /-- The first page has the seller's name, address and email address for the notice (P07). -/
  firstPageHasSellerContact : Bool := true
  /-- The first page has the date the buyer signed (P08). -/
  firstPageHasSigningDate : Bool := true
  /-- The first page has a telephone number of the seller or representative to help with the Notice of Cancellation (P09). -/
  firstPageHasPhone : Bool := true
  /-- The first-page items are in type no smaller than that generally used in the body of the document (P06). -/
  firstPageTypeSizeOk : Bool := true
  /-- A completed "Notice of Cancellation" form is attached, in duplicate and easily detachable (P10). -/
  noticeFormAttachedCompleteDuplicateDetachable : Bool := true
  /-- The notice form is in type of at least 10-point (P10). -/
  noticeFormTypeAtLeast10 : Bool := true
  /-- The notice form is in the same language as the contract and contains the required statements (P10-P15). -/
  noticeFormSameLanguageAndContent : Bool := true
  /-- The number of business days stated in the notice form (3, or 5 for senior) (P10, P16). -/
  noticeFormDays : Nat := 3
  /-- The seller gave the buyer a copy of the contract or offer and the attached notice of cancellation (P17). -/
  copyGiven : Bool := true
  /-- The seller orally informed the buyer of the right to cancel when the contract or offer was executed (P17). -/
  orallyInformed : Bool := true
  deriving DecidableEq, Repr

/-- Is the date on or after 2021-01-01? -/
def onOrAfter20210101 (d : Date) : Bool :=
  d.year > 2021 || (d.year == 2021 && (d.month > 1 || (d.month == 1 && d.day >= 1)))

/-- Number of business days the statement and notice form must name: 5 for a senior citizen with a contract dated on or after 2021-01-01, otherwise 3 (P02, P04, P16, P20). -/
-- "(1) For a buyer who is a senior citizen: '...fifth business day...' (2) For all other buyers:
-- '...third business day...'"; "The five-day right to cancel ... shall apply to contracts entered
-- into or offers to purchase conveyed on or after January 1, 2021."
-- Reading: a senior with a pre-2021 contract gets three days (as the header says).
def requiredDays (c : Case) : Nat :=
  if c.buyerIsSenior && onOrAfter20210101 c.contractDate then 5 else 3

/-- Whether the seller has complied with this section's requirements (subdivisions (a)-(d)). If false the buyer may cancel (P18). Does NOT cover the effect of cancellation or timing of cancellation. -/
-- "(a) ... the buyer's agreement or offer to purchase shall be written in the same language ...,
-- shall be dated, signed by the buyer, and shall contain in immediate proximity to the space
-- reserved for the buyer's signature, a conspicuous statement in a size equal to at least 10-point
-- bold type ... (b) The agreement ... shall contain on the first page, in a type size no smaller
-- than that generally used in the body of the document, each of the following: (1) name, address,
-- email (2) date buyer signed (3) telephone number ... (c)(1) The agreement ... shall be accompanied
-- by a completed form in duplicate, captioned 'Notice of Cancellation,' ... easily detachable, ...
-- in type of at least 10-point ... (d) The seller shall provide the buyer with a copy ... and shall
-- inform the buyer orally of the buyer's right to cancel ..."
-- "(e) Until the seller has complied with this section, the buyer may cancel."
-- Every requirement is cumulative ("and"): all must hold.
def sellerComplied (c : Case) : Bool :=
  c.agreementSameLanguageAsPresentation && c.agreementDated && c.signedByBuyer &&
  c.statementNearSignature && decide (c.statementPointSize ≥ 10) && c.statementBold &&
  decide (c.statementDays = requiredDays c) && c.statementReferencesForm &&
  c.firstPageHasSellerContact && c.firstPageHasSigningDate && c.firstPageHasPhone &&
  c.firstPageTypeSizeOk &&
  c.noticeFormAttachedCompleteDuplicateDetachable && c.noticeFormTypeAtLeast10 &&
  c.noticeFormSameLanguageAndContent && decide (c.noticeFormDays = requiredDays c) &&
  c.copyGiven && c.orallyInformed

#guard sellerComplied {} == true
#guard requiredDays {} == 3
#guard requiredDays { buyerIsSenior := true, contractDate := { year := 2021, month := 1, day := 1 } } == 5
#guard requiredDays { buyerIsSenior := true, contractDate := { year := 2020, month := 12, day := 31 } } == 3
#guard requiredDays { buyerIsSenior := false, contractDate := { year := 2025, month := 6, day := 1 } } == 3
#guard sellerComplied { buyerIsSenior := true, contractDate := { year := 2022, month := 3, day := 5 } } == false
#guard sellerComplied { buyerIsSenior := true, contractDate := { year := 2022, month := 3, day := 5 }, statementDays := 5, noticeFormDays := 5 } == true
#guard sellerComplied { buyerIsSenior := true, contractDate := { year := 2022, month := 3, day := 5 }, statementDays := 5 } == false
#guard sellerComplied { statementPointSize := 9 } == false
#guard sellerComplied { statementPointSize := 11 } == true
#guard sellerComplied { statementDays := 5 } == false
#guard sellerComplied { orallyInformed := false } == false
#guard sellerComplied { firstPageHasPhone := false } == false
#guard sellerComplied { buyerIsSenior := true, contractDate := { year := 2020, month := 12, day := 31 } } == true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- non-senior 2026 (P04 P10): all other buyers: third business day
#guard (requiredDays {buyerIsSenior := false, contractDate := {year := 2026, month := 3, day := 1}} == 3)

-- senior 2026 (P02 P16 P20): senior, after 2021-01-01: fifth business day
#guard (requiredDays {buyerIsSenior := true, contractDate := {year := 2026, month := 3, day := 1}} == 5)

-- senior exactly 2021-01-01 (P20): on or after January 1, 2021
#guard (requiredDays {buyerIsSenior := true, contractDate := {year := 2021, month := 1, day := 1}} == 5)

-- senior 2020-12-31 (P20): five-day right applies only on or after 2021-01-01
#guard (requiredDays {buyerIsSenior := true, contractDate := {year := 2020, month := 12, day := 31}} == 3)

-- senior 2021-01-02 (P20): after the start date
#guard (requiredDays {buyerIsSenior := true, contractDate := {year := 2021, month := 1, day := 2}} == 5)

-- non-senior 2021-01-01 (P04 P20): five days only for seniors
#guard (requiredDays {buyerIsSenior := false, contractDate := {year := 2021, month := 1, day := 1}} == 3)

-- all requirements met, non-senior (P01 P06 P10 P17): every requirement satisfied with 3 days
#guard (sellerComplied {contractDate := {year := 2026, month := 3, day := 1}} == true)

-- statement 9-point (P01): at least 10-point
#guard (sellerComplied {contractDate := {year := 2026, month := 3, day := 1}, statementPointSize := 9} == false)

-- statement 11-point (P01): above minimum
#guard (sellerComplied {contractDate := {year := 2026, month := 3, day := 1}, statementPointSize := 11} == true)

-- statement not bold (P01): 10-point bold type
#guard (sellerComplied {contractDate := {year := 2026, month := 3, day := 1}, statementBold := false} == false)

-- senior, statement and form say 5 (P02 P16 P20): senior requires five
#guard (sellerComplied {buyerIsSenior := true, contractDate := {year := 2026, month := 3, day := 1}, statementDays := 5, noticeFormDays := 5} == true)

-- senior, both say 3 (P02 P16 P20): senior statement must say fifth business day
#guard (sellerComplied {buyerIsSenior := true, contractDate := {year := 2026, month := 3, day := 1}, statementDays := 3, noticeFormDays := 3} == false)

-- senior, statement 5 form 3 (P16): form's three must be changed to five for senior
#guard (sellerComplied {buyerIsSenior := true, contractDate := {year := 2026, month := 3, day := 1}, statementDays := 5, noticeFormDays := 3} == false)

-- no oral notice (P17): seller shall inform buyer orally
#guard (sellerComplied {contractDate := {year := 2026, month := 3, day := 1}, orallyInformed := false} == false)

-- no copy (P17): seller shall provide a copy
#guard (sellerComplied {contractDate := {year := 2026, month := 3, day := 1}, copyGiven := false} == false)

-- no phone on first page (P09): first page must have telephone number
#guard (sellerComplied {contractDate := {year := 2026, month := 3, day := 1}, firstPageHasPhone := false} == false)

-- first page email/address missing (P07): name, address and email required
#guard (sellerComplied {contractDate := {year := 2026, month := 3, day := 1}, firstPageHasSellerContact := false} == false)

-- notice form under 10-point (P10): type of at least 10-point
#guard (sellerComplied {contractDate := {year := 2026, month := 3, day := 1}, noticeFormTypeAtLeast10 := false} == false)

-- agreement in different language (P01): same language as oral presentation
#guard (sellerComplied {contractDate := {year := 2026, month := 3, day := 1}, agreementSameLanguageAsPresentation := false} == false)

-- not signed by buyer (P01): shall be signed by the buyer
#guard (sellerComplied {contractDate := {year := 2026, month := 3, day := 1}, signedByBuyer := false} == false)

-- notice form not attached (P10): completed form in duplicate, attached, detachable
#guard (sellerComplied {contractDate := {year := 2026, month := 3, day := 1}, noticeFormAttachedCompleteDuplicateDetachable := false} == false)

-- first page type too small (P06): no smaller than body type
#guard (sellerComplied {contractDate := {year := 2026, month := 3, day := 1}, firstPageTypeSizeOk := false} == false)

-- senior, 5 days, statement 10-point but not near signature (P01 P02): statement must be in immediate proximity to signature
#guard (sellerComplied {buyerIsSenior := true, contractDate := {year := 2026, month := 3, day := 1}, statementDays := 5, noticeFormDays := 5, statementNearSignature := false} == false)

end CaliforniaLaw.CIV.S1689_21
